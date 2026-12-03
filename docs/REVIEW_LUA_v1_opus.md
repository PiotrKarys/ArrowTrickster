# Review kodu Lua v1.0 — drugi przebieg (Opus, read-only)

Data: 2026-12-03. Zakres: `Core/*.lua`, `Mechanics/*.lua`. Uzupełnia `docs/REVIEW_LUA_v1.md`: **nie powtarzam S1–S11 ani D1–D8** (część jest już poprawiona w kodzie: S2 `Shield.Resubscribe`, S3 `fellBack`, S7, S8, S10, D4–D6).
Punkty odniesienia: `docs/projekt_progresji.md` v4 (+ doprecyzowania po audycie), `tools/at_registry.json`, `tools/stats_src/*.txt`.
Wagi: **K** psuje mechanikę w typowym użyciu, **S** wąski, ale realny scenariusz, **D** drobne. Pewność: **pewne** (wynika z kodu) / **hipoteza do gry** (zależy od kolejności lub zachowania silnika).

## Podsumowanie (top 5)
1. **O2 (K, hipoteza)**: licznik tury zeruje bieżącą turę postaci, jeśli `TurnStarted` przyjdzie przed `CombatRoundStarted` (runda ≥ 2). Show, dopłata Szybkich sztuczek, drabinka i Wielki finał wracają do stanu „poza turą”.
2. **O1 (S, pewne)**: Tempo zapisuje „Tricki na koniec tury” **przed** pobraniem dopłat Rozszczepionego w `TurnEnded`. Split jako ostatnia akcja i szybkie zakończenie tury dają +2 zamiast +3.
3. **O3 (S, kod pewny)**: Kurtyna oznacza walkę jako „zrobioną” nawet wtedy, gdy Tarcza odmówiła (`outOfCombat`), więc w tej walce Kurtyna przepada bez ponowienia.
4. **O4 (S, hipoteza)**: Detonator zdejmuje debuffy przez `RemoveStatus` bez sprawcy, więc zapas Publiczności („zdjęty w 2 s”) przy zabójstwie ciosem prawie na pewno nie zadziała. To odwrotność tezy S4: Publiczność raczej nie wypłaci niż wypłaci podwójnie.
5. **O5/O6 (S/D)**: po wczytaniu save'a runda jest nieznana (`c#?`). Straże duplikatu tury nie działają między procesami, a klucze „raz na rundę” (zwykły atak, Publiczność) dają dodatkowy zwrot po każdym wczytaniu w tej samej rundzie.

---

## Problemy

### O1 — S — Tempo czyta `tricksEnd` przed dopłatą Rozszczepionego (pewne)
- `BootstrapServer.lua:13` (Tempo) przed `:18` (Splitting) ⇒ `Core/Events.lua:39-44` woła handlery `TurnEnded` w kolejności rejestracji: `Tempo.lua:238-245` (zapis `tricksEnd`), dopiero potem `Splitting.lua:564-567` (`finalize` → `U.SetResource(amount - due)`, `:470-483`).
- Scenariusz: 3 Tricki, Rozszczepiony trafia 3 cele (dopłata 1+2 = 3, pobierana po ciszy `CLOSE_MS` = 1,5 s), gracz kończy turę w ciągu 1,5 s od ostatniego skoku. Tempo zapisuje 3 (przed pobraniem), a realnie zostaje 0. Następna tura daje +2 („some”) zamiast +3 („zero”). Tarcza liczy poprawnie.
- Poprawka: w `Tempo` `TurnEnded` odczyt po `Events.After(0..50)` albo `Splitting.PendingDue(char)` odjęte od odczytu. Najprościej: przenieść `Ext.Require("Mechanics/Splitting.lua")` przed Tempo (kolejność listenerów), ale to kruche; lepiej jawnie.

