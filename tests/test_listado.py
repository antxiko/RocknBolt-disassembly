"""Lo que se comprueba leyendo la ROM y el listado, sin ejecutar el juego. Sin numpy ni PIL."""
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import sin_salida  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


class Listado(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.asm, cls.notas = lee("src", "rocknbolt.asm"), lee("src", "rocknbolt.notes")
        cls.traza = json.loads(lee("work", "rocknbolt.trace.json"))
        cls.ins = {}
        for ln in cls.asm.splitlines():
            m = re.match(r"\t(?!def)([^;]*);([0-9a-f]{4})\b(.*)", ln)
            if m:
                cls.ins[int(m.group(2), 16)] = (m.group(1).strip(), m.group(3).strip())

    def test_la_rom(self):
        self.assertEqual(hashlib.sha256(F.CARTUCHO).hexdigest(), "8d3ebd6939f2bbcf73539989bdaf68032788a2027c964c22a603e7e27d8a4e63")

    def test_cobertura(self):
        cod = sum(b - a for k, a, b in self.traza["blocks"] if k == "c")
        self.assertEqual((cod, 0x4000 - cod, len(self.ins)), (10344, 6040, 4981))
        con = sum(1 for _, c in self.ins.values() if ";" in c)
        self.assertGreater(con / len(self.ins), 0.5)

    def test_datos_sin_huecos_ni_pisados(self):
        v = [0] * 0x4000
        for k, a, b in self.traza["blocks"]:
            if k == "c":
                for i in range(a, b):
                    v[i - 0x8000] += 1
        for a, b in re.findall(r"^D 0x(\w+) 0x(\w+)", self.notas, re.M):
            for i in range(int(a, 16), int(b, 16)):
                v[i - 0x8000] += 1
        self.assertEqual([hex(i + 0x8000) for i, n in enumerate(v) if n != 1], [])

    def test_rutinas_con_nombre(self):
        for t, _ in self.ins.values():
            self.assertNotRegex(t, r"^call .*L_")

    def test_ninguna_llamada_a_la_bios(self):
        for t, _ in self.ins.values():
            m = re.match(r"(?:call|jp|rst)\s+(?:\w+,)?0?([0-9a-f]{1,4})h", t)
            self.assertFalse(m and int(m.group(1), 16) < 0x8000, t)

    def test_no_hay_nombres_en_ascii(self):
        for x in (b"PONY", b"CANYON", b"ACTIVISION", b"Activision", b"ROCK", b"BOLT", b"Rock", b"Bolt"):
            self.assertNotIn(x, F.CARTUCHO)

    def test_lo_que_no_llama_nadie(self):
        for a in ("803f", "82f0", "91ae"):
            self.assertFalse([t for t, _ in self.ins.values() if "0%sh" % a in t])
        for a in (0x803F, 0x82F0, 0x91AE):
            donde = [d for d in range(0x8000, 0xBFFF) if F.W(d) == a]
            self.assertTrue(all(0xBBB4 <= d for d in donde), donde)            # solo notas de las melodias

    def test_el_sonido_12_no_lo_pide_nadie(self):
        self.assertEqual(F.W(0xB9F6 + 24), 0xBAD2)
        antes, pide = None, set()
        for d in sorted(self.ins):
            t = self.ins[d][0]
            if t == "call pon_sonido" and antes:
                m = re.match(r"ld a,0?([0-9a-f]+)h", antes)
                if m:
                    pide.add(int(m.group(1), 16))
            antes = t
        self.assertNotIn(12, pide)
        self.assertEqual(pide, {1, 2, 3, 4, 5, 6, 7, 13, 15, 16, 17, 18, 19, 20, 21})


class Niveles(unittest.TestCase):
    def test_veinte_plantas(self):
        self.assertEqual(len(F.PLANTAS), 20)
        fin = [p + 6 + 2 * F.B(p + 2) + 2 * F.B(p + 5 + 2 * F.B(p + 2)) for p in F.PLANTAS]
        self.assertEqual(fin, F.PLANTAS[1:] + [0xAD07])

    def test_pisos_y_planos(self):
        self.assertEqual([F.nivel(n)[:2] for n in range(1, 17)],
                         [(1, True), (1, False), (1, True), (1, False), (2, True), (2, False), (3, True), (3, False),
                          (2, True), (2, False), (3, False), (2, False), (2, True), (2, False), (2, False), (3, False)])
        for n in range(17, 60):
            self.assertEqual(F.nivel(n)[:2], F.nivel(n - 8)[:2])
        self.assertEqual({F.nivel(n)[2] for n in range(17, 256)}, {2})

    def test_moviles_por_grupo(self):
        for g, (a, b) in enumerate(((6, 9), (8, 11), (11, 13))):
            n = [sum(not v["fija"] for v in F.vigas(p, g)) for p in F.PLANTAS]
            self.assertEqual((min(n), max(n)), (a, b))

    def test_ningun_plano_sin_salida(self):
        for n in (2, 4, 6, 8, 10, 11, 16, 18, 19):
            self.assertEqual(sin_salida.repaso(n)[0], 0, n)

    def test_la_partida_guardada(self):
        g = json.loads(lee("tools", "partida.json"))
        self.assertLessEqual({f for f, _ in g["teclas"]}, {0xFF, 0xDF, 0xBF, 0xEF, 0x7F, 0xFE})
        self.assertEqual([x["nivel"] for x in g["niveles"]], list(range(1, len(g["niveles"]) + 1)))


if __name__ == "__main__":
    unittest.main()
