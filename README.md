# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio: colección de 20 mini-squishys con rarezas, vitrina personal de tres estantes, economía pasiva y HUD, construido sobre la prueba 1.

![Unicornio Pastel épico recogido en el HUD](evidencia/prueba2/02_popup_epico_unicornio.jpg)

## Estado

**Prueba 2 completada.** El place sigue **privado y sin publicar en Roblox**. Ya existen catálogo, colección, rarezas, vitrina, monedas por minuto, HUD y capa de guardado. Todavía no hay intercambio ni publicación.

| Comprobación | Resultado |
|---|---|
| Catálogo | **20** mini-squishys únicos por código: 10 comunes, 6 raros, 3 épicos y 1 legendario |
| Jugador miniatura | Avatar de 5.46 studs; taza de 22 y libros de 10.8 |
| Sensación squishy | `SquishyPlatform` sin cambios; escala Y 1.000 → 0.380 al pisar y rebote a 1.000 al soltar |
| Colección física | El recorrido real por los cojines recogió 4 squishys, incluido el épico **Unicornio Pastel** |
| Vitrina | Exhibición automática en 3 estantes; capacidad verificada **20/20** con fixture de servidor |
| Economía | 2 comunes + 1 raro + 1 épico = **27 monedas/min**; catálogo completo = **200 monedas/min** |
| Guardado real | `DataStoreService` rechazó el place privado: *“You must publish this place to the web to access DataStore.”* |
| Guardado simulado | Modo Memoria: guardar → borrar copia viva → cargar restauró 4/4 ítems, 27/min y las monedas (error de redondeo 0.00047) |
| Consola | 0 errores y 0 avisos de los scripts del prototipo; solo siguen las dos líneas informativas del plugin previo BattleMon |
| Antitrampa simple | El cliente falsificó HUD, atributos locales y disparó ambos RemoteEvents: servidor siguió en 4/20, 27/min, sin legendario; el HUD volvió solo a los valores del servidor |

## Evidencia de la prueba 2

- [Video del playtest: recoger → HUD/rareza → vitrina → monedas 0→1→2](evidencia/prueba2/SquishyMiniatura_prueba2_coleccion_vitrina_monedas.mp4)
- [GIF de la misma secuencia](evidencia/prueba2/SquishyMiniatura_prueba2_coleccion_vitrina_monedas.gif)
- [Hoja de secuencia](evidencia/prueba2/SquishyMiniatura_prueba2_secuencia.png)
- [Captura del aviso de épico: Unicornio Pastel](evidencia/prueba2/02_popup_epico_unicornio.jpg)
- [HUD con monedas subiendo](evidencia/prueba2/03_hud_monedas_subiendo.jpg)
- [Vitrina con los 4 squishys recogidos durante el juego](evidencia/prueba2/04_vitrina_4_exhibidos_jugador.jpg)
- [Vitrina completa 20/20 — prueba de capacidad con fixture de servidor](evidencia/prueba2/05_vitrina_20_llena_fixture_servidor.jpg)
- [Reporte técnico completo](REPORTE.md) y [verificación estructurada](evidencia/prueba2/verificacion_prueba2.json)

## Catálogo

| Rareza | Cantidad | Ingreso/min c/u | Total/min | Presentación |
|---|---:|---:|---:|---|
| Común | 10 | 1 | 10 | Color pastel sólido, sin luz ni partículas |
| Raro | 6 | 5 | 30 | Brillo suave (`Highlight` + luz tenue) |
| Épico | 3 | 20 | 60 | Luz propia + partículas ligeras |
| Legendario | 1 | 100 | 100 | Luz fuerte pulsante, giro rápido, aura y dos emisores de partículas |
| **Total** | **20** | | **200** | |

- **Comunes:** Osito Cacao, Conejita Menta, Fresita Rosa, Pollito Durazno, Nube Lavanda, Gatito Limón, Pulpito Uva, Cerdito Vainilla, Florcita Rosa, Ranita Cielo.
- **Raros:** Sandía Mágica, Dino Menta, Zorrito Nube, Pingüino Arándano, Mariposa Melocotón, Dulce Fresa.
- **Épicos:** Unicornio Pastel, Dragón Turquesa, Estrellita Fugaz.
- **Legendario:** Rey Mantequilla, en el centro de la taza.

Los 20 son **originales y generados por código con primitivas**: esferas, cilindros y bloques de Roblox con colores propios. Cada uno tiene arquetipo, silueta, accesorios y paleta propios. No se insertaron modelos, mallas, texturas ni sonidos externos.

### Mapa de aparición

