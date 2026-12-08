# Stan projektu Arrow Trickster — skondensowany (docs/opencode/00_STAN.md)

Źródła: `docs/STAN_PROJEKTU.md`, `docs/HANDOFF_2026-12-03.md`, `docs/PRZEKAZANIE_2026-12-05.md`, `docs/opencode/` (ten plik).

## Fazę projektu
**Klasa 1–20 napisana w całości, przechodzi walidację offline.** Czeka na audyt z autorem i test w grze. Ostatni zakończony build: v1.0 (2026-12-02). Aktualne zmiany z sesji 2026-12-05 są **niezbudowane** (czekają na `build.ps1` i test w grze).

## Co jest gotowe
- Dane: klasa na szkielecie łotra, zasób `AT_Tricks`, progresja 1–20 + multiclass, ekwipunek, biegłości, listy spelli L3/L10/L20, LevelMapy, loca EN/PL (256 uchwytów), efekty DA (Przebijający, Strzał teleportujący).
- Staty: tylko `tools/stats_src/*.txt`, listy SpellId makrami z rejestru (`ACE`, `ACE_ALL`, `QUICK`, `QUICK_T1/T2`, `TRICKS`, `DMG`).
- Lua: 26 plików mechanik, każda z `-- OWNS:` i wykrywaczem w `check_mod.py`. Nowe: `Power.lua` (Moc), `Ace.lua`, `Teleporting.lua`, `Bow.lua` (Ukłon), `Audience.lua` (Publiczność). Przeniesione ze zmian v4: licznik tury, Tempo, Tarcza, Splitting, Detonator, Strażnik, `at_sync` (suchy przebieg).
- Testy: `Tests/Cases/Class.lua` (static), `Tests/Cases/Mechanics.lua` (state), `Tests/Cases/Live.lua`, `Tests/Cases/Combo.lua`, `Tests/Cases/Watch.lua` + przeniesione ze starej klasy (v4).
- Offline: static 750/0 (v1.0), potem 1434 PASS (HANDOFF 12-03), potem 1287/0 (PRZEKAZANIE 12-05). State 487/1 → 1212/0.

## Co czeka na build i test w grze (2026-12-05, niezbudowane)
1. `Mechanics/Audience.lua`: Publiczność liczy debuff nałożony przed śmiercią (`M.HeldAtDeath`). Sprawdzić `live L5`.
2. Manekiny zamrożone (`C.DUMMY_FREEZE`), `C.QUICK_X` (licznik do 3 s), Przebicie ±1,0 m, bez `C.DETO_STRIKE.D1500`.
3. `build.ps1` → `check_mod` PASS → testy offline → instalacja przy wyłączonej grze → `!at_bridge on` → `at_test static`.
4. `at_test state`, `live`, `combo` **tylko z `--safe` i po zgody autora** (bezpieczny save testowy).
5. Wpis wyników w `decyzje_i_zmiany.md`, raport autorowi.

## Otwarte decyzje autora (nie implementować bez odpowiedzi)
- Czy atak okazyjny w turze wroga ma dawać +1 Trick z Tempa jak zwykły atak (teraz daje)?

## Znane ograniczenia
- Testy live/combo nieuruchomione w grze (most z manekinami tylko po zgodzie autora).
- Próba R5 kontenera (bez `IsAttack`) nie przetestowana w grze (VERIFY).

## Następny etap (kolejność)
1. Audyt z autorem (`docs/AUDYT_DO_ZROBIENIA.md`, pkt A1–A15).
2. Test w grze wg pkt 5 audytu.
3. Commit (na polecenie autora).
4. P6: tooltipy, ikony, model balansu. Testy live/combo przez most po zgody autora.
