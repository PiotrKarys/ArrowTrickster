# Stan projektu Arrow Trickster — budowa od zera

Stan źródeł: 2026-12-11, gałąź `update/nowe-doty` (wcześniej `port/p4-p11`) (z `main`, tag `v2.1-dziala`).
Dokument należy aktualizować po każdej większej zmianie projektu.

## Stan bieżący

Arrow Trickster 1–20 jest zaimplementowany; repozytorium zawiera testy offline i testy do uruchomienia w grze, a część mechanik była już sprawdzana w BG3. Bieżący etap to playtest i zbiorcza weryfikacja zmian przed kolejnym wydaniem.

Stan buildu: sekcja „Build i wydanie” niżej.

### Wizja i progresja

- Klasa 1–20 bez podklas i bez czarowania; główny filar to częste używanie skilli i odnawianie zasobu Tricks. Debuffy są dodatkiem.
- Obowiązuje progresja v6. Rangi mają wyłącznie Mistrzostwo trików oraz powiązane z nim skille Gwóźdź programu i Przetasowanie; pozostałe skille nie mają rang.
- Aktualny [koncept v6](../Arrow_Trickster_koncept_v6.md) wskazuje kolejno: potwierdzić obrażenia broni i efekty statusowych strzałów/skoków Serii w grze, sprawdzić ekonomię Tricks i Tempo, a następnie wrócić do balansu.
- Zmiany 2026-12-10:
  - P4: skok Serii na cel zabity w trakcie łańcucha, bez obrażeń i Atutu;
  - P6: czyszczenie po walce (Szybkie sztuczki, Wyparowanie);
  - P7A: bez wpisu k20 w dzienniku walki;
  - P8: `gen_progression_lua.py --check` w `check_mod`;
  - centralizacja liczb w `tools/balans.json`;
  - Prestiż: raz na turę, zwrot za zabójstwo raz na rundę, teleport za plecy celu względem kierunku, w który patrzy cel, ok. 2 m (2026-12-10, po teście);
  - Wielki finał: bis (darmowy Prestiż);
  - podsumowanie tury w dzienniku walki (build testowy);
  - scenariusze tur offline;
  - 2026-12-11: decyzje D1–D9 wariant A zatwierdzone; poz. 6: vanillowa `FastHands` (Szybkie dłonie, druga akcja dodatkowa; wyjątek `VANILLA_PASSIVES_OK` w `check_mod`); zapasowy rzut Porażenia w Lua `Mechanics/ShockFallback.lua` (domyślnie wyłączony, `!at_shock fallback on|off|status`).
  Szczegóły: [`decyzje_i_zmiany.md`](../decyzje_i_zmiany.md).
- Model balansu: [`BALANS_v7.md`](./BALANS_v7.md) liczony na kodzie moda (`tools/balance_v7.py`); wartości bezwzględne do potwierdzenia po teście obrażeń w grze. Stary raport v6 w archiwum.

## Implementacja i technologia

- Klasa i progresja 1–20 są zaimplementowane. [Dokument progresji](./projekt_progresji.md) zawiera tylko obowiązującą wersję 6; wcześniejsze warianty są w historii Git i w [pełnym dzienniku](./archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md).
- Projekt używa danych BG3 i BG3SE (Lua). Staty źródłowe edytuje się wyłącznie w [`tools/stats_src/`](../tools/stats_src/); lokalizacja jest w `Mods/`, a staty wygenerowane w `Public/`.
- [`tools/at_registry.json`](../tools/at_registry.json) jest rejestrem spelli, pasywek, statusów i list. [`tools/balans.json`](../tools/balans.json) jest jedynym źródłem liczb rozgrywki (instrukcja: [`tools/BALANS_README.md`](../tools/BALANS_README.md)). [`tools/gen_registry.py`](../tools/gen_registry.py) generuje staty, rejestr Lua i liczby w lsx i loca, a `tools/gen_progression_lua.py` dane progresji dla Lua; plików wygenerowanych nie edytuje się ręcznie (tabela: [`zasady/00_ZASADY_I_PULAPKI.md`](./zasady/00_ZASADY_I_PULAPKI.md)).
- [`tools/check_mod.py`](../tools/check_mod.py) jest bramką walidacji, uruchamianą również przez [`build.ps1`](../build.ps1). Build wydaniowy usuwa testy i most diagnostyczny.
- Logika mechanik działa w Lua po stronie serwera BG3SE; stan moda jest przechowywany w `AT_State`. Synchronizacja save’a nie działa automatycznie, a `at_sync` jest suchym przebiegiem.
- Wymagane są BG3SE (wymagana wersja 33) oraz zależności danych gry GustavDev/GustavX. Poziomy 13–20 wymagają moda UnlockLevelCurve.
- Zasady architektury i pułapki silnika: [`docs/zasady/00_ZASADY_I_PULAPKI.md`](./zasady/00_ZASADY_I_PULAPKI.md); odrzucone pomysły, otwarte pytania i VERIFY: [`docs/zasady/01_ODRZUCONE_I_OTWARTE.md`](./zasady/01_ODRZUCONE_I_OTWARTE.md).

