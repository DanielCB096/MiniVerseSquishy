# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 6 añade la **Mini Casa**: una zona personal pastel dentro de la cocina gigante, junto a la vitrina, con **8 muebles desbloqueables con monedas**, catálogo como datos, compra autoritativa y persistencia en DataStore.

![Mini casa pastel junto a la vitrina de SquishyMiniatura](evidencia/prueba6/05_casa_exterior_con_vitrina.jpg)

## Estado actual: prueba 6 cerrada

**Experiencia publicada en PRIVADO, sin cambios de visibilidad.**
**SquishyMiniatura Dev** · universo **10797046397** · root place **134002430007901** · place en nube **versión 16** · copia local [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) descargada de esa versión.

La prueba parte del concepto completo y las 10 reglas en [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md) (`main`, commit `90f156a`).

| Sistema | Resultado de la prueba 6 |
|---|---|
| Mini casa | 21 × 11.6 studs de planta, paredes pastel de 10 studs, piso, ventana translúcida con flores, puerta abierta de 4.1 × 7.2 studs, techo a dos aguas, letrero, felpudo y luz fija |
| Habitable | Entrada y salida caminando comprobadas con W/S reales a través de la puerta; HRP exterior → interior → exterior |
| Vitrina | `VitrinaPersonal` permanece intacta y contigua a la casa, sin solaparla |
| Catálogo | **8 muebles** como registros de datos con id, nombre, precio, posición fija, anclaje, color y constructor |
| Precios | **50, 120, 260, 520, 900, 1500, 2400 y 4200** monedas; total **9,950** |
| Colocación | Cada compra válida descuenta el precio del servidor y crea el modelo en `MiniCasa.Colocados`; sin editor libre |
| Guardado | Esquema **v4** con `casa.muebles`; mismo almacén histórico `SquishyMiniatura_Perfiles_v3` para migrar sin perder perfiles |
| Prueba real | 8/8 comprados y colocados en QA; **8/8 restaurados en una segunda sesión Play** con 80 partes y botones `COLOCADO ✓` |
| Antitrampa | Rechazados por servidor: mueble inexistente, precio falso, compra duplicada y compra sin monedas |
| Sonido | Se reutiliza el set ASMR de la prueba 5: compra/colocación ⇒ `buy`; rechazo ⇒ `reject`; sin audios nuevos |
| Regresión | Rotación, tienda, reto, DataStore/candado, sonido y antitrampa siguen funcionando; producción migró v3→v4 conservando 20/20, stats y mejoras; **consola 0 errores / 0 avisos** |

### Evidencia de la prueba 6

- [Casa vacía en Play con HUD `CASA · 0/8 · DECORAR`](evidencia/prueba6/01_casa_vacia_interior.jpg)
- [Catálogo modal con los 8 muebles antes de comprar](evidencia/prueba6/02_catalogo_casa_vacia.jpg)
- [Catálogo tras comprar: `8 / 8 colocados`, botones `COLOCADO ✓`](evidencia/prueba6/03_catalogo_8_de_8_colocados.jpg)
- [Casa decorada en la segunda sesión, restaurada desde DataStore](evidencia/prueba6/04_casa_decorada_sesion2.jpg)
- [Exterior con vitrina integrada](evidencia/prueba6/05_casa_exterior_con_vitrina.jpg)
- [Interior decorado limpio](evidencia/prueba6/06_casa_decorada_limpia.jpg) · [Vista diagonal con estante, planta, mesita y butaca](evidencia/prueba6/07_casa_decorada_rincon.jpg)
- [Verificación JSON completa](evidencia/prueba6/verificacion_prueba6.json) · [Reporte técnico](REPORTE.md)

## Catálogo y precios contra ingresos

| Mueble | Precio | 5/min | 27/min | 60/min | 200/min |
|---|---:|---:|---:|---:|---:|
| Alfombra Nube | 50 | 10 min | 1.85 min | 50 s | 15 s |
| Cuadro Squishy Sonriente | 120 | 24 min | 4.44 min | 2 min | 36 s |
| Planta Suculenta | 260 | 52 min | 9.63 min | 4 min 20 s | 1 min 18 s |
| Lámpara Nube | 520 | 1 h 44 min | 19.26 min | 8 min 40 s | 2 min 36 s |
| Mesita de Té | 900 | 3 h | 33.33 min | 15 min | 4 min 30 s |
| Cama Squishy | 1,500 | 5 h | 55.56 min | 25 min | 7 min 30 s |
| Estante de Tesoros | 2,400 | 8 h | 1 h 28 min 53 s | 40 min | 12 min |
| Butaca Fresa | 4,200 | 14 h | 2 h 35 min 33 s | 1 h 10 min | 21 min |
| **Todos** | **9,950** | **33 h 10 min** | **6 h 8 min 31 s** | **2 h 45 min 50 s** | **49 min 45 s** |

El primer mueble se alcanza en **10 min** a 5/min; el último es una meta de **14 h** para un jugador temprano. Los tiempos son `precio / ingreso_por_minuto`, sin bonus ni retos.

