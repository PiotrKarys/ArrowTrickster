# Wyniki testów w grze, 2026-12-11 (sesja Sonnet)

Build: pak 09:34:48, commit dd0f75b (09:34:38), HEAD 2964598; build w grze 2026-12-11 09:34:44. Postać: poziom AT 20 (z logu testu static).

## Tabela punktów
| ID | Wynik | Dowód |
|---|---|---|
| Stan buildu | ZALICZONE | pak po dd0f75b, 202 CrashDump (bez przyrostu) |
| 0.1 wczytanie starego save'a | ZALICZONE | brak nowych dumpów (202); log: „zdjeta stara pasywka AT_Curtain”, „zdjety stary status AT_QUICK_ON” (po wczytaniu, t=10870619) |
| 0.2 zrzut obs | NIEZALICZONE | `at_obs` → błąd: `[string "ArrowTrickster/Tests/Obs.lua"]:334: attempt to call a nil value`; AT_Obs.json nie powstaje. Raport live_suite: „brak AT_Obs.json” |
| 0.3 at_test static | NIEZALICZONE (oczekiwane do respecu) | PASS 1427, FAIL 4, SKIP 194, N/A 13 |

### FAIL static (faza 0.3)
- `S.CLASS.HOST_SYNC.EXTRA`: jest `AT_Curtain` (stara pasywka na postaci; zniknie po respecu — do potwierdzenia w 1.2).
- `S.BAL.BIS.NO_CURTAIN_PASSIVE`: jest `Boosts= Properties=table:…` zamiast pustego/ukrytego. Do rozstrzygnięcia po respecie (może to być to samo co wyżej, może błąd stat-wpisu AT_Curtain).
- `S.TELE.DATA.LOCA.DisplayName` / `.Description`: oczekiwano uchwytu loca z `;1`, jest `h5b377de1gd89ag4bd7gae49g904fbc5821db` / `h390803e1g9528g4219gb0ecg94c1779d6a37`. Hipoteza: test oczekuje formatu z wersją `;1`, a SE zwraca sam uchwyt (błąd testu, nie moda) albo brak loca dla Teleportu.

## Do poprawki dla głównej sesji
1. `at_obs` rzuca błąd w Obs.lua:334 (nil call) — brak zrzutu stanu postaci. Ext.Vars.GetModVariables w pcall w źródle wygląda ok, więc sprawdzić, czy pak ma ten sam Obs.lua co repo (numer linii 334 w pliku repo to `modVars`).
2. Weryfikacja FAIL S.TELE.DATA.LOCA.* (patrz wyżej).

## Faza 1 (po respecu, inny save, ta sama postać ef096ca6, AT poz. 20)
| ID | Wynik | Dowód |
|---|---|---|
| 1.1 respec Oklaski + Bis | ZALICZONE (słowa autora: „respec gotowy”) | |
| 1.2 obs po respecie | NIEZALICZONE | `at_obs po_respecu` nadal: Obs.lua:334 attempt to call a nil value; AT_Obs.json brak |
| 1.2 static po respecie | CZĘŚCIOWO | PASS 1428, FAIL 3. `HOST_SYNC.EXTRA` zniknął (stara pasywka zdjęta). Zostały `S.BAL.BIS.NO_CURTAIN_PASSIVE`, `S.TELE.DATA.LOCA.DisplayName/Description` |

Analiza FAIL (czytane z kodu, bez zmian):
- `S.BAL.BIS.NO_CURTAIN_PASSIVE`: BŁĄD TESTU. BalansCases.lua:233 robi `tostring(oc.Properties):find("IsHidden")`, a `oc.Properties` jest tablicą (log: `Properties=table: 000002DC…`), więc tostring nie zawiera „IsHidden” i test zawsze pada. Stat AT_Curtain jest zgodny z Passive.txt:152 (pusty, IsHidden). Poprawka: iterować tablicę / table.concat.
- `S.TELE.DATA.LOCA.*`: uchwyty są poprawne (`h5b377de1g…`, `h390803e1g…`), test najpewniej wymaga sufiksu `;1` albo innego formatu. Błąd testu, nie moda (do potwierdzenia przez główną sesję).

## Faza 2: `live_suite.py --safe` (autor: „safe”; postać Elf_HighElf, ruch maks. 9, poz. 20; obs pominięty na prośbę autora)
Runner został ubity przez mój timeout (10 min) w trakcie `combo`, więc nie ma raportu `tmp/live/raport_*.md`; gra dokończyła testy sama. Dane czytane z `AT_ScriptLog.txt` (linie ~7470–9200).

Sumy: state PASS 1356 / FAIL 2; live PASS 116 / FAIL 6 / SKIP 22 / N/A 10; combo PASS 188 / FAIL 2 / SKIP 11 / N/A 107.

### FAIL (wszystkie `flaky` poza state) — do 2.3 (powtórki jeszcze nie robione)
| ID | Wynik | Dowód / hipoteza |
|---|---|---|
| ST.TELE.MODES | NIEZALICZONE | oczekiwane „A/B/C/off z bazy”, jest „WithDC: ST 1 / 99” (prawdopodobnie błąd testu: format etykiety trybu) |
| ST.OBS.COLLECT | NIEZALICZONE | Obs.lua:334 attempt to call a nil value (to samo co at_obs; naprawa w nowym buildzie) |
| L1.TEMPO.ATTACK / L1.TEMPO.AFTER_ATTACK | NIEZALICZONE (flaky) | `attacked=nil` zamiast true/false; znacznik brak |
| L4.PIERCE.HIT_ALL | NIEZALICZONE (flaky) | oczekiwane 4, jest 3 |
| C2.SPLIT_MOC.HOPS | NIEZALICZONE (flaky) | oczekiwane 1, jest 2 trafienia, 3 cele |
| L6.SHOCK.FALLBACK | NIEZALICZONE (flaky) | k20=1 vs ST 19: „oczekiwane efekt, jest -” (przy rzucie 1 `applied:true`, ale brak statusu/efektu; patrz L6.SHOCK niżej) |
| L7.VANISH.HARMLESS | NIEZALICZONE (flaky) | „OnSpellCast zdejmuje tylko czar z flagą Harmful”; pomiar: po nieszkodliwym AT_Sleight_III `has=false` — niewidzialność zdjęta nieszkodliwą akcją (oczekiwano, że zostaje). Hipoteza: zdejmuje ją sam Sleight_III (skok/ruch?) albo OnSpellCast nie filtruje flagi. |
| C.QUICK_X.AT_Teleporting.COUNTED / C.SWEEP.AT_Teleporting.CAST | NIEZALICZONE (flaky) | licznik 1 zamiast 2; „casted 94 -> 94, okno 4000 ms” (Teleport nie wykonał się w teście) |

