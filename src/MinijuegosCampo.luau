-- MinijuegosCampo — motor reutilizable de minicosas de campo.
-- No conoce zonas, personajes ni remotos: recibe un catálogo con estaciones
-- (qué pide, qué da, tiempos) y un perfil con perfil.campo. El servidor llama
-- Procesar; el cliente solo puede sugerir estación + acción por RemoteEvent.
--
-- Máquina de estados por estación:
--   idle --iniciar (consume requisitos)--> trabajando --[regar]--> listo
--   listo --reclamar/cosechar--> idle (con enfriamiento) o completado (única)
-- Las estaciones inmediatas (alimentar/reparar) completan en el mismo iniciar.
-- Los tiempos son Unix del servidor (os.time) y se guardan en el perfil.

local MinijuegosCampo = {}
MinijuegosCampo.__index = MinijuegosCampo

local function copiar(tabla)
	local copia = {}
	if type(tabla) == "table" then
		for clave, valor in pairs(tabla) do
			copia[clave] = valor
		end
	end
	return copia
end

local function estadoVacio()
	return {
		estado = "idle",
		inicio = 0,
		listoEn = 0,
		disponibleEn = 0,
		regada = false,
		usos = 0,
	}
end

function MinijuegosCampo.nuevo(opciones)
	local self = setmetatable({}, MinijuegosCampo)
	self.catalogo = assert(opciones and opciones.catalogo, "Falta catálogo de minijuegos")
	self.carpeta = assert(opciones and opciones.carpeta, "Falta carpeta de estaciones")
	self.partes = {}
	self.prompts = {}
	for _, descendant in ipairs(self.carpeta:GetDescendants()) do
		if descendant:IsA("BasePart") then
			local id = descendant:GetAttribute("EstacionCampo")
			if type(id) == "string" and self.catalogo.Estaciones[id] and self.partes[id] == nil then
				self.partes[id] = descendant
				local prompt = descendant:FindFirstChild("PromptCampo", true)
				if prompt then
					self.prompts[id] = prompt
				end
			end
		end
	end
	for _, def in ipairs(self.catalogo.OrdenEstaciones) do
		assert(self.partes[def.id], "[MinijuegosCampo] Falta la parte de la estación " .. tostring(def.id))
		assert(self.prompts[def.id], "[MinijuegosCampo] Falta el ProximityPrompt de la estación " .. tostring(def.id))
	end
	return self
end

function MinijuegosCampo:Asegurar(perfil)
	local campo = perfil.campo
	if type(campo) ~= "table" then
		campo = self.catalogo.NuevoCampo()
		perfil.campo = campo
	end
	if type(campo.inventario) ~= "table" then
		campo.inventario = {}
	end
	if type(campo.estaciones) ~= "table" then
		campo.estaciones = {}
	end
	if type(campo.logros) ~= "table" then
		campo.logros = {}
	end
	return campo
end

function MinijuegosCampo:EstadoDe(campo, estacionId)
	local estado = campo.estaciones[estacionId]
	if type(estado) ~= "table" then
		estado = estadoVacio()
		campo.estaciones[estacionId] = estado
		return estado
	end
	if estado.estado ~= "trabajando" and estado.estado ~= "completado" then
		estado.estado = "idle"
	end
	local def = self.catalogo.Estaciones[estacionId]
	if estado.estado == "completado" and (not def or not def.unica) then
		estado.estado = "idle"
	end
	estado.inicio = math.max(0, math.floor(tonumber(estado.inicio) or 0))
	estado.listoEn = math.max(0, math.floor(tonumber(estado.listoEn) or 0))
	estado.disponibleEn = math.max(0, math.floor(tonumber(estado.disponibleEn) or 0))
	estado.regada = estado.regada == true
	estado.usos = math.max(0, math.floor(tonumber(estado.usos) or 0))
	return estado
end

