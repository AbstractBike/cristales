# El nucleador

> El agente que hace crecer la vitrina: una tarea madura por pasada.

Una vez al día, el servicio `nucleador` de nixos-config
(`modules/services/nucleador.nix`, en a1) pone el workbench
`/logical-node/workbench/cristales--nucleador` sobre `origin/main`, baja de la
forja a `/var/lib/nucleador/horno/` la ficha de cada tarea madura con sus 500
últimas muestras, y las muestras en el `.jsonl` de `medir` (por MCP no caben:
forja-mcp corta a los 5 s, y la semilla entera de memoria-escenas son 237 MB) y lanza `claude -p` con
[`prompts/nucleador.md`](../prompts/nucleador.md). El agente elige la tarea
madura que más tráfico ahorra, juzga si tiene un método, la nuclea (o sube de
versión su cristal con los campos maduros que aún no da), la mide contra la
cantera, la registra en la vitrina y commitea.

El servicio no se fía del agente: compila el paquete entero (`nix build`, con
la red de todos los cristales) y solo si compila sube la rama a `main` en
fast-forward. Si no, la deja en `nucleador/<fecha>` para que se mire.

Si lo subido toca la vitrina (un cristal nuevo o una versión), el servicio
lo lleva también a la forja: pone el input `cristales` de nixos-config en
`main`, sube el lock a master y despliega a2 en ventana (:20-:50 UTC, nunca
de 21:00 a 00:15 ni del miércoles 21Z al jueves 01Z). Solo si master no
lleva más cambios para a2 que nadie haya desplegado: si los lleva, el lock
queda subido y el aviso pide un despliegue a mano. Al acabar comprueba que la
forja sirve cada tarea registrada en la vitrina.

Cada pasada deja una fila aquí, también las que no nuclean nada: así la
siguiente no vuelve sobre una tarea rechazada mientras no haya más muestras.

## Pasadas

