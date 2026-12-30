--!strict
-- CatalogoSquishys
-- Fuente unica del catalogo: mini-squishys de cocina, zoo, granja y escuela,
-- sus rarezas, ingresos por minuto y coordenadas de aparicion por zona.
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
Catalogo.Total = 20 -- compatibilidad: total de la cocina
Catalogo.TotalZoo = 12
Catalogo.TotalGranja = 12
Catalogo.TotalEscuela = 12
Catalogo.TotalGlobal = 56
Catalogo.Lista = {} -- cocina (compatibilidad con sistemas existentes)
Catalogo.PorId = {}
Catalogo.Todas = {}
Catalogo.PorZona = { cocina = Catalogo.Lista, zoo = {}, granja = {}, escuela = {} }
Catalogo.ZooLista = Catalogo.PorZona.zoo
Catalogo.GranjaLista = Catalogo.PorZona.granja
Catalogo.EscuelaLista = Catalogo.PorZona.escuela
Catalogo.TotalesRarezaPorZona = {
	cocina = { Comun = 10, Raro = 6, Epico = 3, Legendario = 1 },
	zoo = { Comun = 6, Raro = 4, Epico = 1, Legendario = 1 },
	granja = { Comun = 6, Raro = 4, Epico = 1, Legendario = 1 },
	escuela = { Comun = 6, Raro = 4, Epico = 1, Legendario = 1 },
}

local function agregar(
	id: string,
	nombre: string,
	rareza: Rareza,
	arquetipo: string,
	ubicacion: string,
	primario: Color3,
	secundario: Color3,
	acento: Color3,
	posicion: Vector3,
	zona: string?
)
	local item: ItemCatalogo = {
		id = id,
		nombre = nombre,
		rareza = rareza,
		zona = zona or "cocina",
		arquetipo = arquetipo,
		ubicacion = ubicacion,
		primario = primario,
		secundario = secundario,
		acento = acento,
		posicion = posicion,
		orden = #Catalogo.Todas + 1,
	}
	table.insert(Catalogo.Todas, item)
	table.insert(Catalogo.PorZona[item.zona], item)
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

--------------------------------------------------------------------------------
-- ZOO SQUISHY (12): registros nuevos, misma lógica y mismas tarifas por rareza.
-- La cocina conserva Catalogo.Lista (20); el zoo vive en Catalogo.ZooLista.
--------------------------------------------------------------------------------
-- Pradera (3): 2 comunes + 1 raro
agregar("vaca_pastel", "Vaca Pastel", "Comun", "Vaca", "pradera", rgb(255, 218, 230), rgb(255, 244, 231), rgb(238, 142, 180), Vector3.new(-55, 3.4, 46), "zoo")
agregar("ovejita_nube", "Ovejita Nube", "Comun", "Oveja", "pradera", rgb(245, 241, 255), rgb(210, 197, 245), rgb(255, 166, 202), Vector3.new(-46, 3.4, 42), "zoo")
agregar("poni_caramelo", "Poni Caramelo", "Raro", "Poni", "pradera", rgb(255, 205, 168), rgb(255, 232, 190), rgb(196, 155, 239), Vector3.new(-43, 3.4, 56), "zoo")
-- Estanque (3): 2 comunes + 1 raro
agregar("patito_limon", "Patito Limón", "Comun", "Patito", "estanque", rgb(255, 236, 158), rgb(255, 248, 211), rgb(255, 158, 122), Vector3.new(-5, 3.4, 43), "zoo")
agregar("tortuguita_matcha", "Tortuguita Matcha", "Comun", "Tortuga", "estanque", rgb(176, 224, 187), rgb(223, 240, 186), rgb(133, 180, 149), Vector3.new(7, 3.4, 44), "zoo")
agregar("pez_arcoiris", "Pez Arcoíris", "Raro", "Pez", "estanque", rgb(163, 222, 247), rgb(255, 192, 217), rgb(255, 231, 157), Vector3.new(1, 3.4, 55), "zoo")
-- Selva suave (3): 1 común + 1 raro + 1 épico
agregar("monito_durazno", "Monito Durazno", "Comun", "Monito", "selva", rgb(255, 205, 165), rgb(255, 236, 210), rgb(188, 144, 115), Vector3.new(-56, 3.4, 76), "zoo")
agregar("tucan_fresa", "Tucán Fresa", "Raro", "Tucan", "selva", rgb(255, 155, 185), rgb(255, 221, 169), rgb(95, 77, 109), Vector3.new(-45, 3.4, 74), "zoo")
agregar("tigre_mantequilla", "Tigre Mantequilla", "Epico", "Tigre", "selva", rgb(255, 205, 112), rgb(255, 243, 202), rgb(169, 123, 83), Vector3.new(-42, 3.4, 84), "zoo")
-- Nieve (3): 1 común + 1 raro + 1 legendario
agregar("foca_azucar", "Foca Azúcar", "Comun", "Foca", "nieve", rgb(228, 241, 255), rgb(194, 224, 246), rgb(125, 172, 210), Vector3.new(-5, 3.4, 76), "zoo")
agregar("zorro_artico", "Zorro Ártico", "Raro", "Zorro", "nieve", rgb(234, 244, 255), rgb(197, 223, 246), rgb(154, 193, 236), Vector3.new(9, 3.4, 88), "zoo")
agregar("oso_polar_malvavisco", "Oso Polar Malvavisco", "Legendario", "OsoPolar", "cumbre", rgb(245, 250, 255), rgb(203, 229, 250), rgb(255, 207, 128), Vector3.new(2, 8.0, 89.5), "zoo")

