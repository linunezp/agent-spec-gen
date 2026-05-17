# Atomic Design (Diseño Atómico) — Metodología de Componentes

> **Para agentes AI:** Esta metodologia define como estructurar componentes de frontend usando Atomic Design. Aplica a Angular, React, y cualquier framework de componentes. Cargar junto con `css.md`, `html5.md` y el perfil del framework correspondiente.

---

## ¿Qué es Atomic Design?

Metodologia creada por Brad Frost para construir sistemas de diseño escalables. Divide la UI en 5 niveles jerarquicos, de lo simple a lo complejo:

```
Átomos → Moléculas → Organismos → Templates → Páginas
```

| Nivel | Definicion | Ejemplos | Reutilizable |
|---|---|---|---|
| **Átomos** | Elementos HTML basicos + estilos. No tienen logica de negocio. | `<Button>`, `<Input>`, `<Label>`, `<Icon>`, `<Badge>` | 100% global |
| **Moléculas** | Grupos simples de atomos con una funcion unica. | `<SearchField>` (Input+Button), `<FormGroup>` (Label+Input+Error) | Alta, entre features |
| **Organismos** | Secciones complejas de UI con multiples moleculas/atomos. | `<Header>` (Logo+Nav+Search), `<UserTable>` (Table+Pagination+Actions) | Media, contexto especifico |
| **Templates** | Layouts sin contenido real. Definen la estructura de pagina. | `<MainLayout>`, `<SidebarLayout>`, `<DashboardLayout>` | Alta, entre paginas |
| **Páginas** | Templates con contenido real. Lo que el usuario ve. | `<UserListPage>`, `<DashboardPage>`, `<LoginPage>` | Baja, una por ruta |

---

## Regla Fundamental: UUID en Componentes

> **OBLIGATORIO.** Los componentes Atomic Design usan `uuid` como prop identificadora, nunca `id` numerico.

```tsx
// CORRECTO — Átomo Button recibe uuid para acciones sobre recursos
<Button
  label="Eliminar"
  resourceUuid="550e8400-e29b-41d4-a716-446655440000"
  onAction={(uuid) => deleteUser(uuid)}
/>

// CORRECTO — Organismo UserTable key basada en uuid
{users.map((user) => (
  <UserRow key={user.uuid} user={user} />
))}

// INCORRECTO
<UserRow key={user.id} user={user} />   // ❌ id es PK numerica
```

---

## Estructura de Carpetas por Framework

### Angular 19 (Standalone)

```
src/app/
├── atoms/                              ← Nivel 1: Átomos
│   ├── button/
│   │   ├── button.component.ts
│   │   ├── button.component.html
│   │   ├── button.component.scss
│   │   └── button.component.spec.ts
│   ├── input/
│   ├── badge/
│   └── icon/
├── molecules/                          ← Nivel 2: Moléculas
│   ├── search-field/
│   │   ├── search-field.component.ts
│   │   ├── search-field.component.html
│   │   ├── search-field.component.scss
│   │   └── search-field.component.spec.ts
│   ├── form-group/
│   └── data-table/
├── organisms/                          ← Nivel 3: Organismos
│   ├── header/
│   │   ├── header.component.ts
│   │   ├── header.component.html
│   │   ├── header.component.scss
│   │   └── header.component.spec.ts
│   ├── user-table/
│   └── sidebar/
├── templates/                          ← Nivel 4: Templates
│   ├── main-layout/
│   └── auth-layout/
├── pages/                              ← Nivel 5: Páginas
│   ├── users/
│   │   ├── user-list/
│   │   │   ├── user-list.page.ts
│   │   │   ├── user-list.page.html
│   │   │   ├── user-list.page.scss
│   │   │   └── user-list.page.spec.ts
│   │   └── user-detail/
│   └── dashboard/
└── shared/                             ← Utilidades (no son atomos)
    ├── directives/
    ├── pipes/
    └── models/
```

### React + Vite

