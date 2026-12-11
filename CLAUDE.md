# Arrow Trickster — mod klasy do BG3 (plik startowy dla Claude Code)

## Gdzie pracujesz
- Katalog roboczy: `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_main` — gałąź robocza oparta na `main` (`89c5915`, tag `v2.1-dziala`), obecnie `docs/audyt-main`. Repo prywatne `PiotrKarys/ArrowTrickster`.
- **Zakaz:** nie czytaj i nie zapisuj `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_new` ani zamrożonej gałęzi `na-potem/porzadki-planu`. Stara klasa (`ArrowTrickster_old`, tag `bv2-final`) tylko do odczytu jako źródło wzorców.
- Kod na bazie gałęzi jest źródłem prawdy o stanie obecnym; gdy dokument przeczy kodowi, zgłoś to autorowi.
- **Sesja w chmurze (Linux, Claude Code):** klon w `/home/user/ArrowTrickster`, gałąź `claude/*` nadana przez sesję; brak gry, `build.ps1`, Divine.exe i mostu. Przygotowanie kontenera i komendy: `docs/agent/START_AGENTA.md` pkt 5.

## Czytaj przed pracą
- **Nowy agent bez kontekstu / przejęcie pracy: najpierw `docs/agent/README.md`** (procedura przejęcia), potem `docs/agent/START_AGENTA.md` (workflow z autorem, mapa repo, pułapki), `docs/agent/PLAN_I_POSTEP.md` (bieżący plan i statusy) i `docs/agent/SLOWNIK_NAZW.md` (nazwy kod ↔ gra PL ↔ EN).
- Po każdym kroku pracy: status i wpis w dzienniku `docs/agent/PLAN_I_POSTEP.md`.
- `docs/STAN_PROJEKTU.md` — stan, build, zadania.
- `Arrow_Trickster_koncept_v6.md` — aktualny koncept i implementacja klasy.
- `docs/projekt_progresji.md` — progresja v6.
- `docs/opencode/00_ZASADY_I_PULAPKI.md` — zasady architektury, flagi narzędzi, pułapki silnika (obowiązkowe).
- `docs/opencode/01_ODRZUCONE_I_OTWARTE.md` — odrzucone pomysły, otwarte pytania, VERIFY w grze.
- `decyzje_i_zmiany.md` — obowiązujące decyzje autora (nowe dopisuj na końcu).
- `docs/projekt_most.md` — most plikowy agent ↔ gra.
- Balans: `docs/BALANS_v6.md`, `docs/BAZY_PORÓWNAWCZE.md`. UUID: `uuid_registry.md`. Historia: `docs/archiwum/` (nie jest wymaganiem).

## Twarde zasady
- Wszystkie decyzje projektowe podejmuje autor (Piotrek). Luźny pomysł to nie decyzja: warianty (z wpływem na inne systemy) i pytanie, potem kod. Kolejność: zależności → plan → kod.
- Staty edytuj **wyłącznie** w `tools/stats_src/*.txt`; nigdy w `Public/*/Stats/Generated/*` (generowane, także komentarze).
- `tools/at_registry.json` = jedyne źródło prawdy o spellach, pasywkach, statusach i listach.
- Waliduj przez `python -I tools/check_mod.py` (bramka `build.ps1`).
- `tools/gen_registry.py` i `tools/gen_progression_lua.py` obsługują `--check` (diff bez zapisu); `check_mod.py` woła oba (P8, od 2026-12-10).
- Prefiks `AT_` i nowe UUID dla każdego obiektu; nigdy nie nadpisuj vanilli ani cudzych modów. Szczegóły: `docs/opencode/00_ZASADY_I_PULAPKI.md`.

## Workflow
1. Źródła: `tools/stats_src/`, `tools/at_registry.json`, `tools/balans.json`, lsx, loca EN/PL (xml), Lua w `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/`.
2. `python -I tools/gen_registry.py` → `python -I tools/check_mod.py` = PASS → `powershell -File build.ps1` (tylko główna sesja; gra wyłączona przy instalacji).
3. Testy offline: `python -P tools/offline/run_tests.py static|state [--level N] [--exec plik.lua]`.
4. Most (`docs/projekt_most.md`): `python -I tools/bridge.py send <komenda> [arg...]`, `status`. Komendy z manekinami tylko z `--safe` i po potwierdzeniu autora w czacie, że stoi bezpiecznie na save'ie testowym. Przez most nigdy `at_bridge on/off` ani dowolny kod Lua.

## Ścieżki zewnętrzne (tylko odczyt)
- Dane gry: `C:\Users\piotr\Documents\BG3Mods\BG3Tools\Multitool\UnpackedData\`; loca gry i mody referencyjne: `C:\Users\piotr\Documents\BG3Mods\BG3Reference\`.
- BG3SE: `G:\SteamLibrary\steamapps\common\Baldurs Gate 3\bin\`; logi i most: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`.

## Delegacja i git
- Subagenci: `haiku` = odczyt i grep, `sonnet` = implementacja według gotowej specyfikacji; główna sesja sprawdza każdy wynik (plik:linia, diff, `check_mod`). Subagent nigdy: commit/push, `build.ps1`, most.
- Commit i push tylko na polecenie autora; wiadomość `<obszar>: <co zmienione>`. Nigdy `push --force`, nigdy commit `.pak` ani `.loca`.

## Styl
Po polsku, zwięźle i konkretnie; przy decyzjach technicznych krótko, jak to się ma do gamedevu.
