-- ZooAtracciones (Script de servidor)
-- Mueve carrusel y rueda de la fortuna, pasea a Tortuga Tarta cuando alguien
-- se monta y permite alimentar a Vaca Pastel con el prompt del servidor.
-- Sin confianza en el cliente: los prompts y el asiento viven en el servidor.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local root = workspace:WaitForChild("SquishyMiniatura")
local zoo = root:WaitForChild("Zoo")
local atracciones = zoo:WaitForChild("Atracciones")
local carrusel = atracciones:WaitForChild("Carrusel")
local giro = carrusel:WaitForChild("Giro")
local rueda = atracciones:WaitForChild("RuedaFortuna")
local ruedaGiro = rueda:WaitForChild("Rueda")
local tortuga = atracciones:WaitForChild("TortugaTarta")
local asiento = tortuga:WaitForChild("Asiento")
local promptMontar = asiento:WaitForChild("MontarTortuga") :: ProximityPrompt
local vaca = atracciones:WaitForChild("VacaPastelGrande")
local bocaVaca = vaca:WaitForChild("Boca")
local promptComer = bocaVaca:WaitForChild("AlimentarVaca") :: ProximityPrompt
local corazones = bocaVaca:WaitForChild("Corazones") :: ParticleEmitter

local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local sonidoZoo = dataFolder:FindFirstChild("SonidoZoo")
if not (sonidoZoo and sonidoZoo:IsA("RemoteEvent")) then
	if sonidoZoo then
		sonidoZoo:Destroy()
	end
	sonidoZoo = Instance.new("RemoteEvent")
	sonidoZoo.Name = "SonidoZoo"
	sonidoZoo.Parent = dataFolder
end

local carBase = giro.WorldPivot
local carTotal = 0
local carVelocidad = math.rad(24) -- 24 grados por segundo

local ruedaBase = ruedaGiro.WorldPivot
local ruedaTotal = 0
local ruedaVelocidad = math.rad(15) -- 15 grados por segundo

-- Con PrimaryPart, Model:GetPivot() usa el CFrame del cuerpo; PivotTo mueve ese
-- mismo pivote. No usar WorldPivot aquí o la tortuga se hundiría dos studs.
local tortugaInicial = tortuga:GetPivot().Position
local tortugaCentro = tortugaInicial - Vector3.new(6.8, 0, 0)
local tortugaAngulo = 0
local tortugaVelocidad = 0.30 -- rad/s mientras hay jinete
local tortugaVueltas = 0
local tortugaJineteActual = ""

local ultimaAlimentacion = {}
local alimentando = false

local function montarTortuga(player)
	if asiento.Occupant ~= nil then
		return false, "asiento_ocupado"
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false, "sin_personaje"
	end
	asiento:Sit(humanoid)
	tortuga:SetAttribute("Jinete", player.Name)
	return true, "montado"
end

local function alimentarVaca(player)
	local ahora = os.clock()
	local anterior = ultimaAlimentacion[player.UserId] or -100
	if ahora - anterior < 1.5 then
		return false, "en_cooldown"
	end
	ultimaAlimentacion[player.UserId] = ahora
	local total = (vaca:GetAttribute("Alimentaciones") or 0) + 1
	vaca:SetAttribute("Alimentaciones", total)
	vaca:SetAttribute("UltimoAlimentador", player.Name)
	sonidoZoo:FireClient(player, "alimentar")
	task.delay(0.22, function()
		sonidoZoo:FireClient(player, "soltar")
	end)
	if not alimentando then
		alimentando = true
		corazones.Enabled = true
		vaca:ScaleTo(0.88)
		task.delay(0.16, function()
			vaca:ScaleTo(1.0)
		end)
		task.delay(0.48, function()
			corazones.Enabled = false
			alimentando = false
		end)
	end
	return true, "alimentada", total
end

promptMontar.Triggered:Connect(function(player)
	montarTortuga(player)
end)

promptComer.Triggered:Connect(function(player)
	alimentarVaca(player)
end)

