-- Guardado
-- Ruta de produccion: DataStore real con clave "User_<UserId>".
-- Ruta de simulacion: si el place sigue privado/local y Studio no permite DataStore,
-- guarda fotos del perfil en memoria durante ESTA sesion del servidor.
-- No hay acceso a archivos ni persistencia entre reinicios en modo Memoria.

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))

local Guardado = {}
Guardado.__index = Guardado

local VERSION_PERFIL = 3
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
	self._memoria = {}
	self._store = nil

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
		local minuscula = string.lower(self.ultimoError)
		if self.permitirSimulacion and RunService:IsStudio() and (string.find(minuscula, "publish", 1, true) or string.find(minuscula, "api access", 1, true)) then
			activarSimulacion(self, self.ultimoError)
			return self:Cargar(userId)
		end
		if intento < 3 then
			task.wait(intento)
		end
	end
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
		local minuscula = string.lower(self.ultimoError)
		if self.permitirSimulacion and RunService:IsStudio() and (string.find(minuscula, "publish", 1, true) or string.find(minuscula, "api access", 1, true)) then
			activarSimulacion(self, self.ultimoError)
			return self:Guardar(userId, perfil)
		end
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
		persisteEntreReinicios = self.modo == "DataStore" and self.estado == "listo",
	}
end

return Guardado
