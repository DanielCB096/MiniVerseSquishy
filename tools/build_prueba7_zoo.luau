-- Construye la zona Zoo Squishy de la prueba 7 conectada a la cocina por un
-- puente pastel. Idempotente: reemplaza solo Workspace.SquishyMiniatura.Zoo.
-- Los animales coleccionables se generan aparte en tools/build_prueba7_animales.luau.

local Workspace = game:GetService("Workspace")
local root = Workspace:WaitForChild("SquishyMiniatura")

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local old = root:FindFirstChild("Zoo")
if old then
	old:Destroy()
end

local zoo = Instance.new("Model")
zoo.Name = "Zoo"
zoo.Parent = root

local function parte(parent, name, size, pos, color, material, opts)
	local className = (opts and opts.ClassName) or "Part"
	local p = Instance.new(className)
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
			if key ~= "ClassName" then
				p[key] = value
			end
		end
	end
	p.Parent = parent
	return p
end

local function bloque(parent, name, size, pos, color, material, opts)
	return parte(parent, name, size, pos, color, material, opts)
end

local function cilindro(parent, name, altura, diametro, pos, color, material, opts)
	local props = { Shape = Enum.PartType.Cylinder }
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	props.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	return parte(parent, name, Vector3.new(altura, diametro, diametro), pos, color, material, props)
end

local function esfera(parent, name, size, pos, color, material, opts)
	local props = { Shape = Enum.PartType.Ball }
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	return parte(parent, name, size, pos, color, material, props)
end

local function solido(opts)
	local base = { CanCollide = true, CanTouch = true, CanQuery = true }
	if opts then
		for key, value in pairs(opts) do
			base[key] = value
		end
	end
	return base
end

local function etiqueta(part, face, text, textColor, background, sizeRatio)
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
	label.TextStrokeTransparency = 0.78
	label.TextStrokeColor3 = background:Lerp(rgb(70, 45, 85), 0.35)
	label.Parent = bg
	return gui
end

local function cartel(parent, name, pos, width, text, bg, fg, height)
	local p = bloque(parent, name, Vector3.new(width, height or 1.35, 0.28), pos, bg, Enum.Material.SmoothPlastic)
	etiqueta(p, Enum.NormalId.Front, text, fg, bg, 1)
	return p
end

local CREAM = rgb(255, 243, 224)
local PINK = rgb(248, 168, 199)
local ROSE = rgb(241, 135, 173)
local LAVENDER = rgb(186, 164, 236)
local MINT = rgb(137, 208, 177)
local LEAF = rgb(116, 190, 154)
local LEAF_DARK = rgb(87, 158, 137)
local GOLD = rgb(245, 196, 108)
local WOOD = rgb(228, 188, 146)
local SNOW = rgb(233, 245, 255)
local ICE = rgb(175, 221, 249)
local WATER = rgb(158, 219, 248)
local SAND = rgb(255, 226, 188)
local INK = rgb(86, 62, 103)

-- Plataforma general, camino central y puente desde la cocina
local plataforma = bloque(zoo, "Plataforma", Vector3.new(80, 1, 68), Vector3.new(-24, -0.5, 68), rgb(250, 230, 205), Enum.Material.SmoothPlastic, solido())
bloque(zoo, "CaminoCentral", Vector3.new(28, 0.10, 64), Vector3.new(-24, 0.05, 66), CREAM, Enum.Material.SmoothPlastic, solido())
bloque(zoo, "PuenteRosa", Vector3.new(8, 0.5, 10), Vector3.new(-24, -0.25, 29), PINK, Enum.Material.SmoothPlastic, solido())
bloque(zoo, "PuenteCrema", Vector3.new(3.0, 0.52, 10), Vector3.new(-24, -0.24, 29), CREAM, Enum.Material.SmoothPlastic, solido())
bloque(zoo, "PuenteLavanda", Vector3.new(1.2, 0.54, 10), Vector3.new(-27.0, -0.23, 29), LAVENDER, Enum.Material.SmoothPlastic, solido())
bloque(zoo, "PuenteMenta", Vector3.new(1.2, 0.54, 10), Vector3.new(-21.0, -0.23, 29), MINT, Enum.Material.SmoothPlastic, solido())
-- Barandales del puente
for _, x in ipairs({ -27.7, -20.3 }) do
	for _, z in ipairs({ 24.5, 26.8, 29.1, 31.4, 33.6 }) do
		cilindro(zoo, "PostePuente", 1.5, 0.28, Vector3.new(x, 0.75, z), LAVENDER, Enum.Material.SmoothPlastic)
	end
	bloque(zoo, "BarandalPuente", Vector3.new(0.22, 0.22, 9.6), Vector3.new(x, 1.35, 29.0), LAVENDER, Enum.Material.SmoothPlastic)
end

-- Arco de entrada al zoo
local entrada = Instance.new("Model")
entrada.Name = "EntradaZoo"
entrada.Parent = zoo
for i, x in ipairs({ -29.0, -19.0 }) do
	cilindro(entrada, "ColumnaEntrada_" .. i, 6.4, 1.15, Vector3.new(x, 3.2, 33.0), LAVENDER, Enum.Material.SmoothPlastic, solido())
	esfera(entrada, "RemateEntrada_" .. i, Vector3.new(1.6, 1.6, 1.6), Vector3.new(x, 6.9, 33.0), GOLD, Enum.Material.SmoothPlastic)
end
bloque(entrada, "DintelEntrada", Vector3.new(11.8, 1.45, 1.15), Vector3.new(-24, 6.2, 33.0), PINK, Enum.Material.SmoothPlastic, solido())
cartel(entrada, "LetreroZoo", Vector3.new(-24, 6.2, 32.38), 10.4, "ZOO SQUISHY", PINK, rgb(255, 250, 238), 1.25)
for i, x in ipairs({ -28.5, -24.0, -19.5 }) do
	esfera(entrada, "FocoEntrada_" .. i, Vector3.new(0.45, 0.45, 0.45), Vector3.new(x, 5.55, 32.25), rgb(255, 241, 190), Enum.Material.Neon)
