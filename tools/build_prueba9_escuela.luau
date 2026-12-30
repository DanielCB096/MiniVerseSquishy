-- Construye la zona Escuela Squishy de la prueba 9. Idempotente: reemplaza solo
-- Workspace.SquishyMiniatura.Escuela. Primitivas pastel propias, sin assets.
-- El coordinador asumio este builder tras el bloqueo del agente de zona.

local Workspace = game:GetService("Workspace")
local root = Workspace:WaitForChild("SquishyMiniatura")
local old = root:FindFirstChild("Escuela")
if old then
	old:Destroy()
end

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local CREAM = rgb(255, 246, 228)
local MINT = rgb(197, 235, 214)
local MINT_DARK = rgb(124, 190, 160)
local PINK = rgb(250, 178, 207)
local ROSE = rgb(234, 136, 170)
local LAVENDER = rgb(192, 174, 241)
local SKY = rgb(164, 219, 246)
local WATER = rgb(144, 213, 243)
local WOOD = rgb(228, 190, 151)
local WOOD_DARK = rgb(183, 141, 110)
local LEAF = rgb(116, 188, 146)
local LEAF_DARK = rgb(82, 150, 122)
local GOLD = rgb(249, 204, 113)
local INK = rgb(82, 58, 99)
local STONE = rgb(219, 212, 234)
local CHALK = rgb(72, 112, 109)
local COURT = rgb(255, 205, 181)

local escuela = Instance.new("Model")
escuela.Name = "Escuela"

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
		for k, v in pairs(opts) do
			p[k] = v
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
		for k, v in pairs(opts) do
			props[k] = v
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
		for k, v in pairs(opts) do
			props[k] = v
		end
	end
	props.Shape = Enum.PartType.Ball
	return parte(parent, name, size, pos, color, material, props)
end

local function solido(extra)
	local base = { CanCollide = true, CanTouch = true, CanQuery = true }
	if extra then
		for k, v in pairs(extra) do
			base[k] = v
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

local function cartelConPostes(parent, nombre, pos, width, text, bg, fg, height, postColor)
	local sign = cartel(parent, "Cartel" .. nombre, pos, width, text, bg, fg, height)
	local bottom = pos.Y - (height or 1.35) * 0.5
	local h = math.max(0.2, bottom)
	for i, dx in ipairs({ -width * 0.38, width * 0.38 }) do
		bloque(parent, "Poste" .. nombre .. "_" .. i, Vector3.new(0.26, h, 0.26), Vector3.new(pos.X + dx, h * 0.5, pos.Z + 0.18), postColor or WOOD, Enum.Material.SmoothPlastic)
	end
	return sign
end

