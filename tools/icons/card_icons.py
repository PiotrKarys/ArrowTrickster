# Ikony Arrow Trickstera w motywie kart, rysowane wektorowo w stylu ikon vanilli
# (decyzja autora 2026-12-03: wariant A "rysowane od zera", motyw karciany, karty zamiast strzal).
#
# Potok: rysunek linii (maska, wspolrzedne w przestrzeni 380 px) -> styl vanilli (postrzepiony jasny rdzen
# + szeroka poswiata, skala szarosci + alfa) -> mapa gradientu w kolorze z tabeli -> [lustro] -> [kwadracik rangi]
# -> art/icons/AT_Icon_<Klucz>.png (2048 px, wymaganie tools/png_to_skill_icons.py).
# Kolory i zasady: docs/IKONY_DO_ZROBIENIA.md (turkus klasy, kolory efektow, lustro dla wariantow w kontenerze,
# kwadracik tylko dla rang II/III). Nie czesc buildu: uruchamiane recznie po zmianie rysunkow.
#
# Uzycie: python -P tools/icons/card_icons.py [--out art/icons] [--sheet docs/ikony_arkusz/9_karty.png] [--size 2048] [--only Klucz,...]
import argparse, math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
S = 2048           # rozmiar wyjscia
K = S / 380.0      # skala: wspolrzedne rysunkow sa w przestrzeni 380 px (jak ikony gry)
LW = 13            # grubosc linii (px 380)
BG = (27, 26, 28, 255)

COL = {
    "turkus": ["#2fb5a5"], "czerwien": ["#b3262c"], "zielen": ["#7fbf2a"], "ciemna_zielen": ["#3f6b1f"],
    "pomarancz": ["#e8731a"], "fiolet": ["#7a3fc2"], "biel": ["#e8eef2"], "bursztyn": ["#e0a82e"],
    "pokaz": ["#9b45c9", "#2fb5a5"], "granat": ["#3b3f8f"],
    "kwas": ["#c8cf26"], "blyskawica": ["#4aa6ff"],   # Korozja, Porazenie (wybor autora 2026-12-10)
}


# ================================================================ prymitywy (wspolrzedne 380 px)
def new():
    return Image.new("L", (S, S), 0)


def P(x, y):
    return (x * K, y * K)


def w_(w):
    return max(int(round(w * K)), 1)


def line(m, pts, w=LW):
    d = ImageDraw.Draw(m)
    q = [P(*p) for p in pts]
    d.line(q, fill=255, width=w_(w), joint="curve")
    r = w * K / 2
    for x, y in (q[0], q[-1]):
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)


def poly(m, pts, fill=255):
    ImageDraw.Draw(m).polygon([P(*p) for p in pts], fill=fill)


def circle(m, cx, cy, r, w=None, fill=255):
    d = ImageDraw.Draw(m)
    box = [(cx - r) * K, (cy - r) * K, (cx + r) * K, (cy + r) * K]
    if w is None:
        d.ellipse(box, fill=fill)
    else:
        d.ellipse(box, outline=fill, width=w_(w))


def ellipse(m, cx, cy, rx, ry, w=LW, fill=None):
    d = ImageDraw.Draw(m)
    box = [(cx - rx) * K, (cy - ry) * K, (cx + rx) * K, (cy + ry) * K]
    if fill is not None:
        d.ellipse(box, fill=fill)
    else:
        d.ellipse(box, outline=255, width=w_(w))


def arc(m, cx, cy, r, a0, a1, w=LW, ry=None):
    ry = r if ry is None else ry
    ImageDraw.Draw(m).arc([(cx - r) * K, (cy - ry) * K, (cx + r) * K, (cy + ry) * K], a0, a1, fill=255, width=w_(w))


def erase_poly(m, pts):
    ImageDraw.Draw(m).polygon([P(*p) for p in pts], fill=0)


def erase_circle(m, cx, cy, r):
    circle(m, cx, cy, r, fill=0)


def taper(m, x0, y0, x1, y1, w=LW, both=False):
    """Smuga/ciecie: zweza sie do zera na poczatku (both: na obu koncach)."""
    dx, dy = x1 - x0, y1 - y0
    L = math.hypot(dx, dy) or 1
    nx, ny = -dy / L, dx / L
    n = 20
    left, right = [], []
    for i in range(n + 1):
        t = i / n
        k = math.sin(math.pi * t) if both else (0.08 + 0.92 * t)
        h = w * k / 2
        x, y = x0 + dx * t, y0 + dy * t
        left.append((x + nx * h, y + ny * h)); right.append((x - nx * h, y - ny * h))
    poly(m, left + right[::-1])


def spark(m, cx, cy, r):
    poly(m, [(cx, cy - r), (cx + r * .2, cy - r * .2), (cx + r, cy), (cx + r * .2, cy + r * .2),
             (cx, cy + r), (cx - r * .2, cy + r * .2), (cx - r, cy), (cx - r * .2, cy - r * .2)])


def arrowhead(m, x, y, ang, s=26):
    a = math.radians(ang)
    def rot(px_, py_):
        return (x + px_ * math.cos(a) - py_ * math.sin(a), y + px_ * math.sin(a) + py_ * math.cos(a))
    poly(m, [rot(0, 0), rot(-s, -s * .62), rot(-s * .7, 0), rot(-s, s * .62)])


def chevron(m, cx, cy, s, w=LW):
    line(m, [(cx - s, cy + s * .55), (cx, cy - s * .45), (cx + s, cy + s * .55)], w)


def rays(m, cx, cy, r0, r1, n, w=LW * .7, phase=0, alt=0.6):
    for i in range(n):
        a = math.radians(phase + i * 360 / n)
        rr = r1 if i % 2 == 0 else r0 + (r1 - r0) * alt
        taper(m, cx + math.cos(a) * rr, cy + math.sin(a) * rr, cx + math.cos(a) * r0, cy + math.sin(a) * r0, w)


# ---------------------------------------------------------------- symbole kart (wypelnione, wspolrzedne w px maski)
def _spade(d, cx, cy, s):
    r = s * .28
    for sx in (-1, 1):
        x = cx + sx * (s * .5 - r * .2)
        d.ellipse([x - r, cy + s * .05 - r, x + r, cy + s * .05 + r], fill=255)
    d.polygon([(cx, cy - s * .62), (cx - s * .63, cy + s * .02), (cx + s * .63, cy + s * .02)], fill=255)
    d.polygon([(cx, cy + s * .05), (cx - s * .22, cy + s * .6), (cx + s * .22, cy + s * .6)], fill=255)


def _diamond(d, cx, cy, s):
    d.polygon([(cx, cy - s * .62), (cx + s * .43, cy), (cx, cy + s * .62), (cx - s * .43, cy)], fill=255)


def _heart(d, cx, cy, s):
    r = s * .29
    for sx in (-1, 1):
        x = cx + sx * s * .27
        d.ellipse([x - r, cy - s * .2 - r, x + r, cy - s * .2 + r], fill=255)
    d.polygon([(cx - s * .56, cy - s * .12), (cx + s * .56, cy - s * .12), (cx, cy + s * .58)], fill=255)


def _club(d, cx, cy, s):
    r = s * .23
    for x, y in ((cx, cy - s * .3), (cx - s * .3, cy + s * .05), (cx + s * .3, cy + s * .05)):
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
    d.polygon([(cx, cy), (cx - s * .2, cy + s * .6), (cx + s * .2, cy + s * .6)], fill=255)


def _crown(d, cx, cy, s):
    w, h = s * .6, s * .45
    d.polygon([(cx - w, cy + h), (cx - w, cy - h * .5), (cx - w * .5, cy + h * .05), (cx, cy - h), (cx + w * .5, cy + h * .05),
               (cx + w, cy - h * .5), (cx + w, cy + h)], fill=255)


PIPS = {"spade": _spade, "diamond": _diamond, "heart": _heart, "club": _club, "crown": _crown}


def pip(m, kind, cx, cy, s):
    PIPS[kind](ImageDraw.Draw(m), cx * K, cy * K, s * K)


