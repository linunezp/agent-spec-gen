# Test Case Template

> **Instruccion para agentes AI:** Usa esta plantilla para cada caso de prueba individual. Derivar de `test-plan.md` y `functional-spec.md`. Un caso por archivo o seccion. Formato compatible con QA corporativo.

---

## 1. Identificacion

| Campo | Valor |
|---|---|
| **ID Caso** | `QA-<ISSUEKEY>-NN` |
| **HU Relacionada** | `HU-XX` |
| **Spec Funcional** | `SPEC-<PROY>-<NNN>` |
| **Test Plan** | `TEST-<PROY>-<NNN>` |
| **Tipo** | `Positivo / Negativo / Borde` |
| **Prioridad** | `Alta / Media / Baja` |
| **Estado Inicial** | `Disenado / Automatizado / Ejecutado / Bloqueado` |
| **Autor** | `[agente]` |

---

## 2. Proposito

<!-- 1-2 frases: que se valida y por que es importante -->

---

## 3. Precondiciones

- [ ] El sistema esta en estado `[inicial]`
- [ ] Existen datos de prueba `[especificar]`
- [ ] El usuario tiene rol `[rol]`
- [ ] El token de autenticacion es valido

---

## 4. Datos de Prueba

| Campo | Valor | Notas |
|---|---|---|
| | | |

### Request Body (si aplica)

```json
{
  "field": "value"
}
```

---

## 5. Pasos

| Paso | Accion | Datos de Entrada | Resultado Esperado |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |

---

## 6. Resultado Esperado

### 6.1 Comportamiento
<!-- Describe el resultado esperado desde la perspectiva del usuario/sistema -->

### 6.2 Response (si es API)

```json
{
  "id": "uuid",
  "status": "active"
}
```

### 6.3 Validaciones Especificas

| Validacion | Criterio | Tipo |
|---|---|---|
| Status code | `200` | `exact` |
| Schema | Coincide con OpenAPI | `contract` |
| Header | `Content-Type: application/json` | `exact` |
| Tiempo respuesta | `< 500ms` | `max` |
| Mensaje error | Contiene "invalido" | `contains` |

---

## 7. Resultado Real (post-ejecucion)

| Estado | `Pass / Fail / Skip / Bloqueado` |
|---|---|
| Fecha ejecucion | |
| Commit / Build | |
| Ejecutado por | |
| Evidencia | `[log, screenshot, curl]` |

### Si fallo:

| Causa Raiz | |
|---|---|
| Accion correctiva | |
| Issue relacionado | |

---

## 8. Automatizacion (si aplica)

| Framework | |
|---|---|
| Archivo de test | `tests/test_xxx.py` |
| Comando | `pytest tests/test_xxx.py::test_name -v` |
| Tag / Marcador | `@pytest.mark.smoke` |
| CI Pipeline | `test-smoke` |

---

## 9. Trazabilidad

```
HU-01 (Criterio: Validacion de email)
  └── QA-HU01-01: Email valido (Positivo)
  └── QA-HU01-02: Email sin @ (Negativo)
  └── QA-HU01-03: Email con 255 chars (Borde)
```

---

> **Para el agente:** Al completar, ejecuta `python3 ~/.config/opencode/scripts/state-manager.py <ruta> add-history --agent "qa" --action "caso_prueba_creado" --summary "QA-<ID> tipo=<tipo> prioridad=<prioridad>"`
