-- AudioSquishy (LocalScript)
-- Reproduce el set ASMR propio con AudioPlayer + AudioDeviceOutput + Wire.
-- El servidor decide cada evento y lo envía solo al jugador destinatario;
-- este script no acepta peticiones de otros clientes ni transmite audio a la red.
-- El silencio se controla con el atributo local SonidoSilenciado que edita el HUD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local localPlayer = Players.LocalPlayer
local dataFolder = ReplicatedStorage:WaitForChild("SquishyMiniatura")
local sonidos = require(ReplicatedStorage:WaitForChild("SonidosCatalogo"))

local resultadoCompra = dataFolder:WaitForChild("ResultadoCompra") :: RemoteEvent
local avisoReto = dataFolder:WaitForChild("AvisoReto") :: RemoteEvent
local avisoRecogida = dataFolder:WaitForChild("AvisoRecogida") :: RemoteEvent
local sonidoCojin = dataFolder:WaitForChild("SonidoCojin") :: RemoteEvent
local resultadoMueble = dataFolder:WaitForChild("ResultadoMueble") :: RemoteEvent
local sonidoZoo = dataFolder:WaitForChild("SonidoZoo") :: RemoteEvent
local sonidoCampo = dataFolder:WaitForChild("SonidoCampo") :: RemoteEvent
local sonidoEscuela = dataFolder:WaitForChild("SonidoEscuela") :: RemoteEvent

local GRUPO_POR_RAREZA = {
	Comun = "collect_comun",
	Raro = "collect_raro",
	Epico = "collect_epico",
	Legendario = "collect_legendario",
}

local folder = Instance.new("Folder")
folder.Name = "SquishyAudioLocal"
folder.Parent = SoundService

local output = Instance.new("AudioDeviceOutput")
output.Name = "SalidaLocal"
output.Parent = folder

local rng = Random.new()
local jugadores = {}
local silenciado = false
local eventosServidor = 0
local reproducciones = 0
local conteosGrupo = {}

-- Un AudioPlayer por variante. AutoLoad deja el asset listo antes del primer uso;
-- cada sonido se conecta por Wire a la salida 2D local, nunca a un AudioEmitter.
for _, grupo in ipairs(sonidos.Orden) do
	local def = sonidos.Grupos[grupo]
	if not def or not def.Variantes then
		error("[AudioSquishy] grupo de sonido inválido: " .. tostring(grupo))
	end
	local lista = {}
	for indice, variante in ipairs(def.Variantes) do
		local audio = Instance.new("AudioPlayer")
		audio.Name = grupo .. "_" .. tostring(indice)
		audio.Archivable = false
		audio.Asset = "rbxassetid://" .. tostring(variante.AssetId)
		audio.AutoLoad = true
		audio.Looping = false
		audio.Volume = def.Volumen
		audio.PlaybackSpeed = 1
		audio.Parent = folder

		local wire = Instance.new("Wire")
		wire.Name = "Wire_" .. audio.Name
		wire.SourceInstance = audio
		wire.TargetInstance = output
		wire.Parent = folder

		lista[#lista + 1] = {
			audio = audio,
			wire = wire,
			nombre = variante.Nombre,
			duracionEsperada = variante.Duracion,
		}
	end
	jugadores[grupo] = lista
end

local function publicar(nombre, valor)
	folder:SetAttribute(nombre, valor)
end

local function detenerTodo()
	for _, lista in pairs(jugadores) do
		for _, entrada in ipairs(lista) do
			pcall(function()
				entrada.audio:Stop()
			end)
		end
	end
end

local function aplicarSilencio(valor)
	silenciado = valor == true
	publicar("Silenciado", silenciado)
	if silenciado then
		detenerTodo()
	end
end

