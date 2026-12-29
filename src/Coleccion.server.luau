-- Coleccion
-- Servidor autoritativo de la prueba 2:
--   * recogida fisica validada contra el catalogo y el perfil cargado;
--   * monedas acumuladas solo en el servidor segun las rarezas exhibidas;
--   * HUD y avisos salen del servidor; no existe remoto cliente->servidor de premios;
--   * guardado por UserId mediante Guardado (DataStore real o simulacion de sesion).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local Guardado = require(ServerScriptService:WaitForChild("Guardado"))

local guardado = Guardado.nuevo()
local root = workspace:WaitForChild("SquishyMiniatura")
local collectibleFolder = root:WaitForChild("Coleccionables")
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local estadoHUD = dataFolder:WaitForChild("EstadoHUD") :: RemoteEvent
local avisoRecogida = dataFolder:WaitForChild("AvisoRecogida") :: RemoteEvent
local perfilEvent = ServerStorage:WaitForChild("SquishyEventos"):WaitForChild("PerfilActualizado") :: BindableEvent
local plantillas = ServerStorage:WaitForChild("SquishyMiniaturaPlantillas")

local sesiones = {}
local activos = {}
local startedAt = os.clock()

for _, model in ipairs(collectibleFolder:GetChildren()) do
	if model:IsA("Model") then
		local id = model:GetAttribute("CatalogoId")
		local item = type(id) == "string" and Catalogo.Obtener(id) or nil
		local body = model.PrimaryPart or model:FindFirstChild("Cuerpo")
		if item and body and body:IsA("BasePart") then
			local entry = {
				item = item,
				model = model,
				body = body,
				basePosition = model:GetAttribute("PosicionBase") or body.Position,
				phase = model:GetAttribute("Fase") or 0,
				amp = model:GetAttribute("AmplitudBob") or 0.3,
				bobSpeed = model:GetAttribute("VelocidadBob") or 2.1,
				spin = model:GetAttribute("VelocidadGiro") or 40,
				collected = false,
				legendLight = model:FindFirstChild("LuzLegendaria", true),
			}
			model:SetAttribute("Recolectado", false)
			activos[id] = entry
		end
	end
end

local function calcularIngreso(perfil)
	local total = 0
	for id, owned in pairs(perfil.owned) do
		if owned == true then
			local item = Catalogo.Obtener(id)
			if item then
				total += Catalogo.Rarezas[item.rareza].ingresoPorMinuto
			end
		end
	end
	return total
end

local function contarColeccion(perfil)
	local total = 0
	for _, owned in pairs(perfil.owned) do
		if owned == true then
			total += 1
		end
	end
	return total
end

local function listarPendientes(perfil)
	local pendientes = {}
	for _, rareza in ipairs(Catalogo.OrdenRarezas) do
		pendientes[rareza] = {}
	end
	for _, item in ipairs(Catalogo.Lista) do
		if perfil.owned[item.id] ~= true then
			table.insert(pendientes[item.rareza], item.nombre)
		end
	end
	return pendientes
end

local function diagnosticoGuardado()
	local d = guardado:Diagnostico()
	return {
		modo = d.modo,
		estado = d.estado,
		motivo = d.motivo,
		persisteEntreReinicios = d.persisteEntreReinicios,
		guardados = d.guardados,
		cargas = d.cargas,
	}
end

local function enviarEstado(session)
	if not session.ready or session.player.Parent == nil then
		return
	end
	local perfil = session.profile
	local conteo = contarColeccion(perfil)
	estadoHUD:FireClient(session.player, {
		perfilListo = true,
		coleccion = conteo,
		total = Catalogo.Total,
		monedas = math.floor(perfil.coins + 1e-9),
		ingresoPorMinuto = session.income,
		pendientes = listarPendientes(perfil),
		guardado = diagnosticoGuardado(),
	})
	session.lastCoinSent = math.floor(perfil.coins + 1e-9)
end

local function programarGuardado(session)
	session.needsSave = true
	if session.saving or not session.ready then
		return
	end
	session.saving = true
	task.spawn(function()
		while session.needsSave and session.ready do
			session.needsSave = false
			local ok, info = guardado:Guardar(session.userId, session.profile)
			if not ok then
				session.ultimoErrorGuardado = tostring(info)
				warn("[Squishy][Guardado] No se pudo guardar: " .. tostring(info))
			else
				session.ultimoErrorGuardado = nil
				session.ultimoGuardado = os.clock()
			end
		end
		session.saving = false
	end)
