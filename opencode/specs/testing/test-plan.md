# Test Plan Template

> **Instruccion para agentes AI:** Completa este plan maestro ANTES de derivar casos individuales. Referencia las specs funcional y tecnica. Usa este template para planificar la estrategia de testing completa.

---

## 1. Identificacion

| Campo | Valor |
|---|---|
| **ID Test Plan** | `TEST-<PROY>-<NNN>` |
| **Proyecto** | |
| **Version bajo prueba** | `vX.Y.Z` |
| **Spec Funcional** | `SPEC-<PROY>-<NNN>` |
| **Spec Tecnica** | `TECH-<PROY>-<NNN>` |
| **Autor** | `[agente]` / `[fecha]` |
| **Estado** | `Borrador / En Ejecucion / Finalizado` |

---

## 2. Alcance de Pruebas

### 2.1 Que se prueba
<!-- Funcionalidades, modulos, endpoints, componentes -->

### 2.2 Que NO se prueba
<!-- Exclusiones explicitas y justificacion -->

---

## 3. Estrategia de Testing

### 3.1 Niveles de Prueba

| Nivel | Objetivo | Cobertura | Herramienta | Responsable |
|---|---|---|---|---|
| **Unitarias** | Logica de negocio, validaciones, utilidades | `> 80%` | | `tester` / `dev-automation` |
| **Integracion** | Contratos entre modulos, DB, cache | Endpoints criticos | | `tester` |
| **API / Contrato** | Schemas, status codes, headers | 100% endpoints | | `tester` |
| **E2E** | Happy paths de usuario | Flujos core | | `QA` |
| **Performance** | Tiempos de respuesta bajo carga | Endpoints de alto trafico | | `tester` |
| **Seguridad** | OWASP Top 10 | Critico | | `Rick Hunter` |

### 3.2 Smoke Tests (Validacion Rapida)
<!-- 5-10 pruebas que validan que el sistema "no esta roto" -->
| ID | Descripcion | Endpoint/Componente | Criterio |
|---|---|---|---|
| SMK-01 | | | |
| SMK-02 | | | |

### 3.3 Pruebas de Regresion
<!-- Tests que deben correr en cada release -->
- Suite: `regression`
- Disparador: `Merge a main` / `Tag de release`
- Cobertura: Funcionalidades criticas + bugs corregidos

---

## 4. Datos de Prueba

### 4.1 Fixtures / Seeds

| Dataset | Descripcion | Ubicacion | Contiene |
|---|---|---|---|
| `seed_basic` | Datos minimos funcionales | `tests/fixtures/basic.sql` | 10 usuarios, 5 recursos |
| `seed_edge` | Casos borde | `tests/fixtures/edge.sql` | Usuarios sin rol, strings largos |

### 4.2 Ambientes de Prueba

| Entorno | Datos | Proposito |
|---|---|---|
| `dev` | `seed_basic` | Desarrollo y tests unitarios |
| `qa` | `seed_basic` + `seed_edge` | Pruebas funcionales QA |
| `staging` | Anonimizados de prod | Pre-produccion |

---

## 5. Ejecucion

### 5.1 Comandos

```bash
# Unitarios + Integracion
pytest --cov=src --cov-report=term-missing

# Solo smoke
pytest -m smoke

# Solo regresion
pytest -m regression

# Solo API
pytest tests/api/ --contract

# Performance
k6 run tests/perf/load-test.js
```

### 5.2 Criterios de Aceptacion (Gates)

| Gate | Criterio |
|---|---|
| **Unitarias** | 100% pass, cobertura > 80% |
| **Integracion** | 100% pass |
| **API Contrato** | 0 errores de schema |
| **Lint** | 0 warnings |
| **Build** | Exit 0 |
| **Security Scan** | 0 High/Critical |

---

## 6. Matriz de Trazabilidad

| HU / Requisito | Unitarias | Integracion | E2E | Cobertura |
|---|---|---|---|---|
| HU-01 | `test_xxx.py` | `test_api_xxx.py` | `test_e2e_xxx.py` | Total |
| HU-02 | | | | Parcial |

---

## 7. Riesgos de Testing

| Riesgo | Impacto | Mitigacion |
|---|---|---|
| Datos de prueba insuficientes | `Alto` | Generar fixtures adicionales |
| Timeout en integracion | `Medio` | Aumentar timeouts en CI |
| Inestabilidad de entorno QA | `Alto` | Health check previo a cada corrida |

---

## 8. Reporte de Resultados

### 8.1 Formato de Reporte

```markdown
## Test Run Report
- **Fecha**: 2026-05-17
- **Commit**: abc1234
- **Suite**: regression
- **Resultado**: 95 pass / 2 fail / 1 skip
- **Cobertura**: 87%
- **Fallos criticos**: 2
```

### 8.2 Fallos y Acciones

| ID Test | Fallo | Causa Raiz | Accion |
|---|---|---|---|
| | | | |

---

> **Para el agente:** Al completar, deriva casos individuales con el template `opencode/specs/testing/test-case.md`. Registra con `python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-decision --decision "TEST-<ID> plan generado" --rationale "Plan de testing con N suites y M criterios de gate"`
