# Ikony skilli Arrow Trickstera: art/icons/AT_Icon_*.png -> atlas + DDS per ikona (+ zasob Tricks).
#
# Wzorzec (analiza, nic nie kopiujemy): Blood Mage (BG3Reference/BloodMage), zweryfikowane naglowki i uklad:
#   Atlas  Public/<mod>/Assets/Textures/Icons/AT_Icons.dds   512x512, DXT5, 10 mipmap (BM BloodMageAtlas.dds)
#          komorka 64 px, siatka 8x8, ikona wypelnia cala komorke bez marginesu, puste komorki czarne (alfa 255),
#          UV z odsunieciem pol teksela: U1=(x+0.5)/512, U2=(x+63.5)/512 (BM GUI/BloodMageAtlas.lsx:9-12)
#   lsx    Public/<mod>/GUI/AT_Icons.lsx  IconUVList + TextureAtlasInfo (BM GUI/BloodMageAtlas.lsx)
#   Bank   Public/<mod>/Content/[PAK]_ArrowTrickster/<UUID>.lsx  TextureBank, ID = UUID atlasu
#          (BM/DA/NB: Content/[PAK]_*/<UUID>.lsf; build.ps1 konwertuje lsx -> lsf)
#   Per ikona w Mods/<mod>/GUI/ (nazwa = MapKey + .DDS, bez mipmap, jak BM):
#          Assets/Tooltips/Icons 380 BC7 | AssetsLowRes/Tooltips/Icons 192 BC7
#          Assets/ControllerUIIcons/skills_png 144 BC7 | AssetsLowRes/ControllerUIIcons/skills_png 72 BC7
#   Tricks (art/icons/AT_Icon_Tricks.png, RGBA): 6 plikow AT_Tricks.DDS (= Name zasobu), rozmiary/formaty jak kopie SoulEssence z MW;
#          Used/Missing = skala szarosci bazy (relacja zmierzona na MW), reszta = baza.
#
# Skalowanie: Lanczos (Pillow), z oryginalu bezposrednio do kazdego rozmiaru.
# Wyostrzenie: tylko 64 i 72 px (SHARPEN), patrz decyzje_i_zmiany.md.
# Kodery wlasne (numpy): BC7 tryb 6 (Pillow nie zapisuje BC7) i DXT1/DXT5 (koder Pillow dawal
# widoczne bloki na 64 px). Pillow sluzy tylko do wczytania PNG i skalowania; weryfikacja: dekoder Pillow.
# Regeneruje tylko, gdy zmienily sie zrodla lub ten skrypt (stempel art/icons/.generated.json); --force wymusza.
#
# Uzycie: python -P png_to_skill_icons.py <art/icons> <Mods/ArrowTrickster_...> <Public/ArrowTrickster_...> [--force] [--check]
import hashlib, json, os, re, struct, sys
import numpy as np
from PIL import Image, ImageFilter

ATLAS_UUID = "5c469753-6172-4232-9bc4-e3c4debe82d8"
ATLAS_NAME = "AT_Icons"
ATLAS_SIZE, CELL = 512, 64
BANK_DIR = "Content/[PAK]_ArrowTrickster"
TRICKS_KEY = "AT_Icon_Tricks"
# Nazwa pliku ikon zasobu = Name z ActionResourceDefinitions.lsx (wzorzec MW: zasob "MW_ArcanePool"
# ActionResourceDefinitions.lsx:98 -> GUI/Assets/**/MW_ArcanePool.DDS). Od 2026-11-26 zasob nazywa sie AT_Tricks.
RESOURCE_NAME = "AT_Tricks"
OLD_RESOURCE_FILES = ("Tricks.DDS",)  # stare nazwy, usuwane przy regeneracji
NAME_RE = re.compile(r"^AT_Icon_[A-Za-z0-9_]+$")
MIN_SIZE, EXPECTED_SIZE = 1024, 2048