function MinijuegosCampo:AccionSugerida(perfil, estacionId, ahora)
	local def = self.catalogo.Estaciones[estacionId]
	if not def then
		return nil, "Estación desconocida"
	end
	local campo = self:Asegurar(perfil)
	local estado = self:EstadoDe(campo, estacionId)
	local etiquetas = def.etiquetas or {}
	if estado.estado == "completado" then
		return nil, etiquetas.completado or "Completado"
	end
	if estado.estado == "trabajando" then
		if ahora >= estado.listoEn then
			return "reclamar", etiquetas.listo or "Recoger"
		end
		if def.regarAdelanta > 0 and not estado.regada then
			return "regar", etiquetas.regar or "Regar"
		end
		return nil, string.format("%s %ds", etiquetas.trabajando or "Creciendo", math.max(1, math.ceil(estado.listoEn - ahora)))
	end
	if ahora < estado.disponibleEn then
		return nil, string.format("%s %ds", etiquetas.esperando or "En pausa", math.max(1, math.ceil(estado.disponibleEn - ahora)))
	end
	return "iniciar", etiquetas.iniciar or "Iniciar"
end

function MinijuegosCampo:Refrescar(perfil, festejoEstacionId, ahora)
	local campo = self:Asegurar(perfil)
	for _, def in ipairs(self.catalogo.OrdenEstaciones) do
		local parte = self.partes[def.id]
		local estado = self:EstadoDe(campo, def.id)
		parte:SetAttribute("EstadoCampo", estado.estado)
		parte:SetAttribute("RegadaCampo", estado.regada == true)
		parte:SetAttribute("ListoEnCampo", estado.listoEn)
		parte:SetAttribute("DisponibleEnCampo", estado.disponibleEn)
		parte:SetAttribute("CompletadoCampo", estado.estado == "completado")
		parte:SetAttribute("UsosCampo", estado.usos)
		parte:SetAttribute("MecanicaCampo", def.mecanica)
	end
	if festejoEstacionId and self.partes[festejoEstacionId] then
		self.partes[festejoEstacionId]:SetAttribute("FestejoCampo", workspace:GetServerTimeNow() + 1.4)
	end
end

function MinijuegosCampo:_Rechazo(estacionId, accion, codigo, mensaje, extra)
	local resultado = {
		ok = false,
		codigo = codigo,
		mensaje = mensaje,
		estacionId = estacionId,
		accion = accion,
	}
	if type(extra) == "table" then
		for clave, valor in pairs(extra) do
			resultado[clave] = valor
		end
	end
	return resultado
end

function MinijuegosCampo:_Completar(perfil, campo, def, estado, ahora, userId, accion)
	local recompensa = { monedas = 0, items = {}, bonoGrupo = 0 }
	local base = def.recompensa or {}
	local monedasBase = math.floor(tonumber(base.monedas) or 0)
	recompensa.monedas += monedasBase
	if type(base.items) == "table" then
		for itemId, cantidadRaw in pairs(base.items) do
			local cantidad = math.floor(tonumber(cantidadRaw) or 0)
			if self.catalogo.Items[itemId] and cantidad > 0 then
				recompensa.items[itemId] = (recompensa.items[itemId] or 0) + cantidad
				campo.inventario[itemId] = (campo.inventario[itemId] or 0) + cantidad
			end
		end
	end
	perfil.coins = (tonumber(perfil.coins) or 0) + recompensa.monedas

	estado.usos = (estado.usos or 0) + 1
	estado.estado = def.unica and "completado" or "idle"
	estado.inicio = 0
	estado.listoEn = 0
	estado.regada = false
	estado.disponibleEn = def.unica and 0 or (ahora + (def.enfriamiento or 0))
	campo.estaciones[def.id] = estado

	local logro = nil
	if def.grupo and campo.logros[def.grupo] ~= true then
		local grupo = self.catalogo.Grupos[def.grupo]
		if grupo then
			local completo = true
			for _, estacionId in ipairs(grupo.estaciones or {}) do
				local otro = campo.estaciones[estacionId]
				if not otro or otro.estado ~= "completado" then
					completo = false
					break
				end
			end
			if completo then
				local bono = math.floor(tonumber(grupo.bonusMonedas) or 0)
				campo.logros[def.grupo] = true
				recompensa.bonoGrupo = bono
				recompensa.monedas += bono
				perfil.coins += bono
				logro = def.grupo
			end
		end
	end

	local mensaje = def.mensajes.completar or (def.nombre .. " completado")
	local resumen = {}
	if recompensa.monedas > 0 then
		table.insert(resumen, "+" .. tostring(recompensa.monedas) .. " monedas")
	end
	for _, itemId in ipairs(self.catalogo.OrdenItems) do
		local cantidad = recompensa.items[itemId]
		if cantidad and cantidad > 0 then
			table.insert(resumen, self.catalogo.NombreItem(itemId) .. " +" .. tostring(cantidad))
		end
	end
	if logro then
		table.insert(resumen, "¡" .. self.catalogo.Grupos[logro].nombre .. " completo!")
	end
	if #resumen > 0 then
		mensaje = mensaje .. " · " .. table.concat(resumen, " · ")
	end

	local codigo = "completado"
	if def.mecanica == "cultivar" then
		codigo = "cosechado"
	elseif def.mecanica == "alimentar" then
		codigo = "alimentado"
	elseif def.mecanica == "preparar" then
		codigo = "preparado"
	elseif def.mecanica == "reparar" then
		codigo = "reparado"
	end

	return {
		ok = true,
		codigo = codigo,
		accion = accion,
		estacionId = def.id,
		actividadId = def.actividad,
		nombreEstacion = def.nombre,
		mensaje = mensaje,
		recompensa = recompensa,
		logro = logro,
		inventario = copiar(campo.inventario),
		estado = estado.estado,
		ahora = ahora,
	}