-- Plataforma, caminos y puente desde el borde este de la granja.
local plataforma = bloque(escuela, "Plataforma", Vector3.new(84, 1, 72), Vector3.new(162, -0.5, 66), MINT, Enum.Material.SmoothPlastic, solido())
bloque(escuela, "ZocaloPlataforma", Vector3.new(86, 0.5, 74), Vector3.new(162, -0.95, 66), LAVENDER, Enum.Material.SmoothPlastic)
local caminos = Instance.new("Folder")
caminos.Name = "Caminos"
caminos.Parent = escuela
bloque(caminos, "CaminoPrincipal", Vector3.new(82, 0.14, 8), Vector3.new(162, 0.07, 68), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoAula", Vector3.new(8, 0.14, 14), Vector3.new(145, 0.07, 79), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoBiblioteca", Vector3.new(8, 0.14, 10), Vector3.new(145, 0.07, 59), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoCancha", Vector3.new(16, 0.14, 4), Vector3.new(190, 0.07, 63), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "CaminoAlberca", Vector3.new(8, 0.14, 4), Vector3.new(190, 0.07, 73), CREAM, Enum.Material.SmoothPlastic)
bloque(caminos, "PlazaVitrina", Vector3.new(17, 0.14, 9), Vector3.new(168, 0.07, 57), CREAM, Enum.Material.SmoothPlastic)
for i, pos in ipairs({
	Vector3.new(128, 0.15, 68), Vector3.new(136, 0.15, 68), Vector3.new(160, 0.15, 68), Vector3.new(184, 0.15, 68),
	Vector3.new(145, 0.15, 82), Vector3.new(145, 0.15, 60), Vector3.new(190, 0.15, 74), Vector3.new(190, 0.15, 62),
}) do
	bloque(caminos, "HuellaPastel_" .. i, Vector3.new(1.2, 0.06, 1.2), pos, i % 2 == 0 and PINK or LAVENDER, Enum.Material.SmoothPlastic)
end

local entrada = Instance.new("Folder")
entrada.Name = "Entrada"
entrada.Parent = escuela
bloque(entrada, "PuenteTablero", Vector3.new(13.5, 0.3, 8), Vector3.new(114.75, -0.15, 68), WOOD, Enum.Material.WoodPlanks, solido())
for i, x in ipairs({ 109.2, 111.6, 114.0, 116.4, 118.8, 121.2 }) do
	bloque(entrada, "PuenteListon_" .. i, Vector3.new(0.16, 0.05, 8.05), Vector3.new(x, 0.02, 68), i % 2 == 0 and PINK or CREAM, Enum.Material.SmoothPlastic)
end
for i, z in ipairs({ 63.9, 72.1 }) do
	bloque(entrada, "BarandaArriba_" .. i, Vector3.new(13.2, 0.3, 0.32), Vector3.new(114.9, 1.1, z), PINK, Enum.Material.SmoothPlastic, solido())
	bloque(entrada, "BarandaMedio_" .. i, Vector3.new(13.2, 0.2, 0.24), Vector3.new(114.9, 0.55, z), CREAM, Enum.Material.WoodPlanks)
	for j, x in ipairs({ 108.4, 114.9, 121.4 }) do
		bloque(entrada, "PostePuente_" .. i .. "_" .. j, Vector3.new(0.38, 1.45, 0.38), Vector3.new(x, 0.725, z), LAVENDER, Enum.Material.SmoothPlastic)
		esfera(entrada, "FarolitoPuente_" .. i .. "_" .. j, Vector3.new(0.36, 0.36, 0.36), Vector3.new(x, 1.55, z), GOLD, Enum.Material.Neon)
	end
end
for i, z in ipairs({ 62.6, 73.4 }) do
	bloque(entrada, "PosteArco_" .. i, Vector3.new(0.85, 4.7, 0.85), Vector3.new(122, 2.35, z), LAVENDER, Enum.Material.SmoothPlastic, solido())
	esfera(entrada, "FarolArco_" .. i, Vector3.new(0.55, 0.55, 0.55), Vector3.new(122, 4.95, z), GOLD, Enum.Material.Neon)
end
bloque(entrada, "VigaArco", Vector3.new(1.0, 0.9, 15.0), Vector3.new(122, 4.65, 68), ROSE, Enum.Material.SmoothPlastic)
local cartelEntrada = bloque(entrada, "CartelEntrada", Vector3.new(0.32, 2.15, 14.2), Vector3.new(122, 6.0, 68), SKY, Enum.Material.SmoothPlastic)
etiqueta(cartelEntrada, Enum.NormalId.Left, "ESCUELA SQUISHY", rgb(255, 250, 240), SKY)
etiqueta(cartelEntrada, Enum.NormalId.Right, "ESCUELA SQUISHY", rgb(255, 250, 240), SKY)
for i, z in ipairs({ 62.6, 73.4 }) do
	esfera(entrada, "MoñoEntrada_" .. i, Vector3.new(0.85, 0.65, 0.45), Vector3.new(122.55, 3.9, z), PINK, Enum.Material.Fabric)
end

local juegos = Instance.new("Folder")
juegos.Name = "Minijuegos"
juegos.Parent = escuela
local function carpetaJuego(nombre)
	local f = Instance.new("Folder")
	f.Name = nombre
	f.Parent = juegos
	return f
end
local fAula = carpetaJuego("Aula")
local fBiblio = carpetaJuego("Biblioteca")
local fPatio = carpetaJuego("Patio")
local fCancha = carpetaJuego("Cancha")

local function nuevaEstacion(parent, name, size, pos, color, material, id, actividad, objectText)
	local p = parte(parent, name, size, pos, color, material, solido())
	p:SetAttribute("EstacionEscuela", id)
	p:SetAttribute("ActividadEscuela", actividad)
	local ancla = esfera(p, "AnclaPrompt", Vector3.new(0.34, 0.34, 0.34), pos + Vector3.new(0, 2.0, 0), rgb(255, 231, 165), Enum.Material.Neon)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptEscuela"
	prompt.ObjectText = objectText
	prompt.ActionText = "Comenzar"
	prompt.HoldDuration = 0.15
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = ancla
	return p, prompt
end

-- AULA: dos pizarrones estación, pared de fondo y cartel.
local aula = Instance.new("Folder")
aula.Name = "Aula"
aula.Parent = escuela
bloque(aula, "PisoAula", Vector3.new(26, 0.14, 23), Vector3.new(145, 0.08, 86.5), rgb(255, 250, 238), Enum.Material.SmoothPlastic)
bloque(aula, "ParedAulaFondo", Vector3.new(26, 4.5, 0.5), Vector3.new(145, 2.25, 98.0), rgb(238, 225, 250), Enum.Material.SmoothPlastic, solido())
bloque(aula, "ParedAulaIzq", Vector3.new(0.5, 4.5, 23), Vector3.new(132.2, 2.25, 86.5), CREAM, Enum.Material.SmoothPlastic, solido())
bloque(aula, "ParedAulaDer", Vector3.new(0.5, 4.5, 23), Vector3.new(157.8, 2.25, 86.5), CREAM, Enum.Material.SmoothPlastic, solido())
bloque(aula, "ZocloAulaFondo", Vector3.new(26.2, 0.35, 0.66), Vector3.new(145, 0.35, 98.0), LAVENDER, Enum.Material.SmoothPlastic)
local pizarronSumas = nuevaEstacion(fAula, "Minijuegos_pizarron_sumas", Vector3.new(6.0, 3.2, 0.5), Vector3.new(139, 2.2, 96.8), CHALK, Enum.Material.SmoothPlastic, "pizarron_sumas", "sumas", "Pizarrón de Sumas")
local pizarronPalabras = nuevaEstacion(fAula, "Minijuegos_pizarron_palabras", Vector3.new(6.0, 3.2, 0.5), Vector3.new(150, 2.2, 96.8), CHALK, Enum.Material.SmoothPlastic, "pizarron_palabras", "palabras", "Pizarrón de Palabras")
for i, def in ipairs({
	{ 139, pizarronSumas }, { 150, pizarronPalabras },
}) do
	local x = def[1]
	for j, off in ipairs({
		{ Vector3.new(0, 1.75, 0), Vector3.new(6.5, 0.26, 0.3) },
		{ Vector3.new(0, -1.75, 0), Vector3.new(6.5, 0.26, 0.3) },
		{ Vector3.new(-3.1, 0, 0), Vector3.new(0.3, 3.7, 0.3) },
		{ Vector3.new(3.1, 0, 0), Vector3.new(0.3, 3.7, 0.3) },
	}) do
		bloque(aula, "MarcoPizarron_" .. i .. "_" .. j, off[2], Vector3.new(x, 2.2, 96.62) + off[1], WOOD, Enum.Material.Wood)
	end
	bloque(aula, "CharolaPizarron_" .. i, Vector3.new(5.2, 0.18, 0.4), Vector3.new(x, 0.45, 96.45), WOOD_DARK, Enum.Material.Wood)
	for j, dx in ipairs({ -1.4, 0.4, 1.2 }) do
		bloque(aula, "Gis_" .. i .. "_" .. j, Vector3.new(0.55, 0.12, 0.16), Vector3.new(x + dx, 0.6, 96.32), j % 2 == 0 and PINK or CREAM, Enum.Material.SmoothPlastic)
	end
end
cartel(aula, "CartelAula", Vector3.new(145, 5.05, 97.55), 12.5, "AULA · SUMAS Y PALABRAS", LAVENDER, rgb(255, 250, 240), 1.3)
bloque(aula, "EscritorioMaestra", Vector3.new(4.2, 1.4, 1.8), Vector3.new(146.5, 0.8, 92.2), WOOD, Enum.Material.Wood, solido())
for i, dx in ipairs({ -3.1, 3.1 }) do
	bloque(aula, "PupitreAula_" .. i, Vector3.new(2.8, 0.25, 1.5), Vector3.new(144.75 + dx, 1.25, 87.2), WOOD, Enum.Material.Wood, solido())
	bloque(aula, "PataPupitre_" .. i, Vector3.new(0.28, 1.2, 1.2), Vector3.new(144.75 + dx, 0.65, 87.2), WOOD_DARK, Enum.Material.Wood)
	esfera(aula, "SillaAula_" .. i, Vector3.new(0.75, 0.75, 0.75), Vector3.new(144.75 + dx, 0.55, 88.4), PINK, Enum.Material.Fabric)
end
bloque(aula, "LibroMaestra", Vector3.new(1.1, 0.2, 0.8), Vector3.new(146.2, 1.6, 92.0), LAVENDER, Enum.Material.SmoothPlastic)
esfera(aula, "ManzanaMaestra", Vector3.new(0.5, 0.5, 0.5), Vector3.new(147.3, 1.75, 92.1), ROSE, Enum.Material.SmoothPlastic)
for i, pos in ipairs({
	Vector3.new(135, 1.7, 77.0), Vector3.new(155.5, 1.7, 78.0), Vector3.new(154.5, 1.7, 93.5),
}) do
	cilindro(aula, "MacetaAula_" .. i, 0.6, 0.8, pos + Vector3.new(0, -1.2, 0), PINK, Enum.Material.SmoothPlastic)
	esfera(aula, "PlantaAula_" .. i, Vector3.new(0.55, 1.2, 0.55), pos + Vector3.new(0, 0.1, 0), LEAF, Enum.Material.SmoothPlastic)
end

-- BIBLIOTECA: estantes, libros pastel, rincón de lectura y mesa del cuento.
local biblioteca = Instance.new("Folder")
biblioteca.Name = "Biblioteca"
biblioteca.Parent = escuela
bloque(biblioteca, "AlfombraBiblioteca", Vector3.new(22, 0.12, 20), Vector3.new(145, 0.06, 48), rgb(247, 214, 233), Enum.Material.Fabric)
bloque(biblioteca, "PisoBiblioteca", Vector3.new(26, 0.13, 23), Vector3.new(145, 0.08, 47.5), rgb(255, 250, 238), Enum.Material.SmoothPlastic)
local estantes = {
	{ "EstanteBiblioteca_1", Vector3.new(1.1, 4.2, 7.0), Vector3.new(132.7, 2.1, 50.0), WOOD },
	{ "EstanteBiblioteca_2", Vector3.new(1.1, 4.2, 4.4), Vector3.new(132.7, 2.1, 56.8), LAVENDER },
	{ "EstanteBiblioteca_3", Vector3.new(8.0, 4.2, 0.9), Vector3.new(148.0, 2.1, 59.2), WOOD },
	{ "EstanteBiblioteca_4", Vector3.new(1.0, 3.6, 6.0), Vector3.new(157.4, 1.8, 49.5), rgb(205, 190, 240) },
}
for i, def in ipairs(estantes) do
	bloque(biblioteca, def[1], def[2], def[3], def[4], Enum.Material.Wood, solido())
	local horizontal = def[2].X > def[2].Z
	local ancho = horizontal and def[2].X or def[2].Z
	local cantidad = math.max(2, math.floor(ancho / 1.05))
	for j = 1, cantidad do
		local t = (j - 0.5) / cantidad - 0.5
		local pos
		if horizontal then
			pos = def[3] + Vector3.new(t * (def[2].X - 0.7), -1.2 + (j % 2) * 0.65, -def[2].Z * 0.5 - 0.08)
		else
			pos = def[3] + Vector3.new(-def[2].X * 0.5 - 0.08, -1.2 + (j % 2) * 0.65, t * (def[2].Z - 0.7))
		end
		local bib = bloque(biblioteca, "LibroBiblio_" .. i .. "_" .. j, Vector3.new(horizontal and 0.55 or 0.2, 0.72, horizontal and 0.2 or 0.55), pos, ({ PINK, SKY, GOLD, LAVENDER, MINT, ROSE })[(j + i) % 6 + 1], Enum.Material.SmoothPlastic)
		bib.Reflectance = 0.02
	end
end
cartel(biblioteca, "CartelBiblioteca", Vector3.new(145, 4.95, 59.45), 13.2, "BIBLIOTECA · CUENTO Y ACERTIJO", PINK, INK, 1.3)
local cuento = nuevaEstacion(fBiblio, "Minijuegos_cuento_corto", Vector3.new(4.2, 0.5, 3.0), Vector3.new(139, 0.9, 43.0), WOOD, Enum.Material.Wood, "cuento_corto", "cuento", "Cuento Corto")
for i, off in ipairs({ Vector3.new(-1.6, -0.45, -1.1), Vector3.new(1.6, -0.45, -1.1), Vector3.new(-1.6, -0.45, 1.1), Vector3.new(1.6, -0.45, 1.1) }) do
	bloque(biblioteca, "PataCuento_" .. i, Vector3.new(0.32, 0.9, 0.32), Vector3.new(139, 0.45, 43) + off + Vector3.new(0, 0.45, 0), WOOD_DARK, Enum.Material.Wood)
end
bloque(cuento, "LibroTapa", Vector3.new(2.8, 0.16, 1.9), Vector3.new(139, 1.25, 43), LAVENDER, Enum.Material.SmoothPlastic)
for i, sx in ipairs({ -1, 1 }) do
	bloque(cuento, "LibroPagina_" .. i, Vector3.new(1.25, 0.08, 1.62), Vector3.new(139 + sx * 0.67, 1.36, 43), CREAM, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(Vector3.new(139 + sx * 0.67, 1.36, 43)) * CFrame.Angles(0, 0, sx * math.rad(-8)) })
