-- CasaCatalogo
-- Datos de la mini casa de la cocina (prueba 6). Los muebles son registros:
-- id, nombre, precio, posición fija, constructor y presentación para el HUD.
-- La lógica de compra/colocación vive en Coleccion.server y CasaMuebles.luau.

local CasaCatalogo = {}

CasaCatalogo.Version = 1
CasaCatalogo.Zona = "cocina"
CasaCatalogo.Nombre = "Mi Mini Casa"

-- Límites de la estructura pastel construida en el place. Se usan para
-- documentación, pruebas de entrada/salida y futuras zonas que reutilicen el sistema.
CasaCatalogo.Casa = {
	Centro = Vector3.new(10.5, 0, 18.0),
	Ancho = 21.0,
	Fondo = 11.6,
	AlturaPared = 10.0,
	AlturaCumbrera = 14.25,
	PisoY = 0.5,
	InteriorMin = Vector3.new(0.6, 0.5, 12.8),
	InteriorMax = Vector3.new(20.4, 10.5, 23.2),
	Puerta = { X = 10.5, Z = 12.2, Ancho = 4.1, Alto = 7.2 },
	EntradaExterior = Vector3.new(10.5, 0.0, 10.8),
	EntradaInterior = Vector3.new(10.5, 0.5, 15.2),
}

CasaCatalogo.Orden = {
	"alfombra_nube",
	"cuadro_squishy",
	"planta_suculenta",
	"lampara_nube",
	"mesita_te",
	"cama_squishy",
	"estante_extra",
	"butaca_fresa",
}

CasaCatalogo.Muebles = {
	alfombra_nube = {
		id = "alfombra_nube",
		nombre = "Alfombra Nube",
		precio = 50,
		descripcion = "Una nube redonda y suave para el centro de tu casita.",
		Posicion = Vector3.new(9.6, 0.57, 17.7),
		Constructor = "AlfombraNube",
		Color = Color3.fromRGB(190, 174, 240),
		Anclaje = "piso",
	},
	cuadro_squishy = {
		id = "cuadro_squishy",
		nombre = "Cuadro Squishy Sonriente",
		precio = 120,
		descripcion = "Un cuadro pastel con carita feliz para la pared del fondo.",
		Posicion = Vector3.new(10.5, 7.45, 23.09),
		Constructor = "CuadroSquishy",
		Color = Color3.fromRGB(246, 196, 213),
		Anclaje = "pared",
	},
	planta_suculenta = {
		id = "planta_suculenta",
		nombre = "Planta Suculenta",
		precio = 260,
		descripcion = "Maceta coral con hojas de menta y una flor rosa.",
		Posicion = Vector3.new(18.9, 0.5, 21.9),
		Constructor = "PlantaSuculenta",
		Color = Color3.fromRGB(155, 218, 180),
		Anclaje = "piso",
	},
	lampara_nube = {
		id = "lampara_nube",
		nombre = "Lámpara Nube",
		precio = 520,
		descripcion = "Lámpara de pie con pantalla de nube y luz cálida.",
		Posicion = Vector3.new(7.0, 0.5, 22.0),
		Constructor = "LamparaNube",
		Color = Color3.fromRGB(255, 223, 162),
		Anclaje = "piso",
	},
	mesita_te = {
		id = "mesita_te",
		nombre = "Mesita de Té",
		precio = 900,
		descripcion = "Mesita redonda con tacita pastel para merendar en casa.",
		Posicion = Vector3.new(15.2, 0.5, 17.5),
		Constructor = "MesitaTe",
		Color = Color3.fromRGB(255, 214, 179),
		Anclaje = "piso",
	},
	cama_squishy = {
		id = "cama_squishy",
		nombre = "Cama Squishy",
		precio = 1500,
		descripcion = "Cama blandita con cabecera redonda, cobija lavanda y almohada.",
		Posicion = Vector3.new(3.3, 0.5, 19.4),
		Constructor = "CamaSquishy",
		Color = Color3.fromRGB(243, 173, 199),
		Anclaje = "piso",
	},
	estante_extra = {
		id = "estante_extra",
		nombre = "Estante de Tesoros",
		precio = 2400,
		descripcion = "Repisa de pared con libritos, frascos y una plantita mini.",
		Posicion = Vector3.new(19.72, 4.2, 15.2),
		Constructor = "EstanteExtra",
		Color = Color3.fromRGB(203, 177, 238),
		Anclaje = "pared",
	},
	butaca_fresa = {
		id = "butaca_fresa",
		nombre = "Butaca Fresa",
		precio = 4200,
		descripcion = "Sillón redondo y esponjoso con cojín crema.",
		Posicion = Vector3.new(15.0, 0.5, 21.3),
		Constructor = "ButacaFresa",
		Color = Color3.fromRGB(242, 158, 186),
		Anclaje = "piso",
	},
}

function CasaCatalogo.Obtener(muebleId)
	if type(muebleId) ~= "string" then
		return nil
	end
	return CasaCatalogo.Muebles[muebleId]
end

function CasaCatalogo.IdsValidos()
	local ids = {}
	for _, id in ipairs(CasaCatalogo.Orden) do
		ids[id] = true
	end
	return ids
end

function CasaCatalogo.Total()
	return #CasaCatalogo.Orden
end

return CasaCatalogo
