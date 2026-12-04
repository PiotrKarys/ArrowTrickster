"""Testy offline Lua moda (atrapa BG3SE): python -P tools/offline/run_tests.py [static|state|...] [--level N] [--filter X]
[--baseline plik.json] [--save plik.json]

Atrapa: tools/offline/prelude.lua (Ext, Osi, swiat gry), staty moda z Public/.../Stats/Generated/Data (z dziedziczeniem `using`).
Postac gospodarza = AT na poziomie --level (domyslnie 20) z pasywkami i spellami z progresji (Core/ProgressionData.lua).
Wynik: podsumowanie PASS/FAIL/SKIP/N/A + lista FAIL. --baseline: porownanie z poprzednim wynikiem (nowe FAIL = blad).
Wymaga lupa (pip install --user lupa), dlatego -P zamiast -I (jak check_mod dla skladni).
"""
import json
import os
import re
import sys

import lupa.lua54 as L

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MOD = [d for d in os.listdir(os.path.join(ROOT, "Mods")) if os.path.isdir(os.path.join(ROOT, "Mods", d))][0]
LUA = os.path.join(ROOT, "Mods", MOD, "ScriptExtender", "Lua")
STATS = os.path.join(ROOT, "Public", MOD, "Stats", "Generated", "Data")
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, "tmp", "offline_out")
_CONST = open(os.path.join(LUA, "Core", "Constants.lua"), encoding="utf-8").read()
CLASS_UUID = re.search(r'C\.CLASS_UUID = "([0-9a-f-]{36})"', _CONST).group(1)
RES_UUID = re.search(r'C\.RESOURCE_UUID = "([0-9a-f-]{36})"', _CONST).group(1)
HOST = "S_Player_Test_00000000-0000-0000-0000-0000000000a1"


def parse_stats():
    raw = {}
    for fn in sorted(os.listdir(STATS)):
        if not fn.endswith(".txt"):
            continue
        cur = None
        for line in open(os.path.join(STATS, fn), encoding="utf-8"):
            line = line.strip()
            m = re.match(r'new entry "([^"]+)"', line)
            if m:
                cur = {"_name": m.group(1), "_using": None, "_fields": {}}
                raw[m.group(1)] = cur
                continue
            if cur is None:
                continue
            m = re.match(r'type "([^"]+)"', line)
            if m:
                cur["_type"] = m.group(1)
                continue
            m = re.match(r'using "([^"]+)"', line)
            if m:
                cur["_using"] = m.group(1)
                continue
            m = re.match(r'data "([^"]+)" "(.*)"$', line)
            if m:
                cur["_fields"][m.group(1)] = m.group(2)
    resolved = {}

    def res(name, depth=0):
        if name in resolved:
            return resolved[name]
        e = raw.get(name)
        if e is None or depth > 20:
            return None
        out = {}
        if e["_using"]:
            base = res(e["_using"], depth + 1)
            if base:
                out.update(base)
            out["Using"] = e["_using"]
        out.update(e["_fields"])
        out["Name"] = name
        resolved[name] = out
        return out

    for n in raw:
        res(n)
    return resolved


