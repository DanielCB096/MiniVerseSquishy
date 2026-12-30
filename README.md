# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 5 añade un **set ASMR propio sintetizado por código**, sin samples ni audio de terceros, conectado a cojines, recogidas por rareza, tienda, reto y rechazos, con volumen suave y silencio local.

![Formas de onda de los once sonidos ASMR originales](evidencia/prueba5/09_formas_de_onda.png)

## Estado actual: prueba 5 cerrada

**Experiencia publicada en PRIVADO, sin cambios de visibilidad.**
**SquishyMiniatura Dev** · universo **10797046397** · root place **134002430007901**. La place se guardó como versión **9** con el audio conectado; la copia local [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) se descargó de esa versión.

| Sistema | Resultado de la prueba 5 |
|---|---|
| Set original | **11 WAV** generados por código: 3 variantes de aplastar, 1 pop, 4 recogidas por rareza, compra, reclamo y rechazo |
| Formato | PCM 16 bits, mono, 48 kHz; 0.220–0.950 s; 494,884 bytes en total; sin samples |
| Carga en Roblox | **11/11 assets Audio v1** importados a la cuenta de Dani; **11/11 IsReady=true** y duración idéntica al WAV |
| Moderación observada | **Cero rechazos**, todos cargados y reproducidos en la experiencia privada; el literal oficial `moderationState` no fue consultable con los permisos MCP disponibles |
| Reproducción | 11 `AudioPlayer` → `Wire` → `AudioDeviceOutput` local, con la API modular actual |
| Volumen | `AudioPlayer.Volume` 0.25–0.34; picos efectivos estimados −21.0 a −14.4 dBFS; pico medido en clips −18.3 dBFS, sin clipping |
| Variación | Tres squash distintos + velocidad aleatoria 0.92–1.08; pop 0.97–1.03; campanitas con microvariación |
| Silencio | Botón **SONIDO ON/OFF** en HUD + tecla **M**; bloquea reproducciones futuras y detiene las activas |
| Seguridad | El servidor decide el evento y lo envía solo al jugador destinatario; el cliente no puede spamear sonidos a otros |
| Regresión | Aparición rotativa, tienda, reto, DataStore con candado y antitrampa siguen funcionando; consola final 0 errores/0 avisos de scripts del juego |

### Evidencia de la prueba 5

- **[Video completo con audio — 23.71 s](evidencia/prueba5/prueba5_video_completo.mp4)**
- [Cojines y recogidas común/rara/épica — 15.47 s](evidencia/prueba5/prueba5_01_cojines_y_raridades.mp4)
- [Comprar, rechazar y reclamar reto — 5.23 s](evidencia/prueba5/prueba5_02_tienda_y_recompensa.mp4)
- [Prueba de silencio con SONIDO OFF — 2.97 s](evidencia/prueba5/prueba5_03_silencio.mp4)
- [Popup común Conejita Menta](evidencia/prueba5/01_recoger_comun_conejita_menta.jpg) · [Popup épico Dragón Turquesa](evidencia/prueba5/02_recoger_epico_dragon_turquesa.jpg) · [Popup raro Dulce Fresa](evidencia/prueba5/03_recoger_raro_dulce_fresa.jpg)
- [Compra de Pista + rechazo](evidencia/prueba5/04_comprar_pista_y_rechazo.jpg) · [Reto entregado +150](evidencia/prueba5/05_reclamar_reto_entregado.jpg) · [SONIDO OFF en el HUD](evidencia/prueba5/06_silencio_activo.jpg)
- [Asset Manager: 11 WAV importados](evidencia/prueba5/07_asset_manager_11_importados.png) · [Inventario con IDs](evidencia/prueba5/08_inventario_audio_ids.png)
- [Verificación estructurada de la prueba 5](evidencia/prueba5/verificacion_prueba5.json) · [Reporte técnico completo](REPORTE.md)

