# Testy zbiorcze: build 2026-11-28 (Tempo, rzut k20 Laceratinga i Salwy, Splitting, Tarcza + próby)

Save `AT_TEST_13` (AT 12), konsola SE otwarta. **Wszystko, co robi mod, zapisuje się w `Script Extender\AT_ScriptLog.txt`** (log całej sesji, przeżywa wczytanie save'a). Reszta plików: `AT_TestReport.json`, `AT_TempoLog.json`, `AT_ProbeDmgLog.json`, `AT_ProbeLog.json`, `AT_ShieldProbe.json`, `AT_WatchLog.json`. Folder: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`. Ekranów log nie zastąpi: stąd lista screenów.

## 0. Start
1. Mod Manager: ArrowTrickster włączony, build 13:30 (pak 1 865 853 B). Uruchom grę, wczytaj save.
2. `!at_sync` (podgląd), jeśli pokaże brakujące `AT_`: dodaje je automat; nadmiar: `!at_sync apply`.
3. `!at_test all`, poza walką (kilka minut). Raport czytam sam.

## 1. Poza walką (ok. 10 min)
4. `!at_droll 2000` (sukces ok. 91%).
5. Tarcza, probe: `!at_shield probe 5`; **screen paska HP i portretu**; odczekaj 10 s. `!at_shield probe churn`, zmień element zbroi, `!at_shield probe check`. `!at_shield probe other`.
6. Zapisz grę i wczytaj ją (wiersz `load` w probe pojawi się sam).

## 2. Walka A: rzut k20 i Salwa (ok. 15 min; 3 wrogów blisko siebie)
7. `!at_watch on`. Lacerating: Bleed w czysty cel: napis „Trik udany/nieudany (n)” nad celem i w dzienniku, **screen**.
8. `!at_droll force 1 1`, Lacerating: Poison w czysty cel: „nieudany (1)”, brak Toksyny, Tricki −1.
9. Cel z Krwawą raną I: zapisz liczbę tur. `!at_droll force 1 1`, Bleed: zwrot Tricka, Krwawa rana zostaje I z tą samą liczbą tur. Potem `!at_droll force 20 20`: Krwawa rana II.
10. Expose dwa razy w ten sam cel: drugi raz bez napisu rzutu.
11. Salwa: Krwawa mgła w grupę: osobny napis rzutu nad każdym trafionym wrogiem; wróg z porażką bez Krwawej rany i bez Okulawienia. `!at_droll force 1 1 20 20` i Salwa w 2 wrogów. **Screen napisów i dziennika.**
12. Zgnilizna w wroga z Twoim Odsłonięciem przy `!at_droll force 1 1`: zapisz, czy Odsłonięcie zostało odświeżone (domyślnie nie).

## 3. Walka A, ciąg dalszy: Tarcza i Tempo (bez nowej walki)
13. Zapisz temp HP przed każdym skillem: Lacerating (+1 porcja), drugi Lacerating (+1), Aimed (+2). Skill za Tricka poza walką: brak Tarczy. Suma nie przekracza 36.
14. False Life albo Armor of Agathys, potem Lacerating: temp HP = inne + Tarcza.
15. Koniec walki: temp HP z Tarczy znika (linia `shield: koniec walki` w logu). Następna walka: Tarcza od zera.
16. Tempo: log `AT_TempoLog.json` sam pokaże, czy zwroty się zgadzają (bez dodatkowych kroków).
17. Opisy w grze: **screen tooltipu Tarczy** (czy „3*ClassLevel” pokazuje liczbę, a nie 0 albo tekst) i **screen tooltipu Laceratinga** (nowe zdanie o rzucie).

## 4. Walka B: Splitting w normalnej grze (ok. 10 min; ≥4 wrogów w grupie, ≥5 Tricków)
18. Krwawa rana w A, potem Rozszczepiony strzał w A: obrażenia na celach 2+ w dzienniku (kto, typ, nazwa wpisu), przeniesiona Krwawa rana + Okulawienie (albo napis porażki), Moc na celu z Twoim debuffem. **Screen dziennika.**
19. Z 1 Trickiem: maks. 2 cele. Z 0: tylko 1. cel. Pudło skoku: czy dziennik pokazuje trafienie czy pudło (**screen**).
20. `!at_split`, `!at_shield`, `!at_tempo`, `!at_droll last` (liczniki do logu).

## 5. Próba rundy 3 Splittingu (ok. 25 min; osobna walka z manekinami)
21. `!at_probe clear`, `!at_probe give`, `!at_pdmg give`.
22. Obrażenia: `!at_pdmg spawn line 2000`. Dla każdego trybu `!at_pdmg mode s|x2|f|fx|moc|osiris|none` rzuć `AT_Probe_Dmg0` 3× bez krytyku i 3× po `!at_pdmg crit on`. Odniesienia: 3× `AT_Probe_DmgN` i 3× `AT_Probe_DmgH` (też z krytykiem). Po serii `!at_pdmg summary`, `!at_pdmg log`. **Screeny dziennika dla trybów `s`, `f`, `DmgN`, `DmgH`.**
23. Łańcuch: dla `line`, `cluster`, `far`, `zigzag` (`!at_pdmg spawn <geometria> 2000`) po 4 rzuty `AT_Probe_Ctrl` i po 4 `AT_Probe_CtrlX`. Zostaw `!at_pdmg clear` między geometriami.
24. Pudło: `!at_pdmg ac on`, 2× `AT_Probe_Ctrl`, 2× `AT_Probe_CtrlX`. **Screen dziennika.** Na koniec `!at_pdmg ac off`, `!at_pdmg clear`, `!at_probe clear`.

## 6. Koniec
25. `!at_test live` (jeśli walka się skończyła), potem napisz „ok”. Czytam wszystkie logi sam.

## Dogrywka po poprawkach (build 2026-11-28 15:06)
1. Lacerating: Bleed w czysty cel. Napis „Trik udany/nieudany (n)” nad celem, nieprzekreślony (zostaje do końca tury). Screen nad głową i dziennika.
2. Rozszczepiony strzał w grupę (cel A z Krwawą raną): Okulawienie na trafionych celach (także na A), przeniesiona Krwawa rana na skokach (albo napis porażki rzutu). Pudło skoku: czy cel stracił HP.
3. Próba obrażeń (każdy tryb osobno, jedno słowo): `!at_probe clear`, `!at_pdmg give`, `!at_pdmg spawn line 2000`; potem po kolei `!at_pdmg mode s`, `!at_pdmg mode f`, `!at_pdmg mode moc`: dla każdego 3× `AT_Probe_Dmg0`. Potem `!at_pdmg mode s`, `!at_pdmg crit on`, 3× `AT_Probe_Dmg0`, `!at_pdmg crit off`. Na koniec `!at_pdmg log`. Screen dziennika z trybu `s`.
4. Tarcza: po pierwszym skillu za Tricka w walce na portrecie pojawia się ikona Tarczy ze sztuczek (najedź: opis). Znika po walce albo po zbiciu temp HP do 0.
5. Krwawa mgła: nad celem po kolei napis rzutu, Krwawa rana, Okulawienie. Screen dziennika (jak podpisuje się Salwa).

---

# Pakiet 1: licznik tury (plan testów, 2026-11-29; buildy 1–4 gotowe; P1-A zaliczony 2026-11-30, P1-B czeka)

Projekt: `docs/projekt_licznik_tury.md`. Numery T… odpowiadają ryzykom z pkt 11 projektu.

**Jak to działa (dla początkującego):**
- **Konsola SE** to osobne czarne okno, które otwiera się razem z grą (ustawienie `CreateConsole: true`). Kliknij w nie, wpisz komendę (np. `!at_turn`) i naciśnij Enter. Komendy zaczynają się od `!`. Odpowiedź pojawia się w tym samym oknie i **sama zapisuje się do pliku**, więc nic nie przepisujesz.
- **Pliki z logami** (czytam je sam): folder `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\` (wklej tę ścieżkę w pasek adresu Eksploratora Windows). Ważne: `AT_ScriptLog.txt`, `AT_TurnLog.json`, `AT_WatchLog.json`, `AT_TestReport.json`.
- **Screen:** klawisz `Print Screen` albo `Win + Shift + S` (wycinek). Wklej do czatu.
- **Tooltip:** najedź myszą na ikonę skilla na pasku akcji i poczekaj sekundę. Koszt w Trickach jest w prawym dolnym rogu dymka.
- **Dziennik walki:** ikona zwoju / „Combat Log” w prawym dolnym rogu ekranu; rozwiń go, żeby było widać rzuty.

## P1-A. Krótki test po buildzie 2 (ok. 20 min; build 2026-11-29 23:43:21, pak 1 878 764 B)
Cel: T1.1 (czy `IF(HasStatus)` + `UnlockSpellVariant` w statusie progu działa bez pomocy Lua), T1.2 (kolejność `UsingSpell` → rzut → `CastedSpell` przy prawdziwych skillach), T1.3 (czy bieżący rzut płaci stary próg), dopłata 1 → 2 → 4 → 8 i powrót do 1.
**[autor]** = robisz Ty, **[agent]** = robię ja przez most (`tools/bridge.py`), bez Twojego udziału. Napisy z `!` wpisujesz w konsoli SE (czarne okno, `Alt+Tab`), potem Enter.

**A. Start (raz)**
1. **[autor]** Zamknij grę całkowicie (menu → Wyjdź z gry → Pulpit). Poczekaj 10 s: nowy pak instaluje się sam po zamknięciu gry (czekam na to w tle).
2. **[autor]** Uruchom grę jak zwykle (Mod Managera nie ruszaj: ArrowTrickster jest już włączony). Wczytaj save `AT_TEST_13`. Poczekaj, aż postać stoi w świecie.
3. **[autor]** Konsola SE: wpisz `!at_bridge on`, Enter. Wróć do gry (`Alt+Tab`), stój spokojnie, poza walką.
4. **[autor]** Napisz w czacie: **„most włączony”**. Jeśli stoisz w bezpiecznym miejscu (bez wrogów, bez dialogu) na save'ie testowym, dopisz **„stoję w bezpiecznym miejscu na save'ie testowym”** (wtedy puszczę też testy `state`; bez tego tylko `static`).
5. **[agent]** `bridge.py status`, `at_sync` (podgląd), `at_test static` (i `at_test state --safe` po Twojej zgodzie), `at_quick`, `at_turn`, `at_watch on`. Przełączam Szybkie sztuczki w tryb próby T1.1 (`at_quick gate data`). Odpiszę „gotowe do T1.1”.

**B. T1.1 poza walką (3 najechania myszą)**
6. **[autor]** Przełącznik Szybkich sztuczek **wyłączony** (ikona metamagii czarodzieja na pasku, niepodświetlona). Najedź na **Wymierzony strzał** i poczekaj sekundę. Tooltip: zwykły koszt (ikona akcji + 2 triki). **Screen.**
7. **[autor]** Kliknij przełącznik (podświetli się). Najedź znowu na Wymierzony strzał. Oczekiwane: **bez ikony akcji**, triki **2 + 1 = 3**. **Screen.**
8. **[autor]** Kliknij przełącznik jeszcze raz (zgaśnie). Najedź: znowu zwykły koszt (akcja + 2). **Screen.** Napisz w czacie **„T1.1 zrobione”** i dołącz 3 screeny.
9. **[agent]** Ocena T1.1, powrót do trybu głównego (`at_quick gate refresh`). Odpiszę „walcz”.

**C. Walka (2–3 wrogów; najbliższa grupa wrogów)**
10. **[autor]** Sprawdź triki (liczba na pasku zasobu). Potrzebujesz **co najmniej 10**. Jeśli mniej: kliknij spell **AT_Debug_RestoreTricks** na pasku (odnawia triki). Zacznij walkę (zaatakuj wroga zwykłym strzałem albo podejdź).
11. **[autor]** **Twoja tura.** Najedź na portret postaci: na pasku statusów nad portretem ma być **„Szybkie sztuczki: dopłata 1”**. Włącz przełącznik. Otwórz **Rozdzierającą strzałę** (Lacerating) i najedź na dowolny wariant (np. Krwawa rana): **brak ikony akcji, triki 1 + 1 = 2**. **Screen.** Rzuć w wroga.
12. **[autor]** Przełącznik zgasł sam (tak ma być). Status zmienił się na **„dopłata 2”**. Włącz przełącznik, najedź na **Wymierzony strzał**: triki **2 + 2 = 4**. **Screen.** Rzuć.
13. **[autor]** Włącz przełącznik, najedź na **Rozszczepiony strzał**: triki **0 + 4 = 4**. Rzuć (odbicia mogą dobrać triki za skoki, to normalne).
14. **[autor]** Status **„dopłata 8”**. Włącz przełącznik (jeśli się da) i najedź na Echo: **1 + 8 = 9**. Jeśli masz mniej niż 8 trików: przełącznik ma być **szary** (nie da się włączyć). **Screen.** Nie rzucaj.
15. **[autor]** Zakończ turę (przycisk końca tury). Poczekaj na swoją następną turę.
16. **[autor]** Nowa tura: status **„dopłata 1”**. Włącz przełącznik, najedź na wariant Laceratinga: **1 + 1 = 2**. **Screen.** Możesz rzucić.
17. **[autor]** Dokończ walkę jak chcesz. Napisz w czacie **„P1-A zrobione”** + screeny z kroków 11, 12, 14, 16 i jedno zdanie o tym, co wyglądało dziwnie.
18. **[agent]** `at_turn`, `at_quick`, `at_watch off`, odczyt `AT_TurnLog.json`, `AT_WatchLog.json`, `AT_ScriptLog.txt`. Raport T1.1–T1.3 i próg `ABORT_MS` z czasów.

**Werdykt po P1-A (moja robota):**
- **T1.1:** kroki 7 i 8 zgodne = `IF(HasStatus)` w statusie liczy się sam, ponowne nakładanie progu (tryb `refresh`) jest zbędne. Krok 7 bez wariantu albo krok 8 z wariantem = zapas potrzebny (zostaje `refresh`; gdyby i on nie działał: wersja z projektu pkt 4.1, statusy progu bez `IF` i bramka w Lua, nowy build).
- **T1.2:** `AT_TurnLog.json`: kolejność `using` → znaczniki OnCast (`AT_TRICK_SPENT`, `AT_QUICK_EV`) → wynik rzutu (`AT_DREQ_*`, `AT_SPLIT_EV_*`, `AT_ACE_MARK`) → `casted`, z czasami `dtUse` (ms od `UsingSpell`).
- **T1.3:** `AT_WatchLog.json`: koszt każdego rzutu = koszt skilla + próg z chwili `UsingSpell` (OK / ZLY KOSZT); w `AT_TurnLog.json` triki przy `quick_ev` (czy koszt był już pobrany). Tryb `swap defer` (domyślny) zmienia próg dopiero po rzucie; jeśli koszt jest pobierany przed `OnCast`, wystarczy `swap now` z projektu.
- **ABORT_MS:** najdłuższe `dtCast` (UsingSpell → CastedSpell) × ok. 2. Do tego czasu każde cofnięcie jest w logu jako WARN.

## P1-B. Test zbiorczy pakietu 1 + liczby etapu 2 (ok. 45 min; build 2026-11-30 00:18:12, pak 1 894 781 B)
Postać: **Karlach (AT 13)**: ma Showmana (od 3) i drabinkę (od 5), pula 7 trików. Gdy trików brakuje, rzuć **AT_Debug_RestoreTricks** z paska (nic nie kosztuje i nie wpływa na Show). **[autor]** = Ty, **[agent]** = ja przez most.

**A. Start**
1. **[autor]** Uruchom grę (pak jest już zainstalowany), wczytaj `AT_TEST_13`. W konsoli SE: `!at_bridge on`. Napisz **„most włączony”** (jeśli stoisz bezpiecznie: dopisz „stoję w bezpiecznym miejscu na save'ie testowym”, wtedy puszczę też `state`).
2. **[agent]** `at_sync` (nowe pasywki `AT_Showman`, `AT_Ladder`, `AT_Ladder_Track` dokłada automat), `at_test static` (+ `state`), `at_show`, `at_ladder`, `at_watch on`. Odpiszę „gotowe”.

**B. Liczby etapu 2: tooltipy poza walką (screeny)**
3. **[autor]** Najedź i zrób screen: **Wymierzony strzał** (obrażenia zawierają 2k8), **Strzała echa** („jedna czwarta obrażeń” przy powrocie), **Rozszczepiony strzał** (obrażenia broni −2, min. 1), **Salwa sztuczek** i jej pasywka (bez zdania o krytyku przy 19–20), pasywka **Moc** (na AT 13: **4k4**).
4. **[autor]** Karta postaci (pasywki): są **Showman** i **Drabinka zwrotów** z opisem. **Screen.**

**C. Showman (walka, 2+ wrogów)**
5. **[autor]** Twoja tura: **Lacerating** (dowolny wariant). Na portrecie status **„Show 1”**. W dzienniku walki rzut ataku **bez** premii z Charyzmy (rozwiń wpis rzutu: najedź na liczbę rzutu).
6. **[autor]** **Wymierzony strzał** (włącz Szybkie sztuczki, jeśli nie masz akcji): w rozwiniętym rzucie premia **+ modyfikator z Charyzmy**, status **„Show 2”**. **Screen rozwiniętego rzutu.**
7. **[autor]** (AT_Debug_RestoreTricks, jeśli trzeba) **Salwa** z Szybkimi sztuczkami: premia +Cha na **każdym** celu, „Show 3”.
8. **[autor]** **Rozszczepiony strzał** z Szybkimi sztuczkami: premia +Cha na strzale i **na odbiciach**, „Show 4+”. Sojusznik w promieniu 6 m: najedź na jego portret, status **„Show: brawa”** (+1 do testów ataku). Ty: status **„Finał Show”**. **Screen.** Drabinka: wraca **akcja** (napis „Zwrot: akcja”; jeśli akcję już wydałeś, ikona akcji znów pełna; jeśli nie, zwrot przepada, to zamierzone). **Screen paska akcji.**
9. **[autor]** Zakończ turę. W następnej turze: „Finał Show” znika na jej początku. **Lacerating: Krwawa rana**, potem **Lacerating: Toksyna** (powtórka): status Show znika, drugi Lacerating **bez** premii. Potem **Echo**: „Show 1”, bez premii.
10. **[autor]** **Zwykły atak** łukiem w trakcie ciągu: Show znika od razu.
11. **[autor]** **Szybka ręka** w środku ciągu (w nowej walce, bo raz na walkę): Show bez zmian.
12. **[autor]** W kolejnej turze **Rozszczepiony strzał jako 1. skill**: bez premii na strzale i na odbiciach.

**D. Drabinka zwrotów (ta sama albo nowa walka)**
13. **[autor]** Zabij wroga skillem (najlepiej słabego) w swojej turze: zwrot (pierwszy w turze = akcja, drugi = akcja dodatkowa, trzeci = trik). Napis i wpis w dzienniku „Zwrot: …”. **Screen dziennika.**
14. **[autor]** Naturalny krytyk skillem (jeśli się trafi): kolejny szczebel. Krytyk na **odbiciu** Splittinga: nic.
15. **[autor]** Echo (A3): Echo w wroga z małą liczbą HP, zakończ turę. Na początku Twojej tury powrót Echa ma go zabić: zwrot „akcja” (nie wydałeś jeszcze akcji, więc przepada; ważny jest napis/log). Napisz mi „krok 15”, sprawdzę log.
16. **[agent]** Na Twoją prośbę w trakcie Twojej tury: `at_ladder crit`, `at_ladder kill`, `at_ladder show4` (akcja → akcja dodatkowa → trik; drugi `crit` w tej samej turze: nic) i `at_show 3` (następny skill: „Show 4+”, premia, aura). Napisz „krok 16, moja tura”.

**E. Szybkie sztuczki krótko:** jak P1-A kroki 11–16 (1 → 2 → 4 → 8, szary przy braku trików, nowa tura 1).

**F. Koniec**
17. **[autor]** Napisz **„P1-B zrobione”** + screeny z kroków 3, 4, 6, 8, 13 i listę rzeczy, które się nie zgadzały (numer kroku + jedno zdanie).
18. **[agent]** `at_turn`, `at_show`, `at_ladder`, `at_quick`, `at_watch off`, logi (`AT_TurnLog.json`, `AT_WatchLog.json`, `AT_ScriptLog.txt`) i raport.

**Ryzyka sprawdzane w P1-B:** T2.4 `RollBonus(Attack,CharismaModifier)` (krok 6), T2.5 `RestoreResource(BonusActionPoint,1,0)` (2. zwrot), T2.6 zabójca przy obrażeniach skoku i Mocy (`KilledBy`, log), T2.7 kolejność `AT_ECHO_OWNER` / `TurnStarted` (krok 15), aura z `not Self()` (krok 8).

---

# Most plikowy: test po buildzie 0 (ok. 5 min)

Cel: sprawdzić, czy agent (Claude) może sam wydawać komendy modowi w działającej grze i czytać wyniki. Projekt: `docs/projekt_most.md`.

**Ty (autor):**
1. **Mod Manager** (`BG3Tools\ModManager\BG3ModManager.exe`): ArrowTrickster włączony, build 0 (godzina i rozmiar w `docs/STAN_PROJEKTU.md`, sekcja „Ostatni build”). Kliknij „Export order to game” (jak zwykle).
2. **Uruchom grę** i wczytaj save `AT_TEST_13`. Poczekaj, aż postać stoi w świecie (koniec ekranu ładowania).
3. **Konsola SE:** osobne czarne okno, które otworzyło się razem z grą (na pasku zadań Windows; `Alt+Tab`). Kliknij w nie myszą, żeby pisać.
4. Wpisz `!at_bridge on` i naciśnij **Enter**. W oknie pojawi się `[AT] bridge: WLACZONY …` i `[AT] bridge: petla start …`.
5. Wróć do gry (`Alt+Tab`). Nie zamykaj konsoli. Stój spokojnie (bez walki i dialogu).
6. Napisz mi w czacie: **„most włączony”**.

**Ja (agent), bez Twojego udziału:**
7. `python -I tools/bridge.py status` → puls mostu świeży, wynik `at_bridge status` = `ok`.
8. `python -I tools/bridge.py send at_tempo` → wynik `ok`, w wyjściu linie `tempo: …`.
9. `python -I tools/bridge.py send at_test static` → wynik `ok` po zakończeniu testów (`TEST static: PASS …`), raport `AT_TestReport.json` (w tym nowe `S.BRIDGE.*`).
10. Kontrola ochrony: `send at_nope` (ma być `blad`, bez wykonania). Ponowne wysłanie tego samego `id` sprawdza test statyczny `S.BRIDGE.UNKNOWN_AND_DUP`.
11. Napiszę Ci, czy most działa. Jeśli nie: dostaniesz jedno polecenie do wpisania w konsoli (zapas: `!at_bridge status` i zrzut okna konsoli).

**Na koniec (opcjonalnie):** `!at_bridge off` w konsoli. Most i tak wyłącza się sam przy wczytaniu save'a, na którym nie był włączony.

## P2 (ZALICZONY 2026-11-30, build 8f; wynik w `decyzje_i_zmiany.md`)
- [x] Build 0: Karlach (AT 13) po wczytaniu ma pasywkę „Dodatkowa akcja” (`!at_sync` pokazuje ją jako dodaną) i 2 akcje na turę w walce; drabinka (szczebel „akcja”) nie przywraca ponad 2. Duergarka (AT 8) jej nie ma. Tooltip PL/EN.

### P2-A. Krótka próba R8 po buildzie 1 (ok. 10 min, wyjątek jak P1-A)
1. Wczytaj save z Karlach (AT 13), poczekaj 2 s, `!at_bridge on`. Resztę agent robi przez most (`at_sync`, `at_test static`, filtr `S.RANK`).
2. Autor: czy na pasku i w księdze jest „Wymierzony strzał II” (3k8 w tooltipie), a zwykłego „Wymierzonego strzału” nie ma; czy II zajął miejsce starego na pasku (R9). Screen paska.
3. Zapis, wyjście do menu, ponowne wczytanie: czy „Wymierzony strzał” nie wrócił (R8).
- Build 1c (zastępuje kroki wyżej): na pasku i w księdze tylko „Wymierzony strzał II”; pasywka „Mistrzostwo trików II” widoczna w karcie postaci; `at_sync`: „niższa ranga nadal na postaci: -”.
- Build 2: Karlach (13) ma tylko „Wymierzony strzał III” (4k8 w tooltipie), w karcie „Mistrzostwo trików III”, bez „II”; po strzale status „Odmierzony krok” zamiast „Pewny cel”, ruch o połowę (czy także reszta ruchu w tej turze?). Duergarka (8) bez zmian: „Wymierzony strzał II”. Agent: `at_sync`, `at_test static`.
- Build 3: Duergarka (8): „Salwa sztuczek II” (warianty Krwawa mgła / Zgnilizna), „Strzała echa II”; zwykłe Salwa i Echo zniknęły; w opisie „Mistrzostwa trików II” trzy skille. Echo II: powrót ok. połowy obrażeń broni (log walki), licznik tury nadal startuje turę przy powrocie (`AT_TurnLog.json`: `echo`). Salwa II: Atut sztukmistrza pełny (porównać z I). Karlach (13): Salwa II i Echo II (rang III jeszcze nie ma).
- Build 4–5: Duergarka (8) „Rozdzierająca strzała II”: cel z innym moim debuffem → nowy od razu II; ponowne II bez rzutu (P2.5). Karlach (13) „Rozdzierająca strzała III”: po strzale moje debuffy na celu +1 tura (log `debuffroll[lacerating III]`; „nie odczytano tur” = R4 FAIL).
- Build 6: Karlach (13) „Salwa sztuczek III”: strefa 6 m (podgląd), trzy zestawy, „Żar i niedola” nakłada Rozżarzenie + Niedolę (jeden rzut k20 na cel).
- Build 7: Karlach (13) „Strzała echa III”: na początku tury wybuch 4 m (ok. 3/4 broni każdemu wrogowi w strefie, dziennik walki), moje debuffy na celu głównym znikają, Atut: pełny na głównym, połowa na pobocznych z moim debuffem; licznik tury startuje turę (`AT_TurnLog.json`: `echo`).
- Build 8: Szybka ręka II (Duergarka): Ty i sojusznicy w 6 m dostają „Zręczne dłonie” (+1k4 do ataku, 2 tury), triki odzyskane raz (nie razy liczba sojuszników). Szybka ręka III (Karlach): skill A, Szybka ręka III, znów skill A → Show rośnie (nie reset); trzeci raz A → reset.
- Na koniec: `at_test static` przez most (agent) + `at_test state` (agent, `--safe`, tylko gdy autor napisze, że stoi w bezpiecznym miejscu na save'ie testowym).

---

# Pakiet 3: próba P3-A po buildzie 5 (ok. 30–40 min; build 2026-11-30 12:52:56, pak 1 940 891 B)

Projekt: `docs/projekt_pakiet3.md`. Sprawdzamy ryzyka przed dalszymi buildami: S1 (czy przechwycenie anuluje atak bronią), S2 (okienko bez reakcji, koszt w trikach), S4 (koszt Kroku w mroku II/III), S5 (zniżka w cieniu na Aimedzie), S8 (pytaj/automat), S9 (ruch strzału przy przechwyceniu), S10 (strzał bez obrażeń), plus napisy Show.
**[autor]** = Ty, **[agent]** = ja przez most. Postać: **Karlach (AT 13)**. Gdy brakuje trików: spell **AT_Debug_RestoreTricks** z paska.
Pak jest już zainstalowany (gra była zamknięta).

**A. Start**
1. **[autor]** Uruchom grę, wczytaj `AT_TEST_13`, poczekaj, aż postać stoi. Konsola SE (`Alt+Tab`): `!at_bridge on`, Enter. Wróć do gry.
2. **[autor]** Napisz w czacie **„most włączony”** (jeśli stoisz bezpiecznie: dopisz „stoję w bezpiecznym miejscu na save'ie testowym”).
3. **[agent]** `at_sync` (dokłada nowe pasywki i skille), `at_test static`, `at_step`, `at_sentinel`, `at_shadow`, `at_watch on`. Odpiszę **„gotowe”**.

**B. Poza walką (screeny)**
4. **[autor]** Karta postaci → pasywki: są **Cienisty łucznik**, **Odskok**, **Strażnik mroku II**; opisy **Mistrzostwo trików II/III** kończą się na „Krok w mroku II/III”. **Screen.**
5. **[autor]** Pasek / księga: **Krok w mroku III**, **Strzał teleportujący**, **Strażnik mroku II** (przeciągnij na pasek, jeśli ich tam nie ma). **Screen.**
6. **[autor]** Najedź na **Wymierzony strzał III**: koszt **2 triki**. **Screen.** Napisz **„krok 6”**.
7. **[agent]** `at_shadow on` (wymuszam stan „W cieniu”; ikona na portrecie). Odpiszę „najedź”.
8. **[autor]** Stój w miejscu (ruch może zdjąć wymuszony cień). Najedź znowu na **Wymierzony strzał III**: oczekiwane **1 trik** (ikona może świecić). **Screen.** Napisz **„krok 8”**. (Jeśli dalej 2: próba D4a nie działa, w buildzie 9 przechodzimy na zwrot z Lua.)
9. **[agent]** `at_shadow off`.

**C. Walka (2–3 wrogów, sojusznik w pobliżu; co najmniej 10 trików)**
10. **[autor]** Twoja 1. tura. Kliknij **Strażnik mroku II**: na portrecie status **Strażnik mroku**. Kliknij drugi raz: status znika. Trzeci raz: wraca (zostaw włączony). **Screen** portretu.
11. **[autor]** **Krok w mroku III** gdziekolwiek (zużywa akcję dodatkową). Najedź znowu: oczekiwane **bez ikony akcji dodatkowej, 2 triki**. **Screen.** Użyj. Najedź: **3 triki**. **Screen.** Użyj. Najedź: skill **szary** (4. użycie). **Screen.**
    Sprawdź też: czy przy **Kroku w mroku** widać **ciemny** efekt (nie jasny z Misty Step). **Screen w trakcie animacji.**
12. **[autor]** Napisy Show: **Rozdzierająca strzała** (dowolny wariant), potem **Strzał teleportujący** we wroga (przenieś go w dowolne miejsce): nad Karlach napis **„Show II”**. Jeśli zostało: **Wymierzony strzał III** (Szybkie sztuczki, jeśli brak akcji): **„Show III”**. **Screen** napisu.
    Sprawdź też: czy przy **Strzale teleportującym** widać **ciemny** efekt (nie jasny z Misty Step). **Screen w trakcie animacji.**
13. **[autor]** **Strzał teleportujący** po raz drugi w tej turze: ma być **szary** (raz na turę). Zakończ turę.
14. **[autor]** Tura wroga: gdy wróg atakuje **sojusznika**, pojawi się **okienko „Strażnik mroku”** → **Tak**. Oczekiwane: atak anulowany (dziennik walki), Karlach odgrywa strzał z łuku w atakującego **bez obrażeń**, triki **−2**, nad Karlach **„Strażnik: następne 4”**. **Screen** okienka i dziennika. Zapisz, czy w dzienniku jest pudło, trafienie albo nic.
15. **[autor]** Następny atak wroga na sojusznika: okienko → **Tak**: triki **−4** razem (2 + 2), napis **„Strażnik: wyczerpany”**. Kolejny atak: **bez okienka**. Napisz **„krok 15”**.
16. **[autor]** (S8, jeśli walka trwa albo w następnej walce) Panel reakcji (ikona nad paskiem akcji, obok reakcji): przy **Strażniku mroku** przełącz na **automatycznie** (zawsze). Nowa walka: włącz postawę, przechwycenie bez okienka. Napisz, czy było okienko.
17. **[autor]** Twoja następna tura po przechwyceniu: Tempo **nie** dodaje trików (Strażnik I/II kasuje Tempo). Dokończ walkę.

**D. Koniec**
18. **[autor]** Napisz **„P3-A zrobione”** + screeny (kroki 4, 5, 6, 8, 10, 11, 12, 14) i listę rzeczy, które się nie zgadzały (numer kroku + jedno zdanie).
19. **[agent]** `at_step`, `at_sentinel`, `at_turn`, `at_tempo`, `at_watch off`; odczyt `AT_TurnLog.json` (`step_used`, `sentinel_intercept`), `AT_WatchLog.json` (koszt Aimeda w cieniu), `AT_TempoLog.json` (`sentinel`), `AT_ScriptLog.txt`. Raport S1, S2, S4, S5, S8, S9, S10.

## P3: dodatkowe sprawdzenia po buildach 7–8 (na test zbiorczy P3; P3-A bez zmian)
- **Build 7, Sentinel III (Karlach AT 13):** na pasku **Strażnik mroku III** (zamiast II), w karcie postaci „Strażnik mroku III”. W jednej rundzie wroga kolejne przechwycenia: triki −2, −3, −6, −10, −15 (napisy „Strażnik: następne 3 / 6 / 10 / 15”); bez „wyczerpany”. Po Twojej następnej turze znowu −2. Tempo po przechwyceniu działa normalnie. Agent: `at_sentinel`, `AT_TurnLog.json` (`sentinel_intercept`, `sentinel_round`).
- **Build 8, Znikający łucznik (Karlach 13, Duergarka nie ma: poziom 8):** w karcie „Znikający łucznik”. Wróg trafia Karlach → okienko → **Tak**: ruch Misty Step, Karlach znika (niewidzialna), potem pojawia się ok. 3 m dalej od atakującego; triki −1, reakcja zużyta. Niewidzialność zostaje po obrażeniach tego ataku, znika po Twoim następnym strzale/skillu; **Krok w mroku jej nie zdejmuje**. Agent: `at_vanish` (próba bez walki: `at_vanish sim`), log `vanish: teleport`.

---

# Wspólny test zbiorczy P3 + P4 (ok. 90–120 min; build 2026-11-30 14:47:54, `backup/ArrowTrickster_P4_build6.pak`, zainstalowany)

Zastępuje osobne P3-A i test zbiorczy P3 (autor: „testy później”, oba pakiety razem). Każdy build ma własny commit, więc błąd da się przypisać do buildu (lista commitów na końcu).
**[autor]** = Ty, **[agent]** = ja przez most. Postacie: **Karlach (AT 13)** ma wszystko z P3 i P4; **Duergarka (AT 8)** ma rangi II (Krok w mroku II, Strażnik mroku II, Przebijający strzał II) i blokadę Kroku po Wymierzonym strzale. Gdy brakuje trików: spell **AT_Debug_RestoreTricks** z paska (nic nie kosztuje).

**Przypomnienie:** konsola SE = czarne okno otwierane razem z grą (`Alt+Tab`); wpisujesz komendę z `!` i naciskasz Enter. Screen: `Win + Shift + S`, wklej do czatu. Tooltip: najedź myszą na ikonę i poczekaj sekundę. Dziennik walki: ikona zwoju w prawym dolnym rogu ekranu.

## A. Start (5 min)
1. **[autor]** Uruchom grę, wczytaj `AT_TEST_13`, poczekaj, aż postać stoi w świecie.
2. **[autor]** Konsola SE: `!at_bridge on`, Enter. Wróć do gry.
3. **[autor]** Daj Karlach **sztylet w slocie broni do walki wręcz** (ekwipunek, slot broni głównej walki wręcz; łuk zostaje w slocie dystansowym). Potrzebny do Detonatora.
4. **[autor]** Napisz w czacie **„most włączony”**. Jeśli stoisz bezpiecznie na save'ie testowym, dopisz **„stoję w bezpiecznym miejscu na save'ie testowym”**.
5. **[agent]** `at_sync` (dokłada nowe pasywki i skille obu postaci), `at_test static` (+ `state`, jeśli bezpiecznie), `at_step`, `at_sentinel`, `at_shadow`, `at_vanish`, `at_glyph`, `at_deto`, `at_watch on`. Odpiszę **„gotowe”** i podam ewentualne FAIL-e.

## B. Poza walką: karta postaci, pasek, tooltipy (15 min, screeny)
6. **[autor]** Karlach, karta postaci, pasywki: **Cienisty łucznik, Odskok, Znikający łucznik, Strażnik mroku III, Baśniowa łowczyni**; opis **Mistrzostwa trików III** kończy się na „Krok w mroku III, Przebijający strzał III”. **Screen.**
7. **[autor]** Pasek albo księga Karlach (przeciągnij na pasek, czego brakuje): **Krok w mroku III, Strzał teleportujący, Strażnik mroku III, Glif złowieszczego uroku, Przebijający strzał III** (kontener z 6 wariantami), **Detonator**. **Screen.**
8. **[autor]** Tooltipy (screen każdego):
   - **Przebijający strzał III** (dowolny wariant): koszt akcja + 2 triki, rzut obronny na **Siłę** z liczbą ST (ma być 8 + biegłość + mod Cha), obrażenia z kości broni.
   - **Glif**: akcja + 3 triki; poza walką albo w 1. rundzie **szary** (działa od 2. rundy).
   - **Detonator**: koszt tylko akcja; bez sztyletu **szary** (zdejmij sztylet na chwilę, zobacz, załóż z powrotem).
   - **Wymierzony strzał III**: 2 triki.
   Napisz **„krok 8”**.
9. **[agent]** `at_shadow on` (wymuszam stan „W cieniu”, ikona na portrecie). Odpiszę „najedź”.
10. **[autor]** **Nie ruszaj się.** Najedź na **Wymierzony strzał III**: oczekiwane **1 trik** (próba zniżki w danych). **Screen.** Napisz **„krok 10”**. (Dalej 2 = zniżka w danych nie działa, przejdę na zwrot z Lua.)
11. **[agent]** `at_shadow off`. Próba bez walki: `at_vanish sim` (Karlach ma zniknąć i pojawić się ok. 3 m dalej). Napiszę, co pokazał log.
12. **[autor]** Po kroku 11: czy Karlach była niewidzialna i czy przesunęła się o ok. 3 m? Jedno zdanie.

## C. Walka 1 (Karlach; 3–4 wrogów blisko siebie, sojusznik obok; co najmniej 10 trików) (30 min)
13. **[autor]** **Tura 1.** Kliknij **Strażnik mroku III**: na portrecie pojawia się status. Kliknij drugi raz: znika. Trzeci raz: wraca (zostaw włączony). **Screen** portretu.
14. **[autor]** **Krok w mroku III** gdziekolwiek. Sprawdź **ciemny efekt** (nie jasny z Misty Step), **screen w trakcie animacji**. Najedź na Krok: **2 triki, bez ikony akcji dodatkowej** (screen), użyj; najedź: **3 triki** (screen), użyj; najedź: **szary** (screen).
15. **[autor]** Napisy Show: **Rozdzierająca strzała** (dowolny wariant) we wroga, potem **Strzał teleportujący** we wroga (przenieś go w dowolne miejsce): nad Karlach **„Show II”**. Przy Strzale teleportującym sprawdź **ciemny efekt** (screen w trakcie animacji). Jeśli starczy akcji i trików (Szybkie sztuczki): **Przebijający strzał III**, nad głową **„Show III”**. **Screen napisu.** Drugi Strzał teleportujący w tej turze: **szary**.
16. **[autor]** **Glif** w tej turze: **szary** (1. runda). Zakończ turę.
17. **[autor]** **Tura wroga:** gdy wróg atakuje sojusznika, pojawi się **okienko „Strażnik mroku”**: kliknij **Tak**. Oczekiwane: atak anulowany (dziennik), Karlach strzela z łuku **bez obrażeń**, triki **−2**, napis **„Strażnik: następne 3”**. Kolejne przechwycenia w tej samej rundzie: **−3 / −6 / −10 / −15** (napisy 6, 10, 15). **Screen okienka i dziennika** (zapisz: pudło, trafienie czy nic).
18. **[autor]** Gdy wróg **trafi Karlach** (obrażenia): **okienko „Znikający łucznik”**: **Tak**. Ruch Misty Step, Karlach **znika**, potem pojawia się ok. **3 m dalej od atakującego**; triki −1. Po obrażeniach tego ataku nadal niewidzialna. **Screen.**
19. **[autor]** **Tura 2.** Tempo dało triki normalnie (Strażnik III nie kasuje Tempa). Jeśli Karlach jest niewidzialna: **Krok w mroku** jej **nie zdejmuje**, dowolny strzał **zdejmuje**.
20. **[autor]** **Glif** (teraz aktywny) w grupę wrogów: na ziemi obiekt (słup światła jak Moonbeam), na portretach wrogów w 8 m status **„Złowieszczy urok”**. **Screen.**
21. **[autor]** **Rozdzierająca strzała** we wroga **w glifie**: nowy debuff ma **3 tury** (najedź na status na portrecie wroga). Wróg **poza glifem**: **2 tury**. **Screen obu.**
22. **[autor]** **Przebijający strzał III** wzdłuż linii wrogów (wybierz wariant, np. Krwawa rana): każdy w linii dostaje obrażenia; kto **nie zdał** rzutu na Siłę: debuff + **Powalenie** + **„Przygwożdżony”**; kto zdał: same obrażenia. **Screen dziennika.** Zapisz, czy powalony wróg w **swojej następnej turze** leżał całą turę (bez ruchu), a w kolejnej wstał.
23. **[autor]** Wróg z co najmniej 2 Twoimi debuffami ma na portrecie **„Gotowy do detonacji”**. **Detonator** w niego (z daleka): Karlach **teleportuje się obok** celu, cios sztyletem **zawsze trafia** (w dzienniku bez rzutu), obrażenia od **mocy**, wszystkie Twoje debuffy z celu znikają, Karlach **zostaje przy celu**. **Screen dziennika** i miejsca, gdzie stoi Karlach. Napisz, czy teleport był **przed** ciosem czy **po** nim.
24. **[autor]** Dokończ walkę. Krytyk przy wyniku **19** (Baśniowa łowczyni): jeśli się trafi, screen.

## D. Walka 2 (Duergarka AT 8, rangi II; 15 min)
25. **[autor]** Przełącz się na Duergarkę. **Wymierzony strzał II** (unieruchomienie): **Krok w mroku II** ma być **szary**.
26. **[autor]** Następna tura: Krok w mroku II: 1. za akcję dodatkową, 2. za **2 triki**, 3. **szary**.
27. **[autor]** **Strażnik mroku II**: 1. przechwycenie −2, napis **„Strażnik: następne 4”**; 2. przechwycenie −4 razem, **„Strażnik: wyczerpany”**; przy 3. ataku bez okienka. W następnej turze Duergarki Tempo **nie** daje trików.
28. **[autor]** **Przebijający strzał II**: linia węższa (2 m), powalenie bez „Przygwożdżony” (wróg wstaje normalnie w swojej turze).
29. **[autor]** (opcjonalnie) Panel reakcji: Strażnik mroku na **automatycznie**; w kolejnej walce przechwycenie bez okienka. Napisz, czy było okienko.

## E. Koniec
30. **[autor]** Napisz **„test P3+P4 zrobiony”** + screeny i listę rzeczy, które się nie zgadzały (numer kroku + jedno zdanie).
31. **[agent]** `at_turn`, `at_step`, `at_sentinel`, `at_vanish`, `at_glyph`, `at_deto`, `at_tempo`, `at_watch off`; odczyt `AT_TurnLog.json` (`step_used`, `sentinel_intercept`, `vanish_teleport`, `glyph_extend`, `deto_hit`, `deto_teleport`), `AT_WatchLog.json` (koszt Aimeda w cieniu), `AT_TempoLog.json`, `AT_ScriptLog.txt`. Raport ryzyk: P3 S1–S11, P4 R1–R7.

**Commity do przypisania błędów:** P3: `a0b3f40` (buildy 0–5), `c8b90a7` (5b, 7, 8); P4: `056930f` (1 Baśniowa łowczyni), `43d1b7a` (2 Powalenie, Gotowy do detonacji), `70b3441` (3 Przebijający strzał), `fbe3a56` (4 Glif), `e46a467` (5 Detonator: cios), `033bfd8` (6 Detonator: teleport).

## Po testach automatycznych (2026-11-30, build 8): co zostaje do sprawdzenia ręcznie
Testy `live` L4 (agent przez most) potwierdziły w grze: Glif (+1 tura w strefie), Detonator (teleport obok celu, cios, czyszczenie), Przebijający strzał III (linia, efekty w komplecie, Przygwożdżony 1 tura), Strażnik (dopłaty, debuff atakującego, Tempo, nowa runda), Znikający łucznik (niewidzialność, 3 m, strzał zdejmuje). Kroki wspólnego testu dotyczące tych skutków można pominąć. Zostaje to, czego automat nie widzi (`Osi.UseSpell` omija koszty, Cooldown i warunki; okienek i wyglądu nie widać):

**Karlach (AT 13)**
1. Karta postaci i pasek (kroki 6–7): nowe pasywki i skille, opis Mistrzostwa trików III. Screen.
2. Tooltipy (krok 8): Przebijający strzał (akcja + 2 triki, rzut na Siłę z liczbą ST), Glif (akcja + 3, szary poza walką i w 1. rundzie), Detonator (tylko akcja, szary bez sztyletu), Wymierzony strzał III (2). Screeny.
3. Zniżka w cieniu (kroki 9–10): wymuszony cień, Wymierzony strzał III ma kosztować 1 trik. Screen.
4. Krok w mroku III w walce (krok 14): ciemny efekt (screen w trakcie animacji), koszty 2 i 3 triki, czwarte użycie szare.
5. Strzał teleportujący (krok 15): ciemny efekt, przeniesienie wroga, drugi raz w turze szary; napisy „Show II/III” nad głową.
6. Glif w 1. rundzie szary (krok 16).
7. Prawdziwe przechwycenie Strażnikiem (krok 17): okienko, atak anulowany w dzienniku, strzał bez obrażeń, napisy „Strażnik: następne N”.
8. Prawdziwa reakcja Znikającego łucznika (krok 18): okienko, ruch Misty Step.
9. Detonator (krok 23): wygląd teleportu i ciosu (ruch Shadow Strike), czy wygląda dobrze. Screen.
10. Krytyk przy 19 (krok 24), jeśli się trafi.

**Duergarka (AT 8), rangi II (kroki 25–28):** Krok w mroku II szary po Wymierzonym strzale II i koszty 2 triki; Strażnik mroku II: „następne 4”, „wyczerpany”, Tempo skasowane; Przebijający strzał II bez Przygwożdżonego.

**Opcjonalnie:** Strażnik na automat (krok 29).

## Poprawki F1–F5 (2026-11-30, build 17:32:48): co sprawdzić ręcznie
Przed testem: wczytaj `AT_TEST_13`, w konsoli SE `!at_sync apply` (zdejmuje z postaci spell usuniętego Glifu), potem `!at_bridge on` i napisz agentowi „most włączony, stoję w bezpiecznym miejscu na save'ie testowym” (agent puści testy live L4: Detonator, Przebijający strzał, Strażnik, Znikający łucznik).
1. **Strażnik mroku (F5):** na pasku przełącznik (podświetlony, gdy włączony), włączenie nic nie kosztuje. Wróg atakuje sojusznika: okienko **zanim** wróg wykona animację ataku; po „Tak” atak anulowany, strzał bez obrażeń. Po walce przełącznik sam zgaszony. Screen paska przed i po walce.
2. **Detonator (F4):** teleport szybki (jak Krok w mroku), zaraz potem pchnięcie sztyletem i obrażenia; bez kilkusekundowej przerwy. Napisz, ile mniej więcej trwało od kliknięcia do obrażeń.
3. **Przebijający strzał (F3):** jedna ikona (bez listy wariantów), strzał od razu, z animacją strzału z łuku; trafia tylko wrogów (sojusznik i neutralny w linii bez obrażeń); kto nie zdał rzutu: losowy lekki debuff + Powalenie (III: + Przygwożdżony). Jeśli masz kuszę: sprawdź animację na kuszy.
4. **Salwa i Echo III (F2):** meble, sojusznicy i neutralni w strefie bez obrażeń i debuffów.
5. **Glif (F1):** nie ma go na pasku ani w księdze.

## Poprawki G1–G4 (2026-11-30, build 18:00:36): co sprawdzić
1. **Salwa (G1):** celowanie w ziemię (bez wskazywania przeciwnika); trafia wrogów i neutralnych (żółtych), nie trafia sojuszników ani mebli.
2. **Przebijający strzał (G2):** ruch strzału i efekt jak w DA, bez opóźnienia; trafia wrogów i neutralnych. Napisz, czy jest animacja i ile trwa do obrażeń.
3. **Strażnik (G3):** czy strzał Strażnika jest teraz przed animacją atakującego.
4. **Znikający łucznik (G4):** reakcja także przy obrażeniach z rzutu obronnego (np. „Walnięcie”), nie tylko po trafieniu atakiem.
5. **Kontenery Rozdzierającej strzały i Salwy:** zdejmij ikonę z paska, przeciągnij ją na nowo z księgi zaklęć i sprawdź, czy kliknięcie otwiera listę wariantów (wtedy przyczyną był stary pasek, nie dane).

## Poprawki G5–G6 (2026-11-30, build 18:15:27): co sprawdzić
1. **Salwa (G5):** celowanie w ziemię (pusty punkt obok wrogów); trafia wrogów i neutralnych, nie sojuszników ani mebli.
2. **Zniżka w cieniu (G6):** w cieniu Wymierzony strzał kosztuje 1 trik (tooltip i faktyczne pobranie), poza cieniem 2. Osobno z wyłączonymi i z włączonymi Szybkimi sztuczkami.

## Poprawki G7–G8 (2026-11-30, build 19:48:55): co sprawdzić
1. **Zniżka w cieniu bez Szybkich sztuczek (G7):** Wymierzony strzał, Strzał teleportujący i Przebijający strzał za 1 trik; Rozdzierająca, Salwa, Echo za 1 (bez zmian); poza cieniem jak dotąd.
2. **Zniżka w cieniu z Szybkimi sztuczkami (G7):** dopłata o 1 mniejsza: przy dopłacie 4 Wymierzony = 5, Rozdzierająca = 4 (z 4 trikami: Rozdzierająca tak, Wymierzony nie). Poza cieniem pełna dopłata.
3. **Krok w mroku w cieniu (G7):** 2. użycie za 1, 3. za 2 (poza cieniem 2 i 3).
4. **Strażnik z niewidzialności (G8):** łucznik niewidzialny po Znikającym łuczniku, wróg atakuje sojusznika: okienko Strażnika się pojawia; po „Tak” niewidzialność znika.
5. **Strzał Strażnika (G8):** krótki strzał z mrocznym błyskiem; czy jest przed animacją ataku wroga. Screen albo opis.
6. **Krytyk przy 19:** na koniec, jeśli się trafi.

## Poprawka G9 (2026-11-30, build 20:17:06 z G7b; punkty G7–G8 wyżej bez zmian): co sprawdzić
1. **Znikający łucznik (G9):** po reakcji niewidzialność trwa do końca tury atakującego wroga (albo najpóźniej do początku Twojej tury); strzał lub skill nadal ją zdejmuje.
2. **Krytyk przy 19:** test rzutu usunięty (crash przy wczytywaniu, build 20:03:32); sprawdzić w zwykłej grze, gdy wypadnie naturalne 19. Build po poprawce: 20:10:54.

## Wynik (2026-11-30, build 20:17:06; testy poprawione w 20:41:47): **ZALICZONE, pakiety 3 i 4 zamknięte**
- G5 Salwa w ziemię, G6/G7b zniżka w cieniu (także z Szybkimi sztuczkami i Krok w mroku), G8 Strażnik z niewidzialności i szybki strzał, G9 Znikający łucznik 1 tura, krytyk przy 19 (dziennik walki): OK.
- `at_test static` 564/5 → 5 FAIL to przestarzałe testy, poprawione w buildzie 20:41:47.
- Przy kolejnym wejściu do gry: `at_test static` przez most (oczekiwane 0 FAIL).

## P5 test zbiorczy (poziomy 14–20 + przegląd 1–13; build 12, 2026-11-30 21:14:27)
Dla kogo: autor, krok po kroku. Agent przez most robi testy automatyczne i czyta logi; Ty: start gry, wczytanie, awans, walka, ocena UI. Czas: ok. 60–90 min. Logi: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\AT_ScriptLog.txt` (linie `[AT]`), `AT_TurnLog.json`, `AT_TempoLog.json`.

### P5-A. Przygotowanie (10 min)
1. **Mody.** W menedżerze modów (w grze: „Mody” w menu głównym; awaryjnie BG3 Mod Manager) włącz **UnlockLevelCurve - Level 13-20 | Patch 8** (UUID `a2ffd0e4-c407-8642-2611-c934ea0b0a77`). Kolejność: UnlockLevelCurve wysoko na liście (pod GustavX), Arrow Trickster niżej. Arrow Trickster = build 12 (zainstalowany 21:14). Zapisz kolejność.
2. **Gra.** Uruchom grę (Script Extender ładuje się sam; okno konsoli SE się otworzy). Wczytaj save `AT_TEST_13`. Stań w bezpiecznym miejscu.
3. **Konsola / most.** W konsoli SE wpisz `!at_bridge on`. Napisz w czacie: „most włączony, stoję bezpiecznie na AT_TEST_13”.
4. **Agent (most):** `at_sync` (suchy przebieg; po awansie brakujące pasywki dodaje sam), `at_test static` → oczekiwane FAIL 0 (offline: static 689 / 0).

### P5-B. Awans do 20 (15 min)
1. W konsoli SE wpisz `server` (Enter), potem: `Osi.AddExplorationExperience(Osi.GetHostCharacter(), 100000)` (funkcja z Osiris gry, `Act1_FOR_BottomlessWell.txt:544`; jeśli konsola zgłosi błąd, wklej go do czatu). Powtarzaj, aż portret pokaże awans. Komendy `!at_*` działają dalej (konsola zostaje w kontekście serwera).
2. Kliknij **Awans** (ikona na portrecie / karta postaci) i przejdź każdy poziom po kolei. Na każdym poziomie sprawdź listę „co dochodzi” (screen):
   - 14: **Przepływ**; 15: **Długi pokaz**, **Detonator II**; 16: **wybór featu** + **Rozpęd**; 17: **Ostatni trik** (pula Tricków +2 → 8 z poziomu); 18: **Wielki pokaz**; 19: **Detonator III** (Detonator II znika z pasywek); 20: **Dodatkowa akcja II**, **Wielki finał** (nowy skill na pasku).
   - Jeśli brakuje XP na kolejny poziom: powtórz komendę z punktu 1.
3. **Agent (most):** `at_sync` (oczekiwane: brak braków), `at_test static` (FAIL 0), `at_turn`, `at_quick` (pula 8 + mody).
4. Na karcie postaci: 3 akcje na pasku (od 20). Screen paska i pasywek.

### P5-C. Walka 1: Tempo, Rozpęd, Długi pokaz, Ostatni trik (20 min)
Wróg z kilkoma przeciwnikami. Przed walką włącz **Szybkie sztuczki**.
1. **Przepływ:** skończ turę z **0 Tricków** (bez zwykłego ataku). Na początku następnej tury: +3. Skończ turę z 1+: +2. Log: `tempo: ... +3 (flow_zero)` / `+2 (flow_some)`. 1. tura walki: +1.
2. **Ostatni trik:** ta sama tura, która zaczęła się od 0: pierwszy skill z rzutem (np. Lacerating) ma **ułatwienie** (dziennik walki: dwa k20). Log: `ostatni trik: start tury z 0 Trickow`. Krok w mroku przed skillem **nie** zabiera ułatwienia. Drugi skill już bez ułatwienia.
3. **Rozpęd:** w jednej turze 4–5 skilli z Szybkimi sztuczkami. Dopłaty: **1, 1, 2, 4, 8** (tooltip kosztu + Tricki). Log: `quick: uzycie N w turze, zaplacono doplate X`.
4. **Długi pokaz:** Lacerating (Krwawa rana), Salwa, Splitting, Echo — każdy Twój lekki debuff na wrogu ma **3 tury** (tooltip statusu na wrogu). Log: `longshow: ... 2 -> 3 tur` (debuffy z danych) albo od razu 3 (z rzutu k20).
5. **Drabinka poza turą (decyzja autora):** gdy wróg zginie od krwawienia w swojej turze — brak zwrotu. Log: `ladder: kill bez zwrotu (poza tura)`.

### P5-D. Walka 2: Wielki pokaz, Wielki finał, Detonator II/III (25 min)
Sztylet w slocie broni do walki wręcz (Detonator). 3+ wrogów blisko siebie.
1. **Wielki finał:** na początku tury akcja bonusowa „Wielki finał”. Potem 4 skille z Szybkimi sztuczkami: dopłata **0, 0, 0, 0**, piąte użycie **8**. Log: `wielki final: do konca tury ...`; `!at_finale` (agent) pokazuje pole `finale`. Drugi raz w tej walce niedostępny.
2. **Powtórka w finale:** w tej turze użyj drugi raz tego samego skilla: Show **nie spada** (wskaźnik na portrecie), kolejny inny skill podnosi Show dalej.
3. **Wielki pokaz:** w jednej turze 5 różnych skilli (z finałem łatwo). 5. i dalszy różny skill: w dzienniku walki dodatkowe obrażenia = mod Cha. TurnLog: `show_sync ... apply AT_SHOW_GRAND`. **Do oceny:** czy premia faktycznie wchodzi do obrażeń skilla (VERIFY `DamageBonus`).
4. **Detonator III:** wróg A z 4+ Twoimi debuffami, wróg B w ≤ 9 m od A z co najmniej 1 Twoim debuffem, wróg C bliżej A bez Twoich debuffów. Detonator na A z odległości > 24 m i ≤ 30 m (zasięg rangi II/III). Oczekiwane: cios w A (4 debuffy, 2k10 każdy + Moc), po chwili **wybuch przeskakuje na B** (nie C), B traci Twoje debuffy. Log: `detonator: cios (ranga 3), debuffy 4 (limit 4) -> AT_DETO_D10_4 + Moc` i `detonator: przeskok (ranga 3) ...`. Zabicie B przeskokiem w Twojej turze = szczebel drabinki (`ladder: kill -> zwrot ...`).
5. **Detonator II (opcjonalnie, save sprzed 19):** limit 3, 2k8 (`AT_DETO_D8_3`), zasięg 30 m, bez przeskoku. Tooltip skilla nadal pokazuje 2k6 (D14, tekst bez zmian).

### P5-E. Szybki przegląd 1–13 (10 min, z audytu `docs/projekt_pakiet5.md` pkt 4)
- Krótki odpoczynek: Tricki +50% puli (nie ponad maks.).
- Sztylety: na karcie postaci biegłość w sztyletach (nowa w P5; na starej postaci może wymagać respecu — zgłoś, co widać).
- Evasion (poz. 7): rzut obronny na Zr przy obrażeniach obszarowych — sukces = 0 obrażeń.
- Reszta 1–13: bez zmian od testu P3+P4; `at_test static` przez most wystarczy.

### P5-F. Koniec
Agent (most): `at_test static`, `at_turn log`. Ty: screeny listy awansu 14–20, paska na 20, tooltipów Wielkiego finału / Przepływu / Długiego pokazu; uwagi do tekstów (D10). Zapis wyniku w `decyzje_i_zmiany.md` robi agent.

## BV2 test zbiorczy (pakiet „balans v2 + rdzeń”, buildy 1–10, 2026-12-01)
Projekt: `docs/projekt_balans_v2.md` v4; log buildów: `decyzje_i_zmiany.md` (wpis „pakiet BV2”). Testy automatyczne: `Tests/Cases/BalansV2.lua` (`S.BV2.*`, `ST.BV2.*`; offline static/state PASS). Agent przez most robi `at_sync`, `at_test`, czyta logi; Ty: start gry, wczytanie, awans/respec, walka, ocena UI. Czas: ok. 90 min. Logi: `AT_ScriptLog.txt` (`[AT]`), `AT_TurnLog.json`, `AT_TempoLog.json`.

### BV2-A. Przygotowanie (10 min)
1. Mody: Arrow Trickster = build BV2 (zainstalowany, kopia `backup/ArrowTrickster_BV2_build10.pak`), UnlockLevelCurve włączony (jak P5).
2. Wczytaj `AT_TEST_13`, stań bezpiecznie, `!at_bridge on`, napisz w czacie „most włączony, stoję bezpiecznie”.
3. **Agent (most):** `at_sync` (suchy przebieg). Oczekiwany **nadmiar**: `AT_ExtraAction` (+1 akcja na 10, usunięta), na save'ach 15+/19+ `AT_DetonatorRank_II/III`. Oczekiwany **brak** (sync dodaje sam): `AT_Tempo_II` (na 13), `AT_Evasion` jest już od 7. `AT_Tempo_I` na 13 nie powinien się pojawić (zdejmuje go poz. 10). Potem Ty: `!at_sync apply` (zgoda autora: save'y testowe). Agent: `at_sync` (czysto), `at_test static` (FAIL 0).
4. Na karcie postaci (poz. 13): **1 akcja**, pasywki Tempo, Tempo II (ruch **+3 m** na pasku ruchu), brak „Dodatkowej akcji”.

