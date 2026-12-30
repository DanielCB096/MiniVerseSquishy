-- MinijuegosDeporte — motor reutilizable de carreras por checkpoints.
-- No conoce la escuela ni sus deportes: recibe un catálogo con estaciones,
-- deportes (datos.Deportes[id] = { checkpoints = {...}, tiempoMinimo, ... }) y
-- un perfil con perfil.escuela. El servidor decide el orden de los aros y el
-- tiempo con su propio reloj: el cliente solo aporta la posición del personaje
-- (que el coordinador obtiene del HRP) y nunca tiempos ni recompensas.
-- Los tiempos son Unix del servidor (os.time).

local Deporte = {}
Deporte.__index = Deporte

local LIMITE_POR_DEFECTO = 35
local RADIO_POR_DEFECTO = 3.8
local ENFRIAMIENTO_POR_DEFECTO = 0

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

-- Busca la definición del deporte por su id. Normalmente basta el acceso
-- directo; el recorrido extra tolera catálogos donde la clave y def.id difieran.
local function deporteDe(datos, deporteId)
	local deportes = type(datos) == "table" and datos.Deportes or nil
	if type(deportes) ~= "table" or not esClave(deporteId) then
		return nil
	end
	local directo = deportes[deporteId]
	if type(directo) == "table" then
		return directo
	end
	for _, def in pairs(deportes) do
		if type(def) == "table" and def.id == deporteId then
			return def
		end
	end
	return nil
end

-- Checkpoints utilizables en orden de recorrido. Se descartan entradas sin
-- posición Vector3 y se normaliza el radio (el contrato usa 3.8 por defecto).
local function checkpointsDe(def)
	local lista = {}
	if type(def) ~= "table" or type(def.checkpoints) ~= "table" then
		return lista
	end
	for _, checkpoint in ipairs(def.checkpoints) do
		if type(checkpoint) == "table" and typeof(checkpoint.posicion) == "Vector3" then
			local radio = numero(checkpoint.radio, RADIO_POR_DEFECTO)
			if radio <= 0 then
				radio = RADIO_POR_DEFECTO
			end
			table.insert(lista, {
				posicion = checkpoint.posicion,
				radio = radio,
			})
		end
	end
	return lista
end

-- Una carrera en curso es una tabla con activa=true, deporte identificable y
-- caducidad numérica. Cualquier otra carrera se considera resto o corrupción.
local function carreraActiva(carrera)
	return type(carrera) == "table"
		and carrera.activa == true
		and esClave(carrera.deporteId)
		and esNumero(carrera.expiraEn)
end

function Deporte.nuevo(opciones)
	if type(opciones) ~= "table" then
		opciones = {}
	end
	local self = setmetatable({}, Deporte)
	assert(type(opciones.datos) == "table", "Falta catálogo de deportes (datos)")
	self.datos = opciones.datos
	return self
end

-- Crea el estado persistente llamando a los datos; si los datos no lo aportan,
-- usa una copia vacía equivalente al contrato. Se devuelve una copia profunda
-- para que dos perfiles nunca compartan tablas anidadas.
function Deporte:_EscuelaNueva()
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
-- transitorias (sesion y carrera) se dejan intactas si existen; Actualizar e
-- Iniciar validan la carrera antes de usarla.
function Deporte:Asegurar(perfil)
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

function Deporte:Iniciar(perfil, estacionId, ahora)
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
	if type(estacion) ~= "table" or estacion.actividad ~= "carrera" then
		return {
			ok = false,
			codigo = "estacion_desconocida",
			mensaje = "Esa estación de carrera no existe.",
		}
	end
	local def = deporteDe(datos, estacion.deporteId)
	local checkpoints = checkpointsDe(def)
	if type(def) ~= "table" or #checkpoints == 0 then
		return {
			ok = false,
			codigo = "deporte_no_disponible",
			mensaje = "Esa carrera no está disponible.",
		}
	end

	local escuela = self:Asegurar(perfil)
	local carrera = escuela.carrera
	if carreraActiva(carrera) and ahora <= carrera.expiraEn then
		return {
			ok = false,
			codigo = "carrera_en_curso",
			mensaje = "Ya hay una carrera en curso.",
		}
	end
	if carrera ~= nil then
		-- Carrera expirada, inactiva o corrupta: se descarta antes de continuar.
		escuela.carrera = nil
	end
	if ahora < escuela.enfriamientoHasta then
		local restante = math.ceil(escuela.enfriamientoHasta - ahora)
		return {
			ok = false,
			codigo = "enfriamiento",
			restante = restante,
			mensaje = string.format("Espera %d s antes de otra carrera.", restante),
		}
	end

	local deporteId = esClave(def.id) and def.id or estacion.deporteId
	local limite = math.max(0, numero(def.limiteSegundos, LIMITE_POR_DEFECTO))
	escuela.carrera = {
		deporteId = deporteId,
		estacionId = estacionId,
		inicio = ahora,
		expiraEn = ahora + limite,
		siguiente = 1,
		activa = true,
	}
	return {
		ok = true,
		codigo = "carrera_iniciada",
		deporteId = deporteId,
		mensaje = "¡Corre y cruza los aros en orden!",
		publico = {
			deporteId = deporteId,
			nombre = def.nombre,
			total = #checkpoints,
			limite = limite,
			siguiente = 1,
		},
	}
end

