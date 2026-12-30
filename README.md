# Squishy Tiny World (MiniVerseSquishy)

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 9 abre la cuarta zona: **Escuela Squishy**, unida a la Granja por un puente pastel. Añade cinco áreas educativas y deportivas, cinco minijuegos reutilizables con respuestas y recompensas validadas en servidor, 12 squishys exclusivos, aparición rotativa propia y vitrina de escuela. El nombre público elegido por Dani es **Squishy Tiny World**; el repositorio conserva el nombre MiniVerseSquishy.

![Entrada a la Escuela Squishy con HUD 56/56 y +638/min](evidencia/prueba9/01_entrada_escuela.jpg)

## Estado actual: prueba 9 cerrada

**Experiencia privada, sin cambios de visibilidad.**
**SquishyMiniatura Dev** · universo **10797046397** · root place **134002430007901** · nube **versión 31** · copia local [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl), 235,665 bytes, SHA-256 `fe2eea82ae9908b2094844e5e3c40288ed0d20b5da93086c98ec9494bbd69d8c`.

Concepto y 10 reglas leídos completos en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md), commit `90f156a`. Base de la prueba: `main` en `b620782` (prueba 8).

| Sistema | Resultado de la prueba 9 |
|---|---|
| Zona Escuela | Puente pastel de 13.5 studs desde el borde este de la Granja, arco **ESCUELA SQUISHY** legible por ambos lados, plataforma 84×72, **457 descendientes guardados** |
| Áreas | **Aula, Biblioteca, Patio, Cancha y Alberca**, todas con cartel; **Campanario** con escalera de 20 escalones, campana y mirador en la cumbre a y=19.7 |
| Minijuegos | **5 actividades / 5 estaciones**: sumas, palabras, cuento/acertijo, pista escondida de 5 pistas y carrera de 6 aros |
| Motor | `MinijuegosPreguntas`, `MinijuegosBusqueda` y `MinijuegosDeporte` genéricos; preguntas, respuestas, pistas, recompensas y tiempos viven en `EscuelaDatos` del servidor |
| Banco original | **21 preguntas**: 8 sumas, 8 palabras, 5 cuentos/acertijos; todas con 4 opciones, respuesta exacta y textos originales en español |
| Colección | **12 squishys exclusivos** nuevos: 6 comunes, 4 raros, 1 épico y 1 legendario; total global **56** (20+12+12+12) |
| Ingresos pasivos | **638/min** al completar las cuatro zonas: cocina 200 + zoo 146 + granja 146 + escuela 146 |
| Minijuegos de escuela | Techo activo teórico **100/min** (sumas o palabras con enfriamiento de 6 s); el techo activo global sigue siendo el de la Granja, 928.886/min; **techo conjunto 1,566.886/min** |
| Aparición escuela | 20 puntos, 10 celdas activas, pesos 60/27/10/3, reaparición 8/15/25/45 s; épico solo en `cancha_aro`, legendario **solo en `campanario_cima`** |
| Vitrina | **VITRINA ESCUELA** de 12 plazas, girada hacia el camino principal en (168,0,56); cocina, zoo y granja conservan sus 20/12/12 plazas |
| Guardado | Sigue **v4** con mismo almacén `SquishyMiniatura_Perfiles_v3` y clave `User_<UserId>`; campo aditivo `escuela` validado por catálogo. Los perfiles existentes sin `escuela` reciben sus contadores en cero sin migración |
| Persistencia QA | **2 sesiones**: restauró 56/56, +638/min, vitrina escuela 12/12, aciertos 1/1/1, pistas 2/5, carrera 1 y luego completó las pistas 5/5 con recompensa |
| Regresión | Cocina 20/20, zoo/granja/escuela 0/12 en producción; carga limpia, tienda, reto 5/5 sin reclamar, casa, sonido, HUD y consola 0 errores; incidente de QA y restauración de producción documentados abajo |
| Límites | Privada, sin Robux, sin intercambio, sin canción ni audios nuevos; todo primitivas pastel propias |

