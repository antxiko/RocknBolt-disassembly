#!/usr/bin/env python3
"""Una partida jugada solo con el teclado, desde el encendido. Cada edificio se busca en copias de la maquina (tools/jugador.py) y se juega en la
de verdad; lo que se guarda es la lista de teclas, y `corre()` la repite sin buscar nada. Si un edificio no
sale, se vuelve al principio del nivel de antes y se juega de otra manera, para que el azar de otro: en la lista solo queda lo bueno.

    partida.py f1,f2,f1 24 tools/partida.json      las teclas de los menus, hasta que nivel y donde
"""
import ctypes
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jugador  # noqa: E402
from jugador import BOTON, LISTO, PALANCA, PASO, Jugador  # noqa: E402
from maquina import Maquina  # noqa: E402

ESPERA = 0xB169
AQUI = os.path.dirname(os.path.abspath(__file__))


class Real:
    """La maquina de verdad y el cuaderno de teclas: [fila 8, cuadros del juego]; las del menu, [nombre]."""
    def __init__(self):
        self.m = Maquina()
        self.log = []
        self.m.enciende()
        self.m.cuadros(120)

    def menu(self, tecla):
        self.log.append([tecla])
        self.m.toca(tecla)
        self.m.cuadros(20)

    def tecla(self, fila8, n):
        if self.log and len(self.log[-1]) == 2 and self.log[-1][0] == fila8:
            self.log[-1][1] += n
        else:
            self.log.append([fila8, n])
        self.m.teclas[8] = fila8
        for _ in range(n):
            self.m.d.corre_tics(1)


def juega(menus, hasta, ruta, cuenta=print, premios=False):
    q = Real()
    m, r = q.m, q.m.mem
    for t in menus:
        q.menu(t)
    j = Jugador(m)
    fichas = []
    if os.path.exists(ruta):                                              # sigue donde se quedo
        with open(ruta, encoding="utf-8") as f:
            v = json.load(f)
        assert v["menus"] == menus
        for x in v["teclas"]:
            q.tecla(*x)
        fichas = v["niveles"]

    def espera(que, tope=3000):
        n = 0
        while not que():
            q.tecla(0xFF, 1)
            n += 1
            assert n < tope, "no llega"
    espera(lambda: m.w(0xE178) == ESPERA)
    puntos, seguidos = [], 0                                              # el principio de cada nivel, para volver si toca un edificio que no sale
    while r[0xE091] <= hasta:
        niv = r[0xE091]
        puntos.append((m.guarda(), [list(x) for x in q.log], list(fichas)))
        antes = dict(nivel=niv, pisos=r[0xE13B] + 1, plano=not r[0xE139], tiempo=bytes(r[0xE080:0xE083]).hex(), vidas=r[0xE092], tic=sum(x[1] for x in q.log if len(x) == 2))
        cuenta("NIVEL", antes)
        for intento in range(6):
            real = m.guarda()
            j.rapido.value = 1
            pasos = j.por_pisos(tope=30, cuenta=(lambda *a: cuenta('   ', *a)) if os.environ.get('DETALLE') else lambda *a: None)
            j.rapido.value = 0
            m.recupera(real)
            if not pasos:
                cuenta("  sin solucion desde aqui")
                break
            for c, b in pasos:
                for i in c:
                    q.tecla(PALANCA[i], PASO)
                if b:
                    antes_f = j.fijas()
                    q.tecla(0xFF & ~BOTON, PASO)
                    espera(lambda: m.w(0xE178) == 0xAD37 or m.w(0xE169) == LISTO)
                    # en la busqueda se cuenta de PASO en PASO
                    if sum(1 for x in j.fijas() if x) <= sum(1 for x in antes_f if x):
                        cuenta("  no ha entrado el tornillo")
                        break
                    q.tecla(0xFF, resto(q))
                    if premios and r[0xE170] & 1 and r[0xE128] == r[0xE13A] and coge(q, j, cuenta):
                        cuenta("  premio cogido; faltan para la vida", r[0xE093], "vidas", r[0xE092])
                        break
                if m.w(0xE169) == LISTO:
                    break
            if m.w(0xE169) == LISTO:
                break
            cuenta("  se ha torcido: se busca otra vez")
        if m.w(0xE169) != LISTO:
            # se vuelve a jugar el nivel de antes de otra manera: el azar dara otro edificio
            seguidos += 1
            atras = min(len(puntos), 2 + seguidos // 4)
            real, log, fichas = puntos[-atras]
            del puntos[-atras:]
            m.recupera(real)
            q.log = log
            fichas = list(fichas)
            jugador.SEMILLA += 7
            q.tecla(0xFF, 5 + jugador.SEMILLA % 40)
            cuenta("  vuelta al nivel", r[0xE091], "semilla", jugador.SEMILLA)
            continue
        seguidos = 0
        antes["sobra"] = bytes(r[0xE080:0xE083]).hex()
        espera(lambda: r[0xE091] != niv and m.w(0xE178) == ESPERA)
        antes["dinero"] = bytes(r[0xE08A:0xE08E]).hex()
        fichas.append(antes)
        cuenta("  hecho", antes)
        with open(ruta, "w", encoding="utf-8", newline="\n") as f:
            json.dump(dict(menus=menus, teclas=[x for x in q.log if len(x) == 2], niveles=fichas), f)
    return fichas


def coge(q, j, cuenta):
    """Con un tornillo de premio pendiente: alejarse, volver cuando parpadea y pisarlo."""
    m, r = q.m, q.m.mem
    real, antes = m.guarda(), (r[0xE093], r[0xE092])
    j.rapido.value = 1
    s = j.busca(lambda: (r[0xE093], r[0xE092]) != antes and j.libre(), capas=260, quietas=260)
    j.rapido.value = 0
    m.recupera(real)
    if not s:
        return False
    for i in s[0][0]:
        q.tecla(PALANCA[i], PASO)
    return (r[0xE093], r[0xE092]) != antes


def resto(q):
    """Cuadros que faltan para que la pulsacion mida un multiplo de PASO, como en la busqueda."""
    n = 0
    for x in reversed(q.log):
        if x[0] == 0xFF & ~BOTON:
            n += x[1]
            break
        n += x[1]
    return -n % PASO


def corre(ruta, cada=None):
    """Repite la partida guardada. Llama a cada(m) detras de cada cuadro del juego. Devuelve la maquina."""
    with open(ruta, encoding="utf-8") as f:
        p = json.load(f)
    q = Real()
    for t in p["menus"]:
        q.menu(t)
    n = 0
    for fila8, k in p["teclas"]:
        q.m.teclas[8] = fila8
        for _ in range(k):
            q.m.d.corre_tics(1)
            n += 1
            if cada and cada(q.m, n) is False:
                return q.m
    return q.m


if __name__ == "__main__":
    with open(os.path.join(os.path.dirname(AQUI), "work", os.path.basename(sys.argv[3]) + ".pid"), "w", encoding="utf-8") as g:
        g.write(str(os.getpid()))
    ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x8000)   # de fondo, Windows le da una quinta parte del procesador
    print(juega([t.lower() for t in sys.argv[1].split(",")], int(sys.argv[2]), sys.argv[3], cuenta=lambda *a: print(*a, flush=True), premios="premios" in sys.argv)[-1:])
