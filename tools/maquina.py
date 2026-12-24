#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador de verdad, 32 KB que no se
distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende()      hasta la primera instruccion del cartucho
"""
import ctypes as ct
import os
import subprocess
import sys
import zlib

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:
    DLL = os.path.join(RAIZ, "work", "maquina_%08x.dll" % zlib.crc32(_f.read()))           # una por version: Windows no deja pisar la que este en uso
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
CARPETA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/"
JAPONESA = CARPETA + "National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
EUROPEA = CARPETA + "Philips VG-8020 MSX BIOS + BASIC v1.0 (1985)(Philips).rom"         # 0x002B, bit 7: 50 Hz
CICLOS_CUADRO = 228 * 262
TECLAS = {"shift": (6, 0), "ctrl": (6, 1), "f1": (6, 5), "f2": (6, 6), "f3": (6, 7), "stop": (7, 4), "bs": (7, 5), "return": (7, 7), "espacio": (8, 0),
          "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "esc": (7, 2), ",": (2, 2), ".": (2, 3)}
TECLAS.update({str(i): (i >> 3, i & 7) for i in range(10)})
TECLAS.update({chr(97 + i): ((22 + i) >> 3, (22 + i) & 7) for i in range(26)})


def _busca(ruta):
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.path.join(os.path.expanduser("~/Documents"), ruta), os.path.join(RAIZ, "..", "..", "..", ruta)):
        if os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


def bios(cual=JAPONESA):
    r = os.environ.get("MSX_BIOS")
    if r and os.path.exists(r) and cual == JAPONESA:
        with open(r, "rb") as f:
            return f.read()[:0x8000]
    return _busca(cual)


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


_dll = None


def biblioteca():
    """tools/maquina.c, compilada si hace falta; se carga una vez por proceso."""
    global _dll
    if _dll is None:
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        _dll = ct.CDLL(DLL)
    return _dll


class Maquina:
    def __init__(self, rom=None, bios_de=JAPONESA):
        d = self.d = biblioteca()                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self.palanca = v("palanca", ct.c_uint8)
        b = bios(bios_de)
        assert b, "hace falta la ROM de la BIOS de un MSX1 (variable MSX_BIOS)"
        self.bios = b
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        ct.memmove(v("cartucho", ct.c_uint8 * 0x8000), rom or F.ROM, 0x8000)
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    def espera(self, que, tope=20000):
        """Cuadro a cuadro, hasta que se cumpla que(m). Devuelve los cuadros."""
        for i in range(tope):
            if que(self):
                return i
            self.cuadros(1)
        raise AssertionError("no llega")

    # ------------------------------------------------------------ el teclado
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def toca(self, *que, dura=4, suelta=4):
        self.pulsa(*que)
        self.cuadros(dura)
        self.pulsa()
        self.cuadros(suelta)

    def mando(self, *que):
        """El mando del puerto 1."""
        self.palanca.value = 0x3F & ~sum(1 << ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2").index(q) for q in que)

    # ------------------------------------------------------------ arrancar
    def enciende(self):
        """Hasta la primera instruccion del cartucho."""
        assert self.hasta(F.W(0x8002)) is not None
        ct.memset(self.leido, 0, 65536)                                # el arranque del MSX lee toda la memoria: no cuenta
        ct.memset(self.visto, 0, 65536)
        self._ns.value = 0

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def recupera(self, e):
        self.d.estado(e, 0)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def foto(self, ruta, sprites=True, escala=1):
        im = imagen(self.indices(sprites))
        if escala > 1:
            im = im.resize((im.width * escala, im.height * escala), 0)
        im.save(ruta)

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o


def imagen(indices, ancho=256):
    import vdp
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(indices) // ancho), bytes(indices))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im
