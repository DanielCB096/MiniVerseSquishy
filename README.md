# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 8 abre la tercera zona: **Granja Squishy**, unida al Zoo por un puente pastel. Añade cinco áreas de campo, cuatro minijuegos reutilizables con recompensas y esperas validadas por servidor, 12 squishys exclusivos, aparición rotativa propia y vitrina de granja.

![Entrada a la Granja Squishy desde el puente](evidencia/prueba8/01_entrada_granja.jpg)

## Estado actual: prueba 8 cerrada

**Experiencia publicada en PRIVADO, sin cambios de visibilidad.**
**SquishyMiniatura Dev** · universo **10797046397** · root place **134002430007901** · nube **versión 27** · copia local [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) descargada de esa versión.

Concepto y 10 reglas leídos completos en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md), commit `90f156a`. Base de la prueba: `main` en `33186fa` (prueba 7).

| Sistema | Resultado de la prueba 8 |
|---|---|
| Zona Granja | Puente pastel desde el borde este del Zoo (aprox. 10.4 studs), arco **GRANJA SQUISHY**, plataforma 84×72, 599 descendientes en Edición |
| Áreas | **Huerto, Corral, Granero, Estanque y Molino**, cada una con cartel y decoración pastel distinta |
| Minijuegos | **4 actividades / 14 estaciones**: huerto (6 parcelas), corral (3 comederos), granero (2 mesas), sistema de agua (3 fugas) |
| Motor | `MinijuegosCampo` + `MinijuegosCatalogo`: datos de requisitos, recompensas, demoras, riego, enfriamiento y reparaciones únicas; sin lógica específica de granja |
| Animales | **12 nuevos exclusivos**: 6 comunes, 4 raros, 1 épico y 1 legendario, con plantillas propias en `ServerStorage.GranjaPlantillas` |
| Colección | 44 registros totales: cocina 20 + zoo 12 + granja 12. `Catalogo.Lista` (cocina) y `ZooLista` intactas; la granja está en `GranjaLista` |
| Ingresos pasivos | Cocina **200/min** + zoo **146/min** + granja **146/min** = **+492/min** pasivo en el HUD |
| Minijuegos | Techo activo teórico sostenido **928.886/min**; techo conjunto pasivo + activo **1,420.886/min**. Requiere juego continuo; el HUD solo muestra el pasivo |
| Aparición granja | 20 puntos, 10 celdas activas, pesos 60/27/10/3, reaparición 8/15/25/45 s; épico solo en `molino_base`, legendario **solo en `molino_cumbre`** |
| Vitrina | **VITRINA GRANJA** de 12 plazas con estantes, vidrio, luces y plantillas propias; cocina 20 y zoo 12 siguen con el mismo constructor |
| Guardado | Sigue **v4** con mismo almacén `SquishyMiniatura_Perfiles_v3` y clave `User_<UserId>`; campo aditivo `campo` validado contra catálogo. Perfiles viejos sin `campo` reciben semillas iniciales una sola vez |
| Persistencia | QA de **3 sesiones**: restauró monedas, inventario, cosechas, corral, recetas, agua, 44/44, vitrinas y trabajos pendientes; consola 0 errores |
| Regresión | Producción: cocina 20/20, zoo 0/12, granja 0/12, casa 0/8, reto 5/5 sin reclamar, tienda rechazando compra poseída, DataStore y sonido. QA de casa: 8/8 muebles, 11/11 audios |
| Límites | Privada, sin Robux, sin intercambio, sin canción ni audios nuevos; todo primitivas pastel propias |

### Evidencia de la prueba 8

