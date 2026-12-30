# SquishyMiniatura — prueba 4: publicación privada y DataStore real

**Proyecto:** MiniVerseSquishy (nombre interno del repositorio) · **Fecha:** 29 de diciembre de 2026 (America/Mexico_City)
**Base:** prueba 3, commit `46b6136` · **Estado:** cerrada técnicamente; experiencia publicada con visibilidad **PRIVATE**, sin lanzamiento público.
**Alcance:** publicación privada autorizada, acceso de Studio a APIs, DataStore real, bloqueo de sesión, modo degradado seguro, dos sesiones reales con persistencia y regresión. Sin Robux, intercambio, audio ni publicación pública.

## Resultado

La experiencia quedó creada en la cuenta de Dani como **SquishyMiniatura Dev**, universo **10797046397**, root place **134002430007901**, con visibilidad **PRIVATE** confirmada por Open Cloud. El diálogo de Studio indicó «Solo disponible para ti y tus colaboradores»; no se pulsó «Lanzamiento público» ni se invitó a nadie.

Se activó el acceso de Studio a los servicios API y se reemplazó la simulación por **DataStore real** en el almacén `SquishyMiniatura_Perfiles_v3`, clave `User_<UserId>`, esquema 3. Se endureció el guardado con un candado atómico por usuario, renovación periódica, guardado al salir y modo degradado que nunca escribe un perfil vacío.

**Prueba principal:** una sesión real en Studio cargó un perfil nuevo (0/20). El personaje recolectó 5 squishys, el reto **Caza dulce** llegó a 5/5, se reclamaron **+150 monedas**, se compraron **Trampolín mejor**, **Acceso zona alta** y una **Pista de raro** temporal, y se salió. Un Play nuevo cargó el mismo perfil con **5/20**, **37.338335 monedas**, ambos upgrades permanentes, el reto **5/5 ya reclamado** y la pista temporal ausente. El autosave incrementó el contador de guardados sin salir y el bloqueo rechazó a una segunda instancia de guardado.

> **Avance adicional observado:** tras la segunda sesión, el perfil siguió jugando y recolectando mientras el Play estaba abierto. La comprobación extra cargó 6/20 guardados y luego el personaje local llegó a **13/20** con **408.072 monedas** en DataStore. No envié entradas de movimiento en esa tanda; el servidor solo mostraba al jugador local. Se registra como avance real adicional del mismo perfil, no como parte del conteo controlado.

## 1. Publicación privada y marca neutral

| Dato | Valor |
|---|---|
| Nombre visible | **SquishyMiniatura Dev** |
| Universo | **10797046397** |
| Root place | **134002430007901** |
| Propietario | Cuenta de Dani |
| Visibilidad | **PRIVATE** |
| Creada | `2026-12-29T21:09:33.277Z` |
| Dispositivos | Desktop, móvil y tablet habilitados; consola no |
| Consulta pública de games | Devolvió `id=0`, `[TITLE UNAVAILABLE]`, `isContentRestricted=true`; no expone ficha ni datos del juego privado |

La consulta autenticada `GET /cloud/v2/universes/10797046397` respondió **200** con `"visibility":"PRIVATE"`. El lugar interno de Studio conserva el nombre genérico `Lugar de Daniel_CB096: 12292026_1`; el nombre de experiencia, que es el visible, sí es el autorizado.

### Qué hizo el agente y qué necesitó a Dani

| Paso | Responsable |
|---|---|
| Reemplazar «MINIVERSE SQUISHY» en el HUD por **SQUISHY MINIATURA** y el letrero por **VITRINA · SQUISHYMINIATURA** | Agente |
| Archivo → Publicar como → crear experiencia nueva | Agente desde Studio |
| Escribir el nombre provisional ya autorizado y avanzar en los dos pasos del asistente | Agente desde Studio |
| Esperar la subida y cerrar el diálogo de audiencia sin invitar ni hacer público | Agente desde Studio |
| Verificar visibilidad con Open Cloud y la API pública | Agente por MCP |
| Archivo → Configuración de experiencia → Seguridad → activar acceso de Studio a los servicios API → Guardar | Agente desde Studio |
| Subir los scripts endurecidos y guardar la place en la nube | Agente por MCP y Studio UI |
| Decisión adicional durante el flujo | **Ninguna** |

