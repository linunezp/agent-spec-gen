# OpenCode Prompt Pack v1

Este directorio contiene prompts y plantillas base para estandarizar desarrollo de software en el equipo.

## Principios

- Un prompt por objetivo claro.
- Entradas requeridas explicitas.
- Salida estructurada y verificable.
- Guardrails de seguridad (OWASP) por defecto.
- Criterios de aceptacion y Definition of Done en cada entrega.

## Como usar

1. Elige un prompt segun el tipo de trabajo (`architecture`, `coding`, `testing`, `security`, `quality`, `release`).
2. Completa el bloque de contexto del prompt.
3. Ejecuta el prompt en OpenCode.
4. Valida salida contra `checklists/definition-of-done.md`.
5. Adjunta resultado en la descripcion del MR.

## Agentes

- `agents/rick-hunter.md`: perfil Senior FullStack + DevSecOps que ejecuta el pack al crear proyectos nuevos.

## Versionado

- Version actual: `v1`
- Cambios deben entrar por PR.
- Requiere revision tecnica + revision de seguridad/calidad.
