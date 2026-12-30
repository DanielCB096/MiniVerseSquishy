-- GranjaVisuales (Script de servidor)
-- Conecta los atributos autoritativos que MinijuegosCampo deja en las estaciones
-- con lo que ve el jugador: texto/habilitación del ProximityPrompt, brotes,
-- cultivos, agua de fugas y festejo. También da vida al molino, la rueda de agua
-- y los animales decorativos del corral. No modifica perfiles ni recompensas.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("MinijuegosCatalogo"))
local root = workspace:WaitForChild("SquishyMiniatura")
local granja = root:WaitForChild("Granja")
local carpetaEstaciones = granja:WaitForChild("Minijuegos")
local molino = granja:WaitForChild("Molino")
local rotor = molino:WaitForChild("Rotor")
local estanque = granja:WaitForChild("Estanque")
local ruedaAgua = estanque:WaitForChild("RuedaAgua")
local corral = granja:WaitForChild("Corral")
local animales = corral:FindFirstChild("Animales")

local estaciones = {}
local promptsPorId = {}
for _, descendant in ipairs(carpetaEstaciones:GetDescendants()) do
	if descendant:IsA("BasePart") then
		local id = descendant:GetAttribute("EstacionCampo")
		if type(id) == "string" and Catalogo.Estaciones[id] and estaciones[id] == nil then
			estaciones[id] = descendant
			promptsPorId[id] = descendant:FindFirstChild("PromptCampo", true)
		end
	end
end

local function mostrarGrupo(parte, prefijo, visible)
	local transparencia = visible and 0 or 1
	for _, child in ipairs(parte:GetChildren()) do
		if child:IsA("BasePart") and string.sub(child.Name, 1, #prefijo) == prefijo then
			child.Transparency = transparencia
		end
	end
end

local function actualizarEstacion(id, ahora, tiempoServidor)
	local parte = estaciones[id]
	local def = Catalogo.Estaciones[id]
	if not parte or not def then
		return
	end
	local estado = parte:GetAttribute("EstadoCampo")
	if estado ~= "trabajando" and estado ~= "completado" then
		estado = "idle"
	end
	local listoEn = tonumber(parte:GetAttribute("ListoEnCampo")) or 0
	local disponibleEn = tonumber(parte:GetAttribute("DisponibleEnCampo")) or 0
	local regada = parte:GetAttribute("RegadaCampo") == true
	local completado = estado == "completado" or parte:GetAttribute("CompletadoCampo") == true
	local etiquetas = def.etiquetas or {}
	local listo = estado == "trabajando" and ahora >= listoEn

	local prompt = promptsPorId[id]
	if prompt then
		local texto
		local habilitado
		if completado then
			texto = etiquetas.completado or "Completado"
			habilitado = false
		elseif estado == "trabajando" then
			if listo then
				texto = etiquetas.listo or "Recoger"
				habilitado = true
			elseif def.regarAdelanta > 0 and not regada then
				texto = etiquetas.regar or "Regar"
				habilitado = true
			else
				texto = string.format("%s %ds", etiquetas.trabajando or "Creciendo", math.max(1, math.ceil(listoEn - ahora)))
				habilitado = false
			end
		elseif ahora < disponibleEn then
			texto = string.format("%s %ds", etiquetas.esperando or "En pausa", math.max(1, math.ceil(disponibleEn - ahora)))
			habilitado = false
		else
			texto = etiquetas.iniciar or "Iniciar"
			habilitado = true
		end
		prompt.ActionText = texto
		prompt.Enabled = habilitado
	end

	if def.mecanica == "cultivar" then
		mostrarGrupo(parte, "SemillaVisual", estado == "idle" and ahora >= disponibleEn)
		mostrarGrupo(parte, "BroteVisual", estado == "trabajando" and not listo)
		mostrarGrupo(parte, "CultivoVisual", estado == "trabajando" and listo)
		mostrarGrupo(parte, "RegadoVisual", estado == "trabajando" and regada)
	elseif def.mecanica == "preparar" then
		mostrarGrupo(parte, "TrabajoVisual", estado == "trabajando" and not listo)
		mostrarGrupo(parte, "ListoVisual", estado == "trabajando" and listo)
	elseif def.mecanica == "reparar" then
		mostrarGrupo(parte, "AguaFuga", not completado)
	end

	local festejoHasta = tonumber(parte:GetAttribute("FestejoCampo")) or 0
	local festejando = tiempoServidor < festejoHasta
	for _, child in ipairs(parte:GetChildren()) do
		if child:IsA("ParticleEmitter") and child.Name == "Festejo" then
			child.Enabled = festejando
		end
	end
end

local rotorPos = rotor:GetPivot().Position
local ruedaPos = ruedaAgua:GetPivot().Position
local animalesBailarines = {}
if animales then
	for _, modelo in ipairs(animales:GetChildren()) do
		if modelo:IsA("Model") and modelo:GetAttribute("AnimalGranja") == true then
			table.insert(animalesBailarines, { modelo = modelo, base = modelo:GetPivot(), fase = #animalesBailarines * 1.37 })
		end
	end
end

local acumuladoVisual = 1
RunService.Heartbeat:Connect(function(dt)
	local ahora = os.time()
	local tiempoServidor = workspace:GetServerTimeNow()
	-- Animaciones continuas: molino, rueda de agua y animales del corral.
	rotor:PivotTo(CFrame.new(rotorPos) * CFrame.Angles(0, 0, tiempoServidor * 0.62))
	ruedaAgua:PivotTo(CFrame.new(ruedaPos) * CFrame.Angles(0, 0, -tiempoServidor * 0.78))
	for _, info in ipairs(animalesBailarines) do
		local salto = math.abs(math.sin(tiempoServidor * 1.65 + info.fase)) * 0.18
		info.modelo:PivotTo(info.base * CFrame.new(0, salto, 0))
	end
	-- Textos y visuales de estaciones se refrescan 7 veces por segundo.
	acumuladoVisual += dt
	if acumuladoVisual >= 0.14 then
		acumuladoVisual = 0
		for _, def in ipairs(Catalogo.OrdenEstaciones) do
			actualizarEstacion(def.id, ahora, tiempoServidor)
		end
	end
end)
