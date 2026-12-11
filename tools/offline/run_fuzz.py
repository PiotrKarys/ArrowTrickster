"""Fuzzer losowych tur offline (decyzja autora 2026-12-10, U2): python -P tools/offline/run_fuzz.py [--n N] [--seed S] [--len L] [--jobs J] [--level P] [--mutants]

Losuje N sekwencji tur (po ~L krokow: skille z Szybkimi sztuczkami i bez, zwykly atak, zabojstwo, debuffy, Prestiz, Wielki final, koniec tury)
na silniku scenariuszy (tools/offline/scen.lua, atrapa BG3SE) i po kazdym kroku sprawdza niezmienniki (tools/offline/fuzz.lua).
Poziom postaci jest per proces (run_tests.py --level), wiec N sekwencji dzieli sie po rowno na poziomy 1-20 (albo jeden --level), a procesy
ida rownolegle (--jobs). Ziarno + poziom + numer sekwencji jednoznacznie wyznaczaja sekwencje.
Przy naruszeniu: "FUZZ FAIL seed=.. level=.. seq=.. step=.. niezmiennik: ..." i lista krokow. Dla kazdego rodzaju naruszenia najkrotsza
sekwencja jest minimalizowana (usuwanie krokow, dopoki FAIL zostaje, kazda proba w swiezym procesie) i zapisywana jako
tools/offline/scenariusze/regresja_<data>_<ziarno>_L<poziom>_q<nr>.lua (zwykly scenariusz dla run_scenarios.py; FAIL do czasu naprawy bledu).
--mutants: testy mutacyjne (podmiana funkcji moda w pamieci, poziom 20): kazdy mutant musi dac FAIL, wynik MUTANTY: k/k zabite.
--selftest: sztuczny niezmiennik (bis w ogole nie moze wystapic) do sprawdzenia potoku minimalizacji; nic nie zapisuje do scenariusze/
(plik idzie do tmp/offline_out/). Wynik: "FUZZ: N sekwencji, K krokow, F FAIL, czas Xs"; kod wyjscia 1 przy FAIL.
"""
import concurrent.futures
import datetime
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "tmp", "offline_out")
SCEN_DIR = os.path.join(HERE, "scenariusze")
CHUNK = 150   # sekwencji w jednym procesie (rownowazenie obciazenia)


