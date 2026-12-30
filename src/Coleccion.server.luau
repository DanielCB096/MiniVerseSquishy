-- Coleccion — servidor autoritativo de la prueba 3.
-- Reúne perfiles, aparición rotativa, recogida, monedas, tienda, pista temporal,
-- ruta alta y reto diario. Todo el estado del jugador se modifica aquí.
-- El cliente solo recibe snapshots y envía solicitudes de compra/reclamo por ID.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Catalogo = require(ReplicatedStorage:WaitForChild("CatalogoSquishys"))
local ZonasCocina = require(ReplicatedStorage:WaitForChild("ZonasCocina"))
local ZonasZoo = require(ReplicatedStorage:WaitForChild("ZonasZoo"))
local ZonasGranja = require(ReplicatedStorage:WaitForChild("ZonasGranja"))
local ZonasEscuela = require(ReplicatedStorage:WaitForChild("ZonasEscuela"))
local MinijuegosCatalogo = require(ReplicatedStorage:WaitForChild("MinijuegosCatalogo"))
local EscuelaDatos = require(ServerScriptService:WaitForChild("EscuelaDatos"))
local TiendaCatalogo = require(ReplicatedStorage:WaitForChild("TiendaCatalogo"))
local RetosDiarios = require(ReplicatedStorage:WaitForChild("RetosDiarios"))
local CasaCatalogo = require(ReplicatedStorage:WaitForChild("CasaCatalogo"))
local Guardado = require(ServerScriptService:WaitForChild("Guardado"))
local Apariciones = require(ServerScriptService:WaitForChild("Apariciones"))
local CasaMuebles = require(ServerScriptService:WaitForChild("CasaMuebles"))
local MinijuegosCampo = require(ServerScriptService:WaitForChild("MinijuegosCampo"))
local MinijuegosPreguntas = require(ServerScriptService:WaitForChild("MinijuegosPreguntas"))
local MinijuegosBusqueda = require(ServerScriptService:WaitForChild("MinijuegosBusqueda"))
local MinijuegosDeporte = require(ServerScriptService:WaitForChild("MinijuegosDeporte"))

-- En Studio se puede aislar una sesión de QA en un almacén propio mediante el
-- atributo temporal Workspace.AlmacenPrueba (o el histórico AlmacenPruebaAudio).
-- Sin ese atributo (y siempre fuera de Studio) se usa el DataStore de producción.
local opcionesGuardado = nil
if RunService:IsStudio() then
	local almacenPrueba = workspace:GetAttribute("AlmacenPrueba") or workspace:GetAttribute("AlmacenPruebaAudio")
	if type(almacenPrueba) == "string" and string.match(almacenPrueba, "^SquishyMiniatura_QA_[%w_]+$") then
		opcionesGuardado = { nombreAlmacen = almacenPrueba }
	end
end
local guardado = Guardado.nuevo(opcionesGuardado)
local root = workspace:WaitForChild("SquishyMiniatura")
local collectibleFolder = root:WaitForChild("Coleccionables")
local zooFolder = root:WaitForChild("Zoo"):WaitForChild("Coleccionables")
local granjaFolder = root:WaitForChild("Granja"):WaitForChild("Coleccionables")
local escuelaFolder = root:WaitForChild("Escuela"):WaitForChild("Coleccionables")
local casaFolder = root:WaitForChild("MiniCasa"):WaitForChild("Colocados")
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")

local function obtenerRemote(nombre)
	local existing = dataFolder:FindFirstChild(nombre)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = nombre
	remote.Parent = dataFolder
	return remote
end

local estadoHUD = obtenerRemote("EstadoHUD")
local avisoRecogida = obtenerRemote("AvisoRecogida")
local comprarRemoto = obtenerRemote("Comprar")
local resultadoCompra = obtenerRemote("ResultadoCompra")
local reclamarRetoRemoto = obtenerRemote("ReclamarReto")
local avisoReto = obtenerRemote("AvisoReto")
local comprarMuebleRemoto = obtenerRemote("ComprarMueble")
local resultadoMueble = obtenerRemote("ResultadoMueble")
local sonidoZoo = obtenerRemote("SonidoZoo")
local accionCampo = obtenerRemote("AccionCampo")
local resultadoCampo = obtenerRemote("ResultadoCampo")
local sonidoCampo = obtenerRemote("SonidoCampo")
local accionEscuela = obtenerRemote("AccionEscuela")
local resultadoEscuela = obtenerRemote("ResultadoEscuela")
local preguntaEscuela = obtenerRemote("PreguntaEscuela")
local sonidoEscuela = obtenerRemote("SonidoEscuela")

local eventos = ServerStorage:WaitForChild("SquishyEventos")
local perfilEvent = eventos:WaitForChild("PerfilActualizado") :: BindableEvent
local cojinPisado = eventos:WaitForChild("CojinPisado") :: BindableEvent

local motor = Apariciones.nuevo({ zonaId = "cocina" })
local zonaZoo = ZonasZoo.ZonaActiva()
local motorZoo = Apariciones.nuevo({
	zonaId = "zoo",
	zona = zonaZoo,
	folder = zooFolder,
	plantillas = ServerStorage:WaitForChild("ZooPlantillas"),
})
local zonaGranja = ZonasGranja.ZonaActiva()
local motorGranja = Apariciones.nuevo({
	zonaId = "granja",
	zona = zonaGranja,
	folder = granjaFolder,
	plantillas = ServerStorage:WaitForChild("GranjaPlantillas"),
})
local zonaEscuela = ZonasEscuela.ZonaActiva()
local motorEscuela = Apariciones.nuevo({
	zonaId = "escuela",
	zona = zonaEscuela,
	folder = escuelaFolder,
	plantillas = ServerStorage:WaitForChild("EscuelaPlantillas"),
})
local motores = { motor, motorZoo, motorGranja, motorEscuela }
local creadosIniciales = motor:iniciar()
local creadosZoo = motorZoo:iniciar()
local creadosGranja = motorGranja:iniciar()
local creadosEscuela = motorEscuela:iniciar()
local motorCampo = MinijuegosCampo.nuevo({
	catalogo = MinijuegosCatalogo,
	carpeta = root:WaitForChild("Granja"):WaitForChild("Minijuegos"),
})
local motorPreguntas = MinijuegosPreguntas.nuevo({ datos = EscuelaDatos })
local motorBusqueda = MinijuegosBusqueda.nuevo({ datos = EscuelaDatos })
local motorDeporte = MinijuegosDeporte.nuevo({ datos = EscuelaDatos })
local sesiones = {}
local zona = ZonasCocina.ZonaActiva()

-- Pistas de mundo de la escuela. El motor genérico solo usa ids; los prompts
-- viven en el mapa y se enlazan aquí, nunca confían en distancias del cliente.
local estacionesEscuela = {}
local promptsEscuela = {}
local pistasEscuela = {}
local promptsPistaEscuela = {}
local pistaDefEscuela = {}
for _, def in pairs(EscuelaDatos.Busquedas) do
	for _, pista in ipairs(def.pistas or {}) do
		pistaDefEscuela[pista.id] = pista
	end
