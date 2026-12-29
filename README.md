# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio: conexión con DeepSeek Harness mediante el MCP oficial de Studio y validación de la sensación squishy.

![Vista general de la escena](evidencia/05_escena_editor.jpg)

## Estado

**Prueba 1 completada.** El place sigue privado y sin publicar en Roblox. Todavía no hay vitrina, rarezas, guardado ni sonido.

| Comprobación | Resultado |
|---|---|
| Conexión MCP oficial | Studio 0.751.0.7511605, indicador **MCP Ready**, 53 herramientas añadidas a Harness |
| Jugador miniatura | Avatar de 5.46 studs frente a una taza de 22 y libros de 10.8 |
| Plataformas squishy | 5 cojines pastel; escala Y 1.000 → 0.380 al pisar y rebote hasta 1.000 al soltar |
| Coleccionables | 3 mini-squishys flotantes; desaparecen con destello y contador 0/3 → 3/3 |
| Consola | 0 errores y 0 avisos en los scripts del prototipo (servidor y cliente) |

## Contenido

| Ruta | Descripción |
|---|---|
| [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) | Place local listo para abrir en Roblox Studio |
| [REPORTE.md](REPORTE.md) | Reporte completo: conexión, escena, métricas, herramientas MCP y tiempos |
| [src/](src) | Scripts Luau `SquishyPlatform`, `Coleccionable` y `ContadorUI` |
| [tools/build_scene.luau](tools/build_scene.luau) | Construcción reproducible de la escena con primitivas |
| [tools/ui.ps1](tools/ui.ps1) | Automatización de ventana usada para el ajuste y la grabación del playtest |
| [dsh-plugin-roblox-mcp/](dsh-plugin-roblox-mcp) | Paquete de configuración de DeepSeek Harness que registra el servidor MCP oficial `roblox` por stdio |
| [evidencia/](evidencia) | Capturas POV, video MP4, GIF, hoja de secuencia y verificación JSON |

## Evidencia rápida

- [Video del playtest: pisada, rebote y colección](evidencia/SquishyMiniatura_squish_y_coleccion.mp4)
- [GIF de la misma secuencia](evidencia/SquishyMiniatura_squish_y_coleccion.gif)
- [Vista del jugador con el cojín hundido y el contador en 1/3](evidencia/03_pov_coleccion_contador_1.jpg)

![El jugador miniatura sobre un cojín pastel con el contador en 1/3](evidencia/03_pov_coleccion_contador_1.jpg)

## Abrir el prototipo

1. Abrir [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) en Roblox Studio 0.751 o posterior.
2. Pulsar **Probar** o `F5`.
3. Caminar con `W` sobre los cojines y tocando los mini-squishys flotantes; `S` para retroceder.

El contador se reinicia en cada playtest porque esta prueba no incluye persistencia.

## Notas

- La geometría son 73 BaseParts primitivas y colores propios; no se usaron modelos, mallas ni texturas de la librería.
- No se añadió audio: no se encontró un sonido gratuito con licencia libre/CC0 verificable en Creator Store. Los coleccionables brillan con luz y onda expansiva.
- La salida `[BattleMon] connector listo` de la consola pertenece a un plugin previo del usuario y no al prototipo.
- El place nunca se publicó (`persistedToCloud:false`). El código y la evidencia se comparten en este repositorio por indicación de Dani.
