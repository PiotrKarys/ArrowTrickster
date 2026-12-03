# Test w grze 2026-12-03: lista uwag do zbiorczej poprawy

Zasada (autor, 2026-12-03): w trakcie testów nic nie poprawiamy po kolei. Uwagi zbieramy tutaj, zmiany i jeden build po zakończeniu testów.

## Już w źródłach, niezbudowane (zrobione przed tą zasadą)
1. Ekwipunek: `WPN_Shortbow` ×2 na początku, bez zapasowego łuku (decyzja autora: jeden krótki łuk); `QoL_AutoEquip` szuka krótkiego łuku.
2. Nośniki rang ukryte (`IsHidden`): `AT_Lacerating_I` („Rozdanie”), `AT_Unlock_L2`, `AT_Sleight_I`, `AT_Unlock_L5`, `AT_PiercingRank_I` (decyzja autora). Do sprawdzenia: ekran awansu na 1, 2, 4, 5, 8.
3. `S.CLASS.HOST_SYNC`: `Ext.Require` przeniesiony na górę pliku; nowa reguła `check_mod`.
4. Most: odrzucone id trafia do wykonanych (zaległe `at_probe give` z 12-02 wykonało się po włączeniu mostu).

## Do zrobienia po testach
| # | Skąd | Uwaga | Propozycja |
|---|---|---|---|
| U1 | migawka `at_diag on` | KP postaci `nil` (`U.ArmorClass` nie czyta KP w grze) | inna ścieżka komponentu (VERIFY w grze przez `at_snap`) albo Osi |
| U2 | `live` poz. 1, `clog TRICK` | Tricki schodzą poniżej zera (0 → −1) w testach: `Osi.UseSpell` pobiera koszt bez blokady. W normalnej grze blokuje pasek, ale test zostawia postać z ujemną pulą | runner: po teście przywrócić Tricki do maksimum; ewentualnie klamra 0 w zwrotach Lua |
| U3 | `live` poz. 1 | `watch` ocenia rzuty testów jako „ZŁY KOSZT” (testy płacą koszt przy 0 Tricków) — szum w `AT_WatchLog.json` | `at_watch` pomija rzuty z runnera (flaga „test trwa”) |
| U4 | `live` poz. 1, `clog HIT` | zwykły atak krótkim łukiem: dodatkowe 2 Acid na trafienie (źródło nieznane: broń/save po respecu?) | sprawdzić `at_snap` / opis łuku; może to cecha save'a, nie moda |