### O2 — K (hipoteza do gry) — „nowa runda” zeruje trwającą turę, gdy `TurnStarted` wyprzedza `CombatRoundStarted`
- `TurnCounter.lua:448-461` (`startTurn` zapisuje `round = rounds[c]`, czyli **poprzednią** rundę N, bo `CombatRoundStarted(N+1)` jeszcze nie przyszło), `:484-488` (aktualizacja `rounds`), `:100-104` (`Ensure`: `now.round ~= st.round` ⇒ `ResetTurnFields` + `inTurn = false`).
- Scenariusz: pierwsza postać w rundzie N+1 to AT. Kolejność: `TurnStarted` → `CombatRoundStarted(N+1)` → `UsingSpell` (`ensured`) ⇒ reset „nowa runda”, `inTurn = false`. Wtedy `OnUse` zwraca „poza tura” (bez Show), `Ladder` odmawia („poza tura”), `QuickUse` liczy od 0 (dopłata wraca do 1), `finale` znika, Showman zdejmuje statusy (Changed). Ścieżka `round == nil` z nagłówka chroni tylko 1. rundę i stan po wczytaniu, nie rundy ≥ 2. Tempo tego nie ma (klucz liczony raz).
- Dowód w grze: `AT_TurnLog.json`, porównać `t` wpisów `round` i `turn_start` tej samej rundy oraz szukać `reset` z `why = "nowa runda"` po `turn_start`.
- Poprawka (odporna na obie kolejności): w handlerze `CombatRoundStarted` dla postaci AT ze stanem `inTurn` i `U.IsMyTurn(p) ~= false` ustawić `st.round = round` bez resetu. Alternatywnie w `Ensure` nie resetować, gdy `st.inTurn` i `now.t - st.tStart` < ~2 s.

### O3 — S — Kurtyna zaznaczona jako zużyta mimo odmowy Tarczy (kod pewny, kolejność hipoteza)
- `Shield.lua:411-424`: `reason = M.OnSpent(...)`, potem **bezwarunkowo** `st2.curtain = combat; M.Save`. `OnSpent` zwraca `outOfCombat`, gdy `U.InCombat` jest jeszcze fałszywe (`:239-243`). Komentarz `:410` sam ma VERIFY na tę kolejność.
- Scenariusz: `EnteredCombat` przychodzi, zanim `IsInCombat` = 1, więc Kurtyna nie daje temp HP, a pole `curtain` blokuje ponowienie do końca walki.
- Poprawka: zapisywać `curtain` tylko dla `applied`/`capped`; zapas: wołać `M.Curtain` także z `TC.Subscribe("TurnStart")` (idempotentne dzięki `curtain`).

### O4 — S (hipoteza) — Detonator + Publiczność: debuffy zdjęte bez sprawcy
- `Detonator.lua:234-240`: `U.Osi("RemoveStatus", target, s)` bez 3. argumentu (sprawca; sygnatura `RemoveStatus(obj, status[, cause])`, `Util.lua:158`). `Audience.lua:50-57` zapisuje „zdjęty mój debuff” tylko przy `causee` = AT, a w `Kill` (`:62-69`) `HasAnyMine` już nic nie znajdzie, bo `OnHit` zdjął wszystko przed `KilledBy`.
- Wniosek: zabójstwo ciosem Detonatora prawdopodobnie **nie** daje +1 z Publiczności (S4 zakładał odwrotnie). W obu wariantach zachowanie zależy od przypadku, a nie od decyzji.
- Poprawka: zależnie od decyzji autora: (a) chcemy +1 ⇒ `RemoveStatus(target, s, caster)` albo jawny wpis `Audience.NoteMine(victim, caster)` w `OnHit`; (b) nie chcemy ⇒ flaga tłumienia (jak w S4). Najpierw decyzja, potem kod.

