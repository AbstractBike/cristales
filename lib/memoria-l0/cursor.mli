(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Por dónde va la ingesta en cada fichero: el desplazamiento en bytes
    tras la última línea completa ya escrita. Los JSONL de Claude Code solo
    crecen; si uno encoge (se reescribió), se vuelve a empezar desde 0, y
    reingerir es idempotente. Se guarda en texto, una línea
    [<desplazamiento>\t<ruta>] por fichero. *)

type t

val vacio : unit -> t
val ruta : entorno:(string -> string option) -> string
(** [$MEMORIA_ESTADO/cursor] (el servicio: [/var/lib/memoria], que corre con
    [ProtectHome=read-only]); si no, [$XDG_STATE_HOME/memoria/cursor] o
    [~/.local/state/memoria/cursor]. *)

val de_texto : string -> t
(** Las líneas que no se entienden se ignoran. *)

val a_texto : t -> string

val desde : t -> string -> int
val fijar : t -> string -> int -> unit