| U5 | autor, poz. 3 — **BŁĄD potwierdzony** | Klik w Salwę albo Rozdzierającą pozwala zaatakować bez wyboru typu z kontenera. **Ma nie być możliwości ataku, dopóki nie wybierze się typu.** | w logu rzut idzie jako wariant (przycisk kontenera ponawia zapamiętany wariant). Szukać wzorca vanilli kontenera, który zawsze otwiera listę (np. Chromatic Orb / Enhance Ability) i porównać pola kontenera (`ContainerSpells`, `SpellFlags`, `SpellContainerID` w wariantach, ewentualnie hotbar) |
| U6 | autor, poz. 3 — **decyzja: sojusznik bez rzutu** | Strzał teleportujący w sojusznika pokazuje okno rzutu („odparcie / asysta”), choć leczenie działa | `OriginSpellRoll "Ally() or not SavingThrow(...)"` — rzut pokazywany też dla sojusznika. Rozdzielić tak, by sojusznik nie miał żadnego rzutu (wzorzec vanilli do znalezienia) |
| U7 | log poz. 3 — **decyzja: rzut przed teleportem** | Teleport wroga: wróg zdał rzut, a nie został cofnięty (`udany rzut wroga bez zapisanej pozycji`) | autor: jeśli się da, rzut wroga **przed** teleportem: sprawdzenie pozycji, rzut, przy porażce dopiero teleport (zamiast teleport + cofanie). Sprawdzić wykonalność w danych/Lua; inaczej zapis pozycji wszystkich celów przy `UsingSpell` |
| U8 | log poz. 3 — **celowe** | Teleport zdejmuje celowi statusy (`DEN_SILVANUS_BLESSING`, `INSURFACE`) | autor: oczyszczenie przeciwnika z efektów przy teleporcie jest celowe; bez zmian |
| U10 | `live`/`combo` poz. 4 | Szybkie sztuczki: licznik nie liczy rzutów w testach (`L2.QUICK.1.COUNTED`: `AT_QUICK_ON przed rzutem: brak`; potem progi 2/4/8 o krok za nisko; `C.QUICK_X.AT_Lacerating_Bane.COUNTED` 0). Testy oznaczone flaky | ustalić: czas włączenia przełącznika w teście vs prawdziwy błąd. Sprawdzić na ręcznym rzucie (autor poz. 4: przełącznik + 3 skille, `AT_WatchLog` pokaże koszty 1/2/4) |
| U11 | `live` poz. 5 | `L2.SPLIT2.CHARGE/GATE_1/GATE_0`: Tricki o 1 za nisko w każdym przypadku | **błąd testu, nie mechaniki**: `Osi.UseSpell` w tej wersji gry pobiera koszt Tricków (bez blokady), a test zakłada, że omija koszt (założenie z audytu). Runner: przed rzutem doliczyć koszt bazowy (rejestr `koszt`) albo mierzyć od stanu po pobraniu. Ta sama przyczyna co U2/U3. Poprawić też zdanie w `AUDYT_DO_ZROBIENIA.md` pkt 5 |
| U12 | `live` poz. 5 | `L2.DROLL2.VOLLEY.PER_TARGET`: 3 zgodne zamiast 2 (Salwa objęła 3. manekina) | test zakłada 2 cele w strefie; ustawienie manekinów albo liczyć faktycznie trafionych |
| U10a | autor poz. 4 (ręcznie) | Szybkie sztuczki w zwykłej grze: koszty 1 → (Szybka ręka 0, +1) → 2 poprawne (`watch #74–76` OK); 3. skill niemożliwy, bo brak Tricków (pula 2) | U10 = najpewniej czas włączenia przełącznika w teście |
| Krwawienie | autor poz. 4 | „Krwawienie nie nałożone” | poprawnie: rzut debuffa 2×k20 = 1 i 4 przy progu 7 → porażka (ok. 9% szans) |
| U13 | autor (obserwacja testu) + log poz. 5 | Rozszczepiony: po pudle łańcuch i tak leci wizualnie na 3. cel | znane ograniczenie (`Splitting.lua:30`): bramka skoku w danych (`AT_SPLIT_STOP`) działa o jeden skok za późno, więc po pudle wylatuje jeszcze jeden pocisk; Lua go ignoruje (`split: #4 miss, cele 2 (hit,miss)`), obrażeń brak. Do poprawy: zatrzymać spawn pocisku po pudle już w tym samym skoku (wzorzec do znalezienia). Do sprawdzenia przy okazji: `watch #83` koszt 2 przy dopłacie 0 (1 bazowy z U11 + 1 niewyjaśniony) |
| U14 | autor | Ręczne testy niemożliwe przez brak Tricków | → U9 (`!at_res`); autor: do 20 tylko testy automatyczne |
| U15 | `live` poz. 14, reakcja „Wyparowanie” (autor kliknął) | Reakcja działa (teleport 3 m, `AT_VANISHED`, koniec niewidzialności z końcem tury atakującego), ale `watch #168 AT_Vanish_Step`: Tricki 1 → 0, oczekiwany koszt 0. Brak `CastedSpell` dla przerwania (pewnie normalne dla reakcji) | sprawdzić koszt w danych przerwania (`Cost`/`UseCosts` interruptu vs spell `AT_Vanish_Step`) i czy 1 Trick nie zszedł z rzutu testu tuż przed reakcją; `watch` dla przerwań: nie czekać na `CastedSpell` |
| U16 | `live` poz. 14 | Reakcja przerwała test: walka skończyła się w rundzie 2 (`IsActiveCombatTurn false`), stąd 21 SKIP | runner: przy teście odrzucać/ignorować okna reakcji albo wznawiać walkę po reakcji; autor: podczas testów nie klikać reakcji |
| U17 | `live` poz. 14, 2. próba | Rozszczepiony nie skacze (`split: stopped`, 1 cel), Salwa obejmuje 1 z 2, Przebijający 2 z 3: **teren, nie mechanika**. Manekin m1 stanął na półce (y 30,0 przy 26,5), 10,8 m od m2 przy promieniu skoku 9 m. Na poz. 6 ten sam test na płaskim terenie: 3 cele | runner: przed testami sprawdzić układ (różnica wysokości, odstęp < promień skoku) i przestawić manekina albo dać SKIP „układ”, zamiast FAIL |
| U18 | `live` poz. 14 | Po rzucie Rozszczepionego `shield[resource]` zamienia resztę Tricków na tymczasowe PW (4 → 0, +16 i +4), `watch #203` liczy to jako koszt 4 | potwierdzić, że Tarcza ma tak działać w tym momencie (koniec tury z testu?); `watch` nie powinien doliczać zamiany Tarczy do kosztu skilla |
| U19 | autor („38 Tricków”) + log poz. 14 | 38/7 Tricków: **test, nie mod**. `L4.SENTINEL` (`Live.lua:565`) ustawia 40 Tricków przed każdym przechwyceniem i po teście ich nie przywraca; zeszło dopiero przy następnym rzucie (`watch #225` koszt 33) | runner: po teście przywrócić Tricki do stanu sprzed (to samo co U2); `SetResource` w testach zawsze z przywróceniem |
| U20 | autor | Na którymś poziomie doszła komórka „Sztuczki” (nie wiadomo skąd) | po buildzie: autor wskaże, gdzie ją widać (pasek, karta postaci, zasoby); sprawdzić zasoby/przyciski z nazwą „Sztuczki” w loca |
| U21 | autor | Nie testowane: Detonator (nie użyty w podglądzie), Odwrócenie uwagi (Karlach sama w drużynie) | test ręczny autora po nowym buildzie (z sojusznikiem w drużynie) |
| U9 | autor, poz. 4 | Brak komendy testowej do dodania Tricków / akcji | dodać `!at_res tricks [N]`, `!at_res action`, `!at_res bonus` (narzędzie testowe, `U.SetResource`, na biała listę mostu) |

