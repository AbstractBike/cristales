(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

type fichero = { nombre : string; texto : string; modificada : int }
type proyecto = { carpeta : string; cwd : string option; notas : fichero list }
type importada = { proyecto : string; ruta : string; atomo : Atomo.t; redacciones : int }

let cwd_de_lineas lineas =
  List.find_map
    (fun l ->
      match Yojson.Safe.Util.member "cwd" (Yojson.Safe.from_string l) with
      | `String c -> Some c
      | _ -> None
      | exception (Yojson.Json_error _ | Yojson.Safe.Util.Type_error _) -> None)
    lineas

let ruta_de { carpeta; cwd; _ } =
  match cwd with Some c -> c | None -> String.map (function '-' -> '/' | c -> c) carpeta

let elegir nombre =
  if (not (Filename.check_suffix nombre ".md")) || Nota.es_indice nombre then `Ajena
  else if Nota.excluida nombre then `Excluida
  else `Nota

let atomos ~ahora proyectos =
  List.concat_map (fun p -> List.map (fun n -> (p, n)) p.notas) proyectos
  |> List.mapi (fun i (p, f) ->
         let proyecto = ruta_de p and ruta = p.carpeta ^ "/" ^ f.nombre in
         let n = Nota.de_texto f.texto in
         { proyecto; ruta; redacciones = n.redacciones;
           atomo =
             Nota.atomo ~ts:(ahora + i + 1) ~ruta ~proyecto ~escena:(Filename.basename proyecto)
               ~fecha:(Calendario.fecha f.modificada) n })

let nuevas ~hay = List.filter (fun i -> not (List.mem i.atomo.Atomo.id hay))

let registro ~fecha importadas =
  let b = Buffer.create 65536 in
  Printf.bprintf b
    "# Átomos importados\n\n\
     %d notas de `~/.claude/projects/*/memory` (sin los `MEMORY.md`), importadas el %s: cada nota es un átomo L1 \
     cuyo contenido es su `description`; el cuerpo sigue en la nota.\n"
    (List.length importadas) fecha;
  let actual = ref "" in
  List.iter
    (fun { proyecto; ruta; atomo = a; _ } ->
      if proyecto <> !actual then (
        actual := proyecto;
        Printf.bprintf b "\n## %s\n\n" proyecto);
      Printf.bprintf b "- `%s` [%s] %s — `%s`\n" a.id a.tipo (String.trim a.contenido) ruta)
    importadas;
  Buffer.contents b
