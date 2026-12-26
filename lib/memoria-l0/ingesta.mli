(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Una pasada de ingesta: recorre los transcripts de una {!fuente}, lee de cada uno lo
    nuevo desde el {!Cursor}, lo pasa por {!Transcript} y entrega los
    mensajes por lotes a [escribir]. El cursor de un fichero solo avanza si
    todos sus lotes se escribieron. Sin [escribir] (modo seco) no escribe
    nada ni toca el cursor: solo cuenta. *)

type estadisticas = {
  mutable ficheros : int;  (** Con algo nuevo que leer. *)
  mutable bytes : int;
  mutable lineas : int;
  mutable mensajes : int;
  mutable usuario : int;
  mutable asistente : int;
  mutable de_subagentes : int;
  mutable truncados : int;
  mutable fallidos : int;  (** Ficheros con algún lote que no se escribió. *)
  redacciones : (Redaccion.tipo, int) Hashtbl.t;
  mensajes_redactados : int ref;
}

type fuente = {
  ficheros : unit -> string list;  (** Los transcripts, en orden. *)
  lineas : string -> int -> (string list * int, string) result;
      (** Las líneas completas de un fichero desde ese desplazamiento y el
          desplazamiento tras la última ({!completas}). *)
}
(** De dónde salen los transcripts. *)

val inicio : tam:int -> int -> int
(** Desde dónde leer un fichero de ese tamaño: si es más corto que el
    desplazamiento (se reescribió), desde 0. *)

val completas : desde:int -> string -> string list * int
(** Las líneas completas de un trozo leído en [desde] y el desplazamiento
    tras la última; una línea a medio escribir se deja para la próxima. *)

val pasar :
  fuente:fuente ->
  avisar:(string -> unit) ->
  cursor:Cursor.t ->
  ?escribir:(Transcript.mensaje list -> (unit, string) result) ->
  ?al_fichero:(string -> unit) ->
  ?al_redactar:(string -> Redaccion.tipo -> antes:string -> string -> unit) ->
  ?al_mensaje:(string -> Transcript.mensaje -> unit) ->
  unit ->
  estadisticas
(** [avisar] recibe cada fichero que no se pudo leer o escribir;
    [al_fichero] se llama tras cada fichero cuyo cursor avanzó (para
    guardarlo); [al_redactar], con cada redacción y su fichero
    ({!Redaccion.redactar}); [al_mensaje], con cada mensaje tal como iría
    a L0 y su fichero. *)

val informe : estadisticas -> string
(** Las cifras, en texto, una por línea. *)
