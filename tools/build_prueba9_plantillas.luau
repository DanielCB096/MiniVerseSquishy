-- Genera las 12 plantillas exclusivas de la Escuela Squishy (prueba 9) en
-- ServerStorage.EscuelaPlantillas. Primitivas pastel propias, sin assets externos.
-- El catálogo aporta colores, rareza, arquetipo, nombre y coordenada base; este
-- script dibuja cada arquetipo en el mismo estilo que build_prueba8_animales.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))

local old = ServerStorage:FindFirstChild("EscuelaPlantillas")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "EscuelaPlantillas"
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
local CREAM = Color3.fromRGB(255, 246, 228)
local WOOD = Color3.fromRGB(218, 178, 136)
local WOOD_DARK = Color3.fromRGB(168, 124, 98)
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

-- Gafas redondas de cuentas doradas (sin mallas ni texturas externas).
local function gafas(model, base, y, z, sep, radio, color)
	local tono = color or GOLD
	for i, sx in ipairs({ -1, 1 }) do
		for j = 1, 12 do
			local ang = math.rad((j - 1) * 30)
			ball(
				model,
				base,
				"Gafa_" .. i .. "_" .. j,
				Vector3.new(sx * sep + math.cos(ang) * radio, y + math.sin(ang) * radio, z),
				Vector3.new(0.12, 0.12, 0.1),
				tono,
				Enum.Material.SmoothPlastic
			)
		end
	end
	local anchoPuente = math.max(0.1, 2 * (sep - radio))
	block(model, base, "PuenteGafas", Vector3.new(0, y + radio * 0.22, z), Vector3.new(anchoPuente, 0.09, 0.1), tono, Enum.Material.SmoothPlastic)
end

