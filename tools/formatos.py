#!/usr/bin/env python3
"""Los formatos de Rock'n Bolt, leidos de la ROM."""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(os.path.dirname(AQUI), "rocknbolt.rom"), "rb") as _f:
    CARTUCHO = _f.read()[:0x4000]
ROM = b"\xff" * 0x4000 + CARTUCHO                                      # lo que ve la ranura 1 desde 0x4000


def B(d):
    return CARTUCHO[d - 0x8000]


def W(d):
    return CARTUCHO[d - 0x8000] | CARTUCHO[d - 0x7FFF] << 8


# ------------------------------------------------------------------ los niveles
def nivel(n):
    """0x9299: (pisos, sin_plano, grupo) del nivel n (1...). El grupo es 0, 1 o 2: que cantidad de vigas y que bit del plano."""
    g = 0 if n < 9 else 1 if n < 17 else 2
    b = B((0x92CE if g == 0 else 0x92D6) + (n - 1 & 7))
    return (b & 15) + 1, bool(b & 0x80), g


def plantas_de(n, piso):
    """0x8939: las plantas entre las que se sortea ese piso (0 el primero)."""
    pisos, _, g = nivel(n)
    if pisos == 1:
        return [W(0xAD07 + 2 * (n - 1))]
    if piso == 0:
        t, k = 0xAD1F, 4 if g == 0 else 8
    elif piso == pisos - 1:
        t, k = 0xAD0F, 4 if g == 0 else 8
    else:
        t, k = 0xAD2F, 4
    return [W(t + 2 * i) for i in range(k)]


PLANTAS = sorted({W(a) for a in range(0xAD07, 0xAD37, 2)})


def vigas(planta, grupo):
    """0x9273 y 0x91B4: las vigas de una planta. Cada una: de_pie, casilla, largo y recorrido en casillas, y la punta que quiere el plano
    (0 principio, 1 final, None si se sortea; en las fijas, tambien None)."""
    o, a = [], planta
    for de_pie in (False, True):
        cuantas, total = B(a + grupo), B(a + 2)
        for i in range(cuantas):
            x, y = B(a + 3 + 2 * i), B(a + 4 + 2 * i)
            rec = y & 7
            o.append(dict(de_pie=de_pie, casilla=x & 0x7F, largo=y >> 3 & 3, recorrido=rec, fija=rec == 0,
                          punta=(None if y & (0x80, 0x40, 0x20)[grupo] else x >> 7) if rec else None))
        a += 3 + 2 * total
    return o


def casilla_xy(k):
    """0x8E8F: (columna, fila) de la casilla k."""
    b = B(0x9981 + k)
    return b & 15, b >> 4


def casillas(v, punta=0):
    """Las casillas que pisa la viga parada en esa punta."""
    p = 10 if v["de_pie"] else 1
    return [v["casilla"] + p * (i + (v["recorrido"] if punta else 0)) for i in range(v["largo"])]
