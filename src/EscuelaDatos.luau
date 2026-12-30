-- EscuelaDatos
-- Datos secretos de la Escuela Squishy (prueba 9). Este ModuleScript se instala
-- como servidor: las respuestas de los pizarrones, los cuentos y la búsqueda
-- nunca viajan al cliente; el servidor valida cada intento con estas tablas.
-- No depende de otros módulos ni de servicios del juego.

local Datos = {}

Datos.Actividades = {
	sumas = {
		id = "sumas",
		nombre = "Pizarrón de Sumas",
		descripcion = "Resuelve sumas en el pizarrón antes de que se acabe el tiempo.",
		recompensaMonedas = 10,
		limiteSegundos = 60,
		enfriamientoSegundos = 6,
	},
	palabras = {
		id = "palabras",
		nombre = "Pizarrón de Palabras",
		descripcion = "Completa palabras y elige la opción correcta.",
		recompensaMonedas = 10,
		limiteSegundos = 75,
		enfriamientoSegundos = 6,
	},
	cuento = {
		id = "cuento",
		nombre = "Cuento Corto",
		descripcion = "Lee un cuento breve y responde la pregunta.",
		recompensaMonedas = 12,
		limiteSegundos = 90,
		enfriamientoSegundos = 8,
	},
	pista = {
		id = "pista",
		nombre = "Pista Escondida",
		descripcion = "Encuentra las cinco pistas escondidas por la escuela.",
		recompensaMonedas = 30,
		limiteSegundos = 120,
		enfriamientoSegundos = 0,
	},
	carrera = {
		id = "carrera",
		nombre = "Carrera de Aros",
		descripcion = "Cruza los seis aros de la cancha antes del tiempo límite.",
		recompensaMonedas = 20,
		limiteSegundos = 35,
		enfriamientoSegundos = 10,
		tiempoMinimo = 3,
	},
}

Datos.OrdenActividades = { "sumas", "palabras", "cuento", "pista", "carrera" }

Datos.Estaciones = {
	pizarron_sumas = {
		id = "pizarron_sumas",
		actividad = "sumas",
		nombre = "Pizarrón de Sumas",
		posicion = Vector3.new(139, 2.2, 96.8),
		promptInicial = "Comenzar",
	},
	pizarron_palabras = {
		id = "pizarron_palabras",
		actividad = "palabras",
		nombre = "Pizarrón de Palabras",
		posicion = Vector3.new(150, 2.2, 96.8),
		promptInicial = "Comenzar",
	},
	cuento_corto = {
		id = "cuento_corto",
		actividad = "cuento",
		nombre = "Cuento Corto",
		posicion = Vector3.new(139, 0.9, 43.0),
		promptInicial = "Comenzar",
	},
	tablero_pistas = {
		id = "tablero_pistas",
		actividad = "pista",
		busquedaId = "pista_escuela",
		nombre = "La Pista Escondida",
		posicion = Vector3.new(168, 2.0, 80.2),
		promptInicial = "Comenzar",
	},
	carrera_inicio = {
		id = "carrera_inicio",
		actividad = "carrera",
		deporteId = "carrera_escuela",
		nombre = "Carrera de Aros",
		posicion = Vector3.new(180.5, 0.5, 50.0),
		promptInicial = "Comenzar",
	},
}

