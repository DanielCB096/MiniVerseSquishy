# Squishy Tiny World — prueba 9: Escuela + agentes en paralelo

> **Borrador de trabajo para el coordinador.** No sustituye a `README.md` ni a `REPORTE.md`; sirve de guion para redactar ambos. Todo lo que aparece entre `{{...}}` o como «Pendiente de coordinar» debe completarse con datos medidos y verificables antes de cerrar.
>
> **Nombre público:** **Squishy Tiny World** (elegido por Dani). El repositorio conserva el nombre **MiniVerseSquishy**. La experiencia de Roblox sigue **privada** y no se publica en esta prueba.

## 0. Ficha de la prueba (pendiente de coordinar)

| Dato | Valor |
|---|---|
| Fecha local y zona horaria | `{{FECHA}}` · `{{ZONA_HORARIA}}` |
| Rama base y commit | `{{RAMA_BASE}}` · `{{COMMIT_BASE}}` |
| Place local | `{{PLACE_ARCHIVO}}` · `{{PLACE_BYTES}}` bytes · nube `{{PLACE_VERSION}}` |
| SHA-256 del place | `{{PLACE_SHA256}}` |
| Universo y root place | `{{UNIVERSE_ID}}` · `{{ROOT_PLACE_ID}}` |
| Verificación JSON | `evidencia/prueba9/verificacion_prueba9.json` |
| Validación local | `python tools/validar_prueba9.py` → `{{RESULTADO_VALIDADOR}}` |

## 1. Resultado esperado

- La **Escuela Squishy** queda como nueva zona jugable del miniverso, conectada a `{{ZONA_PREVIA}}` mediante `{{CONEXION}}`.
- Aporta **12 squishys exclusivos** (la colección global pasa de 44 a **56**), minijuegos de escuela y aparición rotativa propia.
- El ingreso pasivo máximo con la escuela completa llega a **638/min**; el techo activo de los minijuegos y el techo conjunto se calculan y documentan aparte.
- El trabajo de los agentes `zona`, `datos`, `motores` y `docs` queda registrado con tiempos medidos y un veredicto de ayuda/estorbo respaldado por números.
- **Pendiente de coordinar:** resultado observable final, estado de la integración, versión del place y capturas de cierre.

**Frase de cierre sugerida (rellenar):** «La Escuela Squishy quedó integrada con `{{RESULTADO_QA}}`; consola `{{CONSOLA_FINAL}}`; la experiencia permanece privada.»

## 2. Zona y áreas

Describir la conexión, la plataforma (dimensiones y descendientes), los carteles legibles de cada área y los puntos de interacción. Completar la tabla con lo observado y su captura:

| Área | Qué debe quedar documentado | Dato / evidencia |
|---|---|---|
| **Aula** | Ubicación, pizarrón y estaciones de sumas/palabras | `{{AULA_DETALLE}}` · `{{EVIDENCIA_AULA}}` |
| **Biblioteca** | Estantes, cuento/acertijo y pista escondida | `{{BIBLIOTECA_DETALLE}}` · `{{EVIDENCIA_BIBLIOTECA}}` |
| **Patio** | Elementos de reunión, aparición y acceso | `{{PATIO_DETALLE}}` · `{{EVIDENCIA_PATIO}}` |
| **Cancha** | Deportes o estaciones, cartel y límites | `{{CANCHA_DETALLE}}` · `{{EVIDENCIA_CANCHA}}` |
| **Alberca** | Agua, carriles o zona de nado, cartel | `{{ALBERCA_DETALLE}}` · `{{EVIDENCIA_ALBERCA}}` |
| **Campanario** | Torre, campana, escalera y punto más alto | `{{CAMPANARIO_DETALLE}}` · `{{EVIDENCIA_CAMPANARIO}}` |
| **Carreras de aros** | Circuito, aros, salida/meta y estaciones | `{{AROS_DETALLE}}` · `{{EVIDENCIA_AROS}}` |

