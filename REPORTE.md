# SquishyMiniatura — prueba 8: Granja Squishy

**Proyecto:** MiniVerseSquishy · **Fecha local:** 30 de diciembre de 2026 (America/Mexico_City)
**Base:** `main` en `33186fa` (prueba 7); concepto completo en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md), commit `90f156a`.
**Estado:** cerrada; experiencia **PRIVATE**, nube **versión 27**, copia local **206,440 bytes**, SHA-256 `bb5814a74faa3b975d15406d3fce7580bc3e9a4a317462d685748cf8f7699ba8`. Sin Robux, intercambio, canción ni audios nuevos.

## 1. Resultado

La **Granja Squishy** es la tercera zona jugable del miniverso. Se conecta al Zoo mediante un puente pastel y un arco **GRANJA SQUISHY**. Tiene cinco áreas distinguibles —**Huerto, Corral, Granero, Estanque y Molino**—, **cuatro minijuegos de campo** repartidos en **14 estaciones** y **12 squishys exclusivos** con plantillas propias, aparición rotativa y vitrina de 12 plazas.

La prueba de fuego de la regla 1 volvió a pasar: **`Apariciones` no tuvo cambios**; se instanciaron tres motores del mismo módulo. Los minijuegos viven en un motor genérico servidor (`MinijuegosCampo`) alimentado por un catálogo de datos (`MinijuegosCatalogo`), sin lógica específica de granja dentro del motor. La tienda, retos, casa, sonido y plataforma no se reescribieron.

![Entrada a la Granja Squishy](evidencia/prueba8/01_entrada_granja.jpg)

## 2. Mapa de la granja

- **Conexión:** puente de tableros pastel de 10.4 studs desde el borde este del Zoo (x≈16) hasta la granja (x≈26), con barandas, postes, farolitos y arco de entrada con cartel legible por ambas caras.
- **Plataforma:** 84×72 studs, centro en (66, −0.5, 66), superficie transitable en y=0. La zona guardada tiene **599 descendientes**.
- **Huerto:** 6 parcelas de tierra con borde de madera, girasoles decorativos y cartel **HUERTO · PLANTAR · REGAR · COSECHA**. Tres parcelas de trigo y tres de maíz.
- **Corral:** valla pastel con puerta, fardos de heno, tres animales decorativos (gallina, vaca y ovejita), tres comederos y cartel **CORRAL · ALIMENTA A LOS ANIMALES**.
- **Granero:** edificio abierto al sur, techo a dos aguas, ventana redonda, puerta enmarcada y luz cálida interior; dos mesas de trabajo visibles desde la puerta y cartel **GRANERO · PREPARAR**.
- **Estanque:** agua translúcida con nenúfares, piedras, rueda de agua giratoria, tres puntos de fuga con agua animada y cartel **ESTANQUE · REPARA LAS 3 FUGAS**.
- **Molino:** torre cilíndrica de dos cuerpos, rotor de cuatro aspas, escalera de **20 escalones** hasta un mirador con luces y farolitos. El legendario aparece únicamente en la cima (`molino_cumbre`). Cartel **MOLINO · CUMBRE**.
- **Vitrina de granja:** **VITRINA GRANJA**, 12 plazas, tres estantes, vidrio, luces, respaldo pastel y plantillas propias. Comparte el mismo constructor y actualizador que cocina y zoo.
- **Interactivos:** cada estación tiene `ProximityPrompt` E a 5 studs, con `ActionText` que cambia según el estado (plantar, regar, cosechar, alimentar, hornear, recoger, reparar) y un ancla visible dorada sobre la estación.

## 3. Minijuegos reutilizables

`MinijuegosCampo` es una máquina de estados por estación:

1. `iniciar`: comprueba estado, pausa y requisitos; consume del inventario real.
2. `trabajar`: guarda `inicio`, `listoEn`, `regada` en el perfil; el cliente no envía tiempos.
3. `reclamar`: solo concede si `os.time` del servidor ya alcanzó `listoEn`; entrega recompensa, devuelve items y registra `usos`.
4. Estaciones inmediatas (alimentar/reparar) completan en el mismo `iniciar`. Las reparaciones `unica=true` pasan a `completado` y no se repiten; al cerrar el grupo `agua` se suma un bono.