### Punkty z briefu (2.2)
| ID | Wynik | Dowód |
|---|---|---|
| L6.MOVE | NIE DA SIĘ (UseSpell nie pobiera ruchu) | AT_Aimed/II/III: przed 9/9, po 9/9; start następnej tury 9/9; `statuses: []`, brak AT_AIMED_ROOTED/SLOWED (decyzja autora spełniona). Koszt `Movement:3` jest w statach (S.CLASS.COSTS PASS) → pomiar ręczny 3.3 |
| L6.AIMED_KILL | ZALICZONE | `mode: remove`, `kills 1, resets 1`, cooldown po zabójstwie wg raportu „OncePerTurn 6.0”; `aimedStats` błędów 0 |
| L6.BOW_ZERO | DANE (hipoteza potwierdzona) | przy 0 Trików, akcja dostępna: warstwy `AT_BOW_FREE, AT_QUICK_BOW_1, AT_QUICK_COST_1, AT_QUICK_SHADOW_1` (quickCost 1); po Ukłonie: `AT_QUICK_BOW_1, AT_QUICK_COST_1, AT_QUICK_SHADOW_1` (BOW_FREE zdjęte). Akcja zużyta (ap 0): te same warstwy, ten sam obraz. Czyli `AT_QUICK_COST_1` i `AT_QUICK_SHADOW_1` wiszą obok `AT_BOW_FREE` — zgodne z hipotezą z briefu. Potwierdzenie na pasku: 3.1/3.2 |
| L6.ENCORE | ZALICZONE | niegotowy: `encores 0`, log „bis - brak wroga gotowego do detonacji (3 z 5 rodzin)”; gotowy: `encores 1`, „bis - darmowy Prestiz … efekty 3”, „detonator: bis Wielkiego finalu (bez kosztu i cooldownu)” |
| L6.SHOCK | CZĘŚCIOWO | broń manekina: „GetItemByTemplateInInventory nie zwrocil broni” → rozbrojenia nie da się sprawdzić automatem (SKIP → 3.5). Rzut: rzut ST przeszedł z boostem (dup 1, rolled 3, tries 4); w zapasie Lua: k20=1 → applied:true, k20=20 → applied:false (zgodne z DC 19) |
| L6.CORROSION | ZALICZONE | AC 10 → 9, status AT_CORROSION_I, 2 tury |
| L6.MAIM | ZALICZONE | AT_MAIMED 2 tury, po 2. strzale 4 tury; ruch manekina 4,5 |
| L6.OVATION | brak pomiaru w logu | do sprawdzenia w raporcie (runner nie zapisał) |
| L6.CURTAIN | ZALICZONE | temp HP 60 → 100 (+40 status), `capped`, koszt 2 Triki |
| L6.FASTHANDS | ZALICZONE | passive true, bonusActions 1/2 (poz. 6) |
| L6.ACE_MISS | ZALICZONE | refund 1, HP 170 → 155, trafienie po pudle |
| L6.TELE | NIE DA SIĘ | „nie umiem zmienić ST w: table…” → Faza 4 |
| L7.VANISH | CZĘŚCIOWO | Skradanie się 10 → 60 (+50) ✓, grupa niewidzialności ✓, 2 tury ✓, teleport 3,0 m (dystans od atakującego 3,17 → 6,17) ✓. Zdjęcie atakiem AT_Lacerating_Bleed: `has=false` ✓. Nieszkodliwa akcja AT_Sleight_III: też zdejmuje (FAIL, patrz wyżej) |
| L7.PENALTY | ZALICZONE | `RollBonus` z przyczyną AT_Moc (Atut), oczekiwana kara −1 |
| L7.TELE_PROG | ZALICZONE | poz. 20, spellbook ✓, Osi.HasSpell ✓ |
| L7.BRAVADO | CZĘŚCIOWO | self: status 2 tury; sojusznicy: lista pusta (brak sojuszników w zasięgu 6 m) |
| L7.DOT_GROUPS | brak osobnego pomiaru w logu | sprawdzić w raporcie (live nie wypisuje FAIL → prawdopodobnie PASS) |

