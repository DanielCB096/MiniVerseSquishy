#!/usr/bin/env python3
"""Graba la salida real del altavoz por WASAPI loopback para evidencia de audio.

No genera ni modifica sonidos: solo captura lo que el sistema reproduce.
Requiere `pip install soundcard` (captura); el generador ASMR no depende de esto.
Uso: python tools/audio/record_loopback.py salida.wav --segundos 25
"""

from __future__ import annotations

import argparse
import json
import math
import time
import wave
from pathlib import Path

import numpy as np
import soundcard as sc


SR = 48_000
CHANNELS = 2


def db(valor: float) -> float:
    return 20.0 * math.log10(max(valor, 1e-15))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("salida", type=Path)
    parser.add_argument("--segundos", type=float, default=25.0)
    args = parser.parse_args()
    speaker = sc.default_speaker()
    loopback = sc.get_microphone(id=str(speaker.id), include_loopback=True)
    frames_solicitados = int(round(args.segundos * SR))
    inicio = time.time()
    with loopback.recorder(samplerate=SR, channels=CHANNELS) as grabador:
        datos = grabador.record(numframes=frames_solicitados)
    fin = time.time()
    datos = np.asarray(datos, dtype=np.float64)
    if datos.ndim == 1:
        datos = datos[:, None]
    if datos.shape[1] == 1:
        datos = np.repeat(datos, CHANNELS, axis=1)
    elif datos.shape[1] > CHANNELS:
        datos = datos[:, :CHANNELS]
    pico = float(np.max(np.abs(datos)))
    rms = float(np.sqrt(np.mean(datos * datos)))
    activo = float(np.mean(np.max(np.abs(datos), axis=1) > 10.0 ** (-60.0 / 20.0)) * 100.0)
    args.salida.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.rint(np.clip(datos, -1.0, 1.0) * 32767.0).astype("<i2")
    with wave.open(str(args.salida), "wb") as wav:
        wav.setnchannels(CHANNELS)
        wav.setsampwidth(2)
        wav.setframerate(SR)
        wav.writeframes(pcm.tobytes())
    metadatos = {
        "archivo": args.salida.name,
        "dispositivo": str(speaker.name),
        "loopback": str(loopback.name),
        "frecuencia_hz": SR,
        "canales": CHANNELS,
        "profundidad_bits": 16,
        "inicio_unix": inicio,
        "fin_unix": fin,
        "frames": int(datos.shape[0]),
        "duracion_s": round(datos.shape[0] / SR, 6),
        "pico_dbfs": round(db(pico), 3),
        "rms_dbfs": round(db(rms), 3),
        "porcentaje_muestras_sobre_menos60dbfs": round(activo, 3),
    }
    args.salida.with_suffix(".json").write_text(
        json.dumps(metadatos, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps(metadatos, ensure_ascii=False))


if __name__ == "__main__":
    main()
