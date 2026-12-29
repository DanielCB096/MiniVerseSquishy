-- Vitrina
-- Exhibe automaticamente la coleccion del propietario de la vitrina en la mesa.
-- Tres estantes con capacidad fija: 10 comunes abajo, 6 raros en medio y
-- 3 epicos + 1 legendario arriba (20 plazas en total).
-- Prototipo de un jugador por servidor: la vitrina fisica muestra al primer jugador.
-- La coleccion y las monedas siguen siendo por UserId en Coleccion/Guardado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local root = workspace:WaitForChild("SquishyMiniatura")
local vitrina = root:WaitForChild("VitrinaPersonal")
local exhibidos = vitrina:WaitForChild("Exhibidos")
local plantillas = ServerStorage:WaitForChild("SquishyMiniaturaPlantillas")
local perfilEvent = ServerStorage:WaitForChild("SquishyEventos"):WaitForChild("PerfilActualizado") :: BindableEvent

-- WorldPivot es la base de la vitrina; no usar GetPivot(), que devuelve el
-- CFrame del PrimaryPart (el zocalo) y desplazaria los exhibidos 0.55 studs.
local caseCF = vitrina.WorldPivot
local caseRotation = caseCF.Rotation
local propietarioVitrina = nil
local generacion = 0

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

local function posicionX(rareza, indice)
	if rareza == "Comun" then
		return -8.55 + indice * 1.9
	elseif rareza == "Raro" then
		return -8.0 + indice * 3.2
	elseif rareza == "Epico" then
		return ({ -7.3, -3.9, 3.9 })[indice + 1] or 0
	end
	return 0
end

local function limpiarExhibidos()
	for _, child in ipairs(exhibidos:GetChildren()) do
		child:Destroy()
	end
end

local function crearExhibido(item, slotX, generacionActual)
	local template = plantillas:FindFirstChild(item.id)
	if not template or not template:IsA("Model") then
		return false
	end
	local factor = SCALES[item.rareza]
	local clone = template:Clone()
	clone.Name = item.nombre
	clone:SetAttribute("EnVitrina", true)
	clone:SetAttribute("CatalogoId", item.id)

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
	local targetCenter = caseCF * Vector3.new(slotX, shelfTop + bboxSize.Y * 0.5 + 0.035, 0)
	local relative = caseRotation * (bboxCF.Position - pivotCF.Position)
	local newPivotPosition = targetCenter - relative
	clone:PivotTo(CFrame.new(newPivotPosition) * caseRotation)
	clone.Parent = exhibidos

	-- Los efectos ya no pueden alterar la partida: son solo decoracion local al modelo.
	if generacionActual ~= generacion then
		clone:Destroy()
		return false
	end
	return true
end

local function actualizarVitrina(player, owned)
	if propietarioVitrina == nil then
		propietarioVitrina = player.UserId
		vitrina:SetAttribute("PropietarioVitrina", propietarioVitrina)
	end
	if propietarioVitrina ~= player.UserId then
		return
	end

	generacion += 1
	local miGeneracion = generacion
	limpiarExhibidos()
	local contadorPorRareza = {}
	for _, rareza in ipairs(Catalogo.OrdenRarezas) do
		contadorPorRareza[rareza] = 0
	end

	local mostrados = 0
	for _, item in ipairs(Catalogo.Lista) do
		if owned[item.id] == true then
			local rareza = item.rareza
			local indice = contadorPorRareza[rareza]
			local limite = Catalogo.Rarezas[rareza].total
			if indice < limite then
				local slotX = posicionX(rareza, indice)
				contadorPorRareza[rareza] = indice + 1
				if crearExhibido(item, slotX, miGeneracion) then
					mostrados += 1
				end
			end
		end
	end

	if miGeneracion == generacion then
		vitrina:SetAttribute("Exhibidos", mostrados)
		vitrina:SetAttribute("Capacidad", Catalogo.Total)
		vitrina:SetAttribute("UltimaActualizacion", os.time())
		vitrina:SetAttribute("IngresoExhibidoPorMinuto", (function()
			local suma = 0
			for _, item in ipairs(Catalogo.Lista) do
				if owned[item.id] == true then
					suma += Catalogo.Rarezas[item.rareza].ingresoPorMinuto
				end
			end
			return suma
		end)())
	end
end

perfilEvent.Event:Connect(function(player, owned)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or type(owned) ~= "table" then
		return
	end
	actualizarVitrina(player, owned)
end)

limpiarExhibidos()
vitrina:SetAttribute("Exhibidos", 0)
vitrina:SetAttribute("Capacidad", Catalogo.Total)
