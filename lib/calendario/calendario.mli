(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Fechas civiles en UTC a partir de milisegundos Unix, sin [Unix]: para
    que quien las necesita siga siendo puro. *)

val civil : int -> int * int * int
(** Año, mes y día de un número de días desde 1970-01-01. *)

val dias : int * int * int -> int
(** El inverso de {!civil}. *)

val dia_ms : int

val fecha : int -> string
(** [AAAA-MM-DD]. *)

val minuto : int -> string
(** [AAAA-MM-DD HH:MM]. *)

val segundo : int -> string
(** [AAAA-MM-DD HH:MM:SS]. *)

val iso : int -> string
(** [AAAA-MM-DDTHH:MM:SSZ]. *)

val ms_de_fecha : string -> int option
(** De [AAAA-MM-DD], a medianoche. *)

val ms_de_iso : string -> int option
(** De [AAAA-MM-DDTHH:MM:SS], con lo que lleve detrás (se lee como UTC). *)
