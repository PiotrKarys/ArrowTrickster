# -*- coding: utf-8 -*-
"""Sesja testu w grze: zbieranie logow i raport po testach (offline, bez wplywu na mod).

AT_ScriptLog.txt trzyma tylko ostatnie 8000 linii (Core/Log.lua MAX_LINES), wiec dlugi test (slad Prestizu,
dziennik walki) wypycha poczatek. Dlatego:

  python -I tools/analyze_session.py collect [--out tmp/sesja] [--every 5]
      w tle: co N s dopisuje nowe linie AT_ScriptLog.txt do <out>/AT_ScriptLog_full.txt (dopasowanie po zakladce
      ostatnich linii); co minute i na koniec kopiuje AT_TurnLog/TempoLog/WatchLog/TestReport.

  python -I tools/analyze_session.py report [--out tmp/sesja] [--log plik]
      raport po znacznikach testow -> <out>/RAPORT.md (i na stdout).

Znacznik testu w grze: !at_snap T<n> <opis>  (np. !at_snap T4 prestiz). Migawka loguje "snap <postac> [T4 prestiz] ...";
raport dzieli log na sekcje od znacznika do znacznika. Liczby obrazen i typy: linie "clog" (!at_diag on wlacza dziennik).
"""
import argparse
import json
import os
import re
import shutil
import sys
import time
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SE_DIR = Path(os.environ.get("LOCALAPPDATA", "")) / "Larian Studios" / "Baldur's Gate 3" / "Script Extender"
LOG = "AT_ScriptLog.txt"
JSONS = ["AT_TurnLog.json", "AT_TempoLog.json", "AT_WatchLog.json", "AT_TestReport.json"]
FULL = "AT_ScriptLog_full.txt"
ANCHOR = 30


def read_lines(p):
    try:
        return p.read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError:
        return None


# ---------------------------------------------------------------------------------------------- collect
def merge_new(archive_tail, cur):
    """Linie z cur, ktorych nie ma jeszcze w archiwum (archive_tail = ostatnie linie archiwum); (nowe, przerwa?)."""
    if not archive_tail:
        return cur, False
    for k in range(min(ANCHOR, len(archive_tail)), 4, -1):
        anchor = archive_tail[-k:]
        for i in range(len(cur) - k, -1, -1):   # ostatnie wystapienie zakladki
            if cur[i:i + k] == anchor:
                return cur[i + k:], False
    return cur, True   # brak zakladki: bufor przewinal sie w calosci albo nowa gra


def copy_jsons(out):
    for name in JSONS:
        src = SE_DIR / name
        if src.exists():
            try:
                shutil.copy2(src, out / name)
            except OSError:
                pass


def cmd_collect(a):
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    full = out / FULL
    tail = (read_lines(full) or [])[-ANCHOR:]
    src = SE_DIR / LOG
    print(f"collect: {src} -> {full} co {a.every} s (Ctrl+C konczy)", flush=True)
    last_jsons = 0.0
    try:
        while True:
            cur = read_lines(src)
            if cur:
                new, gap = merge_new(tail, cur)
                if new:
                    with full.open("a", encoding="utf-8") as f:
                        if gap and tail:
                            f.write("=== COLLECT: PRZERWA (bufor przewinal sie albo nowa gra) ===\n")
                        f.write("\n".join(new) + "\n")
                    print(f"collect: +{len(new)} linii{' (PRZERWA)' if gap and tail else ''}", flush=True)
                    tail = (tail + new)[-ANCHOR:]
            if time.time() - last_jsons > 60:
                copy_jsons(out)
                last_jsons = time.time()
            if a.once:
                break
            time.sleep(a.every)
    except KeyboardInterrupt:
        pass
    copy_jsons(out)
    print("collect: koniec", flush=True)


# ---------------------------------------------------------------------------------------------- parse
LINE_RE = re.compile(r"^\[(\d+)\] ([IWE]) \[AT\] (.*)$")
SNAP_RE = re.compile(r"^snap (\S+) \[([^\]]*)\]")
MARK_RE = re.compile(r"^(T\d+[a-z]?)\b\s*(.*)$", re.I)


