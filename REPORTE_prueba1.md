# SquishyMiniatura — conexión MCP oficial y prueba 1

**Fecha:** 29 de diciembre de 2026 (America/Mexico_City)  
**Estado:** cerrado técnicamente; place de Roblox privado, sin publicar ni guardar en la nube. Código y evidencia publicados en el repositorio público solicitado.  
**Alcance:** solo conexión MCP oficial + sensación squishy. Sin vitrina, rarezas ni persistencia.

## Resultado en una línea

Roblox Studio quedó actualizado y conectado por su servidor MCP oficial a DeepSeek Harness; el place local `SquishyMiniatura.rbxl` tiene la escena mínima y el playtest confirmó que los 5 cojines se hunden y rebotan, que los 3 coleccionables desaparecen y que el HUD sube de 0/3 a 3/3, sin errores de nuestros scripts.

## 1. Conexión MCP oficial

- **Studio:** actualizado de 0.748.0.7481526 a **0.751.0.7511605** con el instalador oficial firmado de Roblox (`setup.rbxcdn.com/RobloxStudioInstaller.exe`, firma válida de Roblox Corporation). La versión anterior no abría ventana; el instalador actualizado sí y la cuenta de Dani ya estaba autenticada.
- **Place:** se creó un place nuevo, se guardó como **SquishyMiniatura** en [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl), en local y privado. `list_roblox_studios` reportó `persistedToCloud:false`; nunca se publicó.
- **Ajuste en Studio:** `Configuración del asistente → Servidores MCP → Habilitar Studio como servidor MCP`. El indicador inferior cambió de **MCP off** a **MCP Ready** (verde). El JSON copiado desde Studio quedó guardado en [mcp_config_studio.json](evidencia/mcp_config_studio.json):

  ```json
  {
    "mcpServers": {
      "Roblox_Studio": {
        "command": "cmd.exe",
        "args": ["/c", "cd /d %LOCALAPPDATA%\\Roblox && .\\mcp.bat"]
      }
    }
  }
  ```

- **Registro en Harness:** paquete de configuración local `@local/dsh-roblox-mcp` en [dsh-plugin-roblox-mcp](dsh-plugin-roblox-mcp/package.json), instalado con `plugin_manager` (`application: applied`, `warnings: []`). Usa `serverName: roblox`, transporte `stdio`, comando `cmd.exe`, argumento `/c` y `%LOCALAPPDATA%\Roblox\mcp.bat`, con `failOnStartupError: true`, timeout inicial de 30 s y reconexión automática.
- **Verificación:** Harness anunció **53 herramientas añadidas** (50 herramientas propias `mcp__roblox__*` en la paleta, más 3 auxiliares MCP de recursos). `list_roblox_studios` devolvió **1 Studio conectado** (`b04973dc-7d56-4e08-abfd-ca2198d6e950`, `SquishyMiniatura.rbxl`, `mode: Edit`). `get_studio_state` confirmó `Edit`; después `Play` con `Client` y `Server`.
- **Árbol inicial:** el primer `search_game_tree` incluyó los servicios internos de Studio y se truncó a 200 nodos; al acotarlo a `Workspace` mostró la placa base vacía: `Camera`, `Baseplate` con `Texture` y `SpawnLocation` con `Decal`. Esa fue la línea base antes de construir.

## 2. Escena construida

Todo se creó mediante MCP en Studio. La geometría son **73 BaseParts primitivas** (72 `Part` + 1 `SpawnLocation`) y 13 modelos; no se insertaron modelos, mallas, texturas, decals ni scripts de la librería. Los colores son propios.

- **Mesa gigante:** tablero de madera de 72 × 48 × 2.4 studs (`WoodPlanks`), cuatro patas y faldones (`Wood`); superficie superior en Y = 0.
- **Taza gigante:** cerámica pastel rosa de 22 studs de alto y 15 de diámetro, banda lavanda, borde, asa construida con cilindros y esferas, café y espuma de leche con primitivas. Está en la zona trasera derecha.
- **Tres libros gigantes apilados:** tapas, lomos, páginas y listones en menta, rosa y mostaza. La pila llega a ~10.8 studs de alto; está en la zona trasera izquierda.
- **Jugador miniatura:** `InicioMiniatura` es un `SpawnLocation` rosa sobre la mesa. El avatar R15 de Dani midió **5.46 studs** de alto en el playtest, frente a 22 de la taza y 10.8 de la pila de libros. Cámara clásica con zoom entre 8 y 18 studs, velocidad 16 y salto 46.
- **5 plataformas squishy pastel:** rosa, menta, lavanda, limón y durazno. Son cilindros de 1.1 studs de alto (diámetros 5.6/5.2/5.6/5.2/5.6), material `Rubber`, en una trayectoria continua frente al spawn. Cada una guarda sus parámetros en atributos.
- **3 squishys miniatura coleccionables:** gatitos blandos hechos con esferas (cuerpo, orejas, ojos, brillos y mejillas) en cielo, chicle y mantequilla. Flotan y giran sobre las plataformas 2, 3 y 5.
- **HUD:** `ScreenGui` creado por código con panel redondeado pastel, icono, título, contador grande, ayuda y animación `+1`; no usa imágenes externas.
- **Iluminación:** luz de día suave con `Atmosphere`, `BloomEffect` y `ColorCorrectionEffect`, también creados por código.

