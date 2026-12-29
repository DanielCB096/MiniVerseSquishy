-- Construye la escena mínima "SquishyMiniatura" usando SOLO primitivas y colores propios.
-- Se ejecuta en Studio (Edit) vía MCP: mcp__roblox__execute_luau.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local Lighting = game:GetService("Lighting")

local function hex(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function addPart(parent, props)
	local part = Instance.new(props.ClassName or "Part")
	part.Anchored = true
	for key, value in pairs(props) do
		if key ~= "ClassName" then
			part[key] = value
		end
	end
	part.Parent = parent
	return part
end

-- Limpieza idempotente de lo creado por este prototipo.
for _, name in ipairs({ "SquishyMiniatura", "Baseplate", "SpawnLocation" }) do
	local old = Workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
if Workspace.Terrain then
	Workspace.Terrain:Clear()
	for _, child in ipairs(Workspace.Terrain:GetChildren()) do
		if child:IsA("PointLight") then
			child:Destroy()
		end
	end
end
local oldData = ReplicatedStorage:FindFirstChild("SquishyMiniatura")
if oldData then
	oldData:Destroy()
end
for _, name in ipairs({ "SquishyPlatform", "Coleccionable" }) do
	local old = ServerScriptService:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
local oldUi = StarterPlayer:FindFirstChild("StarterPlayerScripts") and StarterPlayer.StarterPlayerScripts:FindFirstChild("ContadorUI")
if oldUi then
	oldUi:Destroy()
end

local root = Instance.new("Folder")
root.Name = "SquishyMiniatura"
root.Parent = Workspace

--------------------------------------------------------------------------------
-- MESA DE COCINA GIGANTE (superficie superior en Y = 0)
--------------------------------------------------------------------------------
local TABLE_TOP = 0
local TABLE_WIDTH = 72
local TABLE_DEPTH = 48
local TABLE_THICKNESS = 2.4

local tableModel = Instance.new("Model")
tableModel.Name = "MesaGigante"
tableModel.Parent = root

local tabletop = addPart(tableModel, {
	Name = "TableroMadera",
	Size = Vector3.new(TABLE_WIDTH, TABLE_THICKNESS, TABLE_DEPTH),
	CFrame = CFrame.new(0, TABLE_TOP - TABLE_THICKNESS * 0.5, 0),
	Color = hex(184, 126, 86),
	Material = Enum.Material.WoodPlanks,
	TopSurface = Enum.SurfaceType.Smooth,
	BottomSurface = Enum.SurfaceType.Smooth,
})
tableModel.PrimaryPart = tabletop

for _, x in ipairs({ -30.5, 30.5 }) do
	for _, z in ipairs({ -18.5, 18.5 }) do
		addPart(tableModel, {
			Name = "PataMesa",
			Size = Vector3.new(4.8, 11.6, 4.8),
			CFrame = CFrame.new(x, -TABLE_THICKNESS - 5.8, z),
			Color = hex(151, 97, 65),
			Material = Enum.Material.Wood,
		})
	end
end
for _, z in ipairs({ -21.5, 21.5 }) do
	addPart(tableModel, {
		Name = "FaldonLargo",
		Size = Vector3.new(67, 2.8, 1.8),
		CFrame = CFrame.new(0, -3.5, z),
		Color = hex(165, 109, 73),
		Material = Enum.Material.Wood,
	})
end
for _, x in ipairs({ -33.5, 33.5 }) do
	addPart(tableModel, {
		Name = "FaldonCorto",
		Size = Vector3.new(1.8, 2.8, 40),
		CFrame = CFrame.new(x, -3.5, 0),
		Color = hex(165, 109, 73),
		Material = Enum.Material.Wood,
	})
end

--------------------------------------------------------------------------------
-- TAZA ENORME (cerámica pastel, café y asa; todo con partes)
--------------------------------------------------------------------------------
local mug = Instance.new("Model")
mug.Name = "TazaGigante"
mug.Parent = root

local MUG_X, MUG_Z = 21.0, -14.0
local MUG_HEIGHT = 22
local MUG_DIAMETER = 15
local upright = CFrame.Angles(0, 0, math.rad(90))

local mugBody = addPart(mug, {
	Name = "Cuerpo",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(MUG_HEIGHT, MUG_DIAMETER, MUG_DIAMETER),
	CFrame = CFrame.new(MUG_X, MUG_HEIGHT * 0.5, MUG_Z) * upright,
	Color = hex(255, 216, 210),
	Material = Enum.Material.SmoothPlastic,
	Reflectance = 0.05,
	TopSurface = Enum.SurfaceType.Smooth,
	BottomSurface = Enum.SurfaceType.Smooth,
})
mug.PrimaryPart = mugBody

addPart(mug, {
	Name = "BandaLavanda",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(2.2, MUG_DIAMETER + 0.24, MUG_DIAMETER + 0.24),
	CFrame = CFrame.new(MUG_X, 16.7, MUG_Z) * upright,
	Color = hex(195, 170, 232),
	Material = Enum.Material.SmoothPlastic,
	Reflectance = 0.04,
})
addPart(mug, {
	Name = "Borde",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(1.35, MUG_DIAMETER + 0.36, MUG_DIAMETER + 0.36),
	CFrame = CFrame.new(MUG_X, MUG_HEIGHT - 0.45, MUG_Z) * upright,
	Color = hex(255, 239, 234),
	Material = Enum.Material.SmoothPlastic,
	Reflectance = 0.04,
})
addPart(mug, {
	Name = "Cafe",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(0.12, 13.1, 13.1),
	CFrame = CFrame.new(MUG_X, MUG_HEIGHT + 0.04, MUG_Z) * upright,
	Color = hex(104, 64, 46),
	Material = Enum.Material.SmoothPlastic,
	Reflectance = 0.09,
})
addPart(mug, {
	Name = "EspumaLeche",
	Shape = Enum.PartType.Ball,
	Size = Vector3.new(2.4, 0.09, 2.4),
	CFrame = CFrame.new(MUG_X + 1.5, MUG_HEIGHT + 0.13, MUG_Z - 0.8),
	Color = hex(255, 245, 226),
	Material = Enum.Material.SmoothPlastic,
	CanCollide = false,
})
for i, offset in ipairs({
	Vector3.new(3.8, 0, -2.4),
	Vector3.new(-2.7, 0, 2.5),
	Vector3.new(-0.8, 0, 3.8),
}) do
	addPart(mug, {
		Name = "BurbujaEspuma" .. i,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(0.58, 0.08, 0.58),
		CFrame = CFrame.new(MUG_X + offset.X, MUG_HEIGHT + 0.13, MUG_Z + offset.Z),
		Color = hex(255, 245, 226),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
end

-- Asa en "C" con cilindros gruesos y remates redondeados.
local handleColor = hex(250, 201, 194)
for _, y in ipairs({ 15.6, 7.0 }) do
	addPart(mug, {
		Name = "AsaHorizontal",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(7.2, 1.9, 1.9),
		CFrame = CFrame.new(MUG_X + 10.15, y, MUG_Z),
		Color = handleColor,
		Material = Enum.Material.SmoothPlastic,
	})
end
addPart(mug, {
	Name = "AsaVertical",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(11.1, 1.9, 1.9),
	CFrame = CFrame.new(MUG_X + 12.8, 11.3, MUG_Z) * CFrame.Angles(0, 0, math.rad(-90)),
	Color = handleColor,
	Material = Enum.Material.SmoothPlastic,
})
for _, y in ipairs({ 15.6, 7.0 }) do
	addPart(mug, {
		Name = "RemateAsa",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2.1, 2.1, 2.1),
		CFrame = CFrame.new(MUG_X + 12.8, y, MUG_Z),
		Color = handleColor,
		Material = Enum.Material.SmoothPlastic,
	})
end

--------------------------------------------------------------------------------
-- TRES LIBROS GIGANTES APILADOS
--------------------------------------------------------------------------------
local booksFolder = Instance.new("Folder")
booksFolder.Name = "LibrosGigantes"
booksFolder.Parent = root

local function buildBook(name, center, width, thickness, depth, yawDegrees, coverColor, ribbonColor)
	local model = Instance.new("Model")
	model.Name = name
	local baseCF = CFrame.new(center) * CFrame.Angles(0, math.rad(yawDegrees), 0)

	local bottomCover = addPart(model, {
		Name = "TapaInferior",
		Size = Vector3.new(width, 0.55, depth),
		CFrame = baseCF * CFrame.new(0, -thickness * 0.5 + 0.275, 0),
		Color = coverColor,
		Material = Enum.Material.SmoothPlastic,
	})
	local topCover = addPart(model, {
		Name = "TapaSuperior",
		Size = Vector3.new(width, 0.55, depth),
		CFrame = baseCF * CFrame.new(0, thickness * 0.5 - 0.275, 0),
		Color = coverColor,
		Material = Enum.Material.SmoothPlastic,
	})
	addPart(model, {
		Name = "Lomo",
		Size = Vector3.new(1.2, thickness - 0.16, depth),
		CFrame = baseCF * CFrame.new(-width * 0.5 + 0.6, 0, 0),
		Color = coverColor,
		Material = Enum.Material.SmoothPlastic,
	})
	addPart(model, {
		Name = "Paginas",
		Size = Vector3.new(width - 2.2, thickness - 1.1, depth - 1.45),
		CFrame = baseCF * CFrame.new(0.65, 0, 0),
		Color = hex(250, 242, 222),
		Material = Enum.Material.SmoothPlastic,
	})
	addPart(model, {
		Name = "Liston",
		Size = Vector3.new(width * 0.075, 0.08, depth * 0.62),
		CFrame = baseCF * CFrame.new(width * 0.24, thickness * 0.5 + 0.015, depth * 0.08),
		Color = ribbonColor,
		Material = Enum.Material.Fabric,
		CanCollide = false,
	})
	addPart(model, {
		Name = "DetalleLomo",
		Size = Vector3.new(1.25, thickness * 0.2, depth * 0.66),
		CFrame = baseCF * CFrame.new(-width * 0.5 + 0.6, 0, 0),
		Color = ribbonColor,
		Material = Enum.Material.SmoothPlastic,
	})
	model.PrimaryPart = topCover
	model.Parent = booksFolder
	return model
end

buildBook("Libro_01_Menta", Vector3.new(-21.0, 2.0, -12.9), 25.5, 4.0, 18.0, 10, hex(115, 176, 170), hex(255, 224, 165))
buildBook("Libro_02_Rosa", Vector3.new(-20.7, 5.6, -12.7), 23.5, 3.2, 16.5, -7, hex(222, 140, 162), hex(255, 234, 205))
buildBook("Libro_03_Mostaza", Vector3.new(-20.4, 9.0, -12.5), 21.5, 3.6, 15.0, 17, hex(235, 187, 103), hex(143, 107, 181))

--------------------------------------------------------------------------------
-- PUNTO DE APARICIÓN: el jugador nace sobre la mesa, mirando hacia los cojines.
--------------------------------------------------------------------------------
local spawn = Instance.new("SpawnLocation")
spawn.Name = "InicioMiniatura"
spawn.Size = Vector3.new(4.6, 0.4, 4.6)
spawn.CFrame = CFrame.lookAt(Vector3.new(-24, 0.2, 9), Vector3.new(-14, 0.2, 6))
spawn.Anchored = true
spawn.CanCollide = true
spawn.Color = hex(255, 207, 220)
spawn.Material = Enum.Material.Fabric
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.BottomSurface = Enum.SurfaceType.Smooth
spawn.Neutral = true
spawn.Duration = 0
spawn.Enabled = true
spawn.Parent = root

--------------------------------------------------------------------------------
-- CINCO COJINES SQUISHY PASTEL
--------------------------------------------------------------------------------
local squishysFolder = Instance.new("Folder")
squishysFolder.Name = "Squishys"
squishysFolder.Parent = root

local REST_HEIGHT = 1.1
local platformDefs = {
	{ name = "SquishyRosa", x = -14.0, z = 6.0, diameter = 5.6, color = hex(255, 174, 203) },
	{ name = "SquishyMenta", x = -8.3, z = 4.5, diameter = 5.2, color = hex(164, 231, 205) },
	{ name = "SquishyLavanda", x = -2.6, z = 1.8, diameter = 5.6, color = hex(207, 183, 244) },
	{ name = "SquishyLimon", x = 3.2, z = 0.6, diameter = 5.2, color = hex(255, 229, 158) },
	{ name = "SquishyDurazno", x = 9.0, z = -2.4, diameter = 5.6, color = hex(255, 194, 163) },
}

for _, def in ipairs(platformDefs) do
	local model = Instance.new("Model")
	model.Name = def.name
	local centerY = TABLE_TOP + REST_HEIGHT * 0.5
	local base = addPart(model, {
		Name = "Base",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(REST_HEIGHT, def.diameter, def.diameter),
		CFrame = CFrame.new(def.x, centerY, def.z) * upright,
		Color = def.color,
		Material = Enum.Material.Rubber,
		Reflectance = 0.04,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
		CanCollide = true,
	})
	model.PrimaryPart = base
	model:SetAttribute("RestHeight", REST_HEIGHT)
	model:SetAttribute("RestDiameter", def.diameter)
	model:SetAttribute("CenterX", def.x)
	model:SetAttribute("CenterY", centerY)
	model:SetAttribute("CenterZ", def.z)
	model:SetAttribute("SquashY", 0.38)
	model:SetAttribute("BulgeXZ", 1.16)
	model:SetAttribute("DipExtra", 0.18)
	model:SetAttribute("StiffnessY", 180)
	model:SetAttribute("DampingY", 13.5)
	model:SetAttribute("StiffnessXZ", 160)
	model:SetAttribute("DampingXZ", 13)
	model.Parent = squishysFolder
end

--------------------------------------------------------------------------------
-- TRES SQUISHYS MINIATURA COLECCIONABLES (gatitos blandos hechos con esferas)
--------------------------------------------------------------------------------
local collectiblesFolder = Instance.new("Folder")
collectiblesFolder.Name = "Coleccionables"
collectiblesFolder.Parent = root

local function addBall(parent, baseCF, name, offset, size, color, material, canCollide)
	return addPart(parent, {
		Name = name,
		Shape = Enum.PartType.Ball,
		Size = size,
		CFrame = baseCF * CFrame.new(offset),
		Color = color,
		Material = material or Enum.Material.Rubber,
		CanCollide = canCollide == true,
		CanTouch = false,
		Reflectance = 0.03,
	})
end

local function buildCollectible(name, index, x, y, z, color)
	local model = Instance.new("Model")
	model.Name = name
	local baseCF = CFrame.new(x, y, z)
	local body = addBall(model, baseCF, "Cuerpo", Vector3.new(0, 0, 0), Vector3.new(2.2, 1.85, 2.0), color, Enum.Material.Rubber)

	for side, label in ipairs({ "Izquierda", "Derecha" }) do
		local sign = side == 1 and -1 or 1
		addBall(model, baseCF, "Oreja" .. label, Vector3.new(0.66 * sign, 0.78, 0.06), Vector3.new(0.78, 0.78, 0.62), color, Enum.Material.Rubber)
		addBall(model, baseCF, "Ojo" .. label, Vector3.new(0.45 * sign, 0.12, -0.94), Vector3.new(0.23, 0.29, 0.15), hex(55, 38, 63), Enum.Material.SmoothPlastic)
		addBall(model, baseCF, "BrilloOjo" .. label, Vector3.new(0.42 * sign, 0.19, -1.015), Vector3.new(0.075, 0.075, 0.06), hex(255, 255, 255), Enum.Material.Neon)
		addBall(model, baseCF, "Mejilla" .. label, Vector3.new(0.69 * sign, -0.16, -0.78), Vector3.new(0.32, 0.16, 0.11), hex(255, 137, 178), Enum.Material.SmoothPlastic)
	end

	local glow = Instance.new("PointLight")
	glow.Name = "BrilloPastel"
	glow.Color = color
	glow.Brightness = 1.6
	glow.Range = 9
	glow.Shadows = false
	glow.Parent = body

	model.PrimaryPart = body
	model.WorldPivot = baseCF
	model:SetAttribute("PosicionBase", Vector3.new(x, y, z))
	model:SetAttribute("Indice", index)
	model:SetAttribute("Fase", index * 2.1)
	model:SetAttribute("AmplitudBob", 0.28)
	model:SetAttribute("VelocidadBob", 2.1)
	model:SetAttribute("VelocidadGiro", 42)
	model:SetAttribute("Recolectado", false)
	model.Parent = collectiblesFolder
end

local collectibleTop = TABLE_TOP + REST_HEIGHT + 4.4
buildCollectible("MiniSquishy_01_Cielo", 1, -8.3, collectibleTop + 0.05, 4.5, hex(142, 211, 250))
buildCollectible("MiniSquishy_02_Chicle", 2, -2.6, collectibleTop - 0.10, 1.8, hex(255, 155, 200))
buildCollectible("MiniSquishy_03_Mantequilla", 3, 9.0, collectibleTop + 0.10, -2.4, hex(255, 220, 120))

--------------------------------------------------------------------------------
-- DATOS COMPARTIDOS PARA EL HUD (sin guardado)
--------------------------------------------------------------------------------
local data = Instance.new("Folder")
data.Name = "SquishyMiniatura"
data.Parent = ReplicatedStorage
local counter = Instance.new("IntValue")
counter.Name = "Contador"
counter.Value = 0
counter.Parent = data
local total = Instance.new("IntValue")
total.Name = "Total"
total.Value = 3
total.Parent = data

--------------------------------------------------------------------------------
-- AJUSTES DE JUGADOR, CÁMARA E ILUMINACIÓN
--------------------------------------------------------------------------------
StarterPlayer.CharacterUseJumpPower = true
StarterPlayer.CharacterJumpPower = 46
StarterPlayer.CharacterWalkSpeed = 16
StarterPlayer.CameraMinZoomDistance = 8
StarterPlayer.CameraMaxZoomDistance = 18

Lighting.ClockTime = 13.4
Lighting.GeographicLatitude = 25
Lighting.Brightness = 2.3
Lighting.Ambient = hex(125, 111, 138)
Lighting.OutdoorAmbient = hex(168, 155, 180)
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.35
Lighting.GlobalShadows = true

for _, name in ipairs({ "AtmosferaPastel", "BrilloSuave", "ColorPastel" }) do
	local old = Lighting:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
local atmosphere = Instance.new("Atmosphere")
atmosphere.Name = "AtmosferaPastel"
atmosphere.Density = 0.18
atmosphere.Haze = 0.85
atmosphere.Glare = 0.05
atmosphere.Color = hex(255, 230, 240)
atmosphere.Decay = hex(170, 208, 228)
atmosphere.Offset = 0.1
atmosphere.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "BrilloSuave"
bloom.Intensity = 0.28
bloom.Size = 18
bloom.Threshold = 1.05
bloom.Parent = Lighting

local color = Instance.new("ColorCorrectionEffect")
color.Name = "ColorPastel"
color.Brightness = 0.015
color.Contrast = 0.025
color.Saturation = 0.08
color.TintColor = hex(255, 251, 252)
color.Parent = Lighting

return string.format("Escena creada: mesa %.0fx%.0f, 5 squishys, 3 coleccionables.", TABLE_WIDTH, TABLE_DEPTH)