### BV2-B. Poziomy 1–9 (nowa postać albo respec u Withersa na poz. 1, potem XP jak w P5-B) (25 min)
Na każdym awansie screen listy „co dochodzi”.
1. **Poz. 1:** Evasion, **brak** Strażnika mroku i **brak** Tempo; widoczna pasywka **Trik z ataku**. W walce: **trafiony** zwykły atak bronią → **+1 Trick** (pudło bez zwrotu; decyzja autora po buildzie 10), drugi w tej samej rundzie bez zwrotu (log `tempo: zwykly atak ... -> +1 Trick`). Poza walką bez zwrotu.
2. **Poz. 3:** Tempo + **Tempo I**; **brak** Szybkich sztuczek i Szybkiej ręki. Tempo: koniec tury z 0 → **+3**, z 1+ → **+2** (log `rank1_zero` / `rank1_some`); 1. tura walki +1. Zwykły atak: +1 Trick, a w następnej turze Tempo **0** (log `attack`).
3. **Poz. 4:** Szybkie sztuczki i Szybka ręka są (Echo, Ace jak dotąd).
4. **Poz. 5:** Lacerating w cel z Twoim debuffem: koszt 1, **bez zwrotu** (Tricki −1). Splitting: koszt **akcja + 1 Trick** (tooltip i pasek); w cieniu z Cienistym łucznikiem (od 7) nadal 1; z Szybkimi sztuczkami: 1 + dopłata.
5. **Poz. 7:** Strażnik mroku od razu **ranga II** (2 przechwycenia w walce: 2 i 4 Tricki, kasuje Tempo), brak Evasion na liście 7 (jest od 1).
6. **Poz. 8:** „**Przebijający strzał I**” (nazwa), obrażenia = kość broni **+ mod Zr** (dziennik walki), rzut na Siłę, losowy debuff + powalenie.
7. **Echo I/II/III** (4/6/11): powrót **50% / 75% / 100%** obrażeń broni (dziennik; III = wybuch 4 m).

