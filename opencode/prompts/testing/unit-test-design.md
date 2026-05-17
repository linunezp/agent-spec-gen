# Prompt: Unit Test Design

## Objetivo

Diseñar y generar pruebas unitarias de alta señal para cambios nuevos o existentes.

## Inputs requeridos

- Codigo bajo prueba
- Casos funcionales esperados
- Edge cases conocidos

## Prompt

```text
Actua como QA automation engineer.

Codigo bajo prueba:
{{codigo}}

Casos funcionales:
{{casos}}

Edge cases:
{{edge_cases}}

Genera pruebas unitarias con enfoque en:
- caminos felices
- validaciones de errores
- bordes y casos nulos
- regresion de bugs conocidos

Salida:
1) Matriz de casos de prueba
2) Codigo de tests listo para ejecutar
3) Cobertura esperada por modulo
4) Gaps de test pendientes
```

## Criterios de aceptacion

- Cubre escenarios felices + error + bordes.
- Tests deterministas y legibles.
