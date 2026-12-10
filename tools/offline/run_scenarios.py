"""Scenariusze tur offline (decyzja autora 2026-12-10): python -P tools/offline/run_scenarios.py [plik.lua ...] [--md]

Kazdy scenariusz z tools/offline/scenariusze/*.lua i starsze symulacje tools/offline/sim_*.lua (albo podane pliki) idzie przez atrape BG3SE (run_tests.py --exec)
z silnikiem tools/offline/scen.lua. Poziom postaci: linia "-- poziom: N" w scenariuszu (domyslnie 20).
Wynik: tabela krokow (Triki przed, koszt, zwrot, po, Rytm, Szybkie uzycia/nastepna doplata, drabinka, srednie obrazenia,
statusy z Lua) i asercje EXPECT. --md: tabele takze do tmp/offline_out/scenariusze.md. Kod wyjscia 1 = FAIL asercji albo bledy atrapy.
--save: zapisuje tabele (poziom, kolumny, wiersze, asercje; dla sim_*.lua bez wierszy tylko liczba PASS i FAIL-e) do
tools/offline/scenariusze/wzorce.json (deterministycznie). Z podanymi plikami aktualizuje tylko ich wpisy.
--baseline: porownuje biezace wyniki ze wzorcem (wiersze po etykiecie kroku i numerze jej wystapienia), wypisuje
"plik #krok etykieta: kolumna: stara -> nowa", NOWY/USUNIETY dla scenariuszy i krokow, na koncu linie WZORCE: ...
Roznice we wzorcach same nie daja kodu 1; razem z --strict daja.
Zmiane zamierzona zatwierdza sie przez --save (tylko razem ze zmiana, ktora go uzasadnia).
"""
import glob
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "tmp", "offline_out")
WZORCE = os.path.join(HERE, "scenariusze", "wzorce.json")
COLS = ["#", "krok", "przed", "koszt", "zwrot", "po", "Rytm", "Szybkie", "drab.", "obr. sr.", "statusy z Lua"]


