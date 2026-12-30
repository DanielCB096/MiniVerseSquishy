-- MinijuegosBusqueda — motor reutilizable de búsqueda de pistas.
-- No conoce la escuela ni sus pistas: recibe un catálogo con estaciones,
-- búsquedas (datos.Busquedas[id] = { pistas = {...} }) y un perfil con
-- perfil.escuela. El cliente solo propone estación o pista; el catálogo decide
-- qué existe, cuántas pistas hay y cuándo se paga la recompensa (solo al
-- completar todas). Los tiempos son Unix del servidor (os.time).

local Busqueda = {}
Busqueda.__index = Busqueda

local LIMITE_POR_DEFECTO = 60

-- Última búsqueda activada o recolectada en cada escuela. Es una pista de
-- runtime con clave débil: no se guarda en el perfil ni modifica su esquema,
-- solo ayuda a Instantanea cuando el catálogo define más de una búsqueda.
local ultimaBusquedaPorEscuela = setmetatable({}, { __mode = "k" })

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

-- Claves ordenadas de forma determinista (cadenas y números son comparables
-- entre sí mediante tostring; así el resultado no depende de pairs).
local function clavesOrdenadas(mapa)
	local claves = {}
	if type(mapa) == "table" then
		for clave in pairs(mapa) do
			if esClave(clave) then
				table.insert(claves, clave)
			end
		end
	end
	table.sort(claves, function(a, b)
		return tostring(a) < tostring(b)
	end)
	return claves
end

-- Pistas utilizables de una definición de búsqueda (con id de tipo clave).
local function pistasDe(def)
	local lista = {}
	if type(def) ~= "table" or type(def.pistas) ~= "table" then
		return lista
	end
	for _, pista in ipairs(def.pistas) do
		if type(pista) == "table" and esClave(pista.id) then
			table.insert(lista, pista)
		end
	end
	return lista
end

local function contarEncontradas(pistas, encontradas)
	local total = 0
	local vistas = {}
	if type(encontradas) ~= "table" then
		return 0
	end
	for _, pista in ipairs(pistas) do
		if vistas[pista.id] ~= true and encontradas[pista.id] == true then
			vistas[pista.id] = true
			total += 1
		end
	end
	return total
end

function Busqueda.nuevo(opciones)
	if type(opciones) ~= "table" then
		opciones = {}
	end
	local self = setmetatable({}, Busqueda)
	assert(type(opciones.datos) == "table", "Falta catálogo de búsquedas (datos)")
	self.datos = opciones.datos
	return self
end

-- Crea el estado persistente llamando a los datos; si los datos no lo aportan,
-- usa una copia vacía equivalente al contrato. Se devuelve una copia profunda
-- para que dos perfiles nunca compartan tablas anidadas.
function Busqueda:_EscuelaNueva()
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
function Busqueda:Asegurar(perfil)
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
		-- Solo un true explícito cuenta como pista encontrada; cualquier otro
		-- valor corrupto se descarta para que no infle el conteo ni el guardado.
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

-- Definiciones de búsqueda utilizables, en orden determinista.
function Busqueda:_Candidatas()
	local busquedas = type(self.datos) == "table" and self.datos.Busquedas or nil
	local candidatas = {}
	if type(busquedas) ~= "table" then
		return candidatas
	end
	for _, id in ipairs(clavesOrdenadas(busquedas)) do
		local def = busquedas[id]
		if type(def) == "table" then
			local pistas = pistasDe(def)
			if #pistas > 0 then
				table.insert(candidatas, { id = id, def = def, pistas = pistas })
			end
		end
	end
	return candidatas
end

-- Elige qué definición describir en Instantanea: primero la pista de runtime,
-- luego la búsqueda que tenga pistas encontradas y, si no, la primera ordenada.
function Busqueda:_ResolverBusqueda(escuela, pista)
	local candidatas = self:_Candidatas()
	if #candidatas == 0 then
		return nil
	end
	local recordada = ultimaBusquedaPorEscuela[escuela]
	if recordada ~= nil then
		for _, candidata in ipairs(candidatas) do
			if candidata.id == recordada then
				return candidata
			end
		end
	end
	for _, candidata in ipairs(candidatas) do
		if contarEncontradas(candidata.pistas, pista.encontradas) > 0 then
			return candidata
		end
	end
	return candidatas[1]
end

function Busqueda:Iniciar(perfil, estacionId, ahora)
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
	if type(estacion) ~= "table" or estacion.actividad ~= "pista" then
		return {
			ok = false,
			codigo = "estacion_desconocida",
			mensaje = "Esa estación de búsqueda no existe.",
		}
	end
	local busquedaId = estacion.busquedaId
	local busquedas = type(datos) == "table" and datos.Busquedas or nil
	local def = esClave(busquedaId) and type(busquedas) == "table" and busquedas[busquedaId] or nil
	local pistas = pistasDe(def)
	if type(def) ~= "table" or #pistas == 0 then
		return {
			ok = false,
			codigo = "busqueda_no_disponible",
			mensaje = "Esa búsqueda no está disponible.",
		}
	end

	local escuela = self:Asegurar(perfil)
	local pista = escuela.pista
	if pista.completada == true then
		return {
			ok = false,
			codigo = "busqueda_completada",
			mensaje = "Ya encontraste todas las pistas.",
		}
	end

	-- Se permite reactivar o refrescar el tablero: el tiempo se renueva y las
	-- pistas ya encontradas se conservan.
	local total = #pistas
	local limite = math.max(0, numero(def.limiteSegundos, LIMITE_POR_DEFECTO))
	pista.iniciada = true
	pista.expiraEn = ahora + limite
	ultimaBusquedaPorEscuela[escuela] = busquedaId
	local encontradas = contarEncontradas(pistas, pista.encontradas)
	return {
		ok = true,
		codigo = "busqueda_iniciada",
		busquedaId = busquedaId,
		mensaje = string.format("Busca las %d pistas escondidas en la escuela.", total),
		publico = {
			busquedaId = busquedaId,
			nombre = def.nombre,
			total = total,
			encontradas = encontradas,
			restante = limite,
		},
	}