### Evidencia de la prueba 9

Todas son capturas reales de **Cliente** con visor 3D y HUD:

- [Entrada a la Escuela con 56/56 y +638/min](evidencia/prueba9/01_entrada_escuela.jpg)
- [Aula con pizarrones de sumas y palabras](evidencia/prueba9/02_aula_pizarrones.jpg)
- [Biblioteca con libros, mesa de cuento y tarjeta de pista](evidencia/prueba9/03_biblioteca_lectura.jpg)
- [Patio con fuente, tablero de pistas y carteles](evidencia/prueba9/04_patio_fuente_pistas.jpg)
- [Cancha con aros de carrera, básquetbol y HUD Carrera 1](evidencia/prueba9/05_cancha_carrera.jpg)
- [Alberca con flotadores y cartel](evidencia/prueba9/06_alberca.jpg)
- [Campanario y escalera a la cumbre](evidencia/prueba9/07_campanario_cumbre.jpg)
- [Modal de Cuento Corto con cuento original y 4 opciones](evidencia/prueba9/08_cuento_modal_pregunta.jpg)
- [Recompensa tras acertar el cuento: 32 monedas y aciertos 1/1/1](evidencia/prueba9/09_cuento_recompensa_32.jpg)
- [Vitrina Escuela 12/12, HUD 56/56, Pistas 5/5 y Carrera 1](evidencia/prueba9/10_vitrina_escuela_56.jpg)
- [Verificación estructurada](evidencia/prueba9/verificacion_prueba9.json) · [Reporte técnico](REPORTE.md)

## Agentes en paralelo

| Agente | Rama | Archivos entregados | Tiempo aprox. | Estado |
|---|---|---|---|---:|
| `motores` | `prueba-9-motores` | `MinijuegosPreguntas.luau`, `MinijuegosBusqueda.luau`, `MinijuegosDeporte.luau` | 8.4 min | Entregado, commit `7e47f7c`, fusionado |
| `datos` | `prueba-9-datos` | `CatalogoSquishys.luau`, `ZonasEscuela.luau`, `EscuelaDatos.luau`, `build_prueba9_plantillas.luau` | 10.3 min | Entregado, commit `cfa356b`, fusionado |
| `docs` | `prueba-9-docs` | `tools/validar_prueba9.py`, `docs/prueba9_borrador_reporte.md` | 9.5 min | Entregado, commit `36fa1ae`, fusionado |
| `zona` | `prueba-9-zona` | Ninguno; no escribió el builder | 13.4 min | Detenido; el coordinador asumió `build_prueba9_escuela.luau` |

- **Trabajo independiente exitoso:** 28.2 min de duración sumada comprimidos en **10.3 min** de reloj → ahorro estimado de **≈18 min** en el bloque delegado.
- **Total estimado en serie:** ≈75–80 min. **Total real con paralelismo:** ≈54 min (12:25:22 → 13:19:22). **Ahorro neto ≈21 min (≈28%)**, no 4×, porque guardado, economía, Studio, QA y git fueron seriales.
- **El agente de zona estorbó:** consumió 13.4 min sin archivo; se detuvo y el coordinador escribió el builder. Sin ese fallo, el ahorro habría sido mayor.

## Regla 1: reutilización y auditoría

