"""ScriptExtender/Lua/Core/BuildInfo.lua: znacznik buildu (data, wersja moda z meta.lsx, SE RequiredVersion).

Uzycie: python -I tools/gen_buildinfo.py [--quiet] [--check] [--stamp] [--release] [--out <plik>]
  Plik w repo (bez --out) jest STALY: build = "dev", release = false - zmienia sie tylko z wersja moda albo SE
  (2026-12-10: wczesniej data buildu w repo = plik wiecznie zmieniony w git).
  --stamp: build = data i godzina (build.ps1 pisze tak kopie w stagingu, --out) -> data buildu w paku i w raportach testow.
  --release: release = true (wydanie: diagnostyka wylaczona, Core/Log.lua; audyt D5), tylko kopia w stagingu.
  --check: kod 1, gdy plik w repo rozni sie od stalej postaci (check_mod).
"""
import datetime
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
mods = os.path.join(ROOT, 'Mods')
NAME = [d for d in os.listdir(mods) if os.path.isdir(os.path.join(mods, d))][0]
MOD_DIR = os.path.join(mods, NAME)
SE = os.path.join(MOD_DIR, 'ScriptExtender')
OUT = os.path.join(SE, 'Lua', 'Core', 'BuildInfo.lua')


def main():
    meta = open(os.path.join(MOD_DIR, 'meta.lsx'), encoding='utf-8').read()
    m = re.search(r'<node id="ModuleInfo">.*?id="Version64" type="int64" value="(\d+)"', meta, re.S)
    v = int(m.group(1)) if m else 0
    ver = f'{v >> 55}.{(v >> 47) & 0xFF}.{(v >> 31) & 0xFFFF}.{v & 0x7FFFFFFF}'
    cfg = json.load(open(os.path.join(SE, 'Config.json'), encoding='utf-8'))
    now = datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S') if '--stamp' in sys.argv else 'dev'
    body = ('-- GENEROWANE przez tools/gen_buildinfo.py (build.ps1). NIE EDYTOWAC RECZNIE.\n'
            'return {\n'
            f'    build = "{now}",\n'
            f'    modVersion = "{ver}",\n'
            f'    seRequiredVersion = {int(cfg["RequiredVersion"])},\n'
            f'    release = {"true" if "--release" in sys.argv else "false"},\n'
            '}\n')
    out = OUT
    if '--check' in sys.argv:
        cur = open(OUT, encoding='utf-8').read() if os.path.isfile(OUT) else ''
        if cur.replace('\r\n', '\n') != body:
            print('BuildInfo.lua w repo nie jest stala postacia (build = "dev"); uruchom python -I tools/gen_buildinfo.py')
            return 1
        return 0
    if '--out' in sys.argv:
        out = sys.argv[sys.argv.index('--out') + 1]
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, 'w', encoding='utf-8', newline='\n') as f:
        f.write(body)
    if '--quiet' not in sys.argv:
        print(f'BuildInfo.lua: build {now}, mod {ver}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