-- Cierra la carrera cuando el jugador acaba de cruzar el último aro. Verifica
-- el tiempo mínimo con el reloj del servidor y solo entonces paga la recompensa.
function Deporte:_Completar(perfil, escuela, def, carrera, deporteId, enfriamiento, ahora)
	local tiempoMinimo = math.max(0, numero(def.tiempoMinimo, 0))
	local inicio = numero(carrera.inicio, ahora)
	escuela.carrera = nil
	if ahora - inicio < tiempoMinimo then
		escuela.enfriamientoHasta = ahora + enfriamiento
		return {
			ok = false,
			codigo = "demasiado_rapido",
			deporteId = deporteId,
			mensaje = "La carrera fue demasiado rápida: falta recorrer el circuito.",
		}
	end
	local monedas = recompensaDe(def.recompensaMonedas)
	if type(escuela.carreras) ~= "table" then
		escuela.carreras = {}
	end
	local carreras = enteroNoNegativo(escuela.carreras[deporteId], 0) + 1
	escuela.carreras[deporteId] = carreras
	perfil.coins = monedasActuales(perfil) + monedas
	escuela.enfriamientoHasta = ahora + enfriamiento
	return {
		ok = true,
		codigo = "carrera_completada",
		deporteId = deporteId,
		mensaje = string.format("¡Carrera completada! +%d monedas.", monedas),
		recompensa = { monedas = monedas, items = {} },
		carreras = carreras,
	}
end

-- Se llama en cada heartbeat del coordinador. Devuelve nil mientras el jugador
-- no cruce el siguiente aro (o si no hay carrera); solo emite resultado en
-- checkpoints, al completar, al caducar o ante un estado corrupto.
function Deporte:Actualizar(perfil, posicionJugador, ahora)
	ahora = tiempo(ahora)
	if type(perfil) ~= "table" then
		return nil
	end
	local escuela = perfil.escuela
	if type(escuela) ~= "table" then
		return nil
	end
	local carrera = escuela.carrera
	if type(carrera) ~= "table" or carrera.activa ~= true then
		return nil
	end
	escuela = self:Asegurar(perfil)
	carrera = escuela.carrera
	if type(carrera) ~= "table" or carrera.activa ~= true then
		return nil
	end
	if typeof(posicionJugador) ~= "Vector3" then
		return nil
	end

	local deporteId = carrera.deporteId
	local def = deporteDe(self.datos, deporteId)
	local defTabla = type(def) == "table" and def or {}
	local enfriamiento = math.max(0, numero(defTabla.enfriamientoSegundos, ENFRIAMIENTO_POR_DEFECTO))

	-- Caducidad: se limpia la carrera y se aplica el enfriamiento del deporte.
	if ahora > math.max(0, numero(carrera.expiraEn, 0)) then
		escuela.carrera = nil
		escuela.enfriamientoHasta = ahora + enfriamiento
		return {
			ok = false,
			codigo = "tiempo_agotado",
			deporteId = deporteId,
			mensaje = "Se acabó el tiempo de la carrera.",
		}
	end
	if type(def) ~= "table" then
		escuela.carrera = nil
		return {
			ok = false,
			codigo = "deporte_no_disponible",
			deporteId = deporteId,
			mensaje = "La carrera ya no está disponible.",
		}
	end
	local checkpoints = checkpointsDe(def)
	local total = #checkpoints
	if total == 0 then
		escuela.carrera = nil
		return {
			ok = false,
			codigo = "deporte_no_disponible",
			deporteId = deporteId,
			mensaje = "La carrera ya no está disponible.",
		}
	end
	local idDeporte = esClave(def.id) and def.id or deporteId

	-- El siguiente aro lo marca el servidor: un índice ausente o corrupto
	-- cancela la carrera sin recompensa (nunca se salta el orden).
	local siguiente = carrera.siguiente
	if not esNumero(siguiente) or siguiente ~= math.floor(siguiente) or siguiente < 1 or siguiente > total then
		escuela.carrera = nil
		return nil
	end
	local checkpoint = checkpoints[siguiente]
	if type(checkpoint) ~= "table" then
		escuela.carrera = nil
		return nil
	end

	-- Distancia 3D real al centro del aro; el radio viene del catálogo.
	local distancia = (posicionJugador - checkpoint.posicion).Magnitude
	if distancia > checkpoint.radio then
		return nil
	end

	if siguiente < total then
		carrera.siguiente = siguiente + 1
		return {
			ok = true,
			codigo = "checkpoint",
			deporteId = idDeporte,
			siguiente = siguiente + 1,
			actual = siguiente,
			total = total,
			mensaje = string.format("Aro %d de %d", siguiente, total),
		}
	end
	return self:_Completar(perfil, escuela, def, carrera, idDeporte, enfriamiento, ahora)
end

-- Instantánea para HUD/debug: copia de contadores y estado de la carrera en
-- curso. No incluye definiciones internas ni modifica el progreso; una carrera
-- caducada se reporta inactiva y Actualizar se encarga de avisar y enfriar.
function Deporte:Instantanea(perfil, ahora)
	ahora = tiempo(ahora)
	if type(perfil) ~= "table" then
		return { carreras = {}, activa = false }
	end
	local escuela = self:Asegurar(perfil)
	local carreras = copiar(escuela.carreras)
	local carrera = escuela.carrera
	local instantanea = {
		carreras = carreras,
		activa = false,
	}
	if type(carrera) == "table" and carrera.activa == true then
		local expiraEn = math.max(0, numero(carrera.expiraEn, 0))
		if ahora <= expiraEn then
			local checkpoints = checkpointsDe(deporteDe(self.datos, carrera.deporteId))
			instantanea.activa = true
			instantanea.deporteId = carrera.deporteId
			instantanea.siguiente = math.max(1, math.floor(numero(carrera.siguiente, 1)))
			instantanea.total = #checkpoints
			instantanea.restante = math.max(0, math.ceil(expiraEn - ahora))
		end
	end
	return instantanea
end

return Deporte
