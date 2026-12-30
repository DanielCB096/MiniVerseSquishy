-- SonidosCatalogo
-- Catálogo de datos del set ASMR original de SquishyMiniatura (prueba 5).
-- Los WAV fuente, su SHA-256 y la síntesis están en audio/asmr/manifest.json.
-- Los IDs son assets de audio cargados por el creador para esta experiencia.

local Catalogo = {}
Catalogo.Version = 1
Catalogo.Orden = {
	"squash",
	"pop",
	"collect_comun",
	"collect_raro",
	"collect_epico",
	"collect_legendario",
	"buy",
	"claim",
	"reject",
}

-- Volumen = amplitud lineal de AudioPlayer.Volume (0..10). Los valores bajos
-- son deliberados: el pico efectivo estimado queda entre -21.0 y -14.4 dBFS.
Catalogo.Grupos = {
	squash = {
		Etiqueta = "Aplastar cojín",
		Volumen = 0.30,
		VelocidadMin = 0.92,
		VelocidadMax = 1.08,
		Variantes = {
			{ AssetId = 119453269513981, Nombre = "asmr_squash_01", Duracion = 0.240 },
			{ AssetId = 117896451939217, Nombre = "asmr_squash_02", Duracion = 0.225 },
			{ AssetId = 72261186519795, Nombre = "asmr_squash_03", Duracion = 0.255 },
		},
	},
	pop = {
		Etiqueta = "Soltar cojín",
		Volumen = 0.28,
		VelocidadMin = 0.97,
		VelocidadMax = 1.03,
		Variantes = {
			{ AssetId = 140662061203174, Nombre = "asmr_bounce_pop", Duracion = 0.220 },
		},
	},
	collect_comun = {
		Etiqueta = "Recoger común",
		Volumen = 0.30,
		VelocidadMin = 0.995,
		VelocidadMax = 1.005,
		Variantes = {
			{ AssetId = 91012791525984, Nombre = "asmr_collect_comun", Duracion = 0.360 },
		},
	},
	collect_raro = {
		Etiqueta = "Recoger raro",
		Volumen = 0.31,
		VelocidadMin = 0.995,
		VelocidadMax = 1.005,
		Variantes = {
			{ AssetId = 74062778447767, Nombre = "asmr_collect_raro", Duracion = 0.480 },
		},
	},
	collect_epico = {
		Etiqueta = "Recoger épico",
		Volumen = 0.32,
		VelocidadMin = 0.995,
		VelocidadMax = 1.005,
		Variantes = {
			{ AssetId = 132522157322654, Nombre = "asmr_collect_epico", Duracion = 0.620 },
		},
	},
	collect_legendario = {
		Etiqueta = "Recoger legendario",
		Volumen = 0.34,
		VelocidadMin = 0.995,
		VelocidadMax = 1.005,
		Variantes = {
			{ AssetId = 127719972743388, Nombre = "asmr_collect_legendario", Duracion = 0.920 },
		},
	},
	buy = {
		Etiqueta = "Comprar mejora",
		Volumen = 0.30,
		VelocidadMin = 0.995,
		VelocidadMax = 1.005,
		Variantes = {
			{ AssetId = 122112363815235, Nombre = "asmr_buy_mejora", Duracion = 0.550 },
		},
	},
	claim = {
		Etiqueta = "Reclamar reto",
		Volumen = 0.31,
		VelocidadMin = 1.0,
		VelocidadMax = 1.0,
		Variantes = {
			{ AssetId = 106151897380389, Nombre = "asmr_claim_reto", Duracion = 0.950 },
		},
	},
	reject = {
		Etiqueta = "Rechazo suave",
		Volumen = 0.25,
		VelocidadMin = 1.0,
		VelocidadMax = 1.0,
		Variantes = {
			{ AssetId = 115871093904024, Nombre = "asmr_reject_suave", Duracion = 0.330 },
		},
	},
}

return Catalogo
