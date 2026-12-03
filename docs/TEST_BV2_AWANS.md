# Test BV2-N: nowa postać, awans 1 → 20 (build 12, 2026-12-01 17:43; panel awansu v2)

Lista kontrolna testu pakietu „balans v2 + rdzeń” od tworzenia postaci. Zastępuje kolejność z sekcji BV2-B…BV2-D i BV2-P w `docs/TESTY_ZBIORCZE.md` (tamte mają stany sprzed buildu 11: Detonator 1 Trick, Strażnik „od razu ranga II”, Piercing o starych ID). **Wyniki zapisuje agent w `docs/TESTY_ZBIORCZE.md`, sekcja „BV2-N wyniki”.**

Oczekiwane wartości są z danych buildu 12 (`Progressions.lsx`, `tools/at_registry.json`, `Tests/Cases/BalansV2.lua`), nie z pamięci.

**Wynik każdego punktu jest jednoznaczny:** `OK` albo `FAIL` + screen (UI, tooltip, dziennik walki) albo log (`[AT]` z konsoli lub `AT_ScriptLog.txt`). Piszesz w czacie np. `L5 OK`, `L7.W2 FAIL` + screen. Punkt bez wyniku = niezaliczony.

Oznaczenia: **P** = panel awansu (screen panelu na każdym poziomie), **W** = walka, **A** = agent przez most (sam czyta wynik).

---

## 0. Przygotowanie (10 min)
1. **Mody:** Arrow Trickster = build 12 (`backup/ArrowTrickster_BV2_build12.pak`, zainstalowany 17:43), **UnlockLevelCurve** włączony (wysoko, pod GustavX; AT niżej). Duskblade włączony jak zawsze.
2. **Nowa gra** → kreator postaci → klasa **Arrow Trickster**. Łuk w ekwipunku startowym (sprawdź). Od poz. 10 potrzebny **sztylet w slocie broni do walki wręcz** (Detonator = teleport + cios sztyletem; bez sztyletu skill jest szary — to nie FAIL).
   - Alternatywa (gorsza): respec u Withersa na `AT_TEST_13` — panel 1–13 przejdziesz od razu, ale bez walk na poz. 1–12.
3. **L1.P — ekran kreatora (poz. 1)**, screen listy cech klasy. Oczekiwane: **Trik z ataku**, **Rozdzierająca strzała** (bez cyfry), **Atut sztukmistrza**, **Odskok** (Evasion), Triki (pula startowa 2). **Brak:** Strażnika mroku, Tempo, Szybkich sztuczek, Szybkiej ręki.
4. Po wejściu do gry (nautiloid, po pierwszym dialogu, bez walki): konsola SE `!at_bridge on`, w czacie: **„most włączony, stoję bezpiecznie na save'ie testowym”**. Zrób save `AT_BV2_L1`.
5. **A:** `at_sync` (oczekiwane: brak braków, brak nadmiaru), `at_test static` (oczekiwane FAIL 0; offline 792/0).
6. **XP na cały test:** w konsoli SE `server` (Enter), potem `Osi.AddExplorationExperience(Osi.GetHostCharacter(), 100000)`. Powtarzaj, gdy zabraknie XP. **Awansuj po jednym poziomie, dopiero gdy lista mówi „awans”** — awans można odłożyć, walki z poziomu N robisz przed kliknięciem awansu na N+1.

**Walki:** wrogów robi `!at_spawn 3` (3 manekiny 6–10 m przed Tobą, od razu walka; `!at_spawn 3 200` = więcej HP). Możesz wpisać sam w konsoli, albo agent przez most po Twoim „stoję bezpiecznie”. Po walce: `!at_spawn clear`. Przed walką: save `AT_BV2_L<N>`.

---

## Poziomy

