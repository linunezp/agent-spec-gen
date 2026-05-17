# CSS3 Language Profile

> **Para agentes AI:** Perfil canonico para CSS3 y SCSS. Define metodologia, convenciones, responsive design, variables y buenas practicas. Cargar junto con `html5.md` y el perfil de framework frontend que corresponda.

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Preprocesador** | SCSS (`.scss`) | CSS puro, PostCSS |
| **Metodologia** | BEM (Block Element Modifier) | ITCSS, SMACSS, CUBE CSS |
| **Framework** | Tailwind CSS v4 (utility-first) | Bootstrap 5, custom |
| **Reset** | `@layer reset` (Tailwind preflight) / `modern-normalize` | - |
| **Responsive** | Mobile-first | Desktop-first (legacy) |
| **Unidades** | `rem` (escalable), `%` (layout), `px` (bordes) | `em` solo para contexto local |
| **Variables** | CSS Custom Properties (`--*`) | SCSS `$variables` |

---

## Metodologia BEM

```scss
// Bloque (componente independiente)
.card { }

// Elemento (parte del bloque, no tiene sentido solo)
.card__header { }
.card__body { }
.card__footer { }

// Modificador (variante del bloque)
.card--featured { }
.card--compact { }
.card__header--highlight { }

// Estados (is-/has-)
.card.is-loading { }
.card.has-error { }

// En HTML
// <div class="card card--featured is-loading">
//   <div class="card__header card__header--highlight">...</div>
// </div>
```

---

## Arquitectura ITCSS (orden de capas)

```
1. Settings       ← Variables, configuracion ($font-size, --color-primary)
2. Tools          ← Mixins, funciones SCSS (@mixin, @function)
3. Generic        ← Reset, normalize, box-sizing
4. Elements       ← Estilos base HTML (h1-h6, p, a, body)
5. Objects        ← Patrones de layout sin estetica (.container, .grid)
6. Components     ← Componentes UI con estetica (.card, .button, .modal)
7. Utilities      ← Clases helper con !important (.u-hidden, .u-text-center)
```

---

## Variables y Theming

```scss
// _variables.scss
:root {
  /* ── Colores ── */
  --color-primary: #2563eb;
  --color-primary-light: #3b82f6;
  --color-primary-dark: #1d4ed8;
  --color-secondary: #64748b;
  --color-success: #22c55e;
  --color-warning: #f59e0b;
  --color-error: #ef4444;

  /* ── Tipografia ── */
  --font-family-base: 'Inter', system-ui, -apple-system, sans-serif;
  --font-family-mono: 'Fira Code', 'Cascadia Code', monospace;
  --font-size-xs: 0.75rem;     /* 12px */
  --font-size-sm: 0.875rem;    /* 14px */
  --font-size-base: 1rem;      /* 16px */
  --font-size-lg: 1.125rem;    /* 18px */
  --font-size-xl: 1.25rem;     /* 20px */
  --font-size-2xl: 1.5rem;     /* 24px */
  --font-size-3xl: 1.875rem;   /* 30px */

  /* ── Espaciado (escala 4px) ── */
  --space-1: 0.25rem;   /*  4px */
  --space-2: 0.5rem;    /*  8px */
  --space-3: 0.75rem;   /* 12px */
  --space-4: 1rem;      /* 16px */
  --space-6: 1.5rem;    /* 24px */
  --space-8: 2rem;      /* 32px */
  --space-12: 3rem;     /* 48px */
  --space-16: 4rem;     /* 64px */

  /* ── Bordes ── */
  --radius-sm: 0.25rem;
  --radius-md: 0.5rem;
  --radius-lg: 0.75rem;
  --radius-full: 9999px;

  /* ── Sombras ── */
  --shadow-sm: 0 1px 2px rgb(0 0 0 / 0.05);
  --shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1);
  --shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1);

  /* ── Layout ── */
  --container-max: 1280px;
  --header-height: 64px;
}
```

---

## Layout Patterns

### Container Centrado
```scss
.container {
  width: 100%;
  max-width: var(--container-max);
  margin-inline: auto;       // centrado horizontal (logical property)
  padding-inline: var(--space-4);
}
```

### Grid Responsive (auto-fill sin media queries)
```scss
.grid-auto {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(min(300px, 100%), 1fr));
  gap: var(--space-6);
}
```

### Sidebar + Content (Grid)
```scss
.layout-sidebar {
  display: grid;
  grid-template-columns: 280px 1fr;
  gap: var(--space-8);
  align-items: start;

  @media (max-width: 768px) {
    grid-template-columns: 1fr;   // Sidebar abajo en mobile
  }
}
```