local function reproducir(grupo)
	if silenciado then
		return false
	end
	local def = sonidos.Grupos[grupo]
	local lista = jugadores[grupo]
	if not def or not lista or #lista == 0 then
		return false
	end
	local entrada = lista[rng:NextInteger(1, #lista)]
	local audio = entrada.audio
	local velocidad = rng:NextNumber(def.VelocidadMin, def.VelocidadMax)
	pcall(function()
		audio:Stop()
	end)
	audio.Volume = def.Volumen
	audio.PlaybackSpeed = velocidad
	audio.TimePosition = 0
	local ok, err = pcall(function()
		audio:Play()
	end)
	if not ok then
		warn("[Squishy][Audio] No se pudo reproducir " .. tostring(grupo) .. ": " .. tostring(err))
		return false
	end
	reproducciones += 1
	publicar("Reproducciones", reproducciones)
	conteosGrupo[grupo] = (conteosGrupo[grupo] or 0) + 1
	publicar("Cuenta_" .. grupo, conteosGrupo[grupo])
	publicar("UltimoGrupo", grupo)
	publicar("UltimaVariante", audio.Name)
	publicar("UltimaVelocidad", velocidad)
	publicar("UltimoNombreFuente", entrada.nombre)
	return true
end

local function evento(nombre, grupo)
	eventosServidor += 1
	publicar("EventosServidor", eventosServidor)
	publicar("UltimoEvento", nombre)
	reproducir(grupo)
end

-- El HUD escribe este atributo local al pulsar el botón o la tecla M.
aplicarSilencio(localPlayer:GetAttribute("SonidoSilenciado") == true)
localPlayer:GetAttributeChangedSignal("SonidoSilenciado"):Connect(function()
	aplicarSilencio(localPlayer:GetAttribute("SonidoSilenciado") == true)
end)

-- Eventos ya autoritativos del servidor (pruebas 2-4).
avisoRecogida.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then
		return
	end
	local grupo = GRUPO_POR_RAREZA[payload.rareza]
	if grupo then
		evento("recoger_" .. tostring(payload.rareza), grupo)
	end
end)

resultadoCompra.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then
		return
	end
	if payload.ok == true then
		evento("compra_ok", "buy")
	else
		evento("compra_rechazada", "reject")
	end
end)

avisoReto.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then
		return
	end
	if payload.tipo == "premio" then
		evento("reto_premio", "claim")
	elseif payload.tipo == "rechazado" then
		evento("reto_rechazado", "reject")
	end
end)

-- La mini casa reutiliza el set ASMR existente: compra/colocación = buy,
-- rechazo del servidor = reject. No se añaden audios nuevos en la prueba 6.
resultadoMueble.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then
		return
	end
	if payload.ok == true then
		evento("mueble_colocado", "buy")
	else
		evento("mueble_rechazado", "reject")
	end
end)

-- Único evento nuevo: SquishyPlatform solo lo envía al ocupante del cojín.
sonidoCojin.OnClientEvent:Connect(function(accion)
	if accion == "pisar" then
		evento("cojin_pisar", "squash")
	elseif accion == "soltar" then
		evento("cojin_soltar", "pop")
	end
end)

-- Sonidos de la zona zoo: alimentar reutiliza el squash/pop ASMR existente.
sonidoZoo.OnClientEvent:Connect(function(accion)
	if accion == "alimentar" then
		evento("zoo_alimentar", "squash")
	elseif accion == "soltar" then
		evento("zoo_soltar", "pop")
	end
end)

-- Granja: reutiliza el set ASMR existente para el trabajo del campo. El
-- servidor decide la acción; aquí solo se elige un grupo ya cargado.
sonidoCampo.OnClientEvent:Connect(function(accion)
	if accion == "iniciar" then
		evento("campo_iniciar", "squash")
	elseif accion == "regar" then
		evento("campo_regar", "pop")
	elseif accion == "completar" then
		evento("campo_completar", "buy")
	elseif accion == "rechazar" then
		evento("campo_rechazo", "reject")
	end
end)

-- Escuela: reutiliza el set ASMR existente. El servidor manda la categoría
-- (inicio, pista, checkpoint, completar o rechazo); aquí solo se elige un grupo.
sonidoEscuela.OnClientEvent:Connect(function(accion)
	if accion == "iniciar" then
		evento("escuela_iniciar", "squash")
	elseif accion == "pista" or accion == "checkpoint" then
		evento("escuela_" .. accion, "pop")
	elseif accion == "completar" then
		evento("escuela_completar", "buy")
	elseif accion == "rechazar" then
		evento("escuela_rechazo", "reject")
	end
end)