end

function MinijuegosCampo:Procesar(perfil, userId, estacionId, accion, ahora)
	ahora = ahora or os.time()
	local def = type(estacionId) == "string" and self.catalogo.Estaciones[estacionId] or nil
	if not def then
		return self:_Rechazo(estacionId, accion, "estacion_desconocida", "Esa estación de granja no existe.")
	end
	if accion ~= "iniciar" and accion ~= "regar" and accion ~= "reclamar" then
		return self:_Rechazo(estacionId, accion, "accion_invalida", "Acción de granja no permitida.")
	end
	local campo = self:Asegurar(perfil)
	local estado = self:EstadoDe(campo, def.id)
	local etiquetas = def.etiquetas or {}
	if def.unica and estado.estado == "completado" then
		return self:_Rechazo(estacionId, accion, "ya_completado", "Esta estación ya está completada.")
	end

	if accion == "iniciar" then
		if estado.estado == "trabajando" then
			return self:_Rechazo(estacionId, accion, "en_curso", "Todavía hay trabajo en curso en esta estación.")
		end
		if ahora < estado.disponibleEn then
			local restante = math.max(1, math.ceil(estado.disponibleEn - ahora))
			return self:_Rechazo(estacionId, accion, "enfriamiento", string.format("La estación aún está en pausa: faltan %d s.", restante), { restante = restante })
		end
		local faltan = self.catalogo.Faltan(def.requiere, campo.inventario)
		if #faltan > 0 then
			return self:_Rechazo(estacionId, accion, "faltan_ingredientes", "Faltan ingredientes: " .. self.catalogo.DescribirFaltan(faltan), { faltan = faltan })
		end
		self.catalogo.Consumir(campo.inventario, def.requiere)
		if def.demora > 0 then
			estado.estado = "trabajando"
			estado.inicio = ahora
			estado.listoEn = ahora + def.demora
			estado.disponibleEn = 0
			estado.regada = false
			campo.estaciones[def.id] = estado
			return {
				ok = true,
				codigo = "iniciado",
				accion = accion,
				estacionId = def.id,
				actividadId = def.actividad,
				nombreEstacion = def.nombre,
				mensaje = def.mensajes.iniciar or (def.nombre .. ": trabajo iniciado."),
				recompensa = { monedas = 0, items = {}, bonoGrupo = 0 },
				inventario = copiar(campo.inventario),
				estado = estado.estado,
				restante = def.demora,
				ahora = ahora,
			}
		end
		return self:_Completar(perfil, campo, def, estado, ahora, userId, accion)
	end

	if accion == "regar" then
		if (def.regarAdelanta or 0) <= 0 then
			return self:_Rechazo(estacionId, accion, "no_regable", "Esta estación no necesita riego.")
		end
		if estado.estado == "completado" then
			return self:_Rechazo(estacionId, accion, "ya_completado", "Esta estación ya está completada.")
		end
		if estado.estado ~= "trabajando" then
			return self:_Rechazo(estacionId, accion, "sin_trabajo", "No hay ningún cultivo iniciado que regar.")
		end
		if estado.regada then
			return self:_Rechazo(estacionId, accion, "ya_regada", "Este cultivo ya fue regado.")
		end
		if ahora >= estado.listoEn then
			return self:_Rechazo(estacionId, accion, "ya_listo", "El cultivo ya está listo: ¡cosecha!")
		end
		estado.regada = true
		estado.listoEn = math.max(ahora + 1, estado.listoEn - def.regarAdelanta)
		local restante = math.max(1, math.ceil(estado.listoEn - ahora))
		return {
			ok = true,
			codigo = "regado",
			accion = accion,
			estacionId = def.id,
			actividadId = def.actividad,
			nombreEstacion = def.nombre,
			mensaje = def.mensajes.regar or "Riego aplicado.",
			recompensa = { monedas = 0, items = {}, bonoGrupo = 0 },
			inventario = copiar(campo.inventario),
			estado = estado.estado,
			restante = restante,
			ahora = ahora,
		}
	end

	-- accion == "reclamar": solo entrega si el temporizador del servidor ya venció.
	if estado.estado == "completado" then
		return self:_Rechazo(estacionId, accion, "ya_completado", "Esta estación ya está completada.")
	end
	if estado.estado ~= "trabajando" then
		return self:_Rechazo(estacionId, accion, "sin_trabajo", "No hay ningún cultivo o preparación en curso aquí.")
	end
	if ahora < estado.listoEn then
		local restante = math.max(1, math.ceil(estado.listoEn - ahora))
		return self:_Rechazo(estacionId, accion, "aun_no_listo", string.format("Aún no está listo: faltan %d s.", restante), { restante = restante })
	end
	return self:_Completar(perfil, campo, def, estado, ahora, userId, accion)
