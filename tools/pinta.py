#!/usr/bin/env python3
"""La pantalla de Rock'n Bolt dibujada desde la ROM: cada funcion transcribe la rutina del cartucho que se cita y escribe en una VRAM propia.
El emulador solo sirve para cotejar (tests/test_juego.py)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from formatos import B, W, casilla_xy  # noqa: E402

REGISTROS = (0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x00)                # 0x967F y 0x8726


def despliega(d, v, a):
    """0x8798 y 0xA04A: los datos de la ROM d, en v desde a. Devuelve donde acaban en v."""
    while B(d) & 0x3F:
        n = B(d) & 0x3F
        if B(d) & 0x80:
            a += n
            d += 1
        elif B(d) & 0x40:
            for i in range(n):
                v[a] = B(d + 1 + i)
                a += 1
            d += 1 + n
        else:
            v[a:a + n] = bytes([B(d + 1)]) * n
            a += n
            d += 2
    return a


def _ram():
    r = bytearray(0x10000)
    for o, a in ((0xA07F, 0xE400), (0x9482, 0xEA6A), (0x97D0, 0xECF4), (0x987F, 0xEDBE)):          # 0x852D
        despliega(o, r, a)
    return r


RAM = _ram()


def dir_vram(k):
    """0x8E5A: donde empiezan los dibujos de la casilla k."""
    b = 0
    if k >= 0x40:
        b, k = 0x0C, k - 0x40
    elif k >= 0x20:
        b, k = 0x06, k - 0x20
    a = W(0x9914 + 2 * k)
    return (a & 255) | ((a >> 8) + b & 255) << 8


class Pantalla:
    def __init__(self):
        self.v = bytearray(0x4000)

    def copia(self, a, o, n):
        """0xA630, desde la RAM desplegada."""
        for i in range(n):
            self.v[a + i & 0x3FFF] = RAM[o + i]

    def rellena(self, a, n, x):
        self.v[a:a + n] = bytes([x]) * n

    # ---------------------------------------------------------- 0x967F: la pantalla fija
    def fija(self):
        v = self.v
        for t in range(3):
            v[0x1800 + 256 * t:0x1900 + 256 * t] = bytes(range(256))         # 0x9737
        for i in range(10):                                                  # 0x96B9
            v[0x282 + 8 * i:0x28A + 8 * i] = bytes(B(0x8B5B + 5 * i + k) for k in range(5)) + bytes(3)
        self.copia(0x2D8, 0xED04, 16)
        for d in (0x9A79, 0x9AC2, 0x9B02, 0x9B4F):
            despliega(d + 2, v, W(d))
        self.copia(0x3F60, 0xED84, 8)
        self.copia(0x3F80, 0xECF4, 16)
        self.copia(0x3F00, 0xECF4, 8)
        v[0x1B00:0x1B50] = bytes(B(0x9780 + i) for i in range(80))           # los veinte sprites (0x8ED9)
        self.obrero(0, 1, 0xAF, 0x34)

    def obrero(self, sentido, paso, y, x):
        """0xAD4E y 0x86E4: los ocho sprites del obrero y su postura."""
        v, d = self.v, W(0xA462 + 10 * sentido + 3 * paso)
        self.copia(0x3868 + 256 * sentido, d, 8)
        self.copia(0x3878 + 256 * sentido, d + 8, 128)
        for i in range(8):
            v[0x1B30 + 4 * i:0x1B33 + 4 * i] = bytes((y, x, 32 * sentido + 4 * i))
            if i < 7:
                y, x = y + B(0xAD8E + i) & 255, x + B(0xAD87 + i) & 255

    def menu(self, cual):
        """0x8565, 0x93ED y 0x934B."""
        self.rellena(0x0A60, 0x58, 0)
        if cual == "PLAYERS":
            self.copia(0x0A60, 0xED4C, 0x30)
            self.copia(0x0A90, 0xED34, 0x10)
            self.copia(0x0AA0, 0xED7C, 8)
        else:
            self.copia(0x0A68, 0xED94, 0x20)
            self.copia(0x0A88, 0xED34, 0x18)
        if cual == "LEVEL":
            self.copia(0x0A68, 0xED14, 0x38)

    # ---------------------------------------------------------- piezas
    def bloques(self, d, rutina):
        for i in range(B(d)):
            e = d + 1 + 6 * i
            rutina(W(e), W(e + 2), B(e + 4), B(e + 5))

    def diagonal(self, hl, de, a, n):
        """0x8B9C. El dibujo sale de la ROM, o de E098: el mapa del piso, que en ese momento esta entero a FF."""
        for i in range(n):
            k = de + 0x100 * i - 8 * i
            self.v[k:k + 8] = bytes(B(hl + j) if hl < 0xC000 else 0xFF for j in range(8))
            self.rellena(0x2000 + k, 8, a)

    def cifra(self, a, n):
        """0x8B45."""
        self.v[a:a + 5] = bytes(B(0x8B5B + 5 * n + k) for k in range(5))

    def cifra_grande(self, casilla, n):
        """0x8AFD."""
        c = 0 if not casilla else 16 * casilla + 8
        o = 0xEA6A + 64 * n
        self.copia(0x1518 + c, o, 16)
        self.copia(0x1618 + c, o + 16, 16)
        self.copia(0x3FA0 + 32 * casilla, o + 32, 32)

    def raya(self, x, y, n):
        """0x9F9C: invierte n puntos."""
        for i in range(n):
            self.v[(y >> 3) * 256 + (y & 7) + ((x + i) >> 3) * 8] ^= 0x80 >> ((x + i) & 7)

    def diagonal_viga(self, a, f):
        """0xA508: los 16 puntos de una diagonal."""
        for i in range(8):
            b = 8 - i
            if b != f + 1:
                self.v[a + i & 0x3FFF] ^= B(0xA551 + i)
            self.v[a + 0xF8 + i & 0x3FFF] ^= B(0xA551 + i)

    # ---------------------------------------------------------- 0x90A1: un piso
    def piso(self, p, ultimo, nivel_bcd, vigas, sin_plano, ascensor):
        v = self.v
        self.bloques(0x99DA, lambda hl, de, a, _: self.rellena(hl, de, a))
        despliega(0x9B92, v, W(0x9B90))
        despliega(0x9CC2, v, W(0x9CC0))
        self.rellena(0x17B8, 8, 0)
        if not ascensor:
            self.rellena(0x3328, 0x28, 0x66)
            self.rellena(0x3428, 0x28, 0x66)
        self.cifra(0x15B0, nivel_bcd & 15)
        self.cifra(0x15A8, nivel_bcd >> 4)
        n = min(nivel_bcd, 10)
        c = (n & 0xFE) >> 1
        self.raya(0xB0 + c, 0xA8 - n, 2 * (n + 1) - c)                       # 0x9133
        if p == 0:                                                           # 0x8BFD
            self.bloques(0x9A3B, self.diagonal)
            for i in range(11):
                self.rellena(0x2800 + 256 * i, 16, 0x66)
            for i in range(7):
                self.rellena(0x2000 + 256 * i, 0x38 - 8 * i, 0)
        if p == ultimo:                                                      # 0x8C2D
            self.bloques(0x9A5A, self.diagonal)
            for i in range(13):
                self.rellena(0x21F0 + 256 * i, 16, 0x66)
            for i in range(8):
                self.rellena(0x30F8 + 0xF8 * i, 8 + 8 * i, 0)
        self.plano(p, ultimo, vigas, sin_plano)

    # ---------------------------------------------------------- 0x9E93: el plano
    def plano(self, p, ultimo, vigas, sin_plano):
        self.cifra(0x14A0, p + 1)
        if p == ultimo:
            for i in range(8):                                               # 0xA01D
                self.raya(0x9A - i, 0xAB + i, i + 1)
            self.raya(0x9A - 8, 0xAB + 8, 8)
        if p == 0:
            for i in range(9):
                self.raya(0x70, 0x9C + i, 9 - i)
        if not sin_plano:
            self.vigas_del_plano(vigas)

    def vigas_del_plano(self, vigas):
        """0x9EA5."""
        for de_pie, x in vigas:
            k, fin = x[7], x[0] & 1 and not x[0] & 2
            if de_pie:
                k += 10 * ((x[5] - 1) // 16) if fin else 0
                rayas, largo = {1: 2, 2: 5}.get(x[6], 8), 3
            else:
                k += x[5] // 24 if fin else 0
                rayas, largo = 2, 11 if x[6] >= 0x48 else 7 if x[6] >= 0x30 else 3
            px, py = self.en_el_plano(k)
            pas = x[5] if not de_pie and x[5] < 3 else 0
            if pas == 1:
                px, largo = 0x71, px - 0x71 + largo
            elif pas == 2:
                largo = 0x9A - px
            for _ in range(rayas):
                self.raya(px, py, largo)
                py += 1
                if pas == 1:
                    largo -= 1
                else:
                    px -= 1
                    if pas == 2:
                        largo += 1

    @staticmethod
    def en_el_plano(k):
        """0x9F72."""
        k = 0x0C if k == 0x0B else k
        y = 0x9D + 3 * (((dir_vram(k) >> 8) - 3 & 255) >> 1)
        return 0x71 + B(0x9956 + (k - 0x2B if k >= 0x2B else k)), y

    # ---------------------------------------------------------- 0xB8A9: las vigas
    def lista(self, d, a):
        """0xA61C."""
        n = B(d)
        d += 1
        for _ in range(n):
            a += B(d)
            k = B(d + 1)
            for i in range(k):
                self.v[a + i & 0x3FFF] = B(d + 2 + i)
            d += 2 + k

    def raya_de_pie(self, a, f, x):
        """0xA559."""
        v = self.v
        v[a] ^= B(0xA5D0 + f)
        v[a + 8] = v[a + 16] = x
        v[a + 24] ^= B(0xA5DA + f)

    def tapa(self, hl):
        """0x8E1F."""
        for d, n in ((1, 7), (9, 7), (0x100, 8), (0x108, 8)):
            self.v[hl + d:hl + d + n] = b"\xff" * n

    def tornillo(self, c, viga, bit, sin_plano):
        """0xAF89: el color de un agujero al montar el piso."""
        t = 0xB026
        if viga[0] & bit:
            bien = sin_plano or viga[0] & (0x40 if viga[0] & 1 else 0x20)
            t = 0xB01A if bien else 0xB01D
        for d, i in ((0, 0), (0xF9, 1), (0xFA, 2)):
            self.v[c + d] = B(t + i)

    def vigas(self, vigas, sin_plano=False):
        """vigas: [(de_pie, diez bytes)]."""
        for de_pie, x in vigas:
            (self.viga_de_pie if de_pie else self.viga_tumbada)(x, x[2] | x[3] << 8, x[6], x[0] & 2, sin_plano)

    def viga_tumbada(self, x, a, largo, fija, sin_plano):
        ini = a if fija or x[0] & 0x80 else a - 1
        for i in range(largo - 1 if fija else largo):
            self.diagonal_viga(ini + 1 + i, ini + i & 7)
        if 0 < x[5] < 3:                                                     # 0xB8E3: las pasarelas
            self.tapa(a + largo - 8 if x[5] == 2 else a if largo == 0x28 else a - 8)
        if fija:
            return
        d = W(0xA931 + 2 * (ini - 1 & 7))
        c = (a & 0xFFF8) + 0x200F
        self.lista(d, ini)
        self.tornillo(c, x, 8, sin_plano)
        if largo != 0x18:
            self.lista(d, ini + largo - 0x18)
            self.tornillo(c + largo - 0x18, x, 16, sin_plano)

    def viga_de_pie(self, x, a, largo, fija, sin_plano):
        k = a
        if not fija and not x[0] & 0x80:
            k -= 1
            if k & 7 == 7:
                k -= 0xF0
        ini = k
        for _ in range(16 * largo - 1):
            k += 1
            if not k & 7:
                k += 0xF0
            self.raya_de_pie(k, k & 7, 0xFF)
        if fija:
            return
        d = W(0xA892 + 2 * (ini & 7))
        c = (a & 0xFFF8) + 0x200F
        self.lista(d, ini)
        self.tornillo(c, x, 8, sin_plano)
        if largo > 1:
            self.lista(d, ini + 0x1F0 * (largo - 1))
            self.tornillo(c + 0x1F0 * (largo - 1), x, 16, sin_plano)

    # ---------------------------------------------------------- los tableros de arriba y de abajo
    def reloj(self, minutos, decenas, segundos):
        for c, n in enumerate((minutos, decenas, segundos)):
            self.cifra_grande(c, n)

    def vidas(self, n):
        """0x88D0."""
        self.cifra(0x1410, min(n - 1 & 255, 9) if n else 0)

    def cantidad(self, casilla, cifras):
        """0xB840: cifras BCD, las dos ultimas detras del punto; el dolar delante de la primera."""
        o, dolar = [], False
        for i, c in enumerate(cifras):
            if i == len(cifras) - 2:
                o.append(0x5C)
            if not dolar and (c or i == len(cifras) - 3):
                o.append(0x5B)
                dolar = True
            o.append(0x50 + c if dolar else 0x5A)
        self.v[casilla:casilla + len(o)] = bytes(o)

    def letrero(self, paso):
        """0x87F0: diez columnas de 17 lineas, desde la que toque."""
        for i in range(10):
            self.copia(0x1710 + 8 * i, 0xEDBE + paso + 17 * i, 8)
        for i in range(4):
            self.copia(0x3700 + 8 * i, 0xEE68 + paso, 8)
        self.v[0x1B0C] = 0xB8 + 9 - paso                                     # el arco iris, un sprite

    def jugador(self, n):
        """0xB88A."""
        self.cifra(0x00A2, 11)
        self.cifra(0x00B2, 12)
        self.cifra(0x00AA, n + 1)


def diez_bytes(v, punta=None):
    """0x91B4: los diez bytes de una viga de formatos.vigas(), parada al principio, con el plano que se diga."""
    k, rec = v["casilla"], v["recorrido"]
    p = v["punta"] if punta is None else punta
    a = dir_vram(k)
    c, f = casilla_xy(k)
    est = 0x62 if not rec else 0xA0
    if v["largo"] == 1:
        est |= 4
    r = rec * (16 if v["de_pie"] else 24) + (1 if v["de_pie"] and rec else 0)
    s = 16 * f if v["de_pie"] else 0x10 + 24 * c
    return bytes((est | (p or 0), 0, a & 255, a >> 8, r, r, v["largo"] * (1 if v["de_pie"] else 24), k, s & 255, s >> 8))


def a_la_punta(x, de_pie, fin):
    """Los mismos diez bytes con la viga parada en la otra punta."""
    x = bytearray(x)
    if fin and x[5]:
        a = x[2] | x[3] << 8
        if de_pie:
            a += 0x1F0 * ((x[5] - 1) // 16)
            x[0] = x[0] & 0x1F | 0x40
        else:
            a += x[5]
            x[0] = x[0] & 0x1F | 0x40
        x[2], x[3] = a & 255, a >> 8
    return bytes(x)
