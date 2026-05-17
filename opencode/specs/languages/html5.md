# HTML5 Language Profile

> **Para agentes AI:** Perfil canonico para HTML5. Define estructura semantica, accesibilidad, SEO, formularios y la regla UUID obligatoria. Cargar junto con `functional-spec.md` y `css.md`.

---

## Regla Fundamental: UUID en Atributos data-*

> **OBLIGATORIO.** Los identificadores de recursos en el DOM usan `data-uuid`, nunca `data-id` numerico. Las PK internas jamas aparecen en el HTML.

```html
<!-- CORRECTO -->
<div data-uuid="550e8400-e29b-41d4-a716-446655440000">
  <h3 data-user-uuid="660e8400-e29b-41d4-a716-446655440001">Nombre</h3>
</div>

<!-- CORRECTO en enlaces -->
<a href="/users/550e8400-e29b-41d4-a716-446655440000">Ver usuario</a>

<!-- INCORRECTO -->
<div data-id="42">...</div>          <!-- ❌ PK numerica -->
<a href="/users/42">...</a>          <!-- ❌ PK numerica -->
```

---

## Estructura Base de Documento

```html
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="description" content="Descripcion de la pagina (max 160 chars)">
  <meta name="theme-color" content="#ffffff">

  <!-- Open Graph -->
  <meta property="og:title" content="Titulo">
  <meta property="og:description" content="Descripcion">
  <meta property="og:type" content="website">

  <title>Pagina | Sitio</title>

  <!-- Preconexiones -->
  <link rel="preconnect" href="https://api.example.com">
  <link rel="preconnect" href="https://fonts.googleapis.com">

  <!-- CSS -->
  <link rel="stylesheet" href="/styles/main.css">

  <!-- Favicon -->
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">
</head>
<body>
  <header>...</header>
  <main>...</main>
  <footer>...</footer>

  <!-- JS al final del body -->
  <script type="module" src="/scripts/main.js"></script>
</body>
</html>
```

---

## Estructura Semantica

```html
<body>
  <!-- Skip link para accesibilidad -->
  <a href="#main-content" class="skip-link">Saltar al contenido principal</a>

  <header>
    <nav aria-label="Navegacion principal">
      <ul>
        <li><a href="/">Inicio</a></li>
        <li><a href="/users">Usuarios</a></li>
      </ul>
    </nav>
  </header>

  <main id="main-content">
    <article>
      <h1>Titulo del articulo</h1>
      <section>
        <h2>Subtitulo</h2>
        <p>Contenido...</p>
      </section>
    </article>

    <aside>
      <h2>Barra lateral</h2>
    </aside>
  </main>

  <footer>
    <p>&copy; 2026 Empresa</p>
  </footer>
</body>
```

---

## Jerarquia de Headings

```
h1 ─── Titulo unico de la pagina (solo 1 por pagina)
  h2 ─── Secciones principales
    h3 ─── Sub-secciones
      h4 ─── Detalles (evitar si es posible)
```

---

## Formularios con UUID

```html
<form id="user-form" novalidate>
  <!-- Campo oculto con UUID cuando es edicion -->
  <input type="hidden" name="uuid" value="550e8400-e29b-41d4-a716-446655440000">

  <div class="form-group">
    <label for="email">Email</label>
    <input
      type="email"
      id="email"
      name="email"
      required
      autocomplete="email"
      placeholder="usuario@ejemplo.com"
      aria-describedby="email-help"
    >
    <small id="email-help" class="form-help">Nunca compartiremos tu email.</small>
    <div class="form-error" role="alert" hidden>Email invalido.</div>
  </div>

  <div class="form-group">
    <label for="name">Nombre</label>
    <input
      type="text"
      id="name"
      name="name"
      required
      minlength="1"
      maxlength="255"
      autocomplete="name"
    >
  </div>

  <button type="submit">Guardar</button>
</form>
```

---

## Tablas con UUID

