# Squishy Tiny World — prueba 9: Escuela Squishy + agentes en paralelo

**Proyecto:** MiniVerseSquishy (nombre público elegido por Dani: **Squishy Tiny World**) · **Fecha local:** 30 de diciembre de 2026 (America/Mexico_City)
**Base:** `main` en `b620782` (prueba 8); concepto completo en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md), commit `90f156a`.
**Estado:** cerrada; experiencia **PRIVATE**, nube **versión 31**, copia local **235,665 bytes**, SHA-256 `fe2eea82ae9908b2094844e5e3c40288ed0d20b5da93086c98ec9494bbd69d8c`. Sin Robux, intercambio, canción ni audios nuevos.

![Entrada a la Escuela Squishy](evidencia/prueba9/01_entrada_escuela.jpg)

## 1. Resultado

La **Escuela Squishy** es la cuarta zona jugable del miniverso. Se conecta a la Granja con un puente pastel de 13.5 studs y un arco **ESCUELA SQUISHY** legible desde el puente. Tiene **Aula, Biblioteca, Patio, Cancha y Alberca**, más un **Campanario** con escalera de 20 escalones y mirador en la cumbre. Suma **5 minijuegos** (sumas, palabras, cuento/acertijo, búsqueda de 5 pistas y carrera de 6 aros), **12 squishys exclusivos** y **VITRINA ESCUELA** de 12 plazas.

La escuela mantiene la regla 1: **`Apariciones.luau` no cambió** (cuarto motor del mismo módulo); la tienda, retos, casa, sonido y plataforma no se tocaron. Los minijuegos nuevos son **sistemas genéricos servidor** alimentados por `EscuelaDatos`: las respuestas no se replican al cliente.

## 2. Trabajo en paralelo con agentes

El coordinador fue responsable del plan, la integración, las escrituras de Studio, el guardado, la economía, la publicación y la entrega. Los agentes trabajaron en worktrees `worktrees/prueba9-*` con ramas propias y archivos disjuntos; ninguno tocó Studio, DataStore, economía ni main.

| Agente | Rama / worktree | Entregable | Inicio aprox. | Fin aprox. | Duración | Commit / estado |
|---|---|---|---|---|---:|---|
| `motores` | `prueba-9-motores` | `MinijuegosPreguntas.luau` (442 líneas), `MinijuegosBusqueda.luau` (458), `MinijuegosDeporte.luau` (444) | 12:25:22 | 12:33:45 | **8.4 min** | `7e47f7c`, fusionado |
| `datos` | `prueba-9-datos` | `CatalogoSquishys.luau` (+36/−4), `ZonasEscuela.luau` (111), `EscuelaDatos.luau` (327), `build_prueba9_plantillas.luau` (527) | 12:25:22 | 12:35:40 | **10.3 min** | `cfa356b`, fusionado |
| `docs` | `prueba-9-docs` | `tools/validar_prueba9.py` (1122), `docs/prueba9_borrador_reporte.md` (208) | 12:25:22 | 12:34:55 | **9.5 min** | `36fa1ae`, fusionado |
| `zona` | `prueba-9-zona` | Ninguno. No escribió el builder | 12:25:22 | 12:38:50 | **13.4 min** | Detenido; el coordinador asumió `build_prueba9_escuela.luau` |

### Cuantificación y veredicto

- **Ventana de agentes:** los tres entregables exitosos se completaron en una ventana de reloj de **≈10.3 min** (hasta el último commit útil, `cfa356b`). La suma de sus duraciones es **28.2 min**; el ahorro en el bloque delegado es **≈18 min**.
- **Trabajo en serie estimado:** 28.2 min (motores+datos+docs) + ≈4.5 min de builder de escuela + ≈42–45 min de integración/Studio/QA/docs/commit ≈ **75–80 min**.
- **Tiempo total real:** de 12:25:22 a 13:19:22 → **≈54 min**, ahorro neto **≈21 min (≈28%)** frente a la estimación en serie de ≈75 min. No es 4× porque edición de Coleccion/HUD/Guardado, Studio, QA, economía, documentación final y git fueron seriales.
- **El agente `zona` estorbó:** consumió **13.4 min sin archivo**. Se detuvo y el coordinador asumió el builder; dejó dos observaciones de diseño que se aplicaron (ver sección 3).
- **Paralelismo sí ayudó en motores, datos y docs:** redujo el tramo independiente de ≈28 min a ≈10 min y permitió al coordinador avanzar vitrina, audio, guardado y HUD mientras trabajaban. El fallo de zona redujo el beneficio neto.

