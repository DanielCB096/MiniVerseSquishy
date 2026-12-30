-- Vitrina
-- Exhibe automáticamente la colección del propietario en cuatro configuraciones
-- de datos: cocina (20 plazas), zoo (12), granja (12) y escuela (12). El mismo
-- constructor y posicionador sirve para todas; solo cambian catálogo de zona,
-- límites por rareza y distribución de estantes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local root = workspace:WaitForChild("SquishyMiniatura")
local vitrina = root:WaitForChild("VitrinaPersonal")
local vitrinaZoo = root:WaitForChild("Zoo"):WaitForChild("VitrinaZoo")
local vitrinaGranja = root:WaitForChild("Granja"):WaitForChild("VitrinaGranja")
local vitrinaEscuela = root:WaitForChild("Escuela"):WaitForChild("VitrinaEscuela")
local plantillas = ServerStorage:WaitForChild("SquishyMiniaturaPlantillas")
local plantillasZoo = ServerStorage:WaitForChild("ZooPlantillas")
local plantillasGranja = ServerStorage:WaitForChild("GranjaPlantillas")
local plantillasEscuela = ServerStorage:WaitForChild("EscuelaPlantillas")
local perfilEvent = ServerStorage:WaitForChild("SquishyEventos"):WaitForChild("PerfilActualizado") :: BindableEvent

local SHELF_TOPS = {
	Comun = 1.55,
	Raro = 4.75,
	Epico = 7.95,
	Legendario = 7.95,
}

local SCALES = {
	Comun = 0.58,
	Raro = 0.78,
	Epico = 0.9,
	Legendario = 0.98,
}

-- Cocina: 10 comunes / 6 raros / 3 épicos / 1 legendario (20 plazas)
local function posicionXCocina(rareza, indice)
	if rareza == "Comun" then
		return -8.55 + indice * 1.9
	elseif rareza == "Raro" then
		return -8.0 + indice * 3.2
	elseif rareza == "Epico" then
		return ({ -7.3, -3.9, 3.9 })[indice + 1] or 0
	end
	return 0
end

-- Zoo: 6 comunes / 4 raros / 1 épico + 1 legendario (12 plazas)
local function posicionXZoo(rareza, indice)
	if rareza == "Comun" then
		return -5.6 + indice * 2.24
	elseif rareza == "Raro" then
		return -4.8 + indice * 3.2
	elseif rareza == "Epico" then
		return -2.4
	elseif rareza == "Legendario" then
		return 2.4
	end
	return 0
end

-- Granja: misma distribución 6/4/1/1 que el zoo en 12 plazas.
local function posicionXGranja(rareza, indice)
	if rareza == "Comun" then
		return -5.5 + indice * 2.2
	elseif rareza == "Raro" then
		return -4.5 + indice * 3.0
	elseif rareza == "Epico" then
		return -2.6
	elseif rareza == "Legendario" then
		return 2.6
	end
	return 0
end

local VITRINAS = {
	{
		nombre = "cocina",
		zona = "cocina",
		model = vitrina,
		plantillas = plantillas,
		total = 20,
		limites = Catalogo.TotalesRarezaPorZona.cocina,
		posicionX = posicionXCocina,
		generacion = 0,
		exhibidos = vitrina:WaitForChild("Exhibidos"),
		caseCF = vitrina.WorldPivot,
	},
	{
		nombre = "zoo",
		zona = "zoo",
		model = vitrinaZoo,
		plantillas = plantillasZoo,
		total = Catalogo.TotalZoo,
		limites = Catalogo.TotalesRarezaPorZona.zoo,
		posicionX = posicionXZoo,
		generacion = 0,
		exhibidos = vitrinaZoo:WaitForChild("Exhibidos"),
		caseCF = vitrinaZoo.WorldPivot,
	},
	{
		nombre = "granja",
		zona = "granja",
		model = vitrinaGranja,
		plantillas = plantillasGranja,
		total = Catalogo.TotalGranja,
		limites = Catalogo.TotalesRarezaPorZona.granja,
		posicionX = posicionXGranja,
		generacion = 0,
		exhibidos = vitrinaGranja:WaitForChild("Exhibidos"),
		caseCF = vitrinaGranja.WorldPivot,
	},
	{
		nombre = "escuela",
		zona = "escuela",
		model = vitrinaEscuela,
		plantillas = plantillasEscuela,
		total = Catalogo.TotalEscuela,
		limites = Catalogo.TotalesRarezaPorZona.escuela,
		posicionX = posicionXGranja,
		generacion = 0,
		exhibidos = vitrinaEscuela:WaitForChild("Exhibidos"),
		caseCF = vitrinaEscuela.WorldPivot,
	},
}
for _, config in ipairs(VITRINAS) do
	config.caseRotation = config.caseCF.Rotation
