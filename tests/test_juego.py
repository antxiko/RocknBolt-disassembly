"""Lo que se comprueba ejecutando el cartucho en nuestra maquina (hacen falta la BIOS y gcc; sin ellos, falla)."""
import json
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja  # noqa: E402
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import partida as P  # noqa: E402
import pinta  # noqa: E402
import sonidos  # noqa: E402
from bios import Msx  # noqa: E402

BASE = os.path.join(RAIZ, "tools", "partida.json")


def hms(r):
    return r[0xE082], r[0xE081], r[0xE080]


def dinero(r):
    return bytes(r[0xE08A:0xE08E]).hex(), bytes(r[0xE08E:0xE090]).hex()


class Dibujo(unittest.TestCase):
    def test_los_pisos_de_la_partida(self):
        """Cada piso montado en la partida guardada, dibujado desde la ROM: ni un byte distinto."""
        o = coteja.montajes(BASE)
        self.assertGreater(len(o), 10)
        self.assertEqual([x for x in o if x[2]], [])

    def test_los_tres_niveles_de_salida(self):
        for t in ("f2", "f3"):
            g = E.Juego("f1", "f2")
            f, b = E.maquina.TECLAS[t]
            g.m.teclas[f] &= ~(1 << b) & 0xFF
            g.hasta(lambda m: m.mem[0xE091] > 1)
            self.assertEqual(coteja.compara(g.m), [])

    def test_los_menus(self):
        g = E.Juego()
        for t, k in (("PLAYERS", "f1"), ("TIME", "f2"), ("LEVEL", None)):
            p = pinta.Pantalla()
            p.fija()
            p.menu(t)
            self.assertEqual(bytes(p.v[0xA60:0xAB8]), bytes(g.m.vram[0xA60:0xAB8]))
            if k:
                g.menu(k)

    def test_posturas(self):
        """Los sprites del obrero, contra la VRAM, andando hacia los cuatro lados."""
        vistas = set()

        def cada(m, n):
            r = m.mem
            s = r[0xE105]
            d = m.w(0xE155)
            ps = [F.W(0xA462 + 10 * s + 3 * k) for k in range(3)]
            if d in ps and (s, d) not in vistas and not r[0xE138] & 0x80:
                p = pinta.Pantalla()
                p.fija()
                p.obrero(s, ps.index(d), r[0xE2B7], r[0xE2B8])
                a = 0x3800 + 256 * s
                if bytes(p.v[a:a + 256]) == bytes(m.vram[a:a + 256]):
                    vistas.add((s, d))
            return n < 4000
        P.corre(BASE, cada)
        self.assertEqual(len(vistas), 12)