end
local escuelaModel = root:WaitForChild("Escuela")
for _, part in ipairs(escuelaModel:WaitForChild("Minijuegos"):GetDescendants()) do
	if part:IsA("BasePart") then
		local id = part:GetAttribute("EstacionEscuela")
		if type(id) == "string" and EscuelaDatos.Estaciones[id] and estacionesEscuela[id] == nil then
			estacionesEscuela[id] = part
			local prompt = part:FindFirstChild("PromptEscuela", true)
			if prompt and prompt:IsA("ProximityPrompt") then
				promptsEscuela[id] = prompt
			end
		end
	end
end
for _, part in ipairs(escuelaModel:WaitForChild("Pistas"):GetChildren()) do
	if part:IsA("BasePart") then
		local id = part:GetAttribute("PistaEscuela")
		if type(id) == "string" and pistaDefEscuela[id] and pistasEscuela[id] == nil then
			pistasEscuela[id] = part
			local prompt = part:FindFirstChild("PromptPista", true)
			if prompt and prompt:IsA("ProximityPrompt") then
				promptsPistaEscuela[id] = prompt
			end
		end
	end
end

local RANGO_RAREZA = {
	Comun = 1,
	Raro = 2,
	Epico = 3,
	Legendario = 4,
}

local function claveUpgrade(productoId)
	if productoId == "trampolin_mejor" then
		return "trampolinMejor"
	elseif productoId == "acceso_zona_alta" then
		return "accesoZonaAlta"
	end
	return nil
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

local function contarColeccionZona(perfil, zonaId)
	local total = 0
	for _, item in ipairs(Catalogo.PorZona[zonaId] or {}) do
		if perfil.owned[item.id] == true then
			total += 1
		end
	end
	return total
end

local function listarPendientes(perfil, zonaId)
	zonaId = zonaId or "cocina"
	local pendientes = {}
	for _, rareza in ipairs(Catalogo.OrdenRarezas) do
		pendientes[rareza] = {}
	end
	for _, item in ipairs(Catalogo.PorZona[zonaId] or {}) do
		if perfil.owned[item.id] ~= true then
			table.insert(pendientes[item.rareza], item.nombre)
		end
	end
	return pendientes
end

local function diagnosticoGuardado(session)
	if session and (session.degradado or session.ultimoErrorGuardado) then
		local d = guardado:Diagnostico()
		return {
			modo = "DataStore",
			estado = session.degradado and "temporal_sin_guardado" or "error_escritura_reintentando",
			motivo = session.degradado and session.motivoGuardado or session.ultimoErrorGuardado,
			persisteEntreReinicios = false,
			guardados = d.guardados,
			cargas = d.cargas,
			version = 4,
			temporal = true,
		}
	end
	local d = guardado:Diagnostico()
	return {
		modo = d.modo,
		estado = d.estado,
		motivo = d.motivo,
		persisteEntreReinicios = d.persisteEntreReinicios,
		guardados = d.guardados,
		cargas = d.cargas,
		version = 4,
	}
end

local function aplicarZonaAlta(abierta)
	local cookies = root:FindFirstChild("PasarelaGalletas")
	if not cookies then
		return
	end
	cookies:SetAttribute("Desbloqueada", abierta)
	for _, modelo in ipairs(cookies:GetChildren()) do
		if modelo:IsA("Model") then
			for _, d in ipairs(modelo:GetDescendants()) do
				if d:IsA("BasePart") then
					if d.Name == "Galleta" then
						d.CanCollide = abierta
						d.Transparency = abierta and 0 or 0.62
					else
						d.Transparency = abierta and 0 or 0.72
					end
				end
			end
		end
	end
	local aviso = cookies:FindFirstChild("AvisoZonaAlta")
	if not aviso then
		local primera = cookies:FindFirstChild("GalletaNube_01_Fresa")
		local adornee = primera and primera:FindFirstChild("Galleta")
		if adornee then
			aviso = Instance.new("BillboardGui")
			aviso.Name = "AvisoZonaAlta"
			aviso.Adornee = adornee
			aviso.Size = UDim2.fromOffset(260, 46)
			aviso.StudsOffset = Vector3.new(0, 2.1, 0)
			aviso.AlwaysOnTop = false
			aviso.MaxDistance = 90
			aviso.LightInfluence = 0
			aviso.Parent = cookies
			local etiqueta = Instance.new("TextLabel")
			etiqueta.Size = UDim2.fromScale(1, 1)
			etiqueta.BackgroundColor3 = Color3.fromRGB(255, 247, 232)
			etiqueta.BackgroundTransparency = 0.08
			etiqueta.BorderSizePixel = 0
			etiqueta.Text = "ZONA ALTA BLOQUEADA\nDesbloquea las galletas en la tienda"
			etiqueta.Font = Enum.Font.GothamBold
			etiqueta.TextSize = 14
			etiqueta.TextColor3 = Color3.fromRGB(127, 80, 124)
			etiqueta.TextWrapped = true
			etiqueta.Parent = aviso
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 14)
			corner.Parent = etiqueta
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(255, 197, 118)
			stroke.Thickness = 2
			stroke.Parent = etiqueta
		end
	end
	if aviso then
		aviso.Enabled = not abierta
	end
end

local function objetivoPista(session, ahora)
	if not session.pista then
		return nil
	end
	if ahora >= session.pista.expiraEn then
		session.pista = nil
		return nil
	end
	local mejor = nil
	local mejorRango = -1
	local hrp = session.player.Character and session.player.Character:FindFirstChild("HumanoidRootPart")
	for _, motorActivo in ipairs(motores) do
		local objetivo = motorActivo:objetivoMasRaro()
		if objetivo then
			local rango = RANGO_RAREZA[objetivo.item.rareza]
			if rango > mejorRango then
				mejor = objetivo
				mejorRango = rango
			elseif rango == mejorRango and hrp and mejor then
				local dNueva = (objetivo.punto.posicion - hrp.Position).Magnitude
				local dActual = (mejor.punto.posicion - hrp.Position).Magnitude
				if dNueva < dActual then
					mejor = objetivo
				end
			end
		end
	end
	return mejor
end

