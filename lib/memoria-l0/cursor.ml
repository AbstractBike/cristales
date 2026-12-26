(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

type t = (string, int) Hashtbl.t

let vacio () = Hashtbl.create 4096

let ruta ~entorno =
  let no_vacia k = match entorno k with Some d when d <> "" -> Some d | _ -> None in
  match no_vacia "MEMORIA_ESTADO" with
  | Some d -> Filename.concat d "cursor"
  | None ->
      let base =
        match no_vacia "XDG_STATE_HOME" with
        | Some d -> d
        | None -> Filename.concat (Option.value ~default:"/tmp" (entorno "HOME")) ".local/state"
      in
      Filename.concat (Filename.concat base "memoria") "cursor"

let de_texto s =
  let t = vacio () in
  String.split_on_char '\n' s
  |> List.iter (fun l ->
         match String.index_opt l '\t' with
         | Some i -> (
             match int_of_string_opt (String.sub l 0 i) with
             | Some n -> Hashtbl.replace t (String.sub l (i + 1) (String.length l - i - 1)) n
             | None -> ())
         | None -> ());
  t

let a_texto t =
  let b = Buffer.create 4096 in
  Hashtbl.iter (fun f n -> Printf.bprintf b "%d\t%s\n" n f) t;
  Buffer.contents b

let desde t f = Option.value ~default:0 (Hashtbl.find_opt t f)
let fijar t f n = Hashtbl.replace t f n