## Testy

Opis zbiorczy, bez katalogu przypadków (ustalenie autora).

| Poziom | Gdzie | Uruchomienie | Oczekiwany wynik (2026-12-11, poz. 20) |
|---|---|---|---|
| `static` | offline (atrapa BG3SE) i w grze | `python -P tools/offline/run_tests.py static`; w grze `!at_test static` | PASS 1707, FAIL 0, SKIP 2 (poz. 20; w tym 49 S.TELE.*) |
| `state` | offline i w grze | `python -P tools/offline/run_tests.py state`; w grze `!at_test state` (przez most z `--safe`) | PASS 1345, FAIL 0, SKIP 4 (poz. 20; w tym 4 ST.TELE.*; 5 ST.OBS.*/ST.L6.REGISTERED; w tym 14 sprawdzeń `ST.SHOCKFB` wersji zapasowej rzutu Porażenia) |
| scenariusze tur | offline | `python -P tools/offline/run_scenarios.py` (14 scenariuszy, w tym koszty wariantów Porażenia: Szybkie sztuczki, Prestiż, Wielki finał z bisem, Tempo, podsumowanie tury, powtórka i dopłaty, regresja zwrotu raz na rundę + 2 starsze symulacje `sim_*.lua`; `--baseline` porównuje z `scenariusze/wzorce.json`) | 14 PASS (w tym `sim_*`), 0 różnic; fuzz `--n 400 --seed 1`: 0 FAIL |
| losowe tury | offline | `python -P tools/offline/run_fuzz.py --n 2000 --seed 1`; `--mutants` | 0 FAIL; mutanty 8/8 zabite (bis na celu niegotowym, koszt wariantu = koszt rodzica, Owacja przy Tempie, Prestiz liczy Okaleczenie) |
| `live`, `combo` | tylko w grze, z manekinami | `!at_test live` / `combo` (przez most z `--safe`, po potwierdzeniu autora); całość: `python -I tools/live_suite.py --safe` (raport `tmp/live/raport_*.md`) | brak aktualnego przebiegu; nowe przypadki `L6.*` z surowymi pomiarami silnika (`Tests/Cases/LiveEngine.lua`: ruch i H1, Ukłon przy 0 Trików, bis, Gwóźdź-zabójstwo, Porażenie, Korozja, Okaleczenie, Owacja, Kurtyna, FastHands, Teleport, As z `AT_TEST_MISS`) |
| zrzut stanu | tylko w grze, tylko odczyt | `!at_obs` / `python -I tools/live_suite.py` (bez `--safe`: obs + static) | `AT_Obs.json`, ostrzeżenia spójności |