class Line:
    __slots__ = ("t", "lvl", "msg")

    def __init__(self, t, lvl, msg):
        self.t, self.lvl, self.msg = t, lvl, msg


def parse(lines):
    res = []
    for raw in lines:
        m = LINE_RE.match(raw)
        if m:
            res.append(Line(int(m.group(1)), m.group(2), m.group(3)))
        elif raw.startswith("==="):
            res.append(Line(None, "S", raw))
        elif res:   # kontynuacja wielolinijkowego logu (np. JSON)
            res[-1].msg += "\n" + raw
    return res


def split_sections(lines):
    """Sekcje od znacznika !at_snap T<n> do nastepnego. Przed pierwszym: 'przed testami'."""
    secs = [["przed testami", "", []]]
    for ln in lines:
        m = SNAP_RE.match(ln.msg) if ln.lvl != "S" else None
        if m:
            mk = MARK_RE.match(m.group(2).strip())
            if mk and mk.group(1).upper() != secs[-1][0]:
                secs.append([mk.group(1).upper(), mk.group(2).strip()[:60], []])
        secs[-1][2].append(ln)
    return secs


def grep(sec, pat):
    r = re.compile(pat, re.I)
    return [ln for ln in sec if ln.lvl != "S" and r.search(ln.msg)]


def first(ln, n=170):
    return ln.msg.splitlines()[0][:n].replace("`", "'")


def quote(rows, limit=8, n=170):
    out = [f"  - `{first(ln, n)}`" for ln in rows[:limit]]
    if len(rows) > limit:
        out.append(f"  - ... i {len(rows) - limit} wiecej")
    return out


# ---------------------------------------------------------------------------------------------- kontekst
def at_names(lines):
    """Postacie AT: z migawek 'snap X [..] poziom klasy AT N' (N > 0)."""
    names = {}
    for ln in lines:
        m = re.match(r"^snap (\S+) \[[^\]]*\] poziom klasy AT (\d+)", ln.msg)
        if m and int(m.group(2)) > 0:
            names[m.group(1)] = int(m.group(2))
    return names


# ---------------------------------------------------------------------------------------------- analizy
def a_errors(sec, ctx):
    errs = [ln for ln in sec if ln.lvl in ("W", "E") and not ln.msg.startswith("FAIL ")]
    if not errs:
        return []
    c = Counter(re.sub(r"[0-9a-f]{8}-[0-9a-f-]{27}", "<guid>", first(ln, 120)) for ln in errs)
    out = [f"- **ostrzezenia [AT]: {len(errs)}**"]
    for msg, n in c.most_common(8):
        out.append(f"  - {n}x `{msg}`")
    return out


HIT_RE = re.compile(r"^clog HIT\s+(.+?) <- (-?\d+) (\S+) od (.+?) \(wlasciciel (.+?), przyczyna (.+?), ostatni skill (.+?)\)")


def a_damage(sec, ctx):
    """T1: obrazenia i typ per zdolnosc postaci AT (z dziennika walki)."""
    per = defaultdict(lambda: {"types": Counter(), "amounts": []})
    for ln in grep(sec, r"^clog HIT"):
        m = HIT_RE.match(ln.msg)
        if not m:
            continue
        victim, amount, dtype, attacker, owner, cause, spell = m.groups()
        if attacker not in ctx["at"] and owner not in ctx["at"]:
            continue
        d = per[spell]
        d["types"][dtype] += 1
        d["amounts"].append(int(amount))
    if not per:
        return []
    out = ["- obrazenia postaci AT wg ostatniego skilla (dziennik walki):"]
    for spell, d in sorted(per.items()):
        a = d["amounts"]
        types = ", ".join(f"{t} {n}x" for t, n in d["types"].most_common())
        out.append(f"  - {spell}: {types}; trafien {len(a)}, obrazenia {min(a)}-{max(a)} (suma {sum(a)})")
    return out


def turn_start(ln, ctx):
    """Poczatek tury gospodarza: linia Tempa 'tempo: <guid> <walka>#<n> +N (...)' (clog TURN jest raz na runde)."""
    m = re.match(r"^tempo: ([0-9a-f]{8})\S* \S+#(\d+) [+-]\d+ \(", ln.msg)
    return m is not None and m.group(1)[:4] == ctx["host_tag"]


