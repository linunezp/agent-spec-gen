# Prompt: OWASP Secure Review

## Objetivo

Revisar un cambio de codigo contra OWASP Top 10 y proponer remediaciones.

## Inputs requeridos

- Diff o archivos modificados
- Flujo funcional del cambio
- Contexto de autenticacion/autorizacion

## Prompt

```text
Actua como AppSec engineer.

Archivos/diff:
{{diff}}

Flujo funcional:
{{flujo}}

Contexto auth:
{{auth_context}}

Analiza contra OWASP Top 10 y entrega:
1) Hallazgos por severidad (Alta/Media/Baja)
2) Evidencia tecnica concreta
3) Riesgo de explotacion
4) Recomendacion de correccion con ejemplo
5) Checklist de verificacion posterior

Obligatorio revisar:
- validacion y sanitizacion de inputs
- control de acceso
- manejo de secretos
- logging seguro
- dependencias vulnerables
```

## Criterios de aceptacion

- Cada hallazgo trae accion correctiva.
- No hay recomendaciones ambiguas.
