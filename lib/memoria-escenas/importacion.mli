(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Importar las notas de memoria de Claude Code
    ([~/.claude/projects/<carpeta>/memory/*.md]) como átomos L1 ({!Nota}).
    Puro: los ficheros los lee quien llama. *)

type fichero = { nombre : string; texto : string; modificada : int  (** Milisegundos Unix. *) }

type proyecto = {
  carpeta : string;  (** La de Claude Code: la ruta con [/] y [.] cambiados por [-]. *)
  cwd : string option;  (** El de sus transcripts ({!cwd_de_lineas}), si se sabe. *)
  notas : fichero list;
}

type importada = { proyecto : string; ruta : string; atomo : Atomo.t; redacciones : int }

val cwd_de_lineas : string list -> string option
(** El primer [cwd] que diga alguna línea de un transcript. *)

val ruta_de : proyecto -> string
(** Su [cwd] o, si no se sabe, la carpeta deshaciendo la codificación (con
    pérdida, pero legible). *)

val elegir : string -> [ `Nota | `Excluida | `Ajena ]
(** Por el nombre del fichero, antes de abrirlo: [`Excluida] si es delicado
    ({!Nota.excluida}); [`Ajena] si es el índice o no es Markdown. *)

val atomos : ahora:int -> proyecto list -> importada list
(** La i-ésima (desde 1), con [ts = ahora + i]. *)

val nuevas : hay:string list -> importada list -> importada list
(** Las que no están entre esos ids. *)

val registro : fecha:string -> importada list -> string
(** [atomos-importados/notas.md]. *)