end

local propietarioVitrina = nil

local function limpiarExhibidos(config)
	for _, child in ipairs(config.exhibidos:GetChildren()) do
		child:Destroy()
	end
end

local function crearExhibido(config, item, slotX, generacionActual)
	local template = config.plantillas:FindFirstChild(item.id)
	if not template or not template:IsA("Model") then
		return false
	end
	local factor = SCALES[item.rareza]
	local clone = template:Clone()
	clone.Name = item.nombre
	clone:SetAttribute("EnVitrina", true)
	clone:SetAttribute("CatalogoId", item.id)
	clone:SetAttribute("ZonaVitrina", config.zona)

	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CanQuery = false
			desc.CastShadow = false
		elseif desc:IsA("PointLight") then
			desc.Range = math.min(desc.Range, 7)
			desc.Brightness = desc.Brightness * 0.55
		end
	end

	clone:ScaleTo(factor)
	local pivotCF = clone:GetPivot()
	local bboxCF, bboxSize = clone:GetBoundingBox()
	local shelfTop = SHELF_TOPS[item.rareza]
	local targetCenter = config.caseCF * Vector3.new(slotX, shelfTop + bboxSize.Y * 0.5 + 0.035, 0)
	local relative = config.caseRotation * (bboxCF.Position - pivotCF.Position)
	local newPivotPosition = targetCenter - relative
	clone:PivotTo(CFrame.new(newPivotPosition) * config.caseRotation)
	clone.Parent = config.exhibidos

	if generacionActual ~= config.generacion then
		clone:Destroy()
		return false
	end
	return true
end

local function actualizarVitrina(player, owned)
	if propietarioVitrina == nil then
		propietarioVitrina = player.UserId
		for _, config in ipairs(VITRINAS) do
			config.model:SetAttribute("PropietarioVitrina", propietarioVitrina)
		end
	end
	if propietarioVitrina ~= player.UserId then
		return
	end

	for _, config in ipairs(VITRINAS) do
		config.generacion += 1
		local miGeneracion = config.generacion
		limpiarExhibidos(config)
		local contadorPorRareza = {}
		for _, rareza in ipairs(Catalogo.OrdenRarezas) do
			contadorPorRareza[rareza] = 0
		end

		local mostrados = 0
		local suma = 0
		for _, item in ipairs(Catalogo.PorZona[config.zona] or {}) do
			if owned[item.id] == true then
				suma += Catalogo.Rarezas[item.rareza].ingresoPorMinuto
				local rareza = item.rareza
				local indice = contadorPorRareza[rareza]
				local limite = config.limites[rareza] or 0
				if indice < limite then
					local slotX = config.posicionX(rareza, indice)
					contadorPorRareza[rareza] = indice + 1
					if crearExhibido(config, item, slotX, miGeneracion) then
						mostrados += 1
					end
				end
			end
		end

		if miGeneracion == config.generacion then
			config.model:SetAttribute("Exhibidos", mostrados)
			config.model:SetAttribute("Capacidad", config.total)
			config.model:SetAttribute("Zona", config.zona)
			config.model:SetAttribute("UltimaActualizacion", os.time())
			config.model:SetAttribute("IngresoExhibidoPorMinuto", suma)
		end
	end
end

perfilEvent.Event:Connect(function(player, owned)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or type(owned) ~= "table" then
		return
	end
	actualizarVitrina(player, owned)
end)

for _, config in ipairs(VITRINAS) do
	limpiarExhibidos(config)
	config.model:SetAttribute("Exhibidos", 0)
	config.model:SetAttribute("Capacidad", config.total)
	config.model:SetAttribute("Zona", config.zona)
end
