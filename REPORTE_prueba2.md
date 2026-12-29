# SquishyMiniatura — prueba 2: vitrina, rarezas y guardado

**Proyecto:** MiniVerseSquishy · **Fecha:** 29 de diciembre de 2026 (America/Mexico_City)  
**Base:** prueba 1, commit `99a604e` · **Estado:** prueba 2 cerrada técnicamente, place privado y sin publicar.  
**Fuera de alcance en esta iteración:** intercambio, publicación, audio, vitrina multijugador física.

## Resultado

La escena de la prueba 1 se conservó y se extendió con **20 mini-squishys originales**, catálogo de cuatro rarezas, vitrina automática de tres estantes, economía pasiva por minuto, HUD de colección/pendientes y una capa de guardado con ruta real de DataStore y simulación honesta para el place privado.

El playtest real recogió **4 squishys** caminando por los cojines: Osito Cacao, Conejita Menta, Dulce Fresa (raro) y **Unicornio Pastel (épico)**. El HUD pasó de 0/20 a 4/20, el aviso mostró nombre y rareza, la vitrina exhibió los cuatro y las monedas subieron de 0 a 1 y 2 con una tasa de +27/min. Un fixture **solo de servidor** llevó la colección a 20/20 para verificar la capacidad completa, el reparto 10/6/3/1 y el ingreso de 200/min.

## 1. Qué se añadió sobre la escena existente

No se rehízo la mesa, la taza, los libros ni los cojines. El script `SquishyPlatform` y la geometría de los cinco cojines quedaron intactos; el HUD y los coleccionables de la prueba 1 se reemplazaron por el sistema nuevo.

- **6 galletas flotantes** (`PasarelaGalletas`): plataformas estáticas de 0.85 studs de grosor, radios 1.8–2.3, alturas superiores 4.4 → 7.4 → 10.3 → 13.2 → 16.1 → 19.0. Llevan chispas de chocolate con esferas y permiten ascender hasta la taza.
- **Marcapáginas dorado** (`AyudaLibros`): superficie a 4.0 studs que sirve de escalón para subir al libro 1 y luego a los libros 2 y 3.
- **Vitrina personal** (`VitrinaPersonal`): zócalo rosa, postes lavanda, respaldo crema, techo, interior con tres estantes, cristal frontal y laterales, tiradores, letrero `VITRINA · MINIVERSE`, luz interior tenue y cuatro placas de rareza con su tarifa. El frente mira hacia la zona de juego.
- **Tres estantes con plazas fijas:** 10 comunes abajo, 6 raros en medio, 3 épicos + 1 legendario arriba. Total 20 plazas. Los modelos se escalan por rareza (0.58 / 0.78 / 0.90 / 0.98) y conservan su orientación hacia el frente.
- **20 modelos originales** hechos con `Part` esféricas, cilíndricas y de bloque, más luces, `Highlight` y `ParticleEmitter` con la textura de chispas integrada de Roblox. No se insertaron mallas, modelos, texturas ni assets de Creator Store. Tampoco audio.
- **Escena total:** 428 `BasePart` aproximados dentro de `Workspace.SquishyMiniatura`, incluyendo decorado y galletas. El catálogo tiene 20 modelos activos y 20 plantillas de exhibición en `ServerStorage`.

## 2. Catálogo y rarezas

Fuente única: [CatalogoSquishys.luau](src/CatalogoSquishys.luau).

| Rareza | Ítems | Tarifa c/u | Ingreso total | Efecto visual |
|---|---:|---:|---:|---|
| Común | 10 | 1/min | 10/min | Color pastel sólido; sin luces ni partículas |
| Raro | 6 | 5/min | 30/min | `Highlight` tenue + luz suave pequeña |
| Épico | 3 | 20/min | 60/min | Luz propia más marcada + partículas ligeras |
| Legendario | 1 | 100/min | 100/min | Luz pulsante, giro 82°/s, aura y dos emisores de partículas |
| **Total** | **20** | | **200/min** | |

- **Comunes (10):** Osito Cacao, Conejita Menta, Fresita Rosa, Pollito Durazno, Nube Lavanda, Gatito Limón, Pulpito Uva, Cerdito Vainilla, Florcita Rosa, Ranita Cielo.
- **Raros (6):** Sandía Mágica, Dino Menta, Zorrito Nube, Pingüino Arándano, Mariposa Melocotón, Dulce Fresa.
- **Épicos (3):** Unicornio Pastel, Dragón Turquesa, Estrellita Fugaz.
- **Legendario (1):** **Rey Mantequilla**, un osito dorado con corona, en el centro del café de la taza. Es el punto más alto: requiere recorrer los cojines y saltar por las seis galletas flotantes.

