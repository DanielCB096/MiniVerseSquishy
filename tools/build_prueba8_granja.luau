-- Construye la Granja Squishy de la prueba 8 (idempotente: reemplaza solo
-- Workspace.SquishyMiniatura.Granja). Todos los objetos son primitivas pastel
-- propias. Las 12 plantillas coleccionables viven en build_prueba8_animales.

local Workspace = game:GetService("Workspace")
local root = Workspace:WaitForChild("SquishyMiniatura")

local old = root:FindFirstChild("Granja")
if old then
	old:Destroy()
end

local granja = Instance.new("Model")
granja.Name = "Granja"

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function parte(parent, name, size, pos, color, material, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	if opts then
		for key, value in pairs(opts) do
			p[key] = value
		end
	end
	p.Parent = parent
	return p
end

local function bloque(parent, name, size, pos, color, material, opts)
	return parte(parent, name, size, pos, color, material, opts)
end

local function cilindro(parent, name, altura, diametro, pos, color, material, opts)
	local props = {}
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	props.Shape = Enum.PartType.Cylinder
	if not props.CFrame then
		props.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	end
	return parte(parent, name, Vector3.new(altura, diametro, diametro), pos, color, material, props)
end

local function esfera(parent, name, size, pos, color, material, opts)
	local props = {}
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	props.Shape = Enum.PartType.Ball
	return parte(parent, name, size, pos, color, material, props)
end

local function solido(extra)
	local base = { CanCollide = true, CanTouch = true, CanQuery = true }
	if extra then
		for key, value in pairs(extra) do
			base[key] = value
		end
	end
	return base
end

local function etiqueta(part, face, text, textColor, background)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Letrero"
	gui.Face = face
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 100
	gui.Parent = part
	local bg = Instance.new("Frame")
	bg.Name = "Fondo"
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = background
	bg.BackgroundTransparency = 0
	bg.BorderSizePixel = 0
	bg.Parent = gui
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.TextStrokeTransparency = 0.8
	label.TextStrokeColor3 = background:Lerp(rgb(70, 45, 85), 0.35)
	label.Parent = bg
	return gui
end

local function cartel(parent, name, pos, width, text, bg, fg, height)
	local p = bloque(parent, name, Vector3.new(width, height or 1.35, 0.28), pos, bg, Enum.Material.SmoothPlastic)
	etiqueta(p, Enum.NormalId.Front, text, fg, bg)
	return p
end

local function cartelConPostes(parent, nombre, pos, width, text, bg, fg, height, postColor, postZ)
	local sign = cartel(parent, "Cartel" .. nombre, pos, width, text, bg, fg, height)
	local bottom = pos.Y - (height or 1.35) * 0.5
	local postH = math.max(0.2, bottom)
	for i, dx in ipairs({ -width * 0.38, width * 0.38 }) do
		bloque(parent, "Poste" .. nombre .. "_" .. i, Vector3.new(0.26, postH, 0.26), Vector3.new(pos.X + dx, postH * 0.5, pos.Z + (postZ or 0.18)), postColor or WOOD, Enum.Material.SmoothPlastic)
	end
	return sign
end

local CREAM = rgb(255, 244, 225)
local MINT = rgb(199, 236, 211)
local MINT_DARK = rgb(123, 192, 157)
local PINK = rgb(249, 170, 199)
local ROSE = rgb(232, 131, 164)
local LAVENDER = rgb(191, 171, 238)
local SKY = rgb(164, 219, 244)
local WATER = rgb(145, 212, 241)
local WOOD = rgb(228, 190, 151)
local WOOD_DARK = rgb(181, 138, 108)
local SOIL = rgb(169, 126, 107)
local SOIL_LIGHT = rgb(198, 156, 128)
local LEAF = rgb(116, 188, 146)
local LEAF_DARK = rgb(82, 150, 122)
local GOLD = rgb(249, 204, 113)
local STONE = rgb(215, 208, 230)
local INK = rgb(82, 58, 99)

--------------------------------------------------------------------------------
-- PLATAFORMA, CAMINOS, PUENTE Y ARCO DE ENTRADA
--------------------------------------------------------------------------------
local plataforma = bloque(granja, "Plataforma", Vector3.new(84, 1, 72), Vector3.new(66, -0.5, 66), MINT, Enum.Material.SmoothPlastic, solido())
bloque(granja, "ZocaloPlataforma", Vector3.new(86, 0.5, 74), Vector3.new(66, -0.95, 66), LAVENDER, Enum.Material.SmoothPlastic)

local caminos = Instance.new("Folder")
caminos.Name = "Caminos"
caminos.Parent = granja
bloque(caminos, "CaminoPrincipal", Vector3.new(82, 0.14, 8), Vector3.new(66, 0.07, 68), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoHuerto", Vector3.new(8, 0.14, 14), Vector3.new(48, 0.07, 79), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoCorral", Vector3.new(8, 0.14, 14), Vector3.new(82, 0.07, 79), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoGranero", Vector3.new(8, 0.14, 32), Vector3.new(80, 0.07, 52), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoEstanque", Vector3.new(8, 0.14, 12), Vector3.new(48, 0.07, 64), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoMolino", Vector3.new(4, 0.14, 12), Vector3.new(101, 0.07, 74), CREAM, Enum.Material.SmoothPlastic)
for i, pos in ipairs({
	Vector3.new(32, 0.15, 68), Vector3.new(36, 0.15, 68), Vector3.new(64, 0.15, 68), Vector3.new(96, 0.15, 68),
	Vector3.new(48, 0.15, 83), Vector3.new(82, 0.15, 83), Vector3.new(80, 0.15, 64), Vector3.new(48, 0.15, 65),
}) do
	bloque(caminos, "HuellaPastel_" .. i, Vector3.new(1.2, 0.06, 1.2), pos, i % 2 == 0 and PINK or LAVENDER, Enum.Material.SmoothPlastic)
end

local entrada = Instance.new("Folder")
entrada.Name = "Entrada"
entrada.Parent = granja
bloque(entrada, "PuenteTablero", Vector3.new(10.4, 0.3, 8), Vector3.new(21.2, -0.15, 68), WOOD, Enum.Material.WoodPlanks, solido())
for i, x in ipairs({ 17.0, 19.5, 22.0, 24.5, 26.0 }) do
	bloque(entrada, "PuenteListon_" .. i, Vector3.new(0.16, 0.05, 8.05), Vector3.new(x, 0.02, 68), i % 2 == 0 and PINK or CREAM, Enum.Material.SmoothPlastic)
end
for i, z in ipairs({ 63.9, 72.1 }) do
	bloque(entrada, "BarandaArriba_" .. i, Vector3.new(10.2, 0.3, 0.32), Vector3.new(21.2, 1.1, z), PINK, Enum.Material.SmoothPlastic, solido())
	bloque(entrada, "BarandaMedio_" .. i, Vector3.new(10.2, 0.2, 0.24), Vector3.new(21.2, 0.55, z), CREAM, Enum.Material.WoodPlanks)
	for j, x in ipairs({ 16.3, 21.2, 26.1 }) do
		bloque(entrada, "PostePuente_" .. i .. "_" .. j, Vector3.new(0.38, 1.45, 0.38), Vector3.new(x, 0.725, z), LAVENDER, Enum.Material.SmoothPlastic)
		esfera(entrada, "FarolitoPuente_" .. i .. "_" .. j, Vector3.new(0.36, 0.36, 0.36), Vector3.new(x, 1.55, z), GOLD, Enum.Material.Neon)
	end
end

for i, z in ipairs({ 62.3, 73.7 }) do
	bloque(entrada, "PosteArco_" .. i, Vector3.new(0.85, 4.7, 0.85), Vector3.new(28, 2.35, z), LAVENDER, Enum.Material.SmoothPlastic, solido())
	esfera(entrada, "FarolArco_" .. i, Vector3.new(0.55, 0.55, 0.55), Vector3.new(28, 4.95, z), GOLD, Enum.Material.Neon)
end
bloque(entrada, "VigaArco", Vector3.new(1.0, 0.9, 15.0), Vector3.new(28, 4.65, 68), ROSE, Enum.Material.SmoothPlastic)
local cartelEntrada = bloque(entrada, "CartelEntrada", Vector3.new(0.32, 2.15, 14.2), Vector3.new(28, 6.0, 68), PINK, Enum.Material.SmoothPlastic)
etiqueta(cartelEntrada, Enum.NormalId.Left, "GRANJA SQUISHY", rgb(255, 250, 240), PINK)
etiqueta(cartelEntrada, Enum.NormalId.Right, "GRANJA SQUISHY", rgb(255, 250, 240), PINK)
for i, z in ipairs({ 62.3, 73.7 }) do
	esfera(entrada, "MoñoEntrada_" .. i, Vector3.new(0.85, 0.65, 0.45), Vector3.new(28.55, 3.8, z), MINT, Enum.Material.Fabric)
end

--------------------------------------------------------------------------------
-- CARPETAS DE MINIJUEGOS Y ESTACIONES
--------------------------------------------------------------------------------
local juegos = Instance.new("Folder")
juegos.Name = "Minijuegos"
juegos.Parent = granja
local fHuerto = Instance.new("Folder")
fHuerto.Name = "Huerto"
fHuerto.Parent = juegos
local fCorral = Instance.new("Folder")
fCorral.Name = "Corral"
fCorral.Parent = juegos
local fGranero = Instance.new("Folder")
fGranero.Name = "Granero"
fGranero.Parent = juegos
local fAgua = Instance.new("Folder")
fAgua.Name = "Agua"
fAgua.Parent = juegos

local function nuevaEstacion(parent, name, size, pos, color, material, id, actividad, objectText)
	local p = parte(parent, name, size, pos, color, material, solido())
	p:SetAttribute("EstacionCampo", id)
	p:SetAttribute("ActividadCampo", actividad)
	p:SetAttribute("EstadoCampo", "idle")
	p:SetAttribute("RegadaCampo", false)
	p:SetAttribute("ListoEnCampo", 0)
	p:SetAttribute("DisponibleEnCampo", 0)
	p:SetAttribute("CompletadoCampo", false)
	p:SetAttribute("UsosCampo", 0)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptCampo"
	prompt.ObjectText = objectText
	prompt.ActionText = "Preparando…"
	prompt.HoldDuration = 0.15
	prompt.MaxActivationDistance = 5
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	local anclaPrompt = esfera(p, "AnclaPrompt", Vector3.new(0.34, 0.34, 0.34), pos + Vector3.new(0, 2.2, 0), rgb(255, 231, 165), Enum.Material.Neon)
	prompt.Parent = anclaPrompt
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "Festejo"
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Rate = 12
	pe.Enabled = false
	pe.Lifetime = NumberRange.new(0.45, 0.95)
	pe.Speed = NumberRange.new(0.8, 1.8)
	pe.SpreadAngle = Vector2.new(30, 30)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.Acceleration = Vector3.new(0, 0.9, 0)
	pe.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, GOLD), ColorSequenceKeypoint.new(1, PINK) })
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(0.5, 0.28), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	pe.LightEmission = 0.8
	pe.LightInfluence = 0
	pe.Parent = p
	return p, prompt
