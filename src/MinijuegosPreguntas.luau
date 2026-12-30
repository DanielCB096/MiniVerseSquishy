-- MinijuegosPreguntas — motor reutilizable de ejercicios de preguntas.
-- No conoce la escuela ni sus actividades: recibe un catálogo con estaciones,
-- actividades (datos.Actividades) y bancos de preguntas (datos.Preguntas[actividad]).
-- El servidor es la única autoridad: el cliente solo envía su elección como texto
-- y la respuesta correcta nunca viaja en la pregunta pública. El estado vive en
-- perfil.escuela y los tiempos son Unix del servidor (os.time).

local Preguntas = {}
Preguntas.__index = Preguntas

local MAX_RESPUESTA = 200
local LIMITE_POR_DEFECTO = 30
local ENFRIAMIENTO_POR_DEFECTO = 3

local function esNumero(valor)
	return type(valor) == "number" and valor == valor and valor ~= math.huge and valor ~= -math.huge
end

local function numero(valor, porDefecto)
	if esNumero(valor) then
		return valor
	end
	return porDefecto
end

local function enteroNoNegativo(valor, porDefecto)
	if esNumero(valor) then
		return math.max(0, math.floor(valor))
	end
	return porDefecto
end

local function esClave(valor)
	return type(valor) == "string" or type(valor) == "number"
end

local function tiempo(ahora)
	if esNumero(ahora) then
		return ahora
	end
	return os.time()
end

local function copiar(tabla)
	local copia = {}
	if type(tabla) == "table" then
		for clave, valor in pairs(tabla) do
			copia[clave] = valor
		end
	end
	return copia
end

local function copiaProfunda(valor)
	if type(valor) ~= "table" then
		return valor
	end
	local copia = {}
	for clave, contenido in pairs(valor) do
		copia[clave] = copiaProfunda(contenido)
	end
	return copia
end

local function monedasActuales(perfil)
	if esNumero(perfil.coins) then
		return perfil.coins
	end
	return 0
end

local function recompensaDe(valor)
	return math.max(0, math.floor(numero(valor, 0)))
end

local function sesionValida(sesion)
	return type(sesion) == "table"
		and esClave(sesion.estacionId)
		and esClave(sesion.actividad)
		and (type(sesion.preguntaId) == "string" or type(sesion.preguntaId) == "number")
		and esNumero(sesion.expiraEn)
end

local function preguntaValida(pregunta)
	return type(pregunta) == "table"
		and (type(pregunta.id) == "string" or type(pregunta.id) == "number")
		and type(pregunta.enunciado) == "string"
		and type(pregunta.respuesta) == "string"
		and type(pregunta.opciones) == "table"
end

function Preguntas.nuevo(opciones)
	if type(opciones) ~= "table" then
		opciones = {}
	end
	local self = setmetatable({}, Preguntas)
	assert(type(opciones.datos) == "table", "Falta catálogo de preguntas (datos)")
	self.datos = opciones.datos
	local semilla = opciones.semilla
	if not esNumero(semilla) then
		semilla = os.time() * 131 + math.floor(os.clock() * 100000)
	end
	local ok, rng = pcall(Random.new, semilla)
	if ok then
		self.rng = rng
	else
		self.rng = Random.new()
	end
	return self
end

-- Crea el estado persistente llamando a los datos; si los datos no lo aportan,
-- usa una copia vacía equivalente al contrato. Se devuelve una copia profunda
-- para que dos perfiles nunca compartan tablas anidadas.
function Preguntas:_EscuelaNueva()
	local datos = self.datos
	if type(datos) == "table" and type(datos.NuevoEscuela) == "function" then
		local ok, escuela = pcall(datos.NuevoEscuela)
		if ok and type(escuela) == "table" then
			return copiaProfunda(escuela)
		end
	end
	return {
		aciertos = {},
		pista = { iniciada = false, encontradas = {}, expiraEn = 0, completada = false },
		carreras = {},
		enfriamientoHasta = 0,
	}
end

