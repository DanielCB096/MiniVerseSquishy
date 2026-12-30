-- Guardado
-- Ruta de produccion: DataStore real con clave "User_<UserId>".
-- Ruta de simulacion: si el place sigue privado/local y Studio no permite DataStore,
-- guarda fotos del perfil en memoria durante ESTA sesion del servidor.
-- No hay acceso a archivos ni persistencia entre reinicios en modo Memoria.

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local CasaCatalogo = require(ReplicatedStorage:WaitForChild("CasaCatalogo"))
local MinijuegosCatalogo = require(ReplicatedStorage:WaitForChild("MinijuegosCatalogo"))
local EscuelaDatos = require(ServerScriptService:WaitForChild("EscuelaDatos"))

local Guardado = {}
Guardado.__index = Guardado

local VERSION_PERFIL = 4
-- Se conserva el nombre histórico del almacén para no perder perfiles v3.
local NOMBRE_ALMACEN = "SquishyMiniatura_Perfiles_v3"

local function copiar(tabla)
	if type(tabla) ~= "table" then
		return tabla
	end
	local copia = {}
	for clave, valor in pairs(tabla) do
		copia[clave] = copiar(valor)
	end
	return copia
end

function Guardado.nuevoPerfil()
	return {
		version = VERSION_PERFIL,
		owned = {},
		coins = 0,
		upgrades = {
			trampolinMejor = false,
			accesoZonaAlta = false,
		},
		casa = {
			muebles = {},
		},
		campo = MinijuegosCatalogo.NuevoCampo(),
		escuela = EscuelaDatos.NuevoEscuela(),
		stats = {
			recogidas = 0,
			repeticiones = 0,
		},
		daily = nil,
		updatedAt = os.time(),
	}
end

function Guardado.nuevo(opciones)
	local self = setmetatable({}, Guardado)
	self.nombreAlmacen = (opciones and opciones.nombreAlmacen) or NOMBRE_ALMACEN
	self.permitirSimulacion = true
	if opciones and opciones.permitirSimulacion ~= nil then
		self.permitirSimulacion = opciones.permitirSimulacion
	end
	self.modo = "sin_iniciar"
	self.estado = "sin_iniciar"
	self.motivo = ""
	self.ultimoError = nil
	self.guardados = 0
	self.cargas = 0
	self.ultimoGuardado = nil
	self.ultimaCarga = nil
	self._ids = Catalogo.IdsValidos()
	self._mueblesValidos = CasaCatalogo.IdsValidos()
	self._memoria = {}
	self._store = nil
	self._bloqueos = {}
	self.escrituraBloqueada = false
	self.bloqueoPerdido = false
	self.lockTtl = 60
	self.lockRenovacion = 20
	self.serverId = game.JobId ~= "" and game.JobId or ("studio-" .. tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)))
	self.lockId = self.serverId .. ":" .. tostring(math.floor(os.clock() * 1000))

	local ok, resultado = pcall(function()
		return DataStoreService:GetDataStore(self.nombreAlmacen)
	end)
	if ok then
		self._store = resultado
		self.modo = "DataStore"
		self.estado = "listo"
	else
		self.ultimoError = tostring(resultado)
		if self.permitirSimulacion then
			self.modo = "Memoria"
			self.estado = "simulado_sin_publicar"
			self.motivo = "DataStore no disponible en este place privado: " .. self.ultimoError
		else
			self.modo = "DataStore"
			self.estado = "no_disponible"
			self.motivo = self.ultimoError
		end
	end
	return self
end

function Guardado:clave(userId)
	return "User_" .. tostring(userId)
end

function Guardado:claveBloqueo(userId)
	return self:clave(userId) .. ":lock"
end

-- Bloqueo de sesion por UpdateAsync con caducidad. Un segundo servidor que no
-- puede adquirirlo no carga ni escribe el perfil: se le degrada a sesion temporal.
function Guardado:AdquirirBloqueo(userId)
	if self.modo ~= "DataStore" or not self._store then
		return false, "sin_datastore"
	end
	if self._bloqueos[userId] then
		return true
	end
	local lockKey = self:claveBloqueo(userId)
	for intento = 1, 3 do
		local ahora = os.time()
		local ok, resultado = pcall(function()
			return self._store:UpdateAsync(lockKey, function(actual)
				if type(actual) == "table" and type(actual.expiresAt) == "number" and actual.expiresAt > ahora and actual.owner ~= self.lockId then
					return actual
				end
				return { owner = self.lockId, expiresAt = ahora + self.lockTtl, updatedAt = ahora }
			end)
		end)
		if ok and type(resultado) == "table" and resultado.owner == self.lockId then
			self._bloqueos[userId] = resultado.expiresAt
			return true
		end
		if ok then
			self.ultimoError = "sesion_abierta_en_otro_servidor"
		else
			self.ultimoError = "bloqueo: " .. tostring(resultado)
		end
		if intento < 3 then
			task.wait(intento * 0.4)
		end
	end
	return false, self.ultimoError