end

--------------------------------------------------------------------------------
-- HUERTO: 6 parcelas (3 trigo, 3 maíz)
--------------------------------------------------------------------------------
local huerto = Instance.new("Folder")
huerto.Name = "Huerto"
huerto.Parent = granja

local function crearParcela(id, nombre, x, z, esTrigo)
	local p = nuevaEstacion(fHuerto, "Minijuegos_" .. id, Vector3.new(3.6, 0.55, 3.6), Vector3.new(x, 0.45, z), SOIL, Enum.Material.Ground, id, "huerto", nombre)
	for i, dx in ipairs({ -0.95, 0.0, 0.95 }) do
		esfera(p, "SemillaVisual_" .. i, Vector3.new(0.23, 0.15, 0.23), Vector3.new(x + dx, 0.77, z + 0.2), SOIL_LIGHT, Enum.Material.SmoothPlastic)
		esfera(p, "BroteVisual_" .. i, Vector3.new(0.3, 0.68, 0.3), Vector3.new(x + dx, 1.13, z + 0.2), LEAF, Enum.Material.SmoothPlastic, { Transparency = 1 })
		esfera(p, "BroteVisual_Hoja_" .. i, Vector3.new(0.5, 0.2, 0.3), Vector3.new(x + dx + 0.18, 1.2, z + 0.2), LEAF_DARK, Enum.Material.SmoothPlastic, { Transparency = 1 })
		esfera(p, "CultivoVisual_" .. i, Vector3.new(0.48, esTrigo and 1.9 or 1.6, 0.48), Vector3.new(x + dx, esTrigo and 1.75 or 1.62, z + 0.2), esTrigo and GOLD or rgb(255, 197, 128), Enum.Material.SmoothPlastic, { Transparency = 1 })
		esfera(p, "CultivoVisual_Hoja_" .. i, Vector3.new(0.78, 0.26, 0.36), Vector3.new(x + dx + 0.25, 1.35, z + 0.2), LEAF, Enum.Material.SmoothPlastic, { Transparency = 1 })
		esfera(p, "RegadoVisual_" .. i, Vector3.new(0.2, 0.3, 0.2), Vector3.new(x + dx * 0.8, 1.08, z - 0.55), SKY, Enum.Material.Neon, { Transparency = 1 })
	end
	for i, off in ipairs({
		{ Vector3.new(0, 0.7, -1.85), Vector3.new(3.85, 0.25, 0.24) },
		{ Vector3.new(0, 0.7, 1.85), Vector3.new(3.85, 0.25, 0.24) },
		{ Vector3.new(-1.85, 0.7, 0), Vector3.new(0.24, 0.25, 3.85) },
		{ Vector3.new(1.85, 0.7, 0), Vector3.new(0.24, 0.25, 3.85) },
	}) do
		bloque(huerto, "Borde_" .. id .. "_" .. i, off[2], Vector3.new(x + off[1].X, off[1].Y, z + off[1].Z), WOOD, Enum.Material.Wood)
	end
	return p
