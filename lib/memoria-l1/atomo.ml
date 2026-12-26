(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

type tipo = Persona | Regla | Hecho | Metodo | Episodio

let tipo_de_texto s =
  match String.lowercase_ascii (String.trim s) with
  | "persona" -> Some Persona
  | "regla" -> Some Regla
  | "hecho" -> Some Hecho
  | "metodo" | "método" | "mÉtodo" -> Some Metodo
  | "episodio" -> Some Episodio
  | _ -> None

let tipo_a_texto = function
  | Persona -> "persona"
  | Regla -> "regla"
  | Hecho -> "hecho"
  | Metodo -> "metodo"
  | Episodio -> "episodio"

(* Los mismos cortes que dicen las instrucciones de memoria-atomos. *)
let umbral = function Persona -> 50 | Regla -> 70 | Hecho | Metodo | Episodio -> 60

let conservar tipo p = p >= umbral tipo || (tipo = Regla && p = -1)

let prioridad_valida p = max (-1) (min 100 p)

type mensaje = { sesion : string; uuid : string; ts : int; proyecto : string; rol : string; agente : string; texto : string }

type autor = Usuario | Asistente | Agente_padre | Tarea_programada

let autor m =
  if m.rol <> "user" then Asistente
  else if m.agente <> "" then Agente_padre
  else if String.starts_with ~prefix:"<scheduled-task" (String.trim m.texto) then Tarea_programada
  else Usuario

let origen m = m.sesion ^ "/" ^ m.uuid

let fecha = Calendario.fecha
let hora = Calendario.minuto
let sql_ts = Calendario.segundo
let ms_de_fecha = Calendario.ms_de_fecha

type nuevo = {
  id : string;
  contenido : string;
  tipo : tipo;
  prioridad : int;
  escena : string;
  proyecto : string;
  origen : string list;
  fechas : string list;
}

type t = {
  id : string;
  version : int;
  vigente : bool;
  tipo : tipo;
  prioridad : int;
  escena : string;
  contenido : string;
  proyecto : string;
  origen : string list;
  fechas : string list;
}

let id_de ~clave i = "a-" ^ String.sub (Digest.to_hex (Digest.string (clave ^ "#" ^ string_of_int i))) 0 12

let de_nuevo (n : nuevo) =
  { id = n.id;
    version = 1;
    vigente = true;
    tipo = n.tipo;
    prioridad = n.prioridad;
    escena = n.escena;
    contenido = n.contenido;
    proyecto = n.proyecto;
    origen = n.origen;
    fechas = n.fechas }

let union a b = List.sort_uniq String.compare (a @ b)