local function resumenEscuela(perfil, ahora)
	local preguntas = motorPreguntas:Instantanea(perfil, ahora)
	local busqueda = motorBusqueda:Instantanea(perfil, ahora)
	local deporte = motorDeporte:Instantanea(perfil, ahora)
	local pistaDef = EscuelaDatos.Busquedas.pista_escuela
	local totalPistas = tonumber(busqueda.total) or (pistaDef and #pistaDef.pistas) or 5
	return {
		aciertos = preguntas.aciertos or {},
		totalAciertos = preguntas.totalAciertos or 0,
		pista = {
			activa = busqueda.activa == true,
			encontradas = type(busqueda.encontradas) == "table" and busqueda.encontradas or {},
			total = totalPistas,
			completada = busqueda.completada == true,
			restante = busqueda.restante or 0,
			nombre = busqueda.nombre,
		},
		carreras = deporte.carreras or {},
		carreraActiva = deporte.activa == true,
		carreraSiguiente = deporte.siguiente,
		carreraDeporteId = deporte.deporteId,
		carreraRestante = deporte.restante,
	}
end

local function enviarEstado(session)
	if not session.ready or session.player.Parent == nil then
		return
	end
	local ahora = os.clock()
	local perfil = session.profile
	local daily = perfil.daily
	local pista = nil
	if session.pista and ahora < session.pista.expiraEn then
		local objetivo = objetivoPista(session, ahora)
		if objetivo then
			local pos = objetivo.punto.posicion
			pista = {
				activa = true,
				restanteSegundos = math.ceil(session.pista.expiraEn - ahora),
				nombre = objetivo.item.nombre,
				rareza = objetivo.item.rareza,
				posicion = Vector3.new(pos.X, pos.Y, pos.Z),
			}
		else
			pista = {
				activa = true,
				restanteSegundos = math.ceil(session.pista.expiraEn - ahora),
				nombre = "Buscando…",
				rareza = "Comun",
			}
		end
	elseif session.pista and ahora >= session.pista.expiraEn then
		session.pista = nil
	end

	local siguienteEn = motor:proximoRespawn(ahora)
	local activosCount = motor:conteoActivo()
	local siguienteZoo = motorZoo:proximoRespawn(ahora)
	local activosZoo = motorZoo:conteoActivo()
	local siguienteGranja = motorGranja:proximoRespawn(ahora)
	local activosGranja = motorGranja:conteoActivo()
	local siguienteEscuela = motorEscuela:proximoRespawn(ahora)
	local activosEscuela = motorEscuela:conteoActivo()
	local coleccionCocina = contarColeccionZona(perfil, "cocina")
	local coleccionZoo = contarColeccionZona(perfil, "zoo")
	local coleccionGranja = contarColeccionZona(perfil, "granja")
	local coleccionEscuela = contarColeccionZona(perfil, "escuela")
	estadoHUD:FireClient(session.player, {
		perfilListo = true,
		coleccion = contarColeccion(perfil),
		total = Catalogo.TotalGlobal,
		coleccionCocina = coleccionCocina,
		totalCocina = Catalogo.Total,
		coleccionZoo = coleccionZoo,
		totalZoo = Catalogo.TotalZoo,
		coleccionGranja = coleccionGranja,
		totalGranja = Catalogo.TotalGranja,
		coleccionEscuela = coleccionEscuela,
		totalEscuela = Catalogo.TotalEscuela,
		monedas = math.floor(perfil.coins + 1e-9),
		ingresoPorMinuto = session.income,
		pendientes = listarPendientes(perfil, "cocina"),
		pendientesZoo = listarPendientes(perfil, "zoo"),
		guardado = diagnosticoGuardado(session),
		mejoras = {
			trampolinMejor = perfil.upgrades.trampolinMejor == true,
			accesoZonaAlta = perfil.upgrades.accesoZonaAlta == true,
		},
		casa = {
			muebles = (function()
				local copia = {}
				for id, valor in pairs(perfil.casa.muebles) do
					if valor == true then
						copia[id] = true
					end
				end
				return copia
			end)(),
		},
		pista = pista,
		apariciones = {
			activos = activosCount,
			celdas = #motor.celdas,
			puntos = #zona.puntos,
			siguienteEn = siguienteEn and math.ceil(siguienteEn) or 0,
		},
		aparicionesZoo = {
			activos = activosZoo,
			celdas = #motorZoo.celdas,
			puntos = #zonaZoo.puntos,
			siguienteEn = siguienteZoo and math.ceil(siguienteZoo) or 0,
		},
		aparicionesGranja = {
			activos = activosGranja,
			celdas = #motorGranja.celdas,
			puntos = #zonaGranja.puntos,
			siguienteEn = siguienteGranja and math.ceil(siguienteGranja) or 0,
		},
		aparicionesEscuela = {
			activos = activosEscuela,
			celdas = #motorEscuela.celdas,
			puntos = #zonaEscuela.puntos,
			siguienteEn = siguienteEscuela and math.ceil(siguienteEscuela) or 0,
		},
		campo = motorCampo:Instantanea(perfil, os.time()),
		escuela = resumenEscuela(perfil, os.time()),
		daily = {
			dia = daily.dia,
			retoId = session.reto.id,
			nombre = session.reto.nombre,
			descripcion = session.reto.descripcion,
			progreso = daily.progreso,
			meta = daily.meta,
			completado = daily.completado,
			reclamado = daily.premioReclamado,
			premioMonedas = session.reto.premioMonedas,
		},
	})
	session.lastCoinSent = math.floor(perfil.coins + 1e-9)
end

local function programarGuardado(session)
	if session.degradado then
		session.needsSave = false
		return
	end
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

local function prepararRetoDiario(session)
	local hoy = RetosDiarios.DiaServidor()
	local reto = RetosDiarios.SeleccionarParaDia(hoy)
	local perfil = session.profile
	local daily = perfil.daily
	local cambio = false
	if not daily or daily.dia ~= hoy or daily.retoId ~= reto.id then
		perfil.daily = {
			dia = hoy,
			retoId = reto.id,
			progreso = 0,
			meta = reto.meta,
			completado = false,
			premioReclamado = false,
			pisados = {},
		}
		cambio = true
	else
		daily.meta = reto.meta
		if type(daily.pisados) ~= "table" then
			daily.pisados = {}
		end
		if daily.progreso > reto.meta then
			daily.progreso = reto.meta
		end
	end
	session.reto = reto
	return cambio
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

local function registrarProgreso(session, tipoEvento, dato)
	if not session.ready or not session.reto then
		return
	end
	local perfil = session.profile
	local daily = perfil.daily
	local reto = session.reto
	if not daily or daily.dia ~= RetosDiarios.DiaServidor() or daily.retoId ~= reto.id then
		return
	end
	if reto.tipo ~= tipoEvento or daily.completado then
		return
	end
	local antes = daily.progreso
	if tipoEvento == "recolectar" then
		daily.progreso = math.min(daily.meta, daily.progreso + 1)
	elseif tipoEvento == "pisar_cojines" then
		if type(dato) == "string" and daily.pisados[dato] ~= true then
			daily.pisados[dato] = true
			daily.progreso = math.min(daily.meta, daily.progreso + 1)
		end
	elseif tipoEvento == "alcanzar_taza" then
		daily.progreso = daily.meta
	end
	if daily.progreso ~= antes then
		if daily.progreso >= daily.meta then
			daily.completado = true
			avisoReto:FireClient(session.player, {
				tipo = "completado",
				retoId = reto.id,
				nombre = reto.nombre,
				premioMonedas = reto.premioMonedas,
			})
		end
		enviarEstado(session)
		programarGuardado(session)
	end
end

local function otorgar(session, motorActivo, entry, ahora)
	if not session.ready or session.player.Parent == nil then
		return false, "sin_sesion"
	end
	local item = entry.item
	if Catalogo.Obtener(item.id) ~= item then
		return false, "fuera_de_catalogo"
	end
	if motorActivo:entrada(entry.slotId) ~= entry then
		return false, "aparicion_ya_retirada"
	end

	local perfil = session.profile
	local esNuevo = perfil.owned[item.id] ~= true
	local bonus = 0
	local pos = entry.model:GetPivot().Position
	motorActivo:recoger(entry.slotId, ahora)

	perfil.stats.recogidas = (perfil.stats.recogidas or 0) + 1
	if esNuevo then
		perfil.owned[item.id] = true
		session.income = calcularIngreso(perfil)
	else
		bonus = motorActivo.zona.rarezas[item.rareza].bonusRepeticion
		perfil.coins += bonus
		perfil.stats.repeticiones = (perfil.stats.repeticiones or 0) + 1
	end

	playGlowBurst(pos, item)
	avisoRecogida:FireClient(session.player, {
		id = item.id,
		nombre = item.nombre,
		rareza = item.rareza,
		ingresoPorMinuto = Catalogo.Rarezas[item.rareza].ingresoPorMinuto,
		esNuevo = esNuevo,
		bonusMonedas = bonus,
		zona = motorActivo.zonaId,
	})
	if esNuevo then
		publicarPerfil(session)
	end
	registrarProgreso(session, "recolectar", 1)
	enviarEstado(session)
	programarGuardado(session)
	return true, esNuevo and "nuevo" or "repetido"
end

local function procesarCompra(session, productoId)
	if not session.ready then
		return false, "sesion_no_lista"
	end
	if type(productoId) ~= "string" then
		return false, "producto_invalido"
	end
	local producto = TiendaCatalogo.Obtener(productoId)
	if not producto then
		return false, "producto_desconocido"
	end
	local perfil = session.profile
	local upKey = claveUpgrade(productoId)
	if upKey and perfil.upgrades[upKey] == true then
		return false, "ya_comprado"
	end
	-- El precio SIEMPRE es el del catálogo del servidor. Se ignoran argumentos extra.
	if perfil.coins + 1e-9 < producto.precio then
		return false, "monedas_insuficientes"
	end

	perfil.coins = math.max(0, perfil.coins - producto.precio)
	if productoId == "trampolin_mejor" then
		perfil.upgrades.trampolinMejor = true
		session.player:SetAttribute("TrampolinMejor", true)
	elseif productoId == "acceso_zona_alta" then
		perfil.upgrades.accesoZonaAlta = true
		aplicarZonaAlta(true)
	elseif productoId == "pista_raro" then
		session.pista = { expiraEn = os.clock() + (producto.duracionSegundos or 20) }
	end
	enviarEstado(session)
	programarGuardado(session)
	return true, "compra_ok"
end

local function procesarCompraMueble(session, muebleId)
	if not session.ready then
		return false, "sesion_no_lista"
	end
	if type(muebleId) ~= "string" then
		return false, "mueble_invalido"
	end
	local mueble = CasaCatalogo.Obtener(muebleId)
	if not mueble then
		return false, "mueble_desconocido"
	end
	local perfil = session.profile
	if type(perfil.casa) ~= "table" then
		perfil.casa = { muebles = {} }
	end
	if type(perfil.casa.muebles) ~= "table" then
		perfil.casa.muebles = {}
	end
	if perfil.casa.muebles[muebleId] == true then
		return false, "mueble_ya_comprado"
	end
	-- El precio y la posición salen siempre del catálogo del servidor.
	if perfil.coins + 1e-9 < mueble.precio then
		return false, "monedas_insuficientes"
	end
	local model, errorColocacion = CasaMuebles.colocar(mueble, casaFolder)
	if not model then
		warn("[Squishy][Casa] No se pudo colocar " .. tostring(muebleId) .. ": " .. tostring(errorColocacion))
		return false, "colocacion_fallida"
	end
	perfil.coins = math.max(0, perfil.coins - mueble.precio)
	perfil.casa.muebles[muebleId] = true
	enviarEstado(session)
	programarGuardado(session)
	return true, "compra_ok"
end

local function responderCampo(player, resultado)
	if not player.Parent then
		return
	end
	resultadoCampo:FireClient(player, resultado)
	local sonido = "rechazar"
	if resultado.ok then
		if resultado.codigo == "iniciado" then
			sonido = "iniciar"
		elseif resultado.codigo == "regado" then
			sonido = "regar"
		else
			sonido = "completar"
		end
	end
	sonidoCampo:FireClient(player, sonido)
end

local function procesarAccionCampo(player, estacionId, accion)
	local session = sesiones[player.UserId]
	if not session or not session.ready then
		local resultado = { ok = false, codigo = "sesion_no_lista", mensaje = "El perfil aún no está listo." }
		responderCampo(player, resultado)
		return resultado
	end
	local ahoraClock = os.clock()
	if ahoraClock < (session.campoCooldown or 0) then
		local resultado = { ok = false, codigo = "cooldown_rapido", mensaje = "Espera un instante antes de volver a interactuar." }
		responderCampo(player, resultado)
		return resultado
	end
	-- El único contrato del remoto es (estación, acción). Cualquier recompensa,
	-- moneda, cantidad o tiempo extra que mande el cliente se ignora aquí.
	if type(estacionId) ~= "string" or type(accion) ~= "string" then
		session.campoCooldown = ahoraClock + 0.35
		local resultado = { ok = false, codigo = "solicitud_invalida", mensaje = "Solicitud de granja inválida." }
		responderCampo(player, resultado)
		return resultado
	end
	session.campoCooldown = ahoraClock + 0.35
	local def = MinijuegosCatalogo.ObtenerEstacion(estacionId)
	if not def then
		local resultado = { ok = false, codigo = "estacion_desconocida", mensaje = "Esa estación de granja no existe." }
		responderCampo(player, resultado)
		return resultado
	end
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		local resultado = { ok = false, codigo = "sin_personaje", mensaje = "No se encontró tu personaje." }
		responderCampo(player, resultado)
		return resultado
	end
	if (hrp.Position - def.posicion).Magnitude > 12 then
		local resultado = { ok = false, codigo = "lejos", mensaje = "Acércate a la estación de granja para trabajar." }
		responderCampo(player, resultado)
		return resultado
	end
	local resultado = motorCampo:Procesar(session.profile, player.UserId, estacionId, accion, os.time())
	if resultado.ok then
		motorCampo:Refrescar(session.profile, estacionId, os.time())
		enviarEstado(session)
		programarGuardado(session)
	end
	responderCampo(player, resultado)
	return resultado
end

for estacionId, prompt in pairs(motorCampo.prompts) do
	prompt.Triggered:Connect(function(player)
		local session = sesiones[player.UserId]
		if not session or not session.ready then
			return
		end
		local accion = motorCampo:AccionSugerida(session.profile, estacionId, os.time())
		if accion then
			procesarAccionCampo(player, estacionId, accion)
		end
	end)
end

local function rechazoEscuela(player, accion, codigo, mensaje, extra)
	local resultado = {
		ok = false,
		codigo = codigo,
		mensaje = mensaje,
		cerrarPregunta = accion == "responder",
	}
	if type(extra) == "table" then
		for clave, valor in pairs(extra) do
			resultado[clave] = valor
		end
	end
	if player and player.Parent then
		resultadoEscuela:FireClient(player, resultado)
		sonidoEscuela:FireClient(player, "rechazar")
	end
	return resultado
end

local function responderEscuela(player, resultado, sonido)
	if not player or not player.Parent then
		return
	end
	resultadoEscuela:FireClient(player, resultado)
	if sonido then
		sonidoEscuela:FireClient(player, sonido)
	end
end

local function procesarAccionEscuela(player, estacionId, accion, extra)
	local session = sesiones[player.UserId]
	if not session or not session.ready then
		return rechazoEscuela(player, accion, "sesion_no_lista", "El perfil aún no está listo.")
	end
	local ahoraClock = os.clock()
	if ahoraClock < (session.escuelaCooldown or 0) then
		return rechazoEscuela(player, accion, "cooldown_rapido", "Espera un instante antes de volver a interactuar.")
	end
	session.escuelaCooldown = ahoraClock + 0.30
	if type(accion) ~= "string" then
		return rechazoEscuela(player, accion, "accion_invalida", "Acción de escuela inválida.")
	end
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return rechazoEscuela(player, accion, "sin_personaje", "No se encontró tu personaje.")
	end
	local ahoraUnix = os.time()

	if accion == "iniciar" then
		if type(estacionId) ~= "string" then
			return rechazoEscuela(player, accion, "solicitud_invalida", "Estación de escuela inválida.")
		end
		local def = EscuelaDatos.Estaciones[estacionId]
		if not def then
			return rechazoEscuela(player, accion, "estacion_desconocida", "Esa estación de escuela no existe.")
		end
		if (hrp.Position - def.posicion).Magnitude > 12 then
			return rechazoEscuela(player, accion, "lejos", "Acércate a la estación de escuela para trabajar.")
		end
		if def.actividad == "pista" then
			local resultado = motorBusqueda:Iniciar(session.profile, estacionId, ahoraUnix)
			if resultado.ok then
				responderEscuela(player, resultado, "iniciar")
				enviarEstado(session)
				programarGuardado(session)
			else
				responderEscuela(player, resultado, "rechazar")
			end
			return resultado
		elseif def.actividad == "carrera" then
			local resultado = motorDeporte:Iniciar(session.profile, estacionId, ahoraUnix)
			if resultado.ok then
				responderEscuela(player, resultado, "iniciar")
			else
				responderEscuela(player, resultado, "rechazar")
			end
			return resultado
		end
		local resultado = motorPreguntas:Iniciar(session.profile, estacionId, ahoraUnix)
		if resultado.ok then
			responderEscuela(player, resultado, "iniciar")
			if type(resultado.publico) == "table" then
				local payload = resultado.publico
				payload.estacionId = resultado.estacionId
				preguntaEscuela:FireClient(player, payload)
			end
		else
			responderEscuela(player, resultado, "rechazar")
		end
		return resultado
	elseif accion == "responder" then
		if type(estacionId) ~= "string" then
			return rechazoEscuela(player, accion, "solicitud_invalida", "Estación de escuela inválida.")
		end
		local def = EscuelaDatos.Estaciones[estacionId]
		if not def or not EscuelaDatos.Preguntas[def.actividad] then
			return rechazoEscuela(player, accion, "estacion_desconocida", "Esa estación de escuela no existe.")
		end
		if (hrp.Position - def.posicion).Magnitude > 12 then
			motorPreguntas:CerrarSesion(session.profile, "lejos")
			return rechazoEscuela(player, accion, "lejos", "Acércate al pizarrón para responder.")
		end
		local respuesta = type(extra) == "string" and extra or ""
		local resultado = motorPreguntas:Responder(session.profile, estacionId, respuesta, ahoraUnix)
		resultado.cerrarPregunta = true
		if resultado.ok then
			responderEscuela(player, resultado, "completar")
			enviarEstado(session)
			programarGuardado(session)
		else
			responderEscuela(player, resultado, "rechazar")
		end
		return resultado
	elseif accion == "recoger" then
		if type(extra) ~= "string" then
			return rechazoEscuela(player, accion, "pista_invalida", "Pista inválida.")
		end
		local pistaId = extra
		local pistaDef = pistaDefEscuela[pistaId]
		if not pistaDef then
			return rechazoEscuela(player, accion, "pista_desconocida", "Esa pista no existe.")
		end
		if (hrp.Position - pistaDef.posicion).Magnitude > 10 then
			return rechazoEscuela(player, accion, "lejos", "Acércate a la pista para recogerla.")
		end
		local resultado = motorBusqueda:Recoger(session.profile, pistaId, ahoraUnix)
		if resultado.ok then
			local sonido = resultado.codigo == "busqueda_completada" and "completar" or "pista"
			responderEscuela(player, resultado, sonido)
			enviarEstado(session)
			programarGuardado(session)
		else
			responderEscuela(player, resultado, "rechazar")
		end
		return resultado
	end
	return rechazoEscuela(player, accion, "accion_invalida", "Acción de escuela inválida.")
end

for estacionId, prompt in pairs(promptsEscuela) do
	prompt.Triggered:Connect(function(player)
		if sesiones[player.UserId] then
			procesarAccionEscuela(player, estacionId, "iniciar")
		end
	end)
end
for pistaId, prompt in pairs(promptsPistaEscuela) do
	prompt.Triggered:Connect(function(player)
		if sesiones[player.UserId] then
			procesarAccionEscuela(player, nil, "recoger", pistaId)
		end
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
	local half = entry.halfSize or Vector3.new(1.2, 1.2, 1.2)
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
		degradado = false,
		motivoGuardado = nil,
		lastLockRenew = os.clock(),
		pista = nil,
		reto = nil,
		nextEstadoEn = os.clock(),
		lastDiaCheck = os.clock(),
		campoCooldown = 0,
		escuelaCooldown = 0,
	}
	sesiones[userId] = session
	task.spawn(function()
		local perfil, ok, info = guardado:Cargar(userId)
		if sesiones[userId] ~= session or player.Parent == nil then
			return
		end
		if not ok or not perfil then
			session.errorCarga = tostring(info)
			session.degradado = true
			session.motivoGuardado = tostring(info)
			-- DataStore falló o la sesión está bloqueada en otro servidor.
			-- El juego sigue jugable con un perfil temporal y NUNCA escribe encima.
			warn("[Squishy][Guardado] Sesión temporal sin guardado: " .. tostring(info))
			session.profile = Guardado.nuevoPerfil()
			prepararRetoDiario(session)
			session.income = 0
			session.ready = true
			session.lastAccrual = os.clock()
			session.lastAutoSave = os.clock()
			session.infoCarga = { modo = "DataStore", origen = "temporal_sin_guardado", motivo = tostring(info) }
			player:SetAttribute("TrampolinMejor", false)
			player:SetAttribute("ZonaAltaDesbloqueada", false)
			player:SetAttribute("RetoDiarioId", session.reto.id)
			player:SetAttribute("GuardadoTemporal", true)
			aplicarZonaAlta(false)
			CasaMuebles.sincronizar({}, casaFolder)
			motorCampo:Refrescar(session.profile)
			publicarPerfil(session)
			enviarEstado(session)
			return
		end
		session.profile = perfil
		local resetDiario = prepararRetoDiario(session)
		session.income = calcularIngreso(perfil)
		session.ready = true
		session.lastAccrual = os.clock()
		session.lastAutoSave = os.clock()
		session.infoCarga = info
		player:SetAttribute("GuardadoTemporal", false)
		player:SetAttribute("TrampolinMejor", perfil.upgrades.trampolinMejor == true)
		player:SetAttribute("ZonaAltaDesbloqueada", perfil.upgrades.accesoZonaAlta == true)
		player:SetAttribute("RetoDiarioId", session.reto.id)
		aplicarZonaAlta(perfil.upgrades.accesoZonaAlta == true)
		CasaMuebles.sincronizar(perfil.casa.muebles, casaFolder)
		motorCampo:Refrescar(perfil)
		publicarPerfil(session)
		enviarEstado(session)
		if resetDiario or (session.reto and session.profile.updatedAt == nil) then
			programarGuardado(session)
		end
	end)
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
	if session.ready and not session.degradado then
		local ok, info = guardado:Guardar(session.userId, session.profile)
		if not ok then
			warn("[Squishy][Guardado] No se pudo guardar al salir: " .. tostring(info))
		end
	end
	guardado:LiberarBloqueo(player.UserId)
	sesiones[player.UserId] = nil
end)

