-- HUD
-- Interfaz de la prueba 2. El cliente SOLO dibuja lo que llega por RemoteEvent
-- desde Coleccion (servidor). No calcula premios ni envia peticiones de monedas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local estadoHUD = dataFolder:WaitForChild("EstadoHUD") :: RemoteEvent
local avisoRecogida = dataFolder:WaitForChild("AvisoRecogida") :: RemoteEvent

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 20
screenGui.Parent = playerGui

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local INK = rgb(108, 78, 127)
local INK_SOFT = rgb(131, 107, 148)
local PINK = rgb(238, 112, 168)
local GOLD = rgb(168, 106, 23)
local WHITE = rgb(255, 255, 255)
local RARITY_UPPER = {
	Comun = "COMÚN",
	Raro = "RARO",
	Epico = "ÉPICO",
	Legendario = "LEGENDARIO",
}

local function formatNumber(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local formatted = s
	local k
	repeat
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return formatted
end

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency or 0
	stroke.Parent = parent
	return stroke
end

local function label(parent, props)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.BorderSizePixel = 0
	item.Font = Enum.Font.GothamMedium
	item.RichText = false
	for key, value in pairs(props) do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function frame(parent, name, position, size, color, transparency, zIndex)
	local item = Instance.new("Frame")
	item.Name = name
	item.AnchorPoint = Vector2.new(0, 0)
	item.Position = position
	item.Size = size
	item.BackgroundColor3 = color
	item.BackgroundTransparency = transparency or 0
	item.BorderSizePixel = 0
	item.ZIndex = zIndex or 1
	item.Parent = parent
	return item
end

--------------------------------------------------------------------------------
-- PANEL PRINCIPAL: coleccion, monedas y tasa por minuto
--------------------------------------------------------------------------------
local mainShadow = frame(screenGui, "SombraHUD", UDim2.fromOffset(22, 24), UDim2.fromOffset(362, 166), rgb(111, 81, 139), 0.88, 0)
addCorner(mainShadow, 30)

local main = frame(screenGui, "PanelHUD", UDim2.fromOffset(18, 18), UDim2.fromOffset(362, 166), rgb(255, 248, 252), 0.04, 2)
addCorner(main, 30)
addStroke(main, rgb(255, 172, 205), 2.5, 0.08)

local icon = frame(main, "IconoSquishy", UDim2.fromOffset(22, 22), UDim2.fromOffset(54, 48), rgb(164, 231, 205), 0, 3)
addCorner(icon, 999)
addStroke(icon, rgb(107, 192, 162), 2, 0)

local shine = frame(icon, "Brillo", UDim2.fromOffset(12, 8), UDim2.fromOffset(15, 7), WHITE, 0.2, 4)
addCorner(shine, 999)
for index, offset in ipairs({ 15, 34 }) do
	local eye = frame(icon, "Ojo" .. index, UDim2.fromOffset(offset, 23), UDim2.fromOffset(5, 8), rgb(83, 61, 99), 0, 4)
	addCorner(eye, 999)
end

label(main, {
	Name = "Marca",
	Position = UDim2.fromOffset(88, 17),
	Size = UDim2.new(1, -110, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "MINIVERSE SQUISHY",
	TextSize = 15,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

label(main, {
	Name = "EtiquetaColeccion",
	Position = UDim2.fromOffset(90, 40),
	Size = UDim2.fromOffset(150, 16),
	Text = "COLECCIÓN",
	TextSize = 12,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local collectionLabel = label(main, {
	Name = "ContadorColeccion",
	Position = UDim2.fromOffset(87, 54),
	Size = UDim2.fromOffset(190, 46),
	Font = Enum.Font.GothamBlack,
	Text = "0 / 20",
	TextSize = 35,
	TextColor3 = PINK,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
})

local divider = frame(main, "Separador", UDim2.fromOffset(24, 103), UDim2.new(1, -48, 0, 1), rgb(247, 203, 222), 0.35, 3)

local coin = frame(main, "Moneda", UDim2.fromOffset(25, 118), UDim2.fromOffset(25, 25), rgb(255, 210, 112), 0, 3)
addCorner(coin, 999)
addStroke(coin, rgb(219, 152, 53), 2, 0)
local coinShine = frame(coin, "BrilloMoneda", UDim2.fromOffset(5, 4), UDim2.fromOffset(8, 6), rgb(255, 247, 213), 0.1, 4)
addCorner(coinShine, 999)

local coinsLabel = label(main, {
	Name = "Monedas",
	Position = UDim2.fromOffset(57, 108),
	Size = UDim2.fromOffset(190, 42),
	Font = Enum.Font.GothamBlack,
	Text = "0 monedas",
	TextSize = 24,
	TextColor3 = GOLD,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
})

local ratePill = frame(main, "Tasa", UDim2.fromOffset(267, 114), UDim2.fromOffset(76, 31), rgb(205, 244, 230), 0.08, 3)
addCorner(ratePill, 16)
addStroke(ratePill, rgb(133, 212, 186), 1.5, 0.1)
local rateLabel = label(ratePill, {
	Name = "IngresoPorMinuto",
	Size = UDim2.fromScale(1, 1),
	Font = Enum.Font.GothamBold,
	Text = "+0/min",
	TextSize = 15,
	TextColor3 = rgb(53, 124, 104),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 4,
})

local saveLabel = label(screenGui, {
	Name = "EstadoGuardado",
	Position = UDim2.fromOffset(26, 188),
	Size = UDim2.fromOffset(360, 19),
	Font = Enum.Font.GothamBold,
	Text = "● Cargando perfil…",
	TextSize = 12,
	TextColor3 = rgb(112, 93, 130),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTransparency = 0,
	ZIndex = 3,
})

--------------------------------------------------------------------------------
-- PANEL DE PENDIENTES POR RAREZA
--------------------------------------------------------------------------------
local missingShadow = frame(screenGui, "SombraPendientes", UDim2.fromOffset(22, 217), UDim2.fromOffset(362, 292), rgb(111, 81, 139), 0.9, 0)
addCorner(missingShadow, 25)
local missingPanel = frame(screenGui, "PanelPendientes", UDim2.fromOffset(18, 212), UDim2.fromOffset(362, 292), rgb(255, 250, 252), 0.07, 2)
addCorner(missingPanel, 25)
addStroke(missingPanel, rgb(196, 181, 236), 2, 0.1)

label(missingPanel, {
	Name = "Titulo",
	Position = UDim2.fromOffset(20, 12),
	Size = UDim2.new(1, -40, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "FALTAN POR RAREZA",
	TextSize = 13,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local missingRows = {}
local rowHeaderY = { 41, 126, 186, 246 }
local rowNamesY = { 58, 143, 203, 263 }
local rowNamesHeight = { 62, 38, 36, 22 }

for index, rarezaKey in ipairs(Catalogo.OrdenRarezas) do
	local meta = Catalogo.Rarezas[rarezaKey]
	local accent = meta.color
	local dot = frame(missingPanel, "Punto" .. rarezaKey, UDim2.fromOffset(21, rowHeaderY[index] + 3), UDim2.fromOffset(11, 11), accent, 0, 3)
	addCorner(dot, 999)
	local header = label(missingPanel, {
		Name = "Faltan" .. rarezaKey,
		Position = UDim2.fromOffset(40, rowHeaderY[index]),
		Size = UDim2.new(1, -58, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = meta.nombre .. " · faltan " .. tostring(meta.total),
		TextSize = 13,
		TextColor3 = accent:Lerp(rgb(44, 28, 61), 0.38),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	})
	local names = label(missingPanel, {
		Name = "Nombres" .. rarezaKey,
		Position = UDim2.fromOffset(40, rowNamesY[index]),
		Size = UDim2.new(1, -58, 0, rowNamesHeight[index]),
		Text = "Cargando…",
		TextSize = 12,
		TextColor3 = INK_SOFT,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 3,
	})
	missingRows[rarezaKey] = { header = header, names = names, meta = meta }
end

--------------------------------------------------------------------------------
-- AVISO TEMPORAL DE RECOGIDA
--------------------------------------------------------------------------------
local popup = frame(screenGui, "AvisoRecogida", UDim2.fromScale(0.6, 0.035), UDim2.fromOffset(378, 92), rgb(255, 251, 253), 0.03, 30)
popup.AnchorPoint = Vector2.new(0.5, 0)
popup.Visible = false
addCorner(popup, 26)
local popupStroke = addStroke(popup, rgb(177, 126, 238), 3.2, 0)

local popupKicker = label(popup, {
	Name = "Kicker",
	Position = UDim2.fromOffset(0, 8),
	Size = UDim2.new(1, 0, 0, 16),
	Font = Enum.Font.GothamBold,
	Text = "¡NUEVO SQUISHY!",
	TextSize = 12,
	TextColor3 = rgb(150, 105, 181),
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 31,
})
local popupName = label(popup, {
	Name = "Nombre",
	Position = UDim2.fromOffset(0, 24),
	Size = UDim2.new(1, 0, 0, 36),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextSize = 28,
	TextColor3 = rgb(86, 53, 122),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 31,
})
local popupRarity = label(popup, {
	Name = "Rareza",
	Position = UDim2.fromOffset(0, 63),
	Size = UDim2.new(1, 0, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextSize = 14,
	TextColor3 = rgb(177, 126, 238),
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 31,
})

local popupToken = 0
local function mostrarAviso(payload)
	if type(payload) ~= "table" then
		return
	end
	local meta = Catalogo.Rarezas[payload.rareza]
	if not meta then
		return
	end
	popupToken += 1
	local token = popupToken
	local accent = meta.color
	popupStroke.Color = accent
	popup.BackgroundColor3 = rgb(255, 255, 255):Lerp(accent, 0.08)
	popupKicker.TextColor3 = accent:Lerp(rgb(66, 40, 85), 0.35)
	popupName.Text = tostring(payload.nombre or "")
	popupName.TextColor3 = accent:Lerp(rgb(59, 38, 80), 0.62)
	popupRarity.TextColor3 = accent:Lerp(rgb(48, 32, 66), 0.28)
	popupRarity.Text = (RARITY_UPPER[payload.rareza] or meta.nombre) .. "  ·  +" .. tostring(meta.ingresoPorMinuto) .. " monedas/min"
	popup.Visible = true
	popup.Size = UDim2.fromOffset(348, 84)
	TweenService:Create(popup, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(378, 92),
	}):Play()
	task.delay(5.6, function()
		if popupToken == token then
			popup.Visible = false
		end
	end)
end

--------------------------------------------------------------------------------
-- ESTADO AUTORITATIVO RECIBIDO DEL SERVIDOR
--------------------------------------------------------------------------------
local lastCoins = nil
local coinTween = nil

local function aplicarEstado(estado)
	if type(estado) ~= "table" then
		return
	end
	local guardado = estado.guardado or {}
	if estado.error then
		saveLabel.Text = "● " .. tostring(estado.error)
		saveLabel.TextColor3 = rgb(205, 82, 102)
		return
	end
	if not estado.perfilListo then
		return
	end

	collectionLabel.Text = tostring(estado.coleccion or 0) .. " / " .. tostring(estado.total or Catalogo.Total)
	coinsLabel.Text = formatNumber(estado.monedas) .. " monedas"
	rateLabel.Text = "+" .. tostring(estado.ingresoPorMinuto or 0) .. "/min"

	local pendientes = estado.pendientes or {}
	for _, rarezaKey in ipairs(Catalogo.OrdenRarezas) do
		local row = missingRows[rarezaKey]
		local faltan = pendientes[rarezaKey] or {}
		local meta = row.meta
		local count = #faltan
		if count == 0 then
			row.header.Text = meta.nombre .. " · completo"
			row.names.Text = "¡Rareza completada!"
		else
			row.header.Text = meta.nombre .. " · faltan " .. tostring(count)
			row.names.Text = table.concat(faltan, ", ")
		end
	end

	if guardado.modo == "Memoria" then
		saveLabel.Text = "● Guardado: simulación de sesión (sin DataStore)"
		saveLabel.TextColor3 = rgb(154, 102, 28)
	elseif guardado.modo == "DataStore" and guardado.estado == "listo" then
		saveLabel.Text = "● Guardado: DataStore activo"
		saveLabel.TextColor3 = rgb(50, 133, 108)
	else
		saveLabel.Text = "● Guardado no disponible"
		saveLabel.TextColor3 = rgb(205, 82, 102)
	end

	if lastCoins ~= nil and (estado.monedas or 0) > lastCoins then
		if coinTween then
			coinTween:Cancel()
		end
		coinsLabel.TextColor3 = rgb(53, 153, 126)
		coinTween = TweenService:Create(coinsLabel, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			TextColor3 = GOLD,
		})
		coinTween:Play()
		coin.Size = UDim2.fromOffset(30, 30)
		TweenService:Create(coin, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(25, 25),
		}):Play()
	end
	lastCoins = estado.monedas or 0
end

estadoHUD.OnClientEvent:Connect(aplicarEstado)
avisoRecogida.OnClientEvent:Connect(mostrarAviso)
