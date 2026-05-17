# Project Overview Template

> **Instruccion para agentes AI:** Usa esta plantilla como punto de entrada para entender un proyecto nuevo. Rellena con informacion de Jira, README, docs existentes o entrevistas. Es la primera plantilla que un agente debe leer al iniciar en un proyecto.

---

## 1. Ficha del Proyecto

| Campo | Valor |
|---|---|
| **Nombre** | |
| **Codigo / Key** | |
| **Cliente / Area** | |
| **Product Owner** | |
| **Tech Lead** | |
| **Repo URL** | |
| **Jira Project Key** | |
| **Jira Epic Principal** | |
| **Fecha Inicio** | |
| **Estado General** | `Kickoff / En Desarrollo / QA / Lanzado / Mantencion` |

---

## 2. Proposito (Elevator Pitch)

<!-- 2-3 frases: que hace, para quien, que problema resuelve -->

---

## 3. Stack Tecnologico (Resumen)

| Lenguaje | Framework | DB | Infra | CI/CD |
|---|---|---|---|---|
| | | | | |

---

## 4. Repositorios y Entornos

| Repositorio | Descripcion | Rama Principal | URL |
|---|---|---|---|
| | | `main` | |
| | | `develop` | |

| Entorno | URL | Estado |
|---|---|---|
| `dev` | | |
| `qa` | | |
| `staging` | | |
| `prod` | | |

---

## 5. Specs Vinculadas

| ID | Tipo | Titulo | Estado | Archivo |
|---|---|---|---|---|
| `SPEC-001` | Funcional | | | `opencode/specs/software/functional-spec.md` |
| `TECH-001` | Tecnica | | | `opencode/specs/software/technical-spec.md` |
| `API-001` | API | | | `opencode/specs/api/openapi-base.yaml` |
| `TEST-001` | Testing | | | `opencode/specs/testing/test-plan.md` |

---

## 6. Agentes Asignados

| Agente | Rol | Responsabilidades Clave |
|---|---|---|
| Rick Hunter | FullStack + DevSecOps | Setup de proyecto, seguridad, calidad |
| Alita | DevOps | GitLab, merges, releases, gates CI |
| QA | Calidad | Casos de prueba desde Jira |
| dev-automation | Desarrollo | Implementacion automatizada |
| tester | Testing | Ejecucion y diagnostico de pruebas |

---

## 7. Decisiones Clave (ADR)

| ADR | Fecha | Decision | Estado |
|---|---|---|---|
| | | | |

---

## 8. Riesgos Principales

| Riesgo | Impacto | Probabilidad | Mitigacion | Responsable |
|---|---|---|---|---|
| | | | | |

---

## 9. Hitos y Fechas Clave

| Hito | Fecha | Estado | Entregable |
|---|---|---|---|
| Kickoff | | ✅ | Project Overview |
| MVP | | | Funcionalidad core |
| QA | | | Casos de prueba ejecutados |
| Release | | | MR + Release Notes |
| Lanzamiento | | | Deploy a prod |

---

## 10. Notas para Agentes AI

<!-- Aqui el Tech Lead o PO puede dejar instrucciones especificas para los agentes -->
- **Convenciones de codigo:** 
- **Restricciones de seguridad:** 
- **Flujo de trabajo preferido:** 
- **Contacto de emergencia:** 

---

> **Para el agente:** Al completar, ejecuta `python3 ~/.config/opencode/scripts/state-manager.py <ruta> set-context --context "Proyecto <nombre>: stack <lenguaje>/<framework>" && python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-history --agent "rick-hunter" --action "project_overview" --summary "Project overview generado para <nombre>"`