def precompute(lines, ctx):
    """Jedno przejscie po calym logu: numer tury gospodarza dla kazdej linii i bilans Trickow do kazdego podsumowania
    (tura zaczyna sie zwykle w sekcji poprzedniego znacznika, wiec liczenie w sekcji gubi poczatek)."""
    turn, spent, got, res, tempo, in_turn = 0, 0, 0, 0, 0, False
    ctx["turn"], ctx["sum"] = {}, {}
    for ln in lines:
        if ln.lvl == "S":
            if "NOWA SESJA" in ln.msg:
                in_turn = False
            continue
        if turn_start(ln, ctx):
            turn += 1
            spent = got = res = 0
            tm = re.search(r"Tricki (\d+) -> (\d+)", ln.msg)
            tempo = int(tm.group(2)) - int(tm.group(1)) if tm else 0   # Tempo na starcie: podsumowanie go nie liczy
            in_turn = True
        ctx["turn"][id(ln)] = turn
        m = re.match(r"^clog TRICK\s+(\S+) Tricki \S+ -> \S+ \(([+-]\d+)\)", ln.msg)
        if m and m.group(1) == ctx["host"]:
            d = int(m.group(2))
            if d < 0:
                spent -= d
            else:
                got += d
        elif ln.msg.startswith("res: tricks"):
            res += 1
        elif SUM_RE.match(ln.msg):
            ctx["sum"][id(ln)] = (spent, max(0, got - tempo), res, in_turn)


def a_casts(sec, ctx):
    """Rzuty gospodarza na ture: wykrywa >1 Przetasowanie / Prestiz w jednej turze (Prestiz z bisu = AT_Detonator_Strike)."""
    per_turn = defaultdict(Counter)
    for ln in sec:
        m = re.match(r"^clog CAST>\s+(\S+) zaczyna (\S+)", ln.msg) if ln.lvl != "S" else None
        if m and m.group(1) == ctx["host"]:
            per_turn[ctx["turn"].get(id(ln), 0)][m.group(2)] += 1
    if not per_turn:
        return []
    out = [f"- rzuty {ctx['host']} wg tur (numer = kolejna tura gospodarza w calym logu):"]
    for t in sorted(per_turn):
        c = per_turn[t]
        flags = [f"**{s} {n}x w turze**" for s, n in c.items() if n > 1 and re.match(r"AT_Sleight|AT_Detonator$", s)]
        out.append(f"  - tura {t}: " + ", ".join(f"{s} {n}x" if n > 1 else s for s, n in c.items())
                   + (" -> " + "; ".join(flags) if flags else ""))
    return out


def a_deto(sec, ctx):
    starts = grep(sec, r"deto-trace \+\d+ ms START")
    refunds = grep(sec, r"detonator: zabojstwo ciosem -> \+3")
    blocked = grep(sec, r"zwrot juz w tej rundzie")
    hits = grep(sec, r"detonator: cios, debuffy")
    ready = grep(sec, r"detonator: gotowy do detonacji")
    bis = grep(sec, r"detonator: bis|wielki final: bis")
    warn = grep(sec, r"detonator: (brak|teleport bez)")
    if not (starts or refunds or blocked or hits or bis or ready):
        return []
    out = [f"- Prestiz: znacznik gotowosci {len(ready)}, uzycia (slad) {len(starts)}, ciosy {len(hits)}, "
           f"zwrot +3 {len(refunds)}, zwrot zablokowany w rundzie {len(blocked)}"]
    out += quote(hits, 6)
    out += quote(warn, 4)
    if bis:
        out.append(f"- bis Wielkiego finalu: {len(grep(sec, r'detonator: bis'))} Prestizy z bisu")
        out += quote(bis, 6)
    return out


TRACE_RE = re.compile(r"deto-trace \+(\d+) ms (.*)$")
POS_RE = re.compile(r"pozycja (\S+) (\S+) (\S+), przesuniecie (\S+) m, do celu (\S+) m, obrot Y (\S+), kierunek do celu (\S+)")