-- Alimentar unas 3 veces por vuelta completa.
local function detectarJinete()
	local occupant = asiento.Occupant
	local nombre = ""
	if occupant then
		local character = occupant.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if player then
			nombre = player.Name
		end
	end
	if nombre ~= tortugaJineteActual then
		tortugaJineteActual = nombre
		tortuga:SetAttribute("Jinete", nombre)
	end
end

local attrAcum = 0
RunService.Heartbeat:Connect(function(dt)
	local step = math.clamp(dt, 0, 0.1)
	carTotal += step * carVelocidad
	ruedaTotal += step * ruedaVelocidad
	giro:PivotTo(carBase * CFrame.Angles(0, carTotal % (2 * math.pi), 0))
	ruedaGiro:PivotTo(ruedaBase * CFrame.Angles(0, 0, ruedaTotal % (2 * math.pi)))

	detectarJinete()
	if asiento.Occupant ~= nil then
		tortugaAngulo += step * tortugaVelocidad
		local a = tortugaAngulo
		local pos = tortugaCentro + Vector3.new(math.cos(a) * 6.8, 0, math.sin(a) * 4.4)
		local tangente = Vector3.new(-math.sin(a) * 6.8, 0, math.cos(a) * 4.4)
		tortuga:PivotTo(CFrame.lookAt(pos, pos + tangente))
		local vueltas = math.floor(tortugaAngulo / (2 * math.pi))
		if vueltas > tortugaVueltas then
			tortugaVueltas = vueltas
			tortuga:SetAttribute("Vueltas", tortugaVueltas)
		end
	end

	attrAcum += step
	if attrAcum >= 0.1 then
		attrAcum = 0
		carrusel:SetAttribute("Angulo", math.deg(carTotal % (2 * math.pi)))
		carrusel:SetAttribute("Vueltas", math.floor(carTotal / (2 * math.pi)))
		rueda:SetAttribute("Angulo", math.deg(ruedaTotal % (2 * math.pi)))
		rueda:SetAttribute("Vueltas", math.floor(ruedaTotal / (2 * math.pi)))
		tortuga:SetAttribute("Angulo", math.deg(tortugaAngulo % (2 * math.pi)))
	end
end)

-- Diagnóstico y fixtures SOLO en Studio (ServerStorage no se replica al cliente).
if RunService:IsStudio() then
	local old = ServerStorage:FindFirstChild("ZooDebug")
	if old then
		old:Destroy()
	end
	local bridge = Instance.new("BindableFunction")
	bridge.Name = "ZooDebug"
	bridge.Parent = ServerStorage
	bridge.OnInvoke = function(accion, userId)
		local player = nil
		if userId then
			player = Players:GetPlayerByUserId(userId)
		end
		if not player then
			player = Players:GetPlayers()[1]
		end
		if accion == "Estado" then
			return {
				carrusel = { angulo = carrusel:GetAttribute("Angulo"), vueltas = carrusel:GetAttribute("Vueltas"), funcional = carrusel:GetAttribute("Funcional") },
				rueda = { angulo = rueda:GetAttribute("Angulo"), vueltas = rueda:GetAttribute("Vueltas"), funcional = rueda:GetAttribute("Funcional") },
				tortuga = { jinete = tortuga:GetAttribute("Jinete"), vueltas = tortuga:GetAttribute("Vueltas"), ocupante = asiento.Occupant ~= nil, posicion = tortuga:GetPivot().Position, funcional = tortuga:GetAttribute("Funcional") },
				vaca = { alimentaciones = vaca:GetAttribute("Alimentaciones"), ultimo = vaca:GetAttribute("UltimoAlimentador"), funcional = vaca:GetAttribute("Funcional") },
			}
		elseif accion == "Montar" and player then
			local ok, motivo = montarTortuga(player)
			return { ok = ok, motivo = motivo }
		elseif accion == "Alimentar" and player then
			local ok, motivo, total = alimentarVaca(player)
			return { ok = ok, motivo = motivo, total = total }
		end
		return { ok = false, error = "accion_desconocida" }
	end
end