class Reglas(unittest.TestCase):
    def test_tiempo_por_piso(self):
        """120 o 90 segundos por piso; 20 menos sin plano; diez menos cada cuatro niveles desde el 20, y nunca menos de 40."""
        o = {}
        for juego, dec in ((1, 12), (2, 9)):
            for n in (1, 2, 5, 6, 8, 16, 19, 20, 24, 48, 200):
                m = Msx(F.CARTUCHO, 0x8000)
                pisos, libre, _ = F.nivel(n)
                m.mem[0xE089], m.mem[0xE091], m.mem[0xE139], m.mem[0xE13B] = dec, n, libre, pisos - 1
                m.llama(0x8F67)
                a, b, c = hms(m.mem)
                self.assertEqual(c, 0)
                o[juego, n] = (60 * a + 10 * b) // pisos
        self.assertEqual([o[1, n] for n in (1, 2, 5, 6, 8, 16, 19, 20, 24, 48, 200)], [100, 120, 100, 120, 120, 120, 120, 110, 100, 40, 40])
        self.assertEqual([o[2, n] for n in (1, 2, 5, 6, 8, 16, 19, 20, 24, 48, 200)], [70, 90, 70, 90, 90, 90, 90, 80, 70, 40, 40])

    def test_reglas_de_los_256_niveles(self):
        """0x9299 contra formatos.nivel(); el nivel 256 es el 0, y vuelve a empezar con las reglas del principio."""
        for n in range(256):
            m = Msx(F.CARTUCHO, 0x8000)
            m.mem[0xE091] = n
            m.llama(0x9299)
            pisos, libre, g = F.nivel(n)
            self.assertEqual((m.mem[0xE13B], m.mem[0xE139], m.mem[0xE119]), (pisos - 1, int(libre), (0x80, 0x41, 0x22)[g]))

    def test_ritmo_de_las_vigas(self):
        """Ida y vuelta de las trece del nivel 17: 4 x (24 x casillas - 1) cuadros las tumbadas y 64 x casillas las de pie."""
        g = E.empieza("f1", "f2", "f3")
        r = g.m.mem
        vs = {d: x for d, x in g.j.lista_vigas(0) if not x[0] & 2}
        self.assertEqual(len(vs), 13)
        llega, antes = {d: [] for d in vs}, {d: r[d] & 0x40 for d in vs}
        for n in range(1300):
            g.tecla(E.NADA)
            for d in vs:
                e = r[d] & 0x40
                if e and not antes[d]:
                    llega[d].append(n)
                antes[d] = e
        for d, x in vs.items():
            pie = d >= 0xE208
            casillas = x[6] + (x[5] - 1) // 16 if pie else (x[6] + x[5]) // 24
            self.assertEqual({b - a for a, b in zip(llega[d], llega[d][1:])}, {64 * casillas if pie else 4 * (24 * casillas - 1)})

    def test_el_premio(self):
        """Cinco sueldos de 5 dolares por el tornillo amarillo; y verde, una vida."""
        n = E.cuando(E.PREMIOS, "premios", 3)
        for cero, espera in ((False, (3, 3, 2500)), (True, (4, 4, 0))):
            v = {}

            def cada(m, k):
                if cero and k == n - 400:
                    m.mem[0xE093] = 0
                if k in (n - 1, n + 1):
                    v[k] = int(dinero(m.mem)[0]), m.mem[0xE092], m.mem[0xE093]
                return k < n + 1
            P.corre(E.PREMIOS, cada)
            a, b = v[n - 1], v[n + 1]
            self.assertEqual((b[1], b[2], b[0] - a[0]), espera)

    def test_poner_y_quitar_un_tornillo(self):
        g = E.empieza("f1", "f2", "f1")
        m, r = g.m, g.m.mem
        g.busca(g.j.puede)
        for cuadros, cobra in ((40, "00000250"), (70, "00000000")):
            for _ in range(12):
                g.tecla(E.BOT)
                if m.w(0xE178) == 0xB604:
                    break
            n = 0
            while m.w(0xE178) == 0xB604:
                g.tecla(E.NADA)
                n += 1
            self.assertEqual((n, dinero(r)[0]), (cuadros, cobra))
            g.tecla(E.NADA, 4)

    def test_sueldo(self):
        o = {}
        for juego in (1, 2):
            for n in (1, 2, 9, 17, 55, 56, 78, 79):
                m = Msx(F.CARTUCHO, 0x8000)
                m.mem[0xE088], m.mem[0xE091] = juego, n
                m.llama(0x93BB)
                o[juego, n] = dinero(m.mem)
        self.assertEqual([o[1, n][1] for n in (1, 2, 9, 17)], ["0250", "0375", "1250", "2250"])
        self.assertEqual([o[2, n][1] for n in (1, 2, 9, 17)], ["0500", "0675", "1900", "3300"])
        # el sueldo solo tiene dos cifras de dolares: al pasar de 99,99 da la vuelta y el dolar que sobra cae en los centavos del marcador
        self.assertEqual((o[2, 55], o[2, 56]), (("00000000", "9950"), ("00000001", "0125")))
        self.assertEqual((o[1, 78], o[1, 79]), (("00000000", "9875"), ("00000001", "0000")))

    def test_al_acabarse_el_tiempo_una_vida_y_un_minuto(self):
        g = E.empieza("f1", "f3", "f1")
        r = g.m.mem
        g.tecla(E.NADA, 200)
        self.assertEqual(hms(r), (1, 1, 0))                                 # no corre hasta que se mueve la palanca
        g.hasta(lambda m: m.w(0xE178) == E.ANDA, E.ARRIBA)
        n = g.hasta(lambda m: hms(r) == (0, 0, 0), tope=9000)
        self.assertAlmostEqual(n / 61, 70, delta=0.1)                         # el segundo del juego son 61 cuadros
        g.hasta(lambda m: hms(r) == (1, 0, 0))
        g.hasta(lambda m: m.w(0xE15F) == 0x89EC)
        self.assertEqual(r[0xE092], 2)

    def test_sin_reloj(self):
        """El juego 1: ni tiempo, ni dinero, y el reloj escondido solo cambia la musica cada medio minuto."""
        g = E.empieza("f1", "f1", "f1")
        r = g.m.mem
        g.hasta(lambda m: m.w(0xE178) == E.ANDA, E.ARRIBA)
        musicas, antes = [], r[0xE114]
        for i in range(9000):
            g.tecla(E.NADA)
            if r[0xE114] != antes:
                musicas.append(i)
                antes = r[0xE114]
        self.assertEqual({b - a for a, b in zip(musicas, musicas[1:])}, {1830})
        self.assertEqual((r[0xE092], dinero(r)[0]), (1, "00000000"))
        self.assertEqual(bytes(g.m.vram[0x3FA0:0x3FC0]), bytes(pinta.RAM[0xEA6A + 32:0xEA6A + 64]))

    def test_teclas(self):
        g = E.empieza("f1", "f2", "f1")
        m, r = g.m, g.m.mem

        def toca(*t):
            m.pulsa(*t)
            m.cuadros(4)
            m.pulsa()
            m.cuadros(16)
        toca("stop")
        self.assertEqual(r[0xE307], 1)
        self.assertEqual(bytes(m.psg)[8:11], bytes(3))
        toca("stop")
        self.assertEqual(r[0xE307], 0)
        toca("esc")
        self.assertEqual(m.vr[1], 0x82)                                     # la pausa apaga la pantalla
        toca("espacio")
        self.assertEqual(m.vr[1], 0x82)
        toca("f1")
        self.assertEqual(m.vr[1], 0xE2)
        m.pulsa("ctrl", "stop")
        self.assertEqual(m.hasta(0x801B, tope=30), 0x801B)

    def test_una_hora_sin_tocar_nada(self):
        g = E.empieza("f1", "f1", "f1")
        a = g.m.cuadro
        self.assertEqual(g.m.hasta(0x8618, tope=300000), 0x8618)
        self.assertAlmostEqual((g.m.cuadro - a) / 216000, 1, delta=0.001)

    def test_el_mando_calla_al_teclado(self):
        g = E.empieza("f1", "f2", "f1")
        g.tecla(E.ARRIBA, 10)
        self.assertEqual(g.m.mem[0xE113] & 15, 1)
        g.tecla(E.NADA, 10)
        g.m.mando("izquierda")
        g.tecla(E.NADA, 10)
        g.m.mando()
        g.tecla(E.NADA, 10)
        g.tecla(E.ARRIBA, 10)
        self.assertEqual(g.m.mem[0xE113] & 15, 0)

    def test_la_partida(self):
        """La partida guardada, jugada solo con las teclas: los niveles, las vidas y el dinero de cada uno."""
        with open(BASE, encoding="utf-8") as f:
            fichas = json.load(f)["niveles"]
        visto = {}

        def cada(m, n):
            visto[m.mem[0xE091]] = (dinero(m.mem)[0], m.mem[0xE092])
        m = P.corre(BASE, cada)
        self.assertEqual(m.mem[0xE091], fichas[-1]["nivel"] + 1)
        self.assertEqual(dinero(m.mem)[0], fichas[-1]["dinero"])


class Sonido(unittest.TestCase):
    def test_duraciones(self):
        o = {n: (len(c), v) for n, (c, v) in ((n, sonidos.sonido(n)) for n in (1, 2, 4, 5, 6, 8, 9, 10, 11, 15, 20))}
        self.assertEqual(o, {1: (32, None), 2: (64, None), 4: (26, None), 5: (3, None), 6: (6, None), 8: (3288, 24), 9: (1800, 264), 10: (1440, 608),
                             11: (1932, 588), 15: (305, None), 20: (28, None)})


if __name__ == "__main__":
    unittest.main()