- [Entrada, puente, arco, vitrina y áreas al fondo](evidencia/prueba8/01_entrada_granja.jpg)
- [Huerto con cartel, 6 parcelas y vitrina](evidencia/prueba8/02_huerto_parcelas.jpg)
- [Corral con animales y 3 comederos](evidencia/prueba8/03_corral_animales.jpg)
- [Granero y sus 2 mesas de preparación](evidencia/prueba8/04_granero_preparar.jpg)
- [Estanque, fugas y rueda de agua](evidencia/prueba8/05_estanque_reparar_agua.jpg)
- [Molino, rotor y escalera a la cumbre](evidencia/prueba8/06_molino_cumbre.jpg)
- [Panorama de la granja junto al zoo](evidencia/prueba8/07_panorama_granja.jpg)
- [Preview de la vitrina de granja con las 12 plantillas](evidencia/prueba8/08_vitrina_granja_12_preview.jpg) — montaje de Studio, no captura de runtime; se retiró antes de guardar
- [Cosecha de trigo con recompensa en HUD real](evidencia/prueba8/09_huerto_cosecha_recompensa_hud.jpg)
- [Siembra de trigo con HUD real](evidencia/prueba8/10_huerto_sembrado_hud.jpg)
- [HUD de alimentación del corral](evidencia/prueba8/11_corral_alimentar_hud.jpg) — solo HUD; el visor 3D del capturador salió blanco en esa sesión
- [HUD final 44/44 y +492/min](evidencia/prueba8/12_hud_final_44_492.jpg) — solo HUD por la misma limitación
- [Verificación estructurada](evidencia/prueba8/verificacion_prueba8.json) · [Reporte técnico](REPORTE.md)

## Regla 1: reutilización y auditoría

| Archivo | Cambio (+/−) | Resultado |
|---|---:|---|
| `Apariciones.luau` | **0** | Ya era genérico desde la prueba 7; se instancian tres motores con datos de zona |
| `TiendaCatalogo.luau`, `RetosDiarios.luau`, `CasaCatalogo.luau`, `CasaMuebles.luau`, `SonidosCatalogo.luau`, `SquishyPlatform.server.luau` | **0** | Reutilizados tal cual |
| [Guardado.luau](src/Guardado.luau) | **+6/−0** | Añade `campo` al perfil y lo sanea con `MinijuegosCatalogo`; v4, almacén y clave intactos |
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | **+29/−2** | 12 registros de granja, `GranjaLista`, totales por zona y global 44 |
| [Coleccion.server.luau](src/Coleccion.server.luau) | **+150/−1** | Tercer motor de apariciones, adaptador de remotos/prompts de campo, estado y debug de granja |
| [Vitrina.server.luau](src/Vitrina.server.luau) | **+32/−4** | Tercera configuración de datos con el mismo `crearExhibido` |
| [HUD.client.luau](src/HUD.client.luau) | **+117/−10** | Contador global `/44`, rotación de tres zonas y panel de granja |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | **+15/−0** | Escucha `SonidoCampo` y reutiliza el set ASMR existente |

**Sistemas nuevos reutilizables:** [ZonasGranja.luau](src/ZonasGranja.luau), [MinijuegosCatalogo.luau](src/MinijuegosCatalogo.luau), [MinijuegosCampo.luau](src/MinijuegosCampo.luau) y [GranjaVisuales.server.luau](src/GranjaVisuales.server.luau). La zona y las 12 plantillas se generan con [build_prueba8_granja.luau](tools/build_prueba8_granja.luau) y [build_prueba8_animales.luau](tools/build_prueba8_animales.luau).

## Minijuegos de campo

| Minijuego | Estaciones | Qué pide | Qué da | Tiempo / espera |
|---|---:|---|---|---|
| **Huerto** | 6 parcelas: 3 trigo, 3 maíz | 1 semilla de trigo o maíz | Trigo: 6 monedas + trigo + semilla; maíz: 8 monedas + maíz + semilla | Trigo 10 s, maíz 12 s; regar acelera 4 s una vez; pausa de 1 s |
| **Corral** | 3 comederos | Trigo: +8 y huevo; maíz: +10 y leche; mixto: +16, huevo y leche | Alimentos y monedas | Enfriamiento 4 / 6 / 8 s |
| **Granero** | 2 mesas | Pan: 2 trigo + 1 huevo; tarta: 2 maíz + 2 leche | Pan: 30 monedas + pan; tarta: 45 monedas + tarta | Horno 8 / 10 s + pausa de 2 s |
| **Sistema de agua** | 3 fugas | Ninguno | 8 monedas por fuga; +24 al completar las 3 | Una sola vez; logro persistente |