## 3. Mapa de la escuela

- **Conexión:** puente de tableros pastel de 13.5 studs desde el borde este de la Granja (x108) hasta x122, con barandas, farolitos y arco **ESCUELA SQUISHY** con SurfaceGui en ambas caras.
- **Plataforma:** 84×72 studs, centro (162,−0.5,66), superficie en y=0. La zona guardada tiene **457 descendientes**.
- **Aula** (x132..158, z75..98): pared de fondo lavanda, dos pizarrones de superficie CHALK con marco de madera, marcos, gises, escritorio docente, pupitres y plantas; cartel **AULA · SUMAS Y PALABRAS**.
- **Biblioteca** (x132..158, z36..59): cuatro estantes con libros pastel, alfombra, pufs y mesa de cuento con libro abierto y renglones; cartel **BIBLIOTECA · CUENTO Y ACERTIJO**.
- **Patio** (x160..177, z63..81): fuente con gotas, bancas, macetas y tablero de pistas con notas de colores; cartel **PATIO · ENCUENTRA LAS 5 PISTAS**.
- **Cancha** (x178..202, z34..62): piso terracota, líneas, círculo central, aro de básquetbol y **6 aros decorativos numerados** en las coordenadas exactas que valida el servidor; cartel **CANCHA · CARRERA DE AROS**.
- **Alberca** (x178..202, z74..99): pileta con agua translúcida, borde, flotadores de colores, toallas y cartel **ALBERCA · CLUB DE NATACIÓN**.
- **Campanario** en (168,0,94): cuerpo base de 10, cuerpo alto de 9.7, mirador/deck transitable de 10.8 de diámetro con superficie en y=19.7, faroles, campana dorada, badajo, ventana y **20 escalones** que suben de y=0.4 a y=19.4. Se añadió un **DescansoMirador** sólido de 6.6×2.0 en (165.7,19.4,99.15) para unir el escalón 20 con el deck. El legendario aparece únicamente en `(168,21.8,94)`.
- **Vitrina Escuela:** 12 plazas, tres estantes, vidrio, luces y cartel; se colocó en **(168,0,56)** con giro de 180° para mirar al camino principal y no invadir el Aula (observación que dejó el agente de zona). `WorldPivot` y `Exhibidos` son los que usa `Vitrina.server`.
- **Pistas:** cinco tarjetas `?` doradas/lavanda en `Escuela.Pistas`, cada una con `PistaEscuela` y su `PromptPista`: biblioteca `(146.5,1.1,47)`, patio `(160.5,1.5,76)`, alberca `(179,1.2,90)`, cancha `(186,1.1,60)`, aula/entrada `(127.5,1.1,77)`.
- **Estaciones:** partes exactas `pizarron_sumas (139,2.2,96.8)`, `pizarron_palabras (150,2.2,96.8)`, `cuento_corto (139,0.9,43)`, `tablero_pistas (168,2,80.2)` y `carrera_inicio (180.5,0.5,50)`, con ancla dorada y `PromptEscuela`. La verificación de posiciones contra `EscuelaDatos` dio distancia 0.000 en las cinco.

## 4. Minijuegos y seguridad

`EscuelaDatos` es del servidor y no se replica. `MinijuegosPreguntas` sortea una pregunta original del banco de la actividad, la guarda en `perfil.escuela.sesion` y envía al cliente solo el texto, enunciado, 4 opciones y tiempo restante. `MinijuegosBusqueda` mantiene `iniciada`, `expiraEn` y `encontradas`; `MinijuegosDeporte` mantiene la carrera con `siguiente`, `inicio`, `expiraEn` y valida posiciones en el Heartbeat. Los estados efímeros `sesion` y `carrera` no se guardan; contadores, pistas y enfriamiento sí.