end

crearParcela("parcela_01", "Parcela de Trigo 1", 42, 90, true)
crearParcela("parcela_02", "Parcela de Maíz 1", 47, 90, false)
crearParcela("parcela_03", "Parcela de Trigo 2", 52, 90, true)
crearParcela("parcela_04", "Parcela de Trigo 3", 42, 96, true)
crearParcela("parcela_05", "Parcela de Maíz 2", 47, 96, false)
crearParcela("parcela_06", "Parcela de Maíz 3", 52, 96, false)

cartelConPostes(huerto, "Huerto", Vector3.new(48, 3.7, 81.4), 16.5, "HUERTO · PLANTAR · REGAR · COSECHA", LEAF_DARK, rgb(255, 250, 240), 1.4, WOOD, 0.22)
for i, def in ipairs({
	{ Vector3.new(34.5, 0, 87.5), 2.6 },
	{ Vector3.new(60.2, 0, 91.0), 2.9 },
	{ Vector3.new(34.5, 0, 93.5), 2.3 },
	{ Vector3.new(60.2, 0, 99.0), 2.5 },
}) do
	local pos = def[1]
	local h = def[2]
	cilindro(huerto, "TalloGirasol_" .. i, h, 0.16, pos + Vector3.new(0, h * 0.5, 0), LEAF_DARK, Enum.Material.SmoothPlastic)
	esfera(huerto, "FlorGirasol_" .. i, Vector3.new(0.32, 1.35, 1.35), pos + Vector3.new(0, h + 0.1, 0), GOLD, Enum.Material.SmoothPlastic)
	esfera(huerto, "CentroGirasol_" .. i, Vector3.new(0.24, 0.65, 0.65), pos + Vector3.new(-0.2, h + 0.1, 0), WOOD_DARK, Enum.Material.SmoothPlastic)
	esfera(huerto, "HojaGirasol_" .. i, Vector3.new(0.18, 0.85, 0.5), pos + Vector3.new(0.4, h * 0.45, 0.1), LEAF, Enum.Material.SmoothPlastic)
end

--------------------------------------------------------------------------------
-- CORRAL: valla, animales decorativos y 3 comederos
--------------------------------------------------------------------------------
local corral = Instance.new("Folder")
corral.Name = "Corral"
corral.Parent = granja

local function tramoValla(parent, name, x1, z1, x2, z2)
	local dx, dz = x2 - x1, z2 - z1
	local largo = math.sqrt(dx * dx + dz * dz)
	for _, y in ipairs({ 0.55, 1.05 }) do
		bloque(parent, name .. "_Baranda_" .. y, Vector3.new(math.abs(dx) + 0.22, 0.16, math.abs(dz) + 0.22), Vector3.new((x1 + x2) * 0.5, y, (z1 + z2) * 0.5), CREAM, Enum.Material.WoodPlanks, solido())
	end
	local cantidad = math.max(1, math.floor(largo / 3.6 + 0.5))
	for i = 0, cantidad do
		local t = i / cantidad
		bloque(parent, name .. "_Poste_" .. i, Vector3.new(0.38, 1.6, 0.38), Vector3.new(x1 + dx * t, 0.8, z1 + dz * t), PINK, Enum.Material.SmoothPlastic, solido())
		esfera(parent, name .. "_Tope_" .. i, Vector3.new(0.5, 0.22, 0.5), Vector3.new(x1 + dx * t, 1.66, z1 + dz * t), LAVENDER, Enum.Material.SmoothPlastic)
	end
end

tramoValla(corral, "VallaSurIzq", 68, 82, 80, 82)
tramoValla(corral, "VallaSurDer", 88, 82, 96, 82)
tramoValla(corral, "VallaNorte", 68, 100, 96, 100)
tramoValla(corral, "VallaOeste", 68, 82, 68, 100)
tramoValla(corral, "VallaEste", 96, 82, 96, 100)
for _, z in ipairs({ 85.5, 89.5 }) do
	bloque(corral, "Tranca_" .. z, Vector3.new(7.4, 0.18, 0.22), Vector3.new(84, 0.55 + (z - 85.5) * 0.08, z), WOOD, Enum.Material.WoodPlanks)
