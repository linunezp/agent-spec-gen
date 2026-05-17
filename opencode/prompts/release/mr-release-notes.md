# Prompt: MR Release Notes

## Objetivo

Generar release notes claras y listas para MR/release.

## Inputs requeridos

- Lista de cambios (commits o diff)
- Tipo de cambio (feat/fix/refactor/docs/security/chore)
- Impacto para usuario/negocio
- Breaking changes (si aplica)

## Prompt

```text
Actua como release manager tecnico.

Cambios:
{{cambios}}

Tipo:
{{tipo}}

Impacto:
{{impacto}}

Breaking changes:
{{breaking_changes}}

Genera:
1) Release note corta (1-2 lineas)
2) Release note detallada (3-6 bullets)
3) Riesgo operacional
4) Plan de rollback resumido
5) Verificaciones post deploy
```

## Criterios de aceptacion

- Lenguaje entendible para negocio y tecnologia.
- Incluye impacto y rollback.
