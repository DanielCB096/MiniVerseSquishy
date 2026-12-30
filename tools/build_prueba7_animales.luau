-- Genera las 12 plantillas de squishys animales del Zoo (prueba 7) en
-- ServerStorage.ZooPlantillas. Son primitivas pastel propias, sin assets externos.
-- El catálogo aporta colores, rareza, arquetipo y nombre; este script solo dibuja.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))

local old = ServerStorage:FindFirstChild("ZooPlantillas")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "ZooPlantillas"
folder.Parent = ServerStorage

local DARK = Color3.fromRGB(72, 53, 88)
local WHITE = Color3.fromRGB(255, 255, 255)
local PINK = Color3.fromRGB(255, 150, 181)
local GOLD = Color3.fromRGB(248, 204, 116)
local MINT = Color3.fromRGB(166, 230, 199)
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

local function ball(model, base, name, offset, size, color, material, rotation)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Shape = Enum.PartType.Ball
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Reflectance = 0.04
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = base * CFrame.new(offset) * (rotation or CFrame.new())
	p.Parent = model
	return p
end

local function cyl(model, base, name, offset, size, color, material, rotation)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Shape = Enum.PartType.Cylinder
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Reflectance = 0.06
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = base * CFrame.new(offset) * (rotation or UPRIGHT)
	p.Parent = model
	return p
end

local function block(model, base, name, offset, size, color, material, rotation)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = base * CFrame.new(offset) * (rotation or CFrame.new())
	p.Parent = model
	return p
end

local function ojos(model, base, y, z, sep, size, color)
	for i, sx in ipairs({ -1, 1 }) do
		ball(model, base, "Ojo_" .. i, Vector3.new(sx * sep, y, z), size or Vector3.new(0.18, 0.23, 0.12), color or DARK, Enum.Material.SmoothPlastic)
	end
end

local function brilloOjo(model, base, y, z, sep)
	for i, sx in ipairs({ -1, 1 }) do
		ball(model, base, "BrilloOjo_" .. i, Vector3.new(sx * sep - 0.04, y + 0.06, z - 0.06), Vector3.new(0.07, 0.07, 0.05), WHITE, Enum.Material.SmoothPlastic)
	end
end

local function patas(model, base, color, x, y, z, size)
	local idx = 0
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			idx += 1
			ball(model, base, "Patita_" .. idx, Vector3.new(sx * x, y, sz * z), size, color, Enum.Material.SmoothPlastic)
		end
	end
end

local function addSparkles(body, name, rate, speedMin, speedMax, sizeBig, lifeMin, lifeMax, colorA, colorB, rising)
	local pe = Instance.new("ParticleEmitter")
	pe.Name = name
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Rate = rate
	pe.Lifetime = NumberRange.new(lifeMin, lifeMax)
	pe.Speed = NumberRange.new(speedMin, speedMax)
	pe.SpreadAngle = rising and Vector2.new(28, 28) or Vector2.new(180, 180)
	pe.EmissionDirection = rising and Enum.NormalId.Top or Enum.NormalId.Front
	pe.Acceleration = rising and Vector3.new(0, 0.8, 0) or Vector3.new(0, 0, 0)
	pe.Drag = 1.2
	pe.Rotation = NumberRange.new(0, 360)
	pe.RotSpeed = NumberRange.new(-50, 50)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.04), NumberSequenceKeypoint.new(0.35, sizeBig), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.65, 0.3), NumberSequenceKeypoint.new(1, 1) })
	pe.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colorA), ColorSequenceKeypoint.new(1, colorB) })
	pe.LightEmission = 0.9
	pe.LightInfluence = 0
	pe.Parent = body
	return pe
end

