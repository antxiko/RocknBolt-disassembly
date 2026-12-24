#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado en nuestra maquina (tools/maquina.py) y jugado con las teclas. Unos son trozos de las partidas guardadas
(tools/partida.json y tools/premios.json); los demas se juegan aqui. Solo premio_de_vida cambia la memoria del juego, y dice
cual.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina  # noqa: E402
import partida as P  # noqa: E402
import vdp  # noqa: E402
from jugador import ANDA, BOTON, PALANCA, PASO, Jugador  # noqa: E402

AQUI = os.path.dirname(os.path.abspath(__file__))
BASE, PREMIOS = os.path.join(AQUI, "partida.json"), os.path.join(AQUI, "premios.json")
NADA, ARRIBA, ABAJO, IZQUIERDA, DERECHA = PALANCA
BOT = 0xFF & ~BOTON


class Camara:
    """Una imagen cada `cada` cuadros del juego, con lo que ha durado de verdad."""

    def __init__(self, cada=2, recorte=None, rapido=1):
        self.g, self.cada, self.recorte, self.rapido = vdp.Gif(), cada, recorte, rapido
        self.n, self.ult = 0, None

    def __call__(self, m):
        if self.n % self.cada == 0:
            self.pon(m)
        self.n += 1

    def pon(self, m):
        if self.ult:
            self.g.pon(self.ult[0], max(1, (m.cuadro - self.ult[1])) / self.rapido)
        im = maquina.imagen(m.indices())
        self.ult = (im.crop(self.recorte) if self.recorte else im, m.cuadro)

    def guarda(self, carpeta, nombre, final=40):
        self.g.pon(self.ult[0], final)
        r = os.path.join(carpeta, nombre + ".gif")
        self.g.guarda(r)
        print("%-26s %5d imagenes, %6.1f s, %5d KB" % (nombre, len(self.g), sum(self.g.durs) / 1000, os.path.getsize(r) // 1024), flush=True)


class Juego(P.Real):
    """La maquina con camara opcional."""

    def __init__(self, *menus):
        super().__init__()
        self.cam = None
        for t in menus:
            self.menu(t)
        self.j = Jugador(self.m)

    def tecla(self, fila8, n=1):
        self.m.teclas[8] = fila8
        for _ in range(n):
            self.m.d.corre_tics(1)
            if self.cam:
                self.cam(self.m)

    def hasta(self, que, fila8=NADA, tope=4000):
        n = 0
        while not que(self.m):
            self.tecla(fila8)
            n += 1
            assert n < tope, "no llega"
        return n

    def busca(self, bien, **k):
        """Busca en una copia y lo juega en la de verdad."""
        real = self.m.guarda()
        self.j.rapido.value = 1
        s = self.j.busca(bien, **k)
        self.j.rapido.value = 0
        self.m.recupera(real)
        assert s, "sin camino"
        for i in s[0][0]:
            self.tecla(PALANCA[i], PASO)

    def boton(self):
        self.tecla(BOT, PASO)
        self.hasta(lambda m: m.w(0xE178) == ANDA)


def trozo(ruta, a, b, **k):
    """Los cuadros a..b de una partida guardada."""
    cam = Camara(**k)

    def cada(m, n):
        if n >= a:
            cam(m)
        return n < b
    P.corre(ruta, cada)
    return cam


def letrero(d):
    g = Juego()
    g.m.hasta(0x87F0)
    g.hasta(lambda m: m.mem[0xE095] == 0)
    g.hasta(lambda m: m.mem[0xE095] == 1)
    c = g.cam = Camara(1, (0, 180, 192, 192))
    g.hasta(lambda m: m.mem[0xE095] == 0)
    g.hasta(lambda m: m.mem[0xE095] == 1)
    c.guarda(d, "letrero", 1)


def menus(d):
    g = Juego()
    c = g.cam = Camara(2)
    g.tecla(NADA, 60)
    for t in ("f1", "f2", "f1"):
        f, b = maquina.TECLAS[t]
        g.m.teclas[f] &= ~(1 << b) & 0xFF
        g.tecla(NADA, 6)
        g.m.teclas[f] = 0xFF
        g.tecla(NADA, 70 if t != "f1" or g.m.mem[0xE138] & 2 else 1)
    g.hasta(lambda m: m.w(0xE178) == P.ESPERA)
    g.tecla(NADA, 40)
    c.guarda(d, "menus_y_llegada")


def empieza(*menus):
    g = Juego(*menus)
    g.hasta(lambda m: m.w(0xE178) == P.ESPERA)
    return g


def mal_atornillada(d):
    """El nivel 2 de la partida guardada, dejandola al empezarlo."""
    g = Juego()
    niv = [None]

    def cada(m, n):
        if m.mem[0xE091] == 2 and m.w(0xE178) == P.ESPERA:
            niv[0] = n
            return False
    m = P.corre(BASE, cada)
    g.m, g.j = m, Jugador(m)
    j, r = g.j, m.mem

    def otra():
        a, e = j.viga()
        return j.libre() and not e & 0x1A and e & 0x60 and r[0xE17A] & 0x18 and 0xE17C <= a < 0xE26D and not e & (0x40 if e & 1 else 0x20)
    c = g.cam = Camara(2)
    g.tecla(NADA, 30)
    g.busca(otra)
    a, agujero = j.viga()[0], r[0xE17A] & 0x18
    g.boton()
    g.busca(lambda: j.libre() and j.viga()[0] != a and r[0xE17A] & 2)
    g.tecla(NADA, 60)
    g.busca(lambda: j.libre() and j.viga()[0] == a and r[0xE17A] & agujero)
    g.boton()
    g.busca(lambda: j.libre() and j.viga()[0] != a and r[0xE17A] & 2)
    g.tecla(NADA, 40)
    c.guarda(d, "mal_atornillada")


def se_acaba_el_tiempo(d):
    g = empieza("f1", "f3", "f1")
    g.hasta(lambda m: m.w(0xE178) == ANDA, ARRIBA)
    r = g.m.mem
    g.hasta(lambda m: (r[0xE082], r[0xE081], r[0xE080]) == (0, 0, 2), tope=9000)
    c = g.cam = Camara(2)
    g.hasta(lambda m: r[0xE112] == 37)
    g.hasta(lambda m: r[0xE112] == 0 and m.w(0xE15F) == 0x89EC)
    g.tecla(NADA, 60)
    c.guarda(d, "se_acaba_el_tiempo")


def fin_de_la_partida(d):
    """Dos jugadores sin tocar mas que lo justo para que corra el tiempo; se graba desde la ultima vida."""
    g = Juego("f2", "f3", "f1")
    r = g.m.mem
    g.hasta(lambda m: m.w(0xE178) == P.ESPERA)
    n = 0
    while not r[0xE30A]:
        g.tecla(DERECHA if m_espera(g.m) else NADA, 1)
        n += 1
        if r[0xE092] == 1 and r[0xE018] == 0 and (r[0xE082], r[0xE081], r[0xE080]) == (0, 0, 1) and not g.cam:
            g.cam = Camara(3)
        assert n < 60000
    c = g.cam
    g.tecla(NADA, 700)
    c.guarda(d, "fin_de_la_partida")


def m_espera(m):
    return m.w(0xE178) == P.ESPERA


def por_el_hueco(d):
    """Con el edificio a medias, a la casilla del ascensor: cae por el hueco hasta el techo y vuelve a subir."""
    g = empieza("f1", "f2", "f1")
    g.busca(lambda: g.m.mem[0xE10A] == 0x2E and g.j.libre())
    c = g.cam = Camara(2)
    g.busca(lambda: g.m.w(0xE178) == 0xB666, capas=600, quietas=400)
    g.hasta(lambda m: m.w(0xE178) != 0xB666)
    g.hasta(lambda m: m.w(0xE178) == ANDA and m.mem[0xE166] & 0x80)
    g.tecla(NADA, 40)
    c.guarda(d, "por_el_hueco_del_ascensor")


def sucesos(ruta):
    """[(cuadro, que, antes, ahora)] de una partida guardada."""
    o, u = [], {}

    def cada(m, n):
        r = m.mem
        q = dict(nivel=r[0xE091], piso=r[0xE13A], vidas=r[0xE092], premios=r[0xE093], puesto=r[0xE170] & 1, a_la_vista=m.w(0xE173) == 0xB6ED,
                 edificio=r[0xE137] & 2, se_va=m.w(0xE169) == 0x8D97, espera=m.w(0xE178) == P.ESPERA, gira=m.w(0xE178) == 0xB604)
        for k, v in q.items():
            if k in u and u[k] != v:
                o.append((n, k, u[k], v))
        u.update(q)
    P.corre(ruta, cada)
    return o


_suc = {}


def cuando(ruta, que, ahora, desde=0, nivel=None):
    """El primer cuadro, despues de `desde`, en que `que` pasa a valer `ahora`."""
    if ruta not in _suc:
        _suc[ruta] = sucesos(ruta)
    niv = 1
    for n, k, _, v in _suc[ruta]:
        if k == "nivel":
            niv = v
        if n >= desde and k == que and v == ahora and nivel in (None, niv):
            return n
    raise AssertionError((que, ahora, desde))


def atornillar(d):
    n = cuando(BASE, "gira", True)
    trozo(BASE, n - 90, n + 110).guarda(d, "atornillar")


def cambio_de_piso(d):
    n = cuando(BASE, "nivel", 5)
    n = cuando(BASE, "piso", 1, cuando(BASE, "espera", False, n))
    trozo(BASE, n - 80, n + 110).guarda(d, "cambio_de_piso")


def edificio_acabado(d):
    n = cuando(BASE, "edificio", 2, nivel=2)
    f = cuando(BASE, "nivel", 3)
    trozo(BASE, n - 60, f - 1).guarda(d, "edificio_acabado")


def premio(d):
    n = cuando(PREMIOS, "premios", 3)
    trozo(PREMIOS, n - 240, n + 100).guarda(d, "premio_de_dinero")


def premio_de_vida(d):
    """El quinto premio es verde. Para no jugar cuatro antes, se pone a cero E093 (los que faltan) en la misma partida del premio amarillo."""
    n = cuando(PREMIOS, "premios", 3)
    cam = Camara()

    def cada(m, k):
        if k == n - 400:
            m.mem[0xE093] = 0
        if k >= n - 240:
            cam(m)
        return k < n + 100
    m = P.corre(PREMIOS, cada)
    assert (m.mem[0xE092], m.mem[0xE093]) == (4, 4)
    cam.guarda(d, "premio_de_vida")


def nivel_1_entero(d):
    trozo(BASE, 60, cuando(BASE, "nivel", 2) - 1, cada=4).guarda(d, "nivel_1_entero")


def partida_acelerada(d):
    trozo(BASE, 0, 10 ** 9, cada=48, rapido=16).guarda(d, "partida_entera_acelerada")


def vigas(d):
    """El tercer grupo de niveles: trece vigas en marcha."""
    g = empieza("f1", "f2", "f3")
    c = g.cam = Camara(2, (0, 0, 256, 152))
    g.tecla(NADA, 572)
    c.guarda(d, "vigas_en_marcha", 1)


ESCENAS = [letrero, menus, mal_atornillada, se_acaba_el_tiempo, fin_de_la_partida, por_el_hueco, atornillar, cambio_de_piso, edificio_acabado, premio,
           premio_de_vida, nivel_1_entero, partida_acelerada, vigas]


def main(d, *pide):
    os.makedirs(d, exist_ok=True)
    for f in ESCENAS:
        if not pide or f.__name__ in pide:
            f(d)


if __name__ == "__main__":
    main(*(sys.argv[1:] or ["work/web"]))
