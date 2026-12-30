--!strict
-- ZonasEscuela — datos de la cuarta zona del miniverso (prueba 9).
-- Misma forma que ZonasGranja/ZonasZoo/ZonasCocina. Apariciones no necesita
-- cambios: recibe esta zona, el catálogo por zona y las plantillas de escuela.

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

local ZonasEscuela = {}

ZonasEscuela.CeldasActivas = 10

ZonasEscuela.Zonas = {
	escuela = {
		id = "escuela",
		nombre = "Escuela Squishy",
		celdasActivas = 10,
		puntos = {
			-- Aula (5)
			p("aula_pupitre", "aula", 137, 2.8, 84),
			p("aula_pizarron", "aula", 145, 2.8, 83.5),
			p("aula_patio", "aula", 143, 2.8, 78),
			p("aula_libros", "aula", 153, 2.8, 86),
			p("aula_rincon", "aula", 132.5, 2.8, 95),

			-- Biblioteca (4)
			p("biblio_estante", "biblioteca", 135, 2.8, 54),
			p("biblio_lectura", "biblioteca", 145, 2.8, 56),
			p("biblio_mundo", "biblioteca", 152, 2.8, 52),
			p("biblio_ventana", "biblioteca", 154, 2.8, 42),

			-- Patio (4)
			p("patio_jardin", "patio", 163, 2.8, 68),
			p("patio_fuente", "patio", 173, 2.8, 68),
			p("patio_banco", "patio", 163, 2.8, 77),
			p("patio_pistas", "patio", 173, 2.8, 77),

			-- Cancha (4)
			p("cancha_aro", "cancha", 190, 2.8, 48),
			p("cancha_lateral", "cancha", 186, 2.8, 36),
			p("cancha_banda", "cancha", 199, 2.8, 58),
			p("cancha_centro", "cancha", 188, 2.8, 54),

			-- Alberca (2)
			p("alberca_orilla", "alberca", 181, 2.8, 77),
			p("alberca_trampolin", "alberca", 199, 2.8, 96),

			-- Campanario (1): el legendario solo sale en la cima, el punto más
			-- difícil de la escuela. El épico solo sale en la cancha.
			p("campanario_cima", "campanario", 168, 21.8, 94),
		},
		rarezas = {
			Comun = {
				peso = 60,
				demoraReaparicion = 8,
				bonusRepeticion = 2,
				pesosZona = { aula = 30, biblioteca = 30, patio = 20, cancha = 10, alberca = 10 },
			},
			Raro = {
				peso = 27,
				demoraReaparicion = 15,
				bonusRepeticion = 8,
				pesosZona = { aula = 25, biblioteca = 25, patio = 20, cancha = 15, alberca = 15 },
			},
			Epico = {
				peso = 10,
				demoraReaparicion = 25,
				bonusRepeticion = 30,
				pesosZona = { cancha = 100 },
			},
			Legendario = {
				peso = 3,
				demoraReaparicion = 45,
				bonusRepeticion = 150,
				pesosZona = { campanario = 100 },
			},
		},
	},
}

function ZonasEscuela.ObtenerZona(id: string): any?
	return ZonasEscuela.Zonas[id]
end

function ZonasEscuela.ZonaActiva(): any
	return ZonasEscuela.Zonas.escuela
end

function ZonasEscuela.ContarPuntos(): number
	local total = 0
	for _, zona in pairs(ZonasEscuela.Zonas) do
		total += #zona.puntos
	end
	return total
end

return ZonasEscuela
