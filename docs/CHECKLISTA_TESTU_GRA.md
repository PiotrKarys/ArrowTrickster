# Checklista testu w grze (v2.0, progresja v6)

Stan na 2026-12-04. Nazwy z loca PL (jak w grze), w nawiasach nazwy wewnętrzne/komendy. Wyniki i uwagi bieżącego testu: `docs/archiwum/testy/TEST_2026-12-04_UWAGI.md` (zasada: w trakcie testu nic nie poprawiamy, uwagi zbieramy, jeden build na końcu). Komendy w konsoli SE z `!` (np. `!at_test static`). Gdy działa most, część wysyła agent sam; przed komendami z manekinami (`live`, `combo`, `at_spawn`) napisz w czacie „stoję bezpiecznie na save'ie testowym”.

## A. Przygotowanie
- [x] Gra **wyłączona**. Build **testowy**: `powershell -File build.ps1` (bramka `check_mod`). Nie `-Release`: w wydaniu nie ma logów `[AT]`, mostu ani `!at_test` (punkt F/D5).
- [x] Mod Manager: Arrow Trickster + UnlockLevelCurve (poz. 13–20); **brak starego paku `ArrowTrickster_old`**.
- [x] `bin\ScriptExtenderSettings.json`: `CreateConsole: true` (wzór: `tools/se/`).
- [x] Nowa postać z kreatora: klasa „Sztukmistrz łuku”, Zr i Cha wysokie (premia do puli: +1 za każde 4 pkt sumy modyfikatorów). Save testowy `AT_TEST_NEW`.
- [x] `!at_bridge on` (agent: `bridge.py status`). `!at_test static`: oczekiwane 1148/2 — oba FAIL to znany błąd testu V1 (Mignięcie, `eqField`), nie moda.
- [ ] Przed walkami: `!at_watch on` (koszt i blokada każdego rzutu w `AT_WatchLog.json`).

Uwaga: walki w prologu i na statku są **skryptowane**. Tempo +3/+2 na starcie (walka otwarta własnym atakiem, R6) da się sprawdzić dopiero po wyjściu ze statku. Walka dołączona do cudzej: `!at_turn`.

## B. Poziomy
Po **każdym** awansie: `!at_sync` (suchy przebieg, ma być czysty) i zapis; potem automaty `!at_test state`, `static`, `live --safe`, `combo --safe`. Kolejność: 1 → 3 → 5 → 7 → 8 → 10 → 11 → 20.

### Poziom 1 — ZALICZONY (poza Tempem +3/+2)
- [x] Ekwipunek: krótki łuk + sztylet, łuk zakładany ręcznie (AutoEquip usunięty, `initialweaponset` nie wkłada łuku do ręki).
- [x] Panel: Triki (pula 3 = 2 + premia), Trik z ataku, Atut (z Asem w rękawie w opisie, bez osobnej pasywki — W1 zamknięte), Odskok; Rozdanie na pasku, pasek Tricków.
- [x] Klik w Rozdanie tylko otwiera 4 warianty (Krwawienie, Zatrucie, Rozżarzenie, Zguba), bez zwykłego ataku.
- [x] Wariant kosztuje 1 Trik (13/13 `OK` w watch); rzut triku 2×k20 od 7; nad celem nazwa efektu albo „Odparte”. `!at_droll`
- [x] Kubek: +1 tura na nałożenie, przy 4 turach stopień w górę (Krwawienie I → V osiągnięte).
- [x] Atut (Moc): obrażenia przy trafieniu celu z dowolnym moim efektem, brak w pierwszym strzale w czysty cel i przy zwykłym ataku. Do potwierdzenia licznikiem: `!at_moc`.
- [x] As w rękawie: pudło → znacznik i ułatwienie; trafienie celu ze znacznikiem i moim efektem → +1 Trik. `!at_ace`
- [x] Trik z ataku: +1 za trafienie zwykłym atakiem, raz na rundę.
- [x] Tooltip kości Rozdania = obrażenia w dzienniku walki.
- [ ] Walka dołączona do cudzej nie psuje liczników. `!at_turn`
- [ ] Otwarte uwagi: W2 (rzut triku niewidoczny w dzienniku walki), U20 (komórka „Sztuczki” na pasku).

