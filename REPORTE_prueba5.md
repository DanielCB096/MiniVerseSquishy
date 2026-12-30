# SquishyMiniatura — prueba 5: set ASMR original por código

**Proyecto:** MiniVerseSquishy · **Fecha local:** 29 de diciembre de 2026 (America/Mexico_City; la medianoche UTC del día 30 ocurrió durante la prueba)
**Base:** commit `8b1f8b7` (prueba 4) · **Estado:** cerrada técnicamente; experiencia **PRIVATE**, sin publicación pública nueva.
**Alcance:** síntesis ASMR propia, subida a Roblox, conexión cliente/servidor, volumen suave, botón/tecla de silencio, evidencia con audio y regresión. Sin samples, Robux, intercambio ni audio de terceros.

El archivo `roblox-squishy-miniatura-concepto.md` no apareció en el workspace en ninguna de las búsquedas de la prueba; se trabajó con el concepto completo y las 10 reglas que Dani aportó en la conversación.

## Resultado

Se generó por código un set de **11 sonidos ASMR originales** con numpy y la biblioteca estándar: tres aplastamientos húmedos con variantes de tono, un pop ascendente de rebote, cuatro campanitas de recogida (común, raro, épico y legendario, cada vez más brillantes), compra, premio de reto y rechazo suave. Ocupan **494,884 bytes** en WAV mono 48 kHz/16 bits y duran **5.15 s en total**.

Los 11 WAV se importaron a Roblox desde el **Asset Manager de Studio** en la cuenta de Dani; los 11 quedaron como **Audio v1**, cargaron en el juego con `IsReady=true` y duraciones coincidentes, y se reprodujeron durante la prueba. No hubo rechazo de moderación observable. Roblox no expuso el campo oficial `moderationState` con los permisos MCP disponibles; ese límite se documenta abajo.

El cliente reproduce únicamente eventos decididos por el servidor: reutiliza `AvisoRecogida`, `ResultadoCompra` y `AvisoReto`, y añade `SonidoCojin`, que el servidor envía **solo al ocupante** en las transiciones de pisar/soltar. Se añadió un botón **SONIDO ON/OFF** en el HUD y la tecla **M**; con el silencio activado el servidor sigue emitiendo eventos, pero el cliente no reproduce ni recibe spam hacia otros.

Prueba real: clip de cojines/recogidas con **11 eventos y 11 reproducciones** (4 comunes, 2 raros, 1 épico, 2 squash, 2 pop); compra de Pista, rechazo por mejora ya poseída y reclamo de reto con **+150 monedas**; al pulsar M el HUD cambió a **SONIDO OFF** y un rechazo posterior subió `EventosServidor` de 3→4 sin cambiar `Reproducciones` (3→3), con el audio en silencio; al reactivar volvió a reproducir. En producción el perfil real cargó intacto (20/20, upgrades, stats), los 11 audios estaban listos, un rechazo de compra reprodujo su sonido y **LogService quedó con 0 errores y 0 avisos** en servidor y cliente.

## 1. Sonidos generados: origen y síntesis

Todo fue sintetizado desde cero por [`tools/audio/generate_asmr.py`](tools/audio/generate_asmr.py), Python 3.14.7 y numpy 2.5.5. No se usó scipy ni una librería de audio. La única dependencia extra del proyecto para **capturar evidencia** es `soundcard` (loopback del altavoz), que no interviene en la síntesis ni en el juego.

- **Cero samples**, grabaciones, música, audios de Creator Store o librerías comerciales.
- Fuentes constructivas: senoidales, parciales inarmónicos, ruido blanco con semilla fija filtrado por FFT, envolventes de ataque/decaimiento, gliss y modulación.
- **Dither TPDF determinista**; la regeneración produjo el mismo manifiesto y los mismos hashes. `manifest.json` y el generador dieron el mismo SHA-256 antes y después de regenerar.
- Aviso de procedencia: [`audio/asmr/ORIGEN.md`](audio/asmr/ORIGEN.md). El contenido es obra original del proyecto y no requiere licencia de terceros.