end
for i, dx in ipairs({ -0.75, -0.45, 0.45, 0.75 }) do
	bloque(cuento, "RenglonCuento_" .. i, Vector3.new(0.26, 0.05, 0.68), Vector3.new(139 + dx, 1.43, 43), dx < 0 and LAVENDER or SKY, Enum.Material.SmoothPlastic)
end
for i, pos in ipairs({ Vector3.new(136, 0.45, 39), Vector3.new(142, 0.45, 39), Vector3.new(154.5, 0.45, 45) }) do
	esfera(biblioteca, "PuffBiblioteca_" .. i, Vector3.new(2.0, 0.8, 2.0), pos, ({ PINK, LAVENDER, MINT })[i], Enum.Material.Fabric)
end

-- PATIO: fuente, bancas, jardineras y tablero de pistas.
local patio = Instance.new("Folder")
patio.Name = "Patio"
patio.Parent = escuela
bloque(patio, "PisoPatio", Vector3.new(17, 0.12, 18), Vector3.new(168, 0.06, 72), CREAM, Enum.Material.SmoothPlastic)
cilindro(patio, "BaseFuente", 0.55, 4.6, Vector3.new(169, 0.3, 71.5), STONE, Enum.Material.SmoothPlastic, solido())
cilindro(patio, "AguaFuente", 0.2, 3.9, Vector3.new(169, 0.62, 71.5), WATER, Enum.Material.SmoothPlastic, { Transparency = 0.12 })
cilindro(patio, "PilarFuente", 1.4, 0.65, Vector3.new(169, 1.2, 71.5), STONE, Enum.Material.SmoothPlastic)
esfera(patio, "ChorroFuente", Vector3.new(1.0, 1.0, 1.0), Vector3.new(169, 2.0, 71.5), WATER, Enum.Material.Neon)
for i, ang in ipairs({ 0, 60, 120, 180, 240, 300 }) do
	local a = math.rad(ang)
	esfera(patio, "GotaFuente_" .. i, Vector3.new(0.26, 0.26, 0.26), Vector3.new(169 + math.cos(a) * 1.4, 1.65, 71.5 + math.sin(a) * 1.4), SKY, Enum.Material.Neon)
