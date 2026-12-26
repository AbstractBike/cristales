(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Pedirle un encargo a un modelo: Messages de Anthropic o Chat
    Completions de OpenAI, según el modelo. Cada petición lleva
    [x-forja-tarea] con el nombre del agente: si la URL es la de una forja,
    ella verá cada agente como una tarea, y cristalizará los que lo
    merezcan. *)

type destinos = {
  anthropic : Uri.t;  (** Raíz de la Messages API (o de la forja). *)
  openai : Uri.t option;  (** Raíz de un servidor Chat Completions (o de la forja). *)
  cabeceras_anthropic : (string * string) list;  (** La autenticación, tal cual. *)
  cabeceras_openai : (string * string) list;
}

val peticion :
  ?contexto:Agencia.Ejemplos.t -> Agencia.Agente.t -> Agencia.Modelo.t -> string -> string * Yojson.Safe.t
(** La ruta y el cuerpo. Con [contexto], sus {!Agencia.Ejemplos.turnos}
    (advertencias y ejemplos) van como turnos previos a la entrada, y el
    system son las instrucciones tal cual. En Messages, el system y el turno
    que acepta las advertencias van marcados con [cache_control]. Sin
    contexto (o vacío), la petición de siempre. *)

val leer : Agencia.Modelo.api -> Yojson.Safe.t -> (string * int * int, string) result
(** Texto, tokens de entrada (con los de la caché de prompts, leídos o
    escritos) y tokens de salida de una respuesta 200. *)

type llamada = { uri : Uri.t; cabeceras : (string * string) list; cuerpo : string }
(** Un POST por hacer. El [content-length] es del transporte. *)

type contestacion = {
  estado : int;
  fuente : string option;  (** La cabecera [x-forja-fuente], si vino. *)
  cuerpo : string;
}

val preparar :
  destinos -> ?contexto:Agencia.Ejemplos.t -> Agencia.Agente.t -> Agencia.Modelo.t -> string -> (llamada, string) result
(** Error si el modelo es de Chat Completions y no hay servidor. *)

val interpretar : Agencia.Modelo.api -> contestacion -> string * (string * int * int, string) result
(** La fuente y lo leído ({!leer}). Un 401, 403, 429 o 5xx es
    {!Agencia.sin_respuesta}: el modelo no llegó a ver el encargo. *)

val llamar :
  ahora:(unit -> float) ->
  enviar:(llamada -> contestacion) ->
  destinos ->
  ?archivo:Agencia.Archivo.t ->
  Agencia.Agente.t ->
  Agencia.Modelo.t ->
  string ->
  Agencia.respuesta
(** El encargo entero con el transporte que se le dé. Nunca lanza: un fallo
    (también una excepción de [enviar]) es [salida = Error]. Con [archivo],
    cada encargo lleva los ejemplos y advertencias del historial del agente
    ({!Agencia.Ejemplos.elegir}). *)