## Faza 3
| ID | Wynik | Dowód |
|---|---|---|
| 3.1 Ukłon przy 0 Trikach, akcja wolna | ZALICZONE (z uwagą) | `at_res tricks 0` (16→0). Po Ukłonie `at_bow`: „Triki 0.0, akcja 1.0, warstwy kosztu [AT_QUICK_BOW_1,AT_QUICK_COST_1,AT_QUICK_SHADOW_1], prog w danych 1, armed false”, liczniki used 4. Autor: Teleportujący strzał, Rozdanie, Deszcz, Seria, Gwóźdź, Przebicie, Przetasowanie i Wielki finał dało się użyć („tak jak powinno być”); uwaga autora: skille się nie podświetlały |
| 3.2 Ukłon, akcja zużyta | ZALICZONE (błąd nie odtworzony) | `at_res action 0` + `tricks 0`, Ukłon; `at_bow`: „Triki 0.0, akcja 0.0, warstwy [AT_QUICK_BOW_1,AT_QUICK_COST_1,AT_QUICK_SHADOW_1], armed true”. Autor: te same skille aktywne, „wszystko ok”. Hipoteza o szarych skillach przez wiszące AT_QUICK_COST_N/AT_IN_SHADOW NIE potwierdzona (warstwy wiszą, ale skille klikalne). Uwaga: akcję zerowałem z Lua, nie atakiem — wariant z prawdziwym atakiem nie sprawdzony |
| 3.3 Ruch po Gwoździu | ZALICZONE (część 1) | autor: przed 9/9, po Gwoździu 6/9 (−3 m, maks. bez zmian). Watch #3 AT_Aimed_III: costRaw `ActionPoint:1;AT_Tricks:2;Movement:3`, w tym rzucie warstwa „uklon+szybkie (Ukłon wygrywa)” (Triki 0), statusy bez AT_AIMED_ROOTED/SLOWED. Pełny ruch w następnej turze: czeka na odpowiedź autora |
| 3.3 pełny ruch w następnej turze | ZALICZONE | autor: „tak jest ok” (pełny ruch na starcie tury) |
| 3.4 Gwóźdź po zabójstwie | ZALICZONE | autor: Gwóźdź od razu dostępny. Log: `AT_AIMED_RESET` nałożony 13767591, zdjęty 13773622 (~6 s, zgodnie z „status trwa 6 s”); watch #4 AT_Aimed_III ze statusem AT_AIMED_RESET |
| 3.8 As w rękawie | DO POWTÓRZENIA (korekta głównej sesji: procedura, nie błąd; Ace.lua:32-34 odmawia świadomie, gdy cel nie ma debuffa postaci; powtórka: DoT → at_force miss → trafienie tym samym celem, oczekiwane +1 Trik) | (pierwsza próba, bez debuffa na celu) | `at_force miss once` → AT_Lacerating_Bleed chybił (Tricki 12→11, na celu `AT_ACE_MARK`). Drugi rzut w ten sam cel trafił, ale log: „as w rekawie: trafienie oznaczonego celu bez zwrotu (cel bez mojego debuffa)”; Tricki 11→9 (−2), brak +1; `at_ace`: events 2, refunds 1 (z wcześniejszego testu L6.ACE_MISS), refused 1, `refund:false`, why „cel bez mojego debuffa”. Hipoteza: As wymaga na celu debuffa gracza w chwili trafienia, a pierwsze (chybione) i drugie trafienie nie zostawiają go przed sprawdzeniem (Bleed nakładany po trafieniu / test kolejności zdarzeń). Auto-test L6.ACE_MISS (zwrot 1) przeszedł innym skillem — rozbieżność wymaga decyzji autora, czy zwrot ma działać przy pierwszym trafieniu po pudle bez debuffa |
| 3.11 Kara −1 | ZALICZONE | autor: przy Rozdaniu −1 (źródło Atut), zwykły atak bronią bez Atutu. (Z logu: L7.PENALTY — RollBonus od AT_Moc) |
| 3.8 As w rękawie (powtórka) | ZALICZONE | at_force miss once → pudło po AT_Lacerating_Bleed, potem trafienie: log „as w rekawie: +1 Trick (cel ma AT_BLEEDING_I)”, clog Tricki 2.0 → 3.0 (+1); autor: „działa” |
| 3.6 Wielki finał / Bis | ZALICZONE (z testu L6.ENCORE; ręcznie nie powtarzane) | log: „bis - brak wroga gotowego do detonacji (3 z 5 rodzin) w zasiegu, Prestiz nie odpala”; „bis - darmowy Prestiz … efekty 3” |
| 3.7 Szybkie sztuczki po zwrocie akcji z Drabinki | ZALICZONE | Drabinka = Owacja na stojąco (4 różne zdolności); pierwsza próba 4× ten sam skill → „ladder: owacja na stojaco bez zwrotu (bez szczebla)” (poprawne). Druga próba, 17 Trików: Bleed (1), Volley_BloodMist (3, szybkie), Piercing (4, szybkie), Aimed_III (6, szybkie; log „ladder: show4 -> zwrot action”, status AT_LADDER_ACTION, Tricki 9→3→4), potem AT_Split: „warstwa baza, koszt 1.0, oczek. 2” → po zwrocie akcji skill idzie za akcję w cenie bazowej (bez eskalacji Szybkich); autor: na początku 17, na końcu 4 (zgodne z logiem). Nota: w tym samym rzucie Split zadziałały też zwroty „crit → bonus” i „kill → trick” |