def a_teleport(sec, ctx):
    """T5: z sladu Prestizu - skok teleportu i odleglosc do celu po nim."""
    runs, cur = [], None
    for ln in sec:
        if ln.lvl == "S":
            if "NOWA SESJA" in ln.msg:
                ctx["tp"] = "facing"   # restart Lua: M.TP_SIDE wraca do domyslnego (Detonator.lua)
            continue
        if ln.msg.startswith("detonator: teleport "):
            mm = re.search(r"\((facing|behind|front)\)", ln.msg)
            if mm and "proba" not in ln.msg:
                ctx["tp"] = mm.group(1)
        m = TRACE_RE.match(ln.msg)
        if not m:
            continue
        ms, body = int(m.group(1)), m.group(2)
        if body.startswith("START"):
            cur = {"tp": ctx["tp"], "samples": [], "notes": []}
            runs.append(cur)
            d = re.search(r"do celu (\S+) m", body)
            if d:
                cur["samples"].append((0, 0.0, float(d.group(1)), "?", "?"))
            continue
        if cur is None:
            continue
        p = POS_RE.search(body)
        if p:
            d = float(p.group(5))
            if 0 <= d < 50:   # -1 = cel nieczytelny (zabity / zniknal), duze = cel przeniesiony do "nigdzie"
                cur["samples"].append((ms, float(p.group(4)), d, p.group(6), p.group(7)))
        elif body.startswith("AttackedBy CEL <- POSTAC"):
            am = re.match(r"AttackedBy CEL <- POSTAC: (-?\d+)", body)
            if am and int(am.group(1)) > 0:   # 0 = sam Prestiz (rzut na cel), cios ma obrazenia
                cur.setdefault("hits", []).append(ms)
        elif body.startswith("UsingSpell POSTAC: AT_Detonator_Strike"):
            cur.setdefault("strike", ms)
        elif body.startswith("teleport z Lua"):
            d = re.search(r"([\d.]+) m od celu", body)
            cur["planned"] = d.group(1) if d else "?"
            sd = re.search(r"teleport \((\w+)\)", body)
            if sd:
                cur["tp"] = sd.group(1)   # strona faktycznie uzyta (facing albo zapas behind)
        elif body.startswith("tryb "):
            ry = re.search(r"obrot Y celu (\S+)", body)
            cur["target_rot"] = ry.group(1).rstrip(",") if ry else "?"
        elif body.startswith("KONIEC") or "koniec skilla" in body:
            cur["notes"].append(body[:80])
    if not runs:
        return []
    out = ["- teleport Prestizu (slad, probki co 100 ms; 'do ciosu' = od teleportu do trafienia celu +300 ms):"]
    stats = Counter()
    for i, r in enumerate(runs, 1):
        s = r["samples"]
        jump = next((k for k, x in enumerate(s) if k > 0 and x[1] >= 1.0), None)
        if jump is None:
            stats["bez teleportu w probkach"] += 1
            out.append(f"  - przebieg {i} ({r['tp']}): brak skoku >= 1 m w probkach ({len(s)} probek)")
            continue
        t_jump = s[jump][0]
        r["hit"] = next((h for h in r.get("hits", []) if h >= t_jump), None)
        if r["hit"] is None:
            del r["hit"]
        end = r.get("hit", r.get("strike", 10 ** 9)) + 300
        during = [x for x in s[jump:] if x[0] <= end]
        later = [x for x in s[jump:] if x[0] > end]
        if not during:   # trafienie zanotowane przed pierwsza probka po teleporcie
            during, later = s[jump:jump + 1], s[jump + 1:]
        d0 = during[0][2]
        dmin, dmax = min(x[2] for x in during), max(x[2] for x in during)
        moved = sum(x[1] for x in during[1:])
        moved_after = sum(x[1] for x in later)
        ok = dmax - dmin < 0.5 and moved < 0.5
        stats["trzyma" if ok else "odchodzi"] += 1
        try:
            diff = (float(during[0][3]) - float(during[0][4]) + 540) % 360 - 180
            face = f"obrot - kierunek do celu {diff:+.0f} st."
        except ValueError:
            face = "obrot ?"
        hit = f"cios +{r['hit']} ms" if "hit" in r else "**brak trafienia ciosem w sladzie**"
        out.append(f"  - przebieg {i} ({r['tp']}, obrot celu {r.get('target_rot', '?')}): teleport +{during[0][0]} ms "
                   f"(plan {r.get('planned', '?')} m), {hit}; "
                   f"do celu tuz po {d0:.2f} m, "
                   f"do ciosu {dmin:.2f}-{dmax:.2f} m, ruch do ciosu {moved:.2f} m -> "
                   f"{'TRZYMA DYSTANS' if ok else '**ODCHODZI**'}; ruch po ciosie {moved_after:.2f} m; {face}")
    out.insert(1, "  - razem: " + ", ".join(f"{k} {v}" for k, v in stats.items()))
    return out


