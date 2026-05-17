# Angular 19 Language Profile

> **Para agentes AI:** Este perfil define las convenciones, herramientas y estructura canonica para proyectos Angular 19. Cargar junto con `functional-spec.md` y `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend

> **OBLIGATORIO.** El frontend jamas usa, recibe o expone PK numericas. Todos los DTOs y modelos usan `uuid: string`. Las rutas usan UUID. Ver regla en `../databases/postgresql.md`.

```typescript
// CORRECTO - DTOs e interfaces usan uuid
export interface User {
  uuid: string;  // Identificador publico
  email: string;
  name: string;
}

// CORRECTO - Rutas con UUID
{ path: 'users/:uuid', component: UserDetailComponent }

// INCORRECTO
export interface User {
  id: number;    // ❌ PK numerica jamas en frontend
  uuid: string;
}
```

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Runtime** | Node.js 22+ | 20 LTS |
| **Package Manager** | `pnpm` | `npm`, `yarn` |
| **Framework** | Angular 19 | - |
| **CLI** | `@angular/cli` | - |
| **Language** | TypeScript 5.6+ (strict) | - |
| **CSS** | SCSS (`.scss`) | CSS, Tailwind |
| **State** | `@ngrx/signals` (standalone) | `@ngrx/store`, `ngxs` |
| **HTTP** | `provideHttpClient(withInterceptors(...))` | - |
| **Forms** | `ReactiveFormsModule` | - |
| **Test** | `Jasmine` + `Karma` | `Jest`, `Playwright Component` |
| **E2E** | `Playwright` | `Cypress` |
| **Lint** | `Angular ESLint` | - |
| **Format** | `Prettier` | - |
| **Build** | `ng build` (esbuild) | - |

---

## Estructura Canonica (Standalone Components)

```
project/
├── src/
│   ├── app/
│   │   ├── app.config.ts              # provideHttpClient, provideRouter
│   │   ├── app.routes.ts              # Routes array
│   │   ├── app.component.ts           # Root standalone component
│   │   ├── core/
│   │   │   ├── guards/
│   │   │   │   └── auth.guard.ts
│   │   │   ├── interceptors/
│   │   │   │   ├── auth.interceptor.ts
│   │   │   │   └── error.interceptor.ts
│   │   │   ├── models/
│   │   │   │   ├── user.model.ts
│   │   │   │   └── paged-response.model.ts
│   │   │   ├── services/
│   │   │   │   ├── user.service.ts
│   │   │   │   └── auth.service.ts
│   │   │   └── core.module.ts         # Si usas NgModules
│   │   ├── features/
│   │   │   ├── users/
│   │   │   │   ├── pages/
│   │   │   │   │   ├── user-list/
│   │   │   │   │   │   ├── user-list.component.ts
│   │   │   │   │   │   ├── user-list.component.html
│   │   │   │   │   │   └── user-list.component.scss
│   │   │   │   │   └── user-detail/
│   │   │   │   │       └── ...
│   │   │   │   └── components/
│   │   │   │       └── user-card/
│   │   │   │           └── ...
│   │   │   └── auth/
│   │   │       └── ...
│   │   ├── shared/
│   │   │   ├── components/
│   │   │   │   ├── loading-spinner/
│   │   │   │   └── data-table/
│   │   │   ├── directives/
│   │   │   └── pipes/
│   │   └── layout/
│   │       ├── main-layout/
│   │       └── sidebar/
│   ├── assets/
│   ├── environments/
│   │   ├── environment.ts             # Dev
│   │   └── environment.prod.ts        # Prod
│   ├── index.html
│   ├── main.ts                        # bootstrapApplication()
│   └── styles.scss
├── angular.json
├── tsconfig.json
├── tsconfig.app.json
├── package.json
├── eslint.config.js
├── .prettierrc
├── Dockerfile
└── nginx.conf
```

---

## Modelos (DTOs en TypeScript)

```typescript
// core/models/user.model.ts
export interface User {
  id: string;
  email: string;
  name: string;
  status: UserStatus;
  createdAt: string;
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

## Servicio HTTP (con Signals)

```typescript
// core/services/user.service.ts
import { Injectable, inject, signal } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable, tap } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class UserService {
  private http = inject(HttpClient);
  private baseUrl = '/api/v1/users';

  // Signal-based state
  readonly users = signal<User[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  list(page = 1, limit = 20, status?: UserStatus): Observable<PagedResponse<User>> {
    this.loading.set(true);
    this.error.set(null);

    let params = new HttpParams()
      .set('page', page.toString())
      .set('limit', limit.toString());
    if (status) params = params.set('status', status);

    return this.http.get<PagedResponse<User>>(this.baseUrl, { params }).pipe(
      tap({
        next: (res) => {
          this.users.set(res.data);
          this.loading.set(false);
        },
        error: (err) => {
          this.error.set(err.message);
          this.loading.set(false);
        }
      })
    );
  }

  getById(id: string): Observable<User> {
    return this.http.get<User>(`${this.baseUrl}/${id}`);
  }

  create(request: UserCreateRequest): Observable<User> {
    return this.http.post<User>(this.baseUrl, request);
  }

  update(id: string, request: UserUpdateRequest): Observable<User> {
    return this.http.put<User>(`${this.baseUrl}/${id}`, request);
  }

  delete(id: string): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
```

---

## Standalone Component (Angular 19)

```typescript
// features/users/pages/user-list/user-list.component.ts
import { Component, inject, computed, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { UserService } from '../../../../core/services/user.service';
import { LoadingSpinnerComponent } from '../../../../shared/components/loading-spinner/loading-spinner.component';

@Component({
  selector: 'app-user-list',
  standalone: true,
  imports: [CommonModule, RouterLink, LoadingSpinnerComponent],
  templateUrl: './user-list.component.html',
  styleUrl: './user-list.component.scss',
})
export class UserListComponent implements OnInit {
  private userService = inject(UserService);

  users = this.userService.users;
  loading = this.userService.loading;
  error = this.userService.error;

  activeCount = computed(() =>
    this.users().filter(u => u.status === 'active').length
  );

  ngOnInit(): void {
    this.userService.list().subscribe();
  }
}
```

---

## Angular 19 Features

| Feature | Uso |
|---|---|
| **Standalone** | Default. Componentes, pipes, directives standalone. |
| **Signals** | `signal()`, `computed()`, `effect()` para estado reactivo. |
| **Resource** | `resource()` para data fetching con Signals (experimental en 19). |
| **Control Flow** | `@if`, `@for`, `@switch` (nuevo template syntax). |
| **Deferrable Views** | `@defer` para lazy loading de componentes. |
| **Incremental Hydration** | `@defer(hydrate on interaction)` para SSR. |
| **provideHttpClient** | `provideHttpClient(withInterceptors([authInterceptor]))` |
| **provideRouter** | `provideRouter(routes, withViewTransitions())` |
| **provideAnimations** | `provideAnimations()` / `provideNoopAnimations()` |

---

## Comandos

```bash
# Dev server
ng serve --port 4200 --open

# Generar codigo (usar siempre que sea posible)
ng generate component features/users/pages/user-list --standalone
ng generate service core/services/user
ng generate guard core/guards/auth

# Lint
ng lint

# Format
npx prettier --check "src/**/*.{ts,html,scss,css}"
npx prettier --write "src/**/*.{ts,html,scss,css}"

# Test
ng test --watch=false --code-coverage
ng test --include="**/user-list.component.spec.ts"

# E2E
npx playwright test
npx playwright test --ui

# Build
ng build --configuration production
ng build --output-hashing=all --stats-json

# Bundle analyzer
npx source-map-explorer dist/**/*.js
```

---

## Dockerfile + Nginx

```dockerfile
# ── Build Stage ──
FROM node:22-alpine AS builder
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --frozen-lockfile
COPY . .
RUN pnpm ng build --configuration production

# ── Serve Stage ──
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist/project/browser /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

### nginx.conf
```nginx
server {
    listen 80;
    root /usr/share/nginx/html;
    index index.html;
    location / {
        try_files $uri $uri/ /index.html;
    }
    location /api/ {
        proxy_pass http://backend:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

---

## Checklist de Calidad

- [ ] `ng lint` sin errores
- [ ] `ng test` 100% pass, cobertura > 80%
- [ ] `ng build --configuration production` exitoso
- [ ] Standalone components (sin NgModules salvo core)
- [ ] Signals para estado local, Services + RxJS para estado compartido
- [ ] Lazy loading con `loadComponent` / `loadChildren` en rutas
- [ ] `@if` / `@for` (nuevo control flow) en templates
- [ ] Interceptor de auth para agregar token JWT
- [ ] Interceptor de error global (toast/redirect en 401)
- [ ] `environment.prod.ts` sin valores hardcodeados
- [ ] Content Security Policy en nginx (si aplica)