end
for i, def in ipairs({
	{ Vector3.new(161.2, 0.75, 72.0), Vector3.new(2.0, 0.35, 4.2) },
	{ Vector3.new(174.8, 0.75, 72.0), Vector3.new(2.0, 0.35, 4.2) },
}) do
	bloque(patio, "BancaPatio_" .. i, def[2], def[1], WOOD, Enum.Material.Wood, solido())
	bloque(patio, "RespaldoBanca_" .. i, Vector3.new(0.35, 1.5, 4.2), def[1] + Vector3.new(i == 1 and -1.0 or 1.0, 0.5, 0), LAVENDER, Enum.Material.SmoothPlastic)
end
for i, def in ipairs({
	{ Vector3.new(160.7, 0.5, 63.6), PINK }, { Vector3.new(175.3, 0.5, 63.6), LAVENDER },
	{ Vector3.new(160.7, 0.5, 80.4), GOLD }, { Vector3.new(175.3, 0.5, 80.4), PINK },
}) do
	bloque(patio, "MacetaPatio_" .. i, Vector3.new(2.0, 0.8, 2.0), def[1], def[2], Enum.Material.SmoothPlastic)
	esfera(patio, "ArbustoPatio_" .. i, Vector3.new(1.7, 1.5, 1.7), def[1] + Vector3.new(0, 0.95, 0), LEAF, Enum.Material.SmoothPlastic)
