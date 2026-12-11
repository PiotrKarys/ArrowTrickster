# Checklista testu w grze (progresja v6)

Stan na 2026-12-10 (pola wyczyszczone przed następnym testem; wyniki poprzedniego testu z 2026-12-04: `docs/archiwum/testy/TEST_2026-12-04_UWAGI.md`). Nazwy z loca PL (jak w grze, mapa nazw w koncepcie), w nawiasach ID/komendy; liczby balansu jako klucz (wartość) z `tools/balans.json` (pilnuje `check_mod`). Zasada: w trakcie testu nic nie poprawiamy, uwagi zbieramy, jeden build na końcu. Komendy w konsoli SE z `!` (np. `!at_test static`). Gdy działa most, część wysyła agent sam; przed komendami z manekinami (`live`, `combo`, `at_spawn`) napisz w czacie „stoję bezpiecznie na save'ie testowym”.

## A. Przygotowanie
- [ ] Gra **wyłączona**. Build **testowy**: `powershell -File build.ps1` (bramka `check_mod`). Nie `-Release`: w wydaniu nie ma logów `[AT]`, mostu ani `!at_test` (punkt F/D5).
- [ ] Mod Manager: Arrow Trickster + UnlockLevelCurve (poz. 13–20); **brak starego paku `ArrowTrickster_old`**.
- [ ] `bin\ScriptExtenderSettings.json`: `CreateConsole: true` (wzór: `tools/se/`).
- [ ] Nowa postać z kreatora: klasa „Sztukmistrz łuku”, Zr i Cha wysokie (premia do puli: +1 za każde 4 pkt sumy modyfikatorów). Save testowy `AT_TEST_NEW`.
- [ ] `!at_bridge on` (agent: `bridge.py status`). `!at_test static`: oczekiwane FAIL 0 (offline 2026-12-10: PASS 1324, SKIP 2; w grze liczby zależą od poziomu postaci).
- [ ] Przed walkami: `!at_watch on` (koszt i blokada każdego rzutu w `AT_WatchLog.json`).

Uwaga: walki w prologu i na statku są **skryptowane**. Tempo +3/+2 na starcie (walka otwarta własnym atakiem, R6) da się sprawdzić dopiero po wyjściu ze statku. Walka dołączona do cudzej: `!at_turn`.