La sesión de Studio ya estaba iniciada con la cuenta correcta. No apareció captcha, 2FA, solicitud de nombre adicional ni permisos; no fue necesario pedir intervención a Dani. `MiniVerseSquishy` permanece solo como nombre interno del repositorio/documentación y no aparece en la experiencia.

### Enlaces entregados para entrar desde el celular

- Página/arranque: https://www.roblox.com/games/start?placeId=134002430007901
- Ficha: https://www.roblox.com/games/134002430007901
- App de Roblox: `roblox://experiences/start?placeId=134002430007901`

Solo funcionan con la cuenta de Dani o colaboradores autorizados. La versión en la nube de la place llegó a **v5** con el código endurecido.

## 2. DataStore real

El primer Play en la place publicada devolvió `502: API Services rejected request with error. Error code: 7 Reason: Studio access to APIs is not allowed.` Al activar **Seguridad → Activar el acceso de Studio a los servicios API** y guardar, el Play siguiente cargó `modo=DataStore`, `estado=listo`, `persisteEntreReinicios=true`. El HUD cambió de la etiqueta ámbar de simulación a verde **«● Guardado: DataStore activo»**.

| Parámetro | Valor |
|---|---|
| Servicio | `DataStoreService` |
| Almacén | `SquishyMiniatura_Perfiles_v3` |
| Clave de perfil | `User_<UserId>` |
| Clave de candado | `User_<UserId>:lock` |
| Versión de esquema | 3 |
| Campos | `owned`, `coins`, `upgrades.trampolinMejor`, `upgrades.accesoZonaAlta`, `stats.recogidas`, `stats.repeticiones`, `daily` y `updatedAt` |

La simulación en memoria se conserva únicamente como recurso de desarrollo si `GetDataStore` no está disponible en un place local; en la experiencia publicada con API activa la ruta es DataStore. Un fallo de lectura ya no activa la memoria simulada: abre una sesión temporal degradada y bloquea la escritura.

## 3. Guardado seguro para producción mínima

Archivos: [Guardado.luau](src/Guardado.luau) · [Coleccion.server.luau](src/Coleccion.server.luau) · [HUD.client.luau](src/HUD.client.luau).

### Bloqueo de sesión

- Antes de leer, cada servidor adquiere `User_<UserId>:lock` con **`UpdateAsync`** atómico. El valor guarda un `owner` único (JobId y reloj de alta resolución) y `expiresAt`.
- Si existe un propietario vigente distinto, el segundo servidor **no lee ni escribe el perfil**: devuelve `sesion_abierta_en_otro_servidor`.
- TTL de **60 s**, renovado por el Heartbeat cada **20 s**. Si la renovación falla o el propietario cambió, la sesión pasa a degradada y deja de guardar.
- `Guardar` comprueba que la instancia posea el candado; sin él devuelve `sin_bloqueo_de_sesion` y no llama a `SetAsync`.
- La salida normal libera el candado (`owner=""`, `expiresAt=0`). Si un servidor muere sin liberarlo, otro puede entrar al caducar el TTL.

**Prueba real durante la sesión 1:** una segunda instancia de `Guardado` intentó cargar al mismo usuario y obtuvo `exito=false`, `motivo=sesion_abierta_en_otro_servidor`, `perfil=nil`. Su `Guardar` con un perfil nuevo devolvió `exito=false`, `motivo=sin_bloqueo_de_sesion`. La sesión original continuó intacta y las sesiones siguientes cargaron el perfil real, lo que confirma también la liberación del candado.

### Cuándo se guarda

| Momento | Comportamiento |
|---|---|
| Cada recogida, compra o reclamo | Programa guardado inmediato; las escrituras concurrentes se serializan con `saving`/`needsSave` |
| Autosave | Cada **60 s** por sesión lista |
| Salida del jugador | `Players.PlayerRemoving` guarda antes de liberar el candado |
| Cierre del servidor | `game:BindToClose` guarda y libera cada sesión |
| Sesión degradada | Nunca guarda; salir o cerrar el servidor tampoco escribe |

### Si DataStore falla o el perfil está bloqueado

1. `Cargar` intenta el candado y hasta tres lecturas. Si no puede, devuelve error; **no crea ni guarda un perfil vacío**.
2. `iniciarSesion` abre una sesión **temporal jugable** con perfil nuevo, ingreso 0, sin mejoras, reto reiniciado y `degradado=true`.
3. El HUD muestra **«! Guardado temporal: DataStore no disponible»**. `programarGuardado` retorna sin escribir, y salida/cierre omiten la escritura.
4. Si una escritura falla sin degradar el bloqueo, el HUD muestra **«! Sin guardar: reintentando DataStore»** y el siguiente autosave o mutación vuelve a intentarlo.