### Ekran awansu i teksty (autor, poz. 3; robić po testach mechanik)
| # | Uwaga autora | Stan / wstępne ustalenia |
|---|---|---|
| T1 | Wybór A (poz. 3): na dole wyboru tabelka „Akcja” z umiejętnością, którą wybieramy (nie tylko w tekście po najechaniu). Tekst po najechaniu: opis klimatyczny, bardziej RPG | do sprawdzenia wzorce vanilli (wybór z tabelką akcji, np. Fighting Style / Metamagic / Warlock Pact) |
| T2 | Na górze wyboru: dlaczego wybieramy styl, mniej technicznie, bardziej RPG; pytanie w stylu „Jak podtrzymujesz występ? Rytmem albo tempem.” | opis selektora (`SelectorId` w `ProgressionDescriptions.lsx`) |
| T3 | Nazwy: „Tempo wraca, Rytm przechodzi na Mistrz ceremonii” | **do potwierdzenia z autorem**: w źródłach teraz `AT_Tempo` = „Rytm”, `AT_Showman` = „Mistrz ceremonii” (zmiana z równoległej sesji kart, nie ma jej w buildzie 15:05). Pytanie T2 wymienia „rytm albo tempo”, więc docelowe nazwy obu opcji ustalić przed zmianą |
| T4 | W pasywkach postaci widać umiejętności: „Deszcz sztuczek” (Salwa), „Mignięcie” (Krok w mroku), „Dym i lustra” (Tarcza ze sztuczek) | dwie pierwsze to nośnik `AT_Unlock_L2` — ukryty w źródłach (pkt 2 wyżej). „Dym i lustra” = `AT_ShieldOfTricks`, prawdziwa pasywka z mechaniką: **do decyzji**, czy ukryć |
| T5 | Usunąć wzmianki o kolejnych poziomach w opisach; najwyżej „na tym się nie kończy” | PL `polish.xml` m.in. linie 186, 209, 215, 217 („na poziomie 6 ewoluuje…”, „drugie na poziomie 9, trzecie na 13”) + odpowiedniki EN |
| T6 | W opisach widać formuły z nawiasami i mnożnikami | sprawdzić `DescriptionParams` i teksty (np. `3*ClassLevel`, `max(1,…)`) — w grze ma być liczba |

