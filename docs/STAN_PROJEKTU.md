# Stan projektu Arrow Trickster — budowa od zera

Stan źródeł: 2026-12-10, gałąź `port/p4-p11` (z `main`, tag `v2.1-dziala`).
Dokument należy aktualizować po każdej większej zmianie projektu.

## Stan bieżący

Arrow Trickster 1–20 jest zaimplementowany; repozytorium zawiera testy offline i testy do uruchomienia w grze, a część mechanik była już sprawdzana w BG3. Bieżący etap to playtest i zbiorcza weryfikacja zmian przed kolejnym wydaniem.

Stan buildu: sekcja „Build i wydanie” niżej.

### Wizja i progresja

- Klasa 1–20 bez podklas i bez czarowania; główny filar to częste używanie skilli i odnawianie zasobu Tricks. Debuffy są dodatkiem.
- Obowiązuje progresja v6. Rangi mają wyłącznie Mistrzostwo trików oraz powiązane z nim skille Gwóźdź programu i Przetasowanie; pozostałe skille nie mają rang.
- Aktualny [koncept v6](../Arrow_Trickster_koncept_v6.md) wskazuje kolejno: potwierdzić obrażenia broni i efekty statusowych strzałów/skoków Serii w grze, sprawdzić ekonomię Tricks i Tempo, a następnie wrócić do balansu.
- Zmiany 2026-12-10 (bez zmian w grze poza P4 i martwym celem Serii): P4 (skok Serii na cel zabity w trakcie łańcucha bez obrażeń i Atutu), P6 (czyszczenie po walce: Szybkie sztuczki, Wyparowanie), P7A (bez wpisu k20 w dzienniku walki), P8 (`gen_progression_lua.py --check` w `check_mod`), centralizacja liczb w `tools/balans.json` (`Public/**` bajt w bajt jak przed). Szczegóły: [`decyzje_i_zmiany.md`](../decyzje_i_zmiany.md).
- [Raport balansu v6](./BALANS_v6.md) nie obejmuje jeszcze wdrożonych 6 grudnia formuł obrażeń głównej broni i obrażeń sztyletu Prestiżu. Procentów z raportu nie należy traktować jako przeliczenia bieżącego kodu; aktualizację modelu należy wykonać po weryfikacji obrażeń w grze.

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

| Poziom | Gdzie | Uruchomienie | Oczekiwany wynik (2026-12-10, poz. 20) |
|---|---|---|---|
| `static` | offline (atrapa BG3SE) i w grze | `python -P tools/offline/run_tests.py static`; w grze `!at_test static` | PASS 1324, FAIL 0, SKIP 2 |
| `state` | offline i w grze | `python -P tools/offline/run_tests.py state`; w grze `!at_test state` (przez most z `--safe`) | PASS 1249, FAIL 0, SKIP 3 |
| scenariusze tur | offline | `python -P tools/offline/run_scenarios.py` (6 scenariuszy: Szybkie sztuczki, Prestiż, Wielki finał z bisem, Tempo, podsumowanie tury, powtórka i dopłaty) | 6 PASS |
| `live`, `combo` | tylko w grze, z manekinami | `!at_test live` / `combo` (przez most z `--safe`, po potwierdzeniu autora) | brak aktualnego przebiegu |

- Przypadki: `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/Tests/Cases/<Mechanika>.lua`; oczekiwane liczby z `R.balance`, nie na sztywno.
- `--save plik.json` zapisuje wynik, `--baseline plik.json` zgłasza nowe FAIL względem niego. Liczby PASS rosną przy nowych przypadkach; wymagane jest FAIL 0.
- Bramka danych: `python -I tools/check_mod.py` = PASS (woła też `gen_registry --check` i `gen_progression_lua --check`).

## Build i wydanie

- [`BuildInfo.lua`](../Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/Core/BuildInfo.lua) wskazuje ostatni build deweloperski: 2026-12-06 22:29:22, `release = false`, wewnętrzna wersja 2.0.0.0.
- Ostatni pak wydaniowy to v2.1 z 2026-12-05. Nie ma potwierdzenia, że zawiera zmiany źródeł z 6–7 grudnia.
- Ostatni udokumentowany test w grze odbył się 2026-12-05 na buildzie 16:41. Testy oraz build istnieją, ale ich wyników nie przenosimy na późniejsze zmiany bez nowej weryfikacji.

## Do zrobienia

1. Zbudować i sprawdzić aktualny stan źródeł po zmianach z 6–10 grudnia; osobno potwierdzić obrażenia i typ obrażeń z broni dla Rozdania, Gwoździa programu, pierwszego celu Serii, Przebicia, pierwszej strzały Deszczu sztuczek i ciosu Prestiżu.
2. W grze sprawdzić statusowe strzały Deszczu sztuczek oraz skoki Serii, które nadal używają stałych formuł obrażeń; także Serię z martwym celem (skok pomija trupa, skok na cel zabity w trakcie łańcucha bez obrażeń i Atutu).
3. Sprawdzić ekonomię Tricks i Tempo po poprawkach; w szczególności aktualną zmianę cooldownu Przetasowania oraz działanie odzysku Tempa w sytuacji ataku okazyjnego poza własną turą.
4. W świeżym buildzie potwierdzić zmianę cooldownu Przetasowania na raz na turę; źródłowe dane i lokalizacja zostały już zmienione, ale nie ma potwierdzenia testu po ostatnim commicie.
5. Ponownie ocenić historyczne uwagi z testów 2026-12-05 dotyczące pełnego przebiegu Deszczu sztuczek i Asa w rękawie przy zabójstwie. Nie są potwierdzone jako aktualne błędy.
6. Po weryfikacji obrażeń w grze zaktualizować `tools/balance_v6.py` i `docs/BALANS_v6.md`, by czytały wartości z `tools/balans.json`; dopiero potem zamknąć porównanie balansu i przenieść stary raport do archiwum.
7. Przed następnym testem w grze przejść [checklistę](./CHECKLISTA_TESTU_GRA.md) (zaktualizowana 2026-12-10).

Testy wymagające manekinów lub trybów `live`/`combo` uruchamiać wyłącznie na bezpiecznym save’ie testowym i po potwierdzeniu autora.

Materiały historyczne i nieaktualne szkice są zachowane w [archiwum dokumentacji](./archiwum/README.md); nie traktować ich jako bieżących wymagań.