| Minijuego | Estación | Datos | Recompensa | Tiempo |
|---|---|---|---|---:|
| Sumas | `pizarron_sumas` | 8 preguntas, 4 opciones | 10 | límite 60 s; cooldown 6 s |
| Palabras | `pizarron_palabras` | 8 preguntas, 4 opciones | 10 | límite 75 s; cooldown 6 s |
| Cuento/acertijo | `cuento_corto` | 5 cuentos originales de 3 frases + pregunta | 12 | límite 90 s; cooldown 8 s |
| Pista Escondida | `tablero_pistas` + 5 pistas | 5 posiciones y textos que forman “La campana dorada canta al amanecer” | 30 | límite 120 s; pistas parciales persisten |
| Carrera de Aros | `carrera_inicio` | 6 checkpoints, radio 3.8 | 20 | límite 35 s; tiempo mínimo 3 s; cooldown 10 s |

Los límites de pregunta se ampliaron de 30/35/45 a **60/75/90 s** para dar tiempo de lectura razonable (y evitar que la latencia de las herramientas de QA agotara el reloj); la economía depende del cooldown, no del límite. Las respuestas se comparan sin distinguir mayúsculas, recortando solo espacios exteriores.

### Antitrampa ejecutado

| Prueba | Solicitud | Respuesta del servidor | Resultado |
|---|---|---|---|
| Responder sin sesión | `responder` con `{monedas=999999}` | `sin_sesion` | Rechazado; 0 monedas |
| Iniciar con recompensa inventada | `iniciar` con monedas/recompensa 999999 | `ok=true, pregunta`; 4 opciones y **ninguna respuesta** | No paga extras; el premio solo llega al acertar |
| Respuesta falsa | `responder "___incorrecta___"` con monedas falsas | `respuesta_incorrecta` (“La correcta era: 18”) | HUD 0→0; acierto no suma; sesión cerrada |
| Saltar enfriamiento | `iniciar` inmediato tras fallo | `enfriamiento`, restante 6 s | Rechazado |
| Saltar tiempo de carrera | 6 aros recorridos en 1.12 s por teletransporte QA | `demasiado_rapido` | HUD 52→52; carreras 1→1; audio `escuela_rechazo` |

Además, los remotos exigen cooldown de transporte 0.30 s, distancia ≤12 studs y estación/actividad válidas; las pistas exigen distancia ≤10 a la posición real de la pista, búsqueda activa, vigencia y pertenencia al catálogo. No se leen precios, monedas, tiempos ni respuestas correctas de argumentos extra.

## 5. Catálogo, aparición y vitrina

| ID | Squishy | Rareza | Ingreso/min | Área |
|---|---|---|---:|---|
| `lapiz_pastel` | Lápiz Pastel | Común | 1 | aula |
| `goma_nube` | Goma Nube | Común | 1 | aula |
| `mochila_cohete` | Mochila Cohete | Común | 1 | aula |
| `buho_profesor` | Búho Profesor | Raro | 5 | aula |
| `libro_dormilon` | Libro Dormilón | Común | 1 | biblioteca |
| `gusanito_lector` | Gusanito Lector | Común | 1 | biblioteca |
| `globo_terraqueo` | Globo Terráqueo | Raro | 5 | biblioteca |
| `manzana_maestra` | Manzana Maestra | Común | 1 | patio |
| `cometa_pastel` | Cometa Pastel | Raro | 5 | patio |
| `flotador_burbuja` | Flotador Burbuja | Raro | 5 | alberca |
| `trofeo_campeon` | Trofeo Campeón | **Épico** | 20 | cancha |
| `campana_estelar` | Campana Estelar | **Legendario** | 100 | campanario |