end
cartelConPostes(patio, "Patio", Vector3.new(168, 4.75, 81.9), 11.8, "PATIO · ENCUENTRA LAS 5 PISTAS", MINT_DARK, rgb(255, 250, 240), 1.3, WOOD)
local tablero = nuevaEstacion(fPatio, "Minijuegos_tablero_pistas", Vector3.new(4.2, 2.6, 0.3), Vector3.new(168, 2.0, 80.2), CREAM, Enum.Material.SmoothPlastic, "tablero_pistas", "pista", "La Pista Escondida")
for i, pos in ipairs({ Vector3.new(-1.2, 0.55, -0.19), Vector3.new(0.4, 0.55, -0.19), Vector3.new(1.25, -0.55, -0.19), Vector3.new(-0.5, -0.55, -0.19) }) do
	bloque(tablero, "NotaPista_" .. i, Vector3.new(0.8, 0.7, 0.05), Vector3.new(168, 2.0, 80.2) + pos, ({ PINK, SKY, GOLD, MINT })[i], Enum.Material.SmoothPlastic)
end
for i, sx in ipairs({ -1.8, 1.8 }) do
	bloque(patio, "PosteTablero_" .. i, Vector3.new(0.28, 1.8, 0.28), Vector3.new(168 + sx, 0.9, 80.4), WOOD_DARK, Enum.Material.Wood)
end

-- CANCHA: piso, líneas, aro de básquetbol, 6 aros de carrera y estación de salida.
local cancha = Instance.new("Folder")
cancha.Name = "Cancha"
cancha.Parent = escuela
bloque(cancha, "PisoCancha", Vector3.new(24, 0.14, 28), Vector3.new(190, 0.07, 48), COURT, Enum.Material.SmoothPlastic)
for i, def in ipairs({
	{ Vector3.new(24, 0.16, 0.22), Vector3.new(190, 0.16, 34.2) },
	{ Vector3.new(24, 0.16, 0.22), Vector3.new(190, 0.16, 61.8) },
	{ Vector3.new(0.22, 0.16, 28), Vector3.new(178.2, 0.16, 48) },
	{ Vector3.new(0.22, 0.16, 28), Vector3.new(201.8, 0.16, 48) },
	{ Vector3.new(24, 0.16, 0.2), Vector3.new(190, 0.16, 48) },
}) do
	bloque(cancha, "LineaCancha_" .. i, def[1], def[2], CREAM, Enum.Material.SmoothPlastic)