end

function Guardado:RenovarBloqueo(userId)
	if self.modo ~= "DataStore" then
		return true
	end
	if not self._bloqueos[userId] then
		return false, "sin_bloqueo_de_sesion"
	end
	local lockKey = self:claveBloqueo(userId)
	local ahora = os.time()
	local ok, resultado = pcall(function()
		return self._store:UpdateAsync(lockKey, function(actual)
			if type(actual) == "table" and actual.owner == self.lockId then
				return { owner = self.lockId, expiresAt = ahora + self.lockTtl, updatedAt = ahora }
			end
			if type(actual) == "table" then
				return actual
			end
			return { owner = "__sin_bloqueo__", expiresAt = 0, updatedAt = ahora }
		end)
	end)
	if ok and type(resultado) == "table" and resultado.owner == self.lockId then
		self._bloqueos[userId] = resultado.expiresAt
		return true
	end
	self.bloqueoPerdido = true
	self.escrituraBloqueada = true
	self.estado = "bloqueo_perdido"
	self.ultimoError = "No se pudo renovar el bloqueo de sesion: " .. tostring(ok and "propietario distinto" or resultado)
	return false, self.ultimoError
end

function Guardado:LiberarBloqueo(userId)
	if self.modo ~= "DataStore" or not self._store or not self._bloqueos[userId] then
		return true
	end
	local lockKey = self:claveBloqueo(userId)
	pcall(function()
		self._store:UpdateAsync(lockKey, function(actual)
			if type(actual) == "table" and actual.owner == self.lockId then
				return { owner = "", expiresAt = 0, updatedAt = os.time() }
			end
			return type(actual) == "table" and actual or { owner = "", expiresAt = 0, updatedAt = os.time() }
		end)
	end)
	self._bloqueos[userId] = nil
	return true
end

function Guardado:sanitizar(raw)
	local perfil = Guardado.nuevoPerfil()
	if type(raw) ~= "table" then
		return perfil
	end
	if type(raw.coins) == "number" and raw.coins == raw.coins and raw.coins >= 0 and raw.coins < 1e15 then
		perfil.coins = raw.coins
	end
	if type(raw.owned) == "table" then
		for id, valor in pairs(raw.owned) do
			if valor == true and self._ids[id] == true then
				perfil.owned[id] = true
			end
		end
	end
	if type(raw.updatedAt) == "number" then
		perfil.updatedAt = raw.updatedAt
	end
	if type(raw.upgrades) == "table" then
		perfil.upgrades.trampolinMejor = raw.upgrades.trampolinMejor == true
		perfil.upgrades.accesoZonaAlta = raw.upgrades.accesoZonaAlta == true
	end
	if type(raw.stats) == "table" then
		for _, campo in ipairs({ "recogidas", "repeticiones" }) do
			local valor = raw.stats[campo]
			if type(valor) == "number" and valor == valor and valor >= 0 and valor < 1e12 then
				perfil.stats[campo] = math.floor(valor)
			end
		end
	end
	if type(raw.casa) == "table" and type(raw.casa.muebles) == "table" then
		for id, valor in pairs(raw.casa.muebles) do
			if valor == true and self._mueblesValidos[id] == true then
				perfil.casa.muebles[id] = true
			end
		end
	end
	-- La granja es un campo aditivo del mismo perfil v4: inventario, estados de
	-- estaciones y logros se validan contra MinijuegosCatalogo. Los perfiles
	-- anteriores que no tienen "campo" reciben una vez el inventario inicial.
	perfil.campo = MinijuegosCatalogo.SanitizarCampo(raw.campo)
	-- Escuela también es aditiva dentro del mismo perfil v4. Sus preguntas y
	-- respuestas viven solo en el servidor (EscuelaDatos), no en el snapshot.
	perfil.escuela = EscuelaDatos.SanitizarEscuela(raw.escuela)
	if type(raw.daily) == "table" and type(raw.daily.dia) == "string" and type(raw.daily.retoId) == "string" then
		local progreso = type(raw.daily.progreso) == "number" and raw.daily.progreso or 0
		local meta = type(raw.daily.meta) == "number" and raw.daily.meta or 0
		local pisados = {}
		if type(raw.daily.pisados) == "table" then
			for nombre, valor in pairs(raw.daily.pisados) do
				if type(nombre) == "string" and valor == true then
					pisados[nombre] = true
				end
			end
		end
		perfil.daily = {
			dia = string.sub(raw.daily.dia, 1, 10),
			retoId = string.sub(raw.daily.retoId, 1, 40),
			progreso = math.clamp(math.floor(progreso), 0, 1000000),
			meta = math.clamp(math.floor(meta), 1, 1000000),
			completado = raw.daily.completado == true,
			premioReclamado = raw.daily.premioReclamado == true,
			pisados = pisados,
		}
	end
	return perfil