### Lista completa

| Archivo fuente | ID Roblox | Duración | Bytes | Pico WAV | Volumen juego | Pico efectivo est. | Síntesis |
|---|---:|---:|---:|---:|---:|---:|---|
| `asmr_squash_01.wav` | `119453269513981` | 0.240 s | 23,084 | −6.5 dBFS | 0.30 | −17.0 dBFS | Cuerpo grave 145→58 Hz + segundo modo 188 Hz + ruido húmedo 210–2300 Hz con 4 micro-burbujas |
| `asmr_squash_02.wav` | `117896451939217` | 0.225 s | 21,644 | −6.5 dBFS | 0.30 | −17.0 dBFS | Misma receta con tono 1.09×, semilla distinta, 225 ms y cola algo más corta |
| `asmr_squash_03.wav` | `72261186519795` | 0.255 s | 24,524 | −6.5 dBFS | 0.30 | −17.0 dBFS | Tono 0.92×, semilla distinta, 255 ms y cola húmeda más larga |
| `asmr_bounce_pop.wav` | `140662061203174` | 0.220 s | 21,164 | −7.0 dBFS | 0.28 | −18.1 dBFS | Gliss ascendente 245→720 Hz, segundo parcial leve, envolvente suave y soplo filtrado |
| `asmr_collect_comun.wav` | `91012791525984` | 0.360 s | 34,604 | −6.5 dBFS | 0.30 | −17.0 dBFS | 2 campanitas G5→C6, brillo 0.18, decaimiento 150 ms, sin aire añadido |
| `asmr_collect_raro.wav` | `74062778447767` | 0.480 s | 46,124 | −6.0 dBFS | 0.31 | −16.2 dBFS | 3 campanitas G5→B5→D6, brillo 0.38, decaimiento 190 ms, polvo de luz 0.012 |
| `asmr_collect_epico.wav` | `132522157322654` | 0.620 s | 59,564 | −5.5 dBFS | 0.32 | −15.4 dBFS | 4 campanitas G5→C6→E6→G6, brillo 0.62, decaimiento 220 ms, polvo de luz 0.022 |
| `asmr_collect_legendario.wav` | `127719972743388` | 0.920 s | 88,364 | −5.0 dBFS | 0.34 | −14.4 dBFS | 5 campanitas G5→C6→E6→G6→C7, brillo 0.86, cola de 260 ms y polvo de luz 0.038 |
| `asmr_buy_mejora.wav` | `122112363815235` | 0.550 s | 52,844 | −6.5 dBFS | 0.30 | −17.0 dBFS | Arpegio cálido C5→E5→G5 con brillo 0.30 y tic sedoso tenue a 1568 Hz |
| `asmr_claim_reto.wav` | `106151897380389` | 0.950 s | 91,244 | −5.5 dBFS | 0.31 | −15.7 dBFS | C5→E5→G5→C6→E6, brillo 0.50, acorde final G5+C6 y polvo de luz 0.030 |
| `asmr_reject_suave.wav` | `115871093904024` | 0.330 s | 31,724 | −9.0 dBFS | 0.25 | −21.0 dBFS | Dos notas redondas descendentes 355→286 Hz y 285→228 Hz, filtro a 1900 Hz |

Cada pico efectivo es `pico_wav + 20·log10(volumen)`; todos quedan por debajo de **−14.3 dBFS**. El detalle de parciales, semillas y SHA-256 está en [`audio/asmr/manifest.json`](audio/asmr/manifest.json) y la visualización de las ondas en [09_formas_de_onda.png](evidencia/prueba5/09_formas_de_onda.png).

## 2. Límites de Roblox y subida

Según la guía vigente de **Audio assets** consultada el 29/12/2026 (`https://create.roblox.com/docs/audio/assets.md`):