end
for i = 1, 12 do
	local ang = math.rad((i - 1) * 30)
	bloque(cancha, "CirculoCancha_" .. i, Vector3.new(0.32, 0.16, 0.58), Vector3.new(190 + math.cos(ang) * 3.1, 0.17, 48 + math.sin(ang) * 3.1), CREAM, Enum.Material.SmoothPlastic, { CFrame = CFrame.new(Vector3.new(190 + math.cos(ang) * 3.1, 0.17, 48 + math.sin(ang) * 3.1)) * CFrame.Angles(0, -ang, 0) })
end
cilindro(cancha, "PosteAro", 4.6, 0.34, Vector3.new(201.0, 2.3, 48), LAVENDER, Enum.Material.Metal, solido())
bloque(cancha, "TableroAro", Vector3.new(0.25, 1.9, 2.9), Vector3.new(200.6, 4.7, 48), CREAM, Enum.Material.SmoothPlastic)
for i = 1, 10 do
	local ang = math.rad((i - 1) * 36)
	esfera(cancha, "AroBasquet_" .. i, Vector3.new(0.2, 0.2, 0.2), Vector3.new(199.7 + math.cos(ang) * 0.65, 4.0, 48 + math.sin(ang) * 0.65), GOLD, Enum.Material.Neon)
end
cartelConPostes(cancha, "Cancha", Vector3.new(190, 4.85, 62.8), 13.2, "CANCHA · CARRERA DE AROS", SKY, INK, 1.3, WOOD_DARK)
local inicioCarrera = nuevaEstacion(fCancha, "Minijuegos_carrera_inicio", Vector3.new(3.2, 0.4, 2.2), Vector3.new(180.5, 0.5, 50.0), LAVENDER, Enum.Material.SmoothPlastic, "carrera_inicio", "carrera", "Carrera de Aros")
for i, dx in ipairs({ -1.45, 1.45 }) do
	bloque(cancha, "MarcoSalida_" .. i, Vector3.new(0.34, 1.0, 2.2), Vector3.new(180.5 + dx, 0.65, 50), CREAM, Enum.Material.SmoothPlastic)
end
local aros = {
	{ 184.0, 2.8, 58.0 }, { 192.0, 2.8, 58.0 }, { 196.5, 2.8, 50.0 },
	{ 190.5, 2.8, 41.5 }, { 183.0, 2.8, 40.0 }, { 180.0, 2.8, 47.0 },
}
for i, c in ipairs(aros) do
	local centro = Vector3.new(c[1], c[2], c[3])
	for j = 1, 12 do
		local ang = math.rad((j - 1) * 30)
		esfera(cancha, "AroCarrera_" .. i .. "_" .. j, Vector3.new(0.48, 0.48, 0.48), centro + Vector3.new(math.cos(ang) * 2.4, math.sin(ang) * 2.4, 0), ({ PINK, SKY, GOLD, LAVENDER, MINT })[(j + i) % 5 + 1], Enum.Material.SmoothPlastic)
	end
	cartel(cancha, "NumeroAro_" .. i, Vector3.new(c[1], c[2] + 3.25, c[3]), 1.25, tostring(i), i % 2 == 0 and PINK or SKY, INK, 0.9)
end

-- ALBERCA: pileta pastel decorativa con flotadores y cartel.
local alberca = Instance.new("Folder")
alberca.Name = "Alberca"
alberca.Parent = escuela
bloque(alberca, "BordeAlberca", Vector3.new(20, 0.5, 18), Vector3.new(190, 0.25, 87), CREAM, Enum.Material.SmoothPlastic, solido())
bloque(alberca, "AguaAlberca", Vector3.new(17.6, 0.2, 15.6), Vector3.new(190, 0.51, 87), WATER, Enum.Material.Glass, { Transparency = 0.2 })
for i = 1, 10 do
	local ang = math.rad((i - 1) * 36)
	local pos = Vector3.new(190 + math.cos(ang) * 2.0, 0.78, 86 + math.sin(ang) * 1.6)
	esfera(alberca, "Flotador_" .. i, Vector3.new(0.62, 0.3, 0.62), pos, i % 2 == 0 and PINK or GOLD, Enum.Material.SmoothPlastic)
end
bloque(alberca, "FlotadorCentro", Vector3.new(3.8, 0.25, 3.2), Vector3.new(193.5, 0.74, 90), rgb(255, 190, 215), Enum.Material.SmoothPlastic)
for i, x in ipairs({ 180.5, 199.5 }) do
	bloque(alberca, "EscaleraAlberca_" .. i, Vector3.new(0.18, 1.6, 0.18), Vector3.new(x, 1.0, 79.8), STONE, Enum.Material.Metal)
	esfera(alberca, "ToallaAlberca_" .. i, Vector3.new(1.5, 0.25, 2.4), Vector3.new(x, 0.65, 96.2), i == 1 and MINT or LAVENDER, Enum.Material.Fabric)
