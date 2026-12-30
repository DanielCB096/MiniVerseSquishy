#!/usr/bin/env python3
"""Validador local de la evidencia de la prueba 9 (Squishy Tiny World).

Uso:
    python tools/validar_prueba9.py [--root RUTA]

Comprueba, solo con la biblioteca estándar de Python 3:
- La existencia y sintaxis de evidencia/prueba9/verificacion_prueba9.json.
- Las claves superiores requeridas del JSON.
- Que cada evidencia exista bajo evidencia/prueba9 y que bytes y sha256 sean reales.
- Que el place local declarado exista y que sus bytes y sha256 sean reales.
- Los enlaces Markdown relativos de README.md, REPORTE.md, el documento de
  concepto y los REPORTE_prueba*.md presentes.
- Espacios al final de línea en README.md y REPORTE.md.
- Secretos, rutas locales personales e IDs numéricos en README.md, REPORTE.md,
  el JSON de verificación y los archivos Python/Luau listados en hashes_codigo.
- Coherencia básica de los campos económicos, de catálogo y de aparición.
- La presencia de la sección agentes_paralelos y de sus campos principales.

Códigos de salida:
    0  Todo correcto (puede haber avisos).
    1  Se encontró al menos un error.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Pattern, Sequence, Tuple
from urllib.parse import unquote

EVIDENCIA_REL = Path("evidencia") / "prueba9"
JSON_REL = EVIDENCIA_REL / "verificacion_prueba9.json"
MIN_EVIDENCIAS = 8
MIN_AGENTES = 3

CLAVES_FIJAS = (
    "prueba",
    "proyecto",
    "zona_escuela",
    "minijuegos",
    "catalogo_escuela",
    "economia",
    "antitrampa",
    "pruebas_qa",
    "agentes_paralelos",
    "regla1_auditoria",
    "evidencia",
    "limitaciones",
    "place",
)
CLAVES_REGRESION = ("regresion_produccion", "regresion")
SECCIONES_QUE_SE_VALIDAN_APARTE = {"prueba", "evidencia", "place", "agentes_paralelos"}

# Los literales se arman por partes para que este archivo no se marque a sí mismo
# cuando aparezca listado en hashes_codigo y sea escaneado.
PATRONES_SECRETOS: List[Tuple[str, Pattern[str]]] = [
    (
        "ruta local de usuario de Windows",
        re.compile("C:" + r"[\\/]" + "Users", re.IGNORECASE),
    ),
    (
        "credencial de sesión de Roblox (no debe documentarse)",
        re.compile("ROBLO" + "SECURITY", re.IGNORECASE),
    ),
    (
        "clave de API (no debe documentarse)",
        re.compile("api" + "_key", re.IGNORECASE),
    ),
    (
        "cliente de escritorio remoto (no debe documentarse)",
        re.compile("Rust" + "Desk", re.IGNORECASE),
    ),
    (
        "ID numérico con prefijo User_ (use User_<UserId>)",
        re.compile("User" + r"_\d+"),
    ),
]

ESQUEMA_URL = re.compile(r"^[a-zA-Z][a-zA-Z0-9+.\-]*:")
RUTA_ABSOLUTA_WINDOWS = re.compile(r"^[a-zA-Z]:[\\/]")
SHA256_RE = re.compile(r"^[0-9a-fA-F]{64}$")
ESPACIOS_FINALES_RE = re.compile(r"[ \t]+$")


class Resultado:
    """Acumula y muestra el resultado legible de las comprobaciones."""

    def __init__(self) -> None:
        self.ok = 0
        self.avisos = 0
        self.errores = 0

    def bien(self, mensaje: str) -> None:
        self.ok += 1
        print(f"[OK] {mensaje}")

    def aviso(self, mensaje: str) -> None:
        self.avisos += 1
        print(f"[AVISO] {mensaje}")

    def error(self, mensaje: str) -> None:
        self.errores += 1
        print(f"[ERROR] {mensaje}")


# ---------------------------------------------------------------------------
# Utilidades generales
# ---------------------------------------------------------------------------


def _sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as archivo:
        for bloque in iter(lambda: archivo.read(1024 * 1024), b""):
            digest.update(bloque)
    return digest.hexdigest()


def _dentro_de(path: Path, base: Path) -> bool:
    try:
        path.relative_to(base)
        return True
    except ValueError:
        return False


def _es_numero(valor: Any) -> bool:
    return isinstance(valor, (int, float)) and not isinstance(valor, bool)


def _es_vacio(valor: Any) -> bool:
    if valor is None:
        return True
    if isinstance(valor, str):
        return not valor.strip()
    if isinstance(valor, (list, tuple, dict, set)):
        return len(valor) == 0
    return False


def _numero(valor: Any, res: Resultado, contexto: str) -> Optional[float]:
    if _es_numero(valor):
        return float(valor)
    if isinstance(valor, str):
        try:
            numero = float(valor.strip())
        except ValueError:
            res.error(f"{contexto}: se esperaba un número y se recibió {valor!r}")
            return None
        res.aviso(
            f"{contexto}: se esperaba un número y se recibió la cadena {valor!r}; "
            f"se interpreta como {numero:g}"
        )
        return numero
    res.error(f"{contexto}: se esperaba un número y se recibió {type(valor).__name__}")
    return None


# ---------------------------------------------------------------------------
# Enlaces Markdown
# ---------------------------------------------------------------------------


def _quitar_codigo_cercado(texto: str) -> str:
    """Sustituye bloques de código cercados por líneas vacías, conservando saltos."""
    salida: List[str] = []
    cercado: Optional[str] = None
    largo = 0
    for linea in texto.splitlines(keepends=True):
        sin_salto = linea.rstrip("\r\n")
        salto = "\r\n" if linea.endswith("\r\n") else ("\n" if linea.endswith("\n") else "")
        coincide = re.match(r"^ {0,3}(`{3,}|~{3,})", sin_salto)
        if cercado is None:
            if coincide:
                cercado = coincide.group(1)[0]
                largo = len(coincide.group(1))
                salida.append(salto)
            else:
                salida.append(linea)
        else:
            if coincide and coincide.group(1)[0] == cercado and len(coincide.group(1)) >= largo:
                cercado = None
            salida.append(salto)
    return "".join(salida)


def _enmascarar_codigo_en_linea(texto: str) -> str:
    """Sustituye code spans (`...`) por espacios, conservando la longitud."""
    caracteres = list(texto)
    n = len(texto)
    i = 0
    while i < n:
        if texto[i] != "`":
            i += 1
            continue
        j = i
        while j < n and texto[j] == "`":
            j += 1
        marca = texto[i:j]
        fin = texto.find(marca, j)
        if fin == -1:
            i = j
            continue
        for pos in range(i, fin + len(marca)):
            if caracteres[pos] != "\n":
                caracteres[pos] = " "
        i = fin + len(marca)
    return "".join(caracteres)


def _destinos_markdown(texto_original: str) -> List[Tuple[int, str]]:
    """Devuelve (línea, destino) de enlaces inline, imágenes y definiciones de referencia."""
    texto = _enmascarar_codigo_en_linea(_quitar_codigo_cercado(texto_original))
    destinos: List[Tuple[int, str]] = []
    n = len(texto)
    i = 0

    while True:
        idx = texto.find("](", i)
        if idx == -1:
            break
        pos = idx + 2
        j = pos
        while j < n and texto[j] in " \t\r\n":
            j += 1

        if j < n and texto[j] == "<":
            fin = texto.find(">", j + 1)
            if fin != -1:
                destino = texto[j + 1:fin]
                linea = texto.count("\n", 0, pos) + 1
                destinos.append((linea, destino))
                i = fin + 1
                continue

        k = j
        profundidad = 0
        partes: List[str] = []
        while k < n:
            caracter = texto[k]
            if caracter == "\\" and k + 1 < n:
                partes.append(texto[k + 1])
                k += 2
                continue
            if caracter == "(":
                profundidad += 1
                partes.append(caracter)
                k += 1
                continue
            if caracter == ")":
                if profundidad == 0:
                    break
                profundidad -= 1
                partes.append(caracter)
                k += 1
                continue
            if caracter in " \t\r\n" and profundidad == 0:
                break
            partes.append(caracter)
            k += 1

        destino = "".join(partes)
        if destino:
            linea = texto.count("\n", 0, pos) + 1
            destinos.append((linea, destino))
        i = k + 1

    for coincidencia in re.finditer(
        r"(?m)^ {0,3}\[([^\]\n]+)\]:[ \t]*(?:<([^>\n]+)>|(\S+))", texto
    ):
        etiqueta = coincidencia.group(1).strip()
        if etiqueta.startswith("^"):
            continue
        destino = coincidencia.group(2) or coincidencia.group(3) or ""
        if destino:
            linea = texto.count("\n", 0, coincidencia.start()) + 1
            destinos.append((linea, destino))
    return destinos


def _revisar_enlaces(root: Path, res: Resultado) -> None:
    archivos: List[Path] = []
    for nombre in ("README.md", "REPORTE.md"):
        ruta = root / nombre
        if ruta.is_file():
            archivos.append(ruta)
        else:
            res.aviso(f"enlaces: no se encontró {nombre}; no se revisan sus enlaces")

    concepto = root / "roblox-squishy-miniatura-concepto.md"
    if concepto.is_file():
        archivos.append(concepto)
    for ruta in sorted(root.glob("REPORTE_prueba*.md")):
        if ruta.is_file() and ruta not in archivos:
            archivos.append(ruta)

    raiz = root.resolve()
    errores_antes = res.errores
    revisados = 0
    enlaces = 0

    for archivo in archivos:
        try:
            texto = archivo.read_text(encoding="utf-8-sig")
        except (OSError, UnicodeDecodeError) as exc:
            res.error(f"enlaces: no se pudo leer {archivo.name} como UTF-8: {exc}")
            continue
        revisados += 1
        for linea, destino in _destinos_markdown(texto):
            objetivo = destino.strip()
            if not objetivo or objetivo.startswith("#") or objetivo.startswith("//"):
                continue
            if RUTA_ABSOLUTA_WINDOWS.match(objetivo):
                candidato = Path(objetivo)
            elif ESQUEMA_URL.match(objetivo):
                # http(s), mailto, tel, data y otros esquemas externos.
                continue
            else:
                ruta_md = unquote(objetivo.split("#", 1)[0].split("?", 1)[0])
                if not ruta_md:
                    continue
                if ruta_md.startswith("/"):
                    candidato = root / ruta_md.lstrip("/")
                else:
                    candidato = archivo.parent / ruta_md
            enlaces += 1
            try:
                resuelto = candidato.resolve()
            except OSError as exc:
                res.error(f"enlaces: {archivo.name}:{linea} → {objetivo!r} no se pudo resolver: {exc}")
                continue
            if not _dentro_de(resuelto, raiz):
                res.error(f"enlaces: {archivo.name}:{linea} → {objetivo!r} apunta fuera del repositorio")
            elif not resuelto.exists():
                res.error(f"enlaces: {archivo.name}:{linea} → {objetivo!r} no existe")

    if revisados and res.errores == errores_antes:
        res.bien(
            f"enlaces: {enlaces} destino(s) local(es) revisado(s) en {revisados} documento(s); todos existen"
        )
    elif not archivos:
        res.aviso("enlaces: no había documentos Markdown que revisar")


# ---------------------------------------------------------------------------
# Espacios al final de línea
# ---------------------------------------------------------------------------


def _revisar_espacios_finales(root: Path, res: Resultado) -> None:
    for nombre in ("README.md", "REPORTE.md"):
        ruta = root / nombre
        if not ruta.is_file():
            res.aviso(f"espacios: no se encontró {nombre}; no se revisan espacios finales")
            continue
        try:
            texto = ruta.read_text(encoding="utf-8-sig")
        except (OSError, UnicodeDecodeError) as exc:
            res.error(f"espacios: no se pudo leer {nombre} como UTF-8: {exc}")
            continue
        lineas = texto.splitlines()
        malas = [i for i, linea in enumerate(lineas, 1) if ESPACIOS_FINALES_RE.search(linea)]
        if malas:
            muestra = ", ".join(str(n) for n in malas[:10])
            sufijo = " …" if len(malas) > 10 else ""
            res.error(
                f"espacios: {nombre} tiene espacios o tabuladores al final de línea "
                f"en {len(malas)} línea(s): {muestra}{sufijo}"
            )
        else:
            res.bien(f"espacios: {nombre} sin espacios al final de línea ({len(lineas)} líneas)")


# ---------------------------------------------------------------------------
# Secretos, rutas personales e IDs numéricos
# ---------------------------------------------------------------------------


def _escanear_texto(etiqueta: str, texto: str, res: Resultado) -> int:
    hallazgos = 0
    lineas = texto.splitlines()
    for descripcion, patron in PATRONES_SECRETOS:
        afectadas = [i for i, linea in enumerate(lineas, 1) if patron.search(linea)]
        if not afectadas:
            continue
        hallazgos += len(afectadas)
        muestra = ", ".join(str(n) for n in afectadas[:5])
        sufijo = f" … y {len(afectadas) - 5} más" if len(afectadas) > 5 else ""
        res.error(f"secretos/rutas: {etiqueta} contiene {descripcion} en línea(s) {muestra}{sufijo}")
    return hallazgos


def _revisar_secretos_documentos(root: Path, res: Resultado) -> None:
    errores_antes = res.errores
    escaneados = 0
    for nombre in ("README.md", "REPORTE.md"):
        ruta = root / nombre
        if not ruta.is_file():
            continue
        try:
            texto = ruta.read_text(encoding="utf-8-sig")
        except (OSError, UnicodeDecodeError) as exc:
            res.error(f"secretos/rutas: no se pudo leer {nombre} como UTF-8: {exc}")
            continue
        escaneados += 1
        _escanear_texto(nombre, texto, res)
    if escaneados and res.errores == errores_antes:
        res.bien(f"secretos/rutas: {escaneados} documento(s) base (README/REPORTE) sin hallazgos")


def _resolver_archivo_codigo(root: Path, nombre: str) -> Optional[Path]:
    ruta = Path(nombre)
    candidatos: List[Path] = []
    if ruta.is_absolute():
        candidatos.append(ruta)
    else:
        candidatos.extend([root / ruta, root / "src" / ruta, root / "tools" / ruta, root / "docs" / ruta])
        for base in (root / "src", root / "tools", root / "docs", root):
            if ruta.name:
                candidatos.append(base / ruta.name)

    vistos = set()
    for candidato in candidatos:
        try:
            clave = str(candidato.resolve()).lower()
        except OSError:
            continue
        if clave in vistos:
            continue
        vistos.add(clave)
        if candidato.is_file():
            return candidato

    if ruta.name:
        try:
            encontrados = [
                encontrado
                for encontrado in root.rglob(ruta.name)
                if encontrado.is_file() and ".git" not in encontrado.relative_to(root).parts
            ]
        except OSError:
            encontrados = []
        if encontrados:
            return encontrados[0]
    return None


def _revisar_codigo_en_hashes(root: Path, datos: Dict[str, Any], res: Resultado) -> None:
    hashes = datos.get("hashes_codigo")
    if hashes is None:
        res.aviso("secretos/rutas: el JSON no incluye hashes_codigo; no hay archivos de código que escanear")
        return

    nombres: List[str] = []
    if isinstance(hashes, dict):
        nombres = [str(clave) for clave in hashes.keys()]
    elif isinstance(hashes, list):
        for elemento in hashes:
            if isinstance(elemento, str):
                nombres.append(elemento)
            elif isinstance(elemento, dict):
                for clave in ("archivo", "ruta", "nombre", "path"):
                    if isinstance(elemento.get(clave), str):
                        nombres.append(elemento[clave])
                        break
    else:
        res.aviso(
            f"secretos/rutas: hashes_codigo no es lista ni objeto ({type(hashes).__name__}); no se escanea"
        )
        return

    errores_antes = res.errores
    escaneados = 0
    no_textuales = 0
    no_encontrados: List[str] = []
    for nombre in nombres:
        extension = Path(nombre).suffix.lower()
        if extension not in (".py", ".luau", ".lua"):
            continue
        ruta = _resolver_archivo_codigo(root, nombre)
        if ruta is None:
            no_encontrados.append(nombre)
            continue
        try:
            binario = ruta.read_bytes()
        except OSError as exc:
            no_encontrados.append(f"{nombre} ({exc})")
            continue
        if b"\x00" in binario[:4096]:
            no_textuales += 1
            continue
        try:
            texto = binario.decode("utf-8-sig")
        except UnicodeDecodeError:
            no_textuales += 1
            continue
        escaneados += 1
        try:
            etiqueta = ruta.relative_to(root).as_posix()
        except ValueError:
            etiqueta = ruta.name
        _escanear_texto(etiqueta, texto, res)

    for nombre in no_encontrados:
        res.aviso(
            f"secretos/rutas: no se localizó {nombre!r} de hashes_codigo; no se pudo escanear"
        )
    if escaneados and res.errores == errores_antes:
        extra = f" ({no_textuales} no textuales omitidos)" if no_textuales else ""
        res.bien(f"secretos/rutas: {escaneados} archivo(s) Python/Luau de hashes_codigo sin hallazgos{extra}")
    elif not escaneados and not no_encontrados:
        res.aviso("secretos/rutas: hashes_codigo no lista archivos Python/Luau; nada que escanear")


# ---------------------------------------------------------------------------
# Estructura del JSON
# ---------------------------------------------------------------------------


def _revisar_claves_superiores(datos: Dict[str, Any], res: Resultado) -> None:
    faltantes = [clave for clave in CLAVES_FIJAS if clave not in datos]
    if not any(clave in datos for clave in CLAVES_REGRESION):
        faltantes.append("regresion_produccion (o regresion)")

    vacias = [
        clave
        for clave in CLAVES_FIJAS
        if clave in datos and clave not in SECCIONES_QUE_SE_VALIDAN_APARTE and _es_vacio(datos[clave])
    ]
    regresiones_presentes = [clave for clave in CLAVES_REGRESION if clave in datos]
    if regresiones_presentes and all(_es_vacio(datos[clave]) for clave in regresiones_presentes):
        vacias.extend(regresiones_presentes)

    if faltantes:
        res.error("JSON: faltan claves superiores requeridas: " + ", ".join(faltantes))
    if vacias:
        res.error("JSON: hay secciones superiores vacías: " + ", ".join(vacias))

    if not faltantes and not vacias:
        regresion = next(clave for clave in CLAVES_REGRESION if clave in datos)
        res.bien(
            "JSON: claves superiores requeridas presentes y no vacías "
            f"(regresión declarada en '{regresion}')"
        )

    valor_prueba = datos.get("prueba")
    if "prueba" in datos:
        if _es_numero(valor_prueba) and float(valor_prueba) == 9.0:
            res.bien("JSON: 'prueba' = 9")
        elif isinstance(valor_prueba, str) and valor_prueba.strip() == "9":
            res.aviso("JSON: 'prueba' es la cadena '9'; se esperaba el número 9")
        else:
            res.error(f"JSON: 'prueba' debe ser 9; se recibió {valor_prueba!r}")


def _revisar_evidencia(root: Path, datos: Dict[str, Any], res: Resultado) -> None:
    evidencia = datos.get("evidencia")
    if not isinstance(evidencia, list):
        res.error("evidencia: 'evidencia' debe ser una lista")
        return

    if len(evidencia) < MIN_EVIDENCIAS:
        res.error(
            f"evidencia: hay {len(evidencia)} entrada(s); se requieren al menos {MIN_EVIDENCIAS}"
        )
    else:
        res.bien(f"evidencia: {len(evidencia)} entradas (mínimo {MIN_EVIDENCIAS})")

    if not evidencia:
        return

    carpeta = (root / EVIDENCIA_REL).resolve()
    errores_antes = res.errores
    correctas = 0

    for indice, entrada in enumerate(evidencia, 1):
        prefijo = f"evidencia[{indice}]"
        antes_entrada = res.errores
        if not isinstance(entrada, dict):
            res.error(f"{prefijo}: se esperaba un objeto con archivo, bytes y sha256")
            continue
        nombre = entrada.get("archivo")
        if not isinstance(nombre, str) or not nombre.strip():
            res.error(f"{prefijo}: falta 'archivo' o no es una cadena")
            continue
        relativa = Path(nombre)
        if relativa.is_absolute():
            res.error(f"{prefijo}: 'archivo' debe ser relativo a evidencia/prueba9: {nombre!r}")
            continue

        ruta = (carpeta / relativa).resolve()
        if not _dentro_de(ruta, carpeta):
            res.error(f"{prefijo}: {nombre!r} sale de evidencia/prueba9")
            continue
        if not ruta.is_file():
            alternativa = (root / relativa).resolve()
            if _dentro_de(alternativa, carpeta) and alternativa.is_file():
                res.aviso(
                    f"{prefijo}: {nombre!r} está escrito relativo al repo; "
                    "se interpreta como evidencia/prueba9/" + relativa.name
                )
                ruta = alternativa
        if not ruta.is_file():
            res.error(f"{prefijo}: no existe evidencia/prueba9/{nombre}")
            continue

        try:
            tamano_real = ruta.stat().st_size
            sha_real = _sha256(ruta)
        except OSError as exc:
            res.error(f"{prefijo} ({nombre}): no se pudo leer el archivo: {exc}")
            continue

        bytes_json = entrada.get("bytes")
        if not isinstance(bytes_json, int) or isinstance(bytes_json, bool):
            res.error(f"{prefijo} ({nombre}): 'bytes' debe ser un entero")
        elif bytes_json != tamano_real:
            res.error(
                f"{prefijo} ({nombre}): bytes={bytes_json} no coincide con el tamaño real {tamano_real}"
            )

        sha_json = entrada.get("sha256")
        if not isinstance(sha_json, str) or not SHA256_RE.match(sha_json.strip()):
            res.error(f"{prefijo} ({nombre}): 'sha256' debe ser hexadecimal de 64 caracteres")
        elif sha_json.strip().lower() != sha_real:
            res.error(
                f"{prefijo} ({nombre}): sha256 no coincide "
                f"(JSON {sha_json.strip()[:12]}… vs real {sha_real[:12]}…)"
            )

        if res.errores == antes_entrada:
            correctas += 1

    if res.errores == errores_antes:
        res.bien(f"evidencia: {correctas}/{len(evidencia)} archivos existen con bytes y sha256 reales")
    elif correctas:
        print(f"[INFO] evidencia: {correctas} de {len(evidencia)} entradas quedaron correctas")


def _revisar_place(root: Path, datos: Dict[str, Any], res: Resultado) -> None:
    place = datos.get("place")
    if not isinstance(place, dict):
        res.error("place: 'place' debe ser un objeto")
        return

    claves_ruta = [clave for clave in ("archivo_local", "archivo") if clave in place]
    if not claves_ruta:
        res.error("place: falta 'archivo_local' (o 'archivo')")
        return

    errores_antes = res.errores
    rutas: List[Tuple[str, Path, str]] = []
    for clave in claves_ruta:
        valor = place.get(clave)
        if not isinstance(valor, str) or not valor.strip():
            res.error(f"place: '{clave}' debe ser una ruta no vacía")
            continue
        ruta_escrita = Path(valor)
        ruta = ruta_escrita.resolve() if ruta_escrita.is_absolute() else (root / ruta_escrita).resolve()
        if not ruta.is_file():
            res.error(f"place: no existe el archivo local declarado en '{clave}': {valor!r}")
            continue
        rutas.append((clave, ruta, valor))

    if not rutas:
        return

    bytes_json = place.get("bytes")
    sha_json = place.get("sha256")
    bytes_valido = isinstance(bytes_json, int) and not isinstance(bytes_json, bool)
    sha_valido = isinstance(sha_json, str) and bool(SHA256_RE.match(sha_json.strip()))
    if not bytes_valido:
        res.error("place: 'bytes' debe ser un entero")
    if not sha_valido:
        res.error("place: 'sha256' debe ser hexadecimal de 64 caracteres")

    for clave, ruta, valor in rutas:
        try:
            tamano_real = ruta.stat().st_size
            sha_real = _sha256(ruta)
        except OSError as exc:
            res.error(f"place: no se pudo leer {valor!r}: {exc}")
            continue
        if bytes_valido and bytes_json != tamano_real:
            res.error(
                f"place: bytes={bytes_json} no coincide con '{valor}' "
                f"({tamano_real} bytes reales)"
            )
        if sha_valido and sha_json.strip().lower() != sha_real:
            res.error(
                f"place: sha256 no coincide con '{valor}' "
                f"(JSON {sha_json.strip()[:12]}… vs real {sha_real[:12]}…)"
            )

    if res.errores == errores_antes:
        clave, ruta, valor = rutas[0]
        res.bien(
            f"place: '{valor}' existe con {ruta.stat().st_size} bytes y sha256 correcto "
            f"(declarado en '{clave}')"
        )


# ---------------------------------------------------------------------------
# Coherencia económica y de datos
# ---------------------------------------------------------------------------


def _revisar_economia(datos: Dict[str, Any], res: Resultado) -> None:
    economia = datos.get("economia")
    if not isinstance(economia, dict):
        res.aviso(
            f"economia: 'economia' no es un objeto ({type(economia).__name__}); "
            "no se comprueban sus campos"
        )
        return

    pasivo = economia.get("ingreso_pasivo_maximo_por_coleccion")
    claves_componentes = ("cocina", "zoo", "granja", "escuela")
    if pasivo is None:
        res.aviso(
            "economia: no existe 'ingreso_pasivo_maximo_por_coleccion'; "
            "no se comprueba la suma del pasivo"
        )
    elif not isinstance(pasivo, dict):
        res.aviso(
            "economia: 'ingreso_pasivo_maximo_por_coleccion' no es un objeto; "
            "no se comprueba la suma del pasivo"
        )
    else:
        total = pasivo.get("total_hud_por_minuto")
        componentes = [clave for clave in claves_componentes if clave in pasivo]
        if total is None:
            res.aviso("economia: falta 'total_hud_por_minuto'; no se comprueba la suma del pasivo")
        elif not componentes:
            res.aviso(
                "economia: no hay componentes cocina/zoo/granja/escuela; "
                "no se comprueba la suma del pasivo"
            )
        else:
            numero_total = _numero(
                total, res, "economia.ingreso_pasivo_maximo_por_coleccion.total_hud_por_minuto"
            )
            valores: Dict[str, float] = {}
            for clave in componentes:
                numero = _numero(
                    pasivo[clave], res, f"economia.ingreso_pasivo_maximo_por_coleccion.{clave}"
                )
                if numero is not None:
                    valores[clave] = numero
            if numero_total is not None and len(valores) == len(componentes):
                suma = sum(valores.values())
                detalle = " + ".join(f"{clave}={valores[clave]:g}" for clave in componentes)
                if abs(numero_total - suma) <= 0.01:
                    faltan = 4 - len(componentes)
                    nota = (
                        f" (faltan {faltan} componente(s) por declarar; se suman los presentes)"
                        if faltan
                        else ""
                    )
                    res.bien(f"economia: pasivo total {numero_total:g} = {detalle}{nota}")
                else:
                    res.error(
                        f"economia: total_hud_por_minuto={numero_total:g} no coincide con "
                        f"la suma de componentes ({detalle} = {suma:g})"
                    )
            if len(componentes) < 4:
                res.aviso(
                    "economia: el pasivo no declara los cuatro componentes "
                    "cocina/zoo/granja/escuela; solo se suman los presentes"
                )

    catalogo = datos.get("catalogo_escuela")
    if isinstance(catalogo, dict):
        if "total_exclusivos" not in catalogo:
            res.aviso(
                "catalogo_escuela: no declara 'total_exclusivos'; no se comprueba que sean 12"
            )
        else:
            numero = _numero(
                catalogo.get("total_exclusivos"), res, "catalogo_escuela.total_exclusivos"
            )
            if numero is not None:
                if abs(numero - 12) <= 1e-9:
                    res.bien("catalogo_escuela: total_exclusivos = 12")
                else:
                    res.error(f"catalogo_escuela: total_exclusivos={numero:g}; se esperaban 12")
    elif catalogo is not None:
        res.aviso(
            f"catalogo_escuela: no es un objeto ({type(catalogo).__name__}); "
            "no se comprueba total_exclusivos"
        )

    minijuegos = datos.get("minijuegos")
    claves_totales = (
        "total_estaciones",
        "totales_estaciones",
        "estaciones_totales",
        "total_de_estaciones",
        "numero_estaciones",
        "num_estaciones",
    )
    if isinstance(minijuegos, dict):
        presentes = [clave for clave in claves_totales if clave in minijuegos]
        if presentes:
            valores_mj: Dict[str, float] = {}
            for clave in presentes:
                numero = _numero(minijuegos[clave], res, f"minijuegos.{clave}")
                if numero is None:
                    continue
                valores_mj[clave] = numero
                if numero <= 0:
                    res.error(f"minijuegos.{clave}={numero:g}; debe ser un número positivo")
            if len(valores_mj) == len(presentes) and all(valor > 0 for valor in valores_mj.values()):
                distintos = sorted(set(valores_mj.values()))
                if len(distintos) > 1:
                    detalle = ", ".join(f"{clave}={valor:g}" for clave, valor in valores_mj.items())
                    res.error(f"minijuegos: las claves de total de estaciones no coinciden ({detalle})")
                else:
                    res.bien(f"minijuegos: {presentes[0]}={distintos[0]:g} (positivo)")
        else:
            coleccion = minijuegos.get("estaciones")
            if isinstance(coleccion, (list, dict)):
                cantidad = len(coleccion)
                if cantidad > 0:
                    res.bien(f"minijuegos: 'estaciones' contiene {cantidad} entrada(s) (positivo)")
                else:
                    res.error("minijuegos: 'estaciones' está vacío; se esperaba al menos una estación")
            else:
                res.aviso(
                    "minijuegos: no se encontró 'total_estaciones' ni un equivalente reconocible; "
                    "no se comprobó el total de estaciones"
                )
    elif minijuegos is not None:
        res.aviso(
            f"minijuegos: no es un objeto ({type(minijuegos).__name__}); "
            "no se comprueba el total de estaciones"
        )

    aparicion = datos.get("aparicion_rotativa_escuela")
    if aparicion is not None:
        if not isinstance(aparicion, dict):
            res.aviso(
                f"aparicion_rotativa_escuela: no es un objeto ({type(aparicion).__name__}); "
                "no se comprueba total_puntos"
            )
        else:
            revisado = False
            if "total_puntos" in aparicion:
                numero = _numero(
                    aparicion.get("total_puntos"), res, "aparicion_rotativa_escuela.total_puntos"
                )
                if numero is not None:
                    revisado = True
                    if abs(numero - 20) <= 1e-9:
                        res.bien("aparicion_rotativa_escuela: total_puntos = 20")
                    else:
                        res.error(
                            f"aparicion_rotativa_escuela: total_puntos={numero:g}; se esperaban 20"
                        )
            zonas = aparicion.get("zonas_y_puntos")
            if isinstance(zonas, dict) and "total" in zonas:
                numero = _numero(
                    zonas.get("total"), res, "aparicion_rotativa_escuela.zonas_y_puntos.total"
                )
                if numero is not None:
                    if abs(numero - 20) <= 1e-9:
                        if not revisado:
                            res.bien("aparicion_rotativa_escuela: zonas_y_puntos.total = 20")
                    else:
                        res.error(
                            "aparicion_rotativa_escuela: zonas_y_puntos.total="
                            f"{numero:g}; se esperaban 20"
                        )
                    revisado = True
            if not revisado:
                res.aviso(
                    "aparicion_rotativa_escuela: sin 'total_puntos' reconocible; "
                    "no se comprobó que sean 20"
                )


# ---------------------------------------------------------------------------
# Agentes en paralelo y privacidad
# ---------------------------------------------------------------------------


def _entradas_agentes(valor: Any) -> Optional[List[Any]]:
    if isinstance(valor, list):
        return valor
    if isinstance(valor, dict):
        for clave in ("agentes", "entradas", "lista", "items"):
            if isinstance(valor.get(clave), list):
                return valor[clave]
        entradas: List[Any] = []
        for clave, contenido in valor.items():
            if isinstance(contenido, dict):
                entradas.append({"nombre": clave, **contenido})
            else:
                entradas.append({"nombre": clave, "valor": contenido})
        return entradas or None
    return None


def _revisar_agentes(datos: Dict[str, Any], res: Resultado) -> None:
    if "agentes_paralelos" not in datos or _es_vacio(datos.get("agentes_paralelos")):
        res.error("agentes_paralelos: la sección falta o está vacía")
        return

    valor = datos["agentes_paralelos"]
    errores_antes = res.errores
    entradas = _entradas_agentes(valor)
    if entradas is None:
        res.aviso(
            "agentes_paralelos: se esperaba una lista o un objeto con agentes; "
            f"se recibió {type(valor).__name__}; no se puede revisar el detalle"
        )
        if res.errores == errores_antes:
            res.bien("agentes_paralelos: sección presente y no vacía")
        return
    if not entradas:
        res.error("agentes_paralelos: la sección está vacía")
        return

    cantidad = len(entradas)
    if cantidad < MIN_AGENTES:
        res.aviso(
            f"agentes_paralelos: hay {cantidad} entrada(s); se esperaban al menos "
            f"{MIN_AGENTES} (zona, datos, motores, docs)"
        )
    else:
        res.bien(f"agentes_paralelos: {cantidad} entradas")

    alias = {
        "nombre": ("nombre", "agente", "nombre_agente", "id", "agent", "name"),
        "rama/worktree": (
            "rama",
            "branch",
            "worktree",
            "ruta",
            "rama_worktree",
            "rama_o_worktree",
            "ubicacion",
        ),
        "archivos": ("archivos", "files", "archivos_creados", "entregables", "archivos_tocados"),
        "estado": ("estado", "status", "resultado", "situacion"),
    }
    for indice, entrada in enumerate(entradas, 1):
        if not isinstance(entrada, dict):
            res.aviso(
                f"agentes_paralelos[{indice}]: se esperaba un objeto; "
                f"se recibió {type(entrada).__name__}"
            )
            continue
        faltan = [
            grupo
            for grupo, claves in alias.items()
            if not any(clave in entrada and not _es_vacio(entrada.get(clave)) for clave in claves)
        ]
        if faltan:
            nombre = next(
                (
                    entrada.get(clave)
                    for clave in alias["nombre"]
                    if isinstance(entrada.get(clave), str) and entrada.get(clave).strip()
                ),
                "sin nombre",
            )
            res.aviso(
                f"agentes_paralelos[{indice}] ({nombre}): faltan o están vacíos "
                f"los campos {', '.join(faltan)} (se aceptan alias de esquema)"
            )


def _revisar_privacidad(datos: Dict[str, Any], res: Resultado) -> None:
    if "experiencia_sigue_privada" in datos:
        if datos["experiencia_sigue_privada"] is True:
            res.bien("privacidad: experiencia_sigue_privada = true")
        else:
            res.error("privacidad: 'experiencia_sigue_privada' debe ser true; la experiencia sigue privada")
    if "publicado_nuevamente" in datos:
        if datos["publicado_nuevamente"] is False:
            res.bien("privacidad: publicado_nuevamente = false")
        else:
            res.error("privacidad: 'publicado_nuevamente' debe ser false; no se publica sin indicación")


# ---------------------------------------------------------------------------
# Entrada principal
# ---------------------------------------------------------------------------


def _construir_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="validar_prueba9.py",
        description=(
            "Valida en local la evidencia de la prueba 9 de Squishy Tiny World "
            "(MiniVerseSquishy): JSON, hashes de evidencia y place, enlaces, "
            "espacios finales, secretos/rutas, coherencia económica y agentes."
        ),
        epilog=(
            "Ejemplos:\n"
            "  python tools/validar_prueba9.py\n"
            "  python tools/validar_prueba9.py --root .\n\n"
            "Códigos de salida: 0 = OK (sin errores, puede haber avisos); 1 = errores."
        ),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parent.parent,
        metavar="RUTA",
        help=(
            "Raíz del repositorio a validar. Por defecto, la carpeta padre de tools/ "
            "(donde está este script)."
        ),
    )
    return parser


def main(argv: Optional[Sequence[str]] = None) -> int:
    for flujo in (sys.stdout, sys.stderr):
        try:
            flujo.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, OSError, ValueError):
            pass

    parser = _construir_parser()
    args = parser.parse_args(argv)

    res = Resultado()
    print("== Validador local — prueba 9 (Squishy Tiny World / MiniVerseSquishy) ==")

    try:
        root = args.root.resolve()
    except OSError as exc:
        res.error(f"no se pudo resolver la raíz {args.root!s}: {exc}")
        root = None
    if root is not None:
        print(f"Raíz: {root}")
        print()
        if not root.is_dir():
            res.error(f"la raíz no existe o no es un directorio: {root}")
        else:
            _revisar_enlaces(root, res)
            _revisar_espacios_finales(root, res)
            _revisar_secretos_documentos(root, res)

            ruta_json = root / JSON_REL
            datos: Optional[Dict[str, Any]] = None
            texto_json: Optional[str] = None
            if not ruta_json.is_file():
                res.error(f"JSON: no existe {JSON_REL.as_posix()} bajo la raíz indicada")
            else:
                try:
                    texto_json = ruta_json.read_text(encoding="utf-8-sig")
                except (OSError, UnicodeDecodeError) as exc:
                    res.error(f"JSON: no se pudo leer {JSON_REL.as_posix()} como UTF-8: {exc}")
                else:
                    try:
                        cargado = json.loads(texto_json)
                    except json.JSONDecodeError as exc:
                        res.error(
                            f"JSON: error de sintaxis en {JSON_REL.as_posix()} "
                            f"(línea {exc.lineno}, columna {exc.colno}): {exc.msg}"
                        )
                    else:
                        if not isinstance(cargado, dict):
                            res.error(
                                "JSON: la raíz de "
                                f"{JSON_REL.as_posix()} debe ser un objeto; "
                                f"se recibió {type(cargado).__name__}"
                            )
                        else:
                            datos = cargado
                            res.bien(f"JSON: {JSON_REL.as_posix()} presente y con sintaxis válida")

            if texto_json is not None:
                errores_antes = res.errores
                _escanear_texto(JSON_REL.as_posix(), texto_json, res)
                if res.errores == errores_antes:
                    res.bien(f"secretos/rutas: {JSON_REL.as_posix()} sin hallazgos")

            if datos is not None:
                _revisar_claves_superiores(datos, res)
                _revisar_evidencia(root, datos, res)
                _revisar_place(root, datos, res)
                _revisar_economia(datos, res)
                _revisar_agentes(datos, res)
                _revisar_privacidad(datos, res)
                _revisar_codigo_en_hashes(root, datos, res)

    print()
    if res.errores:
        print(
            f"RESULTADO: {res.errores} errores, {res.avisos} avisos, "
            f"{res.ok} comprobaciones correctas — revisa los [ERROR] de arriba"
        )
        return 1
    print(f"RESULTADO: OK — {res.ok} comprobaciones correctas, {res.avisos} avisos, 0 errores")
    return 0


def _ejecutar() -> int:
    try:
        return main()
    except KeyboardInterrupt:
        print("\nInterrumpido por el usuario.", file=sys.stderr)
        return 130
    except Exception as exc:  # última red para no mostrar tracebacks al usuario
        print(f"[ERROR] fallo inesperado del validador: {type(exc).__name__}: {exc}", file=sys.stderr)
        print("RESULTADO: 1 errores, 0 avisos")
        return 1


if __name__ == "__main__":
    sys.exit(_ejecutar())
