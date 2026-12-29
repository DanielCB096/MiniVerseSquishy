-- Coleccionable
-- Tres mini-squishys flotan y giran sobre los cojines. Al tocarlos:
-- desaparecen, hacen un destello propio (luces + onda expansiva) y +1 al contador.
-- Sin rarezas, sin vitrina y sin persistencia en esta prueba.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local root = workspace:WaitForChild("SquishyMiniatura")
local collectibleFolder = root:WaitForChild("Coleccionables")
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local counter = dataFolder:WaitForChild("Contador")

local collectibles = {}
local startedAt = os.clock()

for _, model in ipairs(collectibleFolder:GetChildren()) do
	if model:IsA("Model") then
		local body = model.PrimaryPart or model:FindFirstChild("Cuerpo")
		if body and body:IsA("BasePart") then
			table.insert(collectibles, {
				model = model,
				basePosition = model:GetAttribute("PosicionBase") or body.Position,
				phase = model:GetAttribute("Fase") or 0,
				amp = model:GetAttribute("AmplitudBob") or 0.28,
				bobSpeed = model:GetAttribute("VelocidadBob") or 2.1,
				spin = model:GetAttribute("VelocidadGiro") or 42,
				color = body.Color,
				radius = 1.15,
				collected = false,
			})
		end
	end
end

table.sort(collectibles, function(a, b)
	return a.model.Name < b.model.Name
end)

local function characterTouches(model, position, radius)
	local ok, boxCFrame, boxSize = pcall(function()
		return model:GetBoundingBox()
	end)
	if not ok or not boxCFrame or not boxSize then
		return false
	end
	local min = boxCFrame.Position - boxSize * 0.5
	local max = boxCFrame.Position + boxSize * 0.5
	local closest = Vector3.new(
		math.clamp(position.X, min.X, max.X),
		math.clamp(position.Y, min.Y, max.Y),
		math.clamp(position.Z, min.Z, max.Z)
	)
	return (closest - position).Magnitude <= radius
end

local function playGlowBurst(position, color)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 12
	light.Range = 24
	light.Shadows = false
	light.Parent = workspace.Terrain
	local lightHolder = Instance.new("Part")
	lightHolder.Name = "DestelloSquishy"
	lightHolder.Anchored = true
	lightHolder.CanCollide = false
	lightHolder.CanQuery = false
	lightHolder.CanTouch = false
	lightHolder.Transparency = 1
	lightHolder.Size = Vector3.new(0.1, 0.1, 0.1)
	lightHolder.Position = position
	lightHolder.Parent = workspace
	light.Parent = lightHolder

	local wave = Instance.new("Part")
	wave.Name = "OndaSquishy"
	wave.Shape = Enum.PartType.Ball
	wave.Material = Enum.Material.Neon
	wave.Color = color
	wave.Size = Vector3.new(1.4, 1.4, 1.4)
	wave.Position = position
	wave.Anchored = true
	wave.CanCollide = false
	wave.CanQuery = false
	wave.CanTouch = false
	wave.Parent = workspace

	TweenService:Create(wave, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(8, 8, 8),
		Transparency = 1,
	}):Play()
	TweenService:Create(light, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Brightness = 0,
	}):Play()
	Debris:AddItem(wave, 0.55)
	Debris:AddItem(lightHolder, 0.55)
end

local function collect(entry, position)
	if entry.collected then
		return
	end
	entry.collected = true
	counter.Value += 1
	entry.model:SetAttribute("Recolectado", true)
	playGlowBurst(position, entry.color)
	entry.model:Destroy()
end

RunService.Heartbeat:Connect(function()
	local now = os.clock() - startedAt
	for _, entry in ipairs(collectibles) do
		if not entry.collected and entry.model.Parent then
			local y = entry.basePosition.Y + math.sin(now * entry.bobSpeed + entry.phase) * entry.amp
			local angle = now * math.rad(entry.spin) + entry.phase
			local cf = CFrame.new(entry.basePosition.X, y, entry.basePosition.Z)
				* CFrame.Angles(0, angle, 0)
			entry.model:PivotTo(cf)

			local touched = false
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				if character then
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					if humanoid and humanoid.Health > 0 and characterTouches(character, cf.Position, entry.radius) then
						touched = true
						break
					end
				end
			end
			if touched then
				collect(entry, cf.Position)
			end
		end
	end
end)
