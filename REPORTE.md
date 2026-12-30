# SquishyMiniatura — prueba 6: mini casa y decoración persistente

**Proyecto:** MiniVerseSquishy · **Fecha local:** 30 de diciembre de 2026 (America/Mexico_City)
**Base:** `main` en commit `90f156a`, que añadió [`roblox-squishy-miniatura-concepto.md`](roblox-squishy-miniatura-concepto.md).
**Estado:** cerrada técnicamente; experiencia **PRIVATE**, place en nube **versión 16**. Sin Robux, intercambio, canción ni audios nuevos.

## Resultado

Se leyó el concepto completo y las 10 reglas antes de implementar. La prueba 6 añade una **Mini Casa pastel habitable** dentro de la cocina gigante, junto a la vitrina existente, y un catálogo de **8 muebles desbloqueables con monedas**. Cada mueble es un registro de datos con id, nombre, precio, descripción, posición fija, anclaje, color y nombre de constructor; la lógica de compra no tiene ramas por mueble.

La casa tiene 71 primitivas propias en su estructura: piso, paredes suaves, ventana con cristal translúcido y jardinera, puerta abierta con marco y pomo, felpudo, letrero, techo a dos aguas con aleros/cumbrera y lámpara fija. La vitrina de la prueba 2 permanece intacta y contigua. La puerta permite **entrar y salir caminando**: se verificó con movimiento real W/S por MCP, pasando de HRP exterior `(10.50,3.20,10.80)` a interior `(10.50,3.60,21.65)` y saliendo a `(10.50,3.09,4.19)`.

Las 8 compras reales se probaron en un DataStore QA aislado con copia del perfil: se descontaron **9,950 monedas** de catálogo, se colocaron **8 modelos / 80 partes** en posiciones fijas y el HUD pasó de `CASA · 0/8` a `CASA · 8/8 · DECORAR`, con los 8 botones en `COLOCADO ✓`. Una segunda sesión Play recargó el perfil y restauró los 8 muebles. En producción el perfil migró de esquema 3 a 4 conservando 20/20, 99/79 de stats, ambas mejoras y el reto; la casa de producción quedó vacía porque no se hicieron compras ahí. **LogService final: 0 errores y 0 avisos** en servidor y cliente.

## 1. Mini casa: ubicación y estructura

La casa ocupa el rincón frontal-derecho de la mesa, delante de la vitrina y sin solaparla:

| Dato | Valor |
|---|---|
| Modelo | `Workspace.SquishyMiniatura.MiniCasa` |
| Centro de planta | `(10.5, 0, 18.0)` |
| Ancho × fondo | **21.0 × 11.6 studs** |
| Paredes | 10.0 studs de alto sobre piso; cumbrera 14.25 |
| Piso | y = 0.5, pastel durazno |
| Interior | X `[0.6,20.4]`, Z `[12.8,23.2]` |
| Puerta | centro X 10.5, Z 12.2; hueco libre **4.1 × 7.2 studs**, hoja abierta hacia la cocina |
| Ventana | frontal derecha, cristal translúcido, marco menta, rejilla y flores |
| Techo | dos faldones lavanda, aleros rosa, cumbrera cilíndrica y gabletes escalonados |
| Bounds finales del modelo vacío | X `[-0.50,21.50]`, Y `[0,14.70]`, Z `[8.14,24.33]` |
| Vitrina existente | X `[22,28]`, Z `[-2.1,19.1]`; queda pegada a la casa sin superposición física |

Los bounds incluyen la hoja de puerta abierta hacia z≈8.1 y el felpudo. La estructura está guardada en el place; `MiniCasa.Colocados` queda vacío en Edit y el servidor coloca ahí solo los muebles comprados. El constructor reproducible es [`tools/build_prueba6_casa.luau`](tools/build_prueba6_casa.luau), idempotente y limitado a reemplazar `MiniCasa`.

### Componentes visuales