| Poz. | P: co dochodzi (screen panelu) | Znika z pasywek / paska | Feat |
|---|---|---|---|
| 1 | Trik z ataku, Rozdzierająca strzała, Atut sztukmistrza, Odskok, Triki (pula) | — | nie |
| 2 | Tarcza ze sztuczek; **jedna** ramka „Akcje” z Salwą sztuczek i Krokiem w mroku | — | nie |
| 3 | Showman, **jeden** wpis Tempo: „Tempo I” | — | nie |
| 4 | As w rękawie, Szybkie sztuczki; **jedna** ramka „Akcje” ze Strzałą echa i Szybką ręką | — | **tak** |
| 5 | Wymierzony strzał, Drabinka zwrotów, skill **Rozszczepiony strzał**, Większa pula trików (+2) | — | nie |
| 6 | **tylko** Mistrzostwo trików II we właściwościach klasy, **bez** 6 ikon w „Akcjach”; opis = lista „skill: co nowego” | na pasku te same nazwy (bez cyfr), nowe wersje | nie |
| 7 | Cienisty łucznik, **Strażnik mroku** (bez cyfry) | — (Odskok zostaje, jest od 1) | nie |
| 8 | **Przebijający strzał** (bez cyfry) | — | **tak** |
| 9 | Znikający łucznik, skill Strzał teleportujący, Większa pula trików (+2) | — | nie |
| 10 | **Tempo II** (ikona szybkiego ruchu), skill **Detonator** | Tempo I | nie |
| 11 | **tylko** Mistrzostwo trików III, bez 7 ikon; opis = lista zmian 7 skilli (z Przebijającym strzałem) | Mistrzostwo II; na pasku nowe wersje, nazwy bez cyfr | nie |
| 12 | Baśniowa łowczyni | — | **tak** |
| 13 | **Strażnik mroku II** | Strażnik mroku | nie |
| 14 | Przepływ | — | nie |
| 15 | Długi pokaz (**bez** Detonatora II) | — | nie |
| 16 | Rozpęd | — | **NIE** (brak wyboru featu) |
| 17 | Ostatni trik, Większa pula trików (+2) | — | nie |
| 18 | Wielki pokaz | — | nie |
| 19 | **pusty** (żadnego wpisu, bez Detonatora III) | — | nie |
| 20 | skill **Wielki finał** (ikona bębna) | — | nie |

Na **każdym** poziomie (punkt `L<N>.P`): wpisy jak w tabeli, nic ponad to (szczególnie: **brak „Dodatkowej akcji”** na 10 i 20, brak featu poza 4/8/12), **nazwy skilli bez cyfr rang** (na pasku, w tooltipach i dzienniku; cyfry tylko w pasywkach ulepszeń: Mistrzostwo trików II/III, Strażnik mroku II, Tempo II, i w poziomach debuffów, np. Krwawa rana II), **ikony nie powtarzają się** między wpisami całej listy 1–20 (Showman = lutnia, Wielki finał = bęben). **Pula trików (5/9/17):** sprawdź, czy panel pokazuje ramkę jak „Zwiększono poziom zdrowia” (np. „Triki 2 → 4”). Zasób dostaje się tak samo jak punkty ki mnicha (`ActionResource(...,2,0)` w progresji, `ShowOnActionResourcePanel`), więc dla porównania zrób screen awansu mnicha 2 → 3 (ki). Mnich ma ramkę, a my nie → FAIL; mnich też nie → gra tego nie rysuje (zostaje wpis „Większa pula trików”). Wpisy puli na 5/9/17: zapisz, jaką nazwę i ikonę pokazuje gra (VERIFY, nie FAIL, jeśli nazwa „Większa pula trików” jest).

Po każdym awansie **A:** `at_sync` → oczekiwane czysto (brak braków i nadmiaru). Brak = FAIL (sync dołoży sam, ale panel nie zadziałał).

---

## Walki (kluczowe poziomy)

### L1.W — Trik z ataku, Lacerating (przed awansem na 2)
`!at_spawn 3`. W turze używaj **tylko zwykłego ataku łukiem** albo Laceratinga.
1. **Trafiony** zwykły atak → Tricki **+1**. Log: `tempo: zwykly atak ... -> +1 Trick`.
2. **Pudło** zwykłego ataku → **0** (dziennik walki pokazuje pudło).
3. Poza walką zwykły atak w manekina/obiekt → 0 (opcjonalnie).
4. **Lacerating** w cel, który już krwawi od Ciebie: koszt **1 Trick, bez zwrotu** (Tricki −1 netto). Log Laceratinga bez `RestoreResource`.
5. Na początku tury **brak** przyrostu Tempo (poz. 1–2 bez Tempo).

