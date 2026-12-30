# SquishyMiniatura — prueba 7: zona Zoo Squishy

**Proyecto:** MiniVerseSquishy · **Fecha local:** 30 de diciembre de 2026 (America/Mexico_City)
**Base:** `main` en commit `ca7977d` (prueba 6); concepto leído completo en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md), commit `90f156a`.
**Estado:** cerrada técnicamente; experiencia **PRIVATE**, nube **versión 21**, copia local **182,471 bytes**. Sin Robux, intercambio, canción ni audios nuevos.

## Resultado

El **Zoo Squishy** quedó como segunda zona jugable del miniverso, conectada a la cocina por un puente pastel y un arco **ZOO SQUISHY**. Tiene **4 hábitats** distinguibles (Pradera, Estanque, Selva Suave y Nieve), **4 atracciones funcionales** (carrusel, rueda de la fortuna, Tortuga Tarta montable y Vaca Pastel para alimentar) y **12 squishys animales exclusivos** con tarifas por rareza, catálogo como datos, aparición rotativa propia y **vitrina del zoo de 12 plazas** junto a la vitrina de la cocina de 20.

La prueba de fuego de la regla 1 pasó: **no se reescribieron colección, aparición, tienda ni guardado**. `Apariciones` ya filtraba por `item.zona`; se le inyectaron zona/catálogo/plantillas/carpeta y se instanció un segundo motor para el zoo. `Guardado.luau`, `TiendaCatalogo.luau`, `RetosDiarios.luau`, los módulos de casa y `SquishyPlatform.server.luau` no tuvieron **ninguna línea cambiada**. La colección del zoo se guarda en el mismo mapa `owned` con los mismos IDs y esquema v4.

Se probó en un DataStore QA aislado: el perfil cargó con cocina 20/20 y zoo 0/12; se recogieron realmente las **12 especies** (comunes, raras, Tigre Mantequilla épico y Oso Polar Malvavisco legendario en `nieve_cumbre`). El ingreso pasó de **+200/min a +346/min**; las vitrinas mostraron **20/20 cocina (200/min)** y **12/12 zoo (146/min)**. Una segunda sesión Play restauró **32/32**, **+346/min**, ambas vitrinas y HUD `CASA · 8/8` cuando se probó el almacén de la casa. Producción cargó 20/20 cocina, 0/12 zoo, +200/min, casa vacía, tienda y sonido funcionando; **LogService final: 0 errores, 0 avisos** en servidor y cliente.

## 1. Auditoría de reutilización (regla 1)