### O5 — S (hipoteza) — wczytanie save'a w trakcie tury: straż duplikatu `TurnStarted` nie działa
- `TurnCounter.lua:115-127`: przy nieznanej rundzie (`rounds` puste po wczytaniu) duplikat = `t - tStart <= 3000`, ale `tStart` to `MonotonicTime` z **poprzedniego procesu albo sprzed wczytania**, więc okno praktycznie nigdy nie zadziała. `Tempo.lua:66-68` porównuje `lastKey` (`c#3` z save'a) z `c#?`, więc też nie uzna duplikatu.
- Scenariusz: jeśli silnik po wczytaniu save'a zrobionego w turze AT ponownie wyśle `TurnStarted` tej postaci (E11 w starej klasie dotyczył podwójnych startów), Tempo wypłaci drugi raz, a licznik tury wyzeruje Show i dopłatę Szybkich sztuczek.
- Test w grze: save w trakcie tury AT, wczytanie, `!at_turn` + `!at_tempo` (licznik `dup`/`starts`, `AT_TempoLog.json`).
- Poprawka: w `LevelGameplayStarted` zapamiętać `loadedInTurn[g] = st.inTurn` i pierwszy `TurnStarted` po wczytaniu przy `U.IsMyTurn(p) == true` i `st.inTurn` traktować jako duplikat (TC i Tempo).

### O6 — D (pewne) — „raz na rundę” po wczytaniu save'a: dodatkowy zwrot w tej samej rundzie
- `Tempo.lua:298-311` (`basicKey` = `combat#round`) i `Audience.lua:32-35, 72-79` (klucz z rundy TC). Po wczytaniu `rounds` jest puste, więc klucz = `c#?` ≠ zapisany `c#3` i zwrot przechodzi drugi raz.
- Skutek: save-scum daje +1 Trick za zwykły atak i +1 za Publiczność na każde wczytanie w tej samej rundzie. Mała szkoda; poprawka: przy kluczu `?` porównywać tylko część `combat` z flagą „już w nieznanej rundzie” albo zapisywać rundę w ModVars z `CombatRoundStarted`.

### O7 — S (hipoteza) — Rozszczepiony zamknięty przez `TurnEnded`, a pociski jeszcze lecą
- `Splitting.lua:564-567` (`finalize` przy `TurnEnded`), `:490-492` (`recent`, czyli ignorowanie pocisków w locie, tylko dla `miss`/`first_miss`/`max`), `:550-558` (zdarzenie bez łańcucha ⇒ `startChain(g, obj, true)`), `:404-408` (obrażenia skoku tylko dla `index >= 2`).
- Scenariusz: koniec tury w trakcie łańcucha. Spóźniony `AT_SPLIT_EV_HIT` skoku zakłada nowy łańcuch, w którym ten cel ma indeks 1: **bez obrażeń skoku, bez Mocy, bez dopłaty**, tylko rzut na Okulawienie. Rzadkie (gra zwykle czeka z końcem tury na animację), ale cicho psuje wynik.
- Poprawka: `recent[ch.caster] = {t, reason}` dla każdego wymuszonego zamknięcia (TurnEnded, `!at_split close`), nie tylko pudła i 5 celów.

### O8 — S/D (hipoteza) — zwroty statusem o czasie 0 nakładane kilka razy w jednej klatce
- `Ace.lua:50` (`AT_ACE_REFUND`, 0 s), `Audience.lua:80`, `Detonator.lua:332`. Salwa w dwa cele oznaczone Asem daje dwa `AT_ACE_EV` w tej samej klatce, a więc dwa `ApplyStatus` tego samego statusu na strzelcu. `DebuffRoll.lua:30` dokumentuje, że gra „łączy statusy z tej samej klatki” (napisy). Jeśli łączy też `OnApplyFunctors`, jeden zwrot przepada.
- Test: Salwa w 2 cele z `AT_ACE_MARK` i `!at_ace` (licznik `refunds` = 2) a przyrost Tricków. Poprawka w razie potrzeby: drugi zwrot w tej samej klatce przez `Events.After(STAGGER_MS)`.

### O9 — S (hipoteza) — drugi zwykły atak w turze może nie zerować Show
- Dane: `Passive.txt:18` nakłada `AT_TEMPO_ATTACKED` z czasem -1; `Status_BOOST.txt:4-10` (bez `StackType`). Lua zdejmuje go dopiero na początku następnej tury (`Tempo.lua:183-184, 216`). Reset Show słucha tylko `StatusApplied` tego statusu (`TurnCounter.lua:604-611`).
- Scenariusz: atak → skill A → skill B (Show 2) → **drugi atak**. Status już jest; jeśli ponowne nałożenie istniejącego statusu nie daje `StatusApplied`, Show nie spada do 0 i premia Showmana zostaje.
- Test: `!at_turn` po sekwencji jak wyżej (licznik `attackResets` = 2?). Poprawka: osobny znacznik-zdarzenie z czasem 0 dla resetu Show (jak `AT_BASIC_HIT`, ale także przy pudle) albo zapas przez `CastedSpell` z `R.basicAttacks` (wykrycie już jest w `Tempo.onSpell`).

### O10 — D — cofnięcie przerwanego rzutu jest niepełne
- `TurnCounter.lua:257-264`: `Undo` przywraca `chain/show/armed/pending4/grand/skills`, ale nie `freeRepeat` (Szybka ręka III zużyta przez przerwany skill przepada). Aura `AT_SHOW_FINALE` nałożona przy `UsingSpell` 4. skilla (`Showman.lua:121-127`) zostaje po cofnięciu.
- Dodatkowo `ABORT_MS` = 5 s: skill, który realnie trwa dłużej (długa animacja), jest „cofany”, choć się wykonał. Pomiary (max 1568 ms) sugerują zapas, ale nie obejmowały Salwy na wiele celów ani Teleportu z animacją celu.

### O11 — D (do decyzji) — Rozdzierająca II nie liczy przewrócenia jako „innego mojego debuffu”
- `DebuffRoll.lua:238-246` sprawdza tylko rodziny lekkie (`FAMS`), a `R.myDebuffs` (rejestr `moj_debuff`) zawiera `AT_PRONE` (Przebijający). Moc, As, Publiczność i Detonator liczą przewrócenie jako „mój debuff”, a promocja do II nie. Spójność do decyzji autora.

### O12 — D — Przebijający: „cel ma I albo II” bez warunku „mój”
- `Piercing.lua:38`: `has = U.HasStatus(obj, x)` (dowolne źródło), a reszta klasy promuje do II tylko na podstawie MOJEGO debuffa (`DebuffRoll.hasMine`). Przy dwóch AT w drużynie cudzy I promuje mój debuff do II. Poprawka: `DR.HasMine(obj, causee, x)`.

### O13 — D (hipoteza) — ponowne nałożenie może skracać czas debuffu
- `DebuffRoll.lua:295-301` nakłada zawsze 2 tury (3 z Długim pokazem) ze stałym czasem. `ExtendMine` (`:322-336`) i Długi pokaz (`LongShow.lua:31-36`) wydłużają tylko w górę. Jeśli `ApplyStatus` na istniejącym statusie **ustawia** czas (a nie bierze dłuższego), nowy strzał skraca debuff wydłużony wcześniej przez Rozdzierającą III (np. 5 → 2/3, potem +1). Nagłówek Długiego pokazu obiecuje, że „dłuższy czas nie jest skracany”.
- Test: cel z debuffem 4+ tury (`!at_droll last`, `GetStatusTurns`) i ponowny strzał tej rodziny. Poprawka w razie potrzeby: `sec = max(nowe, obecne tury) * 6`.

### O14 — D — `Log.fmt` bez `pcall` wokół `Ext.Json.Stringify`
- `Log.lua:33-40`: błąd serializacji tabeli (tabela z kluczami mieszanymi, userdata, cykl) rzuca **w miejscu wywołania** `Log.Info`, więc handler mechaniki przerywa się w połowie (np. po `SetResource`, przed `Save`). Dziś logowane tabele są proste, więc to ryzyko na przyszłość. Poprawka: `pcall(Ext.Json.Stringify, v)` z zapasem `tostring(v)`.

### O15 — D — Most: ścieżka asynchroniczna nie sprawdza `Events.Every`
- `Bridge.lua:202-211`: wynik `Events.Every` ignorowany; gdy timer nie wystartuje, `st.busy` zostaje `true` (analogicznie do D6, które poprawiono tylko dla `else`). Poprawka: `if not Events.Every(...) then finish(c, spec, mark, t0, false, "timer") end`.

### O16 — D — TurnEnded czyści `pending`, spóźniony `CastedSpell` traci parę
- `TurnCounter.lua:477` (i `:458` przy starcie tury): `pending[g] = {}`. `CastedSpell` po `TurnEnded` ma `matched = false`, więc drabinka za 4. skill (`Ladder.lua:55-57`) nie wypłaci. Timery `ABORT_MS` tych wpisów i tak odpalą i zalogują fałszywe „przerwany rzut?”. Rzadkie; poprawka: przy czyszczeniu oznaczać wpisy `p.casted = true` (wycisza timery).

### O17 — D (pewne) — Publiczność poza walką bez limitu
- `Audience.lua:32-35, 28`: poza walką `key = nil`, więc `Decide` nie stosuje limitu, a każde zabójstwo celu z moim debuffem daje +1. Poza walką Tricki mają małe znaczenie; do decyzji (np. odmowa poza walką, jak przy zwrocie za zwykły atak w `Tempo.BasicRefund`).

### O18 — D — komentarze niezgodne z kodem i danymi
- `Showman.lua:26`: „TickType StartTurn zdejmuje” `AT_SHOW_GRAND`, ale w danych (`Status_BOOST.txt:955-961`) nie ma `TickType` (zdejmuje Lua przez `Sync`; działa, komentarz mylący).
- `QuickTricks.lua:34, 188-193` i `Showman.lua:141-146`: opóźnienie 3 s „po dodaniu pasywek przez QoL_ProgressionSync”, a `!at_sync` to od D7 suchy przebieg (nic nie dodaje). Opóźnienie nieszkodliwe, uzasadnienie nieaktualne.

---

## Sprawdzone bez uwag (żeby nie sprawdzać drugi raz)
- Tempo: kolejność Straż > 1. tura > atak > tabela, przycięcie do maksimum, R6 (`R6Keep`), `CancelNext` z Strażnika: zgodne z v4 i nagłówkiem.
- Wielki finał: `QuickCost` daje 0, 0, 0, potem 1, 4, 8, dalej 8 od aktywacji (`finaleAt`); zgodne z A2. Statusy progu 0/1/4/8 istnieją (`QuickTricks.lua:25-28`), `OnRemoveFunctors` sprzątają cienie (`Status_BOOST.txt:319-409`).
- Strażnik: 2, potem 4 (2 w danych + 2 w Lua), wyczerpany po 2; kasuje Tempo. Zgodne z „zatwierdzone jak wdrożone”.
- Ukłon: `Bow.Consumes` po `cls.root` z listy `TRICKS`; Detonator poza listą (`bez_uklonu`), zgodne z A4. `AT_Detonator_Strike`, `AT_Sentinel_Shot`, `AT_Vanish_Step`, skoki: `wewnetrzny` w rejestrze (pytanie z tabeli 2 pierwszego raportu: OK).
- Drabinka: każde źródło raz na turę, szczeble akcja → bonus → Trick, `pending4` czyszczony także przy odmowie.
- Detonator: liczenie grup (lekkie I/II = 1, przewrócenie = 1), gotowość = 3 rodziny DoT, Moc przed czyszczeniem, okno zabójstwa 3 s.
- Nil-indeksowanie: komendy `at_*` sprawdzają `IsAT` przed `TC.Get`; `Showman.Sync`/`QuickTricks.Sync` dostają stan niepusty; `DebuffRoll.OnRequest` sprawdza `causee == nil` przed `U.Guid`. Nowych miejsc bez zabezpieczenia nie znalazłem (S10 już poprawione).

## Plan testów w grze (rozstrzyga hipotezy)
1. O2: dwie rundy z AT jako pierwszą postacią rundy, potem `AT_TurnLog.json` (kolejność `round`/`turn_start`, wpisy `reset` „nowa runda”).
2. O1/O7: Rozszczepiony na 3 cele przy 3 Trikach jako ostatnia akcja i natychmiastowy koniec tury; następna tura: `!at_tempo` (`reason` = zero?), `!at_split` (`implicit`, `stray`).
3. O3: wejście do walki z Kurtyną; `!at_shield` (pole `curtain`, temp HP) i log `poza walka - bez Tarczy`.
4. O4: zabójstwo Detonatorem z Publicznością; `!at_audience` (`grace`, `refunds`), `!at_deto`.
5. O5/O6: save w turze AT, wczytanie, `!at_turn`, `!at_tempo` (`dup`, `starts`), zwykły atak w tej samej rundzie dwa razy przez wczytanie.
6. O8/O9: Salwa w 2 cele oznaczone Asem; atak → 2 skille → atak (`attackResets`).

---

## Status poprawek (2026-12-03, weryfikacja główna sesja)
| Punkt | Status |
|---|---|
| O1 | Poprawione: Tempo ponownie odczytuje Tricki 100 ms po `TurnEnded` (`Tempo.END_REREAD_MS`), jeśli następna tura się nie zaczęła; dziennik `turn_end_reread`. |
| O2 | **Nie występuje w zapisach z gry:** `AT_TurnLog.json` (2026-12-02) ma zawsze `round` przed `turn_start` (rundy 3, 4, 5). Bez zmian; do obserwacji przy teście. |
| O3 | Poprawione: Kurtyna nie zapisuje `curtain` przy odmowie Tarczy (`outOfCombat`, `noHealth`); zapas na `TurnStarted` w walce. |
| O4 | Do decyzji autora (czy zabójstwo ciosem Detonatora daje +1 Publiczności), razem z S4 z pierwszego raportu. |
| O5, O6 | Hipotezy (wczytanie save'a w trakcie tury). Do testu w grze, bez zmian. |
| O14 | Poprawione: `pcall(Ext.Json.Stringify)` w `Log.lua`. |
| O15 | Poprawione: komenda asynchroniczna mostu kończy się od razu, gdy `Events.Every` nie wystartuje. |
| O7–O13, O16–O18 | Bez zmian w tym kroku (D lub hipotezy do gry / decyzji). |

Po poprawkach: `check_mod` PASS, offline static 1483/0, state 1171/1 (`ST.DUMMY.SPAWN` tylko w grze), symulacje FAIL 0.
