-- Construye las extensiones de la prueba 2 sobre la escena existente:
-- galletas flotantes para llegar a la taza, marcapaginas de acceso a libros,
-- vitrina personal de 3 estantes y contenedores de datos/eventos.
-- NO toca mesa, taza, libros, cojines ni el script SquishyPlatform.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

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

-- Limpieza idempotente solo de extensiones de la prueba 2 y del sistema anterior.
for _, name in ipairs({ "PasarelaGalletas", "AyudaLibros", "VitrinaPersonal" }) do
	destroyIfExists(root, name)
end
destroyIfExists(root, "Coleccionables")
destroyIfExists(ServerScriptService, "Coleccionable")
destroyIfExists(StarterPlayer.StarterPlayerScripts, "ContadorUI")
destroyIfExists(ReplicatedStorage, "SquishyMiniatura")
destroyIfExists(ServerStorage, "SquishyMiniaturaPlantillas")
destroyIfExists(ServerStorage, "SquishyEventos")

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

--------------------------------------------------------------------------------
-- MARCAPAGINAS: pequena ayuda visual/fisica para subir a los libros.
--------------------------------------------------------------------------------
local ayuda = Instance.new("Model")
ayuda.Name = "AyudaLibros"
ayuda.Parent = root
local bookmark = addPart(ayuda, {
	Name = "MarcapaginasDorado",
	Size = Vector3.new(4.4, 0.5, 5.6),
	CFrame = CFrame.new(-12.2, 3.75, -2.6),
	Color = rgb(255, 222, 155),
	Material = Enum.Material.SmoothPlastic,
	Reflectance = 0.03,
	TopSurface = Enum.SurfaceType.Smooth,
	BottomSurface = Enum.SurfaceType.Smooth,
})
ayuda.PrimaryPart = bookmark
addPart(ayuda, {
	Name = "ListonDecorativo",
	Size = Vector3.new(0.52, 0.06, 5.1),
	CFrame = CFrame.new(-12.2, 4.02, -2.6),
	Color = rgb(255, 177, 150),
	Material = Enum.Material.Fabric,
	CanCollide = false,
})

--------------------------------------------------------------------------------
-- SEIS GALLETAS FLOTANTES: ruta de salto desde el ultimo cojin hasta la taza.
--------------------------------------------------------------------------------
local cookies = Instance.new("Folder")
cookies.Name = "PasarelaGalletas"
cookies.Parent = root

local cookieDefs = {
	{ name = "GalletaNube_01_Fresa", x = 14.6, z = 0.0, top = 4.4, radius = 2.3, color = rgb(255, 191, 209), chip = rgb(226, 131, 160) },
	{ name = "GalletaNube_02_Vainilla", x = 18.2, z = 1.6, top = 7.4, radius = 2.0, color = rgb(255, 232, 176), chip = rgb(224, 163, 103) },
	{ name = "GalletaNube_03_Menta", x = 15.8, z = -2.2, top = 10.3, radius = 2.0, color = rgb(168, 233, 203), chip = rgb(98, 172, 140) },
	{ name = "GalletaNube_04_Lavanda", x = 13.5, z = -6.0, top = 13.2, radius = 1.9, color = rgb(214, 194, 246), chip = rgb(158, 128, 210) },
	{ name = "GalletaNube_05_Durazno", x = 12.3, z = -10.7, top = 16.1, radius = 1.8, color = rgb(255, 199, 170), chip = rgb(224, 134, 108) },
	{ name = "GalletaNube_06_Cielo", x = 11.2, z = -13.8, top = 19.0, radius = 1.8, color = rgb(174, 222, 250), chip = rgb(106, 167, 216) },
}