Los videos finales están en H.264 + AAC estéreo 48 kHz, 1728×800. Se grabaron con audio embebido de Roblox y se contrastó la salida real del altavoz con captura WASAPI loopback. El perfil de producción de Dani se mantuvo intacto en colección, mejoras y estadísticas; las pruebas de compra/reclamo usaron un almacén QA separado.

## Set ASMR: origen y archivos

Todo se genera con [`tools/audio/generate_asmr.py`](tools/audio/generate_asmr.py) usando Python 3.14, numpy 2.5.5 y la biblioteca estándar. No hay samples, grabaciones, audios de Creator Store ni librerías comerciales. Los WAV fuente, el manifiesto con SHA-256 y el aviso de procedencia están en [`audio/asmr/`](audio/asmr/); la licencia es del propio proyecto.

| Fuente | ID Roblox | Duración | Bytes | Síntesis |
|---|---:|---:|---:|---|
| `asmr_squash_01.wav` | `119453269513981` | 0.240 s | 23,084 | Golpe grave 145→58 Hz, segundo modo y ruido húmedo con 4 micro-burbujas |
| `asmr_squash_02.wav` | `117896451939217` | 0.225 s | 21,644 | Variante 1.09×, semilla distinta, 225 ms |
| `asmr_squash_03.wav` | `72261186519795` | 0.255 s | 24,524 | Variante 0.92×, semilla distinta, cola más larga |
| `asmr_bounce_pop.wav` | `140662061203174` | 0.220 s | 21,164 | Gliss ascendente suave 245→720 Hz con soplo filtrado |
| `asmr_collect_comun.wav` | `91012791525984` | 0.360 s | 34,604 | 2 campanitas G5→C6, brillo 0.18 |
| `asmr_collect_raro.wav` | `74062778447767` | 0.480 s | 46,124 | 3 campanitas G5→B5→D6, brillo 0.38 |
| `asmr_collect_epico.wav` | `132522157322654` | 0.620 s | 59,564 | 4 campanitas G5→C6→E6→G6, brillo 0.62 |
| `asmr_collect_legendario.wav` | `127719972743388` | 0.920 s | 88,364 | 5 campanitas G5→C6→E6→G6→C7, brillo 0.86 y cola de 260 ms |
| `asmr_buy_mejora.wav` | `122112363815235` | 0.550 s | 52,844 | Arpegio cálido C5→E5→G5 con tic sedoso tenue |
| `asmr_claim_reto.wav` | `106151897380389` | 0.950 s | 91,244 | Arpegio C5→E5→G5→C6→E6 con acorde final y polvo de luz |
| `asmr_reject_suave.wav` | `115871093904024` | 0.330 s | 31,724 | Dos notas redondas descendentes, filtro a 1900 Hz |

La especificación de síntesis, picos WAV/RMS, pico efectivo, volúmenes y SHA-256 de cada pista está en [`audio/asmr/manifest.json`](audio/asmr/manifest.json) y en el [reporte](REPORTE.md). Los límites de Roblox (≤20 MB, <7 min, ≤48 kHz, mono/stereo, derechos propios y 2,000/100 audios gratis al mes según verificación) quedan holgadamente cumplidos.

## Cómo está conectado

- [SonidosCatalogo.luau](src/SonidosCatalogo.luau) es el catálogo de datos: grupos, variantes, IDs, volumen y rango de velocidad.
- [AudioSquishy.client.luau](src/AudioSquishy.client.luau) crea los `AudioPlayer`, los conecta con `Wire` a `AudioDeviceOutput` y reproduce solo eventos del servidor.
- [HUD.client.luau](src/HUD.client.luau) muestra el botón `BotonSonido` en el panel principal y atiende la tecla **M**; ambos escriben el estado local `SonidoSilenciado`.
- [SquishyPlatform.server.luau](src/SquishyPlatform.server.luau) envía `pisar`/`soltar` por el nuevo `SonidoCojin` **solo al ocupante** del cojín en transiciones reales.
- [Coleccion.server.luau](src/Coleccion.server.luau) mantiene la autoridad de recogidas, compras, rechazos y reclamos; el cliente reutiliza `AvisoRecogida`, `ResultadoCompra` y `AvisoReto`. Incluye un selector Studio-only de almacén QA que se retiró de la place antes de guardar.