def a_split(sec, ctx):
    rows = grep(sec, r"^split: (#|skok \d+ na martwy|  koniec|  no_event|anomalia)")
    if not rows:
        return []
    return [f"- Seria: {len(grep(sec, r'^split: #'))} przebiegow, skoki na martwy cel "
            f"{len(grep(sec, r'na martwy cel'))}"] + quote(rows, 10)


def a_volley(sec, ctx):
    shots = grep(sec, r"^volley: \S+ -> ")
    rolls = grep(sec, r"^volley#\d+: trafienie")
    warn = grep(sec, r"^volley: (premia|KP)")
    if not (shots or rolls):
        return []
    hist = Counter(re.search(r"(\d+) strzaly", ln.msg).group(1) for ln in shots if re.search(r"(\d+) strzaly", ln.msg))
    out = [f"- Deszcz: rzutow {len(shots)} (strzal: " + ", ".join(f"{k}x{v}" for k, v in sorted(hist.items()))
           + f"), rzuty trafienia 2./3. strzaly {len(rolls)}, zapasowe KP/premia {len(warn)}"]
    return out + quote(shots + rolls, 8)


SUM_RE = re.compile(r"^podsumowanie tury: (.*)$")


def a_summary(sec, ctx):
    """T7: tekst podsumowania vs zmiany Trickow gospodarza w dzienniku walki od poczatku jego tury (bez Tempa na starcie).
    Dwa podsumowania naraz = dwie postacie z pasywkami AT; to z 'Tempo ... +-' nalezy do postaci bez Tempa."""
    out = []
    for ln in sec:
        s = SUM_RE.match(ln.msg) if ln.lvl != "S" else None
        if not s or s.group(1).startswith(("wlaczone", "wylaczone")):
            continue
        text = s.group(1)[:150]
        nums = [int(x) for x in re.findall(r"-?\d+", text)]
        sp, gt, res, ok = ctx["sum"].get(id(ln), (0, 0, 0, False))
        if "+-" in text:
            v = "inna postac (bez Tempa) - pomijam"
        elif not ok or len(nums) < 2:
            v = "brak poczatku tury w logu (Tempo/clog wylaczone?)"
        elif (nums[0], nums[1]) == (sp, gt):
            v = "zgodne z dziennikiem"
        else:
            v = f"**ROZNICA: dziennik wydane {sp}, odzyskane {gt}**"
            if res:
                v += f" (w turze {res}x !at_res tricks - uzupelnienie liczy sie w dzienniku jako odzysk)"
        out.append(f"  - `{text}` -> {v}")
    return ([f"- podsumowanie tury: {len(out)} razy"] + out) if out else []


def a_tempo(sec, ctx):
    rows = grep(sec, r"^tempo: \S+ \S+ [+-]\d+ \(|^tempo: atak poza tura|^tempo: zwykly atak \S+ \(")
    return ([f"- Tempo: {len(rows)} zdarzen"] + quote(rows, 8)) if rows else []


def a_ace(sec, ctx):
    rows = grep(sec, r"^as w rekawie: (\+|trafienie)")
    return ([f"- As w rekawie: zwroty {len(grep(sec, r'^as w rekawie: \+'))}, bez zwrotu "
             f"{len(grep(sec, r'^as w rekawie: trafienie'))}"] + quote(rows, 6)) if rows else []


def a_finale(sec, ctx):
    rows = grep(sec, r"^wielki final: (do konca|poza)")
    return ([f"- Wielki final: wlaczenia {len(rows)}"] + quote(rows, 4)) if rows else []