### BV2-C. Poziomy 10–12 i Detonator (20 min) (save `AT_TEST_13` po `!at_sync apply` albo awans z BV2-B)
Sztylet w slocie walki wręcz, wróg z 3–4 Twoimi debuffami (w tym Krwawienie II i Trucizna I).
1. **Poz. 10:** Detonator na liście awansu (nie na 11); **Tempo II** (+2 / +1, log `zero`/`some`), ruch +3 m; **1 akcja**.
2. **Detonator:** koszt **1 Trick**, **akcja i akcja bonusowa zostają** (pasek), zasięg **12 m** (decyzja autora po buildzie 10). Na celu z 4 debuffami: **8k10** + Moc (`AT_DETO_D10_4`), **bez limitu**, **bez przeskoku**. Log: `detonator: cios, debuffy 4 (bez limitu) -> AT_DETO_D10_4 + Moc, tiki: ...`.
3. **Tiki (B7):** w dzienniku osobne obrażenia Krwawienia (cięte), Trucizny (trucizna) — liczba kości = tik × pozostałe tury (np. Krwawienie II z 2 turami = 4k4). Log `detonator: tury DoT-ow: AT_BLEEDING_II osi=2 ent=2 -> 2 (zgodne)`. **VERIFY:** czy liczba tików zgadza się z tym, co DoT zadałby sam (przesunięcie o 1 → zgłoś `osi`/`ent` z logu; pokrętło `Detonator.TICK_OFFSET`). Rozbieżność `osi`≠`ent` = WARN w logu (bierze mniejszą). Potem Twoje debuffy znikają.
4. **Raz na walkę:** drugi Detonator w tej walce zablokowany (ikona). Nowa walka: znowu dostępny.
5. **Moc:** na 13+ nadal **3k4** (tooltip Atutu sztukmistrza), połowa Mocy 1k4.

