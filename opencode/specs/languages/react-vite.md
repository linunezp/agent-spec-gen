# React + Vite Language Profile

> **Para agentes AI:** Este perfil define las convenciones, herramientas y estructura canonica para proyectos React 19 con Vite. Cargar junto con `functional-spec.md` y `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend

> **OBLIGATORIO.** El frontend jamas usa, recibe o expone PK numericas (id secuencial, ObjectId, BIGINT). Usa exclusivamente UUID (string) en todas las interacciones con APIs.

```typescript
// CORRECTO - DTOs con UUID
interface User {
  uuid: string;              // UUID v4 expuesto por la API
  email: string;
  name: string;
}

// INCORRECTO - Nunca exponer PK interna
interface User {
  id: number;               // ❌ PK numerica jamas debe llegar al front
  uuid: string;
}
```

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Runtime** | Node.js 22+ | 20 LTS |
| **Package Manager** | `pnpm` | `npm`, `yarn` |
| **Build Tool** | Vite 6.x | - |
| **Framework** | React 19 | - |
| **Language** | TypeScript 5.6+ (strict) | - |
| **Routing** | `react-router-dom` v7 | `@tanstack/router` |
| **State** | `zustand` (global) + `useState`/`useReducer` (local) | `jotai`, `valtio` |
| **Server State** | `@tanstack/react-query` v5 | `swr` |
| **HTTP Client** | `axios` / `fetch` nativo | `ky` |
| **Forms** | `react-hook-form` + `zod` | `formik` + `yup` |
| **CSS** | CSS Modules / Tailwind CSS v4 | `styled-components`, `vanilla-extract` |
| **UI** | `shadcn/ui` (Radix + Tailwind) | `antd`, `mantine` |
| **Test** | `vitest` + `@testing-library/react` | `jest` |
| **E2E** | `playwright` | `cypress` |
| **Lint** | `eslint` + `@typescript-eslint` | - |
| **Format** | `prettier` | `biome` |

---

## Estructura Canonica

```
project/
├── src/
│   ├── main.tsx                        # Entry point, createRoot
│   ├── App.tsx                         # Root component + RouterProvider
│   ├── vite-env.d.ts
│   ├── api/
│   │   ├── client.ts                   # Axios/fetch instance, interceptors
│   │   ├── users.api.ts                # API calls for users
│   │   └── auth.api.ts
│   ├── hooks/
│   │   ├── use-users.ts                # React Query hooks
│   │   └── use-auth.ts
│   ├── models/
│   │   ├── user.model.ts               # Interfaces/DTOs (solo UUID)
│   │   └── paged-response.model.ts
│   ├── store/
│   │   └── auth.store.ts               # Zustand store
│   ├── components/
│   │   ├── ui/                         # shadcn/ui components
│   │   │   ├── button.tsx
│   │   │   └── data-table.tsx
│   │   ├── layout/
│   │   │   ├── main-layout.tsx
│   │   │   └── sidebar.tsx
│   │   └── shared/
│   │       └── loading-spinner.tsx
│   ├── features/
│   │   ├── users/
│   │   │   ├── pages/
│   │   │   │   ├── user-list.page.tsx
│   │   │   │   └── user-detail.page.tsx
│   │   │   └── components/
│   │   │       └── user-card.tsx
│   │   └── auth/
│   │       └── pages/
│   │           └── login.page.tsx
│   ├── lib/
│   │   ├── utils.ts                    # cn(), formatDate(), etc.
│   │   └── constants.ts
│   └── routes/
│       └── index.tsx                   # createBrowserRouter config
├── public/
│   └── favicon.ico
├── index.html
├── vite.config.ts
├── tsconfig.json
├── tsconfig.app.json
├── tsconfig.node.json
├── tailwind.config.ts                  # Si usas Tailwind
├── eslint.config.js
├── .prettierrc
├── package.json
├── Dockerfile
└── nginx.conf
```

---

## Modelos (DTOs — solo UUID)

```typescript
// models/user.model.ts
export interface User {
  uuid: string;               // UNICO identificador que el front conoce
  email: string;
  name: string;
  status: UserStatus;
  createdAt: string;           // ISO 8601
  updatedAt: string;
}

