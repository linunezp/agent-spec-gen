# Integration Test Specification Template

> **Instruccion para agentes AI:** Usa esta plantilla para definir pruebas de integracion entre modulos, servicios externos, base de datos y cache. Derivar de `technical-spec.md` y `api-design-spec.md`.

---

## 1. Identificacion

| Campo | Valor |
|---|---|
| **ID Integ Spec** | `INT-<PROY>-<NNN>` |
| **Modulo/Servicio** | |
| **Spec Tecnica** | `TECH-<PROY>-<NNN>` |
| **API Spec** | `API-<PROY>-<NNN>` |
| **Autor** | `[agente]` / `[fecha]` |

---

## 2. Dependencias y Contratos

| Dependencia | Tipo | Contrato | Mock / Real |
|---|---|---|---|
| Base de datos | `PostgreSQL` | Schema `migrations/` | `Real (testcontainers)` |
| Cache | `Redis` | Keys: `resource:{id}` | `Real (testcontainers)` |
| API Externa | `REST` | OpenAPI `external-api.yaml` | `Mock (wiremock)` |
| Cola de eventos | `RabbitMQ / SQS` | Eventos: `resource.created` | `Mock` |

---

## 3. Escenarios de Integracion

### 3.1 DB Integration

| ID | Escenario | Setup | Accion | Verificacion |
|---|---|---|---|---|
| INT-DB-01 | Conexion exitosa | DB disponible | `pool.acquire()` | Conexion activa |
| INT-DB-02 | Transaccion exitosa | Datos iniciales | INSERT + SELECT | Datos persistidos |
| INT-DB-03 | Rollback en error | - | INSERT invalido en transaccion | Datos sin cambios |
| INT-DB-04 | Conexion perdida | DB detenida | Query | Timeout + retry |

### 3.2 Cache Integration

| ID | Escenario | Setup | Accion | Verificacion |
|---|---|---|---|---|
| INT-CACHE-01 | Cache hit | Dato en cache | GET `resource:1` | Retorna cacheado |
| INT-CACHE-02 | Cache miss | Cache vacio | GET `resource:1` | Carga de DB + populate cache |
| INT-CACHE-03 | Invalida en update | Cache con dato | PUT `resource/1` | Cache invalidado |
| INT-CACHE-04 | Cache caido | Redis detenido | GET `resource:1` | Degrada a DB (graceful) |

### 3.3 API Externa Integration

| ID | Escenario | Setup | Accion | Verificacion |
|---|---|---|---|---|
| INT-EXT-01 | Respuesta exitosa | Mock 200 | Llamada a API externa | Datos procesados |
| INT-EXT-02 | Timeout | Mock delay > timeout | Llamada a API externa | Error + retry |
| INT-EXT-03 | Error 5xx | Mock 500 | Llamada a API externa | Circuit breaker |
| INT-EXT-04 | Rate limit | Mock 429 | Llamada repetida | Backoff + retry |

### 3.4 Cola de Eventos Integration

| ID | Escenario | Setup | Accion | Verificacion |
|---|---|---|---|---|
| INT-QUEUE-01 | Publicacion exitosa | Cola disponible | Publicar evento | Evento en cola |
| INT-QUEUE-02 | Consumo exitoso | Evento en cola | Consumir evento | Handler ejecutado |
| INT-QUEUE-03 | DLQ en error | Evento invalido | Consumir N veces | Evento en DLQ |
| INT-QUEUE-04 | Cola no disponible | Cola caida | Publicar evento | Fallback / Buffer |

---

## 4. Configuracion de Testcontainers (si aplica)

```yaml
# docker-compose.test.yml
services:
  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: test_db
      POSTGRES_USER: test
      POSTGRES_PASSWORD: test
    ports:
      - "5432"

  redis:
    image: redis:7-alpine
    ports:
      - "6379"
```

---

## 5. Comandos de Ejecucion

```bash
# Integracion con containers
docker compose -f docker-compose.test.yml up -d
pytest tests/integration/ -v --cov=src --cov-report=term-missing
docker compose -f docker-compose.test.yml down

# Solo un modulo
pytest tests/integration/test_db.py -v

# Con wiremock para APIs externas
wiremock --port 8080 --root-dir tests/mocks &
pytest tests/integration/test_external_api.py -v
kill %1
```

---

## 6. Checklist de Integracion

- [ ] DB: CRUD basico funciona con schema real
- [ ] DB: Transacciones hacen rollback correctamente
- [ ] DB: Migraciones se aplican sin errores
- [ ] Cache: Se invalida correctamente en writes
- [ ] Cache: Degrada graceful si no esta disponible
- [ ] API Externa: Timeout + retry + circuit breaker configurados
- [ ] API Externa: Mock cubre happy path + errores
- [ ] Cola: Publicacion + consumo + DLQ funcionales
- [ ] Cola: Idempotencia en re-procesamiento

---

> **Para el agente:** Al completar, ejecuta `python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-decision --decision "INT-<ID> definida" --rationale "Integration spec con N escenarios de DB/cache/API/cola"`