| Archivo | Cambio (+/−) | Resultado |
|---|---:|---|
| `Apariciones.luau` | **0** | Ya era genérico; cuarto motor con la misma lógica |
| Tienda, retos, casa, sonidos y plataforma | **0** | Sin cambios |
| `MinijuegosCampo.luau` y `GranjaVisuales.server.luau` | **0** | La granja sigue usando su motor y visuales; se probó una acción de granja en QA |
| [Guardado.luau](src/Guardado.luau) | **+6/−0** | Requiere `EscuelaDatos`; agrega `escuela` al perfil nuevo y lo sanea; v4, almacén y clave intactos |
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | **+36/−4** | 12 registros de escuela, `EscuelaLista`, totales 56 |
| [Coleccion.server.luau](src/Coleccion.server.luau) | **+314/−1** | Cuarto motor de apariciones, tres motores de escuela, remotos y prompts, deporte en Heartbeat y debug |
| [Vitrina.server.luau](src/Vitrina.server.luau) | **+18/−4** | Cuarta configuración de datos; reutiliza `posicionXGranja` |
| [HUD.client.luau](src/HUD.client.luau) | **+272/−10** | Marca Squishy Tiny World, etiqueta total con escuela, rotación de cuatro zonas, panel y modal de preguntas |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | **+15/−0** | Escucha `SonidoEscuela` y reutiliza audios existentes |

**Nuevos:** [ZonasEscuela.luau](src/ZonasEscuela.luau) (111 líneas), [EscuelaDatos.luau](src/EscuelaDatos.luau) (327), [MinijuegosPreguntas.luau](src/MinijuegosPreguntas.luau) (442), [MinijuegosBusqueda.luau](src/MinijuegosBusqueda.luau) (458), [MinijuegosDeporte.luau](src/MinijuegosDeporte.luau) (444), [build_prueba9_escuela.luau](tools/build_prueba9_escuela.luau) (515), [build_prueba9_plantillas.luau](tools/build_prueba9_plantillas.luau) (527), [validar_prueba9.py](tools/validar_prueba9.py) (1122) y [borrador de reporte](docs/prueba9_borrador_reporte.md) (208).

## Minijuegos de escuela

| Minijuego | Mecánica | Recompensa | Tiempo / espera |
|---|---|---|---:|
| **Sumas** (`pizarron_sumas`) | Resolver una suma de opción múltiple; modal con 4 botones | 10 monedas | límite 60 s; cooldown global 6 s |
| **Palabras** (`pizarron_palabras`) | Completar la palabra con 4 opciones | 10 monedas | límite 75 s; cooldown 6 s |
| **Cuento Corto** (`cuento_corto`) | Leer un cuento o acertijo original y responder | 12 monedas | límite 90 s; cooldown 8 s |
| **Pista Escondida** (`tablero_pistas`) | Activar búsqueda y recoger 5 tarjetas `?` repartidas por la escuela | 30 monedas al completar las 5 | límite 120 s; pistas parciales persistentes |
| **Carrera de Aros** (`carrera_inicio`) | Salir y cruzar 6 aros en orden; el servidor vigila la posición real | 20 monedas | límite 35 s; tiempo mínimo 3 s; cooldown 10 s |

- **Respuestas no replicadas:** `EscuelaDatos` vive en `ServerScriptService`; el cliente solo recibe actividad, texto, enunciado, 4 opciones y tiempo restante. La pregunta sorteada se guarda en la sesión del servidor. No se envía `respuestaCorrecta` al iniciar.
- **Validación:** cooldown de transporte 0.30 s, distancia máxima 12 studs en remotos (prompts a 6), estación y actividad contra datos, tiempo con `os.time`, respuesta comparada en servidor, orden de aros, radio 3.8, tiempo mínimo y vencimiento. El cliente no puede mandar monedas, tiempos, recompensas ni saltar la sesión.
- **Bancos:** 8 sumas, 8 palabras y 5 cuentos/acertijos originales; todas las respuestas están dentro de sus 4 opciones. El cuento mostrado en la captura 08 fue respondido correctamente con clic real.

### Antitrampa probado

