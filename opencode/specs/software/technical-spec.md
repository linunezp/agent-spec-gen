# Technical Specification Template

> **Instruccion para agentes AI:** Usa esta plantilla para documentar decisiones de arquitectura, stack, infraestructura y despliegue. Derivar de `functional-spec.md`. Marca supuestos como `[ASUNCION]`. Referencia ADRs existentes cuando aplique.

---

## 1. Identificacion

| Campo | Valor |
|---|---|
| **ID Tech Spec** | `TECH-<PROY>-<NNN>` |
| **Spec Funcional Relacionada** | `SPEC-<PROY>-<NNN>` |
| **Version** | `1.0.0` |
| **Autor** | `[agente]` / `[fecha]` |
| **Estado** | `Borrador / Revisado / Aprobado` |

---

## 2. Stack Tecnologico

| Capa | Tecnologia | Version | Justificacion |
|---|---|---|---|
| Lenguaje | | | |
| Runtime | | | |
| Framework | | | |
| Base de Datos | | | |
| Cache | | | |
| Cola / Eventos | | | |
| Frontend | | | |
| Infraestructura | | | |
| CI/CD | | | |
| Monitoreo | | | |

---

## 3. Arquitectura

### 3.1 Diagrama de Componentes
```mermaid
graph TD
    A[Cliente] --> B[API Gateway]
    B --> C[Servicio A]
    B --> D[Servicio B]
    C --> E[(DB)]
```

### 3.2 Patrones de Arquitectura
<!-- Ej: Microservicios, Event-Driven, CQRS, Hexagonal, MVC, etc. -->
- 

### 3.3 Decisiones de Arquitectura (ADR)
<!-- Referencia a `opencode/prompts/architecture/adr-planning.md` -->
| ADR | Titulo | Decision | Impacto |
|---|---|---|---|

---

## 4. Modelo de Datos (Detallado)

### 4.1 Entidades

```yaml
# Ejemplo de schema
User:
  table: users
  columns:
    - id: uuid PK
    - email: string unique notnull
    - created_at: timestamp
    - updated_at: timestamp
  indexes:
    - idx_users_email on (email)
  relations:
    - has_many: orders
```

### 4.2 Migraciones
<!-- Plan de migraciones, rollback, seed data -->

---

## 5. API Design

### 5.1 Endpoints

| Metodo | Ruta | Descripcion | Auth | Request Body | Response |
|---|---|---|---|---|---|
| GET | `/api/v1/resource` | | `Bearer` | - | `200: Resource[]` |
| POST | `/api/v1/resource` | | | `{...}` | `201: Resource` |

> **Nota:** Para especificacion OpenAPI completa, usar el template en `opencode/specs/api/openapi-base.yaml`.

### 5.2 Autenticacion y Autorizacion

| Metodo | Descripcion | Configuracion |
|---|---|---|
| | `JWT / OAuth2 / API Key / Session` | |

### 5.3 Rate Limiting y Throttling

| Endpoint | Limite | Ventana |
|---|---|---|
| | | |

---

## 6. Seguridad

### 6.1 Superficie de Ataque
<!-- Analisis OWASP: ver `opencode/prompts/security/owasp-secure-review.md` -->
- [ ] Input validation
- [ ] Output encoding
- [ ] AuthN / AuthZ
- [ ] Secrets management
- [ ] Logging sin datos sensibles
- [ ] CORS / CSP
- [ ] Dependency scan

### 6.2 Secretos y Configuracion

| Secreto | Tipo | Almacenamiento | Rotacion |
|---|---|---|---|
| | `API Key / DB Pass / JWT Secret` | `Vault / Secrets Manager / .env (solo local)` | |

---

## 7. Infraestructura y Despliegue

### 7.1 Entornos

| Entorno | Proposito | URL | Rama |
|---|---|---|---|
| `dev` | Desarrollo | | `develop` |
| `qa` | Pruebas QA | | `qa` |
| `staging` | Pre-produccion | | `main` |
| `prod` | Produccion | | `main` |

### 7.2 CI/CD Pipeline

```mermaid
graph LR
    A[Push] --> B[Lint]
    B --> C[Test]
    C --> D[Build]
    D --> E[Deploy QA]
    E --> F[Smoke Test]
    F --> G[Deploy Prod]
```

### 7.3 Rollback Plan
<!-- Pasos concretos para revertir un deploy fallido -->

---

## 8. Observabilidad

### 8.1 Logging
- Nivel: `INFO` (prod), `DEBUG` (dev)
- Formato: `JSON` estructurado
- No incluir: PII, secretos, tokens

### 8.2 Metricas
| Metrica | Tipo | Fuente | Alerta |
|---|---|---|---|
| Latencia p95 | `Histogram` | API Gateway | `> 500ms` |
| Error rate | `Counter` | App | `> 1%` |

### 8.3 Trazas
- Herramienta: `OpenTelemetry / Jaeger / Datadog`
- Propagacion de contexto: `W3C Trace Context`

---

## 9. Pruebas

### 9.1 Estrategia de Testing
<!-- Referencia a `opencode/specs/testing/test-plan.md` -->

| Tipo | Cobertura Objetivo | Herramienta |
|---|---|---|
| Unitarias | `> 80%` | |
| Integracion | Endpoints criticos | |
| E2E | Happy paths | |
| Performance | Endpoints de alto trafico | |

---

## 10. Migraciones y Breaking Changes

| Version | Cambio | Impacto | Plan de Migracion |
|---|---|---|---|
| | | | |

---

## 11. Dependencias Externas

| Dependencia | Version | Proposito | Riesgo si no disponible |
|---|---|---|---|
| | | | |

---

## 12. Referencias

- Spec Funcional: `SPEC-<PROY>-<NNN>`
- ADRs relacionados: 
- Documentacion externa: 

---

> **Para el agente:** Al completar, ejecuta `python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-decision --decision "TECH-<ID> generado" --rationale "Spec tecnica con stack <lenguaje>/<framework>"`