| Requisito | Límite de Roblox | Nuestro set |
|---|---|---|
| Derechos | Tener derechos legales del audio | Original sintetizado por código |
| Formatos | Un solo stream `mp3`, `ogg`, `wav` o `flac` | WAV PCM mono 16 bits |
| Tamaño | Menos de **20 MB** por archivo | Máximo **91,244 bytes** |
| Duración | Menos de **7 minutos** | Máximo **0.95 s** |
| Frecuencia | **≤ 48 kHz** | **48 kHz** |
| Canales | Mono o stereo 2.0/3.0/5.1 | Mono |
| Importaciones/mes | 2,000 gratis/30 días con ID verificada; 100 sin verificar | 11 archivos; no se consultó el estado de verificación |

### Proceso y permisos

`open_cloud_invoke` devolvió `Scope 'asset:read' has not been granted`, por lo que el agente usó el flujo oficial de Studio: **Ventana → Gestor de recursos → Importar**, seleccionó los 11 WAV originales y confirmó la cola. El importador de Studio transcodificó y creó **11 assets permanentes de tipo Audio, versión v1**, en la cuenta de Dani, con coste **0 Robux**. No apareció captcha, 2FA ni solicitud de permiso adicional.

El inventario mostró nombre, ID y tipo de los 11 recursos (evidencia [08_inventario_audio_ids.png](evidencia/prueba5/08_inventario_audio_ids.png)); la cola de importación los mostró a los 11 con marca verde (evidencia [07_asset_manager_11_importados.png](evidencia/prueba5/07_asset_manager_11_importados.png)). La prueba de carga del motor fue posterior a la guarda:

- **11/11 `AudioPlayer.IsReady=true`** en la partida QA y de nuevo en producción.
- `TimeLength` devolvió **0.240, 0.225, 0.255, 0.220, 0.360, 0.480, 0.620, 0.920, 0.550, 0.950 y 0.330 s**, exactamente los WAV fuente.
- Se verificó `GetWaveformAsync` en uno de los audios (16 muestras disponibles) además de reproducción audible real.

### Estado de moderación

| Aspecto | Resultado |
|---|---|
| Assets rechazados | **0** |
| Assets pendientes observados | **0**; los 11 ya estaban cargados, listos y reproducibles |
| Estado operativo de cada uno | **Sin rechazo; cargado y reproducible en la experiencia privada**. La tabla de la sección 1 es uno por uno |
| `moderationResult.moderationState` oficial | **No consultable** en esta sesión: MCP no tiene `asset:read`; el endpoint de assets sin OAuth/API key respondió `Invalid authentication data provided` y Creator Dashboard no mostró los elementos en la sesión observada |

No se declara un literal oficial «Approved» que no se pudo leer; se documenta la comprobación operativa real (carga, duración, reproducción y ausencia de rechazo) para cada asset. Si se necesita el literal de moderación, falta conceder `asset:read` en MCP o consultarlo en Creator Hub.

## 3. Conexión en el juego y seguridad

| Archivo | Papel |
|---|---|
| [SonidosCatalogo.luau](src/SonidosCatalogo.luau) | Catálogo data-driven: 9 grupos, 3 variantes de squash, IDs, volumen, rango de velocidad y duración esperada |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) | LocalScript que crea y escucha los AudioPlayer, reproduce eventos del servidor y respeta el silencio |
| [HUD.client.luau](src/HUD.client.luau) | Botón `BotonSonido` en el panel principal y tecla M; escribe `SonidoSilenciado` local |
| [SquishyPlatform.server.luau](src/SquishyPlatform.server.luau) | Crea `SonidoCojin`; guarda el ocupante de cada cojín y envía `pisar`/`soltar` solo a ese jugador en cambios reales de estado |
| [Coleccion.server.luau](src/Coleccion.server.luau) | Ya enviaba los eventos de recogida, compra y reto; se le añadió solo el selector Studio-only de almacén QA |

