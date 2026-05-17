# PostgreSQL Database Profile

> **Para agentes AI:** Perfil canonico para PostgreSQL. Define tipos, convenciones, migraciones y la regla UUID obligatoria. Cargar junto con `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend, PK para Relaciones Internas

> **OBLIGATORIO en todos los proyectos.** Si se viola esta regla, el MR se rechaza automaticamente.

| Contexto | Identificador | Justificacion |
|---|---|---|
| **Frontend (API responses, DTOs, URLs)** | `UUID v4` (`uuid` / `UUID`) | Seguridad: no expone numero de registros. No predecible. Portable entre entornos. |
| **Relaciones internas (FKs entre tablas)** | `BIGSERIAL` / `BIGINT` (PK numerica) | Performance de joins. Indices compactos. Integridad referencial en DB. |
| **API Paths** | `/resource/{uuid}` | Nunca exponer PK secuencial en URL. |
| **Cache Keys** | `resource:{uuid}` | Idempotente y portable entre entornos. |

### Como se implementa

```sql
CREATE TABLE users (
    id          BIGSERIAL PRIMARY KEY,              -- PK interna, NUNCA se expone al front
    uuid        UUID NOT NULL DEFAULT gen_random_uuid() UNIQUE,  -- Identificador publico
    email       VARCHAR(255) NOT NULL UNIQUE,
    name        VARCHAR(255) NOT NULL,
    status      VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_users_uuid ON users(uuid);
```

- La API responde siempre con `uuid`, jamas con `id`.
- Las relaciones entre tablas usan `BIGINT` FK → `id` PK.
- Si la app necesita resolver `uuid` → `id` internamente, lo hace en el backend (transparente al front).

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Version** | PostgreSQL 16 | 15 (LTS) |
| **Driver Python** | `asyncpg` (async) / `psycopg2` (sync) | `psycopg3` |
| **Driver Java** | `org.postgresql:postgresql` | - |
| **Driver Node** | `pg` / `postgres.js` | `drizzle-orm`, `prisma` |
| **ORM** | Stack-specific (ver perfil de lenguaje) | |
| **Migraciones** | `alembic` (Python) / `flyway` (Java) | `liquibase` |
| **Pooling** | `pgbouncer` (prod) | `pgpool-II` |

---

## Tipos de Datos Recomendados

| Dato | Tipo PostgreSQL | Notas |
|---|---|---|
| **UUID** | `UUID` | `gen_random_uuid()` como default |
| **PK interna** | `BIGSERIAL` / `BIGINT GENERATED ALWAYS AS IDENTITY` | NUNCA se expone |
| **Texto corto** | `VARCHAR(255)` | Emails, nombres, codigos |
| **Texto largo** | `TEXT` | Descripciones, contenido |
| **Booleano** | `BOOLEAN` | - |
| **Fecha/Hora** | `TIMESTAMPTZ` | Siempre con timezone UTC |
| **Decimal** | `NUMERIC(19,4)` | Montos financieros |
| **JSON** | `JSONB` | Datos semi-estructurados, configs |
| **Enum** | `VARCHAR(50)` + `CHECK` | Evitar ENUM type nativo (dificil de migrar) |
| **Binario** | `BYTEA` | Archivos pequenos (< 1 MB) |

---

## Indices

```sql
-- Busqueda por UUID (obligatorio para APIs)
CREATE INDEX idx_users_uuid ON users(uuid);

-- Busqueda textual
CREATE INDEX idx_users_email ON users(email);

-- Filtros compuestos comunes
CREATE INDEX idx_users_status_created ON users(status, created_at DESC);

-- Busqueda full-text
CREATE INDEX idx_posts_search ON posts USING GIN(to_tsvector('spanish', title || ' ' || content));

-- Indice parcial (solo activos)
CREATE INDEX idx_active_users ON users(email) WHERE status = 'active';
```

---

## Convenciones de Nomenclatura

| Elemento | Convencion | Ejemplo |
|---|---|---|
| **Tabla** | `snake_case` plural | `users`, `order_items` |
| **Columna** | `snake_case` singular | `created_at`, `user_id` |
| **PK** | `id` (BIGSERIAL) | `id BIGSERIAL PRIMARY KEY` |
| **UUID publico** | `uuid` | `uuid UUID UNIQUE NOT NULL` |
| **FK** | `{tabla_singular}_id` | `user_id`, `order_id` |
| **Indice** | `idx_{tabla}_{columna}` | `idx_users_email` |
| **Indice unico** | `udx_{tabla}_{columna}` | `udx_users_uuid` |
| **FK constraint** | `fk_{tabla}_{ref}` | `fk_orders_user_id` |

---

## Migraciones (Flyway — Java)

```
src/main/resources/db/migration/
├── V1__init_schema.sql
├── V2__add_users_table.sql
├── V3__add_uuid_columns.sql
└── R__seed_data.sql         # Repetible (siempre se ejecuta)
```

### Ejemplo V1
```sql
CREATE TABLE users (
    id         BIGSERIAL PRIMARY KEY,
    uuid       UUID NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    email      VARCHAR(255) NOT NULL UNIQUE,
    name       VARCHAR(255) NOT NULL,
    password   VARCHAR(255) NOT NULL,
    status     VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'pending')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_users_uuid ON users(uuid);
CREATE INDEX idx_users_email ON users(email);
CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();
```

## Migraciones (Alembic — Python)
```bash
alembic revision --autogenerate -m "add users table with uuid"
alembic upgrade head
alembic downgrade -1
```

---

## Performance

| Practica | Detalle |
|---|---|
| **EXPLAIN ANALYZE** | Siempre antes de deployar queries nuevos. |
| **VACUUM** | Autovacuum activo. Manual solo en mantenimiento. |
| **Pool** | `pgbouncer` transaction mode en produccion. |
| **Conexiones** | Max 20 por worker. Usar pooling. |
| **Particionamiento** | Tablas > 100M filas por rango de fecha. |

---

## Checklist de Calidad

- [ ] Todas las tablas tienen `uuid` UNIQUE NOT NULL con default `gen_random_uuid()`
- [ ] Todas las tablas tienen PK `BIGSERIAL` para relaciones internas
- [ ] Las APIs jamas exponen `id` (PK numerica), solo `uuid`
- [ ] FKs referencian `id` (BIGINT), no `uuid`
- [ ] Indices sobre `uuid` para busquedas por API
- [ ] Timestamps con `TIMESTAMPTZ` y defaults `NOW()`
- [ ] `updated_at` con trigger automatico
- [ ] Migraciones versionadas y reversibles
- [ ] Sin ENUM types nativos (usar VARCHAR + CHECK)