end

--------------------------------------------------------------------------------
-- HÁBITAT: PRADERA (oeste-sur)
--------------------------------------------------------------------------------
local pradera = Instance.new("Model")
pradera.Name = "Pradera"
pradera.Parent = zoo
bloque(pradera, "Pasto", Vector3.new(24, 0.16, 22), Vector3.new(-50, 0.08, 49), rgb(180, 228, 188), Enum.Material.SmoothPlastic, solido())
local cerca = Instance.new("Folder")
cerca.Name = "Cerca"
cerca.Parent = pradera
local function posteCerca(x, z)
	cilindro(cerca, "Poste", 1.55, 0.32, Vector3.new(x, 0.775, z), WOOD, Enum.Material.SmoothPlastic, solido())
end
local function rielCerca(size, pos)
	bloque(cerca, "Riel", size, pos, WOOD, Enum.Material.SmoothPlastic, solido())
end
for _, z in ipairs({ 38.0, 43.0, 48.0, 53.0, 60.0 }) do posteCerca(-62.0, z) end
for _, x in ipairs({ -62.0, -57.0, -52.0, -47.0, -42.0, -38.0 }) do
	posteCerca(x, 38.0)
	posteCerca(x, 60.0)
end
for _, z in ipairs({ 38.0, 42.0, 46.0, 52.0, 56.0, 60.0 }) do posteCerca(-38.0, z) end
for _, y in ipairs({ 0.85, 1.30 }) do
	rielCerca(Vector3.new(0.22, 0.22, 22.0), Vector3.new(-62.0, y, 49.0))
	rielCerca(Vector3.new(24.0, 0.22, 0.22), Vector3.new(-50.0, y, 38.0))
	rielCerca(Vector3.new(24.0, 0.22, 0.22), Vector3.new(-50.0, y, 60.0))
	rielCerca(Vector3.new(0.22, 0.22, 8.0), Vector3.new(-38.0, y, 42.0))
	rielCerca(Vector3.new(0.22, 0.22, 8.0), Vector3.new(-38.0, y, 56.0))
end
local function arbolPastel(parent, nombre, pos, altura, hojaColor, troncoColor)
	cilindro(parent, nombre .. "_Tronco", altura, 0.65, pos + Vector3.new(0, altura * 0.5, 0), troncoColor or WOOD, Enum.Material.SmoothPlastic, solido())
	local top = pos + Vector3.new(0, altura + 0.35, 0)
	esfera(parent, nombre .. "_Copa1", Vector3.new(3.0, 2.6, 3.0), top, hojaColor, Enum.Material.SmoothPlastic)
	esfera(parent, nombre .. "_Copa2", Vector3.new(2.3, 2.0, 2.3), top + Vector3.new(1.15, -0.2, 0.25), hojaColor:Lerp(rgb(255, 255, 255), 0.18), Enum.Material.SmoothPlastic)
	esfera(parent, nombre .. "_Copa3", Vector3.new(2.1, 1.9, 2.1), top + Vector3.new(-1.0, -0.15, -0.3), hojaColor:Lerp(rgb(255, 255, 255), 0.1), Enum.Material.SmoothPlastic)
end
arbolPastel(pradera, "ArbolMenta", Vector3.new(-60.2, 0.16, 44.2), 2.9, MINT, WOOD)
arbolPastel(pradera, "ArbolDurazno", Vector3.new(-40.2, 0.16, 58.2), 2.7, rgb(255, 188, 164), WOOD)
for i, def in ipairs({
	{ p = Vector3.new(-60.4, 0.22, 58.6), c = PINK },
	{ p = Vector3.new(-39.8, 0.22, 40.0), c = LAVENDER },
	{ p = Vector3.new(-48.2, 0.22, 39.0), c = rgb(255, 228, 146) },
}) do
	for j = 1, 3 do
		local a = math.rad((j - 1) * 120 + i * 20)
		esfera(pradera, "FlorCampo_" .. i .. "_" .. j, Vector3.new(0.28, 0.22, 0.28), def.p + Vector3.new(math.cos(a) * 0.22, 0.45, math.sin(a) * 0.22), def.c, Enum.Material.SmoothPlastic)
	end
	esfera(pradera, "CentroFlorCampo_" .. i, Vector3.new(0.22, 0.20, 0.22), def.p + Vector3.new(0, 0.47, 0), GOLD, Enum.Material.SmoothPlastic)
end
for i, pos in ipairs({ Vector3.new(-41.0, 0.62, 58.2), Vector3.new(-43.0, 0.62, 58.5), Vector3.new(-59.5, 0.62, 40.4) }) do
	cilindro(pradera, "PacaHeno_" .. i, 1.1, 1.15, pos, GOLD, Enum.Material.Fabric, solido())
end
cartel(pradera, "CartelPradera", Vector3.new(-50, 3.4, 36.85), 8.2, "PRADERA", rgb(137, 208, 177), rgb(255, 250, 240), 1.4)
for i, x in ipairs({ -53.0, -47.0 }) do cilindro(pradera, "PosteCartelPradera_" .. i, 2.8, 0.25, Vector3.new(x, 1.4, 36.98), WOOD, Enum.Material.SmoothPlastic) end