| Zona | Cantidad | Dónde |
|---|---:|---|
| Cojines | 5 | Uno sobre cada cojín de la prueba 1 |
| Libros | 4 | Fresita Rosa sobre el marcapáginas dorado; Pollito Durazno en el libro 2; Zorrito Nube y Dragón Turquesa en la cima del libro 3 |
| Ruta de galletas | 5 | Nube Lavanda, Sandía Mágica, Pingüino Arándano, Mariposa Melocotón y Estrellita Fugaz |
| Taza | 1 | Rey Mantequilla sobre el café, tras subir seis galletas flotantes |
| Mesa | 3 | Gatito Limón, Florcita Rosa y Ranita Cielo |
| Escondidos | 2 | Pulpito Uva detrás del asa de la taza; Cerdito Vainilla detrás de la vitrina |

## Cómo funciona

1. **Recoger:** el servidor detecta el contacto del personaje con cada modelo, valida que el ID exista en `CatalogoSquishys` y que el jugador esté cargado. Desaparece el modelo, se actualiza el perfil y el HUD muestra nombre + rareza durante unos segundos.
2. **Vitrina:** al cambiar el perfil, el servidor reconstruye los exhibidos. Los comunes van en el estante inferior, los raros en el medio y los 3 épicos + el legendario arriba. No requiere botón.
3. **Monedas:** cada squishy obtenido/exhibido aporta su tarifa. El servidor acumula fracciones cada Heartbeat y el HUD muestra el entero; no existe RemoteEvent cliente→servidor para acreditar premios.
4. **HUD:** colección X/20, monedas, ingreso por minuto, estado del guardado y listas de lo que falta por rareza.
5. **Guardado:** `Guardado` implementa DataStore real con clave `User_<UserId>` y almacén `SquishyMiniatura_Perfiles_v2`. En este place privado de Studio el DataStore no está permitido, así que el mismo módulo usa **Memoria** como simulación de sesión y lo indica en pantalla.

> **Límite de persistencia:** mientras el place siga privado/local, el perfil **no sobrevive a cerrar o reiniciar el playtest**; cada sesión de Studio comprobada empieza en 0/20 y 0 monedas. Para producción hay que publicar en una experiencia con DataStore habilitado y añadir bloqueo de sesión, migraciones y política de retención/RTBF antes de lanzar. La vitrina física es de un jugador por servidor en este prototipo; la colección y las monedas ya se guardan por UserId.

## Scripts y archivos

| Archivo | Tipo | Papel |
|---|---|---|
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | ModuleScript | Fuente única de los 20 ítems, rarezas, tarifas y posiciones |
| [Coleccion.server.luau](src/Coleccion.server.luau) | Script servidor | Recogida, perfiles, monedas, HUD y puente de pruebas solo-servidor |
| [Vitrina.server.luau](src/Vitrina.server.luau) | Script servidor | Exhibición automática en tres estantes |
| [Guardado.luau](src/Guardado.luau) | ModuleScript servidor | DataStore real con fallback honesto a Memoria en Studio privado |
| [HUD.client.luau](src/HUD.client.luau) | LocalScript | Interfaz pasiva; solo escucha eventos del servidor |
| [SquishyPlatform.server.luau](src/SquishyPlatform.server.luau) | Script servidor | **Sin cambios respecto a la prueba 1**: squash, rebote y resorte |
| [build_prueba2_entorno.luau](tools/build_prueba2_entorno.luau) | Herramienta Luau | Genera galletas, marcapáginas, vitrina y eventos |
| [build_prueba2_catalogo.luau](tools/build_prueba2_catalogo.luau) | Herramienta Luau | Genera los 20 modelos y sus 20 plantillas de vitrina |
| [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) | Place local | Abrir en Studio 0.751 o posterior |

La prueba 1 sigue documentada en [REPORTE_prueba1.md](REPORTE_prueba1.md) y su evidencia permanece en `evidencia/`.

## Abrir y probar

1. Abrir [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) en Roblox Studio.
2. Pulsar **Probar** o `F5`.
3. Caminar con `W` por los cojines para recoger los primeros squishys; los coleccionables se recogen al tocarlos. Tras el cuarto cojín, la ruta de galletas sube hacia la taza.
4. Para una prueba de capacidad, en el servidor de Studio se puede invocar `ServerStorage.SquishyDebug:Invoke("LlenarColeccion")`. Es un fixture de pruebas **solo de servidor**, no un remoto de juego.

No hay audio: los dos sonidos gratuitos encontrados en Creator Store eran de una librería comercial o sin licencia libre verificable, así que se aplicó la regla de no usar audio sin licencia y se usaron luces/partículas propias. El brillo y los destellos de recogida son efectos visuales, no archivos de audio.
