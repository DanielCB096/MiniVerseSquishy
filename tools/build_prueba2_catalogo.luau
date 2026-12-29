-- Construye los 20 mini-squishys del catalogo usando SOLO primitivas.
-- Requiere ReplicatedStorage.CatalogoSquishys (fuente de datos).
-- Crea los modelos del mundo en Workspace y plantillas de exhibicion en ServerStorage.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local root = Workspace:WaitForChild("SquishyMiniatura")

local old = root:FindFirstChild("Coleccionables")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "Coleccionables"
folder.Parent = root

local oldTemplates = ServerStorage:FindFirstChild("SquishyMiniaturaPlantillas")
if oldTemplates then oldTemplates:Destroy() end
local templates = Instance.new("Folder")
templates.Name = "SquishyMiniaturaPlantillas"
templates.Parent = ServerStorage

local DARK = Color3.fromRGB(57, 43, 67)
local WHITE = Color3.fromRGB(255, 255, 255)
local PINK = Color3.fromRGB(255, 150, 181)
local ZERO = Vector3.new(0, 0, 0)
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

local function orb(model, baseCF, name, offset, size, color, material, rotation)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Shape = Enum.PartType.Ball
	part.Size = size
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Reflectance = 0.035
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = baseCF * CFrame.new(offset) * (rotation or CFrame.new())
	part.Parent = model
	return part
end

local function cylinder(model, baseCF, name, offset, size, color, material, rotation)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Shape = Enum.PartType.Cylinder
	part.Size = size
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Reflectance = 0.06
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = baseCF * CFrame.new(offset) * (rotation or CFrame.new())
	part.Parent = model
	return part
end

local function addSparkles(body, item, name, rate, speedMin, speedMax, sizeBig, lifetimeMin, lifetimeMax, colorA, colorB, rising)
	local particles = Instance.new("ParticleEmitter")
	particles.Name = name
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Rate = rate
	particles.Lifetime = NumberRange.new(lifetimeMin, lifetimeMax)
	particles.Speed = NumberRange.new(speedMin, speedMax)
	particles.SpreadAngle = rising and Vector2.new(28, 28) or Vector2.new(180, 180)
	particles.EmissionDirection = rising and Enum.NormalId.Top or Enum.NormalId.Front
	particles.Acceleration = rising and Vector3.new(0, 0.8, 0) or Vector3.new(0, 0, 0)
	particles.Drag = 1.2
	particles.Rotation = NumberRange.new(0, 360)
	particles.RotSpeed = NumberRange.new(-50, 50)
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.35, sizeBig),
		NumberSequenceKeypoint.new(1, 0),
	})
	particles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.65, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	particles.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, colorA),
		ColorSequenceKeypoint.new(1, colorB),
	})
	particles.LightEmission = 0.9
	particles.LightInfluence = 0
	particles.Parent = body
	return particles
end

local function addRarityVisuals(model, body, item)
	if item.rareza == "Raro" then
		local highlight = Instance.new("Highlight")
		highlight.Name = "BrilloSuave"
		highlight.FillColor = item.primario
		highlight.FillTransparency = 0.9
		highlight.OutlineColor = item.primario:Lerp(WHITE, 0.35)
		highlight.OutlineTransparency = 0.35
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = model
		local light = Instance.new("PointLight")
		light.Name = "LuzSuave"
		light.Color = item.primario:Lerp(WHITE, 0.25)
		light.Brightness = 0.45
		light.Range = 4.5
		light.Shadows = false
		light.Parent = body
	elseif item.rareza == "Epico" then
		local highlight = Instance.new("Highlight")
		highlight.Name = "AuraEpica"
		highlight.FillColor = item.primario
		highlight.FillTransparency = 0.82
		highlight.OutlineColor = item.acento
		highlight.OutlineTransparency = 0.15
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = model
		local light = Instance.new("PointLight")
		light.Name = "LuzEpica"
		light.Color = item.primario:Lerp(item.acento, 0.35)
		light.Brightness = 1.7
		light.Range = 8
		light.Shadows = false
		light.Parent = body
		addSparkles(body, item, "ParticulasEpicas", 5, 0.3, 0.8, 0.18, 0.9, 1.5, item.acento, item.primario, false)
	elseif item.rareza == "Legendario" then
		local highlight = Instance.new("Highlight")
		highlight.Name = "AuraLegendaria"
		highlight.FillColor = item.primario
		highlight.FillTransparency = 0.72
		highlight.OutlineColor = item.acento:Lerp(WHITE, 0.25)
		highlight.OutlineTransparency = 0.08
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = model
		local light = Instance.new("PointLight")
		light.Name = "LuzLegendaria"
		light.Color = Color3.fromRGB(255, 207, 116)
		light.Brightness = 3.6
		light.Range = 14
		light.Shadows = false
		light.Parent = body
		addSparkles(body, item, "ParticulasLegendarias", 10, 0.45, 1.15, 0.24, 1.1, 1.8, Color3.fromRGB(255, 238, 166), item.primario, false)
		addSparkles(body, item, "CoronaDeLuz", 6, 0.8, 1.6, 0.22, 1.3, 2.0, WHITE, item.acento, true)
	end
