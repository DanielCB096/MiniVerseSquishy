# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 7 abre la **segunda zona del miniverso: Zoo Squishy**, conectada a la cocina por un puente pastel. Añade 4 hábitats, 4 atracciones funcionales, 12 animales coleccionables exclusivos, aparición rotativa con datos propios, vitrina zoo y una economía que suma los ingresos de ambas zonas.

![Vista general del Zoo Squishy desde la entrada](evidencia/prueba7/01_zoo_entrada_vista_general.jpg)

## Estado actual: prueba 7 cerrada

**Experiencia publicada en PRIVADO, sin cambios de visibilidad.**
**SquishyMiniatura Dev** · universo **10797046397** · root place **134002430007901** · nube **versión 21** · copia local [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) descargada de esa versión.

Concepto y 10 reglas leídos completos en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md), `main` commit `90f156a`.

| Sistema | Resultado de la prueba 7 |
|---|---|
| Zona Zoo | Plataforma 80×68, puente de 10 studs desde la cocina, arco **ZOO SQUISHY**, 407 partes en Edit, camino central y señalización de los 4 hábitats |
| Hábitats | **Pradera**, **Estanque**, **Selva Suave** y **Nieve**, cada uno con suelo, decoración y cartel propios; cumbre de hielo con rampa para el legendario |
| Animales | **12 nuevos exclusivos**: 6 comunes, 4 raros, 1 épico y 1 legendario; plantillas propias en `ServerStorage.ZooPlantillas` |
| Catálogo | 12 registros de datos; la cocina conserva sus 20 registros en `Catalogo.Lista`; total global **32** |
| Ingresos | Cocina **200/min** + zoo **146/min** = **+346/min** máximo total (+73%) |
| Aparición zoo | 20 puntos, 10 celdas activas, mismos pesos 60/27/10/3 y demoras 8/15/25/45 s; épico solo en selva y legendario **solo en `nieve_cumbre`** |
| Atracciones | **Carrusel** (24°/s), **Rueda de la fortuna** (15°/s), **Tortuga Tarta montable** con `Seat` y paseo, **Vaca Pastel** para alimentar aplastando suave; 4/4 funcionales |
| Vitrina | Zoo de **12 plazas** con estantes por rareza, vidrio, luces y letrero VITRINA ZOO; cocina sigue 20/20 sin cambios de lógica |
| Guardado | Mismo esquema **v4** y misma clave `User_<UserId>`; los IDs del zoo entran solos en la lista blanca. **Guardado.luau: 0 líneas cambiadas** |
| Persistencia | QA sesión 1: 20 cocina + 12 zoo, +346/min; **sesión 2 restauró 32/32**, ambas vitrinas y las atracciones |
| Regresión | Cocina, casa (8 muebles), tienda, reto, DataStore, antitrampa y sonido siguen funcionando; **consola 0 errores / 0 avisos** |
| Límites respetados | Privada, sin Robux, sin intercambio, sin canción ni audios nuevos; todo primitivas pastel propias |

### Evidencia de la prueba 7

- [Vista general de entrada y hábitats, sesión 2 restaurada](evidencia/prueba7/01_zoo_entrada_vista_general.jpg)
- [Hábitats y atracciones desde el arco](evidencia/prueba7/02_habitats_y_atracciones.jpg)
- [Nieve, selva, rueda y vitrina zoo](evidencia/prueba7/03_habitats_nieve_selva_y_rueda.jpg)
- [Panorama de atracciones y hábitats](evidencia/prueba7/04_atracciones_panorama.jpg)
- [Tortuga Tarta montada dando su paseo](evidencia/prueba7/05_tortuga_tarta_montada.jpg)
- [Vaca Pastel en la Pradera para alimentar](evidencia/prueba7/06_vaca_pastel_alimentar.jpg)
- [Vitrina ZOO con los 12 animales](evidencia/prueba7/07_vitrina_zoo_12_de_12.jpg)
- [Cumbre de hielo con colección 32/32 y +346/min](evidencia/prueba7/08_cumbre_legendario_zoo_32_de_32.jpg)
- [Verificación estructurada](evidencia/prueba7/verificacion_prueba7.json) · [Reporte técnico completo](REPORTE.md)

## Regla 1: qué se reutilizó y qué se tocó

La prueba de fuego pasó sin reescribir los sistemas centrales:

