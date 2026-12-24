#!/usr/bin/env python3
"""Coteja lo que dibuja tools/pinta.py con la VRAM del cartucho: cada piso que se monta en la partida guardada, entero (dibujos, colores, tabla
de nombres con el dinero, y los sprites del obrero).

Uso: coteja.py [partida.json]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida  # noqa: E402
import pinta  # noqa: E402

AQUI = os.path.dirname(os.path.abspath(__file__))


def de_la_rom(m):
    """La pantalla que toca segun las variables del juego, dibujada desde la ROM."""
    r = m.mem
    vs = [(pie, bytes(r[b + 1 + 10 * i:b + 11 + 10 * i])) for pie, b, mas in ((False, 0xE17B, r[0xE111]), (True, 0xE208, 0)) for i in range(r[b] + mas)]
    p = pinta.Pantalla()
    p.fija()
    p.rellena(0x0A60, 0x58, 0)                                             # 0x9392: los menus ya se han borrado
    p.piso(r[0xE13A], r[0xE13B], r[0xE090], vs, bool(r[0xE139]), r[0xE13A] == r[0xE14A])
    p.vigas(vs, bool(r[0xE139]))
    p.reloj(r[0xE082], r[0xE081], r[0xE080])
    p.vidas(r[0xE092])
    p.letrero((r[0xE095] - 1) % 10)
    if r[0xE088]:
        bcd = [x for b in r[0xE08A:0xE08E] for x in (b >> 4, b & 15)]
        p.cantidad(0x1809, bcd)
        p.cantidad(0x1818, [x for b in r[0xE08E:0xE090] for x in (b >> 4, b & 15)])
    if r[0xE084]:
        p.jugador(r[0xE083])
    return p


def compara(m):
    """Las direcciones de la VRAM distintas: dibujos y colores enteros y la tabla de nombres. Al cambiar de piso quedan dibujos de las esquinas
    del anterior en lineas de tinta y papel iguales: no se ven y no cuentan."""
    p = de_la_rom(m)
    v = m.vram
    return [a for a in range(0x3800) if p.v[a] != v[a] and not 0x1B00 <= a < 0x2000 and not (a < 0x1800 and v[a + 0x2000] >> 4 == v[a + 0x2000] & 15)]


def montajes(ruta):
    """[(nivel, piso, bytes distintos)] de cada piso montado en la partida."""
    o, u = [], [None]

    def cada(m, n):
        k = (m.mem[0xE091], m.mem[0xE13A])
        if u[0] is not None and k != u[0]:
            o.append((*k, compara(m)))
        u[0] = k
    partida.corre(ruta, cada)
    return o


if __name__ == "__main__":
    for x in montajes(sys.argv[1] if len(sys.argv) > 1 else os.path.join(AQUI, "partida.json")):
        print(x[0], x[1], len(x[2]), [hex(a) for a in x[2][:12]])