for index, def in ipairs(cookieDefs) do
	local model = Instance.new("Model")
	model.Name = def.name
	local thickness = 0.85
	local base = addPart(model, {
		Name = "Galleta",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(thickness, def.radius * 2, def.radius * 2),
		CFrame = CFrame.new(def.x, def.top - thickness * 0.5, def.z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = def.color,
		Material = Enum.Material.Rubber,
		Reflectance = 0.03,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
		CanCollide = false,
		Transparency = 0.62,
	})
	model.PrimaryPart = base
	for chipIndex, angleDeg in ipairs({ 35, 125, 215, 305 }) do
		local angle = math.rad(angleDeg + index * 11)
		local rho = def.radius * 0.58
		addPart(model, {
			Name = "ChispaChocolate_" .. chipIndex,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(0.38, 0.18, 0.38),
			CFrame = CFrame.new(def.x + math.cos(angle) * rho, def.top + 0.035, def.z + math.sin(angle) * rho),
			Color = def.chip,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			Transparency = 0.72,
		})
	end
	model:SetAttribute("AlturaSuperior", def.top)
	model:SetAttribute("Radio", def.radius)
	model:SetAttribute("IndiceRuta", index)
	model.Parent = cookies
end

--------------------------------------------------------------------------------
-- VITRINA PERSONAL DE TRES ESTANTES
--------------------------------------------------------------------------------
local vitrina = Instance.new("Model")
vitrina.Name = "VitrinaPersonal"
vitrina.Parent = root
local caseCF = CFrame.new(25, 0, 8.5) * CFrame.Angles(0, math.rad(90), 0)
vitrina.WorldPivot = caseCF

local function vpart(name, size, localCF, color, material, opts)
	local props = {
		Name = name,
		Size = size,
		CFrame = caseCF * localCF,
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
	}
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	return addPart(vitrina, props)
end

local zocalo = vpart("Zocalo", Vector3.new(20.8, 1.1, 5.8), CFrame.new(0, 0.55, 0), rgb(246, 183, 205), Enum.Material.SmoothPlastic)
vitrina.PrimaryPart = zocalo

for _, side in ipairs({ -1, 1 }) do
	vpart("PosteLateral", Vector3.new(0.8, 10.0, 5.2), CFrame.new(9.9 * side, 6.1, 0), rgb(197, 174, 233), Enum.Material.SmoothPlastic)
	vpart("RemateTecho", Vector3.new(0.78, 0.78, 0.78), CFrame.new(10.0 * side, 12.48, -1.4), rgb(255, 191, 210), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball, CanCollide = false })
end

vpart("Respaldo", Vector3.new(19.0, 9.6, 0.3), CFrame.new(0, 6.1, 2.45), rgb(255, 238, 232), Enum.Material.SmoothPlastic)
vpart("Estante_Inferior", Vector3.new(19.2, 0.35, 4.9), CFrame.new(0, 1.375, 0), rgb(255, 247, 235), Enum.Material.SmoothPlastic)
vpart("Estante_Medio", Vector3.new(19.2, 0.35, 4.9), CFrame.new(0, 4.575, 0), rgb(255, 247, 235), Enum.Material.SmoothPlastic)
vpart("Estante_Superior", Vector3.new(19.2, 0.35, 4.9), CFrame.new(0, 7.775, 0), rgb(255, 247, 235), Enum.Material.SmoothPlastic)
vpart("MolduraDorada", Vector3.new(21.0, 0.24, 5.9), CFrame.new(0, 11.0, 0), rgb(255, 218, 142), Enum.Material.SmoothPlastic)
local roof = vpart("TechoVitrina", Vector3.new(21.2, 1.0, 6.0), CFrame.new(0, 11.6, 0), rgb(190, 175, 236), Enum.Material.SmoothPlastic)

vpart("CristalFrontal", Vector3.new(19.05, 9.5, 0.12), CFrame.new(0, 6.125, -2.55), rgb(215, 239, 250), Enum.Material.Glass, { Transparency = 0.8, Reflectance = 0.025, CastShadow = false, CanCollide = true })
for _, side in ipairs({ -1, 1 }) do
	vpart("CristalLateral", Vector3.new(0.12, 9.5, 4.8), CFrame.new(9.48 * side, 6.125, -0.02), rgb(215, 239, 250), Enum.Material.Glass, { Transparency = 0.76, Reflectance = 0.02, CastShadow = false, CanCollide = true })
