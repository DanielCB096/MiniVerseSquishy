# Squishy Miniatura — concepto para Roblox

Idea de Dani (29 dic 2026): juntar dos modas, squishys y miniaturas, en un juego de Roblox.
Contexto: el nicho squishy está saturado (63 juegos, ~44k jugadores, líderes Stack A Butter Squishy y Climb Keyboard Dumpling Tower). La diferenciación es el giro miniatura + colección.

## Concepto en una frase
Eres miniatura en una cocina gigante: exploras entre objetos enormes saltando sobre squishys blandos que se hunden, coleccionas squishys miniatura de distintas rarezas y los exhibes en tu vitrina.

## Visión MiniVerse (Dani, 29 dic 2026)
Crear un miniverso con todo lo que existe en el mundo humano, en miniatura y versión squishy: cocina, casa, zoo, escuela, parque de atracciones, ciudad, playa, granja, hospital, aeropuerto... Cada zona es un pedazo del mundo real recreado miniatura, con sus squishys, retos y coleccionables. El juego crece zona por zona sin cambiar el bucle: explorar, coleccionar, exhibir, competir, decorar tu mini casa.

## Bucle principal
1. **Explorar:** cocina/escritorio gigante (taza, libros, teclado, fruta). Los squishys son plataformas que se hunden y rebotan al pisarlas, con sonido ASMR.
2. **Coleccionar:** squishys miniatura escondidos y en zonas altas; rarezas común, raro, épico, legendario, con brillo y variantes de color.
3. **Exhibir:** vitrina personal tipo tycoon que crece: más estantes, iluminación, temas. La vitrina genera monedas por tiempo según rareza exhibida.
4. **Volver diario:** squishy del día, racha de login, intercambio entre jugadores, eventos de temporada (Navidad, etc.).

## Por qué puede funcionar
- Dos modas en una: squishy/ASMR + mundo miniatura.
- Colección con rarezas = retención diaria, como Pet Simulator.
- Vitrina = progreso visible y presumible, monetizable con estantes/temas sin pay-to-win.
- Intercambio = comunidad y regreso, si se protege contra estafas.

## Riesgos
- Nicho squishy saturado: el giro miniatura tiene que verse en la miniatura del juego en 1 segundo.
- Roblox se queda una parte grande de ingresos y manda en las reglas.
- Intercambio exige anti-estafa y moderación desde el día uno.
- ASMR de calidad: el sonido de aplastar es media experiencia; hay que cuidarlo.
- **La colección se puede agotar rápido:** si los squishys están en lugares fijos, alguien encuentra los 20 en una o dos sesiones o ve un video con las ubicaciones. Solución: reaparición en puntos rotativos con probabilidad por rareza, para que siempre haya motivo de seguir buscando.
- **Las monedas necesitan destino:** "exhibir → monedas → más estantes → más monedas" se vuelve vacío. Las monedas deben abrir cosas que cambien el juego: trampolín mejor, acceso a zonas altas, pistas de dónde aparece un raro.
- **El MiniVerse es enorme:** zoo, granja, escuela, música y deportes son casi varios juegos. Como norte está bien, pero no construir la zona 2 hasta ver que la gente vuelve a la cocina. Reutilizar sistemas ayuda, pero cada minijuego hay que diseñarlo, probarlo y balancearlo.
- **Los competitivos necesitan gente:** al principio los servidores pueden estar casi vacíos. El reto diario funciona con un solo jugador, va primero; las escondidas, la idea con más personalidad, se prueban después.
- **El nombre:** ya existe una línea de juguetes de miniaturas llamada Miniverse, de MGA. Elegir otro nombre público antes de encariñarse; "MiniVerseSquishy" puede quedarse como nombre interno del repo.

## MVP mínimo para probar
- Una cocina chica: mesa, taza, libros, 10 plataformas squishy que se hunden y rebotan.
- 20 squishys coleccionables de 4 rarezas.
- Vitrina simple de 3 estantes que genera monedas.
- Sin intercambio en el MVP; se añade si hay jugadores.
- Medir: tiempo de sesión, regreso al día siguiente, favoritos por cada 1,000 visitas.

## Monetización sana
- Estantes y temas de vitrina, squishys cosméticos, pase de temporada.
- Nada que rompa la colección: las rarezas altas se consiguen jugando.

