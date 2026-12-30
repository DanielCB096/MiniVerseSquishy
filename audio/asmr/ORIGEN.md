# Origen del set ASMR de SquishyMiniatura

Los once archivos `.wav` de esta carpeta fueron **sintetizados desde cero por código** con
[`tools/audio/generate_asmr.py`](../../tools/audio/generate_asmr.py), Python 3.14 y numpy
(sin scipy ni librerías de audio externas).

- **No se usaron samples**, grabaciones, música, sonidos de la Creator Store, bancos de
  audio, plugins de pago ni material con licencia de terceros.
- Las formas de onda son originales y se construyen con senoidales, parciales inarmónicos,
  ruido pseudoaleatorio con semilla fija, filtros FFT y envolventes deterministas.
- Los detalles de variación (tres aplastamientos y velocidad de reproducción ligeramente
  aleatoria) usan la misma síntesis original; no se copió audio de ningún lado.
- El resultado es PCM lineal de 16 bits, mono, 48 kHz, con dither TPDF determinista.
- `manifest.json` es la fuente de verdad de duración, bytes, pico, RMS, síntesis y SHA-256
  de cada archivo; se regenera ejecutando el script.

El uso de estos archivos y su subida a Roblox se amparan en que son obra propia del proyecto.
El script `tools/audio/record_loopback.py` solo se usa para evidencia: captura por WASAPI lo
que el altavoz reproduce y no aporta ni transforma contenido al set.

Licencia del contenido: obra original del proyecto MiniVerseSquishy. No se otorga ni se
requiere licencia de audio de terceros. Para reutilizar el set fuera de este proyecto,
conserva este aviso y el generador como procedencia.