end
vpart("MarcoCentral", Vector3.new(0.22, 9.5, 0.18), CFrame.new(0, 6.125, -2.64), rgb(255, 218, 142), Enum.Material.SmoothPlastic)
for _, side in ipairs({ -1, 1 }) do
	vpart("Tirador", Vector3.new(0.3, 1.0, 0.3), CFrame.new(0.55 * side, 5.9, -2.76), rgb(255, 199, 88), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball, CanCollide = false, CanTouch = false })
end

local roofLight = Instance.new("PointLight")
roofLight.Name = "LuzInterior"
roofLight.Color = rgb(255, 236, 205)
roofLight.Brightness = 0.16
roofLight.Range = 12
roofLight.Shadows = false
roofLight.Parent = roof

local function makeSurfaceText(part, text, textColor, background, textScaled)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Texto"
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 80
	surface.LightInfluence = 0
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Name = "Etiqueta"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = background
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = text
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = textScaled ~= false
	label.TextColor3 = textColor
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = surface
	return surface
end

local letrero = vpart("LetreroVitrina", Vector3.new(12.2, 1.15, 0.38), CFrame.new(0, 12.72, -1.35), rgb(255, 222, 146), Enum.Material.SmoothPlastic, { CanCollide = false })
makeSurfaceText(letrero, "VITRINA · SQUISHYMINIATURA", rgb(112, 79, 139), rgb(255, 222, 146), true)

local rarityPlaques = {
	{ x = -6.9, text = "COMÚN +1/min", color = rgb(152, 225, 198), textColor = rgb(53, 107, 91) },
	{ x = -2.3, text = "RARO +5/min", color = rgb(158, 211, 247), textColor = rgb(45, 90, 131) },
	{ x = 2.3, text = "ÉPICO +20/min", color = rgb(210, 183, 248), textColor = rgb(89, 52, 134) },
	{ x = 6.9, text = "LEGEND +100/min", color = rgb(255, 220, 147), textColor = rgb(128, 82, 29) },
}
for index, info in ipairs(rarityPlaques) do
	local plaque = vpart("PlacaRareza_" .. index, Vector3.new(4.4, 0.62, 0.09), CFrame.new(info.x, 0.55, -2.92), info.color, Enum.Material.SmoothPlastic, { CanCollide = false })
	makeSurfaceText(plaque, info.text, info.textColor, info.color, true)
end

local exhibidos = Instance.new("Folder")
exhibidos.Name = "Exhibidos"
exhibidos.Parent = vitrina

vitrina:SetAttribute("AnchoUtil", 19.0)
vitrina:SetAttribute("FondoUtil", 4.8)
vitrina:SetAttribute("Yaw", 90)

--------------------------------------------------------------------------------
-- DATOS Y EVENTOS (sin confianza en el cliente)
--------------------------------------------------------------------------------
local data = Instance.new("Folder")
data.Name = "SquishyMiniatura"
data.Parent = ReplicatedStorage
for _, eventName in ipairs({ "EstadoHUD", "AvisoRecogida", "Comprar", "ResultadoCompra", "ReclamarReto", "AvisoReto" }) do
	local remote = Instance.new("RemoteEvent")
	remote.Name = eventName
	remote.Parent = data
end

local eventos = Instance.new("Folder")
eventos.Name = "SquishyEventos"
eventos.Parent = ServerStorage
local perfilEvent = Instance.new("BindableEvent")
perfilEvent.Name = "PerfilActualizado"
perfilEvent.Parent = eventos
local cojinEvent = Instance.new("BindableEvent")
cojinEvent.Name = "CojinPisado"
cojinEvent.Parent = eventos

return string.format("Entorno prueba 2: %d galletas, vitrina y eventos listos.", #cookieDefs)