-- Repara el estado persistente sin perder progreso válido. Las sesiones
-- transitorias (sesion y carrera) se dejan intactas si existen.
function Preguntas:Asegurar(perfil)
	if type(perfil) ~= "table" then
		return nil
	end
	local escuela = perfil.escuela
	if type(escuela) ~= "table" then
		escuela = self:_EscuelaNueva()
		perfil.escuela = escuela
	end
	if type(escuela.aciertos) ~= "table" then
		escuela.aciertos = {}
	end
	for actividad, valor in pairs(escuela.aciertos) do
		escuela.aciertos[actividad] = enteroNoNegativo(valor, 0)
	end
	local bancos = type(self.datos) == "table" and self.datos.Preguntas or nil
	if type(bancos) == "table" then
		for actividad, banco in pairs(bancos) do
			if esClave(actividad) and type(banco) == "table" and escuela.aciertos[actividad] == nil then
				escuela.aciertos[actividad] = 0
			end
		end
	end
	if type(escuela.pista) ~= "table" then
		escuela.pista = {}
	end
	local pista = escuela.pista
	pista.iniciada = pista.iniciada == true
	pista.completada = pista.completada == true
	pista.expiraEn = math.max(0, numero(pista.expiraEn, 0))
	if type(pista.encontradas) ~= "table" then
		pista.encontradas = {}
	else
		for pistaId, valor in pairs(pista.encontradas) do
			if valor ~= true then
				pista.encontradas[pistaId] = nil
			end
		end
	end
	if type(escuela.carreras) ~= "table" then
		escuela.carreras = {}
	end
	for deporteId, valor in pairs(escuela.carreras) do
		escuela.carreras[deporteId] = enteroNoNegativo(valor, 0)
	end
	escuela.enfriamientoHasta = math.max(0, numero(escuela.enfriamientoHasta, 0))
	return escuela
end