Se usó la API modular recomendada: **11 `AudioPlayer` → `Wire` → `AudioDeviceOutput`** local, sin `Sound` clásico ni emisores 3D. Cada variante se precarga con `AutoLoad=true`. La salida es 2D local, apropiada para ASMR cercano.

### Mapa de eventos

| Hecho autoritativo del servidor | Evento recibido por el cliente | Sonido |
|---|---|---|
| Recoger una aparición | `AvisoRecogida.rareza` | `collect_comun`, `collect_raro`, `collect_epico` o `collect_legendario` |
| Compra aceptada | `ResultadoCompra.ok=true` | `buy` |
| Compra rechazada | `ResultadoCompra.ok=false` | `reject` |
| Premio de reto pagado | `AvisoReto.tipo="premio"` | `claim` |
| Reclamo rechazado | `AvisoReto.tipo="rechazado"` | `reject` |
| Personaje pisa un cojín | `SonidoCojin "pisar"` solo al ocupante | Uno de los tres `squash`, con tono aleatorio 0.92–1.08 |
| Personaje suelta el cojín | `SonidoCojin "soltar"` solo al ocupante | `pop`, tono 0.97–1.03 |

**Control de abuso:** el cliente no dispara RemoteEvents de sonido ni puede pedir que suene algo en otro cliente. `SonidoCojin` no tiene `OnServerEvent`; lo emite el servidor desde el Heartbeat de plataformas, que es la autoridad física. `AvisoRecogida`, `ResultadoCompra` y `AvisoReto` ya eran servidor→cliente y su emisión depende de compras, recogidas o reclamos validados. El cliente solo escucha y reproduce localmente; un script local malicioso no puede ampliar el audio de otros jugadores.

**Volumen:** `AudioPlayer.Volume` entre **0.25 y 0.34** (escala 0–10). Los picos efectivos estimados están entre −21.0 y −14.4 dBFS. En los videos finales el pico real medido fue **−18.3 dBFS** (clip A) y **−18.5 dBFS** (clip B), sin clipping ni picos fuertes. La pista de silencio quedó en −91 dBFS. Se usan tres squash distintos y velocidad ligeramente aleatoria para que el rebote no suene idéntico.

**Silencio:** el botón alterna `SONIDO ON` ↔ `SONIDO OFF`; la tecla **M** hace lo mismo. `AudioSquishy` detiene los audios que estén sonando al silenciar y no reproduce eventos posteriores. El ajuste es local de sesión; no se escribió en el perfil ni en DataStore.

## 4. Pruebas con audio real

### Aislamiento de la sesión de QA

El perfil real de Dani ya tenía 20/20, ambas mejoras y el reto reclamado, así que no era posible ejercitar una compra y un reclamo positivos sin alterarlo. Se añadió en `Coleccion` un selector **solo Studio** que lee el atributo temporal `Workspace.AlmacenPruebaAudio` con el patrón `^SquishyMiniatura_QA_Audio_[%w_]+$`. Para la grabación se usó el almacén separado `SquishyMiniatura_QA_Audio_20261229_1625`. Sin ese atributo —y siempre fuera de Studio— se usa el DataStore de producción. El atributo se retiró antes de guardar y la lectura posterior confirmó `Workspace.AlmacenPruebaAudio=nil`.

El perfil QA final quedó con 12/20, 549.74 monedas, ambos upgrades, stats 17/5 y el reto del nuevo día UTC **Rebote total 5/5 reclamado**. Es un almacén de prueba aparte, no el perfil de Dani.

### Clip A: cojines, squash/pop y varias rarezas

Archivo: [prueba5_01_cojines_y_raridades.mp4](evidencia/prueba5/prueba5_01_cojines_y_raridades.mp4), 15.47 s, 1728×800, H.264 + AAC estéreo 48 kHz, media −37.9 dB, pico −18.3 dBFS.