### Scripts Luau

| Script | Tipo / ubicación | Responsabilidad |
|---|---|---|
| `SquishyPlatform` | `Script` en `ServerScriptService` | Detecta qué personaje pisa cada cojín, integra un resorte amortiguado en Y y XZ con subpasos y actualiza tamaño/CFrame. Objetivo pisado: Y=0.38, XZ=1.16; al soltar vuelve a 1 con rebote. |
| `Coleccionable` | `Script` en `ServerScriptService` | Hace flotar/girar los tres modelos, detecta contacto con la caja del personaje, los elimina, suma 1 al `IntValue Contador` y crea un destello con luz y onda neón. |
| `ContadorUI` | `LocalScript` en `StarterPlayerScripts` | Construye el HUD, escucha `Contador` y `Total`, muestra `0 / 3` … `3 / 3` y anima panel, color y `+1`. |

Los fuentes repositorios están en [SquishyPlatform.server.luau](src/SquishyPlatform.server.luau), [Coleccionable.server.luau](https://github.com/DanielCB096/MiniVerseSquishy/blob/99a604e/src/Coleccionable.server.luau) y [ContadorUI.client.luau](https://github.com/DanielCB096/MiniVerseSquishy/blob/99a604e/src/ContadorUI.client.luau); estos dos últimos se conservan en el commit histórico de la prueba 1 y fueron sustituidos por el sistema de la prueba 2. El constructor reproducible de la escena es [build_scene.luau](tools/build_scene.luau).

### Sonido

**No se añadió sonido.** Se buscaron audios gratuitos en Creator Store con `search_asset` (`soft squish ASMR`, `soft bubble pop`, `squishy soft pop`). Aparecieron efectos en teoría adecuados como *Wet Squash 2 (SFX)* y *Bubble Bloop High Pitched Cute 1 (SFX)*, ambos de Pro Sound Effects, además de audios subidos por usuarios sin licencia explícita. No se pudo confirmar una licencia libre/CC0 revisable para la prueba, así que, siguiendo la regla de no usar assets con copyright sin revisar licencia, no se insertó ningún audio. Los cojines son silenciosos; los coleccionables **brillan** con luz pastel y onda expansiva al recogerse.

## 3. Playtest y métricas

Se hicieron dos ejecuciones de `start_stop_play`. En la segunda se grabó video y se recorrió la secuencia completa. El movimiento se hizo con teclado real sobre la ventana de Studio (W para avanzar y S para retroceder); no se teletransportó al personaje.

| Comprobación | Medición observada |
|---|---|
| Spawn | 1 jugador (`Daniel_CB096`), vida 100, HRP en (-24.00, 3.50, 9.00), pies sobre `InicioMiniatura`; HUD cliente `0 / 3`. |
| Caja del avatar | 5.46 studs de alto; caja de taza 22 studs y pila de libros ~10.8. |
| Pisar `SquishyRosa` | `EscalaY` 1.000 → **0.380**; altura real 1.100 → **0.418** studs; superficie superior 1.100 → **0.647**; `Prensada=true`; pies del personaje a 0.61 y apoyados. |
| Soltar `SquishyRosa` | `EscalaY` volvió a **1.000**, altura 1.100, `Prensada=false`, pulsos 1/1. |
| Pisar `SquishyMenta` y tocar su coleccionable | `EscalaY=0.380`, `Contador` 0 → **1**, coleccionables restantes 3 → **2**, HUD cliente `0 / 3` → **1 / 3**. La captura de ese momento muestra el `+1` y el destello. |
| Recorrido completo | El personaje pasó por los 5 cojines. Los 5 registraron al menos una presión y una liberación; el cuarto estaba de nuevo pisado al hacer la instantánea final. Contador final **3**, restantes **0**, HUD cliente **`3 / 3`**. |
| Rebote del quinto | Tras salir de `SquishyDurazno`, su `EscalaY` volvió de 0.380 a **1.000**, altura 1.100, pulsos 1/1. |
| Consola / LogService | `LogService:GetLogHistory()` en Server: 0 errores, 0 avisos. En Client: 0 errores, 0 avisos. El log de Studio de esta sesión no tuvo marcadores de error de nuestros scripts. |

**Salida literal de `get_console_output` durante todo el playtest:**

```text
[BattleMon] connector listo
[BattleMon] connector listo
```

No son errores ni provienen de este prototipo: son dos líneas informativas del plugin de usuario ya existente `user_BattleMonConnector.rbxmx`, que Studio carga al iniciar (confirmado en el log de Studio). No se modificó ni eliminó ese plugin. Nuestros tres scripts no imprimieron errores ni avisos.

### Evidencia visual

- [01_pov_inicio_jugador.jpg](evidencia/01_pov_inicio_jugador.jpg) — vista del jugador miniatura al aparecer sobre la mesa, con libros, taza, cojines, coleccionables y HUD 0/3.
- [02_pov_pisando_squishy.jpg](evidencia/02_pov_pisando_squishy.jpg) — jugador sobre el cojín rosa mientras está hundido (0.418 studs de alto).
- [03_pov_coleccion_contador_1.jpg](evidencia/03_pov_coleccion_contador_1.jpg) — cojín menta hundido, coleccionable ya recogido y HUD 1/3.
- [04_pov_3_de_3.jpg](evidencia/04_pov_3_de_3.jpg) — final del recorrido: contador 3/3 sobre el quinto cojín.
- [05_escena_editor.jpg](evidencia/05_escena_editor.jpg) — vista general de la escena completa en Studio.
- [SquishyMiniatura_squish_y_coleccion.mp4](evidencia/SquishyMiniatura_squish_y_coleccion.mp4) — video recortado de **6.67 s**, 1168×800, H.264, sin pista de audio (el juego no tiene sonido).
- [SquishyMiniatura_squish_y_coleccion.gif](evidencia/SquishyMiniatura_squish_y_coleccion.gif) — el mismo momento en GIF de 12 fps y 960 px de ancho.
- [SquishyMiniatura_secuencia.png](evidencia/SquishyMiniatura_secuencia.png) — hoja de contacto de la secuencia.

El video original de Studio fue de 30 s; se recortaron los 6.67 s útiles con `ffmpeg` para no incluir espera. Muestra caminar sobre el cojín rosa, verlo hundirse y retardar, salir para que rebote, volver a avanzar y recoger el coleccionable con el destello y el contador subiendo a 1/3. El recorrido posterior hasta 3/3 se verificó por estado del servidor y HUD, y quedó en la captura 04.

## 4. Herramientas MCP utilizadas

**Funcionaron correctamente:** `list_roblox_studios`, `get_studio_state`, `list_roblox_skills`, `get_best_practices`, `search_game_tree`, `execute_luau`, `multi_edit`, `save_place`, `start_stop_play`, `screen_capture`, `video_capture`, `get_console_output`, `search_asset`.

**Comportamientos a tener en cuenta:**

- `get_best_practices` y `list_roblox_skills` fallaron con un `studio_id` de prueba (`none`): “no está conectado”. Se corrigió usando el UUID real que devolvió `list_roblox_studios`.
- `search_game_tree` devolvió 200 nodos y se truncó al pedir profundidad 3 sin acotar; sí funcionó al limitar la ruta a `Workspace`.
- `get_permissions` devolvió `PLACE_NOT_PUBLISHED`: el place es privado y no está publicado, por lo que no tiene permisos de experiencia. No fue bloqueante porque no se necesitaban alcances de Open Cloud; no se publicó para obtenerlos.
- `screen_capture` exige que la vista de Studio sea la visible; una llamada justo después de detener el playtest devolvió blanco y se repitió cuando Studio volvió al frente.
- `video_capture` grabó 30 s aunque la secuencia útil duró 4.7 s; se recortó localmente con `ffmpeg`. Estado `completed`, 0 capturas perdidas.
- `search_asset` localizó audios gratuitos, pero no una licencia libre/CC0 verificable para respetar la regla de copyright; por eso no se insertaron.

También se usó el paquete de configuración de Harness (`plugin_manager`), la consola oficial de Roblox, capturas de ventana y `ffmpeg` solo para la evidencia. El controlador CUA de escritorio no pudo engancharse a la ventana de Studio en esta sesión, así que la activación del ajuste MCP y las pulsaciones de teclado se hicieron con automatización de ventana de Windows; el servidor MCP y sus herramientas sí se usaron para todo lo demás.

## 5. Tiempo

- **Inicio:** 12:21:44.
- **Studio actualizado y abierto:** 12:26:52.
- **MCP Ready en Studio:** 12:31:18 (**9.6 min** desde el inicio, incluyendo la actualización).
- **Conexión registrada y herramientas disponibles:** inmediatamente después, ~12:32.
- **Escena construida, scripts cargados y place guardado:** ~12:39:58.
- **Playtest completo validado:** 12:45:35 (**23.9 min** desde el inicio).
- **Empaquetado de evidencia y reporte:** ~12:50.

**Total conexión + prueba + evidencia:** aproximadamente **28 minutos**. La conexión por sí sola, desde el inicio hasta MCP Ready, tomó **9.6 minutos**.

## 6. Notas y pendientes

- No se encontró `roblox-squishy-miniatura-concepto.md` en el workspace al iniciar; la prueba se guio por el alcance detallado del mensaje de Dani.
- No se instaló ningún plugin de la comunidad ni se tocó el plugin previo de BattleMon.
- No hay vitrina, rarezas, guardado ni publicación. El contador vuelve a 0 al reiniciar el playtest.
- El prototipo queda listo para revisión de Dani. No se avanza a la siguiente fase hasta que lo indique.