end

local function crearAnimalCorral(parent, name, pos, primario, secundario, kind)
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("AnimalGranja", true)
	local body
	if kind == "gallina" then
		body = esfera(model, "Cuerpo", Vector3.new(1.7, 1.35, 1.9), pos + Vector3.new(0, 1.05, 0), primario, Enum.Material.Fabric)
		esfera(model, "Cabeza", Vector3.new(1.05, 1.0, 1.0), pos + Vector3.new(0, 1.9, -0.7), primario, Enum.Material.Fabric)
		esfera(model, "Cresta", Vector3.new(0.34, 0.34, 0.5), pos + Vector3.new(0, 2.48, -0.72), PINK, Enum.Material.SmoothPlastic)
		esfera(model, "Pico", Vector3.new(0.55, 0.25, 0.5), pos + Vector3.new(0, 1.88, -1.32), GOLD, Enum.Material.SmoothPlastic)
		for i, sx in ipairs({ -0.3, 0.3 }) do
			esfera(model, "Ojo_" .. i, Vector3.new(0.14, 0.17, 0.1), pos + Vector3.new(sx, 2.02, -1.1), INK, Enum.Material.SmoothPlastic)
			esfera(model, "Ala_" .. i, Vector3.new(0.32, 0.7, 0.95), pos + Vector3.new(sx * 2.3, 1.05, 0), secundario, Enum.Material.Fabric)
			esfera(model, "Pie_" .. i, Vector3.new(0.36, 0.25, 0.5), pos + Vector3.new(sx, 0.2, -0.15), GOLD, Enum.Material.SmoothPlastic)
		end
	elseif kind == "vaca" then
		body = esfera(model, "Cuerpo", Vector3.new(2.2, 1.65, 2.6), pos + Vector3.new(0, 1.35, 0), primario, Enum.Material.Fabric)
		esfera(model, "Cabeza", Vector3.new(1.55, 1.4, 1.45), pos + Vector3.new(0, 1.65, -1.35), primario, Enum.Material.Fabric)
		esfera(model, "Hocico", Vector3.new(1.0, 0.68, 0.55), pos + Vector3.new(0, 1.48, -2.02), secundario, Enum.Material.Fabric)
		esfera(model, "Mancha_1", Vector3.new(0.85, 0.35, 1.0), pos + Vector3.new(-0.65, 2.12, 0.3), secundario, Enum.Material.Fabric)
		esfera(model, "Mancha_2", Vector3.new(0.65, 0.32, 0.75), pos + Vector3.new(0.66, 1.95, -0.4), LAVENDER, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			esfera(model, "Orejita_" .. i, Vector3.new(0.55, 0.36, 0.42), pos + Vector3.new(sx * 0.85, 2.3, -1.25), primario, Enum.Material.Fabric)
			esfera(model, "Cuernito_" .. i, Vector3.new(0.28, 0.45, 0.28), pos + Vector3.new(sx * 0.52, 2.47, -1.25), GOLD, Enum.Material.SmoothPlastic)
			esfera(model, "Ojo_" .. i, Vector3.new(0.2, 0.24, 0.13), pos + Vector3.new(sx * 0.4, 1.88, -1.98), INK, Enum.Material.SmoothPlastic)
			for _, sz in ipairs({ -0.78, 0.78 }) do
				esfera(model, "Pata_" .. i .. "_" .. sz, Vector3.new(0.55, 0.92, 0.6), pos + Vector3.new(sx * 0.67, 0.56, sz), primario, Enum.Material.Fabric)
			end
		end
		esfera(model, "Cola", Vector3.new(0.25, 0.9, 0.25), pos + Vector3.new(0, 1.6, 1.36), primario, Enum.Material.Fabric)
		esfera(model, "Cascabel", Vector3.new(0.42, 0.42, 0.3), pos + Vector3.new(0, 1.15, -1.65), GOLD, Enum.Material.SmoothPlastic)
	else
		body = esfera(model, "Cuerpo", Vector3.new(2.05, 1.5, 2.15), pos + Vector3.new(0, 1.25, 0), primario, Enum.Material.Fabric)
		for i, def in ipairs({
			{ Vector3.new(-0.72, 1.62, 0.15), Vector3.new(1.05, 1.05, 1.0) },
			{ Vector3.new(0.72, 1.62, 0.15), Vector3.new(1.05, 1.05, 1.0) },
			{ Vector3.new(0, 1.95, 0.42), Vector3.new(1.15, 1.2, 1.12) },
			{ Vector3.new(0, 1.75, -0.52), Vector3.new(1.05, 1.05, 1.05) },
		}) do
			esfera(model, "Lana_" .. i, def[2], pos + def[1], primario:Lerp(CREAM, 0.2), Enum.Material.Fabric)
		end
		esfera(model, "Carita", Vector3.new(1.08, 1.0, 0.95), pos + Vector3.new(0, 1.38, -1.02), secundario, Enum.Material.Fabric)
		for i, sx in ipairs({ -1, 1 }) do
			esfera(model, "Orejita_" .. i, Vector3.new(0.44, 0.28, 0.32), pos + Vector3.new(sx * 0.72, 1.7, -0.94), secundario, Enum.Material.Fabric)
			esfera(model, "Ojo_" .. i, Vector3.new(0.17, 0.21, 0.12), pos + Vector3.new(sx * 0.3, 1.52, -1.48), INK, Enum.Material.SmoothPlastic)
			for _, sz in ipairs({ -0.52, 0.52 }) do
				esfera(model, "Patita_" .. i .. "_" .. sz, Vector3.new(0.38, 0.6, 0.4), pos + Vector3.new(sx * 0.52, 0.42, sz), secundario, Enum.Material.Fabric)
			end
		end
		esfera(model, "Nariz", Vector3.new(0.16, 0.12, 0.12), pos + Vector3.new(0, 1.3, -1.52), PINK, Enum.Material.SmoothPlastic)
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	model.PrimaryPart = body
	model.Parent = parent
	return model
end

local animalesCorral = Instance.new("Folder")
animalesCorral.Name = "Animales"
animalesCorral.Parent = corral
crearAnimalCorral(animalesCorral, "GallinaPastel", Vector3.new(74, 0, 93.2), rgb(255, 239, 205), PINK, "gallina")
crearAnimalCorral(animalesCorral, "VacaPastel", Vector3.new(83, 0, 94.2), rgb(255, 238, 246), rgb(210, 231, 250), "vaca")
crearAnimalCorral(animalesCorral, "OvejitaCorral", Vector3.new(92, 0, 94.0), rgb(246, 240, 255), rgb(213, 198, 245), "oveja")

local function crearComedero(id, nombre, x, color)
	local p = nuevaEstacion(fCorral, "Minijuegos_" .. id, Vector3.new(2.8, 1.1, 1.8), Vector3.new(x, 0.7, 89), color, Enum.Material.SmoothPlastic, id, "corral", nombre)
	for i, dx in ipairs({ -0.8, 0.0, 0.8 }) do
		esfera(p, "ComidaVisual_" .. i, Vector3.new(0.34, 0.24, 0.34), Vector3.new(x + dx, 1.315, 89), GOLD, Enum.Material.SmoothPlastic)
	end
	bloque(corral, "BordeComedero_" .. id, Vector3.new(3.0, 0.16, 2.0), Vector3.new(x, 1.28, 89), CREAM, Enum.Material.SmoothPlastic)
	return p
end

crearComedero("comedero_01", "Comedero de Gallinas", 74, PINK)
crearComedero("comedero_02", "Comedero de Vacas", 83, LAVENDER)
crearComedero("comedero_03", "Merienda Mixta", 92, GOLD)
cartelConPostes(corral, "Corral", Vector3.new(82, 3.7, 80.8), 15.0, "CORRAL · ALIMENTA A LOS ANIMALES", PINK, INK, 1.4, WOOD, 0.2)
for i, x in ipairs({ 70.2, 94.0 }) do
	bloque(corral, "FardoCorral_" .. i, Vector3.new(2.2, 1.2, 1.6), Vector3.new(x, 0.6, 84.8), GOLD, Enum.Material.Fabric, solido())
	bloque(corral, "CuerdaFardo_" .. i, Vector3.new(2.26, 0.16, 1.66), Vector3.new(x, 0.62, 84.8), WOOD_DARK, Enum.Material.Fabric)
end

--------------------------------------------------------------------------------
-- ESTANQUE: agua, piedras, nenúfares y rueda de agua
--------------------------------------------------------------------------------
local estanque = Instance.new("Folder")
estanque.Name = "Estanque"
estanque.Parent = granja
bloque(estanque, "FondoEstanque", Vector3.new(18.8, 0.12, 12.8), Vector3.new(48, 0.06, 52), rgb(122, 185, 216), Enum.Material.SmoothPlastic)
local aguaEstanque = bloque(estanque, "AguaEstanque", Vector3.new(18.0, 0.2, 12.0), Vector3.new(48, 0.15, 52), WATER, Enum.Material.Glass, { Transparency = 0.22 })
for i, def in ipairs({
	{ Vector3.new(38.6, 0.28, 45.6), 1.3 }, { Vector3.new(43, 0.28, 45.2), 1.0 }, { Vector3.new(48, 0.28, 45.2), 1.2 }, { Vector3.new(53, 0.28, 45.2), 1.0 }, { Vector3.new(57.4, 0.28, 45.6), 1.3 },
	{ Vector3.new(38.6, 0.28, 58.4), 1.2 }, { Vector3.new(43, 0.28, 58.8), 1.0 }, { Vector3.new(48, 0.28, 58.8), 1.25 }, { Vector3.new(53, 0.28, 58.8), 1.0 }, { Vector3.new(57.4, 0.28, 58.4), 1.25 },
}) do
	esfera(estanque, "PiedraEstanque_" .. i, Vector3.new(def[2], 0.5, def[2] * 0.85), def[1], i % 2 == 0 and STONE or LAVENDER, Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ 42.5, 49.2, 1.45 }, { 46.2, 54.8, 1.25 }, { 51.8, 50.2, 1.4 }, { 54.8, 55.4, 1.2 }, { 44.8, 56.2, 1.15 },
}) do
	local x, z, d = def[1], def[2], def[3]
	cilindro(estanque, "Nenufar_" .. i, 0.12, d, Vector3.new(x, 0.28, z), LEAF, Enum.Material.SmoothPlastic)
	if i ~= 2 then
		esfera(estanque, "FlorNenufar_" .. i, Vector3.new(0.36, 0.45, 0.36), Vector3.new(x + 0.12, 0.47, z), PINK, Enum.Material.SmoothPlastic)
		esfera(estanque, "CentroNenufar_" .. i, Vector3.new(0.24, 0.22, 0.24), Vector3.new(x + 0.12, 0.64, z), GOLD, Enum.Material.Neon)
	end