local function rarityVisuals(model, body, item)
	if item.rareza == "Raro" then
		local h = Instance.new("Highlight")
		h.Name = "BrilloSuave"
		h.FillColor = item.primario
		h.FillTransparency = 0.9
		h.OutlineColor = item.primario:Lerp(WHITE, 0.35)
		h.OutlineTransparency = 0.35
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = model
		local l = Instance.new("PointLight")
		l.Name = "LuzSuave"
		l.Color = item.primario:Lerp(WHITE, 0.25)
		l.Brightness = 0.45
		l.Range = 4.5
		l.Shadows = false
		l.Parent = body
	elseif item.rareza == "Epico" then
		local h = Instance.new("Highlight")
		h.Name = "AuraEpica"
		h.FillColor = item.primario
		h.FillTransparency = 0.82
		h.OutlineColor = item.acento
		h.OutlineTransparency = 0.15
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = model
		local l = Instance.new("PointLight")
		l.Name = "LuzEpica"
		l.Color = item.primario:Lerp(item.acento, 0.35)
		l.Brightness = 1.7
		l.Range = 8
		l.Shadows = false
		l.Parent = body
		addSparkles(body, "ParticulasEpicas", 5, 0.3, 0.8, 0.18, 0.9, 1.5, item.acento, item.primario, false)
	elseif item.rareza == "Legendario" then
		local h = Instance.new("Highlight")
		h.Name = "AuraLegendaria"
		h.FillColor = item.primario
		h.FillTransparency = 0.72
		h.OutlineColor = item.acento:Lerp(WHITE, 0.25)
		h.OutlineTransparency = 0.08
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = model
		local l = Instance.new("PointLight")
		l.Name = "LuzLegendaria"
		l.Color = Color3.fromRGB(255, 207, 116)
		l.Brightness = 3.6
		l.Range = 14
		l.Shadows = false
		l.Parent = body
		addSparkles(body, "ParticulasLegendarias", 10, 0.45, 1.15, 0.24, 1.1, 1.8, Color3.fromRGB(255, 238, 166), item.primario, false)
		addSparkles(body, "CoronaDeLuz", 6, 0.8, 1.6, 0.22, 1.3, 2.0, WHITE, item.acento, true)
	end
end

