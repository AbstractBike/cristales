(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** El espejo del repo memoria en los nodos que no lo tienen (doc/memoria.md,
    «Recall en toda la flota»). El repo solo vive en el nodo de la tubería;
    los demás necesitan [persona.md] y [escenas/] para el hook y para
    [memoria_escena]. El nodo del repo los publica en GreptimeDB (tabla
    [memoria_espejo], una fila por fichero) y los demás los bajan a un
    directorio local con la misma forma que el repo.

    Cada publicación lleva una huella (MD5 de rutas y contenidos) y cuántos
    ficheros tiene: quien baja toma la última huella y solo la escribe si
    llegaron todas sus filas. Puro: el SQL, las filas y las decisiones aquí; la red y el disco
    en el binario. *)

type fichero = { ruta : string; contenido : string }
(** [ruta] relativa al repo: [persona.md] o [escenas/<slug>.md]. *)

val tabla : string

val huella : fichero list -> string
(** Hex; la misma para los mismos ficheros. *)

val filas : fichero list -> Yojson.Safe.t list
(** Las filas a ingerir: ruta, contenido, huella y total. *)

val ultima : string
(** SQL: huella y total de la última publicación. *)

val de_huella : string -> (string, string) result
(** SQL: los ficheros de esa huella; error si no es hex. *)

val ruta_valida : string -> bool
(** [persona.md] o [escenas/<slug>.md]: nada que se salga del directorio. *)

(** {1 Qué hacer} *)

val leer_ultima : (Yojson.Safe.t list, string) result -> ((string * int) option, string) result
(** La respuesta de {!ultima}: huella y total. [Ok None] si no hay nada
    publicado (tampoco la tabla). *)

type publicacion = Sin_cambios of string | Vacio | Publicar of string  (** La huella. *)

val publicar : ultima:(string * int) option -> fichero list -> publicacion

type bajada = Nada_publicado | Al_dia of string | Bajar of { huella : string; total : int }

val bajar : ultima:(string * int) option -> local:string option -> bajada
(** [local], la huella de lo que ya hay. *)

val reunir : huella:string -> total:int -> Yojson.Safe.t list -> (fichero list, int) result
(** Los ficheros de las filas de {!de_huella}, si están todos y casan con la
    huella; si no, cuántos llegaron. *)