end

local function buildVisual(item)
	local model = Instance.new("Model")
	model.Name = item.id
	local base = CFrame.new(item.posicion)
	local P, S, A = item.primario, item.secundario, item.acento

	local function O(name, offset, size, color, material, rotation)
		return orb(model, base, name, offset, size, color, material, rotation)
	end
	local function eyes(sep, y, z, sx, sy, sz)
		for _, sign in ipairs({ -1, 1 }) do
			O("Ojo", Vector3.new(sep * sign, y, z), Vector3.new(sx, sy, sz), DARK, Enum.Material.SmoothPlastic)
			O("BrilloOjo", Vector3.new(sep * sign, y + sy * 0.22, z - sz * 0.55), Vector3.new(0.07, 0.07, 0.055), WHITE, Enum.Material.Neon)
		end
	end
	local function cheeks(sep, y, z, sx, sy, sz, color)
		for _, sign in ipairs({ -1, 1 }) do
			O("Mejilla", Vector3.new(sep * sign, y, z), Vector3.new(sx, sy, sz), color or PINK, Enum.Material.SmoothPlastic)
		end
	end

	local body
	local archetype = item.arquetipo

	if archetype == "Osito" then
		body = O("Cuerpo", ZERO, Vector3.new(2.2, 2.0, 2.0), P)
		eyes(0.49, 0.28, -0.9, 0.24, 0.3, 0.16)
		cheeks(0.76, 0.02, -0.74, 0.32, 0.17, 0.11)
		for _, sign in ipairs({ -1, 1 }) do
			O("Oreja", Vector3.new(0.68 * sign, 0.83, 0.05), Vector3.new(0.78, 0.78, 0.58), P)
			O("InteriorOreja", Vector3.new(0.68 * sign, 0.82, -0.2), Vector3.new(0.42, 0.42, 0.22), A)
		end
		O("Hocico", Vector3.new(0, -0.15, -0.9), Vector3.new(1.0, 0.72, 0.42), S)
		O("Nariz", Vector3.new(0, -0.03, -1.14), Vector3.new(0.28, 0.2, 0.18), DARK)
		O("Pancita", Vector3.new(0, -0.62, -0.72), Vector3.new(1.08, 0.56, 0.3), S)

	elseif archetype == "Conejito" then
		body = O("Cuerpo", Vector3.new(0, -0.08, 0), Vector3.new(2.05, 1.8, 1.95), P)
		for _, sign in ipairs({ -1, 1 }) do
			local rot = CFrame.Angles(0, 0, math.rad(-10 * sign))
			O("OrejaLarga", Vector3.new(0.45 * sign, 0.95, 0.03), Vector3.new(0.55, 1.3, 0.48), P, Enum.Material.SmoothPlastic, rot)
			O("InteriorOreja", Vector3.new(0.45 * sign, 0.96, -0.21), Vector3.new(0.28, 0.9, 0.22), S, Enum.Material.SmoothPlastic, rot)
		end
		eyes(0.42, 0.07, -0.91, 0.23, 0.29, 0.16)
		cheeks(0.68, -0.18, -0.75, 0.3, 0.16, 0.1)
		O("Colita", Vector3.new(0, -0.38, 0.95), Vector3.new(0.55, 0.55, 0.55), S)
		O("Pancita", Vector3.new(0, -0.5, -0.67), Vector3.new(0.9, 0.5, 0.3), S)

	elseif archetype == "Fresa" then
		body = O("Cuerpo", ZERO, Vector3.new(2.0, 2.1, 1.85), P)
		eyes(0.42, 0.0, -0.89, 0.23, 0.29, 0.16)
		cheeks(0.66, -0.24, -0.72, 0.28, 0.15, 0.1)
		for i = 0, 4 do
			local angle = i * math.pi * 2 / 5
			O("Hoja", Vector3.new(math.cos(angle) * 0.47, 0.96, math.sin(angle) * 0.38), Vector3.new(0.58, 0.35, 0.42), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, angle, math.rad(-12)))
		end
		O("Tallo", Vector3.new(0, 1.13, 0), Vector3.new(0.26, 0.34, 0.26), S)
		for _, seedPos in ipairs({ Vector3.new(-0.38, 0.52, -0.84), Vector3.new(0.38, 0.42, -0.84), Vector3.new(0.0, 0.34, -0.94), Vector3.new(-0.58, 0.12, -0.76), Vector3.new(0.58, 0.02, -0.76), Vector3.new(0.0, -0.55, -0.88) }) do
			O("Semilla", seedPos, Vector3.new(0.1, 0.16, 0.08), A)
		end

	elseif archetype == "Pollito" then
		body = O("Cuerpo", ZERO, Vector3.new(2.05, 2.0, 1.95), P)
		for _, sign in ipairs({ -1, 1 }) do
			O("Ala", Vector3.new(1.0 * sign, -0.08, 0.06), Vector3.new(0.48, 0.85, 0.78), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(18 * sign)))
			O("Pie", Vector3.new(0.43 * sign, -0.94, -0.25), Vector3.new(0.46, 0.2, 0.55), A)
		end
		eyes(0.45, 0.22, -0.9, 0.24, 0.3, 0.16)
		cheeks(0.71, -0.02, -0.76, 0.3, 0.16, 0.1)
		O("Pico", Vector3.new(0, 0.0, -1.0), Vector3.new(0.38, 0.24, 0.4), A)
		O("Copete", Vector3.new(-0.11, 1.03, 0.04), Vector3.new(0.34, 0.5, 0.34), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(16)))
		O("CopeteDos", Vector3.new(0.13, 1.02, 0.02), Vector3.new(0.28, 0.42, 0.3), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-18)))

	elseif archetype == "Nube" then
		body = O("Cuerpo", ZERO, Vector3.new(2.0, 1.65, 1.8), P)
		O("NubeIzquierda", Vector3.new(-0.8, 0.0, 0.08), Vector3.new(1.25, 1.25, 1.45), P)
		O("NubeDerecha", Vector3.new(0.85, 0.1, 0.08), Vector3.new(1.15, 1.15, 1.35), P)
		O("NubeArribaIzquierda", Vector3.new(-0.33, 0.5, 0.15), Vector3.new(1.3, 1.2, 1.4), S)
		O("NubeArribaDerecha", Vector3.new(0.38, 0.55, 0.15), Vector3.new(1.15, 1.1, 1.25), S)
		eyes(0.42, 0.08, -0.9, 0.23, 0.29, 0.16)
		cheeks(0.68, -0.18, -0.74, 0.3, 0.16, 0.1)
		O("Pancita", Vector3.new(0, -0.42, -0.73), Vector3.new(0.95, 0.46, 0.3), S)

	elseif archetype == "Gatito" then
		body = O("Cuerpo", ZERO, Vector3.new(2.2, 1.85, 2.0), P)
		for _, sign in ipairs({ -1, 1 }) do
			O("Oreja", Vector3.new(0.66 * sign, 0.8, 0.06), Vector3.new(0.78, 0.78, 0.62), P)
			O("InteriorOreja", Vector3.new(0.66 * sign, 0.8, -0.19), Vector3.new(0.42, 0.42, 0.22), PINK)
		end
		eyes(0.45, 0.12, -0.94, 0.23, 0.29, 0.15)
		cheeks(0.69, -0.16, -0.78, 0.32, 0.16, 0.11)
		O("Pancita", Vector3.new(0, -0.38, -0.84), Vector3.new(0.92, 0.72, 0.28), S)
		O("Colita", Vector3.new(0.95, -0.35, 0.7), Vector3.new(0.45, 0.45, 0.45), P)

	elseif archetype == "Pulpito" then
		body = O("Cabeza", Vector3.new(0, 0.2, 0), Vector3.new(2.0, 1.8, 1.95), P)
		for i = 0, 5 do
			local angle = i * math.pi * 2 / 6
			O("Tentaculo", Vector3.new(math.cos(angle) * 0.72, -0.68, math.sin(angle) * 0.56 - 0.08), Vector3.new(0.55, 0.65, 0.6), S)
			O("Ventosa", Vector3.new(math.cos(angle) * 0.85, -0.84, math.sin(angle) * 0.65 - 0.25), Vector3.new(0.25, 0.25, 0.18), A)
		end
		eyes(0.42, 0.3, -0.91, 0.23, 0.29, 0.16)
		cheeks(0.68, 0.02, -0.76, 0.3, 0.16, 0.1)
		O("BrilloCabeza", Vector3.new(-0.38, 0.7, -0.35), Vector3.new(0.36, 0.24, 0.22), S)

	elseif archetype == "Cerdito" then
		body = O("Cuerpo", ZERO, Vector3.new(2.1, 1.9, 2.0), P)
		for _, sign in ipairs({ -1, 1 }) do
			O("Oreja", Vector3.new(0.62 * sign, 0.83, 0.02), Vector3.new(0.56, 0.64, 0.42), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-24 * sign)))
		end
		eyes(0.43, 0.23, -0.92, 0.22, 0.28, 0.15)
		cheeks(0.74, -0.02, -0.75, 0.3, 0.16, 0.1)
		O("Hocico", Vector3.new(0, -0.2, -0.95), Vector3.new(0.95, 0.62, 0.5), S)
		for _, sign in ipairs({ -1, 1 }) do
			O("FosaNasal", Vector3.new(0.2 * sign, -0.18, -1.19), Vector3.new(0.12, 0.17, 0.08), A)
		end
		O("Pancita", Vector3.new(0, -0.57, -0.75), Vector3.new(1.05, 0.52, 0.3), S)
		O("Colita", Vector3.new(0, -0.25, 0.98), Vector3.new(0.4, 0.4, 0.4), S)

	elseif archetype == "Flor" then
		for i = 0, 5 do
			local angle = i * math.pi * 2 / 6
			O("Petalo", Vector3.new(math.cos(angle) * 0.69, math.sin(angle) * 0.69, 0.06), Vector3.new(0.85, 1.08, 0.72), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, angle - math.pi / 2))
		end
		body = O("Centro", Vector3.new(0, 0, -0.27), Vector3.new(1.25, 1.25, 1.2), S)
		eyes(0.29, 0.08, -0.85, 0.19, 0.25, 0.14)
		cheeks(0.43, -0.15, -0.77, 0.22, 0.13, 0.09)
		O("Tallo", Vector3.new(0, -1.12, 0.15), Vector3.new(0.42, 0.72, 0.4), A)
		for _, sign in ipairs({ -1, 1 }) do
			O("Hoja", Vector3.new(0.36 * sign, -1.16, 0.15), Vector3.new(0.55, 0.34, 0.36), A, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(35 * sign)))
		end

	elseif archetype == "Ranita" then
		body = O("Cuerpo", Vector3.new(0, -0.12, 0), Vector3.new(2.15, 1.65, 1.95), P)
		O("Pancita", Vector3.new(0, -0.38, -0.82), Vector3.new(1.35, 0.8, 0.32), S)
		for _, sign in ipairs({ -1, 1 }) do
			O("Parpado", Vector3.new(0.52 * sign, 0.62, -0.22), Vector3.new(0.8, 0.8, 0.78), P)
			O("OjoBlanco", Vector3.new(0.52 * sign, 0.64, -0.56), Vector3.new(0.55, 0.55, 0.34), WHITE)
			O("Pupila", Vector3.new(0.52 * sign, 0.65, -0.75), Vector3.new(0.24, 0.28, 0.16), DARK)
			O("BrilloOjo", Vector3.new(0.52 * sign, 0.72, -0.835), Vector3.new(0.08, 0.08, 0.06), WHITE, Enum.Material.Neon)
			O("Pata", Vector3.new(0.78 * sign, -0.78, -0.35), Vector3.new(0.62, 0.3, 0.72), P)
		end
		cheeks(0.72, -0.12, -0.81, 0.25, 0.14, 0.1, A)
		O("Boca", Vector3.new(0, -0.2, -0.985), Vector3.new(0.42, 0.1, 0.08), DARK)

	elseif archetype == "Sandia" then
		body = O("Cuerpo", ZERO, Vector3.new(2.15, 2.0, 2.0), P)
		O("RayaCentral", Vector3.new(0, 0.02, -0.91), Vector3.new(0.24, 1.65, 0.2), S)
		O("RayaIzquierda", Vector3.new(-0.57, 0.03, -0.8), Vector3.new(0.22, 1.5, 0.19), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(14)))
		O("RayaDerecha", Vector3.new(0.57, 0.03, -0.8), Vector3.new(0.22, 1.5, 0.19), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-14)))
		O("RayaTrasera", Vector3.new(0, 0.02, 0.91), Vector3.new(0.24, 1.62, 0.2), S)
		O("Rabito", Vector3.new(0, 1.05, 0.02), Vector3.new(0.3, 0.38, 0.3), S)
		eyes(0.43, 0.04, -0.93, 0.23, 0.29, 0.16)
		cheeks(0.69, -0.22, -0.75, 0.3, 0.16, 0.1)
		for _, seedPos in ipairs({ Vector3.new(-0.23, 0.55, -0.86), Vector3.new(0.22, 0.48, -0.87), Vector3.new(0.0, 0.31, -0.95), Vector3.new(0.0, -0.64, -0.88) }) do
			O("Semilla", seedPos, Vector3.new(0.11, 0.18, 0.09), DARK)
		end

	elseif archetype == "Dino" then
		body = O("Cuerpo", Vector3.new(0, 0, 0.04), Vector3.new(2.15, 1.9, 2.05), P)
		O("Pancita", Vector3.new(0, -0.24, -0.9), Vector3.new(1.35, 1.15, 0.32), S)
		O("Hocico", Vector3.new(0, -0.25, -1.0), Vector3.new(1.1, 0.72, 0.58), P)
		eyes(0.5, 0.27, -0.96, 0.24, 0.3, 0.16)
		cheeks(0.74, -0.03, -0.81, 0.28, 0.15, 0.1)
		for _, sign in ipairs({ -1, 1 }) do
			O("FosaNasal", Vector3.new(0.2 * sign, -0.2, -1.285), Vector3.new(0.11, 0.12, 0.08), DARK)
		end
		O("EspinaA", Vector3.new(0, 0.96, 0.08), Vector3.new(0.36, 0.58, 0.36), A)
		O("EspinaB", Vector3.new(0, 0.8, 0.48), Vector3.new(0.34, 0.56, 0.34), A)
		O("EspinaC", Vector3.new(0, 0.54, 0.78), Vector3.new(0.3, 0.5, 0.3), A)
		O("Cola", Vector3.new(0.82, -0.42, 0.78), Vector3.new(0.92, 0.58, 0.62), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-20)))
		O("ColitaFinal", Vector3.new(1.25, -0.57, 0.95), Vector3.new(0.5, 0.38, 0.45), P)

	elseif archetype == "Zorrito" then
		body = O("Cuerpo", Vector3.new(0, -0.05, 0), Vector3.new(2.1, 1.8, 2.0), P)
		for _, sign in ipairs({ -1, 1 }) do
			local rot = CFrame.Angles(0, 0, math.rad(-24 * sign))
			O("Oreja", Vector3.new(0.63 * sign, 0.8, 0.0), Vector3.new(0.56, 0.86, 0.48), P, Enum.Material.SmoothPlastic, rot)
			O("InteriorOreja", Vector3.new(0.63 * sign, 0.82, -0.18), Vector3.new(0.28, 0.48, 0.2), A, Enum.Material.SmoothPlastic, rot)
		end
		O("Hocico", Vector3.new(0, -0.23, -0.88), Vector3.new(1.05, 0.7, 0.5), S)
		eyes(0.45, 0.16, -0.93, 0.23, 0.29, 0.16)
		cheeks(0.69, -0.08, -0.76, 0.3, 0.16, 0.1)
		O("Nariz", Vector3.new(0, -0.1, -1.14), Vector3.new(0.3, 0.22, 0.22), A)
		O("Cola", Vector3.new(0.78, -0.25, 0.8), Vector3.new(0.9, 0.9, 1.32), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, math.rad(-28), 0))
		O("PuntaCola", Vector3.new(1.03, -0.02, 1.22), Vector3.new(0.64, 0.64, 0.7), S)
		O("Pancita", Vector3.new(0, -0.55, -0.74), Vector3.new(1.05, 0.56, 0.3), S)

	elseif archetype == "Pinguino" then
		body = O("Cuerpo", ZERO, Vector3.new(2.1, 2.0, 1.95), P)
		O("Pancita", Vector3.new(0, -0.12, -0.82), Vector3.new(1.42, 1.55, 0.48), S)
		for _, sign in ipairs({ -1, 1 }) do
			O("Ala", Vector3.new(1.0 * sign, -0.12, 0.06), Vector3.new(0.42, 1.0, 0.62), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-15 * sign)))
			O("Pie", Vector3.new(0.42 * sign, -0.96, -0.3), Vector3.new(0.5, 0.22, 0.58), A)
		end
		eyes(0.42, 0.32, -0.93, 0.23, 0.29, 0.16)
		cheeks(0.68, 0.04, -0.84, 0.28, 0.15, 0.1)
		O("Pico", Vector3.new(0, 0.06, -1.03), Vector3.new(0.4, 0.26, 0.46), A)
		O("BrilloPancita", Vector3.new(-0.2, 0.34, -1.035), Vector3.new(0.18, 0.18, 0.08), WHITE)

	elseif archetype == "Mariposa" then
		O("AlaSupIzq", Vector3.new(-0.69, 0.34, 0.06), Vector3.new(1.2, 1.04, 0.5), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(20)))
		O("AlaSupDer", Vector3.new(0.69, 0.34, 0.06), Vector3.new(1.2, 1.04, 0.5), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-20)))
		O("AlaInfIzq", Vector3.new(-0.52, -0.46, 0.05), Vector3.new(0.92, 0.84, 0.47), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-15)))
		O("AlaInfDer", Vector3.new(0.52, -0.46, 0.05), Vector3.new(0.92, 0.84, 0.47), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(15)))
		body = O("Cuerpo", Vector3.new(0, 0, -0.15), Vector3.new(0.5, 1.15, 0.56), A)
		for _, sign in ipairs({ -1, 1 }) do
			O("LunaresAlaSup", Vector3.new(0.82 * sign, 0.42, -0.2), Vector3.new(0.38, 0.38, 0.16), S)
			O("LunaresAlaInf", Vector3.new(0.58 * sign, -0.52, -0.17), Vector3.new(0.3, 0.3, 0.15), S)
			O("Antena", Vector3.new(0.18 * sign, 0.68, -0.08), Vector3.new(0.13, 0.48, 0.13), A, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-18 * sign)))
			O("PuntaAntena", Vector3.new(0.25 * sign, 0.92, -0.08), Vector3.new(0.2, 0.2, 0.2), S)
			O("Ojo", Vector3.new(0.17 * sign, 0.23, -0.405), Vector3.new(0.15, 0.21, 0.11), DARK)
			O("BrilloOjo", Vector3.new(0.17 * sign, 0.27, -0.46), Vector3.new(0.055, 0.055, 0.04), WHITE, Enum.Material.Neon)
		end
		cheeks(0.22, 0.02, -0.415, 0.14, 0.09, 0.07)

	elseif archetype == "Dulce" then
		body = O("Cuerpo", ZERO, Vector3.new(1.65, 1.45, 1.55), P)
		for _, sign in ipairs({ -1, 1 }) do
			O("Envoltura", Vector3.new(1.03 * sign, 0, 0.02), Vector3.new(1.05, 0.9, 0.86), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-18 * sign)))
			O("FranjaEnvoltura", Vector3.new(1.2 * sign, 0, 0.02), Vector3.new(0.22, 0.98, 0.94), A, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-18 * sign)))
			O("PuntaEnvoltura", Vector3.new(1.52 * sign, 0, 0.02), Vector3.new(0.32, 0.58, 0.58), S)
		end
		eyes(0.37, 0.1, -0.73, 0.22, 0.28, 0.15)
		cheeks(0.57, -0.14, -0.61, 0.24, 0.14, 0.1)

	elseif archetype == "Unicornio" then
		body = O("Cuerpo", ZERO, Vector3.new(2.1, 1.95, 2.0), P)
		for _, sign in ipairs({ -1, 1 }) do
			O("Oreja", Vector3.new(0.57 * sign, 0.94, 0.08), Vector3.new(0.55, 0.66, 0.45), P)
			O("InteriorOreja", Vector3.new(0.57 * sign, 0.94, -0.1), Vector3.new(0.28, 0.38, 0.2), PINK)
		end
		O("CuernoBase", Vector3.new(0, 1.05, -0.18), Vector3.new(0.5, 0.55, 0.5), A)
		O("CuernoMedio", Vector3.new(0, 1.28, -0.25), Vector3.new(0.39, 0.42, 0.39), A)
		O("CuernoPunta", Vector3.new(0, 1.45, -0.3), Vector3.new(0.28, 0.3, 0.28), A)
		for i, melena in ipairs({
			{ Vector3.new(0.34, 0.78, 0.28), 0.6, S },
			{ Vector3.new(-0.3, 0.72, 0.38), 0.56, PINK },
			{ Vector3.new(0.12, 0.42, 0.8), 0.6, S },
			{ Vector3.new(-0.32, 0.1, 0.82), 0.54, PINK },
			{ Vector3.new(0.4, 0.08, 0.78), 0.54, S },
		}) do
			O("Melena", melena[1], Vector3.new(melena[2], melena[2], melena[2]), melena[3])
		end
		eyes(0.45, 0.17, -0.93, 0.23, 0.29, 0.16)
		cheeks(0.69, -0.12, -0.77, 0.3, 0.16, 0.1)
		O("ColaArcoirisUno", Vector3.new(0.82, -0.28, 0.72), Vector3.new(0.52, 0.52, 0.52), PINK)
		O("ColaArcoirisDos", Vector3.new(1.03, -0.04, 0.92), Vector3.new(0.5, 0.5, 0.5), S)
		O("ColaArcoirisTres", Vector3.new(0.9, -0.55, 0.95), Vector3.new(0.46, 0.46, 0.46), A)
		O("DestelloPecho", Vector3.new(0, -0.32, -0.95), Vector3.new(0.34, 0.34, 0.12), A, Enum.Material.Neon)

	elseif archetype == "Dragon" then
		body = O("Cuerpo", ZERO, Vector3.new(2.15, 1.9, 2.05), P)
		O("Pancita", Vector3.new(0, -0.25, -0.87), Vector3.new(1.35, 1.15, 0.32), S)
		O("Hocico", Vector3.new(0, -0.18, -0.96), Vector3.new(1.1, 0.7, 0.6), P)
		eyes(0.48, 0.29, -0.95, 0.24, 0.3, 0.16)
		cheeks(0.74, 0.0, -0.8, 0.28, 0.15, 0.1)
		for _, sign in ipairs({ -1, 1 }) do
			O("FosaNasal", Vector3.new(0.2 * sign, -0.14, -1.27), Vector3.new(0.11, 0.12, 0.08), DARK)
			O("Cuerno", Vector3.new(0.42 * sign, 0.92, 0.12), Vector3.new(0.32, 0.68, 0.32), S, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-15 * sign)))
			O("Ala", Vector3.new(1.0 * sign, 0.0, 0.55), Vector3.new(1.0, 1.15, 0.32), A, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(22 * sign)))
		end
		O("Crester", Vector3.new(0, 0.88, 0.22), Vector3.new(0.36, 0.52, 0.36), S)
		O("CresterDos", Vector3.new(0, 0.68, 0.62), Vector3.new(0.32, 0.46, 0.32), S)
		O("Cola", Vector3.new(0.8, -0.42, 0.74), Vector3.new(0.9, 0.52, 0.58), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-20)))
		O("ColaFinal", Vector3.new(1.24, -0.56, 0.9), Vector3.new(0.48, 0.36, 0.42), P)

	elseif archetype == "Estrella" then
		for i = 0, 4 do
			local angle = math.rad(90 + i * 72)
			local dir = Vector3.new(math.cos(angle), math.sin(angle), 0)
			O("BrazoEstrella", dir * 0.78 + Vector3.new(0, 0, 0.04), Vector3.new(0.62, 1.32, 0.58), P, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, angle - math.pi / 2))
			O("PuntaEstrella", dir * 1.37 + Vector3.new(0, 0, 0.02), Vector3.new(0.32, 0.32, 0.3), A)
		end
		body = O("Centro", Vector3.new(0, 0, -0.06), Vector3.new(1.48, 1.48, 1.45), S)
		eyes(0.31, 0.09, -0.72, 0.2, 0.26, 0.15)
		cheeks(0.46, -0.13, -0.64, 0.24, 0.13, 0.1)
		O("Corazon", Vector3.new(0, -0.35, -0.73), Vector3.new(0.22, 0.2, 0.12), A, Enum.Material.Neon)

	elseif archetype == "Rey" then
		body = O("Cuerpo", ZERO, Vector3.new(2.2, 2.0, 2.0), P)
		for _, sign in ipairs({ -1, 1 }) do
			O("Oreja", Vector3.new(0.68 * sign, 0.83, 0.05), Vector3.new(0.78, 0.78, 0.58), P)
			O("InteriorOreja", Vector3.new(0.68 * sign, 0.82, -0.2), Vector3.new(0.42, 0.42, 0.22), A)
		end
		O("Hocico", Vector3.new(0, -0.15, -0.9), Vector3.new(1.0, 0.72, 0.42), S)
		eyes(0.47, 0.25, -0.91, 0.24, 0.3, 0.16)
		cheeks(0.74, 0.0, -0.75, 0.3, 0.16, 0.1, A)
		O("Nariz", Vector3.new(0, -0.04, -1.135), Vector3.new(0.27, 0.19, 0.18), A)
		O("Pancita", Vector3.new(0, -0.58, -0.74), Vector3.new(1.12, 0.6, 0.32), S)
		local crownColor = P:Lerp(Color3.fromRGB(221, 143, 34), 0.42)
		cylinder(model, base, "BaseCorona", Vector3.new(0, 1.08, -0.03), Vector3.new(0.3, 1.08, 1.08), crownColor, Enum.Material.SmoothPlastic, UPRIGHT)
		O("PuntaCoronaCentro", Vector3.new(0, 1.4, -0.03), Vector3.new(0.38, 0.58, 0.38), crownColor)
		for _, sign in ipairs({ -1, 1 }) do
			O("PuntaCoronaLado", Vector3.new(0.38 * sign, 1.35, -0.03), Vector3.new(0.32, 0.48, 0.32), crownColor)
			O("PerlaCorona", Vector3.new(0.48 * sign, 1.24, -0.3), Vector3.new(0.17, 0.17, 0.17), S, Enum.Material.Neon)
		end
		O("GemaCorona", Vector3.new(0, 1.1, -0.605), Vector3.new(0.23, 0.27, 0.12), A, Enum.Material.Neon)
		for _, side in ipairs({ -1, 1 }) do
			O("Ruff", Vector3.new(0.46 * side, -0.72, -0.56), Vector3.new(0.65, 0.4, 0.5), S)
		end
		O("RuffCentro", Vector3.new(0, -0.78, -0.63), Vector3.new(0.65, 0.42, 0.48), S)
	else
		error("Arquetipo sin constructor: " .. tostring(archetype))
	end

	model.PrimaryPart = body
	model.WorldPivot = base
	addRarityVisuals(model, body, item)

	model:SetAttribute("CatalogoId", item.id)
	model:SetAttribute("Nombre", item.nombre)
	model:SetAttribute("Rareza", item.rareza)
	model:SetAttribute("PosicionBase", item.posicion)
	model:SetAttribute("Fase", item.orden * 1.37)
	model:SetAttribute("AmplitudBob", item.rareza == "Legendario" and 0.2 or (item.rareza == "Epico" and 0.26 or 0.3))
	model:SetAttribute("VelocidadBob", item.rareza == "Legendario" and 1.7 or 2.1)
	model:SetAttribute("VelocidadGiro", item.rareza == "Legendario" and 82 or (item.rareza == "Epico" and 54 or (item.rareza == "Raro" and 44 or 36)))
	model:SetAttribute("Recolectado", false)
	return model
end

local built = 0
for _, item in ipairs(Catalogo.Lista) do
	local model = buildVisual(item)
	model.Parent = folder
	local template = model:Clone()
	template.Name = item.id
	template:SetAttribute("EsPlantilla", true)
	template.Parent = templates
	built += 1
end

return string.format("Catalogo construido: %d mini-squishys y %d plantillas.", built, #templates:GetChildren())