- **Pendiente de coordinar:** número total de descendientes, puntos de aparición y celdas activas (`aparicion_rotativa_escuela`), carteles y prompts verificados.
- El validador comprueba que `aparicion_rotativa_escuela.total_puntos` sea **20** si el campo está presente; confirmar también `zonas_y_puntos.total` si se usa ese esquema.

## 3. Minijuegos

Minijuegos a documentar: **sumas**, **palabras**, **cuento/acertijo**, **pista escondida** y **carrera de aros**. Completar la tabla con lo medido; no adelantar valores:

| Minijuego | Qué pide | Recompensa | Tiempo / espera | Observaciones |
|---|---|---|---|---|
| **Sumas** | `{{SUMAS_MECANICA}}` | `{{SUMAS_RECOMPENSA}}` | `{{SUMAS_TIEMPO}}` | `{{SUMAS_OBS}}` |
| **Palabras** | `{{PALABRAS_MECANICA}}` | `{{PALABRAS_RECOMPENSA}}` | `{{PALABRAS_TIEMPO}}` | `{{PALABRAS_OBS}}` |
| **Cuento / acertijo** | `{{CUENTO_MECANICA}}` | `{{CUENTO_RECOMPENSA}}` | `{{CUENTO_TIEMPO}}` | `{{CUENTO_OBS}}` |
| **Pista escondida** | `{{PISTA_MECANICA}}` | `{{PISTA_RECOMPENSA}}` | `{{PISTA_TIEMPO}}` | `{{PISTA_OBS}}` |
| **Carrera de aros** | `{{AROS_MECANICA}}` | `{{AROS_RECOMPENSA}}` | `{{AROS_TIEMPO}}` | `{{AROS_OBS}}` |

- **Pendiente de coordinar:** número de estaciones por minijuego, enfriamientos, requisitos, reintentos y total de estaciones (`minijuegos.total_estaciones` o equivalente positivo).
- **Recordatorio obligatorio:** las respuestas de sumas, palabras, cuento/acertijo y pista escondida viven **solo** en `ServerScriptService.EscuelaDatos`; **no se replican** al cliente. El cliente muestra enunciado/estado y envía la acción; el servidor valida respuesta, recompensa y tiempos.
- No publicar respuestas en `ReplicatedStorage`, `StarterGui`, scripts de cliente ni en la documentación. Si el motor reutiliza datos de otra zona, explicar la separación sin revelar soluciones.

## 4. Colección 12/56

- **Escuela:** 12 squishys exclusivos nuevos; la colección global queda en **56** (20 cocina + 12 zoo + 12 granja + 12 escuela).
- **Pendiente de coordinar:** nombres, IDs, rarezas, ingreso por minuto, área de aparición, arquetipos/plantillas y distribución por rareza. Fuente: `catalogo_escuela` del JSON y el catálogo real.
- **Comprobación:** `catalogo_escuela.total_exclusivos` debe ser **12**. Documentar la vitrina de escuela (`{{VITRINA_ESCUELA}}` plazas, `{{VITRINA_ESCUELA_EXHIBIDOS}}` exhibidos en QA).
- **Aparición rotativa:** `{{CELDAS_ACTIVAS}}` celdas activas, pesos `{{PESOS_RAREZA}}`, reaparición `{{DEMORAS}}`, bonus `{{BONUS}}`; épico y legendario en `{{PUNTOS_EXCLUSIVOS}}`.

| Rareza | Nº de exclusivos | Ingreso/min total | Reglas o puntos |
|---|---:|---:|---|
| Común | `{{N_COMUN}}` | `{{ING_COMUN}}` | `{{REGLA_COMUN}}` |
| Raro | `{{N_RARO}}` | `{{ING_RARO}}` | `{{REGLA_RARO}}` |
| Épico | `{{N_EPICO}}` | `{{ING_EPICO}}` | `{{REGLA_EPICO}}` |
| Legendario | `{{N_LEGENDARIO}}` | `{{ING_LEGENDARIO}}` | `{{REGLA_LEGENDARIO}}` |

## 5. Economía

