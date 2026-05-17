# JavaScript Language Profile

> **Para agentes AI:** Perfil canonico para JavaScript vanilla (sin framework). Define convenciones, buenas practicas y la regla UUID obligatoria. Cargar junto con `functional-spec.md` y `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend

> **OBLIGATORIO.** Todo identificador expuesto al frontend debe ser UUID (string). Las PK numericas jamas cruzan el backend. Ver `databases/postgresql.md`, `databases/sql-server.md`, `databases/mongodb.md` para implementacion en backend.

```javascript
// CORRECTO
const user = {
  uuid: "550e8400-e29b-41d4-a716-446655440000",  // UUID de la API
  email: "user@example.com"
};

// INCORRECTO
const user = {
  id: 42,       // ❌ PK numerica nunca en frontend
  uuid: "..."
};
```

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Runtime** | Node.js 22+ (LTS) | 20 LTS |
| **Package Manager** | `pnpm` / `npm` | `yarn` |
| **Module System** | ES Modules (`"type": "module"` en package.json) | CommonJS solo para legacy |
| **Lint** | `eslint` + `@eslint/js` (flat config) | - |
| **Format** | `prettier` | `biome` |
| **Test** | `vitest` | `jest`, `mocha` + `chai` |
| **Build/Bundle** | `esbuild` / `rollup` | `webpack` (legacy) |
| **HTTP Client** | `fetch` nativo (Node 18+) | `axios`, `undici` |

---

## Estructura de Proyecto

```
project/
├── src/
│   ├── index.js              # Entry point
│   ├── config.js             # Configuracion (entornos, constantes)
│   ├── api/
│   │   ├── client.js         # fetch wrapper, interceptors
│   │   └── users.api.js
│   ├── models/               # Clases o schemas (JSDoc tipado)
│   │   └── user.model.js
│   ├── services/
│   │   └── user.service.js   # Logica de negocio
│   ├── utils/
│   │   ├── uuid.js           # Validacion/formateo UUID
│   │   └── validation.js     # Validaciones comunes
│   └── middleware/            # Si es backend
│       ├── auth.middleware.js
│       └── error.middleware.js
├── tests/
│   ├── user.model.test.js
│   └── user.service.test.js
├── package.json
├── eslint.config.js
├── .prettierrc
└── Dockerfile
```

---

## Modelos con JSDoc (Tipado sin TypeScript)

```javascript
// models/user.model.js

/**
 * @typedef {'active' | 'inactive' | 'pending'} UserStatus
 */

/**
 * @typedef {Object} User
 * @property {string} uuid   - UUID v4 (unico identificador publico)
 * @property {string} email  - Email del usuario
 * @property {string} name   - Nombre completo
 * @property {UserStatus} status - Estado del usuario
 * @property {string} createdAt - ISO 8601 UTC
 * @property {string} updatedAt - ISO 8601 UTC
 */

/**
 * Valida que un string sea un UUID v4 valido
 * @param {string} str
 * @returns {boolean}
 */
export function isValidUUID(str) {
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
  return uuidRegex.test(str);
}

/**
 * Crea un objeto User a partir de la respuesta de API.
 * Solo acepta datos con UUID valido.
 * @param {Object} data
 * @returns {User}
 * @throws {Error} Si uuid no es valido
 */
export function createUser(data) {
  if (!isValidUUID(data.uuid)) {
    throw new Error(`UUID invalido: ${data.uuid}`);
  }
  return {
    uuid: data.uuid,
    email: String(data.email),
    name: String(data.name),
    status: data.status ?? 'active',
    createdAt: data.createdAt,
    updatedAt: data.updatedAt,
  };
}
```

---

## API Client

```javascript
// api/client.js

const API_URL = process.env.API_URL || '/api/v1';

/**
 * Fetch wrapper con manejo de errores y auth
 */
async function request(endpoint, options = {}) {
  const token = localStorage.getItem('access_token');

  const config = {
    headers: {
      'Content-Type': 'application/json',
      ...(token && { Authorization: `Bearer ${token}` }),
      ...options.headers,
    },
    ...options,
  };

  const response = await fetch(`${API_URL}${endpoint}`, config);

  if (response.status === 401) {
    localStorage.removeItem('access_token');
    window.location.href = '/login';
    throw new Error('Sesion expirada');
  }

  if (!response.ok) {
    const error = await response.json().catch(() => ({}));
    throw new Error(error.message || `Error ${response.status}`);
  }

  if (response.status === 204) return null;
  return response.json();
}

export const api = {
  get: (endpoint) => request(endpoint),
  post: (endpoint, body) => request(endpoint, { method: 'POST', body: JSON.stringify(body) }),
  put: (endpoint, body) => request(endpoint, { method: 'PUT', body: JSON.stringify(body) }),
  delete: (endpoint) => request(endpoint, { method: 'DELETE' }),
};
```

---

## UUID Utilities

```javascript
// utils/uuid.js

/**
 * Valida UUID v4
 */
export function isValidUUID(str) {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(str);
}

/**
 * Genera UUID v4 (solo si es necesario en frontend)
 * Preferir que el backend genere todos los UUID
 */
export function generateUUID() {
  return crypto.randomUUID();
}

/**
 * Normaliza un UUID: lowercase, sin espacios
 */
export function normalizeUUID(str) {
  return str?.trim().toLowerCase() ?? '';
}
```

---

## Buenas Practicas

| Practica | Ejemplo |
|---|---|
| **`const` y `let`** | Nunca `var`. `const` por defecto. |
| **Arrow functions** | `const fn = () => {}` salvo metodos de clase. |
| **Template literals** | `` `users/${uuid}` `` en lugar de concatenar. |
| **Optional chaining** | `user?.profile?.avatar` |
| **Nullish coalescing** | `value ?? 'default'` (no `\|\|`) |
| **Destructuring** | `const { uuid, email } = user` |
| **Async/await** | Siempre con try/catch. No `.then()` anidados. |
| **No `==`** | Usar `===` siempre. |
| **`"use strict"`** | Implicito en ES Modules. |

---

## Comandos

```bash
# Ejecutar
node src/index.js
node --watch src/index.js     # Hot reload (Node 18+)

# Lint
npx eslint src/
npx eslint src/ --fix

# Format
npx prettier --check "src/**/*.js"
npx prettier --write "src/**/*.js"

# Test
npx vitest run
npx vitest run --coverage
npx vitest                        # watch mode

# Debug
node --inspect src/index.js
```

---

## Checklist de Calidad

- [ ] Todos los objetos que representan datos de API usan `uuid`, no `id` numerico
- [ ] `isValidUUID()` en validaciones de entrada de API (si aplica)
- [ ] `fetch` con manejo de errores (try/catch + status codes)
- [ ] Token JWT en header `Authorization: Bearer`
- [ ] Redirect a `/login` en 401
- [ ] Sin secretos en codigo (usar `process.env`)
- [ ] ES Modules (`"type": "module"`)
- [ ] ESLint sin errores
- [ ] Prettier aplicado
- [ ] Tests con `vitest` (`describe`/`it`/`expect`)