- El personaje se posiciona con el fixture de QA en las apariciones activas; el **servidor real** detecta contacto, ejecuta `otorgar`, actualiza colección, HUD, reto y guardado QA.
- En `cojin_limon` se ve/oye el primer **squash/pop** al pisar y soltar; el HUD muestra `SONIDO ON` y el contador de colección avanza de 8/20 a 12/20.
- Popups y sonidos observados: **Conejita Menta (común)**, **Dragón Turquesa (épico)**, **Dulce Fresa (raro)**, **Florcita Rosa (común)**, **Nube Lavanda (común)** y **Cerdito Vainilla (común)**, además de una segunda recogida rara, **Sandía Mágica**, al final del clip.
- Contadores del cliente al terminar: `EventosServidor=11`, `Reproducciones=11`, `Cuenta_collect_comun=4`, `Cuenta_collect_raro=2`, `Cuenta_collect_epico=1`, `Cuenta_squash=2`, `Cuenta_pop=2`.

### Clip B: comprar, rechazar, reclamar y silenciar

Archivo tienda/recompensa: [prueba5_02_tienda_y_recompensa.mp4](evidencia/prueba5/prueba5_02_tienda_y_recompensa.mp4), 5.23 s, 1728×800, AAC estéreo, media −36.4 dB, pico −18.5 dBFS.

| Orden | Acción cliente (mismo camino que HUD) | Resultado del servidor | HUD / sonido |
|---:|---|---|---|
| 1 | `Comprar:FireServer("pista_raro")` | Aceptada, −20 monedas, pista 20 s | «Pista activada: sigue la flecha…», botón RENOVAR, sonido `buy` |
| 2 | `Comprar:FireServer("trampolin_mejor")` ya poseído | Rechazo `ya_comprado` | «Ya tienes esa mejora permanente.», sonido `reject` |
| 3 | `ReclamarReto:FireServer()` | Premio **+150**, botón ENTREGADO | «¡Premio recibido! +150 monedas.», sonido `claim` |

**Prueba de silencio** (captura [06_silencio_activo.jpg](evidencia/prueba5/06_silencio_activo.jpg) y clip [prueba5_03_silencio.mp4](evidencia/prueba5/prueba5_03_silencio.mp4), 2.97 s, audio −91 dB):

| Paso | Botón | `SonidoSilenciado` | `EventosServidor` | `Reproducciones` | `reject_1.IsPlaying` |
|---|---|---:|---:|---:|---|
| Después de compra, rechazo y reclamo | SONIDO ON | false | 3 | 3 | — |
| Se pulsa M por MCP | SONIDO OFF | true | 3 | 3 | — |
| Llega otro rechazo de compra estando mudo | SONIDO OFF | true | **3 → 4** | **3 → 3** | **false** |
| Se pulsa M de nuevo | SONIDO ON | false | 4 | 3 | — |
| Llega otro rechazo ya reactivado | SONIDO ON | false | **4 → 5** | **3 → 4** | **true** |

El HUD siguió mostrando el rechazo mientras estaba silenciado, pero ningún sonido se reprodujo. Al reactivar, el siguiente rechazo sí incrementó reproducciones y `reject_1` pasó a `IsPlaying=true`.

### Cobertura del legendario y confirmación por altavoz

- En la sesión QA previa se emitió desde el servidor un `AvisoRecogida` de prueba con rareza **Legendario** (Rey Mantequilla). El contador `Cuenta_collect_legendario` llegó a 1, el popup de leyenda apareció y el asset `collect_legendario_1` estaba listo con duración 0.920 s. Fue una cobertura de sonido por evento del servidor, no una recogida física en el video principal.
- Se grabó en paralelo la salida real del altavoz con [`tools/audio/record_loopback.py`](tools/audio/record_loopback.py) (WASAPI loopback, `soundcard`): clip A pico **−18.383 dBFS**, RMS −43.015, 7.377 % de muestras activas; clip B pico **−18.569 dBFS**, RMS −45.276, 4.187 % activas. Esto confirma que el sonido salía por el altavoz real. La captura loopback de B emitió un aviso de discontinuidad de buffer; la pista embebida de Roblox no tuvo warnings y es la fuente del video final.
- Video completo concatenado: [prueba5_video_completo.mp4](evidencia/prueba5/prueba5_video_completo.mp4), **23.71 s**, 1728×800, AAC 48 kHz, media −38.1 dB, pico −18.3 dBFS.

