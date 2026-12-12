# Arrow Trickster — mod klasy do BG3 (plik startowy dla Claude Code)

> **REPO ZARCHIWIZOWANE 2026-12-12 — tylko do odczytu.**
> To jest kotwica porównawcza wydania **v2.2** (kod = pakiet w grze, patrz `ARCHIWUM.md`).
> Dalsza praca: prywatne repo **`PiotrKarys/ArrowTrickster3`**, gałąź `update/nowe-doty`, linia 3.x.

## Gdzie pracujesz
- Repo publiczne `PiotrKarys/ArrowTrickster`, gałąź `main` = `e46e782` (kod v2.2). Historyczne gałęzie robocze: `port/p4-p11`, `update/nowe-doty`, `nocne/rekomendacje`. Tu nic nie edytujemy — repo jest zamknięte.
- **Zakaz:** nie czytaj i nie zapisuj `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_new` ani zamrożonej gałęzi `na-potem/porzadki-planu`. Stara klasa (`ArrowTrickster_old`, tag `bv2-final`) tylko do odczytu jako źródło wzorców.
- Kod na bazie gałęzi jest źródłem prawdy o stanie obecnym; gdy dokument przeczy kodowi, zgłoś to autorowi.

## Czytaj przed pracą
- `docs/STAN_PROJEKTU.md` — stan, testy, build, zadania.
- `Arrow_Trickster_koncept_v6.md` — koncept i implementacja klasy, **mapa nazw** (wewnętrzna ↔ PL w grze ↔ EN ↔ `AT_*`).
- `docs/projekt_progresji.md` — tabela poziomów 1–20 (progresja v6).
- `docs/zasady/00_ZASADY_I_PULAPKI.md` — zasady architektury, balans, generatory, sekcje `check_mod`, pułapki silnika (obowiązkowe).
- `docs/zasady/01_ODRZUCONE_I_OTWARTE.md` — odrzucone pomysły, otwarte pytania, VERIFY w grze.
- `decyzje_i_zmiany.md` — jedyne miejsce decyzji autora (nowe dopisuj na końcu).
- `tools/BALANS_README.md` — jak zmieniać liczby balansu (`tools/balans.json`, makra, powiązania z loca i dokumentami).
- `docs/projekt_most.md` — most plikowy agent ↔ gra. UUID: `uuid_registry.md`.
- Tylko przy pracy nad balansem: `docs/BAZY_PORÓWNAWCZE.md`; aktualny model: `docs/BALANS_v7.md` (`tools/balance_v7.py`, liczony na kodzie moda); stary raport `docs/archiwum/balans/BALANS_v6.md` nieaktualny. Historia: `docs/archiwum/` (nie jest wymaganiem).

## Twarde zasady
Pełna lista: `docs/zasady/00_ZASADY_I_PULAPKI.md`. Najważniejsze:
- Wszystkie decyzje projektowe podejmuje autor (Piotrek). Luźny pomysł to nie decyzja: warianty i pytanie, potem kod.
- Staty edytuj **wyłącznie** w `tools/stats_src/*.txt`; rejestr spelli, pasywek, statusów i list: `tools/at_registry.json`; **każda liczba rozgrywki** tylko w `tools/balans.json` (w statach makrem, w Lua przez `R.balance`). Plików generowanych nie edytuj.
- Waliduj przez `python -I tools/check_mod.py` (bramka `build.ps1`; woła też `--check` obu generatorów). Druga bramka `build.ps1`: `run_fuzz.py --n 400 --seed 1` (~3 s).
- Nazwy PL w tekstach dla gracza i w dokumentacji tylko z loca (mapa nazw w koncepcie).

## Workflow
1. Źródła: `tools/stats_src/`, `tools/at_registry.json`, `tools/balans.json`, lsx, loca EN/PL (xml), Lua w `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/`.
2. `python -I tools/gen_registry.py` → `python -I tools/check_mod.py` = PASS → `powershell -File build.ps1` (tylko główna sesja; gra wyłączona przy instalacji).
3. Testy offline: `python -P tools/offline/run_tests.py static|state [--level N] [--exec plik.lua]` (oczekiwane liczby: `docs/STAN_PROJEKTU.md`). Scenariusze tur (tabela Trików, kosztów, zwrotów, Rytmu i obrażeń krok po kroku): `python -P tools/offline/run_scenarios.py [plik.lua] [--md]`; nowy scenariusz = plik w `tools/offline/scenariusze/` (silnik `tools/offline/scen.lua`). Po zmianie liczb lub mechaniki: `run_scenarios.py --baseline` (różnice względem `scenariusze/wzorce.json`; zmianę zamierzoną zatwierdza `--save`). Losowe tury z niezmiennikami: `python -P tools/offline/run_fuzz.py [--n 2000] [--seed S]`, testy mutacyjne `--mutants`. Model balansu z kodu: `python -P tools/balance_v7.py [--levels 5,9] [--md]` → `docs/BALANS_v7.md` (ok. 4 min). Co da się sprawdzić bez gry, sprawdzaj scenariuszem przed testem w grze.
4. Most (`docs/projekt_most.md`): `python -I tools/bridge.py send <komenda> [arg...]`, `status`. Komendy z manekinami tylko z `--safe` i po potwierdzeniu autora w czacie, że stoi bezpiecznie na save'ie testowym. Przez most nigdy `at_bridge on/off` ani dowolny kod Lua.

## Ścieżki zewnętrzne (tylko odczyt)
- Dane gry: `C:\Users\piotr\Documents\BG3Mods\BG3Tools\Multitool\UnpackedData\`; loca gry i mody referencyjne: `C:\Users\piotr\Documents\BG3Mods\BG3Reference\`.
- BG3SE: `G:\SteamLibrary\steamapps\common\Baldurs Gate 3\bin\`; logi i most: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`.

## Delegacja i git
- Subagenci: `haiku` = odczyt i grep, `sonnet` = implementacja według gotowej specyfikacji; główna sesja sprawdza każdy wynik (plik:linia, diff, `check_mod`). Subagent nigdy: commit/push, `build.ps1`, most.
- Commit i push tylko na polecenie autora; wiadomość `<obszar>: <co zmienione>`. Nigdy `push --force`, nigdy commit `.pak` ani `.loca`. `Core/BuildInfo.lua` w repo jest stały (`build = "dev"`); datę buildu dostaje tylko kopia w paku (`build.ps1`), a `check_mod` pilnuje stałej postaci.

## Styl
Po polsku, zwięźle i konkretnie; przy decyzjach technicznych krótko, jak to się ma do gamedevu.