end

function MinijuegosCampo:Instantanea(perfil, ahora)
	ahora = ahora or os.time()
	local campo = self:Asegurar(perfil)
	local progreso = {
		cosechas = 0,
		alimentaciones = 0,
		preparaciones = 0,
		reparadas = 0,
		total = 0,
	}
	local estaciones = {}
	for _, def in ipairs(self.catalogo.OrdenEstaciones) do
		local estado = self:EstadoDe(campo, def.id)
		local accion, texto = self:AccionSugerida(perfil, def.id, ahora)
		local restante = 0
		if estado.estado == "trabajando" then
			restante = math.max(0, math.ceil(estado.listoEn - ahora))
		elseif estado.estado == "idle" then
			restante = math.max(0, math.ceil(estado.disponibleEn - ahora))
		end
		estaciones[def.id] = {
			estado = estado.estado,
			accion = accion,
			texto = texto,
			restante = restante,
			regada = estado.regada == true,
			usos = estado.usos,
			listoEn = estado.listoEn,
			disponibleEn = estado.disponibleEn,
		}
		if def.actividad == "huerto" then
			progreso.cosechas += estado.usos
		elseif def.actividad == "corral" then
			progreso.alimentaciones += estado.usos
		elseif def.actividad == "granero" then
			progreso.preparaciones += estado.usos
		elseif def.actividad == "agua" and estado.estado == "completado" then
			progreso.reparadas += 1
		end
	end
	progreso.total = progreso.cosechas + progreso.alimentaciones + progreso.preparaciones + progreso.reparadas
	return {
		inventario = copiar(campo.inventario),
		estaciones = estaciones,
		logros = copiar(campo.logros),
		progreso = progreso,
		aguaCompleta = campo.logros.agua == true,
	}
end

return MinijuegosCampo