--------------------------------------------------------------------------------
-- GRANJA SQUISHY (12): registros nuevos de la prueba 8. La lista de cocina y
-- la del zoo no cambian; la granja vive en Catalogo.GranjaLista.
--------------------------------------------------------------------------------
-- Comunes (6): 2 huerto, 2 corral, 1 granero, 1 huerto/calabaza
agregar("corderito_algodon", "Corderito Algodón", "Comun", "Corderito", "huerto", rgb(255, 247, 250), rgb(229, 214, 248), rgb(255, 167, 205), Vector3.new(42, 2.8, 84), "granja")
agregar("cochinita_fresa", "Cochinita Fresa", "Comun", "Cochinita", "corral", rgb(255, 190, 211), rgb(255, 225, 236), rgb(225, 140, 178), Vector3.new(78, 2.8, 84), "granja")
agregar("pollito_miel", "Pollito Miel", "Comun", "PollitoMiel", "granero", rgb(255, 227, 147), rgb(255, 246, 203), rgb(255, 161, 99), Vector3.new(74, 2.8, 45), "granja")
agregar("conejito_avena", "Conejito Avena", "Comun", "ConejitoAvena", "huerto", rgb(236, 213, 187), rgb(255, 242, 224), rgb(255, 157, 184), Vector3.new(39, 2.8, 98), "granja")
agregar("vaquita_leche", "Vaquita Leche", "Comun", "VaquitaLeche", "corral", rgb(255, 239, 246), rgb(214, 233, 250), rgb(174, 159, 229), Vector3.new(90, 2.8, 84), "granja")
agregar("calabacita_pastel", "Calabacita Pastel", "Comun", "Calabacita", "huerto", rgb(255, 165, 131), rgb(172, 226, 190), rgb(255, 206, 116), Vector3.new(57, 2.8, 96), "granja")

-- Raros (4): uno por área de trabajo
agregar("pato_turquesa", "Pato Turquesa", "Raro", "Pato", "estanque", rgb(137, 207, 232), rgb(221, 245, 250), rgb(255, 201, 132), Vector3.new(40, 2.8, 42), "granja")
agregar("burrito_caramelo", "Burrito Caramelo", "Raro", "Burrito", "corral", rgb(233, 189, 148), rgb(255, 236, 207), rgb(193, 159, 234), Vector3.new(84, 2.8, 96), "granja")
agregar("espantapajaros_durazno", "Espantapájaros Durazno", "Raro", "Espantapajaros", "huerto", rgb(255, 195, 148), rgb(255, 231, 180), rgb(185, 158, 232), Vector3.new(60, 2.8, 84), "granja")
agregar("tractorcito_menta", "Tractorcito Menta", "Raro", "Tractor", "granero", rgb(154, 225, 195), rgb(255, 239, 158), rgb(233, 145, 172), Vector3.new(86, 2.8, 43), "granja")

-- Épico (1): solo en el punto de la base del molino
agregar("gallina_arcoiris", "Gallina Arcoíris", "Epico", "GallinaArcoiris", "molino", rgb(255, 213, 234), rgb(185, 227, 255), rgb(255, 231, 147), Vector3.new(98, 2.8, 78.9), "granja")

-- Legendario (1): únicamente en la cima del molino (punto cumbre)
agregar("girasol_guardian", "Girasol Guardián", "Legendario", "GirasolGuardian", "cumbre", rgb(255, 222, 125), rgb(172, 230, 187), rgb(255, 170, 204), Vector3.new(101, 21.8, 92), "granja")

