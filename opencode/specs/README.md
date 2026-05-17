# Agent Spec Kit v1

> **Para agentes AI:** Este es tu catalogo de plantillas de especificacion. Cada template esta disenado para ser rellenado, encadenado y consumido por agentes. Lee este indice primero para entender el flujo de spec y elegir la plantilla correcta.

---

## Regla Fundamental: UUID para Frontend, PK para Relaciones Internas

> **OBLIGATORIO en todos los proyectos.** Si se viola esta regla, el MR se rechaza automaticamente.

| Contexto | Identificador | Justificacion |
|---|---|---|
| **Frontend (API responses, DTOs, URLs)** | `UUID v4` | Seguridad: no expone PK. No predecible. Portable. |
| **Relaciones internas (FKs entre tablas)** | `BIGINT` / `BIGSERIAL` (PK numerica) | Performance de joins. |
| **API Paths** | `/resource/{uuid}` | Nunca `/resource/{id}`. |
| **Cache Keys** | `resource:{uuid}` | Idempotente y portable. |

> Ver implementacion detallada en `databases/postgresql.md`, `databases/sql-server.md`, `databases/mongodb.md`.

---

## Flujo de Spec para Agentes

```
Project Overview (project-overview.md) ──────────────────────────────────┐
    │                                                                     │
    ├─► Functional Spec (functional-spec.md)                              │
    │       │                                                             │
    │       ├─► API Design Spec (api-design-spec.md)                      │
    │       │       └─► OpenAPI YAML (openapi-base.yaml)                 │
    │       │                                                             │
    │       └─► Technical Spec (technical-spec.md)                        │
    │               │                                                     │
    │               ├─► Language Profile (languages/*.md)                │
    │               ├─► Database Profile (databases/*.md)                │
    │               └─► Integration Spec (integration-spec.md)           │
    │                                                                     │
    ├─► Test Plan (test-plan.md)                                         │
    │       └─► Test Cases (test-case.md)                                │
    │                                                                     │
    └─► Frontend Methodology (frontend/atomic-design.md) ◄───────────────┘
```

---

## Catalogo de Plantillas

### Software Specs (`software/`)

| Plantilla | Archivo | Proposito | Consumido por |
|---|---|---|---|
| **Project Overview** | `project-overview.md` | Ficha inicial del proyecto. Stack, entornos, agentes asignados, hitos. | Todos los agentes al iniciar |
| **Functional Spec** | `functional-spec.md` | Requisitos funcionales, historias de usuario, reglas de negocio, flujos, UX. | Rick Hunter, QA, dev-automation |
| **Technical Spec** | `technical-spec.md` | Stack, arquitectura, modelo de datos, seguridad, infraestructura, CI/CD. | Rick Hunter, dev-automation, Alita |

### API Specs (`api/`)

| Plantilla | Archivo | Proposito | Consumido por |
|---|---|---|---|
| **API Design Spec** | `api-design-spec.md` | Contrato de alto nivel: convenciones, auth, errores, paginacion, recursos. | dev-automation, tester |
| **OpenAPI Base YAML** | `openapi-base.yaml` | Especificacion OpenAPI 3.1 completa con schemas, paths, errores. | dev-automation, tester (contract tests) |

### Testing Specs (`testing/`)

| Plantilla | Archivo | Proposito | Consumido por |
|---|---|---|---|
| **Test Plan** | `test-plan.md` | Estrategia de testing, niveles, gates, trazabilidad, datos de prueba. | QA, tester |
| **Test Case** | `test-case.md` | Caso de prueba individual: precondiciones, pasos, resultado esperado. | QA, tester |
| **Integration Spec** | `integration-spec.md` | Pruebas de integracion: DB, cache, APIs externas, colas. | tester |

### Language Profiles (`languages/`)

| Perfil | Archivo | Stack |
|---|---|---|
| **Python** | `python.md` | Python 3.12+ / FastAPI / Pydantic / SQLAlchemy / pytest |
| **Java Spring Boot** | `java-springboot.md` | Java 21 / Spring Boot 3.4+ / JPA / MapStruct / Lombok |
| **Java Quarkus** | `java-quarkus.md` | Java 21 / Quarkus 3.x / Panache / Mutiny / GraalVM |
| **Angular 19** | `angular.md` | Angular 19 / TypeScript 5.6+ / Signals / Standalone / SCSS |
| **React + Vite** | `react-vite.md` | React 19 / Vite 6 / TypeScript / React Query / Zustand |
| **JavaScript** | `javascript.md` | Vanilla JS / ES Modules / fetch / vitest |
| **HTML5** | `html5.md` | HTML5 semantico / Accesibilidad WCAG 2.1 AA / SEO / data-uuid |
| **CSS** | `css.md` | CSS3 / SCSS / BEM / ITCSS / Tailwind v4 / Custom Properties |

### Database Profiles (`databases/`)