### Prueba controlada del modo degradado

Con Studio en Edit se colocó temporalmente un candado ajeno en `User_<UserId>:lock` y se abrió Play. La sesión devolvió `origen=temporal_sin_guardado`, `motivo=sesion_abierta_en_otro_servidor`; el HUD mostró **«! Guardado temporal: DataStore no disponible»**. Se envió `W` por MCP y el juego siguió jugable: el personaje recolectó squishys y el HUD temporal llegó a **3/20**, reto temporal **3/5**, sin ningún guardado (`guardados=0`).

Después de detener la sesión degradada, una **lectura directa con `GetAsync`** confirmó que el perfil real seguía exactamente en **13/20**, **408.072 monedas**, stats **19 recogidas / 6 repeticiones**, ambos upgrades en `true`, reto Caza dulce **5/5 reclamado**. El candado de prueba se retiró de forma condicional y la lectura final dio `owner=""`, `expiresAt=0`.

**Límite de esta validación:** se probó el camino de candado ajeno, no un fallo de red espontáneo de `GetAsync`; el reintento de escritura ante un `SetAsync` fallido está implementado pero no se forzó un fallo real de escritura.

## 4. Dos sesiones reales con progreso persistente

Ambas sesiones controladas se ejecutaron en **Studio Play sobre la experiencia privada publicada**, con la cuenta de Dani y DataStore real. No se usaron fixtures `LlenarColeccion` ni perfiles de memoria.

| Momento | Colección | Monedas exactas | Ingreso | Upgrades permanentes | Reto Caza dulce | Pista temporal |
|---|---:|---:|---:|---|---|---|
| Inicio sesión 1 (perfil nuevo) | 0/20 | 0.000000 | 0/min | ambos `false` | 0/5, sin reclamar | no |
| Sesión 1, sondeo final antes de salir | 5/20 | 32.089397 | +9/min | ambos `true` | 5/5, reclamado | expiró |
| **Guardado de sesión 1 y carga de sesión 2** | **5/20** | **37.338335** | **+9/min** | **ambos `true`** | **5/5, reclamado** | **no reaparece** |
| Guardado al salir de sesión 2, leído en la comprobación posterior | 6/20 | 53.371973 | +10/min | ambos `true` | 5/5, reclamado | no |
| Cierre de la comprobación extra (lectura directa de DataStore) | 13/20 | 408.072000 | +181/min | ambos `true` | 5/5, reclamado | no |

La diferencia de **5.248938 monedas** entre el sondeo final de la sesión 1 y lo que cargó la sesión 2 es exactamente el devengo normal de +9/min durante los segundos que la sesión siguió abierta antes de salir y guardar. No hubo bonificaciones ni monedas offline.

### Sesión 1

- **Recogidas reales:** `cerdito_vainilla`, `dino_menta`, `gatito_limon`, `pulpito_uva`, `ranita_cielo` (4 comunes + 1 raro). Stats: 5 recogidas, 0 repeticiones; ingreso resultante **+9/min**.
- **Reto:** `Caza dulce`, día `2026-12-29`, progreso **5/5**, `completado=true`. `ReclamarReto:FireServer()` pagó **+150** una vez; botón **ENTREGADO** y estado `premioReclamado=true`.
- **Compras:** Trampolín mejor **−40** permanente, Acceso zona alta **−80** permanente, Pista de raro **−20** temporal. Total gastado **140**; ambos permanentes quedaron `ACTIVO`.
- **Pista temporal:** el HUD mostró `PISTA ACTIVA · 12 s` con objetivo **Rey Mantequilla · Legendario**, botón `RENOVAR`; luego expiró y el servidor devolvió `pista=nil`. No reapareció en la sesión 2.
- **Estado del guardado:** `bloqueosActivos=1`, TTL 60 s, renovación 20 s, `guardados=14`, `cargas=1`, `escrituraBloqueada=false`, `ultimoError=nil`.

### Sesión 2