| Archivo | Cambio | Qué se reutilizó / qué se adaptó |
|---|---:|---|
| `Guardado.luau` | **0 líneas** | Sigue esquema v4, almacén `SquishyMiniatura_Perfiles_v3` y clave `User_<UserId>`. Su lista blanca usa `Catalogo.IdsValidos()`, que ahora incluye los 32 IDs. No hubo migración destructiva ni campo nuevo. |
| `TiendaCatalogo.luau` | **0 líneas** | Los precios de trampolín, pista y acceso no cambiaron; la economía del zoo se suma sola a `calcularIngreso`. |
| `RetosDiarios.luau` | **0 líneas** | El reto diario reutiliza el mismo sistema; las recogidas del zoo pueden aportar a «recolectar» sin código nuevo. |
| `CasaCatalogo.luau` / `CasaMuebles.luau` | **0 líneas** | Los 8 muebles y su persistencia no se tocaron; se revalidaron cargando el QA de casa. |
| `SonidosCatalogo.luau` / `SquishyPlatform.server.luau` | **0 líneas** | Set ASMR de 11 audios y cojines de cocina intactos. |
| `Apariciones.luau` | **+9 / −6** | Ya era casi genérico: filtraba por `item.zona` y leía puntos/reglas de la zona. Se añadieron `opciones.zona`, `opciones.catalogo`, `opciones.plantillas` y celdas por zona; los candidatos salen de `catalogo.PorZona[zonaId]`. Sorteo ponderado, respawn, animación, duplicados activos e historial son el mismo código. |
| `CatalogoSquishys.luau` | **+42 / −9** | Se añadió `PorZona`, `Todas`, `ZooLista`, `TotalesRarezaPorZona` y el parámetro opcional `zona` en `agregar`. **12 registros nuevos**; `Lista` de cocina sigue teniendo 20 registros y su `Total` sigue siendo 20 para compatibilidad. |
| `Coleccion.server.luau` | **+118 / −20** | Se creó un segundo `motorZoo = Apariciones.nuevo(...)` del mismo módulo; animación, contacto, `otorgar` y respawn recorren la lista `motores`. Se añadieron contadores/estado zoo y `LlenarZoo` solo Studio. `procesarCompra`, compra de muebles, retos y guardado no se reescribieron. |
| `Vitrina.server.luau` | **+102 / −60** | Se generalizó a la tabla `VITRINAS` con dos configuraciones de datos: cocina (20 plazas, distribución original) y zoo (12 plazas). El mismo `crearExhibido` y la misma lógica de dueño/ingresos sirven a ambas. |
| `HUD.client.luau` | **+23 / −19** | Contador global `x/32`, etiqueta `ZOO x/12`, panel de pendientes de cocina y rotación combinada Cocina+Zoo. Panel de tienda, casa y botones existentes se conservan. |
| `AudioSquishy.client.luau` | **+10 / −0** | Escucha `SonidoZoo` y reutiliza `squash`/`pop` existentes para alimentar. Sin assets nuevos. |
| `ZonasZoo.luau` | nuevo | Datos de la zona: 20 puntos, 4 hábitats + cumbre, 10 celdas activas, pesos por rareza/hábitat, demoras y bonus. |
| `ZooAtracciones.server.luau` | nuevo | Comportamiento de las 4 atracciones y prompts; no contiene datos de catálogo de squishys. |
| `build_prueba7_zoo.luau` / `build_prueba7_animales.luau` | nuevos | Geometría idempotente del mapa, vitrina y plantillas animales con primitivas propias. |

**Conclusión de auditoría:** el zoo aportó mapa, puntos, catálogo y constructores visuales; no fue necesario reescribir los sistemas centrales. El único cambio de infraestructura fue inyectar datos al motor de apariciones y poder mantener dos instancias en el mismo servidor.

## 2. Zona Zoo: mapa y hábitats

- **Conexión:** puente pastel de 10 studs de largo y 8 de ancho desde el borde de la cocina en x=-24, z=24 hasta la plataforma del zoo en z=34; barandales lavanda y arco con letrero **ZOO SQUISHY**, remates dorados y focos.
- **Plataforma:** centro `(-24,-0.5,68)`, tamaño **80 × 1 × 68**, superficie jugable y=0. Camino central crema de 28 studs que enlaza entrada, atracciones y vitrina.
- **Total en Edit:** **407 partes** bajo `Workspace.SquishyMiniatura.Zoo`.
- **Atributos del modelo:** `ZonaId=zoo`, `EntradaExterior=(-24,0,24.5)`, `EntradaZoo=(-24,0,35)`, `HabitatCount=4`, `AtraccionCount=4`, `PuntosAparicion=20`.

| Hábitat | Ubicación / tamaño | Elementos que lo distinguen |
|---|---|---|
| **PRADERA** | x `[-62,-38]`, z `[38,60]` | Pasto menta, cerca de madera pastel con entrada por el este, dos árboles frutales pastel, flores pastel, pacas de heno, cartel y Vaca Pastel Grande |
| **ESTANQUE** | x `[-10,14]`, z `[38,60]` | Agua celeste semitransparente, borde arena, nenúfares con flores, juncos con espiga, muelle de madera, barca pastel con vela y cartel |
| **SELVA SUAVE** | x `[-62,-38]`, z `[70,96]` | Suelo verde selva, cuatro palmeras pastel de hojas redondeadas, arbustos, flores, cartel y puntos entre vegetación |
| **NIEVE** | x `[-10,14]`, z `[70,96]` | Nieve blanca-azulada, iglú con túnel y puerta, muñeco de nieve con sombrero rosa, montículos, cristales de hielo, rampa helada y cumbre con plataforma |

