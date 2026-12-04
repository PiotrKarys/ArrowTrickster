# Checklista pierwszego testu w grze (v1.0)

Skrót z `AUDYT_DO_ZROBIENIA.md` (pkt 3 i 5), `projekt_most.md`, `WYDANIE_v1.0.md`. Komendy wpisujesz w konsoli SE z `!` (np. `!at_test static`). Gdy działa most, część wysyła agent sam; ty tylko piszesz w czacie „stoję bezpiecznie na save'ie testowym” przed komendami z manekinami.

## A. Przygotowanie
- [ ] Gra **wyłączona**. W PowerShellu w folderze projektu: `powershell -File build.ps1 -Release v1.0` (musi przejść bramka `check_mod`).
- [ ] W Mod Managerze: włączony Arrow Trickster + UnlockLevelCurve (poziomy 13–20); **starego paku `ArrowTrickster_old` brak** w `Mods\` i w Mod Managerze.
- [ ] `bin\ScriptExtenderSettings.json` ma `CreateConsole: true` (wzór: `tools/se/`).
- [ ] Uruchom grę, **nowa postać z kreatora**: klasa „Sztukmistrz łuku”, Zr i Cha wysokie (pula Tricków zależy od ich sumy). Zapisz save testowy.
- [ ] Konsola SE: `!at_bridge on` (puls: agent sprawdza `bridge.py status`). Bez mostu wpisujesz komendy sam, wyniki i tak lądują w plikach.
- [ ] `!at_test static` → oczekiwane PASS, 0 FAIL (SKIP 2 bywa, to normalne).
- [ ] Przed walkami: `!at_watch on` (log prawdziwych kosztów i blokad każdego rzutu).

## B. Kolejność poziomów: 1 → 3 → 5 → 10 → 20
Awans: konsola cheat / UnlockLevelCurve. Po **każdym** awansie: `!at_sync` (suchy przebieg, zgodność z progresją) i zapis. Poziomy pośrednie (2, 4, 6–9, 11–19) pomijamy w pierwszym podejściu; ich punkty są w `AUDYT_DO_ZROBIENIA.md` pkt 5.

### Poziom 1
- [ ] Ekwipunek z kreatora: długi łuk (na plecach, auto-equip) + sztylet, lekki pancerz; ikona klasy, biegłości.
- [ ] Panel: „Triki” (opis: pula 2 + zasada ataku), „Atut sztukmistrza”, Odskok; Rozdzierająca strzała na pasku. Pasek Tricków widoczny.
- [ ] Klik w Rozdzierającą strzałę **tylko otwiera listę 6 wariantów** (bez zwykłego ataku). `!at_test state`
- [ ] Strzał wariantem: koszt 1 Trik, napis rzutu k20, status wchodzi na cel. `!at_droll`
- [ ] Drugi strzał w cel z Twoim debuffem daje dodatkowe obrażenia (Moc); pierwszy w czysty cel nie. `!at_moc`
- [ ] Pudło skillem → ułatwienie; trafienie w cel z Twoim debuffem → status „As w rękawie: +1 trik”. `!at_ace`
- [ ] Zwykły atak, który trafi: +1 Trik, tylko raz na rundę. `!at_tempo`
- [ ] Tooltip kości: `1d8+Zr+premia` zgodny z faktycznymi obrażeniami.
- [ ] Walka dołączona do cudzej (nie otwarta własnym atakiem) nie psuje liczników. `!at_turn`
- [ ] Automaty (po zgodzie w czacie): `!at_test live --safe`, `!at_test combo --safe` (5–15 min, manekiny; po teście `!at_spawn clear`).

### Poziom 3
- [ ] Panel pokazuje **dwa wybory naraz**: A (Tempo/Showman) i B (Kurtyna/Ukłon/Publiczność/Długi pokaz) z opisami. Zapisz, co wybrano.
- [ ] Tarcza ze sztuczek: tymczasowe HP za wydane Triki, limit 3 × poziom. `!at_shield`
- [ ] Strzał teleportujący: na sojusznika, nieprzytomnego sojusznika (podnosi), na wroga jako 1. skill i później (1k4, przeniesienie przy porażce). `!at_tele`
- [ ] Wybrana opcja A: Tempo `!at_tempo` (na starcie tury +3/+2) albo Showman `!at_show`.
- [ ] Wybrana opcja B: Kurtyna (Tarcza na starcie walki, limit 4 × poziom) `!at_shield`; Ukłon (koszt 0 następnego skilla, nie Detonator) `!at_bow`; Publiczność (zabójstwo celu z debuffem: +1 Trik, raz na rundę) `!at_audience`; Długi pokaz (lekkie debuffy 3 tury) `!at_longshow`.
- [ ] Poziom 2 przy okazji: Salwa (2 Tricki, 3 m, bez Zr w obrażeniach), Krok w mroku; brak średniego pancerza.

### Poziom 5
- [ ] Jedna ramka „Akcje” z Wymierzonym i Rozszczepionym; pula Tricków = 4.
- [ ] Wymierzony: kara −1 (ranga I), unieruchomienie. Rozszczepiony: łańcuch odbić i dopłaty. `!at_split`
- [ ] Szybkie sztuczki (poz. 4): kolejna skill za dopłatę 1/2/4/8 bez akcji. `!at_quick`
- [ ] Opcjonalnie poz. 6: Rozszczepiony **zostaje na pasku** po przejściu na rangę II.

### Poziom 10
- [ ] Detonator na pasku (AddSpells) i znacznik „Gotowy do detonacji” dopiero przy 3 DoT-ach; zabójstwo ciosem zwraca 3 Tricki; sztylet w głównej ręce. `!at_deto`
- [ ] Strażnik mroku (przełącznik): przechwycenie za 2, potem 4 Tricki; zasięg i oprawa. `!at_sentinel`
- [ ] Z poz. 7–9 szybko: cień (Salwa/Wymierzony za 1) `!at_shadow`, Drabinka `!at_ladder`, druga opcja A i B (poz. 9).

### Poziom 20 (UnlockLevelCurve)
- [ ] Trzecia opcja B (13), Znikający łucznik (14, `!at_vanish`), Ostatni trik (17, `!at_lasttrick`), Wielki pokaz (18, Cha do obrażeń).
- [ ] Wielki finał (AddSpells): pierwsze 3 użycia Szybkich sztuczek za 0, potem 1/4/8. `!at_finale`
- [ ] Pula Tricków = 8. `!at_test live --safe` + `!at_test combo --safe` jeszcze raz.

## C. Gdzie szukać logów i co wkleić agentowi
Folder: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`
- `AT_ScriptLog.txt` — wszystko `[AT]` z komend i mechanik (zawsze pierwszy).
- `AT_TestReport.json` — wynik `at_test` (PASS/FAIL per przypadek).
- `AT_WatchLog.json` — `!at_watch`: werdykt na każdy rzut (OK / ZŁY KOSZT / ZŁA BLOKADA).
- Dodatkowo: `AT_TurnLog.json` (turn/quick/show/ladder/deto/sentinel/vanish/finale), `AT_TempoLog.json`.

