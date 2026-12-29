-- SquishyPlatform
-- Prototipo de sensación: cada cojín pastel se hunde con el peso del personaje
-- y rebota con un resorte amortiguado (squash & stretch) al soltarlo.
-- Servidor = autoridad sobre la física de los cojines. Sin guardado.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local root = workspace:WaitForChild("SquishyMiniatura")
local squishyFolder = root:WaitForChild("Squishys")

local platforms = {}

for _, model in ipairs(squishyFolder:GetChildren()) do
	if model:IsA("Model") then
		local base = model:FindFirstChild("Base")
		local restHeight = model:GetAttribute("RestHeight")
		local restDiameter = model:GetAttribute("RestDiameter")
		local centerX = model:GetAttribute("CenterX")
		local centerY = model:GetAttribute("CenterY")
		local centerZ = model:GetAttribute("CenterZ")
		if base and base:IsA("BasePart") and restHeight and restDiameter and centerX and centerY and centerZ then
			table.insert(platforms, {
				model = model,
				base = base,
				restHeight = restHeight,
				restDiameter = restDiameter,
				center = Vector3.new(centerX, centerY, centerZ),
				squashY = model:GetAttribute("SquashY") or 0.38,
				bulgeXZ = model:GetAttribute("BulgeXZ") or 1.16,
				dipExtra = model:GetAttribute("DipExtra") or 0.18,
				stiffnessY = model:GetAttribute("StiffnessY") or 180,
				dampingY = model:GetAttribute("DampingY") or 13.5,
				stiffnessXZ = model:GetAttribute("StiffnessXZ") or 160,
				dampingXZ = model:GetAttribute("DampingXZ") or 13,
				scaleY = 1,
				scaleXZ = 1,
				velocityY = 0,
				velocityXZ = 0,
				occupied = false,
				pressCount = 0,
				releaseCount = 0,
			})
		end
	end
end

table.sort(platforms, function(a, b)
	return a.model.Name < b.model.Name
end)

-- Los atributos expuestos son solo de lectura/diagnóstico para el playtest.
for _, state in ipairs(platforms) do
	state.model:SetAttribute("Prensada", false)
	state.model:SetAttribute("EscalaY", 1)
	state.model:SetAttribute("PulsosPresion", 0)
	state.model:SetAttribute("PulsosLiberacion", 0)
end

local function getPose(state)
	local dip = (1 - state.scaleY) * state.dipExtra
	local topY = state.center.Y + (state.restHeight * state.scaleY) * 0.5 - dip
	return topY, state.center.Y - dip
end

local function collectCharacterBoxes()
	local boxes = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if character and humanoid and humanoid.Health > 0 then
			local ok, boxCFrame, boxSize = pcall(function()
				return character:GetBoundingBox()
			end)
			if ok and boxCFrame and boxSize then
				table.insert(boxes, {
					center = boxCFrame.Position,
					size = boxSize,
				})
			end
		end
	end
	return boxes
end

local function isStandingOn(state, boxes)
	local topY = getPose(state)
	for _, box in ipairs(boxes) do
		local feetY = box.center.Y - box.size.Y * 0.5
		local dx = box.center.X - state.center.X
		local dz = box.center.Z - state.center.Z
		local radius = state.restDiameter * 0.5 * state.scaleXZ * 0.95
		local withinXZ = (dx * dx + dz * dz) <= radius * radius
		-- Ventana de contacto con los pies: tolera penetración mínima del solver,
		-- pero se libera en cuanto el personaje salta o se sale del cojín.
		local withinY = feetY >= (topY - 0.8) and feetY <= (topY + 0.9)
		if withinXZ and withinY then
			return true
		end
	end
	return false
end

RunService.Heartbeat:Connect(function(deltaTime)
	local dt = math.clamp(deltaTime, 1 / 240, 1 / 20)
	local boxes = collectCharacterBoxes()

	for _, state in ipairs(platforms) do
		local occupied = isStandingOn(state, boxes)
		if occupied ~= state.occupied then
			state.occupied = occupied
			if occupied then
				state.pressCount += 1
				state.model:SetAttribute("PulsosPresion", state.pressCount)
			else
				state.releaseCount += 1
				state.model:SetAttribute("PulsosLiberacion", state.releaseCount)
			end
			state.model:SetAttribute("Prensada", occupied)
		end
	end

	-- Integración por subpasos para que el resorte sea estable en cualquier FPS.
	local substeps = math.max(1, math.ceil(dt / (1 / 120)))
	local h = dt / substeps
	for _ = 1, substeps do
		for _, state in ipairs(platforms) do
			local targetY = state.occupied and state.squashY or 1
			local targetXZ = state.occupied and state.bulgeXZ or 1

			local accelY = (targetY - state.scaleY) * state.stiffnessY - state.velocityY * state.dampingY
			state.velocityY += accelY * h
			state.scaleY = math.clamp(state.scaleY + state.velocityY * h, 0.22, 1.14)

			local accelXZ = (targetXZ - state.scaleXZ) * state.stiffnessXZ - state.velocityXZ * state.dampingXZ
			state.velocityXZ += accelXZ * h
			state.scaleXZ = math.clamp(state.scaleXZ + state.velocityXZ * h, 0.9, 1.28)
		end
	end

	for _, state in ipairs(platforms) do
		local _, centerY = getPose(state)
		state.base.Size = Vector3.new(
			state.restHeight * state.scaleY,
			state.restDiameter * state.scaleXZ,
			state.restDiameter * state.scaleXZ
		)
		state.base.CFrame = CFrame.new(state.center.X, centerY, state.center.Z)
			* CFrame.Angles(0, 0, math.rad(90))
		state.model:SetAttribute("EscalaY", state.scaleY)
	end
end)