end
-- Rueda de agua: el modelo gira alrededor de su cubo (hubPos) en Z.
local hubPos = Vector3.new(59.9, 2.55, 52.0)
local ruedaAgua = Instance.new("Model")
ruedaAgua.Name = "RuedaAgua"
local hubRueda = esfera(ruedaAgua, "Cubo", Vector3.new(1.25, 1.25, 1.25), hubPos, GOLD, Enum.Material.SmoothPlastic)
for i = 1, 8 do
	local ang = math.rad((i - 1) * 45)
	local dir = Vector3.new(math.cos(ang), math.sin(ang), 0)
	bloque(ruedaAgua, "Rayo_" .. i, Vector3.new(4.9, 0.25, 0.26), hubPos + dir * 2.45, i % 2 == 0 and MINT or PINK, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(hubPos + dir * 2.45) * CFrame.Angles(0, 0, ang) })
	esfera(ruedaAgua, "Paleta_" .. i, Vector3.new(0.6, 0.95, 0.55), hubPos + dir * 2.55, i % 2 == 0 and LAVENDER or CREAM, Enum.Material.SmoothPlastic)
end
ruedaAgua.PrimaryPart = hubRueda
ruedaAgua.Parent = estanque
for i, z in ipairs({ 49.8, 54.2 }) do
	bloque(estanque, "SoporteRueda_" .. i, Vector3.new(0.55, 3.0, 0.55), Vector3.new(59.9, 1.5, z), WOOD_DARK, Enum.Material.WoodPlanks, solido())
	bloque(estanque, "TravesañoRueda_" .. i, Vector3.new(1.8, 0.35, 0.55), Vector3.new(59.9, 2.55, z), WOOD, Enum.Material.WoodPlanks)
