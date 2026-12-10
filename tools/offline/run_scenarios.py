"""Scenariusze tur offline (decyzja autora 2026-12-10): python -P tools/offline/run_scenarios.py [plik.lua ...] [--md]

Kazdy scenariusz z tools/offline/scenariusze/*.lua i starsze symulacje tools/offline/sim_*.lua (albo podane pliki) idzie przez atrape BG3SE (run_tests.py --exec)
z silnikiem tools/offline/scen.lua. Poziom postaci: linia "-- poziom: N" w scenariuszu (domyslnie 20).
Wynik: tabela krokow (Triki przed, koszt, zwrot, po, Rytm, Szybkie uzycia/nastepna doplata, drabinka, srednie obrazenia,
statusy z Lua) i asercje EXPECT. --md: tabele takze do tmp/offline_out/scenariusze.md. Kod wyjscia 1 = FAIL asercji albo bledy atrapy.
"""
import glob
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "tmp", "offline_out")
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


def main(argv):
    md = "--md" in argv
    # domyslnie: scenariusze + starsze symulacje sim_*.lua (2026-12-10: zeby ich oczekiwania nie starzaly sie po cichu)
    files = [a for a in argv if not a.startswith("--")] or (sorted(glob.glob(os.path.join(HERE, "scenariusze", "*.lua")))
                                                            + sorted(glob.glob(os.path.join(HERE, "sim_*.lua"))))
    bad, out = 0, []
    for f in files:
        title, level, rows, expects, other, code = run(f)
        nfail = sum(1 for e in expects if e.startswith("FAIL"))
        status = "PASS" if (nfail == 0 and code == 0) else "FAIL"
        bad += status == "FAIL"
        head = f"## {os.path.basename(f)} (poz. {level}): {status} - {title}"
        shown = expects if rows else [e for e in expects if e.startswith("FAIL")] + [f"PASS: {len(expects) - nfail}"]
        lines = [head, ""] + (table(rows) + [""] if rows else []) + [f"- {e}" for e in shown] + [f"  {o}" for o in other if not o.startswith("--")]
        print("\n".join(lines) + "\n")
        out += lines + [""]
    print(f"SCENARIUSZE: {len(files) - bad} PASS, {bad} FAIL")
    if md:
        os.makedirs(OUT, exist_ok=True)
        open(os.path.join(OUT, "scenariusze.md"), "w", encoding="utf-8").write("\n".join(out))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