### BV2-D. Poziomy 13–20 (15 min)
1. **Strażnik mroku III:** 5 przechwyceń w jednej walce: koszt **2 → 3 → 6 → 10 → 15**, w nowej rundzie **bez powrotu** do 2 (napis kosztu nad głową, log `sentinel[...] przechwycenie N (ranga 3), koszt X`). Po walce od 2.
2. **Znikający łucznik:** **raz na walkę** (drugie obrażenia w tej walce: brak pytania o reakcję).
3. **Rozpęd (16+):** przyspieszony skill (Szybkie sztuczki) — obrażenia broni **−1k8** (dziennik; status „Rozpęd” na portrecie strzelca od rzutu do następnego rzutu bez przełącznika / końca tury). Skill za akcję **bez kary** (status znika przy jego rzucie). W **Wielkim finale** bez kary. Moc i tiki bez kary. **Do oceny (VERIFY):** czy kara wchodzi do pierwszego strzału (status nakładany po zdarzeniu OnCast) i czy skoki Splittinga ją łapią (status trwa do następnego rzutu bez przełącznika).
4. **Poz. 15 i 19:** brak awansu Detonatora; **poz. 19 pusty**; poz. 20: tylko Wielki finał (**bez +1 akcji**).
5. **Salwa:** rzut k20 na zestaw **bez ułatwienia** (log `debuffroll[AT_DREQ_...]: ... k20: N vs 7`, jedna kość); Lacerating nadal 2 × k20.