# (podkatalog w GUI/, rozmiar, format)
PER_ICON = [
    ("Assets/Tooltips/Icons", 380, "BC7"),
    ("AssetsLowRes/Tooltips/Icons", 192, "BC7"),
    ("Assets/ControllerUIIcons/skills_png", 144, "BC7"),
    ("AssetsLowRes/ControllerUIIcons/skills_png", 72, "BC7"),
]
# Kontroler: BM ma tam DXT1 (18 plikow) i BC7 (BloodBulwark, Rend); wybrane BC7 (srednio ~4 dB PSNR
# lepiej niz DXT1, test 25.11). Powrot do DXT1: zmienic format w tabeli.
# Tricks.DDS: jak obecne pliki (kopie SoulEssence z MW), naglowki sprawdzone 25.11.
# Ostatnia kolumna: wariant obrazu. "base" = obraz bazowy; "gray" = skala szarosci (Rec.709), jasnosc x1.0,
# alfa bez zmian. Relacja zmierzona 26.11 na 14 zasobach MW: Used == Missing zawsze, nasycenie -> ~0,
# jasnosc nie spada (mediana x1.18), alfa ta sama. Decyzja autora: szarosc, jasnosc x1.0.
TRICKS = [
    ("Assets/ActionResources_c/Icons", 80, "DXT5", True, "base"),
    ("Assets/CC/icons_resources", 128, "DXT5", True, "base"),
    ("Assets/Shared/Resources", 48, "DXT5", True, "base"),
    ("Assets/Shared/Resources/Highlight", 48, "DXT5", True, "base"),
    ("Assets/Shared/Resources/Missing", 48, "BC7_SRGB", False, "gray"),
    ("Assets/Shared/Resources/Used", 48, "BC7_SRGB", False, "gray"),
]
GRAY_GAIN = 1.0
# Lekkie wyostrzenie (UnsharpMask: promien, procent, prog) tylko dla tych rozmiarow; None = brak.
# 25.11: porownanie Lanczos vs USM (0.6,50,0) vs (1.0,60,1): sam Lanczos sie nie rozmywa -> brak.
# Gdyby ikony na pasku byly miekkie: {64: (0.6, 50, 0), 72: (0.6, 50, 0)}.
SHARPEN = {64: None, 72: None}

DXGI = {"BC7": 98, "BC7_SRGB": 99}


# ---------------------------------------------------------------- skalowanie
def resized(img, size):
    out = img.resize((size, size), Image.LANCZOS)
    sh = SHARPEN.get(size)
    if sh:
        out = out.filter(ImageFilter.UnsharpMask(*sh))
    return out


def resize_any(img, size):
    # Obraz z przezroczystoscia: Lanczos na alfie premultiplikowanej (RGBa), zeby kolor spod alfa=0
    # nie dawal obwodki. Obraz w pelni nieprzezroczysty: zwykly resize (bit w bit jak dotad).
    if img.mode == "RGBA" and img.getextrema()[3][0] < 255:
        return img.convert("RGBa").resize((size, size), Image.LANCZOS).convert("RGBA")
    return img.resize((size, size), Image.LANCZOS)


def grayscale(img, gain=1.0):
    x = np.asarray(img.convert("RGBA")).astype(np.float64)
    lum = np.clip(np.rint((x[..., :3] @ [0.2126, 0.7152, 0.0722]) * gain), 0, 255)
    return Image.fromarray(np.dstack([lum, lum, lum, x[..., 3]]).astype(np.uint8), "RGBA")


# ---------------------------------------------------------------- BC7 tryb 6
_W4 = np.array([0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64], np.int32)
_QW = np.array([1.0, 1.0, 1.0, 16.0])


