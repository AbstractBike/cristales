(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** El archivo de la agencia en GreptimeDB. Tres
    tablas append-only: [agencia_agentes] (cada definición; gana la última),
    [agencia_encargos] y [agencia_veredictos] (gana el último de cada
    encargo). Nada se borra: el histórico es el histórico. *)

val crear : post:Greptime.post -> avisar:(string -> unit) -> url:Uri.t -> ?db:string -> unit -> Agencia.Archivo.t
(** [db] por defecto [agencia]; se crea al arrancar si no existe. Si
    GreptimeDB no responde, se cuenta por [avisar] y se sigue. *)

(** {1 Filas}

    Una fila es la lista de valores en el orden de sus columnas, como la
    devuelve [/v1/sql]. Expuestas para probarlas sin GreptimeDB. *)

val fila_agente : Agencia.Agente.t -> Yojson.Safe.t
val agente : Yojson.Safe.t -> Agencia.Agente.t option
val fila_encargo : Agencia.Encargo.t -> Yojson.Safe.t
val encargo : Yojson.Safe.t -> Agencia.Encargo.t option

val fila_veredicto :
  ?corregida:string -> Forja.Tarea.t -> string -> Agencia.veredicto -> string -> Yojson.Safe.t

val veredicto : Yojson.Safe.t -> (string * Agencia.veredicto * string * string option) option
(** Id, veredicto, nota y salida corregida. Las filas de antes de
    [salida_corregida] (cuatro columnas, o nula) no la tienen. *)