## Automatyczny przebieg (most + `tools/live_suite.py`, 2026-12-11)
Autor:
- [ ] Build testowy zainstalowany, gra włączona, save testowy wczytany (postać AT poza walką i dialogiem, wolne miejsce przed postacią na 3 manekiny).
- [ ] W konsoli SE `!at_bridge on`.
- [ ] W czacie: „most włączony” (agent puszcza tylko obs + static) albo „safe” (stoisz bezpiecznie na save'ie testowym: agent puszcza też state/live/combo z manekinami).

Agent:
- [ ] `python -I tools/live_suite.py` (bez zgody na manekiny): `at_bridge status` → `!at_obs` (zrzut stanu do `AT_Obs.json`, ostrzeżenia spójności) → `at_test static`.
- [ ] Po „safe”: `python -I tools/live_suite.py --safe` (obs, static, state, live, combo; sam `L6`: `--tiers live,combo --filter L6`). Raport `tmp/live/raport_<data_godz>.md` + `.json`, kopie plików gry w `tmp/live/<data_godz>/`.
- [ ] W raporcie: FAIL z liniami logu, SKIP z powodem (część to punkty ręczne niżej), sekcja „Surowe pomiary” (ruch na starcie tury z Gwoździem i bez, warstwy kosztu przy Ukłonie, bis, Porażenie, Teleport), porównanie z poprzednim przebiegiem.

Przypadki `L6.*` (`Tests/Cases/LiveEngine.lua`) i co zostaje ręczne:
- `L6.MOVE` ruch po Gwoździu I/II/III (decyzja autora 2026-12-11, `docs/plan/nocne_ruch_diagnoza.md`): `.NO_STATUS` brak AT_AIMED_ROOTED/SLOWED, `.MAX` maksimum bez zmian, `.CUR` bieżący = przed − 3 m, `.NEXT` pełny ruch na starcie następnej tury. `Osi.UseSpell` może nie pobierać ruchu (`.CUR` = SKIP): **ręcznie** sprawdź ruch po zwykłym Gwoździu z paska (9 m/9 m -> 6 m/9 m).
- `L6.BOW_ZERO` Ukłon przy 0 Trików (akcja dostępna / zużyta): warstwy kosztu i rzut przez silnik. **Ręcznie:** czy skill jest aktywny na pasku po Ukłonie przy 0 Trików (UseSpell omija koszt i warunki, stanu przycisku nie widać z serwera).
- `L6.ENCORE` bis Wielkiego finału: cel niegotowy (2 DoT + Zguba) bez bisu, gotowy (3 DoT) z darmowym Prestiżem.
- `L6.AIMED_KILL` zabójstwo Gwoździem: cooldown zdjęty (tryb remove), ruch po resecie i po drugim rzucie. N/A = UseSpell nie zapisał cooldownu: **ręcznie** drugi Gwóźdź w turze po zabójstwie.
- `L6.SHOCK` Porażenie z premią do rzutu obronnego +30/-30: zdany bez efektu, rozbrojenie manekina z bronią (miecz z `TemplateAddTo` + `Equip`; SKIP = manekin nie przyjął broni: **ręcznie** G2), utrudnienie bez broni, zapas Lua z wymuszonym k20.
- `L6.CORROSION` (kara KP poziomu I), `L6.MAIM` (Okaleczenie: tury z kubka, przedłużenie), `L6.OVATION` (Owacja na stojąco albo odmowa przy Tempie), `L6.CURTAIN` (Podniesienie kurtyny z Oklasków: odblokowanie i rzut), `L6.FASTHANDS` (poz. 6+: akcje dodatkowe maks. ≥ 2).
- `L6.TELE` Teleportujący strzał (spell nadawany i zdejmowany przez test, ST 1 i 99 przez `Teleporting.ApplyDC`, reset w sprzątaniu): SKIP „brak przeniesienia” = `Osi.UseSpell` z celem-znacznikiem nie wykonuje przeniesienia; wtedy **ręcznie** P1/P3 z sekcji T.
- `L6.ACE_MISS` As w rękawie ze statusem pudła `AT_TEST_MISS`: pudło → znacznik, trafienie → zwrot.

Przypadki `L7.*` (`Tests/Cases/LiveL7.lua`, zmiany z 2026-12-11; sam `L7`: `--filter L7`, tiery static, state, live) i co zostaje ręczne:
- `L7.DOT_GROUPS` (static): każda rodzina DoT z rejestru (Krwawienie, Zatrucie, Rozżarzenie, Zguba, Korozja, Porażenie, Okaleczenie) ma `SG_Condition`; `AT_VANISHED` w `SG_Invisible`, z `Skill(Stealth, VANISH_STEALTH_BONUS)` i `RemoveEvents` tylko OnCombatEnded (atak i szkodliwy czar zdejmuje Lua, `Vanish.Breaks`; poprawka po teście 11.12: z OnSpellCast status znikał po 66 ms).
- `L7.AIMED_MOVE` (static): Gwóźdź = `Movement:COST_AIMED_MOVEMENT` w `UseCosts`, puste statusy zgodności. Zachowanie w grze (ruch przed/po, maks. bez zmian, brak statusów) mierzy `L6.MOVE` (bez dublowania).
- `L7.TELE_PROG` (state): postać poz. ≥ 9 ma `AT_Teleporting` w spellbooku (Osi i `entity.SpellBook`); poniżej 9 SKIP. FAIL = zapis sprzed zmiany progresji: `!at_sync`, awans albo respec. `!at_obs` ostrzega o tym samym.
- `L7.PENALTY` (state): dane `AT_Moc` (RollBonus −1 z balansu) i boost od `AT_Moc` w encji (`BoostsContainer`, VERIFY nazwa typu boostu warunkowego). SKIP „brak boostu w liście” jest dopuszczalny. **Ręcznie:** modyfikator testu ataku w dzienniku walki: Rozdanie/Gwóźdź ma o 1 mniej niż zwykły atak (rzutu nie czyta serwer).
- `L7.VANISH` (live): `AT_VANISHED` nałożony jak przez `AT_Vanish_Step`: status, tury ≤ VANISH_TURNS, grupa SG_Invisible (`Osi.HasActiveStatusWithGroup`, VERIFY), boost Stealth w encji (VERIFY; SKIP = format boostu niepotwierdzony, wtedy dane z `L7.DOT_GROUPS`), teleport 3 m od atakującego (SKIP gdy `Vanish.Stats` bez teleportu); nieszkodliwy czar (Przetasowanie) zostawia status, atak skillem zdejmuje. **Ręcznie:** zdjęcie statusu na końcu walki (`.COMBAT_END` zawsze SKIP: runner nie kończy walki w środku przebiegu), wykrycie przez wroga tylko na nat. 20, prawdziwa reakcja z paska (Interrupt) zamiast symulacji.
- `L7.BRAVADO` (live): Przetasowanie II/III (`UseSpell`) nakłada `AT_SLEIGHT_CHEER` na postać (tury ≤ SLEIGHT_CHEER_TURNS) i sojuszników w SLEIGHT_CHEER_RADIUS, nie na wroga. Ranga I = SKIP; brak sojusznika w promieniu = SKIP (test nie przesuwa drużyny). **Ręcznie:** premia 1k4 do własnego rzutu ataku w walce i opis statusu „Brawura”/„Bravado” w UI.
- `!at_obs` ma nowe sekcje `vanish` (status, tury, grupa, boosty Stealth), `skillPenalty` (boosty od `AT_Moc`) i ostrzeżenia: poz. ≥ 9 bez `AT_Teleporting`, `AT_VANISHED` poza walką lub ponad VANISH_TURNS, brak `AT_Moc`.

## B. Poziomy
Po **każdym** awansie: `!at_sync` (suchy przebieg, ma być czysty) i zapis; potem automaty `!at_test state`, `static`, `live --safe`, `combo --safe`. Kolejność: 1 → 3 → 5 → 7 → 8 → 10 → 11 → 20.

### Poziom 1
- [ ] Ekwipunek: krótki łuk + sztylet, łuk zakładany ręcznie (AutoEquip usunięty, `initialweaponset` nie wkłada łuku do ręki).
- [ ] Panel: Triki (pula `TRICKS_PER_LEVEL` (3) + premia), Trik z ataku, Atut (z Asem w rękawie w opisie, bez osobnej pasywki — W1 zamknięte), Odskok; Rozdanie na pasku, pasek Tricków.
- [ ] Klik w Rozdanie tylko otwiera 4 warianty (Krwawienie, Zatrucie, Rozżarzenie, Zguba), bez zwykłego ataku.
- [ ] Wariant kosztuje `COST_LACERATING` (1) Trik (`OK` w watch); rzut triku 2×k20 od `K20_DEBUFF_DC` (7); nad celem nazwa efektu albo „Odparte”. `!at_droll`
- [ ] Kubek: +`CUP_ADD_TURNS` (1) tura na nałożenie, przy `CUP_LEVEL_UP_TURNS` (5) turach stopień w górę i czas `CUP_RESET_TURNS` (2); na V maks. `CUP_MAX_TURNS` (4) tury.
- [ ] Atut (Moc): obrażenia przy trafieniu celu z dowolnym moim efektem, brak w pierwszym strzale w czysty cel i przy zwykłym ataku. Do potwierdzenia licznikiem: `!at_moc`.
- [ ] As w rękawie: pudło → znacznik i ułatwienie; trafienie celu ze znacznikiem i moim efektem → +1 Trik. `!at_ace`
- [ ] Trik z ataku: +1 za trafienie zwykłym atakiem, raz na rundę.
- [ ] Tooltip kości Rozdania = obrażenia w dzienniku walki.
- [ ] Walka dołączona do cudzej nie psuje liczników. `!at_turn`
- [ ] Otwarte uwagi: W2 (rzut triku niewidoczny w dzienniku walki), U20 (komórka „Sztuczki” na pasku).

### Poziom 2 i 3
- [ ] Deszcz sztuczek: `COST_VOLLEY` (2) Tricki, obszar `VOLLEY_AREA_RADIUS` (3) m, warianty Krwawa mgła / Zgnilizna / Krwawy żar; 2–3 strzały po 1k4, 2. i 3. z własnym rzutem na trafienie (KP z karty celu), rzut triku k20 od `K20_VOLLEY_DC` (10). `!at_volley`
- [ ] Mignięcie (akcja dodatkowa; kolejne w turze za `STEP_EXTRA_COST` (2) Tricki). `!at_step`
- [ ] Dwa wybory naraz: Styl występu (Tempo / Rytm) i Numer sceniczny (Oklaski / Bis; Oklaski dają zdolność Podniesienie kurtyny); ekran awansu, Ukłon na pasku.
- [ ] Mistrz ceremonii: tymczasowe PW za wydane Triki, limit 3 × poziom. `!at_shield`
- [ ] Tempo: +3/+2 Tricki na starcie tury (po wyjściu ze statku). `!at_tempo`
- [ ] Bis: kubek +2 tury na nałożenie `!at_longshow`; Ukłon: akcja dodatkowa, raz na walkę, następna zdolność bez Tricków (nie Prestiż ani Gwóźdź programu I–III; Gwóźdź płaci normalnie i nie zużywa Ukłonu), nie obniża dopłaty Mignięcia. `!at_bow`
- [ ] Inne opcje (przy drugim przejściu lub na 9): Rytm `!at_show`; Oklaski (zabójstwo celu z moim efektem: +1 Trik, raz na rundę) `!at_audience` i ich zdolność Podniesienie kurtyny (2 Triki, raz na walkę, PW poza limitem Tarczy) `!at_shield curtain`.
- Otwarte uwagi: V2 (test `L2.VOLLEY3.DOTS` przy Bisie), V3 (strzały Deszczu niewidoczne), V4 (opóźnienie Mignięcia).

### Poziom 4 i 5
- [ ] Szybkie sztuczki: przełącznik, zdolność bez akcji za dopłatę rosnącą w turze. Dopłaty `QUICK_COSTS` (1/2/4/8) do potwierdzenia ręcznie (przełącznik + 3 zdolności, `!at_watch`: 1/2/4) — V6. `!at_quick`
- [ ] Poz. 5: Mistrzostwo trików I, w oknie awansu dwie akcje obok siebie: Gwóźdź programu i Przetasowanie. Pula 2 × `TRICKS_PER_LEVEL` (3) + premia.
- [ ] Seria (poz. 4, `AT_Split`): odbicia do 5 celów w promieniu `SPLIT_HOP_RADIUS` (9) m, dopłaty `SPLIT_HOP_COSTS` (0/1/2/2/0), przeniesienie efektu z 1. celu przy k20 ≥ `K20_SPLIT_CARRY_DC` (10) (jeden rzut, bez ułatwienia), napis rzutu nad celem skoku; log `split#2`. `!at_split`, `!at_droll`
- [ ] Seria a martwy cel (P4, 2026-12-10): skok pomija trupa (`not Dead()`); cel zabity w trakcie łańcucha nie dostaje obrażeń ani Atutu. `!at_split`
- [ ] Gwóźdź programu (I): `COST_AIMED` (2) Tricki + `COST_AIMED_MOVEMENT` (3) m ruchu, stałe `SKILL_ATTACK_PENALTY` (-1) do trafienia na każdej randze (bez kary rangi I); ruch bieżący po rzucie = przed − 3 m, maksimum bez zmian (np. 9 m/9 m -> 6 m/9 m), brak statusów ruchu na postaci, następna tura od pełnego ruchu; tooltip: zakres obrażeń + wzór.
- [ ] Przetasowanie (I): akcja dodatkowa, odzyskanie Tricków.
- Otwarte uwagi: V5 (`L2.VOLLEY.MOC`), V6 (`C.QUICK_X.*.COUNTED`).

### Poziom 7
- [ ] Gwóźdź programu, zabójstwo (domyślnie tryb `remove`, decyzja 2026-12-11): po zabójstwie skill znów dostępny w tej samej turze; log „cooldown zdjety (..., tryb remove)”. Uwaga: skill kosztuje 3 m bieżącego ruchu (nie zabiera maksimum), więc ponowny rzut wymaga co najmniej 3 m ruchu.
- [ ] Mistrzostwo trików II: Gwóźdź programu i Przetasowanie w randze II, ranga I znika z paska, nazwa bez cyfr.
- [ ] Zgaszone światło: widzenie w ciemności, znacznik cienia; w osłonie zdolności o `SHADOW_DISCOUNT` (1) Trik tańsze, kolejne Mignięcie za 1 (`AT_IN_SHADOW`). `!at_shadow`

### Poziom 8
- [ ] Przebicie: linia `PIERCING_RANGE` (20) m, `COST_PIERCING` (2) Tricki, rzut obronny na Siłę; oblany → powalenie zawsze, losowy efekt przy k20 ≥ `K20_PIERCING_DC` (10) (napis nad celem). `!at_piercing`
- [ ] Owacja na stojąco (drabinka): krytyk, zabójstwo i `SHOW_FINALE_AT` (4) różne zdolności w turze (także bez Rytmu) zwracają akcję, potem akcję dodatkową, potem Trik. `!at_ladder`

### Poziom 9
- [ ] Pula 3 × `TRICKS_PER_LEVEL` (3) + premia; druga opcja Stylu występu (Rytm, jeśli wzięte Tempo) i drugi Numer sceniczny (druga z 2 opcji: Oklaski i Bis).

### Poziom 10
- [ ] Prestiż (`AT_Detonator`, `COST_DETONATOR` (3) Tricki): znacznik „Gotowy do detonacji” dopiero przy Krwawieniu + Zatruciu + Rozżarzeniu; teleport i cios (sztylet w głównej ręce), wszystkie pozostałe obrażenia naraz; zabójstwo zwraca 3 Tricki; Bis nie dokłada tiku. `!at_deto`
- [ ] Podsumowanie tury (2026-12-10, build testowy): na koniec tury w dzienniku walki i nad głową tekst „Tura: wydane Triki X, odzyskane Y; Rytm Z (najdłuższy W); Tempo w następnej turze +N”, liczby zgodne z turą; jeśli widać tylko „Podsumowanie tury”, podmiana tekstu z serwera nie działa (zgłoś). `!at_summary`
- [ ] Ślad Prestiżu: w buildzie testowym linie „deto-trace” w logu; w wydaniu (`-Release`) brak.
- [ ] Prestiż raz na turę (2026-12-10): w następnej turze tej samej walki znów dostępny; dwa użycia w jednej walce rozliczają się niezależnie (cios, czyszczenie efektów); zwrot za zabójstwo najwyżej raz na rundę (drugie zabójstwo w tej samej rundzie bez zwrotu, log „zwrot juz w tej rundzie”). `!at_deto`
- [ ] Odwrócenie uwagi (`AT_Sentinel`, przełącznik): przechwycenie ataku na sojusznika za `SENTINEL_COSTS` (2/4) Tricki; zdejmuje z atakującego **wszystkie** moje efekty (decyzja autora). `!at_sentinel`

### Poziom 11
- [ ] Mistrzostwo trików III: rangi III Gwoździa programu i Przetasowania, ranga II znika.

### Poziom 12–20 (UnlockLevelCurve)
- [ ] 12 Sokole oko (krytyk 19–20); 13 brak wyboru (Numer sceniczny tylko na 3 i 9); 14 Wyparowanie (reakcja: niewidzialność i odskok po trafieniu, raz na walkę; szczegóły: sekcja V) `!at_vanish`; 17 Podwinięte rękawy (tura bez Tricków: ułatwienie na pierwszą zdolność) `!at_lasttrick`, pula 8 + premia; 18 Wielki pokaz (Cha do obrażeń po 4 zdolnościach w Show).
- [ ] 20 Wielki finał: `FINALE_FREE_USES` (3) Szybkie sztuczki bez dopłaty w turze, potem `FINALE_COSTS` (1/4/8). `!at_finale`
- [ ] 20 Wielki finał przy WOLNEJ akcji (wariant B, autor 2026-12-11; test w grze: ustaw akcję wolną, nie zużywaj jej): rzuć Wielki finał (akcja dodatkowa), potem 3 zdolności z listy Szybkich sztuczek (np. Rozdanie, Deszcz, Seria): każda świeci się jak wariant Szybkich sztuczek, nie zużywa akcji (pasek akcji zostaje) i kosztuje tylko bazę w Trickach; `!at_quick` pokazuje „prog nalozony przy akcji 0: true” i status `AT_QUICK_COST_0`. 4. zdolność przy wolnej akcji: zwykły koszt akcji (bez dopłaty, bez liczenia); po zużyciu akcji kolejne z dopłatą 1, 4, 8. Dodatkowo w Zgaszonym świetle (cień): 3 darmowe użycia przy wolnej akcji z obniżką Trików (2 -> 1, 3 -> 2) i bez akcji; po 3. użyciu zniżka cienia przy wolnej akcji wraca (AT_IN_SHADOW). Z Ukłonem: Ukłon wygrywa (bez dopłaty, licznik nie rośnie). VERIFY: `IF(...)` w Boosts po zmianie progu (odświeżenie AT_IN_SHADOW), brak podwójnych wariantów (log gry, brak błędu stats).
- [ ] Prestiż, teleport za plecy (poprawka 2026-12-10): postać ląduje za plecami celu względem kierunku, w który cel patrzy, ok. 2 m, twarzą do celu, i nie robi kroku przed ciosem (ślad „deto-trace”: obrót celu, strona `facing`/zapas `behind`, odległość do celu stała). Porównanie: `!at_deto tp behind` (druga strona celu niż postać), `!at_deto tp facing` (domyślnie).
- [ ] 20 Wielki finał, bis (2026-12-10): po 3. darmowym użyciu (ok. 1,5 s po skillu) darmowy Prestiż tylko we wroga gotowego do detonacji (znacznik „Gotowy do detonacji”, 3 z 5 rodzin; decyzja 2026-12-11) w zasięgu, z największą liczbą efektów: teleport, cios, detonacja; Triki i cooldown Prestiżu bez zmian; bez gotowego wroga bis nie odpala (log „bis - brak wroga gotowego do detonacji”). Drugi bis w tym samym finale się nie zdarza.
- [ ] `!at_test live --safe` + `!at_test combo --safe` jeszcze raz na 20.

## C. Logi
Folder: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`
- `AT_ScriptLog.txt` — wszystko `[AT]` (zawsze pierwszy).
- `AT_TestReport.json` — wynik `at_test`; `AT_CmdResult.json` — odpowiedź mostu.
- `AT_WatchLog.json` — `!at_watch`: werdykt na każdy rzut (OK / ZŁY KOSZT / ZŁA BLOKADA).
- `AT_TurnLog.json`, `AT_TempoLog.json`.

Przekazanie: w czacie poziom, co robiłeś i objaw, potem „czytaj logi” (agent czyta pliki sam). Przed wyjściem z gry `!at_watch off`.

## D. Objaw → prawdopodobna przyczyna
| Objaw | Prawdopodobna przyczyna |
|---|---|
| Brak klasy w kreatorze / zawieszenie przy ładowaniu | stary pak obok nowego (te same `AT_*`); ten sam spell w dwóch `UnlockSpellVariant` (G7); brak BG3SE |
| Komendy `!at_*` nieznane | build `-Release` (bez diagnostyki); BG3SE nie załadowany (`DWrite.dll`, `RequiredVersion`) |
| Most: „brak odpowiedzi” | `!at_bridge on` niewpisane (inny save = off); timer zerwany po menu/ładowaniu |
| Klik w Rozdanie / Deszcz sztuczek robi zwykły atak | kontener ma `IsAttack`/`WeaponTypes` (R5) |
| Obrażenia ≠ tooltip, brak efektów łuku | kość z `LevelMapValue(AT_SkillBonus)`; `ExecuteWeaponFunctors` |
| Brak Atutu albo Atut już w pierwszym strzale | kolejność `AT_MOC_EV` vs `AT_DREQ_*` (D8); przewrócenie młodsze niż 500 ms (C1) |
| Brak zwrotu z Asa / Oklasków | cel bez mojego efektu w chwili trafienia; status zdjęty przed `KilledBy` (zapas 2 s) |
| Zły koszt na pasku (Ukłon, Szybkie sztuczki, cień, Mignięcie) | warstwy `IF` kosztów się nie wykluczają; `!at_watch` pokaże ZŁY KOSZT |
| Tempo daje +1 zamiast +3/+2 | walka skryptowana / otwarta cudzym atakiem (R6) |
| Podniesienie kurtyny: brak Tarczy na starcie | `InCombat` jeszcze fałszywe przy `EnteredCombat` |
| Styl występu / Numer sceniczny nie pokazuje się lub tylko jeden | `SelectPassives` / `SelectorId` w progresji poz. 3, 9 |
| Gwóźdź programu / Przetasowanie znika na 7 lub 11 | Mistrzostwo II/III: `UnlockSpell` rangi i `PassivesRemoved` poprzedniej |
| Prestiż bez znacznika / bez zwrotu Trików | mniej niż 3 z 5 rodzin DoT od AT (Zguba i Okaleczenie się nie liczą); okno 3 s po zabójstwie |
| Odwrócenie uwagi nie przechwytuje | niewidzialna postać bez `InterruptWhileInvisible` (Wyparowanie ma już flagę, od 2026-12-11); zasięg reakcji (R10) |
| Poziomy 13–20 niedostępne | UnlockLevelCurve wyłączony lub niżej w kolejności |
| `at_test` odmawia | brak `--safe`/zgody w czacie; „test już trwa”; brak postaci hosta |
| Cokolwiek podejrzane po teście | `!at_spawn clear`, `!at_watch off`, wczytaj save sprzed testu |

## E. Ryzyka z audytu 2026-12-04 (`docs/archiwum/audyty/AUDYT_2026-12-04.md`, B i C)
- [ ] **C1 Przebicie a Atut:** Przebicie w czystego wroga, który obleje Siłę → bez Atutu (licznik `freshSkipped`); drugie Przebicie w tego samego przewróconego → Atut jest. `!at_moc`, `!at_piercing`
- [ ] **B3 Deszcz, rzut 2. i 3. strzały:** KP zgodne z kartą celu (ręcznie bez „(zapas)”; `acFallback` 2 tylko z manekinów), nat 20 = krytyk 2k4.
- [ ] **B3 napisy:** „Trafienie” / „Pudło” / „Trafienie krytyczne”, potem nazwa efektu albo „Odparte” — nie zlewają się.
- [ ] **C2 kubek:** ponowne nałożenie → `GetStatusTurns` pokazuje nowy czas (nie sumę, nie stary). `!at_droll`
- [ ] **C3 Oklaski + Prestiż:** zabójstwo ciosem Prestiżu → +`TRICKS_DETONATOR_REFUND` (3) Tricki i +`TRICKS_AUDIENCE_REFUND` (1) (Oklaski); log `publicznosc: zabojstwo celu z moim debuffem`. `!at_audience`, `!at_deto`
- [ ] **E Tarcza:** Mistrz ceremonii i Podniesienie kurtyny dają tymczasowe PW, zdjęcie po walce; Podniesienie kurtyny raz na walkę (C6). `!at_shield`
- [ ] **C4 Mignięcie otwierające walkę:** kolejne w tej turze kosztuje `STEP_EXTRA_COST` (2) Tricki. `!at_step`
- [ ] **C5 Mignięcie po wczytaniu:** save w walce po Mignięciu, wczytanie poza walką → znów za akcję dodatkową. `!at_step`
- [ ] **D3 router statusów:** po walce mechaniki reagują jak wcześniej (Deszcz, Prestiż, Oklaski, Odwrócenie uwagi); brak błędów `[AT]`.

## F. Po audycie (`docs/archiwum/plany/PLAN_PO_AUDYCIE.md`)
Obszar 1, czytelność:
- [ ] Tooltipy efektów I–V pokazują kość z gry (nie pusty `[1]`); Gwóźdź programu I–III: zakres + wzór; Deszcz sztuczek i 3 warianty: obrażenia strzały i krytyka (2k4).
- [ ] Napisy rzutu triku: nad celem tylko nazwa efektu albo „Odparte”, bez liczby k20.
- [ ] Ponowne nałożenie tego samego efektu (dodanie tury) też pokazuje nazwę nad głową; jeśli nie — zgłosić (plan B: status-napis).

Obszar 3, środowisko:
- [ ] **AT jako druga klasa** (Wojownik 4 → AT 1): pula `TRICKS_PER_LEVEL` (3) + premia, Rozdanie, biegłości łuków/kusz i lekkiego pancerza, 1 umiejętność; `!at_sync` czysty.
- [ ] **Premie z poziomu postaci** (`LevelMapValue`): AT 1 + Wojownik 4 = tooltip Rozdania jak na poz. 5. Zapisać wynik.
- [ ] **Inna klasa przy AT** (AT 5 → Wojownik 1): mechaniki działają, `!at_sync` poziom AT = 5.
- [ ] **Respec u Withersa** AT → inna: brak pasywek, zdolności i statusów AT, `!at_turn`: postać nie-AT. Inna → AT: jak nowa postać (Szybkie sztuczki, Rytm zsynchronizowane po 3 s).
- [ ] **Wczytanie save'a w walce** (środek tury, po 2 zdolnościach): liczniki tury całe, Odwrócenie uwagi i Mignięcie zresetowane, Atut nie liczy przewrócenia sprzed wczytania.
- [ ] **Tryb Honor:** czy działa z modami + BG3SE; jeśli tak — kreator, 1 walka, zapis/wczytanie.

Obszar 2, synergie (pomiar do balansu):
- [ ] Strzelec wyborowy: Rozdanie i Gwóźdź programu — −5 do trafienia i czy +10 obrażeń dochodzi.
- [ ] Łucznictwo (styl walki): +2 na zdolnościach (1. strzała Deszczu tak, 2. i 3. nie — świadomie).
- [ ] Łuk z efektem: efekt na Rozdaniu, Gwoździu, Serii, 1. strzale Deszczu; nie na Przebiciu.

Obszar 6, oprawa:
- [ ] Rozdanie: 4 warianty z różnymi pociskami, animacja łuku ta sama.
- [ ] Seria: strzała rozrywająca na każdym odbiciu. Przebicie: strzała przebijająca, słychać strzał.
- [ ] Mignięcie: Krok cienia mnicha. Przetasowanie: gest barda. Ukłon: poza barda — czy animacja gra.
- [ ] Prestiż: cios z cienia z dźwiękiem; Wielki finał: Pieśń ostrza; Wyparowanie: Ukrycie na widoku; strzał Odwrócenia uwagi: efekt Mrocznego łowcy, bez „ugryzienia”.
- [ ] Brak zawieszeń przy rzucaniu (zła animacja = postać bez ruchu, nie crash).

Wydanie (na sam koniec, osobny build):
- [ ] **Dziennik walki:** rzuty triku, trafienia/pudła i zdarzenia zdolności widoczne w dzienniku walki (powiązane z W2).
- [ ] **D5:** `powershell -File build.ps1 -Release <wersja>` → konsola SE bez `[AT]`, brak nowych plików `AT_ScriptLog.txt`/`AT_TempoLog.json`, `!at_test`/`!at_bridge` nieznane; klasa działa (Triki, Deszcz, kubek).

## G. Pakiet 2: Korozja, Porażenie, Okaleczenie (`docs/plan/pakiet2_wdrozenie_spec.md`, VERIFY G1-G7)
- [ ] **G1 Okaleczenie:** Gwóźdź programu w trafiony cel -> ruch zmniejszony do `MAIMED_SLOW_PERCENT` (50)%, schodzi po `CUP_ADD_TURNS` (1) turze (Bis 2), ponowne trafienie przedłuża (maks. `CUP_MAX_TURNS` (4)); sprawdzić, czy status bez `TickType` schodzi jak DoT-y (`!at_maimed`).
- [ ] **G2 Porażenie:** rzut na Kondycję w dzienniku walki, ST = `SHOCK_SAVE_DC_BASE` (8) + biegłość + modyfikator Charyzmy strzelca (składnia `context.Source.ProficiencyBonus` w statusie nie jest w vanilli: jeśli rzut się nie wykona, zapas to rzut z Lua, `Mechanics/ShockFallback.lua`); porażka z bronią -> upuszczona; bez broni -> utrudnienie ataków `SHOCK_DISADV_TURNS` (1) turę; zdany rzut -> nic. **Jeśli nie działa:** `!at_shock fallback on`, powtórzyć G2 (log `shock (zapas Lua): rzut Kon k20 ... vs ST ...`; `!at_shock fallback status`; po teście `off`).
- [ ] **G3 Deszcz z Porażeniem:** 3 strzały w ten sam cel -> jeden rzut obronny (`!at_shock`).
- [ ] **G4 Koszty na pasku:** Rozdanie 1/2 (Porażenie)/Deszcz 2/3, Szybkie + dopłata, Ukłon 0, w cieniu Porażenie 2 (decyzja autora 2026-12-11, D1).
- [ ] **G5 Prestiż:** Krwawienie + Zguba + Okaleczenie niedostępny; Krwawienie + Korozja + Porażenie dostępny; tiki Korozji III po 2k4 na turę; Okaleczenie zostaje po cios.
- [ ] **G6 Korozja:** KP -1/-1/-2/-2/-3 (`CORROSION_AC_PENALTY`), obrażenia kwasem.
- [ ] **G7 Przebicie:** przy porażce rzutu obronnego Powalenie i Okaleczenie; losowa rodzina z 5 (bez Zguby).

## T. Teleportujący strzał (pakiet C, `docs/plan/pakiet3_teleport_projekt.md`, próby P1-P6)
Spell `AT_Teleporting` jest **przyznany w progresji na poz. 9** (lista L9, `AddSpells`; decyzja autora 2026-12-11). Do prób: postać poz. 9 lub wyższa ma go sama; `!at_tele give` (nadaje spell postaci gospodarza) tylko gdy postać ma poziom < 9, i wtedy po próbach `!at_tele remove`. Domyślny sposób w danych to **A** (flagi `AbortOnSpellRollFail;AbortOnSecondarySpellRollFail`). Wszystkie komendy są na białej liście mostu; manekiny (`at_spawn`) tylko z `--safe` i po potwierdzeniu autora w czacie. Logi: linie `[AT] probe tele:` i `tele:` w `AT_ScriptLog.txt`, dziennik `AT_TurnLog.json` (`tele_*`).

Przełączanie sposobu (zmiana tylko w pamięci gry, po wczytaniu save'a nadawana ponownie, zmienia się wyłącznie `Ext.Stats`; zapis nie dotyka plików moda):
- `!at_tele mode a` = A (dane: flagi Abort*, domyślny); `!at_tele mode b` = B (`IgnoreTeleport Yes`, bez flag Abort*, przenosi Lua po `AT_TELE_GO`); `!at_tele mode c` = C (przenosi zawsze, Lua cofa wroga po `AT_TELE_RESIST`, **tylko po zgodzie autora**); `!at_tele mode off` = wróg usunięty (warunki celu bez `Enemy()`: zostaje żywy sojusznik i wskrzeszenie).
- `!at_tele dc 1` (wróg zawsze zdaje) / `!at_tele dc 99` (wróg zawsze oblewa) / `!at_tele dc reset`: zmiana ST do prób P1; `!at_tele status` pokazuje sposób, liczniki i ostatni wynik.
- Błąd `BLAD: zapis pol spella nie dziala` przy `mode`/`dc` = SE nie pozwala zmienić statów w locie (VERIFY P1/P2): wtedy zmiana sposobu wymaga edycji `tools/stats_src/Spell_Teleportation.txt` i nowego buildu (zgłosić głównej sesji).

Kolejność: P5 i P6 bez manekinów, potem P3 (save z martwym i powalonym towarzyszem), na końcu P1 -> P2 -> P4 z manekinami w jednej sesji.

- [ ] **P5 niebezpieczny grunt i przepaść** (bez manekinów): stanąć przy ogniu, kwasie i krawędzi przepaści, `!at_tele spot`. Zaliczone: na ogniu i kwasie `niebezpieczny true` i `FindValidPosition` zwraca punkt obok z `dy` < 1 m (`akceptowalny true`); przy krawędzi punkt na lądzie. Potem rzut w punkt przy ogniu: log `tele: cel na niebezpiecznym gruncie, przesuniety` albo `ok`; cel nie stoi w ogniu. Rzut w przepaść: punkt zablokowany przez dane (`not Surface('SurfaceChasm')`). Niezaliczone (`FindValidPosition` zawsze `nil` albo `dy` ponad 1 m): zgłosić; Lua zostawia wtedy cel na miejscu (log `tele: brak bezpiecznego miejsca`).
- [ ] **P6 oprawa i `OncePerCombat`** (bez manekinów): rzucić 2 razy poza walką (towarzysz), potem wejść w walkę i rzucić. Zaliczone: efekty `AT_Tele_*` jak w BV2 (Przygotowanie, Rzut, Punkt, Znikanie), dźwięki jak BV2. Zapisać, czy poza walką spell blokuje się po 1. użyciu czy nie (`OncePerCombat` poza walką); w walce raz.
- [ ] **P3 wskrzeszenie i brak utraty akcji przez żywego sojusznika** (save z martwym i powalonym towarzyszem, bez manekinów): rzut w martwego towarzysza, potem w powalonego. Zaliczone: wstaje we wskazanym punkcie z 1 PW, bez akcji, ruchu i akcji dodatkowej (`RESURRECTING`); żywy towarzysz (rzut w P1) **nie** traci akcji (funktory `IF(not HasStatus('AT_TELE_LIVE'))` działają). Niezaliczone: zgłosić, czy `IF(...)` w `OriginSpellProperties` się wczytał (log błędu stats przy starcie) i czy martwy jest w ogóle wybieralny (`OriginTargetConditions`, `Tagged('PLAYABLE')`).
- [ ] **P1 rzut wroga, sposób A** (manekin): `!at_tele dc 1`, 3 rzuty w manekina, potem `!at_tele dc 99`, 3 rzuty, na końcu towarzysz. Zaliczone: przy ST 1 (wróg zdaje) manekin **nie zmienia pozycji** (brak `probe tele: Teleported` dla celu, pozycja ±0,3 m); przy ST 99 przeniesiony do 12 m; towarzysz **bez okna rzutu** i przeniesiony; zapisać, czy `OriginSpellFail` wykonał się przy przerwaniu (log `tele: cel odparl przeniesienie`), czy koszt (akcja + 2 Triki) i limit zeszły. **Przy porażce próby** (manekin przenoszony mimo zdanego rzutu): `!at_tele mode b` i P2.
- [ ] **P2 sposób B, potem C** (manekin; tylko jeśli P1 niezaliczone): `!at_tele mode b`, to samo co w P1. Zaliczone: nikt nie rusza się sam (brak `Teleported`), log `probe tele: UsingSpellAtPosition` z punktem docelowym, po porażce rzutu wroga `tele[b]: przeniesiony przez Lua` z punktem ±0,5 m, wskrzeszenie z P3 działa mimo `IgnoreTeleport`. **Przy porażce próby** (brak `UsingSpellAtPosition` albo brak przeniesienia): zgłosić głównej sesji; dopiero wtedy za zgodą autora `!at_tele mode c`: zaliczone, gdy cofnięcie wroga trwa do 1 s (`tele[c]: cofniecie wroga`), manekin zostaje w walce, bez obrażeń (autor akceptuje mignięcie i utratę statusów wroga przy zdanym rzucie). Gdy B i C nie przejdą: `!at_tele mode off` i decyzja autora o usunięciu przeniesienia wroga (projekt par. 1).
- [ ] **P4 rozmiar** (manekin): `!at_tele big <guid manekina>` (guid z logu `at_spawn`) nakłada ENLARGE z vanilli (Duży). Zaliczone: manekin z ENLARGE nie daje się wybrać jako cel, po `!at_tele big off <guid>` tak. Niezaliczone: `TargetSizeEqualOrSmaller(Size.Medium)` w `OriginTargetConditions` nie działa; zgłosić.
- [ ] **Po próbach:** `!at_tele mode a`, `!at_tele dc reset`; `!at_tele remove` tylko jeśli spell był nadany komendą `give` (postać < 9; nadany komendą zostaje w save'ie, dopóki go nie zdjąć). Spell z progresji poz. 9 zostaje.

## U. Narzędzia testowe: wymuszone pudło i atak okazyjny (`Tests/Force.lua`, 2026-12-11)
Komenda `!at_force` (nie zmienia rozgrywki, tylko build testowy; most: `bridge.py send at_force miss once`, `at_force oa` wymaga `--safe`). Status pomocniczy `AT_TEST_MISS` (`RollBonus(Attack,-100);Disadvantage(AttackRoll)`, wzorce vanilli: Shared `Status_BOOST.txt:4124`, Gustav `Status_BOOST.txt:637`).
- [ ] **As w rękawie, pudło:** w walce z manekinem (`!at_spawn 1`) `!at_force miss once`, potem skill z listy As (np. Wymierzony strzał). Zaliczone: pudło, na celu `AT_ACE_MARK` (`!at_snap`/dziennik walki), log `force: pudlo once zdjete po ataku ...`. Potem skill w ten cel z moim efektem → +1 Trik (`!at_ace`). Dla skilli z wieloma rzutami (Salwa, Rozszczepiony strzał) użyj `!at_force miss on` i na końcu `!at_force miss off` (once zdejmuje status po pierwszym `CastedSpell`). Zaliczone też: `!at_force miss status` mówi, czy pudło jest włączone; po wczytaniu save'a status jest zdjęty sam.
- [ ] **VERIFY pudło:** trafienie przy włączonym pudle = tylko 2 × k20 = 20 (0,25%); jeśli pudła nie ma w ogóle, status nie działa (sprawdź `!at_snap`, czy `AT_TEST_MISS` jest na postaci).
- [ ] **Odwrócenie uwagi / As przy ataku okazyjnym** (postać AT z **bronią wręcz** w dłoni: warunek `Interrupt_AttackOfOpportunity` ma `not WieldingWeapon('Ammunition', ..., context.Source)` (Shared `Interrupt.txt:451`), więc z łukiem w ręku reakcji prawdopodobnie nie będzie; VERIFY; przełącznik reakcji „Atak okazyjny” włączony, reakcja dostępna): `!at_spawn 1`, potem `!at_force oa [dystans]` (domyślnie 9 m). Manekin jest przenoszony 1,2 m od postaci i po 1 s wysyłany ruchem poza zasięg. Zaliczone: log `force oa: postać ... użyła ...` (atak okazyjny) i dziennik walki (`!at_clog on`). Do testu Asa: najpierw `!at_force miss once`, żeby atak okazyjny chybił; do testu Odwrócenia uwagi: sojusznik w zasięgu, reakcja zjedzona.
- [ ] **VERIFY oa:** czy ruch skryptowy `CharacterMoveToPosition` (poza turą manekina) wyzwala `OnLeaveAttackRange`. Jeśli brak reakcji: **ręcznie** zmuś manekina do ruchu własną turą, np. czar Rozkaz „Uciekaj” (Command: Flee) albo zaklęcie przesuwające wroga; sprawdź też `IsInDangerOfAttackOfOpportunity` (Osiris, `story_header.div:306`). Po teście `!at_spawn clear`, `!at_force off`.

## V. Wyparowanie, niewidzialność twarda (W2, decyzja autora 2026-12-11)
Status `AT_VANISHED` w `SG_Invisible` (zwykła niewidzialność; Wykrycie niewidzialności, Ognie faerie itd. ją zdejmują, decyzja autora), +`VANISH_STEALTH_BONUS` (50) do Skradania się (wykrycie tylko na nat. 20) do Skradania się, czas `VANISH_TURNS` (2) tury, zdejmuje go atak (`OnAttack`) lub szkodliwy czar; teleport bez zmian. Wszystko w danych, Lua tylko teleportuje. Próba: manekin z `!at_spawn 1`, reakcja po trafieniu (albo `!at_vanish sim`, tylko na save'ie testowym).
- [ ] **VERIFY wykrycie:** wróg podchodzi do niewidzialnej postaci; wykrycie tylko na naturalnej 20 (Skradanie się +50).
- [ ] **VERIFY See Invisibility / Faerie Fire / WET:** Widzenie niewidzialnego, Ognie czarodziejskie i mokry (WET) wroga nie ujawniają ani nie zdejmują niewidzialności.
- [ ] **VERIFY AI:** wróg nie celuje w niewidzialnego łucznika (ani zasięgiem, ani atakiem okazyjnym); szansa wykrycia po zbliżeniu się wroga przy +20 do Skradania się (czy `DetectDisturbancesBlock` wystarcza).
- [ ] **VERIFY pierwszy strzał:** czy pierwszy strzał z niewidzialności ma ułatwienie (`Advantage(AttackRoll)`) przed zdjęciem statusu, czy status znika zanim rzut dostaje ułatwienie.
- [ ] **VERIFY czas:** bez ataku status znika po 2 turach (limit `VANISH_TURNS`); atak lub szkodliwy czar zdejmuje go wcześniej; skill pomocniczy (nieszkodliwy) go nie zdejmuje.
- [ ] **VERIFY reakcje:** Strażnik mroku i inne przerwania działają przy niewidzialności (`InterruptWhileInvisible`); reakcja Wyparowania pyta o decyzję także w ukryciu.
- [ ] **VERIFY koniec walki:** `OnCombatEnded` zdejmuje status; brak śladów G9 w logu (`vanish: koniec niewidzialnosci` nie powinno się pojawiać).