Los cuatro carteles tienen nombre legible en SurfaceGui y están orientados hacia la entrada/cocina. La cumbre de nieve es el punto más difícil: una rampa inclinada de 10 studs de recorrido y 4 de subida lleva a la plataforma `CumbreHielo`, donde solo puede aparecer el legendario del zoo.

## 3. Catálogo exclusivo del zoo (12 animales)

Los animales son primitivas propias en `ServerStorage.ZooPlantillas`. Cada uno tiene cuerpo, rostro, ojos, patas/aletas/cola según especie y colores pastel propios. **Común** es sólido; **raro** lleva `Highlight` y luz suave; **épico** tiene aura, luz y partículas; **legendario** tiene aura dorada, luz animada por el motor, dos emisores de partículas y corona. Las tarifas son exactamente las del catálogo existente.

| ID | Nombre | Rareza | Ingreso/min | Hábitat base | Visual / arquetipo |
|---|---|---|---:|---|---|
| `vaca_pastel` | Vaca Pastel | Común | 1 | pradera | Vaca rosa/crema con manchas lavanda y menta, cuernitos y cascabel |
| `ovejita_nube` | Ovejita Nube | Común | 1 | pradera | Cuerpo de nubes de lana blanca-lavanda, carita y orejitas |
| `poni_caramelo` | Poni Caramelo | Raro | 5 | pradera | Poni durazno con crin lavanda, cola y cuatro patas |
| `patito_limon` | Patito Limón | Común | 1 | estanque | Cuerpo limón, pico y patas durazno, copete crema |
| `tortuguita_matcha` | Tortuguita Matcha | Común | 1 | estanque | Caparazón menta con manchas, panza crema y patitas |
| `pez_arcoiris` | Pez Arcoíris | Raro | 5 | estanque | Pez azul con aletas rosa/durazno y escamas pastel |
| `monito_durazno` | Monito Durazno | Común | 1 | selva | Monito durazno, orejotas rosas, carita crema y cola rizada |
| `tucan_fresa` | Tucán Fresa | Raro | 5 | selva | Tucán rosa con pico grande durazno, alas ciruela y cola pastel |
| `tigre_mantequilla` | Tigre Mantequilla | **Épico** | 20 | selva | Tigre mantequilla con rayas ciruela, hocico crema, aura y partículas |
| `foca_azucar` | Foca Azúcar | Común | 1 | nieve | Foca blanco-azulada con aletas, bigotes y copito |
| `zorro_artico` | Zorro Ártico | Raro | 5 | nieve | Zorro blanco-hielo, hocico alargado, orejas altas y cola en capas |
| `oso_polar_malvavisco` | Oso Polar Malvavisco | **Legendario** | 100 | **cumbre** | Oso blanco-azulado con corona dorada, aura legendaria y partículas |

### Ingreso nuevo y totales

| Zona | Comunes | Raros | Épicos | Legendario | Ingreso máximo |
|---|---:|---:|---:|---:|---:|
| Cocina | 10 × 1 | 6 × 5 | 3 × 20 | 1 × 100 | **200/min** |
| Zoo | 6 × 1 | 4 × 5 | 1 × 20 | 1 × 100 | **146/min** |
| **Total** | **16** | **10** | **4** | **2** | **346/min** |

**Nuevo ingreso máximo total: +346/min**, un **73 % más** que los 200/min de la cocina. La colección global pasa de 20 a **32** squishys. El contador principal de la cocina sigue siendo 20/20 y los ingresos se suman automáticamente en `calcularIngreso`.

## 4. Aparición rotativa del zoo

[`ZonasZoo.luau`](src/ZonasZoo.luau) aporta **20 puntos**: 5 pradera, 5 estanque, 5 selva, 4 nieve y **1 cumbre**. El motor usa **10 celdas activas**, nunca dos del mismo animal simultáneamente, y no repite el punto anterior del mismo ítem.