```html
<table aria-label="Lista de usuarios">
  <thead>
    <tr>
      <th scope="col">Nombre</th>
      <th scope="col">Email</th>
      <th scope="col">Estado</th>
      <th scope="col">Acciones</th>
    </tr>
  </thead>
  <tbody>
    <!-- data-uuid en la fila para identificacion -->
    <tr data-uuid="550e8400-e29b-41d4-a716-446655440000">
      <td>Juan Perez</td>
      <td>juan@example.com</td>
      <td>
        <span class="badge badge--active" role="status">Activo</span>
      </td>
      <td>
        <!-- Enlaces con UUID en path, no en query -->
        <a href="/users/550e8400-e29b-41d4-a716-446655440000">Editar</a>
        <button
          type="button"
          data-uuid="550e8400-e29b-41d4-a716-446655440000"
          data-action="delete-user"
          aria-label="Eliminar a Juan Perez"
        >
          Eliminar
        </button>
      </td>
    </tr>
  </tbody>
</table>
```

---

## Accesibilidad (WCAG 2.1 AA)

| Regla | Implementacion |
|---|---|
| **Skip link** | Primer elemento del body, visible en focus. |
| **Landmarks** | `<header>`, `<main>`, `<footer>`, `<nav>`, `<aside>`. |
| **Headings** | Jerarquia correcta (h1 → h2 → h3). No saltar niveles. |
| **Labels** | Todo `<input>` tiene `<label>` asociado via `for`/`id`. |
| **Alt text** | `<img alt="descripcion">` (decorativas: `alt=""`). |
| **Color contrast** | Ratio minimo 4.5:1 (normal), 3:1 (large text). |
| **Focus visible** | `:focus-visible` outline en elementos interactivos. |
| **ARIA** | Solo cuando HTML nativo no alcanza. Preferir elementos semanticos. |
| **Keyboard** | Todo operable con Tab, Enter, Escape. |
| **Screen reader** | `aria-label`, `aria-describedby`, `aria-live` para contenido dinamico. |
| **Lang** | `<html lang="es">` siempre presente. |

---

## SEO

| Meta Tag | Proposito |
|---|---|
| `<title>` | Unico por pagina, max 60 chars. Formato: `Pagina | Sitio` |
| `<meta name="description">` | Unico por pagina, max 160 chars. |
| `<meta name="robots">` | `index, follow` (default) o `noindex, nofollow`. |
| `<link rel="canonical">` | URL canonica para evitar duplicados. |
| `og:title`, `og:description`, `og:image` | Open Graph para redes sociales. |
| `twitter:card` | `summary_large_image` para Twitter. |

---

## Buenas Practicas

| Practica | Ejemplo |
|---|---|
| **Loading lazy** | `<img loading="lazy" ...>` |
| **Fetch priority** | `<img fetchpriority="high" ...>` para LCP |
| **Responsive images** | `<img srcset="... 2x" ...>` |
| **Prefetch** | `<link rel="prefetch" href="/users">` para navegacion probable |
| **DNS Prefetch** | `<link rel="dns-prefetch" href="//api.example.com">` |
| **Noscript** | `<noscript>JavaScript es necesario para esta aplicacion.</noscript>` |

---

## Checklist de Calidad

- [ ] `<html lang="es">` (o idioma correspondiente)
- [ ] `<meta charset="UTF-8">` en las primeras 1024 bytes
- [ ] `<meta name="viewport">` para responsive
- [ ] Un solo `<h1>` por pagina
- [ ] Jerarquia de headings sin saltos
- [ ] Atributos `data-uuid` en elementos que representan recursos (nunca `data-id` numerico)
- [ ] Rutas con UUID: `href="/users/{uuid}"` (nunca PK)
- [ ] Todo `<input>` tiene `<label>` asociado
- [ ] Imagenes con `alt` (o `alt=""` para decorativas)
- [ ] Formularios sin `id` numerico en campos ocultos
- [ ] Contraste de color suficiente (4.5:1+)
- [ ] Navegable por teclado
- [ ] Validado con [W3C Validator](https://validator.w3.org/)
- [ ] `loading="lazy"` en imagenes fuera del viewport inicial