## Plan por fases (acordado con Dani, 29 dic 2026)
- **Prueba 1 (cerrada, commit 99a604e):** conexión MCP oficial DeepSeek Harness ↔ Roblox Studio, cocina miniatura, 5 cojines squishy que se hunden (1.000→0.380) y rebotan, 3 coleccionables, contador, consola limpia, place privado. Repo DanielCB096/MiniVerseSquishy.
- **Prueba 2 (en curso):** vitrina de 3 estantes, catálogo de 20 squishys con rarezas (común/raro/épico/legendario), monedas por rareza exhibida, guardado DataStore, anti-trampa básico servidor.
- **Fase reto diario:** el squishy del día se gana completando un reto rotativo (escalada de libros, cruzar sin tocar suelo, búsqueda contrarreloj), no se regala ni se vende directo. Robux solo para atajos (segundo intento) y cosméticos.
- **Fase minijuegos competitivos:** partidas cortas 3-5 min entre varios, ganador se lleva squishy especial no comprable. Modo estrella: escondidas disfrazado de squishy entre squishys de decoración, un buscador aplasta para descubrir (idea de Dani, pariente de BABOSOS). Variantes: carrera de trampolines, quién colecciona más en 2 min, defiende tu vitrina. Perder no quita nada de tu colección.
- **Fase MiniVerse / mini casa:** desbloquear cosas miniatura para una mini casa personal además de la vitrina: muebles, cuartos, temas. La casa crece con monedas y logros; es el progreso visible y presumible a largo plazo.
- **Fase zonas nuevas:** escritorio, cuarto, baño como mapas miniatura nuevos con sus squishys. Zona estrella propuesta por Dani: **zoo squishy** con juegos de atracciones donde los animales son squishys (montar, alimentar aplastando suave, carrusel y rueda de la fortuna miniatura, squishys animales coleccionables por hábitat). Otra zona propuesta por Dani: **granja squishy** con animales y plantas, minijuegos de cosechar y plantar, alimentar animales, arreglar el sistema de agua, encerrar animales en sus corrales y preparar alimentos; squishys de granja exclusivos de la zona. Otra: **escuela squishy** con minijuegos de resolver sumas, completar palabras del pizarrón, leer un cuento, resolver un acertijo y encontrar una pista, más deportes: nadar, correr, fútbol y basketball miniatura. En general, todos los tipos de deporte pueden ser minijuegos competitivos del miniverso. Otra zona: **música squishy**, bailar, cantar y tocar instrumentos miniatura, con minijuegos de ritmo y conciertos entre jugadores. Las minicosas (sumas, palabras, acertijos, pistas, cosechar, alimentar, arreglar) son sistemas reutilizables entre zonas: cambia el tema y los datos, no el código.
- **Fase intercambio y publicación:** intercambio protegido anti-estafa, eventos de temporada, publicar y medir sesión/regreso/favoritos.
- **Squishys por zona (Dani):** ciertos squishys solo se consiguen en ciertas zonas del miniverso, para que cada zona tenga identidad y completar la colección obligue a recorrer el mundo.
- **Eventos por horas (Dani):** ventanas de tiempo donde hay más oportunidad de conseguir squishys raros, o donde solo en esas horas se desbloquean los minijuegos que dan los squishys nuevos. Cada squishy con rareza distinta hace que completar la colección tome buen tiempo; los eventos por horas crean citas para volver.

## Monetización sana (actualizado)
- Estantes y temas de vitrina y mini casa, squishys cosméticos de tienda, pase de temporada, segundo intento del reto diario.
- Nunca vender directo el squishy del día ni rarezas altas de colección: se consiguen jugando.