- **Paredes y piso** en durazno/crema con zócalos rosa; esquinas rectas suavizadas por la paleta y el techo redondeado.
- **Ventana real**: hueco en la pared, cristal `Glass` semitransparente, marco menta, rejilla crema y jardinera con tres flores pastel.
- **Puerta**: marco lavanda, hoja rosa abierta con dos paneles y pomo dorado; el vano queda libre para el paso.
- **Letrero `MI MINI CASA`** sobre la puerta y **felpudo `HOGAR`** en la entrada.
- **Techo** a dos aguas con cumbrera redonda y gabletes laterales escalonados hechos con primitivas.
- **Luz fija de techo** tenue para que la casa vacía ya sea visible; la lámpara comprada añade su propia luz cálida suave (Brightness 0.28, Range 10).
- **Vitrina integrada**: se conserva su lógica de exhibición, placas y vidrio; la casa queda como su vecina inmediata.

## 2. Catálogo de muebles y precios contra ingresos

Datos en [`src/CasaCatalogo.luau`](src/CasaCatalogo.luau). Precios y posiciones viven en el servidor; el cliente solo recibe el estado y envía el ID.

| Mueble | ID | Precio | 5/min | 27/min | 60/min | 200/min | Posición fija (x,y,z) | Constructor |
|---|---|---:|---:|---:|---:|---:|---|---|
| Alfombra Nube | `alfombra_nube` | **50** | 10 min | 1.85 min | 50 s | 15 s | (9.6, 0.57, 17.7) | `AlfombraNube` |
| Cuadro Squishy Sonriente | `cuadro_squishy` | **120** | 24 min | 4.44 min | 2 min | 36 s | (10.5, 7.45, 23.09) | `CuadroSquishy` |
| Planta Suculenta | `planta_suculenta` | **260** | 52 min | 9.63 min | 4 min 20 s | 1 min 18 s | (18.9, 0.5, 21.9) | `PlantaSuculenta` |
| Lámpara Nube | `lampara_nube` | **520** | 1 h 44 min | 19.26 min | 8 min 40 s | 2 min 36 s | (7.0, 0.5, 22.0) | `LamparaNube` |
| Mesita de Té | `mesita_te` | **900** | 3 h | 33.33 min | 15 min | 4 min 30 s | (15.2, 0.5, 17.5) | `MesitaTe` |
| Cama Squishy | `cama_squishy` | **1,500** | 5 h | 55.56 min | 25 min | 7 min 30 s | (3.3, 0.5, 19.4) | `CamaSquishy` |
| Estante de Tesoros | `estante_extra` | **2,400** | 8 h | 1 h 28 min 53 s | 40 min | 12 min | (19.72, 4.2, 15.2) | `EstanteExtra` |
| Butaca Fresa | `butaca_fresa` | **4,200** | 14 h | 2 h 35 min 33 s | 1 h 10 min | 21 min | (15.0, 0.5, 21.3) | `ButacaFresa` |
| **Total** | 8 muebles | **9,950** | **33 h 10 min** | **6 h 8 min 31 s** | **2 h 45 min 50 s** | **49 min 45 s** | — | — |

- **Primer mueble:** 50 monedas se ganan en **10 minutos** a 5/min, alcanzable en una sesión temprana.
- **Último mueble:** 4,200 monedas equivalen a **14 horas** de devengo a 5/min, pensado como meta de varios días para un jugador que empieza; a 27/min son 2 h 35 min y a 200/min, 21 min.
- Los tiempos no incluyen bonus por repetidos ni premios de reto; son `precio / ingreso_por_minuto`.

### Qué construye cada mueble

