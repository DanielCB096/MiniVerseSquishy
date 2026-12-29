# MiniVerseSquishy

Prototipo **Squishy + Miniatura** en Roblox Studio. La prueba 3 añade aparición rotativa de los 20 squishys, tienda con tres destinos para las monedas y reto diario, sobre la vitrina y la economía de la prueba 2.

![Aviso de squishy y cuenta atrás de la siguiente aparición](evidencia/prueba3/01_rotacion_popup_y_cuenta_atras.jpg)

## Estado actual: prueba 3

**Place privado, sin publicar.** Lee el concepto y las 10 reglas de Dani; esta iteración implementa la fase de reto diario y ataca directamente los dos riesgos señalados: colección agotable por ubicaciones fijas y monedas sin destino.

| Sistema | Resultado |
|---|---|
| Puntos de aparición | **35** únicos en 7 zonas: 5 cojines, 4 libros, 6 galletas, 4 taza, 5 escondites, 6 altas (cima del libro 3) y 5 mesa |
| Apariciones simultáneas | **12** celdas activas, nunca dos veces el mismo squishy a la vez |
| Rarezas por sorteo | **60% común, 27% raro, 10% épico, 3% legendario** (pesos base; se normalizan si una opción no está disponible) |
| Reaparición | Común **8 s**, raro **15 s**, épico **25 s**, legendario **45 s** |
| Repetición | No duplica vitrina; paga bonus de **2 / 8 / 30 / 150 monedas** según rareza |
| Trampolín mejor | **40 monedas**, permanente; impulso vertical de 86 studs/s al pisar un cojín |
| Pista de raro | **20 monedas**, 20 s; flecha en HUD + objetivo más raro activo |
| Acceso zona alta | **80 monedas**, permanente; convierte las galletas fantasma en plataformas sólidas |
| Reto diario | Según fecha del servidor UTC; hoy 2026-12-29: **Caza dulce**, recoger 5 squishys, premio **150 monedas** |
| Guardado | DataStore v3 real implementado; en Studio privado sigue en **Memoria simulada de sesión** y se informa en el HUD |

## Evidencia de la prueba 3

- [Rotación: recoger y ver la cuenta atrás de reaparición — MP4](evidencia/prueba3/prueba3_rotacion_recoger_y_reaparecer.mp4) · [GIF](evidencia/prueba3/prueba3_rotacion_recoger_y_reaparecer.gif)
- [Comprar Trampolín mejor — MP4](evidencia/prueba3/prueba3_tienda_comprar_trampolin.mp4)
- [Trampolín en uso: salto alto en cojín — MP4](evidencia/prueba3/prueba3_trampolin_en_uso.mp4) · [Secuencia del salto](evidencia/prueba3/prueba3_trampolin_secuencia.png)
- [Reto diario completado 5/5 y listo para reclamar](evidencia/prueba3/02_reto_completado_5_de_5.jpg)
- [Pista activa apuntando a Sandía Mágica + Trampolín activo](evidencia/prueba3/03_pista_activa_y_trampolin.jpg)
- [Inicio limpio: 12 apariciones sobre 35 puntos y HUD de tienda/reto](evidencia/prueba3/04_inicio_rotativo_12_de_35.jpg)
- [Verificación estructurada de la prueba 3](evidencia/prueba3/verificacion_prueba3.json) · [Reporte técnico](REPORTE.md)

> El clip de rotación muestra la recogida dentro del juego, el aviso de rareza, la cuenta atrás y la vuelta a 12/12. El servidor reapareció a **Pulpito Uva** en `mesa_izquierda` tras 8 s (el punto quedó fuera del encuadre). El clip de tienda usa saldo acelerado con el fixture de servidor `LlenarColeccion` para poder grabar la compra; el cobro y el impulso fueron los reales del servidor. El reto se completó en una sesión real aparte y se evidencia con capturas y estado del servidor.

## Cómo funciona ahora

### 1. Aparición rotativa data-driven

- [ZonasCocina.luau](src/ZonasCocina.luau) contiene 35 puntos, pesos por rareza, pesos por zona, demoras y bonus. El legendario solo puede caer en `altas` (75%) o `taza` (25%).
- [Apariciones.luau](src/Apariciones.luau) es el motor reutilizable: elige rareza por peso, luego un ítem no activo de esa rareza y luego un punto libre de una zona permitida. Excluye `ultimoPuntoPorItem[itemId]` para que el mismo squishy nunca repita lugar en dos apariciones consecutivas.
- `CatalogoSquishys` es la fuente de los 20 registros; cada uno incluye `zona = "cocina"`.
- El servidor crea 12 clones desde `ServerStorage.SquishyMiniaturaPlantillas` al iniciar y cada 8/15/25/45 s según lo recogido. El cliente no conoce ni decide sorteos.

### 2. Tienda con destino (monedas del juego)

| Producto | Precio | Tipo | Efecto |
|---|---:|---|---|
| Trampolín mejor | 40 | Permanente | El cojín sigue hundiéndose y rebotando igual; además, al pisarlo lanza al personaje con velocidad vertical 86 studs/s. |
| Pista de raro | 20 | Consumible 20 s | Flecha en HUD que apunta al squishy de mayor rareza presente (Legendario > Épico > Raro > Común), con nombre, rareza y cuenta atrás. |
| Acceso zona alta | 80 | Permanente | Las seis galletas dejan de ser fantasmas y se vuelven sólidas; desaparece el letrero de bloqueo. |

