# Functional Specification Template

> **Instruccion para agentes AI:** Rellena este template a partir de historias Jira, feedback de producto o documentacion de negocio. Elimina secciones que no apliquen. Marca supuestos explicitamente como `[ASUNCION]`.

---

## 1. Identificacion

| Campo | Valor |
|---|---|
| **ID Spec** | `SPEC-<PROY>-<NNN>` |
| **Titulo** | |
| **Version** | `1.0.0` |
| **Autor** | `[agente]` / `[fecha]` |
| **Estado** | `Borrador / Revisado / Aprobado` |
| **Jira Epic/HU** | `KEY-XXX` |
| **Stakeholders** | |

---

## 2. Contexto y Objetivos

### 2.1 Proposito
<!-- Explica en 1-2 parrafos que problema resuelve y para quien. -->

### 2.2 Objetivos SMART
<!-- Especifico, Medible, Alcanzable, Relevante, Temporal -->
1. 
2. 
3. 

### 2.3 No-objetivos (Out of Scope)
<!-- Lo que explicitamente NO se incluye en esta spec. -->
- 

---

## 3. Historias de Usuario

### HU-01: [Titulo]
**Como** [rol]  
**Quiero** [accion/necesidad]  
**Para** [beneficio/valor]  

**Criterios de Aceptacion:**
- [ ] Criterio 1
- [ ] Criterio 2
- [ ] Criterio 3

**Notas tecnicas / diseno:**  
<!-- Diagramas, flujos, reglas de negocio -->

### HU-02: [Titulo]
<!-- Repetir estructura -->

---

## 4. Requisitos Funcionales

| ID | Requisito | Prioridad | HU | Notas |
|---|---|---|---|---|
| FR-001 | | `Alta/Media/Baja` | HU-01 | |
| FR-002 | | | | |

---

## 5. Reglas de Negocio

| ID | Regla | Condicion | Accion | Excepciones |
|---|---|---|---|---|
| BR-001 | |
| BR-002 | |

---

## 6. Flujos Principales

### 6.1 Happy Path
<!-- Describe el flujo ideal paso a paso. Usar diagrama Mermaid si ayuda. -->

```mermaid
sequenceDiagram
    Actor->>Sistema: Accion
    Sistema-->>Actor: Respuesta
```

### 6.2 Flujos Alternativos y de Error

| Escenario | Disparador | Flujo | Resultado |
|---|---|---|---|
| Error validacion | | | |
| Timeout | | | |
| Sin permisos | | | |

---

## 7. Modelo de Datos (Conceptual)

| Entidad | Atributos Clave | Relaciones |
|---|---|---|
| | | |

---

## 8. UX / Interfaz de Usuario

### 8.1 Pantallas / Vistas
- **Vista 1**: [Descripcion, elementos clave, validaciones]
- **Vista 2**: 

### 8.2 Mensajes y Notificaciones
| ID | Tipo | Gatillo | Contenido | Canal |
|---|---|---|---|---|
| MSG-001 | `Exito/Error/Warning/Info` | | | `Toast/Modal/Email/Push` |

---

## 9. Seguridad y Permisos

| Recurso | Roles Permitidos | Validaciones |
|---|---|---|
| | | |

---

## 10. Integraciones

| Sistema Externo | Tipo | Datos Intercambiados | Sinc/Async |
|---|---|---|---|
| | `API REST / GraphQL / Webhook / Cola` | | |

---

## 11. Criterios de Prueba (High-Level)

<!-- Referencia al spec de testing para detalle completo -->
- [ ] Smokes: 
- [ ] Regresion: 
- [ ] Perf/Carga: 

---

## 12. Riesgos y Supuestos

| Riesgo / Asuncion | Impacto | Probabilidad | Mitigacion |
|---|---|---|---|
| | `Alto/Medio/Bajo` | `Alta/Media/Baja` | |

---

## 13. Firmas y Revisiones

| Rol | Nombre | Fecha | Firma |
|---|---|---|---|
| Autor | | | |
| Revisor Tecnico | | | |
| Product Owner | | | |
| QA | | | |

---

> **Para el agente:** Al completar, ejecuta `python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-decision --decision "SPEC-<ID> generado" --rationale "Spec funcional completa con N HU y M requisitos"`
