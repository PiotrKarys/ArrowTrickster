# Przebudowa bez rang: specyfikacja pakietu (2026-12-04)

Decyzje autora: `decyzje_i_zmiany.md`, wpis „2026-12-04: rezygnacja z rang” (z doprecyzowaniami kubka i Zguby). Ten plik dzieli pracę na 4 zadania wykonywane **kolejno**, każde w osobnej sesji, w tym samym folderze. Robimy **tylko** to, co tu jest: pozostałe mechaniki (Tempo, Showman, Drabinka, Tarcza, Kurtyna, Publiczność, As w rękawie, Strażnik, Znikający łucznik, Wielki finał, Rozszczepiony, Ukłon itd.) zostają bez zmian, poza dopasowaniem do usuniętych nazw.

## Zasady dla każdej sesji
- Przeczytaj `CLAUDE.md`, ten plik i wpis w `decyzje_i_zmiany.md`. Staty tylko w `tools/stats_src/`, listy z `tools/at_registry.json`, generatory: `python -I tools/gen_registry.py`, `python -I tools/gen_progression_lua.py`.
- Bramka na koniec zadania: `python -I tools/check_mod.py` = PASS i `python -P tools/offline/run_tests.py static` = 0 FAIL (oraz `state`, jeśli zadanie zmienia Lua: 0 nowych FAIL; znany FAIL `ST.DUMMY.SPAWN` offline jest dopuszczalny).
- Każdy nowy uchwyt loca w EN i PL (terminy PL tylko z gry: `BG3Reference/GameLoca/PL/polish.xml`), nowe UUID w `uuid_registry.md`.
- **Nie wolno:** commit, push, `build.ps1`, most (`tools/bridge.py`), zmiana `docs/projekt_progresji.md` i planu. Nie ruszaj mechanik spoza zadania.
- Na koniec: dopisz krótki wpis do `decyzje_i_zmiany.md` (co zrobione, ryzyka VERIFY do testu w grze) i raport: lista plików, wynik check_mod i testów, otwarte problemy.

## Zadanie 1: rangi i progresja
- Skille bez rang przez `AddSpells(<lista>)` w `Selectors` (wzorzec: nasz Detonator poz. 10, Wielki finał 20; nowe listy spelli z nowymi UUID): Rozdanie `AT_Lacerating` (poz. 1, oba węzły, też multiclass), Deszcz sztuczek `AT_Volley` + Mignięcie `AT_UmbralStep` (poz. 2), Rozszczepiony `AT_Split` (poz. 5), Przebicie `AT_Piercing_I` (poz. 8; nazwa może zostać). Jedna ramka „Akcje” na poziom = jedna lista na poziom.
- **Mistrzostwo trików I / II / III na poz. 5 / 7 / 11**: widoczne pasywki (`Highlighted`), same są nośnikami rang Gwoździa programu `AT_Aimed` i Przetasowania `AT_Sleight` (jedyne skille z rangami): I = `UnlockSpell(AT_Aimed);UnlockSpell(AT_Sleight)`, II = `_II` obu, III = `_III` obu. II zdejmuje I (`PassivesRemoved` na 7), III zdejmuje II (na 11). Opisy EN/PL: co daje dana ranga obu skilli. Przetasowanie schodzi z poz. 4 na 5. Poz. 6 bez wpisu rang.
- Usuń: spelle `AT_Lacerating_II/III` (z wariantami), `AT_Volley_II/III` (z wariantami, w tym Żar i zguba `EmbersBane`), `AT_UmbralStep_II/III`, `AT_Piercing_II`; nośniki `AT_Lacerating_I`, `AT_Unlock_L2`, `AT_Sleight_I`, `AT_Unlock_L5`, `AT_PiercingRank_I`, `AT_Ranks_II`, `AT_Ranks_III`, wszystkie `AT_Info_*`; Tagi `AT_SKILL_*` (Boosts progresji, wpisy `ProgressionDescription` z `ExactMatch "Tag(...)"`, pliki `Public/…/Tags/`, krok 2f w `build.ps1` jeśli bez tagów nie ma sensu, reguła w `check_mod.py`). Stare `AT_Mastery_II/III` zastępuje nowe Mistrzostwo (możesz zachować nazwy `AT_Mastery_II/III` i dodać `AT_Mastery_I`).
- Salwa (jeszcze bez przebudowy z zad. 3): pełny Atut (`AT_MOC_EV` zamiast `AT_MOC_HALF_EV`), warianty Krwawa mgła i Zgnilizna zostają na razie.
- Lua: odwołania do usuniętych nazw (np. `DebuffRoll.LACERATING_II_PASSIVES` / `LACERATING_III_PASSIVE` → usuń promocję i przedłużenie rang Rozdania; `UmbralStep.lua` lista spelli; `TurnCounter.lua` Przetasowanie III czyta rangę z `AT_Sleight_III` albo Mistrzostwa III; `QoL_ProgressionSync`, `Watch`). Rejestr: wpisy rang, `ranga`/`zastepuje`. Statusy kosztów z makr list (lista się skróci sama).
- Mignięcie na razie: tylko 1 spell bez rang (zachowanie wielu użyć robi zad. 4).
- Testy: odwołania do rang w `Tests/Cases/*.lua` (ok. 250), `S.BAL.PANEL` pod nowy układ, nowe static: `AddSpells` na 1/2/5/8, Mistrzostwo I/II/III (poziomy, `PassivesRemoved`, `UnlockSpell`).
- VERIFY do gry: wygląd zdjęcia widocznego Mistrzostwa przy awansie na 7 i 11.

