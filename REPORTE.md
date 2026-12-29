# SquishyMiniatura — prueba 3: aparición rotativa, tienda y reto diario

**Proyecto:** MiniVerseSquishy · **Fecha:** 29 de diciembre de 2026 (America/Mexico_City)  
**Base:** prueba 2, commit `32c9ec8` · **Estado:** cerrada técnicamente; place privado, sin publicar.  
**Alcance:** aparición rotativa, monedas con tres destinos, reto diario, guardado de los nuevos campos y regresión. Sin intercambio, publicación ni audio.

## Resultado

Se leyeron el concepto completo y las 10 reglas aportados por Dani. Los squishys ya no viven en ubicaciones fijas: el servidor mantiene **12 apariciones activas** elegidas por rareza y zona sobre **35 puntos** de la cocina, y al recoger una programa otra tras la demora de su rareza, cambiando de punto para el mismo squishy. Las monedas ahora tienen tres destinos en una tienda validada por servidor y hay un reto diario rotativo por fecha del servidor.

Playtest real: se completó el reto del día **Caza dulce** recogiendo 5 squishys, se reclamaron **+150 monedas** y se verificó que un segundo reclamo se rechaza. Se compraron **Trampolín mejor**, **Pista de raro** y **Acceso zona alta**; el trampolín lanzó al personaje a más de 17 studs sobre un cojín, la pista mostró flecha hacia el objetivo más raro y el acceso hizo sólidas las galletas. Consola final: **0 errores, 0 avisos** del prototipo.

## 1. Aparición rotativa

### Zonas y puntos (35 únicos)

| Zona | Puntos | Ejemplos |
|---|---:|---|
| Cojines | 5 | Centro flotante de cada cojín de la prueba 1 |
| Libros | 4 | Marcapáginas, frente del libro 2 y dos puntos del libro 3 |
| Galletas | 6 | Uno por cada galleta de la ruta alta |
| Taza | 4 | Centro, izquierda, derecha y frente de la tapa de la taza |
| Escondites | 5 | Detrás del asa, detrás de la vitrina, esquinas y laterales |
| Altas | 6 | Perchas adicionales en la cima del libro más alto (zonas altas) |
| Mesa | 5 | Zonas despejadas de la mesa |

Los datos completos están en [ZonasCocina.luau](src/ZonasCocina.luau). Los puntos `libros` y `altas` comparten el libro 3 como objeto físico, pero son coordenadas distintas con separación suficiente.

### Probabilidades y tiempos

Cada celda vacía hace un sorteo ponderado. Pesos base por rareza:

| Rareza | Peso | Probabilidad | Probabilidad por ítem individual* | Demora al reaparecer | Bonus por repetido |
|---|---:|---:|---:|---:|---:|
| Común | 60 | **60%** | 60% / 10 = **6.00%** | **8 s** | **2 monedas** |
| Raro | 27 | **27%** | 27% / 6 = **4.50%** | **15 s** | **8 monedas** |
| Épico | 10 | **10%** | 10% / 3 = **3.33%** | **25 s** | **30 monedas** |
| Legendario | 3 | **3%** | **3.00%** (un solo ítem) | **45 s** | **150 monedas** |

\*Valores iniciales con todos los ítems y puntos disponibles. Si el ítem ya está activo o su último punto es el único libre, el peso se normaliza entre las opciones válidas. Los ítems de una rareza se eligen de forma uniforme.

Pesos por zona dentro de cada rareza (suman 100):

| Rareza | Cojines | Mesa | Escondites | Libros | Galletas | Taza | Altas |
|---|---:|---:|---:|---:|---:|---:|---:|
| Común | 30 | 25 | 15 | 10 | 10 | 5 | 5 |
| Raro | 8 | 5 | 15 | 20 | 25 | 10 | 17 |
| Épico | — | — | 5 | 22 | 30 | 18 | 25 |
| Legendario | — | — | — | — | — | 25 | 75 |

El legendario **solo** puede aparecer en `altas` (cima del libro más alto) o `taza`, los puntos más difíciles. Los épicos no aparecen en cojines ni mesa.

### Reglas del motor

[Apariciones.luau](src/Apariciones.luau):

