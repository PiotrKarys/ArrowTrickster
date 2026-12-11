# Testy w grze, runda 2 (2026-12-11, po poprawkach z rundy 1)

Kontynuacja `docs/plan/testy_sonnet_2026-12-11.md` (zasady, komendy mostu, format wyników: tam). Wyniki rundy 1: `docs/plan/wyniki_testow_2026-12-11.md`. Wyniki tej rundy dopisuj do tego samego pliku w nowej sekcji „Runda 2”.

## Stan buildu
- `git log --oneline -1` = `d7c3a3d` albo nowszy; pak w `%LocalAppData%\Larian Studios\Baldur's Gate 3\Mods` zbudowany po nim (data pliku `ArrowTrickster.pak`).
- Zasady bez zmian: nie zmieniasz kodu ani danych, nie commitujesz, nie budujesz; komendy z manekinami tylko z `--safe` po „safe” autora; przez most nigdy `at_bridge on/off` ani dowolny kod Lua; autorowi jedno polecenie naraz.

## Co zmieniło się od rundy 1 (wszystko w paku)
| Zmiana | Commit | Test |
|---|---|---|
| Wyparowanie: w danych tylko koniec walki; atak lub szkodliwy czar zdejmuje status w Lua (`Vanish.Breaks`, log „vanish: niewidzialnosc zdjeta po …”) | e5fa318 | R2.3 |
| Teleportujący strzał na wroga zdejmuje Wyparowanie (log „…po Teleportujacym strzale na wroga”) | d7c3a3d | R2.3 |
| `at_obs` odporny na błąd odczytu zmiennych moda, traceback w logu | 7aaa387 | R2.1 |
| Testy: Kurtyna (Properties jako tablica), uchwyty loca Teleportu, `ST.TELE.MODES` i `at_tele dc` z rzutem jako tablicą | 9e88a19, aae6571 | R2.1, R2.4 |
| `live_suite.py` zapisuje raport częściowy po każdym poziomie | aae6571 | R2.2 |
| Opisy: Rozdanie „z wysoką szansą”, Teleport bez wzoru ST, Prestiż „za plecy celu”, Rytm „Pierwsza zdolność w turze zaczyna Rytm” | 22a1dc2, d7c3a3d | R2.6 |

## Kolejność
- **R2.1** `at_obs` (oczekiwane: `AT_Obs.json`, bez błędu; podaj rasę, ruch maks., ostrzeżenia) i `at_test static` (oczekiwane FAIL 0). Bez manekinów.
- **R2.2** Po „safe”: `python -I tools/live_suite.py --safe` **w tle, bez własnego limitu czasu** (10–25 min). Cel: rozstrzygnąć FAIL-e „flaky” z rundy 1 (L1.TEMPO.ATTACK/AFTER_ATTACK, L4.PIERCE.HIT_ALL, C2.SPLIT_MOC.HOPS, L6.SHOCK.FALLBACK, C.QUICK_X/C.SWEEP.AT_Teleporting) i odczytać brakujące pomiary L6.OVATION, L7.DOT_GROUPS, L7.VANISH (w tym `.HARMLESS`: status ma ZOSTAĆ po Przetasowaniu). FAIL powtarzalny w dwóch przebiegach = błąd do zgłoszenia; jednorazowy = flaky z dowodem.
- **R2.3 Wyparowanie (3.10)** z manekinem atakującym (`at_force` / jak w rundzie 1):
  1. reakcja po trafieniu: teleport ~3 m i `AT_VANISHED` trwa (sprawdź `at_snap` po ~2 s i na początku tury postaci);
  2. Przetasowanie: status zostaje;
  3. ruch postacią: status zostaje;
  4. strzał skillem: pierwszy z ułatwieniem (dziennik walki), status znika;
  5. osobna próba: bez ataku status znika po 2 turach;
  6. osobna próba: Teleportujący strzał na wroga zdejmuje status, na sojusznika nie.
- **R2.4 Teleport P1 z wymuszonym ST:** `at_tele dc 1` (wróg zawsze zdaje: zostaje na miejscu, Triki i użycie przepadają), `at_tele dc 99` (zawsze oblewa: przeniesiony), na koniec `at_tele dc reset`. Jeśli `dc` dalej nie działa: zapisz komunikat i pomiń.
- **R2.5 Teleport P5 i P6:** P5 — autor stawia wroga w ogniu / przy krawędzi; `at_tele spot`, potem rzut w punkt w ogniu i w przepaść (oczekiwane: lądowanie przesunięte na bezpieczny punkt albo odmowa, wg checklisty sekcja T). P6 — oprawa (efekt i dźwięk) i `OncePerCombat` w walce (drugie użycie szare).
- **R2.6 Opisy:** autor najeżdża na Rozdanie, Teleportujący strzał, Prestiż, Rytm (pasywka) i Wyparowanie; zgłasza tylko błędy.
- **R2.7 (tylko jeśli autor ma save z wrogiem trzymającym broń):** 3.5 Porażenie (wytrącenie broni) i 3.9 atak okazyjny z bronią wręcz w dłoni. Bez takiego save'a: „NIE DA SIĘ”, bez naciskania.
- **R2.8 Koniec:** `at_spawn clear`, `at_force off`, `at_watch off`, `at_clog off`, `at_tele mode a`, `at_tele dc reset`; tabela wyników rundy 2 i lista „do poprawki” dla głównej sesji.