- **Alfombra Nube (50):** base circular rosa, alfombra lavanda de fieltro y nubes/estrellas planas. No colisiona para caminar sobre ella.
- **Cuadro Squishy Sonriente (120):** marco dorado pastel, lienzo rosa, carita menta con ojos, sonrisa y cachetes; va en la pared del fondo.
- **Planta Suculenta (260):** maceta coral con borde, tierra, seis hojas de menta en roseta, tallo, flor de cinco pétalos y centro amarillo.
- **Lámpara Nube (520):** base y poste dorados, pantalla de nube con cinco esferas pastel, bombilla neon y `PointLight` cálida.
- **Mesita de Té (900):** base y pedestal lavanda, tablero redondo durazno, platillo, tacita rosa con asa, té y galletita.
- **Cama Squishy (1,500):** base lavanda, colchón rosa de fieltro, cobija lavanda con dobladillo, cabecera redonda rosa, almohada crema y cojín rosa.
- **Estante de Tesoros (2,400):** repisa de pared lavanda de cuatro niveles con laterales, tres libritos, dos frascos, estrellita, macetita y un squishy mini.
- **Butaca Fresa (4,200):** base redonda, asiento y respaldo esponjosos de fieltro rosa, dos brazos, cojín crema y botón dorado.

No hay editor libre: cada constructor recibe el registro con su `Posicion` y `Anclaje`; la colocación es fija y visible para el servidor.

## 3. Sistema reutilizable y servidor autoritativo

| Archivo | Papel |
|---|---|
| [CasaCatalogo.luau](src/CasaCatalogo.luau) | Datos de la casa, orden, 8 muebles, precios, posiciones, constructores, colores y helpers `Obtener`/`IdsValidos` |
| [CasaMuebles.luau](src/CasaMuebles.luau) | Tabla de constructores por nombre, helpers de primitivas, `colocar`, `sincronizar` e `inspeccionar` |
| [Coleccion.server.luau](src/Coleccion.server.luau) | `ComprarMueble`/`ResultadoMueble`, validación de saldo/posesión, descuento, colocación, estado HUD y sincronización al cargar |
| [Guardado.luau](src/Guardado.luau) | Esquema **v4** con `casa.muebles`, lista blanca de IDs y migración compatible |
| [HUD.client.luau](src/HUD.client.luau) | Botón `CASA · n/8 · DECORAR`, tecla C, panel modal con los 8 muebles y botones de compra |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | Escucha `ResultadoMueble`: éxito ⇒ `buy`, rechazo ⇒ `reject`; reutiliza el set ASMR de la prueba 5 |

### Flujo de compra

1. El cliente envía **solo `muebleId`** por `ComprarMueble:FireServer(id)`. Cualquier argumento extra se ignora.
2. El servidor busca el registro en `CasaCatalogo`; si no existe o no es string, rechaza.
3. Rechaza si ya está comprado o si `coins < mueble.precio`. Nunca lee precio del cliente.
4. Llama a `CasaMuebles.colocar(mueble, MiniCasa.Colocados)`. Si el constructor falla, no cobra.
5. Descuenta el precio del catálogo, marca `profile.casa.muebles[id]=true`, envía el nuevo estado al HUD y programa guardado.
6. Al iniciar sesión, `CasaMuebles.sincronizar(profile.casa.muebles, MiniCasa.Colocados)` limpia modelos runtime y recoloca solo los comprados. Una sesión degradada sin DataStore recibe casa vacía y nunca guarda.

### Guardado y migración

- `VERSION_PERFIL = 4`; se conserva el nombre histórico del almacén `SquishyMiniatura_Perfiles_v3` para no perder perfiles.
- `nuevoPerfil()` incluye `casa = { muebles = {} }`.
- `sanitizar()` acepta únicamente `valor == true` para IDs de `CasaCatalogo.IdsValidos()`. Los perfiles v3 sin campo `casa` se convierten a casa vacía sin tocar `owned`, `coins`, `upgrades`, `stats` ni `daily`.
- La prueba integrada de guardado existente se amplió para comparar también `casa` antes/después.

## 4. Pruebas reales de compra, antitrampa y dos sesiones

Se usó el selector Studio-only `Workspace.AlmacenPrueba`, retirado antes de guardar. El almacén principal de QA fue **`SquishyMiniatura_QA_Casa_20261230`**, una copia del perfil de producción con 20/20, +200/min y monedas ajustadas a 12,000. El perfil de producción no se usó para comprar.