1. `Random.new` en servidor; el cliente no participa.
2. Elige rareza por peso entre las que tienen al menos un ítem libre con algún punto permitido.
3. Elige un ítem de esa rareza que no esté ya activo (`activosPorId` impide duplicados simultáneos).
4. Elige un punto libre de una zona con peso para esa rareza. Excluye `ultimoPuntoPorItem[itemId]`: **el mismo squishy nunca repite punto en dos apariciones consecutivas**.
5. `recoger` destruye el modelo y programa `respawnAt = ahora + demoraReaparicion[rarezaRecogida]`. El Heartbeat del servidor lo sustituye por un nuevo sorteo.

**Prueba observada en la primera sesión:** historial de 14 apariciones;
- `pulpito_uva`: secuencia 6 en `cojin_rosa` → secuencia 13 en `alta_libro3_a`.
- `pollito_durazno`: secuencia 12 en `cojin_menta` → secuencia 14 en `galleta_fresa`.
- Ninguno volvió a su punto inmediatamente anterior para el mismo ítem.

**Prueba en video (sesión independiente):** se recogió **Ranita Cielo** en `cojin_lavanda`; el HUD mostró `1/20`, el popup de común y `Rotación: 11/12 activos · 35 puntos · nueva aparición en 7s`. El servidor registró la secuencia 13: **Pulpito Uva en `mesa_izquierda`** (nuevo ítem y nuevo punto) a los 8 s. La captura del video no contiene ese punto porque quedó detrás de la cámara; el historial del servidor sí lo confirma. El clip sí muestra la cuenta atrás y el regreso a 12/12.

### Colección única y repetidos

`owned` sigue teniendo como máximo los 20 IDs del catálogo. Primera recogida: añade a colección/vitrina y actualiza ingreso. Repetición: no toca vitrina ni rareza; suma `bonusRepeticion` a `coins` y el popup dice `¡REPETIDO! HAS GANADO MONEDAS EXTRA`. `stats.recogidas` y `stats.repeticiones` se guardan.

## 2. Tienda: monedas con destino

Datos en [TiendaCatalogo.luau](src/TiendaCatalogo.luau). Los precios se muestran en el HUD; no hay Robux ni compras externas.

| Producto | Precio | Tipo | Efecto real implementado |
|---|---:|---|---|
| **Trampolín mejor** | 40 | Permanente | `SquishyPlatform` mantiene el resorte original. Si el atributo de servidor `TrampolinMejor` es verdadero, 0.15 s después de pisar aplica `AssemblyLinearVelocity.Y = 86` (el salto normal máximo es ~5.39 studs; el impulso puede superar 17 studs). Incrementa `ImpulsosTrampolin`. |
| **Pista de raro** | 20 | Temporal 20 s | El servidor busca la aparición activa con mayor rareza (Legendario > Épico > Raro > Común) y envía al HUD nombre, rareza, posición y segundos restantes. El HUD muestra una flecha que rota hacia el objetivo. Al expirar, `pista=nil`. Si el objetivo se recoge, apunta al siguiente más raro. |
| **Acceso zona alta** | 80 | Permanente | Cambia las seis galletas de `Transparency 0.62, CanCollide=false` (fantasma) a opacas y sólidas; oculta el letrero `ZONA ALTA BLOQUEADA`. Permite usar la ruta de saltos a la taza. |

### Tiempo para ganar cada mejora

| Tasa | Trampolín 40 | Pista 20 | Acceso 80 | Las tres 140 |
|---|---:|---:|---:|---:|
| 5/min (5 comunes) | 8.0 min | 4.0 min | 16.0 min | 28.0 min |
| 27/min (2 comunes + 1 raro + 1 épico) | 1.48 min | 44 s | 2.96 min | **5.19 min** |
| 60/min (intermedio) | 40 s | 20 s | 80 s | 2.33 min |
| 200/min (20/20) | 12 s | 6 s | 24 s | **42 s** |

Los tres destinos cuestan 140 monedas; con la tasa temprana de 27/min se compran dentro de una sesión de 10–15 min, y con la colección completa en 42 s. Los bonus por repetidos y las 150 monedas del reto aceleran la compra.

### Pruebas de compra y uso