Cada arquetipo tiene piezas, accesorios y paleta propios: osito, conejito, fresa, pollito, nube, gatito, pulpo, cerdito, flor, ranita, sandía, dino, zorrito, pingüino, mariposa, dulce envuelto, unicornio, dragón, estrella y rey. Los generadores reproducibles son [build_prueba2_catalogo.luau](tools/build_prueba2_catalogo.luau) y [build_prueba2_entorno.luau](tools/build_prueba2_entorno.luau).

### Ubicación de los 20

| Zona | Cantidad | Ítems |
|---|---:|---|
| Cojines | 5 | Osito Cacao (rosa), Conejita Menta (menta), Dulce Fresa (lavanda), Unicornio Pastel (limón), Dino Menta (durazno) |
| Libros | 4 | Fresita Rosa sobre el marcapáginas del libro 1; Pollito Durazno en el libro 2; Zorrito Nube y Dragón Turquesa en el libro 3 |
| Ruta de galletas | 5 | Nube Lavanda (G1), Sandía Mágica (G3), Pingüino Arándano (G4), Mariposa Melocotón (G5), Estrellita Fugaz (G6) |
| Tapa de la taza | 1 | Rey Mantequilla en el centro del café |
| Mesa | 3 | Gatito Limón junto a la vitrina, Florcita Rosa cerca del inicio, Ranita Cielo frente a la taza |
| Escondidos | 2 | Pulpito Uva detrás del asa de la taza; Cerdito Vainilla detrás de la vitrina |

## 3. Arquitectura y autoridad

| Script / módulo | Ubicación | Responsabilidad |
|---|---|---|
| `CatalogoSquishys` (ModuleScript) | ReplicatedStorage | Datos estáticos de 20 ítems, IDs, nombres, rarezas, tarifas, colores y coordenadas. No concede nada. |
| `Coleccion` (Script) | ServerScriptService | Carga perfiles, detecta contacto físico, valida contra catálogo, otorga una sola vez por ID, calcula ingreso, acumula monedas, persiste, envía HUD/avisos y publica el perfil a Vitrina. |
| `Vitrina` (Script) | ServerScriptService | Escucha `PerfilActualizado`, limpia y reconstruye los clones de exhibición en sus plazas. |
| `Guardado` (ModuleScript) | ServerScriptService | Intenta DataStore real; si el place privado lo bloquea en Studio, usa memoria de sesión. Sanea claves y monedas. |
| `HUD` (LocalScript) | StarterPlayerScripts | Solo crea la interfaz y escucha `EstadoHUD` / `AvisoRecogida`. No tiene código para conceder monedas o ítems. |
| `SquishyPlatform` (Script) | ServerScriptService | **Sin modificar.** Mantiene el resorte amortiguado de la prueba 1. |

### Flujo de recogida

1. El servidor anima giro/bob de cada modelo activo y compara la caja del personaje con la posición del modelo.
2. `Coleccion` exige perfil cargado, ID válido del catálogo y que el jugador no posea ya ese ID.
3. Marca `owned[id]=true`, destruye el modelo del mundo, dispara un destello visual propio, publica la lista a Vitrina, envía el HUD actualizado y guarda.
4. El aviso al cliente incluye nombre y rareza; el HUD lo muestra 5.6 s y respeta el orden de llegada.
5. La vitrina reconstruye la colección inmediatamente y las monedas empiezan a acumularse a la nueva tasa.

### Antitrampa básico comprobado

- No existe ningún RemoteEvent ni BindableEvent cliente→servidor que acredite ítems o monedas. `EstadoHUD` y `AvisoRecogida` se usan solo de servidor a cliente.
- El HUD no calcula premios; solo pinta el estado recibido.
- La vitrina y el ingreso se derivan del perfil del servidor; el cliente no puede alterarlos.
- El fixture de capacidad `SquishyDebug` es un `BindableFunction` dentro de `ServerStorage`, creado solo si `RunService:IsStudio()`. No se replica al cliente.

## 4. Guardado: qué se probó y qué no persiste

### Límite encontrado

Antes de construir se ejecutó en el servidor de Studio:

```text
DataStoreService:GetDataStore("SquishyMiniatura_Test2_Pruebas")
→ You must publish this place to the web to access DataStore.
```

El place no se publicó, respetando la regla de Dani. Por tanto **no fue posible probar DataStore real entre sesiones**. Sería deshonesto afirmar que el progreso quedó persistido en la nube.

### Ruta implementada para producción