## Zadanie 2: debuffy, kubek, Detonator, Bis
- Usuń z klasy **Spowolnienie** (`SLOWED`) i **Odsłonięcie** (`EXPOSED`): statusy, warianty Rozdania `AT_Lacerating_Slow` / `_Expose`, pakiety `AT_DREQ_*`, rodziny w rejestrze, priorytety Rozszczepionego, `FREE_REFRESH`, testy. Rozdanie = 4 warianty: Krwawienie, Trucizna, Podpalenie, Zguba. (Salwa ma te statusy w zestawach: zad. 3 przebuduje Salwę; tu zostaw Salwie tylko DoT-y z jej par, np. Krwawa mgła = Krwawienie, Zgnilizna = Trucizna, żeby nic nie wskazywało na usunięte statusy.)
- **DoT-y poziomy I–V** (Krwawienie, Trucizna, Podpalenie): tik 1k4 / 2k4 / 3k4 / 4k4 / 5k4 (typy jak dziś: Slashing, Poison, Fire). Wyższy poziom przy nałożeniu zdejmuje niższe. **Zguba I–II**: −1k4 / −1k6 do ataku i rzutów obronnych (jak dziś).
- **Kubek (Lua, `DebuffRoll`)**, po udanym rzucie k20 (rzut jak dziś: Rozdanie 2×k20 wyższy, sukces od 7):
  - brak debuffu tej rodziny: nałóż poziom I na **1 turę** (z Bis: 2);
  - jest debuff: dodaj **+1 turę** (z Bis: +2) do pozostałych tur;
  - gdy wynik ≥ 4 tury i poziom < maksimum: **poziom +1 i czas = 2 tury**; na maksimum (DoT V, Zguba II) czas maks. 4 tury;
  - czas nakładaj jawnie (`Osi.ApplyStatus` z czasem w sekundach, jak dziś), odczyt pozostałych tur jak w `Detonator.lua` (Osi.GetStatusTurns / Ext.Entity, mniejsza wartość przy rozbieżności). Nie polegaj na `StackType Additive`.