- Cargó `modo=DataStore`, `estado=listo`, `persiste=true`, **cargas=1**, **bloqueosActivos=1**.
- Restauró los **5 IDs exactos**, **37.338335 monedas**, ingreso **+9/min**, stats **5/0**, `trampolinMejor=true`, `accesoZonaAlta=true` y el reto `caza_dulce` con **5/5**, `completado=true`, `premioReclamado=true`. `pista=nil`.
- **Autosave periódico:** sin salir ni comprar, el contador de guardados pasó de **0 a 1** y el sondeo mostró **46.560466 monedas** manteniendo +9/min y el resto del perfil.
- **Avance extra:** la sesión siguiente cargó **6/20** con `osito_cacao`, **53.371973 monedas**, +10/min y stats 6/0, ya guardados al salir de la sesión 2.

### Antitrampa y regresión en la sesión 2

- `ReclamarReto:FireServer({completado=true, premio=999999})` estando ya reclamado no pagó de nuevo.
- `Comprar:FireServer("producto_falso", -999999, 1)` no activó producto ni descontó monedas.
- `Comprar:FireServer("acceso_zona_alta", 0, 0)` estando ya poseído no alteró upgrades ni saldo.
- Las monedas solo subieron por el devengo normal; el servidor mantuvo 5/20 y los valores del perfil.
- La aparición rotativa siguió activa (12/12 en HUD, 35 puntos), la tienda y el reto funcionaron con servidor autoritativo y no se añadieron Robux ni intercambio.

### Comprobación extra y avance no controlado

La tercera apertura de Play se hizo solo para comprobar el guardado de salida de la sesión 2 y ya cargó **6/20 y 53.371973 monedas**. Durante esa estancia el personaje local continuó moviéndose, rebotando en cojines y recolectando sin que este agente enviara teclado, mouse ni `character_navigation` en esa tanda. El servidor listaba **un solo jugador local**. No se determinó si fue interacción humana en el escritorio remoto o algún control residual.

El perfil llegó a **13/20**, ingreso **+181/min**, stats **19/6**, incluyendo los 6 comunes, 3 raros, 3 épicos y el legendario **Rey Mantequilla**. El último sondeo en sesión fue **386.232089 monedas**, **16 guardados** y `ultimoError=nil`; al detener el Play, la lectura directa de DataStore devolvió **408.072000 monedas**, **13 IDs**, ambos upgrades y el reto reclamado. Se documenta como evidencia adicional del guardado real y de la jugabilidad, no como parte del conteo controlado de dos sesiones.

## 5. Consola

| Sesión | Resultado |
|---|---|
| Sesión 1 | **0 errores y 0 avisos de scripts del juego**. `get_console_output` mostró solo las dos líneas heredadas `[BattleMon] connector listo`. El sondeo final de `LogService` registró además **1 error `AssistantCommand`** causado por un comando de diagnóstico mío y **1 aviso del servicio** por cola de solicitudes de DataStore durante el sondeo. Se documentan aquí sin ocultarlos; no son fallos del prototipo. |
| Sesión 2 | `LogService` en **Server** y **Client**: historial=1, **errores=0, avisos=0**; la única línea es `[BattleMon] connector listo`. `get_console_output` mostró solo BattleMon. |

BattleMon es un plugin preexistente de Studio y no forma parte del prototipo. No se registraron errores de los scripts `Guardado`, `Coleccion`, `HUD` ni de los sistemas de la prueba 3.

## 6. Evidencia

| Archivo | Contenido |
|---|---|
| [01_experiencia_privada_publicada.png](evidencia/prueba4/01_experiencia_privada_publicada.png) | Diálogo de Studio: «SquishyMiniatura Dev está listo… Solo disponible para ti y tus colaboradores». Recorte sin overlays personales. |
| [02_configuracion_api_studio.png](evidencia/prueba4/02_configuracion_api_studio.png) | Configuración de experiencia → Seguridad con «Activar el acceso de Studio a los servicios API» activado, antes de Guardar. |
| [03_sesion1_reto_completado_data_store.jpg](evidencia/prueba4/03_sesion1_reto_completado_data_store.jpg) | Sesión 1: **5/20**, +9/min, **Caza dulce 5/5** con botón RECLAMAR, DataStore activo. |
| [04_sesion1_progreso_mejoras_entregado.jpg](evidencia/prueba4/04_sesion1_progreso_mejoras_entregado.jpg) | Sesión 1: botón **ENTREGADO**, **Trampolín ACTIVO**, **Acceso zona alta ACTIVO**, **Pista activa 12 s** hacia Rey Mantequilla, 5/20, DataStore activo. |
| [05_sesion2_progreso_restaurado.jpg](evidencia/prueba4/05_sesion2_progreso_restaurado.jpg) | Sesión 2 nueva: **5/20**, **37 monedas**, +9/min, ambos upgrades ACTIVO, reto **5/5 ENTREGADO**, DataStore activo y sin pista temporal. |
| [06_sesion_extra_13_de_20.jpg](evidencia/prueba4/06_sesion_extra_13_de_20.jpg) | Avance adicional real: **13/20**, 317 monedas, +181/min, DataStore activo, upgrades activos, rarezas épica y legendaria completas. |
| [07_modo_degradado_jugable_sin_guardado.jpg](evidencia/prueba4/07_modo_degradado_jugable_sin_guardado.jpg) | Prueba de candado ajeno: HUD **«! Guardado temporal: DataStore no disponible»** con sesión temporal jugable y colección temporal. |
| [verificacion_prueba4.json](evidencia/prueba4/verificacion_prueba4.json) | Números antes/después, IDs, visibilidad, motivo de cada prueba, consola, límites y lecturas directas de DataStore. |