end

-- Busca una pista por id recorriendo todas las búsquedas del catálogo.
-- Devuelve def, clave de la búsqueda, pista y lista de pistas de esa búsqueda.
function Busqueda:_BuscarPista(pistaId)
	local busquedas = type(self.datos) == "table" and self.datos.Busquedas or nil
	if not esClave(pistaId) or type(busquedas) ~= "table" then
		return nil, nil, nil, nil
	end
	for _, clave in ipairs(clavesOrdenadas(busquedas)) do
		local def = busquedas[clave]
		local pistas = pistasDe(def)
		for _, pista in ipairs(pistas) do
			if pista.id == pistaId then
				return def, clave, pista, pistas
			end
		end
	end
	return nil, nil, nil, nil
end

function Busqueda:Recoger(perfil, pistaId, ahora)
	ahora = tiempo(ahora)
	if type(perfil) ~= "table" then
		return {
			ok = false,
			codigo = "perfil_invalido",
			mensaje = "El perfil no está disponible.",
		}
	end
	-- Solo pistas presentes en el catálogo pueden recogerse.
	local def, busquedaId, pistaDef, pistas = self:_BuscarPista(pistaId)
	if pistaDef == nil then
		return {
			ok = false,
			codigo = "pista_desconocida",
			mensaje = "Esa pista no existe.",
		}
	end

	local escuela = self:Asegurar(perfil)
	local pista = escuela.pista
	if pista.iniciada ~= true then
		return {
			ok = false,
			codigo = "sin_busqueda",
			mensaje = "Primero activa el tablero de pistas.",
		}
	end
	if pista.completada == true then
		-- Estado corrupto (completada sin haberse limpiado la sesión): se
		-- cierra sin volver a pagar la recompensa.
		pista.iniciada = false
		pista.expiraEn = 0
		return {
			ok = false,
			codigo = "busqueda_completada",
			mensaje = "Ya encontraste todas las pistas.",
		}
	end
	if ahora > pista.expiraEn then
		pista.iniciada = false
		return {
			ok = false,
			codigo = "tiempo_agotado",
			mensaje = "Se acabó el tiempo para buscar las pistas.",
		}
	end
	if pista.encontradas[pistaId] == true then
		return {
			ok = false,
			codigo = "pista_ya_encontrada",
			mensaje = "Esa pista ya estaba encontrada.",
		}
	end

	pista.encontradas[pistaId] = true
	ultimaBusquedaPorEscuela[escuela] = busquedaId
	local total = #pistas
	local encontradas = contarEncontradas(pistas, pista.encontradas)
	if encontradas >= total then
		local monedas = recompensaDe(def.recompensaMonedas)
		pista.completada = true
		pista.iniciada = false
		pista.expiraEn = 0
		perfil.coins = monedasActuales(perfil) + monedas
		return {
			ok = true,
			codigo = "busqueda_completada",
			mensaje = string.format("¡Encontraste las %d pistas!", total),
			recompensa = { monedas = monedas, items = {} },
			encontradas = total,
			total = total,
			restante = 0,
		}
	end

	local texto = pistaDef.texto
	if type(texto) ~= "string" then
		texto = pistaDef.nombre
	end
	if type(texto) ~= "string" then
		texto = tostring(pistaId)
	end
	return {
		ok = true,
		codigo = "pista_encontrada",
		mensaje = "Pista encontrada: " .. texto,
		pistaId = pistaId,
		pistaNombre = pistaDef.nombre,
		encontradas = encontradas,
		total = total,
		restante = math.max(0, math.ceil(pista.expiraEn - ahora)),
	}
end

-- Instantánea para HUD/debug. No concede recompensas ni modifica el progreso;
-- una búsqueda caducada se reporta inactiva y deja que Recoger emita el aviso.
function Busqueda:Instantanea(perfil, ahora)
	ahora = tiempo(ahora)
	if type(perfil) ~= "table" then
		return {
			activa = false,
			encontradas = {},
			completada = false,
			restante = 0,
		}
	end
	local escuela = self:Asegurar(perfil)
	local pista = escuela.pista
	local candidata = self:_ResolverBusqueda(escuela, pista)
	local activa = pista.iniciada == true and pista.completada ~= true and ahora <= pista.expiraEn
	local restante = 0
	if activa then
		restante = math.max(0, math.ceil(pista.expiraEn - ahora))
	end
	return {
		busquedaId = candidata and candidata.id or nil,
		nombre = candidata and candidata.def.nombre or nil,
		activa = activa,
		encontradas = copiar(pista.encontradas),
		total = candidata and #candidata.pistas or nil,
		completada = pista.completada == true,
		restante = restante,
	}
end

return Busqueda
