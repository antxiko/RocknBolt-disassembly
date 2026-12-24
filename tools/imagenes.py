#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas desde la ROM con tools/pinta.py. El emulador no interviene.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
import vdp  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

NEGRO, BLANCO, GRIS = (0, 0, 0), (255, 255, 255), (150, 150, 160)
SUELO = (22, 22, 30)


def color(i):
    return vdp.PALETA[i]


def tela(v, sprites=True):
    return vdp.imagen(bytes(v), bytes(P.REGISTROS), 1, sprites).convert("RGB")


def pantalla(**k):
    """Un piso entero, como lo deja 0x90A1."""
    p = P.Pantalla()
    p.fija()
    p.piso(k["piso"], k["ultimo"], k["nivel"], k["vigas"], k["sin_plano"], k["ascensor"])
    p.vigas(k.get("puestas", k["vigas"]), k["sin_plano"])
    p.reloj(*k.get("reloj", (0, 0, 0)))
    p.vidas(k.get("vidas", 3))
    p.letrero(9)
    return p


PASARELAS = [bytes(F.B(0x9048 + 10 * i + j) for j in range(10)) for i in range(4)]


def planta(a, grupo, puntas=None):
    """[(de_pie, diez bytes)] con todas al principio y el plano que se diga."""
    return [(v["de_pie"], P.diez_bytes(v, None if v["punta"] is not None or not puntas else puntas[i])) for i, v in enumerate(F.vigas(a, grupo))]


def rombo(v, fin):
    """Las cuatro esquinas de la viga en la pantalla."""
    x = P.a_la_punta(P.diez_bytes(v), v["de_pie"], fin)
    a = x[2] | x[3] << 8
    px, py = (a >> 3 & 31) * 8 + 7, (a >> 8) * 8 + (a & 7)
    an = 24 if v["de_pie"] else x[6]
    al = 16 * v["largo"] if v["de_pie"] else 16
    return [(px, py), (px + an, py), (px + an - al, py + al), (px - al, py + al)]