--------------------------------------------------------------------------------
-- HÁBITAT: ESTANQUE (este-sur)
--------------------------------------------------------------------------------
local estanque = Instance.new("Model")
estanque.Name = "Estanque"
estanque.Parent = zoo
bloque(estanque, "JardinEstanque", Vector3.new(24, 0.16, 22), Vector3.new(2, 0.08, 49), rgb(185, 229, 203), Enum.Material.SmoothPlastic, solido())
esfera(estanque, "BordeArena", Vector3.new(21.5, 0.34, 17.2), Vector3.new(2, 0.18, 49), SAND, Enum.Material.SmoothPlastic)
esfera(estanque, "AguaEstanque", Vector3.new(19.2, 0.32, 15.0), Vector3.new(2, 0.32, 49), WATER, Enum.Material.SmoothPlastic, { Transparency = 0.16 })
for i, def in ipairs({
	{ p = Vector3.new(-3.0, 0.49, 51.0), c = rgb(146, 212, 169) },
	{ p = Vector3.new(5.0, 0.49, 46.0), c = rgb(125, 199, 164) },
	{ p = Vector3.new(4.2, 0.49, 53.0), c = rgb(151, 218, 177) },
	{ p = Vector3.new(-6.0, 0.49, 46.5), c = rgb(132, 207, 170) },
	{ p = Vector3.new(0.5, 0.49, 47.2), c = rgb(145, 214, 177) },
}) do
	cilindro(estanque, "Nenufar_" .. i, 0.10, 1.55, def.p, def.c, Enum.Material.SmoothPlastic)
	if i % 2 == 1 then
		for j = 1, 5 do
			local a = math.rad((j - 1) * 72)
			esfera(estanque, "FlorNenufar_" .. i .. "_" .. j, Vector3.new(0.30, 0.20, 0.30), def.p + Vector3.new(math.cos(a) * 0.22, 0.20, math.sin(a) * 0.22), PINK, Enum.Material.SmoothPlastic)
		end
		esfera(estanque, "CentroNenufar_" .. i, Vector3.new(0.22, 0.20, 0.22), def.p + Vector3.new(0, 0.24, 0), GOLD, Enum.Material.SmoothPlastic)
	end
end
bloque(estanque, "MuelleEstanque", Vector3.new(5.0, 0.24, 2.0), Vector3.new(1.0, 0.40, 55.0), WOOD, Enum.Material.SmoothPlastic, solido())
for _, x in ipairs({ -1.1, 0.8, 2.7 }) do
	cilindro(estanque, "PosteMuelle", 1.2, 0.22, Vector3.new(x, 0.6, 55.9), LAVENDER, Enum.Material.SmoothPlastic)
end
for i, pos in ipairs({ Vector3.new(10.3, 0.65, 57.3), Vector3.new(11.0, 0.65, 40.4), Vector3.new(-6.5, 0.65, 57.0) }) do
	for j, dx in ipairs({ -0.25, 0.0, 0.25 }) do
		cilindro(estanque, "Junco_" .. i .. "_" .. j, 1.7, 0.12, pos + Vector3.new(dx, 0.8, 0), LEAF_DARK, Enum.Material.SmoothPlastic)
		esfera(estanque, "Espiga_" .. i .. "_" .. j, Vector3.new(0.26, 0.55, 0.26), pos + Vector3.new(dx, 1.75, 0), rgb(196, 158, 121), Enum.Material.SmoothPlastic)
	end
end
-- Barca pastel decorativa
local barca = Instance.new("Model")
barca.Name = "BarcaPastel"
barca.Parent = estanque
esfera(barca, "Casco", Vector3.new(3.6, 0.8, 1.6), Vector3.new(-7.5, 0.52, 57.2), ROSE, Enum.Material.SmoothPlastic)
esfera(barca, "Interior", Vector3.new(2.9, 0.42, 1.05), Vector3.new(-7.5, 0.78, 57.2), CREAM, Enum.Material.SmoothPlastic)
cilindro(barca, "Mastil", 2.0, 0.12, Vector3.new(-7.5, 1.55, 57.2), WOOD, Enum.Material.SmoothPlastic)
bloque(barca, "Vela", Vector3.new(0.08, 1.4, 1.2), Vector3.new(-7.45, 1.85, 57.2), rgb(255, 241, 200), Enum.Material.SmoothPlastic)
cartel(estanque, "CartelEstanque", Vector3.new(2, 3.4, 36.85), 8.2, "ESTANQUE", rgb(116, 194, 224), rgb(255, 250, 240), 1.4)
for i, x in ipairs({ -1.0, 5.0 }) do cilindro(estanque, "PosteCartelEstanque_" .. i, 2.8, 0.25, Vector3.new(x, 1.4, 36.98), WOOD, Enum.Material.SmoothPlastic) end

--------------------------------------------------------------------------------
-- HÁBITAT: SELVA SUAVE (oeste-norte)
--------------------------------------------------------------------------------
local selva = Instance.new("Model")
selva.Name = "Selva"
selva.Parent = zoo
bloque(selva, "SueloSelva", Vector3.new(24, 0.16, 26), Vector3.new(-50, 0.08, 83), rgb(150, 211, 174), Enum.Material.SmoothPlastic, solido())
local function palmera(parent, nombre, pos, altura, hojaColor)
	cilindro(parent, nombre .. "_Tronco", altura, 0.62, pos + Vector3.new(0, altura * 0.5, 0), rgb(214, 170, 139), Enum.Material.SmoothPlastic, solido())
	local top = pos + Vector3.new(0, altura + 0.1, 0)
	for j = 1, 6 do
		local a = math.rad((j - 1) * 60 + 12)
		esfera(parent, nombre .. "_Hoja_" .. j, Vector3.new(2.9, 0.36, 0.95), top + Vector3.new(math.cos(a) * 1.25, -0.1, math.sin(a) * 1.25), j % 2 == 0 and LEAF_DARK or hojaColor, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(top + Vector3.new(math.cos(a) * 1.25, -0.1, math.sin(a) * 1.25)) * CFrame.Angles(0, -a, math.rad(-12)) })
	end
	esfera(parent, nombre .. "_Coco", Vector3.new(0.55, 0.55, 0.55), top + Vector3.new(0, -0.28, 0), rgb(196, 151, 116), Enum.Material.SmoothPlastic)