## 5. Regresión de producción: DataStore, privacidad y consola

La prueba final se hizo **sin** `AlmacenPruebaAudio`, contra `SquishyMiniatura_Perfiles_v3`. El HUD mostró de nuevo **«● Guardado: DataStore activo»**.

| Lectura directa de DataStore | Antes de la prueba | Después de la prueba |
|---|---:|---:|
| Owned | 20/20 | **20/20** |
| Monedas | 1856.7910 | 2113.0620 |
| Stats recogidas / repeticiones | 74 / 54 | **74 / 54** |
| Upgrades trampolín / acceso | ambos `true` | **ambos `true`** |
| Reto | 2026-12-29 Caza dulce 5/5 reclamado | **2026-12-30 Rebote total 0/5**, reinicio diario normal |
| `updatedAt` | 1798581333 | 1798590732 |

Las **256.271 monedas** de diferencia son el devengo normal de +200/min durante los **76.88 s** que duró el playtest final; no hubo compras ni reclamos en producción. El reto se reinició por el cambio de fecha UTC y el nuevo estado quedó guardado. La colección, las mejoras y las estadísticas no cambiaron.

- En el Play final: `almacen=SquishyMiniatura_Perfiles_v3`, `modo=DataStore`, `estado=listo`, `persiste=true`, 20/20, ingreso +200/min, 11/11 audio listos, botón `SONIDO ON`.
- Se disparó solo una compra rechazada de `trampolin_mejor` ya poseído: el servidor devolvió `compra_rechazada`, el HUD mostró «Ya tienes esa mejora permanente.» y el cliente pasó a `Reproducciones=1`, `reject_1.IsPlaying=true`, `Cuenta_reject=1`. No modificó el perfil.
- Tras salir, el candado de producción quedó `owner=""`, `expiresAt=0`.
- **LogService final:** Server `history=1, errores=0, avisos=0`; Client `history=1, errores=0, avisos=0`. `get_console_output` mostró solo las dos líneas heredadas `[BattleMon] connector listo`. No hubo errores ni avisos de los scripts del prototipo.
- La place se guardó en Roblox como **versión 9**; la copia local `SquishyMiniatura.rbxl` se descargó de esa versión. La experiencia sigue **PRIVATE**; no se tocó su visibilidad, no se publicó de nuevo ni se activó Robux o intercambio.

## 6. Evidencia entregada