- **Pasivo con escuela:** cocina 200/min + zoo 146/min + granja 146/min + escuela `{{PASIVO_ESCUELA}}`/min = **638/min** en el HUD con la colección completa. Para que el total sea 638/min, la escuela debe aportar 146/min; confirmarlo contra el catálogo y el JSON.
- **Techo activo de los minijuegos de la escuela:** `{{TECHO_ACTIVO_ESCUELA}}`/min, con supuestos `{{MODELO_ESCUELA}}`. Se calcula **aparte** del pasivo; el HUD solo muestra el pasivo y el techo no es una tasa automática.
- **Techo conjunto:** 638 + techo activo = `{{TECHO_CONJUNTO_ESCUELA}}`/min. Debe explicarse la fórmula y que es un techo teórico de flujo continuo, no ingreso garantizado.
- **Tiempos de compra / tienda:** `{{TIEMPOS_TIENDA}}`; si no cambian precios, indicarlo y anexar tabla solo si aporta.
- El validador comprueba la suma del pasivo (`total_hud_por_minuto` = cocina + zoo + granja + escuela), `total_exclusivos` 12, totales de estaciones positivos y `total_puntos` 20 si existe; no impone valores de economía activa.

## 6. Regla 1: reutilización vs nuevos

**Pendiente de coordinar:** completar con la auditoría real (`regla1_auditoria` del JSON) y el diff de la rama; no afirmar reutilización sin verificarla.

| Categoría | Archivos | Qué se reutilizó o cambió | Líneas (+/−) / evidencia |
|---|---|---|---|
| Reutilizados sin cambios | `{{ARCHIVOS_REUTILIZADOS}}` | `{{DETALLE_REUTILIZADOS}}` | 0 |
| Modificados | `{{ARCHIVOS_MODIFICADOS}}` | `{{DETALLE_MODIFICADOS}}` | `{{LINEAS_MODIFICADOS}}` |
| Nuevos | `{{ARCHIVOS_NUEVOS}}` | `{{DETALLE_NUEVOS}}` | `{{LINEAS_NUEVOS}}` |
| Guardado / persistencia | `{{ARCHIVO_GUARDADO}}` | Versión, almacén, clave `User_<UserId>`, campos aditivos | `{{DETALLE_GUARDADO}}` |

- Confirmar que la escuela aporta mapa, catálogo y datos, y que reutiliza los motores existentes en lugar de copiarlos.
- Si `Guardado` cambia de versión o suma campos, documentar migración, saneamiento y compatibilidad con perfiles previos.
- `EscuelaDatos` en `ServerScriptService` debe quedar fuera de lo replicado; indicar dónde se valida.

## 7. Antitrampa

**Pendiente de coordinar:** nombres exactos de remotos/acciones, respuestas del servidor y saldos antes/después. Debe probarse, como mínimo:

| Intento | Qué debe hacer el servidor | Respuesta observada | Efecto observado |
|---|---|---|---|
| **Respuesta falsa** | Rechazar una respuesta incorrecta o un `ok=true` fabricado; validar contra `EscuelaDatos` | `{{ANTITRAMPA_RESPUESTA_FALSA}}` | `{{EFECTO_RESPUESTA_FALSA}}` |
| **Recompensa inventada** | Ignorar `monedas`, `recompensa`, `items` o `cantidad` añadidos al payload y pagar solo el catálogo | `{{ANTITRAMPA_RECOMPENSA}}` | `{{EFECTO_RECOMPENSA}}` |
| **Saltar tiempos** | Usar el reloj del servidor y rechazar reclamos antes de tiempo; ignorar `tiempo=0`, `listoEn=0` o banderas de salto | `{{ANTITRAMPA_TIEMPOS}}` | `{{EFECTO_TIEMPOS}}` |

- Registrar también validaciones de sesión/perfil, distancia, cooldown, estación y acción permitidas, si aplican.
- Comparar saldo e inventario antes y después de cada intento; incluir el resultado en `antitrampa` del JSON.

## 8. Agentes en paralelo (sección central)