## Faza 4: Teleportujący strzał
| ID | Wynik | Dowód |
|---|---|---|
| T.dc (`at_tele dc 1`) | NIEZALICZONE | `tele: ST 1 BLAD: nie umiem zmienic ST w: table: 000002DC4C16FF40` (tak samo w L6.TELE) — SE nie pozwala zmienić ST w locie → P1 z wymuszonym ST 1/99 niemożliwe; zgłosić głównej sesji (wg checklisty: edycja stats + build) |
| T.mode | ZALICZONE | `at_tele mode b` → „sposob b ustawiony”; `mode a` → „sposob a ustawiony” (przełączanie sposobu działa) |
| T.status | ZALICZONE | spell u gospodarza true, ST bazowe 8, promień 12,0, koszt 2 Triki; liczniki (z testów suite): landed 3, resisted 3, undone 2, noSpot 1, chasm 1, foreign 1 |
| P1 (częściowo, ST bazowe 8) | CZĘŚCIOWO | autor: manekin przeniesiony, „zadziałało super”. Log: `probe tele: UsingSpellAtPosition … 273.65 0.99 225.11`, `StatusApplied AT_TELE_LIVE` i `AT_TELE_GO` na manekinie d19c63ab, `CastedSpell … Triki po 4.0 tryb a`. Wariant „wróg zdaje rzut / zostaje” zaobserwowany tylko w suite (log 12575262: „cel odparl przeniesienie (zdany rzut obronny)”). Wariant „towarzysz bez okna rzutu” nie sprawdzany |
| P4 rozmiar (ENLARGE) | NIEZALICZONE / NIEPEWNE | `at_tele big 6f52eb6b-…` → „ENLARGE nalozony”, w clog ST+ ENLARGE na manekinie. Autor: manekina DAŁO SIĘ wskazać jako cel, ale nie jest pewien, czy manekin wizualnie/mechanicznie jest „duży” (może mieć już wcześniej rozmiar Large albo ENLARGE nie zmienia rozmiaru dla `TargetSizeEqualOrSmaller`). Hipoteza: `TargetSizeEqualOrSmaller(Size.Medium)` nie działa na manekinie (rozmiar bazowy manekina ≥ Medium nieodczytany) albo ENLARGE nie zmienia klasy rozmiaru w tym teście |

## Faza 5 (log)
- Obecne uruchomienie gry (timestampy ≥ 10 mln ms): brak linii `E [AT]`/Failed/Unknown z błędami loca czy statów. Starsze uruchomienia w tym samym pliku zawierają: `listener TurnStarted blad: Tempo.lua:250: bad argument #5 to 'format' (number has no integer representation)` (t=112891035, poprzednia sesja) i `spawn: Osi.CreateAt nie utworzyl manekina` (t=133607488) — do wiadomości głównej sesji, w bieżącym uruchomieniu się nie powtórzyły.
- **Tempo.lua:250 (na prośbę głównej sesji):** pełny komunikat: `E [AT] listener TurnStarted blad: [string "ArrowTrickster/Mechanics/Tempo.lua"]:250: bad argument #5 to 'format' (number has no integer representation)` (AT_ScriptLog linie 740 i 744, t=112891035 i 112903948). Pochodzi ze starszego uruchomienia gry (build z 2026-12-11 02:06:15, wg pulsu mostu na początku sesji), tuż po linii `tempo: … Tricki 10 -> 11 / 14.0 …` (%d dostaje liczbę zmiennoprzecinkową). Commit 833164a (03:37, „bezpieczny format liczb w logach”) dotyka Tempo.lua; w obecnym buildzie (09:34:44) błąd się nie powtórzył (0 trafień w bieżącym uruchomieniu, wiele tur Tempa w testach). Wniosek: prawdopodobnie naprawione; główna sesja niech potwierdzi, że to ten format.

## Faza 5: opisy (autor)
| Punkt | Wynik | Uwaga autora |
|---|---|---|
| Mistrzostwo I–III, Wielki finał, Gwóźdź programu, Deszcz sztuczek, Przebicie, Zgaszone światło, Podniesienie kurtyny, Atut, Brawura, Wyparowanie, ekran biegłości | ZALICZONE | „reszta ok” (bez `[1]`/surowych tagów) |
| Teleportujący strzał (opis) | UWAGA (do późniejszej poprawki, nie bloker) | „niepotrzebne równanie na ST, można je pominąć” — usunąć z opisu wzór/ST |
| Rozdanie (opis) | UWAGA (propozycja autora, decyzja autora) | zamiast „7 lub więcej na k20” napisać prawdopodobieństwo słownie: małe / duże / średnie (zależnie od wariantu) |