### L3.W — Tempo I (przed awansem na 4)
1. 1. tura walki: **+1** (log `tempo: ... first_turn`).
2. Koniec tury z **0** Tricków → na początku następnej **+3** (log `rank1_zero`); z **1+** → **+2** (`rank1_some`). Przy pełnej puli przyrost przycięty do maks. (nie FAIL).
3. Tura ze zwykłym atakiem: +1 za trafienie, a w **następnej** turze Tempo **0** (log `attack`).
4. **A:** `at_tempo`.

### L4.W — Echo I, Szybkie sztuczki (przed awansem na 5)
1. Strzała echa: powrót = **50%** obrażeń broni (dziennik walki: dwie pozycje, druga ≈ połowa).
2. Szybkie sztuczki włączone: skill za akcję bonusową + dopłata Tricków (pierwsze użycie +1). **A:** `at_quick`.

### L5.W — Splitting (przed awansem na 6)
1. Rozszczepiony strzał: koszt **akcja + 1 Trick** (tooltip i pasek), skoki jak dotąd.
2. Z Szybkimi sztuczkami: 1 + dopłata. **A:** `at_split`.

### L6.W — Echo II (przed awansem na 7)
1. Strzała echa (ranga II): powrót **75%**.
2. Rozdzierająca strzała ranga II (Krwawienie II) — nadal 1 Trick bez zwrotu.

### L7.W — Strażnik mroku (przed awansem na 8)
1. Przechwycenie (reakcja Strażnika) 2 razy w jednej walce: koszt **2**, potem **4** Tricki; trzecie niedostępne.
2. Przechwycenie **kasuje Tempo** w następnej turze (log `sentinel[...] ... (ranga 1)`). **A:** `at_sentinel`.

### L8.W — Przebijający strzał I (przed awansem na 9)
1. Koszt **akcja + 2 Tricki**; obrażenia = kość broni **+ mod Zr** (dziennik walki), rzut obronny na Siłę, losowy debuff + powalenie.
2. Nazwa na pasku i w tooltipie: „Przebijający strzał” (bez cyfry).

### L10.W — Tempo II i Detonator (przed awansem na 11; najważniejsza walka)
`!at_spawn 3 200`. Na wroga A nałóż 3–4 Twoje debuffy, w tym **Krwawienie II** (Lacerating II) i **Truciznę I**.
1. **Tempo II:** koniec tury z 0 → **+2**, z 1+ → **+1** (log `zero` / `some`); pasek ruchu **+3 m**; na pasku **1 akcja**.
2. **Detonator — koszt:** **3 Tricki**, **akcja i akcja bonusowa zostają** (pasek po użyciu). W cieniu też 3 (Cienisty łucznik nie zniża).
3. **Zasięg 12 m** (teleport do celu): z 13+ m nie da się wycelować. Sztylet w slocie wręcz.
4. **Obrażenia:** **2k10 za każdy Twój debuff, bez limitu** + Moc (log `detonator: cios, debuffy N (bez limitu) -> AT_DETO_D10_N + Moc`), **bez przeskoku** na innych wrogów.
5. **Tiki DoT-ów od razu:** w dzienniku osobne obrażenia Krwawienia (cięte) i Trucizny (trucizna), kości = tik × pozostałe tury (np. Krwawienie II z 2 turami = 4k4). Log `detonator: tury DoT-ow: AT_BLEEDING_II osi=X ent=Y -> Z`. Zapisz `osi`/`ent` (VERIFY przesunięcia o 1). Potem Twoje debuffy na A **znikają**.
6. **Raz na walkę:** drugi Detonator w tej walce zablokowany; w nowej walce znowu dostępny.
7. **A:** `at_deto`, `at_tempo`.