def _blocks(rgba):
    h, w, _ = rgba.shape
    ph, pw = -h % 4, -w % 4
    if ph or pw:
        rgba = np.pad(rgba, ((0, ph), (0, pw), (0, 0)), mode="edge")
        h, w = h + ph, w + pw
    b = rgba.reshape(h // 4, 4, w // 4, 4, 4).transpose(0, 2, 1, 3, 4)
    return b.reshape(-1, 16, 4)


def _quant_ep(e):
    # e: (N,4) float -> najlepszy (q 7-bit, p) dla calego punktu koncowego (p-bit wspolny dla RGBA)
    best_v, best_q, best_p, best_err = None, None, None, None
    for p in (0, 1):
        q = np.clip(np.rint((e - p) / 2.0), 0, 127).astype(np.int32)
        v = q * 2 + p
        err = (((v - e) ** 2) * _QW).sum(1)  # alfa wazona mocniej: nieprzezroczyste zostaje 255
        if best_err is None:
            best_v, best_q, best_p, best_err = v, q, np.full(len(e), p), err
        else:
            m = err < best_err
            best_v[m], best_q[m], best_p[m], best_err[m] = v[m], q[m], p, err[m]
    return best_v, best_q, best_p


def _palette(v0, v1):
    w = _W4[None, :, None]
    return ((64 - w) * v0[:, None, :] + w * v1[:, None, :] + 32) >> 6  # (N,16,4)


def _indices(px, pal, wt=None):
    sq = (px[:, :, None, :] - pal[:, None, :, :]) ** 2  # (N,16,16,4)
    d = sq.sum(3) if wt is None else (sq * wt[:, :, None, :]).sum(3)
    return d.argmin(2), d.min(2).sum(1)


def _alpha_prep(px):
    # Tylko obrazy z przezroczystoscia (Tricks): kolor pikseli prawie przezroczystych jest niewidoczny,
    # wiec wypelniamy go srednia koloru bloku wazona alfa (punkty leza blizej jednej prostej w RGBA),
    # a blad koloru przy wyborze indeksow wazymy alfa piksela; blad alfy z waga ALPHA_W.
    a = px[:, :, 3:4].astype(np.float64)
    wsum = a.sum(1)
    mean = np.where(wsum > 0, (px[:, :, :3] * a).sum(1) / np.maximum(wsum, 1e-9), 0)
    out = px.copy()
    low = px[:, :, 3] < 8
    out[:, :, :3] = np.where(low[:, :, None], np.rint(mean)[:, None, :].astype(np.int32), px[:, :, :3])
    wt = np.concatenate([np.repeat(a / 255.0 + 0.02, 3, 2), np.full_like(a, ALPHA_W)], 2)
    return out, wt


ALPHA_W = 16.0  # 26.11, Tricks Used 48: bez opcji alfa 19,1 dB; W=4: 41,8; W=16: 44,9 dB (RGB 32,8 dB)


def bc7_encode(rgba, alpha_aware=False):
    px = _blocks(rgba).astype(np.int32)
    return b"".join(_bc7_chunk(px[i:i + 1024], alpha_aware) for i in range(0, len(px), 1024))


def _bc7_chunk(px, alpha_aware=False):
    wt = None
    if alpha_aware:
        px, wt = _alpha_prep(px)
    n = len(px)
    f = px.astype(np.float64)
    mean = f.mean(1)
    c = f - mean[:, None, :]
    cov = np.einsum("nki,nkj->nij", c, c)
    axis = np.tile(np.array([0.5, 0.5, 0.5, 0.5]), (n, 1)) + np.diagonal(cov, axis1=1, axis2=2) * 1e-3
    for _ in range(8):
        axis = np.einsum("nij,nj->ni", cov, axis)
        nrm = np.linalg.norm(axis, axis=1, keepdims=True)
        axis = np.where(nrm > 1e-9, axis / np.maximum(nrm, 1e-12), np.array([0.5, 0.5, 0.5, 0.5]))
    t = np.einsum("nki,ni->nk", c, axis)
    e0 = np.clip(mean + t.min(1)[:, None] * axis, 0, 255)
    e1 = np.clip(mean + t.max(1)[:, None] * axis, 0, 255)
    v0, q0, p0 = _quant_ep(e0)
    v1, q1, p1 = _quant_ep(e1)
    idx, err = _indices(px, _palette(v0, v1), wt)
    # 2 iteracje dopasowania najmniejszych kwadratow koncow do wybranych indeksow
    for _ in range(2):
        w = _W4[idx].astype(np.float64) / 64.0  # (N,16)
        a = ((1 - w) ** 2).sum(1); b = ((1 - w) * w).sum(1); d = (w ** 2).sum(1)
        det = a * d - b * b
        ok = np.abs(det) > 1e-9
        x0 = ((1 - w)[:, :, None] * f).sum(1); x1 = (w[:, :, None] * f).sum(1)
        safe = np.where(ok, det, 1.0)[:, None]
        n0 = np.clip((d[:, None] * x0 - b[:, None] * x1) / safe, 0, 255)
        n1 = np.clip((a[:, None] * x1 - b[:, None] * x0) / safe, 0, 255)
        nv0, nq0, np0 = _quant_ep(n0)
        nv1, nq1, np1 = _quant_ep(n1)
        nidx, nerr = _indices(px, _palette(nv0, nv1), wt)
        m = ok & (nerr < err)
        v0[m], q0[m], p0[m], v1[m], q1[m], p1[m] = nv0[m], nq0[m], np0[m], nv1[m], nq1[m], np1[m]
        idx[m], err[m] = nidx[m], nerr[m]
    # indeks kotwicy (piksel 0) musi miec MSB = 0
    sw = idx[:, 0] >= 8
    q0[sw], q1[sw] = q1[sw].copy(), q0[sw].copy()
    p0[sw], p1[sw] = p1[sw].copy(), p0[sw].copy()
    idx[sw] = 15 - idx[sw]
    bits = np.zeros((n, 128), np.uint8)
    bits[:, 6] = 1  # tryb 6
    pos = 7
    for ch in range(4):
        for q in (q0, q1):
            for k in range(7):
                bits[:, pos + k] = (q[:, ch] >> k) & 1
            pos += 7
    bits[:, 63] = p0; bits[:, 64] = p1
    pos = 65
    for i in range(16):
        nb = 3 if i == 0 else 4
        for k in range(nb):
            bits[:, pos + k] = (idx[:, i] >> k) & 1
        pos += nb
    assert pos == 128
    return np.packbits(bits, axis=1, bitorder="little").tobytes()


# ---------------------------------------------------------------- BC1/BC3 (DXT1/DXT5)
_W3 = np.array([0.0, 1.0, 1 / 3, 2 / 3])  # wagi koloru c1 dla indeksow 0..3 (tryb 4-kolorowy)


def _to565(e):
    r = np.clip(np.rint(e[:, 0] * 31 / 255), 0, 31).astype(np.int32)
    g = np.clip(np.rint(e[:, 1] * 63 / 255), 0, 63).astype(np.int32)
    b = np.clip(np.rint(e[:, 2] * 31 / 255), 0, 31).astype(np.int32)
    v = (r << 11) | (g << 5) | b
    rgb = np.stack([(r << 3) | (r >> 2), (g << 2) | (g >> 4), (b << 3) | (b >> 2)], 1).astype(np.float64)
    return v, rgb


def _bc1_fit(f, c0, c1):
    pal = c0[:, None, :] * (1 - _W3[None, :, None]) + c1[:, None, :] * _W3[None, :, None]
    d = ((f[:, :, None, :] - pal[:, None, :, :]) ** 2).sum(3)
    return d.argmin(2), d.min(2).sum(1)


def bc1_color(px):
    # px (N,16,4) int -> (N,8) bajtow bloku koloru (tryb 4-kolorowy, c0 > c1)
    f = px[:, :, :3].astype(np.float64)
    n = len(f)
    mean = f.mean(1)
    c = f - mean[:, None, :]
    cov = np.einsum("nki,nkj->nij", c, c)
    axis = np.tile(np.array([0.577, 0.577, 0.577]), (n, 1))
    for _ in range(8):
        axis = np.einsum("nij,nj->ni", cov, axis)
        nrm = np.linalg.norm(axis, axis=1, keepdims=True)
        axis = np.where(nrm > 1e-9, axis / np.maximum(nrm, 1e-12), np.array([0.577, 0.577, 0.577]))
    t = np.einsum("nki,ni->nk", c, axis)
    v0, c0 = _to565(np.clip(mean + t.max(1)[:, None] * axis, 0, 255))
    v1, c1 = _to565(np.clip(mean + t.min(1)[:, None] * axis, 0, 255))
    idx, err = _bc1_fit(f, c0, c1)
    for _ in range(2):
        w = _W3[idx]
        a = ((1 - w) ** 2).sum(1); b = ((1 - w) * w).sum(1); d = (w ** 2).sum(1)
        det = a * d - b * b
        ok = np.abs(det) > 1e-9
        x0 = ((1 - w)[:, :, None] * f).sum(1); x1 = (w[:, :, None] * f).sum(1)
        safe = np.where(ok, det, 1.0)[:, None]
        nv0, nc0 = _to565(np.clip((d[:, None] * x0 - b[:, None] * x1) / safe, 0, 255))
        nv1, nc1 = _to565(np.clip((a[:, None] * x1 - b[:, None] * x0) / safe, 0, 255))
        nidx, nerr = _bc1_fit(f, nc0, nc1)
        m = ok & (nerr < err)
        v0[m], c0[m], v1[m], c1[m], idx[m], err[m] = nv0[m], nc0[m], nv1[m], nc1[m], nidx[m], nerr[m]
    # tryb 4-kolorowy wymaga v0 > v1: zamiana koncow odwraca indeksy (0<->1, 2<->3)
    sw = v0 < v1
    v0[sw], v1[sw] = v1[sw].copy(), v0[sw].copy()
    idx[sw] = np.array([1, 0, 3, 2])[idx[sw]]
    eq = v0 == v1
    idx[eq] = 0
    words = (idx.astype(np.uint32) << (2 * np.arange(16, dtype=np.uint32))).sum(1).astype(np.uint32)
    out = np.zeros((n, 8), np.uint8)
    out[:, 0:2] = v0.astype("<u2").view(np.uint8).reshape(n, 2)
    out[:, 2:4] = v1.astype("<u2").view(np.uint8).reshape(n, 2)
    out[:, 4:8] = words.astype("<u4").view(np.uint8).reshape(n, 4)
    return out


def bc3_alpha(px):
    a = px[:, :, 3].astype(np.int32)
    n = len(a)
    a0, a1 = a.max(1), a.min(1)  # a0 > a1: tryb 8 wartosci; a0 == a1: wszystkie indeksy 0
    pal = np.stack([a0, a1] + [((7 - i) * a0 + i * a1) // 7 for i in range(1, 7)], 1)
    idx = np.abs(a[:, :, None] - pal[:, None, :]).argmin(2)
    idx[a0 == a1] = 0
    bits = (idx.astype(np.uint64) << (3 * np.arange(16, dtype=np.uint64))).sum(1)
    out = np.zeros((n, 8), np.uint8)
    out[:, 0], out[:, 1] = a0, a1
    out[:, 2:8] = bits.astype("<u8").view(np.uint8).reshape(n, 8)[:, :6]
    return out


def bc_encode(rgba, fmt):
    px = _blocks(rgba).astype(np.int32)
    parts = []
    for i in range(0, len(px), 2048):
        ch = px[i:i + 2048]
        col = bc1_color(ch)
        parts.append((np.concatenate([bc3_alpha(ch), col], 1) if fmt == "DXT5" else col).tobytes())
    return b"".join(parts)


# ---------------------------------------------------------------- DDS
def encode_level(img, fmt, alpha_aware=False):
    rgba = np.asarray(img.convert("RGBA"))
    if fmt in ("DXT1", "DXT5"):
        return bc_encode(rgba, fmt)
    return bc7_encode(rgba, alpha_aware)


def write_dds(path, img, fmt, mips, alpha_aware=False):
    # Naglowek jak w BM: flags 0xA1007, linear size = poziom 0, depth 1; caps 0x1000 (+0x400008 z mipmapami)
    size = img.size[0]
    levels = [img]
    if mips:
        s = size
        while s > 1:
            s = max(1, s // 2)
            levels.append(resize_any(img, s))
    data = [encode_level(l, fmt, alpha_aware) for l in levels]
    caps = 0x401008 if len(levels) > 1 else 0x1000
    fourcc = b"DX10" if fmt.startswith("BC7") else fmt.encode()
    hdr = struct_pack("<4sIIIIIII", b"DDS ", 124, 0xA1007, size, size, len(data[0]), 1, len(levels))
    hdr += b"\0" * 44 + struct_pack("<II4sIIIII", 32, 4, fourcc, 0, 0, 0, 0, 0)
    hdr += struct_pack("<IIIII", caps, 0, 0, 0, 0)
    if fourcc == b"DX10":
        hdr += struct_pack("<IIIII", DXGI[fmt], 3, 0, 1, 0)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as fh:
        fh.write(hdr + b"".join(data))


struct_pack = struct.pack


# ---------------------------------------------------------------- lsx
def _f(v):
    return f"{v:.8g}"


def atlas_lsx(keys):
    L = ['<?xml version="1.0" encoding="UTF-8"?>', "<save>",
         '    <version major="4" minor="7" revision="1" build="3"/>',
         '    <region id="IconUVList">', '        <node id="root">', "            <children>"]
    for i, k in enumerate(keys):
        x, y = (i % 8) * CELL, (i // 8) * CELL
        u1, u2 = (x + 0.5) / ATLAS_SIZE, (x + CELL - 0.5) / ATLAS_SIZE
        v1, v2 = (y + 0.5) / ATLAS_SIZE, (y + CELL - 0.5) / ATLAS_SIZE
        L += ['                <node id="IconUV">',
              f'                    <attribute id="MapKey" type="FixedString" value="{k}"/>',
              f'                    <attribute id="U1" type="float" value="{_f(u1)}"/>',
              f'                    <attribute id="U2" type="float" value="{_f(u2)}"/>',
              f'                    <attribute id="V1" type="float" value="{_f(v1)}"/>',
              f'                    <attribute id="V2" type="float" value="{_f(v2)}"/>',
              "                </node>"]
    L += ["            </children>", "        </node>", "    </region>",
          '    <region id="TextureAtlasInfo">', '        <node id="root">', "            <children>",
          '                <node id="TextureAtlasIconSize">',
          f'                    <attribute id="Height" type="int32" value="{CELL}"/>',
          f'                    <attribute id="Width" type="int32" value="{CELL}"/>',
          "                </node>",
          '                <node id="TextureAtlasPath">',
          f'                    <attribute id="Path" type="string" value="Assets/Textures/Icons/{ATLAS_NAME}.dds"/>',
          f'                    <attribute id="UUID" type="FixedString" value="{ATLAS_UUID}"/>',
          "                </node>",
          '                <node id="TextureAtlasTextureSize">',
          f'                    <attribute id="Height" type="int32" value="{ATLAS_SIZE}"/>',
          f'                    <attribute id="Width" type="int32" value="{ATLAS_SIZE}"/>',
          "                </node>",
          "            </children>", "        </node>", "    </region>", "</save>", ""]
    return "\n".join(L)


def bank_lsx(mod_folder):
    # Schemat 1:1 jak BM/DA/NB TextureBank (Type 1, SRGB False, Streaming True, Template = Name)
    src = f"Public/{mod_folder}/Assets/Textures/Icons/{ATLAS_NAME}.dds"
    return "\n".join([
        '<?xml version="1.0" encoding="utf-8"?>', "<save>",
        '\t<version major="4" minor="7" revision="1" build="3" lslib_meta="v1,bswap_guids,lsf_keys_adjacency" />',
        '\t<region id="TextureBank">', '\t\t<node id="TextureBank">', "\t\t\t<children>",
        '\t\t\t\t<node id="Resource">',
        f'\t\t\t\t\t<attribute id="ID" type="FixedString" value="{ATLAS_UUID}" />',
        f'\t\t\t\t\t<attribute id="Name" type="LSString" value="{ATLAS_NAME}" />',
        f'\t\t\t\t\t<attribute id="SourceFile" type="LSString" value="{src}" />',
        f'\t\t\t\t\t<attribute id="Template" type="FixedString" value="{ATLAS_NAME}" />',
        '\t\t\t\t\t<attribute id="Streaming" type="bool" value="True" />',
        '\t\t\t\t\t<attribute id="Type" type="int32" value="1" />',
        '\t\t\t\t\t<attribute id="SRGB" type="bool" value="False" />',
        f'\t\t\t\t\t<attribute id="Width" type="int32" value="{ATLAS_SIZE}" />',
        f'\t\t\t\t\t<attribute id="Height" type="int32" value="{ATLAS_SIZE}" />',
        '\t\t\t\t\t<attribute id="Depth" type="int32" value="1" />',
        "\t\t\t\t</node>", "\t\t\t</children>", "\t\t</node>", "\t</region>", "</save>", ""])


# ---------------------------------------------------------------- glowna logika
def load_sources(art):
    srcs, errors = {}, []
    for fn in sorted(os.listdir(art)):
        if not fn.lower().endswith(".png"):
            continue
        key = fn[:-4]
        if not NAME_RE.match(key):
            errors.append(f"{fn}: nazwa nie pasuje do AT_Icon_<Nazwa>.png")
            continue
        p = os.path.join(art, fn)
        with Image.open(p) as im:
            w, h, mode = im.size[0], im.size[1], im.mode
        msg = f"{fn}: {w}x{h} {mode}"
        if w != h:
            errors.append(msg + " -> NIE KWADRAT (nie przycinam)")
        elif w < MIN_SIZE:
            errors.append(msg + f" -> za maly (min. {MIN_SIZE})")
        else:
            if w != EXPECTED_SIZE:
                msg += f" (uwaga: oczekiwane {EXPECTED_SIZE})"
            srcs[key] = p
        print(msg)
    return srcs, errors


def stamp_of(srcs):
    h = {k: hashlib.sha1(open(p, "rb").read()).hexdigest() for k, p in srcs.items()}
    h["__tool__"] = hashlib.sha1(open(os.path.abspath(__file__), "rb").read()).hexdigest()
    return h


def main():
    art, mod, pub = sys.argv[1], sys.argv[2], sys.argv[3]
    force, check = "--force" in sys.argv, "--check" in sys.argv
    srcs, errors = load_sources(art)
    if errors:
        print("BLEDY:\n  " + "\n  ".join(errors))
        sys.exit(1)
    keys = [k for k in srcs if k != TRICKS_KEY]
    if len(keys) > (ATLAS_SIZE // CELL) ** 2:
        sys.exit(f"za duzo ikon na atlas {ATLAS_SIZE}: {len(keys)}")
    if TRICKS_KEY not in srcs:
        print(f"brak {TRICKS_KEY}.png: {RESOURCE_NAME}.DDS bez zmian")
    if check:
        return
    stamp_path = os.path.join(art, ".generated.json")
    stamp = stamp_of(srcs)
    gui = os.path.join(mod, "GUI")
    atlas_path = os.path.join(pub, "Assets", "Textures", "Icons", ATLAS_NAME + ".dds")
    if not force and os.path.exists(stamp_path) and os.path.exists(atlas_path):
        if json.load(open(stamp_path)) == stamp:
            print("ikony aktualne (bez zmian)")
            return

    atlas = Image.new("RGBA", (ATLAS_SIZE, ATLAS_SIZE), (0, 0, 0, 255))
    for i, key in enumerate(keys):
        src = Image.open(srcs[key]).convert("RGBA")
        for sub, size, fmt in PER_ICON:
            write_dds(os.path.join(gui, sub, key + ".DDS"), resized(src, size), fmt, mips=False)
        atlas.paste(resized(src, CELL), ((i % 8) * CELL, (i // 8) * CELL))
        print(f"  {key}: 380/192/144/72 + komorka {i} ({i % 8},{i // 8})")
    # usun stare DDS ikon, ktorych juz nie ma w art/
    for sub, _, _ in PER_ICON:
        d = os.path.join(gui, sub)
        for fn in (os.listdir(d) if os.path.isdir(d) else []):
            if fn.startswith("AT_Icon_") and fn[:-4] not in keys:
                os.remove(os.path.join(d, fn))
                print(f"  usuniety nieaktualny {sub}/{fn}")
    write_dds(atlas_path, atlas, "DXT5", mips=True)
    os.makedirs(os.path.join(pub, "GUI"), exist_ok=True)
    with open(os.path.join(pub, "GUI", ATLAS_NAME + ".lsx"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(atlas_lsx(keys))
    bank_dir = os.path.join(pub, *BANK_DIR.split("/"))
    os.makedirs(bank_dir, exist_ok=True)
    with open(os.path.join(bank_dir, ATLAS_UUID + ".lsx"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(bank_lsx(os.path.basename(os.path.normpath(pub))))
    print(f"  atlas {ATLAS_NAME}.dds ({len(keys)} ikon), GUI/{ATLAS_NAME}.lsx, {BANK_DIR}/{ATLAS_UUID}.lsx")

    if TRICKS_KEY in srcs:
        src = Image.open(srcs[TRICKS_KEY]).convert("RGBA")
        if src.getextrema()[3][0] == 255:
            print("  UWAGA: AT_Icon_Tricks.png bez przezroczystosci; obecne ikony zasobu maja przezroczyste tlo")
        for sub, size, fmt, mips, variant in TRICKS:
            img = resize_any(src, size)
            if variant == "gray":
                img = grayscale(img, GRAY_GAIN)
            write_dds(os.path.join(gui, sub, RESOURCE_NAME + ".DDS"), img, fmt, mips, alpha_aware=True)
            for old in OLD_RESOURCE_FILES:
                if os.path.exists(os.path.join(gui, sub, old)):
                    os.remove(os.path.join(gui, sub, old))
                    print(f"  usuniety stary {sub}/{old}")
        print(f"  {RESOURCE_NAME}.DDS: 6 plikow (Used/Missing w skali szarosci)")
    with open(stamp_path, "w") as fh:
        json.dump(stamp, fh, indent=1)


if __name__ == "__main__":
    main()