| Rareza | Peso | Demora al reaparecer | Bonus por repetido | Hábitats permitidos |
|---|---:|---:|---:|---|
| Común | 60 | 8 s | 2 | pradera 30%, estanque 25%, selva 25%, nieve 20% |
| Raro | 27 | 15 s | 8 | pradera 15%, estanque 25%, selva 30%, nieve 30% |
| Épico | 10 | 25 s | 30 | **selva 100%** (solo Tigre Mantequilla) |
| Legendario | 3 | 45 s | 150 | **cumbre 100%** (solo `nieve_cumbre`) |

**Simulación de 10,000 elecciones usando el mismo `Apariciones.elegirSiguiente` y semilla 20261230:**

| Rareza | Sorteos | % observado | Puntos usados |
|---|---:|---:|---|
| Común | 5,964 | **59.64%** | 6 especies repartidas en los 4 hábitats comunes |
| Raro | 2,736 | **27.36%** | 4 especies repartidas en pradera/estanque/selva/nieve |
| Épico | 996 | **9.96%** | Tigre Mantequilla; 100% en puntos `selva_*` |
| Legendario | 304 | **3.04%** | Oso Polar Malvavisco; **304/304 en `nieve_cumbre`** |

En runtime real se observaron 10/10 activos al inicio, 20 puntos, 0 errores del motor y las recogidas reales incluyeron a `oso_polar_malvavisco@nieve_cumbre` y `tigre_mantequilla@selva_musgo`.

## 5. Atracciones funcionales

[`ZooAtracciones.server.luau`](src/ZooAtracciones.server.luau) corre en servidor y actualiza todo desde `Heartbeat`.

| Atracción | Funcionamiento | Evidencia de runtime |
|---|---|---|
| **Carrusel Squishy** | Modelo `Giro` con toldo rosa, columnas, seis monturas pastel y focos. Rota sobre Y a **24°/s**; actualiza `Angulo` y `Vueltas` | Muestra temprana: **88.08°, 4 vueltas**. En sesión 2: **139.70°, 5 vueltas** |
| **Rueda de la Fortuna** | Aro de 12 segmentos, 8 rayos, centro dorado y 8 cabinas pastel; soporte estático. Gira sobre Z a **15°/s**; actualiza `Angulo` y `Vueltas` | Muestra: **235.05°, 2 vueltas**. En sesión 2: **132.31°, 3 vueltas** |
| **Tortuga Tarta montable** | Tortuga grande de 15 partes con `Seat` invisible y `ProximityPrompt` **E · Montar**. Al sentarse un Humanoid, patrulla una órbita elíptica de 6.8 × 4.4 studs a **0.30 rad/s**, orientada hacia la tangente; salto desmonta | **E real** mantenido: `ocupante=true`, `Jinete=Daniel_CB096`, `Humanoid.Sit=true`, `SeatPart=Asiento`. Pasó de `(-24,2.15,84)` a `(-25.91,2.15,80.94)` en ~1.2 s; a ~24 s llevaba **2 vueltas** con HRP `(-24.03,5.64,83.54)`. Space dejó `ocupante=false`, `SeatPart=nil`, `Sit=false` |
| **Vaca Pastel Grande: alimentar aplastando** | 20 partes; `ProximityPrompt` **E · Alimentar** en la boca. Por servidor: cooldown 1.5 s, contador `Alimentaciones`, `ScaleTo(0.88)` durante 0.16 s y regreso a 1.0, corazones pastel y sonidos ASMR existentes `squash` + `pop` | **E real** mantenido 350 ms: `Alimentaciones 0→1`, `UltimoAlimentador=Daniel_CB096`, escala volvió a 1.0, corazones se activaron durante la animación; cliente `Cuenta_squash=1`, `Cuenta_pop=1`, último evento `zoo_soltar` |

**Control:** el cliente no mueve atracciones ni acredita recompensas. `ProximityPrompt.Triggered` y `Seat:Sit()` se ejecutan en el servidor; la rotación y el paseo son estado de servidor replicado. Los atributos `Funcional=true` están en las cuatro atracciones.

## 6. Vitrina del zoo sin romper la cocina