## Cómo está construida

- **Estructura:** [`tools/build_prueba6_casa.luau`](tools/build_prueba6_casa.luau) construye de forma idempotente `Workspace.SquishyMiniatura.MiniCasa` con 71 primitivas propias: piso durazno, paredes, zócalos, ventana con cristal, puerta, techo con cumbrera, letrero y lámpara fija.
- **Catálogo:** [`src/CasaCatalogo.luau`](src/CasaCatalogo.luau) contiene los 8 registros y las posiciones. El cliente HUD usa nombres, precios y colores; el servidor usa además `Posicion`, `Anclaje` y `Constructor`.
- **Constructores:** [`src/CasaMuebles.luau`](src/CasaMuebles.luau) mapea `Constructor` a funciones que devuelven modelos de primitivas pastel. `colocar` crea un mueble; `sincronizar` limpia y recoloca los comprados al cargar.
- **Servidor:** [`src/Coleccion.server.luau`](src/Coleccion.server.luau) añade `ComprarMueble` y `ResultadoMueble`. Solo acepta el ID; consulta precio real, valida posesión/saldo, coloca antes de cobrar y guarda.
- **HUD:** [`src/HUD.client.luau`](src/HUD.client.luau) añade el botón `CASA · n/8 · DECORAR` y la tecla **C**, con panel modal desplazable de 8 filas y estados `COMPRAR · precio` / `COLOCADO ✓`.
- **Guardado:** [`src/Guardado.luau`](src/Guardado.luau) sube a esquema **v4** y valida `casa.muebles` contra la lista blanca del catálogo. Los perfiles v3 se migran a casa vacía sin perder colección, monedas, upgrades, stats o reto.
- **Sonido:** [`src/AudioSquishy.client.luau`](src/AudioSquishy.client.luau) escucha `ResultadoMueble` y reutiliza `buy`/`reject`; no se añadieron assets.

### Pruebas y antitrampa

- **QA con almacén aislado** `SquishyMiniatura_QA_Casa_20261230`: 20/20, +200/min y monedas ajustadas a 12,000. Se compraron los 8 muebles; los descuentos visibles en HUD coincidieron con el catálogo y el servidor terminó con 8 muebles, 8 modelos y 80 partes.
- **Segunda sesión:** un Play nuevo cargó el mismo perfil, restauró los 8 muebles y mostró `CASA · 8/8 · DECORAR`; DataStore tenía `version=4`, `casa=8`, candado liberado.
- **Rechazos:** `mueble_inexistente` → `mueble_desconocido`; precio falso `0/-999999` → cobró igualmente 50 por la alfombra; duplicado → `mueble_ya_comprado` sin cobro; almacén QA con `coins=0` → `monedas_insuficientes`, sin colocar ni descontar.
- **Caminata:** W real 650 ms llevó al personaje de `(10.50,3.20,10.80)` a `(10.50,3.60,21.65)` dentro de la casa; S real 900 ms lo sacó a `(10.50,3.09,4.19)`.
- **Producción:** perfil v3 `coins=4082.5380`, owned 20/20, stats 99/79 y upgrades intactos → v4 `coins=4344.1520`, mismos owned/stats/upgrades, casa vacía. El aumento de monedas fue solo devengo normal de +200/min durante 78.48 s. Un `mueble_fantasma` y una compra repetida de trampolín sonaron como rechazo sin alterar el perfil.
- **Consola:** Server y Client `history=1`, **0 errores, 0 avisos**; solo la línea heredada de BattleMon.

### Límites de esta fase

- Las compras se probaron en QA aislado; la casa de producción está vacía porque no se gastaron las monedas de Dani.
- Las compras se enviaron por `RemoteEvent:FireServer(id)` desde el cliente MCP, el mismo camino del botón; los botones del HUD se verificaron visualmente y el panel se abre/cierra con C.
- La caminata se validó tras orientar la cámara y colocar el personaje en el punto inicial; no se recorrió todo el mapa a pie desde el spawn.
- La evidencia son capturas y registros de servidor/DataStore; no hay video dedicado de la casa en esta prueba.
- No hay editor libre: los muebles van a posiciones fijas. La canción y el intercambio siguen fuera; no se usó Robux ni audio nuevo.

## Pruebas anteriores

- [Prueba 6 — mini casa y decoración persistente](REPORTE.md) · actual
- [Prueba 5 — set ASMR propio](REPORTE_prueba5.md)
- [Prueba 4 — publicación privada y DataStore real](REPORTE_prueba4.md)
- [Prueba 3 — rotación, tienda y reto diario](REPORTE_prueba3.md)
- [Prueba 2 — catálogo, vitrina, monedas y guardado](REPORTE_prueba2.md)
- [Prueba 1 — prototipo y primera evidencia MCP](REPORTE_prueba1.md)

La experiencia permanece **privada** hasta indicación expresa de Dani. Sin Robux, intercambio, canción ni assets de audio de terceros; todo el arte de la casa y los muebles son primitivas propias en paleta pastel.