end
palmera(selva, "Palmera_1", Vector3.new(-60.2, 0.16, 80.0), 4.0, LEAF)
palmera(selva, "Palmera_2", Vector3.new(-40.6, 0.16, 93.8), 4.4, rgb(141, 211, 173))
palmera(selva, "Palmera_3", Vector3.new(-40.2, 0.16, 78.0), 3.6, LEAF)
palmera(selva, "Palmera_4", Vector3.new(-57.8, 0.16, 93.2), 4.2, rgb(132, 205, 178))
for i, def in ipairs({
	{ p = Vector3.new(-59.5, 0.75, 84.5), s = Vector3.new(3.0, 2.1, 3.0), c = LEAF_DARK },
	{ p = Vector3.new(-52.0, 0.75, 94.6), s = Vector3.new(4.2, 2.2, 2.4), c = LEAF },
	{ p = Vector3.new(-43.5, 0.75, 95.0), s = Vector3.new(3.4, 2.0, 2.4), c = rgb(168, 216, 172) },
	{ p = Vector3.new(-61.2, 0.65, 91.0), s = Vector3.new(2.5, 1.8, 2.7), c = rgb(143, 206, 188) },
	{ p = Vector3.new(-39.5, 0.6, 88.8), s = Vector3.new(2.2, 1.7, 2.6), c = LEAF },
}) do
	esfera(selva, "Arbusto_" .. i, def.s, def.p, def.c, Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ p = Vector3.new(-54.5, 0.32, 86.5), c = PINK },
	{ p = Vector3.new(-46.5, 0.32, 88.0), c = LAVENDER },
	{ p = Vector3.new(-57.0, 0.32, 72.8), c = rgb(255, 226, 144) },
}) do
	esfera(selva, "FlorSelva_" .. i, Vector3.new(0.48, 0.38, 0.48), def.p, def.c, Enum.Material.SmoothPlastic)
	esfera(selva, "CentroFlorSelva_" .. i, Vector3.new(0.24, 0.22, 0.24), def.p + Vector3.new(0, 0.16, 0), GOLD, Enum.Material.SmoothPlastic)
end
cartel(selva, "CartelSelva", Vector3.new(-50, 3.4, 67.85), 8.2, "SELVA SUAVE", rgb(93, 173, 143), rgb(255, 250, 240), 1.4)
for i, x in ipairs({ -53.0, -47.0 }) do cilindro(selva, "PosteCartelSelva_" .. i, 2.8, 0.25, Vector3.new(x, 1.4, 67.98), WOOD, Enum.Material.SmoothPlastic) end

--------------------------------------------------------------------------------
-- HÁBITAT: NIEVE (este-norte)
--------------------------------------------------------------------------------
local nieve = Instance.new("Model")
nieve.Name = "Nieve"
nieve.Parent = zoo
bloque(nieve, "NieveBase", Vector3.new(24, 0.20, 26), Vector3.new(2, 0.10, 83), SNOW, Enum.Material.SmoothPlastic, solido())
-- Iglú
local iglu = Instance.new("Model")
iglu.Name = "Iglu"
iglu.Parent = nieve
esfera(iglu, "DomoNieve", Vector3.new(5.2, 4.4, 5.2), Vector3.new(-6.0, 0.55, 80.0), rgb(246, 251, 255), Enum.Material.SmoothPlastic, solido())
cilindro(iglu, "Tunel", 2.3, 1.9, Vector3.new(-3.0, 1.15, 80.0), rgb(232, 244, 255), Enum.Material.SmoothPlastic)
cilindro(iglu, "PuertaIglu", 0.16, 1.25, Vector3.new(-1.82, 1.15, 80.0), rgb(119, 101, 150), Enum.Material.SmoothPlastic)
for i, z in ipairs({ 79.2, 80.8 }) do
	for j = 0, 2 do
		bloque(iglu, "LadrilloIglu_" .. i .. "_" .. j, Vector3.new(0.10, 0.28, 1.5), Vector3.new(-1.75, 0.65 + j * 0.5, z), rgb(206, 228, 246), Enum.Material.SmoothPlastic)
	end
end
-- Muñeco de nieve
local muneco = Instance.new("Model")
muneco.Name = "MunecoNieve"
muneco.Parent = nieve
local smPos = Vector3.new(10.8, 0.2, 80.6)
esfera(muneco, "BolaInferior", Vector3.new(2.3, 2.2, 2.3), smPos + Vector3.new(0, 1.1, 0), rgb(250, 253, 255), Enum.Material.SmoothPlastic)
esfera(muneco, "BolaMedia", Vector3.new(1.75, 1.7, 1.75), smPos + Vector3.new(0, 2.75, 0), rgb(245, 251, 255), Enum.Material.SmoothPlastic)
esfera(muneco, "Cabeza", Vector3.new(1.3, 1.25, 1.3), smPos + Vector3.new(0, 4.05, 0), rgb(250, 253, 255), Enum.Material.SmoothPlastic)
for i, dx in ipairs({ -0.24, 0.24 }) do
	esfera(muneco, "OjoMuneco_" .. i, Vector3.new(0.14, 0.18, 0.10), smPos + Vector3.new(dx, 4.14, -0.59), INK, Enum.Material.SmoothPlastic)
end
esfera(muneco, "NarizZanahoria", Vector3.new(0.26, 0.24, 0.45), smPos + Vector3.new(0, 3.95, -0.72), rgb(255, 155, 100), Enum.Material.SmoothPlastic)
cilindro(muneco, "SombreroCopa", 1.0, 1.05, smPos + Vector3.new(0, 4.95, 0), PINK, Enum.Material.SmoothPlastic)
cilindro(muneco, "SombreroAla", 0.16, 1.65, smPos + Vector3.new(0, 4.48, 0), ROSE, Enum.Material.SmoothPlastic)
for i, dx in ipairs({ -0.22, 0.0, 0.22 }) do
	esfera(muneco, "BotonMuneco_" .. i, Vector3.new(0.22, 0.22, 0.14), smPos + Vector3.new(dx, 2.8 - math.abs(dx) * 0.5, -0.83), LAVENDER, Enum.Material.SmoothPlastic)