[`Vitrina.server.luau`](src/Vitrina.server.luau) conserva la vitrina de la cocina tal cual (20 plazas: 10 comunes, 6 raros, 3 épicos, 1 legendario) y añade una segunda configuración para `Zoo.VitrinaZoo`.

- **VitrinaZoo:** modelo pastel de 3 estantes, vidrio translúcido, luces y letrero **VITRINA ZOO** al fondo de la plaza; `WorldPivot=(-24,0,98.5)`, capacidad **12**.
- **Distribución zoo:** 6 comunes en el estante inferior, 4 raros en el medio, 1 épico + 1 legendario arriba.
- **Pruebas reales:** tras recoger los 12 animales, `VitrinaPersonal` mantuvo **20/20 exhibidos e ingreso 200/min**; `VitrinaZoo` mostró **12/12** con los 12 IDs y **146/min**. La captura de la vitrina zoo los muestra a los 12, incluido el oso con corona y el tigre.
- En la sesión 2 y en el QA de la casa las vitrinas se reconstruyeron desde `owned`; la de cocina permaneció 20/20 y la del zoo 12/12 o 0/12 según el perfil.

## 7. Pruebas: colección, dos sesiones, economía y regresión

### QA aislado y sesión 1

Almacén **`SquishyMiniatura_QA_Zoo_20261230`**: copia del perfil de producción con cocina 20/20, +200/min, coins ajustadas a 5,000 y zoo vacío. `Workspace.AlmacenPrueba` solo existe en Studio y se retiró antes de guardar.

- Inicio: `owned=20` (cocina 20, zoo 0), `rate=200`, DataStore/listo, cocina 12/12 activos sobre 35 puntos, zoo **10/10 activos sobre 20 puntos**, `erroresZoo=0`.
- **Recogidas reales:** teletransporte de QA del servidor a cada aparición activa; `tocaModelo`, `otorgar`, sonido, contadores y guardado reales. En **41.4 s y 37 intentos** se recogieron las **12 especies** del zoo. Orden registrado:
  `ovejita_nube@pradera_flores`, `vaca_pastel@nieve_copo`, `patito_limon@nieve_ventisquero`, `foca_azucar@nieve_escultura`, `pez_arcoiris@estanque_nenufar`, `monito_durazno@pradera_pasto`, `tucan_fresa@estanque_orilla`, `tortuguita_matcha@pradera_cerca`, `poni_caramelo@selva_roca`, `zorro_artico@selva_musgo`, **`tigre_mantequilla@selva_musgo [Épico]`**, **`oso_polar_malvavisco@nieve_cumbre [Legendario]`**.
- Resultado: **owned 32**, cocina 20, zoo 12, **rate 346/min**, stats 148 recogidas / 116 repeticiones (incluye repetidos reales durante la búsqueda). HUD `32 / 32`, etiqueta `COLECCIÓN TOTAL · ZOO 12/12`, rotación combinada.
- Lectura directa al salir: **v4, coins 7966.8500, cocina 20, zoo 12, stats 148/116, lock vacío**.

### Sesión 2

Nuevo Play sobre el mismo almacén:

- `DataStore/listo/persiste=true`, **owned 32**, cocina **20**, zoo **12**, **rate 346/min**, coins 8207.848 al inicio.
- HUD: `32 / 32`, `COLECCIÓN TOTAL · ZOO 12/12`, `Cocina 12/12 · Zoo 10/10 · 55 pts · mapas completos`.
- Vitrinas restauradas: cocina **20/20 (200/min)**, zoo **12/12 (146/min)**.
- Atracciones operativas de nuevo: carrusel 139.70°/5 vueltas, rueda 132.31°/3 vueltas; Vaca Pastel volvió a responder a E con `Alimentaciones=1` y audio `squash`+`pop`.
- Lectura final QA: **v4, coins 8875.0810, cocina 20, zoo 12, stats 148/116, lock vacío**.
- `LogService` Server y Client: historial 1 (solo BattleMon), **0 errores, 0 avisos**.

### Economía: tienda y casa con el nuevo +346/min

La tienda y los precios de la casa no cambiaron. Con la colección completa, los tiempos bajan así:

