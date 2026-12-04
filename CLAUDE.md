# Arrow Trickster — mod klasy do Baldur's Gate 3 (budowa od zera)

Kontekst dla Claude Code. Klasa budowana od zera od 2026-12-02 (decyzja autora 2026-12-01). Stara klasa: folder `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_old`, repo `PiotrKarys/ArrowTrickster_old` (tag `bv2-final`) — tylko do odczytu, źródło wzorców i sprawdzonego kodu.

## Dokumenty (przeczytaj przed pracą)
- **Plan:** `docs/plan_od_zera.md` (inwentarz, architektura, pakiety P0–P6, decyzje D1–D9, ryzyka).
- **Progresja:** `docs/projekt_progresji.md` — aktualna **wersja 6** (sekcja na końcu pliku; zmiany względem v4 w sekcjach 5 i 6).
- **Stan:** `docs/STAN_PROJEKTU.md` (od P0). Log decyzji: `decyzje_i_zmiany.md`. UUID: `uuid_registry.md`.
- **v1.0 (2026-12-02):** klasa 1–20 kompletna; audyt z autorem: `docs/AUDYT_DO_ZROBIENIA.md`, różnice ze starą klasą: `docs/PORÓWNANIE_v1.0.md`, wydanie: `docs/WYDANIE_v1.0.md` (`build.ps1 -Release v1.0`).
- Koncept `Arrow_Trickster_koncept_v6.md` i dokumenty BV2 w `docs/` to historia starej klasy; gdy przeczą planowi lub progresji v6, wygrywa plan i progresja.
- Balans: zawsze względem baz `docs/BAZY_PORÓWNAWCZE.md` (`tools/vanilla_top_model.py`, `tools/balance_model.py`).

## O projekcie
- Klasa „Arrow Trickster”: łucznik bez czarowania, zasób **Tricks** (`AT_Tricks`). Filar: spam skilli i odnawianie zasobu; debuffy jako dodatek. Bez podklas, łuki i kusze, 1–20 (13–20 przez UnlockLevelCurve).
- Szkielet na **łotrze** (tag klasy łotra, tożsamość łotra w dialogach). Ekwipunek: krótki łuk + sztylet (decyzja autora 2026-12-03; w `Equipment.txt` łuk 2× na początku, bo pierwsza grupa przepada).
- Wszystkie decyzje projektowe podejmuje autor (Piotrek). Claude doradza i implementuje. Luźny pomysł autora to nie decyzja: warianty i pytanie, potem kod.

## Twarde zasady
- **Data + BG3SE (Lua).** BG3SE to twarda zależność (`ScriptExtender/Config.json`, `RequiredVersion`), bez fallbacku.
- **Zero kolizji z innymi modami** (Duskblade, Nightbringer, Blood Mage, Mind Weaver, Dark Knighty…). Każdy stat, pasywka, spell, status i zasób z prefiksem `AT_`; każda lista, progresja i definicja z nowym UUID. Nigdy nie nadpisuj vanilli ani cudzych entries.
- **Prefiks `AT_` także w Lua:** komendy `at_*`, klucze stanu (ModVars `AT_State`), logi `[AT]`, `ModTable` = `ArrowTrickster`.
- Save'ów z AT brak: **bez wpisów DEPRECATED**, bez automatu synchronizacji save'a. `at_sync` (od P1) tylko suchy przebieg (D7).
- Stary pak nigdy razem z nowym (te same nazwy `AT_*`).

### Podział Data / Lua
- **Dane = UI i wizualne:** klasa, zasób, progresja, listy, ikony, animacje, efekty, koszty na pasku, szkielety statusów (nazwa, ikona, Boosts, czas), loca EN/PL jako xml.
- **Lua = logika:** warunki, liczniki, zwroty zasobu, rzut k20, **„mój debuff” i Moc (D8)**, Showman, drabinka, Tempo, Tarcza.
- **Koszt widoczny i jego blokada zostają w danych** (`UseCosts`, `ModifyUseCosts`, `Cooldown`, warunki dostępności). Lua zwraca zasób po fakcie.
- **Żadna mechanika w dwóch miejscach.** Plik Lua mechaniki ma w 1. linii `-- OWNS: <mechanika>`, a `check_mod.py` dostaje wykrywacz w `OWNS_DATA` razem z mechaniką.
- Lua: bez globali, stan w ModVars `AT_State` (`Core/Util.lua`, klucze płaskie), zero `Osi.*` przy ładowaniu pliku, listenery silnika tylko w `Core/Events.lua` (szyny logiki klasy `TC.Subscribe`/`Tempo.Subscribe` dozwolone), niepewne API SE = `-- VERIFY:`. Runner testów nie zależy od mechanik: mechanika dopina się przez `T.Hook(...)` i `T.SetCostProbe(...)` w swoim `Tests/Cases/*.lua`.

