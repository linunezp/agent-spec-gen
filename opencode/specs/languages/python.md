# Python Language Profile

> **Para agentes AI:** Este perfil define las convenciones, herramientas y estructura canonica para proyectos Python. Cargar junto con `functional-spec.md` y `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend, PK para Relaciones Internas

> **OBLIGATORIO.** El backend expone UUID y jamas PK numericas. Ver `../databases/postgresql.md`, `../databases/sql-server.md`, `../databases/mongodb.md`.

```python
# CORRECTO - Schemas Pydantic exponen UUID
class UserResponse(BaseModel):
    uuid: UUID             # Identificador publico
    email: str
    name: str

# INCORRECTO
class UserResponse(BaseModel):
    id: int                # ❌ PK numerica jamas se expone
    uuid: UUID
```

- API paths: `/users/{uuid}`, nunca `/users/{id}`
- Relaciones entre modelos usan `id` (BIGINT) como FK, no `uuid`
- El backend resuelve `uuid → id` internamente cuando necesita joins

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Runtime** | Python 3.12+ | 3.11 (LTS) |
| **Package Manager** | `uv` / `pip` | `poetry`, `pdm` |
| **Lint** | `ruff` | `flake8`, `pylint` |
| **Format** | `ruff format` | `black` |
| **Type Check** | `mypy` (strict) | `pyright` |
| **Test** | `pytest` + `coverage` | `unittest` |
| **Build** | `hatchling` / `setuptools` | `poetry build` |

---

## Web Frameworks

### FastAPI (recomendado para APIs)

```python
# Estructura canonica
project/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI app, lifespan, CORS
│   ├── config.py            # pydantic-settings BaseSettings
│   ├── api/
│   │   ├── __init__.py
│   │   ├── deps.py          # Dependencias (get_db, get_current_user)
│   │   └── v1/
│   │       ├── __init__.py
│   │       ├── router.py    # APIRouter principal
│   │       └── endpoints/
│   │           └── users.py
│   ├── models/              # SQLAlchemy / SQLModel
│   │   ├── __init__.py
│   │   └── user.py
│   ├── schemas/             # Pydantic (DTOs)
│   │   ├── __init__.py
│   │   └── user.py
│   ├── services/            # Logica de negocio
│   │   ├── __init__.py
│   │   └── user_service.py
│   └── core/
│       ├── __init__.py
│       ├── security.py      # JWT, hashing
│       └── database.py      # Engine, SessionLocal
├── tests/
│   ├── conftest.py
│   ├── test_users.py
│   └── factories/           # factory_boy
├── alembic/                 # Migraciones
├── pyproject.toml
├── Dockerfile
└── docker-compose.yml
```

### Schemas Pydantic (DTOs)

```python
from pydantic import BaseModel, EmailStr, Field
from datetime import datetime
from uuid import UUID

class UserBase(BaseModel):
    email: EmailStr
    name: str = Field(min_length=1, max_length=255)

class UserCreate(UserBase):
    password: str = Field(min_length=8)

class UserUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=255)

class UserResponse(UserBase):
    id: UUID
    is_active: bool
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}

class UserListResponse(BaseModel):
    data: list[UserResponse]
    meta: dict  # { page, limit, total, total_pages }
```

---

## Librerias por Dominio

| Dominio | Recomendado | Alternativa |
|---|---|---|
| **API** | `fastapi` + `uvicorn` | `litestar`, `flask` |
| **Schemas/DTOs** | `pydantic` v2 | `attrs`, `dataclasses` |
| **ORM** | `SQLAlchemy` 2.0 + `asyncpg` | `SQLModel`, `tortoise-orm` |
| **Migraciones** | `alembic` | - |
| **Async** | `anyio` / `asyncio` | `trio` |
| **Cache** | `redis` + `redis-py` | `cachetools` |
| **HTTP Client** | `httpx` (async) | `requests`, `aiohttp` |
| **Auth** | `python-jose` (JWT) + `passlib` | `authlib` |
| **Testing** | `pytest` + `httpx.AsyncClient` | - |
| **Fixtures** | `factory_boy` + `faker` | - |
| **Logging** | `structlog` (JSON) | `logging` stdlib |
| **OpenAPI** | FastAPI integrado | `openapi-schema-pydantic` |
| **Task Queue** | `celery` + `redis` | `arq`, `dramatiq` |
| **Monitoring** | `prometheus-fastapi-instrumentator` | `opentelemetry` |

---

## Comandos

```bash
# Dev
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Lint + Format
ruff check . && ruff format --check .

# Type check
mypy app/ --strict

# Tests
pytest --cov=app --cov-report=term-missing --cov-report=html -v

# Solo smoke
pytest -m smoke -v

# Solo unitarios (sin integracion)
pytest -m "not integration" -v

# Coverage report
coverage report --fail-under=80

# Migrations
alembic upgrade head
alembic revision --autogenerate -m "descripcion"

# Build
python -m build
```

---

## Dockerfile Base

```dockerfile
FROM python:3.12-slim AS builder
WORKDIR /app
COPY pyproject.toml .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir .
COPY . .

FROM python:3.12-slim
WORKDIR /app
COPY --from=builder /usr/local/lib/python3.12/site-packages /usr/local/lib/python3.12/site-packages
COPY --from=builder /app .
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

---

## Checklist de Calidad

- [ ] `ruff check .` sin errores
- [ ] `mypy app/ --strict` sin errores
- [ ] `pytest` 100% pass, cobertura > 80%
- [ ] Schemas Pydantic con `model_config = {"from_attributes": True}`
- [ ] Variables de entorno via `pydantic-settings`
- [ ] Health check en `/health`
- [ ] OpenAPI autogenerado en `/docs` y `/redoc`
- [ ] Sin secretos en codigo (usar `python-dotenv` o secret manager)