El motor no menciona “granja”: recibe `catalogo.OrdenEstaciones`, `catalogo.Estaciones`, grupos y la carpeta de estaciones. Para otra zona bastaría un catálogo con otras definiciones y otra carpeta.

| Actividad | Mecánica | Estaciones | Requiere | Recompensa | Tiempo / espera |
|---|---|---|---|---:|---|
| Huerto | cultivar | `parcela_01/03/05` (trigo) | 1 semilla de trigo | 6 + 1 trigo + 1 semilla | 10 s; riego −4 s; pausa 1 s |
| Huerto | cultivar | `parcela_02/04/06` (maíz) | 1 semilla de maíz | 8 + 1 maíz + 1 semilla | 12 s; riego −4 s; pausa 1 s |
| Corral | alimentar | `comedero_01` gallinas | 1 trigo | 8 + 1 huevo | pausa 4 s |
| Corral | alimentar | `comedero_02` vacas | 1 maíz | 10 + 1 leche | pausa 6 s |
| Corral | alimentar | `comedero_03` mixto | 1 trigo + 1 maíz | 16 + huevo + leche | pausa 8 s |
| Granero | preparar | `mesa_pan` | 2 trigo + 1 huevo | 30 + 1 pan | horno 8 s; pausa 2 s |
| Granero | preparar | `mesa_tarta` | 2 maíz + 2 leche | 45 + 1 tarta | horno 10 s; pausa 2 s |
| Agua | reparar | `fuga_01/02/03` | nada | 8 por fuga + bono 24 | única; logro persistente |

Inventario inicial: **3 semillas de trigo y 3 de maíz**. Cada cosecha devuelve su semilla, por lo que se puede replantar indefinidamente.

### Autoridad y antitrampa

`AccionCampo.OnServerEvent(player, estacionId, accion)` solo lee dos campos. El resto se ignora. El servidor exige sesión lista, cooldown de 0.35 s, estación existente, acción permitida, distancia ≤12 studs en remoto (prompt a 5), estado válido, inventario suficiente y `os.time` real.

| Prueba | Solicitud | Respuesta | Resultado |
|---|---|---|---|
| Cosechar sin plantar | `reclamar` sobre `parcela_02`, con `{monedas=999999}` | `ok=false`, `sin_trabajo` | Rechazado; no cambia monedas ni items |
| Saltar tiempo + recompensa falsa | plantar `parcela_03` y pedir `reclamar` de inmediato con `tiempo=0`, `listoEn=0`, `monedas=999999` | `ok=false`, `aun_no_listo`, restante 9 s | HUD 506 → 506; el temporizador manda |
| Recompensa falsa en acción válida | `comedero_01/iniciar` con 999999 extra | `ok=true`, recompensa **8**, huevo +1 | HUD 632 → 640; extras ignorados |
| Ingredientes falsos | `mesa_tarta/iniciar` con pago falso | `ok=false`, `faltan_ingredientes` (maíz 1/2, leche 0/2) | Rechazado sin consumir ni acreditar |

## 4. Catálogo y aparición

| ID | Squishy | Rareza | Ingreso/min | Zona de origen |
|---|---|---|---:|---|
| `corderito_algodon` | Corderito Algodón | Común | 1 | huerto |
| `cochinita_fresa` | Cochinita Fresa | Común | 1 | corral |
| `pollito_miel` | Pollito Miel | Común | 1 | granero |
| `conejito_avena` | Conejito Avena | Común | 1 | huerto |
| `vaquita_leche` | Vaquita Leche | Común | 1 | corral |
| `calabacita_pastel` | Calabacita Pastel | Común | 1 | huerto |
| `pato_turquesa` | Pato Turquesa | Raro | 5 | estanque |
| `burrito_caramelo` | Burrito Caramelo | Raro | 5 | corral |
| `espantapajaros_durazno` | Espantapájaros Durazno | Raro | 5 | huerto |
| `tractorcito_menta` | Tractorcito Menta | Raro | 5 | granero |
| `gallina_arcoiris` | Gallina Arcoíris | **Épico** | 20 | molino |
| `girasol_guardian` | Girasol Guardián | **Legendario** | 100 | cumbre |