### Sesión QA 1: casa vacía → 8/8 colocados

Estado inicial verificado: `CASA · 0/8 · DECORAR`, `casa=[]`, `colocados=[]`, DataStore activo, 11/11 audios listos.

| Compra | Precio real | Evidencia de salida |
|---|---:|---|
| `alfombra_nube` con argumentos falsos `0, -999999, {precio=0}` | 50 | HUD «✓ Alfombra Nube colocado en tu mini casa.», botón `COLOCADO ✓`, evento `mueble_colocado`; antes/después del servidor `12581.710144 → 12617.374256`, que es devengo normal de 85.663912 en 25.699 s menos los 50 cobrados |
| `cuadro_squishy` | 120 | HUD monedas `12,678 → 12,558`; botón `COLOCADO ✓` |
| `planta_suculenta` | 260 | `12,561 → 12,301`; `COLOCADO ✓` |
| `lampara_nube` | 520 | `12,304 → 11,784`; `COLOCADO ✓` |
| `mesita_te` | 900 | `11,787 → 10,888`; `COLOCADO ✓` (diferencia visible 899 por redondeo/devengo de la etiqueta) |
| `cama_squishy` | 1,500 | `10,890 → 9,391`; `COLOCADO ✓` |
| `estante_extra` | 2,400 | `9,393 → 6,994`; `COLOCADO ✓` |
| `butaca_fresa` | 4,200 | `6,996 → 2,797`; `COLOCADO ✓` |

Estado del servidor tras las 8 compras: `owned=20`, `casaCount=8`, `colocados=8`, **80 partes** de muebles, `guardados=27`, `modo=DataStore`, `estado=listo`, `persiste=true`. El contador de sonido `Cuenta_buy` llegó a 8 y el último evento fue `mueble_colocado`.

### Sesión QA 2: persistencia real

Antes de cerrar la sesión 1, la lectura directa de DataStore devolvió:

- `version=4`, `coins=3054.8430`, `casa.muebles` con los **8 IDs**, `lock.owner=""`, `lock.expiresAt=0`.

Al abrir un **Play nuevo** sobre el mismo almacén:

- Se cargaron `owned=20`, `rate=200`, `modo=DataStore`, `estado=listo`, `persiste=true`.
- `casaCount=8` y `colocados=8`, **80 partes** recolocadas por `CasaMuebles.sincronizar`.
- HUD: botón `CASA · 8/8 · DECORAR`, contador `8 / 8 colocados`, los 8 botones `COLOCADO ✓`.
- La lámpara restaurada tenía `Brightness=0.28`, `Range=10` (versión final).

La lectura final del almacén QA fue `version=4`, `coins=3315.9970`, `owned=20`, `casa=8`, candado liberado. Las monedas subieron solo por el devengo normal de +200/min durante el tiempo de pruebas.

### Antitrampa del servidor

| Ataque / intento | Respuesta observada |
|---|---|
| `ComprarMueble:FireServer("mueble_inexistente", 0, {precio=0,monedas=999999})` | HUD **«Mueble desconocido: el servidor rechazó la compra.»**, evento `mueble_rechazado`, `rejectCount 0→1`, `casa=[]`, `colocados=[]`; solo devengo normal |
| Precio falso en compra válida: `("alfombra_nube",0,-999999,{precio=0})` | Aceptada pero **cobró 50** del catálogo y colocó la alfombra; argumentos ignorados |
| Compra duplicada de `alfombra_nube` ya poseída con precio 0 | HUD **«Ya tienes ese mueble colocado en tu mini casa.»**, `rejectCount 0→1`, sin descuento (monedas 3,271→3,272 solo por devengo), evento `mueble_rechazado` |
| Almacén QA sin monedas: `owned=0`, `coins=0`, `rate=0`; intento de `alfombra_nube` con precio falso | HUD **«Monedas insuficientes. El servidor rechazó la compra.»**; servidor `coins=0.0000`, `owned=0`, `rate=0`, `casa=[]`, `colocados=[]`, botón sigue `COMPRAR · 50` activo, `rejectCount=1` |