### Dane = źródło + rejestr (od P0)
- **Staty pisze się tylko w `tools/stats_src/*.txt`.** `tools/gen_registry.py` rozwija makra i zapisuje `Public/<mod>/Stats/Generated/Data/*.txt` (nagłówek „GENEROWANE… NIE EDYTOWAC”). Ręczna zmiana w `Public/…/Stats` = FAIL (`gen_registry --check`).
- **Rejestr `tools/at_registry.json` (schemat 2)** = jedno źródło spelli, pasywek, statusów i list. Listy (np. `ACE`, `QUICK`, `ONCE_PER_TURN`) liczą się z flag spelli; w statach wstawiasz je makrem `{{SPELLID_OR:LISTA}}` albo `{{NAMES:LISTA}}`. Zero ręcznie przepisywanych list SpellId.
- `Core/Registry.lua`, `Core/ProgressionData.lua`, `Core/BuildInfo.lua` są **generowane** (nie edytuj).

## Ścieżki
- Workspace: `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_new\` (repo `PiotrKarys/ArrowTrickster`, prywatne).
- Mod: `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/` (meta, Lua w `ScriptExtender/Lua/`: `BootstrapServer.lua` → `Core/` → `Mechanics/` → `Tests/`, loca w `Localization/`) i `Public/ArrowTrickster_d0f0c3a9-…/`.
- BG3SE: `G:\SteamLibrary\steamapps\common\Baldurs Gate 3\bin\DWrite.dll`, ustawienia `bin\ScriptExtenderSettings.json` (wzór: `tools/se/ScriptExtenderSettings.json`, `CreateConsole: true`).
- Dane gry (TYLKO ODCZYT): `C:\Users\piotr\Documents\BG3Mods\BG3Tools\Multitool\UnpackedData\` (Shared, Gustav, GustavX). Szukaj grepem po nazwach. RootTemplates w `_merged.lsf` (Divine → lsx w scratchpadzie).
- Lokalizacja gry: `C:\Users\piotr\Documents\BG3Mods\BG3Reference\GameLoca\EN\english.xml`, `…\PL\polish.xml`.
- Mody referencyjne rozpakowane: `C:\Users\piotr\Documents\BG3Mods\BG3Reference\` (DeathArcher, Duskblade, MindWeaver, Nightbringer, BloodMage, UnlockLevelCurve). Nie pakuj ich do moda.
- Mody gry: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Mods\`. Narzędzia: `C:\Users\piotr\Documents\BG3Mods\BG3Tools\` (Multitool, `LSLib\Tools\Divine.exe`, `ModManager\BG3ModManager.exe`).

## Workflow
1. Claude pisze: `tools/stats_src/*.txt`, `tools/at_registry.json`, lsx (klasa, progresja, listy, zasób, LevelMapy), loca EN/PL, Lua, testy.
2. `python -I tools/gen_registry.py` → `python -I tools/check_mod.py` = PASS → `powershell -File build.ps1` (generatory, ikony, **check_mod jako bramka**, pak → `Mods\`). Gra musi być wyłączona przy instalacji.
3. Testy offline (atrapa BG3SE): `python -P tools/offline/run_tests.py static|state [--level N] [--exec plik.lua]`.
4. Autor testuje w grze zbiorczo na końcu pakietu (tryb pakietowy): build → gra → konsola SE → `!at_bridge on`.
5. **Most plikowy** (`docs/projekt_most.md`): agent wydaje komendy przez `python -I tools/bridge.py send <komenda> [arg...]` (`status` = czy gra odpowiada) i sam czyta wyniki (`%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`: `AT_ScriptLog.txt`, `AT_TestReport.json`).
   - Bez działającego mostu agent nie wydaje komend grze.
   - `at_spawn` bez `clear` i `at_test` z manekinami (`state`, `live`, `combo`, `all`, bez argumentów) tylko z `--safe` i tylko po tym, jak autor napisze w czacie, że stoi bezpiecznie na save'ie testowym. `at_spawn clear` i `at_test static` bez tego warunku.
   - Przez most nigdy: `at_bridge on/off`, dowolny kod Lua.
6. Próby techniczne: wpisy `AT_Probe_*` w `tools/stats_src/AT_PROBE_*.txt` + sekcja `probe` rejestru, nadawane `!at_probe give` (nigdy w progresji ani na listach; usuwane po próbie).

## Checklista nowego skilla
0. **Rejestr:** wpis w `tools/at_registry.json` (warianty, koszt, poziom, flagi list, grupa Showmana; `ranga`/`zastepuje` tylko dla rang z Mistrzostwa).
1. **Staty w `tools/stats_src/`:** koszt i blokada w danych; listy przez makra; **bez warunku „mój debuff” i bez Mocy w danych** (D8: Lua po trafieniu). Wartość `data` < 4000 znaków, tylko ASCII, `using` zawsze nad wpisem dziedziczącym.
2. **Lua:** zwroty, liczniki, Moc, rzut k20 w pliku mechaniki z `-- OWNS:`; wykrywacz w `check_mod.py` `OWNS_DATA`; komenda diagnostyczna `at_*` na białą listę mostu (`Mechanics/Bridge.lua`).
3. **Lokalizacja:** każdy uchwyt w obu xml (EN i PL), ta sama `version`; terminy PL tylko oficjalne z gry.
4. **UUID:** każde nowe UUID (listy, LevelMapy, progresje, opisy progresji, `Constants.lua`) w `uuid_registry.md`.
5. **Progresja:** wg `docs/projekt_progresji.md` v6; skill przez `AddSpells(<lista>)` w `Selectors` (bez pasywki-nośnika), jedna ramka „Akcje” na poziom. Klasa bez rang (decyzja autora 2026-12-04); wyjątek: Gwóźdź programu i Przetasowanie mają rangi przez widoczne pasywki Mistrzostwo trików I/II/III (poz. 5/7/11: `UnlockSpell` rangi, `PassivesRemoved` poprzedniej; osobny spell na rangę `_II`/`_III`, nazwa bez cyfr, w rejestrze `ranga`/`zastepuje`). Nowy skill = bez rang.
6. **Wzorzec:** każda funkcja/kontekst/warunek potwierdzony plikiem i linią w vanilli lub BG3Reference; inaczej ryzyko w `decyzje_i_zmiany.md`. Kontener skilla bez `IsAttack` (wynik próby R5: `docs/STAN_PROJEKTU.md`).
7. **Ikona:** `art/icons/AT_Icon_<Nazwa>.png` (kwadrat, min. 1024) + `data "Icon"`; atlas i DDS robi `build.ps1` (Pillow, numpy).
8. **Test:** przypadek w `Tests/Cases/<Mechanika>.lua` (static z rejestru, state, live), `check_mod` PASS, offline static PASS.

Znane pułapki silnika (ze starej klasy, nie powtarzać): ten sam spell w dwóch `UnlockSpellVariant` jednego pola = crash przy ładowaniu (reguła `check_mod`); ujemny `ModifyUseCosts(Add,…)` nie działa (zniżka przez `Replace`); przerwania nie pytają niewidzialnej postaci bez `InterruptWhileInvisible`; statusy pomocnicze z `DisableCombatlog` (znaczniki też `DisableOverhead;DisablePortraitIndicator;IgnoreResting`); `Ext.Require` tylko przy ładowaniu pliku; `Osi.RemoveSpell` na spellu z `AddSpells` nie trzyma.

## Delegacja do subagentów
Główna sesja dzieli pracę i **sprawdza każdy wynik subagenta** (plik + linia, diff, `check_mod` PASS). Model podawaj wprost (`model`).
| Model | Co robi |
|---|---|
| `haiku` | Tylko odczyt: grep w `UnpackedData`, `BG3Reference`, `ArrowTrickster_old`; zwraca `plik:linia` + krótki cytat. |
| `sonnet` | Implementacja według gotowej specyfikacji (stats_src, loca, testy, `uuid_registry.md`), uruchomienie `check_mod`. |
| główna sesja | Niepewne API SE, integracja mechanik, wybór rozwiązania, `build.ps1`, most, wpisy w `decyzje_i_zmiany.md`. |
- Drobne zadanie rób sam. Subagent nigdy: commit/push, `build.ps1`, komendy przez most, zmiany w planie i progresji.

## Git
- Repo prywatne `PiotrKarys/ArrowTrickster`, branch `main`. Commit i push **tylko na polecenie autora**. Wiadomość: `<obszar>: <co zmienione>`.
- Nigdy `push --force`, nigdy zmiana widoczności repo, nigdy commit `.pak` ani `.loca`. Generowane DDS ikon są w `.gitignore`; generowane Lua i staty z `Public/` są w repo.

## Styl
- Po polsku, zwięźle i konkretnie. Przy decyzjach technicznych krótko, jak to się ma do gamedevu.
