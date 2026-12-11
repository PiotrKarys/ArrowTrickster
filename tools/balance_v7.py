"""Model balansu v7: obrazenia Arrow Trickster liczone na PRAWDZIWYM kodzie moda (Lua przez atrape BG3SE), nie osobnym modelem.
Uzycie (z katalogu projektu):
  python -P tools/balance_v7.py                      poz. 1-20 x 3 warianty (1 cel, 3 cele, boss), tabela na ekran
  python -P tools/balance_v7.py --levels 5,9 --n 60  wybrane poziomy, mniej walk w ocenie koncowej
  python -P tools/balance_v7.py --md                 zapis docs/BALANS_v7.md (naglowek: zalozenia, jak wygenerowano)
Opcje: --start-tricks N (pula Trikow na starcie walki, domyslnie pelna; reszta modelu bez zmian), --out sciezka (z --md: plik raportu
zamiast docs/BALANS_v7.md; wzgledem katalogu projektu), --n walk w ocenie koncowej (100), --k ziaren na kandydata w przeszukiwaniu (3), --restarts niezaleznych przeszukan (2),
--nval walk walidacji wyboru planu (60), --seed (1), --jobs (liczba procesow), --variants 1,3,boss.

Silnik: tools/offline/balans_v7.lua na tools/offline/scen.lua (jeden proces = jeden poziom + wariant + wybor poziomu; procesy rownolegle).
Wszystkie liczby z tools/balans.json (przez Core/Registry.lua R.balance) i danych statow; zalozenia walki z docs/BAZY_PORÓWNAWCZE.md.
Wynik jest deterministyczny (stale ziarna): dwa przebiegi daja te same liczby.
"""
import concurrent.futures
import datetime
import json
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "tmp", "offline_out")
sys.path.insert(0, HERE)
import vanilla_top_model as V  # noqa: E402

VARIANTS = {"1": "1 cel", "3": "3 cele (skupione, bez zabojstw)", "boss": "boss (KP +3, rzut obronny +3)"}
BASES = [("Throwzerker", lambda l, boss: V.throwzerker(l)), ("Gloom", lambda l, boss: V.gloom(l)),
         ("Wojownik", lambda l, boss: V.fighter(l)), ("Woj+Haste", lambda l, boss: V.fighter(l, haste=True)),
         ("Mnich", lambda l, boss: V.monk(l)), ("Nightbringer", lambda l, boss: V.nightbringer(l, boss=boss))]


def combos(level):
    """Wybory poziomow: A (Tempo / Rytm, poz. 3 i 9), B (Publicznosc = Oklaski z aktywna Kurtyna / Dlugi pokaz = Bis, poz. 3 i 9; od 2026-12-11 dwie opcje).
    Kurtyna (tarcza) i Publicznosc (zwrot za zabojstwo) nie zmieniaja obrazen w walce bez zabojstw, wiec na poz. 3-8 B = {Oklaski, Bis}."""
    if level < 3:
        return [("-", [])]
    if level < 9:
        return [("Tempo", ["AT_Tempo", "AT_Audience"]), ("Tempo+Bis", ["AT_Tempo", "AT_LongShow"]),
                ("Rytm", ["AT_Showman", "AT_Audience"]), ("Rytm+Bis", ["AT_Showman", "AT_LongShow"])]
    return [("T+R+Bis", ["AT_Tempo", "AT_Showman", "AT_LongShow", "AT_Audience"])]


def lua_str(s):
    return '"' + s.replace('"', '\\"') + '"'