game:BindToClose(function()
	for _, session in pairs(sesiones) do
		if session.ready and not session.degradado then
			guardado:Guardar(session.userId, session.profile)
		end
		guardado:LiberarBloqueo(session.userId)
	end
end)

comprarRemoto.OnServerEvent:Connect(function(player, productoId)
	-- Solo se toma el ID. Cualquier precio, moneda o cantidad extra se ignora.
	local session = sesiones[player.UserId]
	if not session then
		return
	end
	local ok, motivo = procesarCompra(session, productoId)
	local producto = type(productoId) == "string" and TiendaCatalogo.Obtener(productoId) or nil
	resultadoCompra:FireClient(player, {
		ok = ok,
		productoId = productoId,
		nombre = producto and producto.nombre or nil,
		motivo = motivo,
	})
end)

comprarMuebleRemoto.OnServerEvent:Connect(function(player, muebleId)
	-- Solo viaja el ID; precio, posición y constructor viven en el servidor.
	local session = sesiones[player.UserId]
	if not session then
		return
	end
	local ok, motivo = procesarCompraMueble(session, muebleId)
	local mueble = type(muebleId) == "string" and CasaCatalogo.Obtener(muebleId) or nil
	resultadoMueble:FireClient(player, {
		ok = ok,
		muebleId = type(muebleId) == "string" and muebleId or nil,
		nombre = mueble and mueble.nombre or nil,
		motivo = motivo,
	})
end)