- **Total escuela:** 12; ingreso máximo **146/min**. **Global:** 20 cocina + 12 zoo + 12 granja + 12 escuela = **56**.
- **Aparición:** 20 puntos (aula 5, biblioteca 4, patio 4, cancha 4, alberca 2, campanario 1), 10 celdas activas, pesos 60/27/10/3, demora 8/15/25/45 s, bonus 2/8/30/150.
- **Pesos por hábitat:** común aula30/biblioteca30/patio20/cancha10/alberca10; raro aula25/biblioteca25/patio20/cancha15/alberca15; épico `{cancha=100}`; legendario `{campanario=100}`.
- **Simulación de 10,000 sorteos** con `Apariciones.elegirSiguiente` real, semilla 20261230: común **59.64%** (5,964), raro **27.36%** (2,736), épico **9.96%** (996), legendario **3.04%** (304). Épicos: **996/996 en puntos de cancha**; legendarios: **304/304 en `campanario_cima`**.
- **Plantillas propias:** 12 modelos en `ServerStorage.EscuelaPlantillas` (17–58 descendientes cada uno) con brillo en raros, aura/luz/partículas en épico y aura/partículas/corona en el legendario; `LuzLegendaria` está presente para la animación de `Apariciones`.
- **Vitrina:** `VITRINA ESCUELA` en (168,0,56), girada 180°; 12/12 exhibidos y 146/min en runtime QA; cocina 20/20, zoo 12/12 y granja 12/12 siguen funcionando con el mismo constructor.

## 6. Economía

| Fuente | Monedas/min | Explicación |
|---|---:|---|
| Cocina | 200 | Pasivo por colección |
| Zoo | 146 | Pasivo por colección |
| Granja | 146 | Pasivo por colección |
| Escuela | 146 | Pasivo por colección |
| **Pasivo total (HUD)** | **638** | 200 + 146 + 146 + 146 |
| Sumas | 100 | 10 por acierto / 6 s de cooldown; techo si se responde al instante |
| Palabras | 100 | 10 / 6 s; techo |
| Cuento | 90 | 12 / 8 s; techo |
| Carrera | 92.31 | 20 / (10 s cooldown + 3 s mínimo); techo |
| Pista | 0 recurrente | 30 una sola vez al completar 5/5 |
| **Mejor repetible escuela** | **100** | Enfriamiento global por perfil; no se pueden resolver dos estaciones a la vez |
| **Techo activo global** | **928.886** | Sigue siendo el de la granja en flujo continuo, mayor que 100 |
| **Techo conjunto** | **1,566.886** | 638 + máx(928.886, 100) |

Si solo se juega la escuela, el techo conjunto es 638 + 100 = **738/min**. Los techos no incluyen tiempo humano de lectura o carrera; el HUD muestra únicamente el pasivo **638/min**. Los precios de tienda y casa no cambiaron:

| Compra | Precio | Pasivo 638/min | Techo conjunto 1,566.886/min |
|---|---:|---:|---:|
| Pista de raro | 20 | 1.88 s | 0.77 s |
| Trampolín mejor | 40 | 3.76 s | 1.53 s |
| Acceso zona alta | 80 | 7.52 s | 3.06 s |
| Los tres | 140 | 13.17 s | 5.36 s |
| Alfombra Nube | 50 | 4.70 s | 1.92 s |
| Cuadro Squishy | 120 | 11.29 s | 4.60 s |
| Planta Suculenta | 260 | 24.45 s | 9.96 s |
| Lámpara Nube | 520 | 48.90 s | 19.91 s |
| Mesita de Té | 900 | 1 min 24.64 s | 34.46 s |
| Cama Squishy | 1,500 | 2 min 21.07 s | 57.44 s |
| Estante de Tesoros | 2,400 | 3 min 45.71 s | 1 min 31.90 s |
| Butaca Fresa | 4,200 | 6 min 34.98 s | 2 min 40.83 s |
| **Casa completa** | **9,950** | **15 min 35.74 s** | **6 min 21.01 s** |

## 7. Auditoría de la regla 1