## Faza 3.10 Wyparowanie (ręcznie, manekin atakuje; autor: „nie ma niewidzialności (chyba)”)
| ID | Wynik | Dowód |
|---|---|---|
| 3.10 reakcja i teleport | ZALICZONE | clog: REACTION, `AT_VANISH_FROM` na manekinie (źródło Tester), `CAST> AT_Vanish_Step`, Tricki 17→16, temp HP +9, manekin trafia za 1 dmg (HIT 15035328), `vanish[reakcja]: teleport 3.0 m (proba 1)` t=15035961; `at_vanish` liczniki: marks 3, teleports 3, noAttacker 1, noSpot 0 |
| 3.10 niewidzialność zostaje | NIEZALICZONE (potwierdza autor + log) | `ST+ AT_VANISHED` t=15035961, `ST- AT_VANISHED (zrodlo ?#0000)` t=15036027, czyli zdjęty po **66 ms**, zanim postać zrobiła cokolwiek (potem już bez statusu: `at_snap` [15067767] statusy AT: tylko QUICK_*, SHIELD_MARK, TEMPO_TXT_2; `at_vanish`: „niewidzialny false”). Brak jakiegokolwiek wpisu Lua o zdjęciu (Vanish.lua nie ma RemoveStatus; komentarz „bez G9”). Dodatkowo: `turn: brak CastedSpell dla AT_Vanish_Step (#169, 5000 ms)`, `watch #27 … [brak CastedSpell (rzut przerwany?)]`; CAST> bez CAST< w dzienniku walki. |
| Diagnoza dla głównej sesji | HIPOTEZA | Zdejmuje silnik, nie Lua: status ma `RemoveEvents OnAttack;OnSpellCast;OnCombatEnded` z warunkiem `OnAttack` albo `OnSpellCast + Harmful` (Status_INVISIBLE.txt:16-17). Nałożony w trakcie rzutu reakcji AT_Vanish_Step (SpellFlags `Invisible;IgnoreSilence;Stealth`, bez Harmful), więc sam kończący się rzut Vanish_Step zdejmuje status (OnSpellCast na zakończeniu własnego castu reakcji), albo zdejmuje go `OnAttack` (kontratak/Atak okazyjny manekina w tej samej klatce — w logu manekin zadał HIT 15035328 PRZED nałożeniem statusu, więc raczej to pierwsze). To samo mogło zdjąć status w L7.VANISH.HARMLESS (AT_Sleight_III): w teście statusu nakładanego bezpośrednio status znika po NIESZKODLIWYM czarze, więc najpewniej `HasSpellFlag(Harmful)` nie jest jedynym zdejmującym (np. sam `OnSpellCast` bez filtra, bo SE czyta RemoveConditions inaczej) — warto przejrzeć kolejność StatusRemoved AT_VANISHED vs CastedSpell w obu przypadkach |
| 3.10 Przetasowanie po Wyparowaniu (prośba głównej sesji) | NIE DA SIĘ (bo status znika zanim można rzucić) | w chwili próby `AT_VANISHED` już nie istnieje, kolejność w logu: ST+ 15035961 → ST- 15036027 → brak CastedSpell AT_Sleight_* po drodze |
| 3.5 Porażenie na wrogu z bronią | NIE DA SIĘ | autor: brak wroga z bronią w pobliżu save'a; L6.SHOCK z manekinem: „GetItemByTemplateInInventory nie zwrocil broni”. Test rozbrojenia do powtórzenia w innym save'ie |
| 3.9 Atak okazyjny | NIE DA SIĘ | `at_force oa --safe`: manekin 1,2 m od postaci, ruch na 9,15 m (start ruchu ok), w logu brak „force oa: postac … uzyla” i brak CAST> ataku okazyjnego. Postać miała w snapie główną broń WPN_HUM_Dagger_A_0 i dystansową Shortbow; nie potwierdzono, czy w dłoni była broń wręcz (reakcja z łukiem w ręku prawdopodobnie nie występuje, zgodnie z checklistą U) |
- **3.10 — status zmieniony na „DO POWTÓRZENIA PO BUILDZIE”** (główna sesja: poprawka w e5fa318 — status zdejmowany w Lua przy CastedSpell, `Vanish.Breaks`; w danych zostaje tylko OnCombatEnded). Po buildzie: 0.2 obs, `at_test static`, 3.10 z Przetasowaniem po Wyparowaniu.

## Do sprawdzenia (stan na koniec limitu sesji)
- P5 (grunt i przepaść): `at_tele spot` przy ogniu / kwasie / krawędzi, potem rzut w punkt przy ogniu i w przepaść.
- P6 (oprawa i OncePerCombat): 2 rzuty poza walką (towarzysz), potem w walce; efekty `AT_Tele_*`, dźwięki.
- P2 (tryb b/c): tylko jeśli P1 niezaliczone; P1 zaliczone dla wariantu „przeniesiony”, brak obserwacji „wróg zdaje” w grze (ST nie da się zmienić).
- P3 (wskrzeszenie): potrzebny save z martwym i powalonym towarzyszem.
- 3.5 (Porażenie z bronią) i 3.9 (atak okazyjny z bronią wręcz w dłoni): powtórzyć w save'ie z wrogiem z bronią.
- 3.10 Wyparowanie po buildzie (e5fa318) + Przetasowanie po Wyparowaniu; 0.2 obs; `at_test static`.
- Faza 6: `at_spawn clear`, `at_force off`, `at_watch off`, `at_clog off` (manekiny i force już zdjęte), `at_tele mode a` (jest a), prośba do autora o wyjście z gry pod build.

## Podsumowanie końcowe (autor zamyka grę)
Słowa autora: może postawić wroga w płonącej przestrzeni; ożywienie teleportem sojusznika poza walką i w walce działa; wroga z bronią nie ma; reszta po buildzie.
| ID | Wynik | Dowód |
|---|---|---|
| P3 wskrzeszenie / sojusznik | ZALICZONE (wg słów autora, bez logu) | „ożywienie tp sojusznika poza i w walce działa” — obejmuje też połowę P6 (rzut poza walką i w walce); efekty/dźwięki nieocenione |
| P5 ogień | NIE ZBADANE | autor potwierdził tylko, że może postawić wroga w ogniu; `at_tele spot` i rzut w punkt przy ogniu / przepaść nie wykonane |
| P6 oprawa i OncePerCombat | CZĘŚCIOWO | jak wyżej, bez oceny oprawy |
| P2 | NIE POTRZEBNE | P1 zaliczone dla „przeniesiony” |
| 3.5, 3.9 | NIE DA SIĘ w tym save'ie | brak wroga z bronią |
| 3.10, 0.2 obs, static | DO POWTÓRZENIA PO BUILDZIE | patrz wyżej |

### Lista „do poprawki” dla głównej sesji (skrót)
1. Wyparowanie: AT_VANISHED zdejmowany po 66 ms (poprawka e5fa318 czeka na build); L7.VANISH.HARMLESS.
2. `at_obs`/ST.OBS.COLLECT: Obs.lua:334 attempt to call a nil value.
3. Testy statyczne z błędem testu: S.BAL.BIS.NO_CURTAIN_PASSIVE (tostring tablicy Properties), S.TELE.DATA.LOCA.* (format uchwytu), ST.TELE.MODES (etykieta „WithDC: ST 1 / 99”).
4. `at_tele dc` / L6.TELE: „nie umiem zmienić ST” — SE nie pozwala zmienić ST w locie.
5. P4 (ENLARGE): manekin wskazywalny; niepewne, czy był „duży” — do sprawdzenia rozmiaru w danych.
6. Opisy: Teleportujący strzał bez równania na ST; Rozdanie: prawdopodobieństwo słownie (małe/średnie/duże).
7. Flaky FAIL-e live/combo: TEMPO.ATTACK/AFTER_ATTACK (attacked=nil), PIERCE.HIT_ALL (3 zamiast 4), SPLIT_MOC.HOPS (2 zamiast 1), SHOCK.FALLBACK, QUICK_X.AT_Teleporting.COUNTED, SWEEP.AT_Teleporting.CAST — powtórek (2.3) nie zrobiono.
8. Runner `live_suite.py --safe` przekracza 10 min; przy timeoucie nie zapisuje raportu `tmp/live/raport_*.md` (dane tylko w logu).
9. Brak pomiarów w logu: L6.OVATION, L7.DOT_GROUPS (nie wypisano wyniku) — sprawdzić w raporcie po przebiegu z pełnym runnerem.

