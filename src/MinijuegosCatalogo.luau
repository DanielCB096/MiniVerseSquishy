--!strict
-- MinijuegosCatalogo — datos de las minicosas reutilizables del miniverso.
-- Prueba 8 estrena la zona granja, pero el motor MinijuegosCampo no conoce
-- "granja": recibe estas definiciones y ejecuta cualquier actividad que use
-- las mecánicas cultivar / alimentar / preparar / reparar.
--
-- Cada estación declara qué pide (requiere), qué da (recompensa), cuánto tarda
-- (demora), cuánto acelera el riego (regarAdelanta), la pausa tras completar
-- (enfriamiento) y si es de una sola vez (unica). El cliente nunca envía estos
-- valores: solo pide una acción sobre un id de estación.

export type Recompensa = {
	monedas: number,
	items: { [string]: number },
}

export type EstacionDef = {
	id: string,
	actividad: string,
	mecanica: string,
	nombre: string,
	posicion: Vector3,
	requiere: { [string]: number },
	recompensa: Recompensa,
	demora: number,
	enfriamiento: number,
	regarAdelanta: number,
	unica: boolean,
	grupo: string?,
	etiquetas: { [string]: string },
	mensajes: { [string]: string },
}

local Catalogo = {}

Catalogo.Items = {}
Catalogo.OrdenItems = {}