def _rrect_pts(x0, y0, x1, y1, r, n=8):
    pts = []
    for cx, cy, a0 in ((x1 - r, y0 + r, -90), (x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90), (x0 + r, y0 + r, 180)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def card(m, cx, cy, w, h, ang=0, kind="spade", lw=LW, corner=True, dashed=False, solid=True, pipscale=1.0):
    """Karta: zaokraglony prostokat + symbol, obrocona o ang (stopnie, przeciwnie do zegara).
    solid: zaslania to, co pod nia (wycina wnetrze). dashed: kontur przerywany (karta-duch)."""
    W, H, L = w * K, h * K, lw * K
    pad = int(max(W, H) * .25 + L)
    size = (int(W + 2 * pad), int(H + 2 * pad))
    lay = Image.new("L", size, 0)
    hole = Image.new("L", size, 0)
    d = ImageDraw.Draw(lay)
    r = W * .14
    ImageDraw.Draw(hole).rounded_rectangle([pad, pad, pad + W, pad + H], radius=r, fill=255)
    if dashed:
        raw = _rrect_pts(pad, pad, pad + W, pad + H, r)
        pts = []
        for a, b in zip(raw, raw[1:] + raw[:1]):
            n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / (L * .5)))
            pts += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n)]
        per = [0]
        for a, b in zip(pts, pts[1:] + pts[:1]):
            per.append(per[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
        dash = (W + H) * 2 / 14
        for i, (a, b) in enumerate(zip(pts, pts[1:] + pts[:1])):
            if int(per[i] // dash) % 2 == 0:
                d.line([a, b], fill=255, width=int(L))
                d.ellipse([a[0] - L / 2, a[1] - L / 2, a[0] + L / 2, a[1] + L / 2], fill=255)
    else:
        d.rounded_rectangle([pad, pad, pad + W, pad + H], radius=r, outline=255, width=int(L))
    s = min(W, H) * .42 * pipscale
    if kind:
        PIPS[kind](d, pad + W / 2, pad + H / 2, s)
        if corner:
            PIPS[kind](d, pad + W * .22, pad + H * .16, s * .3)
    lay = lay.rotate(ang, resample=Image.BICUBIC, expand=True)
    hole = hole.rotate(ang, resample=Image.BICUBIC, expand=True)
    x, y = int(cx * K - lay.size[0] / 2), int(cy * K - lay.size[1] / 2)
    mm = np.asarray(m).astype(np.int32)
    if solid and not dashed:
        hb = Image.new("L", m.size, 0); hb.paste(hole, (x, y))
        mm = np.where(np.asarray(hb) > 128, 0, mm)
    tb = Image.new("L", m.size, 0); tb.paste(lay, (x, y))
    mm = np.maximum(mm, np.asarray(tb))
    m.paste(Image.fromarray(mm.astype(np.uint8)))


def blade(m, tipx, tipy, ang, length, width=26, guard=True, grip=0.38):
    """Sztylet/miecz: czubek w (tipx, tipy), ostrze wzdluz kata ang (stopnie, 0 = w prawo od czubka)."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    nx, ny = -uy, ux
    bl = length * (1 - grip)
    hx, hy = tipx + ux * bl, tipy + uy * bl
    hw = width / 2
    poly(m, [(tipx, tipy), (tipx + ux * bl * .22 + nx * hw, tipy + uy * bl * .22 + ny * hw), (hx + nx * hw, hy + ny * hw),
             (hx - nx * hw, hy - ny * hw), (tipx + ux * bl * .22 - nx * hw, tipy + uy * bl * .22 - ny * hw)])
    # zbrocze (ciemna linia srodkiem)
    ImageDraw.Draw(m).line([P(tipx + ux * bl * .18, tipy + uy * bl * .18), P(hx - ux * 6, hy - uy * 6)], fill=0, width=w_(width * .22))
    if guard:
        gw = width * 1.6
        line(m, [(hx + nx * gw, hy + ny * gw), (hx - nx * gw, hy - ny * gw)], LW * .9)
    ex, ey = hx + ux * length * grip, hy + uy * length * grip
    line(m, [(hx + ux * 8, hy + uy * 8), (ex, ey)], width * .62)
    circle(m, ex + ux * 6, ey + uy * 6, width * .42)


def dagger(m, tipx, tipy, ang, length, w=34, curve=0.0):
    """Sztylet w stylu ikon gry: ostrze konturem z grzbietem srodkiem, jelec z zawinietymi koncami,
    owinieta rekojesc, glowica. ang: kierunek od czubka do glowicy (stopnie). curve: wygiecie ostrza."""
    a = math.radians(ang); ux, uy = math.cos(a), math.sin(a); nx, ny = -uy, ux
    def Q(t, o):  # t wzdluz (0 = czubek), o w poprzek
        bend = curve * (1 - t / (length * .6)) ** 2 * length * .05 if t < length * .6 else 0
        return (tipx + ux * t + nx * (o + bend), tipy + uy * t + ny * (o + bend))
    bl = length * .6
    side = [(0, 0), (bl * .12, w * .3), (bl * .45, w * .5), (bl * .85, w * .44), (bl, w * .36)]
    outl = [Q(t, o) for t, o in side] + [Q(t, -o) for t, o in side[::-1]]
    erase_poly(m, outl)
    line(m, outl + [outl[0]], LW * .75)
    line(m, [Q(bl * .12, 0), Q(bl * .95, 0)], LW * .4)                          # grzbiet
    g = w * 1.25
    line(m, [Q(bl + 6, g), Q(bl + 6, -g)], LW * .85)                            # jelec
    for sg in (1, -1):
        circle(m, *Q(bl - 2, sg * (g + 4)), 6)
    gl = length * .3
    hollow(m, limbs=[([Q(bl + 14, 0), Q(bl + gl, 0)], w * .62)], lw=LW * .65)  # rekojesc
    for t in (.3, .55, .8):
        line(m, [Q(bl + gl * t, w * .3), Q(bl + gl * t + 8, -w * .3)], LW * .35)
    circle(m, *Q(bl + gl + w * .32, 0), w * .34, LW * .6)                       # glowica


def figure(m, cx, cy, s, w=LW):
    """Popiersie jak w ikonach gry: glowa + ramiona."""
    circle(m, cx, cy - s * .55, s * .3, w)
    arc(m, cx, cy + s * .55, s * .62, 200, 340, w, ry=s * .62)


def swirl(m, cx, cy, r, a0=0, turns=1.2, w=LW * .8):
    pts = []
    n = 40
    for i in range(n + 1):
        t = i / n
        a = math.radians(a0 + 360 * turns * t)
        rr = r * (1 - .75 * t)
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    line(m, pts, w)


def hollow(m, limbs=(), heads=(), polys=(), lw=LW):
    """Postac/ksztalt jak w ikonach gry: grube konczyny i glowy jako sam kontur (zewnetrze - wnetrze).
    limbs: [(punkty, grubosc)], heads: [(cx, cy, r)], polys: [punkty] (wypelnione, kontur przez zwezenie)."""
    outer, inner = new(), new()
    for pts, wd in limbs:
        line(outer, pts, wd); line(inner, pts, max(wd - 2 * lw, 1))
    for cx, cy, r in heads:
        circle(outer, cx, cy, r); circle(inner, cx, cy, max(r - lw, 1))
    for pts in polys:
        poly(outer, pts)
        sh = Image.new("L", (S, S), 0); poly(sh, pts)
        sh = sh.filter(ImageFilter.GaussianBlur(lw * K * .6))
        inner.paste(Image.fromarray(np.maximum(np.asarray(inner), np.where(np.asarray(sh) > 250, 255, 0).astype(np.uint8))))
    o, i = np.asarray(outer) > 128, np.asarray(inner) > 128
    mm = np.where(o, 0, np.asarray(m))                      # postac zaslania to, co pod nia
    m.paste(Image.fromarray(np.maximum(mm, np.where(o & ~i, 255, 0)).astype(np.uint8)))


def card_hole(cx, cy, w, h, ang):
    """Maska bool obszaru karty (do zaslaniania pikseli ikony vanilli)."""
    t = Image.new("L", (S, S), 255)
    card(t, cx, cy, w, h, ang, None, 1, corner=False)
    return np.asarray(t) < 128


VAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "vanilla_src")


def vanilla(name, recolor=True):
    """Ikona gry (380 px, tools/icons/vanilla_src) -> (lum, alpha) w rozmiarze S do zlozenia z rysunkiem."""
    im = Image.open(os.path.join(VAN, name + ".png")).convert("RGBA").resize((S, S), Image.BICUBIC)
    a = np.asarray(im).astype(np.float32) / 255
    lum = a[..., :3].mean(-1)
    lum = np.clip(lum / max(np.percentile(lum[a[..., 3] > .3], 99.5), 1e-3), 0, 1)
    return lum, a[..., 3]


def keep_poly(shape, polys, feather=9):
    """Maska (0..1) fragmentu ikony vanilli, ktory zostaje; brzegi zmiekczone, zeby nie bylo widac ciecia."""
    k = Image.new("L", (S, S), 0)
    for p in polys:
        poly(k, p)
    k = k.filter(ImageFilter.GaussianBlur(feather * K))
    return np.asarray(k).astype(np.float32) / 255


def smoke(m, x, y, h, w=LW * .75, amp=18, phase=0):
    pts = [(x + amp * math.sin(phase + t * 4.2) * (0.3 + t), y - h * t) for t in np.linspace(0, 1, 30)]
    line(m, pts, w)


# ================================================================ rysunki (jeden pomysl = jedna funkcja)
def i_lacerating(m):  # Rozdanie: karta w locie + ciecie
    for dy, ln in ((-34, 120), (0, 165), (34, 110)):
        taper(m, 40, 270 + dy, 40 + ln, 270 + dy - ln * .62)
    card(m, 235, 150, 122, 172, -32, "spade")
    for i in range(3):
        taper(m, 175 + i * 30, 262 + i * 4, 290 + i * 26, 62 + i * 8, LW * 1.25, both=True)


def i_volley(m):  # Deszcz sztuczek: deszcz kart
    for cx, cy, a in ((110, 118, 28), (205, 92, 24), (300, 118, 30), (150, 232, 26), (255, 212, 22), (332, 300, 28), (88, 318, 30)):
        taper(m, cx - 70, cy - 95, cx - 12, cy - 18, LW * .85)
        card(m, cx, cy, 62, 88, a, "diamond", LW * .8, corner=False)


def i_aimed(m):  # Gwozdz programu: karta w srodku celownika
    circle(m, 190, 195, 150, LW * .8)
    for a in (0, 90, 180, 270):
        r = math.radians(a)
        line(m, [(190 + math.cos(r) * 122, 195 + math.sin(r) * 122), (190 + math.cos(r) * 186, 195 + math.sin(r) * 186)], LW)
    card(m, 190, 205, 112, 158, 0, "spade")
    for dx in (-70, -36, 36, 70):
        taper(m, 190 + dx * 1.7, 362, 190 + dx * .8, 290, LW * .65)  # dluzszy blysk (uwaga autora)


def i_split(m):  # Seria: karta odbija sie zygzakiem
    pts = [(40, 330), (130, 170), (205, 300), (285, 150), (335, 235)]
    for a, b in zip(pts, pts[1:]):
        line(m, [a, b], LW * .6)
    for p in pts[1:-1]:
        spark(m, p[0], p[1], 30)
    card(m, 318, 102, 78, 112, -20, "spade", LW * .9)


def i_detonator(m):  # Prestiz: sztylet w karte, wybuch
    rays(m, 185, 205, 95, 178, 16, phase=8)
    card(m, 185, 210, 120, 170, 8, "spade")
    stab(m, 200, 206, -50, 170)


def stab(m, x, y, ang, length, curve=0.0, w=34):
    """Sztylet wbity w karte: czubek schowany w karcie, w miejscu wbicia szczelina i pekniecia."""
    a = math.radians(ang); ux, uy = math.cos(a), math.sin(a)
    dagger(m, x, y, ang, length, w, curve)
    erase_circle(m, x, y, 9)
    nx, ny = -uy, ux
    line(m, [(x + nx * 26, y + ny * 26), (x - nx * 26, y - ny * 26)], LW * .55)     # szczelina
    for d in (-60, -20, 25, 65):
        r = math.radians(ang + 180 + d)
        taper(m, x + math.cos(r) * 52, y + math.sin(r) * 52, x + math.cos(r) * 18, y + math.sin(r) * 18, LW * .45)


def i_piercing(m):  # Przebicie: karta przebija linie celow
    taper(m, 15, 200, 290, 200, LW * 1.1)
    for x in (110, 190):
        ellipse(m, x, 200, 20, 72, LW * .8)
        erase_poly(m, [(x - 6, 150), (x + 6, 150), (x + 6, 188), (x - 6, 188)])
    card(m, 300, 200, 78, 112, -90, "spade", LW * .9)
    for dx, dy in ((-20, -50), (-35, 46), (-60, -30)):
        taper(m, 250 + dx, 200 + dy, 225 + dx, 200 + dy * 1.4, LW * .5)


def i_pinned(m):  # Przygwozdzony: lezaca postac, karta wbita
    line(m, [(20, 318), (360, 318)], LW * .6)
    circle(m, 80, 272, 30, LW)
    line(m, [(118, 280), (300, 286)], LW * 1.3)
    line(m, [(300, 286), (352, 268)], LW)
    line(m, [(300, 286), (350, 300)], LW)
    line(m, [(175, 280), (150, 242)], LW * .9)
    card(m, 205, 170, 80, 116, -12, "spade", LW * .9)
    for x in (150, 205, 260):
        taper(m, x - 10, 40, x - 2, 95, LW * .6)


def i_sleight(m):  # Przetasowanie: wachlarz + luk tasowania
    for i, a in enumerate((-36, -18, 0, 18, 36)):
        r = math.radians(a)
        card(m, 190 + 95 * math.sin(r), 285 - 95 * math.cos(r), 92, 132, -a, "spade" if i == 2 else "diamond", corner=(i == 2))
    arc(m, 190, 180, 120, 200, 340, LW * .75)
    arrowhead(m, 306, 150, 60, 30)
    spark(m, 62, 96, 22); spark(m, 330, 302, 18); spark(m, 300, 46, 14)


def i_sentinel(m):  # Odwrocenie uwagi: karta odbija cios miecza
    dagger(m, 205, 175, -135, 170)
    rays(m, 210, 175, 30, 70, 8, LW * .55, phase=20)
    card(m, 255, 240, 104, 148, -14, "spade")
    spark(m, 203, 172, 28)


def i_sentinel_spent(m):  # wyczerpane: karta rozdarta na dwie polowki
    full = new()
    card(full, 190, 200, 128, 180, -6, "spade")
    cut = [(100, 112), (150, 136), (136, 168), (196, 182), (180, 222), (285, 250)]  # linia rozdarcia
    upper = new()
    poly(upper, cut + [(380, 250), (380, 0), (100, 0)])
    f, u = np.asarray(full), np.asarray(upper) > 128
    for keep, (dx, dy, ang) in ((u, (14, -16, -6)), (~u, (-14, 16, 5))):
        half = Image.fromarray(np.where(keep, f, 0).astype(np.uint8))
        half = half.rotate(ang, center=(190 * K, 200 * K), resample=Image.BICUBIC, translate=(dx * K, dy * K))
        m.paste(Image.fromarray(np.maximum(np.asarray(m), np.asarray(half))))
    for p in ((70, 320), (315, 85), (330, 300)):
        spark(m, p[0], p[1], 13)


def i_umbral_step(m):  # Migniecie: karta-duch -> karta, luk przeskoku
    card(m, 100, 240, 90, 128, 8, "spade", LW * .75, dashed=True)
    card(m, 282, 220, 98, 140, -8, "spade")
    arc(m, 190, 205, 115, 205, 330, LW * .7, ry=110)
    arrowhead(m, 284, 128, 55, 30)
    for x, y, r in ((52, 150, 7), (150, 320, 6), (70, 330, 9), (140, 150, 5)):
        circle(m, x, y, r)


def i_vanish(m):  # Wyparowanie: karta rozwiewa sie w dym
    card(m, 170, 230, 116, 164, -6, "spade", LW * 1.05, dashed=True)
    smoke(m, 225, 150, 120, phase=0)
    smoke(m, 260, 190, 150, phase=1.5)
    smoke(m, 140, 140, 110, phase=3)
    swirl(m, 300, 70, 34, 30)
    swirl(m, 95, 60, 26, 200)
    for x, y, r in ((320, 200, 8), (300, 250, 6), (60, 220, 7)):
        circle(m, x, y, r)


def i_take_a_bow(m):  # Uklon: cylinder, z ktorego wyskakuje karta
    ellipse(m, 175, 300, 130, 34, LW)
    line(m, [(105, 296), (122, 170)], LW); line(m, [(245, 296), (228, 170)], LW)
    ellipse(m, 175, 168, 54, 16, LW * .9)
    line(m, [(112, 262), (238, 262)], LW * 1.6)
    card(m, 232, 100, 76, 108, -24, "spade", LW * .85)
    for p, r in (((95, 92), 22), ((320, 175), 18), ((150, 52), 12)):
        spark(m, p[0], p[1], r)
    arc(m, 205, 170, 70, 230, 300, LW * .55)


def i_grand_finale(m):  # Wielki final: trzy karty w wachlarzu, fajerwerki
    rays(m, 190, 210, 110, 182, 18, phase=-90)
    for a, kind in ((-24, "diamond"), (0, "spade"), (24, "heart")):
        r = math.radians(a)
        card(m, 190 + 70 * math.sin(r), 250 - 70 * math.cos(r), 94, 134, -a, kind, corner=(a == 0))
    for p, r in (((60, 70), 18), ((320, 70), 18), ((40, 330), 12), ((345, 320), 12)):
        spark(m, p[0], p[1], r)


def i_tempo(m):  # Rytm: klepsydra + dwie karty na start tury
    poly(m, [(60, 60), (200, 60), (200, 74), (60, 74)]); poly(m, [(60, 316), (200, 316), (200, 330), (60, 330)])
    line(m, [(80, 74), (80, 110), (130, 195), (80, 280), (80, 316)], LW * .9)
    line(m, [(180, 74), (180, 110), (130, 195), (180, 280), (180, 316)], LW * .9)
    poly(m, [(96, 300), (164, 300), (130, 250)])
    line(m, [(130, 200), (130, 248)], LW * .4)
    card(m, 272, 230, 72, 104, -10, "diamond", LW * .8, corner=False)
    card(m, 300, 145, 72, 104, -18, "diamond", LW * .8, corner=False)
    chevron(m, 312, 64, 24, LW * .8)


def i_moc(m):  # Atut: karta-atut z korona, blysk ostrza
    rays(m, 190, 195, 120, 176, 8, LW * .7, phase=22.5, alt=.7)
    card(m, 190, 200, 128, 180, 0, "crown", pipscale=1.15)
    taper(m, 268, 120, 330, 58, LW, both=True)
    taper(m, 112, 280, 50, 342, LW, both=True)


def _mask(m, cx, cy, s, ang, smile):
    lay = new()
    ellipse(lay, cx, cy, s * .62, s * .78, LW * .9)
    for sx in (-1, 1):
        ex = cx + sx * s * .25
        if smile:
            arc(lay, ex, cy - s * .12, s * .14, 200, 340, LW * .7)
        else:
            arc(lay, ex, cy - s * .28, s * .14, 20, 160, LW * .7)
    if smile:
        arc(lay, cx, cy + s * .12, s * .3, 20, 160, LW * .8)
    else:
        arc(lay, cx, cy + s * .48, s * .28, 200, 340, LW * .8)
    lay = lay.rotate(ang, center=(cx * K, cy * K), resample=Image.BICUBIC)
    hole = new(); ellipse(hole, cx, cy, s * .62, s * .78, fill=255)
    hole = hole.rotate(ang, center=(cx * K, cy * K), resample=Image.BICUBIC)
    mm = np.where(np.asarray(hole) > 128, 0, np.asarray(m))
    m.paste(Image.fromarray(np.maximum(mm, np.asarray(lay)).astype(np.uint8)))


def i_showman(m):  # Mistrz ceremonii: maski teatralne
    _mask(m, 140, 200, 175, 14, smile=False)
    _mask(m, 245, 185, 175, -14, smile=True)
    spark(m, 325, 62, 22); spark(m, 55, 325, 16)


def i_audience(m):  # Oklaski: karta wznosi sie znad pokonanego (czaszka), owacja
    circle(m, 190, 285, 46, LW * .9)
    circle(m, 172, 282, 11); circle(m, 208, 282, 11)
    line(m, [(170, 330), (210, 330)], LW * .8)
    card(m, 190, 128, 82, 118, 0, "spade", LW * .85)
    for x in (130, 250):
        taper(m, x, 250, x, 190, LW * .6)
    for sx in (-1, 1):
        for r in (60, 90):
            arc(m, 190 + sx * 140, 150, r * .5, 120 if sx < 0 else -60, 240 if sx < 0 else 60, LW * .6, ry=r * .7)


def i_curtain(m):  # Podniesienie kurtyny: kurtyna rozsunieta, tarcza
    for x in range(30, 360, 50):
        arc(m, x + 25, 40, 25, 0, 180, LW * .8, ry=18)
    line(m, [(30, 40), (355, 40)], LW * .8)
    for sx in (-1, 1):
        tie = (190 + sx * 128, 200)
        for f in (0, 1, 2):
            top = (190 + sx * (165 - f * 32), 48)
            bot = (190 + sx * (172 - f * 26), 350)
            pts = [(top[0] + (tie[0] - top[0]) * t + sx * 10 * math.sin(t * math.pi) * (f - 1), top[1] + (tie[1] - top[1]) * t) for t in np.linspace(0, 1, 10)]
            pts += [(tie[0] + (bot[0] - tie[0]) * t, tie[1] + (bot[1] - tie[1]) * t ** .8) for t in np.linspace(0, 1, 10)[1:]]
            line(m, pts, LW * (.9 if f != 1 else .55))
        line(m, [(tie[0] - 22, tie[1] - 8), (tie[0] + 22, tie[1] + 8)], LW * 1.1)
    poly(m, [(140, 150), (240, 150), (240, 230), (190, 300), (140, 230)])
    erase_poly(m, [(152, 162), (228, 162), (228, 226), (190, 282), (152, 226)])
    pip(m, "spade", 190, 212, 52)


def i_grand_show(m):  # Wielki pokaz: reflektor, gwiazda, cztery karty
    line(m, [(160, 30), (60, 300)], LW * .7); line(m, [(220, 30), (320, 300)], LW * .7)
    ellipse(m, 190, 305, 130, 32, LW * .8)
    ellipse(m, 190, 30, 30, 10, LW * .7)
    spark(m, 190, 175, 70)
    for i, a in enumerate((-30, -10, 10, 30)):
        r = math.radians(a)
        card(m, 190 + 210 * math.sin(r), 460 - 210 * math.cos(r) - 20, 46, 64, -a * 1.5, "diamond", LW * .6, corner=False)


def i_long_show(m):  # Bis: karta w kolowej strzalce (powtorka)
    arc(m, 190, 195, 140, 120, 400, LW * .9)
    a = math.radians(120)
    arrowhead(m, 190 + 140 * math.cos(a), 195 + 140 * math.sin(a), 120 + 95, 40)
    card(m, 190, 195, 96, 138, -8, "heart")


def i_quick_tricks(m):  # Szybkie sztuczki: karta + blyskawica
    for dy, x0 in ((-50, 70), (0, 20), (50, 60)):
        taper(m, x0, 200 + dy, 200, 200 + dy)                   # smugi dochodza do karty (uwaga autora)
    card(m, 220, 195, 116, 164, -12, "spade")
    poly(m, [(300, 30), (232, 170), (282, 170), (210, 360), (330, 145), (278, 145), (340, 30)])
    erase_poly(m, [(312, 46), (256, 160), (300, 160), (258, 280), (308, 160), (264, 160), (322, 46)])


def i_last_trick(m):  # Podwiniete rekawy: pusta talia (karta-duch) -> przewaga
    card(m, 190, 235, 112, 160, 0, "spade", LW * .8, dashed=True)
    chevron(m, 190, 95, 56, LW * 1.1)
    chevron(m, 190, 40, 56, LW * 1.1)
    for p in ((60, 140), (322, 150)):
        spark(m, p[0], p[1], 18)


def i_ace(m):  # As w rekawie: as pik wysuwa sie zza mankietu
    card(m, 200, 160, 120, 172, -10, "spade", pipscale=1.25)
    erase_poly(m, [(0, 228), (380, 228), (380, 380), (0, 380)])
    line(m, [(25, 240), (355, 240)], LW * 1.1)
    line(m, [(25, 300), (355, 300)], LW * 1.1)
    circle(m, 110, 270, 14); circle(m, 270, 270, 14)
    for x in (60, 160, 220, 320):
        line(m, [(x, 256), (x + 8, 286)], LW * .4)


def i_ladder(m):  # Owacja na stojaco: trzy karty w kregu zwrotu
    for i in range(3):
        a0 = -90 + i * 120
        arc(m, 190, 200, 130, a0 + 32, a0 + 92, LW * .8)
        a = math.radians(a0 + 92)
        arrowhead(m, 190 + 130 * math.cos(a), 200 + 130 * math.sin(a), a0 + 92 + 90, 32)
        b = math.radians(a0)
        card(m, 190 + 130 * math.cos(b), 200 + 130 * math.sin(b), 62, 88, -(a0 + 90), ("spade", "diamond", "heart")[i], LW * .7, corner=False)
    spark(m, 190, 200, 46)


def i_shield_of_tricks(m):  # Dym i lustra: lustro z karta, dym
    ellipse(m, 205, 175, 105, 140, LW * 1.1)
    ellipse(m, 205, 175, 82, 116, LW * .5)
    card(m, 205, 175, 70, 100, 0, "spade", LW * .75, corner=False)
    line(m, [(205, 318), (205, 360)], LW); line(m, [(160, 360), (250, 360)], LW)
    smoke(m, 70, 360, 220, phase=0.5, amp=24)
    smoke(m, 40, 300, 140, phase=2, amp=16)
    swirl(m, 330, 80, 28, 0)


def i_shadow_archer(m):  # Zgaszone swiatlo: zgaszona swieca, dym, karta w cieniu
    card(m, 270, 250, 86, 124, -14, "spade", LW * .8, corner=False)
    line(m, [(110, 345), (110, 185)], LW); line(m, [(190, 345), (190, 185)], LW)
    line(m, [(85, 345), (215, 345)], LW)
    line(m, [(110, 185), (130, 198), (150, 186), (170, 200), (190, 185)], LW * .8)
    line(m, [(150, 190), (150, 160)], LW * .6)
    smoke(m, 150, 150, 120, phase=0, amp=20)
    swirl(m, 175, 40, 22, 90)


def i_fabled(m):  # Sokole oko: oko z zrenica-karo, celownik
    arc(m, 190, 300, 200, 228, 312, LW, ry=180)
    arc(m, 190, 90, 200, 48, 132, LW, ry=180)
    circle(m, 190, 195, 60, LW * .9)
    pip(m, "diamond", 190, 195, 80)
    for a in (0, 90, 180, 270):
        r = math.radians(a)
        line(m, [(190 + math.cos(r) * 150, 195 + math.sin(r) * 150), (190 + math.cos(r) * 185, 195 + math.sin(r) * 185)], LW)


def i_mastery(m):  # Mistrzostwo trikow: talia + strzalki w gore
    for i in range(3):
        card(m, 150 + i * 26, 250 - i * 26, 100, 140, 0, "spade" if i == 2 else None, LW * .8, corner=(i == 2))
    for i, y in enumerate((170, 110, 50)):
        chevron(m, 310, y, 34, LW * .9)


def i_mastery_crown(m):  # Mistrzostwo trikow (autor 2026-12-04): talia, na niej korona o trzech ostrych zebach
    for i in range(3):
        card(m, 166 + i * 22, 262 - i * 14, 140, 192, 0, "spade" if i == 2 else None, LW * .9, corner=False)
    crown = [(98, 176), (98, 82), (146, 128), (194, 30), (242, 128), (290, 82), (290, 176)]
    erase_poly(m, [(x, y + (8 if y > 150 else 0)) for x, y in crown])
    line(m, crown + [(98, 176)], LW)
    line(m, [(112, 156), (276, 156)], LW * .7)

def i_short_rest(m):  # Oddech: ksiezyc nad odlozonymi kartami
    circle(m, 115, 110, 78)
    erase_circle(m, 150, 88, 70)
    for p, r in (((250, 60), 16), ((310, 120), 12), ((215, 135), 9)):
        spark(m, p[0], p[1], r)
    card(m, 160, 280, 96, 136, 72, "diamond", LW * .8, corner=False)
    card(m, 245, 285, 96, 136, 96, "spade", LW * .8, corner=False)


def i_tricks(m):  # Zasob Triki: pojedyncza karta pik
    card(m, 190, 190, 210, 300, 0, "spade", LW * 1.5, pipscale=1.1)


# ---------------------------------------------------------------- runda 4 (uwagi autora 2026-12-03)
def c_short_rest(m):  # Oddech: piec linii i nuty z Song of Rest (vanilla), zamiast siedzacej postaci karta
    lum, al = vanilla("Action_Bard_SongOfRest")
    keep = keep_poly(None, [[(-20, -20), (206, -20), (206, 188), (-20, 188)], [(300, -20), (400, -20), (400, 172), (300, 172)]])
    cx, cy, w, h, a = 255, 215, 128, 182, -8
    keep *= ~card_hole(cx, cy, w, h, a)
    card(m, cx, cy, w, h, a, "heart")
    return {"van": (lum * keep, al * keep)}


def c_tempo(m):  # Rytm: Haste (vanilla) - smugi zostaja, zamiast buta karty, mala strzalka w gore
    lum, al = vanilla("Spell_Transmutation_Haste")
    keep = keep_poly(None, [[(-20, -20), (200, -20), (200, 400), (-20, 400)]])
    keep *= 1 - keep_poly(None, [[(80, 186), (132, 180), (250, 262), (226, 300), (150, 262)]], 6)   # skos buta
    for cx, cy, a in ((248, 112, -26), (282, 214, -20)):
        card(m, cx, cy, 104, 148, a, "diamond", LW * .9, corner=False)
    line(m, [(292, 366), (292, 262)], LW * .8)                       # strzalka wchodzi na karte
    arrowhead(m, 292, 244, -90, 30)
    return {"van": (lum * keep, al * keep)}


def c_teleporting(m):  # Strzal teleportujacy: Shadow Step (vanilla) przemalowany na turkus + karta w smugach
    lum, al = vanilla("Action_Monk_ShadowStep")
    cx, cy, w, h, a = 92, 262, 84, 120, 14
    hole = card_hole(cx, cy, w, h, a)
    card(m, cx, cy, w, h, a, "diamond", LW * .85, corner=False)
    return {"van": (np.where(hole, 0, lum), np.where(hole, 0, al))}


def i_teleport_door(m):  # Strzal teleportujacy (wybor autora 2026-12-10, wariant B2): karta-drzwi z postacia, karta-duch i smugi
    card(m, 74, 286, 64, 92, 14, "diamond", LW * .65, dashed=True)              # karta-duch: skad cel zniknal
    for x0, y0, x1, y1 in ((110, 238, 168, 214), (114, 278, 170, 262), (108, 318, 168, 310)):
        taper(m, x0, y0, x1, y1, LW * .75)
    rays(m, 248, 196, 139, 175, 14, LW * .45, phase=10)                        # blysk przejscia
    card(m, 248, 196, 150, 224, -6, None, LW * 1.1)                             # karta-drzwi
    card(m, 248, 196, 120, 188, -6, None, LW * .4, solid=False)                 # otwor drzwi
    circle(m, 246, 150, 30, LW * .9)                                            # postac w progu
    arc(m, 246, 262, 62, 200, 340, LW * .9, ry=66)


MAIMED_LEG = [(150, 24), (124, 104), (128, 160), (150, 214), (164, 262), (156, 300), (160, 344), (322, 344), (326, 320),
              (294, 296), (240, 270), (232, 230), (226, 140), (234, 24)]   # podudzie z lydka + but z obcasem (profil, palce w prawo)


def i_maimed(m):  # Okaleczenie (wybor autora 2026-12-10, wariant A, wzor: vanilla Hamstring Shot): karta wbita od tylu w sciegno,
    #               ciecia na lydce, smugi ruchu urwane w polowie (-50% ruchu)
    card(m, 96, 168, 84, 120, 62, "spade", LW * .85)                            # karta pod noga: polowa schowana w lydce
    hollow(m, polys=[[(x + 26, y) for x, y in MAIMED_LEG]], lw=LW * .9)
    line(m, [(184, 236), (260, 232)], LW * .6)                                  # cholewa buta
    line(m, [(184, 316), (222, 316)], LW * .5)                                  # obcas
    for i in range(3):
        taper(m, 140 + i * 10, 120 + i * 26, 196 + i * 10, 92 + i * 26, LW * .85, both=True)
    for y, ln in ((262, 64), (300, 52), (338, 40)):
        taper(m, 22, y, 22 + ln, y, LW * .7)
        circle(m, 22 + ln + 16, y, 5)


def c_umbral_raw(m):  # Migniecie II/III: Shadow Step bez zmian + kwadracik
    return {"raw": Image.open(os.path.join(VAN, "Action_Monk_ShadowStep.png")).convert("RGBA").resize((S, S), Image.LANCZOS)}


def i_pinned2(m):  # Przygwozdzony: but przybity do ziemi wbita karta, peknieca
    hollow(m, polys=[[(110, 50), (192, 50), (194, 226), (252, 244), (300, 266), (320, 296), (320, 318), (106, 318)]])
    line(m, [(108, 84), (194, 84)], LW * .8)                                    # wywiniecie cholewki
    card(m, 236, 236, 76, 110, -12, "spade", LW * .9)
    line(m, [(20, 326), (360, 326)], LW * .7)
    for pts in ([(244, 332), (220, 356), (228, 372)], [(256, 332), (296, 352), (336, 350)], [(236, 332), (176, 356)]):
        line(m, pts, LW * .45)
    for a in (-160, -125, -55, -20):
        r = math.radians(a)
        taper(m, 236 + math.cos(r) * 125, 236 + math.sin(r) * 125, 236 + math.cos(r) * 88, 236 + math.sin(r) * 88, LW * .55)


def i_vanish2(m):  # Wyparowanie: postac rozsypuje sie w karty, ktore odlatuja
    hollow(m, polys=[[(50, 390), (66, 280), (100, 238), (150, 226), (200, 238), (234, 280), (250, 390)]], heads=[(150, 150, 50)])
    erase_poly(m, [(212, 60), (380, 60), (380, 380), (240, 380), (222, 330), (248, 290), (214, 250), (236, 205), (190, 165), (214, 120)])
    for cx, cy, a, s in ((256, 168, -20, .95), (290, 246, 15, .8), (312, 130, -35, .66), (344, 200, 25, .52), (346, 76, -10, .42), (272, 318, -30, .56)):
        card(m, cx, cy, 52 * s, 74 * s, a, "spade" if s > .8 else None, LW * .7, corner=False)
    for x, y, r in ((215, 210, 6), (290, 290, 5), (355, 140, 5), (320, 40, 6)):
        circle(m, x, y, r)


def i_take_a_bow2(m):  # Uklon: postac w glebokim uklonie, cylinder w odsunietej rece, karta spada
    hollow(m, limbs=[([(236, 196), (232, 352)], 40), ([(258, 196), (272, 352)], 40),
                     ([(250, 192), (146, 226)], 62),
                     ([(150, 232), (146, 292), (180, 312)], 30),
                     ([(170, 214), (236, 142), (296, 112)], 30)],
           heads=[(104, 256, 30)])
    line(m, [(210, 356), (296, 356)], LW * .6)
    # cylinder w rece
    poly(m, [(286, 46), (336, 40), (342, 92), (292, 98)]); erase_poly(m, [(298, 56), (326, 52), (330, 84), (302, 88)])
    line(m, [(276, 104), (356, 94)], LW)
    card(m, 72, 150, 56, 80, 28, "spade", LW * .7, corner=False)
    for p, r in (((140, 80), 16), ((44, 300), 12)):
        spark(m, p[0], p[1], r)


def i_showman2(m):  # Mistrz ceremonii (jak Panache): postac z rozlozonymi rekami, wachlarze kart, promienie
    rays(m, 190, 175, 150, 185, 24, LW * .6, phase=-90)
    hollow(m, limbs=[([(190, 135), (190, 245)], 66),
                     ([(170, 150), (120, 128), (78, 92)], 32), ([(210, 150), (260, 128), (302, 92)], 32),
                     ([(180, 240), (140, 345)], 38), ([(200, 240), (240, 345)], 38)],
           heads=[(190, 92, 34)])
    for sx in (-1, 1):
        for i, a in enumerate((-28, 0, 28)):
            r = math.radians(a + sx * 15)
            card(m, 190 + sx * 118 + 40 * math.sin(r), 70 - 40 * math.cos(r) + 10, 40, 58, -(a + sx * 15), None, LW * .6, corner=False)


def i_curtain2(m):  # Podniesienie kurtyny: kurtyny sie rozchylaja, w swietle karta z sercem
    rays(m, 190, 205, 70, 110, 12, LW * .55, phase=0)
    card(m, 190, 210, 100, 142, 0, "heart")
    for sx in (-1, 1):
        x0 = 190 + sx * 175
        pts = [(x0, 20), (190 + sx * 70, 20), (190 + sx * 112, 150), (190 + sx * 118, 200), (190 + sx * 100, 360), (x0, 360)]
        hollow(m, polys=[pts])
        for f in (.35, .65):
            line(m, [(x0 + (190 + sx * 70 - x0) * f, 30), (190 + sx * (112 + 63 * (1 - f) * .9), 190), (x0 + (190 + sx * 100 - x0) * f, 350)], LW * .5)
        line(m, [(190 + sx * 100, 196), (190 + sx * 150, 214)], LW)
    for x in range(30, 360, 54):
        arc(m, x + 27, 22, 27, 0, 180, LW * .8, ry=20)


def i_long_show2(m):  # Bis: klepsydra na tle trzech kart (dluzszy czas)
    for i, a in enumerate((-30, 0, 30)):
        r = math.radians(a)
        card(m, 190 + 150 * math.sin(r), 300 - 150 * math.cos(r), 80, 114, -a, ("diamond", "spade", "heart")[i], LW * .75, corner=False)
    erase_poly(m, [(100, 180), (280, 180), (212, 268), (280, 360), (100, 360), (168, 268)])
    line(m, [(122, 192), (124, 212), (178, 268), (124, 324), (122, 344)], LW * .9)
    line(m, [(258, 192), (256, 212), (202, 268), (256, 324), (258, 344)], LW * .9)
    line(m, [(104, 186), (276, 186)], LW * 1.1); line(m, [(104, 354), (276, 354)], LW * 1.1)
    poly(m, [(145, 340), (235, 340), (190, 300)])
    line(m, [(190, 275), (190, 300)], LW * .4)


def i_quick_tricks2(m):  # Szybkie sztuczki: coraz wieksze karty w szybkiej serii (narzut 1, 2, 4, 8)
    for i, (cx, cy, s) in enumerate(((52, 296, .42), (114, 250, .6), (196, 192, .82), (300, 122, 1.08))):
        for dy in (-22 * s, 22 * s):
            taper(m, cx - 62 * s - 22, cy + dy + 12 * s, cx - 46 * s, cy + dy + 6 * s, LW * .5)
        card(m, cx, cy, 80 * s, 116 * s, -12, "spade" if i == 3 else None, LW * (.55 + .35 * s), corner=(i == 3))


def i_ace2(m):  # As w rekawie (Ace in the Hole): wielki as pik w blasku, litery A w rogach
    rays(m, 190, 195, 130, 182, 16, LW * .6, phase=-90)
    lay = new()
    card(lay, 190, 195, 150, 214, 0, "spade", pipscale=1.15, corner=False)
    for x, y, f in ((128, 118, 1), (252, 272, -1)):
        line(lay, [(x - 14 * f, y + 20 * f), (x, y - 20 * f), (x + 14 * f, y + 20 * f)], LW * .6)
        line(lay, [(x - 8 * f, y + 7 * f), (x + 8 * f, y + 7 * f)], LW * .5)
    lay = lay.rotate(8, center=(190 * K, 195 * K), resample=Image.BICUBIC)
    hole = Image.new("L", (S, S), 255); card(hole, 190, 195, 150, 214, 8, None, 1, corner=False)
    mm = np.where(np.asarray(hole) < 128, 0, np.asarray(m))
    m.paste(Image.fromarray(np.maximum(mm, np.asarray(lay)).astype(np.uint8)))
    spark(m, 58, 66, 18); spark(m, 326, 318, 16)


def i_shield_of_tricks2(m):  # Dym i lustra (Shield of Tricks): tarcza z wachlarza kart
    sh = [(70, 52), (310, 52), (310, 190), (190, 350), (70, 190)]
    hollow(m, polys=[sh], lw=LW * 1.1)
    for i, a in enumerate((-26, 0, 26)):
        r = math.radians(a)
        card(m, 190 + 80 * math.sin(r), 262 - 80 * math.cos(r), 82, 118, -a, ("diamond", "spade", "heart")[i], LW * .75, corner=False)


def i_fabled2(m):  # Sokole oko (Fabled Huntress): glowa sokola z profilu, haczykowaty dziob, oko-karo
    line(m, [(132, 128), (190, 96), (262, 98), (316, 140), (338, 220), (334, 360)], LW)       # czolo, ciemie, kark
    line(m, [(132, 128), (92, 140), (58, 170), (50, 204), (64, 230)], LW)                      # gorna szczeka z hakiem
    line(m, [(64, 230), (82, 206), (112, 200), (140, 206)], LW * .8)                          # spod dzioba
    line(m, [(96, 222), (138, 232), (170, 246)], LW * .7)                                      # zuchwa
    line(m, [(170, 246), (196, 300), (204, 360)], LW)                                          # gardlo
    line(m, [(140, 150), (186, 136), (230, 150)], LW * .8)                                     # brew
    circle(m, 186, 172, 26, LW * .7)
    pip(m, "diamond", 186, 172, 34)
    taper(m, 200, 238, 188, 196, LW * 1.3)                                                     # pasek pod okiem
    line(m, [(250, 210), (288, 262), (294, 330)], LW * .5)
    spark(m, 330, 54, 26); spark(m, 364, 104, 12)


def i_last_trick2(m):  # Podwiniete rekawy: z otworu podwinietego rekawa wyskakuje ostatnia karta
    ux, uy = .7071, -.7071                                                   # os rekawa (w gore w prawo)
    nx, ny = .7071, .7071
    ex, ey = 176, 214                                                        # srodek otworu mankietu
    for sgn in (-1, 1):
        line(m, [(ex - ux * 260 + sgn * nx * 58, ey - uy * 260 + sgn * ny * 58), (ex + sgn * nx * 64, ey + sgn * ny * 64)], LW)
    for t in (34, 62):                                                       # podwiniecie: dwa pasy
        line(m, [(ex - ux * t + nx * 70, ey - uy * t + ny * 70), (ex - ux * t - nx * 70, ey - uy * t - ny * 70)], LW * .8)
    lay = new(); ellipse(lay, ex, ey, 30, 68, LW)
    m.paste(Image.fromarray(np.maximum(np.asarray(m), np.asarray(lay.rotate(45, center=(ex * K, ey * K), resample=Image.BICUBIC)))))
    for d in (-26, 0, 26):
        taper(m, ex + nx * d + ux * 20, ey + ny * d + uy * 20, ex + nx * d + ux * 70, ey + ny * d + uy * 70, LW * .5)
    card(m, 282, 100, 84, 120, -40, "spade", LW * .9)
    for p, r in (((340, 210), 18), ((196, 60), 14), ((352, 30), 10)):
        spark(m, p[0], p[1], r)


# ---------------------------------------------------------------- runda 5: warianty do wyboru (A/B)
def i_pinned_a(m):  # Przygwozdzony A: numer z rzucaniem nozy - postac przy tarczy, karty wbite wokol konturu
    circle(m, 190, 200, 172, LW * .6)
    hollow(m, limbs=[([(190, 130), (190, 236)], 62),
                     ([(172, 150), (118, 136), (86, 96)], 28), ([(208, 150), (262, 136), (294, 96)], 28),
                     ([(180, 232), (150, 330)], 34), ([(200, 232), (230, 330)], 34)],
           heads=[(190, 92, 30)])
    for cx, cy, a in ((190, 36, 0), (66, 136, 30), (314, 136, -30), (110, 270, -10), (270, 270, 10), (190, 330, 0)):
        card(m, cx, cy, 34, 48, a, None, LW * .55, corner=False)


def i_pinned_b(m):  # Przygwozdzony B: lezaca postac, rekawy i peleryna przybite do ziemi kartami
    line(m, [(14, 300), (366, 300)], LW * .6)
    hollow(m, limbs=[([(110, 262), (290, 266)], 58), ([(290, 266), (352, 254)], 30), ([(290, 270), (350, 288)], 30),
                     ([(150, 252), (130, 196)], 28), ([(214, 254), (238, 196)], 28)], heads=[(64, 254, 32)])
    for cx, cy, a in ((128, 170, 12), (242, 170, -12), (340, 232, -8)):
        card(m, cx, cy, 52, 74, a, "spade", LW * .65, corner=False)
        line(m, [(cx - 16, cy + 44), (cx - 24, cy + 52)], LW * .35); line(m, [(cx + 16, cy + 44), (cx + 24, cy + 52)], LW * .35)
    for x in (100, 190, 280):
        taper(m, x, 70, x + 10, 118, LW * .5)


def _top_hat(m, cx, cy, s, ang=0):
    lay = new()
    hollow(lay, polys=[[(cx - 42 * s, cy - 110 * s), (cx + 42 * s, cy - 110 * s), (cx + 48 * s, cy), (cx - 48 * s, cy)]])
    line(lay, [(cx - 50 * s, cy - 26 * s), (cx + 50 * s, cy - 26 * s)], LW * 1.3 * s)
    ellipse(lay, cx, cy + 4 * s, 92 * s, 20 * s, LW * s)
    lay = lay.rotate(ang, center=(cx * K, cy * K), resample=Image.BICUBIC)
    m.paste(Image.fromarray(np.maximum(np.asarray(m), np.asarray(lay))))


def i_bow_a(m):  # Uklon A: uchylony cylinder - kapelusz uniesiony w gore, z niego wylatuje karta
    _top_hat(m, 200, 250, 1.25, 18)
    card(m, 70, 74, 62, 88, 30, "spade", LW * .75)
    for d in (0, 26):
        taper(m, 168 - d, 160 + d, 112 - d, 118 + d, LW * .5)
    for p, r in (((300, 70), 20), ((60, 220), 14), ((330, 160), 10)):
        spark(m, p[0], p[1], r)


def i_bow_b(m):  # Uklon B: cylinder do gory dnem, wyskakuje z niego karta (sztuczka za darmo)
    lay = new(); _top_hat(lay, 190, 220, 1.3, 0)
    m.paste(Image.fromarray(np.maximum(np.asarray(m), np.asarray(ImageOps.flip(lay)).astype(np.uint8))))
    card(m, 196, 96, 80, 114, -10, "spade", LW * .85)
    for dx in (-60, 60):
        taper(m, 190 + dx, 150, 190 + dx * 1.4, 90, LW * .5)
    for p, r in (((70, 60), 18), ((320, 50), 14), ((330, 150), 10)):
        spark(m, p[0], p[1], r)


def i_shield_a(m):  # Dym i lustra A: okragla tarcza z kart ulozonych promieniscie
    circle(m, 190, 195, 160, LW)
    for i in range(8):
        a = i * 45
        r = math.radians(a - 90)
        card(m, 190 + 92 * math.cos(r), 195 + 92 * math.sin(r), 52, 76, -a, None, LW * .6, corner=False)
    circle(m, 190, 195, 42, LW * .8)
    pip(m, "spade", 190, 195, 46)


def i_shield_b(m):  # Dym i lustra B: postac za bariera z kart (jak tarcza czaru Shield)
    hollow(m, limbs=[([(80, 400), (110, 290), (170, 262), (230, 290), (260, 400)], 40)], heads=[(170, 200, 44)])
    for i, (cx, cy) in enumerate(((282, 96), (300, 196), (282, 296))):
        card(m, cx, cy, 72, 104, (12, 0, -12)[i], ("diamond", "spade", "heart")[i], LW * .8, corner=False)
    for y in (146, 246):
        line(m, [(330, y), (350, y)], LW * .4)
    for p, r in (((60, 60), 16), ((362, 30), 10)):
        spark(m, p[0], p[1], r)


def i_last_a(m):  # Podwiniete rekawy A: wachlarz pustych kart (duchy), jedna - ostatnia - swieci wyzej
    for i, a in enumerate((-48, -24, 24, 48)):
        r = math.radians(a)
        card(m, 190 + 170 * math.sin(r), 370 - 170 * math.cos(r), 74, 106, -a, None, LW * .6, dashed=True, corner=False)
    card(m, 190, 140, 100, 142, 0, "spade")
    for p, r in (((110, 70), 16), ((270, 70), 16)):
        spark(m, p[0], p[1], r)
    chevron(m, 190, 346, 26, LW * .7); chevron(m, 190, 318, 26, LW * .7)


def i_last_b(m):  # Podwiniete rekawy B: otwarte puste pudelko talii, z ktorego wyskakuje ostatnia karta
    hollow(m, polys=[[(96, 220), (284, 220), (284, 352), (96, 352)]])
    line(m, [(96, 220), (60, 168), (240, 168), (284, 220)], LW * .8)           # otwarte wieczko
    pip(m, "spade", 190, 290, 46)
    card(m, 200, 118, 86, 122, -14, "spade", LW * .85)
    for dx in (-34, 0, 34):
        taper(m, 190 + dx, 210, 196 + dx * 1.2, 178, LW * .45)
    for p, r in (((60, 70), 16), ((330, 80), 18)):
        spark(m, p[0], p[1], r)


def i_huntress_a(m):  # Sokole oko A: k20 z karo na sciance, blysk krytyka
    pts = [(190 + 150 * math.cos(math.radians(-90 + i * 60)), 200 + 150 * math.sin(math.radians(-90 + i * 60))) for i in range(6)]
    line(m, pts + [pts[0]], LW)
    tri = [(190, 112), (276, 252), (104, 252)]
    line(m, tri + [tri[0]], LW * .8)
    for k, t in ((0, 0), (1, 1), (2, 1), (3, 2), (4, 2), (5, 0)):
        line(m, [pts[k], tri[t]], LW * .55)
    pip(m, "diamond", 190, 206, 64)
    spark(m, 334, 46, 26); spark(m, 360, 104, 12)


def i_huntress_b(m):  # Sokole oko B: sierp ksiezyca lowczyni, karta i gwiazda krytyka
    circle(m, 160, 190, 150)
    erase_circle(m, 220, 160, 140)
    card(m, 250, 220, 96, 138, -12, "diamond", LW * .9)
    spark(m, 290, 60, 34); spark(m, 344, 120, 14); spark(m, 70, 340, 12)


# ---------------------------------------------------------------- runda 6
def i_sentinel_b(m):  # Odwrocenie uwagi: wygiety sztylet zatrzymany na krawedzi karty, iskra w punkcie styku
    card(m, 255, 240, 104, 148, -14, "spade")
    tx, ty = 250, 160                                   # punkt na gornej krawedzi karty
    dagger(m, tx - 6, ty - 6, -135, 170, 40, 3.2)
    rays(m, tx, ty, 22, 58, 8, LW * .5, phase=20)
    spark(m, tx, ty, 24)


def _persp(src, quad, box=(0, 0, 380, 380)):
    """Przeksztalc maske (S x S) tak, by prostokat box (px 380) trafil w czworokat quad (px 380, kolejno LG, PG, PD, LD)."""
    dst = [(x * K, y * K) for x, y in quad]
    x0, y0, x1, y1 = box
    srcp = [(x0 * K, y0 * K), (x1 * K, y0 * K), (x1 * K, y1 * K), (x0 * K, y1 * K)]
    A, B = [], []
    for (x, y), (u, v) in zip(dst, srcp):
        A.append([x, y, 1, 0, 0, 0, -u * x, -u * y]); B.append(u)
        A.append([0, 0, 0, x, y, 1, -v * x, -v * y]); B.append(v)
    c = np.linalg.solve(np.array(A, float), np.array(B, float))
    return src.transform((S, S), Image.PERSPECTIVE, tuple(c), Image.BICUBIC)


def i_pinned_nails(m):  # Przygwozdzony: karta lezaca na ziemi, przybita trzema gwozdziami
    flat = new()
    card(flat, 190, 190, 200, 284, 0, "spade", LW * 1.3, pipscale=.7, corner=False)
    quad = [(112, 146), (268, 146), (344, 322), (36, 322)]
    m.paste(Image.fromarray(np.maximum(np.asarray(m), np.asarray(_persp(flat, quad, (90, 48, 290, 332))))))
    def at(u, v):  # punkt na karcie (u, v w 0..1)
        top = (quad[0][0] + (quad[1][0] - quad[0][0]) * u, quad[0][1])
        bot = (quad[3][0] + (quad[2][0] - quad[3][0]) * u, quad[3][1])
        return (top[0] + (bot[0] - top[0]) * v, top[1] + (bot[1] - top[1]) * v)
    for u, v in ((.24, .74), (.76, .74), (.5, .2)):
        x, y = at(u, v)
        lay = new(); line(lay, [(x, y), (x, y - 44)], LW * .5); ellipse(lay, x, y - 47, 24, 6, fill=255)
        halo = np.asarray(lay.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(4 * K))) > 20
        m.paste(Image.fromarray(np.maximum(np.where(halo, 0, np.asarray(m)), np.asarray(lay)).astype(np.uint8)))  # gwozdz odciety od tla
        for d in (-1, 1):
            taper(m, x + d * 46, y + 8, x + d * 22, y + 3, LW * .4)
    for p, r in (((50, 60), 16), ((334, 64), 12)):
        spark(m, p[0], p[1], r)


def _hexagon(m, cx, cy, r, w=LW * .7, ang=0, erase=True):
    pts = [(cx + r * math.cos(math.radians(ang + 30 + i * 60)), cy + r * math.sin(math.radians(ang + 30 + i * 60))) for i in range(6)]
    if erase:
        erase_poly(m, pts)
    line(m, pts + [pts[0]], w)
    q = [(cx + (x - cx) * .62, cy + (y - cy) * .62) for x, y in pts]
    line(m, q + [q[0]], w * .45)


def i_shield_hex(m):  # Dym i lustra: karta za bariera z szesciokatow (jak w Frieren), plastry w kilku miejscach
    card(m, 200, 196, 128, 182, -6, "spade")
    r = 32; dx, dy = r * math.sqrt(3), r * 1.5
    for ox, oy, cells in ((96, 104, ((0, 0), (1, 0), (.5, 1))), (292, 236, ((0, 0), (-.5, 1), (.5, 1))), (150, 300, ((0, 0), (1, 0))),
                          (300, 82, ((0, 0),))):
        for cx, cy in cells:
            _hexagon(m, ox + cx * dx, oy + cy * dy, r - 2, LW * .6, ang=0, erase=False)
    for p, r_ in (((52, 300), 14), ((350, 340), 12), ((40, 40), 10)):
        spark(m, p[0], p[1], r_)


def c_huntress(m):  # Sokole oko: Reliable Talent (vanilla) - reka balansuje karte zamiast sztyletu
    lum, al = vanilla("PassiveFeature_ReliableTalent")
    er = keep_poly(None, [[(146, -10), (276, -10), (276, 112), (252, 112), (248, 238), (212, 238), (196, 132), (146, 132)]], 4)
    keep = 1 - er
    cx, cy, w, h, a = 228, 150, 104, 150, -6
    keep *= ~card_hole(cx, cy, w, h, a)
    card(m, cx, cy, w, h, a, "diamond")
    lum = lum * keep
    lum = np.clip(lum / max(np.percentile(lum[al * keep > .3], 99), 1e-3), 0, 1) ** .75   # reka jasniej po usunieciu sztyletu
    return {"van": (lum, np.clip(al * keep * 1.5, 0, 1))}


# ---------------------------------------------------------------- runda 7
def _sentinel_base(m, broken):
    """Atak (miecz z lewej gory) zatrzymany na dwoch skrzyzowanych kartach."""
    for x, a, kind in ((222, 18, "diamond"), (282, -14, "spade")):
        card(m, x, 258, 92, 132, a, kind, LW * .85, corner=False)
    tx, ty = 236, 180
    dagger(m, tx, ty, -135, 200, 36)
    if broken:   # pekniecie przez ostrze, odlamany czubek odlatuje
        a = math.radians(-135); ux, uy = math.cos(a), math.sin(a); nx, ny = -uy, ux
        cx, cy = tx + ux * 34, ty + uy * 34
        erase_poly(m, [(cx + nx * 30 + ux * 4, cy + ny * 30 + uy * 4), (cx + nx * 8 - ux * 6, cy + ny * 8 - uy * 6),
                       (cx - nx * 6 + ux * 8, cy - ny * 6 + uy * 8), (cx - nx * 30 - ux * 4, cy - ny * 30 - uy * 4),
                       (cx - nx * 30 - ux * 16, cy - ny * 30 - uy * 16), (cx + nx * 30 - ux * 10, cy + ny * 30 - uy * 10)])
        erase_poly(m, [(tx + 20, ty + 20), (tx + ux * 30 + nx * 30, ty + uy * 30 + ny * 30), (tx + ux * 30 - nx * 30, ty + uy * 30 - ny * 30)])
        poly(m, [(306, 92), (330, 118), (288, 128)])            # odlamek
        for d in ((296, 140), (318, 150)):
            circle(m, d[0], d[1], 5)
    rays(m, tx, ty, 20, 62, 10, LW * .5, phase=10)
    spark(m, tx, ty, 26)


def i_sentinel_a(m):  # Odwrocenie uwagi A: cios w dwie karty, ostrze peka
    _sentinel_base(m, True)


def i_sentinel_c(m):  # Odwrocenie uwagi B: cios w dwie karty, znak negacji na ataku
    _sentinel_base(m, False)
    erase_circle(m, 128, 112, 70)
    circle(m, 128, 112, 62, LW * .9)
    line(m, [(84, 156), (172, 68)], LW * .9)
    dagger(m, 154, 138, -135, 60, 30)


def _top_hat2(m, cx, cy, s=1.0, ang=0):
    """Cylinder: lekko rozszerzona glowka z widocznym denkiem, wstazka, rondo podwiniete po bokach (nie kubek)."""
    lay = new()
    def Q(x, y): return (cx + x * s, cy + y * s)
    hollow(lay, polys=[[Q(-50, -124), Q(50, -124), Q(40, -66), Q(44, 0), Q(-44, 0), Q(-40, -66)]], lw=LW * s)
    ellipse(lay, cx, cy - 124 * s, 50 * s, 14 * s, LW * .8 * s)                       # denko
    poly(lay, [Q(-43, -34), Q(43, -34), Q(44, -8), Q(-44, -8)])                       # wstazka
    erase_poly(lay, [Q(-100, -2), Q(100, -2), Q(100, 30), Q(-100, 30)])
    arc(lay, cx, cy - 4 * s, 92 * s, 0, 180, LW * s, ry=22 * s)                       # spod ronda
    arc(lay, cx, cy - 10 * s, 70 * s, 10, 170, LW * .6 * s, ry=10 * s)              # gora ronda
    for sg in (-1, 1):
        arc(lay, cx + sg * 84 * s, cy - 12 * s, 14 * s, (180, 300) if sg < 0 else (240, 360), LW * .8 * s) if False else None
        line(lay, [Q(sg * 70, -2), Q(sg * 88, -10), Q(sg * 96, -26)], LW * .8 * s)  # podwiniete boki
    lay = lay.rotate(ang, center=(cx * K, cy * K), resample=Image.BICUBIC)
    hole = Image.new("L", (S, S), 0)
    poly(hole, [Q(-42, -132), Q(42, -132), Q(42, 0), Q(-42, 0)])
    hole = np.asarray(hole.rotate(ang, center=(cx * K, cy * K))) > 128
    m.paste(Image.fromarray(np.maximum(np.where(hole, 0, np.asarray(m)), np.asarray(lay)).astype(np.uint8)))
    return hole


def c_bow(m):  # Uklon: odwrocony cylinder widziany lekko z gory (otwor, rondo, wstazka), dwie karty wpadaja do srodka
    cx, top, bot = 190, 206, 334
    for x, y, w, h, a, kind in ((254, 56, 56, 80, 24, "diamond"), (182, 150, 74, 106, -10, "spade")):
        for d in (-w * .3, w * .3):
            taper(m, x + d + a * .6, y - h * .5 - 46, x + d + a * .2, y - h * .5 - 8, LW * .45)   # smugi spadania
        card(m, x, y, w, h, a, kind, LW * .8, corner=False)
    # wszystko, co wpada w otwor, znika pod linia otworu
    hole = new()
    ellipse(hole, cx, top, 60, 17, fill=255)
    poly(hole, [(cx - 60, top), (cx + 60, top), (cx + 70, bot), (cx - 70, bot)])
    ellipse(hole, cx, bot, 70, 15, fill=255)
    up = new(); poly(up, [(0, 0), (380, 0), (380, top), (0, top)])
    hb = (np.asarray(hole) > 128) & ~(np.asarray(up) > 128)
    m.paste(Image.fromarray(np.where(hb, 0, np.asarray(m)).astype(np.uint8)))
    erase_poly(m, [(cx - 116, top - 4), (cx + 116, top - 4), (cx + 116, top + 34), (cx - 116, top + 34)])
    ellipse(m, cx, top + 4, 116, 32, LW)                                         # rondo
    ellipse(m, cx, top, 60, 17, LW * .8)                                         # otwor
    arc(m, cx, top + 10, 92, 15, 165, LW * .45, ry=20)                           # podwiniecie ronda
    line(m, [(cx - 60, top + 22), (cx - 70, bot)], LW)                           # boki glowki (lekko rozszerzone ku denku)
    line(m, [(cx + 60, top + 22), (cx + 70, bot)], LW)
    arc(m, cx, bot, 70, 0, 180, LW, ry=15)                                       # denko
    arc(m, cx, bot, 70, 180, 360, LW * .4, ry=15)
    for y, wd in ((top + 44, LW * .8), (top + 66, LW * .8)):                     # wstazka
        arc(m, cx, y, 63 + (y - top) * .05, 0, 180, wd, ry=15)
    taper(m, cx - 40, top + 100, cx - 46, bot - 20, LW * .45, both=True)         # polysk
    for p, r in (((70, 120), 16), ((320, 150), 14), ((96, 40), 10)):
        spark(m, p[0], p[1], r)


# ---------------------------------------------------------------- runda 9: postac w stylu Shadow Step (kaptur, plaszcz z otwartych kresek)
def hood(m, cx, cy, h, w=LW, tilt=0):
    """Glowa jak w Shadow Step: wysoki luk kaptura otwarty u dolu, konce podwiniete do srodka (bez szyi i kola)."""
    hw = h * .36
    pts = []
    for i in range(25):
        a = math.radians(180 + 180 * i / 24)
        pts.append((cx + hw * math.cos(a), cy - h * .18 + h * .55 * math.sin(a)))
    pts = [(cx - hw, cy + h * .38)] + pts + [(cx + hw, cy + h * .38)]
    if tilt:
        r = math.radians(tilt)
        pts = [(cx + (x - cx) * math.cos(r) - (y - cy) * math.sin(r), cy + (x - cx) * math.sin(r) + (y - cy) * math.cos(r)) for x, y in pts]
    line(m, pts, w)
    for sg, (x, y) in ((1, pts[0]), (-1, pts[-1])):
        line(m, [(x, y), (x + sg * hw * .45, y + h * .06)], w * .8)          # podwiniete brzegi kaptura


def stroke(m, pts, w=LW):
    """Kreska plaszcza: linia zwezajaca sie na koncu (jak otwarte kreski w ikonach gry)."""
    line(m, pts[:-1], w)
    taper(m, pts[-1][0], pts[-1][1], pts[-2][0], pts[-2][1], w)


def i_showman3(m):  # Mistrz ceremonii: zakapturzony konferansjer z rozlozonymi rekami, wachlarze kart, promienie
    rays(m, 190, 180, 150, 185, 24, LW * .6, phase=-90)
    hood(m, 190, 100, 80)
    arc(m, 190, 196, 64, 205, 335, LW * .9, ry=44)                                  # ramiona pod kapturem
    for sg in (-1, 1):
        stroke(m, [(190 + sg * 60, 176), (190 + sg * 88, 146), (190 + sg * 118, 96)], LW * .9)      # reka w gore
        stroke(m, [(190 + sg * 54, 190), (190 + sg * 72, 262), (190 + sg * 98, 346)], LW)          # pola plaszcza
        stroke(m, [(190 + sg * 20, 214), (190 + sg * 26, 280), (190 + sg * 36, 336)], LW * .7)     # faldy
        stroke(m, [(190 + sg * 84, 210), (190 + sg * 112, 236), (190 + sg * 128, 290)], LW * .55)  # wiatr w plaszczu
        for a in (-26, 0, 26):
            r = math.radians(a + sg * 15)
            card(m, 190 + sg * 128 + 40 * math.sin(r), 64 - 40 * math.cos(r) + 10, 40, 58, -(a + sg * 15), None, LW * .6, corner=False)


def i_vanish3(m):  # Wyparowanie: zakapturzona postac (jak Shadow Step), od polowy rozsypuje sie w karty
    hood(m, 156, 116, 86, tilt=-6)
    arc(m, 150, 206, 70, 200, 300, LW * .9, ry=48)                                  # lewe ramie
    stroke(m, [(84, 196), (70, 270), (52, 360)], LW)
    stroke(m, [(124, 214), (116, 290), (110, 356)], LW * .75)
    stroke(m, [(98, 230), (86, 300), (80, 340)], LW * .5)
    stroke(m, [(186, 160), (214, 172), (222, 214)], LW)
    stroke(m, [(168, 226), (176, 290), (174, 330)], LW * .7)
    erase_poly(m, [(150, 176), (380, 176), (380, 380), (140, 380), (128, 340), (150, 300), (132, 262), (152, 222)])   # od polowy postaci
    for cx, cy, a, s in ((172, 214, 18, .55), (166, 290, -8, .55), (176, 352, 14, .5),
                         (236, 196, -20, .75), (234, 290, 15, .8),
                         (296, 150, -35, .62), (306, 250, 25, .6), (296, 340, 10, .5), (350, 196, -10, .42), (340, 90, 0, .38)):
        card(m, cx, cy, 52 * s, 74 * s, a, "spade" if s > .7 else None, LW * .65, corner=False)
    for x, y, r in ((206, 92, 5), (264, 200, 5), (356, 210, 4), (318, 350, 5), (262, 70, 4)):
        circle(m, x, y, r)


def c_recolor(name):
    """Ikona vanilli bez zmian w rysunku, tylko w kolorach klasy (uwaga autora: ikony bez wariantow trzymaja kolorystyke)."""
    def f(m):
        lum, al = vanilla(name)
        return {"van": (lum ** .55, np.clip(al * 1.25, 0, 1))}   # jasniej: w barwach pokazu jasne partie przechodza w turkus
    return f


# ---------------------------------------------------------------- runda 14: Rytm i Oklaski - warianty
def i_tempo_a(m):  # Rytm A: metronom, ciezarek wahadla to karta, luki ruchu
    hollow(m, polys=[[(166, 58), (214, 58), (276, 344), (104, 344)]], lw=LW)
    line(m, [(92, 352), (288, 352)], LW)
    line(m, [(190, 300), (262, 96)], LW * .7)                                   # wahadlo
    circle(m, 190, 300, 10)
    card(m, 244, 146, 44, 62, -20, "diamond", LW * .6, corner=False)            # ciezarek-karta
    for r in (150, 176):
        arc(m, 190, 300, r, 250, 296, LW * .45)                                 # luki ruchu
    for x, y, a in ((70, 120, 18), (96, 60, -10)):
        card(m, x, y, 40, 56, a, None, LW * .55, corner=False)
    chevron(m, 330, 80, 22, LW * .7); chevron(m, 330, 116, 22, LW * .7)


def i_tempo_b(m):  # Rytm B: kolo tury (strzalka w okregu), w srodku dwie karty wracajace do reki
    arc(m, 190, 196, 150, 300, 600, LW * .9)
    a = math.radians(600)
    arrowhead(m, 190 + 150 * math.cos(a), 196 + 150 * math.sin(a), 600 + 90, 40)
    for x, a2, kind in ((160, -12, "diamond"), (222, 12, "spade")):
        card(m, x, 206, 80, 116, a2, kind, LW * .8, corner=False)
    chevron(m, 190, 96, 30, LW * .7)


def _hand(m, cx, cy, ang, sc=1.0, thumb=1):
    """Otwarta dlon (palce w gore) w stylu hollow: obrys dloni z zaokraglonymi palcami, przerwy miedzy palcami, kciuk
    po stronie thumb (+1 prawa, -1 lewa), mankiet. Obrot ang (stopnie, zgodnie z zegarem) wokol nadgarstka (cx, cy)."""
    r = math.radians(ang)
    def q(x, y):
        x, y = x * sc * thumb, y * sc                                          # lustro w ukladzie dloni
        return (cx + x * math.cos(r) - y * math.sin(r), cy + x * math.sin(r) + y * math.cos(r))
    tops = (-150, -172, -168, -146)                                            # czubki palcow (od lewej)
    xs = (-36, -12, 12, 36)
    out = [q(-46, 0), q(-48, -96)]
    for x, t in zip(xs, tops):
        for i in range(9):
            a = math.radians(180 + 180 * i / 8)
            out.append(q(x + 12 * math.cos(a), t + 12 + 12 * math.sin(a)))
    out += [q(48, -96), q(46, 0)]
    th = [q(44, -30), q(66, -70), q(74, -100)]
    hollow(m, limbs=[(th, 28 * sc)], polys=[out], lw=LW * .8)
    for x, t in zip((-24, 0, 24), (-150, -160, -150)):                         # przerwy miedzy palcami
        line(m, [q(x, -100), q(x, t + 30)], LW * .55)
    line(m, [q(-54, 8), q(54, 8)], LW * .8)                                    # mankiet


def i_audience_a(m):  # Oklaski A: dwie otwarte dlonie w klasnieciu (jak emoji), promienie klasniecia, karta
    _hand(m, 118, 356, 26, .98, thumb=-1)
    _hand(m, 262, 356, -26, .98, thumb=1)
    for a in (-150, -120, -90, -60, -30):
        r = math.radians(a)
        taper(m, 190 + math.cos(r) * 150, 168 + math.sin(r) * 150, 190 + math.cos(r) * 112, 168 + math.sin(r) * 112, LW * .55)
    card(m, 190, 50, 40, 58, 12, "spade", LW * .55, corner=False)


def i_audience_b(m):  # Oklaski B: zakapturzona publicznosc (jak Shadow Step) z rekami w gorze, rzucona karta nad nimi
    for cx, cy, h in ((82, 286, 64), (190, 264, 74), (298, 286, 64)):
        hood(m, cx, cy, h, LW * .85)
        arc(m, cx, cy + h * .95, h * .75, 205, 335, LW * .75, ry=h * .5)       # ramiona
        for sg in (-1, 1):
            stroke(m, [(cx + sg * h * .62, cy + h * .62), (cx + sg * h * .95, cy + h * .05), (cx + sg * h * .82, cy - h * .5)], LW * .6)
    rays(m, 190, 88, 48, 80, 10, LW * .45, phase=-90)
    card(m, 190, 88, 54, 78, -8, "spade", LW * .7, corner=False)


def c_audience_c(m):  # Oklaski C: Inspiring Leader (vanilla) - piesci tlumu zostaja, zamiast broni unosza karty (jak oceny jury)
    lum, al = vanilla("Action_InspiringLeader")
    keep = keep_poly(None, [[(-10, 390), (-10, 252), (58, 252), (118, 250), (128, 206), (150, 194), (214, 192), (238, 214),
                             (258, 242), (272, 262), (336, 262), (390, 262), (390, 390)]], 3)
    for cx, cy, w, h, a, kind in ((82, 210, 72, 102, -14, "diamond"), (196, 126, 98, 138, 10, "spade"), (302, 218, 74, 104, 16, "heart")):
        card(m, cx, cy, w, h, a, kind, LW * .85)
    for x0, y0, x1, y1 in ((276, 40, 260, 74), (306, 70, 280, 96), (112, 48, 128, 82), (82, 80, 108, 104)):   # wiwat (promienie po obu stronach)
        taper(m, x0, y0, x1, y1, LW * .8, both=True)
    lum = lum * keep
    lum = np.clip(lum / max(np.percentile(lum[al * keep > .3], 99), 1e-3), 0, 1) ** .75
    return {"van": (lum, np.clip(al * keep * 1.5, 0, 1))}


# ================================================================ tabela: klucz -> (rysunek, kolor, lustro, ranga)
T = {}


def add(key, fn, color="turkus", mirror=False, rank=None):
    T[key] = (fn, color, mirror, rank)


add("Lacerating", i_lacerating)
for k, c in (("Bleed", "czerwien"), ("Poison", "zielen"), ("Burn", "pomarancz"), ("Bane", "fiolet"), ("Slow", "biel"), ("Expose", "bursztyn")):
    add("Lacerating_" + k, i_lacerating, c, mirror=True)
add("Lacerating_R2", i_lacerating, rank=2); add("Lacerating_R3", i_lacerating, rank=3)
add("Volley", i_volley)
add("Volley_BloodMist", i_volley, "czerwien", True); add("Volley_Rot", i_volley, "ciemna_zielen", True)
add("Volley_EmbersBane", i_volley, "pomarancz", True)
add("Volley_R2", i_volley, rank=2); add("Volley_R3", i_volley, rank=3)
add("Aimed", i_aimed); add("Aimed_R2", i_aimed, rank=2); add("Aimed_R3", i_aimed, rank=3)
add("Split", i_split)
add("Detonator", i_detonator)
add("Piercing", i_piercing); add("Piercing_R2", i_piercing, rank=2)
add("Pinned", i_pinned_nails)
add("Sleight", i_sleight); add("Sleight_R2", i_sleight, rank=2); add("Sleight_R3", i_sleight, rank=3)
add("Sentinel", i_sentinel_a); add("SentinelSpent", i_sentinel_spent)
# UmbralStep: vanilla Action_Monk_ShadowStep (uwaga autora); rangi = ta ikona + kwadracik
# runda 9: Migniecie = Shadow Step w turkusie z karta (dawny Teleporting)
add("UmbralStep", c_teleporting); add("UmbralStep_R2", c_teleporting, rank=2); add("UmbralStep_R3", c_teleporting, rank=3)
add("Vanish", i_vanish3, "granat")
add("TakeABow", c_bow, "pokaz")
add("GrandFinale", i_grand_finale, "pokaz")
add("Tempo", i_tempo_b)  # runda 14: Rytm = kolo tury z kartami (wybor autora)
add("Moc", c_recolor("TadpoleSuperPower_CullTheWeak"))  # vanilla Cull the Weak w turkusie
add("Showman", i_showman3, "pokaz")
add("Audience", i_audience_b)  # runda 14: Oklaski = zakapturzona publicznosc z karta (wybor autora)
add("Curtain", i_curtain2, "pokaz")
add("GrandShow", c_recolor("Action_Song_BardDance"), "pokaz")  # vanilla Bard Dance
add("LongShow", i_long_show2, "pokaz")
add("QuickTricks", i_quick_tricks)
add("LastTrick", i_last_a)
add("Ace", i_ace2)
add("Ladder", i_ladder)
add("ShieldOfTricks", i_shield_hex)
add("ShadowArcher", c_recolor("PassiveFeature_Generic_Darkness"), "granat")  # vanilla Generic Darkness
add("FabledHuntress", c_huntress)
add("Mastery", i_mastery_crown); add("Mastery_R2", i_mastery_crown, rank=2); add("Mastery_R3", i_mastery_crown, rank=3)
add("ShortRest", c_short_rest)
add("Tricks", i_tricks)
add("Lacerating_Corrosion", i_lacerating, "kwas", mirror=True)   # Korozja (wariant A: rodzina Rozdania)
add("Lacerating_Shock", i_lacerating, "blyskawica", mirror=True)  # Porazenie (wariant A: rodzina Rozdania)
add("Teleporting", i_teleport_door)
add("Maimed", i_maimed, "biel")                                  # Okaleczenie: biel = kolor spowolnienia
add("Volley_Shock", i_volley, "blyskawica", True)                # Deszcz sztuczek w kolorze Porazenia (autor 2026-12-10)


# kolorystyka (uwaga autora 2026-12-03): pasywki w barwach pokazu (fiolet -> turkus), skille (i ich statusy) w turkusie;
# warianty efektow (Lacerating_*, Volley_*) zostaja w kolorach efektow
# Kurtyna (autor 2026-12-10): kolorystyka akcji (turkus), nie pasywki
PASSIVE = {"Ace", "Audience", "FabledHuntress", "GrandShow", "Ladder", "LastTrick", "LongShow", "Mastery", "Mastery_R2", "Mastery_R3",
           "Moc", "QuickTricks", "ShadowArcher", "ShieldOfTricks", "ShortRest", "Showman", "Tempo"}
EFFECT = {"Lacerating_Bleed", "Lacerating_Poison", "Lacerating_Burn", "Lacerating_Bane", "Lacerating_Slow", "Lacerating_Expose",
          "Lacerating_Corrosion", "Lacerating_Shock", "Maimed", "Volley_Shock",
          "Volley_BloodMist", "Volley_Rot", "Volley_EmbersBane"}
for _k, (_fn, _c, _mi, _r) in list(T.items()):
    if _k not in EFFECT:
        T[_k] = (_fn, "pokaz" if _k in PASSIVE else "turkus", _mi, _r)


# ================================================================ styl vanilli + kolor
def render(mask, seed=7):
    """Maska linii -> szorstki jasny rdzen + poswiata (szarosc + alfa), rozmiar S."""
    rng = np.random.default_rng(seed)
    m = np.asarray(mask).astype(np.float32) / 255
    small = (rng.random((S // 8, S // 8)) * 255).astype(np.uint8)
    nz = np.asarray(Image.fromarray(small).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(K))).astype(np.float32) / 255
    nz = (nz - nz.mean()) / (nz.std() + 1e-6)
    soft = np.asarray(mask.filter(ImageFilter.GaussianBlur(1.5 * K))).astype(np.float32) / 255
    core = np.clip((soft + nz * .12 - .35) * 3.0, 0, 1)
    ci = Image.fromarray((core * 255).astype(np.uint8))
    g1 = np.asarray(ci.filter(ImageFilter.GaussianBlur(5 * K))).astype(np.float32) / 255
    g2 = np.asarray(ci.filter(ImageFilter.GaussianBlur(14 * K))).astype(np.float32) / 255
    glow = np.clip(g1 * 1.5 + g2 * 1.4, 0, 1)
    lum = np.maximum(core * .97, glow * .62)
    alpha = np.clip(np.maximum(core, glow * .9), 0, 1)
    return lum, alpha


def hexrgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255


def colorize(lum, alpha, colors):
    """Mapa gradientu jak tools/icons/preview_sheet.py (cien -> kolor -> rozjasniony kolor; dwubarwne: najjasniejsze w 2.)."""
    c1, c2 = hexrgb(colors[0]), hexrgb(colors[-1])
    white = np.ones(3, np.float32)
    if len(colors) == 1:
        stops = [(0.0, c1 * .06), (.45, c1 * .55), (.8, c1), (1.0, c1 * .7 + white * .3)]
    else:
        # barwy pokazu (uwaga autora 2026-12-03): gradient w przestrzeni ikony - dolna polowa fioletowa,
        # od polowy w gore (lekko po skosie ku lewemu gornemu rogowi) przechodzi w turkus; jasnosc jak w jednobarwnych
        h, w = lum.shape
        yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
        d = .75 * yy / h + .25 * xx / w
        g = np.clip((.6 - d) / (.6 - .22), 0, 1)
        g = (g * g * (3 - 2 * g))[..., None]
        base = c1[None, None, :] * (1 - g) + c2[None, None, :] * g
        t = lum[..., None]
        f = np.interp(lum, [0, .45, .8, 1], [.06, .55, 1, .7])[..., None]
        wm = np.interp(lum, [0, .8, 1], [0, 0, .3])[..., None]
        out = base * f + white * wm
        return Image.fromarray((np.dstack([np.clip(out, 0, 1), alpha]) * 255).clip(0, 255).astype(np.uint8), "RGBA")
    t = lum
    out = np.zeros(t.shape + (3,), np.float32)
    for (t0, a0), (t1, a1) in zip(stops, stops[1:]):
        k = (t >= t0) & (t <= t1)
        f = ((t[k] - t0) / (t1 - t0))[:, None]
        out[k] = a0 * (1 - f) + a1 * f
    return Image.fromarray((np.dstack([out, alpha]) * 255).clip(0, 255).astype(np.uint8), "RGBA")


def badge(img, rank, color="turkus"):
    """Kwadracik rangi: ciemne pole, turkusowa ramka, prawy dolny rog; II/III jako proste kreski
    w stylu i kolorze ikony (uwaga autora 2026-12-03: bez szeryfowej czcionki)."""
    s, mg = S * .35, S * .026
    x0, y0 = S - s - mg, S - s - mg
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rectangle([x0, y0, x0 + s, y0 + s], fill=(14, 20, 22, 235), outline=(47, 181, 165, 255), width=int(S * .026))
    out = img.copy(); out.alpha_composite(lay)
    bars = new()
    cx, cy, gap, hh = (x0 + s / 2) / K, (y0 + s / 2) / K, 30, 40
    for i in range(rank):
        x = cx + (i - (rank - 1) / 2) * gap
        line(bars, [(x, cy - hh), (x, cy + hh)], LW * 1.15)
    lum, al = render(bars)
    clip = np.zeros((S, S), np.float32)
    b = int(S * .026)
    clip[int(y0) + b:int(y0 + s) - b, int(x0) + b:int(x0 + s) - b] = 1
    out.alpha_composite(colorize(lum, al * clip, COL["biel"]))  # uwaga autora: kreski biale, nie w kolorze ikony
    return out


PREVIEW_ONLY = set()


def build(key):
    fn, color, mirror, rank = T[key]
    m = new()
    res = fn(m) or {}
    if "raw" in res:
        img = res["raw"]
    else:
        lum, alpha = render(m)
        if "van" in res:
            vl, va = res["van"]
            lum, alpha = np.maximum(lum, vl), np.maximum(alpha, va)
        img = colorize(lum, alpha, COL[color])
    if mirror:
        img = ImageOps.mirror(img)
    if rank:
        img = badge(img, rank, color)
    return img


# ================================================================ arkusz podgladu
def sheet(imgs, path):
    F = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 13)
    FB = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 16)
    cols, cw, ch = 6, 128 + 6 + 64 + 6 + 32 + 22, 128 + 30
    rows = (len(imgs) + cols - 1) // cols
    p = Image.new("RGBA", (cols * cw + 20, rows * ch + 50), BG)
    d = ImageDraw.Draw(p)
    d.text((12, 10), "Ikony kartowe (rysowane, styl vanilli): 128 / 64 / 32 px", font=FB, fill=(240, 240, 240, 255))
    for i, (k, im) in enumerate(imgs):
        x, y = 12 + (i % cols) * cw, 44 + (i // cols) * ch
        d.text((x, y), k, font=F, fill=(205, 195, 160, 255))
        xx = x
        for s in (128, 64, 32):
            t = Image.new("RGBA", (s, s), BG); t.alpha_composite(im.resize((s, s), Image.LANCZOS))
            p.alpha_composite(t, (xx, y + 20)); xx += s + 6
    p.convert("RGB").save(path)
    print("arkusz:", path, p.size)


def main():
    global S, K
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(ROOT, "art", "icons"))
    ap.add_argument("--sheet")
    ap.add_argument("--size", type=int, default=2048)
    ap.add_argument("--only")
    ap.add_argument("--no-write", action="store_true")
    a = ap.parse_args()
    S = a.size; K = S / 380.0
    keys = a.only.split(",") if a.only else list(T)
    imgs = []
    for k in keys:
        im = build(k)
        imgs.append((k, im))
        if not a.no_write and k not in PREVIEW_ONLY:
            os.makedirs(a.out, exist_ok=True)
            im.save(os.path.join(a.out, f"AT_Icon_{k}.png"))
        print(k)
    if a.sheet:
        sheet(imgs, a.sheet)


if __name__ == "__main__":
    main()
