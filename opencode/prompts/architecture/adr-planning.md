# Prompt: ADR Planning

## Objetivo

Definir una decision de arquitectura con alternativas, trade-offs y recomendacion final.

## Inputs requeridos

- Contexto de negocio
- Requisitos funcionales y no funcionales
- Restricciones (equipo, presupuesto, compliance, plazos)
- Stack actual

## Prompt

```text
Actua como arquitecto de software senior.

Contexto:
{{contexto}}

Requisitos:
{{requisitos}}

Restricciones:
{{restricciones}}

Stack actual:
{{stack_actual}}

Entregame un ADR con este formato:
1) Titulo de decision
2) Estado (propuesto/aceptado)
3) Contexto
4) Alternativas evaluadas (minimo 3)
5) Pros y contras por alternativa
6) Decision recomendada y por que
7) Riesgos y mitigaciones
8) Impacto en seguridad (OWASP) y operacion
9) Plan de implementacion por fases
10) Criterios de exito medibles
```

## Criterios de aceptacion

- Incluye al menos 3 alternativas reales.
- Justifica la opcion recomendada con trade-offs.
- Incluye riesgos y mitigaciones accionables.