### L11.W — Echo III, Przebijający II (przed awansem na 12)
1. Strzała echa (ranga III): powrót **100%** + wybuch 4 m.
2. Przebijający strzał (ranga II): przy nieudanym rzucie także przygwożdżenie; + mod Zr.

### L13.W — Strażnik mroku II, Moc (przed awansem na 14)
1. Tooltip Atutu sztukmistrza: Moc **3k4** (połowa 1k4).
2. Strażnik II: 5 przechwyceń w jednej walce, koszt **2 → 3 → 6 → 10 → 15**, w nowej rundzie **bez powrotu** do 2; **nie** kasuje Tempo. Po walce znowu od 2. **A:** `at_sentinel`.
3. Znikający łucznik: **raz na walkę** (drugie obrażenia: brak pytania o reakcję).

### L16.W — Rozpęd (przed awansem na 17)
1. Skill przyspieszony (Szybkie sztuczki): obrażenia broni **−1k8** (dziennik), status „Rozpęd” na portrecie.
2. Skill za akcję w tej samej turze: **bez kary** (status znika przy jego rzucie).
3. Moc i tiki bez kary. Skoki Splittinga **mogą** mieć karę (decyzja autora: OK).
4. **A:** `at_quick`.

### L20.W — Wielki finał (koniec)
1. Pasek: **1 akcja** (brak drugiej).
2. Wielki finał: 4 przyspieszone skille z dopłatą **0**, **bez kary Rozpędu**; piąte użycie dopłata 8. **A:** `at_finale`, `at_quick`.
3. Salwa: rzut k20 na debuff **bez ułatwienia** (log `debuffroll[AT_DREQ_...]: ... k20: N vs 7`, jedna kość); Lacerating nadal 2 × k20.

## Koniec
**A:** `at_sync` (czysto), `at_test static` (FAIL 0), `at_turn log`. Agent wpisuje wynik do `docs/TESTY_ZBIORCZE.md` (BV2-N wyniki) i `decyzje_i_zmiany.md`. FAIL-e naprawiane dopiero po Twojej decyzji (`check_mod` PASS → build).

