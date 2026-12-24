#!/usr/bin/env python3
"""Un jugador automatico: busca, en copias de la maquina, que hacer con los cursores y el espacio para dejar cada viga atornillada donde
dice el plano y volver al ascensor. Las reglas salen del listado: una viga solo se atornilla parada en una punta (0xAE77) y con el obrero encima
de un agujero (0xAE7D); lo que pisa esta en E17A. No toca la memoria: solo la lee.

La busqueda va por capas de PASO cuadros: de cada sitio distinto en el que puede estar el obrero se prueban las cuatro direcciones y quedarse quieto.
"""
import ctypes as ct
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from maquina import Maquina  # noqa: E402

PASO = 8
# las rutinas que solo pintan o suenan: el buscador se las salta
ATAJOS = (0xA66D, 0xA6F9, 0xA781, 0xA81C, 0x81F4, 0x833E, 0x86E4, 0xB8A9, 0x9E93, 0x9EA5, 0x8BFD, 0x8C2D, 0xA04A, 0x886C, 0x85CC, 0x8AD3,
          0x88D0, 0xB802, 0xB7EC, 0x8BE3, 0x8042, 0xB009, 0x87F0, 0xAD4E)
SEMILLA = int(os.environ.get("SEMILLA", "0"))
BOTON = 0x01
PALANCA = (0xFF, 0xDF, 0xBF, 0xEF, 0x7F)                               # fila 8 del teclado: nada, arriba, abajo, izquierda, derecha
XY = [F.casilla_xy(k) for k in range(95)]
VECINAS = [[j for j in (k - 1, k + 1, k - 10, k + 10) if 0 <= j < 95 and abs(XY[j][0] - XY[k][0]) + abs(XY[j][1] - XY[k][1]) == 1] for k in range(95)]
ANDA, GIRA, LISTO = 0xAD37, 0xB604, 0x898C


