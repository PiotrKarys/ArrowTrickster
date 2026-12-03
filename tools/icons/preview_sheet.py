# Arkusz podgladu: ikony z gry (oryginal) + mapa gradientu w kolorze z docs/IKONY_PLAN.md (narzedzie robocze, nie czesc buildu).
# Uzycie: python -P tools/icons/preview_sheet.py <katalog_z_ikonami_gry> docs/IKONY_PLAN.md docs/ikony_arkusz
# <katalog_z_ikonami_gry> musi zawierac podkatalog "van" z rozpakowanymi plikami gry (Divine, poza repo), np.:
#   Divine.exe -g bg3 -a extract-package -s "<BG3>/Data/Game.pak" -d "<kat>/van" --use-regex -x "Public/Game/GUI/Assets/Tooltips/Icons/(Nazwa1|Nazwa2)\.DDS"
#   Divine.exe -g bg3 -a extract-package -s "<BG3>/Data/Icons.pak" -d "<kat>/van" --use-regex -x "Public/(GustavX|Shared|SharedDev)/Assets/Textures/Icons/Icons(_Skills)?\.dds"
#   Divine.exe -g bg3 -a extract-package -s "<BG3>/Data/Game.pak" -d "<kat>/van" --use-regex -x "Public/Game/GUI/Assets/CC/icons_resources/(LuckPoint|SuperiorityDie)\.DDS"
# Ikony 380 px: Game.pak Tooltips/Icons; ikony z patcha 8 i deweloperskie tylko w atlasach 64 px (Icons.pak).
import os, re, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

S, PLAN, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
VAN = os.path.join(S, "van", "Public")
UNP = r"C:/Users/piotr/Documents/BG3Mods/BG3Tools/Multitool/UnpackedData"
ATLASES = [  # (lsx, dds)
    (UNP + "/GustavX/Public/GustavX/GUI/Icons.lsx", VAN + "/GustavX/Assets/Textures/Icons/Icons.dds"),
    (UNP + "/Shared/Public/Shared/GUI/Icons_Skills.lsx", VAN + "/Shared/Assets/Textures/Icons/Icons_Skills.dds"),
    (UNP + "/Shared/Public/SharedDev/GUI/Icons_Skills.lsx", VAN + "/SharedDev/Assets/Textures/Icons/Icons_Skills.dds"),
]
TT = VAN + "/Game/GUI/Assets/Tooltips/Icons"
RES = VAN + "/Game/GUI/Assets/CC/icons_resources"
BG = (27, 26, 28, 255)
FONT = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 15)
FONT_B = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 17)

COL = {
    "turkus": ["#2fb5a5"], "czerwień": ["#b3262c"], "zieleń": ["#7fbf2a"], "ciemna zieleń": ["#3f6b1f"],
    "pomarańcz": ["#e8731a"], "fiolet": ["#7a3fc2"], "biel": ["#e8eef2"], "bursztyn": ["#e0a82e"],
    "purpura + turkus": ["#6a2a7a", "#2fb5a5"], "granat": ["#3b3f8f"], "srebro": ["#b8bec7"], "złoto": ["#d9a441"],
}

uv = {}
RX = re.compile(r'value="([^"]+)"/>\s*<attribute id="U1" type="float" value="([\d.e-]+)"/>\s*<attribute id="U2" type="float" value="([\d.e-]+)"/>\s*<attribute id="V1" type="float" value="([\d.e-]+)"/>\s*<attribute id="V2" type="float" value="([\d.e-]+)"/>')
atl = {}
for lsx, dds in ATLASES:
    for m in RX.finditer(open(lsx, encoding="utf-8").read()):
        uv.setdefault(m.group(1), (dds, tuple(float(x) for x in m.groups()[1:])))


def load(name):
    for d in (TT, RES):
        p = os.path.join(d, name + ".DDS")
        if os.path.exists(p):
            return Image.open(p).convert("RGBA"), "380" if d == TT else "zasób"
    if name in uv:
        dds, (u1, u2, v1, v2) = uv[name]
        if dds not in atl:
            atl[dds] = Image.open(dds).convert("RGBA")
        a = atl[dds]; W, H = a.size
        return a.crop((round(u1 * W), round(v1 * H), round(u2 * W), round(v2 * H))), "64 (atlas)"
    return None, "BRAK"


def hexrgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float) / 255


def gradient_map(img, colors):
    a = np.asarray(img).astype(float) / 255
    rgb, al = a[..., :3], a[..., 3]
    L = rgb @ [0.2126, 0.7152, 0.0722]
    m = al > 0.5
    lo, hi = (np.percentile(L[m], 2), np.percentile(L[m], 98)) if m.sum() > 50 else (0, 1)
    t = np.clip((L - lo) / max(hi - lo, 1e-6), 0, 1)
    c1 = hexrgb(colors[0]); c2 = hexrgb(colors[-1])
    white = np.ones(3)
    if len(colors) == 1:
        stops = [(0.0, c1 * 0.06), (0.45, c1 * 0.55), (0.8, c1), (1.0, c1 * 0.7 + white * 0.3)]
    else:  # dwubarwny: cienie i srodek w 1. kolorze, tylko najjasniejsze w 2.
        stops = [(0.0, c1 * 0.08), (0.5, c1 * 0.75), (0.82, np.clip(c1 * 1.25, 0, 1)), (1.0, c2 * 0.9 + white * 0.1)]
    out = np.zeros_like(rgb)
    for (t0, a0), (t1, a1) in zip(stops, stops[1:]):
        k = (t >= t0) & (t <= t1)
        f = ((t[k] - t0) / (t1 - t0))[:, None]
        out[k] = a0 * (1 - f) + a1 * f
    return Image.fromarray(np.dstack([out, al]).__mul__(255).clip(0, 255).astype(np.uint8), "RGBA")