### Poziom 2 i 3 — ZALICZONE (wybory: A Tempo, B Bis)
- [x] Deszcz sztuczek: 2 Tricki, obszar 3 m, warianty Krwawa mgła / Zgnilizna / Krwawy żar; 2–3 strzały po 1k4, 2. i 3. z własnym rzutem na trafienie (KP z karty celu), rzut triku k20 od 10. `!at_volley`
- [x] Mignięcie (akcja dodatkowa; kolejne w turze za 2 Tricki). `!at_step`
- [x] Dwa wybory naraz: A (Tempo / Rytm) i B (Podniesienie kurtyny / Oklaski / Bis); ekran awansu, Ukłon na pasku.
- [ ] Mistrz ceremonii: tymczasowe PW za wydane Triki, limit 3 × poziom. `!at_shield`
- [ ] Tempo: +3/+2 Tricki na starcie tury (po wyjściu ze statku). `!at_tempo`
- [ ] Bis: kubek +2 tury na nałożenie `!at_longshow`; Ukłon: akcja dodatkowa, raz na walkę, następna zdolność bez Tricków (nie Prestiż), nie obniża dopłaty Mignięcia. `!at_bow`
- [ ] Inne opcje (przy drugim przejściu lub na 9/13): Rytm `!at_show`; Podniesienie kurtyny (Tarcza na starcie walki, raz na walkę, limit 4 × poziom) `!at_shield`; Oklaski (zabójstwo celu z moim efektem: +1 Trik, raz na rundę) `!at_audience`.
- Otwarte uwagi: V2 (test `L2.VOLLEY3.DOTS` przy Bisie), V3 (strzały Deszczu niewidoczne), V4 (opóźnienie Mignięcia).

### Poziom 4 i 5 — UI ZALICZONE (feat poz. 4: Charyzma +2)
- [x] Szybkie sztuczki: przełącznik, zdolność bez akcji za dopłatę rosnącą w turze. Dopłaty 1/2/4/8 do potwierdzenia ręcznie (przełącznik + 3 zdolności, `!at_watch`: 1/2/4) — V6. `!at_quick`
- [x] Poz. 5: Mistrzostwo trików I, w oknie awansu dwie akcje obok siebie: Gwóźdź programu i Przetasowanie. Pula 5/5 (4 + premia).
- [ ] Seria (poz. 4, `AT_Split`): odbicia do 5 celów, przeniesienie efektu z 1. celu przy k20 ≥ 10 (jeden rzut, bez ułatwienia), napis rzutu nad celem skoku; log `split#2`. `!at_split`, `!at_droll`
- [ ] Gwóźdź programu (I): 2 Tricki + 3 m ruchu, kara −1, unieruchomienie; tooltip: zakres obrażeń + wzór.
- [ ] Przetasowanie (I): akcja dodatkowa, odzyskanie Tricków.
- Otwarte uwagi: V5 (`L2.VOLLEY.MOC`), V6 (`C.QUICK_X.*.COUNTED`).

### Poziom 7
- [ ] Mistrzostwo trików II: Gwóźdź programu i Przetasowanie w randze II, ranga I znika z paska, nazwa bez cyfr.
- [ ] Zgaszone światło: widzenie w ciemności, znacznik cienia; w osłonie zdolności o 1 Trik tańsze, kolejne Mignięcie za 1 (`AT_IN_SHADOW`). `!at_shadow`

### Poziom 8
- [ ] Przebicie: linia 20 m, 2 Tricki, rzut obronny na Siłę; oblany → powalenie zawsze, losowy efekt przy k20 ≥ 10 (napis nad celem). `!at_piercing`
- [ ] Owacja na stojąco (drabinka): krytyk, zabójstwo i 4 zdolności w Show zwracają akcję, potem akcję dodatkową, potem Trik. `!at_ladder`

### Poziom 9
- [ ] Pula 6 + premia; druga opcja A (Rytm, jeśli wzięte Tempo) i druga opcja B (jedna z 2 pozostałych).

### Poziom 10
- [ ] Prestiż (`AT_Detonator`, 3 Tricki): znacznik „Gotowy do detonacji” dopiero przy Krwawieniu + Zatruciu + Rozżarzeniu; teleport i cios (sztylet w głównej ręce), wszystkie pozostałe obrażenia naraz; zabójstwo zwraca 3 Tricki; Bis nie dokłada tiku. `!at_deto`
- [ ] Odwrócenie uwagi (`AT_Sentinel`, przełącznik): przechwycenie ataku na sojusznika za 2, potem 4 Tricki; zdejmuje z atakującego **wszystkie** moje efekty (decyzja autora). `!at_sentinel`

### Poziom 11
- [ ] Mistrzostwo trików III: rangi III Gwoździa programu i Przetasowania, ranga II znika.

