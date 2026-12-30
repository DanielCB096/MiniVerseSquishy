#!/usr/bin/env python3
"""Genera el set ASMR original de SquishyMiniatura solo con numpy y la librería estándar.

No lee, descarga ni mezcla samples, grabaciones, librerías comerciales ni bancos de audio:
todo es síntesis aditiva, ruido filtrado, envolventes y desafinado deterministas.
El resultado es PCM lineal de 16 bits, mono, 48 kHz, con picos y RMS documentados.
"""

from __future__ import annotations

import hashlib
import json
import math
import wave
from pathlib import Path
from typing import Callable

import numpy as np


SR = 48_000
BIT_DEPTH = 16
ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "audio" / "asmr"
MANIFEST = OUT_DIR / "manifest.json"


def tiempo(dur_s: float) -> np.ndarray:
    return np.arange(int(round(dur_s * SR)), dtype=np.float64) / SR


def db_a_lineal(db: float) -> float:
    return 10.0 ** (db / 20.0)


def lineal_a_db(valor: float) -> float:
    return 20.0 * math.log10(max(valor, 1e-15))


def fundido_bordes(x: np.ndarray, entrada_s: float = 0.002, salida_s: float = 0.018) -> np.ndarray:
    y = x.astype(np.float64, copy=True)
    n = len(y)
    a = min(int(round(entrada_s * SR)), n // 2)
    b = min(int(round(salida_s * SR)), n - a)
    if a > 0:
        y[:a] *= 0.5 - 0.5 * np.cos(np.linspace(0.0, math.pi, a, endpoint=False))
    if b > 0:
        y[-b:] *= 0.5 + 0.5 * np.cos(np.linspace(0.0, math.pi, b, endpoint=False))
    return y


def filtro_espectral(x: np.ndarray, paso_alto: float | None = None, paso_bajo: float | None = None, orden: int = 2) -> np.ndarray:
    """Filtro pasa-banda sobrio de fase cero mediante máscara FFT."""
    n = len(x)
    espectro = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    freqs[0] = 1e-6
    mascara = np.ones_like(freqs)
    if paso_alto is not None:
        mascara *= 1.0 / np.sqrt(1.0 + (paso_alto / np.maximum(freqs, 1e-6)) ** (2 * orden))
    if paso_bajo is not None:
        mascara *= 1.0 / np.sqrt(1.0 + (freqs / paso_bajo) ** (2 * orden))
    return np.fft.irfft(espectro * mascara, n)


def normalizar_pico(x: np.ndarray, pico_dbfs: float) -> np.ndarray:
    y = x - float(np.mean(x))
    pico = float(np.max(np.abs(y)))
    if pico == 0.0:
        raise ValueError("señal silenciosa")
    return y * (db_a_lineal(pico_dbfs) / pico)


def sumar_en(y: np.ndarray, sonido: np.ndarray, inicio_s: float, ganancia: float = 1.0) -> None:
    inicio = int(round(inicio_s * SR))
    if inicio >= len(y):
        return
    fin = min(inicio + len(sonido), len(y))
    y[inicio:fin] += sonido[: fin - inicio] * ganancia


def campana(
    freq: float,
    dur_s: float,
    rng: np.random.Generator,
    brillo: float,
    decaimiento_s: float,
    amplitud: float = 1.0,
) -> np.ndarray:
    """Campanita aditiva con parciales inarmónicos; los agudos decaen antes."""
    t = tiempo(dur_s)
    parciales = (
        (1.000, 1.00, 1.00),
        (2.006, 0.27 + 0.42 * brillo, 1.55),
        (3.015, 0.09 + 0.32 * brillo, 2.10),
        (4.125, 0.028 + 0.22 * brillo, 2.75),
        (5.430, 0.010 + 0.11 * brillo, 3.40),
    )
    salida = np.zeros_like(t)
    for razon, peso, factor_decaida in parciales:
        f = freq * razon
        if f >= 17_000.0:
            continue
        fase = float(rng.uniform(0.0, 2.0 * math.pi))
        tau = decaimiento_s / (1.0 + (razon - 1.0) * factor_decaida * 0.62)
        env = (1.0 - np.exp(-t / 0.0038)) * np.exp(-t / tau)
        parcial = np.sin(2.0 * math.pi * f * t + fase)
        if razon > 1.0:
            # Una segunda voz muy leve y desafinada da un brillo orgánico sin librería.
            parcial = 0.78 * parcial + 0.22 * np.sin(2.0 * math.pi * f * 1.0017 * t + fase * 0.63)
        salida += amplitud * peso * parcial * env
    return fundido_bordes(salida, 0.001, 0.012)


def polvo_de_luz(dur_s: float, rng: np.random.Generator) -> np.ndarray:
    """Aire brillante muy suave, también generado con ruido filtrado."""
    t = tiempo(dur_s)
    aire = filtro_espectral(rng.standard_normal(len(t)), paso_alto=3_200, paso_bajo=9_000, orden=2)
    centro = dur_s * 0.44
    env = (1.0 - np.exp(-t / 0.045)) * np.exp(-((t - centro) / (dur_s * 0.34)) ** 2)
    return fundido_bordes(aire * env, 0.003, 0.025)


def sintetizar_aplastar(seed: int, dur_s: float, tono: float) -> np.ndarray:
    """Golpe corto y húmedo: cuerpo grave amortiguado + micro-burbujas de ruido."""
    rng = np.random.default_rng(seed)
    t = tiempo(dur_s)
    # Cuerpo grave con gliss descendente, como una gota blanda de silicona.
    f_inst = (145.0 * tono) * np.exp(-t / 0.065) + 58.0 * tono
    fase = 2.0 * math.pi * np.cumsum(f_inst) / SR
    env_cuerpo = (1.0 - np.exp(-t / 0.005)) * np.exp(-t / 0.047)
    cuerpo = np.sin(fase) * env_cuerpo
    # Segundo modo más oscuro para dar volumen.
    cuerpo += 0.22 * np.sin(2.0 * math.pi * 188.0 * tono * t + 0.4) * (1.0 - np.exp(-t / 0.008)) * np.exp(-t / 0.034)
    # Ruido coloreado con varias micro-burbujas; el centro y ancho cambian por variante.
    ruido = filtro_espectral(rng.standard_normal(len(t)), paso_alto=210.0 * tono, paso_bajo=2_300.0 * tono, orden=2)
    sobrepresion = np.zeros_like(t)
    for centro, ancho, peso in (
        (0.010, 0.007, 1.00),
        (0.043, 0.013, 0.58),
        (0.082, 0.019, 0.36),
        (0.132, 0.026, 0.20),
    ):
        sobrepresion += peso * np.exp(-0.5 * ((t - centro) / ancho) ** 2)
    # Pequeña modulación de "succión" para que se perciba húmedo, no como estática.
    succion = 0.72 + 0.28 * np.cos(2.0 * math.pi * (46.0 * tono) * t + 0.8) ** 2
    humedo = ruido * sobrepresion * succion
    # "Blorp" de silicona con leve caída de tono.
    f_blorp = (305.0 * tono) * np.exp(-t / 0.22) + 110.0 * tono
    blorp = np.sin(2.0 * math.pi * np.cumsum(f_blorp) / SR) * (1.0 - np.exp(-t / 0.010)) * np.exp(-t / 0.048)
    # Aire táctil muy tenue para el contacto inicial.
    aire = filtro_espectral(rng.standard_normal(len(t)), paso_alto=1_700.0, paso_bajo=5_500.0, orden=2) * np.exp(-t / 0.008)
    mezcla = 0.95 * cuerpo + 0.74 * humedo + 0.30 * blorp + 0.07 * aire
    return fundido_bordes(mezcla, 0.0015, 0.030)


def sintetizar_pop(seed: int) -> np.ndarray:
    """Pop ascendente y blando al soltar el cojín."""
    rng = np.random.default_rng(seed)
    dur_s = 0.22
    t = tiempo(dur_s)
    f0, f1 = 245.0, 720.0
    codo = 0.115
    f_inst = np.where(t < codo, f0 * (f1 / f0) ** (t / codo), f1)
    fase = 2.0 * math.pi * np.cumsum(f_inst) / SR
    env = (1.0 - np.exp(-t / 0.006)) * np.exp(-t / 0.052)
    tono = np.sin(fase) * env + 0.17 * np.sin(2.0 * fase + 0.35) * env ** 1.55
    soplo = filtro_espectral(rng.standard_normal(len(t)), paso_alto=520.0, paso_bajo=3_200.0, orden=2)
    soplo *= (1.0 - np.exp(-t / 0.004)) * np.exp(-t / 0.018)
    salida = filtro_espectral(0.95 * tono + 0.11 * soplo, paso_bajo=5_800.0, orden=2)
    return fundido_bordes(salida, 0.0015, 0.026)


def sintetizar_campanitas(
    seed: int,
    notes: tuple[float, ...],
    dur_s: float,
    brillo: float,
    decaimiento_s: float,
    separacion_s: float,
    aire: float,
) -> np.ndarray:
    rng = np.random.default_rng(seed)
    salida = np.zeros(int(round(dur_s * SR)), dtype=np.float64)
    for indice, freq in enumerate(notes):
        inicio = indice * separacion_s
        restante = dur_s - inicio
        # La última campanita brilla un poco más y las intermedias suben en peso.
        amplitud = 0.88 + 0.035 * indice + (0.08 if indice == len(notes) - 1 else 0.0)
        nota = campana(freq, restante, rng, min(1.0, brillo + 0.04 * indice), decaimiento_s, amplitud)
        sumar_en(salida, nota, inicio)
    if aire > 0.0:
        salida += polvo_de_luz(dur_s, rng) * aire
    salida = filtro_espectral(salida, paso_alto=180.0, paso_bajo=11_500.0, orden=2)
    return fundido_bordes(salida, 0.002, 0.040)


def sintetizar_compra(seed: int) -> np.ndarray:
    """Confirmación cálida graves-media, distinta de las campanitas de recoger."""
    rng = np.random.default_rng(seed)
    dur_s = 0.55
    salida = np.zeros(int(round(dur_s * SR)), dtype=np.float64)
    for indice, (freq, inicio, amp) in enumerate(
        ((523.251, 0.000, 1.00), (659.255, 0.075, 0.80), (783.991, 0.150, 0.90))
    ):
        nota = campana(freq, dur_s - inicio, rng, 0.30, 0.215, amp)
        sumar_en(salida, nota, inicio)
    # Un "tic" sedoso de confirmación, sin ruido metálico fuerte.
    tic = campana(1567.98, 0.20, rng, 0.22, 0.065, 0.16)
    sumar_en(salida, tic, 0.014)
    salida = filtro_espectral(salida, paso_alto=140.0, paso_bajo=9_000.0, orden=2)
    return fundido_bordes(salida, 0.002, 0.045)


def sintetizar_recompensa(seed: int) -> np.ndarray:
    """Premio de reto: arpegio cálido más amplio, con cola y polvo de luz."""
    rng = np.random.default_rng(seed)
    dur_s = 0.95
    salida = np.zeros(int(round(dur_s * SR)), dtype=np.float64)
    notas = (
        (523.251, 0.000, 0.88),
        (659.255, 0.080, 0.90),
        (783.991, 0.160, 0.94),
        (1046.502, 0.240, 0.98),
        (1318.510, 0.320, 1.05),
    )
    for freq, inicio, amp in notas:
        nota = campana(freq, dur_s - inicio, rng, 0.50, 0.285, amp)
        sumar_en(salida, nota, inicio)
    # Acorde final suave que refuerza la sensación de recompensa.
    for freq in (783.991, 1046.502):
        cola = campana(freq, 0.46, rng, 0.42, 0.22, 0.33)
        sumar_en(salida, cola, 0.415)
    salida += polvo_de_luz(dur_s, rng) * 0.030
    salida = filtro_espectral(salida, paso_alto=160.0, paso_bajo=11_000.0, orden=2)
    return fundido_bordes(salida, 0.002, 0.055)


def sintetizar_rechazo(seed: int) -> np.ndarray:
    """Dos notas redondas descendentes, muy suaves, para error o rechazo."""
    rng = np.random.default_rng(seed)
    dur_s = 0.33
    salida = np.zeros(int(round(dur_s * SR)), dtype=np.float64)
    for indice, (f_ini, f_fin, inicio) in enumerate(((355.0, 286.0, 0.000), (285.0, 228.0, 0.145))):
        dur = 0.145
        t = tiempo(dur)
        f_inst = f_ini * (f_fin / f_ini) ** (t / dur)
        fase = 2.0 * math.pi * np.cumsum(f_inst) / SR
        env = (1.0 - np.exp(-t / 0.008)) * np.exp(-t / 0.050)
        tono = np.sin(fase) + 0.14 * np.sin(2.0 * fase + 0.2)
        # Un soplo mínimo hace el ataque redondeado, sin chasquido.
        soplo = filtro_espectral(rng.standard_normal(len(t)), paso_alto=180.0, paso_bajo=1_300.0, orden=2)
        soplo *= (1.0 - np.exp(-t / 0.006)) * np.exp(-t / 0.020)
        mezcla = (0.90 * tono + 0.06 * soplo) * env
        sumar_en(salida, mezcla, inicio, 1.0 if indice == 0 else 0.86)
    salida = filtro_espectral(salida, paso_alto=110.0, paso_bajo=1_900.0, orden=2)
    return fundido_bordes(salida, 0.002, 0.030)


SPECS: list[dict] = [
    {
        "id": "squash_01",
        "archivo": "asmr_squash_01.wav",
        "nombre": "Aplastar 01 · grave y húmedo",
        "asset_display_name": "Squishy ASMR Aplastar 01",
        "grupo": "squash",
        "duracion_s": 0.24,
        "pico_objetivo_dbfs": -6.5,
        "volumen_en_juego": 0.30,
        "sintesis": "Cuerpo senoidal grave con gliss descendente (145→58 Hz), segundo modo a 188 Hz, ruido filtrado 210–2300 Hz con cuatro micro-burbujas y blorp de silicona 305→110 Hz; fundido de 30 ms.",
        "builder": lambda: sintetizar_aplastar(101, 0.24, 1.00),
    },
    {
        "id": "squash_02",
        "archivo": "asmr_squash_02.wav",
        "nombre": "Aplastar 02 · brillante",
        "asset_display_name": "Squishy ASMR Aplastar 02",
        "grupo": "squash",
        "duracion_s": 0.225,
        "pico_objetivo_dbfs": -6.5,
        "volumen_en_juego": 0.30,
        "sintesis": "Misma receta húmeda con tono 1.09×, duración 225 ms y semilla distinta; corpo 158→63 Hz, ruido 228–2507 Hz y cuatro pulsos de burbuja.",
        "builder": lambda: sintetizar_aplastar(202, 0.225, 1.09),
    },
    {
        "id": "squash_03",
        "archivo": "asmr_squash_03.wav",
        "nombre": "Aplastar 03 · pastoso",
        "asset_display_name": "Squishy ASMR Aplastar 03",
        "grupo": "squash",
        "duracion_s": 0.255,
        "pico_objetivo_dbfs": -6.5,
        "volumen_en_juego": 0.30,
        "sintesis": "Misma receta con tono 0.92×, duración 255 ms y semilla distinta; corpo 133→53 Hz, ruido 193–2116 Hz y cola húmeda algo más larga.",
        "builder": lambda: sintetizar_aplastar(303, 0.255, 0.92),
    },
    {
        "id": "pop",
        "archivo": "asmr_bounce_pop.wav",
        "nombre": "Soltar · pop ascendente",
        "asset_display_name": "Squishy ASMR Pop Rebote",
        "grupo": "pop",
        "duracion_s": 0.22,
        "pico_objetivo_dbfs": -7.0,
        "volumen_en_juego": 0.28,
        "sintesis": "Senoidal con gliss exponencial ascendente 245→720 Hz en 115 ms, segundo parcial leve, envolvente de ataque 6 ms/decaimiento 52 ms y soplo filtrado 520–3200 Hz.",
        "builder": lambda: sintetizar_pop(404),
    },
    {
        "id": "collect_comun",
        "archivo": "asmr_collect_comun.wav",
        "nombre": "Recoger común · dos campanitas",
        "asset_display_name": "Squishy ASMR Recoger Comun",
        "grupo": "collect_comun",
        "duracion_s": 0.36,
        "pico_objetivo_dbfs": -6.5,
        "volumen_en_juego": 0.30,
        "sintesis": "Dos campanitas aditivas G5→C6 con parciales inarmónicos suaves, brillo 0.18, decaimiento 150 ms y 85 ms entre notas; sin aire añadido.",
        "builder": lambda: sintetizar_campanitas(
            505, (783.991, 1046.502), 0.36, 0.18, 0.150, 0.085, 0.0
        ),
    },
    {
        "id": "collect_raro",
        "archivo": "asmr_collect_raro.wav",
        "nombre": "Recoger raro · tres campanitas",
        "asset_display_name": "Squishy ASMR Recoger Raro",
        "grupo": "collect_raro",
        "duracion_s": 0.48,
        "pico_objetivo_dbfs": -6.0,
        "volumen_en_juego": 0.31,
        "sintesis": "Tres campanitas G5→B5→D6, brillo 0.38 creciente, parciales superiores más presentes, decaimiento 190 ms y polvo de luz muy leve (0.012).",
        "builder": lambda: sintetizar_campanitas(
            606, (783.991, 987.767, 1174.659), 0.48, 0.38, 0.190, 0.075, 0.012
        ),
    },
    {
        "id": "collect_epico",
        "archivo": "asmr_collect_epico.wav",
        "nombre": "Recoger épico · cuatro campanitas",
        "asset_display_name": "Squishy ASMR Recoger Epico",
        "grupo": "collect_epico",
        "duracion_s": 0.62,
        "pico_objetivo_dbfs": -5.5,
        "volumen_en_juego": 0.32,
        "sintesis": "Cuatro campanitas G5→C6→E6→G6, brillo base 0.62, más parciales altos y decaimiento 220 ms; polvo de luz 0.022.",
        "builder": lambda: sintetizar_campanitas(
            707, (783.991, 1046.502, 1318.510, 1567.982), 0.62, 0.62, 0.220, 0.072, 0.022
        ),
    },
    {
        "id": "collect_legendario",
        "archivo": "asmr_collect_legendario.wav",
        "nombre": "Recoger legendario · cinco campanitas",
        "asset_display_name": "Squishy ASMR Recoger Legendario",
        "grupo": "collect_legendario",
        "duracion_s": 0.92,
        "pico_objetivo_dbfs": -5.0,
        "volumen_en_juego": 0.34,
        "sintesis": "Cinco campanitas G5→C6→E6→G6→C7, brillo base 0.86 y parciales superiores más audibles, decaimiento 260 ms, cola larga y polvo de luz 0.038.",
        "builder": lambda: sintetizar_campanitas(
            808,
            (783.991, 1046.502, 1318.510, 1567.982, 2093.005),
            0.92,
            0.86,
            0.260,
            0.070,
            0.038,
        ),
    },
    {
        "id": "buy",
        "archivo": "asmr_buy_mejora.wav",
        "nombre": "Comprar mejora · confirmación cálida",
        "asset_display_name": "Squishy ASMR Compra Mejora",
        "grupo": "buy",
        "duracion_s": 0.55,
        "pico_objetivo_dbfs": -6.5,
        "volumen_en_juego": 0.30,
        "sintesis": "Tres campanitas graves-media C5→E5→G5 con brillo 0.30, decaimiento 215 ms, espaciado 75 ms y un tic sedoso a 1568 Hz de baja amplitud.",
        "builder": lambda: sintetizar_compra(909),
    },
    {
        "id": "claim",
        "archivo": "asmr_claim_reto.wav",
        "nombre": "Reclamar reto · recompensa",
        "asset_display_name": "Squishy ASMR Premio Reto",
        "grupo": "claim",
        "duracion_s": 0.95,
        "pico_objetivo_dbfs": -5.5,
        "volumen_en_juego": 0.31,
        "sintesis": "Arpegio C5→E5→G5→C6→E6 con campanitas brillo 0.50, decaimiento 285 ms, espaciado 80 ms, acorde final G5+C6 y cola de polvo de luz 0.030.",
        "builder": lambda: sintetizar_recompensa(1010),
    },
    {
        "id": "reject",
        "archivo": "asmr_reject_suave.wav",
        "nombre": "Rechazo · dos notas redondas",
        "asset_display_name": "Squishy ASMR Rechazo Suave",
        "grupo": "reject",
        "duracion_s": 0.33,
        "pico_objetivo_dbfs": -9.0,
        "volumen_en_juego": 0.25,
        "sintesis": "Dos tonos redondos descendentes 355→286 Hz y 285→228 Hz, envolventes de 8 ms/50 ms, segundo armónico tenue, soplo mínimo y filtro pasa-bajos a 1900 Hz.",
        "builder": lambda: sintetizar_rechazo(1111),
    },
]


def escribir_wav(path: Path, muestras: np.ndarray, rng: np.random.Generator) -> None:
    """PCM 16-bit mono con dither TPDF determinista; pico bajo -4 dBFS, sin clipping."""
    dither = (rng.random(len(muestras)) - rng.random(len(muestras))) / 32768.0
    pcm = np.rint(muestras * 32767.0 + dither * 32767.0).astype("<i2")
    with wave.open(str(path), "wb") as archivo:
        archivo.setnchannels(1)
        archivo.setsampwidth(BIT_DEPTH // 8)
        archivo.setframerate(SR)
        archivo.writeframes(pcm.tobytes())


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    manifiesto = {
        "set": "SquishyMiniatura ASMR original",
        "generador": "tools/audio/generate_asmr.py",
        "origen": "Síntesis original por código con numpy y la librería estándar de Python; sin samples, grabaciones, librerías comerciales ni licencias de terceros.",
        "formato": {
            "contenedor": "WAV RIFF",
            "codificacion": "PCM lineal con signo, little-endian",
            "frecuencia_hz": SR,
            "canales": 1,
            "profundidad_bits": BIT_DEPTH,
            "dither": "TPDF determinista una vez por archivo",
        },
        "ganancia": {
            "unidad": "amplitud lineal 0..1 de AudioPlayer.Volume",
            "pico_efectivo_estimado_dbfs": "pico_wav_dbfs + 20*log10(volumen_en_juego)",
            "objetivo": "ASMR suave; todos los picos efectivos por debajo de -13 dBFS",
        },
        "sonidos": [],
    }
    print(f"Generando {len(SPECS)} sonidos ASMR originales en {OUT_DIR}")
    print(f"{'archivo':30} {'dur s':>6} {'bytes':>7} {'pico dBFS':>10} {'RMS dBFS':>9} {'juego':>6} {'efectivo':>9}")
    for spec in SPECS:
        sonido = spec["builder"]()
        if len(sonido) != int(round(spec["duracion_s"] * SR)):
            raise RuntimeError(f"duración inesperada en {spec['id']}: {len(sonido) / SR}")
        sonido = normalizar_pico(sonido, spec["pico_objetivo_dbfs"])
        ruta = OUT_DIR / spec["archivo"]
        rng = np.random.default_rng(5000 + len(manifiesto["sonidos"]))
        escribir_wav(ruta, sonido, rng)
        # Releer el PCM escrito permite comprobar que el dither no introdujo clipping.
        with wave.open(str(ruta), "rb") as archivo:
            frames = archivo.getnframes()
            params = archivo.getparams()
            datos = np.frombuffer(archivo.readframes(frames), dtype="<i2").astype(np.float64) / 32768.0
        if params.nchannels != 1 or params.sampwidth != 2 or params.framerate != SR:
            raise RuntimeError(f"formato final inesperado en {ruta.name}")
        pico = float(np.max(np.abs(datos)))
        rms = float(np.sqrt(np.mean(datos * datos)))
        pico_db = lineal_a_db(pico)
        rms_db = lineal_a_db(rms)
        if pico >= db_a_lineal(-3.0):
            raise RuntimeError(f"pico demasiado alto en {ruta.name}: {pico_db:.2f} dBFS")
        bytes_archivo = ruta.stat().st_size
        sha256 = hashlib.sha256(ruta.read_bytes()).hexdigest()
        volumen = spec["volumen_en_juego"]
        pico_efectivo = pico_db + 20.0 * math.log10(volumen)
        entrada = {
            "id": spec["id"],
            "archivo": spec["archivo"],
            "nombre": spec["nombre"],
            "asset_display_name": spec["asset_display_name"],
            "grupo_runtime": spec["grupo"],
            "duracion_s": round(frames / SR, 6),
            "frames": frames,
            "frecuencia_hz": SR,
            "canales": 1,
            "profundidad_bits": BIT_DEPTH,
            "bytes": bytes_archivo,
            "pico_wav_dbfs": round(pico_db, 3),
            "rms_wav_dbfs": round(rms_db, 3),
            "cresta_db": round(pico_db - rms_db, 3),
            "volumen_en_juego": volumen,
            "pico_efectivo_estimado_dbfs": round(pico_efectivo, 3),
            "sintesis": spec["sintesis"],
            "sha256": sha256,
        }
        manifiesto["sonidos"].append(entrada)
        print(
            f"{entrada['archivo']:30} {entrada['duracion_s']:6.3f} {entrada['bytes']:7d} "
            f"{entrada['pico_wav_dbfs']:10.2f} {entrada['rms_wav_dbfs']:9.2f} "
            f"{volumen:6.2f} {entrada['pico_efectivo_estimado_dbfs']:9.2f}"
        )
    manifiesto["resumen"] = {
        "cantidad": len(manifiesto["sonidos"]),
        "duracion_total_s": round(sum(s["duracion_s"] for s in manifiesto["sonidos"]), 3),
        "bytes_totales_wav": sum(s["bytes"] for s in manifiesto["sonidos"]),
        "pico_wav_max_dbfs": max(s["pico_wav_dbfs"] for s in manifiesto["sonidos"]),
        "pico_efectivo_max_dbfs": max(s["pico_efectivo_estimado_dbfs"] for s in manifiesto["sonidos"]),
        "duracion_max_s": max(s["duracion_s"] for s in manifiesto["sonidos"]),
        "tamano_max_bytes": max(s["bytes"] for s in manifiesto["sonidos"]),
    }
    MANIFEST.write_text(
        json.dumps(manifiesto, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    print("Manifiesto:", MANIFEST)
    print("Resumen:", json.dumps(manifiesto["resumen"], ensure_ascii=False))


if __name__ == "__main__":
    main()