local function item(id: string, nombre: string, corto: string)
	Catalogo.Items[id] = { id = id, nombre = nombre, corto = corto, orden = #Catalogo.OrdenItems + 1 }
	table.insert(Catalogo.OrdenItems, id)
end

item("semilla_trigo", "Semilla de Trigo", "Semilla trigo")
item("semilla_maiz", "Semilla de Maíz", "Semilla maíz")
item("trigo", "Trigo Dulce", "Trigo")
item("maiz", "Maíz Miel", "Maíz")
item("huevo", "Huevo Pastel", "Huevo")
item("leche", "Leche de Nube", "Leche")
item("pan", "Pancito Esponjoso", "Pan")
item("tarta", "Tarta de Pradera", "Tarta")

Catalogo.InventarioInicial = {
	semilla_trigo = 3,
	semilla_maiz = 3,
}

Catalogo.Actividades = {
	huerto = {
		id = "huerto",
		nombre = "Huerto Pastel",
		mecanica = "cultivar",
		descripcion = "Planta semillas, riega para acelerar y cosecha recompensas.",
	},
	corral = {
		id = "corral",
		nombre = "Corral de Algodón",
		mecanica = "alimentar",
		descripcion = "Alimenta a los animales con lo cosechado.",
	},
	granero = {
		id = "granero",
		nombre = "Granero Dulce",
		mecanica = "preparar",
		descripcion = "Convierte ingredientes en pan y tartas.",
	},
	agua = {
		id = "agua",
		nombre = "Sistema de Agua",
		mecanica = "reparar",
		descripcion = "Repara las tres fugas del estanque una sola vez.",
	},
}

Catalogo.OrdenActividades = { "huerto", "corral", "granero", "agua" }
Catalogo.Grupos = {
	agua = {
		id = "agua",
		nombre = "Sistema de agua",
		bonusMonedas = 24,
		estaciones = { "fuga_01", "fuga_02", "fuga_03" },
	},
}

Catalogo.Estaciones = {}
Catalogo.PorActividad = { huerto = {}, corral = {}, granero = {}, agua = {} }
local OrdenEstaciones: { EstacionDef } = {}

local function estacion(def: any)
	def.requiere = def.requiere or {}
	def.recompensa = def.recompensa or { monedas = 0, items = {} }
	def.recompensa.items = def.recompensa.items or {}
	def.demora = def.demora or 0
	def.enfriamiento = def.enfriamiento or 0
	def.regarAdelanta = def.regarAdelanta or 0
	def.unica = def.unica == true
	def.grupo = def.grupo or nil
	def.etiquetas = def.etiquetas or {}
	def.mensajes = def.mensajes or {}
	assert(Catalogo.Actividades[def.actividad], "Actividad desconocida: " .. tostring(def.actividad))
	assert(typeof(def.posicion) == "Vector3", "Estación sin posición: " .. tostring(def.id))
	assert(Catalogo.Estaciones[def.id] == nil, "Estación duplicada: " .. tostring(def.id))
	Catalogo.Estaciones[def.id] = def
	table.insert(Catalogo.PorActividad[def.actividad], def.id)
	table.insert(OrdenEstaciones, def)
end

local function parcela(id: string, actividad: string, nombre: string, x: number, z: number, trigo: boolean)
	if trigo then
		estacion({
			id = id,
			actividad = actividad,
			mecanica = "cultivar",
			nombre = nombre,
			posicion = Vector3.new(x, 0.45, z),
			requiere = { semilla_trigo = 1 },
			recompensa = { monedas = 6, items = { trigo = 1, semilla_trigo = 1 } },
			demora = 10,
			enfriamiento = 1,
			regarAdelanta = 4,
			etiquetas = {
				iniciar = "Plantar trigo",
				regar = "Regar · -4 s",
				trabajando = "Trigo creciendo",
				listo = "Cosechar trigo",
				esperando = "Preparando tierra",
			},
			mensajes = {
				iniciar = "Semilla de trigo plantada. Crece en 10 s o riega para acelerar.",
				regar = "Riego aplicado: el trigo adelanta 4 s.",
				completar = "¡Trigo Dulce cosechado!",
			},
		})
	else
		estacion({
			id = id,
			actividad = actividad,
			mecanica = "cultivar",
			nombre = nombre,
			posicion = Vector3.new(x, 0.45, z),
			requiere = { semilla_maiz = 1 },
			recompensa = { monedas = 8, items = { maiz = 1, semilla_maiz = 1 } },
			demora = 12,
			enfriamiento = 1,
			regarAdelanta = 4,
			etiquetas = {
				iniciar = "Plantar maíz",
				regar = "Regar · -4 s",
				trabajando = "Maíz creciendo",
				listo = "Cosechar maíz",
				esperando = "Preparando tierra",
			},
			mensajes = {
				iniciar = "Semilla de maíz plantada. Crece en 12 s o riega para acelerar.",
				regar = "Riego aplicado: el maíz adelanta 4 s.",
				completar = "¡Maíz Miel cosechado!",
			},
		})
	end
end

-- HUERTO: 6 parcelas (3 trigo, 3 maíz)
parcela("parcela_01", "huerto", "Parcela de Trigo 1", 42, 90, true)
parcela("parcela_02", "huerto", "Parcela de Maíz 1", 47, 90, false)
parcela("parcela_03", "huerto", "Parcela de Trigo 2", 52, 90, true)
parcela("parcela_04", "huerto", "Parcela de Trigo 3", 42, 96, true)
parcela("parcela_05", "huerto", "Parcela de Maíz 2", 47, 96, false)
parcela("parcela_06", "huerto", "Parcela de Maíz 3", 52, 96, false)

-- CORRAL: 3 comenderos
local function comedero(id: string, nombre: string, x: number, requiere: { [string]: number }, recompensa: Recompensa, enfriamiento: number, etiqueta: string, mensaje: string)
	estacion({
		id = id,
		actividad = "corral",
		mecanica = "alimentar",
		nombre = nombre,
		posicion = Vector3.new(x, 0.7, 89),
		requiere = requiere,
		recompensa = recompensa,
		demora = 0,
		enfriamiento = enfriamiento,
		etiquetas = {
			iniciar = etiqueta,
			esperando = "Animales descansando",
		},
		mensajes = {
			completar = mensaje,
		},
	})
end

comedero("comedero_01", "Comedero de Gallinas", 74, { trigo = 1 }, { monedas = 8, items = { huevo = 1 } }, 4, "Alimentar gallinas", "¡Gallinas alimentadas!")
comedero("comedero_02", "Comedero de Vacas", 83, { maiz = 1 }, { monedas = 10, items = { leche = 1 } }, 6, "Alimentar vacas", "¡Vacas alimentadas!")
comedero("comedero_03", "Merienda Mixta", 92, { trigo = 1, maiz = 1 }, { monedas = 16, items = { huevo = 1, leche = 1 } }, 8, "Servir merienda", "¡Merienda del corral servida!")

-- GRANERO: 2 mesas de preparación
local function mesa(id: string, nombre: string, x: number, requiere: { [string]: number }, demora: number, recompensa: Recompensa, iniciar: string, listo: string, mensajeInicio: string, mensajeListo: string)
	estacion({
		id = id,
		actividad = "granero",
		mecanica = "preparar",
		nombre = nombre,
		posicion = Vector3.new(x, 1.65, 52),
		requiere = requiere,
		recompensa = recompensa,
		demora = demora,
		enfriamiento = 2,
		etiquetas = {
			iniciar = iniciar,
			trabajando = "Horneando",
			listo = listo,
			esperando = "Limpiando mesa",
		},
		mensajes = {
			iniciar = mensajeInicio,
			completar = mensajeListo,
		},
	})
end

mesa("mesa_pan", "Mesa del Pan", 77, { trigo = 2, huevo = 1 }, 8, { monedas = 30, items = { pan = 1 } }, "Hornear pan", "Recoger pan", "Ingredientes mezclados. Horneando pan (8 s).", "¡Pancito Esponjoso horneado!")
mesa("mesa_tarta", "Mesa de Tarta", 84, { maiz = 2, leche = 2 }, 10, { monedas = 45, items = { tarta = 1 } }, "Hornear tarta", "Recoger tarta", "Masa de maíz y leche lista. Horneando tarta (10 s).", "¡Tarta de Pradera horneada!")

-- AGUA: 3 fugas únicas; al completar las tres se concede el bono del grupo
local fugas = {
	{ id = "fuga_01", nombre = "Fuga oeste", posicion = Vector3.new(37.5, 0.7, 47) },
	{ id = "fuga_02", nombre = "Fuga sur", posicion = Vector3.new(48, 0.7, 60.8) },
	{ id = "fuga_03", nombre = "Fuga este", posicion = Vector3.new(58.2, 0.7, 57) },
}
for _, fuga in ipairs(fugas) do
	estacion({
		id = fuga.id,
		actividad = "agua",
		mecanica = "reparar",
		nombre = fuga.nombre,
		posicion = fuga.posicion,
		requiere = {},
		recompensa = { monedas = 8, items = {} },
		demora = 0,
		enfriamiento = 0,
		unica = true,
		grupo = "agua",
		etiquetas = {
			iniciar = "Reparar fuga",
			completado = "Fuga reparada ✓",
		},
		mensajes = {
			completar = "¡Fuga reparada!",
		},
	})
end

Catalogo.OrdenEstaciones = OrdenEstaciones

function Catalogo.ObtenerEstacion(id: string): EstacionDef?
	return Catalogo.Estaciones[id]
end

function Catalogo.NombreItem(id: string): string
	local def = Catalogo.Items[id]
	return def and def.nombre or tostring(id)
end

function Catalogo.NuevoCampo()
	local inventario = {}
	for id, cantidad in pairs(Catalogo.InventarioInicial) do
		inventario[id] = cantidad
	end
	return {
		inventario = inventario,
		estaciones = {},
		logros = {},
	}
end

local function numeroEntero(valor: any, maximo: number): number?
	if type(valor) ~= "number" or valor ~= valor or valor < 0 then
		return nil
	end
	return math.floor(math.min(valor, maximo))
end

local function marcaTiempo(valor: any, ahora: number, maximo: number): number
	if type(valor) ~= "number" or valor ~= valor or valor < 0 then
		return 0
	end
	return math.floor(math.min(valor, maximo))
end

function Catalogo.SanitizarCampo(raw: any, ahora: number?)
	ahora = ahora or os.time()
	-- Sin campo guardado (perfil v4 anterior a la granja) se entrega el
	-- inventario inicial una vez. Si el campo existe con inventario vacío, se
	-- respeta: el jugador ya lo habrá gastado y no se le regala de nuevo.
	if type(raw) ~= "table" then
		return Catalogo.NuevoCampo()
	end
	local campo = {
		inventario = {},
		estaciones = {},
		logros = {},
	}
	local maxInventario = 1000000000
	if type(raw.inventario) == "table" then
		for id, valor in pairs(raw.inventario) do
			if type(id) == "string" and Catalogo.Items[id] then
				local cantidad = numeroEntero(valor, maxInventario)
				if cantidad and cantidad > 0 then
					campo.inventario[id] = cantidad
				end
			end
		end
	end
	local maxTiempo = ahora + 7 * 24 * 60 * 60
	if type(raw.estaciones) == "table" then
		for id, estadoRaw in pairs(raw.estaciones) do
			local def = type(id) == "string" and Catalogo.Estaciones[id] or nil
			if def and type(estadoRaw) == "table" then
				local estado = estadoRaw.estado
				if estado ~= "trabajando" and estado ~= "completado" then
					estado = "idle"
				end
				if estado == "completado" and not def.unica then
					estado = "idle"
				end
				local listoEn = marcaTiempo(estadoRaw.listoEn, ahora, maxTiempo)
				if estado == "trabajando" and listoEn <= 0 then
					estado = "idle"
				end
				local usos = numeroEntero(estadoRaw.usos, maxInventario) or 0
				if estado == "completado" then
					usos = math.max(1, usos)
				end
				campo.estaciones[id] = {
					estado = estado,
					inicio = estado == "trabajando" and marcaTiempo(estadoRaw.inicio, ahora, maxTiempo) or 0,
					listoEn = estado == "trabajando" and listoEn or 0,
					disponibleEn = estado == "trabajando" and 0 or marcaTiempo(estadoRaw.disponibleEn, ahora, maxTiempo),
					regada = estado == "trabajando" and estadoRaw.regada == true,
					usos = usos,
				}
			end
		end
	end
	if type(raw.logros) == "table" then
		for grupoId, valor in pairs(raw.logros) do
			local grupo = type(grupoId) == "string" and Catalogo.Grupos[grupoId] or nil
			if grupo and valor == true then
				local completo = true
				for _, estacionId in ipairs(grupo.estaciones) do
					local estado = campo.estaciones[estacionId]
					if not estado or estado.estado ~= "completado" then
						completo = false
						break
					end
				end
				if completo then
					campo.logros[grupoId] = true
				end
			end
		end
	end
	return campo
end

function Catalogo.Faltan(requiere: { [string]: number }, inventario: { [string]: number })
	local faltan = {}
	for _, itemId in ipairs(Catalogo.OrdenItems) do
		local necesita = requiere[itemId]
		if necesita and necesita > 0 then
			local tiene = inventario[itemId] or 0
			if tiene < necesita then
				table.insert(faltan, { id = itemId, nombre = Catalogo.NombreItem(itemId), necesita = necesita, tiene = tiene })
			end
		end
	end
	return faltan
end

function Catalogo.DescribirFaltan(faltan: { any }): string
	local partes = {}
	for _, f in ipairs(faltan) do
		table.insert(partes, string.format("%s x%d (tienes %d)", f.nombre, f.necesita, f.tiene))
	end
	return table.concat(partes, ", ")
end

function Catalogo.Consumir(inventario: { [string]: number }, requiere: { [string]: number })
	for itemId, cantidad in pairs(requiere) do
		if cantidad > 0 then
			inventario[itemId] = (inventario[itemId] or 0) - cantidad
			if inventario[itemId] <= 0 then
				inventario[itemId] = nil
			end
		end
	end
end

return Catalogo