end
-- Rampa y cima de hielo (punto más difícil: única categoría cumbre)
local run, rise = 10.0, 4.0
local theta = math.atan2(rise, run)
local rampLen = math.sqrt(run * run + rise * rise) + 0.35
parte(nieve, "RampaHelada", Vector3.new(3.4, 0.45, rampLen), Vector3.new(2.0, 2.05, 83.0), ICE, Enum.Material.SmoothPlastic, solido({ CFrame = CFrame.new(2.0, 2.05, 83.0) * CFrame.Angles(-theta, 0, 0) }))
cilindro(nieve, "CumbreHielo", 0.55, 5.6, Vector3.new(2.0, 4.35, 89.5), rgb(206, 234, 252), Enum.Material.SmoothPlastic, solido())
for i, dx in ipairs({ -1.55, 1.55 }) do
	cilindro(nieve, "PosteRampa_" .. i, 0.6, 0.35, Vector3.new(2.0 + dx, 0.5, 78.4), rgb(220, 240, 254), Enum.Material.SmoothPlastic)
	cilindro(nieve, "PosteRampaAlto_" .. i, 0.6, 0.35, Vector3.new(2.0 + dx, 4.5, 88.3), rgb(220, 240, 254), Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ p = Vector3.new(-8.0, 0.62, 90.2), s = Vector3.new(4.0, 1.6, 3.4) },
	{ p = Vector3.new(12.0, 0.55, 93.0), s = Vector3.new(4.5, 1.5, 3.0) },
	{ p = Vector3.new(-7.8, 0.50, 72.2), s = Vector3.new(3.4, 1.2, 2.6) },
	{ p = Vector3.new(11.5, 0.50, 70.8), s = Vector3.new(3.6, 1.2, 2.8) },
}) do
	esfera(nieve, "MonticuloNieve_" .. i, def.s, def.p, rgb(239, 248, 255), Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ p = Vector3.new(-8.8, 1.0, 86.0), h = 2.2, c = ICE },
	{ p = Vector3.new(12.2, 0.85, 86.0), h = 1.8, c = rgb(190, 228, 252) },
	{ p = Vector3.new(-8.0, 0.75, 78.0), h = 1.3, c = rgb(199, 230, 250) },
}) do
	cilindro(nieve, "CristalHielo_" .. i, def.h, 0.55, def.p + Vector3.new(0, def.h * 0.5, 0), def.c, Enum.Material.SmoothPlastic)
end
cartel(nieve, "CartelNieve", Vector3.new(2, 3.4, 67.85), 8.2, "NIEVE", rgb(117, 181, 228), rgb(255, 252, 244), 1.4)
for i, x in ipairs({ -1.0, 5.0 }) do cilindro(nieve, "PosteCartelNieve_" .. i, 2.8, 0.25, Vector3.new(x, 1.4, 67.98), WOOD, Enum.Material.SmoothPlastic) end

--------------------------------------------------------------------------------
-- ATRACCIONES (geometría; el movimiento y prompts viven en ZooAtracciones.server)
--------------------------------------------------------------------------------
local atracciones = Instance.new("Folder")
atracciones.Name = "Atracciones"
atracciones.Parent = zoo

-- 1) Carrusel squishy: Giro rota sobre Y; base y columnas estáticas
local carrusel = Instance.new("Model")
carrusel.Name = "Carrusel"
carrusel.Parent = atracciones
local carCenter = Vector3.new(-24, 0.10, 49.0)
cilindro(carrusel, "BaseCarrusel", 0.42, 11.2, carCenter + Vector3.new(0, 0.21, 0), CREAM, Enum.Material.SmoothPlastic, solido())
cilindro(carrusel, "PlataformaGiro", 0.34, 9.4, carCenter + Vector3.new(0, 0.68, 0), PINK, Enum.Material.SmoothPlastic, solido())
local giro = Instance.new("Model")
giro.Name = "Giro"
giro.Parent = carrusel
giro.WorldPivot = CFrame.new(carCenter + Vector3.new(0, 0.68, 0))
cilindro(giro, "ColumnaCentral", 4.6, 1.05, carCenter + Vector3.new(0, 3.0, 0), LAVENDER, Enum.Material.SmoothPlastic)
cilindro(giro, "Toldo", 0.52, 9.8, carCenter + Vector3.new(0, 5.25, 0), PINK, Enum.Material.SmoothPlastic)
esfera(giro, "Cupula", Vector3.new(2.2, 1.5, 2.2), carCenter + Vector3.new(0, 5.9, 0), GOLD, Enum.Material.SmoothPlastic)
esfera(giro, "EstrellaCarrusel", Vector3.new(0.75, 0.75, 0.75), carCenter + Vector3.new(0, 6.85, 0), rgb(255, 236, 162), Enum.Material.Neon)
local coloresCarrusel = { MINT, LAVENDER, GOLD, rgb(255, 188, 204), rgb(164, 222, 247), rgb(255, 208, 154) }
for i = 1, 6 do
	local a = math.rad((i - 1) * 60)
	local r = 3.45
	local base = carCenter + Vector3.new(math.cos(a) * r, 1.25, math.sin(a) * r)
	cilindro(giro, "PosteCarrusel_" .. i, 3.2, 0.16, base + Vector3.new(0, 0.7, 0), GOLD, Enum.Material.SmoothPlastic)
	esfera(giro, "MonturaCarrusel_" .. i, Vector3.new(1.35, 1.35, 1.55), base + Vector3.new(0, 0.95, 0), coloresCarrusel[i], Enum.Material.SmoothPlastic)
	esfera(giro, "CabecitaCarrusel_" .. i, Vector3.new(0.8, 0.8, 0.8), base + Vector3.new(math.cos(a) * 0.45, 1.5, math.sin(a) * 0.45), coloresCarrusel[i]:Lerp(rgb(255, 255, 255), 0.25), Enum.Material.SmoothPlastic)
	esfera(giro, "FocoCarrusel_" .. i, Vector3.new(0.32, 0.32, 0.32), carCenter + Vector3.new(math.cos(a) * 4.65, 4.98, math.sin(a) * 4.65), rgb(255, 238, 176), Enum.Material.Neon)
