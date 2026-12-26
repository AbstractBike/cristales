(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Lo que el protocolo de cristalización necesita saber de un registro, en
    tablas Markdown (una línea por elemento). *)

val tabla_grado : Cristal.evento list -> string list
(** Grado y acuerdo por etapa, y el de la pipeline. *)

type semilla = { entrada : string; propuesta : string option; nota : string }
(** Una entrada que el cristal no resolvió bien, con lo que respondió el LLM
    como salida propuesta. Se revisa a mano antes de entrar en SEMILLA.md:
    a veces el que se equivocaba era el líquido. *)

val semillas : Cristal.evento list -> string -> semilla list
(** Las de una etapa, sin repetir entrada. *)

val tabla_semillas : semilla list -> string list