Los rechazos reproducen el sonido ASMR `reject` existente; las compras y colocaciones válidas reproducen `buy`. No se añadieron audios nuevos.

### Entrar y salir caminando

- `character_navigation` por MCP llevó al personaje frente a la fachada: HRP `(9.93,3.25,10.77)`.
- Para el tramo controlado se orientó la cámara hacia +Z y se colocó el personaje en el punto exterior `(10.50,3.20,10.80)`; con **W real 650 ms** caminó por el vano hasta `(10.50,3.60,21.65)`, ya dentro de X `[0.6,20.4]`, Z `[12.8,23.2]`, de pie sobre el piso y=0.5.
- Desde el interior `(10.50,3.60,18.50)`, con **S real 900 ms**, salió por la misma puerta hasta `(10.50,3.09,4.19)`, fuera de la casa y en estado `Running`.
- El teletransporte se usó solo como fixture de posicionamiento inicial; cruzar la puerta y el escalón de 0.5 studs fue movimiento físico con W/S.

## 5. Regresión de producción y consola

La prueba final se hizo **sin** atributo QA, contra `SquishyMiniatura_Perfiles_v3`.

| Lectura directa | Antes (v3) | Después (v4) |
|---|---:|---:|
| Versión de esquema | 3 | **4** |
| Owned | 20/20 | **20/20** |
| Monedas | 4082.5380 | 4344.1520 |
| Stats recogidas / repeticiones | 99 / 79 | **99 / 79** |
| Upgrades trampolín / acceso | ambos `true` | **ambos `true`** |
| Reto | 2026-12-30 Rebote total 5/5, reclamado `false` | **igual** |
| `casa.muebles` | ausente en v3 | `{}` (0 muebles) |
| Candado final | — | `owner=""`, `expiresAt=0` |

La diferencia de monedas **+261.6140** corresponde exactamente al devengo normal de +200/min durante **78.4842 s** del Play de regresión. No se compró ningún mueble ni se alteró el reto o las mejoras en producción. La migración v3→v4 no perdió campos.

- El Play final cargó `almacen=SquishyMiniatura_Perfiles_v3`, `modo=DataStore`, `estado=listo`, `persiste=true`, 20/20, +200/min, casa vacía, **11/11 audios listos**, HUD `CASA · 0/8 · DECORAR`, `SONIDO ON`, `● Guardado: DataStore activo`.
- Se envió `mueble_fantasma` con precio falso: HUD de mueble desconocido, `rejectCount 0→1`, evento `mueble_rechazado`, sin cambio de perfil.
- Se intentó comprar de nuevo `trampolin_mejor` ya poseído: HUD «Ya tienes esa mejora permanente.», `rejectCount →2`, evento `compra_rechazada`, sin compra.
- **Consola final:** `LogService` Server `history=1, errores=0, avisos=0`; Client `history=1, errores=0, avisos=0`. `get_console_output` mostró solo las dos líneas heredadas de BattleMon.
- El place se guardó en nube como **versión 16**; la copia local [`SquishyMiniatura.rbxl`](SquishyMiniatura.rbxl) se descargó de esa versión y pesa **160,225 bytes**. `MiniCasa.Colocados` queda vacío en el place; los muebles se crean en runtime según el perfil.

## 6. Evidencia

