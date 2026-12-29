-- ContadorUI
-- HUD pastel propio del prototipo. Se actualiza en vivo desde el IntValue
-- replicado y celebra cada squishy miniatura con un pequeño rebote visual.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local counter = dataFolder:WaitForChild("Contador") :: IntValue
local total = dataFolder:WaitForChild("Total") :: IntValue

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ContadorUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 10
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.045)
panel.Size = UDim2.fromOffset(386, 98)
panel.BackgroundColor3 = Color3.fromRGB(255, 248, 251)
panel.BackgroundTransparency = 0.06
panel.BorderSizePixel = 0
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 30)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(255, 176, 207)
panelStroke.Thickness = 2.5
panelStroke.Transparency = 0.12
panelStroke.Parent = panel

local shadow = Instance.new("Frame")
shadow.Name = "SombraSuave"
shadow.AnchorPoint = Vector2.new(0.5, 0)
shadow.Position = UDim2.fromScale(0.5, 0.045)
shadow.Size = UDim2.fromOffset(386, 98)
shadow.ZIndex = 0
shadow.BackgroundColor3 = Color3.fromRGB(139, 99, 161)
shadow.BackgroundTransparency = 0.87
shadow.BorderSizePixel = 0
shadow.Parent = screenGui
local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 30)
shadowCorner.Parent = shadow
panel.ZIndex = 2

local icon = Instance.new("Frame")
icon.Name = "IconoSquishy"
icon.AnchorPoint = Vector2.new(0, 0.5)
icon.Position = UDim2.new(0, 26, 0.5, 0)
icon.Size = UDim2.fromOffset(54, 44)
icon.BackgroundColor3 = Color3.fromRGB(166, 231, 207)
icon.BorderSizePixel = 0
icon.ZIndex = 3
icon.Parent = panel
local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(1, 0)
iconCorner.Parent = icon
local iconStroke = Instance.new("UIStroke")
iconStroke.Color = Color3.fromRGB(112, 198, 170)
iconStroke.Thickness = 2
iconStroke.Parent = icon
local iconShine = Instance.new("Frame")
iconShine.Name = "Brillo"
iconShine.Position = UDim2.fromOffset(11, 7)
iconShine.Size = UDim2.fromOffset(15, 7)
iconShine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
iconShine.BackgroundTransparency = 0.25
iconShine.BorderSizePixel = 0
iconShine.ZIndex = 4
iconShine.Parent = icon
local shineCorner = Instance.new("UICorner")
shineCorner.CornerRadius = UDim.new(1, 0)
shineCorner.Parent = iconShine
local iconOjoIzq = Instance.new("Frame")
iconOjoIzq.Position = UDim2.fromOffset(15, 21)
iconOjoIzq.Size = UDim2.fromOffset(5, 8)
iconOjoIzq.BackgroundColor3 = Color3.fromRGB(83, 61, 99)
iconOjoIzq.BorderSizePixel = 0
iconOjoIzq.ZIndex = 4
iconOjoIzq.Parent = icon
local ojoCorner1 = Instance.new("UICorner")
ojoCorner1.CornerRadius = UDim.new(1, 0)
ojoCorner1.Parent = iconOjoIzq
local iconOjoDer = iconOjoIzq:Clone()
iconOjoDer.Position = UDim2.fromOffset(34, 21)
iconOjoDer.Parent = icon

local title = Instance.new("TextLabel")
title.Name = "Titulo"
title.Position = UDim2.fromOffset(94, 15)
title.Size = UDim2.new(1, -112, 0, 22)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "SQUISHYS MINIATURA"
title.TextSize = 16
title.TextColor3 = Color3.fromRGB(117, 83, 139)
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 3
title.Parent = panel

local countLabel = Instance.new("TextLabel")
countLabel.Name = "Contador"
countLabel.Position = UDim2.fromOffset(92, 35)
countLabel.Size = UDim2.fromOffset(190, 48)
countLabel.BackgroundTransparency = 1
countLabel.Font = Enum.Font.GothamBlack
countLabel.TextSize = 38
countLabel.TextColor3 = Color3.fromRGB(238, 112, 168)
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.TextYAlignment = Enum.TextYAlignment.Center
countLabel.Text = "0 / 3"
countLabel.ZIndex = 3
countLabel.Parent = panel

local hint = Instance.new("TextLabel")
hint.Name = "Ayuda"
hint.AnchorPoint = Vector2.new(0.5, 0)
hint.Position = UDim2.fromScale(0.5, 0.158)
hint.Size = UDim2.fromOffset(430, 26)
hint.BackgroundTransparency = 1
hint.Font = Enum.Font.GothamMedium
hint.TextSize = 15
hint.TextColor3 = Color3.fromRGB(112, 83, 125)
hint.TextTransparency = 0.08
hint.Text = "Pisa los cojines y atrapa los que flotan"
hint.Parent = screenGui

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Thickness = 2.5
stroke.Transparency = 0.25
stroke.Parent = hint

local function refresh(animate: boolean)
	countLabel.Text = string.format("%d / %d", counter.Value, total.Value)
	if not animate then
		return
	end

	-- Rebote del contador y un "+1" que sube y se desvanece.
	panel.Size = UDim2.fromOffset(406, 106)
	countLabel.TextColor3 = Color3.fromRGB(112, 200, 170)
	TweenService:Create(panel, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(386, 98),
	}):Play()
	TweenService:Create(countLabel, TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextColor3 = Color3.fromRGB(238, 112, 168),
	}):Play()

	local plus = Instance.new("TextLabel")
	plus.Name = "MasUno"
	plus.AnchorPoint = Vector2.new(0, 0.5)
	plus.Position = UDim2.new(1, -84, 0.54, 0)
	plus.Size = UDim2.fromOffset(58, 36)
	plus.BackgroundTransparency = 1
	plus.Font = Enum.Font.GothamBlack
	plus.Text = "+1"
	plus.TextSize = 27
	plus.TextColor3 = Color3.fromRGB(112, 200, 170)
	plus.ZIndex = 6
	plus.Parent = panel
	TweenService:Create(plus, TweenInfo.new(0.62, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -68, 0.22, 0),
		TextTransparency = 1,
	}):Play()
	task.delay(0.65, function()
		plus:Destroy()
	end)
end

counter.Changed:Connect(function()
	refresh(true)
end)

total.Changed:Connect(function()
	refresh(false)
end)

refresh(false)
