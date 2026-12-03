"""ScriptExtender/Lua/Core/BuildInfo.lua: znacznik buildu (data, wersja moda z meta.lsx, SE RequiredVersion).

Uzycie: python -I tools/gen_buildinfo.py [--quiet]   (wola build.ps1 przed pakowaniem)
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
    now = datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    body = ('-- GENEROWANE przez tools/gen_buildinfo.py (build.ps1). NIE EDYTOWAC RECZNIE.\n'
            'return {\n'
            f'    build = "{now}",\n'
            f'    modVersion = "{ver}",\n'
            f'    seRequiredVersion = {int(cfg["RequiredVersion"])},\n'
            '}\n')
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(body)
    if '--quiet' not in sys.argv:
        print(f'BuildInfo.lua: build {now}, mod {ver}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
