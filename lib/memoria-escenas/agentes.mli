(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(** Los dos agentes de la agencia que usa la consolidación. Sus
    instrucciones son los prompts de [prompts/] (van dentro del binario):
    cambiarlos es otra versión del agente, y la agencia vuelve a aprender. *)

val escenas : escalera:Agencia.Modelo.t list -> Agencia.Agente.t
(** [memoria-escenas]: átomos → operaciones sobre escenas (JSON). *)

val persona : escalera:Agencia.Modelo.t list -> Agencia.Agente.t
(** [memoria-persona]: escenas cambiadas → [persona.md]. *)

val asegurar : Agencia.Archivo.t -> Agencia.Agente.t -> unit
(** Lo guarda en el archivo si no está, o si sus instrucciones, su
    escalera o su modelo por defecto han cambiado. *)

val validadores : (string * (string -> (unit, string) result)) list
(** Por agente, si la consolidación entiende una salida suya. *)