| Intento | Respuesta del servidor | Efecto |
|---|---|---|
| `responder` sin sesión con `{monedas=999999}` | `sin_sesion` | Rechazado; 0 monedas |
| `iniciar` con monedas y recompensa inventadas | `ok=true, pregunta`; el payload tiene 4 opciones y **ninguna respuesta** | No paga extras; la sesión solo entrega la pregunta |
| `responder` con `"___incorrecta___"` y monedas falsas | `respuesta_incorrecta`, “La correcta era: 18” | HUD 0 → 0; acierto no suma |
| `iniciar` inmediatamente tras fallar | `enfriamiento`, restante 6 s | Rechazado; no se salta el cooldown |
| Recorrer los 6 aros en 1.12 s | `demasiado_rapido` | HUD 52 → 52; carreras 1 → 1; audio `escuela_rechazo` |
| Carrera válida (6 aros en orden, tiempo real >3 s) | `carrera_completada` | +20 monedas; carreras 1 |

## Catálogo exclusivo de la escuela

| ID | Squishy | Rareza | Ingreso/min | Arquetipo / área |
|---|---|---|---:|---|
| `lapiz_pastel` | Lápiz Pastel | Común | 1 | LápizPastel · aula |
| `goma_nube` | Goma Nube | Común | 1 | GomaNube · aula |
| `mochila_cohete` | Mochila Cohete | Común | 1 | MochilaCohete · aula |
| `buho_profesor` | Búho Profesor | Raro | 5 | BuhoProfesor · aula |
| `libro_dormilon` | Libro Dormilón | Común | 1 | LibroDormilon · biblioteca |
| `gusanito_lector` | Gusanito Lector | Común | 1 | GusanitoLector · biblioteca |
| `globo_terraqueo` | Globo Terráqueo | Raro | 5 | GloboTerraqueo · biblioteca |
| `manzana_maestra` | Manzana Maestra | Común | 1 | ManzanaMaestra · patio |
| `cometa_pastel` | Cometa Pastel | Raro | 5 | CometaPastel · patio |
| `flotador_burbuja` | Flotador Burbuja | Raro | 5 | FlotadorBurbuja · alberca |
| `trofeo_campeon` | Trofeo Campeón | **Épico** | 20 | TrofeoCampeon · cancha |
| `campana_estelar` | Campana Estelar | **Legendario** | 100 | CampanaEstelar · campanario |

- **Ingreso máximo escuela:** 6×1 + 4×5 + 20 + 100 = **146/min**. **Total global:** 44 + 12 = **56**.
- **Aparición:** 20 puntos (aula 5, biblioteca 4, patio 4, cancha 4, alberca 2, campanario 1), 10 celdas activas, pesos 60/27/10/3, reaparición 8/15/25/45 s, bonus 2/8/30/150.
- **Épico y legendario:** pesos `{cancha=100}` y `{campanario=100}`; el legendario solo puede salir en `campanario_cima`.
- **Simulación real de 10,000 sorteos**, semilla 20261230: común **59.64%** (5,964), raro **27.36%** (2,736), épico **9.96%** (996), legendario **3.04%** (304); **996/996 épicos en puntos de cancha** y **304/304 legendarios en `campanario_cima`**.

## Economía nueva

### Pasivo y minijuegos

| Fuente | Monedas/min | Condición |
|---|---:|---|
| Cocina | 200 | Pasivo, colección completa |
| Zoo | 146 | Pasivo, colección completa |
| Granja | 146 | Pasivo, colección completa |
| Escuela | 146 | Pasivo, colección completa |
| **Pasivo total mostrado en HUD** | **638** | Sin jugar minijuegos |
| Sumas (techo) | 100 | 10 monedas por intento con enfriamiento de 6 s |
| Palabras (techo) | 100 | 10 monedas / 6 s |
| Cuento (techo) | 90 | 12 monedas / 8 s |
| Carrera (techo) | 92.31 | 20 monedas / (10 s cooldown + 3 s mínimo) |
| Pista | 0 recurrente | 30 monedas una sola vez al completar 5/5 |
| **Mejor repetible de escuela** | **100** | Un jugador no puede resolver dos estaciones a la vez; hay cooldown global |
| **Techo activo global** | **928.886** | Sigue siendo el de Granja en flujo continuo, mayor que 100 |
| **Techo conjunto** | **1,566.886** | 638 pasivo + máx(928.886 de granja, 100 de escuela) |