- Przypadki: `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/Tests/Cases/<Mechanika>.lua`; oczekiwane liczby z `R.balance`, nie na sztywno.
- `--save plik.json` zapisuje wynik, `--baseline plik.json` zgłasza nowe FAIL względem niego. Liczby PASS rosną przy nowych przypadkach; wymagane jest FAIL 0.
- Bramka danych: `python -I tools/check_mod.py` = PASS (woła też `gen_registry --check` i `gen_progression_lua --check`). Reguła Ukłonu (10a, 2026-12-11): skill z `grupa_showmana`, kosztem w Trikach i bez `bez_uklonu` (Prestiż oraz Gwóźdź programu I–III mają flagę od 2026-12-11) musi być na liście TRICKS, a koszt > max `koszt_trikow` listy TRICKS = FAIL.
- Starsze symulacje `tools/offline/sim_klasa_v1.lua` (28 PASS) i `sim_klasa_v1_brzegowe.lua` (81 PASS) idą razem ze scenariuszami w `run_scenarios.py`. 5 dawnych FAIL-i to były przestarzałe oczekiwania (Zguba jako 4. rodzina Z4, Ukłon wygrywa z Szybkimi sztuczkami Z1, 1. strzała Salwy z broni); poprawione 2026-12-10.
- Dalsze sprawdzenia bez gry: [`docs/PLAN_USPRAWNIEN_OFFLINE.md`](./PLAN_USPRAWNIEN_OFFLINE.md).

## Build i wydanie

- Ostatni build testowy: 2026-12-10, zainstalowany w `Mods\`. Data buildu jest tylko w paku (`BuildInfo.build` w raportach testów i w `!at_bridge status`); w repo `build = "dev"`.
- Ostatni pak wydaniowy to v2.2 z 2026-12-11 (gałąź update/nowe-doty, `release\ArrowTrickster_v2.2.pak`, zainstalowany w `Mods\`): bez testów i mostu. Zawiera zmiany z 6–11 grudnia, w tym Wielki finał B, przegląd opisów 1A/2A, dziennik walki Teleportu i usunięte sprzątanie starych save'ów. Niezaliczone lub niesprawdzone w grze punkty z rund 1–2 (`docs/plan/wyniki_testow_2026-12-11.md`) autor sprawdza w trakcie gry.
- Ostatni udokumentowany test w grze odbył się 2026-12-05 na buildzie 16:41. Testy oraz build istnieją, ale ich wyników nie przenosimy na późniejsze zmiany bez nowej weryfikacji.

## Do zrobienia

1. Zbudować i sprawdzić aktualny stan źródeł po zmianach z 6–10 grudnia; osobno potwierdzić obrażenia i typ obrażeń z broni dla Rozdania, Gwoździa programu, pierwszego celu Serii, Przebicia, pierwszej strzały Deszczu sztuczek i ciosu Prestiżu.
2. W grze sprawdzić statusowe strzały Deszczu sztuczek oraz skoki Serii, które nadal używają stałych formuł obrażeń; także Serię z martwym celem (skok pomija trupa, skok na cel zabity w trakcie łańcucha bez obrażeń i Atutu).
3. Sprawdzić ekonomię Tricks i Tempo po poprawkach; w szczególności aktualną zmianę cooldownu Przetasowania oraz działanie odzysku Tempa w sytuacji ataku okazyjnego poza własną turą.
4. W świeżym buildzie potwierdzić zmianę cooldownu Przetasowania na raz na turę; źródłowe dane i lokalizacja zostały już zmienione, ale nie ma potwierdzenia testu po ostatnim commicie.
5. Ponownie ocenić historyczne uwagi z testów 2026-12-05 dotyczące pełnego przebiegu Deszczu sztuczek i Asa w rękawie przy zabójstwie. Nie są potwierdzone jako aktualne błędy.
6. W grze sprawdzić zmiany z 2026-12-10, punkty z [checklisty](./CHECKLISTA_TESTU_GRA.md):
   - Prestiż raz na turę i zwrot raz na rundę;
   - teleport za plecy względem kierunku celu, 2 m (czy ląduje za plecami i nie robi kroku przed ciosem; raport `tools/analyze_session.py`);
   - bis Wielkiego finału;
   - podsumowanie tury (czy podmieniony tekst widać w dzienniku);
   - brak śladu Prestiżu w wydaniu.
7. Usprawnienia offline U1–U3 wdrożone ([plan](./PLAN_USPRAWNIEN_OFFLINE.md)). Krótki fuzz jest bramką `build.ps1`; stare modele usunięte. Po pkt 1 przeliczyć `docs/BALANS_v7.md`.

Testy wymagające manekinów lub trybów `live`/`combo` uruchamiać wyłącznie na bezpiecznym save’ie testowym i po potwierdzeniu autora.

Materiały historyczne i nieaktualne szkice są zachowane w [archiwum dokumentacji](./archiwum/README.md); nie traktować ich jako bieżących wymagań.
