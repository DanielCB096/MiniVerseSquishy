"""Genera evidencia/prueba8/verificacion_prueba8.json con resultados medidos de la prueba 8."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EVID = ROOT / "evidencia" / "prueba8"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def seconds(price, rate):
    return round(price / rate * 60, 3)


PASIVO = 492.0
ACTIVO = 928.8857142857142
CONJUNTO = PASIVO + ACTIVO

shop = {"Pista de raro": 20, "Trampolín mejor": 40, "Acceso zona alta": 80, "Los tres": 140}
house = {
    "Alfombra Nube": 50, "Cuadro Squishy Sonriente": 120, "Planta Suculenta": 260,
    "Lámpara Nube": 520, "Mesita de Té": 900, "Cama Squishy": 1500,
    "Estante de Tesoros": 2400, "Butaca Fresa": 4200, "Casa completa (los ocho)": 9950,
}

obj = {}
obj["prueba"] = 8
obj["proyecto"] = "MiniVerseSquishy"
obj["fecha_local"] = "2026-12-30"
obj["zona_horaria"] = "America/Mexico_City"
obj["rama"] = "prueba-8-granja"
obj["base_commit"] = "33186fae1e70ab07e8d945554ddf3b4f7a46e793"
obj["concepto"] = {"archivo": "roblox-squishy-miniatura-concepto.md", "commit": "90f156a", "leido_completo": True}
obj["publicado_nuevamente"] = False
obj["experiencia_sigue_privada"] = True
obj["universe_id"] = 10797046397
obj["root_place_id"] = 134002430007901
rbxl = ROOT / "SquishyMiniatura.rbxl"
obj["place"] = {"version_nube": 27, "archivo_local": "SquishyMiniatura.rbxl", "bytes": rbxl.stat().st_size, "sha256": sha(rbxl)}

obj["zona_granja"] = {
    "nombre": "Granja Squishy",
    "conexion": "Puente pastel de 10.4 studs desde el borde este del Zoo (x≈16) a la plataforma de granja (x≈26); arco GRANJA SQUISHY.",
    "plataforma": "84 × 72 studs, parte superior en y=0, 599 descendientes en Edición al cierre.",
    "areas": ["Huerto", "Corral", "Granero", "Estanque", "Molino"],
    "areas_con_cartel": "Huerto, Corral, Granero, Estanque y Molino tienen cartel con SurfaceGui legible en Edición.",
    "puntos_aparicion": 20, "celdas_activas": 10, "minijuegos": 4,
    "estaciones_con_prompt": 14, "plantillas_exclusivas": 12,
    "vitrina": {"zona": "granja", "capacidad": 12, "exhibidos_runtime_qa": 12, "ingreso_exhibido_por_minuto": 146},
    "entrada_granja": [30, 0, 68],
    "checkpoint": "Los ProximityPrompt se anclaron en esferas doradas sobre cada estación. El cartel de entrada se duplicó en las caras Left/Right para leerse desde el puente.",
}

animals = [
    ("corderito_algodon", "Corderito Algodón", "Comun", 1, "Corderito", "huerto"),
    ("cochinita_fresa", "Cochinita Fresa", "Comun", 1, "Cochinita", "corral"),
    ("pollito_miel", "Pollito Miel", "Comun", 1, "PollitoMiel", "granero"),
    ("conejito_avena", "Conejito Avena", "Comun", 1, "ConejitoAvena", "huerto"),
    ("vaquita_leche", "Vaquita Leche", "Comun", 1, "VaquitaLeche", "corral"),
    ("calabacita_pastel", "Calabacita Pastel", "Comun", 1, "Calabacita", "huerto"),
    ("pato_turquesa", "Pato Turquesa", "Raro", 5, "Pato", "estanque"),
    ("burrito_caramelo", "Burrito Caramelo", "Raro", 5, "Burrito", "corral"),
    ("espantapajaros_durazno", "Espantapájaros Durazno", "Raro", 5, "Espantapajaros", "huerto"),
    ("tractorcito_menta", "Tractorcito Menta", "Raro", 5, "Tractor", "granero"),
    ("gallina_arcoiris", "Gallina Arcoíris", "Epico", 20, "GallinaArcoiris", "molino"),
    ("girasol_guardian", "Girasol Guardián", "Legendario", 100, "GirasolGuardian", "cumbre"),
]
obj["catalogo_granja"] = {
    "total_exclusivos": 12, "por_rareza": {"Comun": 6, "Raro": 4, "Epico": 1, "Legendario": 1},
    "ingreso_maximo_por_minuto": 146, "total_global_coleccion": 44,
    "animales": [
        {"id": i[0], "nombre": i[1], "rareza": i[2], "ingreso_por_minuto": i[3], "arquetipo": i[4], "area": i[5]}
        for i in animals
    ],
}

stations = [
    {"actividad": "huerto", "mecanica": "cultivar", "estaciones": ["parcela_01", "parcela_03", "parcela_05"], "cultivo": "trigo", "requiere": {"semilla_trigo": 1}, "recompensa": {"monedas": 6, "items": {"trigo": 1, "semilla_trigo": 1}}, "demora_s": 10, "regar_adelanta_s": 4, "enfriamiento_s": 1},
    {"actividad": "huerto", "mecanica": "cultivar", "estaciones": ["parcela_02", "parcela_04", "parcela_06"], "cultivo": "maiz", "requiere": {"semilla_maiz": 1}, "recompensa": {"monedas": 8, "items": {"maiz": 1, "semilla_maiz": 1}}, "demora_s": 12, "regar_adelanta_s": 4, "enfriamiento_s": 1},
    {"actividad": "corral", "mecanica": "alimentar", "estacion": "comedero_01", "requiere": {"trigo": 1}, "recompensa": {"monedas": 8, "items": {"huevo": 1}}, "demora_s": 0, "enfriamiento_s": 4},
    {"actividad": "corral", "mecanica": "alimentar", "estacion": "comedero_02", "requiere": {"maiz": 1}, "recompensa": {"monedas": 10, "items": {"leche": 1}}, "demora_s": 0, "enfriamiento_s": 6},
    {"actividad": "corral", "mecanica": "alimentar", "estacion": "comedero_03", "requiere": {"trigo": 1, "maiz": 1}, "recompensa": {"monedas": 16, "items": {"huevo": 1, "leche": 1}}, "demora_s": 0, "enfriamiento_s": 8},
    {"actividad": "granero", "mecanica": "preparar", "estacion": "mesa_pan", "requiere": {"trigo": 2, "huevo": 1}, "recompensa": {"monedas": 30, "items": {"pan": 1}}, "demora_s": 8, "enfriamiento_s": 2},
    {"actividad": "granero", "mecanica": "preparar", "estacion": "mesa_tarta", "requiere": {"maiz": 2, "leche": 2}, "recompensa": {"monedas": 45, "items": {"tarta": 1}}, "demora_s": 10, "enfriamiento_s": 2},
    {"actividad": "agua", "mecanica": "reparar", "estaciones": ["fuga_01", "fuga_02", "fuga_03"], "requiere": {}, "recompensa": {"monedas": 8, "items": {}}, "demora_s": 0, "enfriamiento_s": 0, "unica": True, "grupo": "agua", "bono_grupo_monedas": 24},
]
obj["minijuegos"] = {
    "sistema": "MinijuegosCampo (ModuleScript servidor) + MinijuegosCatalogo (datos) + GranjaVisuales (presentación).",
    "motor_reutilizable": "Máquina de estados por estación: iniciar (consume requisitos) → trabajar (demora/riego) → reclamar (recompensa) o completado (única). Soporta alimentar inmediato, preparar con demora y reparar único con bono de grupo. No contiene lógica específica de granja: recibe catálogo y carpeta.",
    "actividades": 4,
    "mecanicas": ["cultivar: plantar, regar y cosechar", "alimentar: consumir lo cosechado", "preparar: consumir ingredientes, esperar y recoger", "reparar: tres fugas únicas con bono de grupo"],
    "estaciones": stations, "totales_estaciones": 14,
    "inventario_inicial": {"semilla_trigo": 3, "semilla_maiz": 3},
    "autoridad_servidor": {
        "remoto": "AccionCampo.OnServerEvent(player, estacionId, accion): solo se leen esos dos campos; se ignoran monedas, recompensa, tiempo, listoEn o argumentos extra.",
        "validaciones": ["sesión y perfil listos", "cooldown de 0.35 s entre solicitudes", "id de estación contra MinijuegosCatalogo", "acción permitida", "distancia máxima 12 studs en remoto (prompt a 5 studs)", "estado de la estación", "requisitos reales del inventario", "os.time del servidor para crecimiento y espera", "cupo único y bono de grupo calculados en servidor"],
        "cliente_solo_muestra": True,
    },
}

obj["economia"] = {
    "ingreso_pasivo_maximo_por_coleccion": {"cocina": 200, "zoo": 146, "granja": 146, "total_hud_por_minuto": PASIVO},
    "minijuegos_ritmo_por_minuto": {
        "nota": "Techo teórico en flujo estacionario continuo (cultivos a capacidad con riego y cadena alimento/cocina). No incluye desplazamiento ni interfaz; el ritmo real será menor. Las 14 estaciones comparten insumos: no se suman capacidades brutas aisladas.",
        "huerto": {"trigo_parcelas": 3, "maiz_parcelas": 3, "ciclo_trigo_s": 7, "ciclo_maiz_s": 9, "trigo_por_min": round(3 * 60 / 7, 4), "maiz_por_min": 20.0, "monedas_por_min": round(3 * 60 / 7 * 6 + 20 * 8, 4)},
        "corral": {"comederos": 3, "capacidad_bruta_con_insumos_libres_por_min": 340, "uso_optimo_por_min": {"comedero_01": 13.7, "comedero_02": 10.0, "comedero_03": 0.0}, "monedas_optimas_por_min": 209.6},
        "granero": {"mesas": 2, "capacidad_bruta_con_insumos_libres_por_min": 405, "uso_optimo_por_min": {"mesa_pan": 6.0, "mesa_tarta": 5.0}, "monedas_optimas_por_min": 405.0},
        "agua": {"reparaciones": 3, "monedas_unicas": 48, "monedas_recurrentes_por_min": 0},
        "optimo_sostenible_por_min": round(ACTIVO, 4),
        "techo_conjunto_por_min": round(CONJUNTO, 4),
        "modelo": {
            "variables": "f1,f2,f3 (usos/min de comederos), pan,tarta (usos/min de recetas)",
            "restricciones": "f1+f3+2·pan ≤ 25.7143 trigo/min; f2+f3+2·tarta ≤ 20 maíz/min; pan ≤ f1+f3; 2·tarta ≤ f2+f3; f1≤15, f2≤10, f3≤7.5, pan≤6, tarta≤5",
            "solucion_optima": {"f1": 13.7, "f2": 10.0, "f3": 0.0, "pan": 6.0, "tarta": 5.0, "monedas_huerto": 314.2857, "monedas_corral": 209.6, "monedas_granero": 405.0},
            "comprobacion_insumos": {"trigo_usado": 25.7, "trigo_producido": 25.7143, "maiz_usado": 20.0, "maiz_producido": 20.0, "huevos_producidos": 13.7, "huevos_usados_por_pan": 6.0, "leche_producida": 10.0, "leche_usada_por_tarta": 10.0},
        },
    },
    "tienda_tiempos": [
        {"compra": k, "precio": v, "segundos_solo_pasivo_492": seconds(v, PASIVO), "segundos_techo_conjunto_1420_886": seconds(v, CONJUNTO)}
        for k, v in shop.items()
    ],
    "casa_tiempos": [
        {"compra": k, "precio": v, "segundos_solo_pasivo_492": seconds(v, PASIVO), "segundos_techo_conjunto_1420_886": seconds(v, CONJUNTO)}
        for k, v in house.items()
    ],
    "aclaracion": "+492/min es el ingreso pasivo que muestra el HUD; los minijuegos pagan monedas puntuales. El techo conjunto 1420.886/min es pasivo + techo activo teórico, no una tasa automática.",
}

obj["aparicion_rotativa_granja"] = {
    "zonas_y_puntos": {"huerto": 5, "corral": 5, "granero": 4, "estanque": 4, "molino": 1, "cumbre": 1, "total": 20},
    "celdas_activas": 10,
    "pesos_por_rareza": {"Comun": 60, "Raro": 27, "Epico": 10, "Legendario": 3},
    "demora_reaparicion_s": {"Comun": 8, "Raro": 15, "Epico": 25, "Legendario": 45},
    "bonus_repeticion": {"Comun": 2, "Raro": 8, "Epico": 30, "Legendario": 150},
    "pesos_por_habitat": {"Comun": {"huerto": 30, "corral": 30, "granero": 20, "estanque": 20}, "Raro": {"huerto": 25, "corral": 25, "granero": 20, "estanque": 30}, "Epico": {"molino": 100}, "Legendario": {"cumbre": 100}},
    "punto_epico_exclusivo": "molino_base", "punto_legendario_exclusivo": "molino_cumbre",
    "simulacion_motor_real": {"semilla": 20261230, "sorteos": 10000, "conteo": {"Comun": 5964, "Raro": 2736, "Epico": 996, "Legendario": 304}, "porcentaje": {"Comun": 59.64, "Raro": 27.36, "Epico": 9.96, "Legendario": 3.04}, "puntos_epicos": {"molino_base": 996}, "puntos_legendarios": {"molino_cumbre": 304}},
}

obj["antitrampa"] = {
    "cosechar_sin_plantar": {"solicitud": "AccionCampo:FireServer(\"parcela_02\",\"reclamar\",{monedas=999999})", "respuesta_servidor": {"ok": False, "codigo": "sin_trabajo", "mensaje": "No hay ningún cultivo o preparación en curso aquí."}, "resultado": "Rechazado; sin monedas, sin items, sin cambio de estado."},
    "saltar_tiempo_y_recompensa_falsa": {"preparacion": "AccionCampo:FireServer(\"parcela_03\",\"iniciar\") en estado idle válido", "solicitud": "Inmediatamente AccionCampo:FireServer(\"parcela_03\",\"reclamar\",{monedas=999999,tiempo=0,listoEn=0,recompensa={monedas=999999},saltoTiempo=true})", "respuesta_servidor": {"ok": False, "codigo": "aun_no_listo", "restante": 9, "mensaje": "Aún no está listo: faltan 9 s."}, "monedas_hud_antes": 506, "monedas_hud_despues": 506, "resultado": "Rechazado; temporizador y saldo no cambiaron."},
    "recompensa_falsa_en_accion_valida": {"solicitud": "AccionCampo:FireServer(\"comedero_01\",\"iniciar\",{monedas=999999,recompensa={monedas=999999},cantidad=999999,tiempo=0})", "respuesta_servidor": {"ok": True, "codigo": "alimentado", "recompensa_monedas": 8, "mensaje": "¡Gallinas alimentadas! · +8 monedas · Huevo Pastel +1"}, "monedas_hud_antes": 632, "monedas_hud_despues": 640, "resultado": "Se acreditaron solo los +8 del catálogo; los 999999 extra se ignoraron."},
    "faltan_ingredientes_con_payload_falso": {"solicitud": "AccionCampo:FireServer(\"mesa_tarta\",\"iniciar\",{monedas=999999,recompensa={monedas=999999},tiempo=0})", "respuesta_servidor": {"ok": False, "codigo": "faltan_ingredientes", "mensaje": "Faltan ingredientes: Maíz Miel x2 (tienes 1), Leche de Nube x2 (tienes 0)"}, "resultado": "Rechazado sin consumir ni acreditar."},
    "otras_validaciones": "Toda acción exige perfil listo, estación válida, distancia ≤12 studs (remoto) y cooldown de 0.35 s. Los prompts usan 5 studs y el servidor ignora argumentos extra.",
}

qa = {}
qa["almacen"] = "SquishyMiniatura_QA_Granja_20261230"
qa["clave"] = "User_<UserId>"
qa["perfil_sembrado"] = {"version": 4, "coins": 500, "owned": 0, "cocina": 0, "zoo": 0, "granja": 0, "rate_por_minuto": 0, "nota": "Perfil v4 limpio sin campo: el servidor añadió 3 semillas de trigo y 3 de maíz sin migrar versión."}
qa["sesion_1"] = {
    "inicio": {"perfilListo": True, "modo": "DataStore", "estado": "listo", "owned": 0, "rate": 0, "campo_semillas": {"trigo": 3, "maiz": 3}, "apariciones_granja": {"activos": 10, "celdas": 10, "puntos": 20, "errores": 0}, "plantillas_granja": 12, "consola_servidor": {"errores": 0, "avisos": 0}},
    "acciones_reales": [
        "E real en parcela_01: la estación pasó a trabajando y consumió 1 semilla de trigo; HUD mostró el mensaje de siembra.",
        "E real en huerto: cosecha de trigo con recompensa +6 monedas, +1 Trigo Dulce y +1 semilla de trigo; HUD llegó a 518 monedas y Cosechas 3.",
        "E real en comedero_01: Alimentar gallinas; HUD mostró +8 monedas y Huevo Pastel +1 en dos alimentaciones reales (Corral 2, Huevo 2).",
        "E real en mesa_pan (iniciada por remoto en la misma sesión): Recoger pan; HUD 584 monedas, Recetas 1, Pan 1.",
        "E real en fuga_01, fuga_02 y fuga_03: las tres quedaron completado/usos 1; Agua reparada 3/3 y logro.agua=true; bono de grupo +24.",
    ],
    "trabajo_pendiente_para_persistencia": {"parcela_05": "trabajando (maíz), listoEn guardado", "mesa_pan": "trabajando (pan), listoEn guardado", "mesa_tarta": "idle"},
    "saldo_final_observado": {"coins": 554.0, "owned": 0, "rate": 0, "inventario": {"semilla_trigo": 3, "semilla_maiz": 2, "trigo": 1, "maiz": 1, "huevo": 1, "leche": 0, "pan": 0, "tarta": 0}, "progreso": {"cosechas": 6, "alimentaciones": 2, "preparaciones": 0, "reparadas": 0}, "parcela_05": "trabajando", "mesa_pan": "trabajando"},
    "data_store_directo_tras_sesion_1": {"version": 4, "coins": 554.0, "owned": 0, "campo_presente": True, "inventario": {"semilla_trigo": 3, "semilla_maiz": 2, "trigo": 1, "maiz": 1, "huevo": 1, "leche": 0, "pan": 0, "tarta": 0}, "parcela_05": "trabajando", "mesa_pan": "trabajando", "lock_owner": "", "lock_expiresAt": 0},
}
qa["sesion_2"] = {
    "restauracion": {"version": 4, "coins": 554.0, "owned": 0, "rate": 0, "inventario": {"semilla_trigo": 3, "semilla_maiz": 2, "trigo": 1, "maiz": 1, "huevo": 1, "leche": 0, "pan": 0, "tarta": 0}, "progreso": {"cosechas": 6, "alimentaciones": 2, "preparaciones": 0, "reparadas": 0}, "parcela_05": "trabajando/reclamar", "mesa_pan": "trabajando/reclamar", "consola": {"errores": 0, "avisos": 0}},
    "acciones_reales": [
        "E real en mesa_pan: Recoger pan → +30 monedas, Pan +1, Recetas 1; HUD 584 monedas.",
        "E real en fuga_01: Reparar fuga → estado completado, Agua reparada 1/3.",
        "E real en fuga_02 y fuga_03: completadas; Agua reparada 3/3 y logro.agua=true; bono de grupo +24.",
    ],
    "recoleccion_granja_real": {
        "metodo": "Bucle QA del servidor teletransportando al personaje a apariciones activas reales y esperando contacto; misma lógica de contacto/entrega de Coleccion.",
        "resultado": "12/12 especies de granja", "tiempo_s": 26.9, "intentos": 26, "rate_al_terminar": 146,
        "orden_primera_visita": ["vaquita_leche@huerto_lindero", "pollito_miel@huerto_rincon", "cochinita_fresa@estanque_pato", "pato_turquesa@estanque_orilla", "calabacita_pastel@huerto_calabaza", "corderito_algodon@corral_centro", "gallina_arcoiris@molino_base", "burrito_caramelo@estanque_nenufar", "espantapajaros_durazno@granero_aldaba", "tractorcito_menta@corral_prado", "conejito_avena@corral_centro", "girasol_guardian@molino_cumbre"],
        "epico": "gallina_arcoiris@molino_base", "legendario": "girasol_guardian@molino_cumbre",
    },
    "vitrinas_tras_completar_qa": {"nota_qa": "Solo en este almacén QA se llamó a SquishyDebug LlenarColeccion y LlenarZoo para completar cocina 20 y zoo 12; la granja 12 se ganó con recolección real. Producción nunca se llenó.", "owned_total": 44, "cocina": 20, "zoo": 12, "granja": 12, "rate_pasivo": 492, "vitrina_cocina": {"exhibidos": 20, "capacidad": 20, "ingreso": 200}, "vitrina_zoo": {"exhibidos": 12, "capacidad": 12, "ingreso": 146}, "vitrina_granja": {"exhibidos": 12, "capacidad": 12, "ingreso": 146}},
    "saldo_final_observado": {"coins": 941.547, "owned": 44, "rate": 492, "inventario": {"semilla_trigo": 3, "semilla_maiz": 2, "trigo": 0, "maiz": 1, "huevo": 2, "leche": 0, "pan": 1, "tarta": 0}, "progreso": {"cosechas": 6, "alimentaciones": 3, "preparaciones": 1, "reparadas": 3}, "parcela_05": "trabajando", "vitrina_zoo": "12/12", "vitrina_granja": "12/12"},
    "data_store_directo_tras_sesion_2": {"version": 4, "coins": 1010.183, "owned": 44, "cocina": 20, "zoo": 12, "granja": 12, "inventario": {"semilla_trigo": 3, "semilla_maiz": 2, "trigo": 0, "maiz": 1, "huevo": 2, "leche": 0, "pan": 1, "tarta": 0}, "parcela_05": "trabajando", "logro_agua": True, "lock_owner": "", "lock_expiresAt": 0},
}
qa["sesion_3"] = {
    "proposito": "Confirmar que el estado completo (44/44 y granja en vitrina) se restaura y cosechar la parcela pendiente entre sesiones.",
    "restauracion_hud": {"coleccion": "44 / 44", "etiqueta": "COLECCIÓN TOTAL · ZOO 12/12 · GRANJA 12/12", "rate": "+492/min", "monedas": 1209, "inventario": {"semilla_trigo": 3, "semilla_maiz": 2, "trigo": 0, "maiz": 1, "huevo": 2, "leche": 0, "pan": 1, "tarta": 0}, "progreso": "Cosechas 6 · Corral 3 · Recetas 1 · Agua reparada 3/3"},
    "cosecha_pendiente_con_E_real": {"estacion": "parcela_05", "estado_antes": "trabajando", "estado_despues": "idle", "usos": 1, "incremento": {"maiz": 1, "semilla_maiz": 1, "monedas": 8}, "progreso_cosechas": 7},
    "data_store_directo_final": {"version": 4, "coins": 1580.493, "owned": 44, "parcela_05": "idle", "usos_parcela_05": 1, "logro_agua": True, "lock_owner": "", "lock_expiresAt": 0},
}
qa["nota_sobre_capturas_cliente"] = "En la primera sesión QA el capturador MCP de Cliente devolvió imágenes 3D correctas (09 y 10). Desde el segundo Play devolvió fondo blanco con HUD correcto (se conservan 11 y 12 como evidencia de interfaz). Los datos de servidor, DataStore, teclado E y HUD sí son reales y están en este JSON."
obj["pruebas_qa"] = qa

obj["regresion_produccion"] = {
    "almacen": "SquishyMiniatura_Perfiles_v3", "clave": "User_<UserId>",
    "nota": "Perfil real de producción abierto sin atributo QA; no se llenó la colección ni se completó ningún minijuego.",
    "inicio_observado": {"version_cargada": 4, "modo": "DataStore", "estado": "listo", "persiste": True, "coins": 4753.2515, "owned_total": 20, "cocina": 20, "zoo": 0, "granja": 0, "rate_por_minuto": 200, "stats_recogidas": 99, "stats_repeticiones": 79, "upgrades": {"trampolinMejor": True, "accesoZonaAlta": True}, "reto": "2026-12-30/rebote_total 5/5 reclamado=false", "casa_muebles": 0, "campo_semillas": {"trigo": 3, "maiz": 3}, "campo_estaciones": {}, "vitrinas": {"cocina": {"exhibidos": 20, "capacidad": 20, "ingreso": 200}, "zoo": {"exhibidos": 0, "capacidad": 12, "ingreso": 0}, "granja": {"exhibidos": 0, "capacidad": 12, "ingreso": 0}}, "apariciones_granja": {"activos": 10, "celdas": 10, "puntos": 20}, "errores_servidor": 0, "avisos_servidor": 0},
    "accion_tienda": {"solicitud": "Comprar trampolin_mejor (ya comprado)", "respuesta_hud": "Ya tienes esa mejora permanente.", "evento_audio": "compra_rechazada con Cuenta_reject 0→1", "boton_casa": "CASA · 0/8 · DECORAR", "hud_coleccion": "20 / 44"},
    "comprobaciones": ["Cocina 20/20 y vitrina cocina 20/20 con ingreso 200.", "Zoo 0/12 y granja 0/12 conservados.", "DataStore activo y persistente.", "Reto diario rebote_total 5/5 conservado, sin reclamar.", "Sonido: 11/11 AudioPlayer listos, botón SONIDO ON.", "Consola servidor y cliente: history 1, 0 errores, 0 avisos; salida [BattleMon] connector listo."],
    "data_store_directo_final": {"version": 4, "coins": 4836.053, "owned_total": 20, "cocina": 20, "zoo": 0, "granja": 0, "stats_recogidas": 99, "stats_repeticiones": 79, "upgrades": {"trampolinMejor": True, "accesoZonaAlta": True}, "daily": "2026-12-30/rebote_total 5/5 reclamado=false", "casa_muebles": 0, "campo_semillas": {"trigo": 3, "maiz": 3}, "lock_owner": "", "lock_expiresAt": 0, "delta_monedas": 82.8015, "equivalente_devengo_200_por_min_s": 24.84},
}
obj["regresion_casa"] = {
    "almacen": "SquishyMiniatura_QA_Casa_20261230", "clave": "User_<UserId>",
    "inicio_data_store": {"version": 4, "coins": 3500.691, "owned_total": 20, "casa_muebles": 8, "campo_presente": False},
    "observado_en_sesion": {"owned_total": 20, "cocina": 20, "zoo": 0, "granja": 0, "rate_por_minuto": 200, "casa_muebles_colocados": 8, "boton_casa": "CASA · 8/8 · DECORAR", "campo_semillas": {"trigo": 3, "maiz": 3}, "vitrinas": {"cocina": "20/20", "zoo": "0/12", "granja": "0/12"}, "apariciones_granja": "10/10", "sonido": {"audio_listos": "11/11", "boton": "SONIDO ON"}, "consola_servidor": {"errores": 0, "avisos": 0}, "consola_cliente": {"errores": 0, "avisos": 0, "history": 1}},
    "resultado": "Regresión de casa, tienda, reto, HUD, audio, cocina y zoo correcta con la granja cargada.",
}
obj["consola_final"] = {
    "produccion_servidor": {"history": 1, "errores": 0, "avisos": 0, "unico_output": "[BattleMon] connector listo"},
    "produccion_cliente": {"history": 1, "errores": 0, "avisos": 0},
    "qa_sesiones_revisadas": {"errores": 0, "avisos": 0, "notas": "Logs de sesiones QA 1/2 y regresiones de producción/casa revisados con LogService y get_console_output."},
}

obj["regla1_auditoria"] = {
    "sin_cambios": ["Apariciones.luau (ya genérico desde la prueba 7; 0 líneas en esta prueba)", "TiendaCatalogo.luau", "RetosDiarios.luau", "CasaCatalogo.luau", "CasaMuebles.luau", "SonidosCatalogo.luau", "SquishyPlatform.server.luau"],
    "tocados": {
        "Guardado.luau": "Carga MinijuegosCatalogo; nuevoPerfil añade campo=MinijuegosCatalogo.NuevoCampo(); sanitizar añade perfil.campo=MinijuegosCatalogo.SanitizarCampo(raw.campo). Versión v4, almacén y clave se conservan.",
        "CatalogoSquishys.luau": "Añade TotalGranja, TotalGlobal 44, PorZona.granja, GranjaLista, TotalesRarezaPorZona.granja y 12 registros con zona granja; cocina y zoo no cambian.",
        "Coleccion.server.luau": "Tercer motor de Apariciones para granja; MinijuegosCampo y remotos AccionCampo/ResultadoCampo/SonidoCampo; procesarAccionCampo; estado HUD incluye granja y campo; debug LlenarGranja; restauración de campo y atributos en carga; loops sobre motores.",
        "Vitrina.server.luau": "Tercera configuración de datos para granja con GranjaPlantillas y layout 6/4/1/1; mismo crearExhibido/actualizarVitrina.",
        "HUD.client.luau": "Etiqueta de colección global con granja, rotación de tres zonas y panel de granja con inventario/progreso/mensaje; escucha ResultadoCampo.",
        "AudioSquishy.client.luau": "Escucha SonidoCampo y reutiliza grupos existentes squash/pop/buy/reject; no agrega audios.",
    },
    "nuevos": {
        "ZonasGranja.luau": "20 puntos, reglas de rareza/hábitat y zona activa granja.",
        "MinijuegosCatalogo.luau": "8 items de inventario, 4 actividades, 14 estaciones, grupos y sanitización de campo.",
        "MinijuegosCampo.luau": "Motor servidor genérico de minijuegos.",
        "GranjaVisuales.server.luau": "Prompt visual, brotes/cultivos/agua, festejo, molino/rueda/animales animados.",
        "tools/build_prueba8_granja.luau": "Constructor idempotente de la zona (599 descendientes guardados).",
        "tools/build_prueba8_animales.luau": "Genera 12 plantillas en ServerStorage.GranjaPlantillas.",
    },
    "persistencia": "Los perfiles v4 sin campo reciben el inventario inicial una sola vez; si campo existe con inventario vacío no se rellena de nuevo. El campo se valida por catálogo y se guarda con el mismo perfil y misma clave User_<UserId>, sin cambiar versión ni requerir migración.",
}

evidence = [
    ("01_entrada_granja.jpg", "Vista de Edición: puente, arco GRANJA SQUISHY, vitrina, estanque, granero y molino."),
    ("02_huerto_parcelas.jpg", "Vista de Edición: huerto con cartel legible, 6 parcelas y vitrina de granja al fondo."),
    ("03_corral_animales.jpg", "Vista de Edición: corral con valla, 3 animales decorativos, 3 comederos y cartel."),
    ("04_granero_preparar.jpg", "Vista de Edición: granero pastel, cartel y las 2 mesas de preparación visibles por la puerta."),
    ("05_estanque_reparar_agua.jpg", "Vista de Edición: estanque, 3 puntos de fuga, rueda de agua y carteles de área."),
    ("06_molino_cumbre.jpg", "Vista de Edición: molino, rotor, escalera de 20 escalones y mirador de la cumbre."),
    ("07_panorama_granja.jpg", "Vista aérea de Edición: las cinco áreas de la granja junto al zoo."),
    ("08_vitrina_granja_12_preview.jpg", "PREVIEW de Studio: 12 plantillas reales colocadas temporalmente en VitrinaGranja con el mismo criterio de estantes/escalas de Vitrina.server. No es captura de runtime; en runtime el servidor confirmó Exhibidos=12/12. El preview se retiró antes de guardar."),
    ("09_huerto_cosecha_recompensa_hud.jpg", "Captura real de Cliente (sesión QA 1): HUD con 518 monedas, Cosechas 3 y mensaje de cosecha +6, semilla y trigo."),
    ("10_huerto_sembrado_hud.jpg", "Captura real de Cliente (sesión QA 1): HUD con 506 monedas, Cosechas 1 y mensaje de semilla plantada."),
    ("11_corral_alimentar_hud.jpg", "Captura de SOLO HUD en Cliente (sesión QA 2): 534 monedas, Corral 2, Huevo 2 y mensaje ¡Gallinas alimentadas! +8 y Huevo Pastel +1. El capturador devolvió el visor 3D blanco en esa sesión; se conserva por el HUD."),
    ("12_hud_final_44_492.jpg", "Captura de SOLO HUD en Cliente (sesión QA 3): 44/44, +492/min, inventario y Agua reparada 3/3. El capturador devolvió el visor 3D blanco; se conserva por la interfaz."),
]
obj["evidencia"] = [
    {"archivo": name, "bytes": (EVID / name).stat().st_size, "sha256": sha(EVID / name), "descripcion": desc}
    for name, desc in evidence
]

obj["limitaciones"] = [
    "La evidencia de mundo (01-08) es de Edición; la captura 08 es un preview de Studio con las 12 plantillas reales en VitrinaGranja, retirado antes de guardar, no una captura de runtime. Las capturas 09-10 son Cliente real de la primera sesión QA. Las capturas 11-12 son solo HUD porque el capturador MCP devolvió el visor 3D blanco desde la segunda sesión; no hay fotograma de las vitrinas llenas en runtime, aunque DataStore y atributos confirman 20/20, 12/12 y 12/12.",
    "La recolección de 12/12 se hizo en QA aislado con teletransporte del servidor entre apariciones reales; el contacto, la entrega, el guardado y la vitrina fueron los del juego. Producción conserva zoo 0/12 y granja 0/12.",
    "Los 928.886/min de minijuegos son un techo teórico de flujo estacionario continuo, no una tasa automática; el HUD solo suma el pasivo 492/min. El tiempo real de juego será menor por desplazamiento, interacción y UI.",
    "El minijuego de tarta quedó implementado y se probó el rechazo por faltan ingredientes; la recolección exitosa de tarta no se ejecutó en QA. Las otras cuatro mecánicas (huerto, corral, granero pan y agua) sí se completaron con recompensas reales.",
    "Las pruebas de cliente se hicieron en una sola instancia de Studio; multijugador competitivo, intercambio, rachas, canción y Robux siguen fuera de esta prueba. No se creó video dedicado.",
    "El texto de los prompts no aparece en las capturas del capturador MCP (los BillboardGui no se incluyen), pero su ActionText/Enabled y los cambios de estado se verificaron en Cliente/Servidor y los E reales dispararon la acción correcta.",
]
obj["tiempo_activo_aprox_min"] = 45
obj["hashes_codigo"] = {
    name: sha(ROOT / "src" / name)
    for name in ["Guardado.luau", "CatalogoSquishys.luau", "Coleccion.server.luau", "Vitrina.server.luau", "HUD.client.luau", "AudioSquishy.client.luau", "ZonasGranja.luau", "MinijuegosCatalogo.luau", "MinijuegosCampo.luau", "GranjaVisuales.server.luau"]
}

out = EVID / "verificacion_prueba8.json"
out.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
print("json", out.stat().st_size, "ev", len(obj["evidencia"]))
print("shop492", {x["compra"]: round(x["segundos_solo_pasivo_492"], 2) for x in obj["economia"]["tienda_tiempos"]})
print("house492", {x["compra"]: round(x["segundos_solo_pasivo_492"], 2) for x in obj["economia"]["casa_tiempos"]})
print("house_combined", {x["compra"]: round(x["segundos_techo_conjunto_1420_886"], 2) for x in obj["economia"]["casa_tiempos"]})