def run_job(level, variant, name, passives, opts):
    os.makedirs(OUT, exist_ok=True)
    tag = re.sub(r"[^A-Za-z0-9]", "", name)
    extra = opts.get("extra", "") + (", start_tricks=%d" % opts["start_tricks"] if opts.get("start_tricks") else "")
    xt = re.sub(r"[^A-Za-z0-9]", "", extra)
    path = os.path.join(OUT, "v7_L%d_%s_%s_%d%s.lua" % (level, variant, tag, opts["seed"], ("_" + xt) if xt else ""))
    code = ("V7 = {variant=%s, combo={name=%s, passives={%s}}, n=%d, k=%d, steps1=%d, steps2=%d, seed=%d, restarts=%d, nval=%d%s}\n"
            'dofile("tools/offline/balans_v7.lua")\n') % (
        lua_str(variant), lua_str(name), ",".join(lua_str(p) for p in passives), opts["n"], opts["k"], opts["steps1"],
        opts["steps2"], opts["seed"], opts["restarts"], opts["nval"], extra)
    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    p = subprocess.run([sys.executable, "-P", os.path.join(HERE, "offline", "run_tests.py"), "--level", str(level), "--exec", path],
                       cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
    out = p.stdout + p.stderr
    row, warns = None, []
    for line in out.splitlines():
        if line.startswith("V7RES|"):
            f = line.split("|")
            row = {"level": int(f[1]), "variant": f[2], "combo": f[3], "mean": float(f[4]), "first": float(f[5]),
                   "per": [float(x) for x in f[6:10]], "plan": f[10], "evals": int(f[11]), "search_s": float(f[12]),
                   "prestige": float(f[13]) if len(f) > 13 else None}
        elif line.startswith("V7WARN|") or "Traceback" in line or "FAIL atrapy" in line or "LOG E" in line:
            warns.append(line)
    if row is None:
        warns.append("BRAK WYNIKU poziom %d %s %s: %s" % (level, variant, name, "\n".join(out.splitlines()[-8:])))
    return row, warns


def base_values(level, variant):
    boss = variant == "boss"
    V.ACS = 3 if boss else 0
    return {n: sum(f(level, boss)) / 4 for n, f in BASES}


def parse_args(argv):
    a = {"levels": list(range(1, 21)), "n": 100, "k": 3, "restarts": 2, "nval": 60, "seed": 1, "steps1": 5, "steps2": 2,
         "jobs": min(os.cpu_count() or 4, 16), "md": False, "start_tricks": None, "out": None, "variants": ["1", "3", "boss"]}
    i = 0
    while i < len(argv):
        x = argv[i]
        if x == "--md":
            a["md"] = True; i += 1
        elif x == "--render":
            a["render"] = True; i += 1   # tylko odtworz tabele/raport z ostatniego przebiegu (tmp/offline_out/v7_last.json), bez liczenia
        elif x == "--start-tricks":
            a["start_tricks"] = int(argv[i + 1]); i += 2
        elif x == "--out":
            a["out"] = argv[i + 1]; i += 2
        elif x == "--levels":
            a["levels"] = [int(v) for v in argv[i + 1].split(",")]; i += 2
        elif x == "--variants":
            a["variants"] = argv[i + 1].split(","); i += 2
        elif x in ("--n", "--k", "--restarts", "--nval", "--seed", "--jobs", "--steps1", "--steps2"):
            a[x[2:]] = int(argv[i + 1]); i += 2
        else:
            print(__doc__); sys.exit(2)
    return a


def collect(a):
    jobs = []
    for lv in a["levels"]:
        for var in a["variants"]:
            for name, ps in combos(lv):
                jobs.append((lv, var, name, ps))
    jobs.sort(key=lambda j: -j[0])   # najciezsze (wysokie poziomy) najpierw: rowne obciazenie rdzeni
    res, warns = {}, []
    with concurrent.futures.ThreadPoolExecutor(max_workers=a["jobs"]) as ex:
        futs = [(j, ex.submit(run_job, j[0], j[1], j[2], j[3], a)) for j in jobs]
        for j, fu in futs:
            row, w = fu.result()
            warns += w
            if row:
                res.setdefault((j[0], j[1]), []).append(row)
    return res, warns


def pct(x, base):
    return "%3.0f%%" % (100 * x / base) if base else "  - "


def tables(a, res):
    lines = []
    for var in a["variants"]:
        lines.append("")
        lines.append("### Wariant: %s" % VARIANTS[var])
        lines.append("")
        head = ["Poz", "AT sr. z 4 tur", "AT 1. tura", "Wybor poziomow"] + ["%% %s" % n for n, _ in BASES]
        lines.append("| " + " | ".join(head) + " |")
        lines.append("|" + "|".join(["---"] * len(head)) + "|")
        for lv in a["levels"]:
            rows = res.get((lv, var))
            if not rows:
                continue
            best = max(rows, key=lambda r: (r["mean"], r["combo"]))
            bv = base_values(lv, var)
            cells = [str(lv), "%.1f" % best["mean"], "%.1f" % best["first"], best["combo"]] + [pct(best["mean"], bv[n]).strip() for n, _ in BASES]
            lines.append("| " + " | ".join(cells) + " |")
    return lines


def plans_section(a, res):
    lines = ["", "## Najlepsze plany (symbole tury: L Rozdanie, V Deszcz, S Seria, A Gwozdz, P Przebicie, D Prestiz, W zwykly atak, Z Pokaz sztuczek, B Uklon, F Wielki final; kolejnosc = kolejnosc uzycia, rundy 1/2/3/4)", ""]
    lines.append("| Poz | Wariant | Wybor | Obr. na tury 1 / 2 / 3 / 4 | Plan |")
    lines.append("|---|---|---|---|---|")
    for lv in a["levels"]:
        for var in a["variants"]:
            rows = res.get((lv, var))
            if not rows:
                continue
            best = max(rows, key=lambda r: (r["mean"], r["combo"]))
            lines.append("| %d | %s | %s | %s | `%s` |" % (lv, var, best["combo"], " / ".join("%.0f" % x for x in best["per"]), best["plan"]))
    return lines


def combos_section(a, res):
    lines = ["", "## Wszystkie wybory poziomow (srednia z 4 tur)", "", "| Poz | Wariant | Kombinacje |", "|---|---|---|"]
    for lv in a["levels"]:
        for var in a["variants"]:
            rows = res.get((lv, var))
            if rows and len(rows) > 1:
                lines.append("| %d | %s | %s |" % (lv, var, ", ".join("%s %.1f" % (r["combo"], r["mean"]) for r in sorted(rows, key=lambda r: r["combo"]))))
    return lines


def write_md(a, res, elapsed):
    path = os.path.join(ROOT, a["out"]) if a.get("out") else os.path.join(ROOT, "docs", "BALANS_v7.md")
    today = datetime.date.today().isoformat()
    cmd = "python -P tools/balance_v7.py --md" + ("" if a["levels"] == list(range(1, 21)) else " --levels " + ",".join(str(x) for x in a["levels"])) + \
        " --n %d --k %d --restarts %d --nval %d --seed %d" % (a["n"], a["k"], a["restarts"], a["nval"], a["seed"]) + \
        ((" --start-tricks %d" % a["start_tricks"]) if a.get("start_tricks") else "") + ((" --out " + a["out"]) if a.get("out") else "")
    head = [
        "# Balans v7: obrazenia Arrow Trickster liczone na prawdziwym kodzie moda",
        "",
        "Wygenerowano: %s, czas obliczen %.0f s, polecenie: `%s`." % (today, elapsed, cmd),
        "Raport jest generowany (nie edytowac recznie). Liczby: **wylacznie z `tools/balans.json`** (przez `Core/Registry.lua`, `R.balance`) i z danych statow (`Public/.../Stats/Generated`); zalozenia walki z `docs/BAZY_PORÓWNAWCZE.md`.",
        "",
        "> **Uwaga (zaleznosc z `docs/PLAN_USPRAWNIEN_OFFLINE.md`, U3):** obrazenia broni i ciosu Prestizu nie sa jeszcze potwierdzone w grze (`docs/STAN_PROJEKTU.md`, 'Do zrobienia' pkt 1). Model liczy kod i dane poprawnie, ale nie wiadomo, czy gra robi to samo; wartosci bezwzgledne przed potwierdzeniem traktowac jako gorna granice.",
        "",
        ] + (["**Start walki z %d Trikami (zamiast pelnej puli); reszta modelu bez zmian (pula maksymalna, zwroty i Rytm dzialaja jak zwykle). Wzmianki 'pelna pula na starcie' nizej dotycza modelu domyslnego.**" % a["start_tricks"], ""] if a.get("start_tricks") else []) + [
        "## Jak liczy model",
        "- **Kod:** to samo Lua co w grze, uruchamiane przez atrape BG3SE (`tools/offline/prelude.lua`) z silnikiem scenariuszy `tools/offline/scen.lua`; model `tools/offline/balans_v7.lua` tylko wykonuje tury. Koszty, Szybkie sztuczki, Rytm, Tempo, drabinka, Prestiz, Wielki final, Ostatni trik, Uklon, Moc, zwrot Asa, rzuty k20 debuffow i kubek, strzaly Deszczu, obrazenia skokow Serii i przeniesienie debuffu, losowy debuff Przebicia liczy **mod** (rzuty przez `Ext.Math.Random` ze stalym ziarnem).",
        "- **Zastepuje silnik gry** (w grze robi to silnik, nie mod): rzut ataku k20 vs KP (premia: Zr + bieglosc + zaklecie broni + premie z `Boosts` statusow i pasywek, np. Pokaz, Mistrzostwo I), przewaga (Ostatni trik, znacznik Asa), krytyk (kosci x2, prog 19 z Bajeczna lowczynia), rzut obronny Przebicia (DC 8 + bieglosc + Cha z `balans.json`), kolejne cele Serii (tylko gdy stac na prog doplat z `SPLIT_HOP_COSTS`), tiki DoT (`TickFunctors`) i uplyw statusow, zdejmowanie nizszego poziomu rodziny przez wyzszy.",
        "- **Statystyki** (jak `docs/BAZY_PORÓWNAWCZE.md`): KP celu 13/14/15/16 dla poz. 1-4/5-8/9-11/12+; zaklecie broni +0/+1/+2/+3 (poz. 1/5/9/12) w ataku i obrazeniach; bieglosc 2 + (poz.-1)/4; Zr 3/4/5 (poz. 1/4/8), Cha 3/4/5 (poz. 1/12/16); bron: krotki luk k6, sztylet k4 (Prestiz); pula Trikow z progresji + progi sumy modyfikatorow Zr+Cha (`TRICKS_POOL_THRESHOLD_*`). Krytyk 5% (19-20 od poz. 12). Bez Haste, przedmiotow i terenu.",
        "- **Walka:** 4 rundy, wrog przezywa (bez zabojstw: Publicznosc, zwrot Prestizu za zabojstwo i drabinka za zabojstwo = 0), pelna pula na starcie. Obrazenia DoT z tikow po turze AT liczone, lacznie z tikiem po 4. turze (jak dawny model v6); bazy vanilli liczone tylko z wlasnych tur.",
        "- **Kolumny:** 'AT sr. z 4 tur' = srednia obrazen na ture z 4 rund (z tikami DoT po kazdej turze); 'AT 1. tura' = 1. runda; % = AT sr. / srednia z 4 tur bazy (nie 1. tura). Wybor poziomow = najlepsza kombinacja (A: Tempo / Rytm na poz. 3 i 9; B: Kurtyna / Publicznosc / Dlugi pokaz na poz. 3, 9, 13; wszystkie kombinacje w tabeli nizej).",
        "- **Warianty:** 1 cel; 3 cele (skupione: pojedyncze skille w cel 1; Deszcz trafia wszystkie 3, Przebicie 2 cele, Seria skacze po kolejnych celach); boss: KP +3 i rzut obronny +3 (bazy: KP +3, Nightbringer z Polnocnymi lowami).",
        "- **Zalozenie spoza danych:** modyfikator rzutu obronnego Sily celu (Przebicie) 2/3/4/5 na poz. 1-8/9-12/13-16/17-20 (zalozenie z dawnego modelu v6; w bossie +3).",
        "- **Polityka gracza (deterministyczna, stale ziarna):** wiazka po 4 rundach z odtwarzaniem prefiksu walki od zera (atrapa nie kopiuje stanu). Szablon tury = uporzadkowana lista skilli (symbole nizej); pierwszy skill idzie na akcje, kolejne jako Szybkie sztuczki (doplaty z kodu), niedostepny (za malo Trikow, raz na ture/walke, brak akcji) jest pomijany jak w grze; wariant Rozdania i Deszczu wybiera regula (pierwsza brakujaca rodzina DoT, potem najkrotszy debuff; Deszcz: para pokrywajaca najwiecej brakujacych rodzin). Szablony szuka wspinaczka (wstaw/usun/zamien/przestaw symbol) oceniana srednia z K ziaren tej samej walki (wspolne ziarna dla kandydatow); wiazka B=2 trzyma po jednym planie dla dwoch wycen pozostalych Trikow (lambda 0 i lambda = obrazenia na wydany Trick najlepszego szablonu 1. rundy); ocena stanu po rundzie r<4 = obrazenia dotad + przyszle tiki DoT z danych + lambda x pula; runda 4 liczy tylko obrazenia. Niezalezne przeszukania (`--restarts`) wybieraja plan po walidacji na osobnych ziarnach; liczby w tabelach to **osobna ocena koncowa** planu na nowych ziarnach (bez obciazenia wyborem).",
        "- **Uproszczenia:** wybor 'B' to tylko Uklon (Dlugi pokaz); Kurtyna i Publicznosc nie zmieniaja obrazen bez zabojstw. Zguba (Bane) i obrazenia debuffow wroga na AT pominiete; Zguba nie jest nakladana przez regule Rozdania (Przebicie losuje wsrod 4 rodzin). 3 cele: pojedyncze skille zawsze w cel 1 (polityka nie rozprasza ognia). Szum: srednia z %d walk na plan; plany z roznych ziaren przeszukania roznia sie o kilka procent (wartosci +-5%%)." % a["n"],
        "",
        "## Wyniki: srednia obrazen na ture z 4 rund (AT) i procent bazy (srednia z 4 tur, `tools/vanilla_top_model.py`)",
    ]
    body = tables(a, res) + plans_section(a, res) + combos_section(a, res)
    cmp_lines = [
        "",
        "## Roznice wzgledem dawnego modelu v6 (usuniety 2026-12-10)",
        "Dawny `tools/balance_v6.py` (osobny model w Pythonie) dawal na poz. 5 i 9 wyraznie mniej (porownanie z przebiegu 2026-12-10, w historii Git). Glowne przyczyny:",
        "- **Pula Trikow:** v6 liczyl 2/4/6/8 + (Zr+Cha)/4, czyli 5 na poz. 5 i 8 na poz. 9; kod (`TRICKS_PER_LEVEL` + progi `TRICKS_POOL_THRESHOLD_*`) daje 7 i 11. Ok. +3...+7 obrazen na ture z Szybkimi sztuczkami.",
        "- **Zaklecie broni w obrazeniach:** w kodzie `MainRangedWeapon` = kosc luku + Zr + zaklecie (+1/+2/+3 na poz. 5/9/12); v6 dodawal zaklecie tylko do trafienia. Ok. +1,5...+5 obrazen na ture.",
        "- **Salwa i wzory obrazen:** `DMG_VOLLEY_FIRST` = obrazenia broni na 1. strzale w kazdy cel (v6: 1k4); `DMG_AIMED_*`, `DMG_SPLIT*`, `DMG_PIERCING` i Prestiz v6 liczyl starszymi wzorami. W 3 celach najwieksza czesc roznicy.",
        "- **Polityka:** v6 zachlanny, v7 przeszukuje plany 4 rund. Nierozstrzygniete: Rytm bez Tempa na poz. 5 (+23% po wyrownaniu puli i zaklecia).",
    ]
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(head + body + cmp_lines) + "\n")
    return path