def tile(img, size):
    c = Image.new("RGBA", (size, size), BG)
    c.alpha_composite(img.resize((size, size), Image.LANCZOS))
    return c


def parse_rows():
    rows, sec, prev = [], None, []
    for l in open(PLAN, encoding="utf-8"):
        if l.startswith("## A."):
            sec = "A"
        elif l.startswith("## B."):
            sec = "B"
        elif l.startswith("## ") and sec:
            sec = None
        if not sec or not l.startswith("| ") or "`" not in l:
            continue
        c = [x.strip() for x in l.strip().strip("|").split("|")]
        bases = re.findall(r"`([A-Za-z_]+)`", c[3])
        if not bases and c[3].startswith(("jw", "ta sama")):
            bases = prev
        prev = bases
        rows.append((sec, c[0], c[1], bases, c[4]))
    return rows


def block(name, colors, label):
    # oryginal 128 | kolor 128 | kolor 64 | kolor 32
    img, src = load(name)
    W, H = 128 + 8 + 128 + 8 + 64 + 8 + 32, 128 + 40
    b = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(b)
    d.text((0, 0), f"{name}", font=FONT, fill=(220, 220, 220, 255))
    d.text((0, 18), f"źródło: {src}" + (f"  →  {label}" if label else ""), font=FONT, fill=(150, 150, 150, 255))
    if img is None:
        d.text((0, 60), "brak ikony", font=FONT_B, fill=(220, 80, 80, 255))
        return b
    g = gradient_map(img, colors)
    x = 0
    for im, s in ((img, 128), (g, 128), (g, 64), (g, 32)):
        b.alpha_composite(tile(im, s), (x, 40)); x += s + 8
    return b


def page(title, rows_blocks, path):
    pad, gap = 16, 18
    widths = [sum(bk.size[0] for bk in bl) + gap * (len(bl) - 1) for _, bl in rows_blocks]
    W = max(widths + [600]) + pad * 2 + 260
    H = pad * 2 + 40 + sum(max(bk.size[1] for bk in bl) + 22 for _, bl in rows_blocks)
    p = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(p)
    d.text((pad, pad), title, font=FONT_B, fill=(240, 240, 240, 255))
    y = pad + 40
    for lab, bl in rows_blocks:
        d.text((pad, y + 50), lab, font=FONT_B, fill=(200, 190, 160, 255))
        x = pad + 260
        for bk in bl:
            p.alpha_composite(bk, (x, y)); x += bk.size[0] + gap
        y += max(bk.size[1] for bk in bl) + 22
        d.line([(pad, y - 10), (W - pad, y - 10)], fill=(60, 58, 62, 255))
    p.convert("RGB").save(path)
    print(path, p.size)


def wrap(t, n=26):
    out, line = [], ""
    for w in t.split():
        if len(line) + len(w) + 1 > n:
            out.append(line); line = w
        else:
            line = (line + " " + w).strip()
    return "\n".join(out + [line])


os.makedirs(OUT, exist_ok=True)
rows = parse_rows()

# strona 1: rodziny wariantow (Rozdzierajaca, Salwa): wiersz = baza, kolumny = kolory
fam = []
for fid, colors in (("1", ["turkus", "czerwień", "zieleń", "pomarańcz", "fiolet", "biel", "bursztyn"]),
                    ("2", ["turkus", "czerwień", "ciemna zieleń", "pomarańcz"])):
    r = next(x for x in rows if x[1] == fid)
    for base in r[3]:
        img, src = load(base)
        bl = []
        if img is None:
            bl.append(block(base, COL["turkus"], ""))
        else:
            cells = [("oryginał", img)] + [(c, gradient_map(img, COL[c])) for c in colors]
            for lab, im in cells:
                b = Image.new("RGBA", (128, 128 + 8 + 64 + 24), BG)
                dd = ImageDraw.Draw(b)
                dd.text((0, 0), lab, font=FONT, fill=(200, 200, 200, 255))
                b.alpha_composite(tile(im, 128), (0, 22))
                b.alpha_composite(tile(im, 64), (0, 22 + 128 + 6))
                bl.append(b)
        fam.append((wrap(f"{fid}. {r[2]}\n{base} ({src})"), bl))
page("Rodziny wariantów: jedna baza, kolor = efekt (128 px i 64 px)", fam, os.path.join(OUT, "1_rodziny.png"))

for sec, fname, title in (("A", "2_skille.png", "A. Skille z paska: oryginał | po przekolorowaniu 128 / 64 / 32 px"),
                          ("B", "3_pasywki.png", "B. Pasywki i zasób: oryginał | po przekolorowaniu 128 / 64 / 32 px")):
    rb = []
    for s, pid, idea, bases, color in rows:
        if s != sec or pid in ("1", "2") or re.match(r"^[12][a-f]$", pid):
            continue
        cols = COL.get(color, COL["turkus"])
        rb.append((wrap(f"{pid}. {idea}\n[{color}]"), [block(b, cols, "") for b in bases]))
    page(title, rb, os.path.join(OUT, fname))