-- Preguntas de los pizarrones y de los cuentos. Cada respuesta es una de las
-- cuatro opciones. Las preguntas y los cuentos son originales de esta prueba.
Datos.Preguntas = {
	sumas = {
		{ id = "suma_01", enunciado = "7 + 8 = ?", opciones = { "14", "15", "16", "17" }, respuesta = "15" },
		{ id = "suma_02", enunciado = "5 + 7 = ?", opciones = { "10", "11", "12", "13" }, respuesta = "12" },
		{ id = "suma_03", enunciado = "9 + 8 = ?", opciones = { "15", "16", "17", "18" }, respuesta = "17" },
		{ id = "suma_04", enunciado = "4 + 5 = ?", opciones = { "7", "8", "9", "10" }, respuesta = "9" },
		{ id = "suma_05", enunciado = "6 + 7 = ?", opciones = { "11", "12", "13", "14" }, respuesta = "13" },
		{ id = "suma_06", enunciado = "8 + 3 = ?", opciones = { "9", "10", "11", "12" }, respuesta = "11" },
		{ id = "suma_07", enunciado = "9 + 4 = ?", opciones = { "12", "13", "14", "15" }, respuesta = "13" },
		{ id = "suma_08", enunciado = "15 + 3 = ?", opciones = { "16", "17", "18", "19" }, respuesta = "18" },
	},
	palabras = {
		{ id = "palabra_01", enunciado = "Completa la palabra: _OCHILA", opciones = { "M", "N", "P", "L" }, respuesta = "M" },
		{ id = "palabra_02", enunciado = "¿Qué palabra se forma con las sílabas «bi-blio-te-ca»?", opciones = { "Biblioteca", "Bicicleta", "Biblioteja", "Bibloteca" }, respuesta = "Biblioteca" },
		{ id = "palabra_03", enunciado = "Completa la palabra: LÁP_Z", opciones = { "A", "E", "I", "O" }, respuesta = "I" },
		{ id = "palabra_04", enunciado = "¿Qué palabra significa «persona que enseña»?", opciones = { "Maestra", "Mochila", "Montaña", "Música" }, respuesta = "Maestra" },
		{ id = "palabra_05", enunciado = "Completa la palabra: CAMP_NA", opciones = { "A", "E", "I", "O" }, respuesta = "A" },
		{ id = "palabra_06", enunciado = "¿Qué palabra se forma con las sílabas «re-gla»?", opciones = { "Regla", "Regalo", "Riego", "Reja" }, respuesta = "Regla" },
		{ id = "palabra_07", enunciado = "Completa la palabra: CUA_ERNO", opciones = { "B", "D", "P", "T" }, respuesta = "D" },
		{ id = "palabra_08", enunciado = "¿Qué palabra significa «objeto que sirve para borrar lo escrito a lápiz»?", opciones = { "Goma", "Regla", "Mochila", "Campana" }, respuesta = "Goma" },
	},
	cuento = {
		{
			id = "cuento_01",
			texto = "Lía guardó su lápiz favorito en la mochila azul antes de salir de casa. Cuando llegó al aula, buscó el lápiz en la mochila, pero no estaba. Entonces recordó que lo había dejado sobre la mesa de su cuarto.",
			enunciado = "¿Dónde había dejado Lía su lápiz favorito?",
			opciones = { "En el aula", "En la mesa de su cuarto", "En el patio", "En la biblioteca" },
			respuesta = "En la mesa de su cuarto",
		},
		{
			id = "cuento_02",
			texto = "Tomás y su abuela sembraron una semilla de girasol junto a la ventana. Cada mañana, Tomás le daba un poco de agua y la planta crecía un poquito más. Al cabo de dos semanas, la flor amarilla era más alta que su taza.",
			enunciado = "¿Qué flor creció junto a la ventana?",
			opciones = { "Una rosa", "Un girasol", "Una margarita", "Un tulipán" },
			respuesta = "Un girasol",
		},
		{
			id = "cuento_03",
			texto = "En la biblioteca de la escuela, Mateo encontró un libro de dragones de papel. Lo abrió con cuidado y vio instrucciones para doblar alas y colas. Esa tarde, construyó tres dragones y los regaló a sus amigos.",
			enunciado = "¿Cuántos dragones de papel construyó Mateo?",
			opciones = { "Dos", "Tres", "Cuatro", "Cinco" },
			respuesta = "Tres",
		},
		{
			id = "cuento_04",
			texto = "El autobús escolar pasaba por la casa de Nina a las siete y media. Aquella mañana, Nina se quedó mirando las estrellas desde la ventana y perdió el autobús. Su papá la llevó en bicicleta y llegó justo antes de que sonara la campana.",
			enunciado = "¿Cómo llegó Nina a la escuela aquella mañana?",
			opciones = { "En autobús", "En bicicleta con su papá", "Caminando", "En el coche de su abuela" },
			respuesta = "En bicicleta con su papá",
		},
		{
			id = "cuento_05",
			texto = "La maestra pidió a la clase dibujar su lugar favorito de la escuela. Sofía dibujó la alberca porque le encantaba nadar los viernes. Bruno dibujó la cancha y pintó un aro gigante de color naranja.",
			enunciado = "¿Qué lugar dibujó Bruno?",
			opciones = { "La alberca", "La biblioteca", "La cancha", "El patio" },
			respuesta = "La cancha",
		},
	},
}