| Archivo | Contenido |
|---|---|
| [01_casa_vacia_interior.jpg](evidencia/prueba6/01_casa_vacia_interior.jpg) | Casa vacía en Play con HUD, DataStore activo y botón `CASA · 0/8 · DECORAR` |
| [02_catalogo_casa_vacia.jpg](evidencia/prueba6/02_catalogo_casa_vacia.jpg) | Panel modal de la mini casa con los 8 muebles y precios antes de comprar |
| [03_catalogo_8_de_8_colocados.jpg](evidencia/prueba6/03_catalogo_8_de_8_colocados.jpg) | Catálogo tras las compras: `8 / 8 colocados`, botones `COLOCADO ✓`, mensaje de éxito y monedas descontadas |
| [04_casa_decorada_sesion2.jpg](evidencia/prueba6/04_casa_decorada_sesion2.jpg) | Interior decorado en la **segunda sesión** con HUD `CASA · 8/8 · DECORAR` |
| [05_casa_exterior_con_vitrina.jpg](evidencia/prueba6/05_casa_exterior_con_vitrina.jpg) | Exterior de la casa con ventana, puerta abierta, letrero, techo y la vitrina existente integrada al lado |
| [06_casa_decorada_limpia.jpg](evidencia/prueba6/06_casa_decorada_limpia.jpg) | Interior decorado sin HUD: cama, lámpara, butaca, mesa, cuadro y alfombra |
| [07_casa_decorada_rincon.jpg](evidencia/prueba6/07_casa_decorada_rincon.jpg) | Vista diagonal con estante, planta, mesita con tacita, butaca, lámpara, cama, cuadro, alfombra y puerta |
| [verificacion_prueba6.json](evidencia/prueba6/verificacion_prueba6.json) | Catálogo, precios/tiempos, compras, rechazos, persistencia, caminata, regresión, hashes y límites |

Código nuevo/modificado: [`src/CasaCatalogo.luau`](src/CasaCatalogo.luau), [`src/CasaMuebles.luau`](src/CasaMuebles.luau), [`tools/build_prueba6_casa.luau`](tools/build_prueba6_casa.luau), [`tools/mcp_stdio_eval.py`](tools/mcp_stdio_eval.py), [`src/Guardado.luau`](src/Guardado.luau), [`src/Coleccion.server.luau`](src/Coleccion.server.luau), [`src/HUD.client.luau`](src/HUD.client.luau), [`src/AudioSquishy.client.luau`](src/AudioSquishy.client.luau) y [`SquishyMiniatura.rbxl`](SquishyMiniatura.rbxl). El reporte de la prueba 5 se conserva como [REPORTE_prueba5.md](REPORTE_prueba5.md).

## 7. Límites y notas honestas

1. **QA aislado:** las 8 compras se hicieron en almacenes QA con copia del perfil y monedas ajustadas; la casa de producción está vacía. La persistencia y el cobro fueron DataStore real, no una simulación en memoria.
2. **Botones:** las compras se ejercitaron con `RemoteEvent:FireServer(id)` desde el cliente MCP, el mismo camino que usa `BotonComprar.Activated`; se verificó que los botones del HUD cambian a `COLOCADO ✓` y que el panel abre/cierra con la tecla C. No se hizo un clic físico independiente sobre cada botón.
3. **Caminata:** se orientó la cámara por fixture y se colocó el personaje en el punto inicial; el cruce del vano con W/S fue movimiento real. No se recorrió manualmente todo el trayecto desde el spawn.
4. **Evidencia audiovisual:** esta prueba entrega capturas, no un video dedicado de la casa. El set ASMR no cambió; se reutilizaron `buy` y `reject` y se observaron sus contadores/eventos.
5. **Redondeo de monedas:** el HUD muestra enteros y sigue devengando +200/min, por lo que una diferencia de precio puede verse ±1 moneda; el descuento real ocurre en el perfil del servidor con el precio exacto del catálogo.
6. **Casa de un jugador:** el mundo sigue siendo de un jugador por servidor para vitrina, casa y pista. El catálogo y los constructores están separados para reutilizarse en zonas futuras.
7. **Sin editor libre:** los muebles se colocan en posiciones fijas del catálogo; moverlos libremente no entra en esta fase.
8. **Tiempo:** desde la lectura del concepto hasta el cierre documental, aproximadamente **45–50 minutos** de trabajo activo.

La experiencia sigue **PRIVATE**. No se añadió canción, no se tocaron Robux ni intercambio y no se publicó nada. Dani puede indicar el siguiente ajuste o fase.