export type UserStatus = 'active' | 'inactive' | 'pending';

export interface UserCreateRequest {
  email: string;
  name: string;
  password: string;
}

export interface UserUpdateRequest {
  name?: string;
  status?: UserStatus;
}

export interface PagedResponse<T> {
  data: T[];
  page: number;
  limit: number;
  total: number;
  totalPages: number;
}
```

---

## API Client con Interceptors

```typescript
// api/client.ts
import axios from 'axios';

export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_URL || '/api/v1',
  headers: { 'Content-Type': 'application/json' },
  timeout: 15000,
});

// Request interceptor: agrega token JWT
apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Response interceptor: maneja 401 (refresh o redirect)
apiClient.interceptors.response.use(
  (response) => response,
  async (error) => {
    if (error.response?.status === 401) {
      // Intentar refresh token o redirigir a login
      localStorage.removeItem('access_token');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);
```

---

## React Query Hooks

```typescript
// hooks/use-users.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { usersApi } from '@/api/users.api';
import type { User, UserCreateRequest, PagedResponse } from '@/models/user.model';

export function useUsers(page = 1, limit = 20, status?: string) {
  return useQuery<PagedResponse<User>>({
    queryKey: ['users', { page, limit, status }],
    queryFn: () => usersApi.list(page, limit, status),
    staleTime: 5 * 60 * 1000,  // 5 min
  });
}

export function useUser(uuid: string) {
  return useQuery<User>({
    queryKey: ['users', uuid],
    queryFn: () => usersApi.getByUuid(uuid),
    enabled: !!uuid,
  });
}

export function useCreateUser() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (request: UserCreateRequest) => usersApi.create(request),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['users'] });
    },
  });
}
```

---

## Componente con Estados

```tsx
// features/users/pages/user-list.page.tsx
import { useUsers } from '@/hooks/use-users';
import { UserCard } from '../components/user-card';
import { LoadingSpinner } from '@/components/shared/loading-spinner';
import { Alert, AlertDescription } from '@/components/ui/alert';

export function UserListPage() {
  const { data, isLoading, isError, error } = useUsers();

  if (isLoading) return <LoadingSpinner />;
  if (isError) return (
    <Alert variant="destructive">
      <AlertDescription>{error.message}</AlertDescription>
    </Alert>
  );

  return (
    <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
      {data?.data.map((user) => (
        <UserCard key={user.uuid} user={user} />
      ))}
    </div>
  );
}
```

---

## Comandos

```bash
# Dev server
pnpm dev

# Lint + Format
pnpm lint
pnpm format:check
pnpm format

# Test
pnpm test                    # vitest run
pnpm test:watch              # vitest watch
pnpm test:coverage           # vitest --coverage

# E2E
pnpm test:e2e                # playwright test
pnpm test:e2e:ui             # playwright test --ui

# Build
pnpm build                   # vite build
pnpm preview                 # vite preview (build local)

# Type check
pnpm typecheck               # tsc --noEmit
```

---

## Dockerfile + Nginx

```dockerfile
FROM node:22-alpine AS builder
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --frozen-lockfile
COPY . .
RUN pnpm build

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

---

## Checklist de Calidad

- [ ] Todos los DTOs/interfaces usan `uuid: string`, jamas `id: number`
- [ ] Rutas de API con UUID: `/users/{uuid}`, nunca `/users/{id}`
- [ ] `key` en listas usa `uuid`, no `id` ni index
- [ ] React Query con `staleTime` configurado por query
- [ ] Interceptor de auth para JWT
- [ ] Interceptor de error global (toast + redirect en 401/403)
- [ ] `import.meta.env.VITE_*` para variables de entorno
- [ ] Sin secretos en codigo frontend
- [ ] `eslint` + `prettier` sin errores
- [ ] `vitest` 100% pass con cobertura > 80%
- [ ] Build de produccion sin warnings
- [ ] Lazy loading con `React.lazy` + `Suspense` para rutas