LAST = os.path.join(OUT, "v7_last.json")
LAST_START = os.path.join(OUT, "v7_last_start.json")   # przebieg z --start-tricks: osobny plik, zeby nie nadpisac ostatniego pelnego


def main(argv):
    a = parse_args(argv)
    t0 = time.time()
    if a.get("render"):
        d = json.load(open(LAST_START if a.get("start_tricks") else LAST, encoding="utf-8"))
        res = {(int(k.split("|")[0]), k.split("|")[1]): v for k, v in d["res"].items()}
        warns, elapsed = [], d["elapsed"]
        a["levels"], a["variants"] = d["levels"], d["variants"]
        for k in ("n", "k", "restarts", "nval", "seed"):
            a[k] = d["opts"][k]
        a["start_tricks"] = d["opts"].get("start_tricks", a.get("start_tricks"))
    else:
        res, warns = collect(a)
        elapsed = time.time() - t0
    print("\n".join(tables(a, res)))
    for w in sorted(set(warns)):
        print("OSTRZEZENIE:", w)
    if not a.get("render"):
        os.makedirs(OUT, exist_ok=True)
        json.dump({"res": {"%d|%s" % k: v for k, v in res.items()}, "elapsed": elapsed, "levels": a["levels"],
                   "variants": a["variants"], "opts": {k: a[k] for k in ("n", "k", "restarts", "nval", "seed", "start_tricks")}},
                  open(LAST_START if a.get("start_tricks") else LAST, "w", encoding="utf-8"))
    if a["md"]:
        print("zapisano", write_md(a, res, elapsed))
    print("\nCZAS: %.0f s (%d procesow rownolegle)" % (elapsed, a["jobs"]))
    return 1 if any("BRAK WYNIKU" in w for w in warns) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