accionCampo.OnServerEvent:Connect(function(player, estacionId, accion)
	-- Solo se leen estación y acción. No se aceptan monedas, recompensas,
	-- cantidades ni tiempos del cliente: todo sale de MinijuegosCatalogo.
	procesarAccionCampo(player, estacionId, accion)
end)

accionEscuela.OnServerEvent:Connect(function(player, estacionId, accion, extra)
	-- La escuela solo acepta id de estación/acción, la opción elegida o el id
	-- de una pista. Monedas, recompensas, tiempos y respuestas correctas no se
	-- leen de argumentos extra; las respuestas viven en EscuelaDatos (servidor).
	procesarAccionEscuela(player, estacionId, accion, extra)
end)

reclamarRetoRemoto.OnServerEvent:Connect(function(player)
	-- No se lee ningún dato del cliente: el progreso y el premio viven en el servidor.
	local session = sesiones[player.UserId]
	if not session or not session.ready then
		return
	end
	local daily = session.profile.daily
	local motivo = nil
	if not daily or not session.reto or daily.dia ~= RetosDiarios.DiaServidor() or daily.retoId ~= session.reto.id then
		motivo = "reto_vencido"
	elseif not daily.completado then
		motivo = "reto_no_completado"
	elseif daily.premioReclamado then
		motivo = "premio_ya_reclamado"
	end
	if motivo then
		avisoReto:FireClient(player, { tipo = "rechazado", motivo = motivo })
		return
	end
	daily.premioReclamado = true
	session.profile.coins += session.reto.premioMonedas
	avisoReto:FireClient(player, {
		tipo = "premio",
		retoId = session.reto.id,
		nombre = session.reto.nombre,
		monedas = session.reto.premioMonedas,
	})
	enviarEstado(session)
	programarGuardado(session)
end)