## Reglas del proyecto (para DeepSeek, acordadas con Dani)
1. **Sistemas reutilizables, zonas como datos:** colección, rarezas, vitrina, mini casa, monedas, guardado, minijuegos y eventos se escriben una vez y sirven para cualquier zona. Cada zona nueva aporta mapa + catálogo de datos, no scripts copiados.
2. **Catálogo como datos:** cada squishy es un registro con nombre, rareza, zona, color/forma y lugar; nada hardcodeado en la lógica.
3. **Estilo:** pastel, formas redondas y blandas, primitivas propias. Sin assets con copyright ni audio sin licencia libre verificable.
4. **Rareza se ve:** común sólido, raro con brillo, épico con luz, legendario inconfundible. El legendario va en el lugar más difícil de su zona.
5. **Justo siempre:** todo lo de colección se consigue jugando. Robux solo cosméticos, temas y atajos (segundo intento). Nunca vender el squishy del día ni rarezas altas.
6. **Eventos por horas justos:** horarios rotativos y el squishy del evento vuelve en eventos futuros; nadie pierde algo para siempre.
7. **Servidor manda:** el servidor valida recoger, monedas, premios e intercambio; el cliente solo muestra. Anti-trampa desde el inicio.
8. **DeepSeek decide dentro de las reglas:** propone catálogos, mapas y minijuegos, trae evidencia (capturas, video, consola limpia) y Dani aprueba o ajusta. Sin micromanejo.
9. **Place privado hasta publicar:** nada se publica sin indicación de Dani.
10. **Evidencia por fase:** cada prueba cierra con reporte, capturas/video, consola 0 errores y commit a main en MiniVerseSquishy.

## Zonas propuestas en detalle
Cada zona es un pedazo del mundo humano en miniatura y versión squishy, con squishys exclusivos de esa zona y minijuegos propios que reusan sistemas comunes.

- **Cocina (zona inicial, pruebas 1-2):** mesa gigante, taza, libros, fruta. Plataformas squishy que se hunden y rebotan, coleccionables escondidos, vitrina y mini casa como base del jugador.
- **Zoo squishy:** atracciones donde los animales son squishys. Montar animales, alimentarlos aplastando suave, carrusel y rueda de la fortuna miniatura. Squishys animales coleccionables por hábitat (selva, granja, acuario, sabana).
- **Granja squishy:** animales y plantas. Minijuegos: cosechar, plantar, alimentar animales, arreglar el sistema de agua, encerrar animales en sus corrales, preparar alimentos. Squishys de granja exclusivos.
- **Escuela squishy:** minijuegos de resolver sumas, completar palabras del pizarrón, leer un cuento, resolver un acertijo, encontrar una pista. Deportes: nadar, correr, fútbol, basketball; en general todos los deportes pueden ser minijuegos competitivos.
- **Música squishy:** bailar, cantar y tocar instrumentos miniatura. Minijuegos de ritmo, conciertos entre jugadores, escenario social.
- **Futuras:** escritorio, cuarto, baño, ciudad, playa, parque de atracciones, hospital, aeropuerto, y todo lo que exista en el mundo humano.

## Minijuegos y sistemas reutilizables
La idea central de arquitectura: las minicosas se programan una vez como sistemas y se reusan en todas las zonas cambiando tema y datos, no código.

- **Colección y rarezas:** catálogo como datos (nombre, rareza, zona, color/forma, lugar). Común, raro, épico, legendario, cada uno visualmente distinto. Squishys exclusivos por zona.
- **Vitrina y mini casa:** exhibir genera monedas por rareza; desbloquear muebles, cuartos y temas. Progreso visible a largo plazo.
- **Reto diario:** el squishy del día se gana completando un reto rotativo (escalada, cruzar sin tocar suelo, búsqueda contrarreloj). No se regala ni se vende.
- **Eventos por horas:** ventanas con más oportunidad de raros o minijuegos exclusivos de esa hora, con horarios rotativos y regreso del premio en eventos futuros.
- **Competitivos multijugador:** partidas 3-5 min, ganador se lleva squishy especial no comprable, perder no quita nada. Modo estrella: escondidas disfrazado de squishy entre squishys de decoración, un buscador aplasta para descubrir. Variantes: carrera de trampolines, quién colecciona más, defiende tu vitrina, deportes.
- **Minicosas reutilizables entre zonas:** sumas y palabras (escuela hoy, cualquier zona mañana), acertijos y pistas, cosechar/plantar, alimentar, arreglar sistemas (agua en granja, atracción en zoo), encerrar/ordenar, preparar alimentos, ritmo y baile, deportes. Cada una es un sistema con datos por zona.
- **Intercambio:** entre jugadores, protegido anti-estafa, en fase tardía.

## Pendiente decidir
- Nombre final del juego (repo: MiniVerseSquishy).
- Orden exacto: reto diario antes o después de minijuegos competitivos.
- Sonido ASMR propio generado, sin librerías comerciales.