- **Ingreso máximo de granja:** 146/min. **Ingreso pasivo máximo total:** 200 + 146 + 146 = **492/min**.
- **Totales:** 44 en el catálogo; por zona: cocina 20, zoo 12, granja 12.
- **Aparición granja:** 20 puntos (huerto 5, corral 5, granero 4, estanque 4, molino 1, cumbre 1), 10 celdas activas, pesos 60/27/10/3, reaparición 8/15/25/45 s, bonus 2/8/30/150.
- El épico tiene `pesosZona={molino=100}` y el legendario `{cumbre=100}`. Simulación real de **10,000 sorteos** con semilla 20261230: común **59.64%** (5,964), raro **27.36%** (2,736), épico **9.96%** (996), legendario **3.04%** (304); **996/996 épicos en `molino_base`** y **304/304 legendarios en `molino_cumbre`**.
- Rarezas visibles: común sólido; raro con highlight/brillo; épico con aura, luz y partículas; legendario con aura mayor, luz dorada, partículas y corona.

## 5. Economía

### Minijuegos: ritmo por minuto

El HUD de SquishyMiniatura muestra el **ingreso pasivo** de colección (+492/min al completar las tres zonas). Los minijuegos pagan monedas puntuales que se suman a la misma cartera.

Techo del modelo de flujo estacionario continuo:

| Fuente | Monedas/min | Supuestos |
|---|---:|---|
| Huerto | **314.286** | 3 parcelas de trigo (ciclo con riego 7 s: 6 − 4 + 1) y 3 de maíz (9 s: 8 + 1); 25.714 trigo/min y 20 maíz/min |
| Corral | **209.60** | 13.7 usos/min de gallinas (8 c/u) y 10 de vacas (10 c/u), limitado por insumos; comedero mixto 0 |
| Granero | **405.00** | 6 panes/min (30 c/u) y 5 tartas/min (45 c/u); limitado por trigo/maíz/huevo/leche |
| Agua | **0 recurrente** | 3 reparaciones únicas = 48 monedas una sola vez; sin ingreso repetible |
| **Total activo sostenible** | **928.886** | 314.286 + 209.60 + 405.00 |
| **Techo pasivo** | **492** | 200 + 146 + 146 |
| **Techo conjunto** | **1,420.886** | Solo si se mantiene el ritmo activo continuo |

Restricciones del modelo (unidades por minuto): `f1+f3+2·pan ≤ 25.7143` trigo; `f2+f3+2·tarta ≤ 20` maíz; `pan ≤ f1+f3` (huevo); `2·tarta ≤ f2+f3` (leche); `f1≤15`, `f2≤10`, `f3≤7.5`, `pan≤6`, `tarta≤5`. Solución óptima: `f1=13.7`, `f2=10`, `f3=0`, `pan=6`, `tarta=5`. Las capacidades brutas aisladas de corral (340) y granero (405) no se suman porque comparten insumos.

Este es un **techo teórico**: no incluye tiempo de desplazamiento, interacción ni interfaz. El ritmo real será menor. No es una tasa automática que deba sumar el HUD.

### Tienda y casa

Precios sin cambios. Tiempos comparados con el pasivo y con el techo conjunto:

| Compra | Precio | Pasivo 492/min | Techo conjunto 1,420.886/min |
|---|---:|---:|---:|
| Pista de raro | 20 | 2.44 s | 0.84 s |
| Trampolín mejor | 40 | 4.88 s | 1.69 s |
| Acceso zona alta | 80 | 9.76 s | 3.38 s |
| Los tres | 140 | 17.07 s | 5.91 s |
| Alfombra Nube | 50 | 6.10 s | 2.11 s |
| Cuadro Squishy Sonriente | 120 | 14.63 s | 5.07 s |
| Planta Suculenta | 260 | 31.71 s | 10.98 s |
| Lámpara Nube | 520 | 1 min 3.41 s | 21.96 s |
| Mesita de Té | 900 | 1 min 49.76 s | 38.01 s |
| Cama Squishy | 1,500 | 3 min 2.93 s | 1 min 3.34 s |
| Estante de Tesoros | 2,400 | 4 min 52.68 s | 1 min 41.35 s |
| Butaca Fresa | 4,200 | 8 min 32.20 s | 2 min 57.35 s |
| **Casa completa** | **9,950** | **20 min 13.41 s** | **7 min 0.16 s** |

