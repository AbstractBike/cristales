(lang dune 3.21)
(name cristales)
(version 0.1.0)
(generate_opam_files true)

(source (github AbstractBike/cristales))
(authors "Silvio Macías Sánchez")
(maintainers "Silvio Macías Sánchez <info@abstractarchitectures.ltd>")
; La del catálogo y los binarios; el núcleo lleva la suya (lib/LICENSE).
(license LicenseRef-All-Rights-Reserved)

; Toda la lógica, sin red, disco, reloj ni proceso: quien la usa pone los
; efectos como funciones. Sus dependencias son puras a propósito; si una
; librería de lib/ necesita Eio, Unix o cohttp, no es de aquí.
(package
 (name cristales-nucleo)
 (license "LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception")
 (synopsis "Cristalizar pipelines de IA: el núcleo, sin efectos")
 (description
  "La lógica de cristales como librerías puras: etapas líquida, sombra, mixta y cristalina; la forja (tareas, madurez, semillas y la pasarela de las APIs de Anthropic y OpenAI); la agencia (qué modelo hace bien cada encargo por menos); y la memoria de sesiones por capas. La red, el disco y el reloj los pone quien la usa.")
 (depends
  (ocaml (>= 5.1))
  (http (>= 6.0))
  (re (>= 1.10))
  (uri (>= 4.2))
  (yojson (>= 2.0))))

(package
 (name cristales-catalogo)
 (synopsis "Los cristales: funciones deterministas nucleadas con un LLM")
 (description
  "Fechas en español, hardware (gráficas, SSD, memoria, televisores, impresoras 3D) en anuncios y noticias, ofertas de trabajo y fichas de empresa. Puros: texto a JSON, con un defecto explícito cuando no saben.")
 (depends
  (ocaml (>= 5.1))
  (cristales-nucleo (= :version))
  (yojson (>= 2.0))))

(package
 (name cristales)
 (synopsis "La forja, la agencia y la memoria: adaptadores y binarios")
 (description
  "Los adaptadores de cristales-nucleo sobre Eio, cohttp, TLS y el disco, y los binarios: la forja (proxy de LLM que cristaliza las tareas que atiende), los servidores MCP, el shim de Claude Code y la tubería de la memoria.")
 (depends
  (ocaml (>= 5.1))
  (cristales-nucleo (= :version))
  (cristales-catalogo (= :version))
  (ca-certs (>= 1.0))
  (cohttp-eio (>= 6.0))
  domain-name
  (eio (>= 1.0))
  (eio_main (>= 1.0))
  (http (>= 6.0))
  (ipaddr (>= 5.0))
  (mirage-crypto-rng (>= 1.0))
  (tls (>= 1.0))
  (tls-eio (>= 1.0))
  (uri (>= 4.2))
  (yojson (>= 2.0))))
