--!strict
-- CatalogoSquishys
-- Fuente unica del catalogo de la prueba 2: 20 mini-squishys, sus rarezas,
-- ingresos por minuto y coordenadas de aparicion en la cocina.
-- Es informacion estatica compartida (servidor y HUD); no concede nada por si sola.

export type Rareza = "Comun" | "Raro" | "Epico" | "Legendario"

export type ItemCatalogo = {
	id: string,
	nombre: string,
	rareza: Rareza,
	zona: string,
	arquetipo: string,
	ubicacion: string,
	primario: Color3,
	secundario: Color3,
	acento: Color3,
	posicion: Vector3,
	orden: number,
}

local Catalogo = {}

Catalogo.Rarezas = {
	Comun = { nombre = "Común", ingresoPorMinuto = 1, total = 10, orden = 1, color = Color3.fromRGB(126, 196, 171) },
	Raro = { nombre = "Raro", ingresoPorMinuto = 5, total = 6, orden = 2, color = Color3.fromRGB(103, 177, 228) },
	Epico = { nombre = "Épico", ingresoPorMinuto = 20, total = 3, orden = 3, color = Color3.fromRGB(177, 126, 238) },
	Legendario = { nombre = "Legendario", ingresoPorMinuto = 100, total = 1, orden = 4, color = Color3.fromRGB(247, 181, 74) },
}

Catalogo.OrdenRarezas = { "Comun", "Raro", "Epico", "Legendario" }
Catalogo.Total = 20
Catalogo.Lista = {}
Catalogo.PorId = {}

local function agregar(
	id: string,
	nombre: string,
	rareza: Rareza,
	arquetipo: string,
	ubicacion: string,
	primario: Color3,
	secundario: Color3,
	acento: Color3,
	posicion: Vector3
)
	local item: ItemCatalogo = {
		id = id,
		nombre = nombre,
		rareza = rareza,
		zona = "cocina",
		arquetipo = arquetipo,
		ubicacion = ubicacion,
		primario = primario,
		secundario = secundario,
		acento = acento,
		posicion = posicion,
		orden = #Catalogo.Lista + 1,
	}
	table.insert(Catalogo.Lista, item)
	Catalogo.PorId[id] = item
end

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

--------------------------------------------------------------------------------
-- COMUNES (10): color pastel solido, sin luces ni particulas.
--------------------------------------------------------------------------------
agregar("osito_cacao", "Osito Cacao", "Comun", "Osito", "cojines", rgb(207, 163, 136), rgb(255, 235, 218), rgb(255, 168, 186), Vector3.new(-14.0, 5.1, 6.0))
agregar("conejita_menta", "Conejita Menta", "Comun", "Conejito", "cojines", rgb(166, 233, 205), rgb(255, 230, 237), rgb(255, 158, 182), Vector3.new(-8.3, 5.1, 4.5))
agregar("fresita_rosa", "Fresita Rosa", "Comun", "Fresa", "libros", rgb(255, 161, 182), rgb(148, 223, 176), rgb(255, 245, 222), Vector3.new(-12.2, 8.0, -1.6))
agregar("pollito_durazno", "Pollito Durazno", "Comun", "Pollito", "libros", rgb(255, 198, 158), rgb(255, 223, 171), rgb(255, 160, 99), Vector3.new(-11.78, 11.2, -5.31))
agregar("nube_lavanda", "Nube Lavanda", "Comun", "Nube", "galletas", rgb(208, 198, 248), rgb(238, 230, 255), rgb(255, 161, 196), Vector3.new(14.6, 8.4, 0.0))
agregar("gatito_limon", "Gatito Limón", "Comun", "Gatito", "mesa", rgb(255, 232, 157), rgb(255, 246, 211), rgb(255, 147, 171), Vector3.new(19.0, 3.4, 11.0))
agregar("pulpito_uva", "Pulpito Uva", "Comun", "Pulpito", "escondidos", rgb(191, 165, 238), rgb(218, 198, 250), rgb(255, 150, 190), Vector3.new(31.4, 3.4, -16.8))
agregar("cerdito_vainilla", "Cerdito Vainilla", "Comun", "Cerdito", "escondidos", rgb(255, 225, 204), rgb(255, 195, 190), rgb(168, 118, 121), Vector3.new(29.4, 3.4, 8.5))
agregar("florcita_rosa", "Florcita Rosa", "Comun", "Flor", "mesa", rgb(255, 183, 213), rgb(255, 239, 178), rgb(151, 223, 180), Vector3.new(-18.3, 3.4, 1.8))
agregar("ranita_cielo", "Ranita Cielo", "Comun", "Ranita", "mesa", rgb(169, 218, 250), rgb(218, 241, 255), rgb(255, 232, 145), Vector3.new(10.6, 3.4, -8.6))

