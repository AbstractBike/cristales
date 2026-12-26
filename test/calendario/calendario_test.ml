(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(* Contra fechas conocidas y contra sí mismo en 600 años. *)

open Calendario

let () =
  for d = -100_000 to 120_000 do
    if dias (civil d) <> d then failwith (Printf.sprintf "día %d no vuelve igual" d)
  done;
  assert (civil 0 = (1970, 1, 1));
  assert (civil (-1) = (1969, 12, 31));
  assert (dias (2024, 2, 29) + 1 = dias (2024, 3, 1));
  let ms = 1791923826000 in
  assert (fecha ms = "2026-10-13");
  assert (minuto ms = "2026-10-13 20:37");
  assert (segundo ms = "2026-10-13 20:37:06");
  assert (iso ms = "2026-10-13T20:37:06Z");
  assert (ms_de_iso (iso ms) = Some ms);
  assert (ms_de_iso "2026-10-13T20:37:06.123Z" = Some ms);
  assert (ms_de_fecha "1970-01-02" = Some dia_ms);
  assert (ms_de_fecha "ayer" = None)