| Archivo | Contenido |
|---|---|
| [prueba5_video_completo.mp4](evidencia/prueba5/prueba5_video_completo.mp4) | Video ensamblado de 23.71 s: cojines/raridades + tienda/reto + silencio, con audio AAC |
| [prueba5_01_cojines_y_raridades.mp4](evidencia/prueba5/prueba5_01_cojines_y_raridades.mp4) | Clip A completo con audio |
| [prueba5_02_tienda_y_recompensa.mp4](evidencia/prueba5/prueba5_02_tienda_y_recompensa.mp4) | Clip B: compra, rechazo, reclamo +150 |
| [prueba5_03_silencio.mp4](evidencia/prueba5/prueba5_03_silencio.mp4) | Cambio del botón a SONIDO OFF; pista en silencio |
| [01_recoger_comun_conejita_menta.jpg](evidencia/prueba5/01_recoger_comun_conejita_menta.jpg) | Popup común, HUD con SONIDO ON y DataStore activo |
| [02_recoger_epico_dragon_turquesa.jpg](evidencia/prueba5/02_recoger_epico_dragon_turquesa.jpg) | Popup épico Dragón Turquesa |
| [03_recoger_raro_dulce_fresa.jpg](evidencia/prueba5/03_recoger_raro_dulce_fresa.jpg) | Popup raro Dulce Fresa |
| [04_comprar_pista_y_rechazo.jpg](evidencia/prueba5/04_comprar_pista_y_rechazo.jpg) | Pista activa, RENOVAR, HUD de rechazo y sonido ON |
| [05_reclamar_reto_entregado.jpg](evidencia/prueba5/05_reclamar_reto_entregado.jpg) | Reto ENTREGADO, «Premio recibido +150» |
| [06_silencio_activo.jpg](evidencia/prueba5/06_silencio_activo.jpg) | Botón del HUD en SONIDO OFF, reto entregado y DataStore activo |
| [07_asset_manager_11_importados.png](evidencia/prueba5/07_asset_manager_11_importados.png) | Cola de importación con los 11 WAV y su estado verde |
| [08_inventario_audio_ids.png](evidencia/prueba5/08_inventario_audio_ids.png) | Inventario de audio con los 11 IDs de Roblox |
| [09_formas_de_onda.png](evidencia/prueba5/09_formas_de_onda.png) | Formas de onda de los 11 WAV originales |
| [verificacion_prueba5.json](evidencia/prueba5/verificacion_prueba5.json) | Lista completa por sonido, IDs, estado operativo, límites, pruebas, contadores, hashes y límites de evidencia |

Código y fuentes: [`src/AudioSquishy.client.luau`](src/AudioSquishy.client.luau), [`src/SonidosCatalogo.luau`](src/SonidosCatalogo.luau), [`tools/audio/generate_asmr.py`](tools/audio/generate_asmr.py), [`tools/audio/record_loopback.py`](tools/audio/record_loopback.py), [`audio/asmr/`](audio/asmr/) y [`SquishyMiniatura.rbxl`](SquishyMiniatura.rbxl).

## 7. Límites y notas honestas

1. **Moderación oficial:** no se obtuvo el literal `moderationState` de Roblox por falta de `asset:read` en MCP; los 11 assets cargan y reproducen y ninguno fue rechazado. El estado operativo uno por uno está en la tabla y en el JSON.
2. **Video QA:** las recogidas del clip A se hicieron con teletransporte de QA del servidor para ser deterministas; la lógica de colisión, `otorgar`, reto, apariciones y sonido fue la real. No es parkour manual. El clip B usa `FireServer`, el mismo camino de los botones del HUD; no se afirma un clic físico del usuario en esos botones.
3. **Silencio:** se probó con la tecla M real enviada por MCP; el botón tiene el mismo handler y se verificó visualmente su cambio a SONIDO OFF, pero no se hizo una prueba separada de clic físico sobre el botón. El clip corto de silencio no contiene un sonido audible antes de M; la prueba cuantitativa del bloqueo durante un evento está en los contadores.
4. **Legendario:** el sonido del legendario se cubrió con un evento de servidor QA, no con una recogida física legendaria dentro del video principal.
5. **Loopback:** la captura WASAPI de B tuvo un aviso de discontinuidad de buffer; la pista embebida del video de Roblox no tuvo warnings y es la fuente final.
6. **Día UTC:** el reto pasó de Caza dulce (29) a Rebote total (30) a medianoche UTC durante la prueba. Se validó el reinicio y reclamo del nuevo reto en QA y el reinicio a 0/5 en producción.
7. **Tiempo:** la actividad se pausó a pedido de Dani entre aproximadamente las 16:35 y las 18:12. Tiempo activo aproximado: **65–70 minutos**, excluyendo la pausa de 1 h 36 min. Inicio 15:56:36; cierre documental posterior a las 18:40.

La experiencia sigue privada. El set ASMR queda conectado, documentado como obra original y listo para que Dani lo escuche y dé indicaciones.