**Mute comprobado:** con `SONIDO OFF`, un rechazo del servidor subió `EventosServidor` de 3→4 pero `Reproducciones` siguió en 3 y `reject_1.IsPlaying=false`; al pulsar M de nuevo, el siguiente rechazo pasó a reproducir. El video y la captura muestran el HUD en OFF.

## Sistemas anteriores que siguen activos

- **Aparición rotativa:** 35 puntos, 12 activas, rarezas 60/27/10/3 %, reaparición 8/15/25/45 s y bonus por repetidos.
- **Tienda:** Trampolín 40 permanente, Pista 20 por 20 s, Acceso zona alta 80 permanente; precios y pagos en servidor.
- **Reto diario:** por fecha UTC; durante la prueba se cruzó de Caza dulce (29) a Rebote total (30). El reinicio diario y reclamo de +150 se validaron en QA; producción guardó el nuevo reto 0/5.
- **DataStore real:** `SquishyMiniatura_Perfiles_v3`, candado atómico TTL 60 s/renovación 20 s, autosave y guardado al salir; el Play final cargó 20/20, +200/min y ambos upgrades. La prueba de audio en producción solo hizo una compra rechazada sin efecto en el perfil.
- **Consola final de producción:** Server y Client `history=1`, **0 errores, 0 avisos**; solo la línea heredada de BattleMon.

## Archivos principales

| Archivo | Papel |
|---|---|
| [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) | Place local actualizado con la versión 9 de la nube y el audio conectado |
| [AudioSquishy.client.luau](src/AudioSquishy.client.luau) · [SonidosCatalogo.luau](src/SonidosCatalogo.luau) | Reproductor local y catálogo ASMR |
| [HUD.client.luau](src/HUD.client.luau) | HUD con botón de sonido y tecla M |
| [SquishyPlatform.server.luau](src/SquishyPlatform.server.luau) · [Coleccion.server.luau](src/Coleccion.server.luau) | Autoridad de cojines, recogidas, tienda y reto |
| [generate_asmr.py](tools/audio/generate_asmr.py) · [record_loopback.py](tools/audio/record_loopback.py) | Generador original y grabador de evidencia del altavoz |
| [audio/asmr/](audio/asmr/) · [evidencia/prueba5/](evidencia/prueba5/) | Fuentes WAV, manifiesto, aviso de origen, videos, capturas y JSON |

### Límites que conviene conocer

- El literal oficial de moderación de Roblox no se pudo leer porque `asset:read` no está concedido en MCP; los 11 assets se validaron operativamente cargándolos y reproduciéndolos.
- Las recogidas del video usaron teletransporte de QA del servidor para ser deterministas; la lógica real de contacto, entrega, reto y sonido fue la del juego.
- El legendario se probó por evento de servidor QA; el video principal muestra recogidas comunes, raras y épicas reales.
- La prueba de silencio usó la tecla M enviada por MCP; el botón comparte el mismo handler y su estado OFF aparece en el video y la captura.
- La pista de sonido del clip corto de silencio quedó en −91 dBFS. La captura loopback de B tuvo un aviso de discontinuidad de buffer; la pista embebida de Roblox no tuvo warnings.

## Historial de pruebas

- [Prueba 5 — set ASMR propio](REPORTE.md) · actual
- [Prueba 4 — publicación privada y DataStore real](REPORTE_prueba4.md)
- [Prueba 3 — rotación, tienda y reto diario](REPORTE_prueba3.md)
- [Prueba 2 — catálogo, vitrina, monedas y guardado](REPORTE_prueba2.md)
- [Prueba 1 — prototipo y primera evidencia MCP](REPORTE_prueba1.md)

Sin Robux, intercambio, audio de terceros ni assets comerciales. El arte es geometría y UI propias; el audio es síntesis original del proyecto. La experiencia sigue **privada** hasta indicación expresa de Dani.
