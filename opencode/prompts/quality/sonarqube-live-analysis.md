# Prompt: SonarQube Live Analysis

## Objetivo

Traducir findings de SonarQube/SonarLint en acciones priorizadas de mejora.

## Inputs requeridos

- Lista de issues (bug, vulnerability, code smell)
- Metricas (coverage, duplicacion, maintainability)
- Quality gate actual

## Prompt

```text
Actua como quality engineer.

Issues Sonar:
{{issues}}

Metricas:
{{metricas}}

Quality gate:
{{quality_gate}}

Entrega:
1) Priorizacion de hallazgos (P1/P2/P3)
2) Plan de remediacion por impacto/esfuerzo
3) Quick wins (< 1 dia)
4) Riesgos de no corregir
5) Definicion de quality gate objetivo
6) Criterio de salida para liberar a produccion
```

## Criterios de aceptacion

- Priorizacion clara y accionable.
- Incluye criterio objetivo para pasar gate.