# Runda 2

Build: HEAD 11fe4a1, pak 13:44:57 (po d7c3a3d 13:44:48). Most włączony 14:53.

| ID | Wynik | Dowód |
|---|---|---|
| R2.1 at_obs | ZALICZONE | `obs: Tester#ef09 AT 20, HP 103/103, Triki 15.0/17.0, ruch 9.0/9.0 m (rasa Elf_HighElf, Obciazenie brak), ostrzezen 0`; AT_Obs.json zapisany, bez błędu |
| R2.1 at_test static | NIEZALICZONE (1 FAIL) | PASS 1431, FAIL 1, SKIP 194, N/A 13. `FAIL S.BAL.BIS.NO_CURTAIN_PASSIVE: oczekiwane pusty/ukryty, jest Boosts= Properties=table: 00000199F5C14AC0`. Hipoteza: ten sam błąd testu co Kurtyna w 9e88a19 (Properties jako tablica SE niewykrywana jako pusta/ukryta); niepokazany realny efekt |

## R2.2 live_suite --safe, dwa pełne przebiegi (autor dał „safe” 15:0x)
Raporty: `tmp/live/raport_2026-12-11_150723.md/json` (przebieg 1: PASS 3102, FAIL 13, SKIP 223, N/A 130) i `raport_2026-12-11_152056` (przebieg 2: PASS 3103, FAIL 12). Oba kompletne (static, state, live, combo).

**FAIL powtarzalne (oba przebiegi, + runda 1 gdzie oznaczono) = błąd do zgłoszenia**
| ID | Jest / oczekiwane | Hipoteza |
|---|---|---|
| S.BAL.BIS.NO_CURTAIN_PASSIVE | `Boosts= Properties=table:…` / pusty-ukryty | błąd testu: Properties jako tablica SE (jak Kurtyna w 9e88a19) |
| ST.OBS.COLLECT | jest „postaci 1, isAT true, JSON true, ostrzezen 0” / oczekiwane „postac AT, JSON ok” | błąd testu: wynik poprawny, porównanie tekstu (stary błąd Obs.lua:334 z 12576167 nie wraca; at_obs działa — R2.1) |
| L1.TEMPO.ATTACK / AFTER_ATTACK | `attacked=nil` / oczekiwane `true` / `false` (liczby Tempa dobre: +0, +3) | pole `attacked` w stanie nie jest ustawiane (nil) — test czyta pole, którego kod już nie ustawia, albo realnie nieustawiane; liczby OK |
| L2.VOLLEY3.SHOTS | 2 strzały na cel zamiast 3 (+5 łącznie, 1 cel z 3) | w przebiegu 2 również; log: `volley … 3 strzaly: POISONED,POISONED,BLEEDING` (3 strzały idą), więc liczone chyba okno/plan; możliwy błąd testu (zlicza plan, nie strzały) |
| L2.VOLLEY3.DOTS | `brak/jest` (Krwawienie brak, Rozżarzenie jest) / `oba` | losowy debuff z kubka: log pokazuje POISONED,POISONED,BLEEDING — test oczekuje Rozżarzenia+Krwawienia, a Salwa daje Zatrucie+Krwawienie? sprawdzić, który debuff Salwa ma dawać |
| L4.DETO.WEAPON | „cios jest, spadek PW: −258 / −240” / PW>0 | PW celu WZROSŁY (−258 = leczenie/regeneracja manekina?) mimo potwierdzonego ciosu; błąd pomiaru testu (manekin odnawia PW) albo cios 0 obrażeń |
| L4.PIERCE.HIT_ALL | 2 (przebieg 1: 2; w rundzie 1: 3-4 z 4) | w rundzie 1: m2 `PW 0 -> 0` (manekin z 0 PW?) — nierówne PW manekinów, test niestabilny; nie wada moda |
| L6.SHOCK.FALLBACK | `-` (k20 1: suma 1 vs ST 19) / `efekt` | zapas Lua przy k20=1 nie nakłada AT_SHOCK_FAILED na manekina; realny błąd albo manekin bez broni (potrzebny test ręczny R2.7/3.5) |
| C.QUICK_X.AT_Teleporting.COUNTED | 1 / 2 | Teleport liczony jako 1 skill do progu Szybkich sztuczek (powtarzalne) |
| C.SWEEP.AT_Teleporting.CAST | brak / jest | UseSpell Teleportu w sweepie nie wykonuje się (spell bez celu-pozycji; możliwy błąd testu) |
| L6.TELE.DC1 | wróg przeniesiony o 10,04 m / oczekiwane < 0,5 m (zostaje) | at_tele dc 1 z runnera nie wymusza zdanego ST w teście live (w testach state log pokazuje „cel odparl przeniesienie” tele-t4..t6, więc override działa tam); do powtórzenia ręcznie w R2.4 |

**FAIL jednorazowe (flaky, z dowodem)**: C2.SPLIT_MOC.HOPS — przebieg 1: FAIL (jest 2, oczekiwane 1; log: trafien 3, kolejnosc 3 celow, pelna +1), w przebiegu 2 SKIP; wcześniej FAIL w rundzie 1. Do uznania za niestabilny.