Cuatro agentes trabajaron en paralelo: **`zona`**, **`datos`**, **`motores`** y **`docs`**. Completar cada celda con evidencia verificable; el coordinador es responsable de validar las marcas de tiempo.

| Agente | Rama / worktree | Archivos | Tarea | Inicio | Fin | Duración | Commit | Estado | Observaciones |
|---|---|---|---|---|---|---|---|---|---|
| `zona` | `{{RAMA_WORKTREE_ZONA}}` | `{{ARCHIVOS_ZONA}}` | `{{TAREA_ZONA}}` | `{{INICIO_ZONA}}` | `{{FIN_ZONA}}` | `{{DURACION_ZONA}}` | `{{COMMIT_ZONA}}` | `{{ESTADO_ZONA}}` | `{{OBS_ZONA}}` |
| `datos` | `{{RAMA_WORKTREE_DATOS}}` | `{{ARCHIVOS_DATOS}}` | `{{TAREA_DATOS}}` | `{{INICIO_DATOS}}` | `{{FIN_DATOS}}` | `{{DURACION_DATOS}}` | `{{COMMIT_DATOS}}` | `{{ESTADO_DATOS}}` | `{{OBS_DATOS}}` |
| `motores` | `{{RAMA_WORKTREE_MOTORES}}` | `{{ARCHIVOS_MOTORES}}` | `{{TAREA_MOTORES}}` | `{{INICIO_MOTORES}}` | `{{FIN_MOTORES}}` | `{{DURACION_MOTORES}}` | `{{COMMIT_MOTORES}}` | `{{ESTADO_MOTORES}}` | `{{OBS_MOTORES}}` |
| `docs` | `{{RAMA_WORKTREE_DOCS}}` | `{{ARCHIVOS_DOCS}}` | `{{TAREA_DOCS}}` | `{{INICIO_DOCS}}` | `{{FIN_DOCS}}` | `{{DURACION_DOCS}}` | `{{COMMIT_DOCS}}` | `{{ESTADO_DOCS}}` | `{{OBS_DOCS}}` |

### Protocolo de medición

1. **Marcas de tiempo.** El coordinador registra `inicio` y `fin` de cada agente en UTC o en hora local; indicar cuál y la zona horaria (p. ej. `America/Mexico_City`) y no mezclar bases. Formato recomendado: ISO 8601 (`AAAA-MM-DDTHH:MM:SS-06:00` o `...Z`). Criterio para esperas o integración: `{{CRITERIO_ESPERAS}}`.
2. **Duración individual.** `fin − inicio` por agente. Anotar si es tiempo de pared o activo y de dónde sale la marca (log del agente, commit, registro del coordinador): `{{FUENTE_MARCAS}}`.
3. **Tiempo total real.** De `inicio` del primer agente a la **integración final** (último commit o verificación de cierre del coordinador): `max(fin) − min(inicio)`, indicando qué marca se usó como fin: `{{MARCA_INTEGRACION_FINAL}}`. Valor: `{{TIEMPO_TOTAL_REAL}}`.
4. **Estimado en serie.** Suma de las duraciones individuales si los cuatro agentes se hubieran ejecutado uno tras otro: `Σ(fin_i − inicio_i) = {{ESTIMADO_EN_SERIE}}`. Si no hay marcas fiables, usar estimación por tarea y decir explícitamente que es estimación: `{{METODO_ESTIMACION_SERIE}}`.
5. **Paralelismo.** Medir el solapamiento real de los intervalos `[inicio_i, fin_i]`. Reportar la fórmula usada y el resultado `{{PARALELISMO}}`: minutos con ≥2 agentes activos, porcentaje de la unión de intervalos con ≥2 activos, o `1 − (tiempo total real / estimado en serie)`; aclarar si excluye esperas o integración.
6. **Ayuda o estorba, con números.** Veredicto `{{VEREDICTO_AYUDA_ESTOORBA}}` respaldado por: conflictos de integración `{{N_CONFLICTOS}}` (archivos: `{{ARCHIVOS_EN_CONFLICTO}}`), retrabajo o correcciones posteriores `{{N_RETRABAJO}}`, tiempo de integración `{{TIEMPO_INTEGRACION}}` y bloqueos `{{BLOQUEOS}}`. Si ayudó, comparar el ahorro frente al estimado en serie; si estorbó, cuantificar el sobrecoste.