Si solo se juega la escuela, el techo sería 638 + 100 = **738/min**. El HUD solo muestra el pasivo **638/min**; los minijuegos dan pagos puntuales. Los techos activos no incluyen tiempo humano de lectura/carrera y son teóricos.

### Tienda y casa

| Compra | Precio | Solo pasivo 638/min | Techo conjunto 1,566.886/min |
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

## Pruebas, regresión e incidente

### QA de escuela: dos sesiones

- **Perfil:** nuevo v4 creado por el servidor en el almacén `SquishyMiniatura_QA_Escuela_20261230` con 0 monedas, 0 owned y tasa 0; el seed de 500 monedas en Edit falló con 502, así que se usó un perfil limpio real. El servidor añadió 3 semillas de campo y los valores por defecto de escuela; 10/10 apariciones de escuela activas sobre 20 puntos, 0 errores.
- **Sesión 1:** antitrampa de respuesta sin sesión, recompensa inventada, respuesta falsa y salto de enfriamiento. Aciertos con clic real en el modal: suma `5 + 7 = 12` (+10), palabra `_OCHILA = M` (+10) y cuento “Un girasol” (+12). Total **32 monedas**, aciertos **1/1/1**. Se inició la búsqueda con E y se recogieron `pista_01` y `pista_02` con E (2/5, sin completar). Carrera de 6 aros completada con teletransporte QA secuencial (+20 monedas, Carrera 1); la carrera forzada en 1.12 s fue rechazada sin pagar.
- **Recogida real de escuela:** **12/12 en 98.2 s** y **77 intentos** (primera pasada 90.3 s con 11/12 y segunda de 7.9 s para `cometa_pastel`), subiendo a **+146/min**. Incluyó `trofeo_campeon@cancha_aro` (épico) y `campana_estelar@campanario_cima` (legendario).
- **Cierre QA de vitrinas:** solo en el almacén QA se llamó a `LlenarColeccion`, `LlenarZoo` y `LlenarGranja`; la escuela 12 sí se ganó. Resultado **56/56**, **+638/min**, vitrinas **20/20**, **12/12**, **12/12** y **12/12**.
- **DataStore directo tras sesión 1:** v4, 2199.4220 monedas, 56 owned (20/12/12/12), escuela `sumas=1, palabras=1, cuento=1`, pista iniciada con `pista_01,pista_02`, `completada=false`, `carreras=1`, `sesion`/`carrera` transitorias no guardadas, campo 3/3 semillas, candado vacío.
- **Sesión 2:** origin `datastore`, **56/56**, +638/min, HUD con etiqueta completa y **Sumas 1 · Palabras 1 · Cuento 1 · Pistas 2/5 · Carrera 1**, vitrina escuela **12/12**, 0 errores. Se reinició el tablero y se completaron `pista_03/04/05` en ventanas coordinadas con el watcher QA: +30 monedas, **Pistas 5/5 ✓ y completada=true**. Se probó además la granja con `AccionCampo:iniciar` en `parcela_01`: `ok=true, iniciado`, parcela `trabajando`. DataStore directo final: v4, **4050.8220 monedas, 56 owned**, escuela 1/1/1, pistas 5/5, completada, Carrera 1, campo 2/3 semillas y parcela 01 trabajando, candado vacío.

### Regresión de producción e inventario restaurado