function Preguntas:Iniciar(perfil, estacionId, ahora)
	ahora = tiempo(ahora)
	if type(perfil) ~= "table" then
		return {
			ok = false,
			codigo = "perfil_invalido",
			mensaje = "El perfil no está disponible.",
		}
	end
	local datos = self.datos
	local estaciones = type(datos) == "table" and datos.Estaciones or nil
	local estacion = esClave(estacionId) and type(estaciones) == "table" and estaciones[estacionId] or nil
	if type(estacion) ~= "table" then
		return {
			ok = false,
			codigo = "estacion_desconocida",
			mensaje = "Esa estación no existe.",
		}
	end
	local actividad = estacion.actividad
	local bancos = type(datos) == "table" and datos.Preguntas or nil
	local banco = esClave(actividad) and type(bancos) == "table" and bancos[actividad] or nil
	if type(banco) ~= "table" or #banco == 0 then
		return {
			ok = false,
			codigo = "pregunta_no_disponible",
			mensaje = "No hay preguntas disponibles para esta estación.",
		}
	end

	-- Si el banco tiene entradas corruptas se filtra solo en ese caso: con un
	-- banco sano se conserva el índice exacto que entrega el generador.
	local lista = nil
	for indice = 1, #banco do
		if not preguntaValida(banco[indice]) then
			lista = {}
			for _, pregunta in ipairs(banco) do
				if preguntaValida(pregunta) then
					table.insert(lista, pregunta)
				end
			end
			break
		end
	end
	lista = lista or banco
	if #lista == 0 then
		return {
			ok = false,
			codigo = "pregunta_no_disponible",
			mensaje = "No hay preguntas disponibles para esta estación.",
		}
	end

	local escuela = self:Asegurar(perfil)
	local sesion = escuela.sesion
	if sesionValida(sesion) and sesion.expiraEn >= ahora then
		return {
			ok = false,
			codigo = "sesion_en_curso",
			mensaje = "Ya hay una pregunta en curso.",
		}
	end
	if sesion ~= nil then
		escuela.sesion = nil
	end
	if ahora < escuela.enfriamientoHasta then
		local restante = math.ceil(escuela.enfriamientoHasta - ahora)
		return {
			ok = false,
			codigo = "enfriamiento",
			restante = restante,
			mensaje = string.format("Espera %d s antes de otro ejercicio.", restante),
		}
	end

	local actividades = type(datos) == "table" and datos.Actividades or nil
	local definicion = type(actividades) == "table" and actividades[actividad] or nil
	local def = type(definicion) == "table" and definicion or {}
	local indice = self.rng:NextInteger(1, #lista)
	local pregunta = lista[indice]
	local limite = math.max(0, numero(def.limiteSegundos, LIMITE_POR_DEFECTO))

	escuela.sesion = {
		estacionId = estacionId,
		actividad = actividad,
		preguntaId = pregunta.id,
		inicio = ahora,
		expiraEn = ahora + limite,
	}

	-- El público se construye campo a campo: aquí nunca puede colarse la
	-- respuesta correcta ni el identificador interno de la pregunta.
	local publico = {
		actividad = actividad,
		actividadNombre = def.nombre,
		titulo = def.nombre,
		texto = type(pregunta.texto) == "string" and pregunta.texto or "",
		enunciado = pregunta.enunciado,
		opciones = copiar(pregunta.opciones),
		restanteSegundos = limite,
	}
	return {
		ok = true,
		codigo = "pregunta",
		estacionId = estacionId,
		actividad = actividad,
		publico = publico,
		mensaje = type(def.descripcion) == "string" and def.descripcion or "Resuelve la pregunta antes de que se acabe el tiempo.",
		restante = limite,
	}
end

function Preguntas:Responder(perfil, estacionId, respuesta, ahora)
	ahora = tiempo(ahora)
	if type(perfil) ~= "table" then
		return {
			ok = false,
			codigo = "perfil_invalido",
			mensaje = "El perfil no está disponible.",
		}
	end
	local escuela = self:Asegurar(perfil)
	local sesion = escuela.sesion
	if not sesionValida(sesion) then
		if sesion ~= nil then
			escuela.sesion = nil
		end
		return {
			ok = false,
			codigo = "sin_sesion",
			mensaje = "No hay ninguna pregunta activa.",
		}
	end
	if sesion.estacionId ~= estacionId then
		return {
			ok = false,
			codigo = "sesion_otra_estacion",
			mensaje = "La pregunta activa pertenece a otra estación.",
		}
	end
	if ahora > sesion.expiraEn then
		escuela.sesion = nil
		return {
			ok = false,
			codigo = "tiempo_agotado",
			mensaje = "Se acabó el tiempo para responder.",
		}
	end
	if type(respuesta) ~= "string" or #respuesta > MAX_RESPUESTA then
		return {
			ok = false,
			codigo = "respuesta_invalida",
			mensaje = "La respuesta no es válida.",
		}
	end
	-- Solo se recortan espacios exteriores; las mayúsculas se ignoran al
	-- comparar, pero los acentos deben coincidir exactamente.
	local limpia = string.gsub(respuesta, "^%s+", "")
	limpia = string.gsub(limpia, "%s+$", "")
	if limpia == "" then
		return {
			ok = false,
			codigo = "respuesta_invalida",
			mensaje = "La respuesta no es válida.",
		}
	end

	-- La pregunta se busca en el banco de la actividad guardada en la sesión;
	-- nunca se confía en datos que el cliente pueda aportar sobre la actividad.
	local actividad = sesion.actividad
	local bancos = type(self.datos) == "table" and self.datos.Preguntas or nil
	local banco = type(bancos) == "table" and bancos[actividad] or nil
	local pregunta = nil
	if type(banco) == "table" then
		for _, candidata in ipairs(banco) do
			if type(candidata) == "table" and candidata.id == sesion.preguntaId then
				pregunta = candidata
				break
			end
		end
	end
	if not preguntaValida(pregunta) then
		escuela.sesion = nil
		return {
			ok = false,
			codigo = "pregunta_no_disponible",
			mensaje = "La pregunta ya no está disponible.",
		}
	end

	local actividades = type(self.datos) == "table" and self.datos.Actividades or nil
	local definicion = type(actividades) == "table" and actividades[actividad] or nil
	local def = type(definicion) == "table" and definicion or {}
	local correcta = pregunta.respuesta
	local acierto = string.lower(limpia) == string.lower(correcta)

	if not acierto then
		escuela.sesion = nil
		escuela.enfriamientoHasta = ahora + math.max(0, numero(def.enfriamientoSegundos, ENFRIAMIENTO_POR_DEFECTO))
		return {
			ok = false,
			codigo = "respuesta_incorrecta",
			mensaje = "Respuesta incorrecta. La correcta era: " .. correcta,
			estacionId = sesion.estacionId,
			actividad = actividad,
			respuestaCorrecta = correcta,
		}
	end

	escuela.sesion = nil
	if type(escuela.aciertos) ~= "table" then
		escuela.aciertos = {}
	end
	local aciertos = enteroNoNegativo(escuela.aciertos[actividad], 0) + 1
	escuela.aciertos[actividad] = aciertos
	local monedas = recompensaDe(def.recompensaMonedas)
	perfil.coins = monedasActuales(perfil) + monedas
	escuela.enfriamientoHasta = ahora + math.max(0, numero(def.enfriamientoSegundos, 0))
	return {
		ok = true,
		codigo = "acertado",
		estacionId = sesion.estacionId,
		actividad = actividad,
		mensaje = string.format("¡Correcto! %d monedas.", monedas),
		recompensa = { monedas = monedas, items = {} },
		respuestaCorrecta = correcta,
		aciertos = aciertos,
	}
end

-- Instantánea para HUD/debug: solo contadores, nunca la sesión, la pregunta ni
-- la respuesta correcta.
function Preguntas:Instantanea(perfil, ahora)
	local escuela = self:Asegurar(perfil)
	if escuela == nil then
		return { aciertos = {}, totalAciertos = 0 }
	end
	local aciertos = copiar(escuela.aciertos)
	local total = 0
	for _, valor in pairs(aciertos) do
		total += enteroNoNegativo(valor, 0)
	end
	return {
		aciertos = aciertos,
		totalAciertos = total,
	}
end

-- Cierre explícito de la sesión (por ejemplo, si el jugador se va de la zona).
-- El motivo queda reservado para que el coordinador lo registre si lo necesita.
function Preguntas:CerrarSesion(perfil, motivo)
	if type(perfil) ~= "table" then
		return
	end
	local escuela = perfil.escuela
	if type(escuela) == "table" and escuela.sesion ~= nil then
		escuela.sesion = nil
	end
end

return Preguntas
