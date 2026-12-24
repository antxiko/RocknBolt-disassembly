#!/usr/bin/env python3
"""Los sonidos del cartucho, sacados ejecutando su interprete (0xBA22, 0xB9E6, 0x81F4 y 0x833E) sesenta veces por segundo en el Z80 de
tools/z80run.py. Lo que manda al PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

NOMBRES = {1: "atornillar", 2: "desatornillar", 3: "llegada", 4: "fin_del_tiempo", 5: "fin_de_las_vueltas", 6: "premio_dinero", 7: "cobrar_segundos",
           8: "musica_1", 9: "musica_2", 10: "musica_3", 11: "musica_4", 13: "cambio_de_viga", 14: "paso", 15: "aviso", 16: "premio_cogido",
           17: "premio_vida", 18: "hundirse", 19: "volver_a_salir", 20: "vida_ganada", 21: "reloj_en_marcha"}
BUCLE = {8, 9, 10, 11, 18, 19}
PREPARA, PON, MUEVE, AL_PSG, ZONAS = 0xBA22, 0xB9E6, 0x81F4, 0x833E, (0xE020, 0xE078)


class Motor(Msx):
    def __init__(self):
        super().__init__(F.CARTUCHO, 0x8000)
        self.escr, self._reg = [], 0
        maq, escribe = self.maq, self.maq.escribe

        def sale(p, v):
            if p & 0xFF == 0xA0:
                self._reg = v & 15
            elif p & 0xFF == 0xA1:
                self.escr.append((self._reg, v))
            escribe(p, v)
        maq.escribe = sale
        self.llama(PREPARA)

    def pon(self, n):
        self.a = n
        self.llama(PON)

    def tic(self):
        self.escr = []
        self.llama(MUEVE)
        self.llama(AL_PSG)
        return self.escr

    def estado(self):
        return bytes(self.mem[ZONAS[0]:ZONAS[1]])

    def suena(self):
        return any(self.mem[0xE046 + 10 * i] != 0xFF for i in range(5))


def sonido(n, tope=6000):
    """(cuadros de escrituras al PSG, en que cuadro vuelve a empezar o None)."""
    m = Motor()
    m.pon(n)
    o, vistos = [], {}
    while m.suena() and len(o) < tope:
        e = m.estado()
        if e in vistos:
            return o, vistos[e]
        vistos[e] = len(o)
        o.append(m.tic())
    return o, None


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, nombre in NOMBRES.items():
        c, vuelta = sonido(n)
        assert not ps.sonido_mudo(c), n
        print("sonido %2d %-20s %5d cuadros, %5.1f s%s" % (n, nombre, len(c), len(c) / 60, "" if vuelta is None else "; repite desde el %d" % vuelta), flush=True)
        ps.a_mp3(ps.sintetiza(c + [[(8, 0), (9, 0), (10, 0)]] * 12, 60, {7: 0xB8}), os.path.join(carpeta, "sonido_%02d_%s.mp3" % (n, nombre)), 0)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
