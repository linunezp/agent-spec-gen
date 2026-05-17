# SQL Server Database Profile

> **Para agentes AI:** Perfil canonico para SQL Server. Define tipos, convenciones, migraciones y la regla UUID obligatoria. Cargar junto con `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend, PK para Relaciones Internas

> **OBLIGATORIO en todos los proyectos.** Si se viola esta regla, el MR se rechaza automaticamente.

| Contexto | Identificador | Justificacion |
|---|---|---|
| **Frontend (API responses, DTOs, URLs)** | `UNIQUEIDENTIFIER` (UUID) | Seguridad: no expone numero de registros. No predecible. |
| **Relaciones internas (FKs entre tablas)** | `BIGINT IDENTITY(1,1)` (PK numerica) | Performance de joins. Indices compactos. |
| **API Paths** | `/resource/{uuid}` | Nunca exponer PK secuencial en URL. |

```sql
CREATE TABLE users (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,          -- PK interna, NUNCA se expone
    uuid        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() UNIQUE,  -- ID publico
    email       NVARCHAR(255) NOT NULL UNIQUE,
    name        NVARCHAR(255) NOT NULL,
    status      NVARCHAR(20) NOT NULL DEFAULT 'active',
    created_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_users_uuid ON users(uuid);
```

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Version** | SQL Server 2022 | 2019 |
| **Driver Java** | `com.microsoft.sqlserver:mssql-jdbc` | - |
| **Driver Node** | `mssql` | `tedious` |
| **Driver Python** | `pyodbc` + `SQLAlchemy` | `pymssql` |
| **ORM** | Stack-specific (ver perfil de lenguaje) | |
| **Migraciones** | `flyway` (Java) | `liquibase`, `DbUp` |

---

## Tipos de Datos Recomendados

| Dato | Tipo SQL Server | Notas |
|---|---|---|
| **UUID** | `UNIQUEIDENTIFIER` | `NEWSEQUENTIALID()` en default (mejor que `NEWID()` por fragmentacion) |
| **PK interna** | `BIGINT IDENTITY(1,1)` | NUNCA se expone |
| **Texto corto** | `NVARCHAR(255)` | Unicode siempre (`N` prefix) |
| **Texto largo** | `NVARCHAR(MAX)` | Para contenido > 4000 chars |
| **Booleano** | `BIT` | 1 = true, 0 = false |
| **Fecha/Hora** | `DATETIME2` | Precision hasta 100 nanosegundos |
| **Fecha/Hora UTC** | `DATETIME2` + `SYSUTCDATETIME()` | Siempre guardar en UTC |
| **Decimal** | `DECIMAL(19,4)` | Montos financieros |
| **JSON** | `NVARCHAR(MAX)` + `ISJSON()` check | O usar columnas especificas mejor |
| **Binario** | `VARBINARY(MAX)` | Archivos pequenos |

---

## Convenciones de Nomenclatura

| Elemento | Convencion | Ejemplo |
|---|---|---|
| **Tabla** | `PascalCase` plural | `Users`, `OrderItems` |
| **Columna** | `PascalCase` / `camelCase` | `CreatedAt`, `UserId` (segun convencion equipo) |
| **PK** | `Id` (BIGINT IDENTITY) | `Id BIGINT IDENTITY(1,1) PRIMARY KEY` |
| **UUID publico** | `Uuid` | `Uuid UNIQUEIDENTIFIER UNIQUE NOT NULL` |
| **FK** | `{TablaSingular}Id` | `UserId`, `OrderId` |
| **Indice** | `IX_{Tabla}_{Columna}` | `IX_Users_Email` |
| **PK constraint** | `PK_{Tabla}` | `PK_Users` |
| **FK constraint** | `FK_{Tabla}_{Ref}` | `FK_Orders_UserId` |

---

## Migraciones (Flyway — SQL Server)

```
src/main/resources/db/migration/
├── V1__init_schema.sql
├── V2__add_users_table.sql
└── V3__add_uuid_columns.sql
```

### Ejemplo V1
```sql
CREATE TABLE Users (
    Id         BIGINT IDENTITY(1,1) NOT NULL,
    Uuid       UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Email      NVARCHAR(255) NOT NULL,
    Name       NVARCHAR(255) NOT NULL,
    Password   NVARCHAR(255) NOT NULL,
    Status     NVARCHAR(20) NOT NULL DEFAULT 'active',
    CreatedAt  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (Id),
    CONSTRAINT UQ_Users_Uuid UNIQUE (Uuid),
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT CK_Users_Status CHECK (Status IN ('active', 'inactive', 'pending'))
);
CREATE NONCLUSTERED INDEX IX_Users_Uuid ON Users(Uuid);
CREATE NONCLUSTERED INDEX IX_Users_Email ON Users(Email);

CREATE TRIGGER TR_Users_UpdatedAt
    ON Users AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Users SET UpdatedAt = SYSUTCDATETIME()
    FROM Users INNER JOIN inserted ON Users.Id = inserted.Id;
END;
```

---

## Strings de Conexion

| Entorno | Connection String |
|---|---|
| **Dev** | `jdbc:sqlserver://localhost:1433;database=project_dev;user=sa;password=devpass;encrypt=false;trustServerCertificate=true` |
| **Prod** | `jdbc:sqlserver://prod-server:1433;database=project;user=${DB_USER};password=${DB_PASS};encrypt=true;trustServerCertificate=false` |

### Spring Boot `application.yml`
```yaml
spring:
  datasource:
    url: jdbc:sqlserver://localhost:1433;database=project;encrypt=false;trustServerCertificate=true
    driver-class-name: com.microsoft.sqlserver.jdbc.SQLServerDriver
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
```

---

## Performance

| Practica | Detalle |
|---|---|
| **Indices** | Crear sobre `Uuid` (busqueda por API) y columnas de filtro frecuente. |
| **NOLOCK** | Evitar. Usar `READ COMMITTED SNAPSHOT`. |
| **Query Plan** | `SET STATISTICS IO ON; SET STATISTICS TIME ON;` antes de validar queries. |
| **Fragmentacion** | Usar `NEWSEQUENTIALID()` (no `NEWID()`) para reducir fragmentacion de indices. |
| **Fill Factor** | 80-90% para tablas con muchas inserciones. |

---

## Checklist de Calidad

- [ ] Todas las tablas tienen `Uuid UNIQUEIDENTIFIER UNIQUE NOT NULL`
- [ ] Las APIs jamas exponen `Id` (PK numerica), solo `Uuid`
- [ ] FKs referencian `Id` (BIGINT), no `Uuid`
- [ ] Indices sobre `Uuid` para busquedas por API
- [ ] `DATETIME2` para fechas (no `DATETIME`)
- [ ] `SYSUTCDATETIME()` en defaults (UTC)
- [ ] Triggers de `UpdatedAt` en tablas que lo requieran
- [ ] `NVARCHAR` para texto (Unicode)
- [ ] Migraciones versionadas con Flyway
- [ ] `encrypt=true` en conexiones a produccion