end
cartelConPostes(alberca, "Alberca", Vector3.new(190, 4.85, 99.2), 12.5, "ALBERCA · CLUB DE NATACIÓN", WATER, INK, 1.3, WOOD_DARK)

-- CAMPANARIO: torre con escalera de 20 escalones y mirador superior.
local campanario = Instance.new("Model")
campanario.Name = "Campanario"
local baseCamp = cilindro(campanario, "CuerpoBase", 10, 9, Vector3.new(168, 5, 94), CREAM, Enum.Material.SmoothPlastic, solido())
cilindro(campanario, "CuerpoAlto", 9.7, 7, Vector3.new(168, 14.85, 94), PINK, Enum.Material.SmoothPlastic, solido())
cilindro(campanario, "AroCampanario_Bajo", 0.5, 9.5, Vector3.new(168, 9.8, 94), LAVENDER, Enum.Material.SmoothPlastic)
cilindro(campanario, "AroCampanario_Alto", 0.45, 7.45, Vector3.new(168, 18.7, 94), GOLD, Enum.Material.Neon)
local mirador = cilindro(campanario, "Mirador", 0.6, 10.8, Vector3.new(168, 19.4, 94), MINT_DARK, Enum.Material.SmoothPlastic, solido())
bloque(campanario, "DescansoMirador", Vector3.new(6.6, 0.6, 2.0), Vector3.new(165.7, 19.4, 99.15), MINT_DARK, Enum.Material.SmoothPlastic, solido())
cilindro(campanario, "CupulaRosa", 0.7, 5.2, Vector3.new(168, 20.15, 94), ROSE, Enum.Material.SmoothPlastic)
for i = 1, 8 do
	local ang = math.rad((i - 1) * 45)
	esfera(campanario, "FarolMirador_" .. i, Vector3.new(0.34, 0.34, 0.34), Vector3.new(168 + math.cos(ang) * 4.9, 20.1, 94 + math.sin(ang) * 4.9), GOLD, Enum.Material.Neon)
end
bloque(campanario, "PuertaCampanario", Vector3.new(2.4, 4.0, 0.42), Vector3.new(168, 2.0, 89.45), WOOD_DARK, Enum.Material.Wood)
esfera(campanario, "PerillaCampanario", Vector3.new(0.28, 0.28, 0.2), Vector3.new(168.7, 2.1, 89.22), GOLD, Enum.Material.SmoothPlastic)
cilindro(campanario, "Campana", 1.3, 1.7, Vector3.new(168, 17.8, 90.3), GOLD, Enum.Material.SmoothPlastic)
esfera(campanario, "BadajoCampana", Vector3.new(0.36, 0.5, 0.36), Vector3.new(168, 17.0, 90.3), WOOD_DARK, Enum.Material.SmoothPlastic)
bloque(campanario, "VentanaCampanario", Vector3.new(1.6, 2.0, 0.28), Vector3.new(168, 14.7, 90.35), SKY, Enum.Material.Glass, { Transparency = 0.2 })
for i = 1, 20 do
	local y = 0.4 + (i - 1) * 1.0
	local z = 82.8 + (i - 1) * 0.85
	bloque(campanario, "Escalon_" .. i, Vector3.new(2.6, 0.4, 1.05), Vector3.new(162.4, y, z), i % 2 == 0 and CREAM or WOOD, Enum.Material.WoodPlanks, solido())
end
campanario.PrimaryPart = baseCamp
campanario.Parent = escuela
cartelConPostes(escuela, "Campanario", Vector3.new(157.0, 4.2, 88.5), 8.4, "CAMPANARIO · SUBE A LA CIMA", LAVENDER, rgb(255, 250, 240), 1.25, WOOD_DARK)

