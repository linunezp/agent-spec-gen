# MongoDB Database Profile

> **Para agentes AI:** Perfil canonico para MongoDB. Define tipos, convenciones, indices y la regla UUID obligatoria. Cargar junto con `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend, _id Interno para Relaciones

> **OBLIGATORIO en todos los proyectos.** Adaptado a MongoDB.

| Contexto | Identificador | Justificacion |
|---|---|---|
| **Frontend (API responses, DTOs, URLs)** | `uuid` (string UUID v4) | Seguridad: no expone ObjectId. Portable. Independiente del driver. |
| **Documento interno** | `_id` (ObjectId por defecto, o UUID) | MongoDB lo requiere como PK del documento. |
| **Referencias entre colecciones** | `_id` (ObjectId o UUID) | Performance de `$lookup`. |
| **API Paths** | `/resource/{uuid}` | String UUID, no ObjectId hex. |

### Como se implementa

```javascript
// Schema / Documento
{
  _id: ObjectId("..."),           // PK interna de MongoDB
  uuid: "550e8400-e29b-41d4-a716-446655440000",  // ID publico (string UUID v4)
  email: "user@example.com",
  name: "Nombre",
  status: "active",
  created_at: ISODate("2026-05-17T00:00:00Z"),
  updated_at: ISODate("2026-05-17T00:00:00Z")
}
```

- La API responde siempre con `uuid` (string), jamas con `_id` (ObjectId).
- Las referencias entre colecciones pueden usar `_id` internamente.
- El frontend NUNCA ve un ObjectId.

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Version** | MongoDB 7.x | 6.x (LTS) |
| **Driver Node** | `mongodb` (native) | `mongoose` (ODM) |
| **Driver Java** | `mongodb-driver-sync` / `spring-boot-starter-data-mongodb` | - |
| **Driver Python** | `motor` (async) | `pymongo`, `beanie` (ODM) |
| **Migraciones** | `migrate-mongo` (Node) / `mongobee` (Java) | Scripts manuales |
| **GUI** | MongoDB Compass | `mongosh` (CLI) |

---

## Esquema de Documento (Tipo Referencia)

```javascript
// Coleccion: users
{
  _id: ObjectId,
  uuid: String,            // UUID v4, INDEX UNIQUE
  email: String,           // UNIQUE
  name: String,
  password: String,        // BCrypt hash
  status: String,          // "active" | "inactive" | "pending"
  roles: [String],         // ["user", "admin"]
  profile: {
    avatar_url: String,
    phone: String,
    preferences: Object    // Subdocumento flexible
  },
  created_at: Date,
  updated_at: Date,
  deleted_at: Date         // Soft delete (null = activo)
}
```

### Indices
```javascript
// Indice unico para uuid (busqueda por API)
db.users.createIndex({ uuid: 1 }, { unique: true, name: "idx_users_uuid" });

// Indice unico para email
db.users.createIndex({ email: 1 }, { unique: true, name: "idx_users_email" });

// Indice compuesto para filtros frecuentes
db.users.createIndex({ status: 1, created_at: -1 }, { name: "idx_users_status_created" });

// Indice para soft delete (excluir borrados logicos)
db.users.createIndex(
  { email: 1 },
  { unique: true, partialFilterExpression: { deleted_at: null }, name: "udx_users_email_active" }
);

