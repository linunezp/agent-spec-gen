# Engineering Playbook v1

## 1) Fase de definicion (antes de construir)

Aqui se definen lenguajes y estructura del proyecto.

- Entradas: requerimientos funcionales y no funcionales.
- Decisiones: stack, patrones de arquitectura, convenciones, estrategia de testing, seguridad base.
- Salida obligatoria: ADRs aprobados + estructura inicial del repositorio.

## 2) PromptOps

- Ubicacion oficial: `opencode/prompts/`.
- Cada prompt incluye: objetivo, inputs, salida esperada, criterios de aceptacion.
- Todo cambio de prompt va por PR con doble revision (tecnica y seguridad/calidad).

## 3) DocsOps

- Fuente de verdad: Markdown versionado en Git.
- `README.md` debe mantenerse actualizado por cada cambio relevante.
- Documentos extensos van en `docs/`.

## 4) ReleaseOps

- Cada MR debe incluir release note en su descripcion.
- Formato base: `.github/pull_request_template.md`.
- CI valida presencia de seccion `Release Note`.

## 5) Calidad y seguridad

- Minimo por MR:
  - tests unitarios para cambios logicos
  - checklist OWASP aplicado
  - analisis estatico sin hallazgos criticos
- Recomendado v1.1:
  - SonarQube/SonarCloud con quality gate bloqueante

## 6) Publicacion a Confluence

- Opcion A: importacion manual de Markdown.
- Opcion B: sincronizacion automatica con `scripts/publish-confluence.sh` y workflow dedicado.
- Requisito: credenciales via secretos del repositorio, nunca en codigo.