end
carrusel.PrimaryPart = carrusel.BaseCarrusel
carrusel:SetAttribute("Angulo", 0)
carrusel:SetAttribute("Vueltas", 0)
carrusel:SetAttribute("Funcional", true)
cartel(atracciones, "CartelCarrusel", Vector3.new(-24, 4.3, 42.2), 8.6, "CARRUSEL SQUISHY", PINK, rgb(255, 250, 240), 1.25)
for i, x in ipairs({ -27.2, -20.8 }) do cilindro(atracciones, "PosteCartelCarrusel_" .. i, 3.5, 0.22, Vector3.new(x, 1.75, 42.35), LAVENDER, Enum.Material.SmoothPlastic) end

-- 2) Rueda de la fortuna miniatura: Rueda rota sobre Z
local rueda = Instance.new("Model")
rueda.Name = "RuedaFortuna"
rueda.Parent = atracciones
local wheelCenter = Vector3.new(-24, 7.0, 66.0)
bloque(rueda, "BaseRueda", Vector3.new(8.8, 0.45, 4.0), Vector3.new(-24, 0.225, 66.0), LAVENDER, Enum.Material.SmoothPlastic, solido())
for i, x in ipairs({ -27.2, -20.8 }) do
	bloque(rueda, "SoporteRueda_" .. i, Vector3.new(0.55, 6.6, 0.7), Vector3.new(x, 3.5, 66.0), PINK, Enum.Material.SmoothPlastic, solido())
end
bloque(rueda, "EjeRueda", Vector3.new(7.0, 0.35, 0.7), Vector3.new(-24, 7.0, 66.0), GOLD, Enum.Material.SmoothPlastic)
local ruedaGiro = Instance.new("Model")
ruedaGiro.Name = "Rueda"
ruedaGiro.Parent = rueda
ruedaGiro.WorldPivot = CFrame.new(wheelCenter)
local wheelR = 4.8
for i = 0, 11 do
	local a = i * math.pi / 6
	local pos = wheelCenter + Vector3.new(math.cos(a) * wheelR, math.sin(a) * wheelR, 0)
	parte(ruedaGiro, "Aro_" .. i, Vector3.new(2.55, 0.26, 0.34), pos, PINK, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, a + math.pi / 2) })
end
for i = 0, 7 do
	local a = i * math.pi / 4
	local pos = wheelCenter + Vector3.new(math.cos(a) * wheelR * 0.5, math.sin(a) * wheelR * 0.5, 0)
	parte(ruedaGiro, "Rayo_" .. i, Vector3.new(wheelR, 0.13, 0.16), pos, LAVENDER, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, a) })
end
esfera(ruedaGiro, "CentroRueda", Vector3.new(1.5, 1.5, 0.8), wheelCenter, GOLD, Enum.Material.SmoothPlastic)
local coloresCabina = { MINT, GOLD, PINK, LAVENDER, rgb(165, 223, 248), rgb(255, 206, 160), rgb(246, 160, 188), rgb(173, 224, 199) }
for i = 0, 7 do
	local a = i * math.pi / 4 + math.pi / 8
	local pos = wheelCenter + Vector3.new(math.cos(a) * (wheelR + 0.55), math.sin(a) * (wheelR + 0.55), 0)
	esfera(ruedaGiro, "Cabina_" .. i, Vector3.new(1.45, 1.15, 1.25), pos, coloresCabina[i + 1], Enum.Material.SmoothPlastic)
	esfera(ruedaGiro, "TechoCabina_" .. i, Vector3.new(1.55, 0.42, 1.35), pos + Vector3.new(0, 0.55, 0), coloresCabina[i + 1]:Lerp(rgb(255, 255, 255), 0.35), Enum.Material.SmoothPlastic)
end
rueda.PrimaryPart = rueda.BaseRueda
rueda:SetAttribute("Angulo", 0)
rueda:SetAttribute("Vueltas", 0)
rueda:SetAttribute("Funcional", true)
cartel(atracciones, "CartelRueda", Vector3.new(-24, 13.2, 65.4), 9.2, "RUEDA DE LA FORTUNA", LAVENDER, rgb(255, 250, 240), 1.25)

-- 3) Tortuga Tarta montable: Asiento + modelo que patrulla (ZooAtracciones.server)
local tortuga = Instance.new("Model")
tortuga.Name = "TortugaTarta"
tortuga.Parent = atracciones
local turtlePos = Vector3.new(-24, 0.10, 84.0)
local caparazon = esfera(tortuga, "Caparazon", Vector3.new(5.0, 2.8, 6.2), turtlePos + Vector3.new(0, 2.05, 0), rgb(156, 218, 177), Enum.Material.SmoothPlastic, solido())
esfera(tortuga, "Panza", Vector3.new(4.4, 1.5, 5.2), turtlePos + Vector3.new(0, 1.35, 0), rgb(255, 224, 190), Enum.Material.SmoothPlastic)
esfera(tortuga, "CabezaTortuga", Vector3.new(2.2, 2.0, 2.4), turtlePos + Vector3.new(0, 2.6, -3.1), rgb(174, 228, 191), Enum.Material.SmoothPlastic)
for i, dx in ipairs({ -0.42, 0.42 }) do
	esfera(tortuga, "OjoTortuga_" .. i, Vector3.new(0.25, 0.3, 0.18), turtlePos + Vector3.new(dx, 2.78, -4.15), INK, Enum.Material.SmoothPlastic)