cojinPisado.Event:Connect(function(player, cojinNombre)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return
	end
	local session = sesiones[player.UserId]
	if session and session.ready then
		registrarProgreso(session, "pisar_cojines", cojinNombre)
	end
end)

RunService.Heartbeat:Connect(function()
	local ahora = os.clock()
	local ahoraUnix = os.time()
	for _, motorActivo in ipairs(motores) do
		motorActivo:animar(ahora)
	end

	local boxes = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local box = cajaPersonaje(player.Character)
		if box then
			boxes[player.UserId] = box
		end
		-- Reto "Alcanza la tapa de la taza": solo cuenta si el personaje está sobre ella.
		local session = sesiones[player.UserId]
		if session and session.ready and session.reto and session.reto.tipo == "alcanzar_taza" then
			local character = player.Character
			local hrp = character and character:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") and hrp.Position.Y >= 24.2 then
				local dx = hrp.Position.X - 21.0
				local dz = hrp.Position.Z + 14.0
				if dx * dx + dz * dz <= 7.3 * 7.3 then
					registrarProgreso(session, "alcanzar_taza", true)
				end
			end
		end
		-- Deporte de escuela: el servidor vigila la posición real del personaje.
		if session and session.ready then
			local character = player.Character
			local hrp = character and character:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") then
				local eventoDeporte = motorDeporte:Actualizar(session.profile, hrp.Position, ahoraUnix)
				if eventoDeporte then
					local sonido = "rechazar"
					if eventoDeporte.ok then
						sonido = eventoDeporte.codigo == "checkpoint" and "checkpoint" or "completar"
					end
					responderEscuela(player, eventoDeporte, sonido)
					if eventoDeporte.codigo == "carrera_completada" or eventoDeporte.codigo == "tiempo_agotado" or eventoDeporte.codigo == "demasiado_rapido" then
						enviarEstado(session)
						programarGuardado(session)
					end
				end
			end
		end
	end

	-- Contacto físico con cualquier aparición activa.
	for _, motorActivo in ipairs(motores) do
		for _, celda in ipairs(motorActivo.celdas) do
			local entry = celda.entry
			if entry and entry.model.Parent then
				local pos = entry.model:GetPivot().Position
				for userId, box in pairs(boxes) do
					local session = sesiones[userId]
					if session and session.ready and tocaModelo(entry, box, pos) then
						otorgar(session, motorActivo, entry, ahora)
						break
					end
				end
			end
		end
	end

	-- Reapariciones cuyo temporizador ya venció.
	local nacidos = {}
	for _, motorActivo in ipairs(motores) do
		for _, entry in ipairs(motorActivo:actualizar(ahora)) do
			table.insert(nacidos, entry)
		end
	end
	if #nacidos > 0 then
		for _, session in pairs(sesiones) do
			if session.ready then
				enviarEstado(session)
			end
		end
	end

	-- Monedas, pista temporal, rotación de día y snapshots periódicos del HUD.
	for _, session in pairs(sesiones) do
		if session.ready and session.player.Parent ~= nil then
			local elapsed = ahora - session.lastAccrual
			session.lastAccrual = ahora
			if elapsed > 0 and elapsed < 5 then
				session.profile.coins += session.income * elapsed / 60
			end
			local whole = math.floor(session.profile.coins + 1e-9)
			if whole ~= session.lastCoinSent then
				enviarEstado(session)
			end
			if session.pista and ahora >= session.pista.expiraEn then
				session.pista = nil
				enviarEstado(session)
			end
			if ahora >= session.nextEstadoEn then
				session.nextEstadoEn = ahora + ((session.pista and 0.2) or 1.0)
				enviarEstado(session)
			end
			if ahora - session.lastDiaCheck >= 5 then
				session.lastDiaCheck = ahora
				if session.reto and session.profile.daily and session.profile.daily.dia ~= RetosDiarios.DiaServidor() then
					prepararRetoDiario(session)
					session.lastCoinSent = -1
					enviarEstado(session)
					programarGuardado(session)
				end
			end
			if not session.degradado and ahora - session.lastLockRenew >= guardado.lockRenovacion then
				session.lastLockRenew = ahora
				local renovado, errRenov = guardado:RenovarBloqueo(session.userId)
				if not renovado then
					session.degradado = true
					session.motivoGuardado = tostring(errRenov)
					session.player:SetAttribute("GuardadoTemporal", true)
					enviarEstado(session)
				end
			end
			if ahora - session.lastAutoSave >= 60 then
				session.lastAutoSave = ahora
				programarGuardado(session)
			end
		end
	end
end)