-- PISTAS ESCONDIDAS: cinco objetos pequeños, con prompt propio y ancla visible.
local pistas = Instance.new("Folder")
pistas.Name = "Pistas"
pistas.Parent = escuela
local pistasDatos = {
	{ "pista_01", "Pista 1", Vector3.new(146.5, 1.1, 47.0) },
	{ "pista_02", "Pista 2", Vector3.new(160.5, 1.5, 76.0) },
	{ "pista_03", "Pista 3", Vector3.new(179.0, 1.2, 90.0) },
	{ "pista_04", "Pista 4", Vector3.new(186.0, 1.1, 60.0) },
	{ "pista_05", "Pista 5", Vector3.new(127.5, 1.1, 77.0) },
}
for i, def in ipairs(pistasDatos) do
	local id, nombre, pos = def[1], def[2], def[3]
	local p = bloque(pistas, "Pista_0" .. i, Vector3.new(0.75, 0.95, 0.4), pos, i % 2 == 0 and LAVENDER or GOLD, Enum.Material.SmoothPlastic, solido())
	p:SetAttribute("PistaEscuela", id)
	local letrero = Instance.new("SurfaceGui")
	letrero.Name = "SignoPista"
	letrero.Face = Enum.NormalId.Front
	letrero.LightInfluence = 0
	letrero.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	letrero.PixelsPerStud = 100
	letrero.Parent = p
	local fondo = Instance.new("Frame")
	fondo.Size = UDim2.fromScale(1, 1)
	fondo.BackgroundTransparency = 1
	fondo.Parent = letrero
	local signo = Instance.new("TextLabel")
	signo.Size = UDim2.fromScale(1, 1)
	signo.BackgroundTransparency = 1
	signo.Text = "?"
	signo.TextScaled = true
	signo.Font = Enum.Font.GothamBlack
	signo.TextColor3 = INK
	signo.Parent = fondo
	local ancla = esfera(p, "AnclaPista", Vector3.new(0.32, 0.32, 0.32), pos + Vector3.new(0, 1.45, 0), rgb(255, 231, 165), Enum.Material.Neon)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptPista"
	prompt.ObjectText = nombre
	prompt.ActionText = "Recoger pista"
	prompt.HoldDuration = 0.15
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = ancla
end

-- VITRINA ESCUELA: misma construcción de 12 plazas que la granja.
local vitrina = Instance.new("Model")
vitrina.Name = "VitrinaEscuela"
vitrina.Parent = escuela
local vCenter = Vector3.new(168, 0, 56)
local vBase = bloque(vitrina, "Zocalo", Vector3.new(15.2, 0.8, 3.4), vCenter + Vector3.new(0, 0.4, 0.1), LAVENDER, Enum.Material.SmoothPlastic, solido())
bloque(vitrina, "Respaldo", Vector3.new(14.8, 10.0, 0.35), vCenter + Vector3.new(0, 5.55, 1.35), rgb(250, 247, 255), Enum.Material.SmoothPlastic)
bloque(vitrina, "PilarIzq", Vector3.new(0.5, 10.2, 3.2), vCenter + Vector3.new(-7.25, 5.5, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "PilarDer", Vector3.new(0.5, 10.2, 3.2), vCenter + Vector3.new(7.25, 5.5, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "TechoVitrina", Vector3.new(15.6, 0.8, 3.6), vCenter + Vector3.new(0, 10.85, 0.1), LAVENDER, Enum.Material.SmoothPlastic)
bloque(vitrina, "CristalFrontal", Vector3.new(14.0, 9.2, 0.08), vCenter + Vector3.new(0, 5.5, -1.42), rgb(186, 226, 248), Enum.Material.Glass, { Transparency = 0.68, CanCollide = true, CanTouch = true, CanQuery = true })
for i, y in ipairs({ 1.55, 4.75, 7.95 }) do
	bloque(vitrina, "Estante_" .. i, Vector3.new(14.2, 0.30, 2.8), vCenter + Vector3.new(0, y - 0.15, 0.1), i == 2 and PINK or rgb(226, 217, 247), Enum.Material.SmoothPlastic)
end
cartel(vitrina, "LetreroVitrinaEscuela", vCenter + Vector3.new(0, 10.85, -1.78), 12.8, "VITRINA ESCUELA", SKY, rgb(255, 250, 240), 1.3)
for i, x in ipairs({ -6.3, -3.15, 0, 3.15, 6.3 }) do
	esfera(vitrina, "LucecitaEscuela_" .. i, Vector3.new(0.32, 0.32, 0.32), vCenter + Vector3.new(x, 10.28, -1.55), rgb(255, 236, 170), Enum.Material.Neon)
end
local exhibidos = Instance.new("Folder")
exhibidos.Name = "Exhibidos"
exhibidos.Parent = vitrina
vitrina.PrimaryPart = vBase
vitrina.WorldPivot = CFrame.new(vCenter)
-- Mirar la vitrina hacia el camino principal (norte) y dejar libre el Aula.
vitrina:PivotTo(CFrame.new(vCenter) * CFrame.Angles(0, math.rad(180), 0))
vitrina:SetAttribute("Zona", "escuela")
vitrina:SetAttribute("Capacidad", 12)

local coleccionables = Instance.new("Folder")
coleccionables.Name = "Coleccionables"
coleccionables.Parent = escuela
escuela.PrimaryPart = plataforma
escuela:SetAttribute("ZonaId", "escuela")
escuela:SetAttribute("Nombre", "Escuela Squishy")
escuela:SetAttribute("AreaCount", 5)
escuela:SetAttribute("MinijuegoCount", 5)
escuela:SetAttribute("PuntosAparicion", 20)
escuela.Parent = root
return string.format("Escuela construida: partes=%d areas=5 estaciones=5 pistas=5 vitrina=12 plazas", #escuela:GetDescendants())