end
esfera(tortuga, "MejillaTortuga_1", Vector3.new(0.34, 0.22, 0.15), turtlePos + Vector3.new(-0.72, 2.42, -4.05), PINK, Enum.Material.SmoothPlastic)
esfera(tortuga, "MejillaTortuga_2", Vector3.new(0.34, 0.22, 0.15), turtlePos + Vector3.new(0.72, 2.42, -4.05), PINK, Enum.Material.SmoothPlastic)
for i, def in ipairs({
	{ p = Vector3.new(-1.85, 1.0, -1.75), s = Vector3.new(1.35, 1.4, 1.75) },
	{ p = Vector3.new(1.85, 1.0, -1.75), s = Vector3.new(1.35, 1.4, 1.75) },
	{ p = Vector3.new(-1.85, 1.0, 1.75), s = Vector3.new(1.35, 1.4, 1.75) },
	{ p = Vector3.new(1.85, 1.0, 1.75), s = Vector3.new(1.35, 1.4, 1.75) },
}) do
	esfera(tortuga, "PatitaTortuga_" .. i, def.s, turtlePos + def.p, rgb(156, 218, 177), Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ p = Vector3.new(-1.2, 3.22, 0.0), s = Vector3.new(1.25, 0.28, 1.25) },
	{ p = Vector3.new(1.15, 3.18, -1.15), s = Vector3.new(1.05, 0.28, 1.05) },
	{ p = Vector3.new(0.9, 3.18, 1.45), s = Vector3.new(0.95, 0.28, 0.95) },
}) do
	cilindro(tortuga, "ManchaCaparazon_" .. i, 0.24, def.s.X, turtlePos + def.p, rgb(116, 188, 153), Enum.Material.SmoothPlastic)
end
local asiento = parte(tortuga, "Asiento", Vector3.new(2.0, 0.5, 2.0), turtlePos + Vector3.new(0, 3.82, 0.2), rgb(255, 244, 220), Enum.Material.SmoothPlastic, { ClassName = "Seat" })
asiento.CanCollide = true
asiento.Transparency = 1
local promptMontar = Instance.new("ProximityPrompt")
promptMontar.Name = "MontarTortuga"
promptMontar.ActionText = "Montar"
promptMontar.ObjectText = "Tortuga Tarta"
promptMontar.HoldDuration = 0.15
promptMontar.MaxActivationDistance = 9
promptMontar.RequiresLineOfSight = false
promptMontar.KeyboardKeyCode = Enum.KeyCode.E
promptMontar.Parent = asiento
tortuga.PrimaryPart = caparazon
tortuga.WorldPivot = CFrame.new(turtlePos)
tortuga:SetAttribute("Jinete", "")
tortuga:SetAttribute("Vueltas", 0)
tortuga:SetAttribute("Funcional", true)
cartel(atracciones, "CartelTortuga", Vector3.new(-24, 5.2, 77.2), 9.2, "MONTA A TORTUGA TARTA", rgb(133, 199, 166), rgb(255, 250, 240), 1.25)
for i, x in ipairs({ -27.2, -20.8 }) do cilindro(atracciones, "PosteCartelTortuga_" .. i, 4.1, 0.22, Vector3.new(x, 2.05, 77.35), LAVENDER, Enum.Material.SmoothPlastic) end

-- 4) Vaca Pastel Grande: alimentar aplastando suave (prompt + ZooAtracciones.server)
local vaca = Instance.new("Model")
vaca.Name = "VacaPastelGrande"
vaca.Parent = atracciones
local cowPos = Vector3.new(-53, 0.16, 57.0)
local cuerpoVaca = esfera(vaca, "Cuerpo", Vector3.new(4.4, 3.1, 5.8), cowPos + Vector3.new(0, 2.2, 0), rgb(255, 222, 232), Enum.Material.Fabric, solido())
esfera(vaca, "ManchaLavanda", Vector3.new(1.5, 0.35, 1.8), cowPos + Vector3.new(-1.15, 3.48, 0.2), LAVENDER, Enum.Material.Fabric)
esfera(vaca, "ManchaMenta", Vector3.new(1.25, 0.32, 1.45), cowPos + Vector3.new(1.2, 3.35, -1.2), MINT, Enum.Material.Fabric)
esfera(vaca, "CabezaVaca", Vector3.new(2.8, 2.6, 2.8), cowPos + Vector3.new(0, 2.65, -3.05), rgb(255, 232, 238), Enum.Material.Fabric)
esfera(vaca, "HocicoVaca", Vector3.new(2.0, 1.2, 1.2), cowPos + Vector3.new(0, 2.35, -4.28), rgb(255, 195, 210), Enum.Material.Fabric)
for i, dx in ipairs({ -0.55, 0.55 }) do
	esfera(vaca, "OjoVaca_" .. i, Vector3.new(0.32, 0.38, 0.2), cowPos + Vector3.new(dx, 2.9, -4.38), INK, Enum.Material.SmoothPlastic)
	esfera(vaca, "NarinaVaca_" .. i, Vector3.new(0.2, 0.16, 0.12), cowPos + Vector3.new(dx * 0.55, 2.25, -4.86), rgb(203, 132, 158), Enum.Material.SmoothPlastic)
end
for i, dx in ipairs({ -1.2, 1.2 }) do
	esfera(vaca, "OrejitaVaca_" .. i, Vector3.new(0.9, 0.65, 0.45), cowPos + Vector3.new(dx, 3.7, -2.9), rgb(255, 210, 224), Enum.Material.Fabric)
	esfera(vaca, "CuernitoVaca_" .. i, Vector3.new(0.36, 0.75, 0.36), cowPos + Vector3.new(dx * 0.75, 4.05, -2.7), GOLD, Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ p = Vector3.new(-1.55, 0.85, -1.7), s = Vector3.new(1.25, 1.8, 1.35) },
	{ p = Vector3.new(1.55, 0.85, -1.7), s = Vector3.new(1.25, 1.8, 1.35) },
	{ p = Vector3.new(-1.55, 0.85, 1.7), s = Vector3.new(1.25, 1.8, 1.35) },
	{ p = Vector3.new(1.55, 0.85, 1.7), s = Vector3.new(1.25, 1.8, 1.35) },
}) do
	esfera(vaca, "PatitaVaca_" .. i, def.s, cowPos + def.p, rgb(255, 232, 238), Enum.Material.Fabric)