| Métrica | Fórmula o criterio | Valor |
|---|---|---|
| Tiempo total real | `max(fin) − min(inicio)` hasta integración final | `{{TIEMPO_TOTAL_REAL}}` |
| Estimado en serie | `Σ duraciones individuales` o estimación por tarea | `{{ESTIMADO_EN_SERIE}}` |
| Paralelismo | `{{FORMULA_PARALELISMO}}` | `{{PARALELISMO}}` |
| Conflictos | Merges con conflicto y archivos pisados | `{{N_CONFLICTOS}}` |
| Retrabajo | Correcciones posteriores a la integración | `{{N_RETRABAJO}}` |
| Veredicto ayuda/estorba | `{{CRITERIO_VEREDICTO}}` | `{{VEREDICTO_AYUDA_ESTOORBA}}` |

## 9. QA: dos sesiones

**Pendiente de coordinar:** almacén QA aislado `{{ALMACEN_QA}}`, perfil inicial `{{PERFIL_QA}}` y clave `User_<UserId>`. No usar el perfil de producción para llenar colecciones.

| Sesión | Qué se probó | Resultado medido | Saldo / estado final | Evidencia |
|---|---|---|---|---|
| **Sesión 1** | `{{QA_S1_PRUEBAS}}` | `{{QA_S1_RESULTADO}}` | `{{QA_S1_FINAL}}` | `{{QA_S1_CAPTURA}}` |
| **Sesión 2** | `{{QA_S2_PRUEBAS}}` | `{{QA_S2_RESULTADO}}` | `{{QA_S2_FINAL}}` | `{{QA_S2_CAPTURA}}` |

- **Sesión 1:** documentar acciones reales, aciertos/fallos, recompensas, estado persistido y lectura directa de DataStore (`{{DS_S1}}`).
- **Sesión 2:** reiniciar Play y confirmar restauración de monedas, colección, vitrina, progreso y tiempos pendientes (`{{DS_S2}}`); consola `{{CONSOLA_QA}}`.
- Si algún minijuego o variante no se ejecutó completo, listarlo en Límites y no presentarlo como validado.

## 10. Regresión

**Pendiente de coordinar:** cargar el perfil real de producción sin datos QA y comparar antes/después; nunca llenar colecciones reales con debug.

| Comprobación | Antes / referencia | Después | Estado |
|---|---|---|---|
| Perfil de producción (sin QA) | `{{PROD_ANTES}}` | `{{PROD_DESPUES}}` | `{{PROD_ESTADO}}` |
| Cocina, zoo y granja | `{{ZONAS_ANTES}}` | `{{ZONAS_DESPUES}}` | `{{ZONAS_ESTADO}}` |
| Casa, tienda, reto diario y sonido | `{{SISTEMAS_ANTES}}` | `{{SISTEMAS_DESPUES}}` | `{{SISTEMAS_ESTADO}}` |
| HUD, guardado y consola | — | `{{CONSOLA_FINAL}}` | `{{CONSOLA_ESTADO}}` |

- Confirmar que la escuela no altera las zonas previas, la versión del perfil ni la clave `User_<UserId>`; si hay campos nuevos, indicar que son aditivos.
- Registrar consola de servidor y cliente; el cierre exige **0 errores**.

## 11. Evidencia

- JSON: `evidencia/prueba9/verificacion_prueba9.json`; mínimo **8** entradas, cada una con `archivo`, `bytes` y `sha256` verificados contra el archivo real bajo `evidencia/prueba9/`.
- Place local: `{{PLACE_ARCHIVO}}` — `{{PLACE_BYTES}}` bytes — SHA-256 `{{PLACE_SHA256}}`; debe coincidir con `place` del JSON.
- Validación: `python tools/validar_prueba9.py` debe terminar con `RESULTADO: OK`; adjuntar resumen en `{{SALIDA_VALIDADOR}}`.
- Etiquetar cada captura como Edición, Cliente real, solo HUD o preview de Studio; un preview no es captura de runtime.

