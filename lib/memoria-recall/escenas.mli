(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** El repo [memoria] visto por quien lo lee (doc/memoria.md, L2 y L3):
    [persona.md] y [escenas/<slug>.md]. Solo se lee; lo escribe [memoria-consolida]. Un parser
    mínimo del frontmatter, tolerante: los campos que falten quedan vacíos y
    un fichero roto no tumba a los demás. *)

type t = {
  slug : string;  (** El nombre del fichero sin [.md]. *)
  titulo : string;  (** Si falta, el slug. *)
  resumen : string;
  calor : float;  (** 0 si falta o no es un número. *)
  actualizada : string;
}

val frontmatter : string -> (string * string) list
(** Los pares [clave: valor] entre los dos primeros [---]; los valores, sin
    comillas alrededor. Nada si el texto no empieza por [---]. *)

val de_texto : slug:string -> string -> t

val slug_valido : string -> bool
(** [a-z0-9-_], sin puntos ni barras: no se sale de [escenas/]. *)

val slug_de_fichero : string -> string option
(** [<slug>.md] → el slug, si es válido. *)

val ordenar : t list -> t list
(** De más a menos calor y, a igual calor, por slug: el orden no depende
    del sistema de ficheros. *)

val persona_de_texto : string -> string option
(** [persona.md] sin frontmatter, recortado; [None] si está vacío. *)

val buscar : leer:(string -> string option) -> string -> (string, string) result
(** El Markdown entero de una escena, por slug. [leer] solo recibe slugs
    válidos: no se sale de [escenas/]. *)