--------------------------------------------------------------------------------
-- ESCUELA SQUISHY (12): registros nuevos de la prueba 9. La cocina (20), el
-- zoo (12) y la granja (12) no cambian; la escuela vive en Catalogo.EscuelaLista.
-- Cada plantilla se construye en una coordenada de su propia área.
--------------------------------------------------------------------------------
-- Aula (3 comunes + 1 raro)
agregar("lapiz_pastel", "Lápiz Pastel", "Comun", "LapizPastel", "aula", rgb(255, 205, 128), rgb(255, 236, 214), rgb(255, 160, 196), Vector3.new(137, 2.8, 84), "escuela")
agregar("goma_nube", "Goma Nube", "Comun", "GomaNube", "aula", rgb(190, 226, 250), rgb(236, 246, 255), rgb(255, 168, 200), Vector3.new(145, 2.8, 83.5), "escuela")
agregar("mochila_cohete", "Mochila Cohete", "Comun", "MochilaCohete", "aula", rgb(186, 168, 240), rgb(255, 183, 208), rgb(255, 228, 150), Vector3.new(132.5, 2.8, 95), "escuela")
agregar("buho_profesor", "Búho Profesor", "Raro", "BuhoProfesor", "aula", rgb(196, 170, 236), rgb(255, 240, 214), rgb(255, 210, 120), Vector3.new(153, 2.8, 86), "escuela")

-- Biblioteca (2 comunes + 1 raro)
agregar("libro_dormilon", "Libro Dormilón", "Comun", "LibroDormilon", "biblioteca", rgb(160, 220, 196), rgb(255, 246, 226), rgb(255, 170, 150), Vector3.new(145, 2.8, 56), "escuela")
agregar("gusanito_lector", "Gusanito Lector", "Comun", "GusanitoLector", "biblioteca", rgb(186, 232, 160), rgb(255, 232, 176), rgb(255, 164, 190), Vector3.new(135, 2.8, 54), "escuela")
agregar("globo_terraqueo", "Globo Terráqueo", "Raro", "GloboTerraqueo", "biblioteca", rgb(136, 202, 240), rgb(168, 226, 174), rgb(255, 222, 142), Vector3.new(152, 2.8, 52), "escuela")

-- Patio (1 comun + 1 raro)
agregar("manzana_maestra", "Manzana Maestra", "Comun", "ManzanaMaestra", "patio", rgb(255, 152, 160), rgb(255, 226, 188), rgb(150, 214, 148), Vector3.new(163, 2.8, 77), "escuela")
agregar("cometa_pastel", "Cometa Pastel", "Raro", "CometaPastel", "patio", rgb(255, 190, 220), rgb(255, 232, 160), rgb(158, 214, 246), Vector3.new(163, 2.8, 68), "escuela")

-- Alberca (1 raro)
agregar("flotador_burbuja", "Flotador Burbuja", "Raro", "FlotadorBurbuja", "alberca", rgb(140, 216, 232), rgb(255, 238, 190), rgb(255, 170, 204), Vector3.new(181, 2.8, 77), "escuela")

-- Cancha (1 epico): vive en el centro de la cancha
agregar("trofeo_campeon", "Trofeo Campeón", "Epico", "TrofeoCampeon", "cancha", rgb(255, 215, 120), rgb(255, 242, 196), rgb(160, 220, 250), Vector3.new(188, 2.8, 54), "escuela")

-- Campanario (1 legendario): únicamente en la cima del campanario
agregar("campana_estelar", "Campana Estelar", "Legendario", "CampanaEstelar", "campanario", rgb(255, 224, 142), rgb(198, 176, 250), rgb(144, 224, 244), Vector3.new(168, 21.8, 94), "escuela")

function Catalogo.Obtener(id: string): ItemCatalogo?
	return Catalogo.PorId[id]
end

function Catalogo.IdsValidos(): { [string]: boolean }
	local validos = {}
	for _, item in ipairs(Catalogo.Todas) do
		validos[item.id] = true
	end
	return validos
end

function Catalogo.ContarPorRareza(zona: string?): { [string]: number }
	local conteo = {}
	for _, rareza in ipairs(Catalogo.OrdenRarezas) do
		conteo[rareza] = 0
	end
	local lista = zona and Catalogo.PorZona[zona] or Catalogo.Lista
	for _, item in ipairs(lista) do
		conteo[item.rareza] += 1
	end
	return conteo
end

return Catalogo