| Tienda | Precio | Antes a 200/min | **Ahora a 346/min** |
|---|---:|---:|---:|
| Pista de raro | 20 | 6.00 s | **3.47 s** |
| Trampolín mejor | 40 | 12.00 s | **6.94 s** |
| Acceso zona alta | 80 | 24.00 s | **13.87 s** |
| **Los tres** | **140** | **42.00 s** | **24.28 s** |

| Mueble de casa | Precio | Antes a 200/min | **Ahora a 346/min** |
|---|---:|---:|---:|
| Alfombra Nube | 50 | 15 s | **8.67 s** |
| Cuadro Squishy Sonriente | 120 | 36 s | **20.81 s** |
| Planta Suculenta | 260 | 1 min 18 s | **45.09 s** |
| Lámpara Nube | 520 | 2 min 36 s | **1 min 30.17 s** |
| Mesita de Té | 900 | 4 min 30 s | **2 min 36.07 s** |
| Cama Squishy | 1,500 | 7 min 30 s | **4 min 20.12 s** |
| Estante de Tesoros | 2,400 | 12 min | **6 min 56.18 s** |
| Butaca Fresa | 4,200 | 21 min | **12 min 8.32 s** |
| **Los ocho** | **9,950** | **49 min 45 s** | **28 min 45.43 s** |

Los tiempos a tasas tempranas 5/27/60/min no cambian hasta completar el zoo; la tabla completa por mueble con esas tasas sigue en [REPORTE_prueba6.md](REPORTE_prueba6.md).

### Regresión de producción

Sin atributo QA, contra `SquishyMiniatura_Perfiles_v3`:

| Dato | Antes | Después del Play |
|---|---:|---:|
| Versión | 4 | **4** |
| Cocina / zoo | 20 / 0 | **20 / 0** |
| Owned total | 20 | **20** |
| Monedas | 4344.1520 | 4655.1990 |
| Stats | 99/79 | **99/79** |
| Upgrades | `true,true` | **`true,true`** |
| Reto | Rebote total 5/5, reclamado `false` | **igual** |
| Casa | 0 muebles | **0** |
| Candado final | — | `owner=""`, `expiresAt=0` |

La diferencia de monedas **+311.0470** es exactamente el devengo normal de +200/min durante **93.3141 s**. No hubo compras, recogidas ni cambios de reto en producción.

- El Play final cargó `modo=DataStore/listo/persiste=true`, **20/32**, cocina 20/20, zoo 0/12, rate +200/min, casa vacía, vitrina cocina 20/20 (200/min), vitrina zoo 0/12, **11/11 audios listos**, HUD `CASA · 0/8` y `SONIDO ON`.
- Se disparó una compra rechazada de Trampolín ya poseído: HUD «Ya tienes esa mejora permanente.», `Cuenta_reject 0→1`, evento `compra_rechazada`, sin cambio de perfil.
- Se cambió al QA de casa `SquishyMiniatura_QA_Casa_20261230`: cargó **8 muebles colocados**, botón `CASA · 8/8 · DECORAR`, cocina 20/20, zoo 0/12, vitrinas 20/20 y 0/12, audio 11/11, 0 errores. La casa y sus constructores siguen funcionando tras añadir el zoo.
- **Consola final de producción:** Server `history=1, errores=0, avisos=0`; Client `history=1, errores=0, avisos=0`; `get_console_output` solo `[BattleMon] connector listo` (plugin previo).

## 8. Evidencia