--------------------------------------------------------------------------------
-- Fixture y diagnóstico SOLO de servidor en Studio. ServerStorage no se replica.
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
			local ahora = os.clock()
			local pista = nil
			if session.pista then
				local objetivo = objetivoPista(session, ahora)
				pista = {
					restanteSegundos = math.ceil(session.pista.expiraEn - ahora),
					objetivoId = objetivo and objetivo.item.id or nil,
					objetivoNombre = objetivo and objetivo.item.nombre or nil,
					objetivoRareza = objetivo and objetivo.item.rareza or nil,
					puntoId = objetivo and objetivo.punto.id or nil,
				}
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
				coleccionCocina = session.ready and contarColeccionZona(session.profile, "cocina") or 0,
				totalCocina = Catalogo.Total,
				coleccionZoo = session.ready and contarColeccionZona(session.profile, "zoo") or 0,
				totalZoo = Catalogo.TotalZoo,
				coleccionGranja = session.ready and contarColeccionZona(session.profile, "granja") or 0,
				totalGranja = Catalogo.TotalGranja,
				coleccionEscuela = session.ready and contarColeccionZona(session.profile, "escuela") or 0,
				totalEscuela = Catalogo.TotalEscuela,
				totalGlobal = Catalogo.TotalGlobal,
				owned = session.ready and session.profile.owned or {},
				upgrades = session.ready and session.profile.upgrades or {},
				casa = session.ready and session.profile.casa or {},
				mueblesColocados = CasaMuebles.inspeccionar(casaFolder),
				stats = session.ready and session.profile.stats or {},
				daily = session.ready and session.profile.daily or nil,
				reto = session.reto,
				pista = pista,
				trampolinAttr = session.player:GetAttribute("TrampolinMejor"),
				impulsos = session.player:GetAttribute("ImpulsosTrampolin") or 0,
				apariciones = motor:instantanea(ahora),
				aparicionesZoo = motorZoo:instantanea(ahora),
				aparicionesGranja = motorGranja:instantanea(ahora),
				aparicionesEscuela = motorEscuela:instantanea(ahora),
				creadosIniciales = creadosIniciales,
				creadosZoo = creadosZoo,
				creadosGranja = creadosGranja,
				creadosEscuela = creadosEscuela,
				campo = session.ready and motorCampo:Instantanea(session.profile, os.time()) or nil,
				escuela = session.ready and resumenEscuela(session.profile, os.time()) or nil,
				escuelaSesion = session.ready and type(session.profile.escuela) == "table" and type(session.profile.escuela.sesion) == "table" and {
					estacionId = session.profile.escuela.sesion.estacionId,
					actividad = session.profile.escuela.sesion.actividad,
					preguntaId = session.profile.escuela.sesion.preguntaId,
					expiraEn = session.profile.escuela.sesion.expiraEn,
				} or nil,
				zonas = { puntos = #zona.puntos, celdas = ZonasCocina.CeldasActivas },
				zonasZoo = { puntos = #zonaZoo.puntos, celdas = #motorZoo.celdas, habitats = { "pradera", "estanque", "selva", "nieve", "cumbre" } },
				zonasGranja = { puntos = #zonaGranja.puntos, celdas = #motorGranja.celdas, areas = { "huerto", "corral", "granero", "estanque", "molino", "cumbre" } },
				zonasEscuela = { puntos = #zonaEscuela.puntos, celdas = #motorEscuela.celdas, areas = { "aula", "biblioteca", "patio", "cancha", "alberca", "campanario" } },
				-- Datos de diseño para que el playtest pueda contrastarlos con el runtime.
				pesosRareza = (function()
					local t = {}
					for _, key in ipairs(Catalogo.OrdenRarezas) do
						t[key] = zona.rarezas[key].peso
					end
					return t
				end)(),
				historial = motor.historial,
				historialZoo = motorZoo.historial,
			}
		end,
		LlenarColeccion = function(userId)
			local session = sesionDe(userId)
			if not session or not session.ready then
				return { ok = false, error = "sesion_no_lista" }
			end
			for _, item in ipairs(Catalogo.Lista) do
				session.profile.owned[item.id] = true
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
		LlenarZoo = function(userId)
			local session = sesionDe(userId)
			if not session or not session.ready then
				return { ok = false, error = "sesion_no_lista" }
			end
			for _, item in ipairs(Catalogo.ZooLista) do
				session.profile.owned[item.id] = true
			end
			session.income = calcularIngreso(session.profile)
			session.lastAccrual = os.clock()
			session.lastCoinSent = -1
			publicarPerfil(session)
			enviarEstado(session)
			programarGuardado(session)
			return {
				ok = true,
				coleccionZoo = contarColeccionZona(session.profile, "zoo"),
				ingresoPorMinuto = session.income,
			}
		end,
		LlenarGranja = function(userId)
			local session = sesionDe(userId)
			if not session or not session.ready then
				return { ok = false, error = "sesion_no_lista" }
			end
			for _, item in ipairs(Catalogo.GranjaLista) do
				session.profile.owned[item.id] = true
			end
			session.income = calcularIngreso(session.profile)
			session.lastAccrual = os.clock()
			session.lastCoinSent = -1
			publicarPerfil(session)
			enviarEstado(session)
			programarGuardado(session)
			return {
				ok = true,
				coleccionGranja = contarColeccionZona(session.profile, "granja"),
				ingresoPorMinuto = session.income,
			}
		end,
		LlenarEscuela = function(userId)
			local session = sesionDe(userId)
			if not session or not session.ready then
				return { ok = false, error = "sesion_no_lista" }
			end
			for _, item in ipairs(Catalogo.EscuelaLista) do
				session.profile.owned[item.id] = true
			end
			session.income = calcularIngreso(session.profile)
			session.lastAccrual = os.clock()
			session.lastCoinSent = -1
			publicarPerfil(session)
			enviarEstado(session)
			programarGuardado(session)
			return {
				ok = true,
				coleccionEscuela = contarColeccionZona(session.profile, "escuela"),
				ingresoPorMinuto = session.income,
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
			local antes = {
				owned = contarColeccion(session.profile),
				coins = session.profile.coins,
				upgrades = {
					trampolinMejor = session.profile.upgrades.trampolinMejor,
					accesoZonaAlta = session.profile.upgrades.accesoZonaAlta,
				},
				casa = {
					muebles = (function()
						local copia = {}
						for id, valor in pairs(session.profile.casa.muebles) do
							if valor == true then
								copia[id] = true
							end
						end
						return copia
					end)(),
				},
				daily = session.profile.daily and {
					dia = session.profile.daily.dia,
					retoId = session.profile.daily.retoId,
					progreso = session.profile.daily.progreso,
					completado = session.profile.daily.completado,
					premioReclamado = session.profile.daily.premioReclamado,
				} or nil,
			}
			local okSave, infoSave = guardado:Guardar(session.userId, session.profile)
			if not okSave then
				session.ready = true
				return { ok = false, fase = "guardar", error = tostring(infoSave) }
			end
			session.profile = Guardado.nuevoPerfil()
			session.income = 0
			local cargado, okLoad, infoLoad = guardado:Cargar(session.userId)
			if not okLoad or not cargado then
				session.ready = true
				return { ok = false, fase = "cargar", error = tostring(infoLoad) }
			end
			session.profile = cargado
			prepararRetoDiario(session)
			session.income = calcularIngreso(cargado)
			session.ready = true
			session.lastAccrual = os.clock()
			session.lastAutoSave = os.clock()
			session.lastCoinSent = -1
			session.player:SetAttribute("TrampolinMejor", cargado.upgrades.trampolinMejor == true)
			CasaMuebles.sincronizar(cargado.casa.muebles, casaFolder)
			publicarPerfil(session)
			enviarEstado(session)
			local despues = {
				owned = contarColeccion(cargado),
				coins = cargado.coins,
				upgrades = {
					trampolinMejor = cargado.upgrades.trampolinMejor,
					accesoZonaAlta = cargado.upgrades.accesoZonaAlta,
				},
				casa = {
					muebles = (function()
						local copia = {}
						for id, valor in pairs(cargado.casa.muebles) do
							if valor == true then
								copia[id] = true
							end
						end
						return copia
					end)(),
				},
				daily = cargado.daily and {
					dia = cargado.daily.dia,
					retoId = cargado.daily.retoId,
					progreso = cargado.daily.progreso,
					completado = cargado.daily.completado,
					premioReclamado = cargado.daily.premioReclamado,
				} or nil,
			}
			local function igual(a, b)
				if type(a) ~= type(b) then return false end
				if type(a) ~= "table" then return a == b end
				for k, v in pairs(a) do if not igual(v, b[k]) then return false end end
				for k, v in pairs(b) do if a[k] == nil then return false end end
				return true
			end
			return {
				ok = true,
				modo = guardado.modo,
				guardado = infoSave,
				carga = infoLoad,
				ownedEsperado = antes.owned,
				ownedRestaurado = despues.owned,
				upgradesAntes = antes.upgrades,
				upgradesDespues = despues.upgrades,
				casaAntes = antes.casa,
				casaDespues = despues.casa,
				dailyAntes = antes.daily,
				dailyDespues = despues.daily,
				todoCoincide = igual(antes.upgrades, despues.upgrades) and igual(antes.casa, despues.casa) and igual(antes.daily, despues.daily) and antes.owned == despues.owned,
				monedasAntes = antes.coins,
				monedasDespues = despues.coins,
				diferenciaMonedas = despues.coins - antes.coins,
				ingresoRestaurado = session.income,
			}
		end,
		DiagnosticoGuardado = function()
			return guardado:Diagnostico()
		end,
	}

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
		elseif accion == "LlenarZoo" then
			return debugApi.LlenarZoo(userId)
		elseif accion == "LlenarGranja" then
			return debugApi.LlenarGranja(userId)
		elseif accion == "LlenarEscuela" then
			return debugApi.LlenarEscuela(userId)
		elseif accion == "ProbarGuardadoIntegrado" then
			return debugApi.ProbarGuardadoIntegrado(userId)
		elseif accion == "DiagnosticoGuardado" then
			return debugApi.DiagnosticoGuardado()
		end
		return { ok = false, error = "accion_desconocida" }
	end
end
