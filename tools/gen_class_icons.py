# Generuje placeholder ikony klasy Arrow Trickster (fiolet + zloto).
# Nieskompresowane DDS (A8R8G8B8, bez mipmap) + podglad PNG.
# Uzycie: python -I gen_class_icons.py <katalog_moda_Mods/ArrowTrickster_...> [katalog_podgladu]
import math, os, struct, sys, zlib

NAME = "AT_ArrowTrickster"
TARGETS = [  # (sciezka wzgledna, rozmiar)
    ("GUI/Assets/ClassIcons", 300),
    ("GUI/Assets/ClassIcons/hotbar", 144),
    ("GUI/AssetsLowRes/ClassIcons", 152),
]
SS = 3  # supersampling na os
# Treść zajmuje ~74% płótna, wyśrodkowana (wzór: ikony klasy Mind Weavera,
# bbox alfa 0.74x0.74 przy 300 i 112 px). Reszta przezroczysta.
CONTENT = 0.74 / 0.97

PURPLE_IN = (120, 50, 170)
PURPLE_OUT = (40, 12, 70)
GOLD = (230, 185, 70)
GOLD_DARK = (150, 105, 25)


def seg_dist(px, py, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - (ax + t * dx), py - (ay + t * dy))


def in_tri(px, py, a, b, c):
    def s(p1, p2):
        return (px - p2[0]) * (p1[1] - p2[1]) - (p1[0] - p2[0]) * (py - p2[1])
    d1, d2, d3 = s(a, b), s(b, c), s(c, a)
    neg = d1 < 0 or d2 < 0 or d3 < 0
    pos = d1 > 0 or d2 > 0 or d3 > 0
    return not (neg and pos)


def mix(c1, c2, t):
    return tuple(c1[i] + (c2[i] - c1[i]) * t for i in range(3))


def sample(u, v):
    """u,v w [-1,1]. Zwraca (r,g,b,a) 0..255 float."""
    r = math.hypot(u, v)
    if r > 0.97:
        return (0, 0, 0, 0)
    if r > 0.86:  # zloty pierscien
        return (*mix(GOLD, GOLD_DARK, (r - 0.86) / 0.11), 255)
    col = mix(PURPLE_IN, PURPLE_OUT, r / 0.86)
    # strzala po przekatnej: z lewego dolu w prawy gore
    ax, ay, bx, by = -0.55, 0.55, 0.38, -0.38
    if seg_dist(u, v, ax, ay, bx, by) < 0.045:
        col = GOLD
    # grot
    tip = (0.62, -0.62)
    l = (0.30, -0.52)
    rr = (0.52, -0.30)
    if in_tri(u, v, tip, l, rr):
        col = GOLD
    # lotki (dwie pary)
    for off in (0.0, 0.13):
        bxp, byp = -0.55 + off, 0.55 - off
        for fx, fy in ((-0.20, -0.02), (0.02, 0.20)):
            if seg_dist(u, v, bxp, byp, bxp + fx, byp + fy) < 0.03:
                col = GOLD_DARK
    # iskry "tricku": trzy male gwiazdki
    for sx, sy, sr in ((-0.45, -0.35, 0.07), (0.40, 0.42, 0.06), (-0.10, -0.55, 0.045)):
        du, dv = abs(u - sx), abs(v - sy)
        if du * dv < sr * sr * 0.08 and du < sr and dv < sr:
            col = GOLD
    return (*col, 255)


def render(size):
    px = bytearray(size * size * 4)  # RGBA
    for y in range(size):
        for x in range(size):
            acc = [0.0, 0.0, 0.0, 0.0]
            for sy in range(SS):
                for sx in range(SS):
                    u = ((x + (sx + 0.5) / SS) / size) * 2 - 1
                    v = ((y + (sy + 0.5) / SS) / size) * 2 - 1
                    r, g, b, a = sample(u / CONTENT, v / CONTENT)
                    w = a / 255.0
                    acc[0] += r * w; acc[1] += g * w; acc[2] += b * w; acc[3] += a
            n = SS * SS
            a = acc[3] / n
            if a > 0:
                k = 255.0 / (acc[3])
                rgb = [min(255, int(acc[i] * k + 0.5)) for i in range(3)]
            else:
                rgb = [0, 0, 0]
            i = (y * size + x) * 4
            px[i:i + 4] = bytes((*rgb, int(a + 0.5)))
    return px


def write_dds(path, size, rgba):
    flags = 0x1 | 0x2 | 0x4 | 0x1000 | 0x8  # CAPS|HEIGHT|WIDTH|PIXELFORMAT|PITCH
    pitch = size * 4
    pf = struct.pack("<II4sIIIII", 32, 0x41, b"\0\0\0\0", 32,
                     0x00FF0000, 0x0000FF00, 0x000000FF, 0xFF000000)
    hdr = struct.pack("<4sIIIIIII", b"DDS ", 124, flags, size, size, pitch, 0, 1)
    hdr += b"\0" * 44 + pf + struct.pack("<IIIII", 0x1000, 0, 0, 0, 0)
    assert len(hdr) == 128
    bgra = bytearray(len(rgba))
    bgra[0::4] = rgba[2::4]; bgra[1::4] = rgba[1::4]
    bgra[2::4] = rgba[0::4]; bgra[3::4] = rgba[3::4]
    with open(path, "wb") as f:
        f.write(hdr + bgra)


def write_png(path, size, rgba):
    raw = b"".join(b"\0" + bytes(rgba[y * size * 4:(y + 1) * size * 4]) for y in range(size))
    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def main():
    mod_dir = sys.argv[1]
    preview = sys.argv[2] if len(sys.argv) > 2 else None
    for rel, size in TARGETS:
        rgba = render(size)
        out = os.path.join(mod_dir, rel)
        os.makedirs(out, exist_ok=True)
        p = os.path.join(out, NAME + ".DDS")
        write_dds(p, size, rgba)
        print(p, os.path.getsize(p))
        if preview:
            os.makedirs(preview, exist_ok=True)
            write_png(os.path.join(preview, f"{NAME}_{size}.png"), size, rgba)


if __name__ == "__main__":
    main()
