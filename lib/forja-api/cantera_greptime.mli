(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Cantera en GreptimeDB.

    Escribe con el pipeline [greptime_identity] (JSON tal cual, sin escapar
    SQL) en una tabla append-only y lee por la API SQL por HTTP. *)

type post = Greptime.post
(** Hace un POST con ese [Content-Type] y devuelve estado y cuerpo. *)

val crear : post:post -> avisar:(string -> unit) -> url:Uri.t -> ?db:string -> ?tabla:string -> unit -> Forja.Cantera.t
(** [url] es la raíz HTTP de GreptimeDB (puerto 4000). [db] por defecto
    [public] (se crea al arrancar si no existe), [tabla] por defecto
    [forja_cantera].

    Si GreptimeDB no responde, [registrar] lo cuenta por [avisar] y sigue: la
    respuesta al cliente no depende de la cantera. [muestras] devuelve lo
    que pueda leer (nada si la tabla aún no existe). *)

val filas : Yojson.Safe.t -> Forja.Cantera.muestra list
(** Interpreta la respuesta de la consulta de [muestras]. Expuesta para
    probarla sin GreptimeDB. *)