end

local function crearFuga(id, nombre, pos)
	local p = nuevaEstacion(fAgua, "Minijuegos_" .. id, Vector3.new(1.9, 1.0, 1.1), pos, LAVENDER, Enum.Material.Metal, id, "agua", nombre)
	for i, off in ipairs({
		Vector3.new(0.95, 0.55, 0.0), Vector3.new(0.92, 0.22, 0.18), Vector3.new(-0.95, 0.46, 0.0),
	}) do
		esfera(p, "AguaFuga_Gota_" .. i, Vector3.new(0.36, 0.5, 0.36), pos + off, SKY, Enum.Material.Neon)
	end
	cilindro(p, "AguaFuga_Chorro", 0.95, 0.22, pos + Vector3.new(-1.05, -0.1, 0), SKY, Enum.Material.Neon)
	esfera(p, "Tornillo_" .. id, Vector3.new(0.45, 0.45, 0.25), pos + Vector3.new(0, 0.55, -0.6), GOLD, Enum.Material.SmoothPlastic)
	return p
end
crearFuga("fuga_01", "Fuga oeste", Vector3.new(37.5, 0.7, 47))
crearFuga("fuga_02", "Fuga sur", Vector3.new(48, 0.7, 60.8))
crearFuga("fuga_03", "Fuga este", Vector3.new(58.2, 0.7, 57))
cartelConPostes(estanque, "Estanque", Vector3.new(48, 3.7, 65.8), 16.2, "ESTANQUE · REPARA LAS 3 FUGAS", SKY, INK, 1.4, WOOD_DARK, 0.2)

--------------------------------------------------------------------------------
-- GRANERO: edificio abierto al sur y 2 mesas de preparación
--------------------------------------------------------------------------------
local granero = Instance.new("Folder")
granero.Name = "Granero"
granero.Parent = granja
bloque(granero, "PisoGranero", Vector3.new(24, 0.2, 24), Vector3.new(80, 0.11, 50), WOOD, Enum.Material.WoodPlanks)
bloque(granero, "ParedIzq", Vector3.new(0.8, 7.6, 24), Vector3.new(68.4, 3.8, 50), ROSE, Enum.Material.SmoothPlastic, solido())
bloque(granero, "ParedDer", Vector3.new(0.8, 7.6, 24), Vector3.new(91.6, 3.8, 50), ROSE, Enum.Material.SmoothPlastic, solido())
bloque(granero, "ParedFondo", Vector3.new(22.4, 7.6, 0.8), Vector3.new(80, 3.8, 61.6), ROSE, Enum.Material.SmoothPlastic, solido())
bloque(granero, "ParedFrenteIzq", Vector3.new(7.2, 7.6, 0.8), Vector3.new(72.4, 3.8, 38.4), ROSE, Enum.Material.SmoothPlastic, solido())
bloque(granero, "ParedFrenteDer", Vector3.new(7.2, 7.6, 0.8), Vector3.new(87.6, 3.8, 38.4), ROSE, Enum.Material.SmoothPlastic, solido())
bloque(granero, "DintelFrente", Vector3.new(8.8, 1.7, 0.8), Vector3.new(80, 6.75, 38.4), ROSE, Enum.Material.SmoothPlastic, solido())
for i, x in ipairs({ 75.75, 84.25 }) do
	bloque(granero, "MarcoPuerta_" .. i, Vector3.new(0.5, 5.9, 1.0), Vector3.new(x, 2.95, 38.1), CREAM, Enum.Material.Wood)
end
bloque(granero, "MarcoPuertaArriba", Vector3.new(9.0, 0.5, 1.0), Vector3.new(80, 5.9, 38.1), CREAM, Enum.Material.Wood)
for i, def in ipairs({
	{ Vector3.new(68.15, 3.85, 38.15), Vector3.new(0.55, 7.7, 0.55) },
	{ Vector3.new(91.85, 3.85, 38.15), Vector3.new(0.55, 7.7, 0.55) },
	{ Vector3.new(68.15, 3.85, 61.85), Vector3.new(0.55, 7.7, 0.55) },
	{ Vector3.new(91.85, 3.85, 61.85), Vector3.new(0.55, 7.7, 0.55) },
}) do
	bloque(granero, "EsquineroGranero_" .. i, def[2], def[1], CREAM, Enum.Material.Wood)
end
-- Techo a dos aguas (cresta en x=80, z=50)
for i, def in ipairs({
	{ Vector3.new(74.0, 8.9, 50), math.rad(14.0) },
	{ Vector3.new(86.0, 8.9, 50), math.rad(-14.0) },
}) do
	bloque(granero, "TechoGranero_" .. i, Vector3.new(13.1, 0.5, 26.8), def[1], rgb(205, 147, 188), Enum.Material.SmoothPlastic, { CFrame = CFrame.new(def[1]) * CFrame.Angles(0, 0, def[2]) })