def recorridos(im, a, grupo):
    """Encima de las vigas al principio: el contorno de donde acaba cada una, con una flecha, y el plano: verde, donde la quiere; rosa, se sortea."""
    d = ImageDraw.Draw(im)
    for v in F.vigas(a, grupo):
        if v["fija"]:
            continue
        for fin in (0, 1):
            r = rombo(v, fin)
            c = color(9) if v["punta"] is None else color(3) if v["punta"] == fin else None
            if fin and c is None:
                c = GRIS
            if c:
                d.line(r + r[:1], fill=c)
        o, f = rombo(v, 0), rombo(v, 1)
        cx, cy = [sum(q[i] for q in o) // 4 for i in (0, 1)]
        ex, ey = [sum(q[i] for q in f) // 4 for i in (0, 1)]
        d.line([(cx, cy), (ex, ey)], fill=BLANCO)
        d.rectangle([ex - 1, ey - 1, ex + 1, ey + 1], fill=BLANCO)
    return im


def lleva(a):
    """En que papel sale la planta: solo, primero, en medio o ultimo."""
    o = []
    for t, n, q in ((0xAD07, 4, "solo"), (0xAD1F, 8, "primero"), (0xAD2F, 4, "medio"), (0xAD0F, 8, "ultimo")):
        if a in [F.W(t + 2 * i) for i in range(n)]:
            o.append(q)
    return o


def hoja_de_planta(n, a):
    """Tres filas, una por grupo de niveles; a la izquierda como empieza, a la derecha los recorridos y el plano."""
    im = Image.new("RGB", (256 * 2 + 12, 160 * 3 + 16), SUELO)
    for g in range(3):
        q = lleva(a)[-1 if g else 0]                                       # las dos de los niveles 1 a 4 son, desde el 9, primer piso de dos o tres
        piso, ultimo = {"solo": (0, 0), "primero": (0, 1), "medio": (1, 2), "ultimo": (1, 1)}[q]
        vs = planta(a, g)
        ex = [(False, x) for x in ([] if piso == ultimo else PASARELAS[:2]) + ([] if piso == 0 else PASARELAS[2:])]
        p = pantalla(piso=piso, ultimo=ultimo, nivel=1, vigas=vs + ex, sin_plano=True, ascensor=piso == 0)
        t = tela(p.v, False).crop((0, 0, 256, 152))
        im.paste(t, (4, 4 + 164 * g))
        im.paste(recorridos(t.copy(), a, g), (264, 4 + 164 * g))
    return im


def sprite(v, y, x, pat, col, im):
    if not col:
        return
    for f in range(16):
        for c in range(16):
            if v[0x3800 + 8 * (pat & 0xFC) + f + (16 if c > 7 else 0)] >> (7 - (c & 7)) & 1:
                q = (x + c, y + f)
                if 0 <= q[0] < im.width and 0 <= q[1] < im.height and im.getpixel(q) == FONDO:
                    im.putpixel(q, color(col))


FONDO = (1, 2, 3)


def obrero(p, sentido, paso):
    """Los ocho sprites de 0xAD4E, juntos. El de numero mas bajo tapa a los demas."""
    p.obrero(sentido, paso, 8, 12)
    im = Image.new("RGB", (40, 50), FONDO)
    for i in range(8):
        y, x, pat = p.v[0x1B30 + 4 * i:0x1B33 + 4 * i]
        sprite(p.v, y, x, pat, F.B(0x97B3 + 4 * i) & 15, im)
    return im


def limpio(im, fondo=(84, 85, 237)):
    im = im.copy()
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if px[x, y] == FONDO:
                px[x, y] = fondo
    return im


def fila(L, hueco=4, fondo=SUELO):
    im = Image.new("RGB", (sum(i.width + hueco for i in L) + hueco, max(i.height for i in L) + 2 * hueco), fondo)
    x = hueco
    for i in L:
        im.paste(i, (x, hueco))
        x += i.width + hueco
    return im


def columna(L, hueco=0, fondo=SUELO):
    im = Image.new("RGB", (max(i.width for i in L), sum(i.height + hueco for i in L)), fondo)
    y = 0
    for i in L:
        im.paste(i, (0, y))
        y += i.height + hueco
    return im


def ampliada(im, n):
    return im.resize((im.width * n, im.height * n), Image.NEAREST)


def marcado(vs, puestos):
    """Esas vigas en la punta que quiere el plano (o en la otra) y con tornillos: puestos[i] = (punta, bits de los tornillos)."""
    o = []
    for i, (dp, x) in enumerate(vs):
        if x[0] & 2:
            o.append((dp, x))
            continue
        fin, t = puestos.get(i, (0, 0))
        y = bytearray(P.a_la_punta(x, dp, fin))
        if not fin:
            y[0] |= 0x20
        y[0] |= t
        o.append((dp, bytes(y)))
    return o


def acabada(vs):
    return marcado(vs, {i: (x[0] & 1, 8 if x[0] & 4 else 0x18) for i, (_, x) in enumerate(vs) if not x[0] & 2})


def main(d):
    os.makedirs(d, exist_ok=True)

    def guarda(im, n, esc=1):
        ampliada(im, esc).save(os.path.join(d, n + ".png"))
        print(n, im.size, "x%d" % esc)

    # las veinte plantas
    for i, a in enumerate(F.PLANTAS, 1):
        guarda(hoja_de_planta(i, a), "planta_%02d" % i, 2)
    # los tres menus
    L = []
    for t in ("PLAYERS", "TIME", "LEVEL"):
        p = pantalla(piso=0, ultimo=0, nivel=1, vigas=[], sin_plano=True, ascensor=True, vidas=0 if t != "LEVEL" else 3)
        p.menu(t)
        L.append(tela(p.v))
        guarda(L[-1], "menu_" + t.lower())
    # un nivel con plano, al empezar y acabado: las sorteadas, al principio
    vs = planta(F.PLANTAS[0], 0, [0] * 20)
    for n, q in (("nivel_2_empieza", vs), ("nivel_2_acabado", acabada(vs))):
        p = pantalla(piso=0, ultimo=0, nivel=2, vigas=vs, puestas=q, sin_plano=False, ascensor=True, reloj=(2, 0, 0))
        guarda(tela(p.v), n)
    # los tres pisos de un edificio de tres, con sus pasarelas
    L = []
    for i, a in enumerate((0xAA55, 0xAA7D, 0xAAA7)):
        ex = [(False, x) for x in (PASARELAS[:2] if i < 2 else []) + (PASARELAS[2:] if i else [])]
        vs = planta(a, 0, [0] * 20) + ex
        p = pantalla(piso=i, ultimo=2, nivel=8, vigas=vs, sin_plano=False, ascensor=i == 0, reloj=(6, 0, 0))
        L.append(tela(p.v))
    guarda(columna(L, 4), "tres_pisos")
    # los colores de un tornillo
    L = []
    for t in (0xB026, 0xB01A, 0xB01D, 0xB020, 0xB023):
        p = P.Pantalla()
        p.fija()
        p.piso(0, 0, 1, [], True, True)
        x = P.diez_bytes(dict(de_pie=False, casilla=0x23, largo=1, recorrido=1, punta=0, fija=False))
        p.vigas([(False, x)])
        c = (x[2] | x[3] << 8 & 0xFFF8) + 0x200F
        for q, k in ((0, 0), (0xF9, 1), (0xFA, 2)):
            p.v[c + q] = F.B(t + k)
        r = rombo(dict(de_pie=False, casilla=0x23, largo=1, recorrido=1, punta=0, fija=False), 0)
        L.append(tela(p.v, False).crop((r[3][0] - 4, r[0][1] - 4, r[1][0] + 6, r[3][1] + 4)))
    guarda(fila(L), "tornillos", 4)
    # las cifras del reloj
    L = []
    for n in range(10):
        p = pantalla(piso=0, ultimo=0, nivel=1, vigas=[], sin_plano=True, ascensor=True, reloj=(n, 0, 0))
        L.append(tela(p.v).crop((20, 166, 48, 184)))
    guarda(fila(L), "cifras_del_reloj", 3)
    # los tableros de abajo: el papel sube con el nivel
    L = []
    for n in (1, 2, 3, 4, 5, 6, 7, 8, 9, 0x10):
        p = pantalla(piso=0, ultimo=0, nivel=n, vigas=[], sin_plano=True, ascensor=True)
        L.append(tela(p.v).crop((150, 152, 208, 184)))
    guarda(columna([fila(L[:5]), fila(L[5:])]), "papel_del_nivel", 3)
    # el letrero
    L = []
    for paso in range(10):
        p = pantalla(piso=0, ultimo=0, nivel=1, vigas=[], sin_plano=True, ascensor=True)
        p.letrero(paso)
        L.append(tela(p.v).crop((0, 182, 96, 192)))
    guarda(columna(L, 2), "letrero", 4)
    # el obrero
    p = P.Pantalla()
    p.fija()
    guarda(columna([fila([limpio(obrero(p, s, k)) for k in range(3)]) for s in range(4)]), "obrero", 4)
    g = vdp.Gif()                                                         # 0xB634: tres cuadros por postura
    for k in range(3):
        g.pon(ampliada(fila([limpio(obrero(p, s, k)) for s in range(4)]), 4).quantize(16), 3)
    g.guarda(os.path.join(d, "obrero_andando.gif"))
    # los trazos del cajetin
    p = pantalla(piso=0, ultimo=0, nivel=1, vigas=[], sin_plano=True, ascensor=True)
    guarda(tela(p.v).crop((152, 172, 188, 184)), "cajetin", 8)
    # la reserva de vidas
    p = pantalla(piso=0, ultimo=0, nivel=1, vigas=[], sin_plano=True, ascensor=True)
    guarda(tela(p.v).crop((8, 150, 84, 184)), "vidas_y_ascensor", 4)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