```
src/
├── components/
│   ├── atoms/                          ← Nivel 1: Átomos
│   │   ├── button/
│   │   │   ├── button.tsx
│   │   │   ├── button.styles.ts        // CSS-in-JS o CSS Module
│   │   │   ├── button.test.tsx
│   │   │   └── index.ts               // barrel export
│   │   ├── input/
│   │   ├── badge/
│   │   └── icon/
│   ├── molecules/                      ← Nivel 2: Moléculas
│   │   ├── search-field/
│   │   │   ├── search-field.tsx
│   │   │   ├── search-field.test.tsx
│   │   │   └── index.ts
│   │   ├── form-group/
│   │   └── data-table/
│   ├── organisms/                      ← Nivel 3: Organismos
│   │   ├── header/
│   │   ├── user-table/
│   │   └── sidebar/
│   ├── templates/                      ← Nivel 4: Templates
│   │   ├── main-layout/
│   │   └── auth-layout/
│   └── ui/                             ← shadcn/ui (atomos de libreria)
│       ├── button.tsx
│       └── ...
├── pages/                              ← Nivel 5: Páginas
│   ├── users/
│   │   ├── user-list.page.tsx
│   │   └── user-detail.page.tsx
│   └── dashboard/
└── ...
```

---

## Reglas de Composición

### 1. Un átomo nunca contiene otro átomo directamente

```tsx
// ❌ INCORRECTO — Button contiene Icon internamente (acoplamiento)
<Button icon="trash" label="Eliminar" />

// ✅ CORRECTO — Button recibe children, Icon se pasa desde fuera
<Button variant="danger" onClick={handleDelete}>
  <Icon name="trash" />
  Eliminar
</Button>
```

### 2. Una molécula compone átomos, no otros niveles

```tsx
// SearchField = Molécula (Input + Button)
function SearchField({ onSearch }: { onSearch: (q: string) => void }) {
  return (
    <div className="search-field">
      <Input placeholder="Buscar..." />
      <Button variant="primary" onClick={() => onSearch(query)}>
        <Icon name="search" />
      </Button>
    </div>
  );
}
```

### 3. Un organismo compone moléculas y átomos

```tsx
// Header = Organismo (Logo + Nav + SearchField)
function Header() {
  return (
    <header className="header">
      <Logo />
      <Nav items={navItems} />
      <SearchField onSearch={handleSearch} />
      <UserMenu userUuid={currentUser.uuid} />
    </header>
  );
}
```

### 4. Un template define slots/zones, no contenido

```tsx
// MainLayout = Template (slots para header, sidebar, content)
function MainLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="main-layout">
      <Header />
      <div className="main-layout__body">
        <Sidebar />
        <main className="main-layout__content">
          {children}   {/* ← Pagina se inserta aqui */}
        </main>
      </div>
    </div>
  );
}
```

### 5. Una página rellena un template con contenido real

```tsx
// UserListPage = Pagina (template + datos reales)
function UserListPage() {
  const { data, isLoading, error } = useUsers();

  return (
    <MainLayout>
      <PageTitle title="Usuarios" />
      {isLoading ? <Skeleton /> : <UserTable users={data?.data ?? []} />}
    </MainLayout>
  );
}
```

---

## Atomic Design + BEM (CSS)

Cada nivel de Atomic Design se mapea a un bloque BEM:

| Nivel | BEM Block | Ejemplo |
|---|---|---|
| Átomo | `.btn`, `.input`, `.icon` | `.btn--primary`, `.btn--danger` |
| Molécula | `.search-field`, `.form-group` | `.search-field--compact` |
| Organismo | `.header`, `.user-table` | `.header--transparent` |
| Template | `.main-layout`, `.auth-layout` | `.main-layout--collapsed` |
| Página | No tiene bloque propio (usa template) | - |

```scss
// Ejemplo: Organismo Header con BEM
.header {
  display: flex;
  align-items: center;
  padding: var(--space-4);
  background: var(--color-white);

  &--transparent {
    background: transparent;
  }

  &__logo {
    margin-inline-end: var(--space-6);
  }

  &__nav {
    display: flex;
    gap: var(--space-4);
  }

  &__actions {
    margin-inline-start: auto;  // Empuja al final
  }
}
```

---

## Props API (Interfaz de Componentes)

### Convenciones de Props