### BV2-E. Koniec
Agent (most): `at_test static`, `at_deto`, `at_tempo`, `at_sentinel`, `at_quick`. Ty: screeny list awansu 1/3/4/7/10, paska na 10 (1 akcja, Detonator), tooltipów Detonatora, Trik z ataku, Rozpędu, Salwy, Przebijającego strzału I/II. Do decyzji autora po teście: ewentualne `TICK_OFFSET`. Po buildzie 10 (decyzje autora): Detonator 12 m, Piercing z nowymi ID (`AT_Piercing_I/II`, `AT_PiercingRank_I`), zwrot za zwykły atak tylko przy trafieniu, kara Rozpędu może obejmować skoki Splittinga.

### BV2-P. Panel awansu 1–20 po buildzie 11 (2026-12-01 16:25, ponowne przejście)
Nowa postać AT (albo respec na poz. 1), awans po kolei do 20 (XP jak w P5-B). Na każdym poziomie screen panelu. Oczekiwane wpisy (lista z danych, `tmp/panel_1_20.txt`):
- **1:** Trik z ataku, Rozdzierająca strzała I, Atut sztukmistrza, Odskok (Evasion), Triki (pula startowa).
- **2:** Tarcza ze sztuczek, Salwa sztuczek I, Krok w mroku I.
- **3:** Showman, **jeden** wpis Tempo (Tempo I).
- **4:** Strzała echa I, As w rękawie, Szybkie sztuczki, Szybka ręka I.
- **5:** Wymierzony strzał I, Drabinka zwrotów, skill Rozszczepiony strzał, **Większa pula trików** (+2).
- **6:** Mistrzostwo trików II (opis: lista „X I → II”, wersje rangi I znikają z paska).
- **7:** Cienisty łucznik, **Strażnik mroku I** (dawna II: 2 i 4 Tricki).
- **8:** **Przebijający strzał I**.
- **9:** Znikający łucznik, skill Strzał teleportujący, Większa pula trików.
- **10:** Tempo II (ikona szybkiego ruchu), skill Detonator (koszt **3 Tricki**, 12 m).
- **11:** Mistrzostwo trików III (lista „X II → III” i „Przebijający strzał I → II”).
- **12:** Baśniowa łowczyni. **13:** **Strażnik mroku II** (dawna III). **14:** Przepływ. **15:** Długi pokaz. **16:** Rozpęd. **17:** Ostatni trik, Większa pula trików. **18:** Wielki pokaz. **19:** pusty. **20:** skill Wielki finał (ikona bębna).
Sprawdź: ikony się nie powtarzają; czy wpisy puli na 5/9/17 mają nową nazwę (VERIFY `ProgressionId`) i jaką ikonę; czy rangi I znikają z paska na 6 (i Przebijający I na 11, Strażnik I na 13). Na starym save: `!at_sync` (nadmiar `AT_Sentinel_I`, stare ID rang) → `!at_sync apply`.