-- Estrella de cinco puntas hecha con seis esferas (centro + cinco puntas).
local function estrella(model, base, name, centro, tam, colorCentro, colorPunta)
	ball(model, base, name .. "_Centro", centro, Vector3.new(tam, tam, tam * 0.55), colorCentro, Enum.Material.SmoothPlastic)
	for i = 1, 5 do
		local ang = math.rad(90 + (i - 1) * 72)
		ball(
			model,
			base,
			name .. "_Punta_" .. i,
			centro + Vector3.new(math.cos(ang) * tam * 0.68, math.sin(ang) * tam * 0.68, 0),
			Vector3.new(tam * 0.58, tam * 0.58, tam * 0.5),
			colorPunta,
			Enum.Material.SmoothPlastic
		)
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
	pe.Acceleration = rising and Vector3.new(0, 0.9, 0) or Vector3.new(0, 0, 0)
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

	if a == "LapizPastel" then
		-- Lapiz de pie: goma rosa abajo, cuerpo amarillo, punta de madera y grafito.
		body = cyl(model, base, "Cuerpo", Vector3.new(0, 0.05, 0), Vector3.new(1.5, 0.64, 0.64), item.primario, Enum.Material.SmoothPlastic)
		cyl(model, base, "MaderaPunta", Vector3.new(0, 0.89, 0), Vector3.new(0.22, 0.6, 0.6), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "PuntaGrafito", Vector3.new(0, 1.05, 0), Vector3.new(0.22, 0.34, 0.22), DARK, Enum.Material.SmoothPlastic)
		cyl(model, base, "AroMetalico", Vector3.new(0, -0.66, 0), Vector3.new(0.16, 0.68, 0.68), GOLD, Enum.Material.SmoothPlastic)
		cyl(model, base, "GomaBorrar", Vector3.new(0, -0.88, 0), Vector3.new(0.42, 0.64, 0.64), item.acento, Enum.Material.Fabric)
		ball(model, base, "EstrellaFrontal", Vector3.new(0, 0.54, -0.3), Vector3.new(0.2, 0.2, 0.08), WHITE, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.25, 0.08, -0.28), Vector3.new(0.18, 0.12, 0.08), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Bracito_" .. i, Vector3.new(sx * 0.42, 0.18, -0.02), Vector3.new(0.24, 0.4, 0.26), item.primario:Lerp(WHITE, 0.15), Enum.Material.SmoothPlastic)
			ball(model, base, "Piecito_" .. i, Vector3.new(sx * 0.2, -1.08, -0.12), Vector3.new(0.32, 0.22, 0.42), item.acento, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.2, -0.31, 0.18, Vector3.new(0.15, 0.2, 0.1))
		brilloOjo(model, base, 0.2, -0.31, 0.18)
		ball(model, base, "Sonrisa", Vector3.new(0, 0.04, -0.32), Vector3.new(0.24, 0.1, 0.08), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "GomaNube" then
		-- Goma de borrar esponjosa con funda clara, nubecitas y migas pastel.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.02, 0), Vector3.new(1.62, 1.22, 1.1), item.primario, Enum.Material.Fabric)
		block(model, base, "Funda", Vector3.new(0, 0.0, 0.0), Vector3.new(1.66, 0.42, 1.14), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "Nubecita_1", Vector3.new(-0.22, 0.66, 0.06), Vector3.new(0.46, 0.34, 0.42), WHITE, Enum.Material.Fabric)
		ball(model, base, "Nubecita_2", Vector3.new(0.24, 0.7, 0.04), Vector3.new(0.52, 0.38, 0.46), item.primario:Lerp(WHITE, 0.2), Enum.Material.Fabric)
		ball(model, base, "Nubecita_3", Vector3.new(0.0, 0.62, 0.28), Vector3.new(0.4, 0.3, 0.36), WHITE, Enum.Material.Fabric)
		ojos(model, base, 0.14, -0.58, 0.27, Vector3.new(0.16, 0.21, 0.11))
		brilloOjo(model, base, 0.14, -0.58, 0.27)
		ball(model, base, "Sonrisa", Vector3.new(0, -0.02, -0.59), Vector3.new(0.28, 0.1, 0.08), DARK, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.42, 0.04, -0.53), Vector3.new(0.2, 0.13, 0.09), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Bracito_" .. i, Vector3.new(sx * 0.86, 0.08, 0.0), Vector3.new(0.26, 0.42, 0.3), item.primario:Lerp(WHITE, 0.1), Enum.Material.Fabric)
			ball(model, base, "Piecito_" .. i, Vector3.new(sx * 0.36, -0.62, -0.12), Vector3.new(0.38, 0.26, 0.48), item.acento, Enum.Material.SmoothPlastic)
		end
		ball(model, base, "Miga_1", Vector3.new(0.74, -0.58, -0.16), Vector3.new(0.2, 0.2, 0.2), item.acento, Enum.Material.Fabric)
		ball(model, base, "Miga_2", Vector3.new(-0.72, -0.54, 0.12), Vector3.new(0.17, 0.17, 0.17), item.primario:Lerp(WHITE, 0.2), Enum.Material.Fabric)

	elseif a == "MochilaCohete" then
		-- Mochila pastel con bolsillo, correas y una pequeña llama de cohete.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.12, 0), Vector3.new(1.5, 1.78, 1.06), item.primario, Enum.Material.Fabric)
		ball(model, base, "Solapa", Vector3.new(0, 0.88, -0.02), Vector3.new(1.38, 0.62, 1.02), item.primario:Lerp(WHITE, 0.18), Enum.Material.Fabric)
		ball(model, base, "Bolsillo", Vector3.new(0, -0.16, -0.46), Vector3.new(1.12, 0.82, 0.55), item.secundario, Enum.Material.Fabric)
		block(model, base, "CierreBolsillo", Vector3.new(0, 0.18, -0.72), Vector3.new(0.8, 0.09, 0.1), GOLD, Enum.Material.SmoothPlastic)
		ball(model, base, "TireCierre", Vector3.new(0.4, 0.1, -0.74), Vector3.new(0.14, 0.22, 0.12), GOLD, Enum.Material.SmoothPlastic)
		ball(model, base, "Asa", Vector3.new(0, 1.22, 0.06), Vector3.new(0.62, 0.3, 0.34), item.acento, Enum.Material.Fabric)
		ball(model, base, "BolsilloLateral_1", Vector3.new(-0.8, -0.18, 0.0), Vector3.new(0.38, 0.64, 0.62), item.primario:Lerp(WHITE, 0.12), Enum.Material.Fabric)
		ball(model, base, "BolsilloLateral_2", Vector3.new(0.8, -0.18, 0.0), Vector3.new(0.38, 0.64, 0.62), item.primario:Lerp(WHITE, 0.12), Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			block(model, base, "Correa_" .. i, Vector3.new(sx * 0.42, 0.12, 0.54), Vector3.new(0.24, 1.28, 0.16), item.acento, Enum.Material.Fabric)
			ball(model, base, "AletaCohete_" .. i, Vector3.new(sx * 0.64, -0.84, 0.12), Vector3.new(0.42, 0.56, 0.62), item.acento, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(sx * 18)))
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.38, -0.1, -0.66), Vector3.new(0.2, 0.13, 0.09), item.primario:Lerp(WHITE, 0.2), Enum.Material.SmoothPlastic)
		end
		ball(model, base, "LlamaExterior", Vector3.new(0, -1.08, 0.05), Vector3.new(0.46, 0.52, 0.46), GOLD, Enum.Material.Neon)
		ball(model, base, "LlamaInterior", Vector3.new(0, -1.3, 0.05), Vector3.new(0.26, 0.3, 0.26), WHITE, Enum.Material.Neon)
		ball(model, base, "EstrellaParche", Vector3.new(-0.3, 0.84, -0.53), Vector3.new(0.22, 0.22, 0.08), GOLD, Enum.Material.SmoothPlastic)
		ojos(model, base, -0.02, -0.72, 0.24, Vector3.new(0.16, 0.21, 0.11))
		brilloOjo(model, base, -0.02, -0.72, 0.24)
		ball(model, base, "Sonrisa", Vector3.new(0, -0.2, -0.73), Vector3.new(0.26, 0.1, 0.08), item.primario:Lerp(DARK, 0.25), Enum.Material.SmoothPlastic)

	elseif a == "LibroDormilon" then
		-- Libro de tapa menta con lomo coral, marcapáginas y sus tres zetas.
		body = block(model, base, "Cuerpo", Vector3.new(0, 0.05, 0), Vector3.new(1.68, 1.5, 0.5), item.primario, Enum.Material.SmoothPlastic)
		block(model, base, "Paginas", Vector3.new(0.82, 0.05, 0.0), Vector3.new(0.2, 1.32, 0.4), item.secundario, Enum.Material.SmoothPlastic)
		block(model, base, "TapaTrasera", Vector3.new(0.0, 0.05, 0.27), Vector3.new(1.72, 1.54, 0.06), item.primario:Lerp(DARK, 0.1), Enum.Material.SmoothPlastic)
		cyl(model, base, "Lomo", Vector3.new(-0.86, 0.05, 0), Vector3.new(1.56, 0.56, 0.56), item.acento, Enum.Material.SmoothPlastic)
		block(model, base, "Marcapaginas", Vector3.new(0.48, 0.92, 0.0), Vector3.new(0.2, 0.5, 0.12), item.acento, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(-10)))
		for i, sx in ipairs({ -1, 1 }) do
			block(model, base, "OjoCerrado_" .. i, Vector3.new(sx * 0.32, 0.18, -0.27), Vector3.new(0.3, 0.07, 0.08), DARK, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(sx * 8)))
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.52, 0.0, -0.26), Vector3.new(0.24, 0.14, 0.07), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Piecito_" .. i, Vector3.new(sx * 0.42, -0.84, -0.06), Vector3.new(0.38, 0.25, 0.5), item.acento, Enum.Material.SmoothPlastic)
		end
		ball(model, base, "Sonrisa", Vector3.new(0, -0.06, -0.27), Vector3.new(0.22, 0.1, 0.07), item.acento:Lerp(DARK, 0.15), Enum.Material.SmoothPlastic)
		block(model, base, "ZetaGrande_Arriba", Vector3.new(0.86, 1.3, -0.04), Vector3.new(0.36, 0.07, 0.08), SKY, Enum.Material.SmoothPlastic)
		block(model, base, "ZetaGrande_Abajo", Vector3.new(0.86, 1.0, -0.04), Vector3.new(0.36, 0.07, 0.08), SKY, Enum.Material.SmoothPlastic)
		block(model, base, "ZetaGrande_Diagonal", Vector3.new(0.86, 1.15, -0.04), Vector3.new(0.07, 0.42, 0.08), SKY, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(50)))
		block(model, base, "ZetaChica_Arriba", Vector3.new(1.2, 1.58, 0.02), Vector3.new(0.24, 0.05, 0.06), SKY, Enum.Material.SmoothPlastic)
		block(model, base, "ZetaChica_Abajo", Vector3.new(1.2, 1.38, 0.02), Vector3.new(0.24, 0.05, 0.06), SKY, Enum.Material.SmoothPlastic)
		block(model, base, "ZetaChica_Diagonal", Vector3.new(1.2, 1.48, 0.02), Vector3.new(0.05, 0.28, 0.06), SKY, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(50)))

	elseif a == "GusanitoLector" then
		-- Oruga lectora de cuatro segmentos con gafas doradas y su librito.
		ball(model, base, "Segmento_1", Vector3.new(0, -0.78, 0.34), Vector3.new(0.56, 0.56, 0.56), item.primario, Enum.Material.Fabric)
		ball(model, base, "Segmento_2", Vector3.new(0, -0.42, 0.2), Vector3.new(0.68, 0.68, 0.68), item.primario:Lerp(WHITE, 0.22), Enum.Material.Fabric)
		body = ball(model, base, "Segmento_3", Vector3.new(0, 0.02, 0.06), Vector3.new(0.78, 0.78, 0.78), item.primario, Enum.Material.Fabric)
		ball(model, base, "Cabeza", Vector3.new(0, 0.58, -0.08), Vector3.new(0.98, 0.96, 0.96), item.primario:Lerp(WHITE, 0.1), Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			cyl(model, base, "Antena_" .. i, Vector3.new(sx * 0.24, 1.12, -0.08), Vector3.new(0.38, 0.07, 0.07), item.primario:Lerp(DARK, 0.25), Enum.Material.SmoothPlastic, UPRIGHT * CFrame.Angles(0, 0, math.rad(sx * -25)))
			ball(model, base, "AntenaPunta_" .. i, Vector3.new(sx * 0.34, 1.3, -0.08), Vector3.new(0.2, 0.2, 0.2), item.acento, Enum.Material.SmoothPlastic)
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.38, 0.44, -0.42), Vector3.new(0.22, 0.14, 0.1), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Bracito_" .. i, Vector3.new(sx * 0.55, -0.02, -0.3), Vector3.new(0.3, 0.42, 0.3), item.primario, Enum.Material.Fabric)
		end
		gafas(model, base, 0.62, -0.54, 0.27, 0.21, GOLD)
		ojos(model, base, 0.62, -0.56, 0.27, Vector3.new(0.2, 0.24, 0.12))
		brilloOjo(model, base, 0.62, -0.56, 0.27)
		ball(model, base, "Sonrisa", Vector3.new(0, 0.44, -0.55), Vector3.new(0.26, 0.11, 0.09), item.acento, Enum.Material.SmoothPlastic)
		block(model, base, "LibroTapa", Vector3.new(0, -0.34, -0.56), Vector3.new(0.88, 0.6, 0.2), item.acento, Enum.Material.SmoothPlastic)
		block(model, base, "LibroPaginas", Vector3.new(0.03, -0.34, -0.67), Vector3.new(0.76, 0.48, 0.08), CREAM, Enum.Material.SmoothPlastic)
		block(model, base, "LibroLomo", Vector3.new(-0.42, -0.34, -0.56), Vector3.new(0.12, 0.62, 0.22), item.acento:Lerp(DARK, 0.15), Enum.Material.SmoothPlastic)

	elseif a == "ManzanaMaestra" then
		-- Manzana coral con hojas, gafas de maestra y puntero de madera.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.02, 0), Vector3.new(1.72, 1.6, 1.68), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Gajo_1", Vector3.new(-0.38, 0.14, 0.0), Vector3.new(1.0, 1.3, 1.38), item.primario:Lerp(WHITE, 0.16), Enum.Material.SmoothPlastic)
		ball(model, base, "Gajo_2", Vector3.new(0.38, 0.14, 0.0), Vector3.new(1.0, 1.3, 1.38), item.primario:Lerp(WHITE, 0.16), Enum.Material.SmoothPlastic)
		ball(model, base, "HoyoSuperior", Vector3.new(0, 0.84, 0.0), Vector3.new(0.7, 0.34, 0.7), item.primario:Lerp(DARK, 0.08), Enum.Material.SmoothPlastic)
		cyl(model, base, "Tallo", Vector3.new(0, 1.0, 0.0), Vector3.new(0.44, 0.14, 0.14), WOOD_DARK, Enum.Material.SmoothPlastic, UPRIGHT * CFrame.Angles(0, 0, math.rad(-10)))
		ball(model, base, "Hoja_1", Vector3.new(0.38, 1.08, 0.02), Vector3.new(0.74, 0.2, 0.42), LEAF, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-26)))
		ball(model, base, "Hoja_2", Vector3.new(-0.32, 1.02, 0.04), Vector3.new(0.52, 0.16, 0.3), LEAF_DARK, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(28)))
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.58, 0.02, -0.72), Vector3.new(0.28, 0.18, 0.12), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Bracito_" .. i, Vector3.new(sx * 0.96, 0.06, -0.04), Vector3.new(0.3, 0.52, 0.34), item.primario:Lerp(WHITE, 0.12), Enum.Material.SmoothPlastic)
			ball(model, base, "Piecito_" .. i, Vector3.new(sx * 0.42, -0.86, -0.12), Vector3.new(0.42, 0.28, 0.52), GOLD, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.2, -0.83, 0.34, Vector3.new(0.19, 0.24, 0.12))
		brilloOjo(model, base, 0.2, -0.83, 0.34)
		gafas(model, base, 0.2, -0.86, 0.34, 0.27, GOLD)
		ball(model, base, "Sonrisa", Vector3.new(0, -0.06, -0.85), Vector3.new(0.34, 0.14, 0.1), WHITE, Enum.Material.SmoothPlastic)
		cyl(model, base, "Puntero", Vector3.new(1.3, 0.42, -0.3), Vector3.new(1.25, 0.09, 0.09), WOOD, Enum.Material.Wood, CFrame.Angles(0, 0, math.rad(50)))
		ball(model, base, "PuntaPuntero", Vector3.new(1.7, 0.9, -0.3), Vector3.new(0.17, 0.17, 0.17), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "BuhoProfesor" then
		-- Buho lavanda de ojos grandes, gafas, pico dorado y birrete de profesor.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.04, 0.05), Vector3.new(1.68, 1.86, 1.48), item.primario, Enum.Material.Fabric)
		ball(model, base, "Panza", Vector3.new(0, -0.2, -0.48), Vector3.new(1.16, 1.28, 0.62), item.secundario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Ala_" .. i, Vector3.new(sx * 0.88, 0.02, 0.12), Vector3.new(0.44, 1.22, 0.9), item.primario:Lerp(DARK, 0.13), Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -10)))
			ball(model, base, "Penacho_" .. i, Vector3.new(sx * 0.52, 1.02, -0.02), Vector3.new(0.36, 0.66, 0.36), item.primario, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -18)))
			ball(model, base, "OjoBlanco_" .. i, Vector3.new(sx * 0.38, 0.42, -0.6), Vector3.new(0.66, 0.66, 0.3), WHITE, Enum.Material.SmoothPlastic)
			ball(model, base, "Pie_" .. i, Vector3.new(sx * 0.38, -0.92, -0.12), Vector3.new(0.44, 0.28, 0.6), item.acento, Enum.Material.SmoothPlastic)
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.62, 0.16, -0.56), Vector3.new(0.24, 0.14, 0.12), PINK, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.42, -0.78, 0.38, Vector3.new(0.26, 0.3, 0.14))
		brilloOjo(model, base, 0.42, -0.78, 0.38)
		gafas(model, base, 0.42, -0.86, 0.38, 0.29, GOLD)
		ball(model, base, "Pico", Vector3.new(0, 0.14, -0.84), Vector3.new(0.36, 0.44, 0.42), item.acento, Enum.Material.SmoothPlastic)
		cyl(model, base, "BirreteCopa", Vector3.new(0, 1.04, 0.02), Vector3.new(0.34, 0.78, 0.78), DARK, Enum.Material.Fabric)
		block(model, base, "BirreteTabla", Vector3.new(0, 1.24, 0.02), Vector3.new(1.36, 0.12, 1.36), DARK, Enum.Material.Fabric, CFrame.Angles(0, math.rad(45), 0))
		ball(model, base, "BirreteBoton", Vector3.new(0, 1.32, 0.02), Vector3.new(0.2, 0.14, 0.2), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "BorlaNudo", Vector3.new(0.56, 1.22, 0.14), Vector3.new(0.18, 0.18, 0.18), item.acento, Enum.Material.SmoothPlastic)
		cyl(model, base, "BorlaHilo", Vector3.new(0.62, 1.0, 0.14), Vector3.new(0.42, 0.08, 0.08), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "BorlaPunta", Vector3.new(0.62, 0.76, 0.14), Vector3.new(0.2, 0.24, 0.2), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "GloboTerraqueo" then
		-- Globo azul cielo con continentes verdes, carita y soporte dorado.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.2, 0), Vector3.new(1.74, 1.72, 1.74), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Continente_1", Vector3.new(-0.5, 0.62, -0.56), Vector3.new(0.64, 0.52, 0.24), item.secundario, Enum.Material.SmoothPlastic, CFrame.Angles(0, math.rad(-35), math.rad(18)))
		ball(model, base, "Continente_2", Vector3.new(0.5, 0.68, -0.44), Vector3.new(0.56, 0.42, 0.24), item.secundario:Lerp(WHITE, 0.12), Enum.Material.SmoothPlastic, CFrame.Angles(0, math.rad(38), math.rad(-14)))
		ball(model, base, "Continente_3", Vector3.new(0.08, 1.0, 0.18), Vector3.new(0.64, 0.22, 0.52), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "Continente_4", Vector3.new(0.56, -0.1, 0.62), Vector3.new(0.56, 0.5, 0.26), LEAF, Enum.Material.SmoothPlastic, CFrame.Angles(math.rad(15), math.rad(-30), 0))
		ball(model, base, "Continente_5", Vector3.new(-0.64, 0.05, 0.5), Vector3.new(0.48, 0.46, 0.28), LEAF_DARK, Enum.Material.SmoothPlastic, CFrame.Angles(math.rad(-12), math.rad(30), 0))
		ball(model, base, "Continente_6", Vector3.new(-0.46, -0.34, -0.58), Vector3.new(0.42, 0.34, 0.22), item.secundario:Lerp(LEAF, 0.3), Enum.Material.SmoothPlastic, CFrame.Angles(0, math.rad(-35), math.rad(-20)))
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.54, 0.03, -0.66), Vector3.new(0.26, 0.16, 0.12), PINK, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.2, -0.86, 0.3, Vector3.new(0.19, 0.24, 0.12))
		brilloOjo(model, base, 0.2, -0.86, 0.3)
		ball(model, base, "Sonrisa", Vector3.new(0, -0.08, -0.86), Vector3.new(0.32, 0.13, 0.1), item.acento, Enum.Material.SmoothPlastic)
		cyl(model, base, "EjeSoporte", Vector3.new(0, -0.76, 0), Vector3.new(0.52, 0.36, 0.36), item.acento, Enum.Material.SmoothPlastic)
		cyl(model, base, "AroBase", Vector3.new(0, -0.94, 0), Vector3.new(0.1, 1.16, 1.16), LAVENDER, Enum.Material.SmoothPlastic)
		cyl(model, base, "BaseSoporte", Vector3.new(0, -1.06, 0), Vector3.new(0.2, 1.46, 1.46), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "RemateSuperior", Vector3.new(0, 1.14, 0), Vector3.new(0.26, 0.26, 0.26), GOLD, Enum.Material.SmoothPlastic)

	elseif a == "CometaPastel" then
		-- Cometa romboidal rosa con listones, moño superior y cola de dos moños.
		body = block(model, base, "Cuerpo", Vector3.new(0, 0.22, 0), Vector3.new(1.24, 1.24, 0.24), item.primario, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(45)))
		block(model, base, "ListonHorizontal", Vector3.new(0, 0.22, -0.13), Vector3.new(0.98, 0.16, 0.08), item.secundario, Enum.Material.SmoothPlastic)
		block(model, base, "ListonVertical", Vector3.new(0, 0.22, -0.14), Vector3.new(0.16, 0.98, 0.08), WHITE, Enum.Material.SmoothPlastic)
		ojos(model, base, 0.32, -0.18, 0.24, Vector3.new(0.16, 0.21, 0.1))
		brilloOjo(model, base, 0.32, -0.18, 0.24)
		ball(model, base, "Sonrisa", Vector3.new(0, 0.18, -0.19), Vector3.new(0.24, 0.1, 0.08), DARK, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.44, 0.2, -0.16), Vector3.new(0.2, 0.12, 0.08), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Aleta_" .. i, Vector3.new(sx * 0.68, 0.22, 0.0), Vector3.new(0.32, 0.22, 0.3), item.primario:Lerp(WHITE, 0.15), Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(45)))
			ball(model, base, "MoñoSuperior_" .. i, Vector3.new(sx * 0.19, 1.15, 0.0), Vector3.new(0.32, 0.22, 0.16), item.acento, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -20)))
		end
		ball(model, base, "MoñoSuperior_Nudo", Vector3.new(0, 1.15, 0.0), Vector3.new(0.16, 0.16, 0.16), GOLD, Enum.Material.SmoothPlastic)
		block(model, base, "HiloCola_1", Vector3.new(0.04, -0.82, 0.0), Vector3.new(0.07, 0.36, 0.07), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "MoñoCola1_Izq", Vector3.new(-0.2, -1.0, 0.0), Vector3.new(0.34, 0.24, 0.14), item.acento, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(15)))
		ball(model, base, "MoñoCola1_Der", Vector3.new(0.2, -1.0, 0.0), Vector3.new(0.34, 0.24, 0.14), item.acento, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(-15)))
		ball(model, base, "MoñoCola1_Nudo", Vector3.new(0, -1.0, 0.0), Vector3.new(0.15, 0.15, 0.13), GOLD, Enum.Material.SmoothPlastic)
		block(model, base, "HiloCola_2", Vector3.new(-0.06, -1.17, 0.0), Vector3.new(0.06, 0.24, 0.06), WHITE, Enum.Material.SmoothPlastic)
		ball(model, base, "MoñoCola2_Izq", Vector3.new(-0.22, -1.32, 0.0), Vector3.new(0.3, 0.2, 0.12), item.secundario, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(15)))
		ball(model, base, "MoñoCola2_Der", Vector3.new(0.1, -1.32, 0.0), Vector3.new(0.3, 0.2, 0.12), item.secundario, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(-15)))
		ball(model, base, "MoñoCola2_Nudo", Vector3.new(-0.06, -1.32, 0.0), Vector3.new(0.14, 0.14, 0.12), PINK, Enum.Material.SmoothPlastic)

	elseif a == "FlotadorBurbuja" then
		-- Flotador salvavidas turquesa con franjas crema, carita y burbujas de jabón.
		for i = 1, 12 do
			local ang = math.rad((i - 1) * 30)
			local x = math.cos(ang) * 0.72
			local z = math.sin(ang) * 0.72
			local color = (i % 2 == 0) and item.primario or item.secundario
			local seg = ball(model, base, "Aro_" .. i, Vector3.new(x, 0.05, z), Vector3.new(0.66, 0.56, 0.66), color, Enum.Material.Fabric)
			if i == 10 then
				body = seg
			end
		end
		ball(model, base, "Burbuja_1", Vector3.new(0.12, 0.38, -0.05), Vector3.new(0.34, 0.34, 0.34), SKY, Enum.Material.Glass)
		ball(model, base, "Burbuja_2", Vector3.new(-0.2, 0.32, 0.08), Vector3.new(0.24, 0.24, 0.24), WHITE, Enum.Material.Glass)
		ball(model, base, "Burbuja_3", Vector3.new(0.0, 0.56, 0.12), Vector3.new(0.22, 0.22, 0.22), SKY, Enum.Material.Glass)
		ball(model, base, "BurbujaFlotante_1", Vector3.new(0.98, 0.8, -0.12), Vector3.new(0.28, 0.28, 0.28), SKY, Enum.Material.Glass)
		ball(model, base, "BurbujaFlotante_2", Vector3.new(1.14, 1.04, 0.08), Vector3.new(0.18, 0.18, 0.18), WHITE, Enum.Material.Glass)
		ball(model, base, "BurbujaFlotante_3", Vector3.new(-0.96, 0.72, 0.1), Vector3.new(0.24, 0.24, 0.24), SKY, Enum.Material.Glass)
		ball(model, base, "BurbujaFlotante_4", Vector3.new(-0.78, 1.0, -0.18), Vector3.new(0.16, 0.16, 0.16), WHITE, Enum.Material.Glass)
		ojos(model, base, 0.14, -1.0, 0.2, Vector3.new(0.15, 0.2, 0.1))
		brilloOjo(model, base, 0.14, -1.0, 0.2)
		ball(model, base, "Sonrisa", Vector3.new(0, 0.02, -1.04), Vector3.new(0.24, 0.1, 0.08), item.acento, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.26, 0.03, -0.93), Vector3.new(0.18, 0.12, 0.08), PINK, Enum.Material.SmoothPlastic)
			ball(model, base, "Bracito_" .. i, Vector3.new(sx * 0.98, 0.2, 0.0), Vector3.new(0.3, 0.44, 0.34), item.primario:Lerp(WHITE, 0.15), Enum.Material.Fabric)
			ball(model, base, "Piecito_" .. i, Vector3.new(sx * 0.38, -0.26, -0.42), Vector3.new(0.36, 0.26, 0.46), item.acento, Enum.Material.SmoothPlastic)
		end

	elseif a == "TrofeoCampeon" then
		-- Trofeo dorado con asas, base lavanda, carita, confeti y estrella celeste.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.08, 0), Vector3.new(1.52, 1.46, 1.42), item.primario, Enum.Material.SmoothPlastic)
		cyl(model, base, "BordeCopa", Vector3.new(0, 0.74, 0), Vector3.new(0.2, 1.68, 1.68), item.secundario, Enum.Material.SmoothPlastic)
		cyl(model, base, "Tallo", Vector3.new(0, -0.66, 0), Vector3.new(0.5, 0.36, 0.36), item.primario, Enum.Material.SmoothPlastic)
		cyl(model, base, "Base", Vector3.new(0, -1.06, 0), Vector3.new(0.28, 1.42, 1.42), LAVENDER, Enum.Material.SmoothPlastic)
		block(model, base, "PlacaBase", Vector3.new(0, -1.06, -0.67), Vector3.new(0.62, 0.24, 0.12), item.secundario, Enum.Material.SmoothPlastic)
		ball(model, base, "SoporteEstrella", Vector3.new(0, 0.94, -0.04), Vector3.new(0.22, 0.26, 0.22), item.primario, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "AsaArriba_" .. i, Vector3.new(sx * 0.82, 0.52, 0.0), Vector3.new(0.34, 0.34, 0.34), item.primario, Enum.Material.SmoothPlastic)
			ball(model, base, "AsaFuera_" .. i, Vector3.new(sx * 1.06, 0.26, 0.0), Vector3.new(0.44, 0.44, 0.4), item.primario:Lerp(WHITE, 0.15), Enum.Material.SmoothPlastic)
			ball(model, base, "AsaAbajo_" .. i, Vector3.new(sx * 0.82, 0.0, 0.0), Vector3.new(0.34, 0.34, 0.34), item.primario, Enum.Material.SmoothPlastic)
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.56, 0.1, -0.6), Vector3.new(0.26, 0.16, 0.1), PINK, Enum.Material.SmoothPlastic)
		end
		ojos(model, base, 0.26, -0.72, 0.32, Vector3.new(0.18, 0.23, 0.12))
		brilloOjo(model, base, 0.26, -0.72, 0.32)
		ball(model, base, "Sonrisa", Vector3.new(0, 0.06, -0.73), Vector3.new(0.34, 0.14, 0.1), item.secundario, Enum.Material.SmoothPlastic)
		estrella(model, base, "Estrella", Vector3.new(0, 1.32, -0.04), 0.46, item.acento, GOLD)
		ball(model, base, "Confeti_1", Vector3.new(-0.86, 1.12, -0.1), Vector3.new(0.18, 0.18, 0.18), PINK, Enum.Material.SmoothPlastic)
		ball(model, base, "Confeti_2", Vector3.new(0.92, 1.18, 0.06), Vector3.new(0.16, 0.16, 0.16), MINT, Enum.Material.SmoothPlastic)
		ball(model, base, "Confeti_3", Vector3.new(0.72, 1.46, -0.12), Vector3.new(0.14, 0.14, 0.14), SKY, Enum.Material.SmoothPlastic)
		ball(model, base, "Confeti_4", Vector3.new(-0.56, 1.5, 0.08), Vector3.new(0.15, 0.15, 0.15), LAVENDER, Enum.Material.SmoothPlastic)
		ball(model, base, "Confeti_5", Vector3.new(1.08, 0.78, -0.15), Vector3.new(0.16, 0.16, 0.16), item.acento, Enum.Material.SmoothPlastic)

	elseif a == "CampanaEstelar" then
		-- Campana dorada con borde lavanda, corona con joyas, halo, alas, cintas y estrella.
		body = ball(model, base, "Cuerpo", Vector3.new(0, 0.12, 0), Vector3.new(1.92, 2.0, 1.9), item.primario, Enum.Material.SmoothPlastic)
		ball(model, base, "Cascos", Vector3.new(0, 1.06, 0), Vector3.new(1.06, 0.86, 1.06), item.primario:Lerp(WHITE, 0.2), Enum.Material.SmoothPlastic)
		cyl(model, base, "BordeCampana", Vector3.new(0, -0.74, 0), Vector3.new(0.3, 2.32, 2.32), item.secundario, Enum.Material.SmoothPlastic)
		cyl(model, base, "FileteBorde", Vector3.new(0, -0.9, 0), Vector3.new(0.14, 2.44, 2.44), GOLD, Enum.Material.SmoothPlastic)
		ball(model, base, "Badajo", Vector3.new(0, -1.18, 0), Vector3.new(0.56, 0.52, 0.56), GOLD, Enum.Material.SmoothPlastic)
		ball(model, base, "BadajoPunta", Vector3.new(0, -1.42, 0), Vector3.new(0.26, 0.26, 0.26), item.acento, Enum.Material.SmoothPlastic)
		ojos(model, base, 0.3, -0.94, 0.38, Vector3.new(0.21, 0.27, 0.13))
		brilloOjo(model, base, 0.3, -0.94, 0.38)
		ball(model, base, "Sonrisa", Vector3.new(0, 0.06, -0.95), Vector3.new(0.38, 0.16, 0.11), item.acento, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Mejilla_" .. i, Vector3.new(sx * 0.62, 0.12, -0.76), Vector3.new(0.3, 0.18, 0.12), PINK, Enum.Material.SmoothPlastic)
		end
		-- Corona real sobre la campana
		cyl(model, base, "CoronaBase", Vector3.new(0, 1.52, 0), Vector3.new(0.22, 1.2, 1.2), GOLD, Enum.Material.SmoothPlastic)
		for i = 1, 5 do
			local ang = math.rad((i - 1) * 72)
			ball(model, base, "CoronaPunta_" .. i, Vector3.new(math.cos(ang) * 0.52, 1.74, math.sin(ang) * 0.52), Vector3.new(0.26, 0.42, 0.26), (i % 2 == 0) and WHITE or GOLD, Enum.Material.SmoothPlastic)
		end
		ball(model, base, "JoyaCorona_1", Vector3.new(0, 1.52, -0.63), Vector3.new(0.2, 0.2, 0.12), PINK, Enum.Material.SmoothPlastic)
		ball(model, base, "JoyaCorona_2", Vector3.new(-0.32, 1.52, -0.54), Vector3.new(0.17, 0.17, 0.11), item.acento, Enum.Material.SmoothPlastic)
		ball(model, base, "JoyaCorona_3", Vector3.new(0.32, 1.52, -0.54), Vector3.new(0.17, 0.17, 0.11), MINT, Enum.Material.SmoothPlastic)
		-- Halo de luz
		for i = 1, 14 do
			local ang = math.rad((i - 1) * (360 / 14))
			ball(model, base, "Halo_" .. i, Vector3.new(math.cos(ang) * 0.6, 2.1, math.sin(ang) * 0.6), Vector3.new(0.16, 0.09, 0.16), (i % 2 == 0) and WHITE or GOLD, Enum.Material.Neon)
		end
		-- Alas, cintas y puntas
		for i, sx in ipairs({ -1, 1 }) do
			ball(model, base, "Ala_" .. i, Vector3.new(sx * 1.08, 0.3, 0.36), Vector3.new(0.46, 1.0, 0.36), item.secundario:Lerp(WHITE, 0.25), Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -22)))
			ball(model, base, "PlumaAla_" .. i .. "_1", Vector3.new(sx * 1.36, 0.56, 0.36), Vector3.new(0.32, 0.46, 0.3), WHITE, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -35)))
			ball(model, base, "PlumaAla_" .. i .. "_2", Vector3.new(sx * 1.44, 0.2, 0.36), Vector3.new(0.34, 0.48, 0.3), WHITE, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -25)))
			ball(model, base, "PlumaAla_" .. i .. "_3", Vector3.new(sx * 1.3, -0.16, 0.36), Vector3.new(0.3, 0.42, 0.28), item.secundario:Lerp(WHITE, 0.35), Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * -15)))
			block(model, base, "Cinta_" .. i, Vector3.new(sx * 1.08, -0.96, 0.06), Vector3.new(0.2, 0.7, 0.1), item.acento, Enum.Material.Fabric, CFrame.Angles(0, 0, math.rad(sx * 10)))
			ball(model, base, "CintaPunta_" .. i, Vector3.new(sx * 1.14, -1.34, 0.06), Vector3.new(0.22, 0.22, 0.16), PINK, Enum.Material.SmoothPlastic)
		end
		estrella(model, base, "EstrellaCorona", Vector3.new(0, 2.46, -0.04), 0.34, item.acento, WHITE)
	end

	if not body then
		return nil
	end
	rarityVisuals(model, body, item)
	model:SetAttribute("CatalogoId", item.id)
	model:SetAttribute("Nombre", item.nombre)
	model:SetAttribute("Rareza", item.rareza)
	model:SetAttribute("Zona", "escuela")
	model:SetAttribute("PosicionBase", item.posicion)
	model:SetAttribute("EsPlantilla", true)
	if item.rareza == "Legendario" then
		model:SetAttribute("CoronaLegendaria", true)
	end
	model.WorldPivot = base
	model.Parent = folder
	return model
end

local buildIDs = {}
local count = 0
for _, item in ipairs(Catalogo.EscuelaLista) do
	local model = construir(item)
	if model then
		buildIDs[#buildIDs + 1] = item.id
		count += 1
	else
		warn("[Escuela] sin constructor visual para " .. item.id .. " (" .. item.arquetipo .. ")")
	end
end

return string.format("EscuelaPlantillas=%d [%s]", count, table.concat(buildIDs, ","))
