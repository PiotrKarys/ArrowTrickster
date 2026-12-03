# Konwertuje ikony klasy z art/ (PNG RGBA, gotowe rozmiary, BEZ skalowania) na DDS
# w tym samym formacie co placeholdery: nieskompresowane A8R8G8B8, bez mipmap.
# Jesli tlo jest nieprzezroczyste (jednolite, jasne/ciemne w rogach), wycina je do alfy
# z miekka krawedzia (alfa liczona z odleglosci koloru od koloru tla).
# Uzycie: python -I png_to_class_icons.py <katalog art> <katalog Mods/ArrowTrickster_...> [--check]
import os, struct, sys, zlib

NAME = "AT_ArrowTrickster"
TARGETS = [  # (plik w art/, sciezka w modzie)
    ("ArrowTrickster_300px.png", "GUI/Assets/ClassIcons"),
    ("ArrowTrickster_144px.png", "GUI/Assets/ClassIcons/hotbar"),
    ("ArrowTrickster_152px.png", "GUI/AssetsLowRes/ClassIcons"),
]
# ArrowTrickster_112px.png zostaje w art/ jako zapas (rozmiar hotbaru Duskblade'a), nie pakujemy.
BG_TOL_LO, BG_TOL_HI = 24.0, 72.0  # odleglosc RGB: <=LO tlo (alfa 0), >=HI obiekt (alfa 255)


def read_png(path):
    d = open(path, "rb").read()
    assert d[:8] == b"\x89PNG\r\n\x1a\n", path
    i, idat = 8, b""
    while i < len(d):
        n = struct.unpack(">I", d[i:i + 4])[0]
        t, c = d[i + 4:i + 8], d[i + 8:i + 8 + n]
        if t == b"IHDR":
            w, h, bd, ct, _, _, il = struct.unpack(">IIBBBBB", c)
            assert bd == 8 and il == 0 and ct in (2, 6), f"nieobslugiwany PNG: bd={bd} ct={ct} il={il}"
        elif t == b"IDAT":
            idat += c
        i += 12 + n
    bpp = 4 if ct == 6 else 3
    raw, st, prev, out, pos = zlib.decompress(idat), w * bpp, bytearray(w * bpp), bytearray(), 0
    for _ in range(h):
        f, line = raw[pos], bytearray(raw[pos + 1:pos + 1 + st]); pos += 1 + st
        for x in range(st):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c; pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c))) & 255
        if bpp == 3:
            out += b"".join(bytes(line[k:k + 3]) + b"\xff" for k in range(0, st, 3))
        else:
            out += line
        prev = line
    return w, h, out  # RGBA


def analyze(w, h, px):
    a = px[3::4]
    transparent = sum(1 for v in a if v < 16) / len(a)
    corners = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]
    cpx = [tuple(px[(y * w + x) * 4:(y * w + x) * 4 + 4]) for x, y in corners]
    return transparent, cpx


def key_out(w, h, px, bg):
    out = bytearray(px)
    for i in range(0, len(px), 4):
        dist = sum((px[i + k] - bg[k]) ** 2 for k in range(3)) ** 0.5
        t = min(1.0, max(0.0, (dist - BG_TOL_LO) / (BG_TOL_HI - BG_TOL_LO)))
        out[i + 3] = int(px[i + 3] * t + 0.5)
    return out


def write_dds(path, size, rgba):
    flags = 0x1 | 0x2 | 0x4 | 0x1000 | 0x8
    pf = struct.pack("<II4sIIIII", 32, 0x41, b"\0\0\0\0", 32, 0x00FF0000, 0x0000FF00, 0x000000FF, 0xFF000000)
    hdr = struct.pack("<4sIIIIIII", b"DDS ", 124, flags, size, size, size * 4, 0, 1)
    hdr += b"\0" * 44 + pf + struct.pack("<IIIII", 0x1000, 0, 0, 0, 0)
    bgra = bytearray(len(rgba))
    bgra[0::4] = rgba[2::4]; bgra[1::4] = rgba[1::4]; bgra[2::4] = rgba[0::4]; bgra[3::4] = rgba[3::4]
    with open(path, "wb") as f:
        f.write(hdr + bgra)


def main():
    art, mod = sys.argv[1], sys.argv[2]
    check = "--check" in sys.argv
    for fn, rel in TARGETS + [("ArrowTrickster_112px.png", None)]:
        w, h, px = read_png(os.path.join(art, fn))
        assert w == h, fn
        tr, cpx = analyze(w, h, px)
        opaque_bg = tr < 0.02 and all(c[3] > 240 for c in cpx) and len({c[:3] for c in cpx}) == 1
        print(f"{fn}: {w}x{h}, przezroczyste {tr:.0%}, rogi {cpx}, nieprzezroczyste tlo: {opaque_bg}")
        if check or rel is None:
            continue
        if opaque_bg:
            px = key_out(w, h, px, cpx[0][:3])
            print(f"  wycieto tlo {cpx[0][:3]} -> przezroczyste {analyze(w, h, px)[0]:.0%}")
        out = os.path.join(mod, rel)
        os.makedirs(out, exist_ok=True)
        p = os.path.join(out, NAME + ".DDS")
        write_dds(p, w, px)
        print(f"  -> {p} ({os.path.getsize(p)} B)")


if __name__ == "__main__":
    main()
