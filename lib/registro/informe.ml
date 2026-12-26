(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

let porcentaje = function
  | None -> "—"
  | Some f -> Printf.sprintf "%.1f%%" (100. *. f)

(* Una semilla candidata es una entrada que el cristal no resolvió bien,
   con lo que respondió el LLM como salida propuesta. Se revisa a mano antes
   de entrar en SEMILLA.md: a veces el que se equivocaba era el líquido. *)
type semilla = { entrada : string; propuesta : string option; nota : string }

let semilla_de etapa (ev : Cristal.evento) =
  if Cristal.etapa_de ev <> etapa then None
  else
    match ev with
    | Defecto { entrada; motivo; liquido; _ } ->
        Some { entrada; propuesta = liquido; nota = "defecto: " ^ motivo }
    | Comparado { entrada; liquido; cristal = Error m; _ } ->
        Some { entrada; propuesta = Some liquido; nota = "defecto: " ^ m }
    | Comparado { entrada; liquido; cristal = Ok c; _ } when c <> liquido ->
        Some { entrada; propuesta = Some liquido; nota = "el cristal dio " ^ c }
    | Por_cristal _ | Por_liquido _ | Comparado _ -> None

(* Celda de tabla markdown en una línea, como las de SEMILLA.md. *)
let celda s =
  String.concat "\\|" (String.split_on_char '|' s)
  |> String.map (function '\n' | '\r' -> ' ' | c -> c)

let semillas eventos etapa =
  let vistas = Hashtbl.create 64 in
  List.filter_map
    (fun ev ->
      match semilla_de etapa ev with
      | Some s when not (Hashtbl.mem vistas s.entrada) ->
          Hashtbl.add vistas s.entrada ();
          Some s
      | _ -> None)
    eventos

let tabla_semillas semillas =
  [ "| Entrada | Salida (propuesta del líquido) | Nota |"; "|---|---|---|" ]
  @ List.map
      (fun s ->
        Printf.sprintf "| `%s` | %s | %s |" (celda s.entrada)
          (Option.fold ~none:"*por decidir*" ~some:celda s.propuesta)
          (celda s.nota))
      semillas

let tabla_grado eventos =
  let m = Cristal.Medidor.crear () in
  List.iter (Cristal.Medidor.observar m) eventos;
  let entradas n = List.length (List.filter (fun ev -> Cristal.etapa_de ev = n) eventos) in
  [ "| Etapa | Entradas | Grado | Acuerdo en sombra |"; "|---|---:|---:|---:|" ]
  @ List.map
      (fun n ->
        Printf.sprintf "| %s | %d | %s | %s |" n (entradas n)
          (porcentaje (Cristal.Medidor.grado m n))
          (porcentaje (Cristal.Medidor.acuerdo m n)))
      (Cristal.Medidor.etapas m)
  @ [ Printf.sprintf "| **pipeline** | %d | %s | |" (List.length eventos)
        (porcentaje (Cristal.Medidor.grado_total m)) ]