| Archivo | Cambio | Resultado |
|---|---:|---|
| `Guardado.luau` | **0** | Mismo v4, misma clave y candado; solo se amplió la lista blanca vía catálogo |
| `TiendaCatalogo.luau`, `RetosDiarios.luau`, `CasaCatalogo.luau`, `CasaMuebles.luau`, `SonidosCatalogo.luau`, `SquishyPlatform.server.luau` | **0** | Reutilizados tal cual |
| [Apariciones.luau](src/Apariciones.luau) | **+9/−6** | Acepta zona, catálogo, carpeta, plantillas y celdas inyectadas; mismo sorteo/respawn/animación |
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | **+42/−9** | 12 registros nuevos y vistas `PorZona`/`ZooLista`; la lista de cocina de 20 sigue intacta |
| [Coleccion.server.luau](src/Coleccion.server.luau) | **+118/−20** | Un segundo `motorZoo` del mismo `Apariciones`; bucles sobre motores y estado zoo. Compra, casa y retos no se reescribieron |
| [Vitrina.server.luau](src/Vitrina.server.luau) | **+102/−60** | Dos configuraciones de datos con el mismo `crearExhibido`: cocina 20 y zoo 12 |
| [HUD.client.luau](src/HUD.client.luau) | **+23/−19** | Contador global /32, etiqueta Zoo x/12 y rotación combinada; tienda y casa intactas |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | **+10/−0** | Escucha `SonidoZoo` y reutiliza `squash`/`pop` para alimentar |

**Nuevos como datos/comportamiento de zona:** [ZonasZoo.luau](src/ZonasZoo.luau) (20 puntos, pesos y reglas), [ZooAtracciones.server.luau](src/ZooAtracciones.server.luau) (giro de carrusel/rueda, paseo y prompts), [build_prueba7_zoo.luau](tools/build_prueba7_zoo.luau) y [build_prueba7_animales.luau](tools/build_prueba7_animales.luau).

## Catálogo exclusivo del zoo

| ID | Animal | Rareza | Ingreso/min | Hábitat |
|---|---|---|---:|---|
| `vaca_pastel` | Vaca Pastel | Común | 1 | pradera |
| `ovejita_nube` | Ovejita Nube | Común | 1 | pradera |
| `poni_caramelo` | Poni Caramelo | Raro | 5 | pradera |
| `patito_limon` | Patito Limón | Común | 1 | estanque |
| `tortuguita_matcha` | Tortuguita Matcha | Común | 1 | estanque |
| `pez_arcoiris` | Pez Arcoíris | Raro | 5 | estanque |
| `monito_durazno` | Monito Durazno | Común | 1 | selva |
| `tucan_fresa` | Tucán Fresa | Raro | 5 | selva |
| `tigre_mantequilla` | Tigre Mantequilla | **Épico** | 20 | selva |
| `foca_azucar` | Foca Azúcar | Común | 1 | nieve |
| `zorro_artico` | Zorro Ártico | Raro | 5 | nieve |
| `oso_polar_malvavisco` | Oso Polar Malvavisco | **Legendario** | 100 | **cumbre** |

**Ingreso máximo:** 200 cocina + 146 zoo = **346 monedas/min**. La colección global es **32/32**. En la prueba real se recogieron las 12 especies del zoo; el legendario apareció y se recogió en `nieve_cumbre`, el único punto de categoría cumbre.

### Aparición rotativa del zoo

- **20 puntos:** 5 pradera, 5 estanque, 5 selva, 4 nieve y 1 cumbre; **10 celdas activas**.
- Pesos por rareza **60/27/10/3**; reaparición **8/15/25/45 s**; bonus por repetido **2/8/30/150** monedas.
- Épico (Tigre Mantequilla) solo en hábitat selva; legendario (Oso Polar) **solo `nieve_cumbre`**.
- Simulación de **10,000 sorteos** con el motor real: común **59.64%**, raro **27.36%**, épico **9.96%**, legendario **3.04%**; **304/304 legendarios en `nieve_cumbre`**.

## Atracciones funcionales

- **Carrusel Squishy:** plataforma giratoria con seis monturas pastel, toldo rosa, columna lavanda y focos; **24°/s** en servidor, atributos `Angulo` y `Vueltas`.
- **Rueda de la Fortuna:** aro de 12 segmentos, 8 rayos y 8 cabinas pastel; **15°/s**, mismo control por servidor.
- **Tortuga Tarta:** animal grande montable con `Seat` y `ProximityPrompt` E. El jinete se sienta, la tortuga patrulla una órbita elíptica a **0.30 rad/s** y el salto lo desmonta. Se validó con E real: `Humanoid.Sit=true`, `SeatPart=Asiento`, jinete `Daniel_CB096`, dos vueltas completadas.
- **Vaca Pastel Grande:** en la Pradera, prompt **E · Alimentar**. El servidor aplica `ScaleTo(0.88)` y rebote, corazones pastel, contador `Alimentaciones` y reutiliza los sonidos ASMR `squash` + `pop`; cooldown 1.5 s.