--------------------------------------------------------------------------------
-- RAROS (6): brillo suave.
--------------------------------------------------------------------------------
agregar("sandia_magica", "Sandía Mágica", "Raro", "Sandia", "galletas", rgb(150, 226, 176), rgb(89, 173, 129), rgb(255, 156, 186), Vector3.new(15.8, 14.3, -2.2))
agregar("dino_menta", "Dino Menta", "Raro", "Dino", "cojines", rgb(137, 220, 193), rgb(255, 238, 194), rgb(255, 200, 111), Vector3.new(9.0, 5.1, -2.4))
agregar("zorrito_nube", "Zorrito Nube", "Raro", "Zorrito", "libros", rgb(255, 190, 160), rgb(255, 245, 236), rgb(121, 92, 107), Vector3.new(-24.08, 14.8, -10.85))
agregar("pinguino_arandano", "Pingüino Arándano", "Raro", "Pinguino", "galletas", rgb(155, 183, 243), rgb(245, 249, 255), rgb(255, 191, 99), Vector3.new(13.5, 17.2, -6.0))
agregar("mariposa_melocoton", "Mariposa Melocotón", "Raro", "Mariposa", "galletas", rgb(255, 195, 168), rgb(255, 223, 174), rgb(196, 169, 245), Vector3.new(12.3, 20.1, -10.7))
agregar("dulce_fresa", "Dulce Fresa", "Raro", "Dulce", "cojines", rgb(255, 157, 193), rgb(255, 221, 232), rgb(255, 246, 235), Vector3.new(-2.6, 5.1, 1.8))

--------------------------------------------------------------------------------
-- EPICOS (3): luz propia y particulas ligeras.
--------------------------------------------------------------------------------
agregar("unicornio_pastel", "Unicornio Pastel", "Epico", "Unicornio", "cojines", rgb(255, 244, 252), rgb(168, 219, 250), rgb(255, 214, 128), Vector3.new(3.2, 5.1, 0.6))
agregar("dragon_turquesa", "Dragón Turquesa", "Epico", "Dragon", "libros", rgb(112, 221, 215), rgb(255, 237, 200), rgb(203, 170, 246), Vector3.new(-15.37, 14.8, -11.43))
agregar("estrellita_fugaz", "Estrellita Fugaz", "Epico", "Estrella", "galletas", rgb(255, 222, 130), rgb(255, 242, 185), rgb(255, 164, 205), Vector3.new(11.2, 23.0, -13.8))

--------------------------------------------------------------------------------
-- LEGENDARIO (1): luz fuerte, giro rapido y brillo especial, en la cima de la taza.
--------------------------------------------------------------------------------
agregar("rey_mantequilla", "Rey Mantequilla", "Legendario", "Rey", "taza", rgb(255, 212, 116), rgb(255, 241, 198), rgb(255, 141, 161), Vector3.new(21.0, 26.33, -14.0))

function Catalogo.Obtener(id: string): ItemCatalogo?
	return Catalogo.PorId[id]
end

function Catalogo.IdsValidos(): { [string]: boolean }
	local validos = {}
	for _, item in ipairs(Catalogo.Lista) do
		validos[item.id] = true
	end
	return validos
end

function Catalogo.ContarPorRareza(): { [string]: number }
	local conteo = {}
	for _, rareza in ipairs(Catalogo.OrdenRarezas) do
		conteo[rareza] = 0
	end
	for _, item in ipairs(Catalogo.Lista) do
		conteo[item.rareza] += 1
	end
	return conteo
end

return Catalogo