`Guardado` usa `DataStoreService:GetDataStore("SquishyMiniatura_Perfiles_v2")`, clave `User_<UserId>`, un registro por usuario y versión de esquema `2`. Incluye `pcall`, tres intentos con espera, saneamiento de IDs contra catálogo, monedas no negativas y redondeo a milésimas antes de guardar. En un servidor publicado con DataStore disponible, esa rama es la que se usa (`modo="DataStore"`, `persisteEntreReinicios=true`).

### Simulación de sesión (lo que sí se probó)

Al fallar DataStore en Studio, `Guardado` cambió a `modo="Memoria"` y el HUD mostró `Guardado: simulación de sesión (sin DataStore)`. El servidor guardó una copia del perfil por UserId en memoria. La prueba integrada ejecutó:

1. Guardar el perfil actual de 4 ítems y monedas fraccionarias.
2. Sustituir la copia viva por un perfil vacío.
3. Volver a cargar desde la capa de guardado.
4. Reconstruir HUD y vitrina.

Resultado: **4 ítems esperados / 4 restaurados**, `todosCoinciden=true`, ingreso restaurado **27/min**, monedas 14.007533 → **14.008** (diferencia 0.000467 por redondeo a milésimas). El HUD siguió mostrando 4/20 y las monedas continuaron subiendo. La vitrina volvió a exhibir los cuatro.

### Qué persiste y qué falta

- **Persiste en la simulación:** dentro del mismo servidor/playtest, el perfil guardado puede reconstruirse desde la instantánea en memoria por UserId.
- **No persiste:** al detener y volver a iniciar el playtest en este place privado, el perfil vuelve a 0/20, 0 monedas y vitrina vacía. Se comprobó en tres inicios independientes. Tampoco se comparte entre servidores ni se conserva al cerrar Studio.
- **Para producción falta:** publicar en una experiencia con DataStore habilitado (o habilitar Studio API Access en una experiencia publicada), probar dos sesiones reales, bloqueo de sesión/`UpdateAsync` para concurrencia, migraciones de esquema, política de retención/RTBF, límites de reintentos y monitoreo. La interfaz ya distingue claramente DataStore activo de simulación.

## 5. Playtest y mediciones

### Regresión de la sensación squishy

En la sesión de regresión, caminando con `W` por MCP:

| Cojín | Escala Y | Altura (studs) | Pulsos presión/liberación | Estado al cerrar |
|---|---:|---:|---:|---|
| SquishyRosa | 1.000 | 1.100 | 1/1 | libre, rebotó |
| SquishyMenta | 1.000 | 1.100 | 1/1 | libre, rebotó |
| SquishyLavanda | 1.000 | 1.100 | 1/1 | libre, rebotó |
| SquishyLimon | **0.380** | **0.418** | 1/0 | pisado al cerrar |
| SquishyDurazno | 1.000 | 1.100 | 0/0 | no se pisó en esta pasada |

`SquishyPlatform` no cambió respecto a la prueba 1 y los cinco cojines conservan su geometría; la pasada de regresión de la prueba 2 volvió a hundir y liberar los cuatro primeros. La prueba 1 ya había validado los cinco.

### Recorrido real grabado

Video: [SquishyMiniatura_prueba2_coleccion_vitrina_monedas.mp4](evidencia/prueba2/SquishyMiniatura_prueba2_coleccion_vitrina_monedas.mp4) · 7.73 s, 1168×800, H.264, sin pista de audio. GIF y hoja de secuencia disponibles en la misma carpeta.

1. Inicio: 0/20, 0 monedas, +0/min, vitrina vacía, 20 modelos activos.
2. Caminar con `W` por los cojines recoge Osito Cacao (común), Conejita Menta (común), Dulce Fresa (raro) y Unicornio Pastel (épico). Los avisos aparecen en el HUD con nombre y rareza.
3. En la parada final: **4/20**, ingreso **+27/min** (=1+1+5+20), **16** coleccionables restantes, vitrina con **4** exhibidos y aviso visible `Unicornio Pastel · Épico · +20 monedas/min`.
4. Las monedas pasan de **0 → 1 → 2** durante la espera del clip; el estado del servidor en esa sesión confirmó `monedasExactas≈6.35` al momento de la consulta y el ingreso 27/min.
5. La lista de pendientes se reduce: Común faltan 8, Raro faltan 5, Épico faltan 2, Legendario falta 1.

La fuente de la primera captura es el propio HUD del juego; las capturas 02–04 son fotogramas del video de Studio para evitar superposición de ventanas del escritorio.

### Prueba de capacidad 20/20 y economía

Se usó el fixture **de servidor** `SquishyDebug:LlenarColeccion()` después de confirmar el recorrido real:

