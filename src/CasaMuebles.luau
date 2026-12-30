-- CasaMuebles
-- Constructores reutilizables para los muebles de la mini casa. Cada mueble del
-- catálogo trae su id, precio, posición fija y el nombre de su constructor.
-- Este módulo solo se usa en el servidor: el cliente nunca crea ni mueve muebles.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CasaCatalogo = require(ReplicatedStorage:WaitForChild("CasaCatalogo"))

local CasaMuebles = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function parte(parent, name, size, cf, color, material, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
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
	return parte(parent, name, size, CFrame.new(pos), color, material, opts)
end

local function esfera(parent, name, size, pos, color, material, opts)
	local props = { Shape = Enum.PartType.Ball }
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	return parte(parent, name, size, CFrame.new(pos), color, material, props)
end

local function cilindro(parent, name, altura, diametro, pos, color, material, opts)
	local props = { Shape = Enum.PartType.Cylinder }
	if opts then
		for key, value in pairs(opts) do
			props[key] = value
		end
	end
	return parte(
		parent,
		name,
		Vector3.new(altura, diametro, diametro),
		CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)),
		color,
		material,
		props
	)
end

local function solido()
	return { CanCollide = true, CanTouch = true, CanQuery = true, CastShadow = true }
end

local Constructores = {}