## Wyniki automatów
| Poziom | static | live | combo | Uwagi |
|---|---|---|---|---|
| 20 (Karlach) | 1360 PASS, 1 FAIL (HOST_SYNC, poprawiony w źródłach); sync czysty, pula 9 (8 + mod 1), wybory A 2/2, B 3/3 | 83 PASS, 10 FAIL (te same co poz. 14: teren U17, manekin m1 na półce), 11 SKIP, 10 N/A | **68 PASS, 0 FAIL**, 24 SKIP, 36 N/A; Ostatni trik, Wielki pokaz (Show 1–5, AT_SHOW_GRAND), Wielki finał (dopłata 0/0/0/1, licznik, Show zachowany) PASS | Detonator i Odwrócenie uwagi bez testu (U21); combo przekroczyło limit mostu 300 s, wynik z logu |
| 14 (Karlach; wybory poz. 9 Showman auto + Tempo, B: Łuk, Kurtyna) | sync czysty po każdym poziomie 7–14; rangi III na 11 | 1. próba: 5 PASS, 21 SKIP (reakcja zakończyła walkę, U16). 2. próba: 81 PASS, 11 FAIL, 12 SKIP, 10 N/A; FAIL = Rozszczepiony ×6 + Salwa ×2 + Przebijający + Długi pokaz (U17: teren) + `L1.TEMPO.ATTACK` (flaky) | 35 PASS, 0 FAIL, 27 SKIP (19 = ranga zastąpiona/wybór, 3 = poz. 17/18/20, KP manekina nieczytelne), 28 N/A (koszt/AP mierzone w runnerze) | U15 |
| 6 (Karlach) | sync czysty; rangi II: nośniki I zdjęte, spelle I → II, `AT_Split` zostaje w spellbooku; pula 4 | 54 PASS, 7 FAIL (U10 ×4, U11 ×3), 18 SKIP | 26 PASS, 0 FAIL | |
| 5 (Karlach) | sync czysty (+Wymierzony, Rozszczepiony, `AT_Unlock_L5`), pula 4 | 56 PASS, 8 FAIL (U10 ×4, U11 ×3, U12), 17 SKIP | 26 PASS, 0 FAIL | |
| 4 (Karlach) | sync czysty (+Szybkie sztuczki, Szybka ręka) | 38 PASS, 4 FAIL (U10, flaky), 19 SKIP; 1. próba poszła na Lae'zel | 13 PASS, 1 FAIL (U10) | gospodarz przełącza się na Lae'zel między komendami |
| 3 (Karlach; A Showman, B Długi pokaz) | sync czysty (+Tarcza, Strzał teleportujący, Showman, Długi pokaz); 1 FAIL = HOST_SYNC (znany) | 31 PASS, 1 FAIL (flaky `L2.VOLLEY.MOC`: drugi manekin bez obrażeń, strefa/pudło — obserwować), 19 SKIP | 5 PASS, 0 FAIL (powtórka na Karlach) | testy biorą postać, którą steruje gospodarz |
| 2 | (sync czysty: +AT_Unlock_L2, Salwa + 2 warianty, Krok w mroku; pula 2/2) | 20 PASS, 0 FAIL, 22 SKIP, 2 N/A | 5 PASS, 0 FAIL | Tricki po teście wracają do 2 (w trakcie spadają do −2, U2) |
| 1 (save po respecu) | 1360 PASS, 1 FAIL (HOST_SYNC, poprawka pkt 3 wyżej) | 16 PASS, 0 FAIL, 24 SKIP (wyższe poziomy) | 0/42 (wszystko od poz. 2+) | manekiny z nazwą „Manekin AT” w logu |