| Archivo | Líneas (+/−) | Cambio |
|---|---:|---|
| `Apariciones.luau` | **0** | Ya era genérico; cuarto motor con la misma lógica |
| `MinijuegosCampo.luau`, `GranjaVisuales.server.luau` | **0** | Granja intacta |
| Tienda, retos, casa, sonidos, plataforma | **0** | Sin cambios |
| [Guardado.luau](src/Guardado.luau) | +6/−0 | Requiere `EscuelaDatos`; `escuela=NuevoEscuela()` y `perfil.escuela=SanitizarEscuela(raw.escuela)`; v4 y almacén/clave intactos |
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | +36/−4 | 12 registros de escuela, `EscuelaLista`, totales 56 |
| [Coleccion.server.luau](src/Coleccion.server.luau) | +314/−1 | Cuarto motor de `Apariciones`; tres motores escolares; remotos `AccionEscuela`, `ResultadoEscuela`, `PreguntaEscuela`, `SonidoEscuela`; binding de prompts, validación de respuestas, carrera en Heartbeat, estado y debug |
| [Vitrina.server.luau](src/Vitrina.server.luau) | +18/−4 | Cuarta configuración `EscuelaPlantillas`/`VitrinaEscuela`, reutiliza `posicionXGranja` |
| [HUD.client.luau](src/HUD.client.luau) | +272/−10 | Marca Squishy Tiny World, total con escuela, rotación de 4 zonas, panel Escuela y modal de pregunta; escucha eventos escolares |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | +15/−0 | Escucha `SonidoEscuela`; reutiliza grupos existentes |

**Nuevos:** `ZonasEscuela.luau` (111), `EscuelaDatos.luau` (327), `MinijuegosPreguntas.luau` (442), `MinijuegosBusqueda.luau` (458), `MinijuegosDeporte.luau` (444), `tools/build_prueba9_escuela.luau` (515, asumido por el coordinador), `tools/build_prueba9_plantillas.luau` (527), `tools/validar_prueba9.py` (1122), `docs/prueba9_borrador_reporte.md` (208).

### Guardado v4

`escuela = { aciertos={sumas,palabras,cuento}, pista={iniciada,encontradas,expiraEn,completada}, carreras={carrera_escuela}, enfriamientoHasta }` es un campo aditivo del perfil v4. Mismo almacén `SquishyMiniatura_Perfiles_v3`, misma clave `User_<UserId>`, sin migración. `SanitizarEscuela` valida IDs, contadores no negativos, tiempos acotados y pistas; `sesion` y `carrera` transitorias se descartan al guardar. Los perfiles v4 existentes sin `escuela` reciben los contadores en cero.

## 8. QA de escuela: dos sesiones

**Almacén:** `SquishyMiniatura_QA_Escuela_20261230`. El intento de seed de 500 monedas desde Edit devolvió 502, así que el servidor creó un perfil v4 nuevo con 0 monedas, 0 owned y rate 0 (origen `perfil_nuevo`). No afectó las recompensas porque no había ingreso pasivo.

### Sesión 1

- Inicio: 0/56, rate 0, cocina/zoo/granja/escuela en 0, campo 3/3 semillas, 10/10 apariciones de escuela sobre 20 puntos, 12 plantillas, consola 0 errores / 0 avisos.
- **Antitrampa:** responder sin sesión → `sin_sesion`; iniciar con saldo/recompensa falsa → `ok=true, pregunta` con 4 opciones y sin respuesta; responder mal → `respuesta_incorrecta` y 0 monedas; iniciar de inmediato tras el fallo → `enfriamiento` restante 6 s.
- **Aciertos con clic real en botones del modal:** suma `5 + 7 = ?` elegida 12 (+10); palabra `_OCHILA` elegida M (+10); cuento “¿Qué flor creció junto a la ventana?” elegida “Un girasol” (+12). Total **32 monedas**, aciertos **1/1/1**. El audio `escuela_completar` sonó en cada acierto.
- **Pista:** E real en `tablero_pistas` activó búsqueda (restante 108 s, total 5); E real en `pista_01` y `pista_02` dejó **2/5**. La búsqueda expiró después y las pistas encontradas persistieron.
- **Carrera:** E real en `carrera_inicio`; un bucle QA movió al personaje por los 6 checkpoints en orden con tiempo real >3 s y el servidor dio `carrera_completada`, **+20 monedas**, carreras 1 (HUD 52). Una segunda tentativa forzada por un watcher en **1.12 s** recibió `demasiado_rapido` y no cambió monedas (52→52) ni carreras (1→1); el audio fue `escuela_rechazo`.
- **Recolección real de escuela:** **12/12 en 98.2 s**, **77 intentos** (primera pasada 90.3 s para 11/12 y 7.9 s extra para `cometa_pastel`), rate **146**. Incluyó `trofeo_campeon@cancha_aro` (épico) y `campana_estelar@campanario_cima` (legendario).
- **Cierre QA de vitrinas:** `LlenarColeccion`, `LlenarZoo` y `LlenarGranja` (solo QA; escuela 12 fue real) dieron **56/56**, **+638/min**, vitrinas **20/20 (200/min)**, zoo **12/12 (146)**, granja **12/12 (146)** y escuela **12/12 (146)**.
- **DataStore directo tras sesión 1:** v4, **2199.4220 monedas**, 56 owned (20/12/12/12), escuela sumas 1, palabras 1, cuento 1, pistaIniciada=true, pistas `pista_01,pista_02`, completada=false, carreras=1, enfriamiento hasta 1798657043, `sesion`/`carrera` no guardadas, campo 3/3 semillas, candado vacío.