def run(path):
    src = open(path, encoding="utf-8").read()
    m = re.search(r"^--\s*poziom:\s*(\d+)", src, re.M) or re.search(r"--level (\d+)", src)
    level = m.group(1) if m else "20"
    title = (re.match(r"^--\s*(.+)", src) or [None, os.path.basename(path)])[1]
    p = subprocess.run([sys.executable, "-P", os.path.join(HERE, "run_tests.py"), "--level", level, "--exec", path],
                       cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
    rows, expects, other = [], [], []
    for line in (p.stdout + p.stderr).splitlines():
        if line.startswith("ROW|"):
            rows.append(line.split("|")[1:])
        elif line.startswith("EXPECT "):
            expects.append(line[7:])
        elif line.startswith("FAIL ") or line.startswith("PASS "):   # starsze symulacje sim_*.lua (check -> PASS/FAIL)
            expects.append(line)
        elif line.strip():
            other.append(line)
    return title, level, rows, expects, other, p.returncode


def table(rows):
    w = [len(c) for c in COLS]
    for r in rows:
        for i, c in enumerate(r[:len(COLS)]):
            w[i] = max(w[i], len(c))
    def fmt(r): return "| " + " | ".join((r[i] if i < len(r) else "").ljust(w[i]) for i in range(len(COLS))) + " |"
    return [fmt(COLS), "|" + "|".join("-" * (x + 2) for x in w) + "|"] + [fmt(r) for r in rows]


def snapshot(level, rows, expects):
    if rows:
        asercje = list(expects)
    else:
        nfail = sum(1 for e in expects if e.startswith("FAIL"))
        asercje = [e for e in expects if e.startswith("FAIL")] + [f"PASS: {len(expects) - nfail}"]
    return {"poziom": level, "kolumny": COLS, "wiersze": rows, "asercje": asercje}


def _rowkeys(rows):
    seen, keys = {}, []
    for r in rows:
        k = (r[1] if len(r) > 1 else "",)   # etykieta kroku (bez numeru: wstawiony krok nie przesuwa dopasowania reszty)
        seen[k] = seen.get(k, 0) + 1
        keys.append(k + (seen[k],))
    return keys


def compare(name, old, new):
    """Zwraca (linie, liczba_zmienionych_wierszy, liczba_zmienionych_komorek, zmieniony_scenariusz)."""
    lines, nrows, ncells = [], 0, 0
    ocols, ncols = old.get("kolumny", COLS), new["kolumny"]
    orows = dict(zip(_rowkeys(old["wiersze"]), old["wiersze"]))
    nrows_d = dict(zip(_rowkeys(new["wiersze"]), new["wiersze"]))
    for k, r in nrows_d.items():
        if k not in orows:
            lines.append(f"{name} #{r[0]} {k[0]}: NOWY krok")
            nrows += 1
            continue
        o, ch = orows[k], 0
        for i in range(1, max(len(o), len(r))):   # kolumna 0 = numer kroku, nie porownujemy
            a, b = (o[i] if i < len(o) else ""), (r[i] if i < len(r) else "")
            if a != b:
                col = ncols[i] if i < len(ncols) else f"kol{i}"
                lines.append(f"{name} #{r[0]} {k[0]}: {col}: {a} -> {b}")
                ch += 1
        nrows += ch > 0
        ncells += ch
    for k, o in orows.items():
        if k not in nrows_d:
            lines.append(f"{name} #{o[0]} {k[0]}: USUNIETY krok")
            nrows += 1
    if old.get("poziom") != new["poziom"]:
        lines.append(f"{name}: poziom: {old.get('poziom')} -> {new['poziom']}")
    if old.get("asercje") != new["asercje"]:
        lines.append(f"{name}: asercje zmienione ({len(old.get('asercje', []))} -> {len(new['asercje'])} linii)")
        for e in new["asercje"]:
            if e not in old.get("asercje", []):
                lines.append(f"{name}:   + {e}")
        for e in old.get("asercje", []):
            if e not in new["asercje"]:
                lines.append(f"{name}:   - {e}")
    return lines, nrows, ncells, bool(lines)


def main(argv):
    md = "--md" in argv
    save, baseline, strict = "--save" in argv, "--baseline" in argv, "--strict" in argv
    snaps = {}
    explicit = any(not a.startswith("--") for a in argv)
    # domyslnie: scenariusze + starsze symulacje sim_*.lua (2026-12-10: zeby ich oczekiwania nie starzaly sie po cichu)
    files = [a for a in argv if not a.startswith("--")] or (sorted(glob.glob(os.path.join(HERE, "scenariusze", "*.lua")))
                                                            + sorted(glob.glob(os.path.join(HERE, "sim_*.lua"))))
    bad, out = 0, []
    for f in files:
        title, level, rows, expects, other, code = run(f)
        nfail = sum(1 for e in expects if e.startswith("FAIL"))
        status = "PASS" if (nfail == 0 and code == 0) else "FAIL"
        bad += status == "FAIL"
        snaps[os.path.basename(f)] = snapshot(level, rows, expects)
        head = f"## {os.path.basename(f)} (poz. {level}): {status} - {title}"
        shown = expects if rows else [e for e in expects if e.startswith("FAIL")] + [f"PASS: {len(expects) - nfail}"]
        lines = [head, ""] + (table(rows) + [""] if rows else []) + [f"- {e}" for e in shown] + [f"  {o}" for o in other if not o.startswith("--")]
        print("\n".join(lines) + "\n")
        out += lines + [""]
    print(f"SCENARIUSZE: {len(files) - bad} PASS, {bad} FAIL")
    if md:
        os.makedirs(OUT, exist_ok=True)
        open(os.path.join(OUT, "scenariusze.md"), "w", encoding="utf-8").write("\n".join(out))
    if save:
        old = {}
        if explicit and os.path.exists(WZORCE):
            old = json.load(open(WZORCE, encoding="utf-8"))
        old.update(snaps)
        with open(WZORCE, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(json.dumps(old, indent=1, sort_keys=True, ensure_ascii=False) + "\n")
        print(f"WZORCE: zapisano {len(snaps)} scenariuszy do {os.path.relpath(WZORCE, ROOT)}")
    diffs = 0
    if baseline:
        ref = json.load(open(WZORCE, encoding="utf-8")) if os.path.exists(WZORCE) else {}
        nsc = nr = nc = 0
        for name, new in snaps.items():
            if name not in ref:
                print(f"{name}: NOWY scenariusz")
                nsc += 1
                continue
            lines, r, c, changed = compare(name, ref[name], new)
            for l in lines:
                print(l)
            nsc += changed
            nr += r
            nc += c
        if not explicit:
            for name in ref:
                if name not in snaps:
                    print(f"{name}: USUNIETY scenariusz")
                    nsc += 1
        diffs = nsc
        print(f"WZORCE: {nsc} scenariuszy zmienionych, {nr} wierszy, {nc} komorek" if nsc else "WZORCE: 0 roznic")
    return 1 if (bad or (strict and diffs)) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