end

local function publicarPerfil(session)
	local owned = {}
	for id, value in pairs(session.profile.owned) do
		if value == true then
			owned[id] = true
		end
	end
	perfilEvent:Fire(session.player, owned)
end

local function playGlowBurst(position, item)
	local holder = Instance.new("Part")
	holder.Name = "DestelloSquishy"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.1, 0.1, 0.1)
	holder.Position = position
	holder.Parent = workspace

	local light = Instance.new("PointLight")
	light.Color = item.acento
	light.Brightness = 3.0
	light.Range = 11
	light.Shadows = false
	light.Parent = holder

	local colors = { item.acento, item.primario }
	for i = 1, 2 do
		local wave = Instance.new("Part")
		wave.Name = "OndaSquishy"
		wave.Shape = Enum.PartType.Ball
		wave.Material = Enum.Material.Neon
		wave.Color = colors[i]
		wave.Size = Vector3.new(0.5, 0.5, 0.5)
		wave.Transparency = 0.1
		wave.Position = position
		wave.Anchored = true
		wave.CanCollide = false
		wave.CanQuery = false
		wave.CanTouch = false
		wave.Parent = workspace
		local finalSize = 2.8 + i * 0.9
		TweenService:Create(wave, TweenInfo.new(0.32 + i * 0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(finalSize, finalSize, finalSize),
			Transparency = 1,
		}):Play()
		Debris:AddItem(wave, 0.45)
	end
	TweenService:Create(light, TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Brightness = 0,
	}):Play()
	Debris:AddItem(holder, 0.4)
end

local function otorgar(session, item, position, opciones)
	opciones = opciones or {}
	if not session.ready or session.player.Parent == nil then
		return false, "sin_sesion"
	end
	if Catalogo.Obtener(item.id) ~= item then
		return false, "fuera_de_catalogo"
	end
	if session.profile.owned[item.id] == true then
		return false, "duplicado"
	end

	session.profile.owned[item.id] = true
	session.income = calcularIngreso(session.profile)

	local entry = activos[item.id]
	if entry and not entry.collected then
		entry.collected = true
		entry.model:SetAttribute("Recolectado", true)
		entry.model:Destroy()
	end

	if not opciones.silencioso then
		local entryPosition = position or item.posicion
		playGlowBurst(entryPosition, item)
		avisoRecogida:FireClient(session.player, {
			id = item.id,
			nombre = item.nombre,
			rareza = item.rareza,
			ingresoPorMinuto = Catalogo.Rarezas[item.rareza].ingresoPorMinuto,
		})
	end
	publicarPerfil(session)
	enviarEstado(session)
	programarGuardado(session)
	return true, "otorgado"
end

local function iniciarSesion(player)
	local userId = player.UserId
	local session = {
		player = player,
		userId = userId,
		ready = false,
		profile = Guardado.nuevoPerfil(),
		income = 0,
		lastCoinSent = -1,
		lastAccrual = os.clock(),
		lastAutoSave = os.clock(),
		needsSave = false,
		saving = false,
	}
	sesiones[userId] = session
	task.spawn(function()
		local perfil, ok, info = guardado:Cargar(userId)
		if sesiones[userId] ~= session or player.Parent == nil then
			return
		end
		if not ok or not perfil then
			session.errorCarga = tostring(info)
			warn("[Squishy][Guardado] No se pudo cargar el perfil: " .. tostring(info))
			estadoHUD:FireClient(player, {
				perfilListo = false,
				error = "No se pudo cargar el perfil. Intenta de nuevo.",
				guardado = diagnosticoGuardado(),
			})
			return
		end
		session.profile = perfil
		session.income = calcularIngreso(perfil)
		session.ready = true
		session.lastAccrual = os.clock()
		session.lastAutoSave = os.clock()
		session.infoCarga = info
		publicarPerfil(session)
		enviarEstado(session)
	end)
end