def run_lua(level, wrapper_name, code):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, wrapper_name)
    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    p = subprocess.run([sys.executable, "-P", os.path.join(HERE, "run_tests.py"), "--level", str(level), "--exec", path],
                       cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
    return p.stdout + p.stderr, p.returncode


def lua_long(s):
    n = 0
    while ("]" + "=" * n + "]") in s:
        n += 1
    return "[" + "=" * n + "[" + s + "]" + "=" * n + "]"


def parse(output):
    """-> (fails, stat, cov, errors); fails = [{seed, level, seq, step, msg, steps}]"""
    fails, stat, cov, cur = [], None, None, None
    for line in output.splitlines():
        m = re.match(r"FUZZ FAIL seed=(\d+) level=(\d+) seq=(\d+) step=(\d+) niezmiennik: (.*)$", line)
        if m:
            cur = {"seed": int(m[1]), "level": int(m[2]), "seq": int(m[3]), "step": int(m[4]), "msg": m[5], "steps": []}
            fails.append(cur)
        elif line.startswith("FUZZSEQ|") and cur is not None:
            cur["steps"].append(line[8:])
        elif line.startswith("FUZZEND"):
            cur = None
        elif line.startswith("FUZZSTAT|"):
            stat = [float(x) for x in line.split("|")[1:]]
        elif line.startswith("FUZZCOV|"):
            cov = dict((k, int(v)) for k, v in re.findall(r"(\w+)=(-?\d+)", line))
    errors = [l for l in output.splitlines() if l.startswith("  LOG") or "Traceback" in l or "FAIL atrapy" in l]
    return fails, stat, cov, errors


def job(args, level, first, n, mutation=""):
    code = (mutation + "FUZZ = {seed=%d, n=%d, first=%d, len=%d, selftest=%s}\ndofile(\"tools/offline/fuzz.lua\")\n"
            % (args["seed"], n, first, args["len"], "true" if args["selftest"] else "false"))
    out, rc = run_lua(level, "fuzz_%d_L%d_%d%s.lua" % (args["seed"], level, first, "m" if mutation else ""), code)
    fails, stat, cov, errors = parse(out)
    return {"level": level, "fails": fails, "stat": stat, "cov": cov, "errors": errors, "rc": rc, "out": out}


MUTANTS = [
    ("limit zwrotu Prestizu raz na runde wylaczony (Detonator.RefundRoundOk)",
     'Ext.Require("Mechanics/Detonator.lua").RefundRoundOk = function() return true end\n'),
    ("bis Wielkiego finalu bez limitu raz na final (GrandFinale.EncoreDue)",
     'do local G = Ext.Require("Mechanics/GrandFinale.lua"); local o = G.EncoreDue; G.EncoreDue = function(st, d) return o(st, false) end end\n'),
    ("doplata Szybkich maleje (TurnCounter.QuickCost)",
     'do local T = Ext.Require("Mechanics/TurnCounter.lua"); local o = T.QuickCost; T.QuickCost = function(u, op) local v = o(u, op); if u == 2 then return 0 end return v end end\n'),
    ("koniec tury nie zeruje licznika Szybkich (TurnCounter.EndTurn)",
     'do local T = Ext.Require("Mechanics/TurnCounter.lua"); local o = T.EndTurn; T.EndTurn = function(st) local r = o(st); r.quick = st.quick return r end end\n'),
    ("bis Wielkiego finalu na celu niegotowym (Detonator.PickEncore ignoruje ready)",
     'do local D = Ext.Require("Mechanics/Detonator.lua"); local o = D.PickEncore; D.PickEncore = function(c) local t = {} for i, x in ipairs(c or {}) do t[i] = {g = x.g, n = x.n, d = x.d, ready = true} end return o(t) end end\n'),
    ("koszt wariantu = koszt rodzica (Util.TricksCost ignoruje koszt_wariantow)",
     'do local U = Ext.Require("Core/Util.lua"); local R = Ext.Require("Core/Registry.lua"); local o = U.TricksCost; U.TricksCost = function(n) for _, p in pairs(R.spells) do for _, v in ipairs(p.warianty or {}) do if v == n then return p.koszt_trikow or 0 end end end return o(n) end end\n'),
    ("Owacja na stojaco mimo premii Tempa za 0 (Ladder.Ovation ignoruje tempoPaid)",
     'do local L = Ext.Require("Mechanics/Ladder.lua"); local o = L.Ovation; L.Ovation = function(st, h, tp) return o(st, h, false) end end\n'),
    ("Prestiz liczy Okaleczenie (Detonator.READY_GROUPS + AT_MAIMED, poza_prestizem ignorowane)",
     'do local D = Ext.Require("Mechanics/Detonator.lua"); D.READY_GROUPS[#D.READY_GROUPS + 1] = {"AT_MAIMED"}; D.MINE.AT_MAIMED = true end\n'),
]


def run_mutants(args):
    killed = 0
    n = args["n"]
    for name, code in MUTANTS:
        pre = 'local S = dofile("tools/offline/scen.lua")\n' + code
        jobs = [(20, f, min(CHUNK, n - f)) for f in range(0, n, CHUNK)]
        with concurrent.futures.ThreadPoolExecutor(max_workers=args["jobs"]) as ex:
            res = [fu.result() for fu in [ex.submit(job, args, lv, f, c, pre) for lv, f, c in jobs]]
        nf = sum(int(r["stat"][2]) for r in res if r["stat"])
        print("  %s: %s (%d FAIL)" % ("ZABITY" if nf else "PRZEZYL", name, nf))
        killed += 1 if nf else 0
    print("MUTANTY: %d/%d zabite (poziom 20, %d sekwencji na mutanta)" % (killed, len(MUTANTS), n))
    return 0 if killed == len(MUTANTS) else 1


def key_of(msg):
    return (re.match(r"^([^:\d(]+)", msg) or [None, msg])[1].strip()


def replay(level, steps, selftest=False):
    code = "FUZZ = {selftest=%s, replay = {%s}}\ndofile(\"tools/offline/fuzz.lua\")\n" % (
        "true" if selftest else "false", ", ".join(lua_long(s) for s in steps))
    out, _ = run_lua(level, "fuzz_replay_%d.lua" % os.getpid(), code)
    m = re.search(r"FUZZREPLAY\|FAIL\|(\d+)\|(.*)", out)
    return (int(m[1]), m[2]) if m else None


def minimize(level, steps, key, selftest):
    """ddmin po krokach z wyjatkiem pierwszego (F.setup); zostaje to, co daje FAIL tego samego rodzaju."""
    def still(cand):
        r = replay(level, cand, selftest)
        return r is not None and key_of(r[1]) == key
    if not still(steps):
        return None
    cur = list(steps)
    chunk = max(1, (len(cur) - 1) // 2)
    while True:
        i, removed = 1, False
        while i < len(cur):
            cand = cur[:i] + cur[i + chunk:]
            if still(cand):
                cur, removed = cand, True
            else:
                i += chunk
        if chunk > 1:
            chunk //= 2
        elif not removed:
            break
    r = replay(level, cur, selftest)
    return cur[: r[0]] if r else cur


def write_regression(args, f, steps, selftest):
    date = datetime.date.today().isoformat()
    name = "regresja_%s_%d_L%d_q%d.lua" % (date, f["seed"], f["level"], f["seq"])
    folder = OUT if selftest else SCEN_DIR
    path = os.path.join(folder, name)
    lines = ["-- Regresja z fuzzera (%s): ziarno %d, poziom %d, sekwencja %d, minimalna wersja %d krokow"
             % (key_of(f["msg"]), f["seed"], f["level"], f["seq"], len(steps)),
             "-- poziom: %d" % f["level"],
             "-- Wygenerowano przez tools/offline/run_fuzz.py; FAIL = naruszony niezmiennik (tools/offline/fuzz.lua), do czasu naprawy bledu.",
             "-- Naruszenie: " + f["msg"],
             'local S = dofile("tools/offline/scen.lua")',
             'local F = dofile("tools/offline/fuzz.lua")']
    lines += steps
    lines.append("F.finish()")
    os.makedirs(folder, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(lines) + "\n")
    return path


def main(argv):
    args = {"n": 1000, "seed": 1, "len": 40, "jobs": min(os.cpu_count() or 4, 12), "level": None, "selftest": False}
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ("--n", "--seed", "--len", "--jobs", "--level"):
            args[a[2:]] = int(argv[i + 1]); i += 2
        elif a == "--selftest":
            args["selftest"] = True; i += 1
        elif a == "--mutants":
            args["mutants"] = True; i += 1
        else:
            print(__doc__); return 2
    t0 = time.time()
    if args.get("mutants"):
        rc = run_mutants(args)
        print("czas %.1fs" % (time.time() - t0))
        return rc
    levels = [args["level"]] if args["level"] else list(range(1, 21))
    per = {lv: args["n"] // len(levels) + (1 if k < args["n"] % len(levels) else 0) for k, lv in enumerate(levels)}
    jobs = []
    for lv in levels:
        first = 0
        while first < per[lv]:
            jobs.append((lv, first, min(CHUNK, per[lv] - first)))
            first += CHUNK
    results = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=args["jobs"]) as ex:
        futs = [ex.submit(job, args, *j) for j in jobs]
        for fu in futs:
            results.append(fu.result())
    nseq = nstep = 0
    allfails, cov, crashed = [], {}, 0
    for r in results:
        if r["stat"] is None:
            crashed += 1
            print("FUZZ BLAD: proces poziomu %d bez wyniku (rc=%s):" % (r["level"], r["rc"]))
            print("\n".join(r["out"].splitlines()[-15:]))
            continue
        nseq += int(r["stat"][0]); nstep += int(r["stat"][1])
        for k, v in (r["cov"] or {}).items():
            cov[k] = cov.get(k, 0) + v
        for e in r["errors"]:
            print("  " + e.strip())
        allfails += r["fails"]
    # minimalizacja: po jednej (najkrotszej) sekwencji na rodzaj naruszenia i poziom
    groups = {}
    for f in allfails:
        groups.setdefault((key_of(f["msg"]), f["level"]), []).append(f)
    nfail_total = sum(int(r["stat"][2]) for r in results if r["stat"])
    shown = 0
    for (key, lv), fl in sorted(groups.items()):
        fl.sort(key=lambda x: len(x["steps"]))
        f = fl[0]
        print("FUZZ FAIL seed=%d level=%d seq=%d step=%d niezmiennik: %s" % (f["seed"], f["level"], f["seq"], f["step"], f["msg"]))
        mn = minimize(f["level"], f["steps"], key, args["selftest"]) if shown < 8 else None
        shown += 1
        if mn is None:
            print("  (nie odtwarza sie w swiezym procesie: zalezy od stanu poprzednich sekwencji albo limit minimalizacji)")
            mn = f["steps"]
            print("  sekwencja (%d krokow, bez minimalizacji):" % len(mn))
        else:
            print("  najkrotsza sekwencja (%d krokow):" % len(mn))
        for s in mn:
            print("    " + s)
        print("  -> " + write_regression(args, f, mn, args["selftest"]))
        if len(fl) > 1:
            print("  (%d takich naruszen na poziomie %d)" % (len(fl), lv))
    dt = time.time() - t0
    if cov:
        print("pokrycie: " + ", ".join("%s=%d" % kv for kv in sorted(cov.items())))
    if args["n"] >= 1000 and not args["level"]:
        for k in ("refund2", "bis_kill"):
            if cov.get(k, 0) == 0:
                print("WARN: pokrycie %s = 0 (generator nie tworzy sytuacji krytycznej)" % k)
    print("FUZZ: %d sekwencji, %d krokow, %d FAIL, czas %.1fs (seed %d, %d procesow)" % (nseq, nstep, nfail_total, dt, args["seed"], len(jobs)))
    return 1 if (nfail_total or crashed) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