### Stack (espaciado vertical consistente)
```scss
.stack > * + * {
  margin-block-start: var(--space-4);  // Espacio entre hijos (sin margen al primero)
}
```

---

## Responsive (Mobile-First)

```scss
// Breakpoints
$bp-sm: 640px;
$bp-md: 768px;
$bp-lg: 1024px;
$bp-xl: 1280px;

// Mobile-first: estilos base = mobile, @media = desktop
.card {
  display: block;              // mobile: stacked
  padding: var(--space-4);

  @media (min-width: $bp-md) {
    display: flex;             // desktop: side by side
    padding: var(--space-6);
  }
}

// Container queries (mejor que media queries para componentes)
.card-wrapper {
  container-type: inline-size;
}

.card {
  @container (min-width: 400px) {
    display: flex;             // Se adapta al contenedor, no al viewport
  }
}
```

---

## Formularios

```scss
.form-group {
  display: flex;
  flex-direction: column;
  gap: var(--space-2);
  margin-block-end: var(--space-4);
}

.form-label {
  font-weight: 500;
  font-size: var(--font-size-sm);
  color: var(--color-secondary);
}

.form-input {
  padding: var(--space-2) var(--space-3);
  border: 1px solid var(--color-secondary);
  border-radius: var(--radius-md);
  font-size: var(--font-size-base);
  font-family: inherit;
  transition: border-color 0.15s ease;

  &:focus-visible {
    outline: 2px solid var(--color-primary);
    outline-offset: 2px;
    border-color: var(--color-primary);
  }

  &[aria-invalid="true"],
  &.has-error {
    border-color: var(--color-error);
  }

  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }
}

.form-error {
  color: var(--color-error);
  font-size: var(--font-size-sm);

  &[hidden] {
    display: none;
  }
}
```

---

## Estados y Utilidades

```scss
/* Estados comunes */
.is-loading { cursor: wait; opacity: 0.7; pointer-events: none; }
.is-disabled { opacity: 0.5; pointer-events: none; }
.is-hidden { display: none !important; }
.is-sr-only {  /* Screen reader only */
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}

/* Utilidades */
.u-text-center { text-align: center; }
.u-text-truncate { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.u-visually-hidden { @extend .is-sr-only; }
```

---

## Animaciones y Transiciones

```scss
/* Preferir animaciones respetuosas con prefers-reduced-motion */
@media (prefers-reduced-motion: no-preference) {
  .fade-in {
    animation: fadeIn 0.3s ease-out;
  }

  .btn {
    transition: background-color 0.15s ease, transform 0.1s ease;

    &:active {
      transform: scale(0.97);
    }
  }
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(8px); }
  to   { opacity: 1; transform: translateY(0); }
}

/* Skeleton loader */
.skeleton {
  background: linear-gradient(90deg, #e2e8f0 25%, #f1f5f9 50%, #e2e8f0 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s ease-in-out infinite;
}

@keyframes shimmer {
  0%   { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
```

---

## Buenas Practicas

| Practica | Detalle |
|---|---|
| **Logical properties** | `margin-inline`, `padding-block` (mejor que `left`/`right` para RTL). |
| **No `!important`** | Solo en utilities layer. Resolver especificidad con BEM o capas. |
| **No IDs en CSS** | Usar clases siempre. IDs tienen especificidad muy alta. |
| **`rem` para font-size** | Escalable. No `px` para texto. |
| **`min-height: 100dvh`** | Mejor que `100vh` (maneja barras de navegador mobile). |
| **`gap` en flex/grid** | Mejor que margins entre items. |
| **`aspect-ratio`** | Para mantener proporciones en imagenes/videos. |
| **`clamp()`** | Tipografia fluida: `font-size: clamp(1rem, 2.5vw, 1.5rem)` |
| **`@layer`** | Organizar CSS en capas (reset → base → components → utilities). |

---

## Checklist de Calidad

- [ ] Variables CSS (`--*`) para colores, tipografia, espaciado
- [ ] No hay valores magicos (numeros sueltos sin variable)
- [ ] No hay `!important` fuera de utilities
- [ ] BEM aplicado consistente (`.bloque__elemento--modificador`)
- [ ] Mobile-first (`min-width` media queries)
- [ ] Contraste de color > 4.5:1 (validar con herramienta)
- [ ] `prefers-reduced-motion` respetado
- [ ] `:focus-visible` en todos los elementos interactivos
- [ ] No overflow horizontal en viewport mobile (max-width: 100%)
- [ ] SCSS compilado sin errores
- [ ] CSS final minificado en build de produccion
- [ ] Sin duplicacion de estilos (revisar con DevTools Coverage)
