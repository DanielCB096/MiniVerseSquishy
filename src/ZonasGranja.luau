--!strict
-- ZonasGranja — datos de la tercera zona del miniverso (prueba 8).
-- Misma forma que ZonasZoo/ZonasCocina. Apariciones no necesita cambios:
-- recibe esta zona, el catálogo por zona y las plantillas de granja.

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

local ZonasGranja = {}

ZonasGranja.CeldasActivas = 10

ZonasGranja.Zonas = {
	granja = {
		id = "granja",
		nombre = "Granja Squishy",
		celdasActivas = 10,
		puntos = {
			-- Huerto (5)
			p("huerto_entrada", "huerto", 39.0, 2.8, 84.0),
			p("huerto_medio", "huerto", 48.0, 2.8, 84.0),
			p("huerto_lindero", "huerto", 57.0, 2.8, 84.0),
			p("huerto_rincon", "huerto", 36.5, 2.8, 96.0),
			p("huerto_calabaza", "huerto", 58.0, 2.8, 96.0),

			-- Corral (5)
			p("corral_entrada", "corral", 71.0, 2.8, 86.0),
			p("corral_centro", "corral", 79.0, 2.8, 86.0),
			p("corral_prado", "corral", 87.0, 2.8, 86.0),
			p("corral_heno", "corral", 74.0, 2.8, 98.0),
			p("corral_establo", "corral", 94.0, 2.8, 97.0),

			-- Granero (4)
			p("granero_entrada", "granero", 73.0, 2.8, 45.0),
			p("granero_fardo", "granero", 74.0, 2.8, 58.0),
			p("granero_aldaba", "granero", 87.0, 2.8, 59.0),
			p("granero_polvo", "granero", 86.0, 2.8, 45.0),

			-- Estanque (4)
			p("estanque_nenufar", "estanque", 37.0, 2.8, 42.0),
			p("estanque_orilla", "estanque", 41.0, 2.8, 62.0),
			p("estanque_pato", "estanque", 58.0, 2.8, 42.0),
			p("estanque_compuerta", "estanque", 60.0, 2.8, 60.0),

			-- Molino (1) + cumbre (1): el épico solo sale en el molino y el
			-- legendario únicamente en la cima, el punto más difícil de la granja.
			p("molino_base", "molino", 98.0, 2.8, 78.9),
			p("molino_cumbre", "cumbre", 101.0, 21.8, 92.0),
		},
		rarezas = {
			Comun = {
				peso = 60,
				demoraReaparicion = 8,
				bonusRepeticion = 2,
				pesosZona = { huerto = 30, corral = 30, granero = 20, estanque = 20 },
			},
			Raro = {
				peso = 27,
				demoraReaparicion = 15,
				bonusRepeticion = 8,
				pesosZona = { huerto = 25, corral = 25, granero = 20, estanque = 30 },
			},
			Epico = {
				peso = 10,
				demoraReaparicion = 25,
				bonusRepeticion = 30,
				pesosZona = { molino = 100 },
			},
			Legendario = {
				peso = 3,
				demoraReaparicion = 45,
				bonusRepeticion = 150,
				pesosZona = { cumbre = 100 },
			},
		},
	},
}

function ZonasGranja.ObtenerZona(id: string): any?
	return ZonasGranja.Zonas[id]
end

function ZonasGranja.ZonaActiva(): any
	return ZonasGranja.Zonas.granja
end

function ZonasGranja.ContarPuntos(): number
	local total = 0
	for _, zona in pairs(ZonasGranja.Zonas) do
		total += #zona.puntos
	end
	return total
end

return ZonasGranja