end
bloque(granero, "CumbreraGranero", Vector3.new(0.75, 0.55, 27.0), Vector3.new(80, 10.62, 50), CREAM, Enum.Material.SmoothPlastic)
bloque(granero, "VentanaRedondaMarco", Vector3.new(2.6, 2.6, 0.25), Vector3.new(80, 8.95, 38.05), CREAM, Enum.Material.SmoothPlastic)
bloque(granero, "VentanaRedonda", Vector3.new(2.0, 2.0, 0.32), Vector3.new(80, 8.95, 38.0), SKY, Enum.Material.Glass, { Transparency = 0.2 })
cartel(granero, "CartelGranero", Vector3.new(80, 7.15, 37.95), 14.2, "GRANERO · PREPARAR", CREAM, INK, 1.35)
local luzGranero = Instance.new("PointLight")
luzGranero.Name = "LuzCalidaGranero"
luzGranero.Color = rgb(255, 216, 164)
luzGranero.Brightness = 1.1
luzGranero.Range = 20
luzGranero.Shadows = false
luzGranero.Parent = parte(granero, "FocoGranero", Vector3.new(0.4, 0.4, 0.4), Vector3.new(80, 7.1, 54), GOLD, Enum.Material.Neon)
for i, def in ipairs({
	{ Vector3.new(70.9, 0.95, 42.0), Vector3.new(2.2, 1.25, 1.7) },
	{ Vector3.new(89.0, 0.95, 58.6), Vector3.new(2.2, 1.25, 1.7) },
	{ Vector3.new(89.2, 0.75, 42.6), Vector3.new(1.5, 0.9, 1.3) },
}) do
	bloque(granero, "Fardo_" .. i, def[2], def[1], GOLD, Enum.Material.Fabric)
	bloque(granero, "CuerdaFardo_" .. i, Vector3.new(def[2].X + 0.08, 0.15, def[2].Z + 0.08), def[1] + Vector3.new(0, 0.02, 0), WOOD_DARK, Enum.Material.Fabric)
end

local function crearMesa(id, nombre, x, color, esTarta)
	local p = nuevaEstacion(fGranero, "Minijuegos_" .. id, Vector3.new(3.4, 0.36, 2.4), Vector3.new(x, 1.65, 52), color, Enum.Material.Wood, id, "granero", nombre)
	for i, off in ipairs({
		Vector3.new(-1.35, -0.75, -0.85), Vector3.new(-1.35, -0.75, 0.85),
		Vector3.new(1.35, -0.75, -0.85), Vector3.new(1.35, -0.75, 0.85),
	}) do
		bloque(granero, "PataMesa_" .. id .. "_" .. i, Vector3.new(0.28, 1.5, 0.28), Vector3.new(x + off.X, 0.75, 52 + off.Z), WOOD_DARK, Enum.Material.Wood)
	end
	esfera(p, "TrabajoVisual_1", Vector3.new(1.2, 0.6, 1.2), Vector3.new(x, 2.08, 52), LAVENDER, Enum.Material.SmoothPlastic, { Transparency = 1 })
	esfera(p, "TrabajoVisual_2", Vector3.new(0.55, 0.38, 0.55), Vector3.new(x + 0.7, 2.05, 52.1), GOLD, Enum.Material.SmoothPlastic, { Transparency = 1 })
	if esTarta then
		esfera(p, "ListoVisual_1", Vector3.new(1.5, 0.55, 1.5), Vector3.new(x, 2.12, 52), GOLD, Enum.Material.SmoothPlastic, { Transparency = 1 })
		esfera(p, "ListoVisual_2", Vector3.new(0.55, 0.3, 0.55), Vector3.new(x, 2.44, 52), PINK, Enum.Material.SmoothPlastic, { Transparency = 1 })
	else
		esfera(p, "ListoVisual_1", Vector3.new(1.55, 0.85, 1.1), Vector3.new(x, 2.2, 52), rgb(255, 211, 140), Enum.Material.SmoothPlastic, { Transparency = 1 })
		esfera(p, "ListoVisual_2", Vector3.new(0.55, 0.26, 0.5), Vector3.new(x, 2.6, 52), CREAM, Enum.Material.SmoothPlastic, { Transparency = 1 })
	end
	return p
end
crearMesa("mesa_pan", "Mesa del Pan", 77, LAVENDER, false)
crearMesa("mesa_tarta", "Mesa de Tarta", 84, MINT, true)

--------------------------------------------------------------------------------
-- MOLINO: torre, escalera de 20 escalones y rotor; cima = punto legendario
--------------------------------------------------------------------------------
local molino = Instance.new("Model")
molino.Name = "Molino"
local cuerpoBase = cilindro(molino, "CuerpoBase", 10, 9, Vector3.new(101, 5, 92), CREAM, Enum.Material.SmoothPlastic, solido())
cilindro(molino, "CuerpoAlto", 9.7, 7, Vector3.new(101, 14.85, 92), PINK, Enum.Material.SmoothPlastic, solido())
cilindro(molino, "AroMolino_Bajo", 0.5, 9.5, Vector3.new(101, 9.8, 92), LAVENDER, Enum.Material.SmoothPlastic)
cilindro(molino, "AroMolino_Alto", 0.45, 7.45, Vector3.new(101, 18.7, 92), GOLD, Enum.Material.Neon)
local mirador = cilindro(molino, "Mirador", 0.6, 10.8, Vector3.new(101, 19.4, 92), MINT_DARK, Enum.Material.SmoothPlastic, solido())
cilindro(molino, "TechoRosa", 0.8, 5.2, Vector3.new(101, 20.1, 92), ROSE, Enum.Material.SmoothPlastic)
for i = 1, 8 do
	local ang = math.rad((i - 1) * 45)
	esfera(molino, "FarolMirador_" .. i, Vector3.new(0.34, 0.34, 0.34), Vector3.new(101 + math.cos(ang) * 4.9, 20.15, 92 + math.sin(ang) * 4.9), GOLD, Enum.Material.Neon)