**Tiempos para ganar cada mejora** (sin contar bonus por repeticiones):

| Tasa de ingreso | Trampolín 40 | Pista 20 | Acceso 80 | Las tres 140 |
|---|---:|---:|---:|---:|
| 5/min (inicio con 5 comunes) | 8.0 min | 4.0 min | 16.0 min | 28.0 min |
| 27/min (2 comunes + 1 raro + 1 épico) | 1.48 min | 44 s | 2.96 min | 5.19 min |
| 60/min (ejemplo intermedio) | 40 s | 20 s | 80 s | 2.33 min |
| 200/min (catálogo 20/20) | 12 s | 6 s | 24 s | 42 s |

Los tres destinos juntos cuestan **140 monedas**: alcanzables en una sesión de 10–15 min desde una tasa temprana de 27/min (≈5.2 min) y en 42 s con la colección completa. El reto diario aporta 150 monedas extra.

Todos los precios y efectos viven en [TiendaCatalogo.luau](src/TiendaCatalogo.luau) y [Coleccion.server.luau](src/Coleccion.server.luau). `Comprar` solo recibe el ID; el servidor ignora precios, monedas o tablas extra.

### 3. Reto diario

[RetosDiarios.luau](src/RetosDiarios.luau) define tres retos y elige uno con `(día_del_mes % 3) + 1` usando `os.date("!%Y-%m-%d", os.time())` del servidor:

| Día del mes módulo 3 | Reto | Meta | Premio |
|---|---|---|---:|
| 0 | Rebote total: pisa los 5 cojines distintos | 5 | 150 |
| 1 | Cumbre de café: alcanza la tapa de la taza | 1 | 200 |
| 2 | Caza dulce: recoge 5 squishys | 5 | 150 |

Hoy 29/12/2026 (29 % 3 = 2) tocó **Caza dulce**. El progreso se registra en el servidor: cada recogida suma 1; `CojinPisado` (evento interno del servidor) registra cojines distintos; la tapa se valida por posición sobre la taza. Al completar se habilita el botón `RECLAMAR`; `ReclamarReto` no lee datos del cliente y paga una sola vez. En el playtest se completó orgánicamente con 5 squishys (Pulpito Uva, Pollito Durazno, Ranita Cielo, Fresita Rosa y Osito Cacao), se reclamó +150 y un segundo reclamo fue rechazado.

**Límite de Studio privado:** el día es la fecha UTC del equipo/servidor local; no hay reinicio persistente entre sesiones en modo Memoria. La rotación para días 29, 30 y 31 se verificó con la función de selección.

### 4. Guardado y regresión

- `Guardado` sube a **esquema 3 / almacén v3**: además de `owned` y `coins`, guarda `upgrades`, `stats` y `daily`. Prueba integrada: 20/20 ítems, ambos upgrades permanentes y estado diario se conservaron tras guardar, vaciar memoria y recargar; diferencia de monedas −0.000415 por redondeo.
- **DataStore real sigue sin poder probarse** en este place privado; la ruta de producción está implementada y el HUD muestra `simulación de sesión`.
- `SquishyPlatform` conserva el resorte y la deformación originales; solo se añadió el evento interno de pisada y el impulso condicionado al atributo de servidor `TrampolinMejor`.
- Vitrina, HUD, rarezas y anti-trampa de la prueba 2 siguen funcionando. LogService final: **0 errores, 0 avisos** en servidor y cliente.

## Archivos principales

| Archivo | Papel |
|---|---|
| [SquishyMiniatura.rbxl](SquishyMiniatura.rbxl) | Place local listo para Studio 0.751+ |
| [CatalogoSquishys.luau](src/CatalogoSquishys.luau) | Datos de los 20 squishys (incluye zona) |
| [ZonasCocina.luau](src/ZonasCocina.luau) | 35 puntos y reglas de aparición de la cocina |
| [Apariciones.luau](src/Apariciones.luau) | Motor de sorteos, reaparición y modelos activos |
| [TiendaCatalogo.luau](src/TiendaCatalogo.luau) | Productos, precios y duraciones |
| [RetosDiarios.luau](src/RetosDiarios.luau) | Retos y rotación por fecha del servidor |
| [Coleccion.server.luau](src/Coleccion.server.luau) | Servidor autoritativo completo |
| [Guardado.luau](src/Guardado.luau) | DataStore / simulación, esquema 3 |
| [HUD.client.luau](src/HUD.client.luau) | HUD de colección, pendientes, rotación, tienda, pista y reto |
| [SquishyPlatform.server.luau](src/SquishyPlatform.server.luau) | Sensación squishy + mejora trampolín |

Reportes históricos: [prueba 2](REPORTE_prueba2.md) · [prueba 1](REPORTE_prueba1.md). No hay audio ni assets externos; todo es geometría y UI propias con primitivas y colores propios. El place no se publica hasta que Dani lo indique.