// Indice de texto para busqueda
db.posts.createIndex(
  { title: "text", content: "text" },
  { name: "idx_posts_search", default_language: "spanish" }
);
```

---

## Tipos de Datos Recomendados

| Dato | Tipo MongoDB | Notas |
|---|---|---|
| **UUID (publico)** | `String` | UUID v4 como string. Index unico. |
| **_id (interno)** | `ObjectId` | Default de MongoDB. No exponer. |
| **Texto corto** | `String` | Emails, nombres, codigos |
| **Texto largo** | `String` | Descripciones (max 16 MB por documento) |
| **Booleano** | `Boolean` | true / false |
| **Fecha** | `Date` (ISODate) | Siempre UTC |
| **Numero entero** | `NumberInt` (32-bit) / `NumberLong` (64-bit) | - |
| **Decimal** | `NumberDecimal` / `Decimal128` | Montos financieros |
| **Array** | `[Tipo]` | Listas de strings, subdocumentos, referencias |
| **Subdocumento** | `Object` | Datos anidados sin coleccion propia |
| **Binario** | `BinData` | Archivos (mejor usar GridFS si > 16 MB) |
| **Geoespacial** | `GeoJSON` + `2dsphere` index | Coordenadas, ubicaciones |

---

## Convenciones de Nomenclatura

| Elemento | Convencion | Ejemplo |
|---|---|---|
| **Coleccion** | `snake_case` plural | `users`, `order_items` |
| **Campo** | `snake_case` | `created_at`, `user_id` |
| **_id** | `_id` (ObjectId) | No renombrar |
| **UUID publico** | `uuid` | `uuid: String` |
| **FK reference** | `{coleccion_singular}_id` | `user_id` |
| **Indice** | `idx_{coleccion}_{campo}` | `idx_users_email` |
| **Indice unico** | `udx_{coleccion}_{campo}` | `udx_users_uuid` |

---

## Patrones de Diseno

### Reference (normalizado) vs Embedded (denormalizado)

| Patron | Cuando usar | Ejemplo |
|---|---|---|
| **Embedded** | Subdocumento que siempre se lee con el padre. Datos que no crecen ilimitados. | `user.profile.preferences`, `order.items[]` |
| **Reference** | Relacion many-to-many. Datos que cambian independientemente. | `order.user_id` → `users._id` |

### Soft Delete
```javascript
// En lugar de borrar, marcar deleted_at
{ deleted_at: ISODate("2026-05-17T00:00:00Z") }

// Queries siempre filtran documentos activos
{ deleted_at: null }
```

---

## Comandos

```bash
# Shell
mongosh "mongodb://localhost:27017/project"

# Import / Export
mongoimport --db project --collection users --file users.json
mongoexport --db project --collection users --out users.json

# Backup
mongodump --db project --out /backup/
mongorestore --db project /backup/project/

# Indices
db.users.getIndexes()
db.users.createIndex({ uuid: 1 }, { unique: true })

# Explain (analizar queries)
db.users.find({ uuid: "..." }).explain("executionStats")

# Aggregation pipeline
db.orders.aggregate([
  { $match: { status: "pending" } },
  { $lookup: { from: "users", localField: "user_id", foreignField: "_id", as: "user" } },
  { $unwind: "$user" },
  { $project: { "user.uuid": 1, "user.email": 1, total: 1 } }
])
```

---

## Spring Boot Data MongoDB (Java)

```java
@Document(collection = "users")
public class User {
    @Id
    private ObjectId id;            // _id interno, NUNCA se expone

    @Indexed(unique = true)
    private String uuid;            // UUID publico

    @Indexed(unique = true)
    private String email;

    private String name;
    private String password;
    private String status;
    private Date createdAt;
    private Date updatedAt;
}

// Repository
public interface UserRepository extends MongoRepository<User, ObjectId> {
    Optional<User> findByUuid(String uuid);         // Busqueda publica por UUID
    Optional<User> findByEmail(String email);
    List<User> findByStatus(String status, Pageable pageable);
}
```

---

## Checklist de Calidad

- [ ] Todos los documentos tienen `uuid` String UNIQUE
- [ ] Las APIs jamas exponen `_id` (ObjectId), solo `uuid`
- [ ] Indice unico sobre `uuid` en cada coleccion
- [ ] Indice unico sobre `email` (si aplica)
- [ ] Indices compuestos para filtros frecuentes
- [ ] Soft delete implementado (`deleted_at`) con indice parcial
- [ ] `created_at` y `updated_at` en todos los documentos
- [ ] Fechas en UTC (ISODate)
- [ ] Sin credenciales en connection strings del codigo
- [ ] Authentication habilitada en produccion (`SCRAM-SHA-256`)