## Stan po zbiorczych poprawkach (build 2026-12-03 wieczór)
| # | Stan |
|---|---|
| 1–4 | w buildzie |
| T2, T3, T5 | zrobione: Tempo / Rytm (`AT_Showman`) / Mistrz ceremonii (`AT_ShieldOfTricks`, widoczna); opis wyboru A z pytaniem „Jak podtrzymujesz występ? Rytmem albo tempem.”; bez wzmianek o kolejnych poziomach („Na tym się nie kończy.”); EN analogicznie |
| T4 | Deszcz sztuczek i Mignięcie ukryte (nośnik `AT_Unlock_L2`); Mistrz ceremonii zostaje widoczny (decyzja autora) |
| T6 | Mistrz ceremonii i Podniesienie kurtyny: `GainTemporaryHitPoints(...)` zamiast gołych formuł (wzorzec SharedDev). Do sprawdzenia w grze |
| T1 | **otwarte**: tabelka „Akcja” pod wariantem wyboru wymaga wzorca vanilli (np. wybór z `AddSpells` w selektorze) — osobny krok |
| U1 | ścieżka `Resistances.AC` dodana (VERIFY przez `!at_snap`) |
| U2, U19 | runner po każdym przypadku przycina Tricki do 0..maks. |
| U3 | `watch`: rzuty w trakcie testu z werdyktem „n/d (test)” |
| U5 | kontenery Salwy i Rozdzierającej bez `IsLinkedSpellContainer` (wzorzec kontenerów zawsze otwierających listę: Duchowa broń, Zmiennokształtność). **Do sprawdzenia w grze** |
| U6 | **otwarte**: brak wzorca vanilli na rzut tylko dla wroga w spellu teleportu; sprawdzić w grze, co dokładnie pokazuje okno |
| U7 | rzut przed teleportem niewykonalny w danych (typ Teleportation zawsze przenosi); dodany zapas pozycji przy `UsingSpell`, więc cofnięcie po udanym rzucie działa także bez `UsingSpellOnTarget` |
| U9 | `!at_res tricks [N] | action | bonus` (też przez most) |
| U11 | test Rozszczepionego dolicza koszt bazowy odejmowany przez runner |
| U17 | runner: manekin > 1,5 m wyżej/niżej albo > 7 m od 1. → SKIP „teren” zamiast FAIL |
| U18 | to Tarcza liczy obniżenie Tricków przez test jako wydanie (artefakt testu) |
| U10, U12, U13, U15, U16, U20, U21 | otwarte (U13 znane ograniczenie; U20 czeka na wskazanie autora; U21 test ręczny) |
| U6, U7, U8 | **nieaktualne**: Strzał teleportujący usunięty (decyzja autora) |
| U13 | autor: Rozszczepiony zostaje w obecnym modelu (skoki silnika, dopłaty po łańcuchu) |
| U20 | zamknięte (autor) |

**Stan 2026-12-03 (autor, po buildzie z AT_Info_*):** T1 zrobione. U21 działa (Detonator, Odwrócenie uwagi). U10, U12, U16 przy następnym teście.
