# Generuje GUI/metadata.lsx (metadane tekstur) dla wszystkich DDS w GUI/Assets.
# Format jak w Nightbringer/Duskblade/Mind Weaver (GUI/metadata.lsf po konwersji):
#   region "config" > node "config" > "entries" > "Object"(MapKey) > "entries"(h, mipcount, w)
#   MapKey = sciezka wzgledem GUI/ z rozszerzeniem .png (tak maja wzorce).
# Wzorce NIE maja wpisow dla GUI/AssetsLowRes, wiec tu tez ich nie ma.
# Uzycie: python -I gen_gui_metadata.py <katalog GUI> <plik wyjsciowy .lsx>
import os, struct, sys
from xml.sax.saxutils import quoteattr


def dds_info(path):
    with open(path, "rb") as f:
        d = f.read(32)
    if d[:4] != b"DDS ":
        raise ValueError(f"nie DDS: {path}")
    h, w = struct.unpack("<II", d[12:20])
    mips = struct.unpack("<I", d[28:32])[0] or 1
    return w, h, mips


def main():
    gui, out = sys.argv[1], sys.argv[2]
    assets = os.path.join(gui, "Assets")
    items = []
    for root, _, files in os.walk(assets):
        for fn in files:
            if fn.lower().endswith(".dds"):
                full = os.path.join(root, fn)
                rel = os.path.relpath(full, gui).replace("\\", "/")
                key = rel[: -len(".dds")] + ".png"
                items.append((key, *dds_info(full)))
    items.sort()
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        "<save>",
        '\t<version major="4" minor="8" revision="0" build="400" lslib_meta="v1,bswap_guids,lsf_keys_adjacency" />',
        '\t<region id="config">',
        '\t\t<node id="config">',
        "\t\t\t<children>",
        '\t\t\t\t<node id="entries">',
        "\t\t\t\t\t<children>",
    ]
    for key, w, h, mips in items:
        lines += [
            '\t\t\t\t\t\t<node id="Object">',
            f'\t\t\t\t\t\t\t<attribute id="MapKey" type="FixedString" value={quoteattr(key)} />',
            "\t\t\t\t\t\t\t<children>",
            '\t\t\t\t\t\t\t\t<node id="entries">',
            f'\t\t\t\t\t\t\t\t\t<attribute id="h" type="int16" value="{h}" />',
            f'\t\t\t\t\t\t\t\t\t<attribute id="mipcount" type="int8" value="{mips}" />',
            f'\t\t\t\t\t\t\t\t\t<attribute id="w" type="int16" value="{w}" />',
            "\t\t\t\t\t\t\t\t</node>",
            "\t\t\t\t\t\t\t</children>",
            "\t\t\t\t\t\t</node>",
        ]
    lines += ["\t\t\t\t\t</children>", "\t\t\t\t</node>", "\t\t\t</children>",
              "\t\t</node>", "\t</region>", "</save>", ""]
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
    for it in items:
        print(*it)


if __name__ == "__main__":
    main()