## FAIL-e: teraz czy przy przebudowie
Po testach BV2 klasa będzie budowana od zera (decyzja autora 2026-12-01; save'ów z AT brak, nowe UUID niczego nie psują). Przy każdym FAIL-u agent ocenia go i daje do wyboru: **(a) poprawić teraz** (`check_mod` PASS → build) albo **(b) odłożyć na przebudowę**. Opcja (b) dotyczy zwłaszcza szkieletu klasy, ekwipunku, progresji i resztek po klasie-wzorcu. Odłożone trafiają do listy poniżej.

## Do przebudowy
| # | Co | Skąd | Uwagi |
|---|---|---|---|
| R1 | Ekwipunek startowy: **długi łuk + sztylet**. Dziś `Stats/Generated/Equipment.txt` (`EQP_CC_AT_ArrowTrickster`) ma 2× `WPN_Longbow` (linie 4 i 6, drugi ląduje w plecaku) i `WPN_Rapier` (linia 8) | uwaga autora 2026-12-01 | W tym teście sztylet trzeba skądś wziąć (np. z nautiloidu), zanim dojdziesz do poz. 10 |
| R2 | Rangi jak w Nightbringerze do końca: **jeden spell na skill** (stałe ID, działanie zależne od rangi warunkiem w spellu, np. `IF(HasPassive('AT_Ranks_II'))`; wzorzec `Target_SummonNightEye_NB438`), bez podmiany spelli na pasku; ulepszenia jako pasywki z opisem „co nowego”. Build 12 robi to tylko w UI (nazwy bez cyfr, jedna pasywka ulepszenia) | decyzja autora 2026-12-01 (panel) | Dotyka list Ace / Szybkich sztuczek / rejestru (SpellId wariantów rang) |
| R3 | **Dodatkowy feat** (wzmocnienie cech): w BG3 ekstra feat ma wojownik na 6 i łotrzyk na 10 (łotrzyk 4/8/10/12). AT dziś 4/8/12 | uwaga autora 2026-12-01 | Decyzja: który poziom |
| R4 | **Mniej wpisów na poziom** (uwaga autora: w klasach vanilli nowa zdolność co kilka poziomów, AT daje coś na każdym; zgodność z D&D 5e). Część poziomów może dawać tylko wzrost zasobu albo rangi | uwaga autora 2026-12-01 | Do planu przebudowy |
| R5 | **Kontenery skilli (Rozdzierająca strzała, Salwa sztuczek, inne z wariantami)**: dziś klik w ikonę kontenera bez wyboru wariantu wykonuje **zwykły atak** (kontener dziedziczy po `Projectile_MainHandAttack`, `AT_Lacerating_Base`, `Spell_Projectile.txt:11`), a nie skill. Ma być: klik **tylko otwiera listę wariantów** i blokuje użycie, skill rzuca się dopiero po wyborze wariantu z kontenera | uwaga autora 2026-12-01 (test L3, mylące: autor myślał, że używa Rozdzierającej strzały, a atakował zwykłym atakiem) | Dotyczy też Salwy. Do sprawdzenia, jak robi to Nightbringer / vanilla (kontener bez własnego efektu, bez `using` ataku) |
| R6 | **Tempo: strata +1 w 2. turze** w walce, w której pierwszy `TurnStarted` postaci wyprzedza `EnteredCombat` (potwierdzone: Duergarka po własnym ataku, Karlach przy `at_spawn`, 20 ms): `TurnStarted` przychodzi przed `EnteredCombat`, a `Tempo.lua:285` zeruje stan na `first=true`, więc tura #2 liczy się jako `first` (+1) zamiast `flow_some` (+2) / `flow_zero` (+3) | test L3.W2, `AT_TempoLog.json` t=942684722 | Decyzja (a) poprawić teraz / (b) przebudowa: autor jeszcze nie wybrał; domyślnie tutaj jako (b) |
| R7 | **Panel awansu poz. 5: dwie ramki „Akcje”** (Wymierzony strzał jako pasywka + Rozszczepiony strzał z listy `AddSpells`). Ma być jedna ramka; poz. 2 i 4 już są scalone (`AT_Unlock_L2/L4`) | uwaga autora 2026-12-01 | Scalenie jak na 2 i 4 albo jeden z dwóch wpisów bez ramki |
| R8 | **Echo II: powrót 75% zadaje 0 obrażeń** (dziennik walki bez obrażeń). Podejrzana formuła `MainRangedWeapon/2+(MainRangedWeapon/2)/2` w `AT_Echo_Return_II` (`Spell_Shout.txt:110`; vanilla tylko `/2`). **Echo III też zadaje 0 (test L11.W1)**; wzór `/2+(…)/2` nie jest jedyną przyczyną (III go nie używa); wspólne: zegary `AT_ECHO_OWNER_II/III` | test L6.W1, L11.W1 | Autor: odkładamy (b), 2026-12-01 |
| R9 (niski priorytet, korekta autora: reakcja działa, brak okienka przy 0 Tricków był poprawny) | **Strażnik mroku: monit reakcji może pokazywać koszt 2 także dla kolejnych przechwyceń** (rzeczywisty 4, później 3/6/10/15); dopłata Lua jest pobierana po fakcie bez ostrzeżenia (`Sentinel.lua:32`). Koszt widoczny i jego blokada mają być w danych (decyzja autora 1): statusy progowe `AT_SENTINEL_NEXT_N` / koszt przerwania zależny od progu | test L7.W3, uwaga autora 2026-12-01 | Rozważyć osobne przerwania na próg albo `ModifyUseCosts` na statusie progu |
| R10 | **Strażnik mroku: reakcja tylko z bliska (~2 m)** mimo `Conditions` do 18 m i `Nearby;Far` (`Interrupt.txt:22-24`); przy 5 Trickach seria ataków wrogów na sojuszników bez monitu, działa dopiero obok. **L13: niespójne także z bliska (ten sam atak raz tak, raz nie)**, prawdopodobne wpływy: próg Tricków (`AT_SENTINEL_NEXT_N`), `Counterspell()`, kilku obserwatorów, brak diagnostyki odmów | test L7.W4 (powtórka), autor 2026-12-01; **decyzja (a)/(b): odłożona, do sprawdzenia** (autor 2026-12-01) | Sprawdzić `ObserverPosition`/zakres kontekstu i wzorce vanilli (np. interrupty obronne z zasięgiem) |
| R11 (pomysł, nie decyzja) | **Wskaźnik Tempa**: status na portrecie pokazujący, czy Tempo jest aktywne (jak Tarcza ze sztuczek / znacznik „w cieniu”). Warianty: (1) status „Tempo aktywne” na turę, gdy przyrost zadziałał (tooltip: ile Tricków dało); (2) status „Tempo wstrzymane” po zwykłym ataku lub Strażniku (kasują następny przyrost); (3) tylko napis nad głową jak `AT_SENTINEL_TXT`; (4) **pomysł autora: zmiana koloru Tricków** (fioletowy = Tempo nie działa, złoty = działa); VERIFY, czy UI pozwala zmienić kolor zasobu w locie (kolor jest w definicji zasobu, więc może wymagać drugiego zasobu/ikony) | autor 2026-12-01 (L10) | Szkielet statusu w danych, nadawanie w Lua (`Tempo.lua`); do wyboru wariant |
| R12 (pomysł, nie decyzja) | **Detonator trudniejszy do użycia**: zmienić warunek dostępności (dziś wystarcza cel z moim debuffem, w logu `gotowy do detonacji ... 2 debuffy (nalozony AT_PRONE)`). Autor wymienia pulę debuffów: Płonięcie, Krwawienie, Kwas, Powalenie, Trucizna, Niedola, Okulawienie, Odsłonięcie; sens: wymagać np. 2–3 różnych albo konkretnych (do doprecyzowania, autor: „do zrobienia w przyszłości”) | autor 2026-12-01 (L11) | Nie wdrażać; wariant wybrać przy przebudowie |
| R13 | **Rozpęd usunięty z klasy (poz. 16); zamiast niego feat na 16.** Dotyka: progresji 16, rejestru, testów (`ST` Rozpędu, `at_quick`), konceptu (Szybkie sztuczki od 16 „1/1/2/4/8 i −1k8”), opisów Mistrzostwa/Wielkiego finału („bez kary Rozpędu”) | decyzja autora 2026-12-01 | Do planu przebudowy; ma też związek z R3 (dodatkowy feat) |
| R14 | **Salwa sztuczek do osłabienia** (autor, koniec testu L20): w logu AoE nakłada po jednym rzucie k20 na każdy z 5 celów naraz; do ustalenia, co osłabić (liczba celów, szansa debuffa, koszt) | autor 2026-12-01 | Pomysł, nie decyzja |
| R15 | **Strażnik mroku II usunięty, zostaje tylko Strażnik mroku I** (zamiast dwóch rang) | decyzja autora 2026-12-01 (koniec testu) | Dotyka progresji 7/13, rejestru, `Sentinel.lua` (rangi, koszty 2/3/6/10/15), testów, opisu i ikon; zamyka też sprawę nazwy „Strażnik mroku II” i część R10 (kolejne progi kosztów) |
| R16 | **Wielki finał: nowa tabela dopłat** wg autora: pierwsze **3 darmowe**, **4. z dopłatą niższą niż normalna**, potem „normalnie”, potem **4**, potem **8** (zapis autora; dokładne liczby do doprecyzowania przy projektowaniu) | decyzja autora 2026-12-01 | Dziś: 4 darmowe, 5. za 8 (`TurnCounter.lua` QuickCost, `GrandFinale.lua`) |
| R17 | **Detonator: zasięg 12 m zostaje; bonus ruchu Tempa II (+3 m) jest, autor nie wie, czy potrzebny** | uwaga autora 2026-12-01 | Pomysł, nie decyzja: oddzielić Tempo od ruchu (osobna decyzja przy przebudowie) |

## Potwierdzone przez autora
- **Detonator bez akcji bonusowej** (2026-12-01): koszt tylko 3 Tricki, akcja i bonusowa zostają.
