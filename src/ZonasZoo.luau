--!strict
-- ZonasZoo — datos de la segunda zona del miniverso (prueba 7).
-- Misma forma que ZonasCocina: puntos, hábitats y reglas por rareza. El motor
-- Apariciones recibe esta zona como dato y no necesita lógica nueva por animal.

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

local ZonasZoo = {}

ZonasZoo.CeldasActivas = 10

ZonasZoo.Zonas = {
	zoo = {
		id = "zoo",
		nombre = "Zoo Squishy",
		celdasActivas = 10,
		puntos = {
			-- Pradera (5)
			p("pradera_pasto", "pradera", -55.0, 3.4, 46.0),
			p("pradera_manzana", "pradera", -46.0, 3.4, 42.0),
			p("pradera_heno", "pradera", -59.0, 3.4, 55.0),
			p("pradera_cerca", "pradera", -43.0, 3.4, 56.0),
			p("pradera_flores", "pradera", -51.0, 3.4, 51.0),

			-- Estanque (5)
			p("estanque_orilla", "estanque", -5.0, 3.4, 43.0),
			p("estanque_juncos", "estanque", 7.0, 3.4, 44.0),
			p("estanque_puente", "estanque", 1.0, 3.4, 55.0),
			p("estanque_nenufar", "estanque", -3.0, 3.4, 51.0),
			p("estanque_isla", "estanque", 8.0, 3.4, 54.0),

			-- Selva suave (5)
			p("selva_liana", "selva", -56.0, 3.4, 76.0),
			p("selva_musgo", "selva", -45.0, 3.4, 74.0),
			p("selva_hojas", "selva", -59.0, 3.4, 88.0),
			p("selva_flor", "selva", -48.0, 3.4, 91.0),
			p("selva_roca", "selva", -42.0, 3.4, 84.0),

			-- Nieve (4) + cumbre difícil (1)
			p("nieve_iglu", "nieve", -5.0, 3.4, 76.0),
			p("nieve_copo", "nieve", 8.0, 3.4, 75.0),
			p("nieve_escultura", "nieve", -3.0, 3.4, 84.0),
			p("nieve_ventisquero", "nieve", 9.0, 3.4, 88.0),
			p("nieve_cumbre", "cumbre", 2.0, 8.0, 89.5),
		},
		rarezas = {
			Comun = {
				peso = 60,
				demoraReaparicion = 8,
				bonusRepeticion = 2,
				pesosZona = { pradera = 30, estanque = 25, selva = 25, nieve = 20 },
			},
			Raro = {
				peso = 27,
				demoraReaparicion = 15,
				bonusRepeticion = 8,
				pesosZona = { pradera = 15, estanque = 25, selva = 30, nieve = 30 },
			},
			Epico = {
				peso = 10,
				demoraReaparicion = 25,
				bonusRepeticion = 30,
				pesosZona = { selva = 100 },
			},
			Legendario = {
				peso = 3,
				demoraReaparicion = 45,
				bonusRepeticion = 150,
				-- Solo el único punto de la categoría cumbre (cima de nieve).
				pesosZona = { cumbre = 100 },
			},
		},
	},
}

function ZonasZoo.ObtenerZona(id: string): any?
	return ZonasZoo.Zonas[id]
end

function ZonasZoo.ZonaActiva(): any
	return ZonasZoo.Zonas.zoo
end

function ZonasZoo.ContarPuntos(): number
	local total = 0
	for _, zona in pairs(ZonasZoo.Zonas) do
		total += #zona.puntos
	end
	return total
end

return ZonasZoo