| # | Archivo | Tipo | Qué muestra | Verificación |
|---|---|---|---|---|
| 01 | `{{EVIDENCIA_01}}` | `{{TIPO_01}}` | `{{DESC_01}}` | `{{VERIF_01}}` |
| 02 | `{{EVIDENCIA_02}}` | `{{TIPO_02}}` | `{{DESC_02}}` | `{{VERIF_02}}` |
| 03 | `{{EVIDENCIA_03}}` | `{{TIPO_03}}` | `{{DESC_03}}` | `{{VERIF_03}}` |
| 04 | `{{EVIDENCIA_04}}` | `{{TIPO_04}}` | `{{DESC_04}}` | `{{VERIF_04}}` |
| 05 | `{{EVIDENCIA_05}}` | `{{TIPO_05}}` | `{{DESC_05}}` | `{{VERIF_05}}` |
| 06 | `{{EVIDENCIA_06}}` | `{{TIPO_06}}` | `{{DESC_06}}` | `{{VERIF_06}}` |
| 07 | `{{EVIDENCIA_07}}` | `{{TIPO_07}}` | `{{DESC_07}}` | `{{VERIF_07}}` |
| 08 | `{{EVIDENCIA_08}}` | `{{TIPO_08}}` | `{{DESC_08}}` | `{{VERIF_08}}` |

- Enlazar cada archivo con ruta relativa desde README/REPORTE; el validador revisa los enlaces de README, REPORTE, el concepto y los `REPORTE_prueba*.md`.

## 12. Límites

- La experiencia permanece **privada**; no se publica ni se cambia su visibilidad en esta prueba.
- **Pendiente de coordinar:** alcance no cubierto (multijugador, intercambio, Robux, canción u otros): `{{LIMITACIONES_ALCANCE}}`.
- **Pendiente de coordinar:** limitaciones de captura o de QA (p. ej. visor del capturador, sesiones, variantes no ejecutadas): `{{LIMITACIONES_CAPTURA}}`.
- El techo activo de la escuela y el techo conjunto son teóricos y no una tasa automática del HUD; repetir la aclaración si aplica.
- Si algún minijuego quedó implementado pero sin prueba exitosa en QA, decirlo aquí y no presentarlo como validado.

## 13. Lista de verificación para el cierre

- [ ] Reemplazar todos los `{{...}}` y «Pendiente de coordinar» en README/REPORTE; retirar o actualizar este borrador en el árbol final.
- [ ] Verificación JSON en `evidencia/prueba9/verificacion_prueba9.json`, con todas las secciones superiores requeridas y `prueba: 9`.
- [ ] `python tools/validar_prueba9.py` termina con `RESULTADO: OK` (0 errores).
- [ ] Hashes: `bytes` y `sha256` de cada evidencia y del place coinciden con los archivos reales; `place` actualizado a la versión final.
- [ ] Enlaces relativos de README, REPORTE, concepto y `REPORTE_prueba*.md` resuelven; sin espacios al final de línea en README/REPORTE.
- [ ] Sin secretos, rutas locales personales ni IDs de usuario numéricos en README, REPORTE, JSON o código listado en `hashes_codigo` (usar `User_<UserId>`).
- [ ] QA de dos sesiones documentada y consola con **0 errores** (servidor y cliente) en QA y regresión.
- [ ] Regresión de producción registrada sin llenar colecciones reales con debug.
- [ ] Commit final integrado en `main` por el coordinador, con los cuatro agentes y el reporte final.
- [ ] Árbol de GitHub verificado en `main` contra el commit final: archivos, JSON, hashes y último commit.
- [ ] Experiencia sigue **privada**: no se publicó, no se cambió la visibilidad y no se añadieron Robux, intercambio ni canción.