end
esfera(vaca, "ColaVaca", Vector3.new(0.42, 1.45, 0.42), cowPos + Vector3.new(0, 2.7, 3.1), rgb(255, 210, 224), Enum.Material.Fabric)
esfera(vaca, "CascabelVaca", Vector3.new(0.6, 0.6, 0.6), cowPos + Vector3.new(0, 3.35, -2.35), GOLD, Enum.Material.SmoothPlastic)
local bocaVaca = parte(vaca, "Boca", Vector3.new(1.4, 0.8, 0.5), cowPos + Vector3.new(0, 2.3, -4.75), PINK, Enum.Material.SmoothPlastic)
bocaVaca.Transparency = 1
local promptComer = Instance.new("ProximityPrompt")
promptComer.Name = "AlimentarVaca"
promptComer.ActionText = "Alimentar"
promptComer.ObjectText = "Vaca Pastel"
promptComer.HoldDuration = 0.12
promptComer.MaxActivationDistance = 8
promptComer.RequiresLineOfSight = false
promptComer.KeyboardKeyCode = Enum.KeyCode.E
promptComer.Parent = bocaVaca
local corazones = Instance.new("ParticleEmitter")
corazones.Name = "Corazones"
corazones.Texture = "rbxasset://textures/particles/sparkles_main.dds"
corazones.Rate = 0
corazones.Enabled = false
corazones.Lifetime = NumberRange.new(0.5, 0.9)
corazones.Speed = NumberRange.new(1.0, 2.0)
corazones.SpreadAngle = Vector2.new(28, 28)
corazones.EmissionDirection = Enum.NormalId.Top
corazones.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, PINK), ColorSequenceKeypoint.new(1, rgb(255, 225, 160)) })
corazones.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, 0.42), NumberSequenceKeypoint.new(1, 0) })
corazones.Parent = bocaVaca
vaca.PrimaryPart = cuerpoVaca
vaca.WorldPivot = CFrame.new(cowPos)
vaca:SetAttribute("Alimentaciones", 0)
vaca:SetAttribute("Funcional", true)
cartel(pradera, "CartelVaca", Vector3.new(-45.5, 3.6, 57.8), 8.6, "ALIMENTA A VACA PASTEL", rgb(241, 150, 183), rgb(255, 250, 240), 1.15)

--------------------------------------------------------------------------------
-- VITRINA DEL ZOO (12 plazas; Vitrina.server la usa como segunda configuración)
--------------------------------------------------------------------------------
local vitrina = Instance.new("Model")
vitrina.Name = "VitrinaZoo"
vitrina.Parent = zoo
local vCenter = Vector3.new(-24, 0, 98.5)
local vBase = bloque(vitrina, "Zocalo", Vector3.new(15.2, 0.8, 3.4), vCenter + Vector3.new(0, 0.4, 0.1), LAVENDER, Enum.Material.SmoothPlastic, solido())
bloque(vitrina, "Respaldo", Vector3.new(14.8, 10.0, 0.35), vCenter + Vector3.new(0, 5.55, 1.35), rgb(255, 229, 239), Enum.Material.SmoothPlastic)
bloque(vitrina, "PilarIzq", Vector3.new(0.5, 10.2, 3.2), vCenter + Vector3.new(-7.25, 5.5, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "PilarDer", Vector3.new(0.5, 10.2, 3.2), vCenter + Vector3.new(7.25, 5.5, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "TechoVitrina", Vector3.new(15.6, 0.8, 3.6), vCenter + Vector3.new(0, 10.85, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "CristalFrontal", Vector3.new(14.0, 9.2, 0.08), vCenter + Vector3.new(0, 5.5, -1.42), rgb(186, 226, 248), Enum.Material.Glass, { Transparency = 0.68, CanCollide = true, CanTouch = true, CanQuery = true })
for i, y in ipairs({ 1.55, 4.75, 7.95 }) do
	bloque(vitrina, "Estante_" .. i, Vector3.new(14.2, 0.30, 2.8), vCenter + Vector3.new(0, y - 0.15, 0.1), i == 2 and PINK or rgb(224, 204, 248), Enum.Material.SmoothPlastic)
end
cartel(vitrina, "LetreroVitrinaZoo", vCenter + Vector3.new(0, 10.85, -1.78), 12.6, "VITRINA ZOO", PINK, rgb(255, 250, 240), 1.3)
for i, x in ipairs({ -6.3, -3.15, 0, 3.15, 6.3 }) do
	esfera(vitrina, "LucecitaZoo_" .. i, Vector3.new(0.32, 0.32, 0.32), vCenter + Vector3.new(x, 10.28, -1.55), rgb(255, 236, 170), Enum.Material.Neon)
end
local exhibidos = Instance.new("Folder")
exhibidos.Name = "Exhibidos"
exhibidos.Parent = vitrina
vitrina.PrimaryPart = vBase
vitrina.WorldPivot = CFrame.new(vCenter)
vitrina:SetAttribute("Zona", "zoo")
vitrina:SetAttribute("Capacidad", 12)

local coleccionables = Instance.new("Folder")
coleccionables.Name = "Coleccionables"
coleccionables.Parent = zoo

zoo.PrimaryPart = plataforma
zoo:SetAttribute("ZonaId", "zoo")
zoo:SetAttribute("Nombre", "Zoo Squishy")
zoo:SetAttribute("EntradaExterior", Vector3.new(-24, 0, 24.5))
zoo:SetAttribute("EntradaZoo", Vector3.new(-24, 0, 35.0))
zoo:SetAttribute("HabitatCount", 4)
zoo:SetAttribute("AtraccionCount", 4)
zoo:SetAttribute("PuntosAparicion", 20)

return string.format("Zoo construido: partes=%d habitats=4 atracciones=4 vitrina=12 plazas", #zoo:GetDescendants())