- **Carga limpia inicial observada:** almacén `SquishyMiniatura_Perfiles_v3`, origin datastore, v4, **20/56**, cocina 20/20, zoo 0/12, granja 0/12, escuela 0/12, +200/min, stats 99/79, upgrades `true/true`, reto `rebote_total` 5/5 sin reclamar, casa 0, campo semillas 3/3, contadores escolares en 0, apariciones de escuela 10/10, vitrinas 20/20, 0/12, 0/12 y 0/12; consola servidor 0 errores/0 avisos.
- **Tienda:** al pedir `trampolin_mejor` ya poseído, HUD “Ya tienes esa mejora permanente.”, evento `compra_rechazada` con `Cuenta_reject` 0→1.
- **Incidente y restauración:** durante esa sesión, un hilo residual de recolección de QA añadió 9 apariciones al perfil real (owned 20→29, stats 99/79→108/79). Se detuvo la sesión; como las escrituras desde Edit devolvían 502, se abrió una sesión temporal en el almacén QA Casa y desde su servidor se restauró el perfil al estado exacto previo: **v4, 20 owned de cocina, 0 zoo/granja/escuela, 4,836.0530 monedas, stats 99/79, mejoras activas, reto 5/5 sin reclamar, casa 0, campo sin estaciones ni escuela añadida, candado vacío**. La lectura directa posterior confirmó la restauración. No se volvió a abrir producción después. La regresión válida de producción es la carga limpia y el rechazo de tienda; la contaminación fue revertida y documentada.

### Regresión de casa

- El almacén `SquishyMiniatura_QA_Casa_20261230` mantenía cocina 20/20 y **8 muebles**. En esta sesión el hilo residual de QA sumó 2 apariciones de zoo al almacén QA (owned 22, zoo 2, rate 206), sin afectar la casa.
- Se comprobaron **8 modelos de mueble colocados**, HUD `CASA · 8/8 · DECORAR`, cocina 20/20, botón `SONIDO ON`, **11/11 AudioPlayer listos**, escuela 10/10 activa y **consola servidor/cliente 0 errores / 0 avisos**.

## Pruebas anteriores

- [Prueba 9 — Escuela + agentes en paralelo](REPORTE.md) · actual
- [Prueba 8 — Granja Squishy](REPORTE_prueba8.md)
- [Prueba 7 — Zoo Squishy](REPORTE_prueba7.md)
- [Prueba 6 — mini casa y decoración persistente](REPORTE_prueba6.md)
- [Prueba 5 — set ASMR propio](REPORTE_prueba5.md)
- [Prueba 4 — publicación privada y DataStore real](REPORTE_prueba4.md)
- [Prueba 3 — rotación, tienda y reto diario](REPORTE_prueba3.md)
- [Prueba 2 — catálogo, vitrina, monedas y guardado](REPORTE_prueba2.md)
- [Prueba 1 — prototipo y primera evidencia MCP](REPORTE_prueba1.md)

## Límites y transparencia

- El **agente de zona no entregó archivo**: tras 13.4 minutos sin escribirlo se detuvo y el coordinador escribió el builder. Dejó dos observaciones útiles (escalón 20 vs deck y vitrina junto al Aula) que se corrigieron con un descanso sólido y moviendo la vitrina a (168,0,56).
- El **incidente de producción** descrito arriba obligó a restaurar el perfil real al estado previo; la restauración se verificó por lectura directa. No se volvió a jugar producción tras restaurarla.
- Las recogidas de escuela **12/12** se hicieron en QA aislado con teletransporte del servidor entre apariciones reales; contacto, entrega, guardado y vitrina fueron los del juego. Producción conserva escuela 0/12.
- La **Carrera de Aros** se validó con teletransporte QA secuencial por los 6 checkpoints y tiempo real >3 s, no con controles de teclado durante todo el circuito. La variante demasiado rápida (1.12 s) fue rechazada.
- Los techos activos son teóricos y no incluyen tiempo humano de lectura/carrera; el HUD solo muestra el pasivo 638/min.
- Sin video dedicado, Robux, intercambio, canción ni audios nuevos. Rachas, eventos por horas y multijugador competitivo siguen fuera de esta prueba. La experiencia sigue **PRIVADA** hasta indicación de Dani.
