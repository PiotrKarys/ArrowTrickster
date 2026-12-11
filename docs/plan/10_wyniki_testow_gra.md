# 10 — Wyniki testów w grze (Arrow Trickster)

Sesja: 2026-12-08, agent testujący (bez zmian w repo). Log: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\AT_ScriptLog.txt`.

## Start

| co | wynik |
|---|---|
| `git status --short` | 4 zmienione pliki: `Core/BuildInfo.lua`, `Mechanics/Detonator.lua` (+119), `Tests/Cases/ExtraCases.lua` (+60), `README.md` — **niezacommitowane** |
| `git log --oneline -5` | `2b685d1 P4, P5, P6, P7A: martwy cel w Serii, rejestr Serii, czyszczenie po walce, wyłączony log k20` |
| `tools/bridge.py status` 13:35 | most **nie odpowiadał** (puls 129 341 s) → STOP |
| `tools/bridge.py status` 13:40 | OK, `build 2026-12-08 13:28:25`, `on: true`, `ticks: 57` |
| build w grze | `Core/BuildInfo.lua`: `build = "2026-12-08 13:28:25"`, `modVersion 2.0.0.0`, `seRequiredVersion 33`, `release false` — zgodny z pulsem mostu |

### Metodyka czytania logu
- Znacznik czasu `[ms]` = uptime silnika (nie zegar). Mapowanie: 13:40 ≈ `451561000`, 14:30 ≈ `454487000`, 14:38 ≈ `455038000`.
- `Core/Log.lua:37` — plik to bufor **8000 linii**, przy przepełnieniu ucina początek (`=== NOWA SESJA LUA ===` jako punkt odniesienia sesji). Offset bajtowy jest więc nietrwały.
- Ostatnia aktywność AT w logu: `[454486774] quick: uzycie 5 w turze, zaplacono doplate 8` (≈14:30). Po tym czasie w logu **nie ma żadnych zdarzeń mechanik** — oceny T6–T11 pochodzą wyłącznie od autora.

## Tabela wyników

| test | wynik | dowód (log / źródło) | uwagi |
|---|---|---|---|
| T0 start moda | **PASS** | po `=== NOWA SESJA LUA ===`: `[451504945] shield: subskrypcja ActionResources …`, `[451504953] bridge: petla start (LevelGameplayStarted)`; grep `error\|failed\|traceback` = 0; brak błędu `R.splitting` | brak błędów Lua przy ładowaniu |
| T1 P1 wczytanie w walce | **DZIAŁA (decyzja autora)** | znacznik działa: `[453871116] detonator: gotowy do detonacji 182c2b88… 3 debuffy (nalozony AT_POISONED_I)` | hooka po wczytaniu **nie widać w logu**: `checks: 0` w 3 próbach (patrz niżej) |
| T2 P1 czyszczenie pamięci | **NIE ZWERYFIKOWANE** | `[453434758] LeftCombat` bez linii `detonator: czyszczenie pamieci` | detonacja zabiła cel → `hits` czyszczone przy zabójstwie (`Detonator.lua:517`), pamięć pusta |
| T3 L4.DETO (live) | **DZIAŁA (autor)**, automat nieuruchomiony | pełna detonacja `[453407522]`: `debuffy 3 -> AT_DETO_D10_3 + Moc, tiki AT_DETO_TICK_BLEED_2/BURN_4/POISON_2, zdjete AT_BLEEDING_I,AT_BURNING_I,AT_POISONED_I`; `[453407672] zabojstwo ciosem -> +3 Tricki` | check-lista `at_test live` niewykonana |
| T4 P4 martwy cel w Serii | **BRAK PRZYPADKU (autor: działa)** | `!at_split` 14:30:09 → liczniki `"dead": 0`; zero linii `split: skok N na martwy cel …` w całym pliku | autor: „ani razu nie próbowało uderzyć w martwy cel" — łańcuch nie wybiera trupa |
| T5 P5 Seria bez zmian | **PASS** | `!at_split`: `progi need 1/3/5/5`; rejestr `splitting.koszty_skokow [0,1,2,2,0]`, `promien_skoku 9`; pobrania `[454487207] doplata 1/1, Tricki 4.0 -> 3.0`, `[452728687] doplata 3/3, 4.0 -> 1.0` | promień 9 potwierdzony w rejestrze/`R.splitting`, nie w logu |
| T6 Vanish | **DZIAŁA (autor)** | brak zdarzeń w logu po 14:30 (ostatnie `vanish:` z 12-06 `[320863846]`) | brak przebiegu potwierdzonego logiem |
| T7 Szybkie sztuczki | **DZIAŁA (autor)** | brak zdarzeń po 14:30; ostatnie `quick: uzycie 5 … doplate 8` `[454486774]`, wcześniej `[453434759] quick: czyszczenie po walce (LeftCombat), wpisow 1` | brak przebiegu potwierdzonego logiem |
| T8 Strażnik | **DZIAŁA (autor)** | brak zdarzeń po 14:30; ostatnie `sentinel[przechwycenie]: przechwycenie 2, koszt 4 (+2 z Lua)` z 12-06 `[248318244]` | gałąź ostrzeżenia „brak N Trickow na nadwyżke kosztu" nie wystąpiła w logu |
| T9 P7A Rozdanie | **DZIAŁA (autor)** | dane: `AT_DREQ_*` mają `DisableCombatlog`, „Odparte" = osobny `AT_DROLL_FAIL` (`tools/stats_src/Status_BOOST.txt:600-610`); grep `Trik udany\|Trik nieudany` w logu = 0 | ocena wizualna autora |
| T10 P2 Ostatni trik bez Tempo | **POMINIĘTY** | — | decyzja autora: „bez sensu sprawdzać" |
| T11 P3 dwie Salwy | **OK (autor)** | brak linii `volley:` po 14:30; ostatnie `[453869986-92] volley: … 2/3 strzaly` (≈14:23) | test obserwacyjny, autor: „jest ok" |

## Szczegóły

### T1 — dlaczego „niejasne" w logu, choć autor uznaje za działające

Próba 1 (zapis **poza** walką): `[452772691] LeftCombat` → `[452789624] NOWA SESJA LUA` → `!at_deto` 14:02:46: `"checks": 0`. Kod: `Detonator.lua:506` (`if combat ~= nil`) przy braku walki nic nie robi — zachowanie poprawne, precondition testu niespełniony.

Próba 2 (zapis **w walce**, cel `f42df25d` z 3 rodzinami): `[453396543] NOWA SESJA LUA` → **brak** linii `gotowy do detonacji … (wczytanie)`. Znacznik na celu istniał i został zdjęty dopiero ciosem: `[453407625] deto-trace … status- CEL: AT_DETONABLE`. W całej sesji `marked: 0` → znacznik `AT_DETONABLE` **przeżył zapis/wczytanie**. Wniosek: stan „3 rodziny bez znacznika" nie powstaje przez zapis/wczytanie, więc gałąź dodatnia poprawki P1 nie ma się kiedy odezwać.

Próba 3 (kontrolna): `[453732280] NOWA SESJA LUA` → `!at_deto` po 9,2 s: `"checks": 0`; `!at_snap` → `walka true`. **Fakt:** hook nie wykonał ani jednego `M.Refresh` mimo aktywnej walki. Uwaga: `U.InCombat` używa `Osi.IsInCombat`, a hook `Osi.CombatGetGuidFor` — `walka true` nie dowodzi poprawności hooka. Możliwe przyczyny: `CombatGetGuidFor` = nil w chwili +1,5 s albo `DB_Is_InCombat` bez wierszy. Bez logu wewnątrz hooka nie da się rozstrzygnąć.

### T2 — co trzeba, żeby domknąć
Detonacja na celu, który **przeżyje** (pamięć `hits` zostaje), potem koniec walki → oczekiwana linia `detonator: czyszczenie pamieci po walce (LeftCombat), wpisow 1`. Mechanizm czyszczenia działa (dowód z innej mechaniki: `[453434759] quick: czyszczenie po walce (LeftCombat), wpisow 1`).

## Błędy i ostrzeżenia z logu spoza testów

1. `[453421053] I [AT] spawn: usunieto 0` — `at_spawn clear` nie usuwa spawnów zapisanych w savie (autor zauważył niezależnie; po wczytaniu spawny nie są w pamięci moda).
2. `[451546893] W [AT] turn: przerwany rzut, brak CastedSpell dla AT_Volley_BloodMist (#2, 15000 ms): tura sie zmienila` oraz `[453448254] W … AT_Lacerating_Poison (#5, 15000 ms)`. Wcześniej (starsza sesja) 6× `brak CastedSpell dla Shout_Hide (#69-#76, 5000 ms)`.
3. `[452699447] W [AT] nie da sie sprawdzic dialogu (brak Osi.IsInDialog/SpeakerIsInDialog)` — znane VERIFY, ostrzeżenie raz na wywołanie.
4. `[453399216] W bridge: odrzucona … at_deto powtorka id`, `[452792410] W bridge: odrzucona … at_bridge powtorka id` — powtórzone id komendy po restarcie Lua; bez skutku.
5. `[452705323] debuffroll[AT_DREQ_POISON] … 2 x k20: 1 / 2 -> 2 vs 7: porazka, kubek +2: - POISONED(0/nil -> AT_POISONED_I/2)` — przy porażce kubek maleje, status nie wchodzi; zapis diagnostyczny wygląda na poprawny, ale wart zaznaczenia przy czytaniu.
6. Zero błędów Lua (`E`) w całym pliku; wszystkie wpisy to `I`/`W`.

## Rzeczy NIEJASNE (do ponownego sprawdzenia)

- **T1** — czy hook `LevelGameplayStarted + 1500 ms` wykonuje `RefreshCombat` po wczytaniu w walce (`checks: 0` w 3 próbach). Potrzebny bezwarunkowy log w hooku albo test z celem 3 rodziny **bez** znacznika.
- **T2** — czyszczenie pamięci Detonatora przy `LeftCombat` z niepustą pamięcią (wymaga nietrafionego śmiertelnie ciosu).
- **T4** — gałąź martwego celu w Serii: brak jakiegokolwiek przebiegu (łańcuch nie wybiera trupa).
- **T6–T11** — brak zdarzeń w logu po 14:30; oceny wyłącznie z obserwacji autora. Jeśli potrzebny twardy dowód — powtórzyć z równoległym czytaniem logu.
- **at_spawn clear** a spawny z save'a (pkt 1 powyżej).

## Wniosek

**Potwierdzone (dane/kod/log):** T0 (ładowanie bez błędów i bez `R.splitting`), T5 (dopłaty 1/3/5/5 i promień 9 z rejestru, pobrania w grze zgodne), T3 w zakresie pełnej detonacji (obrażenia `AT_DETO_D10_3`, Moc, 3 tiki, zdjęte 3 debuffy, teleport, +3 za zabójstwo), T9 w zakresie danych (`AT_DREQ_*` bez wpisów w dzienniku, „Odparte" osobnym statusem).

**Niepotwierdzone:** działanie hooka P1 po wczytaniu (T1), czyszczenie pamięci Detonatora (T2), gałąź martwego celu w Serii (T4), oraz cała grupa T6–T11 — brak przebiegów w logu tej sesji (ocena autora: działają).

**Uwaga o repo:** build w grze (`2026-12-08 13:28:25`) obejmuje niezacommitowane zmiany `Detonator.lua`/`ExtraCases.lua`/`BuildInfo.lua`/`README.md` — testy dotyczą stanu roboczego, nie commita `2b685d1`.

---

## Sesja 2026-12-11 (build 2026-12-11 02:06:15, commit 4b8c1be, gałąź update/nowe-doty) — odczyt 1 (02:12)

Stan: autor wczytał save z postacią AT poz. 20 (Tester, Cha 5, Zr 5) i uruchomił tylko `!at_bridge on`, `!at_sync` i `!at_test static` (wywołane z konsoli, nie z mostu). **Testy ręczne A–G jeszcze się nie odbyły** — w `AT_ScriptLog.txt` (od linii ~8100) brak walki z udziałem gracza, brak `AT_WatchLog` z tej sesji (plik z 2026-12-10 17:14).

### Co potwierdzone
- Ładowanie bez błędów Lua w nowym buildzie (od `132205917`); pasywki/spelle po wczytaniu: `AT_Lacerating_Corrosion`, `AT_Lacerating_Shock`, `AT_Volley_Shock` są u postaci (snap 132209068/69), `AT_Curtain_Active` jest, `AT_Aimed_Kill` jest, `AT_Audience` jest.
- `!at_sync` (132287054): brak brakujących pasywek/spelli, „wybor B 2/2 (AT_Audience,AT_LongShow)”, „wybor A 2/2”, pula 17 = oczekiwana.
- `!at_test static+state`: PASS 2662, FAIL 2, SKIP 191, N/A 13 (132319256). W teście przeszły m.in. Kurtyna (`curtain[test]` +8 poza limitem Tarczy, raz na walkę, poza walką bez PW), Deszcz (3 strzały, rzut k20 na 2. i 3. strzał), Moc/Prestiż, zapas Porażenia (`shock (zapas Lua): rzut Kon k20 1+0=1 vs ST 11 OBLANY` / `20 ZDANY`).
- Status Szybkich sztuczek po wczytaniu: `AT_QUICK_COST_1`, `AT_QUICK_SHADOW_1`, `AT_QUICK_BOW_1` nakładane i zdejmowane (clog), stary `AT_QUICK_ON` zdjęty.

### Co nie działa / do poprawy
1. **FAIL `S.CLASS.HOST_SYNC.EXTRA` i `S.BAL.BIS.NO_CURTAIN_PASSIVE`** — postać nadal ma pasywkę `AT_Curtain` (snap 132209068 po zdjęciu; sync 132287054: „nadmiar pasywek: AT_Curtain”). `Mechanics/Shield.lua:416-424`: `U.Osi("RemovePassive", ...)` na `LevelGameplayStarted` loguje „zdjeta”, ale pasywka zostaje (pułapka silnika: usunięcie pasywki z progresji/ręcznie nie trzyma — por. `RemoveSpell` w `00_ZASADY`). Skutek tylko na starych save'ach (nowa postać/respec nie ma `AT_Curtain`); testy te wymagają save'a po respecu. Propozycja: sprawdzić ten sam test na nowej postaci; jeśli ma zostać obsługa starych save'ów, rozważyć w teście dopuszczenie ukrytej pasywki albo `PassivesRemoved` w progresji — decyzja autora.
2. **`Mechanics/Tempo.lua:262` — `string.format("%d")` z liczbą niecałkowitą.** W starszych sesjach logu (112891035 i 112903948) `E [AT] listener TurnStarted blad: Tempo.lua:250: bad argument #5 to 'format' (number has no integer representation)` — numer 250 to ta sama linia sprzed commita 4b8c1be (przesunięcie o 12 linii). Tempo nie zdążyło wtedy wykonać `M.Save`/`last[g]`. Nie odtworzone w nowym buildzie (brak walki). Propozycja poprawki: w `Log.Info` użyć `%s` z `tostring(...)` (albo `math.floor`) dla `amount`/`res.newAmount`, bo pula Tricków bywa liczbą zmiennoprzecinkową. Do potwierdzenia, które postaci i jaka wartość (nieznane z logu).
3. Z poprzednich sesji, bez zmian: `W turn: brak CastedSpell dla Shout_Hide` (wiele razy), `at_test powtorka id` przy każdym starcie z mostem (`AT_Cmd.json` z 2026-12-10 nie jest czyszczony — nieszkodliwe).

### Do wykonania w grze (nadal otwarte)
A1–A3 (Szybkie sztuczki, As, Gwóźdź programu), B1–B4 (Kurtyna, Owacja, FastHands na 6), G1–G7 — brak śladów w logu.

### Odczyt 2 — wyniki testów ręcznych autora (2026-12-11, własne słowa autora + ślady z logu)

| Punkt | Wynik | Uwagi |
|---|---|---|
| A1 Szybkie sztuczki | jest | — |
| A2 As w rękawie | jest | — |
| A3 Gwóźdź programu, zabójstwo | **NIE** | UI pisze „dostępny w następnej turze”. Log: `aimed: zabojstwo Gwozdziem - cooldown zdjety (..., tryb zero)` (linie 5655, 6221) — wpis `SpellBookCooldowns` zerowany, ale `OncePerTurn` nadal blokuje. Do próby: `!at_aimed remove` (zapas, `Mechanics/AimedReset.lua:166`). |
| B1 Kurtyna | ok | 56/60 → 96/96 (PW tymczasowe) |
| B2 poz. 13 | brak wyboru | zgodnie z decyzją |
| B3 Owacja | ok | — |
| B4 Szybkie dłonie | ok | — |
| G1 Okaleczenie | ok | log: `maimed: okaleczenie AT_MAIMED tury 2` (linia 8113). Gwóźdź programu nie do użycia ponownie w tej samej turze (OncePerTurn, zgodnie z decyzją; zabójstwo ma zdejmować — patrz A3) |
| G2 Porażenie | ok (wstępnie) | manekiny nie mają broni, więc upuszczenia broni nie sprawdzono |
| G3–G7 | ok | — |

### Nowe uwagi autora (do decyzji / wdrożenia po testach; nic nie zmieniano w kodzie)
1. **Stare save'y:** zostawiamy; po respecu wszystkie postaci z pustymi starymi skillami/pasywkami (np. `AT_Curtain`) — dwa FAIL `static` znikną na nowej/respecowanej postaci.
2. **Wyparowanie (reakcja na odskoku + niewidzialność) mało użyteczne.** Pomysły autora: niewidzialności nie da się zdjąć (w trakcie reakcji) albo postać nie dostaje obrażeń przy tej reakcji. Wymaga wariantów i decyzji autora (Opus: warianty + pytanie, nie kod).
3. **Kara na celność przy kolejnych użyciach tego samego skilla.** Obecnie autor ma cały czas 90–95% szansy na trafienie z utrudnieniem; propozycja: zmniejszać to prawdopodobieństwo przy kolejnych użyciach tego samego skilla (wariant: narastająca kara). Wymaga decyzji i modelu balansu.
4. **Narzędzia testowe:** (a) wymuszenie nietrafienia (żeby testować As w rękawie), (b) sposób na wywołanie ataku okazyjnego postaci gracza.
5. **BŁĄD: Prestiż uruchamia się z Wielkiego finału (bis) mimo braku znacznika „Gotowy do detonacji”.** Ślad: `[133748745] wielki final: bis - darmowy Prestiz w ... efekty 1`, `detonator: cios, debuffy 1 ... zdjete: AT_CORROSION_III` (linie 7595–7607). Przyczyna: `Mechanics/GrandFinale.lua:69-72` wybiera wroga po liczbie efektów (`best.n`), a nie po gotowości Prestiżu (3 z 5 rodzin). Decyzja autora do potwierdzenia: bis tylko na cel z `AT_DETONABLE`, albo świadome obejście.
6. **BŁĄD: Ukłon przy 0 Tricków blokuje użycie umiejętności** (powinno być można — Ukłon zeruje koszt). Prawdopodobnie warunek zasobu `TrickPoint` na spellu lub kontenerze niezależny od `AT_BOW_*` (`Status_BOOST.txt` / `Mechanics/Bow.lua`); do zbadania offline (`run_scenarios.py` z 0 Trików + Ukłon).
7. `Tempo.lua:262` (`%d` z liczbą niecałkowitą) — nadal otwarte, nie odtworzone.
