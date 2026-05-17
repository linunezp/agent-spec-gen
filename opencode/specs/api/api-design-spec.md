# API Design Specification Template

> **Instruccion para agentes AI:** Completa esta plantilla ANTES de escribir el OpenAPI YAML. Define el contrato de alto nivel: recursos, autenticacion, paginacion, errores, versionado. Luego deriva al template `opencode/specs/api/openapi-base.yaml`.

---

## 1. Identificacion

| Campo | Valor |
|---|---|
| **ID API Spec** | `API-<PROY>-<NNN>` |
| **Nombre API** | |
| **Version** | `v1` |
| **Base URL dev** | |
| **Base URL prod** | |
| **Spec Funcional** | `SPEC-<PROY>-<NNN>` |
| **Spec Tecnica** | `TECH-<PROY>-<NNN>` |

---

## 2. Convenciones Generales

### 2.1 Nomenclatura de Endpoints

| Regla | Ejemplo |
|---|---|
| Recursos en plural | `/users`, `/orders` |
| Sub-recursos anidados (max 2 niveles) | `/users/{id}/orders` |
| Acciones no-CRUD como sub-recurso | `/orders/{id}/cancel` |
| kebab-case para rutas multi-palabra | `/shipping-addresses` |
| camelCase para query params y body | `{ "createdAt": "..." }` |

### 2.2 Versionado

| Estrategia | `URL prefix (v1, v2)` / `Header (Accept: version=1)` |
|---|---|
| Deprecacion | Aviso en header `Sunset` + `Deprecation` con fecha |

### 2.3 Formato de Fechas
- **ISO 8601 UTC** con timezone: `2026-05-17T14:30:00Z`
- No usar timestamps Unix en respuestas publicas

### 2.4 Paginacion

| Estrategia | `Offset-based` / `Cursor-based` |
|---|---|
| Parametros | `page`, `limit` (offset) o `cursor`, `limit` (cursor) |
| Meta en respuesta | `{ data: [...], meta: { page, limit, total, totalPages } }` |
| Limite maximo por defecto | `100` |

### 2.5 Filtros y Ordenamiento

| Filtros | `?status=active&role=admin` |
|---|---|
| Ordenamiento | `?sort=createdAt&order=desc` |
| Busqueda | `?q=termino` (full-text search) |

---

## 3. Autenticacion y Autorizacion

| Metodo | `Bearer JWT` / `OAuth2` / `API Key` |
|---|---|
| Endpoint de login | `POST /auth/login` |
| Endpoint de refresh | `POST /auth/refresh` |
| Expiracion token | `15 min (access)` / `7 dias (refresh)` |
| Roles / Scopes | |

### Endpoints publicos (sin auth):
- `GET /health`
- `POST /auth/login`
- `POST /auth/register` (si aplica)

---

## 4. Manejo de Errores

### 4.1 Estructura de Error

```json
{
  "error": {
    "code": "RESOURCE_NOT_FOUND",
    "message": "El recurso solicitado no existe",
    "details": [
      { "field": "email", "message": "Formato invalido" }
    ]
  }
}
```

### 4.2 Codigos HTTP Estandar

| Codigo | Uso |
|---|---|
| `200` | OK (GET, PUT, PATCH exitosos) |
| `201` | Created (POST exitoso) |
| `204` | No Content (DELETE exitoso) |
| `400` | Bad Request (input invalido) |
| `401` | Unauthorized (sin token o expirado) |
| `403` | Forbidden (sin permisos) |
| `404` | Not Found |
| `409` | Conflict (duplicado, estado invalido) |
| `422` | Validation Error |
| `429` | Too Many Requests (rate limit) |
| `500` | Internal Server Error |

### 4.3 Rate Limiting Headers

```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1684320000
Retry-After: 60
```

---

## 5. Recursos y Endpoints (Inventario)

| Recurso | Endpoint | Metodos | Descripcion | Auth |
|---|---|---|---|---|
| `users` | `/users` | `GET`, `POST` | | `admin` |
| `users` | `/users/{id}` | `GET`, `PUT`, `DELETE` | | `admin` |
| | | | | |

---

## 6. Schemas (Conceptual)

### 6.1 User
| Campo | Tipo | Requerido | Validaciones | Notas |
|---|---|---|---|---|
| `id` | `uuid` | si | - | Generado por servidor |
| `email` | `string` | si | formato email, unico | |
| `name` | `string` | si | 1-255 chars | |
| `role` | `enum` | si | `admin`, `user`, `viewer` | |
| `createdAt` | `datetime` | si | ISO 8601 | Generado por servidor |
| `updatedAt` | `datetime` | si | ISO 8601 | Generado por servidor |

---

## 7. Webhooks (si aplica)

| Evento | Payload | Reintentos | Secreto |
|---|---|---|---|
| `resource.created` | `{ id, type, data }` | 3x con backoff | HMAC-SHA256 |

---

## 8. Pruebas de API

<!-- Referencia a `opencode/specs/testing/test-plan.md` -->
- [ ] Pruebas de contrato (schema validation)
- [ ] Pruebas de autenticacion (401 sin token, 403 sin rol)
- [ ] Pruebas de validacion (422 con datos invalidos)
- [ ] Pruebas de paginacion (limites, navegacion)
- [ ] Pruebas de rate limiting (429 al exceder)

---

## 9. Checklist Pre-Implementacion

- [ ] Todos los endpoints tienen `operationId` unico
- [ ] Schemas de request/response definidos para cada endpoint
- [ ] Errores estandarizados con `ErrorResponse`
- [ ] Autenticacion documentada en `securitySchemes`
- [ ] Servidores definidos por entorno
- [ ] Tags organizados por recurso
- [ ] Validacion con `spectral` o `swagger-cli` sin errores

---

> **Para el agente:** Al completar, deriva al template `opencode/specs/api/opencode-base.yaml` para el OpenAPI completo. Ejecuta `python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-decision --decision "API-<ID> disenada" --rationale "API spec con N recursos y M endpoints"`