end
bloque(molino, "VentanaMolino", Vector3.new(1.6, 2.0, 0.28), Vector3.new(101, 14.7, 88.35), SKY, Enum.Material.Glass, { Transparency = 0.2 })
bloque(molino, "PuertaMolino", Vector3.new(2.4, 4.0, 0.42), Vector3.new(101, 2.0, 87.46), WOOD_DARK, Enum.Material.Wood)
esfera(molino, "PerillaMolino", Vector3.new(0.28, 0.28, 0.2), Vector3.new(101.7, 2.1, 87.25), GOLD, Enum.Material.SmoothPlastic)
for i = 1, 20 do
	local y = 0.4 + (i - 1) * 1.0
	local z = 80.5 + (i - 1) * 0.85
	bloque(molino, "Escalon_" .. i, Vector3.new(2.6, 0.4, 1.05), Vector3.new(106.3, y, z), i % 2 == 0 and CREAM or WOOD, Enum.Material.WoodPlanks, solido())
end

local rotorHubPos = Vector3.new(101, 15.5, 87.65)
local rotor = Instance.new("Model")
rotor.Name = "Rotor"
local hubRotor = esfera(rotor, "Cubo", Vector3.new(1.65, 1.65, 1.65), rotorHubPos, GOLD, Enum.Material.SmoothPlastic)
for i = 1, 4 do
	local ang = math.rad((i - 1) * 90 + 18)
	local dir = Vector3.new(math.cos(ang), math.sin(ang), 0)
	bloque(rotor, "AsaRotor_" .. i, Vector3.new(4.4, 0.32, 0.3), rotorHubPos + dir * 2.4, i % 2 == 0 and PINK or LAVENDER, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(rotorHubPos + dir * 2.4) * CFrame.Angles(0, 0, ang) })
	bloque(rotor, "VelaRotor_" .. i, Vector3.new(3.2, 1.05, 0.22), rotorHubPos + dir * 3.15 + Vector3.new(-dir.Y * 0.45, dir.X * 0.45, 0), i % 2 == 0 and MINT or CREAM, Enum.Material.Fabric, { CFrame = CFrame.new(rotorHubPos + dir * 3.15 + Vector3.new(-dir.Y * 0.45, dir.X * 0.45, 0)) * CFrame.Angles(0, 0, ang) })
end
rotor.PrimaryPart = hubRotor
rotor.Parent = molino
molino.PrimaryPart = cuerpoBase
molino.Parent = granja
cartelConPostes(molino, "Molino", Vector3.new(98.5, 5.2, 79.8), 7.4, "MOLINO · CUMBRE", LAVENDER, rgb(255, 250, 240), 1.3, WOOD_DARK, 0.18)

--------------------------------------------------------------------------------
-- VITRINA DE LA GRANJA (12 plazas; tercera configuración de Vitrina.server)
--------------------------------------------------------------------------------
local vitrina = Instance.new("Model")
vitrina.Name = "VitrinaGranja"
vitrina.Parent = granja
local vCenter = Vector3.new(32, 0, 92)
local vBase = bloque(vitrina, "Zocalo", Vector3.new(15.2, 0.8, 3.4), vCenter + Vector3.new(0, 0.4, 0.1), MINT_DARK, Enum.Material.SmoothPlastic, solido())
bloque(vitrina, "Respaldo", Vector3.new(14.8, 10.0, 0.35), vCenter + Vector3.new(0, 5.55, 1.35), rgb(255, 250, 231), Enum.Material.SmoothPlastic)
bloque(vitrina, "PilarIzq", Vector3.new(0.5, 10.2, 3.2), vCenter + Vector3.new(-7.25, 5.5, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "PilarDer", Vector3.new(0.5, 10.2, 3.2), vCenter + Vector3.new(7.25, 5.5, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "TechoVitrina", Vector3.new(15.6, 0.8, 3.6), vCenter + Vector3.new(0, 10.85, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "CristalFrontal", Vector3.new(14.0, 9.2, 0.08), vCenter + Vector3.new(0, 5.5, -1.42), rgb(186, 226, 248), Enum.Material.Glass, { Transparency = 0.68, CanCollide = true, CanTouch = true, CanQuery = true })
for i, y in ipairs({ 1.55, 4.75, 7.95 }) do
	bloque(vitrina, "Estante_" .. i, Vector3.new(14.2, 0.30, 2.8), vCenter + Vector3.new(0, y - 0.15, 0.1), i == 2 and PINK or rgb(224, 240, 218), Enum.Material.SmoothPlastic)
end
cartel(vitrina, "LetreroVitrinaGranja", vCenter + Vector3.new(0, 10.85, -1.78), 12.8, "VITRINA GRANJA", MINT_DARK, rgb(255, 250, 240), 1.3)
for i, x in ipairs({ -6.3, -3.15, 0, 3.15, 6.3 }) do
	esfera(vitrina, "LucecitaGranja_" .. i, Vector3.new(0.32, 0.32, 0.32), vCenter + Vector3.new(x, 10.28, -1.55), rgb(255, 236, 170), Enum.Material.Neon)
end
local exhibidos = Instance.new("Folder")
exhibidos.Name = "Exhibidos"
exhibidos.Parent = vitrina
vitrina.PrimaryPart = vBase
vitrina.WorldPivot = CFrame.new(vCenter)
vitrina:SetAttribute("Zona", "granja")
vitrina:SetAttribute("Capacidad", 12)

local coleccionables = Instance.new("Folder")
coleccionables.Name = "Coleccionables"
coleccionables.Parent = granja

--------------------------------------------------------------------------------
-- ATRIBUTOS DEL MODELO Y PUBLICACIÓN
--------------------------------------------------------------------------------
granja.PrimaryPart = plataforma
granja:SetAttribute("ZonaId", "granja")
granja:SetAttribute("Nombre", "Granja Squishy")
granja:SetAttribute("EntradaExterior", Vector3.new(15.5, 0, 68))
granja:SetAttribute("EntradaGranja", Vector3.new(30, 0, 68))
granja:SetAttribute("AreaCount", 5)
granja:SetAttribute("MinijuegoCount", 4)
granja:SetAttribute("EstacionCount", 14)
granja:SetAttribute("PuntosAparicion", 20)
granja.Parent = root

return string.format("Granja construida: partes=%d areas=5 minijuegos=4 estaciones=%d vitrina=12 plazas", #granja:GetDescendants(), 14)