| Prop | Tipo | Convencion |
|---|---|---|
| `uuid` / `resourceUuid` | `string` (UUID) | Identificador publico del recurso |
| `items` / `options` | `T[]` | Datos de lista |
| `onAction` / `onSubmit` | `(data) => void` | Callbacks (prefijo `on`) |
| `variant` | `'primary' \| 'secondary' \| 'danger'` | Variante visual del atomo |
| `size` | `'sm' \| 'md' \| 'lg'` | Tamanos predefinidos |
| `isLoading` | `boolean` | Estado de carga |
| `isDisabled` | `boolean` | Estado deshabilitado |
| `error` | `string \| null` | Mensaje de error |
| `children` | `ReactNode` | Contenido anidado (composicion) |

### Ejemplo: Átomo Button con props tipadas

```tsx
interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost';
  size?: 'sm' | 'md' | 'lg';
  isLoading?: boolean;
  resourceUuid?: string;  // UUID del recurso asociado (opcional)
}

function Button({
  variant = 'primary',
  size = 'md',
  isLoading = false,
  resourceUuid,
  children,
  ...props
}: ButtonProps) {
  return (
    <button
      className={`btn btn--${variant} btn--${size}`}
      disabled={isLoading || props.disabled}
      data-resource-uuid={resourceUuid}   {/* ← UUID en data attr */}
      {...props}
    >
      {isLoading ? <Spinner /> : children}
    </button>
  );
}
```

---

## Reglas de Dependencia entre Niveles

```
Página ──► Template ──► Organismo ──► Molécula ──► Átomo
  │            │            │             │            │
  └── Conoce a todos los niveles inferiores ────────────┘
  │            │            │             │            │
  Átomo ──► NO conoce a nadie superior ────────────────┘
```

| Desde | Puede importar | No puede importar |
|---|---|---|
| **Átomo** | Solo otros atomos (ej: Icon dentro de Button via children) | Moleculas, organismos, templates, paginas |
| **Molécula** | Atomos | Otras moleculas, organismos, templates, paginas |
| **Organismo** | Atomos, moleculas | Otros organismos, templates, paginas |
| **Template** | Atomos, moleculas, organismos | Otros templates, paginas |
| **Página** | Todo lo anterior | Otras paginas |

---

## Stories / Documentacion de Componentes

Cada atomo, molecula y organismo debe tener su story/documentacion:

```tsx
// button.stories.tsx
import type { Meta, StoryObj } from '@storybook/react';
import { Button } from './button';

const meta: Meta<typeof Button> = {
  title: 'Átomos/Button',
  component: Button,
  tags: ['autodocs'],
  argTypes: {
    variant: { control: 'select', options: ['primary', 'secondary', 'danger', 'ghost'] },
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
    isLoading: { control: 'boolean' },
    disabled: { control: 'boolean' },
  },
};
export default meta;

type Story = StoryObj<typeof Button>;

export const Primary: Story = { args: { variant: 'primary', children: 'Guardar' } };
export const Danger: Story = { args: { variant: 'danger', children: 'Eliminar' } };
export const Loading: Story = { args: { isLoading: true, children: 'Guardando...' } };
export const WithUUID: Story = {
  args: {
    variant: 'danger',
    resourceUuid: '550e8400-e29b-41d4-a716-446655440000',
    children: 'Eliminar usuario',
  },
};
```

---

## Checklist de Atomic Design

- [ ] Átomos: sin logica de negocio, solo presentacion y estilos
- [ ] Átomos: props `resourceUuid` en componentes que representan o actuan sobre recursos
- [ ] Moléculas: componen 2-5 atomos con una funcion clara
- [ ] Moléculas: no importan otras moleculas
- [ ] Organismos: componen moleculas + atomos, pueden tener estado local
- [ ] Templates: solo slots/layout, sin datos reales
- [ ] Páginas: rellenan templates con datos de API/Store
- [ ] Cada nivel respeta las reglas de dependencia (solo hacia abajo)
- [ ] `key={item.uuid}` en listas (nunca `key={item.id}`)
- [ ] BEM aplicado: `.bloque__elemento--modificador`
- [ ] Variables CSS (`--*`) para theming consistente
- [ ] Stories/Storybook para atomos y moleculas criticos
- [ ] `resourceUuid` en data-attributes para trazabilidad DOM → API

---

> **Version:** `v1.0.0` | **Referencia:** Brad Frost, _Atomic Design_ (2016) | **Adaptado para:** Angular 19, React 19 + Vite
