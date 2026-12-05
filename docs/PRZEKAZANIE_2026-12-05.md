# Przekazanie sesji 2026-12-05 (dla nowego czatu)

Stan: kod gotowy, **nie zbudowany** (ostatni build w grze: 2026-12-05 14:58). `check_mod` PASS, offline static 1287/0, state 1212/0.
Szczegóły: koniec `decyzje_i_zmiany.md` (wpisy 2026-12-05).

## Zrobione w tej sesji (już w grze, potwierdzone przez autora)
- Prestiż: teleport z Lua 1,0 m od celu + `AT_DETO_NOAOO` (bez ataku okazyjnego na czas ciosu). Działa w normalnej walce (mod, nie test).
- Kubek debuffów: próg skoku 5 tur.
- Ślad `deto-trace` w konsoli (domyślnie włączony; wyłączyć przed wydaniem: `M.TRACE` w `Mechanics/Detonator.lua`).

## Czeka na build i test w grze
1. `Mechanics/Audience.lua`: Publiczność liczy debuff nałożony i niezdjęty przed śmiercią (`M.HeldAtDeath`). Sprawdzić `live L5`.
2. Testy: manekiny zamrożone (`C.DUMMY_FREEZE` w `Core/Constants.lua`, `Tests/TestRunner.lua` `Ctx:Dummies`), `C.QUICK_X` czeka na licznik do 3 s (`Tests/Cases/Combo.lua`), Przebicie ±1,0 m (`Tests/Cases/Live.lua`), bez `C.DETO_STRIKE.D1500` (`Tests/Cases/SweepCases.lua`).

## Kolejność
1. Autor wyłącza grę -> `python -I tools/gen_registry.py`, `python -I tools/check_mod.py`, testy offline, `powershell -File build.ps1`.
2. Autor włącza grę, `!at_bridge on`. `at_test static`.
3. `state`, `live`, `combo` **tylko z `--safe` i dopiero, gdy autor napisze w tym czacie, że stoi bezpiecznie na save'ie testowym.** Pełne `live` i `combo` za jednym razem (zastój powinien zniknąć); przy FAIL: log `AT_ScriptLog.txt` z okna przebiegu, filtr po id: `at_test live <fragment id>`.
4. Wpis wyników w `decyzje_i_zmiany.md`, raport autorowi.

## Otwarte decyzje autora (nie implementować bez odpowiedzi)
- Czy atak okazyjny postaci w turze wroga ma dawać +1 Trick z Tempa jak zwykły atak (teraz daje)?

## Do sprawdzenia
- As w rękawie przy strzale zabijającym: śmierć czyści statusy bez `StatusRemoved` (jak przy Publiczności). Najpierw test (live), poprawka tylko po potwierdzeniu.
- Commit: tylko na polecenie autora.