| Archivo | Contenido |
|---|---|
| [01_zoo_entrada_vista_general.jpg](evidencia/prueba7/01_zoo_entrada_vista_general.jpg) | Segunda sesión restaurada: puente, arco ZOO SQUISHY, los cuatro hábitats, atracciones y HUD **32/32, +346/min, Zoo 12/12** |
| [02_habitats_y_atracciones.jpg](evidencia/prueba7/02_habitats_y_atracciones.jpg) | Vista desde la entrada: arco, carrusel, rueda, estanque y pradera con carteles |
| [03_habitats_nieve_selva_y_rueda.jpg](evidencia/prueba7/03_habitats_nieve_selva_y_rueda.jpg) | Nieve con iglú/rampa/muñeco, rueda de la fortuna, selva con palmeras y vitrina zoo al fondo |
| [04_atracciones_panorama.jpg](evidencia/prueba7/04_atracciones_panorama.jpg) | Panorama de atracciones, hábitats, carteles, carrusel y rueda |
| [05_tortuga_tarta_montada.jpg](evidencia/prueba7/05_tortuga_tarta_montada.jpg) | Personaje sentado sobre Tortuga Tarta durante el paseo, con carrusel/rueda/vitrina visibles y HUD |
| [06_vaca_pastel_alimentar.jpg](evidencia/prueba7/06_vaca_pastel_alimentar.jpg) | Pradera con letrero ALIMENTA A VACA PASTEL, Vaca Pastel Grande y el personaje interactuando |
| [07_vitrina_zoo_12_de_12.jpg](evidencia/prueba7/07_vitrina_zoo_12_de_12.jpg) | Vitrina ZOO completa con los 12 animales por rareza y HUD 32/32 +346/min |
| [08_cumbre_legendario_zoo_32_de_32.jpg](evidencia/prueba7/08_cumbre_legendario_zoo_32_de_32.jpg) | Personaje en la cumbre de hielo tras recoger al legendario; HUD 32/32, Zoo 12/12, +346/min |
| [verificacion_prueba7.json](evidencia/prueba7/verificacion_prueba7.json) | Catálogo, economía, simulación 10k, cambios de código, QA, producción, hashes y límites |

Código nuevo: [`ZonasZoo.luau`](src/ZonasZoo.luau), [`ZooAtracciones.server.luau`](src/ZooAtracciones.server.luau), [`build_prueba7_zoo.luau`](tools/build_prueba7_zoo.luau), [`build_prueba7_animales.luau`](tools/build_prueba7_animales.luau). Modificados: [`CatalogoSquishys.luau`](src/CatalogoSquishys.luau), [`Apariciones.luau`](src/Apariciones.luau), [`Coleccion.server.luau`](src/Coleccion.server.luau), [`Vitrina.server.luau`](src/Vitrina.server.luau), [`HUD.client.luau`](src/HUD.client.luau), [`AudioSquishy.client.luau`](src/AudioSquishy.client.luau), [`SquishyMiniatura.rbxl`](SquishyMiniatura.rbxl). El reporte de prueba 6 queda como [REPORTE_prueba6.md](REPORTE_prueba6.md).

## 9. Límites y notas honestas

1. **QA aislado:** la colección completa y las atracciones se probaron en `QA_Zoo`, no en el perfil real. Producción conserva 20/20 cocina y 0/12 zoo. El QA de casa se usó solo para regresión de muebles.
2. **Recogidas:** se usó teletransporte de QA del servidor entre apariciones; el motor de sorteo, colisión, `otorgar`, guardado, vitrina y sonido fueron reales. No se recorrió el parque a pie en cada recogida.
3. **Atracciones:** carrusel y rueda tienen giro automático de servidor, sin control de velocidad del jugador ni cabinas que se mantengan verticales por separado. Tortuga Tarta y Vaca Pastel se probaron con **E real** por MCP; el teletransporte solo acercó al personaje al prompt.
4. **Evidencia:** son capturas y métricas/atributos/historiales reales; no se grabó video dedicado del zoo.
5. **Gráficos:** todas las plantillas y hábitats son primitivas propias; no se importaron modelos ni assets con copyright. Se usaron texturas internas de partículas de Roblox (`rbxasset://textures/particles/sparkles_main.dds`) ya presentes en el proyecto.
6. **No implementado todavía:** rachas/login, eventos por horas, intercambio, canción y multijugador competitivo. Quedan como fases posteriores del concepto; no se afirma que existan.
7. **Tiempo activo:** aproximadamente **50 minutos** desde la relectura del concepto hasta el cierre documental.

La experiencia sigue **PRIVATE**. No se añadieron Robux, intercambio, canción ni audios; no se publicó nada. Dani puede revisar el zoo y dar la siguiente indicación.
