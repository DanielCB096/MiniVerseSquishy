-- HUD
-- Interfaz de la prueba 3. El cliente solo dibuja snapshots del servidor y
-- envía solicitudes de compra/reclamo por ID o sin datos; nunca precios, montos
-- de monedas ni progreso de reto. Toda concesión se valida en el servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local TiendaCatalogo = require(ReplicatedStorage:WaitForChild("TiendaCatalogo"))
local CasaCatalogo = require(ReplicatedStorage:WaitForChild("CasaCatalogo"))
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local estadoHUD = dataFolder:WaitForChild("EstadoHUD") :: RemoteEvent
local avisoRecogida = dataFolder:WaitForChild("AvisoRecogida") :: RemoteEvent
local comprarRemoto = dataFolder:WaitForChild("Comprar") :: RemoteEvent
local resultadoCompra = dataFolder:WaitForChild("ResultadoCompra") :: RemoteEvent
local reclamarRetoRemoto = dataFolder:WaitForChild("ReclamarReto") :: RemoteEvent
local avisoReto = dataFolder:WaitForChild("AvisoReto") :: RemoteEvent
local comprarMuebleRemoto = dataFolder:WaitForChild("ComprarMueble") :: RemoteEvent
local resultadoMueble = dataFolder:WaitForChild("ResultadoMueble") :: RemoteEvent
local resultadoCampo = dataFolder:WaitForChild("ResultadoCampo") :: RemoteEvent
local resultadoEscuela = dataFolder:WaitForChild("ResultadoEscuela") :: RemoteEvent
local preguntaEscuela = dataFolder:WaitForChild("PreguntaEscuela") :: RemoteEvent
local accionEscuela = dataFolder:WaitForChild("AccionEscuela") :: RemoteEvent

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
	Text = "SQUISHY TINY WORLD",
	TextSize = 15,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local collectionTag = label(main, {
	Name = "EtiquetaColeccion",
	Position = UDim2.fromOffset(90, 40),
	Size = UDim2.new(1, -96, 0, 16),
	Text = "TOTAL 0/56 · ZOO 0/12 · GRANJA 0/12 · ESCUELA 0/12",
	TextSize = 9.5,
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

local rotationLabel = label(main, {
	Name = "RotacionApariciones",
	Position = UDim2.fromOffset(24, 147),
	Size = UDim2.new(1, -48, 0, 14),
	Font = Enum.Font.GothamMedium,
	Text = "Apariciones rotativas: cargando…",
	TextSize = 10,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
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
	Text = "FALTAN EN COCINA",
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
-- PANEL DE GRANJA: inventario, progreso de minijuegos y último resultado.
--------------------------------------------------------------------------------
local farmShadow = frame(screenGui, "SombraGranja", UDim2.fromOffset(22, 520), UDim2.fromOffset(362, 98), rgb(111, 81, 139), 0.9, 0)
addCorner(farmShadow, 25)
local farmPanel = frame(screenGui, "PanelGranja", UDim2.fromOffset(18, 516), UDim2.fromOffset(362, 98), rgb(247, 255, 249), 0.05, 2)
addCorner(farmPanel, 25)
addStroke(farmPanel, rgb(160, 220, 188), 2, 0.08)

label(farmPanel, {
	Name = "TituloGranja",
	Position = UDim2.fromOffset(16, 7),
	Size = UDim2.new(1, -32, 0, 16),
	Font = Enum.Font.GothamBold,
	Text = "GRANJA · TRABAJO DEL CAMPO",
	TextSize = 12,
	TextColor3 = rgb(58, 117, 96),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local farmInventoryLabel = label(farmPanel, {
	Name = "InventarioCampo",
	Position = UDim2.fromOffset(16, 24),
	Size = UDim2.new(1, -32, 0, 28),
	Font = Enum.Font.GothamMedium,
	Text = "Semillas: trigo 3 · maíz 3  |  Trigo 0 · Maíz 0\nHuevo 0 · Leche 0  |  Pan 0 · Tarta 0",
	TextSize = 10.2,
	TextColor3 = INK,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 3,
})

local farmProgressLabel = label(farmPanel, {
	Name = "ProgresoCampo",
	Position = UDim2.fromOffset(16, 54),
	Size = UDim2.new(1, -32, 0, 14),
	Font = Enum.Font.GothamBold,
	Text = "Cosechas 0 · Corral 0 · Recetas 0 · Agua 0/3",
	TextSize = 10.2,
	TextColor3 = rgb(71, 137, 113),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local FARM_MESSAGE_DEFAULT = "Trabaja en el huerto, el corral, el granero o el estanque."
local farmMessageLabel = label(farmPanel, {
	Name = "MensajeCampo",
	Position = UDim2.fromOffset(16, 70),
	Size = UDim2.new(1, -32, 0, 25),
	Font = Enum.Font.GothamMedium,
	Text = FARM_MESSAGE_DEFAULT,
	TextSize = 10,
	TextColor3 = INK_SOFT,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 3,
})

local farmMessageUntil = 0

--------------------------------------------------------------------------------
-- PANEL DE ESCUELA: progreso educativo, pistas y carrera.
--------------------------------------------------------------------------------
local schoolShadow = frame(screenGui, "SombraEscuela", UDim2.fromOffset(22, 630), UDim2.fromOffset(362, 90), rgb(111, 81, 139), 0.9, 0)
addCorner(schoolShadow, 25)
local schoolPanel = frame(screenGui, "PanelEscuela", UDim2.fromOffset(18, 626), UDim2.fromOffset(362, 90), rgb(252, 247, 255), 0.05, 2)
addCorner(schoolPanel, 25)
addStroke(schoolPanel, rgb(204, 183, 237), 2, 0.08)

label(schoolPanel, {
	Name = "TituloEscuela",
	Position = UDim2.fromOffset(16, 7),
	Size = UDim2.new(1, -32, 0, 16),
	Font = Enum.Font.GothamBold,
	Text = "ESCUELA · CLASES Y RECREO",
	TextSize = 12,
	TextColor3 = rgb(98, 68, 145),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local schoolProgressLabel = label(schoolPanel, {
	Name = "ProgresoEscuela",
	Position = UDim2.fromOffset(16, 25),
	Size = UDim2.new(1, -32, 0, 14),
	Font = Enum.Font.GothamBold,
	Text = "Sumas 0 · Palabras 0 · Cuento 0 · Pistas 0/5 · Carrera 0",
	TextSize = 10.2,
	TextColor3 = rgb(112, 82, 157),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local SCHOOL_MESSAGE_DEFAULT = "Resuelve ejercicios, encuentra pistas y corre la carrera para ganar monedas."
local schoolMessageLabel = label(schoolPanel, {
	Name = "MensajeEscuela",
	Position = UDim2.fromOffset(16, 43),
	Size = UDim2.new(1, -32, 0, 42),
	Font = Enum.Font.GothamMedium,
	Text = SCHOOL_MESSAGE_DEFAULT,
	TextSize = 10.2,
	TextColor3 = INK_SOFT,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 3,
})

local schoolMessageUntil = 0

--------------------------------------------------------------------------------
-- RETO DIARIO, PISTA Y TIENDA (columna derecha)
--------------------------------------------------------------------------------
local function makeButton(parent, name, position, size, text, background, textColor)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = position
	button.Size = size
	button.BackgroundColor3 = background
	button.BackgroundTransparency = 0
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextSize = 12
	button.TextColor3 = textColor
	button.TextWrapped = true
	button.ZIndex = 6
	button.Parent = parent
	addCorner(button, 14)
	return button
end

--------------------------------------------------------------------------------
-- MODAL DE PREGUNTA DE ESCUELA: recibe solo opciones y enunciado del servidor.
--------------------------------------------------------------------------------
local quizShadow = frame(screenGui, "SombraQuizEscuela", UDim2.new(0.5, 0, 0.30, 2), UDim2.fromOffset(632, 348), rgb(78, 52, 104), 0.8, 50)
quizShadow.AnchorPoint = Vector2.new(0.5, 0)
quizShadow.Visible = false
addCorner(quizShadow, 30)

local quizPanel = frame(screenGui, "PanelQuizEscuela", UDim2.new(0.5, 0, 0.30, -4), UDim2.fromOffset(622, 340), rgb(255, 252, 255), 0.02, 52)
quizPanel.AnchorPoint = Vector2.new(0.5, 0)
quizPanel.Visible = false
addCorner(quizPanel, 28)
local quizStroke = addStroke(quizPanel, rgb(180, 155, 235), 2.6, 0)

local quizKicker = label(quizPanel, {
	Name = "Kicker",
	Position = UDim2.fromOffset(26, 16),
	Size = UDim2.new(1, -130, 0, 16),
	Font = Enum.Font.GothamBold,
	Text = "ESCUELA · PREGUNTA",
	TextSize = 12,
	TextColor3 = rgb(130, 94, 180),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 53,
})

local quizTimer = label(quizPanel, {
	Name = "TiempoPregunta",
	Position = UDim2.new(1, -116, 0, 16),
	Size = UDim2.fromOffset(90, 16),
	Font = Enum.Font.GothamBold,
	Text = "30 s",
	TextSize = 12,
	TextColor3 = rgb(185, 98, 133),
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 53,
})

local quizText = label(quizPanel, {
	Name = "TextoPregunta",
	Position = UDim2.fromOffset(26, 40),
	Size = UDim2.new(1, -52, 0, 110),
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextSize = 19,
	TextColor3 = rgb(78, 54, 106),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 53,
})

local quizQuestion = label(quizPanel, {
	Name = "Pregunta",
	Position = UDim2.fromOffset(26, 156),
	Size = UDim2.new(1, -52, 0, 38),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextSize = 18,
	TextColor3 = rgb(78, 54, 106),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 53,
})

local quizPayload = nil
local quizRespondiendo = false
local quizVisibleUntil = 0
local quizButtons = {}

local function ocultarQuiz()
	quizPanel.Visible = false
	quizShadow.Visible = false
	quizPayload = nil
	quizRespondiendo = false
	for i = 1, 4 do
		if quizButtons[i] then
			quizButtons[i].Active = false
			quizButtons[i].AutoButtonColor = false
		end
	end
end

for i = 1, 4 do
	local col = (i - 1) % 2
	local row = math.floor((i - 1) / 2)
	local button = makeButton(quizPanel, "OpcionEscuela" .. i, UDim2.fromOffset(26 + col * 291, 208 + row * 52), UDim2.fromOffset(278, 44), "", rgb(240, 228, 252), rgb(88, 62, 118))
	button.TextSize = 15
	button.ZIndex = 54
	button.Visible = false
	button.Activated:Connect(function()
		if quizRespondiendo or type(quizPayload) ~= "table" then
			return
		end
		local estacionId = quizPayload.estacionId
		local respuesta = button.Text
		if type(estacionId) ~= "string" or respuesta == "" then
			return
		end
		quizRespondiendo = true
		for j = 1, 4 do
			quizButtons[j].Active = false
			quizButtons[j].AutoButtonColor = false
		end
		accionEscuela:FireServer(estacionId, "responder", respuesta)
	end)
	quizButtons[i] = button
end

local function mostrarPregunta(payload)
	if type(payload) ~= "table" or type(payload.estacionId) ~= "string" then
		return
	end
	quizPayload = payload
	quizRespondiendo = false
	quizKicker.Text = "ESCUELA · " .. string.upper(tostring(payload.actividadNombre or payload.actividad or "PREGUNTA"))
	local hasStory = type(payload.texto) == "string" and payload.texto ~= ""
	quizText.Text = hasStory and payload.texto or tostring(payload.enunciado or "")
	quizText.TextSize = hasStory and 15 or 20
	quizText.Size = hasStory and UDim2.new(1, -52, 0, 112) or UDim2.new(1, -52, 0, 92)
	quizQuestion.Text = hasStory and tostring(payload.enunciado or "") or "Elige la respuesta correcta:"
	local opciones = type(payload.opciones) == "table" and payload.opciones or {}
	for i = 1, 4 do
		local button = quizButtons[i]
		local texto = opciones[i]
		button.Visible = texto ~= nil
		button.Text = tostring(texto or "")
		button.Active = texto ~= nil
		button.AutoButtonColor = texto ~= nil
		button.BackgroundColor3 = rgb(240, 228, 252)
		button.TextColor3 = rgb(88, 62, 118)
	end
	local restante = math.max(1, math.floor(tonumber(payload.restanteSegundos) or 30))
	quizVisibleUntil = os.clock() + restante
	quizTimer.Text = tostring(restante) .. " s"
	quizShadow.Visible = true
	quizPanel.Visible = true
	quizStroke.Color = rgb(180, 155, 235)
end

--------------------------------------------------------------------------------
-- SONIDO ASMR: botón en el panel principal y tecla M; el estado local lo lee
-- AudioSquishy. No se guarda en el perfil ni interfiere con DataStore.
--------------------------------------------------------------------------------
local soundMuted = false
local soundToggle = makeButton(main, "BotonSonido", UDim2.fromOffset(282, 62), UDim2.fromOffset(72, 30), "SONIDO ON", rgb(177, 126, 238), WHITE)
soundToggle.TextSize = 9.5
soundToggle.TextWrapped = false
soundToggle.AutoButtonColor = false
soundToggle.Active = true

local function actualizarBotonSonido()
	if soundMuted then
		soundToggle.Text = "SONIDO OFF"
		soundToggle.BackgroundColor3 = rgb(225, 214, 230)
		soundToggle.TextColor3 = rgb(112, 88, 129)
	else
		soundToggle.Text = "SONIDO ON"
		soundToggle.BackgroundColor3 = rgb(177, 126, 238)
		soundToggle.TextColor3 = WHITE
	end
	soundToggle:SetAttribute("Silenciado", soundMuted)
	Players.LocalPlayer:SetAttribute("SonidoSilenciado", soundMuted)
end

local function alternarSonido()
	soundMuted = not soundMuted
	actualizarBotonSonido()
end

soundToggle.Activated:Connect(alternarSonido)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.M then
		alternarSonido()
	end
end)
actualizarBotonSonido()

local dailyShadow = frame(screenGui, "SombraReto", UDim2.new(1, -14, 0, 28), UDim2.fromOffset(324, 140), rgb(111, 81, 139), 0.9, 0)
dailyShadow.AnchorPoint = Vector2.new(1, 0)
addCorner(dailyShadow, 26)
local dailyPanel = frame(screenGui, "PanelRetoDiario", UDim2.new(1, -18, 0, 24), UDim2.fromOffset(320, 136), rgb(255, 249, 252), 0.05, 2)
dailyPanel.AnchorPoint = Vector2.new(1, 0)
addCorner(dailyPanel, 25)
addStroke(dailyPanel, rgb(184, 224, 208), 2.2, 0.05)

local dailyKicker = label(dailyPanel, {
	Name = "Dia",
	Position = UDim2.fromOffset(16, 9),
	Size = UDim2.new(1, -32, 0, 14),
	Font = Enum.Font.GothamBold,
	Text = "RETO DEL DÍA · …",
	TextSize = 11,
	TextColor3 = rgb(91, 143, 124),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
local dailyName = label(dailyPanel, {
	Name = "Nombre",
	Position = UDim2.fromOffset(16, 24),
	Size = UDim2.new(1, -32, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "Cargando…",
	TextSize = 20,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
local dailyDesc = label(dailyPanel, {
	Name = "Descripcion",
	Position = UDim2.fromOffset(16, 49),
	Size = UDim2.new(1, -32, 0, 18),
	Text = "",
	TextSize = 12.5,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
local dailyProgressBg = frame(dailyPanel, "ProgresoFondo", UDim2.fromOffset(16, 76), UDim2.fromOffset(174, 12), rgb(230, 216, 234), 0.15, 3)
addCorner(dailyProgressBg, 8)
local dailyProgressFill = frame(dailyProgressBg, "Progreso", UDim2.fromOffset(0, 0), UDim2.fromScale(0, 1), rgb(143, 215, 187), 0, 4)
addCorner(dailyProgressFill, 8)
local dailyProgressText = label(dailyPanel, {
	Name = "ProgresoTexto",
	Position = UDim2.fromOffset(198, 69),
	Size = UDim2.fromOffset(106, 24),
	Font = Enum.Font.GothamBold,
	Text = "0 / 5",
	TextSize = 13,
	TextColor3 = rgb(78, 142, 120),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
})
local dailyReward = label(dailyPanel, {
	Name = "Recompensa",
	Position = UDim2.fromOffset(16, 96),
	Size = UDim2.fromOffset(174, 18),
	Font = Enum.Font.GothamBold,
	Text = "Recompensa: +150 monedas",
	TextSize = 12,
	TextColor3 = GOLD,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
local dailyButton = makeButton(dailyPanel, "BotonReclamar", UDim2.fromOffset(198, 94), UDim2.fromOffset(106, 29), "RECLAMAR", rgb(225, 214, 230), rgb(137, 118, 146))
dailyButton.Active = false
dailyButton.TextSize = 11
local dailyStatus = label(dailyPanel, {
	Name = "EstadoReto",
	Position = UDim2.fromOffset(16, 119),
	Size = UDim2.new(1, -32, 0, 14),
	Font = Enum.Font.GothamMedium,
	Text = "Completa el reto para reclamar tu premio.",
	TextSize = 10.5,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local pistaShadow = frame(screenGui, "SombraPista", UDim2.new(1, -14, 0, 174), UDim2.fromOffset(324, 58), rgb(111, 81, 139), 0.9, 0)
pistaShadow.AnchorPoint = Vector2.new(1, 0)
addCorner(pistaShadow, 21)
local panelPista = frame(screenGui, "PanelPista", UDim2.new(1, -18, 0, 170), UDim2.fromOffset(320, 54), rgb(248, 243, 255), 0.04, 2)
panelPista.AnchorPoint = Vector2.new(1, 0)
panelPista.Visible = false
addCorner(panelPista, 21)
local pistaStroke = addStroke(panelPista, rgb(177, 126, 238), 2.3, 0)
local pistaArrow = label(panelPista, {
	Name = "Flecha",
	Position = UDim2.fromOffset(12, 6),
	Size = UDim2.fromOffset(42, 42),
	Font = Enum.Font.GothamBlack,
	Text = "▲",
	TextSize = 31,
	TextColor3 = rgb(177, 126, 238),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 5,
})
local pistaKicker = label(panelPista, {
	Name = "Kicker",
	Position = UDim2.fromOffset(62, 7),
	Size = UDim2.new(1, -76, 0, 15),
	Font = Enum.Font.GothamBold,
	Text = "PISTA ACTIVA · 20 s",
	TextSize = 10.5,
	TextColor3 = rgb(127, 90, 177),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
local pistaName = label(panelPista, {
	Name = "Objetivo",
	Position = UDim2.fromOffset(62, 23),
	Size = UDim2.new(1, -76, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = "Buscando objetivo…",
	TextSize = 16,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local shopShadow = frame(screenGui, "SombraTienda", UDim2.new(1, -14, 0, 236), UDim2.fromOffset(324, 324), rgb(111, 81, 139), 0.9, 0)
shopShadow.AnchorPoint = Vector2.new(1, 0)
addCorner(shopShadow, 26)
local shopPanel = frame(screenGui, "PanelTienda", UDim2.new(1, -18, 0, 232), UDim2.fromOffset(320, 320), rgb(255, 250, 253), 0.04, 2)
shopPanel.AnchorPoint = Vector2.new(1, 0)
addCorner(shopPanel, 25)
addStroke(shopPanel, rgb(255, 188, 211), 2.2, 0.06)
label(shopPanel, {
	Name = "Titulo",
	Position = UDim2.fromOffset(16, 10),
	Size = UDim2.new(1, -32, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "TIENDA · MONEDAS",
	TextSize = 13,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
label(shopPanel, {
	Name = "Subtitulo",
	Position = UDim2.fromOffset(16, 27),
	Size = UDim2.new(1, -32, 0, 14),
	Font = Enum.Font.GothamMedium,
	Text = "Precios del servidor. Toca un botón para comprar.",
	TextSize = 10.5,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})

local shopRows = {}
local shopColors = {
	trampolin_mejor = rgb(235, 250, 244),
	pista_raro = rgb(246, 240, 255),
	acceso_zona_alta = rgb(255, 244, 233),
}
for index, productoId in ipairs(TiendaCatalogo.Orden) do
	local def = TiendaCatalogo.Productos[productoId]
	local rowColor = shopColors[productoId] or rgb(250, 245, 252)
	local row = frame(shopPanel, "Fila_" .. productoId, UDim2.fromOffset(8, 46 + (index - 1) * 78), UDim2.fromOffset(304, 74), rowColor, 0.03, 3)
	addCorner(row, 16)
	addStroke(row, rowColor:Lerp(rgb(130, 104, 150), 0.25), 1.4, 0.25)
	local title = label(row, {
		Name = "Nombre",
		Position = UDim2.fromOffset(13, 7),
		Size = UDim2.fromOffset(190, 19),
		Font = Enum.Font.GothamBold,
		Text = def.nombre,
		TextSize = 14,
		TextColor3 = INK,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	label(row, {
		Name = "Descripcion",
		Position = UDim2.fromOffset(13, 27),
		Size = UDim2.fromOffset(194, 42),
		Text = def.descripcion,
		TextSize = 11.2,
		TextColor3 = INK_SOFT,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 4,
	})
	local button = makeButton(row, "BotonComprar", UDim2.fromOffset(213, 20), UDim2.fromOffset(81, 34), tostring(def.precio), PINK, WHITE)
	button.TextSize = 11.5
	button.Activated:Connect(function()
		-- Solo viaja el ID; el servidor consulta el precio real en TiendaCatalogo.
		comprarRemoto:FireServer(productoId)
	end)
	shopRows[productoId] = { button = button, def = def, title = title }
end

local shopFeedback = label(shopPanel, {
	Name = "MensajeTienda",
	Position = UDim2.fromOffset(14, 287),
	Size = UDim2.new(1, -28, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "Objetivo: Trampolín mejor por 40 monedas.",
	TextSize = 11,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
})

local pistaObjetivoPos = nil
local dailyToastUntil = 0
local shopFeedbackUntil = 0

--------------------------------------------------------------------------------
-- MINI CASA: catálogo de muebles con compra validada por servidor
--------------------------------------------------------------------------------
local casaOpenButton = makeButton(screenGui, "BotonCasa", UDim2.new(0.5, 0, 1, -18), UDim2.fromOffset(236, 44), "CASA · 0/8 · DECORAR", rgb(177, 126, 238), WHITE)
casaOpenButton.AnchorPoint = Vector2.new(0.5, 1)
casaOpenButton.TextSize = 12.5
casaOpenButton.ZIndex = 26

local casaShadow = frame(screenGui, "SombraCasa", UDim2.fromScale(0.5, 0.5), UDim2.new(0.9, 0, 0.88, 0), rgb(111, 81, 139), 0.8, 58)
casaShadow.AnchorPoint = Vector2.new(0.5, 0.5)
local casaShadowSize = Instance.new("UISizeConstraint")
casaShadowSize.MaxSize = Vector2.new(840, 640)
casaShadowSize.Parent = casaShadow
addCorner(casaShadow, 34)
casaShadow.Visible = false

local casaPanel = frame(screenGui, "PanelCasa", UDim2.fromScale(0.5, 0.5), UDim2.new(0.9, 0, 0.88, 0), rgb(255, 250, 253), 0.02, 60)
casaPanel.AnchorPoint = Vector2.new(0.5, 0.5)
local casaPanelSize = Instance.new("UISizeConstraint")
casaPanelSize.MaxSize = Vector2.new(840, 640)
casaPanelSize.Parent = casaPanel
addCorner(casaPanel, 34)
addStroke(casaPanel, rgb(190, 174, 240), 2.8, 0)
casaPanel.Visible = false

label(casaPanel, {
	Name = "Titulo",
	Position = UDim2.fromOffset(26, 15),
	Size = UDim2.new(1, -270, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "MI MINI CASA · DECORACIÓN",
	TextSize = 20,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 63,
})
label(casaPanel, {
	Name = "Subtitulo",
	Position = UDim2.fromOffset(26, 42),
	Size = UDim2.new(1, -300, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "Compra con monedas. El servidor coloca cada mueble en su sitio fijo.",
	TextSize = 11.5,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 63,
})
local casaCoins = label(casaPanel, {
	Name = "MonedasCasa",
	Position = UDim2.new(1, -236, 0, 17),
	Size = UDim2.fromOffset(126, 22),
	Font = Enum.Font.GothamBold,
	Text = "0 monedas",
	TextSize = 14,
	TextColor3 = GOLD,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 63,
})
local casaCount = label(casaPanel, {
	Name = "Colocados",
	Position = UDim2.new(1, -236, 0, 41),
	Size = UDim2.fromOffset(126, 18),
	Font = Enum.Font.GothamBold,
	Text = "0 / " .. tostring(CasaCatalogo.Total()) .. " colocados",
	TextSize = 10.5,
	TextColor3 = rgb(78, 142, 120),
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 63,
})
local casaClose = makeButton(casaPanel, "CerrarCasa", UDim2.new(1, -96, 0, 16), UDim2.fromOffset(70, 32), "CERRAR", rgb(225, 214, 230), rgb(112, 88, 129))
casaClose.TextSize = 10
casaClose.ZIndex = 63

local casaScroll = Instance.new("ScrollingFrame")
casaScroll.Name = "ListaMuebles"
casaScroll.Position = UDim2.fromOffset(20, 72)
casaScroll.Size = UDim2.new(1, -40, 1, -126)
casaScroll.BackgroundTransparency = 1
casaScroll.BorderSizePixel = 0
casaScroll.ScrollBarThickness = 6
casaScroll.ScrollBarImageColor3 = rgb(190, 174, 240)
casaScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
casaScroll.CanvasSize = UDim2.fromOffset(0, 0)
casaScroll.ZIndex = 62
casaScroll.Parent = casaPanel

local casaRows = {}
for index, muebleId in ipairs(CasaCatalogo.Orden) do
	local def = CasaCatalogo.Muebles[muebleId]
	local rowColor = def.Color:Lerp(rgb(255, 255, 255), 0.82)
	local row = frame(casaScroll, "Fila_" .. muebleId, UDim2.fromOffset(0, (index - 1) * 64), UDim2.new(1, -12, 0, 60), rowColor, 0.0, 63)
	addCorner(row, 18)
	addStroke(row, def.Color:Lerp(rgb(130, 104, 150), 0.25), 1.3, 0.25)
	local colorDot = frame(row, "Color", UDim2.fromOffset(14, 17), UDim2.fromOffset(26, 26), def.Color, 0, 64)
	addCorner(colorDot, 999)
	label(row, {
		Name = "Nombre",
		Position = UDim2.fromOffset(52, 6),
		Size = UDim2.new(1, -230, 0, 20),
		Font = Enum.Font.GothamBold,
		Text = def.nombre,
		TextSize = 14,
		TextColor3 = INK,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 64,
	})
	label(row, {
		Name = "Descripcion",
		Position = UDim2.fromOffset(52, 26),
		Size = UDim2.new(1, -230, 0, 30),
		Font = Enum.Font.GothamMedium,
		Text = def.descripcion,
		TextSize = 11,
		TextColor3 = INK_SOFT,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 64,
	})
	local button = makeButton(row, "BotonComprar", UDim2.new(1, -164, 0, 12), UDim2.fromOffset(150, 36), "COMPRAR · " .. tostring(def.precio), PINK, WHITE)
	button.TextSize = 11
	button.ZIndex = 65
	button.Activated:Connect(function()
		-- Solo viaja el ID. El servidor decide precio, monedas y posición.
		comprarMuebleRemoto:FireServer(muebleId)
	end)
	casaRows[muebleId] = { button = button, def = def }
end

local casaFeedback = label(casaPanel, {
	Name = "MensajeCasa",
	Position = UDim2.new(0, 26, 1, -42),
	Size = UDim2.new(1, -52, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = "Elige un mueble para tu mini casa.",
	TextSize = 11.5,
	TextColor3 = INK_SOFT,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 63,
})

local casaColocadosCount = 0
local function actualizarBotonCasa()
	if casaPanel.Visible then
		casaOpenButton.Text = "CERRAR CASA"
	else
		casaOpenButton.Text = "CASA · " .. tostring(casaColocadosCount) .. "/" .. tostring(CasaCatalogo.Total()) .. " · DECORAR"
	end
end

local function alternarCasa()
	local nuevo = not casaPanel.Visible
	casaPanel.Visible = nuevo
	casaShadow.Visible = nuevo
	actualizarBotonCasa()
end

casaOpenButton.Activated:Connect(alternarCasa)
casaClose.Activated:Connect(alternarCasa)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.C then
		alternarCasa()
	end
end)
actualizarBotonCasa()

--------------------------------------------------------------------------------
-- AVISO TEMPORAL DE RECOGIDA
--------------------------------------------------------------------------------
local popup = frame(screenGui, "AvisoRecogida", UDim2.fromScale(0.54, 0.035), UDim2.fromOffset(378, 92), rgb(255, 251, 253), 0.03, 30)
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
	local esNuevo = payload.esNuevo ~= false
	popupStroke.Color = accent
	popup.BackgroundColor3 = rgb(255, 255, 255):Lerp(accent, 0.08)
	popupKicker.TextColor3 = accent:Lerp(rgb(66, 40, 85), 0.35)
	popupKicker.Text = esNuevo and "¡NUEVO SQUISHY!" or "¡REPETIDO! HAS GANADO MONEDAS EXTRA"
	popupKicker.TextSize = esNuevo and 12 or 11
	popupName.Text = tostring(payload.nombre or "")
	popupName.TextColor3 = accent:Lerp(rgb(59, 38, 80), 0.62)
	popupRarity.TextColor3 = accent:Lerp(rgb(48, 32, 66), 0.28)
	if esNuevo then
		popupRarity.Text = (RARITY_UPPER[payload.rareza] or meta.nombre) .. "  ·  +" .. tostring(meta.ingresoPorMinuto) .. " monedas/min"
	else
		popupRarity.Text = (RARITY_UPPER[payload.rareza] or meta.nombre) .. "  ·  +" .. tostring(payload.bonusMonedas or 0) .. " monedas extra"
	end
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
local function actualizarRotacion(apariciones, aparicionesZoo, aparicionesGranja, aparicionesEscuela)
	local cocina = type(apariciones) == "table" and apariciones or {}
	local zoo = type(aparicionesZoo) == "table" and aparicionesZoo or {}
	local granja = type(aparicionesGranja) == "table" and aparicionesGranja or {}
	local escuela = type(aparicionesEscuela) == "table" and aparicionesEscuela or {}
	local activosCocina = cocina.activos or 0
	local celdasCocina = cocina.celdas or 0
	local activosZoo = zoo.activos or 0
	local celdasZoo = zoo.celdas or 0
	local activosGranja = granja.activos or 0
	local celdasGranja = granja.celdas or 0
	local activosEscuela = escuela.activos or 0
	local celdasEscuela = escuela.celdas or 0
	local puntos = (cocina.puntos or 0) + (zoo.puntos or 0) + (granja.puntos or 0) + (escuela.puntos or 0)
	local siguiente = 0
	for _, valor in ipairs({ cocina.siguienteEn or 0, zoo.siguienteEn or 0, granja.siguienteEn or 0, escuela.siguienteEn or 0 }) do
		if valor > 0 and (siguiente == 0 or valor < siguiente) then
			siguiente = valor
		end
	end
	local sufijo = siguiente > 0 and string.format("%ds", siguiente) or "ok"
	rotationLabel.Text = string.format("C %d/%d · Z %d/%d · G %d/%d · E %d/%d · %d pts · %s", activosCocina, celdasCocina, activosZoo, celdasZoo, activosGranja, celdasGranja, activosEscuela, celdasEscuela, puntos, sufijo)
end

local function actualizarTienda(estado)
	local coins = estado.monedas or 0
	local mejoras = estado.mejoras or {}
	local pista = estado.pista
	for productoId, row in pairs(shopRows) do
		local button = row.button
		local def = row.def
		local owned = (productoId == "trampolin_mejor" and mejoras.trampolinMejor == true)
			or (productoId == "acceso_zona_alta" and mejoras.accesoZonaAlta == true)
		local pistaActiva = productoId == "pista_raro" and pista and pista.activa == true
		local alcanza = coins >= def.precio
		if owned then
			button.Text = "ACTIVO"
			button.TextSize = 11.5
			button.BackgroundColor3 = rgb(166, 226, 201)
			button.TextColor3 = rgb(42, 104, 86)
			button.AutoButtonColor = false
			button.Active = false
		else
			button.Text = pistaActiva and "RENOVAR" or tostring(def.precio)
			button.TextSize = pistaActiva and 10.2 or 11.5
			button.Active = true
			button.AutoButtonColor = true
			if alcanza then
				button.BackgroundColor3 = productoId == "pista_raro" and rgb(177, 126, 238) or PINK
				button.TextColor3 = WHITE
			else
				button.BackgroundColor3 = rgb(225, 214, 230)
				button.TextColor3 = rgb(124, 105, 135)
			end
		end
	end
end

local function actualizarDiario(daily)
	if type(daily) ~= "table" then
		return
	end
	local progreso = tonumber(daily.progreso) or 0
	local meta = math.max(1, tonumber(daily.meta) or 1)
	dailyKicker.Text = "RETO DEL DÍA · " .. tostring(daily.dia or "")
	dailyName.Text = tostring(daily.nombre or "Reto diario")
	dailyDesc.Text = tostring(daily.descripcion or "")
	dailyProgressFill.Size = UDim2.fromScale(math.clamp(progreso / meta, 0, 1), 1)
	dailyProgressText.Text = tostring(progreso) .. " / " .. tostring(meta)
	dailyReward.Text = "Recompensa: +" .. tostring(daily.premioMonedas or 0) .. " monedas"
	local mensajeDefault
	local colorDefault
	if daily.reclamado then
		dailyButton.Text = "ENTREGADO"
		dailyButton.BackgroundColor3 = rgb(208, 228, 219)
		dailyButton.TextColor3 = rgb(72, 113, 98)
		dailyButton.Active = false
		dailyButton.AutoButtonColor = false
		mensajeDefault = "Premio entregado. Vuelve mañana por otro reto."
		colorDefault = rgb(65, 129, 107)
	elseif daily.completado then
		dailyButton.Text = "RECLAMAR"
		dailyButton.BackgroundColor3 = rgb(112, 214, 170)
		dailyButton.TextColor3 = rgb(33, 86, 69)
		dailyButton.Active = true
		dailyButton.AutoButtonColor = true
		mensajeDefault = "¡Reto completado! Reclama tu premio."
		colorDefault = rgb(43, 125, 98)
	else
		dailyButton.Text = "RECLAMAR"
		dailyButton.BackgroundColor3 = rgb(225, 214, 230)
		dailyButton.TextColor3 = rgb(137, 118, 146)
		dailyButton.Active = false
		dailyButton.AutoButtonColor = false
		mensajeDefault = "Completa el reto para reclamar tu premio."
		colorDefault = INK_SOFT
	end
	if os.clock() >= dailyToastUntil then
		dailyStatus.Text = mensajeDefault
		dailyStatus.TextColor3 = colorDefault
	end
end

local function actualizarPista(pista)
	if type(pista) == "table" and pista.activa == true then
		local meta = Catalogo.Rarezas[pista.rareza]
		local accent = meta and meta.color or rgb(177, 126, 238)
		pistaStroke.Color = accent
		pistaArrow.TextColor3 = accent
		pistaArrow.Text = "▲"
		pistaKicker.Text = "PISTA ACTIVA · " .. tostring(pista.restanteSegundos or 0) .. " s"
		local sufijo = ""
		if pista.rareza and meta then
			sufijo = " · " .. (RARITY_UPPER[pista.rareza] or meta.nombre)
		end
		pistaName.Text = tostring(pista.nombre or "Buscando…") .. sufijo
		pistaObjetivoPos = pista.posicion
		panelPista.Visible = true
	else
		pistaObjetivoPos = nil
		panelPista.Visible = false
	end
end

local function actualizarCasa(estado)
	local casa = type(estado.casa) == "table" and estado.casa or {}
	local muebles = type(casa.muebles) == "table" and casa.muebles or {}
	local coins = tonumber(estado.monedas) or 0
	local colocados = 0
	for _, muebleId in ipairs(CasaCatalogo.Orden) do
		local row = casaRows[muebleId]
		if row then
			local def = row.def
			local button = row.button
			if muebles[muebleId] == true then
				colocados += 1
				button.Text = "COLOCADO ✓"
				button.TextSize = 10.5
				button.BackgroundColor3 = rgb(166, 226, 201)
				button.TextColor3 = rgb(42, 104, 86)
				button.Active = false
				button.AutoButtonColor = false
			else
				button.Text = "COMPRAR · " .. tostring(def.precio)
				button.TextSize = 11
				button.Active = true
				button.AutoButtonColor = true
				if coins >= def.precio then
					button.BackgroundColor3 = PINK
					button.TextColor3 = WHITE
				else
					button.BackgroundColor3 = rgb(225, 214, 230)
					button.TextColor3 = rgb(124, 105, 135)
				end
			end
		end
	end
	casaColocadosCount = colocados
	casaCoins.Text = formatNumber(coins) .. " monedas"
	casaCount.Text = tostring(colocados) .. " / " .. tostring(CasaCatalogo.Total()) .. " colocados"
	actualizarBotonCasa()
end

local function actualizarCampo(campo)
	local data = type(campo) == "table" and campo or {}
	local inv = type(data.inventario) == "table" and data.inventario or {}
	local progreso = type(data.progreso) == "table" and data.progreso or {}
	local function n(id)
		return tonumber(inv[id]) or 0
	end
	farmInventoryLabel.Text = string.format(
		"Semillas: trigo %d · maíz %d  |  Trigo %d · Maíz %d\nHuevo %d · Leche %d  |  Pan %d · Tarta %d",
		n("semilla_trigo"), n("semilla_maiz"), n("trigo"), n("maiz"),
		n("huevo"), n("leche"), n("pan"), n("tarta")
	)
	farmProgressLabel.Text = string.format(
		"Cosechas %d · Corral %d · Recetas %d · Agua reparada %d/3",
		progreso.cosechas or 0, progreso.alimentaciones or 0, progreso.preparaciones or 0, progreso.reparadas or 0
	)
	if os.clock() >= farmMessageUntil then
		farmMessageLabel.Text = FARM_MESSAGE_DEFAULT
		farmMessageLabel.TextColor3 = INK_SOFT
	end
end

local function mostrarResultadoCampo(payload)
	if type(payload) ~= "table" then
		return
	end
	farmMessageUntil = os.clock() + 6
	if payload.ok == true then
		farmMessageLabel.Text = "✓ " .. tostring(payload.mensaje or "Trabajo de granja completado.")
		farmMessageLabel.TextColor3 = rgb(43, 125, 98)
	else
		farmMessageLabel.Text = "✗ " .. tostring(payload.mensaje or "Solicitud rechazada por el servidor.")
		farmMessageLabel.TextColor3 = rgb(190, 72, 95)
	end
end

local function actualizarEscuela(escuela)
	local data = type(escuela) == "table" and escuela or {}
	local aciertos = type(data.aciertos) == "table" and data.aciertos or {}
	local pista = type(data.pista) == "table" and data.pista or {}
	local carreras = type(data.carreras) == "table" and data.carreras or {}
	local encontradas = type(pista.encontradas) == "table" and pista.encontradas or {}
	local totalPistas = tonumber(pista.total) or 5
	local cuentaPistas = 0
	for _, valor in pairs(encontradas) do
		if valor == true then
			cuentaPistas += 1
		end
	end
	local marca = pista.completada == true and " ✓" or ""
	schoolProgressLabel.Text = string.format(
		"Sumas %d · Palabras %d · Cuento %d · Pistas %d/%d%s · Carrera %d",
		tonumber(aciertos.sumas) or 0, tonumber(aciertos.palabras) or 0, tonumber(aciertos.cuento) or 0,
		cuentaPistas, totalPistas, marca, tonumber(carreras.carrera_escuela) or 0
	)
	if os.clock() >= schoolMessageUntil then
		schoolMessageLabel.Text = SCHOOL_MESSAGE_DEFAULT
		schoolMessageLabel.TextColor3 = INK_SOFT
	end
end

local function mostrarResultadoEscuela(payload)
	if type(payload) ~= "table" then
		return
	end
	schoolMessageUntil = os.clock() + 7
	if payload.ok == true then
		schoolMessageLabel.Text = "✓ " .. tostring(payload.mensaje or "Actividad de escuela completada.")
		schoolMessageLabel.TextColor3 = rgb(86, 74, 162)
	else
		schoolMessageLabel.Text = "✗ " .. tostring(payload.mensaje or "Solicitud rechazada por el servidor.")
		schoolMessageLabel.TextColor3 = rgb(190, 72, 95)
	end
	local codigo = tostring(payload.codigo or "")
	local cierra = payload.cerrarPregunta == true
	if not cierra and type(quizPayload) == "table" and payload.estacionId == quizPayload.estacionId then
		cierra = codigo == "acertado" or codigo == "respuesta_incorrecta" or codigo == "tiempo_agotado" or codigo == "sin_sesion" or codigo == "sesion_otra_estacion" or codigo == "respuesta_invalida"
	end
	if cierra then
		ocultarQuiz()
	end
end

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

	collectionLabel.Text = tostring(estado.coleccion or 0) .. " / " .. tostring(estado.total or Catalogo.TotalGlobal)
	collectionTag.Text = "TOTAL " .. tostring(estado.coleccion or 0) .. "/" .. tostring(estado.total or Catalogo.TotalGlobal)
		.. " · ZOO " .. tostring(estado.coleccionZoo or 0) .. "/" .. tostring(estado.totalZoo or Catalogo.TotalZoo)
		.. " · GRANJA " .. tostring(estado.coleccionGranja or 0) .. "/" .. tostring(estado.totalGranja or Catalogo.TotalGranja)
		.. " · ESCUELA " .. tostring(estado.coleccionEscuela or 0) .. "/" .. tostring(estado.totalEscuela or Catalogo.TotalEscuela)
	coinsLabel.Text = formatNumber(estado.monedas) .. " monedas"
	rateLabel.Text = "+" .. tostring(estado.ingresoPorMinuto or 0) .. "/min"
	actualizarRotacion(estado.apariciones, estado.aparicionesZoo, estado.aparicionesGranja, estado.aparicionesEscuela)
	actualizarTienda(estado)
	actualizarDiario(estado.daily)
	actualizarPista(estado.pista)
	actualizarCasa(estado)
	actualizarCampo(estado.campo)
	actualizarEscuela(estado.escuela)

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
	elseif guardado.estado == "temporal_sin_guardado" then
		saveLabel.Text = "! Guardado temporal: DataStore no disponible"
		saveLabel.TextColor3 = rgb(196, 73, 95)
	elseif guardado.estado == "error_escritura_reintentando" then
		saveLabel.Text = "! Sin guardar: reintentando DataStore"
		saveLabel.TextColor3 = rgb(176, 102, 28)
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

local function mostrarResultadoCompra(payload)
	if type(payload) ~= "table" then
		return
	end
	local nombre = payload.nombre or tostring(payload.productoId or "producto")
	if payload.ok then
		if payload.productoId == "pista_raro" then
			shopFeedback.Text = "Pista activada: sigue la flecha durante 20 s."
		else
			shopFeedback.Text = "✓ " .. nombre .. " activado."
		end
		shopFeedback.TextColor3 = rgb(44, 129, 104)
	else
		local motivos = {
			monedas_insuficientes = "Monedas insuficientes. El servidor rechazó la compra.",
			ya_comprado = "Ya tienes esa mejora permanente.",
			producto_desconocido = "Producto desconocido: el servidor rechazó la compra.",
			producto_invalido = "Solicitud inválida: el servidor rechazó la compra.",
			sesion_no_lista = "El perfil aún no está listo.",
		}
		shopFeedback.Text = motivos[payload.motivo] or ("Compra rechazada: " .. tostring(payload.motivo))
		shopFeedback.TextColor3 = rgb(190, 72, 95)
	end
	shopFeedbackUntil = os.clock() + 6
end

local function mostrarResultadoMueble(payload)
	if type(payload) ~= "table" then
		return
	end
	local nombre = payload.nombre or tostring(payload.muebleId or "mueble")
	if payload.ok == true then
		casaFeedback.Text = "✓ " .. nombre .. " colocado en tu mini casa."
		casaFeedback.TextColor3 = rgb(44, 129, 104)
	else
		local motivos = {
			monedas_insuficientes = "Monedas insuficientes. El servidor rechazó la compra.",
			mueble_ya_comprado = "Ya tienes ese mueble colocado en tu mini casa.",
			mueble_desconocido = "Mueble desconocido: el servidor rechazó la compra.",
			mueble_invalido = "Solicitud inválida: el servidor rechazó la compra.",
			colocacion_fallida = "El servidor no pudo colocar el mueble. No se cobró.",
			sesion_no_lista = "El perfil aún no está listo.",
		}
		casaFeedback.Text = motivos[payload.motivo] or ("Compra rechazada: " .. tostring(payload.motivo))
		casaFeedback.TextColor3 = rgb(190, 72, 95)
	end
end

local function mostrarAvisoReto(payload)
	if type(payload) ~= "table" then
		return
	end
	if payload.tipo == "completado" then
		dailyStatus.Text = "¡Reto completado! Pulsa RECLAMAR."
		dailyStatus.TextColor3 = rgb(43, 125, 98)
	elseif payload.tipo == "premio" then
		dailyStatus.Text = "¡Premio recibido! +" .. tostring(payload.monedas or 0) .. " monedas."
		dailyStatus.TextColor3 = GOLD
	elseif payload.tipo == "rechazado" then
		local motivos = {
			reto_no_completado = "Servidor rechazó el reclamo: reto no completado.",
			premio_ya_reclamado = "Servidor rechazó el reclamo: premio ya entregado.",
			reto_vencido = "Servidor rechazó el reclamo: el reto del día cambió.",
		}
		dailyStatus.Text = motivos[payload.motivo] or ("Reclamo rechazado: " .. tostring(payload.motivo))
		dailyStatus.TextColor3 = rgb(190, 72, 95)
	end
	dailyToastUntil = os.clock() + 6
end

dailyButton.Activated:Connect(function()
	if dailyButton.Active then
		reclamarRetoRemoto:FireServer()
	end
end)

resultadoCompra.OnClientEvent:Connect(mostrarResultadoCompra)
resultadoMueble.OnClientEvent:Connect(mostrarResultadoMueble)
resultadoCampo.OnClientEvent:Connect(mostrarResultadoCampo)
resultadoEscuela.OnClientEvent:Connect(mostrarResultadoEscuela)
preguntaEscuela.OnClientEvent:Connect(mostrarPregunta)
avisoReto.OnClientEvent:Connect(mostrarAvisoReto)

RunService.RenderStepped:Connect(function()
	if quizPanel.Visible then
		local restante = math.ceil(quizVisibleUntil - os.clock())
		if restante <= 0 then
			if not quizRespondiendo then
				ocultarQuiz()
				schoolMessageUntil = os.clock() + 4
				schoolMessageLabel.Text = "✗ Se agotó el tiempo de la pregunta."
				schoolMessageLabel.TextColor3 = rgb(190, 72, 95)
			end
		else
			quizTimer.Text = tostring(restante) .. " s"
		end
	end
	if not panelPista.Visible or not pistaObjetivoPos then
		return
	end
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local relativo = camera.CFrame:PointToObjectSpace(pistaObjetivoPos)
	pistaArrow.Rotation = math.deg(math.atan2(relativo.X, -relativo.Z))
end)

estadoHUD.OnClientEvent:Connect(aplicarEstado)
avisoRecogida.OnClientEvent:Connect(mostrarAviso)