| Fecha | Tarea | Resultado | Campos (coincidencia) | Motivo |
|---|---|---|---|---|
| 2026-10-17 | t-a9fd1c2e9324 (oferta-trabajo, 5.566 muestras) | rechazada | — | Recristalización con los dos campos maduros que v2 no da, `companySize` y `languages`: ninguno tiene método. `companySize` gemma lo saca de lo que sabe de la empresa (Vattenfall, Zalando: «large» sin que la oferta lo diga); `languages` lo deduce del idioma de la oferta y lo nombra a su manera («Deutsch»/«German»), también en 146 ofertas sin ninguna palabra de idioma (medida de la semilla v2, 1.865 muestras). Sin muestras nuevas: `forja_tarea`, `forja_semilla` y `forja_nucleacion` dieron timeout, y el SQL directo a la cantera necesita una aprobación que en una pasada desatendida nadie da. Las demás: t-3df20b85d1d5 y t-cab6e50313a9 ya dan todos sus campos maduros; t-9cc62663051b (`tier`) es un juicio de encaje candidato-oferta, y el `score` de la entrada no lo decide (0,55 → TIER3, 0,53 → TIER2); memoria-escenas (`persona`) es casi siempre `""`, y la señal juzga si unos átomos cambian cómo se trabaja con el usuario: una constante que la entrada no sostiene. |
| 2026-10-17 | — | nada | — | Nada que nuclear. Maduras las mismas cinco que en la pasada anterior y con las mismas muestras: t-a9fd1c2e9324 (5.566), t-9cc62663051b (652) y memoria-escenas (4.163) se descartaron hoy y no han crecido un 50 %; t-3df20b85d1d5 y t-cab6e50313a9 ya dan con su cristal (ficha-empresa, oferta-trabajo) todos sus campos maduros. |
| 2026-10-18 | — | nada | — | Nada que nuclear. Maduras las mismas cinco: t-a9fd1c2e9324 (5.604, +0,7 %), t-9cc62663051b (652, +0 %) y memoria-escenas (4.165, +0,05 %) se rechazaron el 2026-10-17 y no han crecido un 50 %; t-3df20b85d1d5 y t-cab6e50313a9 piden los mismos campos maduros, que ya dan ficha-empresa y oferta-trabajo. |
| 2026-10-19 | — | nada | — | Nada que nuclear. Maduras tres: t-a9fd1c2e9324 (6.386, +14,7 % desde el rechazo del 2026-10-17 con 5.566) pide los mismos campos maduros, y los dos que oferta-trabajo no da (`companySize`, `languages`) siguen descartados; t-3df20b85d1d5 (241) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. t-9cc62663051b y memoria-escenas ya no salen en `forja_tareas`. |
| 2026-10-20 | — | nada | — | Nada que nuclear. Maduras las cinco: t-a9fd1c2e9324 (7.410, +33,1 % desde el rechazo del 2026-10-17 con 5.566) pide los mismos campos maduros; oferta-trabajo da todos menos `companySize` y `languages`, que siguen descartados. t-9cc62663051b (789, +21,0 % sobre 652) y memoria-escenas (4.185, +0,5 % sobre 4.163) vuelven a salir maduras, pero se rechazaron el 2026-10-17 y no han crecido un 50 %. t-3df20b85d1d5 (327) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. |
| 2026-10-21 | t-a9fd1c2e9324 (oferta-trabajo, 8.578 muestras) | rechazada | — | Vuelve a contar: +54,1 % desde el rechazo del 2026-10-17 (5.566). oferta-trabajo v3 ya da todos los campos maduros menos `companySize`, y sigue sin método. En las 500 muestras del horno el LLM da tamaño en 203 y solo 29 dicen cuánta gente son: el resto lo saca de lo que sabe de la empresa. Ni con la plantilla delante sigue un umbral: 45 Mitarbeitende → large y 8 → medium; 400 → large y 450 → medium; 850 → enterprise y «über 800» → large; 16.000 → large y 12.000 → enterprise; 50 employees → small y 50 Mitarbeitende → medium. Las demás: t-9cc62663051b (892, +36,8 % sobre 652) y memoria-escenas (4.204, +1,0 % sobre 4.163), rechazadas el 2026-10-17 sin el 50 % más; t-3df20b85d1d5 (347) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. |
| 2026-10-21 | t-9cc62663051b (ranking de encaje, 1.015 muestras) | rechazada | — | A mano, fuera de la pasada diaria: vuelve a contar (+55,7 % sobre 652 del rechazo del 2026-10-17). `tier` es un juicio de encaje candidato-oferta («whether the candidate would realistically get an interview»), no un método. En las 500 muestras del horno, el `Score:` determinista de la entrada no lo decide: entre 0,60 y 0,65 hay 174 TIER3, 104 TIER2 y 2 TIER1; entre 0,45 y 0,50, 32 TIER3 y 8 TIER2. La constante TIER3 acierta 338 de 500 (67,6 %). Las demás, como en la pasada de esta mañana: t-a9fd1c2e9324 (`companySize`, rechazada hoy), memoria-escenas (4.207, +1,0 %), t-3df20b85d1d5 y t-cab6e50313a9 (cubiertas por ficha-empresa y oferta-trabajo). |
| 2026-10-22 | — | nada | — | Nada que nuclear. Maduras las cinco: t-a9fd1c2e9324 (9.671, +12,7 % desde el rechazo del 2026-10-21 con 8.578) pide los mismos campos maduros; oferta-trabajo da todos menos `companySize`, descartado. t-9cc62663051b (1.015, +0 % sobre el rechazo del 2026-10-21) y memoria-escenas (4.226, +1,5 % sobre 4.163), rechazadas sin el 50 % más. t-3df20b85d1d5 (372) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. |
| 2026-10-23 | — | nada | — | Nada que nuclear. Maduras las cinco: t-a9fd1c2e9324 (10.689, +24,6 % desde el rechazo del 2026-10-21 con 8.578) pide los mismos campos maduros; oferta-trabajo da todos menos `companySize`, descartado. t-9cc62663051b (1.135, +11,8 % sobre 1.015 del rechazo del 2026-10-21) y memoria-escenas (4.237, +1,8 % sobre 4.163), rechazadas sin el 50 % más. t-3df20b85d1d5 (395) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. |
| 2026-10-24 | — | nada | — | Nada que nuclear. Maduras cuatro: t-a9fd1c2e9324 (11.655, +35,9 % desde el rechazo del 2026-10-21 con 8.578) pide los mismos campos maduros; oferta-trabajo da todos menos `companySize`, descartado. t-9cc62663051b (1.251, +23,3 % sobre 1.015 del rechazo del 2026-10-21), rechazada sin el 50 % más. t-3df20b85d1d5 (412) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. memoria-escenas ya no sale madura. |
| 2026-10-25 | — | nada | — | Nada que nuclear. Maduras las mismas cuatro: t-a9fd1c2e9324 (12.202, +42,2 % desde el rechazo del 2026-10-21 con 8.578) pide los mismos campos maduros; oferta-trabajo da todos menos `companySize`, descartado. t-9cc62663051b (1.251, +23,3 % sobre 1.015 del rechazo del 2026-10-21, sin muestras nuevas desde ayer), rechazada sin el 50 % más. t-3df20b85d1d5 (412) y t-cab6e50313a9 (58) piden campos maduros que ya dan ficha-empresa y oferta-trabajo. |
| 2026-10-26 | — | nada | — | Nada que nuclear: `forja_tareas` no da ninguna madura. Los recuentos han caído de golpe respecto a ayer (t-a9fd1c2e9324 232 sobre 12.202, t-cab6e50313a9 6 sobre 58, t-3df20b85d1d5 y t-9cc62663051b 0 sobre 412 y 1.251, ninguna con contrastes): la cantera parece vaciada o reiniciada (no verificado). |
| 2026-10-27 | — | nada | — | Nada que nuclear. Solo sale madura t-9cc62663051b (`tier`, 103 muestras, 10 contrastes), rechazada el 2026-10-21 con 1.015: hace 6 días y sin el 50 % más (la cantera sigue por debajo de lo que tenía antes de la caída del 2026-10-26). Ninguna otra madura: t-a9fd1c2e9324 (1.111), t-3df20b85d1d5 (93) y t-cab6e50313a9 (6), sin campos maduros. |
| 2026-10-28 | — | nada | — | Nada que nuclear. Maduras dos: t-3df20b85d1d5 (526) pide `hqCountry`, `hqCountryEn`, `remotePolicy`, `sizeBucket` y `website`, que ya da ficha-empresa; t-9cc62663051b (`tier`, 1.354, +33,4 % sobre 1.015 del rechazo del 2026-10-21), rechazada hace 7 días sin el 50 % más. |
| 2026-10-29 | — | nada | — | Nada que nuclear. Maduras tres: t-3df20b85d1d5 (553) pide `hqCountry`, `hqCountryEn`, `remotePolicy`, `sizeBucket` y `website`, que ya da ficha-empresa; t-9cc62663051b (`tier`, 1.354, +33,4 % sobre 1.015 del rechazo del 2026-10-21), rechazada hace 8 días sin el 50 % más; memoria-escenas (`persona`, 27 muestras, 2 contrastes) vuelve a salir madura, pero se rechazó el 2026-10-17 (hace 12 días) con 4.163 y no ha crecido. |
| 2026-10-30 | — | nada | — | Nada que nuclear. Maduras las mismas tres: t-3df20b85d1d5 (573) pide `hqCountry`, `hqCountryEn`, `remotePolicy`, `sizeBucket` y `website`, que ya da ficha-empresa; t-9cc62663051b (`tier`, 1.354, +33,4 % sobre 1.015 del rechazo del 2026-10-21), rechazada hace 9 días sin el 50 % más; memoria-escenas (`persona`, 36 muestras, 3 contrastes), rechazada el 2026-10-17 (hace 13 días) con 4.163 y no ha crecido. |