- Resultado: colección **20/20**, 0 coleccionables activos en el mundo, ingreso **200/min**, vitrina **20/20**.
- Reparto por estante confirmado por atributo de cada exhibido: **Común 10, Raro 6, Épico 3, Legendario 1**.
- HUD: `20 / 20`, `+200/min`, las cuatro rarezas como completas; monedas enteras subiendo (92–93 al consultar).
- Medición exacta en una ventana de 6.017 s con la colección completa: monedas 1.9813 → 22.0361, incremento **20.0548**; esperado `200/min × 6.017 s / 60 = 20.0568`; error −0.0020 por temporización de frames. Esto valida la generación por minuto y la suma de tarifas.

La captura [05_vitrina_20_llena_fixture_servidor.jpg](evidencia/prueba2/05_vitrina_20_llena_fixture_servidor.jpg) corresponde a la prueba de capacidad llenada por servidor; no es un recorrido manual de los 20. El video y las capturas 01–04 sí provienen del juego real con entrada de teclado por MCP.

### Prueba antitrampa simple

Con 4/20 y 27/min, desde el DataModel **Client** se ejecutó un ataque de prueba:

```lua
-- Cliente
data.EstadoHUD:FireServer({monedas=999999,coleccion=20,owned={rey_mantequilla=true}})
data.AvisoRecogida:FireServer({monedas=999999,coleccion=20,owned={rey_mantequilla=true}})
local p = game.Players.LocalPlayer
p:SetAttribute("Monedas", 999999)
p:SetAttribute("Coleccion", 20)
gui.PanelHUD.ContadorColeccion.Text = "20 / 20"
gui.PanelHUD.Monedas.Text = "999,999 monedas"
```

Resultado inmediato en cliente: etiquetas falsificadas `20 / 20` y `999,999 monedas`; atributos locales 999999/20; ambos remotos aceptaron `FireServer` sin error. `ServerStorage` no mostró ningún hijo al cliente, `require(ServerScriptService.Guardado)` falló y `_G.SquishyMiniaturaDebug` fue `nil`.

Estado del **servidor** antes y después:

| Momento | Colección | Activos | Ingreso | Monedas exactas | Vitrina | Posee Rey Mantequilla |
|---|---:|---:|---:|---:|---:|---|
| Antes, t=3316.580 | 4 | 16 | 27/min | 25.835085 | 4 | No |
| Después del ataque, t=3341.945 | **4** | **16** | **27/min** | **37.249534** | **4** | **No** |

El cambio de monedas fue 11.414449 en 25.365 s. El devengo normal es `27/min × 25.365/60 = 11.41425`; no hubo salto por el ataque. Al llegar el siguiente estado autoritativo, el HUD del cliente volvió solo a `4 / 20` y `42 monedas` (el valor local falso del atributo siguió en 999999, pero no afecta al servidor). El bridado de prueba está en `ServerStorage`; el cliente no puede invocarlo ni modificarlo.

### Consola y logs

`get_console_output` devolvió únicamente las dos líneas heredadas del plugin preexistente BattleMon:

```text
[BattleMon] connector listo
[BattleMon] connector listo
```

No hubo errores ni avisos de `CatalogoSquishys`, `Coleccion`, `Vitrina`, `Guardado` ni `HUD`. El estado final de Studio fue **Edit**, el place sigue `persistedToCloud:false`. Además, las seis fuentes cargadas en Studio compilaron con `loadstring` (sintaxis Luau válida).

## 6. Evidencia

| Archivo | Contenido |
|---|---|
| [01_inicio_hud_0_de_20.jpg](evidencia/prueba2/01_inicio_hud_0_de_20.jpg) | POV inicial limpio de la prueba 2, HUD 0/20, 0 monedas, lista de pendientes, vitrina vacía |
| [02_popup_epico_unicornio.jpg](evidencia/prueba2/02_popup_epico_unicornio.jpg) | Fotograma del video: aviso `Unicornio Pastel`, `ÉPICO · +20 monedas/min`, HUD 4/20, +27/min, vitrina con exhibidos |
| [03_hud_monedas_subiendo.jpg](evidencia/prueba2/03_hud_monedas_subiendo.jpg) | Mismo momento con las monedas ya en 1 y el aviso todavía visible |
| [04_vitrina_4_exhibidos_jugador.jpg](evidencia/prueba2/04_vitrina_4_exhibidos_jugador.jpg) | Fotograma posterior del recorrido real: 4/20, 2 monedas, vitrina con los 4 recogidos |
| [05_vitrina_20_llena_fixture_servidor.jpg](evidencia/prueba2/05_vitrina_20_llena_fixture_servidor.jpg) | Capacidad completa 20/20 por fixture de servidor, con HUD 20/20 y +200/min |
| [SquishyMiniatura_prueba2_coleccion_vitrina_monedas.mp4](evidencia/prueba2/SquishyMiniatura_prueba2_coleccion_vitrina_monedas.mp4) | Clip de 7.73 s: recoger → popup de rareza → vitrina → monedas 0→1→2 |
| [SquishyMiniatura_prueba2_coleccion_vitrina_monedas.gif](evidencia/prueba2/SquishyMiniatura_prueba2_coleccion_vitrina_monedas.gif) | Misma secuencia en GIF |
| [SquishyMiniatura_prueba2_secuencia.png](evidencia/prueba2/SquishyMiniatura_prueba2_secuencia.png) | Hoja de secuencia del clip |
| [verificacion_prueba2.json](evidencia/prueba2/verificacion_prueba2.json) | Métricas estructuradas de catálogo, playtest, guardado y antitrampa |