## 6. Auditoría de la regla 1

| Archivo | Líneas (+/−) | Qué se hizo |
|---|---:|---|
| `Apariciones.luau` | **0** | Ya era genérico desde prueba 7; tercer motor con la misma lógica |
| `TiendaCatalogo.luau` | **0** | Sin cambios; precios reutilizados |
| `RetosDiarios.luau` | **0** | Reto diario reutilizado |
| `CasaCatalogo.luau` / `CasaMuebles.luau` | **0** | Mini casa reutilizada |
| `SonidosCatalogo.luau` / `SquishyPlatform.server.luau` | **0** | Set ASMR y plataforma reutilizados |
| [Guardado.luau](src/Guardado.luau) | +6/−0 | Requiere el catálogo; agrega `campo` al perfil nuevo y lo sanea; v4 intacto |
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | +29/−2 | Añade 12 registros y vistas de granja; cocina/zoo intactas |
| [Coleccion.server.luau](src/Coleccion.server.luau) | +150/−1 | Tercer motor de aparición, motor de campo, remotos, prompts y estado HUD |
| [Vitrina.server.luau](src/Vitrina.server.luau) | +32/−4 | Tercera configuración de datos, mismo constructor |
| [HUD.client.luau](src/HUD.client.luau) | +117/−10 | Etiquetas globales, rotación de tres zonas y panel de granja |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | +15/−0 | Escucha `SonidoCampo` y reutiliza audios existentes |

**Nuevos:** [ZonasGranja.luau](src/ZonasGranja.luau) (109 líneas), [MinijuegosCatalogo.luau](src/MinijuegosCatalogo.luau) (409), [MinijuegosCampo.luau](src/MinijuegosCampo.luau) (406), [GranjaVisuales.server.luau](src/GranjaVisuales.server.luau) (139), [build_prueba8_granja.luau](tools/build_prueba8_granja.luau) (635), [build_prueba8_animales.luau](tools/build_prueba8_animales.luau) (423) y el generador de evidencia.

### Guardado v4

- Mismo almacén `SquishyMiniatura_Perfiles_v3`, misma clave `User_<UserId>`, misma versión **4**.
- `campo = { inventario, estaciones, logros }` es un campo aditivo. No hubo migración ni pérdida de perfiles.
- Un perfil v4 existente sin `campo` recibe las semillas iniciales **una sola vez**. Si `campo` ya existe con inventario vacío, no se le regalan semillas de nuevo.
- El saneamiento valida items, estaciones, estados, `usos`, tiempos dentro de rango, grupos completos y unicidad. Los tiempos se guardan en Unix del servidor; un rejoin no reinicia un cultivo ni un horneado.
- Las pruebas de dos sesiones restauraron trabajos en curso (`parcela_05` y `mesa_pan`) y la tercera sesión cosechó el cultivo pendiente con E real.

## 7. QA de granja: tres sesiones

**Almacén QA:** `SquishyMiniatura_QA_Granja_20261230`, perfil v4 limpio con 500 monedas, 0 owned, tasa 0 y sin `campo`.

### Sesión 1
- Inicio: perfil listo, DataStore/listo, 10/10 celdas activas sobre 20 puntos, 0 errores, 12 plantillas, semillas 3/3.
- **E real** en parcela de trigo: estado `trabajando`, se consume 1 semilla; HUD muestra siembra. **E real** de cosecha: +6 monedas, +1 trigo, +1 semilla; HUD 518 monedas, Cosechas 3.
- **E real** en comedero de gallinas: +8 monedas y huevo; HUD Corral 2, Huevo 2.
- **E real** para recoger pan; HUD Recetas 1, Pan 1.
- **E real** en las tres fugas: las tres `completado/usos 1`, Agua 3/3, logro de agua.
- Se dejó `parcela_05` (maíz) y `mesa_pan` (pan) en `trabajando`. Salida observada: 554 monedas, inventario semT 3, semM 2, trigo 1, maíz 1, huevo 1; Cosechas 6, Corral 2, Recetas 0, Agua 0 (antes de las fugas). Lectura directa del DataStore tras cerrar: **v4, 554.0000 monedas, owned 0, campo presente, tiempos guardados, candado vacío**.