class Jugador:
    def __init__(self, m):
        self.m, self.r = m, m.mem
        self.rapido = ct.c_int.in_dll(m.d, "rapido")
        a = (ct.c_uint8 * 65536).in_dll(m.d, "atajo")
        for d in ATAJOS:
            a[d] = 1
        self.n = m.d.estado_corto(None, 1)

    # ---- lo que se lee
    def viga(self):
        """(direccion, estado) de la viga que pisa el obrero."""
        a = self.m.w(0xE117)
        return a, self.r[a]

    def fijas(self):
        r = self.r
        return tuple(r[b + 1 + 10 * i] & 0x18 for b in (0xE17B, 0xE208) for i in range(r[b]))

    def acabado(self):
        return self.m.w(0xE169) == LISTO

    def libre(self):
        return self.m.w(0xE178) == ANDA and not self.r[0xE137] & 0x80 and self.r[0xE175] & 0x21 == 1

    def puede(self):
        """El boton pondria un tornillo que vale."""
        if not self.libre():
            return False
        a, e = self.viga()
        if e & 0x1A or not e & 0x60 or not self.r[0xE17A] & 0x18 or a >= 0xE26D and a < 0xE270:
            return False
        return bool(self.r[0xE139] or e & (0x40 if e & 1 else 0x20))

    def clave(self):
        r = self.r
        a, _ = self.viga()
        dx = self.m.w(0xE0FB)
        dy = self.m.w(0xE0FD)
        if 0xE17C <= a < 0xE270:
            v = r[a + 8] | r[a + 9] << 8
            if a < 0xE208:
                dx -= v
            else:
                dy -= v
        return r[0xE13A], a, dx // 4, dy // 4, r[0xE175] & 0x20, r[0xE137] & 0xC0, r[0xE166] & 0x88

    # ---- buscar
    def foto(self):
        b = (ct.c_uint8 * self.n)()
        self.m.d.estado_corto(b, 1)
        return b

    def vuelve(self, e):
        self.m.d.estado_corto(e, 0)

    def anda(self, i, n=PASO):
        self.m.teclas[8] = PALANCA[i]
        self.m.d.corre_tics(n)

    def pulsa(self):
        """El boton, y a esperar a que acabe de dar vueltas. Devuelve los cuadros."""
        self.m.teclas[8] = 0xFF & ~BOTON
        self.m.d.corre_tics(PASO)
        self.m.teclas[8] = 0xFF
        n = PASO
        while self.m.w(0xE178) != ANDA and n < 400:
            self.m.d.corre_tics(PASO)
            n += PASO
        return n

    def busca(self, bien, capas=400, ancho=600, cuantos=1, distinto=None, quietas=75, filtro=None, margen=None):
        """Capas de PASO cuadros desde el estado actual: [(lista de palancas, estado, que)]. Se para `margen` capas despues del primero, o si en `quietas` capas no se pisa
        ninguna viga nueva."""
        d = self.m.d
        capa = [((), self.foto())]
        sal, vistos, sitios, sin = [], set(), set(), 0
        self.vistos = vistos
        for _ in range(capas):
            nueva, hay = {}, False
            for cam, e in capa:
                for i, p in enumerate(PALANCA):
                    s = (ct.c_uint8 * self.n)()
                    d.paso(e, s, p, PASO)
                    if self.r[0xE088] and not (self.r[0xE082] | self.r[0xE081] | self.r[0xE080]):
                        continue
                    if filtro and not filtro():
                        continue
                    k = self.clave()
                    if k in nueva:
                        continue
                    c2 = (cam, i)
                    nueva[k] = (c2, s)
                    if k[:2] + k[4:] not in sitios:
                        sitios.add(k[:2] + k[4:])
                        hay = True
                    if bien():
                        q = distinto() if distinto else 0
                        if q not in vistos:
                            vistos.add(q)
                            sal.append((self.lista(c2), s, q))
                            hay = True
                            if len(sal) >= cuantos:
                                return sal
                if len(nueva) >= ancho:
                    break
            sin = 0 if hay else sin + 1
            if sal and margen is not None:
                margen -= 1
                if margen < 0:
                    break
            capa = list(nueva.values())
            if not capa or sin > quietas:
                break
        return sal

    @staticmethod
    def lista(c):
        o = []
        while c:
            c, i = c
            o.append(i)
        return o[::-1]

    # ---- un edificio
    def lista_vigas(self, p):
        """Las vigas del piso p como las guarda el juego: [(direccion en la RAM, sus diez bytes)]; las de otro piso, de su copia en la VRAM."""
        r, v, o, a = self.r, self.m.vram, [], 0x1B80 + 190 * p
        for b in (0xE17B, 0xE208):
            n = r[b] if p == r[0xE13A] else v[a]
            for i in range(n):
                d = b + 1 + 10 * i
                o.append((d, bytes(r[d:d + 10]) if p == r[0xE13A] else bytes(v[a + 1 + 10 * i:a + 11 + 10 * i])))
            a += 1 + 10 * n
        return o

    @staticmethod
    def ocupa(d, x, fin):
        """Las casillas de la viga parada al principio o al final."""
        if d >= 0xE208:
            return [x[7] + 10 * (i + ((x[5] - 1) // 16 if fin and x[5] else 0)) for i in range(x[6])]
        return [x[7] + i + (x[5] // 24 if fin else 0) for i in range(x[6] // 24)]

    def salidas(self, p, a_donde):
        """Las casillas por las que se sale del piso: las pasarelas hacia el piso a_donde, o las que hay encima del ascensor (None): en el solo se
        entra bajando (0xB5BE); de lado no se puede (0xB1A5)."""
        return {0x4D, 0x4E} if a_donde is None else {0x14, 0x15, 0x4A} if a_donde > p else {0x0B, 0x0C, 0x41}

    def pasos_posibles(self, p, sal, puntas, enlace=False):
        """El plano de pasos entre casillas: {(casilla, viga): [(casilla, viga)...]}. De una tumbada se sale arriba y abajo por cualquier sitio, a
        la derecha solo con la viga parada al final y a la izquierda solo al principio (0xB1F9, 0xB22F); una de pie, al reves (0xB54C, 0xB585).
        Las vigas que estan en `puntas` estan paradas en la suya; las demas valen en las dos y en todo el recorrido. La salida es la viga 0 y las
        pasarelas, la -1; `enlace`, de cuales a cuales se va por los otros pisos (enlaces())."""
        en, sale = {}, {}
        for d, x in self.lista_vigas(p):
            pie = d >= 0xE208
            if x[0] & 2:
                cs = self.ocupa(d, x, 0)
                ini = fin = cs
            elif d in puntas:
                f = puntas[d]
                cs = self.ocupa(d, x, f)
                ini, fin = ([], cs) if f else (cs, [])
            else:
                ini, fin = self.ocupa(d, x, 0), self.ocupa(d, x, 1)
                cs = list(range(ini[0], fin[-1] + 1, 10 if pie else 1))
            for c in cs:
                en.setdefault(c, []).append(d)
            sale[d] = (cs, ini, fin, 10 if pie else 1)
        asc = 0x4D in sal
        ram = ([0x14, 0x15, 0x4A] if p < self.r[0xE13B] else []) + ([0x0B, 0x0C, 0x41] if p else [])
        for c in ram:
            en.setdefault(c, []).append(-1)
        g = {}
        for c in ram:
            g[c, -1] = [(e, -1) for e in ram if e != c and (abs(e - c) == 1 or enlace and (c, e) in enlace)] + [(e, q) for e in VECINAS[c] for q in en.get(e, ()) if q != -1]
            if not asc and c in sal:
                g[c, -1].append((c, 0))
        for d, (cs, ini, fin, k) in sale.items():
            for c in cs:
                o = [(e, d) for e in (c - k, c + k) if e in cs]
                v = [c - 11 + k, c + 11 - k]                                # de lado respecto a la viga: siempre
                v += [c - k] if ini and c == ini[0] else []
                v += [c + k] if fin and c == fin[-1] else []
                for e in v:
                    if e in en and e in VECINAS[c]:
                        o += [(e, q) for q in en[e] if q != d]
                    if asc and e in (0x57, 0x58) and e == c + 10:
                        o.append((e, 0))
                g[c, d] = o
        return g

    def enlaces(self, p):
        """Las parejas de pasarelas del piso p entre las que se podria ir por el piso de al lado, tal como esta ahora."""
        o = set()
        for q, aqui, alli in ((p + 1, ((0x14, 0x15), (0x4A,)), ((0x0B, 0x0C), (0x41,))), (p - 1, ((0x0B, 0x0C), (0x41,)), ((0x14, 0x15), (0x4A,)))):
            if not 0 <= q <= self.r[0xE13B]:
                continue
            ya = {d: 1 if x[0] & 0x40 else 0 for d, x in self.lista_vigas(q) if x[0] & 0x18}
            g = self.pasos_posibles(q, {0x4D, 0x4E}, ya)
            for i in (0, 1):
                pila = [(c, -1) for c in alli[i]]
                visto = set(pila)
                while pila:
                    for b in g.get(pila.pop(), ()):
                        if b not in visto:
                            visto.add(b)
                            pila.append(b)
                if (alli[1 - i][0], -1) in visto:
                    o |= {(a, b) for a in aqui[i] for b in aqui[1 - i]}
        return o

    def alcanza(self, p, puntas, sal):
        """Con cada viga en su punta, las que tienen camino hasta la salida: {viga: a cuantos pasos}."""
        rev, capa = {}, set()
        for a, o in self.pasos_posibles(p, sal, puntas).items():
            for b in o:
                rev.setdefault(b, []).append(a)
                if b[1] == 0:
                    capa.add(b)
        lejos, n = dict.fromkeys(capa, 0), 0
        while capa:
            n += 1
            capa = {a for b in capa for a in rev.get(b, ()) if a not in lejos}
            lejos.update(dict.fromkeys(capa, n))
        o = {}
        for (c, d), k in lejos.items():
            if d > 0:
                o[d] = min(k, o.get(d, 99))
        return o

    def llega(self, p, sal, puntas, desde, enlace):
        """Las vigas (y la salida, 0) a las que se podria llegar desde esa, con las de `puntas` ya puestas y las demas en cualquier sitio."""
        g = self.pasos_posibles(p, sal, puntas, enlace)
        pila = [a for a in g if a[1] == desde] or list(g)                  # aun en el ascensor o en una pasarela: de cualquier sitio
        visto = set(pila)
        while pila:
            for b in g.get(pila.pop(), ()):
                if b not in visto:
                    visto.add(b)
                    pila.append(b)
        return {d for _, d in visto}

    def elige_puntas(self, p, a_donde, vez=0):
        """La punta de cada viga con recorrido: la del plano, o, sin plano, las que dejan mas vigas unidas a la salida."""
        vs = [(d, x) for d, x in self.lista_vigas(p) if not x[0] & 2]
        if not self.r[0xE139]:
            return {d: x[0] & 1 for d, x in vs}
        sal, azar = self.salidas(p, a_donde), random.Random(vez)
        mejor = None
        for _ in range(12):
            t = {d: azar.randrange(2) for d, _ in vs}
            n = len(self.alcanza(p, t, sal))
            while True:
                for d in t:
                    t[d] ^= 1
                    k = len(self.alcanza(p, t, sal))
                    if k > n:
                        n = k
                        break
                    t[d] ^= 1
                else:
                    break
            if mejor is None or n > mejor[0]:
                mejor = (n, dict(t))
        return mejor[1]

    def piso(self, p, a_donde, tope, cuenta, vez=0):
        """Atornilla el piso p y sale de el. Devuelve [(palancas, pulsar)] o None. Se empieza por las que quedaran mas lejos de la salida. Una viga
        vale si despues queda sobre el papel algun orden para las que faltan (hay_orden), con la ultima unida a la salida. Sin plano vale
        cualquier punta, o las que escoge elige_puntas, segun la vez."""
        r = self.r
        sal = self.salidas(p, a_donde)
        vs = self.lista_vigas(p)
        puntas = self.elige_puntas(p, a_donde, vez)
        libre = bool(r[0xE139]) and vez % 4 < 2
        muertas, pruebas, azar = set(), [0], random.Random(vez + SEMILLA)
        unidas = self.alcanza(p, puntas, sal)

        def vale():
            if r[0xE13A] != p or not self.puede():
                return False
            a, e = self.viga()
            return libre or bool(e & (0x40 if puntas[a] else 0x20))

        def que():
            a, e = self.viga()
            return a, 1 if e & 0x40 else 0

        def fuera():
            return self.acabado() if a_donde is None else r[0xE13A] == a_donde and self.libre()

        memo, enlace = {}, self.enlaces(p)

        def hay_orden(puestas, yo):
            """Queda, sobre el papel, algun orden para poner las que faltan y salir."""
            k = puestas, yo
            if k not in memo:
                hechas = dict(puestas)
                ll = self.llega(p, sal, hechas, yo, enlace)
                resto = [d for d in todas if d not in hechas]
                memo[k] = ll >= {0, *resto} and any(hay_orden(puestas | {(d, f)}, d) for d in resto for f in ((0, 1) if libre else (puntas[d],))) if resto else 0 in ll
            return memo[k]

        def sigue(faltan, puestas):
            if not faltan:
                ini = self.foto()
                s = self.busca(fuera, capas=800, quietas=250)
                self.vuelve(ini)
                return [(s[0][0], False)] if s else None
            if not libre and faltan in muertas or not hay_orden(frozenset(puestas.items()), self.viga()[0]):
                return None
            ini = self.foto()
            s = self.busca(vale, cuantos=len(faltan) * (2 if libre else 1), margen=(60, 25, 40)[vez % 3], distinto=que, quietas=60)
            if s:
                for c, e, q in sorted(s, key=lambda t: len(t[0]) - (0 if libre else (12, 4, 0)[vez % 3] * min(unidas.get(t[2][0], 12), 12)) + azar.randrange(1 + 30 * vez + SEMILLA)):
                    if not libre and faltan - {q[0]} in muertas:
                        continue
                    t2 = dict(puestas)
                    t2[q[0]] = q[1]
                    if not hay_orden(frozenset(t2.items()), q[0]):
                        continue
                    pruebas[0] += 1
                    if pruebas[0] > tope:
                        break
                    self.vuelve(e)
                    self.pulsa()
                    cuenta("%04X" % q[0], q[1], len(c), "faltan", len(faltan) - 1, bytes(r[0xE080:0xE083]).hex())
                    t = sigue(faltan - {q[0]}, t2)
                    if t is not None:
                        return [(c, True)] + t
            self.vuelve(ini)
            muertas.add(faltan)
            return None
        todas = [d for d, x in vs if not x[0] & 2]
        ya = {d: 1 if x[0] & 0x40 else 0 for d, x in vs if x[0] & 0x18}
        return sigue(frozenset(d for d in todas if d not in ya), ya)

    def por_pisos(self, cuenta, tope):
        """El edificio entero: primero los pisos mas lejanos y el ultimo el del ascensor. Deja la maquina con el edificio acabado."""
        r, sal = self.r, []
        asc = r[0xE14A]
        orden = sorted(range(r[0xE13B] + 1), key=lambda p: -abs(p - asc))
        for i, p in enumerate(orden):
            if r[0xE13A] != p:
                s = self.busca(lambda: r[0xE13A] == p and self.libre(), capas=900, quietas=300)
                if not s:
                    return None
                self.vuelve(s[0][1])
                sal.append((s[0][0], False))
            a_donde = orden[i + 1] if i + 1 < len(orden) else None
            for vez in range(4):
                ini = self.foto()
                cuenta("piso", p, "a", a_donde, "vez", vez)
                t = self.piso(p, a_donde, tope, cuenta, vez)
                if t:
                    break
                self.vuelve(ini)
            else:
                return None
            sal += t
            self.repite([t[-1]])
        return sal

    def repite(self, pasos):
        for c, b in pasos:
            for i in c:
                self.anda(i)
            if b:
                self.pulsa()