local function construir(item)
	local model = Instance.new("Model")
	model.Name = item.id
	local base = CFrame.new(item.posicion)
	local body
	local a = item.arquetipo

	if a == "Vaca" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.75, 1.4, 2.05), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.28, -0.96), Vector3.new(1.25, 1.15, 1.18), item.primario, Enum.Material.Fabric)
		ball(model, base, "Hocico", Vector3.new(0, 0.10, -1.55), Vector3.new(0.88, 0.55, 0.44), item.secundario, Enum.Material.Fabric)
		ball(model, base, "Mancha_1", Vector3.new(-0.52, 0.55, 0.22), Vector3.new(0.72, 0.32, 0.8), item.acento, Enum.Material.Fabric)
		ball(model, base, "Mancha_2", Vector3.new(0.5, 0.48, -0.3), Vector3.new(0.62, 0.3, 0.66), Color3.fromRGB(196, 174, 240), Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.72, 0.84, -0.84), Vector3.new(0.45, 0.32, 0.32), item.primario, Enum.Material.Fabric)
			ball(model, base, "Cuernito_" .. i, Vector3.new(sx * 0.45, 0.98, -0.91), Vector3.new(0.22, 0.34, 0.22), item.acento, Enum.Material.SmoothPlastic)
			ball(model, base, "Narina_" .. i, Vector3.new(sx * 0.2, 0.07, -1.77), Vector3.new(0.12, 0.1, 0.08), Color3.fromRGB(203, 132, 158), Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.39, -1.48, 0.34, Vector3.new(0.18, 0.22, 0.12))
		brilloOjo(model, base, 0.39, -1.48, 0.34)
		patas(model, base, item.primario, 0.5, -0.75, 0.58, Vector3.new(0.42, 0.52, 0.44))
		ball(model, base, "Cola", Vector3.new(0, 0.25, 1.08), Vector3.new(0.26, 0.75, 0.26), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cascabel", Vector3.new(0, 0.48, -0.7), Vector3.new(0.36, 0.36, 0.26), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "Oveja" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.7, 1.35, 1.8), item.primario, Enum.Material.Fabric)
		for i, def in ipairs({
			{ Vector3.new(-0.62, 0.35, 0.15), 0.95 },
			{ Vector3.new(0.62, 0.33, 0.12), 0.95 },
			{ Vector3.new(0, 0.56, 0.45), 1.05 },
			{ Vector3.new(0, 0.42, -0.52), 1.0 },
			{ Vector3.new(-0.46, 0.12, 0.62), 0.85 },
		}) do
			ball(model, base, "NubeLana_" .. i, def[1], Vector3.new(def[2], def[2] * 0.9, def[2]), item.primario:Lerp(WHITE, 0.25), Enum.Material.Fabric)
		end
		ball(model, base, "Carita", Vector3.new(0, 0.08, -0.88), Vector3.new(1.02, 0.92, 0.84), item.secundario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.67, 0.38, -0.82), Vector3.new(0.38, 0.24, 0.28), item.secundario, Enum.Material.Fabric)
		end
		ojos(model, base, 0.22, -1.29, 0.26, Vector3.new(0.16, 0.2, 0.11))
		brilloOjo(model, base, 0.22, -1.29, 0.26)
		ball(model, base, "Nariz", Vector3.new(0, 0.02, -1.31), Vector3.new(0.14, 0.1, 0.1), item.acento, Enum.Material.SmoothPlastic)
		patas(model, base, item.secundario:Lerp(DARK, 0.15), 0.45, -0.66, 0.48, Vector3.new(0.32, 0.52, 0.32))

	elseif a == "Poni" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.45, 1.25, 2.0), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cuello", Vector3.new(0, 0.45, -0.72), Vector3.new(0.82, 1.1, 0.85), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.73, -1.12), Vector3.new(0.98, 0.92, 1.1), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Hocico", Vector3.new(0, 0.58, -1.62), Vector3.new(0.7, 0.55, 0.52), item.secundario, Enum.Material.SmoothPlastic)
		for i, def in ipairs({
			Vector3.new(0, 1.22, -1.04),
			Vector3.new(0, 1.18, -0.68),
			Vector3.new(0, 1.04, -0.32),
			Vector3.new(0, 0.85, 0.06),
			Vector3.new(0, 0.65, 0.43),
		}) do
			ball(model, base, "Crin_" .. i, def, Vector3.new(0.52, 0.48, 0.46), item.acento, Enum.Material.Fabric)
		end
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.38, 1.15, -0.86), Vector3.new(0.28, 0.48, 0.28), item.primario, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.8, -1.65, 0.31, Vector3.new(0.18, 0.22, 0.12))
		brilloOjo(model, base, 0.8, -1.65, 0.31)
		for i, sx in ipairs({ -1, 1 }) do
			for j, sz in ipairs({ -1, 1 }) do
				cyl(model, base, "Pata_" .. i .. "_" .. j, Vector3.new(sx * 0.47, -0.8, sz * 0.6), Vector3.new(0.75, 0.27, 0.27), item.primario, Enum.Material.SmoothPlastic)
			end
		end
		ball(model, base, "Cola", Vector3.new(0, 0.2, 1.05), Vector3.new(0.34, 0.95, 0.38), item.acento, Enum.Material.Fabric)

	elseif a == "Patito" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.04, 0), Vector3.new(1.66, 1.35, 1.9), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.63, -0.66), Vector3.new(1.15, 1.1, 1.08), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Pico", Vector3.new(0, 0.46, -1.37), Vector3.new(0.65, 0.25, 0.62), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "Alita_1", Vector3.new(-0.78, 0.02, 0.04), Vector3.new(0.36, 0.72, 1.0), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "Alita_2", Vector3.new(0.78, 0.02, 0.04), Vector3.new(0.36, 0.72, 1.0), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "Copete", Vector3.new(0, 1.14, -0.67), Vector3.new(0.32, 0.38, 0.32), item.secundario, Enum.Material.SmoothPlastic)
		ojos(model, base, 0.73, -1.16, 0.32, Vector3.new(0.17, 0.21, 0.11))
		brilloOjo(model, base, 0.73, -1.16, 0.32)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Pie_" .. i, Vector3.new(sx * 0.36, -0.85, -0.1), Vector3.new(0.44, 0.3, 0.62), item.acento, Enum.Material.SmoothPlastic)
		end

	elseif a == "Tortuga" then
		body = ball(model, base, "Caparazon", Vector3.new(0, 0.05, 0.05), Vector3.new(1.8, 1.25, 2.0), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Panza", Vector3.new(0, -0.25, 0.05), Vector3.new(1.55, 0.72, 1.78), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.06, -1.03), Vector3.new(0.98, 0.9, 1.02), item.primario:Lerp(WHITE, 0.18), Enum.Material.SmoothPlastic)
		for i, def in ipairs({
			Vector3.new(-0.38, 0.45, 0.24),
			Vector3.new(0.42, 0.38, 0.1),
			Vector3.new(0, 0.46, -0.38),
			Vector3.new(-0.18, 0.22, 0.64),
		}) do
			ball(model, base, "ManchaCaparazon_" .. i, def, Vector3.new(0.48, 0.2, 0.5), item.acento, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.2, -1.47, 0.27, Vector3.new(0.17, 0.22, 0.11))
		brilloOjo(model, base, 0.2, -1.47, 0.27)
		ball(model, base, "Sonrisita", Vector3.new(0, 0.0, -1.5), Vector3.new(0.26, 0.09, 0.08), item.acento, Enum.Material.SmoothPlastic)
		for i, def in ipairs({
			{ Vector3.new(-0.68, -0.48, -0.52), 1 },
			{ Vector3.new(0.68, -0.48, -0.52), 2 },
			{ Vector3.new(-0.68, -0.48, 0.58), 3 },
			{ Vector3.new(0.68, -0.48, 0.58), 4 },
		}) do
			ball(model, base, "Patita_" .. def[2], def[1], Vector3.new(0.56, 0.4, 0.7), item.primario, Enum.Material.SmoothPlastic)
		end
		ball(model, base, "Colita", Vector3.new(0, -0.28, 1.08), Vector3.new(0.34, 0.28, 0.42), item.primario, Enum.Material.SmoothPlastic)

	elseif a == "Pez" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.08, -0.05), Vector3.new(1.25, 1.55, 2.1), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "AletaCola_1", Vector3.new(-0.32, 0.15, 1.08), Vector3.new(0.62, 0.92, 0.74), item.secundario, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-20)))
		ball(model, base, "AletaCola_2", Vector3.new(0.32, 0.15, 1.08), Vector3.new(0.62, 0.92, 0.74), item.secundario, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(20)))
		ball(model, base, "AletaSup", Vector3.new(0, 0.92, -0.02), Vector3.new(0.34, 0.72, 0.78), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "AletaLateral_1", Vector3.new(-0.62, 0.0, -0.2), Vector3.new(0.26, 0.55, 0.66), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "AletaLateral_2", Vector3.new(0.62, 0.0, -0.2), Vector3.new(0.26, 0.55, 0.66), item.secundario, Enum.Material.SmoothPlastic)
		for i, def in ipairs({
			{ Vector3.new(-0.56, 0.34, -0.26), item.secundario },
			{ Vector3.new(0.55, 0.30, -0.3), item.acento },
			{ Vector3.new(-0.55, 0.0, 0.18), item.acento },
			{ Vector3.new(0.57, -0.02, 0.2), item.secundario },
			{ Vector3.new(0, 0.56, -0.7), item.secundario },
		}) do
			ball(model, base, "Escama_" .. i, def[1], Vector3.new(0.32, 0.32, 0.14), def[2], Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.36, -0.97, 0.39, Vector3.new(0.26, 0.3, 0.16))
		brilloOjo(model, base, 0.36, -0.97, 0.39)
		ball(model, base, "Boquita", Vector3.new(0, 0.04, -1.1), Vector3.new(0.26, 0.1, 0.12), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "Monito" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.02, 0.02), Vector3.new(1.38, 1.5, 1.42), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.62, -0.18), Vector3.new(1.32, 1.25, 1.26), item.primario, Enum.Material.Fabric)
		ball(model, base, "Carita", Vector3.new(0, 0.53, -0.73), Vector3.new(0.88, 0.82, 0.52), item.secundario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejota_" .. i, Vector3.new(sx * 0.74, 0.69, -0.14), Vector3.new(0.58, 0.58, 0.38), item.primario, Enum.Material.Fabric)
			ball(model, base, "OrejaDentro_" .. i, Vector3.new(sx * 0.74, 0.69, -0.29), Vector3.new(0.34, 0.34, 0.22), PINK)
			ball(model, base, "Bracito_" .. i, Vector3.new(sx * 0.78, 0.0, -0.08), Vector3.new(0.38, 0.72, 0.42), item.primario, Enum.Material.Fabric)
			ball(model, base, "Piecito_" .. i, Vector3.new(sx * 0.42, -0.83, -0.02), Vector3.new(0.46, 0.42, 0.62), item.primario, Enum.Material.Fabric)
		end
		for _, def in ipairs({ { -0.25, 0.64, -0.99, 0.14 }, { 0.25, 0.64, -0.99, 0.14 } }) do
			ball(model, base, "Ojito", Vector3.new(def[1], def[2], def[3]), Vector3.new(0.16, 0.2, 0.11), DARK)
		end
		ball(model, base, "Sonrisa", Vector3.new(0, 0.36, -1.0), Vector3.new(0.36, 0.13, 0.1), item.acento, Enum.Material.SmoothPlastic)
		for i, def in ipairs({ Vector3.new(0, -0.15, 1.05), Vector3.new(0.25, 0.08, 1.23), Vector3.new(0.42, 0.35, 1.04), Vector3.new(0.38, 0.55, 0.76) }) do
			ball(model, base, "ColaRizos_" .. i, def, Vector3.new(0.42, 0.42, 0.42), item.primario, Enum.Material.Fabric)
		end

	elseif a == "Tucan" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.02, 0.02), Vector3.new(1.35, 1.65, 1.5), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.62, -0.28), Vector3.new(1.22, 1.12, 1.18), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cara", Vector3.new(0, 0.58, -0.77), Vector3.new(0.82, 0.72, 0.5), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "PicoGrande", Vector3.new(0, 0.48, -1.36), Vector3.new(0.66, 0.54, 1.18), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "PuntaPico", Vector3.new(0, 0.38, -1.82), Vector3.new(0.38, 0.32, 0.42), item.acento, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Ala_" .. i, Vector3.new(sx * 0.66, -0.02, 0.05), Vector3.new(0.32, 1.15, 0.86), item.acento, Enum.Material.SmoothPlastic)
			ball(model, base, "Pie_" .. i, Vector3.new(sx * 0.33, -0.85, -0.15), Vector3.new(0.36, 0.28, 0.48), GOLD)
		end
		for i, def in ipairs({ Vector3.new(-0.3, -0.58, 0.68), Vector3.new(0, -0.48, 0.8), Vector3.new(0.3, -0.58, 0.68) }) do
			ball(model, base, "PlumaCola_" .. i, def, Vector3.new(0.36, 0.86, 0.42), item.secundario, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.72, -1.02, 0.33, Vector3.new(0.19, 0.24, 0.13))
		brilloOjo(model, base, 0.72, -1.02, 0.33)

	elseif a == "Tigre" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.62, 1.36, 2.05), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.42, -0.86), Vector3.new(1.38, 1.25, 1.3), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Hocico", Vector3.new(0, 0.26, -1.43), Vector3.new(0.78, 0.58, 0.5), item.secundario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.53, 0.94, -0.8), Vector3.new(0.46, 0.46, 0.32), item.primario, Enum.Material.SmoothPlastic)
			ball(model, base, "OrejaDentro_" .. i, Vector3.new(sx * 0.53, 0.94, -0.94), Vector3.new(0.26, 0.26, 0.18), PINK)
			for j = 1, 3 do
				ball(model, base, "RayaCabeza_" .. i .. "_" .. j, Vector3.new(sx * (0.35 + j * 0.09), 0.88 - j * 0.08, -1.19 + j * 0.06), Vector3.new(0.16, 0.3, 0.1), item.acento, Enum.Material.SmoothPlastic)
			end
		end
		for i = 1, 5 do
			local z = -0.65 + i * 0.32
			ball(model, base, "RayaLomo_" .. i, Vector3.new(0, 0.66 - math.abs(z) * 0.09, z), Vector3.new(0.62 + (i % 2) * 0.16, 0.22, 0.2), item.acento, Enum.Material.SmoothPlastic)
			ball(model, base, "RayaLadoI_" .. i, Vector3.new(-0.75, 0.05, z), Vector3.new(0.16, 0.42 + (i % 2) * 0.1, 0.22), item.acento, Enum.Material.SmoothPlastic)
			ball(model, base, "RayaLadoD_" .. i, Vector3.new(0.75, 0.05, z), Vector3.new(0.16, 0.42 + ((i + 1) % 2) * 0.1, 0.22), item.acento, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.48, -1.49, 0.35, Vector3.new(0.18, 0.23, 0.12))
		brilloOjo(model, base, 0.48, -1.49, 0.35)
		ball(model, base, "NarizTigre", Vector3.new(0, 0.32, -1.68), Vector3.new(0.25, 0.18, 0.14), item.acento, Enum.Material.SmoothPlastic)
		patas(model, base, item.primario, 0.49, -0.72, 0.58, Vector3.new(0.46, 0.52, 0.5))
		ball(model, base, "ColaTigre_1", Vector3.new(0, 0.18, 1.02), Vector3.new(0.38, 0.42, 0.42), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "ColaTigre_2", Vector3.new(0.18, 0.45, 1.18), Vector3.new(0.34, 0.42, 0.34), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "ColaTigre_3", Vector3.new(0.38, 0.62, 1.1), Vector3.new(0.32, 0.38, 0.32), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "ColaTigre_4", Vector3.new(0.53, 0.7, 0.94), Vector3.new(0.28, 0.34, 0.28), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "Foca" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.05, 0.05), Vector3.new(1.58, 1.36, 2.12), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.44, -0.9), Vector3.new(1.16, 1.06, 1.08), item.primario, Enum.Material.Fabric)
		ball(model, base, "Hocico", Vector3.new(0, 0.34, -1.43), Vector3.new(0.66, 0.48, 0.48), item.secundario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Aleta_" .. i, Vector3.new(sx * 0.76, -0.08, -0.12), Vector3.new(0.32, 0.7, 0.88), item.secundario, Enum.Material.SmoothPlastic)
			ball(model, base, "AletaCola_" .. i, Vector3.new(sx * 0.28, 0.0, 1.08), Vector3.new(0.42, 0.22, 0.72), item.secundario, Enum.Material.SmoothPlastic)
			ball(model, base, "Bigote_" .. i, Vector3.new(sx * 0.3, 0.28, -1.68), Vector3.new(0.32, 0.06, 0.07), WHITE, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(sx * 10)))
			ball(model, base, "Cachete_" .. i, Vector3.new(sx * 0.46, 0.35, -1.35), Vector3.new(0.24, 0.16, 0.1), PINK, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.55, -1.42, 0.34, Vector3.new(0.24, 0.28, 0.15))
		brilloOjo(model, base, 0.55, -1.42, 0.34)
		ball(model, base, "NarizFoca", Vector3.new(0, 0.4, -1.69), Vector3.new(0.22, 0.16, 0.13), DARK, Enum.Material.SmoothPlastic)
		ball(model, base, "CopitoFoca", Vector3.new(0.4, 0.68, -0.02), Vector3.new(0.28, 0.28, 0.28), WHITE, Enum.Material.SmoothPlastic)

	elseif a == "Zorro" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.03, 0.03), Vector3.new(1.46, 1.38, 1.95), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.43, -0.72), Vector3.new(1.28, 1.16, 1.22), item.primario, Enum.Material.Fabric)
		ball(model, base, "HocicoZorro", Vector3.new(0, 0.18, -1.36), Vector3.new(0.65, 0.52, 0.88), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "PuntaHocico", Vector3.new(0, 0.15, -1.77), Vector3.new(0.27, 0.23, 0.22), DARK, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "OrejitaZorro_" .. i, Vector3.new(sx * 0.44, 0.98, -0.65), Vector3.new(0.48, 0.72, 0.34), item.primario, Enum.Material.Fabric)
			ball(model, base, "OrejaDentroZorro_" .. i, Vector3.new(sx * 0.44, 0.98, -0.79), Vector3.new(0.28, 0.48, 0.2), item.secundario, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.5, -1.34, 0.34, Vector3.new(0.18, 0.23, 0.12))
		brilloOjo(model, base, 0.5, -1.34, 0.34)
		for i, def in ipairs({
			Vector3.new(0, 0.0, 1.0),
			Vector3.new(0.12, 0.28, 1.22),
			Vector3.new(0.3, 0.55, 1.25),
			Vector3.new(0.42, 0.78, 1.1),
			Vector3.new(0.4, 0.96, 0.85),
		}) do
			ball(model, base, "ColaZorro_" .. i, def, Vector3.new(0.58 - i * 0.045, 0.64 - i * 0.035, 0.58 - i * 0.045), i % 2 == 0 and item.primario or item.secundario, Enum.Material.Fabric)
		end
		patas(model, base, item.secundario:Lerp(item.primario, 0.45), 0.46, -0.76, 0.55, Vector3.new(0.4, 0.5, 0.44))

	elseif a == "OsoPolar" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.9, 1.78, 2.1), item.primario, Enum.Material.Fabric)
		ball(model, base, "Panza", Vector3.new(0, -0.15, -0.38), Vector3.new(1.45, 1.42, 1.2), item.secundario:Lerp(WHITE, 0.2), Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.56, -0.8), Vector3.new(1.5, 1.4, 1.42), item.primario, Enum.Material.Fabric)
		ball(model, base, "Hocico", Vector3.new(0, 0.38, -1.44), Vector3.new(0.82, 0.64, 0.62), item.secundario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.58, 1.02, -0.72), Vector3.new(0.5, 0.5, 0.36), item.primario, Enum.Material.Fabric)
			ball(model, base, "OrejaDentro_" .. i, Vector3.new(sx * 0.58, 1.02, -0.86), Vector3.new(0.3, 0.3, 0.2), item.secundario, Enum.Material.SmoothPlastic)
			ball(model, base, "Cachete_" .. i, Vector3.new(sx * 0.5, 0.38, -1.42), Vector3.new(0.28, 0.18, 0.12), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "PataBrazo_" .. i, Vector3.new(sx * 1.0, 0.2, -0.18), Vector3.new(0.68, 1.05, 0.72), item.primario, Enum.Material.Fabric)
		end
		ojos(model, base, 0.66, -1.45, 0.42, Vector3.new(0.2, 0.25, 0.13))
		brilloOjo(model, base, 0.66, -1.45, 0.42)
		ball(model, base, "NarizOso", Vector3.new(0, 0.45, -1.77), Vector3.new(0.26, 0.2, 0.16), DARK, Enum.Material.SmoothPlastic)
		patas(model, base, item.primario, 0.58, -0.82, 0.62, Vector3.new(0.58, 0.56, 0.66))
		-- Corona dorada inconfundible de legendario
		cyl(model, base, "CoronaBase", Vector3.new(0, 1.28, -0.62), Vector3.new(0.2, 1.1, 1.1), GOLD, Enum.Material.SmoothPlastic)
		for i, dx in ipairs({ -0.42, 0.0, 0.42 }) do
			ball(model, base, "PuntaCorona_" .. i, Vector3.new(dx, 1.43, -0.62), Vector3.new(0.28, 0.34, 0.28), GOLD, Enum.Material.SmoothPlastic)
		end
		for i, dx in ipairs({ -0.22, 0.22 }) do
			ball(model, base, "JoyaCorona_" .. i, Vector3.new(dx, 1.31, -0.95), Vector3.new(0.15, 0.15, 0.09), i == 1 and PINK or MINT, Enum.Material.SmoothPlastic)
		end
	end

	if not body then
		return nil
	end
	model.PrimaryPart = body
	rarityVisuals(model, body, item)
	model:SetAttribute("CatalogoId", item.id)
	model:SetAttribute("Nombre", item.nombre)
	model:SetAttribute("Rareza", item.rareza)
	model:SetAttribute("Zona", "zoo")
	model:SetAttribute("PosicionBase", item.posicion)
	model:SetAttribute("Fase", item.orden * 1.37)
	model:SetAttribute("AmplitudBob", item.rareza == "Legendario" and 0.2 or (item.rareza == "Epico" and 0.26 or 0.3))
	model:SetAttribute("VelocidadBob", item.rareza == "Legendario" and 1.7 or 2.1)
	model:SetAttribute("VelocidadGiro", item.rareza == "Legendario" and 82 or (item.rareza == "Epico" and 54 or (item.rareza == "Raro" and 44 or 36)))
	model:SetAttribute("Recolectado", false)
	model:SetAttribute("EsPlantilla", true)
	model.Parent = folder
	return model
end

local buildIDs = {}
local count = 0
for _, item in ipairs(Catalogo.ZooLista) do
	local model = construir(item)
	if model then
		buildIDs[#buildIDs + 1] = item.id
		count += 1
	else
		warn("[Zoo] sin constructor visual para " .. item.id .. " (" .. item.arquetipo .. ")")
	end
end

return string.format("ZooPlantillas=%d [%s]", count, table.concat(buildIDs, ","))
