# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 4 publica la experiencia en **privado** y sustituye la simulación por **DataStore real**, con guardado seguro y prueba de dos sesiones. La marca visible de la experiencia es **SquishyMiniatura**; MiniVerseSquishy queda solo como nombre interno del repositorio.

![Sesión 2: progreso restaurado desde DataStore real](evidencia/prueba4/05_sesion2_progreso_restaurado.jpg)

## Estado actual: prueba 4 cerrada

**Experiencia publicada en PRIVADO. Nada público sin indicación de Dani.**
**SquishyMiniatura Dev** · universo **10797046397** · root place **134002430007901** · visibilidad Open Cloud **PRIVATE**. Solo la cuenta de Dani y colaboradores autorizados pueden entrar; no aparece en búsqueda pública.

- Página de arranque: https://www.roblox.com/games/start?placeId=134002430007901
- App de Roblox: `roblox://experiences/start?placeId=134002430007901`

| Sistema | Resultado en la prueba 4 |
|---|---|
| Publicación | Creada desde Studio con el nombre provisional autorizado **SquishyMiniatura Dev**; sin invitaciones ni lanzamiento público |
| Marca neutral | HUD **SQUISHY MINIATURA**; letrero **VITRINA · SQUISHYMINIATURA** |
| Acceso de Studio a APIs | Activado en Configuración de experiencia → Seguridad; el HUD muestra **«● Guardado: DataStore activo»** |
| DataStore real | Almacén `SquishyMiniatura_Perfiles_v3`, clave `User_<UserId>`, esquema 3, servidor autoritativo |
| Candado de sesión | `UpdateAsync` atómico sobre `User_<UserId>:lock`; TTL **60 s**, renovación cada **20 s**; impide cargar/escribir desde otra instancia |
| Guardado | Inmediato en compras/recogidas/reclamos, autosave cada **60 s**, `PlayerRemoving` al salir y `BindToClose` al cerrar |
| Si DataStore falla o está bloqueado | Sesión temporal jugable, HUD **«! Guardado temporal: DataStore no disponible»**, nunca guarda ni sobrescribe el perfil real |
| Prueba de dos sesiones | Sesión 1 guardó **5/20**, **37.338335 monedas**, ambos upgrades permanentes y reto **5/5 reclamado**; la sesión 2 nueva los restauró |
| Avance adicional real | Tras la sesión 2 el mismo perfil llegó a **13/20**, **408.072 monedas**, con el legendario Rey Mantequilla; lectura directa de DataStore lo confirmó |
| Regresión | Rotación de 12/12 apariciones sobre 35 puntos, tienda, reto y antitrampa siguen funcionando; sin Robux ni intercambio |

### Evidencia de la prueba 4

- [Experiencia creada en privado: diálogo de Studio](evidencia/prueba4/01_experiencia_privada_publicada.png)
- [Acceso de Studio a los servicios API activado](evidencia/prueba4/02_configuracion_api_studio.png)
- [Sesión 1: reto Caza dulce 5/5 listo para reclamar](evidencia/prueba4/03_sesion1_reto_completado_data_store.jpg)
- [Sesión 1: premio entregado, ambos upgrades activos y pista temporal](evidencia/prueba4/04_sesion1_progreso_mejoras_entregado.jpg)
- [Sesión 2: colección, monedas, mejoras y reto restaurados](evidencia/prueba4/05_sesion2_progreso_restaurado.jpg)
- [Avance adicional: 13/20 y DataStore activo](evidencia/prueba4/06_sesion_extra_13_de_20.jpg)
- [Modo degradado: HUD avisa y el juego sigue jugable sin escribir](evidencia/prueba4/07_modo_degradado_jugable_sin_guardado.jpg)
- [Verificación estructurada, números y límites](evidencia/prueba4/verificacion_prueba4.json) · [Reporte técnico](REPORTE.md)

## Guardado real y seguridad mínima

- [Guardado.luau](src/Guardado.luau) usa **DataStore real** en la experiencia publicada. La memoria simulada queda solo para lugares locales sin DataStore; en un fallo de lectura real no se crea ni escribe un perfil vacío.
- Antes de cargar adquiere un candado con propietario único y TTL. Si otro servidor lo posee, devuelve `sesion_abierta_en_otro_servidor`. `Guardar` exige poseer el candado; sin él devuelve `sin_bloqueo_de_sesion`.
- [Coleccion.server.luau](src/Coleccion.server.luau) crea una sesión temporal si falla la carga o el bloqueo, con perfil propio, sin mejoras y sin escrituras. El Heartbeat renueva el candado y degrada la sesión si se pierde.
- [HUD.client.luau](src/HUD.client.luau) informa el estado: verde **DataStore activo**, ámbar de simulación local, rojo **Guardado temporal** o **Sin guardar: reintentando DataStore**.