end

local function activarSimulacion(self, errorTexto)
	self.modo = "Memoria"
	self.estado = "simulado_sin_publicar"
	self.ultimoError = errorTexto
	self.motivo = "DataStore no disponible en este place privado: " .. tostring(errorTexto)
end

function Guardado:Cargar(userId)
	local clave = self:clave(userId)
	if self.modo == "Memoria" then
		local snapshot = self._memoria[clave]
		local perfil = self:sanitizar(copiar(snapshot))
		self.cargas += 1
		self.ultimaCarga = os.clock()
		return perfil, true, {
			modo = "Memoria",
			origen = snapshot and "memoria_simulada" or "perfil_nuevo",
			clave = clave,
		}
	end
	if self.modo ~= "DataStore" or not self._store then
		return nil, false, self.motivo
	end

	local lockOk, lockErr = self:AdquirirBloqueo(userId)
	if not lockOk then
		return nil, false, tostring(lockErr)
	end

	for intento = 1, 3 do
		local ok, raw = pcall(function()
			return self._store:GetAsync(clave)
		end)
		if ok then
			local perfil = self:sanitizar(raw)
			self.cargas += 1
			self.ultimaCarga = os.clock()
			return perfil, true, {
				modo = "DataStore",
				origen = raw and "datastore" or "perfil_nuevo",
				clave = clave,
			}
		end
		self.ultimoError = tostring(raw)
		if intento < 3 then
			task.wait(intento)
		end
	end
	-- Si no se pudo leer, NUNCA se escribe un perfil vacio encima: se libera el
	-- bloqueo y se devuelve error para que Coleccion abra una sesion temporal.
	self.escrituraBloqueada = true
	self.estado = "degradado_sin_guardado"
	self.motivo = "No se pudo leer DataStore; sesion temporal sin guardado: " .. tostring(self.ultimoError)
	self:LiberarBloqueo(userId)
	return nil, false, self.ultimoError
end

function Guardado:Guardar(userId, perfil)
	local clave = self:clave(userId)
	local snapshot = self:sanitizar(perfil)
	snapshot.version = VERSION_PERFIL
	snapshot.updatedAt = os.time()
	snapshot.coins = math.floor(snapshot.coins * 1000 + 0.5) / 1000

	if self.modo == "Memoria" then
		self._memoria[clave] = copiar(snapshot)
		self.guardados += 1
		self.ultimoGuardado = os.clock()
		return true, { modo = "Memoria", clave = clave }
	end
	if self.modo ~= "DataStore" or not self._store then
		return false, self.motivo
	end
	if self.escrituraBloqueada or self.bloqueoPerdido then
		return false, self.motivo ~= "" and self.motivo or "escritura_bloqueada"
	end
	if not self._bloqueos[userId] then
		return false, "sin_bloqueo_de_sesion"
	end
	local expira = self._bloqueos[userId]
	if os.time() >= expira - 3 then
		local renovado, errRenov = self:RenovarBloqueo(userId)
		if not renovado then
			return false, tostring(errRenov)
		end
	end

	for intento = 1, 3 do
		local ok, err = pcall(function()
			self._store:SetAsync(clave, snapshot)
		end)
		if ok then
			self.guardados += 1
			self.ultimoGuardado = os.clock()
			return true, { modo = "DataStore", clave = clave }
		end
		self.ultimoError = tostring(err)
		if intento < 3 then
			task.wait(intento)
		end
	end
	return false, self.ultimoError
end

function Guardado:ExisteEnMemoria(userId)
	return self._memoria[self:clave(userId)] ~= nil
end

function Guardado:Diagnostico()
	local enMemoria = 0
	for _ in pairs(self._memoria) do
		enMemoria += 1
	end
	return {
		modo = self.modo,
		estado = self.estado,
		motivo = self.motivo,
		ultimoError = self.ultimoError,
		almacen = self.nombreAlmacen,
		patronClave = "User_{UserId}",
		guardados = self.guardados,
		cargas = self.cargas,
		ultimoGuardado = self.ultimoGuardado,
		ultimaCarga = self.ultimaCarga,
		perfilesEnMemoria = enMemoria,
		bloqueosActivos = (function()
			local n = 0
			for _ in pairs(self._bloqueos) do
				n += 1
			end
			return n
		end)(),
		escrituraBloqueada = self.escrituraBloqueada or self.bloqueoPerdido,
		lockTtl = self.lockTtl,
		lockRenovacion = self.lockRenovacion,
		persisteEntreReinicios = self.modo == "DataStore" and self.estado == "listo",
	}
end

return Guardado