La evidencia de la prueba 1 se conserva en `evidencia/` y [REPORTE_prueba1.md](REPORTE_prueba1.md).

## 7. Herramientas MCP usadas e incidencias

**MCP usados correctamente:** `list_roblox_studios`, `get_best_practices` (data y networking), `get_studio_state`, `get_console_output`, `execute_luau` en Edit/Server/Client, `multi_edit`, `save_place`, `start_stop_play`, `screen_capture`, `video_capture`, `user_keyboard_input`, `script_read` y `search_asset`.

- La consulta inicial de DataStore se hizo por MCP en servidor y devolvió el error de publicación; determinó el diseño de `Guardado`.
- `execute_luau` con un `timeout` personalizado devolvió una vez “timeout must be a number…”; la misma llamada sin ese campo funcionó.
- `screen_capture` dejó de mostrar el mundo 3D en las últimas capturas (solo HUD) cuando la vista de Studio no estaba al frente; las capturas finales de evidencia se tomaron antes de ese estado o se extrajeron del video de Studio. No se forzó más la ventana para no interrumpir el escritorio del usuario.
- La entrada global de teclado perdió foco ante otra ventana del escritorio; se cambió a `user_keyboard_input` de Roblox por MCP y se eliminaron las capturas temporales de escritorio. El playtest de evidencia se hizo ya con la entrada oficial de Roblox.
- `video_capture` entrega 30 s; la primera toma tuvo 3 frames perdidos y un destello de colección demasiado brillante. Se redujo el efecto de destello y se regrabó con 1 frame perdido. El clip final recorta solo los 7.73 s útiles con `ffmpeg`.
- `get_console_output` mantiene dos líneas heredadas de BattleMon; no son errores ni del prototipo.

## 8. Tiempo

- **Inicio de la prueba 2:** 13:00:24 (hora local).
- **Sondeo de DataStore y arquitectura:** primeros minutos.
- **Escena, catálogo, scripts y primer playtest:** hasta ~13:16.
- **Ajustes de iluminación/destellos, prueba de guardado y antitrampa:** hasta ~13:24.
- **Grabación definitiva:** 13:28:50–13:29:20 (30 s brutos).
- **Regresión de cojines, fixture 20/20 y medición de economía:** ~13:36.
- **Cierre de evidencia, documentación y push:** ~13:43.

Tiempo total desde el inicio hasta el cierre técnico validado: aproximadamente **36 minutos**. Tiempo total incluyendo documentación, evidencia y publicación en GitHub: aproximadamente **43 minutos**.

## 9. Límites y pendientes de producción

- **DataStore real no probado** por estar el place privado/local; la ruta de código está preparada, pero hay que validarla en una experiencia publicada con API Services/DataStore.
- **Sin guardado entre reinicios en modo simulación**; esto es intencional y está visible en el HUD.
- **Vitrina física de un jugador por servidor:** el primer jugador es el propietario de la vitrina visible. Las colecciones y monedas sí se separan por UserId. Para multijugador real se necesita una vitrina/plot por jugador o renderizado local filtrado por propietario.
- **No se completó manualmente el ascenso al legendario** en la grabación; se verificaron por servidor los 20 ítems, la exhibición y la economía, y la ruta de galletas está construida como plataformas estáticas con saltos calculados. Falta una sesión de QA manual de parkour para pulir dificultad y recogida de libros/galletas altas.
- **Sin intercambio, rarezas evolutivas, cajas, compras, misiones ni audio.** No se avanzó en nada fuera de este alcance.
- El nombre del almacén y la versión de perfil están versionados (`v2`, esquema 2), pero antes de producción conviene añadir migraciones explícitas y bloqueo de sesión.