- **Compra real con saldo ganado:** tras completar el reto y cobrar 150 monedas, el HUD mostró 165 monedas; `Comprar:FireServer("trampolin_mejor")` descontó 40 (HUD 129, botón `ACTIVO`, texto `✓ Trampolín mejor activado.`). Al subir a un cojín, el personaje quedó a **Y=17.64** con `ImpulsosTrampolin=8`; siguió rebotando hasta 37 impulsos. Es evidencia de que el impulso no es cosmético.
- **Video de compra y uso:** sesión de QA con `LlenarColeccion` por fixture de servidor para partir de 200/min y ahorrar tiempo. El precio cobrado, la lógica de compra y el impulso son los del servidor. El primer clip muestra el antes (botón rosado 40) y el después (`ACTIVO`, `✓ Trampolín mejor activado.`, monedas descontadas). El segundo muestra caminar al cojín y salir despedido varias veces.
- **Pista:** comprada por 20 desde 284–301 monedas en el HUD. El servidor informó objetivo **Sandía Mágica (Raro)** porque era el más raro activo; HUD `PISTA ACTIVA · 19 s`, flecha rotada 140°, panel visible. Pasados 20 s el debug del servidor devolvió `pista=nil`.
- **Acceso:** `Comprar:FireServer("acceso_zona_alta", 0, 999999)` activó `accesoZonaAlta=true`; `GalletaNube_01_Fresa.Galleta.CanCollide=true`, `Transparency=0`, `Desbloqueada=true`, `AvisoZonaAlta.Enabled=false`. El precio real del catálogo (80) se descontó, no el 0 falso.

## 3. Reto diario

Datos en [RetosDiarios.luau](src/RetosDiarios.luau). Fecha del servidor: `os.date("!%Y-%m-%d", os.time())` (UTC). Índice = `(día_del_mes % 3) + 1`.

| Día del mes % 3 | Reto | Tipo | Meta | Premio |
|---|---|---|---:|---:|
| 0 | Rebote total | Pisar 5 cojines distintos | 5 | 150 monedas |
| 1 | Cumbre de café | Alcanzar la tapa de la taza | 1 | 200 monedas |
| 2 | **Caza dulce** | Recoger 5 squishys | 5 | **150 monedas** |

Hoy **29/12/2026**, 29 % 3 = 2 → índice 3 → **Caza dulce**. El estado diario se guarda en `profile.daily` (`dia`, `retoId`, `progreso`, `meta`, `completado`, `premioReclamado`, `pisados`). Al cambiar el día del servidor, el Heartbeat reinicia el reto (comprobado cada 5 s).

- `recolectar`: cada primera recogida o repetido suma 1.
- `pisar_cojines`: `SquishyPlatform` dispara el BindableEvent servidor `CojinPisado`; solo cuenta un nombre de cojín distinto por día.
- `alcanzar_taza`: el servidor comprueba HRP con Y ≥ 24.2 y distancia horizontal ≤ 7.3 studs al centro de la taza.
- Al llegar a la meta se marca `completado=true` y se habilita `RECLAMAR`; no se paga automáticamente. `ReclamarReto` no recibe datos, comprueba completado/no reclamado, paga una vez y guarda.

### Playtest real del reto

En la sesión real se recogieron, con combinación de teclado y `character_navigation` por MCP, **Pulpito Uva (cojín rosa), Pollito Durazno (cojín menta), Ranita Cielo (cojín durazno), Fresita Rosa (mesa) y Osito Cacao (mesa izquierda)**. El HUD pasó de 0/5 a **5/5**, colección **5/20**, tasa **+5/min**, botón verde `RECLAMAR`. Al reclamar: `¡Premio recibido! +150 monedas.`, botón `ENTREGADO`, HUD de ~12 a **163 monedas**. Un segundo reclamo devolvió `premio_ya_reclamado`.

**Límite:** en Studio privado la fecha es la del equipo/servidor local; no hay reinicio persistente ni cambio de día entre sesiones en modo Memoria. Se validó la rotación pura para días 29, 30 y 31 (Caza dulce, Rebote total, Cumbre de café). El reto se evidenció con capturas y estado del servidor; no se grabó video de los 5 agrupados, sí del sistema de aparición y tienda.

## 4. Guardado y regresión