local function cajaPersonaje(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	local ok, cf, size = pcall(function()
		return character:GetBoundingBox()
	end)
	if not ok or not cf or not size then
		return nil
	end
	return { center = cf.Position, half = size * 0.5 }
end

local function tocaModelo(entry, box, position)
	local half = entry.halfSize
	if not half then
		local ok, size = pcall(function()
			return entry.model:GetExtentsSize()
		end)
		half = (ok and size and size * 0.5) or Vector3.new(1.2, 1.2, 1.2)
		entry.halfSize = half
	end
	local radius = math.max(half.X, half.Z) * 0.85
	local min = box.center - box.half
	local max = box.center + box.half
	local closest = Vector3.new(
		math.clamp(position.X, min.X, max.X),
		math.clamp(position.Y, min.Y, max.Y),
		math.clamp(position.Z, min.Z, max.Z)
	)
	return (closest - position).Magnitude <= radius
end

Players.PlayerAdded:Connect(iniciarSesion)
for _, player in ipairs(Players:GetPlayers()) do
	iniciarSesion(player)
end

Players.PlayerRemoving:Connect(function(player)
	local session = sesiones[player.UserId]
	if not session then
		return
	end
	if session.ready then
		local ok, info = guardado:Guardar(session.userId, session.profile)
		if not ok then
			warn("[Squishy][Guardado] No se pudo guardar al salir: " .. tostring(info))
		end
	end
	sesiones[player.UserId] = nil
end)

game:BindToClose(function()
	for _, session in pairs(sesiones) do
		if session.ready then
			guardado:Guardar(session.userId, session.profile)
		end
	end
end)

RunService.Heartbeat:Connect(function(deltaTime)
	local now = os.clock() - startedAt
	local boxes = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local box = cajaPersonaje(character)
		if box then
			boxes[player.UserId] = box
		end
	end

	-- Animacion y recogida fisica validada en el servidor.
	for _, entry in pairs(activos) do
		if not entry.collected and entry.model.Parent then
			local y = entry.basePosition.Y + math.sin(now * entry.bobSpeed + entry.phase) * entry.amp
			local angle = now * math.rad(entry.spin) + entry.phase
			local cf = CFrame.new(entry.basePosition.X, y, entry.basePosition.Z) * CFrame.Angles(0, angle, 0)
			entry.model:PivotTo(cf)
			if entry.legendLight and entry.legendLight.Parent then
				entry.legendLight.Brightness = 3.45 + math.sin(now * 4.6 + entry.phase) * 1.05
			end
			for userId, box in pairs(boxes) do
				local session = sesiones[userId]
				if session and session.ready and session.profile.owned[entry.item.id] ~= true then
					if tocaModelo(entry, box, cf.Position) then
						otorgar(session, entry.item, cf.Position)
						break
					end
				end
			end
		end
	end

	-- Monedas: solo el servidor calcula el devengo fractional; el HUD recibe enteros.
	-- dt no se usa para el devengo porque os.clock mide tiempo real aunque el frame tarde.
	for _, session in pairs(sesiones) do
		if session.ready and session.player.Parent ~= nil then
			local elapsed = os.clock() - session.lastAccrual
			session.lastAccrual = os.clock()
			if elapsed > 0 and elapsed < 5 then
				session.profile.coins += session.income * elapsed / 60
			end
			local whole = math.floor(session.profile.coins + 1e-9)
			if whole ~= session.lastCoinSent then
				enviarEstado(session)
			end
			if os.clock() - session.lastAutoSave >= 60 then
				session.lastAutoSave = os.clock()
				programarGuardado(session)
			end
		end
	end
end)

--------------------------------------------------------------------------------
-- Herramientas de prueba SOLO de servidor en Studio. No se replican al cliente
-- y no existe ningun RemoteEvent que las invoque.
--------------------------------------------------------------------------------
local function sesionDe(userId)
	if userId and sesiones[userId] then
		return sesiones[userId]
	end
	for _, session in pairs(sesiones) do
		return session
	end
	return nil
end

local debugApi
if RunService:IsStudio() then
	debugApi = {
		Estado = function(userId)
			local session = sesionDe(userId)
			if not session then
				return { error = "sin_sesion" }
			end
			return {
				userId = session.userId,
				perfilListo = session.ready,
				guardado = guardado:Diagnostico(),
				infoCarga = session.infoCarga,
				monedasExactas = session.ready and session.profile.coins or nil,
				monedasMostradas = session.ready and math.floor(session.profile.coins + 1e-9) or nil,
				ingresoPorMinuto = session.ready and session.income or nil,
				coleccion = session.ready and contarColeccion(session.profile) or 0,
				owned = session.ready and session.profile.owned or {},
				activosEnMundo = (function()
					local n = 0
					for _, entry in pairs(activos) do
						if not entry.collected and entry.model.Parent then
							n += 1
						end
					end
					return n
				end)(),
			}
		end,
		LlenarColeccion = function(userId)
			local session = sesionDe(userId)
			if not session or not session.ready then
				return { ok = false, error = "sesion_no_lista" }
			end
			for _, item in ipairs(Catalogo.Lista) do
				session.profile.owned[item.id] = true
				local entry = activos[item.id]
				if entry and not entry.collected then
					entry.collected = true
					entry.model:Destroy()
				end
			end
			session.income = calcularIngreso(session.profile)
			session.lastAccrual = os.clock()
			session.lastCoinSent = -1
			publicarPerfil(session)
			enviarEstado(session)
			programarGuardado(session)
			return {
				ok = true,
				coleccion = contarColeccion(session.profile),
				ingresoPorMinuto = session.income,
				monedas = session.profile.coins,
			}
		end,
		ProbarGuardadoIntegrado = function(userId)
			local session = sesionDe(userId)
			if not session or not session.ready then
				return { ok = false, error = "sesion_no_lista" }
			end
			session.ready = false
			while session.saving do
				task.wait()
			end
			local esperadoOwned = {}
			for id, value in pairs(session.profile.owned) do
				if value == true then
					esperadoOwned[id] = true
				end
			end
			local esperadas = session.profile.coins
			local okSave, infoSave = guardado:Guardar(session.userId, session.profile)
			if not okSave then
				session.ready = true
				return { ok = false, fase = "guardar", error = tostring(infoSave) }
			end
			-- Borra la copia viva para obligar a reconstruirla desde el almacen.
			session.profile = Guardado.nuevoPerfil()
			session.income = 0
			local cargado, okLoad, infoLoad = guardado:Cargar(session.userId)
			if not okLoad or not cargado then
				session.ready = true
				return { ok = false, fase = "cargar", error = tostring(infoLoad) }
			end
			session.profile = cargado
			session.income = calcularIngreso(cargado)
			session.ready = true
			session.lastAccrual = os.clock()
			session.lastAutoSave = os.clock()
			session.lastCoinSent = -1
			local restaurado = {
				owned = 0,
				todosCoinciden = true,
			}
			for _, item in ipairs(Catalogo.Lista) do
				if cargado.owned[item.id] == true then
					restaurado.owned += 1
				end
				if (cargado.owned[item.id] == true) ~= (esperadoOwned[item.id] == true) then
					restaurado.todosCoinciden = false
				end
			end
			publicarPerfil(session)
			enviarEstado(session)
			return {
				ok = true,
				modo = guardado.modo,
				guardado = infoSave,
				carga = infoLoad,
				ownedEsperado = (function()
					local n = 0
					for _ in pairs(esperadoOwned) do n += 1 end
					return n
				end)(),
				ownedRestaurado = restaurado.owned,
				todosCoinciden = restaurado.todosCoinciden,
				monedasAntes = esperadas,
				monedasDespues = cargado.coins,
				diferenciaMonedas = cargado.coins - esperadas,
				ingresoRestaurado = session.income,
			}
		end,
		DiagnosticoGuardado = function()
			return guardado:Diagnostico()
		end,
	}

	-- Puente de pruebas server-only. Vive en ServerStorage (no se replica al cliente).
	-- No existe ningun RemoteEvent/BindableEvent cliente->servidor para premios.
	local puente = ServerStorage:FindFirstChild("SquishyDebug")
	if puente then
		puente:Destroy()
	end
	puente = Instance.new("BindableFunction")
	puente.Name = "SquishyDebug"
	puente.Parent = ServerStorage
	puente.OnInvoke = function(accion, userId)
		if accion == "Estado" then
			return debugApi.Estado(userId)
		elseif accion == "LlenarColeccion" then
			return debugApi.LlenarColeccion(userId)
		elseif accion == "ProbarGuardadoIntegrado" then
			return debugApi.ProbarGuardadoIntegrado(userId)
		elseif accion == "DiagnosticoGuardado" then
			return debugApi.DiagnosticoGuardado()
		end
		return { ok = false, error = "accion_desconocida" }
	end
end