- **Todo lo valida el servidor.** `AccionCampo.OnServerEvent(player, estacionId, accion)` solo lee esos campos. Ignora monedas, recompensas, cantidades o tiempos extra.
- Se comprueban perfil listo, cooldown de 0.35 s, estación existente, acción permitida, distancia (12 studs en remoto; prompts a 5), estado, inventario real y `os.time` del servidor.
- La semilla vuelve al cosechar, así que el ciclo es sostenible. El inventario inicial es 3 semillas de trigo y 3 de maíz.

### Antitrampa probado

| Intento | Respuesta del servidor | Efecto |
|---|---|---|
| Cosechar `parcela_02` sin plantar, con `{monedas=999999}` | `sin_trabajo` | Rechazado; sin monedas ni items |
| `parcela_03`: iniciar y reclamar de inmediato con `monedas`, `tiempo=0`, `listoEn=0`, recompensa falsa | `aun_no_listo`, restante 9 s | Rechazado; HUD 506 → 506 |
| Alimentar `comedero_01` con 999999 en el payload | `ok=true`, recompensa real **8** | HUD 632 → 640; extras ignorados |
| Iniciar `mesa_tarta` con payload falso y sin ingredientes | `faltan_ingredientes` (maíz 1/2, leche 0/2) | Rechazado sin consumir ni acreditar |

## Catálogo exclusivo de la granja

| ID | Squishy | Rareza | Ingreso/min | Plantilla |
|---|---|---|---:|---|
| `corderito_algodon` | Corderito Algodón | Común | 1 | corderito con lana de nube |
| `cochinita_fresa` | Cochinita Fresa | Común | 1 | cochinito rosa pastel |
| `pollito_miel` | Pollito Miel | Común | 1 | pollito amarillo miel |
| `conejito_avena` | Conejito Avena | Común | 1 | conejito con orejas largas |
| `vaquita_leche` | Vaquita Leche | Común | 1 | vaquita celeste y rosa |
| `calabacita_pastel` | Calabacita Pastel | Común | 1 | calabaza con carita |
| `pato_turquesa` | Pato Turquesa | Raro | 5 | pato celeste con copete |
| `burrito_caramelo` | Burrito Caramelo | Raro | 5 | burrito de orejas largas |
| `espantapajaros_durazno` | Espantapájaros Durazno | Raro | 5 | espantapájaros con sombrero |
| `tractorcito_menta` | Tractorcito Menta | Raro | 5 | tractor de juguete con ruedas |
| `gallina_arcoiris` | Gallina Arcoíris | **Épico** | 20 | gallina con plumas multicolor y aura |
| `girasol_guardian` | Girasol Guardián | **Legendario** | 100 | girasol sonriente con corona, luz y partículas |

- **Ingreso máximo de la granja:** 6×1 + 4×5 + 20 + 100 = **146/min**.
- **Total global:** 32 anteriores + 12 = **44**. Pasivo máximo: **200 + 146 + 146 = 492/min**.
- Raros con brillo, épico con luz/partículas, legendario con aura, luz dorada y corona; el legendario solo puede aparecer en la cumbre del molino.

### Aparición rotativa

- **20 puntos:** huerto 5, corral 5, granero 4, estanque 4, molino 1, cumbre 1; **10 celdas activas**.
- Pesos **60/27/10/3**; reaparición **8/15/25/45 s**; bonus por repetido **2/8/30/150**.
- Épico (Gallina Arcoíris) con peso 100 solo en `molino_base`; legendario (Girasol Guardián) con peso 100 solo en `molino_cumbre`.
- Simulación real de **10,000 sorteos** con `Apariciones.elegirSiguiente`, semilla 20261230: común **59.64%**, raro **27.36%**, épico **9.96%**, legendario **3.04%**; **996/996 épicos en `molino_base`** y **304/304 legendarios en `molino_cumbre`**.

