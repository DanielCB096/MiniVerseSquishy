-- Genera las 12 plantillas exclusivas de la Granja Squishy (prueba 8) en
-- ServerStorage.GranjaPlantillas. Primitivas pastel propias, sin assets externos.
-- El catálogo aporta colores, rareza, arquetipo y nombre; este script dibuja.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))

local old = ServerStorage:FindFirstChild("GranjaPlantillas")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "GranjaPlantillas"
folder.Parent = ServerStorage

local DARK = Color3.fromRGB(72, 53, 88)
local WHITE = Color3.fromRGB(255, 255, 255)
local PINK = Color3.fromRGB(255, 150, 181)
local GOLD = Color3.fromRGB(248, 204, 116)
local MINT = Color3.fromRGB(166, 230, 199)
local SKY = Color3.fromRGB(158, 218, 246)
local LAVENDER = Color3.fromRGB(190, 166, 240)
local LEAF = Color3.fromRGB(116, 190, 146)
local LEAF_DARK = Color3.fromRGB(82, 150, 122)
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
	p.Reflectance = 0.03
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

	if a == "Corderito" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.7, 1.42, 1.85), item.primario, Enum.Material.Fabric)
		for i, def in ipairs({
			{ Vector3.new(-0.62, 0.36, 0.15), 0.95 }, { Vector3.new(0.62, 0.34, 0.12), 0.95 },
			{ Vector3.new(0, 0.55, 0.43), 1.04 }, { Vector3.new(0, 0.42, -0.5), 1.0 },
			{ Vector3.new(-0.25, 0.3, 0.7), 0.78 },
		}) do
			ball(model, base, "NubeLana_" .. i, def[1], Vector3.new(def[2], def[2] * 0.9, def[2]), item.primario:Lerp(WHITE, 0.22), Enum.Material.Fabric)
		end
		ball(model, base, "Carita", Vector3.new(0, 0.1, -0.9), Vector3.new(1.05, 0.94, 0.88), item.secundario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.68, 0.4, -0.85), Vector3.new(0.44, 0.28, 0.32), item.secundario, Enum.Material.Fabric)
		end
		ojos(model, base, 0.23, -1.32, 0.27, Vector3.new(0.16, 0.2, 0.11))
		brilloOjo(model, base, 0.23, -1.32, 0.27)
		ball(model, base, "Nariz", Vector3.new(0, 0.04, -1.35), Vector3.new(0.16, 0.11, 0.1), item.acento, Enum.Material.SmoothPlastic)
		patas(model, base, item.secundario:Lerp(DARK, 0.1), 0.46, -0.68, 0.48, Vector3.new(0.33, 0.52, 0.34))
		ball(model, base, "Cascabel", Vector3.new(0, 0.35, -0.72), Vector3.new(0.34, 0.34, 0.26), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "Cochinita" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.9, 1.52, 2.0), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.22, -0.95), Vector3.new(1.3, 1.14, 1.15), item.primario, Enum.Material.Fabric)
		ball(model, base, "Hocico", Vector3.new(0, 0.1, -1.56), Vector3.new(0.74, 0.58, 0.52), item.secundario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.62, 0.83, -0.84), Vector3.new(0.44, 0.58, 0.3), item.primario, Enum.Material.Fabric)
			ball(model, base, "Narina_" .. i, Vector3.new(sx * 0.18, 0.12, -1.83), Vector3.new(0.11, 0.1, 0.08), DARK, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.38, -1.46, 0.35, Vector3.new(0.17, 0.22, 0.12))
		brilloOjo(model, base, 0.38, -1.46, 0.35)
		patas(model, base, item.primario, 0.55, -0.72, 0.55, Vector3.new(0.42, 0.54, 0.43))
		ball(model, base, "Cola_Bucle", Vector3.new(0, 0.34, 1.04), Vector3.new(0.28, 0.48, 0.3), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "Cola_Punta", Vector3.new(0.16, 0.58, 1.08), Vector3.new(0.24, 0.24, 0.24), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "PollitoMiel" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.04, 0), Vector3.new(1.55, 1.45, 1.7), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.65, -0.55), Vector3.new(1.1, 1.05, 1.0), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Pico", Vector3.new(0, 0.54, -1.26), Vector3.new(0.58, 0.25, 0.52), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "Copete", Vector3.new(0, 1.19, -0.55), Vector3.new(0.34, 0.4, 0.34), item.secundario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Alita_" .. i, Vector3.new(sx * 0.73, 0.0, 0.02), Vector3.new(0.32, 0.72, 0.95), item.secundario, Enum.Material.SmoothPlastic)
			ball(model, base, "Pie_" .. i, Vector3.new(sx * 0.34, -0.82, -0.15), Vector3.new(0.42, 0.28, 0.58), item.acento, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.78, -1.07, 0.3, Vector3.new(0.17, 0.22, 0.11))
		brilloOjo(model, base, 0.78, -1.07, 0.3)

	elseif a == "ConejitoAvena" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.4, 1.5, 1.58), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.64, -0.5), Vector3.new(1.16, 1.1, 1.06), item.primario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejota_" .. i, Vector3.new(sx * 0.32, 1.58, -0.38), Vector3.new(0.35, 1.28, 0.34), item.primario, Enum.Material.Fabric)
			ball(model, base, "OrejaDentro_" .. i, Vector3.new(sx * 0.32, 1.58, -0.57), Vector3.new(0.17, 0.92, 0.17), PINK, Enum.Material.Fabric)
		end
		ball(model, base, "Hociquito", Vector3.new(0, 0.5, -1.04), Vector3.new(0.6, 0.43, 0.42), item.secundario, Enum.Material.Fabric)
		ball(model, base, "Nariz", Vector3.new(0, 0.58, -1.25), Vector3.new(0.15, 0.12, 0.1), PINK, Enum.Material.SmoothPlastic)
		ojos(model, base, 0.78, -1.03, 0.31, Vector3.new(0.16, 0.21, 0.11))
		brilloOjo(model, base, 0.78, -1.03, 0.31)
		patas(model, base, item.primario, 0.4, -0.69, 0.42, Vector3.new(0.35, 0.5, 0.42))
		ball(model, base, "Colita", Vector3.new(0, 0.03, 0.84), Vector3.new(0.46, 0.46, 0.42), item.secundario, Enum.Material.Fabric)

	elseif a == "VaquitaLeche" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.65, 1.4, 1.95), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.29, -0.92), Vector3.new(1.2, 1.1, 1.15), item.primario, Enum.Material.Fabric)
		ball(model, base, "Hocico", Vector3.new(0, 0.1, -1.52), Vector3.new(0.86, 0.56, 0.45), item.secundario, Enum.Material.Fabric)
		ball(model, base, "Mancha_1", Vector3.new(-0.52, 0.52, 0.2), Vector3.new(0.7, 0.3, 0.78), item.acento, Enum.Material.Fabric)
		ball(model, base, "Mancha_2", Vector3.new(0.5, 0.44, -0.32), Vector3.new(0.58, 0.3, 0.64), LAVENDER, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejita_" .. i, Vector3.new(sx * 0.68, 0.86, -0.8), Vector3.new(0.44, 0.3, 0.3), item.primario, Enum.Material.Fabric)
			ball(model, base, "Cuernito_" .. i, Vector3.new(sx * 0.42, 1.02, -0.85), Vector3.new(0.22, 0.36, 0.22), GOLD, Enum.Material.SmoothPlastic)
			ball(model, base, "Narina_" .. i, Vector3.new(sx * 0.18, 0.09, -1.77), Vector3.new(0.11, 0.09, 0.08), PINK, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.4, -1.44, 0.33, Vector3.new(0.17, 0.22, 0.12))
		brilloOjo(model, base, 0.4, -1.44, 0.33)
		patas(model, base, item.primario, 0.48, -0.73, 0.55, Vector3.new(0.4, 0.52, 0.44))
		ball(model, base, "Cascabel", Vector3.new(0, 0.46, -0.7), Vector3.new(0.34, 0.34, 0.26), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "Cola", Vector3.new(0, 0.22, 1.02), Vector3.new(0.25, 0.7, 0.25), item.primario, Enum.Material.Fabric)

	elseif a == "Calabacita" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.72, 1.55, 1.72), item.primario, Enum.Material.SmoothPlastic)
		for i, def in ipairs({
			{ Vector3.new(-0.56, 0, 0), 1.0 }, { Vector3.new(0.56, 0, 0), 1.0 },
			{ Vector3.new(0, 0, -0.56), 0.92 }, { Vector3.new(0, 0, 0.56), 0.92 },
		}) do
			ball(model, base, "Gajo_" .. i, def[1], Vector3.new(def[2], 1.46, 1.3), item.primario:Lerp(item.secundario, 0.16), Enum.Material.SmoothPlastic)
		end
		cyl(model, base, "Tallo", Vector3.new(0, 1.0, 0), Vector3.new(0.62, 0.38, 0.38), LEAF_DARK, Enum.Material.SmoothPlastic)
		ball(model, base, "Hojita", Vector3.new(0.38, 1.04, 0.08), Vector3.new(0.72, 0.22, 0.56), LEAF, Enum.Material.SmoothPlastic)
		ojos(model, base, 0.18, -0.91, 0.34, Vector3.new(0.17, 0.22, 0.11))
		brilloOjo(model, base, 0.18, -0.91, 0.34)
		ball(model, base, "Sonrisa", Vector3.new(0, -0.18, -0.9), Vector3.new(0.42, 0.16, 0.12), item.acento, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Cachete_" .. i, Vector3.new(sx * 0.55, 0.02, -0.78), Vector3.new(0.3, 0.18, 0.12), PINK, Enum.Material.SmoothPlastic)
		end

	elseif a == "Pato" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.04, 0), Vector3.new(1.55, 1.3, 1.8), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Pecho", Vector3.new(0, 0.5, -0.55), Vector3.new(1.0, 1.0, 0.95), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabeza", Vector3.new(0, 0.98, -0.8), Vector3.new(1.0, 0.95, 0.95), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Pico", Vector3.new(0, 0.82, -1.45), Vector3.new(0.7, 0.26, 0.58), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "Copete", Vector3.new(0, 1.45, -0.8), Vector3.new(0.3, 0.35, 0.3), item.secundario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Alita_" .. i, Vector3.new(sx * 0.74, 0.05, 0.02), Vector3.new(0.34, 0.65, 0.95), item.secundario, Enum.Material.SmoothPlastic)
			ball(model, base, "Pie_" .. i, Vector3.new(sx * 0.35, -0.78, -0.2), Vector3.new(0.42, 0.24, 0.58), item.acento, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 1.05, -1.25, 0.3, Vector3.new(0.17, 0.22, 0.11))
		brilloOjo(model, base, 1.05, -1.25, 0.3)

	elseif a == "Burrito" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(1.5, 1.25, 1.95), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cuello", Vector3.new(0, 0.45, -0.75), Vector3.new(0.75, 1.15, 0.85), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.88, -1.1), Vector3.new(1.0, 0.95, 1.15), item.primario, Enum.Material.Fabric)
		ball(model, base, "Hocico", Vector3.new(0, 0.7, -1.64), Vector3.new(0.7, 0.52, 0.52), item.secundario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Orejota_" .. i, Vector3.new(sx * 0.36, 1.7, -0.98), Vector3.new(0.28, 1.35, 0.32), item.primario, Enum.Material.Fabric)
			ball(model, base, "OrejaDentro_" .. i, Vector3.new(sx * 0.36, 1.7, -1.15), Vector3.new(0.14, 0.95, 0.15), item.acento, Enum.Material.Fabric)
		end
		for i, def in ipairs({
			Vector3.new(0, 1.37, -0.92), Vector3.new(0, 1.36, -0.64), Vector3.new(0, 1.25, -0.36), Vector3.new(0, 1.08, -0.05),
		}) do
			ball(model, base, "Melenita_" .. i, def, Vector3.new(0.44, 0.42, 0.4), item.acento, Enum.Material.Fabric)
		end
		ojos(model, base, 0.95, -1.58, 0.3, Vector3.new(0.17, 0.22, 0.12))
		brilloOjo(model, base, 0.95, -1.58, 0.3)
		ball(model, base, "Nariz", Vector3.new(0, 0.75, -1.89), Vector3.new(0.2, 0.15, 0.12), DARK, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			for j, sz in ipairs({ -1, 1 }) do
				ball(model, base, "Pata_" .. i .. "_" .. j, Vector3.new(sx * 0.44, -0.74, sz * 0.6), Vector3.new(0.32, 0.72, 0.34), item.primario, Enum.Material.Fabric)
			end
		end
		ball(model, base, "Cola", Vector3.new(0, 0.28, 1.06), Vector3.new(0.26, 0.76, 0.3), item.acento, Enum.Material.Fabric)

	elseif a == "Espantapajaros" then
		body = ball(model, base, "Camisa", Vector3.new(0, 0.16, 0), Vector3.new(1.7, 1.42, 1.3), item.primario, Enum.Material.Fabric)
		cyl(model, base, "Poste", Vector3.new(0, -0.25, 0), Vector3.new(2.6, 0.32, 0.32), Color3.fromRGB(181, 138, 108), Enum.Material.Wood)
		ball(model, base, "Cabeza", Vector3.new(0, 1.14, -0.04), Vector3.new(1.0, 0.98, 0.95), item.secundario, Enum.Material.Fabric)
		block(model, base, "SombreroAla", Vector3.new(0, 1.61, -0.05), Vector3.new(1.55, 0.18, 1.3), LAVENDER, Enum.Material.Fabric)
		block(model, base, "SombreroCopa", Vector3.new(0, 1.85, -0.05), Vector3.new(0.84, 0.42, 0.8), LAVENDER, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			block(model, base, "Brazo_" .. i, Vector3.new(sx * 1.03, 0.38, 0), Vector3.new(1.0, 0.34, 0.4), item.primario, Enum.Material.Fabric)
			ball(model, base, "ManoPaja_" .. i, Vector3.new(sx * 1.52, 0.38, 0), Vector3.new(0.38, 0.38, 0.38), GOLD, Enum.Material.Fabric)
			ball(model, base, "PiePaja_" .. i, Vector3.new(sx * 0.32, -0.64, -0.48), Vector3.new(0.38, 0.42, 0.36), GOLD, Enum.Material.Fabric)
		end
		ojos(model, base, 1.2, -0.53, 0.25, Vector3.new(0.15, 0.18, 0.1))
		block(model, base, "Parche", Vector3.new(0.12, 0.05, -0.68), Vector3.new(0.48, 0.4, 0.12), MINT, Enum.Material.Fabric)
		for i, y in ipairs({ 0.0, 0.34 }) do
			ball(model, base, "Boton_" .. i, Vector3.new(0, y, -0.66), Vector3.new(0.22, 0.22, 0.12), item.acento, Enum.Material.SmoothPlastic)
		end

	elseif a == "Tractor" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.05, 0), Vector3.new(1.8, 1.22, 2.2), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cabina", Vector3.new(0, 0.72, 0.32), Vector3.new(1.38, 1.0, 1.2), item.secundario, Enum.Material.SmoothPlastic)
		block(model, base, "Techo", Vector3.new(0, 1.28, 0.32), Vector3.new(1.62, 0.18, 1.36), item.acento, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Boca_" .. i, Vector3.new(sx * 0.46, 0.1, -1.04), Vector3.new(0.28, 0.2, 0.14), DARK, Enum.Material.SmoothPlastic)
			ball(model, base, "Luz_" .. i, Vector3.new(sx * 0.58, 0.4, -0.9), Vector3.new(0.3, 0.3, 0.2), GOLD, Enum.Material.Neon)
			cyl(model, base, "RuedaTrasera_" .. i, Vector3.new(sx * 0.96, -0.52, 0.72), Vector3.new(0.48, 1.18, 1.18), LAVENDER, Enum.Material.SmoothPlastic, CFrame.new())
			cyl(model, base, "RuedaDelantera_" .. i, Vector3.new(sx * 0.96, -0.62, -0.7), Vector3.new(0.42, 0.82, 0.82), LAVENDER, Enum.Material.SmoothPlastic, CFrame.new())
			ball(model, base, "TapónRueda_" .. i, Vector3.new(sx * 1.22, -0.52, 0.72), Vector3.new(0.24, 0.44, 0.44), GOLD, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.2, -1.1, 0.34, Vector3.new(0.17, 0.22, 0.12))
		brilloOjo(model, base, 0.2, -1.1, 0.34)
		cyl(model, base, "TuboEscape", Vector3.new(0.62, 1.2, 0.2), Vector3.new(0.85, 0.18, 0.18), GOLD, Enum.Material.Metal)
		ball(model, base, "Humo_1", Vector3.new(0.62, 1.72, 0.2), Vector3.new(0.3, 0.3, 0.3), WHITE, Enum.Material.SmoothPlastic)
		ball(model, base, "Humo_2", Vector3.new(0.86, 1.95, 0.22), Vector3.new(0.22, 0.22, 0.22), WHITE, Enum.Material.SmoothPlastic)

	elseif a == "GallinaArcoiris" then
		body = ball(model, base, "Cuerpo", Vector3.new(0, -0.02, 0), Vector3.new(1.85, 1.5, 2.0), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.75, -0.74), Vector3.new(1.15, 1.08, 1.05), item.primario, Enum.Material.Fabric)
		for i, def in ipairs({
			{ Vector3.new(-0.28, 1.35, -0.72), PINK }, { Vector3.new(0, 1.43, -0.74), GOLD }, { Vector3.new(0.28, 1.35, -0.72), SKY },
		}) do
			ball(model, base, "CrestaArcoiris_" .. i, def[1], Vector3.new(0.32, 0.38, 0.32), def[2], Enum.Material.SmoothPlastic)
		end
		ball(model, base, "Pico", Vector3.new(0, 0.76, -1.36), Vector3.new(0.62, 0.28, 0.58), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "Barbilla", Vector3.new(0, 0.55, -1.26), Vector3.new(0.28, 0.4, 0.25), PINK, Enum.Material.SmoothPlastic)
		ball(model, base, "AlitaIzq", Vector3.new(-0.84, 0.04, 0), Vector3.new(0.38, 0.9, 1.15), SKY, Enum.Material.SmoothPlastic)
		ball(model, base, "AlitaDer", Vector3.new(0.84, 0.04, 0), Vector3.new(0.38, 0.9, 1.15), LAVENDER, Enum.Material.SmoothPlastic)
		for i, def in ipairs({
			{ Vector3.new(-0.64, 0.72, 1.15), PINK }, { Vector3.new(-0.34, 0.5, 1.28), SKY }, { Vector3.new(0, 0.44, 1.34), LAVENDER },
			{ Vector3.new(0.34, 0.5, 1.28), GOLD }, { Vector3.new(0.64, 0.72, 1.15), MINT },
		}) do
			ball(model, base, "PlumaArcoiris_" .. i, def[1], Vector3.new(0.55, 1.35, 0.52), def[2], Enum.Material.Fabric)
		end
		ojos(model, base, 0.9, -1.22, 0.3, Vector3.new(0.17, 0.22, 0.11))
		brilloOjo(model, base, 0.9, -1.22, 0.3)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Patita_" .. i, Vector3.new(sx * 0.35, -0.9, -0.1), Vector3.new(0.36, 0.46, 0.42), item.acento, Enum.Material.SmoothPlastic)
		end

	elseif a == "GirasolGuardian" then
		body = ball(model, base, "CaraFlor", Vector3.new(0, 0.35, 0), Vector3.new(1.55, 1.55, 0.85), item.primario, Enum.Material.Fabric)
		for i = 1, 12 do
			local ang = math.rad((i - 1) * 30)
			local dir = Vector3.new(math.cos(ang), math.sin(ang), 0)
			local color = i % 3 == 0 and item.acento or (i % 2 == 0 and GOLD or item.primario:Lerp(WHITE, 0.25))
			ball(model, base, "Petalo_" .. i, Vector3.new(dir.X * 1.42, 0.35 + dir.Y * 1.42, 0.02), Vector3.new(0.65, 1.05, 0.5), color, Enum.Material.Fabric, CFrame.Angles(0, 0, ang - math.rad(90)))
		end
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Ojo_" .. i, Vector3.new(sx * 0.32, 0.5, -0.44), Vector3.new(0.18, 0.23, 0.12), DARK, Enum.Material.SmoothPlastic)
			ball(model, base, "BrilloOjo_" .. i, Vector3.new(sx * 0.32 - 0.04, 0.56, -0.51), Vector3.new(0.07, 0.07, 0.05), WHITE, Enum.Material.SmoothPlastic)
			ball(model, base, "Cachete_" .. i, Vector3.new(sx * 0.55, 0.28, -0.42), Vector3.new(0.3, 0.18, 0.12), PINK, Enum.Material.Fabric)
			ball(model, base, "Hojita_" .. i, Vector3.new(sx * 0.56, -0.83, 0), Vector3.new(0.9, 0.28, 0.48), LEAF, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(sx * 24)))
		end
		ball(model, base, "Sonrisa", Vector3.new(0, 0.14, -0.47), Vector3.new(0.36, 0.18, 0.11), item.acento, Enum.Material.SmoothPlastic)
		cyl(model, base, "Tallo", Vector3.new(0, -1.05, 0), Vector3.new(1.35, 0.5, 0.5), LEAF_DARK, Enum.Material.SmoothPlastic)
		cyl(model, base, "CoronaBase", Vector3.new(0, 1.33, 0), Vector3.new(0.2, 1.0, 1.0), GOLD, Enum.Material.SmoothPlastic)
		for i, dx in ipairs({ -0.28, 0, 0.28 }) do
			ball(model, base, "PuntaCorona_" .. i, Vector3.new(dx, 1.49, 0), Vector3.new(0.28, 0.34, 0.28), GOLD, Enum.Material.SmoothPlastic)
		end
		for i, dx in ipairs({ -0.18, 0.18 }) do
			ball(model, base, "JoyaCorona_" .. i, Vector3.new(dx, 1.36, -0.4), Vector3.new(0.14, 0.14, 0.08), i == 1 and PINK or MINT, Enum.Material.SmoothPlastic)
		end
	end

	if not body then
		return nil
	end
	rarityVisuals(model, body, item)
	model.Parent = folder
	return model
end

local buildIDs = {}
local count = 0
for _, item in ipairs(Catalogo.GranjaLista) do
	local model = construir(item)
	if model then
		buildIDs[#buildIDs + 1] = item.id
		count += 1
	else
		warn("[Granja] sin constructor visual para " .. item.id .. " (" .. item.arquetipo .. ")")
	end
end

return string.format("GranjaPlantillas=%d [%s]", count, table.concat(buildIDs, ","))