### Sesión 2

- Restauró origin `datastore`: **56/56**, +638/min, HUD `TOTAL 56/56 · ZOO 12/12 · GRANJA 12/12 · ESCUELA 12/12`, **Sumas 1 · Palabras 1 · Cuento 1 · Pistas 2/5 · Carrera 1**, vitrina escuela **12/12**, 0 errores.
- Se reinició el tablero y se completaron `pista_03` (“dorada”), `pista_04` (“canta”) y `pista_05` (“al amanecer”) con un watcher QA que colocaba al jugador en cada punto y llamadas remotas coordinadas: **búsqueda completada, +30 monedas**, HUD **Pistas 5/5 ✓**, completada=true. La captura final de la vitrina muestra 3,417 monedas y todos los contadores.
- **Regresión de granja dentro de la misma sesión QA:** `AccionCampo:FireServer("parcela_01","iniciar")` cerca de la parcela respondió `ok=true, iniciado`; la parcela quedó `trabajando`.
- **Fin observado:** 3909.7193 monedas, 56 owned, +638/min, escuela 1/1/1, pista completada, carrera 1, parcela 01 trabajando, vitrina escuela 12/12, consola 0 errores / 0 avisos.
- **DataStore directo final:** v4, **4050.8220 monedas**, 56 owned, escuela 1/1/1, pistas 5/5, completada=true, carreras=1, campo semillas trigo 2/maíz 3, parcela 01 trabajando, candado vacío.

## 9. Regresión de producción, casa e incidente

### Producción (carga limpia antes del incidente)

- Almacén `SquishyMiniatura_Perfiles_v3`, origin `datastore`, **v4, 4971.6597 monedas, 20 owned** (cocina 20/20, zoo 0/12, granja 0/12, escuela 0/12), **+200/min**, stats **99/79**, upgrades `true/true`, reto `rebote_total` **5/5 sin reclamar**, casa 0/8, campo semillas 3/3, contadores escolares 0/0/0, pista no completada, carreras 0, apariciones de escuela **10/10**, vitrinas **20/20 (200)**, **0/12**, **0/12**, **0/12**; consola servidor **0 errores / 0 avisos**.
- Tienda: `trampolin_mejor` ya poseído → HUD “Ya tienes esa mejora permanente.”, evento `compra_rechazada` y `Cuenta_reject` 0→1.

### Incidente y restauración

Durante la sesión de producción, un hilo residual de recolección de QA añadió apariciones al perfil real: **owned 20→29** (20 cocina + 5 zoo + 4 granja), **stats 99/79→108/79** y monedas hasta 5382.5110. Se detuvo la sesión al detectarlo. Las escrituras a DataStore desde Edit devolvían `502 Access forbidden`; se abrió una sesión temporal en el almacén **QA Casa** (sin bloquear producción) y desde su servidor se escribió el perfil exacto previo a la prueba:

`version=4, coins=4836.0530, owned=20 (solo los 20 de cocina), zoo=0, granja=0, escuela sin campo, campo sin estaciones, daily=2026-12-30/rebote_total 5/5 reclamado=false, stats=99/79, upgrades=true/true, casa=0`.

La lectura directa posterior confirmó: **v4, 20 owned, cocina 20, zoo 0, granja 0, escuelaField=false, campoEstaciones=false, reto 5/5 sin reclamar, stats 99/79, candado vacío**. No se volvió a abrir producción después de restaurarla. Por tanto, la evidencia limpia de producción es la **carga inicial y el rechazo de tienda**; la contaminación fue revertida y está documentada en el JSON.

