(* © 2026 Silvio Macías Sánchez.
   SPDX-License-Identifier: LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception *)

(* Días desde 1970-01-01 a fecha civil y al revés (Howard Hinnant,
   civil_from_days y days_from_civil). *)
let civil dias =
  let z = dias + 719468 in
  let era = (if z >= 0 then z else z - 146096) / 146097 in
  let doe = z - (era * 146097) in
  let yoe = (doe - (doe / 1460) + (doe / 36524) - (doe / 146096)) / 365 in
  let y = yoe + (era * 400) in
  let doy = doe - ((365 * yoe) + (yoe / 4) - (yoe / 100)) in
  let mp = ((5 * doy) + 2) / 153 in
  let d = doy - (((153 * mp) + 2) / 5) + 1 in
  let m = if mp < 10 then mp + 3 else mp - 9 in
  ((if m <= 2 then y + 1 else y), m, d)

let dias (y, m, d) =
  let y = if m <= 2 then y - 1 else y in
  let era = (if y >= 0 then y else y - 399) / 400 in
  let yoe = y - (era * 400) in
  let mp = (m + 9) mod 12 in
  let doy = (((153 * mp) + 2) / 5) + d - 1 in
  let doe = (yoe * 365) + (yoe / 4) - (yoe / 100) + doy in
  (era * 146097) + doe - 719468

let dia_ms = 86_400_000

let partes ms =
  let n = if ms >= 0 then ms / dia_ms else ((ms + 1) / dia_ms) - 1 in
  let s = (ms - (n * dia_ms)) / 1000 in
  (civil n, (s / 3600, s / 60 mod 60, s mod 60))

let fecha ms =
  let (y, m, d), _ = partes ms in
  Printf.sprintf "%04d-%02d-%02d" y m d

let minuto ms =
  let _, (h, mi, _) = partes ms in
  Printf.sprintf "%s %02d:%02d" (fecha ms) h mi

let segundo ms =
  let _, (_, _, s) = partes ms in
  Printf.sprintf "%s:%02d" (minuto ms) s

let iso ms =
  let _, (h, mi, s) = partes ms in
  Printf.sprintf "%sT%02d:%02d:%02dZ" (fecha ms) h mi s

let ms_de_fecha s =
  try
    Scanf.sscanf s "%4d-%2d-%2d%!" (fun y m d ->
        if m < 1 || m > 12 || d < 1 || d > 31 then None else Some (dias (y, m, d) * dia_ms))
  with _ -> None

let ms_de_iso s =
  try
    Scanf.sscanf s "%d-%d-%dT%d:%d:%d" (fun y m d h mi s ->
        Some ((dias (y, m, d) * dia_ms) + ((((h * 60) + mi) * 60) + s) * 1000))
  with _ -> None
