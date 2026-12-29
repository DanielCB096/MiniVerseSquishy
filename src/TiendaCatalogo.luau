--!strict
-- TiendaCatalogo — oferta de la tienda como datos.
-- El cliente usa estos nombres/precios solo para dibujar botones.
-- El servidor ignora cualquier precio o moneda enviados por el cliente y
-- siempre consulta este catálogo para cobrar y conceder.

export type Producto = {
	id: string,
	nombre: string,
	descripcion: string,
	precio: number,
	tipo: "permanente" | "temporal",
	duracionSegundos: number?,
}

local TiendaCatalogo = {}

TiendaCatalogo.Orden = {
	"trampolin_mejor",
	"pista_raro",
	"acceso_zona_alta",
}

TiendaCatalogo.Productos = {
	trampolin_mejor = {
		id = "trampolin_mejor",
		nombre = "Trampolín mejor",
		descripcion = "Permanente. Tus saltos en cojines te impulsan mucho más alto.",
		precio = 40,
		tipo = "permanente",
	},
	pista_raro = {
		id = "pista_raro",
		nombre = "Pista de raro",
		descripcion = "20 s de flecha y brillo hacia el squishy más raro del mapa.",
		precio = 20,
		tipo = "temporal",
		duracionSegundos = 20,
	},
	acceso_zona_alta = {
		id = "acceso_zona_alta",
		nombre = "Acceso zona alta",
		descripcion = "Permanente. Vuelve sólidas las galletas hacia la taza.",
		precio = 80,
		tipo = "permanente",
	},
}

function TiendaCatalogo.Obtener(id: string): Producto?
	return TiendaCatalogo.Productos[id]
end

return TiendaCatalogo