-- La Pista Escondida: cinco pistas repartidas por la escuela. Al completar
-- las cinco, sus textos forman la frase «La campana dorada canta al amanecer».
Datos.Busquedas = {
	pista_escuela = {
		id = "pista_escuela",
		nombre = "La Pista Escondida",
		actividad = "pista",
		estacion = "tablero_pistas",
		limiteSegundos = 120,
		recompensaMonedas = 30,
		pistas = {
			{ id = "pista_01", nombre = "Entre los libros", posicion = Vector3.new(146.5, 1.1, 47.0), texto = "La" },
			{ id = "pista_02", nombre = "Junto al patio", posicion = Vector3.new(160.5, 1.5, 76.0), texto = "campana" },
			{ id = "pista_03", nombre = "Orilla de la alberca", posicion = Vector3.new(179.0, 1.2, 90.0), texto = "dorada" },
			{ id = "pista_04", nombre = "Borde de la cancha", posicion = Vector3.new(186.0, 1.1, 60.0), texto = "canta" },
			{ id = "pista_05", nombre = "Pasillo del aula", posicion = Vector3.new(127.5, 1.1, 77.0), texto = "al amanecer" },
		},
	},
}

-- Carrera de Aros: seis aros sobre la cancha, en orden.
Datos.Deportes = {
	carrera_escuela = {
		id = "carrera_escuela",
		nombre = "Carrera de Aros",
		actividad = "carrera",
		estacion = "carrera_inicio",
		limiteSegundos = 35,
		recompensaMonedas = 20,
		enfriamientoSegundos = 10,
		tiempoMinimo = 3,
		checkpoints = {
			{ indice = 1, nombre = "Aro 1", posicion = Vector3.new(184.0, 2.8, 58.0), radio = 3.8 },
			{ indice = 2, nombre = "Aro 2", posicion = Vector3.new(192.0, 2.8, 58.0), radio = 3.8 },
			{ indice = 3, nombre = "Aro 3", posicion = Vector3.new(196.5, 2.8, 50.0), radio = 3.8 },
			{ indice = 4, nombre = "Aro 4", posicion = Vector3.new(190.5, 2.8, 41.5), radio = 3.8 },
			{ indice = 5, nombre = "Aro 5", posicion = Vector3.new(183.0, 2.8, 40.0), radio = 3.8 },
			{ indice = 6, nombre = "Aro 6", posicion = Vector3.new(180.0, 2.8, 47.0), radio = 3.8 },
		},
	},
}

Datos.TotalActividades = 5

function Datos.ObtenerEstacion(id)
	return Datos.Estaciones[id]
end

-- Perfil persistente de la escuela. Los campos transitorios de sesión y de
-- carrera no se guardan ni se devuelven en el saneado.
function Datos.NuevoEscuela()
	return {
		aciertos = { sumas = 0, palabras = 0, cuento = 0 },
		pista = { iniciada = false, encontradas = {}, expiraEn = 0, completada = false },
		carreras = { carrera_escuela = 0 },
		enfriamientoHasta = 0,
	}
end

local MAX_ACIERTOS = 1000000
local MAX_TIEMPO_FUTURO = 3600

