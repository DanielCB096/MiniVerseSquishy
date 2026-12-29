--!strict
-- ZonasCocina — datos de la zona, no lógica de juego.
-- Para una zona nueva se copia esta estructura de datos (puntos, pesos, tiempos)
-- y el servidor la usa sin cambiar el motor de aparición, tienda ni reto.
--
-- `posicion` es el centro del modelo flotante. Los puntos están repartidos en
-- 35 coordenadas únicas: 5 cojines, 4 libros, 6 galletas, 4 taza, 5 escondites,
-- 6 zonas altas (cima del libro más alto) y 5 puntos de mesa.

export type PuntoAparicion = {
	id: string,
	zona: string,
	posicion: Vector3,
}

export type ReglaRareza = {
	peso: number,
	demoraReaparicion: number,
	bonusRepeticion: number,
	pesosZona: { [string]: number },
}

local function p(id: string, zona: string, x: number, y: number, z: number): PuntoAparicion
	return { id = id, zona = zona, posicion = Vector3.new(x, y, z) }
end

local ZonasCocina = {}

ZonasCocina.CeldasActivas = 12

ZonasCocina.Zonas = {
	cocina = {
		id = "cocina",
		nombre = "Cocina Gigante",
		puntos = {
			-- Cojines (5)
			p("cojin_rosa", "cojines", -14.0, 5.1, 6.0),
			p("cojin_menta", "cojines", -8.3, 5.1, 4.5),
			p("cojin_lavanda", "cojines", -2.6, 5.1, 1.8),
			p("cojin_limon", "cojines", 3.2, 5.1, 0.6),
			p("cojin_durazno", "cojines", 9.0, 5.1, -2.4),

			-- Libros (4)
			p("libro_marcapaginas", "libros", -12.2, 8.0, -1.6),
			p("libro2_frente", "libros", -11.78, 11.2, -5.31),
			p("libro3_jardin", "libros", -15.37, 14.8, -11.43),
			p("libro3_izquierda", "libros", -24.08, 14.8, -10.85),

			-- Galletas flotantes (6)
			p("galleta_fresa", "galletas", 14.6, 8.4, 0.0),
			p("galleta_vainilla", "galletas", 18.2, 11.4, 1.6),
			p("galleta_menta", "galletas", 15.8, 14.3, -2.2),
			p("galleta_lavanda", "galletas", 13.5, 17.2, -6.0),
			p("galleta_durazno", "galletas", 12.3, 20.1, -10.7),
			p("galleta_cielo", "galletas", 11.2, 23.0, -13.8),

			-- Tapa de la taza (4)
			p("taza_centro", "taza", 21.0, 26.33, -14.0),
			p("taza_izquierda", "taza", 16.2, 26.33, -14.0),
			p("taza_derecha", "taza", 25.8, 26.33, -14.0),
			p("taza_frente", "taza", 21.0, 26.33, -9.2),

			-- Escondites (5)
			p("escondite_asa", "escondites", 31.4, 3.4, -16.8),
			p("escondite_vitrina", "escondites", 29.4, 3.4, 8.5),
			p("escondite_rincon_izq", "escondites", -32.0, 3.4, 18.5),
			p("escondite_vitrina_norte", "escondites", 29.6, 3.4, 3.4),
			p("escondite_rincon_der", "escondites", 32.2, 3.4, 20.2),

			-- Zonas altas: cima del libro más alto, 6 perchas extra (6)
			p("alta_libro3_a", "altas", -13.92, 14.8, -18.66),
			p("alta_libro3_b", "altas", -17.41, 14.8, -18.12),
			p("alta_libro3_c", "altas", -21.72, 14.8, -16.80),
			p("alta_libro3_d", "altas", -25.87, 14.8, -15.01),
			p("alta_libro3_e", "altas", -28.64, 14.8, -12.07),
			p("alta_libro3_f", "altas", -12.75, 14.8, -14.84),

			-- Mesa (5)
			p("mesa_junto_vitrina", "mesa", 19.0, 3.4, 11.0),
			p("mesa_florcita", "mesa", -18.3, 3.4, 1.8),
			p("mesa_ranita", "mesa", 10.6, 3.4, -8.6),
			p("mesa_izquierda", "mesa", -26.0, 3.4, 14.5),
			p("mesa_frente", "mesa", -7.0, 3.4, 10.5),
		},
		-- Pesos base por sorteo. Se normalizan entre las opciones disponibles.
		rarezas = {
			Comun = {
				peso = 60,
				demoraReaparicion = 8,
				bonusRepeticion = 2,
				pesosZona = { cojines = 30, mesa = 25, escondites = 15, libros = 10, galletas = 10, taza = 5, altas = 5 },
			},
			Raro = {
				peso = 27,
				demoraReaparicion = 15,
				bonusRepeticion = 8,
				pesosZona = { cojines = 8, mesa = 5, escondites = 15, libros = 20, galletas = 25, taza = 10, altas = 17 },
			},
			Epico = {
				peso = 10,
				demoraReaparicion = 25,
				bonusRepeticion = 30,
				pesosZona = { libros = 22, galletas = 30, taza = 18, altas = 25, escondites = 5 },
			},
			Legendario = {
				peso = 3,
				demoraReaparicion = 45,
				bonusRepeticion = 150,
				pesosZona = { altas = 75, taza = 25 },
			},
		},
	},
}

function ZonasCocina.ObtenerZona(id: string): any?
	return ZonasCocina.Zonas[id]
end

function ZonasCocina.ZonaActiva(): any
	return ZonasCocina.Zonas.cocina
end

function ZonasCocina.ContarPuntos(): number
	local total = 0
	for _, zona in pairs(ZonasCocina.Zonas) do
		total += #zona.puntos
	end
	return total
end

return ZonasCocina
