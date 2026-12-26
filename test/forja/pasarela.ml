(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(* La pasarela sin red: las mismas fases que extremo.ml, con el LLM como una
   función. Es también el ejemplo de cómo montar la forja con otro
   transporte. *)

open Forja_api

let fallos = ref 0

let comprueba nombre cond =
  if not cond then (
    incr fallos;
    Printf.eprintf "FALLA: %s\n%!" nombre)

let llamadas = ref 0
let avisos = ref []

(* El LLM falso: el texto del usuario, en mayúsculas. *)
let llamar _ uri ~cabeceras cuerpo =
  incr llamadas;
  let open Yojson.Safe.Util in
  if Uri.path uri <> "/v1/messages" then
    { Pasarela.estado = `Not_found; cabeceras; cuerpo = Uri.path uri }
  else
    let texto = Yojson.Safe.from_string cuerpo |> member "messages" |> index 0 |> member "content" |> to_string in
    if texto = "caído" then failwith "sin conexión"
    else
      let r = Result.get_ok (Anthropic.respuesta ~modelo:"falso" Anthropic.Texto (String.uppercase_ascii texto)) in
      { estado = `OK; cabeceras = Http.Header.init (); cuerpo = Yojson.Safe.to_string r }

let efectos =
  { Pasarela.llamar;
    a_la_vez = (fun f g -> let a = f () in (a, g ()));
    ahora = (fun () -> 0.);
    avisar = (fun m -> avisos := m :: !avisos) }

let mayus =
  Cristal.cristal "mayus" Cristal.texto (fun s -> if s = "a1" then Error "dígitos" else Ok (String.uppercase_ascii s))

let system = "Pon en mayúsculas."
let tarea = Forja.Tarea.de_plantilla system
let maduras = ref []

let pasarela vitrina cantera =
  { Pasarela.efectos;
    registro = Pasarela.registro ();
    upstream = Uri.of_string "https://llm.example";
    openai = None;
    forja =
      Forja.crear
        ~politica:{ Forja.Madurez.minimo = 3; contrastar_cada = 2; contrastes = 1; estabilidad = 1.0 }
        ~vitrina ~cantera ();
    madura = (fun t _ -> maduras := t :: !maduras) }

let pedir ?(recurso = "/v1/messages") ?(metodo = `POST) p texto =
  let cuerpo =
    Yojson.Safe.to_string
      (`Assoc
        [ ("model", `String "m"); ("max_tokens", `Int 10); ("system", `String system);
          ("messages", `List [ `Assoc [ ("role", `String "user"); ("content", `String texto) ] ]) ])
  in
  Pasarela.atender p { metodo; recurso; cabeceras = Http.Header.init (); cuerpo }

let visto (r : Pasarela.respuesta) =
  ( Http.Status.to_int r.estado,
    Option.value ~default:"" (Http.Header.get r.cabeceras "x-forja-fuente"),
    Anthropic.salida Anthropic.Texto (Yojson.Safe.from_string r.cuerpo) )

let () =
  let cantera = Forja.Cantera.en_memoria () in
  let p = pasarela Forja.Vitrina.vacia cantera in
  comprueba "líquida: responde el LLM"
    (List.map (fun t -> visto (pedir p t)) [ "uno"; "dos"; "tres" ]
    = [ (200, "liquido", Some "UNO"); (200, "liquido", Some "DOS"); (200, "liquido", Some "TRES") ]);
  comprueba "una contrastada: 4 llamadas para 3 peticiones" (!llamadas = 4);
  comprueba "madura una vez" (!maduras = [ tarea ]);
  let p = pasarela Forja.Vitrina.(vacia |> con tarea `Mixta mayus) cantera in
  let antes = !llamadas in
  comprueba "mixta: responde el cristal" (visto (pedir p "cuatro") = (200, "cristal", Some "CUATRO") && !llamadas = antes);
  comprueba "mixta: el defecto cae al LLM" (visto (pedir p "a1") = (200, "defecto", Some "A1") && !llamadas = antes + 1);
  let p = pasarela Forja.Vitrina.(vacia |> con tarea `Cristalina mayus) cantera in
  comprueba "cristalina: el defecto es un 422, sin LLM"
    (let r = pedir p "a1" in
     Http.Status.to_int r.estado = 422 && !llamadas = antes + 1);
  comprueba "lo demás se reenvía tal cual" ((pedir ~metodo:`GET ~recurso:"/v1/models" p "").cuerpo = "/v1/models");
  comprueba "métricas" (Http.Status.to_int (pedir ~metodo:`GET ~recurso:"/metrics" p "").estado = 200);
  let p = pasarela Forja.Vitrina.vacia (Forja.Cantera.en_memoria ()) in
  comprueba "sin conexión: 502"
    (let r = try pedir p "caído" with e -> Pasarela.fallo e in
     Http.Status.to_int r.estado = 502);
  if !fallos > 0 then exit 1