## Economía nueva

### Ingreso por minuto

| Fuente | Monedas/min | Condición |
|---|---:|---|
| Cocina (20 squishys) | 200 | Pasivo, con colección completa |
| Zoo (12 squishys) | 146 | Pasivo, con colección completa |
| Granja (12 squishys) | 146 | Pasivo, con colección completa |
| **Pasivo total (HUD)** | **492** | Sin jugar minijuegos |
| Huerto en flujo continuo | 314.286 | 3 trigo + 3 maíz con riego y ciclos completos |
| Corral en óptimo conjunto | 209.60 | 13.7 usos/min de gallinas y 10 de vacas; mixto 0 |
| Granero en óptimo conjunto | 405.00 | 6 panes/min y 5 tartas/min |
| **Techo activo sostenible** | **928.886** | Modelo de flujo estacionario continuo |
| **Techo conjunto** | **1,420.886** | 492 pasivo + 928.886 activo teórico |

El corral y el granero tienen capacidades brutas mayores si se les diera insumo gratis (340 y 405/min), pero comparten el trigo, maíz, huevos y leche del huerto y del corral. El óptimo anterior cuenta cada insumo una sola vez. Los 928.886/min son un **techo teórico** de juego continuo; en partidas reales el desplazamiento y la interfaz reducen el ritmo. El sistema de agua da 48 monedas una sola vez (3×8 + bonificación de 24) y no genera ingreso recurrente.

### Tiempos de tienda y casa

| Compra | Precio | Solo pasivo 492/min | Techo conjunto 1,420.886/min |
|---|---:|---:|---:|
| Pista de raro | 20 | 2.44 s | 0.84 s |
| Trampolín mejor | 40 | 4.88 s | 1.69 s |
| Acceso zona alta | 80 | 9.76 s | 3.38 s |
| Paquete de los tres | 140 | 17.07 s | 5.91 s |
| Alfombra Nube | 50 | 6.10 s | 2.11 s |
| Cuadro Squishy Sonriente | 120 | 14.63 s | 5.07 s |
| Planta Suculenta | 260 | 31.71 s | 10.98 s |
| Lámpara Nube | 520 | 1 min 3.41 s | 21.96 s |
| Mesita de Té | 900 | 1 min 49.76 s | 38.01 s |
| Cama Squishy | 1,500 | 3 min 2.93 s | 1 min 3.34 s |
| Estante de Tesoros | 2,400 | 4 min 52.68 s | 1 min 41.35 s |
| Butaca Fresa | 4,200 | 8 min 32.20 s | 2 min 57.35 s |
| **Casa completa** | **9,950** | **20 min 13.41 s** | **7 min 0.16 s** |

Los precios no cambiaron. Los tiempos por pasivo son los que se sostienen sin interactuar; los del techo conjunto exigen jugar los minijuegos de forma continua. El detalle por mueble y por estación está en [verificacion_prueba8.json](evidencia/prueba8/verificacion_prueba8.json).

## Pruebas y regresión

### QA aislado de granja: tres sesiones

- **Perfil QA limpio v4** sin `campo`, 500 monedas, 0/44 y tasa 0. Al cargar recibió 3 semillas de trigo y 3 de maíz; 10/10 apariciones de granja activas sobre 20 puntos, 0 errores.
- **Sesión 1:** E real para sembrar/cosechar trigo y alimentar gallinas; se inició pan por remoto; se repararon las tres fugas con E real. HUD final: 554 monedas, Cosechas 6, Corral 2, Recetas 0, Agua 3/3; quedaron `parcela_05` y `mesa_pan` en `trabajando`. Lectura directa de DataStore: perfil v4, 554 monedas, campo y tiempos presentes, candado vacío.
- **Sesión 2:** restauró exactamente 554 monedas, inventario, contadores, `parcela_05` y `mesa_pan` en curso. Reclamó el pan con E real (Recetas 1, Pan 1), completó las tres fugas (Agua 3/3, logro persistente) y luego ganó las **12/12 especies de granja** en 26.9 s / 26 intentos (incluidos `gallina_arcoiris@molino_base` y `girasol_guardian@molino_cumbre`).
- **Cierre de colección QA:** solo en el almacén QA se usaron `SquishyDebug.LlenarColeccion` y `LlenarZoo` para sumar cocina 20 y zoo 12; la granja 12 fue real. Resultado: **44/44**, **+492/min**, vitrinas **20/20 (200/min)**, **12/12 (146/min)** y **12/12 (146/min)**.
- **Sesión 3:** restauró 44/44, +492/min, 12/12 de granja en vitrina y trabajos pendientes; se cosechó `parcela_05` con E real (maíz +1, semilla +1, Cosechas 7). DataStore final QA: v4, 1580.493 monedas, 44 owned, candado vacío.