- **Bis** (`AT_LongShow`, `Mechanics/LongShow.lua`): zamiast „3 tury zamiast 2” = jedno nałożenie więcej (+2 tury zamiast +1, pierwsze nałożenie 2 tury). Zmień opis EN/PL Bis.
- **„Mój debuff” bez źródła**: `hasMine`/`HasAnyMine` = sam `HasStatus` statusu `AT_` z rejestru, bez `U.StatusSource` (dotyczy kubka, Mocy, Asa w rękawie, Publiczności, Detonatora). Komentarze i testy dopasuj.
- **Detonator**: tiki pozostałych tur według poziomu DoT-u (kości 1–5 × k4), cios 2k10 za każdą rodzinę jak dziś (Zguba też liczy się jako 1). `M.DOTS` i statusy `AT_DETO_TICK_*` (może trzeba więcej kości niż `TICK_MAX = 8`: 4 tury × 5 = 20).
- Testy state: kubek (1 tura, +1, skok przy 4 na 2 tury, maksimum V/II, Bis +2), Detonator z poziomami, brak sprawdzania źródła. `!at_droll` dalej działa.

## Dodatek do Zadania 2 (decyzja autora po Zadaniu 1)
- Rozszczepiony `AT_Split` (lista `AddSpells` i `AT_Split_Track`) z poz. 5 na **poz. 4**; na 5 tylko Mistrzostwo I (jedna ramka „Akcje”). Usuń wyjątek R7 dla `AT_Mastery_*` w `check_mod.py`, jeśli przestaje być potrzebny. Testy `S.BAL.PANEL` i inne z poziomem Rozszczepionego.

## Zadanie 3: Salwa
- 3 warianty kontenera `AT_Volley` = 3 pary DoT-ów: Krwawienie+Trucizna, Trucizna+Podpalenie, Krwawienie+Podpalenie (nazwy i ikony: dwa istniejące warianty zachowaj, trzeci nowy; ikona może tymczasowo powtórzyć istniejącą, zapisz to w raporcie).
- Każdy cel w obszarze (3 m, jak dziś) dostaje **2–3 strzały** (losowo w Lua, 50/50), każda: **1k4 obrażeń bez premii** i osobny rzut **k20 od 10 (55%, bez ułatwienia)** na **jeden losowy DoT z pary**; udany rzut = kubek z zad. 2. Pełny Atut raz na cel (jak dziś).
- Technika: obrażenia dodatkowych strzał przez statusy z `OnApplyFunctors DealDamage` nakładane z Lua (wzorzec: `AT_MOC_DMG`, `AT_DETO_D10_*`), pierwsza strzała może zostać w danych spella. Wizualnie wystarczy obecna animacja; opcjonalnie efekt trafienia na każdą strzałę. Tooltip i opis EN/PL: „2–3 strzały po 1k4, każda może nałożyć jeden z DoT-ów”.
- Testy static (warianty, koszt) i state (liczba strzał 2–3, rzuty, kubek).

## Zadanie 4: Mignięcie i ukryte statusy kosztów
- Mignięcie (jeden spell `AT_UmbralStep`, poz. 2): 1. użycie w turze za akcję bonusową, **każde następne za 2 triki** (bez akcji bonusowej), bez limitu poza trikami (wariant b). Mechanizm jak dziś: status po użyciu z `UnlockSpellVariant(SpellId('AT_UmbralStep'),ModifyUseCosts(Replace,BonusActionPoint,0,0,BonusActionPoint),ModifyUseCosts(Add,AT_Tricks,2,0),…)`; zniżka w cieniu (`AT_IN_SHADOW`, statusy `AT_STEP_SHADOW_*`) zachowaj tak, jak działa dziś dla 2. użycia. Usuń blokadę `RequirementConditions` po użyciu. `UmbralStep.lua`, opis EN/PL.
- `DisablePortraitIndicator` w `StatusPropertyFlags` statusów: `AT_QUICK_COST_*`, `AT_QUICK_SHADOW_*`, `AT_QUICK_BOW_*`, `AT_STEP_USED_*`, `AT_STEP_SHADOW_*`. Mechanika Szybkich sztuczek bez zmian.
- Testy static (flagi, koszt wariantu) i state (kolejne użycia).

## Na końcu (główna sesja)
Przegląd diffów, check_mod, testy offline, symulacja `sim_klasa_v1*`, build, lista do testu w grze, commit i push.