| Perfil | Archivo | Motor | UUID Rule |
|---|---|---|---|
| **PostgreSQL** | `postgresql.md` | PostgreSQL 16 / Flyway / Alembic | `UUID` + `gen_random_uuid()` |
| **SQL Server** | `sql-server.md` | SQL Server 2022 / Flyway | `UNIQUEIDENTIFIER` + `NEWSEQUENTIALID()` |
| **MongoDB** | `mongodb.md` | MongoDB 7.x / Mongoose | `uuid: String` (index unico) |

### Frontend Methodology (`frontend/`)

| Documento | Archivo | Proposito |
|---|---|---|
| **Atomic Design** | `atomic-design.md` | Metodologia de componentes: Átomos → Moléculas → Organismos → Templates → Páginas. Con estructuras para Angular y React. |

---

## Agentes Disponibles (`../agents/`)

| Agente | Archivo | Rol | Consume Specs |
|---|---|---|---|
| **Rick Hunter** | `rick-hunter.md` | Senior FullStack + DevSecOps | Software, API, Testing, Languages, Databases |
| **Alita** | `alita.md` | Full DevOps | Testing (gates), Technical |
| **QA** | `qa.md` | Quality Assurance | Functional, Testing |
| **dev-automation** | `dev-automation.md` | Automation Developer | Software, API, Testing, Languages |
| **tester** | `tester.md` | Test Specialist | Testing, API |

---

## Como usar este kit (para agentes AI)

### Al iniciar un proyecto nuevo:
1. Leer `agents/rick-hunter.md` para el protocolo de inicializacion.
2. Crear `specs/software/project-overview.md` con los datos del proyecto.
3. Elegir el **Language Profile** que corresponda (`languages/python.md`, `languages/java-springboot.md`, etc.).
4. Elegir el **Database Profile** (`databases/postgresql.md`, `databases/sql-server.md`, `databases/mongodb.md`).
5. Ejecutar `opencode-bootstrap <ruta-proyecto>`.
6. Si el proyecto tiene frontend, aplicar `frontend/atomic-design.md`.

### Al recibir una historia de usuario:
1. Leer o crear `specs/software/functional-spec.md`.
2. QA deriva casos de prueba con `specs/testing/test-case.md`.
3. Rick Hunter deriva la spec tecnica con `specs/software/technical-spec.md`.

### Al disenar una API:
1. Completar `specs/api/api-design-spec.md` (decisiones de diseno).
2. Derivar `specs/api/openapi-base.yaml` (contrato detallado).
3. tester genera contract tests desde el OpenAPI.

### Al implementar backend:
1. Cargar el **Language Profile** para comandos, estructura, librerias.
2. Cargar el **Database Profile** para schema, migraciones, indices.
3. **UUID Rule**: `uuid` en schemas/DTOs para frontend. `id` (PK) solo para relaciones internas.

### Al implementar frontend:
1. Cargar el **Language Profile** del framework (Angular / React / HTML5).
2. Aplicar `frontend/atomic-design.md` para estructura de componentes.
3. Cargar `languages/css.md` para estilos, BEM, variables.
4. **UUID Rule**: `data-uuid` en DOM. Rutas con UUID. `key={item.uuid}` en listas.

### Al preparar testing:
1. Completar `specs/testing/test-plan.md` (estrategia y gates).
2. Derivar casos individuales con `specs/testing/test-case.md`.
3. Si hay integraciones, completar `specs/testing/integration-spec.md`.

### Al hacer release:
1. Alita verifica release notes contra `functional-spec.md` y `technical-spec.md`.
2. Alita ejecuta gates definidos en `test-plan.md`.
3. Alita autoriza: `BLOQUEADO`, `LISTO_PARA_QA` o `LISTO_PARA_PROD`.

---

## Convenciones de Specs

### IDs
- Software: `SPEC-<PROY>-<NNN>`
- Tecnica: `TECH-<PROY>-<NNN>`
- API: `API-<PROY>-<NNN>`
- Testing: `TEST-<PROY>-<NNN>`
- Integracion: `INT-<PROY>-<NNN>`
- Caso de prueba: `QA-<ISSUEKEY>-NN`
- Frontend: `ATOMIC-<PROY>-<NNN>`

### Estados
- `Borrador`: en elaboracion
- `Revisado`: revisado por par tecnico
- `Aprobado`: listo para implementacion
- `Obsoleto`: reemplazado por version mas reciente

### Trazabilidad
- Cada spec referencia su spec "padre" en la seccion de Identificacion.
- Cada caso de prueba referencia la HU que cubre.
- Los Language Profiles referencian los Database Profiles.
- Los ADR referencian specs tecnicas relacionadas.

---

> **Version del kit:** `v1.1.0` | **Ultima actualizacion:** 2026-05-17 | **Novedades v1.1:** Language Profiles (8), Database Profiles (3), Atomic Design, UUID Rule global