### Regresión de producción

- Cargó el perfil real v4 sin `campo`: **20/44**, cocina 20/20, zoo 0/12, granja 0/12, +200/min, stats 99/79, mejoras activas, casa 0/8, reto `rebote_total` 5/5 sin reclamar, vitrinas 20/20, 0/12 y 0/12. Recibió las semillas iniciales y quedó con campo listo.
- Se intentó comprar `trampolin_mejor` ya poseído: HUD “Ya tienes esa mejora permanente.”, evento de audio `compra_rechazada` con `Cuenta_reject` 0→1; no se descontaron monedas.
- El perfil quedó v4 con 20 owned de cocina, zoo/granja 0, casa 0, stats 99/79, mejoras y reto intactos, candado vacío. El cambio de monedas (+82.8015) equivale al devengo normal de 200/min.
- **QA de casa separado:** cargó 20/44 con cocina 20/20, 8/8 muebles (`CASA · 8/8 · DECORAR`), granja 0/12, +200/min, semillas 3/3, audio 11/11 y consola 0 errores / 0 avisos.

## Pruebas anteriores

- [Prueba 8 — Granja Squishy](REPORTE.md) · actual
- [Prueba 7 — Zoo Squishy](REPORTE_prueba7.md)
- [Prueba 6 — mini casa y decoración persistente](REPORTE_prueba6.md)
- [Prueba 5 — set ASMR propio](REPORTE_prueba5.md)
- [Prueba 4 — publicación privada y DataStore real](REPORTE_prueba4.md)
- [Prueba 3 — rotación, tienda y reto diario](REPORTE_prueba3.md)
- [Prueba 2 — catálogo, vitrina, monedas y guardado](REPORTE_prueba2.md)
- [Prueba 1 — prototipo y primera evidencia MCP](REPORTE_prueba1.md)

## Límites y transparencia

- Las pruebas de granja se hicieron en el almacén QA aislado; producción conserva cocina 20/20 y zoo/granja en 0/12.
- Las recogidas de granja usaron teletransporte del servidor entre apariciones activas; el motor de aparición, contacto, entrega, guardado y vitrina fueron los reales.
- La evidencia 08 es un **preview de Studio** con las 12 plantillas reales colocadas temporalmente en la vitrina y retirado antes de guardar. El runtime QA confirmó por atributos y DataStore los 12/12 exhibidos.
- A partir de la segunda sesión, el capturador MCP de Cliente devolvió el visor 3D en blanco y solo conservó el HUD; por eso las áreas son capturas de Edición y 11-12 son evidencia de interfaz. La consola no reportó errores.
- El texto de los prompts (BillboardGui) no se incluye en las capturas del capturador MCP, pero los E reales, el estado `ActionText`/`Enabled` y el HUD confirmaron su funcionamiento.
- La tarta está implementada y su rechazo por ingredientes se probó; no se completó una tarta exitosa en QA. Las cuatro mecánicas sí tuvieron al menos una recompensa real: huerto, corral, pan y agua.
- Sin video dedicado. Rachas/login, eventos por hora, intercambio, canción y multijugador competitivo siguen fuera de esta prueba.

La experiencia sigue **privada** hasta indicación de Dani. Sin Robux, intercambio, canción ni assets de audio de terceros.
