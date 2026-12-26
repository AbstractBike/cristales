(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

type fichero = { ruta : string; contenido : string }

let tabla = "memoria_espejo"

let huella fs =
  Digest.to_hex
    (Digest.string
       (String.concat "\000" (List.concat_map (fun f -> [ f.ruta; f.contenido ]) (List.sort compare fs))))

let filas fs =
  let h = huella fs and total = List.length fs in
  List.map
    (fun f ->
      `Assoc
        [ ("ruta", `String f.ruta); ("contenido", `String f.contenido); ("huella", `String h); ("total", `Int total) ])
    fs

let ultima = Printf.sprintf "SELECT huella, total FROM %s ORDER BY greptime_timestamp DESC LIMIT 1" tabla

let de_huella h =
  if h <> "" && String.for_all (function '0' .. '9' | 'a' .. 'f' -> true | _ -> false) h then
    Ok (Printf.sprintf "SELECT ruta, contenido FROM %s WHERE huella = '%s'" tabla h)
  else Error (h ^ ": no es una huella")

let ruta_valida = function
  | "persona.md" -> true
  | r ->
      String.length r > 11
      && String.sub r 0 8 = "escenas/"
      && Filename.check_suffix r ".md"
      && Escenas.slug_valido (Filename.chop_suffix (String.sub r 8 (String.length r - 8)) ".md")

(* {1 Qué hacer} *)

(* La tabla aún no existe hasta la primera publicación: eso no es fallo. *)
let contiene s sub =
  let n = String.length sub in
  let rec ir i = i + n <= String.length s && (String.sub s i n = sub || ir (i + 1)) in
  ir 0

let leer_ultima = function
  | Ok [ `List [ `String h; `Int n ] ] -> Ok (Some (h, n))
  | Ok _ -> Ok None
  | Error e when contiene (e) "not found" -> Ok None
  | Error e -> Error e

type publicacion = Sin_cambios of string | Vacio | Publicar of string

let publicar ~ultima fs =
  let h = huella fs in
  match ultima with
  | Some (h', _) when h' = h -> Sin_cambios h
  | _ when fs = [] -> Vacio
  | _ -> Publicar h

type bajada = Nada_publicado | Al_dia of string | Bajar of { huella : string; total : int }

let bajar ~ultima ~local =
  match ultima with
  | None -> Nada_publicado
  | Some (h, _) when local = Some h -> Al_dia h
  | Some (huella, total) -> Bajar { huella; total }

(* Una publicación a medias, o filas repetidas: se espera a la siguiente. *)
let reunir ~huella:h ~total filas =
  let fs =
    List.filter_map
      (function `List [ `String ruta; `String contenido ] -> Some { ruta; contenido } | _ -> None)
      filas
  in
  if List.length fs <> total || huella fs <> h then Error (List.length fs) else Ok fs