function Constructores.AlfombraNube(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local base = cilindro(model, "BordeNube", 0.10, 6.2, pos - Vector3.new(0, 0.025, 0), rgb(255, 191, 216), Enum.Material.Fabric)
	local rug = cilindro(model, "Alfombra", 0.14, 5.72, pos, mueble.Color, Enum.Material.Fabric)
	esfera(model, "Nube_1", Vector3.new(1.15, 0.08, 0.72), pos + Vector3.new(-1.1, 0.08, 0.45), rgb(255, 248, 253), Enum.Material.Fabric)
	esfera(model, "Nube_2", Vector3.new(1.45, 0.09, 0.88), pos + Vector3.new(-0.55, 0.09, 0.25), rgb(255, 248, 253), Enum.Material.Fabric)
	esfera(model, "Nube_3", Vector3.new(0.9, 0.08, 0.62), pos + Vector3.new(-0.1, 0.08, 0.48), rgb(255, 248, 253), Enum.Material.Fabric)
	for i, offset in ipairs({ Vector3.new(1.25, 0.08, -0.7), Vector3.new(0.45, 0.08, -1.45), Vector3.new(-1.45, 0.08, -1.15) }) do
		esfera(model, "Estrella_" .. i, Vector3.new(0.32, 0.08, 0.32), pos + offset, rgb(255, 228, 153), Enum.Material.Fabric)
	end
	model.PrimaryPart = base
	model.PrimaryPart = rug
	return model
end

function Constructores.CuadroSquishy(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local marco = bloque(model, "Marco", Vector3.new(4.4, 3.2, 0.22), pos, rgb(233, 190, 132), Enum.Material.SmoothPlastic)
	bloque(model, "Lienzo", Vector3.new(3.8, 2.6, 0.10), pos + Vector3.new(0, 0, -0.13), rgb(255, 224, 236), Enum.Material.SmoothPlastic)
	local carita = parte(
		model,
		"CaritaSquishy",
		Vector3.new(0.12, 2.0, 2.0),
		CFrame.new(pos + Vector3.new(0, 0, -0.20)) * CFrame.Angles(0, math.rad(90), 0),
		rgb(164, 231, 205),
		Enum.Material.SmoothPlastic,
		{ Shape = Enum.PartType.Cylinder }
	)
	for i, dx in ipairs({ -0.38, 0.38 }) do
		esfera(model, "Ojo_" .. i, Vector3.new(0.24, 0.32, 0.10), pos + Vector3.new(dx, 0.18, -0.27), rgb(89, 61, 108), Enum.Material.SmoothPlastic)
	end
	esfera(model, "Sonrisa", Vector3.new(0.52, 0.18, 0.10), pos + Vector3.new(0, -0.25, -0.27), rgb(238, 112, 168), Enum.Material.SmoothPlastic)
	esfera(model, "Cachete_1", Vector3.new(0.25, 0.15, 0.08), pos + Vector3.new(-0.68, -0.08, -0.265), rgb(255, 175, 200), Enum.Material.SmoothPlastic)
	esfera(model, "Cachete_2", Vector3.new(0.25, 0.15, 0.08), pos + Vector3.new(0.68, -0.08, -0.265), rgb(255, 175, 200), Enum.Material.SmoothPlastic)
	model.PrimaryPart = marco
	return model
end

function Constructores.PlantaSuculenta(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local maceta = cilindro(model, "Maceta", 1.6, 1.9, pos + Vector3.new(0, 0.8, 0), rgb(240, 166, 150), Enum.Material.SmoothPlastic, solido())
	cilindro(model, "BordeMaceta", 0.32, 2.15, pos + Vector3.new(0, 1.56, 0), rgb(255, 194, 170), Enum.Material.SmoothPlastic)
	cilindro(model, "Tierra", 0.18, 1.65, pos + Vector3.new(0, 1.72, 0), rgb(155, 114, 104), Enum.Material.SmoothPlastic)
	for i = 1, 6 do
		local angle = math.rad((i - 1) * 60 + 10)
		local radio = 0.52
		local center = pos + Vector3.new(math.cos(angle) * radio, 2.35 + (i % 2) * 0.12, -math.sin(angle) * radio)
		local color = i % 2 == 0 and rgb(110, 188, 150) or mueble.Color
		parte(
			model,
			"Hoja_" .. i,
			Vector3.new(0.65, 1.65, 0.38),
			CFrame.new(center) * CFrame.Angles(0, angle, math.rad(-32)),
			color,
			Enum.Material.SmoothPlastic,
			{ Shape = Enum.PartType.Ball }
		)
	end
	esfera(model, "CentroHoja", Vector3.new(0.95, 0.85, 0.95), pos + Vector3.new(0, 2.28, 0), rgb(180, 232, 199), Enum.Material.SmoothPlastic)
	cilindro(model, "TalloFlor", 0.9, 0.12, pos + Vector3.new(0, 2.98, 0), rgb(116, 184, 149), Enum.Material.SmoothPlastic)
	for i = 1, 5 do
		local angle = math.rad((i - 1) * 72)
		esfera(
			model,
			"Petalo_" .. i,
			Vector3.new(0.36, 0.20, 0.36),
			pos + Vector3.new(math.cos(angle) * 0.28, 3.38, -math.sin(angle) * 0.28),
			rgb(255, 184, 211),
			Enum.Material.SmoothPlastic
		)
	end
	esfera(model, "CentroFlor", Vector3.new(0.30, 0.22, 0.30), pos + Vector3.new(0, 3.44, 0), rgb(255, 224, 140), Enum.Material.SmoothPlastic)
	model.PrimaryPart = maceta
	return model
end

function Constructores.LamparaNube(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local base = cilindro(model, "BaseLampara", 0.28, 1.55, pos + Vector3.new(0, 0.14, 0), rgb(244, 200, 133), Enum.Material.SmoothPlastic, solido())
	cilindro(model, "Poste", 4.2, 0.26, pos + Vector3.new(0, 2.35, 0), rgb(240, 190, 126), Enum.Material.SmoothPlastic)
	local centro = pos + Vector3.new(0, 5.25, 0)
	esfera(model, "NubeCentro", Vector3.new(2.5, 1.6, 2.5), centro, rgb(255, 246, 232), Enum.Material.SmoothPlastic, { Transparency = 0.05 })
	esfera(model, "NubeIzq", Vector3.new(1.5, 1.25, 1.7), centro + Vector3.new(-0.92, -0.1, 0.15), rgb(255, 226, 236), Enum.Material.SmoothPlastic)
	esfera(model, "NubeDer", Vector3.new(1.5, 1.25, 1.7), centro + Vector3.new(0.92, -0.1, -0.12), rgb(255, 226, 236), Enum.Material.SmoothPlastic)
	esfera(model, "NubeArriba", Vector3.new(1.45, 1.1, 1.45), centro + Vector3.new(0.12, 0.55, 0.05), rgb(255, 251, 244), Enum.Material.SmoothPlastic)
	local bombilla = esfera(model, "BombillaCalida", Vector3.new(0.55, 0.55, 0.55), pos + Vector3.new(0, 4.62, 0), rgb(255, 236, 170), Enum.Material.Neon)
	local luz = Instance.new("PointLight")
	luz.Name = "LuzCalida"
	luz.Color = rgb(255, 222, 177)
	luz.Brightness = 0.28
	luz.Range = 10
	luz.Shadows = false
	luz.Parent = bombilla
	model.PrimaryPart = base
	return model
end

function Constructores.MesitaTe(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local base = cilindro(model, "BaseMesita", 0.28, 2.4, pos + Vector3.new(0, 0.14, 0), rgb(190, 174, 240), Enum.Material.SmoothPlastic, solido())
	cilindro(model, "Pedestal", 1.9, 0.75, pos + Vector3.new(0, 1.23, 0), rgb(190, 174, 240), Enum.Material.SmoothPlastic, solido())
	local tablero = cilindro(model, "Tablero", 0.36, 3.6, pos + Vector3.new(0, 2.7, 0), mueble.Color, Enum.Material.SmoothPlastic, solido())
	local tazaPos = pos + Vector3.new(0.7, 0, 0.25)
	cilindro(model, "Platillo", 0.07, 1.2, tazaPos + Vector3.new(0, 2.42, 0), rgb(255, 242, 247), Enum.Material.SmoothPlastic)
	cilindro(model, "Tacita", 0.52, 0.72, tazaPos + Vector3.new(0, 2.70, 0), rgb(245, 170, 196), Enum.Material.SmoothPlastic)
	cilindro(model, "Te", 0.04, 0.58, tazaPos + Vector3.new(0, 2.97, 0), rgb(205, 150, 110), Enum.Material.SmoothPlastic)
	esfera(model, "AsaTacita", Vector3.new(0.35, 0.35, 0.18), tazaPos + Vector3.new(0.38, 2.68, 0), rgb(245, 170, 196), Enum.Material.SmoothPlastic)
	esfera(model, "Galletita", Vector3.new(0.42, 0.12, 0.42), tazaPos + Vector3.new(-0.48, 2.50, 0.02), rgb(240, 196, 130), Enum.Material.SmoothPlastic)
	model.PrimaryPart = base
	model.PrimaryPart = tablero
	return model
end

function Constructores.CamaSquishy(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local base = bloque(model, "BaseCama", Vector3.new(5.2, 1.1, 7.0), pos + Vector3.new(0, 0.55, 0), rgb(196, 174, 235), Enum.Material.SmoothPlastic, solido())
	bloque(model, "Colchon", Vector3.new(4.7, 0.9, 6.2), pos + Vector3.new(0, 1.55, 0.1), rgb(255, 208, 224), Enum.Material.Fabric, solido())
	bloque(model, "Cobija", Vector3.new(4.75, 0.22, 4.0), pos + Vector3.new(0, 2.11, -0.9), rgb(190, 174, 240), Enum.Material.Fabric, { CanCollide = true, CanTouch = true, CanQuery = true })
	local rollo = parte(
		model,
		"DobladilloCobija",
		Vector3.new(4.8, 0.45, 0.45),
		CFrame.new(pos + Vector3.new(0, 2.25, -2.95)),
		rgb(213, 198, 247),
		Enum.Material.Fabric
	)
	rollo.CanCollide = false
	esfera(model, "CabeceraSquishy", Vector3.new(5.0, 3.0, 0.75), pos + Vector3.new(0, 2.5, 3.35), rgb(242, 158, 186), Enum.Material.Fabric)
	esfera(model, "Almohada", Vector3.new(2.7, 0.75, 1.55), pos + Vector3.new(0, 2.38, 2.25), rgb(255, 245, 238), Enum.Material.Fabric)
	esfera(model, "CojinCorazon", Vector3.new(1.0, 0.45, 0.95), pos + Vector3.new(-1.05, 2.83, 1.75), rgb(246, 172, 199), Enum.Material.Fabric)
	model.PrimaryPart = base
	return model
end

function Constructores.EstanteExtra(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local respaldo = bloque(model, "Respaldo", Vector3.new(0.18, 4.8, 4.6), pos + Vector3.new(0.52, 0, 0), rgb(224, 207, 248), Enum.Material.SmoothPlastic)
	local media = bloque(model, "RepisaMedia", Vector3.new(1.25, 0.24, 4.4), pos + Vector3.new(0, -0.75, 0), mueble.Color, Enum.Material.SmoothPlastic, solido())
	for i, dz in ipairs({ -2.19, 2.19 }) do
		bloque(model, "Lateral_" .. i, Vector3.new(1.25, 4.8, 0.22), pos + Vector3.new(0, 0, dz), mueble.Color, Enum.Material.SmoothPlastic, solido())
	end
	local niveles = { -2.28, -0.75, 0.78, 2.28 }
	for i, dy in ipairs(niveles) do
		bloque(model, "Repisa_" .. i, Vector3.new(1.25, 0.24, 4.4), pos + Vector3.new(0, dy, 0), i == 2 and mueble.Color or rgb(224, 207, 248), Enum.Material.SmoothPlastic, solido())
	end
	local coloresLibros = { rgb(255, 172, 201), rgb(162, 224, 199), rgb(255, 215, 145) }
	for i = 1, 3 do
		bloque(
			model,
			"Librito_" .. i,
			Vector3.new(0.8, 1.05, 0.18),
			pos + Vector3.new(-0.08, -1.62, -1.35 + i * 0.24),
			coloresLibros[i],
			Enum.Material.SmoothPlastic
		)
	end
	cilindro(model, "FrascoRosa", 0.82, 0.64, pos + Vector3.new(-0.05, -0.09, -1.1), rgb(248, 170, 200), Enum.Material.Glass)
	cilindro(model, "FrascoLavanda", 0.62, 0.58, pos + Vector3.new(-0.05, 0.01, -0.25), rgb(197, 174, 240), Enum.Material.Glass)
	esfera(model, "Estrellita", Vector3.new(0.42, 0.42, 0.42), pos + Vector3.new(-0.1, 1.32, -1.15), rgb(255, 221, 142), Enum.Material.SmoothPlastic)
	cilindro(model, "Macetita", 0.62, 0.62, pos + Vector3.new(-0.1, 1.27, 0.35), rgb(240, 166, 150), Enum.Material.SmoothPlastic)
	esfera(model, "PlantaMini", Vector3.new(0.75, 0.75, 0.75), pos + Vector3.new(-0.1, 1.82, 0.35), rgb(155, 218, 180), Enum.Material.SmoothPlastic)
	esfera(model, "SquishyMini", Vector3.new(0.82, 0.78, 0.82), pos + Vector3.new(-0.08, 2.89, 0.3), rgb(255, 188, 212), Enum.Material.SmoothPlastic)
	esfera(model, "OjitoMini", Vector3.new(0.10, 0.14, 0.10), pos + Vector3.new(-0.4, 2.93, 0.12), rgb(89, 61, 108), Enum.Material.SmoothPlastic)
	model.PrimaryPart = media
	return model
end

function Constructores.ButacaFresa(mueble)
	local model = Instance.new("Model")
	local pos = mueble.Posicion
	local base = cilindro(model, "BaseButaca", 1.15, 3.0, pos + Vector3.new(0, 0.575, 0), rgb(225, 134, 170), Enum.Material.SmoothPlastic, solido())
	esfera(model, "AsientoEsponjoso", Vector3.new(2.85, 0.9, 2.85), pos + Vector3.new(0, 1.35, 0), rgb(246, 166, 194), Enum.Material.Fabric, solido())
	esfera(model, "RespaldoRedondo", Vector3.new(3.0, 2.9, 1.15), pos + Vector3.new(0, 2.25, 1.05), rgb(242, 158, 186), Enum.Material.Fabric, solido())
	esfera(model, "BrazoIzq", Vector3.new(0.95, 1.15, 2.1), pos + Vector3.new(-1.25, 1.75, 0.05), rgb(255, 194, 212), Enum.Material.Fabric, solido())
	esfera(model, "BrazoDer", Vector3.new(0.95, 1.15, 2.1), pos + Vector3.new(1.25, 1.75, 0.05), rgb(255, 194, 212), Enum.Material.Fabric, solido())
	esfera(model, "CojinCrema", Vector3.new(1.1, 0.5, 1.0), pos + Vector3.new(-0.35, 2.05, 0.15), rgb(255, 236, 223), Enum.Material.Fabric)
	esfera(model, "BotónFresa", Vector3.new(0.28, 0.28, 0.28), pos + Vector3.new(0, 3.55, 0.72), rgb(255, 224, 160), Enum.Material.SmoothPlastic)
	model.PrimaryPart = base
	return model
end

CasaMuebles.Constructores = Constructores

function CasaMuebles.colocar(mueble, parent)
	if type(mueble) ~= "table" or typeof(parent) ~= "Instance" then
		return nil, "datos_invalidos"
	end
	local constructor = Constructores[mueble.Constructor]
	if not constructor then
		return nil, "constructor_desconocido"
	end
	local old = parent:FindFirstChild("Mueble_" .. mueble.id)
	if old then
		old:Destroy()
	end
	local ok, model = pcall(constructor, mueble)
	if not ok or not model then
		return nil, tostring(model)
	end
	model.Name = "Mueble_" .. mueble.id
	model:SetAttribute("MuebleId", mueble.id)
	model:SetAttribute("Precio", mueble.precio)
	model:SetAttribute("Constructor", mueble.Constructor)
	model:SetAttribute("Colocado", true)
	model:SetAttribute("Zona", CasaCatalogo.Zona)
	model.WorldPivot = CFrame.new(mueble.Posicion)
	model.Parent = parent
	return model
end

function CasaMuebles.sincronizar(mueblesComprados, parent)
	if typeof(parent) ~= "Instance" then
		return {}
	end
	for _, child in ipairs(parent:GetChildren()) do
		if child:IsA("Model") and child:GetAttribute("MuebleId") then
			child:Destroy()
		end
	end
	local colocados = {}
	for _, muebleId in ipairs(CasaCatalogo.Orden) do
		if type(mueblesComprados) == "table" and mueblesComprados[muebleId] == true then
			local model = CasaMuebles.colocar(CasaCatalogo.Muebles[muebleId], parent)
			if model then
				colocados[muebleId] = true
			end
		end
	end
	return colocados
end

function CasaMuebles.inspeccionar(parent)
	local ids = {}
	if typeof(parent) ~= "Instance" then
		return ids
	end
	for _, child in ipairs(parent:GetChildren()) do
		if child:IsA("Model") and child:GetAttribute("Colocado") == true then
			ids[#ids + 1] = tostring(child:GetAttribute("MuebleId"))
		end
	end
	table.sort(ids)
	return ids
end

return CasaMuebles
