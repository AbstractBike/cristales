# cristales-nucleo

Cristalizar una pipeline de IA es pedirle al LLM el método, no el resultado:
una función determinista que contesta sola y dice cuándo no sabe.

Esta librería OCaml es toda la lógica de ese proceso, sin efectos. La red, el
disco y el reloj son funciones que pone quien la usa.

- **Cristales**: etapas líquida, sombra, mixta y cristalina, y su registro.
- **Forja**: descubre qué tareas de un LLM ya se pueden cristalizar, y las
  atiende (Messages API de Anthropic, Chat Completions de OpenAI, MCP).
- **Agencia**: qué modelo hace bien cada encargo por menos.
- **Memoria**: sesiones de Claude Code destiladas por capas.

```lisp
(libraries cristales-nucleo.cristal cristales-nucleo.forja)
```

La documentación se genera con `dune build @doc`; la portada es
`lib/index.mld`.

## Licencia

© 2026 Silvio Macías Sánchez. LGPL-2.1-or-later con la excepción de enlazado
de OCaml: se puede enlazar en programas con cualquier licencia, y los cambios a
la propia librería se comparten. Ver `LICENSE`.