def main(argv):
    level = 20
    tiers, filt, baseline, save, execf = [], None, None, None, None
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--level":
            level = int(argv[i + 1]); i += 2; continue
        if a == "--filter":
            filt = argv[i + 1]; i += 2; continue
        if a == "--baseline":
            baseline = argv[i + 1]; i += 2; continue
        if a == "--exec":
            execf = argv[i + 1]; i += 2; continue
        if a == "--save":
            save = argv[i + 1]; i += 2; continue
        tiers.append(a); i += 1
    os.makedirs(OUT, exist_ok=True)
    stats = parse_stats()
    rt = L.LuaRuntime(unpack_returned_tuples=True)
    g = rt.globals()
    lua_cache = {}

    def py_stat(name):
        s = stats.get(str(name))
        if s is None:
            return None
        if name not in lua_cache:
            lua_cache[name] = rt.table_from(s)
        return lua_cache[name]

    def py_read(path):
        p = os.path.join(LUA, str(path).replace("/", os.sep))
        if not os.path.exists(p):
            return None
        return open(p, encoding="utf-8").read()

    def to_lua(v):
        if isinstance(v, dict):
            return rt.table_from({k: to_lua(x) for k, x in v.items()})
        if isinstance(v, list):
            return rt.table_from([to_lua(x) for x in v])
        return v

    def py_save(name, content):
        open(os.path.join(OUT, str(name)), "w", encoding="utf-8").write(str(content))

    def py_load(name):
        p = os.path.join(OUT, str(name))
        return open(p, encoding="utf-8").read() if os.path.exists(p) else None

    g.PY_STAT = py_stat
    g.PY_READ = py_read
    g.PY_JSON_STR = lambda s: json.dumps(str(s), ensure_ascii=False)
    g.PY_JSON_PARSE = lambda s: to_lua(json.loads(str(s)))
    g.PY_SAVE = py_save
    g.PY_LOAD = py_load
    g.PY_CLASS_UUID = CLASS_UUID
    rt.execute(open(os.path.join(HERE, "prelude.lua"), encoding="utf-8").read())
    rt.execute('Ext.Require("BootstrapServer.lua")')
    # gospodarz AT na poziomie `level` z pasywkami z progresji
    rt.execute(f'''
        local host = "{HOST}"
        WORLD.host = host
        local c = W_ADD("{HOST[-36:]}", {{level = {level}}})
        local P = Ext.Require("Core/ProgressionData.lua")
        for l = 1, {level} do
            local row = P.levels[l] or {{}}
            for _, p in ipairs(row.passivesAdded or {{}}) do c.passives[p] = true end
            for _, p in ipairs(row.passivesRemoved or {{}}) do c.passives[p] = nil end
            for _, sp in ipairs(row.spells or {{}}) do c.spells[sp] = true end
        end
        local pool = 0
        for l = 1, {level} do pool = pool + ((P.levels[l] or {{}}).resource or 0) end
        c.res["{RES_UUID}"] = {{{{Amount = pool + 1, MaxAmount = pool + 1}}}}   -- + (Dex 16 + Cha 16) / 4 = 1
    ''')
    if execf:
        # symulacja: skrypt Lua na zaladowanym modzie i swiecie atrapy (print -> stdout)
        rt.execute(open(execf, encoding="utf-8").read())
        rt.execute("PUMP()")
        for l in rt.globals().LOGS.values():
            if str(l).startswith("E"):
                print("  LOG", str(l)[:300])
        unknown = sorted(str(k) for k in rt.globals().OSI_UNKNOWN.keys())
        if unknown:
            print("  FAIL atrapy (D8): Osi bez modelu:", ", ".join(unknown))
            return 1
        return 0
    args = list(tiers or ["static"])
    if filt:
        args.append(filt)
    rt.globals().RUN_ARGS = rt.table_from(args)
    rt.execute('COMMANDS.at_test("at_test", table.unpack(RUN_ARGS))')
    rt.execute("PUMP()")
    rep_path = os.path.join(OUT, "AT_TestReport.json")
    if not os.path.exists(rep_path):
        print("BRAK RAPORTU")
        for l in list(rt.globals().LOGS.values())[-30:]:
            print(" ", l)
        return 2
    rep = json.load(open(rep_path, encoding="utf-8"))
    s = rep["summary"]
    print(f"OFFLINE {'+'.join(rep['tiers'])} (poz. {level}): PASS {s.get('pass', 0)}, FAIL {s.get('fail', 0)}, "
          f"SKIP {s.get('skip', 0)}, N/A {s.get('na', 0)}")
    res = {r["id"]: r for r in rep["results"]}
    fails = [r for r in rep["results"] if r["status"] == "FAIL"]
    known = set()
    if baseline and os.path.exists(baseline):
        b = json.load(open(baseline, encoding="utf-8"))
        known = {k for k, v in b.items() if v == "FAIL"}
    new_fails = [r for r in fails if r["id"] not in known]
    for r in fails:
        tag = "NOWY " if r["id"] not in known and baseline else ""
        print(f"  {tag}FAIL {r['id']}: oczekiwane {r.get('expected')}, jest {r.get('actual')} {r.get('message') or ''}"[:400])
    if save:
        json.dump({k: v["status"] for k, v in res.items()}, open(save, "w", encoding="utf-8"), indent=0)
    errs = [l for l in rt.globals().LOGS.values() if str(l).startswith("E")]
    for l in errs[:20]:
        print("  LOG", str(l)[:300])
    unknown = sorted(str(k) for k in rt.globals().OSI_UNKNOWN.keys())
    if unknown:
        print("  FAIL atrapy (D8): Osi bez modelu:", ", ".join(unknown))
    return 1 if ((new_fails if baseline else fails) or unknown) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