local function numeroEntero(valor, maximo)
	if type(valor) ~= "number" or valor ~= valor or valor < 0 then
		return 0
	end
	if valor >= maximo then
		return maximo
	end
	return math.floor(valor)
end

local function numeroTiempo(valor, maximo)
	if type(valor) ~= "number" or valor ~= valor or valor < 0 then
		return 0
	end
	if valor >= maximo then
		return maximo
	end
	return math.floor(valor)
end

-- Devuelve una tabla nueva con los campos persistentes saneados:
--   aciertos = { sumas, palabras, cuento }
--   pista = { iniciada, encontradas = { [idPista] = true }, expiraEn, completada }
--   carreras = { carrera_escuela }
--   enfriamientoHasta
-- Acepta en `encontradas` tanto un mapa de claves válidas con valor true como
-- una lista de ids válidos. Descarta cualquier id desconocido, valor inválido
-- o campo transitorio (sesión / carrera).
function Datos.SanitizarEscuela(raw, ahora)
	ahora = ahora or os.time()
	if type(ahora) ~= "number" or ahora ~= ahora or ahora < 0 then
		ahora = os.time()
	end

	local limpio = Datos.NuevoEscuela()
	if type(raw) ~= "table" then
		return limpio
	end

	-- Aciertos de los tres pizarrones (solo claves conocidas).
	local aciertosRaw = type(raw.aciertos) == "table" and raw.aciertos or {}
	for _, clave in ipairs({ "sumas", "palabras", "cuento" }) do
		limpio.aciertos[clave] = numeroEntero(aciertosRaw[clave], MAX_ACIERTOS)
	end

	-- Victorias de carreras (solo deportes definidos).
	local carrerasRaw = type(raw.carreras) == "table" and raw.carreras or {}
	for idDeporte in pairs(Datos.Deportes) do
		limpio.carreras[idDeporte] = numeroEntero(carrerasRaw[idDeporte], MAX_ACIERTOS)
	end

	-- Búsqueda: se validan los ids de pistas, los booleanos y los tiempos.
	local pistaRaw = type(raw.pista) == "table" and raw.pista or {}
	local idsValidos = {}
	local ordenPistas = {}
	for _, busqueda in pairs(Datos.Busquedas) do
		for _, pistaDef in ipairs(busqueda.pistas or {}) do
			if type(pistaDef.id) == "string" and not idsValidos[pistaDef.id] then
				idsValidos[pistaDef.id] = true
				table.insert(ordenPistas, pistaDef.id)
			end
		end
	end
	table.sort(ordenPistas)

	local marcadas = {}
	local encontradasRaw = type(pistaRaw.encontradas) == "table" and pistaRaw.encontradas or {}
	for clave, valor in pairs(encontradasRaw) do
		if type(clave) == "string" then
			-- Formato mapa: { pista_01 = true, ... }
			if idsValidos[clave] and valor == true then
				marcadas[clave] = true
			end
		elseif type(clave) == "number" then
			-- Formato lista: { "pista_01", ... }
			if type(valor) == "string" and idsValidos[valor] then
				marcadas[valor] = true
			end
		end
	end

	local completada = pistaRaw.completada == true
	if completada then
		for _, idPista in ipairs(ordenPistas) do
			marcadas[idPista] = true
		end
	end

	local totalEncontradas = 0
	for _, idPista in ipairs(ordenPistas) do
		if marcadas[idPista] then
			limpio.pista.encontradas[idPista] = true
			totalEncontradas += 1
		end
	end
	if #ordenPistas > 0 and totalEncontradas >= #ordenPistas then
		completada = true
	end

	limpio.pista.completada = completada
	limpio.pista.iniciada = (pistaRaw.iniciada == true) or completada
	limpio.pista.expiraEn = numeroTiempo(pistaRaw.expiraEn, ahora + MAX_TIEMPO_FUTURO)

	limpio.enfriamientoHasta = numeroTiempo(raw.enfriamientoHasta, ahora + MAX_TIEMPO_FUTURO)

	return limpio
end

return Datos