- `Guardado` ahora usa **esquema 3**, almacén `SquishyMiniatura_Perfiles_v3`, clave `User_<UserId>`. Campos: `owned`, `coins`, `upgrades.trampolinMejor`, `upgrades.accesoZonaAlta`, `stats.recogidas`, `stats.repeticiones`, `daily`.
- **DataStore real:** sigue sin poder probarse en este place privado (el error de publicación ya se documentó en la prueba 2). La ruta real está implementada con `pcall` y tres intentos; en Studio privado se usa **Memoria** y el HUD lo declara.
- **Prueba integrada de guardado v3 (sesión de tienda):** guardar → vaciar perfil vivo → cargar dejó **20/20 ítems**, ingreso **200/min**, `upgrades` con trampolín y acceso en `true`, `daily` Caza dulce 0/5 sin reclamar; diferencia de monedas −0.000415 por redondeo. No sobrevive a reiniciar Studio: es simulación de servidor, no persistencia real.
- **Vitrina:** sigue mostrando los 20 únicos por estantes; no se duplica por repetidos.
- **Cojines:** el resorte y la deformación no cambiaron. Sin `TrampolinMejor` siguen igual que la prueba 1/2; con la mejora añaden impulso. Se observaron de nuevo pulsos y rebotes.
- **Consola final:** `LogService` en Server y Client reportó historial=1, errores=0, avisos=0; `get_console_output` solo muestra las dos líneas heredadas de BattleMon.
- **Antitrampa ya existente:** HUD pasivo, sin remoto de premios; la tienda y el reclamo fueron probados con payloads falsos.

## 5. Antitrampa de tienda y reto

| Intento desde Client | Respuesta / estado del servidor |
|---|---|
| `Comprar:FireServer("trampolin_mejor", 0, 999999)` con 0 monedas | Rechazado `monedas_insuficientes`; HUD: `Monedas insuficientes. El servidor rechazó la compra.` Servidor: 0 monedas, ambos upgrades `false`. |
| `Comprar:FireServer("acceso_zona_alta", -500, {...})` con 0 monedas | Rechazado; no se activó acceso. |
| `ReclamarReto:FireServer({completado=true,progreso=5,premio=999999,monedas=999999})` con 0/5 | Rechazado `reto_no_completado`; HUD: `Servidor rechazó el reclamo: reto no completado.` Servidor: 0/5, no completado, no reclamado, 0 monedas. |
| Con saldo: `Comprar:FireServer("pista_raro", 0, 999999, {precio=0, monedas=999999})` | Aceptado como compra legítima, pero **descontó 20**: antes 443.411837 en t=6692.162, después 486.244180 en t=6711.012. Devengo normal 62.833333; delta neto 42.832343 = 62.833333 − **20.00099**. El precio falso fue ignorado. |
| Segundo `ReclamarReto` después de cobrar | Rechazado `premio_ya_reclamado`; monedas no suben 150 de nuevo. |

El cliente solo envía `productoId` en compras y ningún argumento en reclamo. Los precios, monedas, progreso y premio se leen exclusivamente de tablas y perfiles del servidor.

## 6. Evidencia

| Archivo | Contenido |
|---|---|
| [prueba3_rotacion_recoger_y_reaparecer.mp4](evidencia/prueba3/prueba3_rotacion_recoger_y_reaparecer.mp4) | 11.2 s: caminar, recoger Ranita Cielo (1/20), popup, cuenta atrás 11/12 → 7 s y regreso a 12/12. |
| [prueba3_rotacion_recoger_y_reaparecer.gif](evidencia/prueba3/prueba3_rotacion_recoger_y_reaparecer.gif) | Mismo clip en GIF. |
| [prueba3_tienda_comprar_trampolin.mp4](evidencia/prueba3/prueba3_tienda_comprar_trampolin.mp4) | Clip de compra: antes/después del botón y mensaje de activación. |
| [prueba3_trampolin_en_uso.mp4](evidencia/prueba3/prueba3_trampolin_en_uso.mp4) | Clip de uso: el personaje pisa el cojín y sale despedido. |
| [01_rotacion_popup_y_cuenta_atras.jpg](evidencia/prueba3/01_rotacion_popup_y_cuenta_atras.jpg) | Cuadro del video con popup y `Rotación: 11/12 ... nueva aparición en 7s`. |
| [02_reto_completado_5_de_5.jpg](evidencia/prueba3/02_reto_completado_5_de_5.jpg) | HUD real del reto completado, botón RECLAMAR activo, 5/20 y +5/min. |
| [03_pista_activa_y_trampolin.jpg](evidencia/prueba3/03_pista_activa_y_trampolin.jpg) | Pista de Sandía Mágica con flecha, cuenta atrás y Trampolín ACTIVO. |
| [04_inicio_rotativo_12_de_35.jpg](evidencia/prueba3/04_inicio_rotativo_12_de_35.jpg) | Inicio limpio con 12/12 activas, 35 puntos, tienda y reto. |
| [prueba3_rotacion_secuencia.png](evidencia/prueba3/prueba3_rotacion_secuencia.png) · [prueba3_trampolin_secuencia.png](evidencia/prueba3/prueba3_trampolin_secuencia.png) | Hojas de secuencia. |
| [verificacion_prueba3.json](evidencia/prueba3/verificacion_prueba3.json) | Todos los números, pruebas y límites en JSON. |

