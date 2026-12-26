(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** La destilación de una sesión, lote a lote: extraer (memoria-atomos),
    buscar candidatos, juzgar (memoria-dedup), escribir y avanzar el
    cursor. Los efectos se inyectan: la agencia, GreptimeDB y el log los
    pone [bin/memoria-destila]; las pruebas, falsos.

    Garantías:
    - el cursor solo avanza cuando el lote está escrito; si el cursor falla
      después, la pasada siguiente ve el lote ya escrito ({!efectos.escrito})
      y solo guarda el cursor: ni se repite el encargo ni se duplica nada;
    - si un modelo no responde o GreptimeDB falla, [Error]: la pasada se
      para y nada se da por hecho;
    - si el extractor devuelve basura, el encargo se juzga [mal] y se
      reintenta una vez con el siguiente modelo más capaz de la escalera. Si
      vuelve a fallar, el cursor NO avanza: se cuenta el fallo en el cursor
      y la sesión se deja para la siguiente pasada. Solo tras
      {!max_fallos} pasadas seguidas ilegibles se salta el lote (y se
      avisa): un fallo pasajero (un modelo caído, una exploración mala de la
      agencia) se recupera solo, y un lote envenenado no atasca la sesión
      para siempre;
    - si el juez devuelve basura, se juzga [mal] y se guarda todo;
    - lo que se entiende (extracción o juicio) se juzga [bien]. *)

type efectos = {
  encargar : Agencia.Agente.t -> ?modelo:Agencia.Modelo.t -> string -> Agencia.Encargo.t;
      (** Un encargo de la agencia, registrado en su archivo. *)
  juzgar : Agencia.Encargo.t -> Agencia.veredicto -> string -> unit;
      (** Con la nota. Lo que la pasada acepta se juzga [Bien] y lo que no
          entiende [Mal]: sin los [Bien], unos pocos fallos de parseo
          descartaban modelos que acertaban el 99 % y la agencia subía a
          Opus (2026-10-16). *)
  candidatos : Atomo.nuevo -> (Atomo.t list, string) result;
  escrito : sesion:string -> hasta:int -> (bool, string) result;
      (** Si el lote que acaba en [hasta] ya escribió sus filas. *)
  escribir : hasta:int -> Atomo.t list -> (unit, string) result;
  guardar_cursor : sesion:string -> Lote.cursor -> (unit, string) result;
  avisar : string -> unit;
}

type agentes = { atomos : Agencia.Agente.t; dedup : Agencia.Agente.t }

val max_fallos : int
(** 3 pasadas. *)

type informe = {
  sesion : string;
  lote : Lote.t;
  encargos : Agencia.Encargo.t list;  (** Los de este lote, en orden. *)
  escenas : string list;
  extraidos : Atomo.nuevo list;
  descartados : (string * string) list;
  decisiones : (Dedup.caso * Dedup.decision) list;
  filas : Atomo.t list;  (** Lo escrito en [memoria_l1]. *)
}

type paso =
  | Destilado of informe
  | Recuperado  (** Ya estaba escrito: solo se guardó el cursor. *)
  | Ilegible of { fallos : int; saltado : bool }
      (** El extractor no dio JSON ni al reintentar; [saltado] tras
          {!max_fallos}. *)

val lote :
  efectos -> agentes -> sesion:string -> cursor:Lote.cursor option -> Lote.t -> (paso, string) result
(** Un lote entero, cursor incluido, con el cursor de antes del lote. *)

type resumen = {
  informes : informe list;
  recuperados : int;
  ilegibles : int;  (** Lotes que se quedaron sin avanzar por ilegibles. *)
  saltados : int;
  error : string option;  (** Por qué se paró, si fue por un error. *)
}

val avanzo : resumen -> bool
(** Si algún lote movió el cursor. *)

val sesion :
  efectos -> agentes -> ?limite:int -> sesion:string -> cursor:Lote.cursor option -> Atomo.mensaje list -> resumen
(** Lotes hasta acabar la sesión, hacer [limite], dar con un lote ilegible
    o con un error, con los mensajes que da {!Almacen.mensajes}. *)

(** {1 Una pasada} *)

type total = {
  lotes : int;
  avanzaron : int;  (** Sesiones en las que algún lote movió el cursor. *)
  ilegibles : int;
  saltados : int;
  parada : string option;  (** Por qué se paró antes de acabar, si se paró. *)
}

val pasada :
  efectos ->
  agentes ->
  ?limite:int ->
  mensajes:(sesion:string -> cursor:int option -> (Atomo.mensaje list, string) result) ->
  cursores:(string * Lote.cursor) list ->
  al_informe:(informe -> unit) ->
  string list ->
  total
(** Esas sesiones, en orden, hasta [limite] lotes entre todas. Un error (de
    [mensajes] o de una sesión) la para. *)

val fallida : total -> bool
(** Se paró, o hubo lotes ilegibles y ninguna sesión avanzó. *)

val desde_ms : ahora:int -> string -> int option
(** [30d] (hace 30 días) o [2026-09-15], en ms. *)

val describir : informe -> string
(** Lo hecho en un lote, en texto, para el log. *)