**Zaliczone, nowe pomiary**
- L6.OVATION.TEMPO PASS (`0 / 1`); ST.LADDER2.OVATION.* PASS.
- L7.DOT_GROUPS.* PASS (wszystkie AT_BLEEDING/POISONED/BURNING/BANE/CORROSION/SHOCK I–V, MAIMED: `SG_Condition`; POISONED dodatkowo `SG_Poisoned`).
- L7.VANISH: STATUS PASS, TURNS 2, GROUP true, TELEPORT 3.0 m, AWAY 6.2 m, **HARMLESS PASS („jest”: status zostaje po Przetasowaniu)**, ATTACK PASS (brak po ataku). SKIP: STEALTH („boostow Stealth 0 -> 0”, format boostu niepotwierdzony; Skradanie 10 → 60 w pomiarze `skills.7`, więc +50 jest), COMBAT_END (runner nie kończy walki).
- L7.PENALTY PASS (RollBonus −1, źródło AT_Moc/Atut), L7.TELE_PROG PASS (AT_Teleporting w księdze, poz. 20), L7.BRAVADO PASS (self + sojusznik, 2 tury, wróg brak).
- L6.BOW_ZERO: warstwy po Ukłonie (akcja wolna i zużyta): `AT_BOW_FREE,AT_QUICK_BOW_1,AT_QUICK_COST_1,AT_QUICK_SHADOW_1`; UI SKIP (ręcznie).
- L6.MOVE: BASE 9/9, brak AIMED_ROOTED/SLOWED, MAX 9.0 po Gwoździu, CUR SKIP (UseSpell omija koszt ruchu → ręcznie 3.3). L6.AIMED_KILL SKIP (cel przeżył).
- L6.ENCORE NOT_READY PASS / READY PASS. L6.CORROSION AC −1, L6.MAIM 2→4 PASS, L6.CURTAIN 40 THP PASS, L6.FASTHANDS 2.0 PASS.
- L6.TELE: DC99 PASS (1,5 m: wróg zdał? uwaga — 1,5 m = nie przeniesiony? zob. DC1), ALLY PASS (4,2 / 5,4 m).
- SKIP: ACE_* (trafienie mimo AC 110, nat. 20), L6.SHOCK.SAVED/DISARM/DISADV (Porażenie nie weszło).

**R2.4 — dane z suite (L6.TELE.DC1):** w obu przebiegach `FAIL L6.TELE.DC1: jest 10.04 m, resisted 3 -> 3 / 6 -> 6` (licznik „odparł” nie rośnie); komunikat „nie umiem zmienic ST” z rundy 1 już się nie pojawia (override ST przyjęty bez błędu), ale wymuszone ST 1 nie daje zdanego rzutu — wróg zostaje przeniesiony. DC99: wróg przeniesiony (marker 1,5 m) PASS. Do potwierdzenia ręcznie w R2.4 (`at_tele dc 1`).