Videos MP4 sin audio (el lugar no usa audio); el primer clip de tienda se descartó porque los 30 s de grabación se consumieron en espera. Los clips finales se recortaron con `ffmpeg` de capturas de Studio.

## 7. Herramientas e incidencias

- **MCP:** `list_roblox_studios`, `get_best_practices`, `get_console_output`, `execute_luau` (Edit/Server/Client), `multi_edit`, `save_place`, `start_stop_play`, `screen_capture`, `video_capture`, `user_keyboard_input`, `character_navigation`, `user_mouse_input`, `script_read`, `search_asset`.
- Se leyó el concepto completo y las 10 reglas aportados por Dani; el archivo no estaba en el workspace pese a la ruta indicada, así que se tomó el texto pegado por Dani como fuente.
- `HttpService:GetAsync` a `127.0.0.1` es rechazado por Studio (`private/reserved IP addresses are not allowed`); se descartó la recarga local por HTTP y se subieron los fuentes exactos por el MCP oficial usando stdio JSON-RPC (`tools/mcp_stdio_push.py`).
- **Bug corregido:** el primer HUD de prueba 3 no declaraba `pistaKicker`; al comprar la primera pista lanzó `attempt to index nil with 'Text'`. Se declaró la variable, se recargó el LocalScript y el playtest final de server/client terminó con 0 errores/avisos. El clip de tienda se grabó después de esta corrección.
- `user_mouse_input` con clic sobre el botón del trampolín no activó el botón; la compra se realizó mediante `Comprar:FireServer("trampolin_mejor")`, el mismo remoto que dispara el botón. El comportamiento de la tienda es el mismo.
- `video_capture` limita a ~30 s: la primera toma de tienda solo mostró reposo; se regrabó una segunda con la compra y el salto dentro de la ventana. El clip de rotación muestra nueva aparición en `mesa_izquierda` fuera de cámara; se confirma por historial del servidor y HUD.
- El generador de builders `build_prueba2_*` se actualizó para cookies bloqueadas/eventos nuevos. La escena se extendió sin rehacer mesa/taza/libros/cojines.

## 8. Tiempo

- **Inicio de la prueba 3:** 13:44:32 (hora local), incluyendo lectura del concepto.
- **Diseño de datos, motor, tienda, reto, HUD y carga en Studio:** ~13:45–14:04.
- **Sesión real de reto, compras, antitrampa y guardado:** ~14:04–14:18.
- **Grabación de rotación, tienda y trampolín; documentación y commit:** hasta ~14:31.
- **Total aproximado:** **46 minutos**.

## 9. Límites y siguientes pasos

- **DataStore real no probado** por seguir el place privado; la simulación v3 se probó dentro de la misma sesión y no persiste entre reinicios. Para producción: publicar, habilitar API/DataStore, validar dos sesiones reales, session locking/migraciones/RTBF.
- **Fecha del reto diario** es la del servidor local en Studio; no se probó el cruce de medianoche en tiempo real, solo la rotación por función y el reinicio diferido en Heartbeat.
- **La indicación de dependencias entre jugadores:** la vitrina física, la puerta de galletas y la pista muestran estado del primer jugador activo; el prototipo sigue siendo de un jugador por servidor. Antes de multijugador habrá que instanciar vitrinas/plots y efectos por jugador.
- **Parkour completo**: no se completó manualmente la escalada legendaria en esta pasada; las galletas se hicieron sólidas y el salto mejorado permite alturas mayores (17+ studs), pero falta QA de precisión del recorrido a la taza.
- **Evidencia del reto:** se capturó el estado completado y el premio por servidor/HUD; no se grabó video dedicado de la secuencia de 5 recogidas. El video de rotación muestra el mecanismo de recogida; la nueva aparición ocurrió fuera de cámara y se prueba con historial del servidor.
- No se implementó intercambio, mini casa, eventos por horas, Robux ni audio. No se publica nada hasta indicación de Dani.
