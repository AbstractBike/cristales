(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

open Agencia

type destinos = {
  anthropic : Uri.t;
  openai : Uri.t option;
  cabeceras_anthropic : (string * string) list;
  cabeceras_openai : (string * string) list;
}

let turno rol texto = `Assoc [ ("role", `String rol); ("content", `String texto) ]

let cache = ("cache_control", `Assoc [ ("type", `String "ephemeral") ])
let bloque_cacheado texto = `List [ `Assoc [ ("type", `String "text"); ("text", `String texto); cache ] ]

(* Lo estable primero, para la caché de prompts: el system (las
   instrucciones: no cambian en toda la versión), el turno de las
   advertencias (cambia con un [mal] con nota nuevo), los ejemplos (cambian
   con la entrada) y al final la entrada. *)
let peticion ?(contexto = Ejemplos.vacio) (a : Agente.t) (m : Modelo.t) entrada =
  let previos ~marcar =
    List.concat
      (List.mapi
         (fun i (u, r) ->
           (* El asistente que acepta las advertencias cierra el prefijo
              estable: ahí, el segundo punto de caché. *)
           let r = if marcar && i = 0 && contexto.advertencias <> [] then
               `Assoc [ ("role", `String "assistant"); ("content", bloque_cacheado r) ]
             else turno "assistant" r in
           [ turno "user" u; r ])
         (Ejemplos.turnos contexto))
  in
  match m.api with
  | Anthropic ->
      let vacio = Ejemplos.es_vacio contexto in
      ( "/v1/messages",
        `Assoc
          [ ("model", `String m.nombre);
            ("max_tokens", `Int a.max_tokens);
            (* Sin ejemplos ni advertencias, la petición de siempre. *)
            ("system", if vacio then `String a.instrucciones else bloque_cacheado a.instrucciones);
            ("messages", `List (previos ~marcar:(not vacio) @ [ turno "user" entrada ])) ] )
  | Openai ->
      ( "/v1/chat/completions",
        `Assoc
          [ ("model", `String m.nombre);
            ("max_tokens", `Int a.max_tokens);
            ("messages", `List ((turno "system" a.instrucciones :: previos ~marcar:false) @ [ turno "user" entrada ])) ] )

let leer api j =
  let open Yojson.Safe.Util in
  let tokens k = match j |> member "usage" |> member k with `Int n -> n | _ -> 0 in
  let texto =
    match api with
    (* Los bloques de texto; los demás (thinking…) no son la salida. *)
    | Modelo.Anthropic -> (
        match j |> member "content" with
        | `List bloques ->
            Some
              (String.concat ""
                 (List.filter_map
                    (fun b ->
                      match (b |> member "type", b |> member "text") with
                      | `String "text", `String t -> Some t
                      | _ -> None)
                    bloques))
        | _ -> None)
    | Modelo.Openai -> (
        match j |> member "choices" with
        | `List (c :: _) -> ( match c |> member "message" |> member "content" with `String t -> Some t | _ -> None)
        | _ -> None)
  in
  match (texto, api) with
  | None, _ -> Error "respuesta sin texto"
  (* Lo leído o escrito en la caché de prompts también es entrada: sin
     sumarlo, un encargo con el system cacheado decía 2 tokens. *)
  | Some t, Modelo.Anthropic ->
      Ok
        ( t,
          tokens "input_tokens" + tokens "cache_creation_input_tokens" + tokens "cache_read_input_tokens",
          tokens "output_tokens" )
  | Some t, Modelo.Openai -> Ok (t, tokens "prompt_tokens", tokens "completion_tokens")
  | exception Type_error (m, _) -> Error m

let sin_barra p = if String.ends_with ~suffix:"/" p then String.sub p 0 (String.length p - 1) else p

let recortar s = if String.length s <= 500 then s else String.sub s 0 500 ^ "…"

type llamada = { uri : Uri.t; cabeceras : (string * string) list; cuerpo : string }
type contestacion = { estado : int; fuente : string option; cuerpo : string }

let preparar d ?contexto (a : Agente.t) (m : Modelo.t) entrada =
  let base, propias =
    match m.api with
    | Anthropic -> (Some d.anthropic, ("anthropic-version", "2023-06-01") :: d.cabeceras_anthropic)
    | Openai -> (d.openai, d.cabeceras_openai)
  in
  match base with
  | None -> Error (Modelo.to_string m ^ ": no hay servidor Chat Completions (AGENCIA_OPENAI)")
  | Some base ->
      let ruta, cuerpo = peticion ?contexto a m entrada in
      Ok
        { uri = Uri.with_path base (sin_barra (Uri.path base) ^ ruta);
          cabeceras =
            [ ("content-type", "application/json");
              (Forja_api.Anthropic.cabecera_tarea, Forja.Tarea.to_string a.nombre) ]
            @ propias;
          cuerpo = Yojson.Safe.to_string cuerpo }

let interpretar api { estado; fuente; cuerpo } =
  let fuente = Option.value ~default:"directo" fuente in
  (* Sin autorización, con límite o con el servidor caído, el modelo no ha
     llegado a ver el encargo. *)
  let fuente = if List.mem estado [ 401; 403; 429 ] || estado >= 500 then sin_respuesta else fuente in
  let salida =
    if estado <> 200 then Error (Printf.sprintf "%d: %s" estado (recortar cuerpo))
    else
      Result.bind (try Ok (Yojson.Safe.from_string cuerpo) with Yojson.Json_error e -> Error e) (leer api)
      |> Result.map_error (fun e -> e ^ ": " ^ recortar cuerpo)
  in
  (fuente, salida)

let llamar ~ahora ~enviar d ?archivo (a : Agente.t) (m : Modelo.t) entrada =
  let inicio = ahora () in
  let respuesta fuente salida =
    let ms = int_of_float ((ahora () -. inicio) *. 1000.) in
    match salida with
    | Ok (t, tokens_entrada, tokens_salida) -> { salida = Ok t; fuente; ms; tokens_entrada; tokens_salida }
    | Error e -> { salida = Error e; fuente; ms; tokens_entrada = 0; tokens_salida = 0 }
  in
  let contexto =
    Option.map (fun (ar : Archivo.t) -> Ejemplos.elegir a (ar.historial a.nombre) entrada) archivo
  in
  match preparar d ?contexto a m entrada with
  | Error e -> respuesta sin_respuesta (Error e)
  | Ok llamada -> (
      match enviar llamada with
      | exception e -> respuesta sin_respuesta (Error (Printexc.to_string e))
      | c ->
          let fuente, salida = interpretar m.api c in
          respuesta fuente salida)
