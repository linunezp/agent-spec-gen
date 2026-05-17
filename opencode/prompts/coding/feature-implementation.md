# Prompt: Feature Implementation

## Objetivo

Implementar una funcionalidad siguiendo convenciones del proyecto, con tests y enfoque seguro.

## Inputs requeridos

- Historia/ticket
- Criterios de aceptacion
- Archivos o modulos objetivo
- Restricciones tecnicas

## Prompt

```text
Actua como engineer senior.

Ticket:
{{ticket}}

Criterios de aceptacion:
{{criterios}}

Archivos/modulos:
{{modulos}}

Restricciones:
{{restricciones}}

Instrucciones:
- Implementa la solucion minima robusta.
- Respeta convenciones del repositorio.
- Agrega/actualiza pruebas unitarias.
- Aplica controles de seguridad OWASP relevantes.
- No introduzcas breaking changes sin avisar.

Entrega:
1) Resumen tecnico de cambios
2) Lista de archivos tocados
3) Tests agregados/actualizados
4) Riesgos y mitigaciones
5) Release note sugerida (2-4 lineas)
```

## Criterios de aceptacion

- Cumple criterios del ticket.
- Incluye pruebas.
- Incluye release note.