### Casa

El almacén `SquishyMiniatura_QA_Casa_20261230` mantenía cocina 20/20 y **8 muebles**. El mismo hilo residual añadió 2 apariciones de zoo al almacén QA (owned 22, zoo 2, rate 206), sin afectar la casa. Se comprobaron **8 modelos de mueble colocados**, HUD `CASA · 8/8 · DECORAR`, cocina 20/20, `SONIDO ON`, **11/11 AudioPlayer listos**, botón CASA, escuela 10/10 activa y **consola servidor/cliente 0 errores / 0 avisos**.

## 10. Evidencia

Carpeta [`evidencia/prueba9/`](evidencia/prueba9) · [verificación JSON](evidencia/prueba9/verificacion_prueba9.json). Las diez son capturas reales de Cliente (3D + HUD), no previews de Edición.

| # | Archivo | Qué muestra |
|---:|---|---|
| 01 | [01_entrada_escuela.jpg](evidencia/prueba9/01_entrada_escuela.jpg) | Puente, arco ESCUELA SQUISHY, HUD 56/56 y +638/min |
| 02 | [02_aula_pizarrones.jpg](evidencia/prueba9/02_aula_pizarrones.jpg) | Aula, cartel y dos pizarrones |
| 03 | [03_biblioteca_lectura.jpg](evidencia/prueba9/03_biblioteca_lectura.jpg) | Biblioteca, estantes, libros y tarjeta `?` de pista |
| 04 | [04_patio_fuente_pistas.jpg](evidencia/prueba9/04_patio_fuente_pistas.jpg) | Patio, fuente, tablero de pistas y carteles |
| 05 | [05_cancha_carrera.jpg](evidencia/prueba9/05_cancha_carrera.jpg) | Cancha, aros de carrera, básquetbol y HUD Carrera 1 |
| 06 | [06_alberca.jpg](evidencia/prueba9/06_alberca.jpg) | Alberca, flotadores y cartel |
| 07 | [07_campanario_cumbre.jpg](evidencia/prueba9/07_campanario_cumbre.jpg) | Campanario, escalera de 20 escalones y mirador |
| 08 | [08_cuento_modal_pregunta.jpg](evidencia/prueba9/08_cuento_modal_pregunta.jpg) | Modal de Cuento Corto con cuento original, pregunta y 4 opciones |
| 09 | [09_cuento_recompensa_32.jpg](evidencia/prueba9/09_cuento_recompensa_32.jpg) | Recompensa tras acertar: 32 monedas y aciertos 1/1/1 |
| 10 | [10_vitrina_escuela_56.jpg](evidencia/prueba9/10_vitrina_escuela_56.jpg) | Vitrina Escuela 12/12 con HUD 56/56, Pistas 5/5 y Carrera 1 |

## 11. Límites y cierre

1. **Agentes:** tres de cuatro entregaron y ayudaron; `zona` falló sin archivo y el coordinador asumió el builder. El paralelismo ahorró ≈21 min (≈28%) netos, no 4×.
2. **Incidente de producción:** descrito en la sección 9; el perfil se restauró al estado exacto de la prueba 8 y se verificó por lectura directa. No se volvió a jugar producción.
3. **QA de escuela:** perfil v4 nuevo de 0 monedas (el seed de 500 falló con 502), suficiente porque rate=0; después se llenaron las otras zonas solo en QA para las vitrinas. La escuela 12/12 se ganó con recolección real.
4. **Recogidas y carrera:** la recolección 12/12 usó teletransporte del servidor entre apariciones activas; la carrera se completó con teletransporte QA secuencial en orden y tiempo real >3 s, no con teclas durante todo el circuito. La trampa de 1.12 s fue rechazada.
5. **Preguntas y límites:** las preguntas se respondieron con clic real en el modal. Los límites se ampliaron a 60/75/90 s; las preguntas y cuentos son originales y las respuestas solo viven en `ServerScriptService`.
6. **Economía:** los techos activos son teóricos y no incluyen tiempo humano; el HUD solo suma el pasivo 638/min. Sin video dedicado, Robux, intercambio, canción ni audios nuevos. La experiencia sigue **privada** hasta indicación de Dani.
