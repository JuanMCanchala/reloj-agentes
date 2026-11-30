#!/usr/bin/env python3
"""Genera el ícono de 1024×1024 (el bichito naranja sobre negro) sin dependencias.

Uso: python3 -I scripts/icono.py Agentes/Assets.xcassets/AppIcon.appiconset/icono.png
"""
import struct
import sys
import zlib

DIBUJO = [
    "X..........X",
    "XX..XXXX..XX",
    ".XXXXXXXXXX.",
    "..XoXXXXoX..",
    "..XXXXXXXX..",
    ".XXXXXXXXXX.",
    ".X.X....X.X.",
]
LADO = 1024
PX = 64  # 12 columnas × 64 = 768
FONDO = (0, 0, 0)
NARANJA = (232, 117, 77)
OJO = (0, 0, 0)


def color(x: int, y: int):
    ox = (LADO - PX * len(DIBUJO[0])) // 2
    oy = (LADO - PX * len(DIBUJO)) // 2
    c, f = (x - ox) // PX, (y - oy) // PX
    if x < ox or y < oy or f >= len(DIBUJO) or c >= len(DIBUJO[0]):
        return FONDO
    ch = DIBUJO[f][c]
    return NARANJA if ch == "X" else OJO if ch == "o" else FONDO


def png(ruta: str) -> None:
    filas = b"".join(b"\x00" + bytes(v for x in range(LADO) for v in color(x, y)) for y in range(LADO))

    def bloque(tipo: bytes, datos: bytes) -> bytes:
        return struct.pack(">I", len(datos)) + tipo + datos + struct.pack(">I", zlib.crc32(tipo + datos) & 0xFFFFFFFF)

    cabecera = struct.pack(">IIBBBBB", LADO, LADO, 8, 2, 0, 0, 0)
    with open(ruta, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + bloque(b"IHDR", cabecera) + bloque(b"IDAT", zlib.compress(filas, 9)) + bloque(b"IEND", b""))


if __name__ == "__main__":
    png(sys.argv[1])