Jak przekazać: napisz w czacie poziom, co robiłeś i objaw, potem wklej **ostatnie ~100 linii** `AT_ScriptLog.txt` oraz zawartość `AT_WatchLog.json` / `AT_TestReport.json` (lub napisz „czytaj logi” — agent czyta pliki sam). Przed wyłączeniem gry `!at_watch off`. Gdy most działa, agent sam czyta wyniki (`AT_CmdResult.json`).

## D. Objaw → prawdopodobna przyczyna
| Objaw | Prawdopodobna przyczyna |
|---|---|
| Brak klasy w kreatorze / gra się wiesza przy ładowaniu | stary pak obok nowego (te same `AT_*`); ten sam spell w dwóch `UnlockSpellVariant` (crash, G7); brak BG3SE |
| Komendy `!at_*` nic nie robią | BG3SE nie załadowany (`DWrite.dll`, `RequiredVersion`); save bez `LevelGameplayStarted` |
| Most: „brak odpowiedzi” | `!at_bridge on` niewpisane (domyślnie off, inny save = off); `Ext.IO.LoadFile` buforuje plik (VERIFY); timer zerwany po menu/ładowaniu |
| Klik w Rozdzierającą/Salwę robi zwykły atak | kontener ma `IsAttack`/`WeaponTypes` (R5) |
| Obrażenia ≠ tooltip, brak efektów łuku | stała kość z `LevelMapValue(AT_SkillBonus)`; `ExecuteWeaponFunctors` |
| Brak Mocy albo Moc już w pierwszym strzale | kolejność zdarzeń `AT_MOC_EV` vs `AT_DREQ_*` (D8) |
| Brak zwrotu Tricka z Asa / Publiczności | cel bez Twojego debuffa w chwili trafienia; status zdjęty przed `KilledBy` (zapas 2 s) |
| Zły koszt na pasku (Ukłon, Szybkie, cień) | warstwy `IF` kosztów się nie wykluczają; `!at_watch` pokaże ZŁY KOSZT |
| Tempo daje +1 zamiast +3/+2 | walka otwarta własnym atakiem / dołączenie (R6) |
| Kurtyna: brak Tarczy na starcie | `InCombat` jeszcze fałszywe przy `EnteredCombat` |
| Wybór A/B nie pokazuje się lub tylko jeden | `SelectPassives` / selektor (`SelectorId`) w progresji poz. 3, 9, 13 |
| Wymierzony/Rozszczepiony znika na 6 lub 11 | przejście `AT_Unlock_L5` → `AT_Ranks_II/III` (UnlockSpell w obu) |
| Teleport: sojusznik „odporny” / brak cofnięcia | `OriginSpellRoll` z `Ally() or …`; `TeleportToPosition` po 1,2 s |
| Detonator bez znacznika / bez zwrotu 3 | mniej niż 3 rodziny DoT od AT; okno 3 s po zabójstwie |
| Strażnik / Znikający łucznik nie przechwytuje | niewidzialna postać bez `InterruptWhileInvisible`; zasięg reakcji (R10) |
| Poziomy 13–20 niedostępne | UnlockLevelCurve wyłączony lub niżej w kolejności ładowania |
| `at_test` odmawia | brak `--safe`/zgody w czacie (manekiny); „test już trwa”; brak postaci hosta |
| Cokolwiek podejrzane po teście | `!at_spawn clear`, `!at_watch off`, wczytaj save sprzed testu |