### Números antes y después

| Momento | Colección | Monedas exactas | Upgrades permanentes | Reto |
|---|---:|---:|---|---|
| Inicio sesión 1 | 0/20 | 0.000000 | ambos `false` | 0/5, sin reclamar |
| Sesión 1 antes de salir | 5/20 | 32.089397 | ambos `true` | 5/5 reclamado |
| **Sesión 2 al cargar** | **5/20** | **37.338335** | **ambos `true`** | **5/5 reclamado** |
| Salida de sesión 2 leída después | 6/20 | 53.371973 | ambos `true` | 5/5 reclamado |
| Cierre del avance adicional | 13/20 | 408.072000 | ambos `true` | 5/5 reclamado |

La diferencia de la sesión 1 a la 2 es el devengo normal de +9/min durante los segundos finales antes de salir. La pista de raro comprada por 20 monedas fue temporal y no reapareció en la sesión 2.

### Prueba del modo degradado

Con un candado ajeno real en DataStore se abrió Play: el HUD mostró **«! Guardado temporal: DataStore no disponible»**, el personaje pudo jugar y llegó a **3/20** temporales con **0 guardados**, mientras la lectura directa del perfil real permaneció en **13/20 y 408.072 monedas**. El candado de prueba se retiró al terminar. No se forzó un fallo de red espontáneo ni un `SetAsync` fallido; el reintento de escritura y su aviso están implementados.

## Sistemas de la prueba 3 que siguen activos

| Sistema | Regla vigente |
|---|---|
| Apariciones | **35 puntos** en 7 zonas, **12** apariciones activas, sin duplicar un squishy; nunca repite el último punto del mismo ítem |
| Rarezas y tiempos | Común 60% / raro 27% / épico 10% / legendario 3%; reaparición 8 / 15 / 25 / 45 s; bonus por repetido 2 / 8 / 30 / 150 monedas |
| Trampolín mejor | 40 monedas, permanente; impulso vertical de 86 studs/s al pisar un cojín |
| Pista de raro | 20 monedas, 20 s; flecha en HUD hacia la aparición más rara activa |
| Acceso zona alta | 80 monedas, permanente; vuelve sólidas las seis galletas de la ruta a la taza |
| Reto diario | Fecha UTC del servidor; hoy **Caza dulce**, recoger 5, premio 150 monedas; pago único y validado por servidor |

Detalle completo de probabilidades, precios, retos y evidencia de la fase: [REPORTE_prueba3.md](REPORTE_prueba3.md). El catálogo, los puntos, la tienda y las reglas no cambiaron en la prueba 4.

## Archivos principales

| Archivo | Papel |
|---|---|
| [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) | Place local actualizado con la copia descargada de la versión en nube v5 |
| [Guardado.luau](src/Guardado.luau) | DataStore, candado atómico, lectura segura y diagnóstico |
| [Coleccion.server.luau](src/Coleccion.server.luau) | Servidor autoritativo, sesión degradada, autosave y salida |
| [HUD.client.luau](src/HUD.client.luau) | HUD de colección, tienda, reto, pista y estado de guardado |
| [Apariciones.luau](src/Apariciones.luau) · [ZonasCocina.luau](src/ZonasCocina.luau) | Motor rotativo y datos de los 35 puntos |
| [TiendaCatalogo.luau](src/TiendaCatalogo.luau) · [RetosDiarios.luau](src/RetosDiarios.luau) | Productos, precios, retos y rotación diaria |
| [mcp_stdio_set.py](tools/mcp_stdio_set.py) | Reemplazo de `Source` de scripts existentes por MCP oficial para esta prueba |
| [evidencia/prueba4/](evidencia/prueba4/) | Capturas limpias y verificación JSON de la prueba 4 |

## Pruebas y evidencia anteriores

- [Prueba 4 — reporte actual](REPORTE.md)
- [Prueba 3 — rotación, tienda y reto diario](REPORTE_prueba3.md)
- [Prueba 2 — catálogo, vitrina, monedas y guardado](REPORTE_prueba2.md)
- [Prueba 1 — prototipo y primera evidencia MCP](REPORTE_prueba1.md)

Sin audio, assets externos, Robux ni intercambio. Todo el arte es geometría y UI propias con primitivas y colores propios. La experiencia permanece privada hasta indicación expresa de Dani.