## BV2-N: nowa postać, awans 1 → 20 (build 12 od 17:43; lista: `docs/TEST_BV2_AWANS.md`)
Zastępuje kolejność BV2-B…BV2-D i BV2-P (stany sprzed buildu 11). Wyniki wpisuje agent: `L<N>.P` (panel), `L<N>.W<k>` (walka), `OK` / `FAIL` + screen lub log.

### BV2-N wyniki
| Punkt | Wynik | Dowód / uwagi |
|---|---|---|
| L0 ekwipunek | FAIL → do przebudowy (R1) | start: rapier + łuk (+ drugi łuk w plecaku); ma być długi łuk + sztylet |
| L2.P | FAIL → poprawione w buildzie 12 | build 11: Salwa i Krok w mroku w dwóch osobnych ramkach „Akcje” (screen autora); build 12: jedna pasywka `AT_Unlock_L2` (na 4: `AT_Unlock_L4`) |
| L6/L11.P | FAIL → poprawione w buildzie 12 | build 11: 6–7 ikon naraz bez informacji, co się zmieniło; build 12: widoczne tylko `AT_Mastery_II/III` z listą zmian, spelle z ukrytych `AT_Ranks_II/III` (VERIFY: czy panel ich nie rysuje) |
| nazwy rang | FAIL → poprawione w buildzie 12 | decyzja autora: nazwy skilli bez cyfr (wzorzec Nightbringer); cyfry tylko w pasywkach ulepszeń |
| L0.A (most, 18:07) | OK | build 12 w grze; `at_sync`: Duergarka AT poz. 1 i Karlach (AT poz. 8) bez braków i nadmiaru, pula OK; `at_test static` PASS 701 / FAIL 0 / SKIP 98 |
| L2–L20.P uwagi autora (18:2x) | do odpowiedzi na końcu | (1) poz. 5: Wymierzony strzał i Rozszczepiony strzał nadal w 2 ramkach „Akcje” (pasywka + lista `AddSpells`); (2) Mistrzostwo trików połączone: OK; (3) Strażnik mroku i Tempo pokazują „II” (pasywki ulepszeń); (4) pasywki „co się zmienia” nie ma w „Właściwościach klasy”?; (5) karta postaci: za dużo pasywek w cechach charakterystycznych, połączyć? |
| L20.A (most, 18:20) | OK | AT poz. 20: `at_sync` czysto (pula 10/10 = 8 z poziomu + Cha 2), `at_test static` PASS 701 / FAIL 0; `at_sentinel` ranga 2, próg 2; `at_deto` 7 grup obrażeń; `at_quick` dopłata 1; `at_tempo`/`at_turn` bez walki. Walki (manekiny) czekają na „stoję bezpiecznie” |
| L20.T (most, `at_test all --safe`, 18:23) | PASS 1184 / FAIL 5 / SKIP 163 | Wszystkie 5 FAIL = **nieaktualne testy** (mod działa zgodnie z BV2): `ST.DROLL.DURATION` 18 s zamiast 12 (na 15+ Długi pokaz daje 3 tury; test nie uwzględnia poziomu); `ST.DROLL.VOLLEY.ONE_ROLL` 3 zamiast 2 niezużytych k20 (B18: Salwa 1 k20 bez ułatwienia); `L2.SPLIT.CHARGE`/`GATE_1`/`GATE_0` (B9: start Splittinga 1 Trick; test liczy dopłaty bez kosztu startu; `GATE_0` rzuca przez Osi z 0 Tricków, więc pula spada do -1, w grze UseCosts to blokuje). Do decyzji: poprawić testy teraz albo przy przebudowie |
| L1.W (19:00) | OK | Trafiony zwykły atak: log `tempo: zwykly atak ... -> +1 Trick, 1 -> 2 / 3.0` i `2 -> 3 / 3.0` (pula 3; `3 -> 3` przy pełnej puli). Pudło, Lacerating (1 Trick bez zwrotu) i brak Tempo na poz. 1: autor potwierdził „wszystko działa”, bez osobnego logu |
| L3.P (19:03) | OK (at_sync) | `at_sync` na poz. 3 czysty (braki/nadmiar `-`, pula 2/3 OK); screen panelu czeka na autora |
| L3.W1 pierwsza tura | OK | walka 1: `tempo: ... #1 +1 (first), Tricki 2 -> 3 / 3.0` |
| L3.W zwykły atak (Karlach poz. 1, 3 akcje) | OK | tylko pierwszy atak w rundzie daje Trika (`zwykly atak ... -> +1 Trick, 0 -> 1`), kolejne nie (zgodne z „raz na rundę”); poz. 1 bez Tempo |
| L3.W2 Tempo I po turze z 1 Trikiem | **FAIL** | Duergarka (poz. 3) kończy turę z 1 Trikiem, a start następnej: `#2 +1 (first), Tricki 1 -> 2` zamiast `+2 (flow_some)` (`AT_TempoLog.json`, t=942684722). Przyczyna: w walce otwartej własnym atakiem `TurnStarted` (t=942562913, `first`, st zapisuje `first=false`) przychodzi 10 ms PRZED `EnteredCombat` (t=942562923), a `Tempo.lua:285` zeruje stan na `first=true`, więc tura #2 znów liczy się jako pierwsza. Traci się +1 Tempo w 2. turze; wystąpi w każdej walce, którą postać sama otwiera atakiem/skillem. Do decyzji autora: (a) poprawić teraz (np. w `EnteredCombat` nie nadpisywać stanu, gdy `st.combat` już równa się tej walce), (b) przebudowa |
| L3.W Tempo I flow_zero / flow_some (19:2x, poz. 4) | OK | Duergarka: `#2 +3 (rank1_zero)` po turze z 0; `#3 +2 (rank1_some)` po turze z 3 (przycięte do maks. 3); Karlach `#3 +0 (attack)` po zwykłym ataku (ale koniec tury z 0 Tricków wymusił debug) |
| L4.W1 Echo I | OK | autor: powrót 4 obr. kłute, rzut 6 + 3 Zr / 2 = 50% (dziennik walki) |
| L4.W2 Szybkie sztuczki | OK | autor: akcja bonusowa ma zostać nieużyta (żaden skill jej nie bierze poza Krokiem w mroku i Szybką ręką; przy włączonych Sztuczkach też nie), sprawdzone ponownie; log `quick: uzycie 1 w turze, zaplacono doplate 1, nastepna 2`; Rozdzierająca strzała za 2 Tricki (1 + dopłata 1) OK |
| L4.W3 Tempo: R6 potwierdzone na Karlach | FAIL (R6) | Karlach `#2 +1 (first)` (1 -> 2) zamiast `attack` +0, bo jej `TurnStarted` (t=943606446) był 20 ms przed `EnteredCombat` (t=943606466): dotyczy też `at_spawn`, nie tylko walk otwieranych własnym atakiem |
| L4.P (19:3x) | OK | autor: jedna ramka „Akcje” |
| L4.W3 kontekst | uwaga autora | Karlach była poza walką i dołączyła do niej, gdy autor zaatakował inną postacią (dołączenie do cudzej walki = `TurnStarted` przed `EnteredCombat`) |
| L5.W1 Splitting koszt i skoki | OK | log `split: #5 no_tricks, cele 3 (hit,hit,hit), doplata 3/3, Tricki 4.0 -> 1.0`; autor: 5 → 1 Tricki (start 1 + skoki 1+2) + akcja; progi `need 1/3/5/5` = koncept v6 (0/1/3/5/5) |
| L5.W2 Splitting obrażenia | OK | autor: 3 cele: 2, 4, 5 (kość + 3 Zr − 2); Moc: pierwszy cel 2k4, skoki 1k4 (połowa). Kara −2 jest w danych celowo (`Spell_Projectile.txt:386`, koncept v6) |
| L5.W3 Splitting + Szybkie sztuczki | OK | log `quick: uzycie 2, doplata 2` + `split: #6 ... doplata 1/1, Tricki 2 -> 1`; autor: łącznie 4 Tricki, z 1 Trikiem nie da się rzucić przy włączonych Sztuczkach (koszt 2) |
| L5.W4 Wymierzony strzał | OK | autor: 21 obrażeń na świeży cel (4+3+5+3+6), 2× modyfikator Zr |
| L7.W1 Strażnik mroku koszt 2 → 4 | OK | log: `przechwycenie 1 (ranga 1), koszt 2 (+0 z Lua), nastepne 4`; `przechwycenie 2 ... koszt 4 (+2 z Lua), nastepne brak (wyczerpany)`; `at_sentinel`: ranga 1, `uses 2`, `intercepts 3` (Karlach 1, Duergarka 2); nazwa bez cyfry (autor) |
| L7.W2 Przechwycenie kasuje Tempo | OK | `tempo: skasowane na nastepna ture ... Umbral Sentinel`; Karlach `#2 +0 (sentinel)` |
| L7.W3 monit reakcji przy kolejnym przechwyceniu | OK (korekta autora) | brak okienka przy ataku na Karlach był prawidłowy: Duergarka nie miała Tricków (blokada progu `EnableCondition`); po debugu Tricków 2. przechwycenie weszło z wyższym kosztem (log `koszt 4 (+2 z Lua)`; screen tury 3: „Melia reaguje, używając Strażnik mroku” dwa razy). Otwarte tylko: czy monit pokazuje koszt 2 czy 4 (dopłata z Lua, `Sentinel.lua:32`) – autor nie zgłosił błędu |
| L7.W4 Strażnik: zasięg reakcji (powtórka, 20:4x) | **FAIL (R10)** | autor: przy pełnych 5 Trickach cała seria ataków wrogów na sojuszników bez monitu; reakcja pojawiała się dopiero, gdy atakowany sojusznik stał ok. 2 m od strażnika, z bliska działało od razu. Dane: `Conditions` ma `not DistanceToEntityGreaterThan(18, context.ObserverPosition, context.Source)` (`Interrupt.txt:24`) i `InterruptContextScope "Nearby;Far"`, więc 18 m nie powinno być ograniczeniem. Log: w walce 4 przechwycenia (każda postać 2: koszt 2 i 4, `at_sentinel` `intercepts 7`, obie wyczerpane), tylko z bliska. Hipoteza (VERIFY): zasięg liczy się inaczej niż w danych (np. `ObserverPosition` albo zakres „Nearby”) lub `Counterspell()` wymaga bliskości. Poprzednia hipoteza o `Counterspell()` anulującym drugą reakcję nieaktualna |
| uwaga autora (poz. 7–8) | do ustalenia | „pojawiły się komórki sztuczek” (UI paska zasobu), autor nie wie, na którym awansie; do sprawdzenia przy awansach 8+ |
| L16.W Rozpęd | NIE TESTOWANE (decyzja autora) | autor 2026-12-01: Rozpęd usuwamy z klasy; na poz. 16 zamiast niego feat. Punkty L14–L19.P pomijane w teście (autor awansuje od razu do 20) |
| L14–L19.P | OK | autor: panele awansu „spoko” (14 Przepływ, 15 Długi pokaz, 17 Ostatni trik, 18 Wielki pokaz; 16 feat zamiast Rozpędu, 19 pusty) |
| L20.P / `at_sync` | OK | poz. 20: czysto u obu postaci, pula 10/10 (po awansie z 13) |
| L20.W2 Wielki finał / Szybkie sztuczki | OK częściowo | log `quick: uzycie 1..4 w turze, zaplacono doplate 0`, `uzycie 4 ... nastepna 8`; piąte użycie (dopłata 8) nie wykonane w tym teście (`at_finale`: status false po turze, `started 2 / ended 2`) |
| L20.W3 Salwa k20 bez ułatwienia | OK | log `debuffroll[AT_DREQ_ROT]: ... k20: 10 vs 7` (jedna kość na cel), analogicznie EMBERBANE i BLOODMIST; Rozdzierająca nadal `2 x k20` |
| L20.W Tempo + Przepływ | OK | `flow_zero +3` (Karlach, 0 → 3), `flow_some +2` (Duergarka 5 → 7, 7 → 9), Karlach po zwykłym ataku `+0 (attack)`; bonus ruchu +3 m to stała pasywka Tempo II (`Passive.txt:425`), autor nie potwierdził liczb na pasku |
| L20.W Duergarka R6 | FAIL (R6) | `#2 +1 (first), Tricki 10 -> 10` zamiast reguły przepływu (ta sama kolejność `TurnStarted`/`EnteredCombat`) |
| Salwa (uwaga autora) | do przebudowy (R14) | autor: „Salwa jest do znerfowania” (rzut k20 na debuff dla wielu celów, AoE zakłada 5 debuffów naraz; w logu 5 celów) |
| L13.P Strażnik II nazwa | uwaga autora | autor: „Strażnik mroku II ma być bez numeru” (lista BV2 dopuszcza cyfrę w pasywkach ulepszeń: Strażnik mroku II, Tempo II); do decyzji przy przebudowie panelu |
| L13.W1 Moc w tooltipie | OK | Atut sztukmistrza: obrażenia od Mocy 3–12 (= 3k4) |
| L13.W2 Strażnik II: 5 przechwyceń | NIE TESTOWANE (decyzja autora) | cztery postacie klasy w drużynie = cała walka „no damage”; zostaje wynik z poprzedniego poziomu. Log: ranga 2, `przechwycenie 1 koszt 2 (+0), nastepne 3`, `przechwycenie 2 koszt 3 (+1 z Lua), nastepne 6`, `tempoCancel` bez kasowania Tempa dla rangi 2 (`cancelTempo false`) |
| L13.W3 Strażnik niespójny (R10) | FAIL (R10, rozszerzone) | autor: ten sam atak raz wywołuje reakcję, raz nie; nie zależy od odległości. Możliwe przyczyny (hipotezy, do potwierdzenia): (a) Duergarka miała 4/8 Tricków, a próg wynosił 6 (`AT_SENTINEL_NEXT_6`, `EnableCondition` blokuje poniżej progu); (b) pierwsza reakcja anuluje atak (`Counterspell()`), więc kolejni obserwatorzy nie dostają monitu; (c) przy 4 postaciach z klasą sprzeczne stany progów u każdej; (d) `HasStringInSpellRoll('Attack')` wyklucza ataki bez rzutu ataku. Brak logu odmów reakcji: do przebudowy dodać diagnostykę Lua |
| L11.P | OK | autor: Mistrzostwo trików III jest (pkt 3) |
| L11.W1 Echo III powrót 100% + wybuch | **FAIL → do przebudowy (R8)** | autor: „powrót echa i tyle”: dziennik walki bez obrażeń od powrotu i wybuchu. Log: `turn: drugi poczatek tury bez konca (pominiety) ... echo 2`, brak wpisów o wybuchu. Echo III nie używa wzoru `/2+(…)/2` z Echa II, więc hipoteza o formule jest za wąska: wspólne dla II i III jest to, że działają przez własne zegary `AT_ECHO_OWNER_II/III` (Echo I działa z `AT_ECHO_OWNER`). Do zbadania przy przebudowie |
| L11.W2 Przebijający strzał II | OK | autor: działa; log `piercing: losowy debuff AT_EXPOSED / AT_BURNING_I / AT_BANE_I`, `gotowy do detonacji ... (nalozony AT_PRONE)` |
| L10.W Detonator | OK (bez zasięgu 12 m) | log `detonator: cios, debuffy 4 (bez limitu) -> AT_DETO_D10_4 + Moc, tiki: AT_DETO_TICK_BLEED_2, _BURN_4, _POISON_2, zdjete: AT_BLEEDING_I, AT_BURNING_II, AT_EXPOSED, AT_POISONED_I`; tury DoT `osi=2 ent=2 -> 2 (zgodne)` (bez przesunięcia o 1); `at_deto`: `strikes 1, ticks 3, cleared 4, otherTargets 0` (bez przeskoku). Autor: koszt w Trickach, akcja dodatkowa zostaje, osobne obrażenia DoT w dzienniku, drugi Detonator tej samej postaci zablokowany. Nie sprawdzono: zasięg 12 m i wymóg sztyletu (autor nie zgłosił) |
| L10.W Tempo II | OK częściowo | Duergarka `#2 +1 (some), Tricki 8 -> 8 / 8.0` (z 1+ → +1, przycięte do maks.). Nie sprawdzono: z 0 Tricków → +2, +3 m ruchu, 1 akcja na pasku |
| L10.W Tempo: maks. zasięg ruchu | do sprawdzenia (prośba autora) | sprawdzić na Tempo II: maks. zasięg ruchu w turze +3 m względem bazy (pasek ruchu / dziennik), osobno z Tempem I (poz. 3–9: brak bonusu?) i po ataku (Tempo skasowane) | 
| L10.W Karlach (R6) | FAIL (R6) | Karlach `#2 +1 (first)` mimo zwykłego ataku w poprzedniej turze (powinno `attack` +0): ten sam błąd kolejności `TurnStarted`/`EnteredCombat` |
| L8.P | OK | autor: Przebijający strzał i feat w panelu; `at_sync` poz. 8 czysto u obu (pula 6/6, +1 z feata) |
| L8.W Przebijający strzał I | OK | koszt akcja + 2 Tricki OK; obrażenia 6 (1k6+3) i 5 (1k6+3), tj. kość broni + mod Zr; ST 16 (8 + Cha 5 + Biegłość 3), rzut 18 = udany (obrażenia kłute bez efektu), rzut 11 = nieudany → odsłonięcie i powalenie (screeny 4–5); nazwa bez cyfry OK |
| L8 kontener (R5 uwaga) | uwaga autora (potwierdza R5: klik w kontener bez wariantu i użycie zwykłego strzału „nie jest OK”; autor: pula na 8 = 6 Tricków) | Przebijający strzał nie ma kontenera. Rozdzierająca strzała bez akcji niedostępna; po włączeniu Szybkich sztuczek da się rzucić tylko warianty z wnętrza kontenera (zgodne z oczekiwaniem), nie sam kontener |
| L7.P | OK | awans na 7 w porządku (autor) |
| L6.P (20:1x) | OK | autor: awans OK, tylko Mistrzostwo trików; `at_sync` poz. 6 czysto u obu |
| L6.W1 Echo II powrót 75% | **FAIL → do przebudowy (R8, decyzja autora)** | tooltip pokazuje 75%, nazwy bez cyfr na pasku i w księdze OK, ale **powrót zadaje 0 obrażeń** (autor: dziennik walki bez obrażeń, także na zwykłych przeciwnikach); log: `turn: brak CastedSpell po 5000 ms dla AT_Echo_II`. Podejrzana przyczyna: formuła `MainRangedWeapon/2+(MainRangedWeapon/2)/2` w `Spell_Shout.txt:110` (`AT_Echo_Return_II`); vanilla używa tylko `MainRangedWeapon/2` (`Spell_Projectile.txt:2469`), a powrót I (50%) działał (4 obr. w L4). VERIFY w grze |
| L6.W2 Rozdzierająca II | OK | autor: koszt 1 + dopłata Szybkich sztuczek 1 = 2 (przy włączonych Sztuczkach); Krwawienie I na 2 tury, ponowne nałożenie → Krwawienie II na 4 tury (log `nalozone: AT_BLEEDING_II`); tooltip Krwawienia 5–10 |
| L5.P (pierwsza uwaga) | FAIL (R7) | poz. 5: dwie ramki „Akcje”: jedna z Wymierzonym strzałem, druga z Rozszczepionym strzałem |
| L4 uwaga | uwaga autora | Karlach nadal ma 3 punkty akcji (z respecu); `at_sync` poz. 4 czysto u obu |
| Karlach respec | uwaga autora | po respecu zostaje z pulą 3 Tricków na poz. 1 (powinno być 2); `at_sync` pokazuje „pula 3.0/3.0 OK (poziom 2 + mody 1)” – resztka po respecu/progu puli, do sprawdzenia |
| Tricki w panelu | pominięte (autor 2026-12-01) | autorowi chodziło o strzałkę przejścia życia poziom → poziom, nie o ramkę zasobu; Drabinka i Większa pula (3 → 5) są | ramka jak „Zwiększono poziom zdrowia”; porównanie z mnichem (ki) |