## Economía con +346/min

La tienda y la casa no cambiaron de precio. Con la colección completa:

| Compra | Precio | Antes 200/min | Ahora 346/min |
|---|---:|---:|---:|
| Pista de raro | 20 | 6.00 s | **3.47 s** |
| Trampolín mejor | 40 | 12.00 s | **6.94 s** |
| Acceso zona alta | 80 | 24.00 s | **13.87 s** |
| Paquete de tienda | 140 | 42.00 s | **24.28 s** |
| Alfombra Nube | 50 | 15 s | **8.67 s** |
| Cuadro Squishy | 120 | 36 s | **20.81 s** |
| Planta Suculenta | 260 | 1 min 18 s | **45.09 s** |
| Lámpara Nube | 520 | 2 min 36 s | **1 min 30.17 s** |
| Mesita de Té | 900 | 4 min 30 s | **2 min 36.07 s** |
| Cama Squishy | 1,500 | 7 min 30 s | **4 min 20.12 s** |
| Estante de Tesoros | 2,400 | 12 min | **6 min 56.18 s** |
| Butaca Fresa | 4,200 | 21 min | **12 min 8.32 s** |
| **Casa completa** | **9,950** | **49 min 45 s** | **28 min 45.43 s** |

A tasas tempranas 5/27/60/min los tiempos base siguen en [REPORTE_prueba6.md](REPORTE_prueba6.md); el detalle por mueble a 346/min está en [REPORTE.md](REPORTE.md).

## Pruebas y regresión

- **QA aislado `SquishyMiniatura_QA_Zoo_20261230`:** inicio cocina 20/20, zoo 0/12, +200/min, 10/10 activos del zoo. Se recogieron **12/12** (incluidos Tigre Mantequilla épico y Oso Polar legendario) en 41.4 s con la lógica real del servidor. Rate final **+346/min**. Vitrinas: cocina **20/20 (200/min)** y zoo **12/12 (146/min)**.
- **Segunda sesión:** nuevo Play restauró **32/32**, zoo 12/12, rate +346/min, ambas vitrinas llenas, HUD correcto; carrusel y rueda siguieron girando y Vaca Pastel volvió a responder al prompt. `LogService` 0 errores / 0 avisos.
- **Producción sin atributo QA:** cargó 20/20 cocina, zoo 0/12, +200/min, casa vacía, vitrina zoo 0/12. Se probó rechazo de compra de tienda y sonido; no se modificó el perfil. El aumento de monedas fue solo devengo normal. Datos v4, colección y mejoras intactos.
- **Regresión de casa:** el QA de la casa cargó **8 muebles colocados**, botón `CASA · 8/8`, cocina 20/20 y zoo 0/12; 0 errores.
- **Consola final de producción:** Server y Client `history=1`, **0 errores, 0 avisos**; `get_console_output` solo mostraba `[BattleMon] connector listo`.

## Pruebas anteriores

- [Prueba 7 — Zoo Squishy](REPORTE.md) · actual
- [Prueba 6 — mini casa y decoración persistente](REPORTE_prueba6.md)
- [Prueba 5 — set ASMR propio](REPORTE_prueba5.md)
- [Prueba 4 — publicación privada y DataStore real](REPORTE_prueba4.md)
- [Prueba 3 — rotación, tienda y reto diario](REPORTE_prueba3.md)
- [Prueba 2 — catálogo, vitrina, monedas y guardado](REPORTE_prueba2.md)
- [Prueba 1 — prototipo y primera evidencia MCP](REPORTE_prueba1.md)

### Límites que conviene conocer

- Las pruebas de colección/atracciones se hicieron en QA aislado; producción conserva zoo 0/12 y casa vacía.
- Las recogidas usaron teletransporte de QA entre apariciones activas; el motor, contacto, entrega, guardado y vitrina fueron reales.
- Carrusel y rueda giran automáticamente; no tienen cabinas niveladas por separado. Tortuga y vaca usan prompts E reales.
- La evidencia son capturas y métricas de servidor/DataStore; no hay video dedicado.
- Rachas/login, eventos por horas, intercambio, canción y multijugador competitivo siguen fuera de esta fase.

La experiencia sigue **privada** hasta indicación de Dani. Sin Robux, intercambio, canción ni assets de audio de terceros; la zona y los 12 animales son primitivas pastel propias.