### Poziom 12–20 (UnlockLevelCurve)
- [ ] 12 Sokole oko (krytyk 19–20); 13 ostatnia opcja B (okno z jedną pozycją); 14 Wyparowanie (reakcja: niewidzialność i odskok po trafieniu, raz na walkę; w ukryciu celowo nie pyta) `!at_vanish`; 17 Podwinięte rękawy (tura bez Tricków: ułatwienie na pierwszą zdolność) `!at_lasttrick`, pula 8 + premia; 18 Wielki pokaz (Cha do obrażeń po 4 zdolnościach w Show).
- [ ] 20 Wielki finał: trzy Szybkie sztuczki bez dopłaty w turze, potem 1/4/8. `!at_finale`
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
| Kurtyna: brak Tarczy na starcie | `InCombat` jeszcze fałszywe przy `EnteredCombat` |
| Wybór A/B nie pokazuje się lub tylko jeden | `SelectPassives` / `SelectorId` w progresji poz. 3, 9, 13 |
| Gwóźdź programu / Przetasowanie znika na 7 lub 11 | Mistrzostwo II/III: `UnlockSpell` rangi i `PassivesRemoved` poprzedniej |
| Prestiż bez znacznika / bez zwrotu 3 | mniej niż 3 rodziny DoT od AT; okno 3 s po zabójstwie |
| Odwrócenie uwagi / Wyparowanie nie przechwytuje | niewidzialna postać bez `InterruptWhileInvisible` (Wyparowanie celowo); zasięg reakcji (R10) |
| Poziomy 13–20 niedostępne | UnlockLevelCurve wyłączony lub niżej w kolejności |
| `at_test` odmawia | brak `--safe`/zgody w czacie; „test już trwa”; brak postaci hosta |
| Cokolwiek podejrzane po teście | `!at_spawn clear`, `!at_watch off`, wczytaj save sprzed testu |

## E. Ryzyka z audytu 2026-12-04 (`docs/archiwum/audyty/AUDYT_2026-12-04.md`, B i C)
- [ ] **C1 Przebicie a Atut:** Przebicie w czystego wroga, który obleje Siłę → bez Atutu (licznik `freshSkipped`); drugie Przebicie w tego samego przewróconego → Atut jest. `!at_moc`, `!at_piercing`
- [x] **B3 Deszcz, rzut 2. i 3. strzały:** KP zgodne z kartą celu (ręcznie bez „(zapas)”; `acFallback` 2 tylko z manekinów), nat 20 = krytyk 2k4.
- [ ] **B3 napisy:** „Trafienie” / „Pudło” / „Trafienie krytyczne”, potem nazwa efektu albo „Odparte” — nie zlewają się.
- [ ] **C2 kubek:** ponowne nałożenie → `GetStatusTurns` pokazuje nowy czas (nie sumę, nie stary). `!at_droll`
- [ ] **C3 Oklaski + Prestiż:** zabójstwo ciosem Prestiżu → +3 Tricki i +1 (Oklaski); log `publicznosc: zabojstwo celu z moim debuffem`. `!at_audience`, `!at_deto`
- [ ] **E Tarcza:** Mistrz ceremonii i Kurtyna dają tymczasowe PW, zdjęcie po walce; Kurtyna raz na walkę (C6). `!at_shield`
- [ ] **C4 Mignięcie otwierające walkę:** kolejne w tej turze kosztuje 2 Tricki. `!at_step`
- [ ] **C5 Mignięcie po wczytaniu:** save w walce po Mignięciu, wczytanie poza walką → znów za akcję dodatkową. `!at_step`
- [ ] **D3 router statusów:** po walce mechaniki reagują jak wcześniej (Deszcz, Prestiż, Oklaski, Odwrócenie uwagi); brak błędów `[AT]`.

## F. Po audycie (`docs/archiwum/plany/PLAN_PO_AUDYCIE.md`)
Obszar 1, czytelność:
- [ ] Tooltipy efektów I–V pokazują kość z gry (nie pusty `[1]`); Gwóźdź programu I–III: zakres + wzór; Deszcz sztuczek i 3 warianty: obrażenia strzały i krytyka (2k4).
- [x] Napisy rzutu triku: nad celem tylko nazwa efektu albo „Odparte”, bez liczby k20.
- [ ] Ponowne nałożenie tego samego efektu (dodanie tury) też pokazuje nazwę nad głową; jeśli nie — zgłosić (plan B: status-napis).

Obszar 3, środowisko:
- [ ] **AT jako druga klasa** (Wojownik 4 → AT 1): pula 2 + premia, Rozdanie, biegłości łuków/kusz i lekkiego pancerza, 1 umiejętność; `!at_sync` czysty.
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
- [ ] **D5:** `powershell -File build.ps1 -Release v2.0` → konsola SE bez `[AT]`, brak nowych plików `AT_ScriptLog.txt`/`AT_TempoLog.json`, `!at_test`/`!at_bridge` nieznane; klasa działa (Triki, Deszcz, kubek).
