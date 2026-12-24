#!/usr/bin/env python3
"""Con todas las vigas donde las quiere el plano, puede el obrero volver al ascensor? Se miran todas las combinaciones de plantas, de planos
sorteados y de piso del ascensor de los niveles con plano, con las reglas de paso del cartucho:

  de una viga tumbada se sale arriba y abajo por cualquier sitio, a la derecha solo si esta parada al final y a la izquierda solo si lo esta al
  principio (0xB1E2, 0xB218); de una de pie, a los lados por cualquier sitio, abajo solo al final y arriba solo al principio (0xB536, 0xB56E);
  las fijas valen en las dos puntas; en el ascensor solo se entra bajando desde las casillas 4D y 4E (0xB5BE).

El ultimo tornillo se pone encima de una viga de las que se mueven: basta con que desde alguna de ellas haya camino.
"""
import itertools
import os
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from formatos import PLANTAS, casilla_xy, casillas, nivel, plantas_de, vigas  # noqa: E402

XY = [casilla_xy(k) for k in range(95)]
VECINAS = [{j for j in (k - 1, k + 1, k - 10, k + 10) if 0 <= j < 95 and abs(XY[j][0] - XY[k][0]) + abs(XY[j][1] - XY[k][1]) == 1} for k in range(95)]
PUERTAS = dict(s1=(0x14, 0x15), s2=(0x4A,), b1=(0x0B, 0x0C), b2=(0x41,))          # pasarelas de subir y de bajar (0x9048)


def alcances(vs, puntas, puertas):
    """{de donde: a que puertas o al ascensor}, saliendo de cada pasarela y de cualquiera de las vigas que se mueven ("M")."""
    en, sale = {}, {}
    for i, (v, q) in enumerate(zip(vs, puntas)):
        cs = casillas(v, q or 0)
        sale[i] = (cs, v["fija"] or not q, v["fija"] or q == 1, 10 if v["de_pie"] else 1)
        for c in cs:
            en.setdefault(c, []).append(i)
    for n in puertas:
        sale[n] = (list(PUERTAS[n]), True, True, 1)
        for c in PUERTAS[n]:
            en.setdefault(c, []).append(n)

    def desde(ini):
        pila, visto, o = list(ini), set(ini), set()
        while pila:
            c, d = pila.pop()
            cs, al_ini, al_fin, k = sale[d]
            if d in puertas:
                o.add(d)
            f = [(e, d) for e in (c - k, c + k) if e in cs]
            v = [c - 11 + k, c + 11 - k] + ([c - k] if al_ini and c == cs[0] else []) + ([c + k] if al_fin and c == cs[-1] else [])
            for e in v:
                if e == c + 10 and e in (0x57, 0x58):
                    o.add("asc")
                if 0 <= e < 95 and e in VECINAS[c]:
                    f += [(e, x) for x in en.get(e, ()) if x != d]
            for a in f:
                if a not in visto:
                    visto.add(a)
                    pila.append(a)
        return frozenset(o)
    r = {n: desde([(c, n) for c in PUERTAS[n]]) for n in puertas}
    r["M"] = desde([(c, i) for i, v in enumerate(vs) if not v["fija"] for c in sale[i][0]])
    return tuple(sorted(r.items()))


def clases(a, g, p, pisos):
    """Los planos de una planta, juntados por lo que se puede hacer en ellos: {alcances: probabilidad}."""
    vs = vigas(a, g)
    libres = [i for i, v in enumerate(vs) if v["punta"] is None and not v["fija"]]
    puertas = (["s1", "s2"] if p < pisos - 1 else []) + (["b1", "b2"] if p else [])
    o = {}
    for t in itertools.product((0, 1), repeat=len(libres)):
        pu = [v["punta"] for v in vs]
        for i, x in zip(libres, t):
            pu[i] = x
        k = alcances(vs, pu, puertas)
        o[k] = o.get(k, 0) + Fraction(1, 2 ** len(libres))
    return o


def hay_camino(pisos, asc):
    d = [dict(k) for k in pisos]
    pila, visto = [(p, "M") for p in range(len(d))], set()
    while pila:
        p, q = pila.pop()
        if (p, q) in visto:
            continue
        visto.add((p, q))
        for r in d[p][q]:
            if r == "asc":
                if p == asc:
                    return True
            else:
                pila.append((p + 1, "b" + r[1]) if r[0] == "s" else (p - 1, "s" + r[1]))
    return False


def repaso(n):
    """(probabilidad de que el plano del nivel n no tenga salida, cuantas combinaciones de plantas, ejemplos)."""
    pisos, _, g = nivel(n)
    por_piso = [[(a, clases(a, g, p, pisos)) for a in plantas_de(n, p)] for p in range(pisos)]
    asc = {1: (0,), 2: (0, 1), 3: (0, 2)}[pisos]                            # 0x8F50: azar AND ultimo piso
    mal, ej, veces = Fraction(0), set(), 0
    for combo in itertools.product(*por_piso):
        veces += 1
        w = Fraction(1, len(asc))
        for x in por_piso:
            w /= len(x)
        for ks in itertools.product(*(c.items() for _, c in combo)):
            pr = w
            for _, x in ks:
                pr *= x
            for q in asc:
                if not hay_camino([k for k, _ in ks], q):
                    mal += pr
                    ej.add((tuple(PLANTAS.index(a) + 1 for a, _ in combo), q + 1))
    return mal, veces, sorted(ej)


if __name__ == "__main__":
    for n in range(1, 25):
        if not nivel(n)[1]:
            m, v, e = repaso(n)
            print("nivel %2d: %d pisos, %3d combinaciones de plantas, sin salida %s = %.4f %s" % (n, nivel(n)[0], v, m, m, e[:6]), flush=True)