### Sesión 2
- Restauró **exactamente** 554 monedas, inventario y trabajos en curso: `parcela_05=trabajando/reclamar`, `mesa_pan=trabajando/reclamar`, `mesa_tarta=idle`. 0 errores.
- **E real** en `mesa_pan`: +30 monedas, Pan 1, Recetas 1 (HUD 584).
- **E real** en las tres fugas: 3/3 completadas, bono de grupo +24, `logro.agua=true`.
- **Recogidas reales de granja:** un bucle QA del servidor teletransportó al personaje a las apariciones activas reales y esperó contacto. Resultado: **12/12 en 26.9 s**, 26 intentos, subiendo a **+146/min**. Incluyó `gallina_arcoiris@molino_base` (épico) y `girasol_guardian@molino_cumbre` (legendario).
- **Cierre QA de vitrinas:** solo en el almacén QA se llamó a `SquishyDebug.LlenarColeccion` y `LlenarZoo` para completar la cocina 20 y el zoo 12; la granja 12 fue ganada. Resultado: **44/44**, **+492/min**, vitrinas cocina **20/20 (200/min)**, zoo **12/12 (146/min)** y granja **12/12 (146/min)**.
- Lectura directa tras cerrar: **v4, 1010.1830 monedas, owned 44 (20/12/12), campo semillas/trigo/maíz/huevo/pan persistidos, `parcela_05=trabajando`, `logro.agua=true`, candado vacío**.

### Sesión 3
- Restauró **44/44**, etiqueta `ZOO 12/12 · GRANJA 12/12`, **+492/min**, monedas 1209, inventario y Agua 3/3.
- **E real** en `parcela_05`: `trabajando → idle`, `usos=1`, +1 maíz, +1 semilla de maíz, +8 monedas; Cosechas 7.
- Lectura directa final: **v4, 1580.4930 monedas, owned 44, `parcela_05=idle/usos 1`, `logro.agua=true`, candado vacío**.

## 8. Regresión de producción y casa

### Producción (sin QA)
- Perfil real: **v4**, 20 owned, cocina **20/20**, zoo **0/12**, granja **0/12**, ingreso **+200/min**, stats 99/79, upgrades `trampolinMejor=true`, `accesoZonaAlta=true`, casa 0/8, reto `rebote_total` 5/5 sin reclamar.
- El campo nuevo apareció con semillas 3/3 y estaciones vacías; apariciones de granja 10/10 sobre 20 puntos, vitrina de granja 0/12.
- Vitrinas: cocina **20/20 ingreso 200**, zoo **0/12**, granja **0/12**.
- Tienda: al pedir `trampolin_mejor` ya poseído, HUD mostró “Ya tienes esa mejora permanente.” y el audio marcó `compra_rechazada` con `Cuenta_reject` 0→1; no hubo cobro.
- **DataStore directo final:** v4, 4836.0530 monedas, 20 owned de cocina, 0 de zoo, 0 de granja, stats 99/79, mejoras y reto intactos, casa 0, `campo` con semillas 3/3, candado vacío. La diferencia de monedas (+82.8015) equivale al devengo normal de 200/min durante 24.84 s; no hubo premio de minijuego.
- **Consola:** server y client `history=1`, **0 errores / 0 avisos**; único output `[BattleMon] connector listo`. Sonido: 11/11 AudioPlayer listos; botón `SONIDO ON`.

### Casa (QA separado)
- Almacén `SquishyMiniatura_QA_Casa_20261230`: v4, 20 owned, **8 muebles**, sin `campo` antes de cargar.
- En sesión: **20/44**, cocina 20/20, zoo 0/12, granja 0/12, +200/min, **8 modelos colocados** en `MiniCasa.Colocados`, botón HUD **`CASA · 8/8 · DECORAR`**, semillas 3/3, apariciones de granja 10/10, vitrinas 20/20, 0/12 y 0/12, audio 11/11. Consola servidor y cliente **0 errores / 0 avisos**.

## 9. Evidencia

Carpeta [`evidencia/prueba8/`](evidencia/prueba8) · [verificación JSON](evidencia/prueba8/verificacion_prueba8.json).