## R2.4 Teleport P1 z wymuszonym ST — NIEZALICZONE (wynik ręczny, 11.12 ~15:50)
- `at_tele dc 1` i `at_tele dc 99`: komenda przyjęta bez błędu (`tele: ST 1 ustawione`, `ST 99 ustawione`), ale rzut `AT_Teleporting` (#302, #303, #304, #307) w obu przypadkach: `UsingSpellAtPosition`, Triki −2, **brak CastedSpell**, po 5 s „bez CastedSpell”, po 15 s `przerwany rzut… cofniete (Show 1 -> 0)`; brak `AT_TELE_LIVE/GO`, licznik resisted/landed bez zmian (6/6). Wróg nie przeniesiony w żadnym wariancie (autor: „nie przenosi, coś musi być z tym ST”).
- Wniosek: po zmianie ST przez `at_tele dc` rzut Teleportu nie kończy się (zarówno 1, jak i 99), więc P1 z wymuszonym ST nie da się wykonać przez `dc`. Hipoteza: nadpisany wpis rzutu (tablica) jest niepoprawny dla silnika i psuje cast; zgodne z LIVE FAIL `L6.TELE.DC1` (wróg przeniesiony 10 m, odparł 0). Bez override (przed `dc`) rzut działał (rundy 1: UsingSpellOnTarget → AT_TELE_GO → CastedSpell).
- Propozycja autora zapisana w notatce głównej sesji: 2 skille testowe (bardzo niski / bardzo wysoki ST).
- `at_tele dc reset` wysłane 15:52 („ST reset ustawione”; czy przywraca oryginał — do sprawdzenia rzutem bez override).
- Po `at_tele dc reset` Teleport działa normalnie (autor: „działa po resecie”) — reset przywraca poprawny stan; psuje cast tylko aktywny override ST.

## R2.5 Teleport P5 i P6
| ID | Wynik | Dowód |
|---|---|---|
| P5 woda (dodatkowy punkt) | ZALICZONE (odmowa po stronie UI) | `at_tele spot` na brzegu: `niebezpieczny false … akceptowalny true`; wybór punktu w wodzie: gra pokazuje „brak miejsca, wybierz punkt docelowy” (autor), w logu brak rzutu (brak CAST>/UsingSpell*), Triki bez zmian |
| P5 ogień / przepaść | NIE DA SIĘ | autor: brak ognia i przepaści w pobliżu na save'ie; (w suite state: `tele: cel przeniesiony wpadl do przepasci, wraca …` tele-t3 — logika cofnięcia sprawdzona offline) |
| P6 oprawa i OncePerCombat | ZALICZONE | autor: efekt „tak”, dźwięk „tak”, szary po użyciu w walce „tak”; log: `CAST> AT_Teleporting [Tricki 13.0/17.0]` → `AT_TELE_LIVE` → `AT_TELE_GO` na manekinie → `ST- AT_TELE_GO`. Uwaga: `at_tele status` liczniki landed/resisted (6/6) nie rosną przy rzutach z gry (liczą tylko testy state) |

## R2.6 Opisy
Autor zgłosił (zob. notatka dla głównej sesji `runda2_uwagi_autora.md`): Podniesienie kurtyny i Triki — dopisać źródło liczby (modyfikatory), Teleport — wróg zostaje w miejscu bez „bez obrażeń”, usunąć obrażenia z opisów skilli (dopisać wzrost z poziomami dla ewolucji), Prestiż — tylko rodziny, bez Okaleczenia, Przebicie — „może powalić i okaleczyć”, Wielki finał — do zmiany (Szybkie sztuczki). Błędów surowych tagów nie zgłosił. Wynik: NIEZALICZONE wg uwag autora (decyzje/zmiany opisów po stronie głównej sesji).

## R2.7 — NIE DA SIĘ (autor: brak save'a z wrogiem trzymającym broń; 3.5 Porażenie/wytrącenie broni i 3.9 atak okazyjny nie wykonane)

## R2.8 Koniec
Wysłane: `at_spawn clear`, `at_force off`, `at_watch off`, `at_clog off`, `at_tele mode a`, `at_tele dc reset` (wszystkie OK, 16:00).

## Tabela wyników rundy 2
| Punkt | Wynik | Dowód / uwaga |
|---|---|---|
| R2.1 at_obs | ZALICZONE | ostrzeżeń 0, rasa Elf_HighElf, ruch 9/9 |
| R2.1 at_test static | NIEZALICZONE | 1 FAIL `S.BAL.BIS.NO_CURTAIN_PASSIVE` (błąd testu: Properties jako tablica) |
| R2.2 suite, 2 przebiegi | NIEZALICZONE (12 FAIL powtarzalnych) | lista wyżej; flaky tylko C2.SPLIT_MOC.HOPS; L7.VANISH.HARMLESS, L6.OVATION, L7.DOT_GROUPS ZALICZONE |
| R2.3.1 reakcja Wyparowania | ZALICZONE | teleport 3,0 m, `AT_VANISHED(2)` trwa po ~14 s |
| R2.3.2 Przetasowanie | ZALICZONE | status zostaje, `AT_SLEIGHT_CHEER(2)` |
| R2.3.3 ruch | ZALICZONE | status zostaje |
| R2.3.4 strzał skillem | ZALICZONE | `vanish: niewidzialnosc zdjeta po AT_Lacerating_Bleed`; ułatwienie wg autora |
| R2.3.5 bez ataku, 2 tury | ZALICZONE | po 2 turach status zniknął |
| R2.3.6 Teleport wróg/sojusznik | ZALICZONE | wróg: `zdjeta po Teleportujacym strzale na wroga`; sojusznik: status zostaje |
| R2.4 P1 z wymuszonym ST | NIEZALICZONE | `at_tele dc 1/99` psuje cast (brak CastedSpell, cofnięcie); po `dc reset` działa |
| R2.5 P5 woda | ZALICZONE (odmowa UI) | „brak miejsca, wybierz punkt docelowy” |
| R2.5 P5 ogień/przepaść | NIE DA SIĘ | brak takich miejsc na save'ie |
| R2.5 P6 oprawa + OncePerCombat | ZALICZONE | autor: efekt, dźwięk, szary |
| R2.6 opisy | NIEZALICZONE | lista zmian opisów od autora |
| R2.7 Porażenie / atak okazyjny | NIE DA SIĘ | brak save'a z bronią u wroga |

## Do poprawki dla głównej sesji
1. Testy: `S.BAL.BIS.NO_CURTAIN_PASSIVE` (Properties tablica), `ST.OBS.COLLECT` (oczekiwany tekst), `L1.TEMPO.ATTACK/AFTER_ATTACK` (pole `attacked` nil), `L2.VOLLEY3.SHOTS/DOTS` (Salwa daje 3 strzały: Zatrucie+Zatrucie+Krwawienie, test oczekuje 3 celów/obu DoT), `L4.DETO.WEAPON` (spadek PW ujemny −240/−258), `L4.PIERCE.HIT_ALL` (2 z 3, PW manekinów nierówne), `C2.SPLIT_MOC.HOPS` (flaky).
2. `L6.SHOCK.FALLBACK`: przy k20=1 (ST 19) brak efektu (powtarzalne) — sprawdzić zapas Lua / manekin bez broni.
3. Teleport: `at_tele dc` psuje cast (dc 1 i 99) — zastąpić 2 skillami testowymi (pomysł autora, w notatce); `C.QUICK_X.AT_Teleporting.COUNTED` (1 zamiast 2) i `C.SWEEP.AT_Teleporting.CAST` (brak) powtarzalne; `L6.TELE.DC1` (wróg przeniesiony mimo ST 1).
4. Dziennik walki: dopisać wynik Teleportu (przeniesiony / odparł / cofnięty / brak miejsca); liczniki `at_tele status` landed/resisted nie liczą rzutów z gry.
5. Opisy i ustalenia z notatki `runda2_uwagi_autora.md` (Kurtyna/Triki źródło liczby, Teleport, skille bez obrażeń, Prestiż, Przebicie, Wielki finał, Ukłon bez Prestiżu i Gwoździa).
6. Wyparowanie: `watch AT_Vanish_Step` raz „ZLY KOSZT 1.0 oczek. 0” i „brak CastedSpell dla AT_Vanish_Step” (reakcja) — sprawdzić, czy koszt 1 Triku jest zamierzony.
7. Nie przetestowane: Porażenie (wytrącenie broni), atak okazyjny z bronią, As w rękawie w suite (SKIP: trafienie mimo AC 110), Gwóźdź CUR/AIMED_KILL (ręczne 3.3/3.4).
