(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** La lógica del proxy de la forja, sin transporte: una petición entra, una
    respuesta sale, y lo que toca el mundo (llamar al LLM, el reloj, el
    aviso) son los {!efectos} que pone quien la sirve.

    [POST /v1/messages] pasa por la forja, y [POST /v1/chat/completions]
    (la API de OpenAI) si hay [openai]; [/forja/…] es su introspección
    ({!Introspeccion}, para [forja-mcp]); [GET /metrics], sus métricas
    ({!Metricas}); lo demás se reenvía tal cual. Cada respuesta lleva
    [x-forja-fuente]: [cristal], [parcial] (el cristal dio unos campos y el
    LLM el resto), [liquido], [defecto] (un cristal mixto no supo y
    respondió el LLM) o [paso] (la petición no es una tarea cristalizable:
    varios turnos, herramientas, streaming…). *)

type peticion = {
  metodo : Http.Method.t;
  recurso : string;  (** Ruta y query, como llegan en la línea de petición. *)
  cabeceras : Http.Header.t;
  cuerpo : string;
}

type respuesta = { estado : Http.Status.t; cabeceras : Http.Header.t; cuerpo : string }

type efectos = {
  llamar : Http.Method.t -> Uri.t -> cabeceras:Http.Header.t -> string -> respuesta;
      (** Una petición HTTP con ese cuerpo; lanza si no hay conexión. Las
          cabeceras llegan sin [content-length]: es del transporte. *)
  a_la_vez : (unit -> respuesta) -> (unit -> respuesta) -> respuesta * respuesta;
      (** Las dos llamadas de un contraste. En paralelo o en serie
          ([fun f g -> let a = f () in (a, g ())]), da lo mismo. *)
  ahora : unit -> float;  (** Segundos, para medir. *)
  avisar : string -> unit;  (** Una línea de log. *)
}

type registro
(** Las métricas y los avisos ya dados. Uno por proceso, aunque sirva
    varias pasarelas. *)

val registro : unit -> registro

type t = {
  efectos : efectos;
  registro : registro;
  upstream : Uri.t;  (** Raíz de la API real, p. ej. [https://api.anthropic.com]. *)
  openai : Uri.t option;
      (** Raíz de un servidor Chat Completions (llama-server…): con él,
          [POST /v1/chat/completions] también pasa por la forja. *)
  forja : Forja.t;
  madura : Forja.Tarea.t -> Forja.Madurez.informe -> unit;
      (** Se llama una vez cuando una tarea madura. *)
}

val atender : t -> peticion -> respuesta
(** Lanza lo que lance [llamar]; {!fallo} lo convierte en respuesta. *)

val fallo : exn -> respuesta
(** Un 502 con el error en el formato de la Messages API. *)
