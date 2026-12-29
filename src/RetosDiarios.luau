--!strict
-- RetosDiarios — retos como datos. El día se toma del reloj del servidor (UTC).
-- La rotación usa el día del mes: 29 % 3 = 2 -> índice 3 = "Caza dulce" hoy.
-- Cambiar datos aquí añade retos; la lógica del servidor reconoce los tipos
-- "recolectar", "pisar_cojines" y "alcanzar_taza".

export type Reto = {
	id: string,
	nombre: string,
	descripcion: string,
	tipo: string,
	meta: number,
	premioMonedas: number,
}

local RetosDiarios = {}

RetosDiarios.Lista = {
	{
		id = "rebote_total",
		nombre = "Rebote total",
		descripcion = "Pisa los 5 cojines distintos",
		tipo = "pisar_cojines",
		meta = 5,
		premioMonedas = 150,
	},
	{
		id = "cumbre_cafe",
		nombre = "Cumbre de café",
		descripcion = "Alcanza la tapa de la taza gigante",
		tipo = "alcanzar_taza",
		meta = 1,
		premioMonedas = 200,
	},
	{
		id = "caza_dulce",
		nombre = "Caza dulce",
		descripcion = "Recoge 5 squishys",
		tipo = "recolectar",
		meta = 5,
		premioMonedas = 150,
	},
}

RetosDiarios.RecompensaDiariaDefecto = 150

function RetosDiarios.DiaServidor(): string
	return os.date("!%Y-%m-%d", os.time())
end

function RetosDiarios.SeleccionarParaDia(dia: string): Reto
	local numeroDia = tonumber(string.sub(dia, 9, 10)) or 1
	local indice = (math.floor(numeroDia) % #RetosDiarios.Lista) + 1
	return RetosDiarios.Lista[indice]
end

function RetosDiarios.Obtener(id: string): Reto?
	for _, reto in ipairs(RetosDiarios.Lista) do
		if reto.id == id then
			return reto
		end
	end
	return nil
end

return RetosDiarios