Las capturas de escritorio se recortaron para excluir la barra de tareas y el overlay personal de soporte remoto. No se incluyen correos, cookies ni tokens.

## 7. Archivos modificados y límites

- **Nuevos en la prueba:** `tools/mcp_stdio_set.py` (reemplazo de `Source` por MCP oficial para los tres scripts), `evidencia/prueba4/` y este reporte. El reporte de la prueba 3 se conserva como [REPORTE_prueba3.md](REPORTE_prueba3.md).
- **Modificados:** `src/Guardado.luau` (candad, lectura segura, diagnóstico), `src/Coleccion.server.luau` (sesión degradada, guardado condicionado, renovación), `src/HUD.client.luau` (mensajes de estado y marca neutra), `tools/build_prueba2_entorno.luau` (letrero de documentación) y `SquishyMiniatura.rbxl` (copia local descargada de la place en la nube con el código endurecido).
- **No se tocaron** los datos de catálogo, puntos de aparición, precios ni reglas de rarezas de la prueba 3. La regresión es la misma economía más el guardado nuevo.

### Límites a tener presentes

1. **No se confirmó una partida separada desde el celular.** Se entregaron los enlaces, pero la evidencia de persistencia controlada es Studio Play contra la experiencia privada real. El avance adicional observado no permite saber quién o qué lo produjo; solo que ese mismo perfil real se guardó.
2. **El modo degradado** se validó con un propietario de candado ajeno real y el HUD correspondiente; no con un fallo de red espontáneo. El fallo de `SetAsync` con reintento y su aviso están implementados, no se forzó un error de escritura real.
3. **Un jugador por servidor:** la vitrina física, las galletas y la pista mantienen ese supuesto de diseño. El candado es por `UserId` y el `Guardado` usa un estado de bloqueo global por instancia de servidor, suficiente para el alcance actual de un jugador.
4. **Protección por TTL:** si un servidor muere de forma abrupta, el perfil queda protegido hasta que caduque el candado (60 s desde la última renovación). No hay reclamo administrativo fuera de banda.
5. **Monedas y reloj:** el autosave congela el saldo al momento de guardar; el tiempo entre el último autosave y la salida lo persiste el guardado de `PlayerRemoving`. El reto usa la fecha UTC del servidor; no se probó cruzar medianoche en tiempo real.
6. **Consola:** hubo 1 error de `AssistantCommand` y 1 aviso de cola de DataStore en la sesión 1 causados por mis propias consultas. Los scripts del juego no emitieron errores ni avisos en ninguna de las sesiones controladas.

## 8. Tiempo y estado final

- Inicio de la rama y trabajo de la prueba 4: **15:06:03**; cierre verificado en el remoto: **15:45:33**.
- Publicación privada verificada: **15:09:40** aproximadamente.
- DataStore real activado y primera carga: antes de **15:26**.
- Endurecimiento subido a la nube y guardado v5: **15:29**.
- Sesión 1: **15:29–15:33**. Sesión 2: **15:33–15:35**. Comprobación extra: **15:36–15:39**. Prueba degradada: **15:40–15:42**. Documentación y commit: **15:42–cierre**.
- **Tiempo total:** **39.5 minutos** (unos **40 minutos** redondeados).
- La experiencia permanece **privada**. No se activó ningún intercambio ni compra con Robux. Se espera indicación de Dani antes de cualquier publicación pública o nueva fase.