| # | Archivo | Tipo | Qué muestra |
|---:|---|---|---|
| 01 | [01_entrada_granja.jpg](evidencia/prueba8/01_entrada_granja.jpg) | Edición | Puente, arco GRANJA SQUISHY, vitrina, estanque, granero y molino |
| 02 | [02_huerto_parcelas.jpg](evidencia/prueba8/02_huerto_parcelas.jpg) | Edición | Cartel HUERTO, 6 parcelas y vitrina al fondo |
| 03 | [03_corral_animales.jpg](evidencia/prueba8/03_corral_animales.jpg) | Edición | Valla, 3 animales, 3 comederos y cartel |
| 04 | [04_granero_preparar.jpg](evidencia/prueba8/04_granero_preparar.jpg) | Edición | Granero, cartel y dos mesas visibles |
| 05 | [05_estanque_reparar_agua.jpg](evidencia/prueba8/05_estanque_reparar_agua.jpg) | Edición | Estanque, tres fugas, rueda y carteles de área |
| 06 | [06_molino_cumbre.jpg](evidencia/prueba8/06_molino_cumbre.jpg) | Edición | Molino, rotor, escalera y mirador |
| 07 | [07_panorama_granja.jpg](evidencia/prueba8/07_panorama_granja.jpg) | Edición | Las cinco áreas junto al zoo |
| 08 | [08_vitrina_granja_12_preview.jpg](evidencia/prueba8/08_vitrina_granja_12_preview.jpg) | Preview Studio | 12 plantillas reales en la vitrina con el criterio de Vitrina.server; retiradas antes de guardar. **No es captura de runtime** |
| 09 | [09_huerto_cosecha_recompensa_hud.jpg](evidencia/prueba8/09_huerto_cosecha_recompensa_hud.jpg) | Cliente real | HUD 518 monedas, Cosechas 3 y mensaje de cosecha +6, semilla y trigo |
| 10 | [10_huerto_sembrado_hud.jpg](evidencia/prueba8/10_huerto_sembrado_hud.jpg) | Cliente real | HUD 506 monedas, Cosechas 1, mensaje de siembra |
| 11 | [11_corral_alimentar_hud.jpg](evidencia/prueba8/11_corral_alimentar_hud.jpg) | Solo HUD | 534 monedas, Corral 2, Huevo 2, mensaje de alimentación +8 y huevo |
| 12 | [12_hud_final_44_492.jpg](evidencia/prueba8/12_hud_final_44_492.jpg) | Solo HUD | 44/44, +492/min, inventario y Agua 3/3 |

## 10. Límites y transparencia

1. **Capturas de mundo:** 01–07 son vistas de Edición. En la primera sesión Play el capturador MCP de Cliente dio 3D correcto (09 y 10); desde la segunda sesión devolvió el visor 3D blanco y solo el HUD (11 y 12). No hay fotograma de las vitrinas llenas en runtime; los atributos del servidor y el DataStore sí confirmaron 20/20, 12/12 y 12/12.
2. **Evidencia 08:** es un montaje de Studio para mostrar las 12 plantillas reales en la vitrina; se retiró antes de guardar la versión 27. El runtime QA y la sesión 3 verificaron los 12/12.
3. **Recogidas:** se hicieron en QA aislado con teletransporte del servidor entre apariciones activas; el motor de aparición, contacto, entrega, HUD, guardado y vitrina fueron los reales. Producción conserva zoo y granja en 0/12.
4. **Economía activa:** 928.886/min es un techo teórico de flujo continuo; no es una tasa automática ni está sumado al HUD.
5. **Tarta:** el sistema de tarta está implementado y se probó el rechazo de `mesa_tarta` por ingredientes; no se completó una tarta exitosa en QA. Las cuatro mecánicas (huerto, corral, granero con pan y agua) sí dieron recompensas reales.
6. **Prompts:** el capturador MCP no incluye BillboardGui; el texto/Enabled se verificó en Cliente y Servidor y los E reales dispararon plantar, regar, cosechar, alimentar, recoger y reparar.
7. **Fuera de alcance:** multijugador competitivo, intercambio, rachas/login, eventos por hora, canción y Robux; no hay video dedicado. Todo es primitiva pastel propia y la experiencia sigue privada.

## 11. Tiempo y cierre

Tiempo activo aproximado: **45–50 minutos** desde la relectura del concepto hasta el cierre documental. La experiencia permanece **PRIVATE**; no se publicó ni se añadieron Robux, intercambio, canción o audios nuevos.
