-- Apariciones — motor reutilizable de aparición rotativa.
-- La zona, sus puntos, pesos por rareza, demoras y bonos se inyectan como datos.
-- El cliente no conoce ni decide la selección; este módulo vive solo en servidor.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local ZonasCocina = require(ReplicatedStorage:WaitForChild("ZonasCocina"))

local Apariciones = {}
Apariciones.__index = Apariciones

local RANGO_RAREZA = {
	Comun = 1,
	Raro = 2,
	Epico = 3,
	Legendario = 4,
}

local function elegirPonderado(rng, elementos, peso)
	local total = 0
	for _, elemento in ipairs(elementos) do
		total += math.max(0, peso(elemento))
	end
	if total <= 0 then
		return nil
	end
	local tirada = rng:NextNumber() * total
	local acumulado = 0
	for _, elemento in ipairs(elementos) do
		acumulado += math.max(0, peso(elemento))
		if tirada <= acumulado then
			return elemento
		end
	end
	return elementos[#elementos]
end

function Apariciones.nuevo(opciones)
	opciones = opciones or {}
	local self = setmetatable({}, Apariciones)
	self.zonaId = opciones.zonaId or "cocina"
	self.zona = assert(opciones.zona or ZonasCocina.ObtenerZona(self.zonaId), "Zona desconocida: " .. tostring(self.zonaId))
	self.catalogo = opciones.catalogo or Catalogo
	self.rng = Random.new(opciones.semilla or (os.time() * 131 + math.floor(os.clock() * 100000)))
	self.folder = opciones.folder or workspace:WaitForChild("SquishyMiniatura"):WaitForChild("Coleccionables")
	self.plantillas = opciones.plantillas or ServerStorage:WaitForChild("SquishyMiniaturaPlantillas")
	self.celdas = {}
	self.activosPorId = {}
	self.activosPorPunto = {}
	self.ultimoPuntoPorItem = {}
	self.historial = {}
	self.secuencia = 0
	self.errores = {}

	for _, child in ipairs(self.folder:GetChildren()) do
		child:Destroy()
	end
	local celdasActivas = opciones.celdasActivas or self.zona.celdasActivas or ZonasCocina.CeldasActivas
	for slotId = 1, celdasActivas do
		self.celdas[slotId] = { slotId = slotId, entry = nil, respawnAt = nil }
	end
	return self
end

local function candidatosParaRareza(self, rareza)
	local regla = self.zona.rarezas[rareza]
	if not regla then
		return {}
	end
	local candidatos = {}
	local listaZona = (self.catalogo.PorZona and self.catalogo.PorZona[self.zonaId]) or self.catalogo.Lista
	for _, item in ipairs(listaZona) do
		if item.zona == self.zonaId and item.rareza == rareza and not self.activosPorId[item.id] then
			local ultimo = self.ultimoPuntoPorItem[item.id]
			local puntos = {}
			for _, punto in ipairs(self.zona.puntos) do
				local pesoZona = regla.pesosZona[punto.zona] or 0
				if pesoZona > 0 and not self.activosPorPunto[punto.id] and punto.id ~= ultimo then
					table.insert(puntos, { punto = punto, peso = pesoZona })
				end
			end
			if #puntos > 0 then
				table.insert(candidatos, { item = item, puntos = puntos })
			end
		end
	end
	return candidatos
end

function Apariciones:elegirSiguiente()
	local disponibles = {}
	for _, rareza in ipairs(self.catalogo.OrdenRarezas) do
		local candidatos = candidatosParaRareza(self, rareza)
		if #candidatos > 0 then
			table.insert(disponibles, { rareza = rareza, candidatos = candidatos, peso = self.zona.rarezas[rareza].peso })
		end
	end
	local elegida = elegirPonderado(self.rng, disponibles, function(opcion)
		return opcion.peso
	end)
	if not elegida then
		return nil, nil
	end
	local candidato = elegirPonderado(self.rng, elegida.candidatos, function()
		return 1
	end)
	local eleccionPunto = elegirPonderado(self.rng, candidato.puntos, function(pp)
		return pp.peso
	end)
	return candidato.item, eleccionPunto.punto, elegida.rareza
end

function Apariciones:ocuparCelda(slotId)
	local celda = self.celdas[slotId]
	if not celda or celda.entry then
		return nil
	end
	local item, punto, rareza = self:elegirSiguiente()
	if not item or not punto then
		return nil
	end
	local plantilla = self.plantillas:FindFirstChild(item.id)
	if not plantilla or not plantilla:IsA("Model") then
		table.insert(self.errores, "plantilla_ausente:" .. item.id)
		return nil
	end

	self.secuencia += 1
	local modelo = plantilla:Clone()
	modelo.Name = item.id
	modelo:PivotTo(CFrame.new(punto.posicion))
	modelo.Parent = self.folder

	local entry = {
		slotId = slotId,
		item = item,
		punto = punto,
		model = modelo,
		activa = true,
		fase = self.secuencia * 1.37,
		amplitud = item.rareza == "Legendario" and 0.2 or (item.rareza == "Epico" and 0.26 or 0.3),
		velocidadBob = item.rareza == "Legendario" and 1.7 or 2.1,
		velocidadGiro = item.rareza == "Legendario" and 82 or (item.rareza == "Epico" and 54 or (item.rareza == "Raro" and 44 or 36)),
		legendLight = modelo:FindFirstChild("LuzLegendaria", true),
		halfSize = modelo:GetExtentsSize() * 0.5,
	}
	modelo:SetAttribute("SlotId", slotId)
	modelo:SetAttribute("PuntoId", punto.id)
	modelo:SetAttribute("ZonaPunto", punto.zona)
	modelo:SetAttribute("CatalogoId", item.id)
	modelo:SetAttribute("Rareza", rareza)
	modelo:SetAttribute("Recolectado", false)

	self.ultimoPuntoPorItem[item.id] = punto.id
	self.activosPorId[item.id] = entry
	self.activosPorPunto[punto.id] = entry
	celda.entry = entry
	celda.respawnAt = nil
	table.insert(self.historial, {
		slotId = slotId,
		itemId = item.id,
		rareza = rareza,
		puntoId = punto.id,
		zona = punto.zona,
		secuencia = self.secuencia,
	})
	if #self.historial > 300 then
		table.remove(self.historial, 1)
	end
	return entry
end

function Apariciones:iniciar()
	local creados = 0
	for slotId = 1, #self.celdas do
		if self:ocuparCelda(slotId) then
			creados += 1
		end
	end
	return creados
end

function Apariciones:entrada(slotId)
	local celda = self.celdas[slotId]
	return celda and celda.entry or nil
end

function Apariciones:recoger(slotId, ahora)
	local celda = self.celdas[slotId]
	if not celda or not celda.entry then
		return nil
	end
	local entry = celda.entry
	local retirada = {
		slotId = entry.slotId,
		item = entry.item,
		punto = entry.punto,
		model = entry.model,
	}
	entry.activa = false
	self.activosPorId[entry.item.id] = nil
	self.activosPorPunto[entry.punto.id] = nil
	celda.entry = nil
	local regla = self.zona.rarezas[entry.item.rareza]
	celda.respawnAt = ahora + regla.demoraReaparicion
	entry.model:Destroy()
	return retirada
end

function Apariciones:actualizar(ahora)
	local nacidos = {}
	for _, celda in ipairs(self.celdas) do
		if not celda.entry and celda.respawnAt and ahora >= celda.respawnAt then
			local entry = self:ocuparCelda(celda.slotId)
			if entry then
				table.insert(nacidos, entry)
			else
				celda.respawnAt = ahora + 1
			end
		end
	end
	return nacidos
end

function Apariciones:animar(ahora)
	for _, celda in ipairs(self.celdas) do
		local entry = celda.entry
		if entry and entry.model.Parent then
			local y = entry.punto.posicion.Y + math.sin(ahora * entry.velocidadBob + entry.fase) * entry.amplitud
			local angle = ahora * math.rad(entry.velocidadGiro) + entry.fase
			entry.model:PivotTo(CFrame.new(entry.punto.posicion.X, y, entry.punto.posicion.Z) * CFrame.Angles(0, angle, 0))
			if entry.legendLight and entry.legendLight.Parent then
				entry.legendLight.Brightness = 3.45 + math.sin(ahora * 4.6 + entry.fase) * 1.05
			end
		end
	end
end

function Apariciones:proximoRespawn(ahora)
	local minimo = nil
	for _, celda in ipairs(self.celdas) do
		if not celda.entry and celda.respawnAt then
			local restante = math.max(0, celda.respawnAt - ahora)
			if minimo == nil or restante < minimo then
				minimo = restante
			end
		end
	end
	return minimo
end

function Apariciones:objetivoMasRaro()
	local mejor = nil
	for _, celda in ipairs(self.celdas) do
		local entry = celda.entry
		if entry then
			if not mejor or RANGO_RAREZA[entry.item.rareza] > RANGO_RAREZA[mejor.item.rareza] then
				mejor = entry
			end
		end
	end
	return mejor
end

function Apariciones:conteoActivo()
	local n = 0
	for _, celda in ipairs(self.celdas) do
		if celda.entry then
			n += 1
		end
	end
	return n
end

function Apariciones:instantanea(ahora)
	local activos = {}
	for _, celda in ipairs(self.celdas) do
		if celda.entry then
			table.insert(activos, {
				slotId = celda.entry.slotId,
				itemId = celda.entry.item.id,
				nombre = celda.entry.item.nombre,
				rareza = celda.entry.item.rareza,
				puntoId = celda.entry.punto.id,
				zonaPunto = celda.entry.punto.zona,
				posicion = celda.entry.punto.posicion,
			})
		end
	end
	table.sort(activos, function(a, b) return a.slotId < b.slotId end)
	return {
		activos = activos,
		activosCount = #activos,
		celdas = #self.celdas,
		puntos = #self.zona.puntos,
		siguienteEn = self:proximoRespawn(ahora),
		historial = self.historial,
		errores = self.errores,
	}
end

return Apariciones
