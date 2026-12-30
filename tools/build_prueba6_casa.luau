-- Construye la estructura pastel de la mini casa de la prueba 6 dentro de la
-- cocina gigante. Es idempotente: reemplaza solo Workspace.SquishyMiniatura.MiniCasa.
-- Los muebles comprables NO se construyen aquí; los coloca CasaMuebles.luau en
-- MiniCasa.Colocados según el perfil del servidor.

local Workspace = game:GetService("Workspace")
local root = Workspace:WaitForChild("SquishyMiniatura")

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function destroyIfExists(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

destroyIfExists(root, "MiniCasa")

local casa = Instance.new("Model")
casa.Name = "MiniCasa"
casa.Parent = root

local estructura = Instance.new("Folder")
estructura.Name = "Estructura"
estructura.Parent = casa

local colocados = Instance.new("Folder")
colocados.Name = "Colocados"
colocados.Parent = casa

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
	p.CanCollide = true
	p.CanTouch = true
	p.CanQuery = true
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
	local props = { Shape = Enum.PartType.Cylinder }
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	props.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	return parte(
		parent,
		name,
		Vector3.new(altura, diametro, diametro),
		pos,
		color,
		material,
		props
	)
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

local function etiquetaSuperficie(part, face, text, textColor, background, textSize)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Etiqueta"
	gui.Face = face
	gui.AlwaysOnTop = false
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
	label.Name = "Texto"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.TextStrokeTransparency = 0.75
	label.TextStrokeColor3 = background:Lerp(rgb(80, 50, 95), 0.35)
	label.Parent = bg
	return gui
end

local WALL = rgb(248, 201, 181)
local WALL_LIGHT = rgb(255, 243, 232)
local PINK = rgb(234, 145, 184)
local ROSE = rgb(241, 135, 172)
local MINT = rgb(124, 199, 173)
local LAVENDER = rgb(169, 143, 229)
local ROOF = rgb(168, 132, 222)
local ROOF_DARK = rgb(140, 108, 194)
local FLOOR = rgb(235, 183, 146)
local CREAM = rgb(255, 244, 228)
local GOLD = rgb(240, 184, 104)

-- Piso y zócalos
local piso = bloque(estructura, "Piso", Vector3.new(21.0, 0.5, 11.6), Vector3.new(10.5, 0.25, 18.0), FLOOR, Enum.Material.SmoothPlastic)
bloque(estructura, "ZocaloFrenteIzq", Vector3.new(8.4, 0.5, 0.14), Vector3.new(4.2, 0.78, 12.13), PINK)
bloque(estructura, "ZocaloFrenteDer", Vector3.new(8.4, 0.5, 0.14), Vector3.new(16.8, 0.78, 12.13), PINK)
bloque(estructura, "ZocaloLadoIzq", Vector3.new(0.14, 0.5, 11.6), Vector3.new(-0.07, 0.78, 18.0), PINK)
bloque(estructura, "ZocaloLadoDer", Vector3.new(0.14, 0.5, 11.6), Vector3.new(21.07, 0.78, 18.0), PINK)
bloque(estructura, "ZocaloFondo", Vector3.new(21.0, 0.5, 0.14), Vector3.new(10.5, 0.78, 23.87), PINK)

-- Paredes exteriores con hueco real de puerta y ventana
bloque(estructura, "ParedIzquierda", Vector3.new(0.6, 10.0, 11.6), Vector3.new(0.3, 5.5, 18.0), WALL)
bloque(estructura, "ParedDerecha", Vector3.new(0.6, 10.0, 11.6), Vector3.new(20.7, 5.5, 18.0), WALL)
bloque(estructura, "ParedFondo", Vector3.new(21.0, 10.0, 0.6), Vector3.new(10.5, 5.5, 23.5), WALL)
bloque(estructura, "ParedFrenteIzq", Vector3.new(8.4, 10.0, 0.6), Vector3.new(4.2, 5.5, 12.5), WALL)
bloque(estructura, "ParedFrenteDerBajoVentana", Vector3.new(8.4, 3.7, 0.6), Vector3.new(16.8, 2.35, 12.5), WALL)
bloque(estructura, "ParedFrenteDerSobreVentana", Vector3.new(8.4, 2.3, 0.6), Vector3.new(16.8, 9.35, 12.5), WALL)
bloque(estructura, "ParedFrenteDerIzqVentana", Vector3.new(2.1, 4.0, 0.6), Vector3.new(13.65, 6.2, 12.5), WALL)
bloque(estructura, "ParedFrenteDerDerVentana", Vector3.new(2.1, 4.0, 0.6), Vector3.new(19.95, 6.2, 12.5), WALL)
bloque(estructura, "DintelPuerta", Vector3.new(4.2, 2.8, 0.6), Vector3.new(10.5, 9.1, 12.5), WALL)

-- Ventana con cristal, marco, rejilla y flores
bloque(estructura, "VentanaCristal", Vector3.new(4.2, 4.0, 0.12), Vector3.new(16.8, 6.2, 12.5), rgb(176, 225, 249), Enum.Material.Glass, { Transparency = 0.35, CastShadow = false })
bloque(estructura, "VentanaMarcoInferior", Vector3.new(4.9, 0.35, 0.5), Vector3.new(16.8, 4.16, 12.24), MINT)
bloque(estructura, "VentanaMarcoSuperior", Vector3.new(4.7, 0.35, 0.42), Vector3.new(16.8, 8.24, 12.24), MINT)
bloque(estructura, "VentanaMarcoIzq", Vector3.new(0.35, 4.2, 0.42), Vector3.new(14.64, 6.2, 12.24), MINT)
bloque(estructura, "VentanaMarcoDer", Vector3.new(0.35, 4.2, 0.42), Vector3.new(18.96, 6.2, 12.24), MINT)
bloque(estructura, "VentanaRejillaV", Vector3.new(0.18, 3.8, 0.30), Vector3.new(16.8, 6.2, 12.23), CREAM)
bloque(estructura, "VentanaRejillaH", Vector3.new(4.2, 0.18, 0.30), Vector3.new(16.8, 6.2, 12.23), CREAM)
bloque(estructura, "JardineraVentana", Vector3.new(4.0, 0.58, 0.72), Vector3.new(16.8, 3.72, 11.99), MINT)
for i, def in ipairs({
	{ x = 15.45, color = rgb(255, 178, 207) },
	{ x = 16.8, color = rgb(255, 221, 142) },
	{ x = 18.15, color = rgb(205, 182, 244) },
}) do
	cilindro(estructura, "TalloFlorVentana_" .. i, 0.52, 0.09, Vector3.new(def.x, 4.16, 11.97), rgb(115, 183, 146), Enum.Material.SmoothPlastic, { CanCollide = false, CanTouch = false, CanQuery = false })
	for j = 1, 5 do
		local angle = math.rad((j - 1) * 72)
		esfera(
			estructura,
			"PetaloVentana_" .. i .. "_" .. j,
			Vector3.new(0.26, 0.20, 0.26),
			Vector3.new(def.x + math.cos(angle) * 0.18, 4.43, 11.97 + math.sin(angle) * 0.18),
			def.color,
			Enum.Material.SmoothPlastic,
			{ CanCollide = false, CanTouch = false, CanQuery = false }
		)
	end
	esfera(estructura, "CentroFlorVentana_" .. i, Vector3.new(0.20, 0.18, 0.20), Vector3.new(def.x, 4.46, 11.97), CREAM, Enum.Material.SmoothPlastic, { CanCollide = false, CanTouch = false, CanQuery = false })
end

-- Marco de puerta, hoja abierta hacia la cocina y pomo
bloque(estructura, "MarcoPuertaIzq", Vector3.new(0.42, 7.45, 0.50), Vector3.new(8.26, 4.20, 12.10), LAVENDER)
bloque(estructura, "MarcoPuertaDer", Vector3.new(0.42, 7.45, 0.50), Vector3.new(12.74, 4.20, 12.10), LAVENDER)
bloque(estructura, "MarcoPuertaArriba", Vector3.new(5.0, 0.42, 0.50), Vector3.new(10.5, 8.02, 12.10), LAVENDER)
local hinge = CFrame.new(12.72, 4.05, 12.08) * CFrame.Angles(0, math.rad(78), 0)
local hoja = parte(estructura, "PuertaHoja", Vector3.new(4.0, 7.0, 0.22), hinge:PointToWorldSpace(Vector3.new(2.0, 0, 0)), ROSE, Enum.Material.SmoothPlastic, { CFrame = hinge * CFrame.new(2.0, 0, 0) })
hoja.CanCollide = false
for i, def in ipairs({
	{ y = 1.25, h = 2.3 },
	{ y = -1.55, h = 2.0 },
}) do
	local panel = parte(
		estructura,
		"PuertaPanel_" .. i,
		Vector3.new(2.6, def.h, 0.07),
		hinge:PointToWorldSpace(Vector3.new(2.0, def.y, -0.15)),
		rgb(255, 194, 212),
		Enum.Material.SmoothPlastic,
		{ CFrame = hinge * CFrame.new(2.0, def.y, -0.15) }
	)
	panel.CanCollide = false
end
local pomo = esfera(estructura, "PuertaPomo", Vector3.new(0.34, 0.34, 0.34), hinge:PointToWorldSpace(Vector3.new(3.42, -0.1, -0.22)), GOLD, Enum.Material.SmoothPlastic, { CFrame = hinge * CFrame.new(3.42, -0.1, -0.22) })
pomo.CanCollide = false

-- Letrero de la casa y felpudo de entrada
local letrero = bloque(estructura, "LetreroCasa", Vector3.new(6.2, 1.3, 0.26), Vector3.new(10.5, 9.0, 12.16), LAVENDER)
etiquetaSuperficie(letrero, Enum.NormalId.Front, "MI MINI CASA", rgb(255, 250, 238), rgb(177, 126, 238), 1)
local felpudo = bloque(estructura, "FelpudoEntrada", Vector3.new(4.4, 0.14, 1.5), Vector3.new(10.5, 0.08, 11.15), MINT, Enum.Material.Fabric)
etiquetaSuperficie(felpudo, Enum.NormalId.Top, "HOGAR", rgb(255, 252, 244), rgb(111, 174, 155), 1)

-- Gabletes laterales escalonados (triángulos suaves con primitivas propias)
local gableBaseY = 10.5
local gableHeight = 3.75
for i = 0, 5 do
	local frac = (i + 0.5) / 6
	local y = gableBaseY + frac * gableHeight
	local largo = math.max(0.9, 11.0 * (1 - frac))
	bloque(estructura, "GableteIzq_" .. i, Vector3.new(0.6, 0.64, largo), Vector3.new(0.3, y, 18.0), WALL)
	bloque(estructura, "GableteDer_" .. i, Vector3.new(0.6, 0.64, largo), Vector3.new(20.7, y, 18.0), WALL)
end

-- Techo a dos aguas con alero, cumbrera redonda y tapajuntas
local eaveZ = 11.95
local eaveY = 10.45
local ridgeZ = 18.0
local ridgeY = 14.25
local run = ridgeZ - eaveZ
local rise = ridgeY - eaveY
local theta = math.atan2(rise, run)
local slopeLen = math.sqrt(run * run + rise * rise) + 0.38
local roofMidY = (eaveY + ridgeY) * 0.5
local roofFront = parte(
	estructura,
	"TechoFrente",
	Vector3.new(21.8, 0.46, slopeLen),
	Vector3.new(10.5, roofMidY, (eaveZ + ridgeZ) * 0.5),
	ROOF,
	Enum.Material.SmoothPlastic,
	{ CFrame = CFrame.new(10.5, roofMidY, (eaveZ + ridgeZ) * 0.5) * CFrame.Angles(-theta, 0, 0) }
)
local roofBack = parte(
	estructura,
	"TechoFondo",
	Vector3.new(21.8, 0.46, slopeLen),
	Vector3.new(10.5, roofMidY, (ridgeZ + (ridgeZ + run)) * 0.5),
	ROOF_DARK,
	Enum.Material.SmoothPlastic,
	{ CFrame = CFrame.new(10.5, roofMidY, ridgeZ + run * 0.5) * CFrame.Angles(theta, 0, 0) }
)
parte(
	estructura,
	"CumbreraRedonda",
	Vector3.new(22.0, 0.86, 0.86),
	Vector3.new(10.5, ridgeY + 0.02, ridgeZ),
	PINK,
	Enum.Material.SmoothPlastic,
	{ Shape = Enum.PartType.Cylinder }
)
bloque(estructura, "AleroFrente", Vector3.new(21.8, 0.24, 0.38), Vector3.new(10.5, eaveY - 0.02, eaveZ), PINK)
bloque(estructura, "AleroFondo", Vector3.new(21.8, 0.24, 0.38), Vector3.new(10.5, eaveY - 0.02, ridgeZ + run), PINK)

-- Lámpara fija de techo para que el interior vacío ya sea habitable y visible
local lamparaFija = cilindro(estructura, "LamparaFija", 0.22, 1.8, Vector3.new(10.5, 10.05, 18.0), rgb(255, 230, 200), Enum.Material.Neon, { CanCollide = false, CanTouch = false, CanQuery = false })
local luz = Instance.new("PointLight")
luz.Name = "LuzInterior"
luz.Color = rgb(255, 230, 204)
luz.Brightness = 0.85
luz.Range = 20
luz.Shadows = false
luz.Parent = lamparaFija

casa.PrimaryPart = piso
casa:SetAttribute("Zona", "cocina")
casa:SetAttribute("Version", 1)
casa:SetAttribute("Ancho", 21.0)
casa:SetAttribute("Fondo", 11.6)
casa:SetAttribute("AlturaPared", 10.0)
casa:SetAttribute("AlturaCumbrera", 14.25)
casa:SetAttribute("PisoY", 0.5)
casa:SetAttribute("PuertaX", 10.5)
casa:SetAttribute("PuertaZ", 12.2)
casa:SetAttribute("PuertaAncho", 4.1)
casa:SetAttribute("PuertaAlto", 7.2)
casa:SetAttribute("EntradaExterior", Vector3.new(10.5, 0.0, 10.8))
casa:SetAttribute("EntradaInterior", Vector3.new(10.5, 0.5, 15.2))
casa:SetAttribute("TotalMuebles", 8)

return string.format("MiniCasa construida: %d partes en Estructura, Colocados=%d", #estructura:GetChildren(), #colocados:GetChildren())
