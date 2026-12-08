# Testy offline: scenariusze brzegowe v1.0

Skrypt: `tools/offline/sim_klasa_v1_brzegowe.lua` (atrapa BG3SE, bez gry). Uruchomienie:

```
python -P tools/offline/run_tests.py --level 20 --exec tools/offline/sim_klasa_v1_brzegowe.lua
```

Wynik (2026-12-03): **76 PASS, 0 FAIL**. `run_tests.py static`: PASS 1483 / FAIL 0. `state`: PASS 1171 / FAIL 1 (`ST.DUMMY.SPAWN`, atrapa nie ma `Osi.CreateAt`; ten sam wynik bez mojego pliku, bo nic w modzie nie zmieniałem). `check_mod.py`: PASS.
Mechaniki (`Mechanics/*.lua`) bez zmian. Atrapa sprawdza logikę Lua i kolejność zdarzeń, nie zachowanie silnika, więc VERIFY z audytu sekcji 3 dalej wymagają gry.

## Pokrycie (audyt sekcje 3–4)

| Audyt | Scenariusze |
|---|---|
| 3.14 Tempo R6 | normalnie +1 / +3 / +2; `TurnStarted` przed `EnteredCombat` (walka otwarta własnym atakiem) i dołączenie do cudzej walki: tura 2 = +3 (po 0 Trickach), +2 (po 1); spóźniony `EnteredCombat` po `TurnEnded`; nowy guid walki = znów +1; atak kasuje (+0) i zdejmuje znacznik; Strażnik mroku kasuje jedną turę; limit puli; podwójny `TurnStarted` (E11) |
| 3.12 Detonator | 2 rodziny DoT = nie gotowy; I+II tej samej rodziny liczy się raz; DoT cudzego źródła nie liczy się; zdjęcie DoT-a zdejmuje znacznik; zwrot za zabójstwo: 0 ms i 3000 ms tak, 3001 ms nie, inny cel nie, dwa `KilledBy` = jeden zwrot; cios w czysty cel; `PlanHit(9)` przycięty do `_7`; `PlanTicks` (0 tur, limit kości) |
| 3.9 / 4 Ukłon + Szybkie sztuczki | wyrocznia kosztu (Ukłon 0, Szybkie baza+N, Ukłon+Szybkie = sama dopłata N, 0 AP); tabela dopłat 1/2/4/8/8; Detonator nie zjada Ukłonu; skill zjada raz |
| 3.10 Kurtyna | limit 4×poziom = 80 vs 3×poziom = 60; start walki = 2×(Zr+Cha); raz na walkę; limit osiągnięty = `capped`; bez pasywki / poza walką bez Tarczy; poziom 3 (limit 12 = start) |
| 3.11 Publiczność | zabójstwo z moim debuffem, raz na rundę, nowa runda znów; czysty cel / cudzy debuff / nie-wróg / brak pasywki = 0; zapas 2 s po zdjęciu debuffa (1,5 s tak, 2,5 s nie); zabójstwo tikiem poza własną turą |
| 3.13 Wielki finał | dopłaty `0,0,0,1,4,8,8`; aktywacja po 2 użyciach liczona od aktywacji; status zdejmowany na końcu tury; aktywacja poza turą bez skutku; wyrocznia Ukłon + Szybkie(0) |
| 3.4 As w rękawie | czysty cel bez zwrotu; cel z moim debuffem +1; bez `AT_Moc`; źródło spoza AT; cudzy debuff |

## Wnioski i niespójności (nie błędy mechanik, nic nie naprawiano)

1. **Wielki finał, tabela dopłat.** Zlecenie mówiło o `0/0/0/1/2/4/8`; kod i decyzja A2 to `0,0,0,1,4,8,8` (`Mechanics/TurnCounter.lua:185-199`, `FINALE_COSTS = {1, 4, 8}`), zgodnie z `docs/AUDYT_DO_ZROBIENIA.md` (VERIFY 13: „potem 1/4/8”). Test pilnuje wersji z kodu. Niespójne są tylko teksty: log w `Mechanics/GrandFinale.lua:36` mówi „potem 1/2/4/8”, a komentarz w `Mechanics/QuickTricks.lua:2` pisze „Wielki final: 0/0/0/1/4/8” (bez końcowej 8). Jeśli autor chce 1/2/4/8 po finale, to zmiana w `TurnCounter.lua`, nie testach.
2. **As w rękawie bez limitu w Lua.** `Mechanics/Ace.lua:53-67` zwraca Tricka przy każdym `AT_ACE_EV` z moim debuffem; ograniczenie „raz” siedzi tylko w danych (znacznik `AT_ACE_MARK` zdejmowany po trafieniu). Dwa zdarzenia pod rząd = +2 (test to utrwala). Jeśli w grze `AT_ACE_EV` odpali dwa razy (np. odbicie Rozszczepionego), zwrot się podwoi: do sprawdzenia w grze przy VERIFY 4.
3. **Publiczność: kill tikiem.** `Mechanics/Audience.lua:60-82` wypłaca także za zabójstwo poza własną turą (np. tik Krwawej rany), raz na rundę. To znana uwaga „DO AUDYTU” z nagłówka pliku (opis autora: „raz na turę”); test pokazuje, że obecnie działa tak, jak zapisano w komentarzu.
4. **`TC.QuickCost(uses)`** to dopłata *następnego* użycia po `uses` użyciach (0 → 1, 1 → 2, 2 → 4, 3 → 8); łatwo się pomylić przy pisaniu testów (pierwszy szkic mojego testu to zrobił).

Nie wykryto błędu w `Tempo` (R6), `Detonator`, `Shield`/Kurtyna, `Audience`, `GrandFinale` ani `Ace`.