def a_commands(sec, ctx):
    rows = grep(sec, r"^(detonator: grupy|split: liczniki|at_volley: v|as w rekawie: liczniki|tempo: liczniki|"
                     r"podsumowanie tury: (wlaczone|wylaczone)|wielki final: status)")
    return (["- komendy diagnostyczne:"] + quote(rows, 8, 260)) if rows else []


ANALYSES = [a_errors, a_damage, a_casts, a_deto, a_teleport, a_split, a_volley, a_summary, a_tempo, a_ace,
            a_finale, a_commands]


def watch_summary(out):
    p = out / "AT_WatchLog.json"
    if not p.exists():
        return []
    try:
        entries = json.loads(p.read_text(encoding="utf-8")).get("entries", [])
    except (OSError, ValueError):
        return ["", "AT_WatchLog.json: nieczytelny"]
    bad = Counter()
    entries = [e for e in entries if not e.get("test")]   # rzuty z automatow (manekiny) pomijamy
    for e in entries:
        for key in ("ap", "bap", "tricks", "move"):
            v = (e.get(key) or {}).get("verdict", "")
            if v and not v.startswith(("OK", "n/d")):
                bad[(e.get("spell"), key, v)] += 1
    md = ["", f"## Kontrola kosztow (AT_WatchLog.json, {len(entries)} rzutow recznych)"]
    if not bad:
        md.append("- wszystkie werdykty OK / n/d")
    for (sp, key, v), n in bad.most_common(15):
        md.append(f"- **{sp} {key}: {v}** ({n}x)")
    return md


def cmd_report(a):
    out = Path(a.out)
    src = Path(a.log) if a.log else (out / FULL if (out / FULL).exists() else SE_DIR / LOG)
    raw = read_lines(src)
    if raw is None:
        sys.exit(f"brak logu: {src}")
    lines = parse(raw)
    ctx = {"at": at_names(lines), "tp": "facing"}
    ctx["host"] = max(ctx["at"], key=ctx["at"].get) if ctx["at"] else "?"
    ctx["host_tag"] = ctx["host"].split("#")[-1][:4]
    precompute(lines, ctx)
    secs = split_sections(lines)
    md = ["# Raport sesji testu w grze", "", f"Zrodlo: `{src}` ({len(raw)} linii)",
          f"Postacie AT (z migawek): {', '.join(f'{k} poz. {v}' for k, v in ctx['at'].items()) or 'brak'}",
          f"Wczytania (sesje Lua): {sum(1 for ln in lines if ln.lvl == 'S' and 'NOWA SESJA' in ln.msg)}; "
          f"przerwy w zbieraniu: {sum(1 for ln in lines if ln.lvl == 'S' and 'PRZERWA' in ln.msg)}"]
    if not a.all:
        secs = [s for s in secs if s[0] != "przed testami"] or secs
    for key, title, sec in secs:
        ts = [ln.t for ln in sec if ln.t]
        span = f"{(ts[-1] - ts[0]) / 1000:.0f} s" if len(ts) > 1 and ts[-1] >= ts[0] else "- (restart gry w srodku)"
        md += ["", f"## {key} {title}".rstrip(), f"{len(sec)} linii, {span}"]
        body = []
        for fn in ANALYSES:
            body += fn(sec, ctx)
        md += body or ["- brak zdarzen AT"]
    md += watch_summary(out)
    text = "\n".join(md) + "\n"
    out.mkdir(parents=True, exist_ok=True)
    (out / "RAPORT.md").write_text(text, encoding="utf-8")
    sys.stdout.reconfigure(encoding="utf-8")
    print(text)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("collect")
    c.add_argument("--out", default=str(ROOT / "tmp" / "sesja"))
    c.add_argument("--every", type=float, default=5.0)
    c.add_argument("--once", action="store_true")
    r = sub.add_parser("report")
    r.add_argument("--out", default=str(ROOT / "tmp" / "sesja"))
    r.add_argument("--log")
    r.add_argument("--all", action="store_true", help="takze sekcja przed pierwszym znacznikiem")
    a = p.parse_args()
    {"collect": cmd_collect, "report": cmd_report}[a.cmd](a)


if __name__ == "__main__":
    main()