## E. Audyt 2026-12-04: ryzyka do sprawdzenia (`docs/AUDYT_2026-12-04.md`, sekcje B i C)
Najbliższy pakiet testu w grze. Po każdym punkcie: „czytaj logi” (agent czyta `AT_ScriptLog.txt`).
- [ ] **C1 Przebicie a Moc (zabezpieczone w kodzie):** Przebicie w czystego wroga, który obleje rzut na Siłę → bez Mocy (Moc pomija `AT_PRONE` młodsze niż 500 ms). Drugie Przebicie w tego samego przewróconego wroga → Moc jest. `!at_moc` (licznik `freshSkipped`), `!at_piercing`
- [ ] **B2 Przebicie:** nad celem napis rzutu k20; debuff tylko przy wyniku ≥ 10, powalenie zawsze przy oblanym rzucie.
- [ ] **B3 Salwa, rzut na trafienie 2. i 3. strzały:** w logu `volley#2: trafienie k20 … przeciw KP N` — KP zgodne z kartą celu i **bez „(zapas)”**; premia = mod. Zręczności + biegłość z karty postaci. `!at_volley` (licznik `acFallback` = 0).
- [ ] **B3 napisy:** „Trafienie” / „Pudło” / „Trafienie krytyczne” nad celem, potem wynik k20 triku — nie zlewają się. Krytyk (`!at_volley hits 20 20`) zadaje 2k4.
- [ ] **C2 kubek DoT-ów:** cel z DoT I/2 tury, nałożyć znowu → `GetStatusTurns` pokazuje nowy czas (nie sumę, nie stary). `!at_droll`
- [ ] **C3 Publiczność:** zabójstwo celu ciosem Detonatora → +3 triki (Detonator) **i** +1 trik (Publiczność, wybór B); Detonator sam zgłasza zdjęte debuffy. W logu `publicznosc: zabojstwo celu z moim debuffem`. `!at_audience` (licznik `grace` +1), `!at_deto`
- [ ] **B6 Seria (Rozszczepiony):** odbicie przenosi debuff z 1. celu tylko przy k20 ≥ 10 (jeden rzut, bez ułatwienia); napis rzutu nad celem skoku. Log `split#2`. `!at_split`, `!at_droll`
- [ ] **Strażnik (bez zmian, decyzja autora):** przechwycenie zdejmuje z atakującego **wszystkie** moje debuffy. Po przechwyceniu `!at_sentinel` pokazuje stan (licznik przechwyceń w walce, klucze ModVars płaskie: drugie przechwycenie kosztuje 4).
- [ ] **E Tarcza:** po usunięciu wariantu „tiers” Tarcza i Kurtyna działają jak dotąd (temp HP, zdjęcie po walce). `!at_shield`
- [ ] **C4 Mignięcie otwierające walkę:** Mignięcie poza walką, które ją zaczyna → czy kolejne w tej turze kosztuje 2 triki. `!at_step`
- [ ] **C5 Mignięcie po wczytaniu:** save w walce po Mignięciu, wyjście z walki, wczytanie poza walką → Mignięcie znów za akcję dodatkową (status dopłaty zdjęty przy wczytaniu). `!at_step`
- [ ] **C6 Kurtyna:** Tarcza tylko raz na walkę (nie co turę). `!at_shield`
- [ ] **Dziennik walki (decyzja autora 2026-12-04):** w wydaniu konsola SE bez wpisów `[AT]`; rzuty triku, trafienia/pudła i zdarzenia skilli widoczne w dzienniku walki.
- [ ] **D5 wydanie:** `powershell -File build.ps1 -Release v1.x` → w grze konsola SE bez wpisów `[AT]`, brak plików `AT_ScriptLog.txt`/`AT_TempoLog.json` z tej sesji, komendy testów i mostu (`!at_test`, `!at_bridge`) nieznane; klasa działa normalnie (triki, Salwa, kubek).
- [ ] **D3 router statusów (build testowy):** po walce mechaniki reagują jak wcześniej (Salwa, Detonator, Publiczność, Strażnik); brak błędów `[AT]` w konsoli.
