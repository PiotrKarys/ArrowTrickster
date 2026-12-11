# Decyzje obowiązujące (wyciąg, stan 2026-12-10)

Pełny dziennik 2026-11-25 … 2026-12-06 (bez zmian): `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`. Zasady architektury i pułapki silnika: `docs/zasady/00_ZASADY_I_PULAPKI.md`. Odrzucone i otwarte: `docs/zasady/01_ODRZUCONE_I_OTWARTE.md`. Nowe decyzje dopisuj na końcu tego pliku (`## RRRR-MM-DD: temat`).

## Klasa i progresja
- Klasa 1–20, bez podklas i czarowania, szkielet i tożsamość łotra; k8, rzuty obronne Zr/Cha, lekki pancerz, broń prosta, łuki, kusze, sztylety (bez średniego pancerza, A10). Multiclass obsługiwany danymi, bez celu balansowego.
- Progresja v6 (`docs/projekt_progresji.md`); featy na 4/8/12/16, poz. 19 bez nowej cechy. Poziomy 13–20 wymagają UnlockLevelCurve.
- Rangi tylko przez Mistrzostwo trików I/II/III (5/7/11): Gwóźdź programu i Przetasowanie. Pozostałe skille bez rang (2026-12-04).
- Na 3 i 9 wybór Tempo / Showman; Wybór sceniczny B na 3/9/13 (Kurtyna, Oklaski, Bis).
- Ekwipunek: krótki łuk ×2 (pierwsza grupa przepada) + sztylet (2026-12-03).

## Zasób i rytm walki
- Pula: `TRICKS_PER_LEVEL = 3` (`tools/balans.json`) na poz. 1/4/8/12/16, multiclass też na poz. 1; `AT_TricksPool` +1 za każde 4 pkt modyfikatorów Zr+Cha; krótki odpoczynek 50%, długi 100% (2026-12-06).
- Zwykły trafiony atak: +1 Trick raz na rundę; we własnej turze blokuje najbliższy zwrot Tempa.
- **Atak okazyjny poza własną turą** (2026-12-05): +1 Trick jak zwykły atak, zeruje Rytm, **nie blokuje** Tempa (`Mechanics/Tempo.lua`, `M.CountsAttack(inTurn)`).
- Tempo: 1. tura walki +1; dalej +3 przy 0 Trikach na końcu poprzedniej tury, +2 przy 1+. Strażnik mroku nie wpływa na Tempo.
- Ostatni trik: liczy koniec poprzedniej własnej tury (0 Trików), nie start tury; działa tylko z Tempem (decyzja autora 2026-12-10; od poz. 9 postać ma Tempo i Showmana).
- Szybkie sztuczki od 4: koszt 1/2/4/8, dalej 8; Cienisty łucznik −1 w zasłonięciu (min. 1); przełącznik zawsze dostępny, dopłata tylko w podpowiedzi skilla. Ukłon wygrywa z dopłatą Szybkich sztuczek.
- Wielki finał (20): akcja dodatkowa raz na walkę; trzy szybkie użycia bez dopłaty, potem 1/4/8, dalej 8.

## Skille i efekty
- Rzut triku: Rozdanie 2×k20 od 7 (ułatwienie); każdy efekt dodatkowy k20 od 10 bez ułatwienia.
- Obrażenia i typ broni: Rozdanie, Gwóźdź programu (bez drugiego Zr), 1. cel Serii, Przebicie, 1. strzała Deszczu; statusowe strzały i skoki Serii mają stałe makra (2026-12-06).
- Kubek debuffów: skok poziomu przy 5 turach, reset do 2, maks. 4 tury na najwyższym poziomie (2026-12-05).
- Prestiż: teleport z Lua na wolny punkt obok celu, cios bez ruchu, `AT_DETO_NOAOO` blokuje atak okazyjny (2026-12-05); wymaga 3 różnych rodzin efektów i sztyletu; zabójstwo +3 Triki.
- Strzał teleportujący usunięty (2026-12-03). „Mój debuff” = dowolny status `AT_` na celu, bez sprawdzania źródła; liczony w Lua (D8).

## Architektura i proces
- Data + BG3SE, twarda zależność (SE ≥ v33). Prefiks `AT_` i nowe UUID wszędzie. Staty tylko w `tools/stats_src/`, rejestr `tools/at_registry.json`.
- `at_sync` tylko suchy przebieg (D7); bez wpisów DEPRECATED (brak save'ów z AT).
- `tools/check_mod.py` = bramka `build.ps1`. Wydanie (`build.ps1 -Release`) bez logów, testów i mostu; wszystkie zdarzenia skilli w dzienniku walki.
- Nazwy EN w motywie scenicznym (Showstopper, Dealer's Choice, The Prestige…; zatwierdzone 2026-12-05); PL tylko terminy z gry.
- Luźny pomysł autora to nie decyzja: warianty i pytanie, potem kod.

## 2026-12-04: progresja v6 — zmiany zasad po audycie kodu (przeniesione z `docs/projekt_progresji.md`)
- **Przebicie (B2):** losowy lekki debuff po oblanym rzucie na Siłę wchodzi przy k20 od `K20_PIERCING_DC`; przewrócenie zawsze; przewrócenie z tego samego strzału nie daje mu Atutu (C1).
- **Deszcz sztuczek (B3):** 2. i 3. strzała mają własny rzut na trafienie (k20 + Zr + biegłość przeciw KP celu, bez magii łuku); 20 = krytyk, 1 = pudło; pudło bez obrażeń i bez rzutu triku; efekty broni tylko na 1. strzale; śmierć celu kończy jego serię.
- **Seria (B6):** przeniesienie debuffu na odbicie tylko przy k20 od `K20_SPLIT_CARRY_DC` (bez ułatwienia).
- **Prestiż + Bis (B1):** Bis nie dokłada tiku przy detonacji; działa tylko przez kubek (+2 tury zamiast +1).
- **Oklaski (C3):** zabójstwo ciosem Prestiżu też się liczy (zwrot Prestiżu i zwrot Oklasków, raz na rundę).
- **Wyparowanie (A3):** w ukryciu i niewidzialności celowo nie pyta o przerwanie.
- **Celowe, nie błąd:** przechwycenie Odwrócenia uwagi zdejmuje z atakującego wszystkie twoje debuffy (B5); Ukłon nie obniża dopłaty kolejnych Mignięć (B4).

## 2026-12-10: drabinka bez Showmana (decyzja autora)
- Owacja na stojąco daje zwrot za 4. różną zdolność także bez pasywki Showman (np. ścieżka Tempo); kod `89c5915` bez zmian (`Mechanics/Ladder.lua:55-56`, bramka tylko `AT_Ladder` i własna tura).

## 2026-12-10: przeniesienie z `na-potem/porzadki-planu` (decyzje autora)
- Przeniesione: P8 (`gen_progression_lua.py --check` w `check_mod`), P4 (skok Serii na martwy cel bez obrażeń i Mocy), P5 (koszty i promień Serii z `tools/at_registry.json`, liczby bez zmian), P6 (czyszczenie po walce: Szybkie sztuczki, Znikający łucznik; Strażnik: ostrzeżenie w logu przy braku Tricków na dopłatę), P7A (bez wpisu k20 w dzienniku walki; rzut i efekty bez zmian), P11 (komentarze v6), ostrzeżenie w `tools/balance_v6.py`.
- Seria: martwy cel nie jest celem skoku (`ExtraProjectileTargetConditions "Enemy() and not Dead();"` w `AT_Split_Base`), żeby trup nie przerywał serii; VERIFY w grze.
- Nie przeniesione: P1 (Prestiż po wczytaniu i pamięć Detonatora: zostaje jak jest), P2 (Ostatni trik bez Tempa: zostaje tylko z Tempem), P3 (dwie Salwy na ten sam cel: gra blokuje dwie Salwy naraz).
- Komentarze Ukłonu w `stats_src` poprawione na Z1 (0 Tricków, 0 akcji także z Szybkimi sztuczkami).

## 2026-12-10: centralizacja balansu w `tools/balans.json` (decyzje autora 1–9)
- Wszystkie liczby rozgrywki w `tools/balans.json` (`wartosci`): progi k20, kubek, koszty w Trikach (rejestr: `koszt` z makrem `{{VAL:COST_*}}`, staty `{{COST:SPELL}}`), dopłaty i promień Serii (`SPLIT_HOP_COSTS`, `SPLIT_HOP_RADIUS`; sekcja `splitting` usunięta z rejestru, P5 zastąpione), Strażnik, Szybkie sztuczki, Wielki finał, zasięgi, kości, czasy, HP klasy (`ClassDescriptions.lsx`) i LevelMapy (`AT_SkillBonus`, `AT_Moc`, `AT_MocHalf`) — generowane przez `gen_registry.py`.
- Makra stats_src: `{{VAL:K}}`, `{{IDX:K:N}}`, `{{SUM:K:N}}`, `{{COST:SPELL}}`. Lua: tylko `R.balance` przy ładowaniu modułu do `M.*`.
- Statusy z wartością w nazwie (`AT_QUICK_COST_N`, `AT_SENTINEL_NEXT_N`, `AT_DETO_D10_n`, `AT_STEP_SHADOW_1`): bez szablonu, reguła spójności w `check_mod`.
- Loca: tabela `tools/balans_loca.json` (fragmenty z liczbami balansu w EN/PL); `check_mod` = FAIL, gdy tekst nie zgadza się z balansem. Tekst poprawia autor ręcznie.
- `check_mod` 10d: nieużywane i nieznane klucze, liczby w stałych `Mechanics/*.lua` (wyjątki: `*_MS`, `*_SEC`, `-- TECH:`), literały kosztów/zasięgów/kości/zwrotów w `stats_src`.
- Testy offline bez liczb balansu na sztywno (oczekiwania z `R.balance`). Pominięte (decyzja 9): krytyk 19/20, KP awaryjne 13, `TURNS_UNREAD`, okna ms.
- Refaktor bez zmian w grze: `Public/**` bajt w bajt jak przed (porównanie z kopią), liczby testów jak przed.

## 2026-12-10: Prestiż raz na turę (decyzja autora)
- `AT_Detonator`: `Cooldown OncePerTurn` zamiast `OncePerCombat`; koszt, warunki i rozliczenie bez zmian. Opis EN/PL „Raz na turę”. VERIFY w grze: drugie użycie w tej samej walce.

## 2026-12-10: Prestiż, Szybkie sztuczki, Gwóźdź programu (decyzje autora)
- **Prestiż:** użycie raz na turę (także w kolejnych turach po sobie), zwrot `TRICKS_DETONATOR_REFUND` za zabójstwo ciosem najwyżej raz na rundę walki (`Detonator.RefundRoundOk`).
- **Szybkie sztuczki (kierunek przyjęty, do wdrożenia):** bez przełącznika; pasywka działa zawsze i dopiero gdy akcja jest zużyta. Pierwsze użycie w turze za akcję i bazowy koszt, kolejne za dopłatę `QUICK_COSTS`.
- **Gwóźdź programu (kierunek przyjęty, do wdrożenia):** `OncePerTurn` zostaje, zabójstwo Gwoździem programu zdejmuje cooldown (zamiast 3 użyć z planu `13_plan_i_podzial.md`).

## 2026-12-10: podsumowanie tury, scenariusze offline, ślad Prestiżu, bis Wielkiego finału (decyzje autora)
- **Podsumowanie tury** (`Mechanics/TurnSummary.lua`, OWNS: TurnSummary): na koniec tury status `AT_TURN_SUMMARY` z tekstem „wydane / odzyskane Triki, Rytm (najdłuższy), Tempo w następnej turze”. Tekst podmienia Lua przez `Ext.Loca.UpdateTranslatedString` (funkcja jest w SE v33; VERIFY: czy tekst z serwera widać w dzienniku walki i nad głową). Tylko build testowy (`Log.Enabled()`), `!at_summary on|off`. `check_mod`: uchwyt wpisany w Lua mechaniki liczy się jako użyty.
- **Scenariusze tur offline:** `tools/offline/run_scenarios.py` + silnik `tools/offline/scen.lua` + `tools/offline/scenariusze/*.lua` (6 scenariuszy). Kierunek autora: więcej sprawdzeń bez gry.
- **Ślad Prestiżu:** `M.TRACE = Log.Enabled()` (wydanie: wyłączony od startu, bez próbkowania co 100 ms); reguła `check_mod`: `M.TRACE*/DIAG*/LOG* = true` = FAIL.
- **Wielki finał, bis:** po ostatnim darmowym użyciu Szybkich sztuczek darmowy Prestiż (`Detonator.Encore`: bez kosztu, bez cooldownu, bez wymogu 3 rodzin) we wroga w zasięgu Prestiżu z największą liczbą efektów (remis: bliższy; 0 efektów = brak bisu). Raz na finał, ok. 1,5 s po skillu. Zwrot za zabójstwo bisem liczy się do limitu raz na rundę. VERIFY: licznik użyć rośnie przed `CastedSpell` skilla.
- **Odrzucone:** mądrzejszy wybór rodziny (losowość celowo). **Do planu:** Owacja na stojąco pamięta szczebel (`docs/zasady/01_ODRZUCONE_I_OTWARTE.md`).

## 2026-12-10: Prestiż za plecy celu, porządki dokumentacji
- **Prestiż:** teleport za plecy celu (po drugiej stronie niż postać), propozycja autora: postać nie odchodzi od celu po teleporcie. `Detonator.TP_SIDE = "behind"`, stary punkt `!at_deto tp front` do porównania w grze. Obrót celu (`GetRotation`) nieużyty, bo konwencja kąta Y jest niepotwierdzona.
- **Dokumentacja:** usunięte 48 plików archiwum bez odnośników z kodu i bieżących dokumentów (historia w Git); `docs/BALANS_v6.md` przeniesiony do `docs/archiwum/balans/`. Nowy plan: `docs/PLAN_USPRAWNIEN_OFFLINE.md` (U1 wzorce scenariuszy, U2 losowe tury, U3 model balansu z kodu).
- **BuildInfo.lua:** w repo stały (`build = "dev"`), data buildu tylko w kopii w paku (`gen_buildinfo.py --stamp --out`); `check_mod` woła `gen_buildinfo --check`. Koniec ręcznego pomijania pliku przy commitach.
- **Stare symulacje `sim_klasa_v1*.lua`:** 5 FAIL-i to przestarzałe oczekiwania (Z4 Zguba jako rodzina, Z1 Ukłon wygrywa z Szybkimi sztuczkami, 1. strzała Salwy z broni z 2026-12-06), poprawione; symulacje idą teraz w `run_scenarios.py`.
- **Usprawnienia offline U1–U3:** `run_scenarios.py --save/--baseline/--strict` + `scenariusze/wzorce.json`; `run_fuzz.py` (losowe tury, niezmienniki, minimalizacja do `scenariusze/regresja_*.lua`, `--mutants`); `tools/balance_v7.py` + `docs/BALANS_v7.md` (model na kodzie moda, polityka: przeszukiwanie planów 4 rund). Decyzje autora 2026-12-10: stare modele `tools/balance_v6.py` i `tools/balance_model.py` usunięte (historia w Git, różnice opisane w `docs/BALANS_v7.md`); krótki fuzz (`--n 400 --seed 1`, ~3 s) jako druga bramka `build.ps1` po `check_mod` (wybór Claude: niezmienniki nie zależą od liczb balansu, więc nie blokują zamierzonych zmian; scenariusze ze wzorcami zostają poza bramką, bo zmieniają się przy każdej zmianie liczb).

## 2026-12-10: Prestiż, teleport za plecy względem kierunku celu (decyzja autora po teście w grze)
- Test w grze: teleport „za plecy” lądował po drugiej stronie celu niż postać, nie za plecami celu; z 1,0 m postać przed ciosem cofała się do ok. 2,0–2,2 m (ślad: 4/4 dziś, 19/30 wcześniej).
- **Wariant A:** domyślny tryb `facing` liczy plecy z obrotu celu (`Osi.GetRotation`, konwencja z 30+ śladów: postać zwrócona do celu ma obrót = kierunek do celu + 180°; dla wroga VERIFY w śladzie). Brak obrotu albo miejsca → zapas `behind`. `!at_deto tp facing|behind|front`.
- **Wariant B:** `TP_DIST` 2,0 m (akceptowane 1,2–2,6 m), czyli tam, gdzie gra i tak ustawia postać do ciosu.
- Narzędzie: `tools/analyze_session.py` (zbieranie `AT_ScriptLog.txt` w trakcie testu i raport po znacznikach `!at_snap T<n>`).

## 2026-12-10: As w rekawie przy zabojstwie (blad z testu T9)
- Test w grze: trafienie oznaczonego celu z AT_BLEEDING_III zabilo go; Moc tego strzalu widziala debuff, ale AT_ACE_EV przyszedl po KILL, gdy statusy trupa juz zniknely -> "cel bez mojego debuffa", brak +1.
- Poprawka (bez zmiany projektu): DebuffRoll pamieta ostatnio widziany moj debuff na celu (RecentMine); As na martwym celu uznaje debuff widziany w ciagu 2 s (Ace.DEAD_MEMORY_MS). Testy state ACE.SEEN_*.

## 2026-12-10: pakiet „nowe efekty + Szybkie sztuczki bez przełącznika” (decyzje autora, do wdrożenia po testach)
- **Szybkie sztuczki:** bez przełącznika (przycisk znika z paska); tryb włącza się sam, gdy akcja jest zużyta. Pierwsze użycie w turze za akcję i bazowy koszt, kolejne za dopłatę `QUICK_COSTS` (reset co turę, limit jak dziś). Akceptowany kompromis: po skillach brak zwykłego ataku. Wielki finał bez zmian.
- **Korozja** (nowa rodzina, poziomy I–V): kwas co turę i kara KP od −1 do −2 (propozycja: I–II −1, III–V −2; bez sumowania). Nakłada **Rozdanie** (nowy wariant).
- **Porażenie** (nowa rodzina, poziomy I–V): błyskawica co turę + wariant 2: rzut obronny, przy porażce `DISARM` (wzorzec Heat Metal, `Spell_Target.txt:4823`; warunek broni `Spell_Zone.txt:208`); wróg bez broni: utrudnienie w atakach 1 turę (propozycja Claude, do potwierdzenia). Bez blokady reakcji. Nakłada **Rozdanie** (nowy wariant) i **Deszcz sztuczek** (nowa mieszanka: same strzały Porażenia).
- **Okaleczenie** (bez poziomów): −50% ruchu, bazowo 1 tura, z pasywką 2 tury; ponowne nałożenie tylko przedłuża. Nakładają **Gwóźdź programu** i **Przebicie**. Nie liczy się do Prestiżu.
- **Prestiż:** 3 różne rodziny DoT z 5 (Krwawienie, Trucizna, Rozżarzenie, Korozja, Porażenie); Zguba i Okaleczenie się nie liczą.
- **Losowanie rodziny** (Przebicie i inne skille losujące): nowe rodziny z obrażeniami wchodzą do puli (losowość celowo).
- **Odzysk Trika przy pełnej odporności** na nakładany stan: w tym samym pakiecie (wymaga próby technicznej rozpoznania przyczyny).
- **Ikony:** robi autor. Obrażenia i wartości detonacji nowych rodzin: propozycja Claude z modelu balansu przed kodem.
- **Doprecyzowanie (autor, 2026-12-10):** (1) pasywka Bis dokłada 1 turę do debuffów, więc Okaleczenie: bazowo 1 tura, z Bisem 2; (2) Korozja: I–IV od −1 do −2 KP, poziom V −3 KP; (3) Porażenie, wróg bez broni: utrudnienie w atakach na 1 turę (jak Heat Metal); (4) Deszcz sztuczek: nowy, 4. wariant z samymi strzałami Porażenia (osobna ikona).
- **As w rękawie:** atak okazyjny (reakcja) nie zużywa znaku `AT_ACE_MARK` (decyzja autora po teście T9, do wdrożenia).

## 2026-12-10: pakiet 1 wdrożony na `update/nowe-doty` (Szybkie sztuczki, As, Gwóźdź programu)
- **Szybkie sztuczki bez przełącznika:** `AT_QuickTricks` stała pasywka; warunek wariantu z dopłatą `not HasActionResource('ActionPoint',1,0,false,false,context.Source)` (GustavDev `Spell_Shout.txt:1967`) zamiast `AT_QUICK_ON` (status usunięty). Poprawka: pierwsze użycie za akcję nie podnosi licznika (`armed` = akcja 0 przy nałożeniu progu); próg nakładany ponownie po każdym rzucie w walce, na starcie tury (+500 ms), po walce, wczytaniu, awansie (`QT.Refresh`), bo `IF` w Boosts liczy się przy nałożeniu (T1.1). Testy live/combo przepisane na „najpierw zużyj akcję”. VERIFY w grze: przestawienie kosztu po zużyciu akcji.
- **As w rękawie:** `AT_Ace.Conditions` + `not IsReactionAttack()` (`CommonConditions.khn:1160`). Atak okazyjny nadal dostaje ułatwienie ze znaku, tylko go nie zużywa (**autor: zostaje**).
- **Gwóźdź programu:** `OncePerTurn` zostaje; zabójstwo Gwoździem zdejmuje cooldown. Ukryta pasywka `AT_Aimed_Kill` (OnDamage, `IsKillingBlow()`, lista `KILL_RESET`; wzorzec GustavDev `Passive.txt:1874-1880`) → `AT_AIMED_KILL_EV` → `Mechanics/AimedReset.lua` zeruje wpis w `SpellBookCooldowns` (VERIFY; zapas `!at_aimed remove`). **Autor potwierdza:** zabójstwo samą Mocą nie odnawia; bez limitu resetów w turze; tylko wrogowie (`Enemy()`).

## 2026-12-11: decyzje autora do Kurtyny, Owacji i pakietu 2
- **Kurtyna:** pasywka `AT_Curtain` znika (z `Passive.txt`, rejestru, listy B, loca). Aktywną Kurtynę (`AT_Curtain_Active`) odblokowuje pasywka **Oklaski** (`AT_Audience`, `UnlockSpell`). Lista B = Oklaski + Bis; wybór na 13. poziomie znika (dwie opcje, wybory na 3 i 9), zgodnie z `.opencode/plan/raport_gotowosci.md:274`.
- 1A: Triki wydane na Kurtynę zasilają Tarczę jak każdy wydany Trik (w jej limicie). 2A: Kurtyna nie wymaga pasywki Tarczy. 3A: Kurtyna neutralna dla Showmana (wyjątek D11 zatwierdzony). 4A: Owacja ma własny status z nazwą w dzienniku walki.
- 5A: Korozja kości = kara KP (1k4, 1k4, 2k4, 2k4, 3k4). 6: Porażenie mocniejsze, bo samo: autor „1k6 albo 2k4, wybierz lepsze” → **kość k6, liczba kości = poziom (1k6–5k6)**. Uzasadnienie: liczba kości zostaje powiązana z poziomem jak w innych rodzinach (Prestiż, detonacja), +1 obrażenie na kość; 2k4 podwajałoby kości (do 10k4 na V). 7A: Rozdanie z Porażeniem 2, Deszcz z Porażeniem 3, Rozdanie z Korozją 1. 8A: rzut na upuszczenie broni raz na cel na użycie. 9A: pula Przebicia 5 rodzin bez Zguby. 10A: Ukłon zeruje cały koszt, także dopłatę Porażenia.
- **Uwaga z gry (autor, poz. 15, akt 3):** do walk wchodzi z ok. 5 Trikami (rzadkie odpoczynki), Detonatora używa rzadko, bo nie nadąża z generowaniem Trików; klasa nie odstaje od innych modowanych (Nightbringer dominuje). Autor ocenia rozgrywkę jako w porządku; bez zmian, do obserwacji przy balansie.

## 2026-12-11: pakiet 2, decyzje D1–D9 i druga akcja dodatkowa
- **D1–D9: wszystkie wariant A** (autor): cień −1 także dla nowych kosztów (Rozdanie z Porażeniem 1, Deszcz z Porażeniem 2); zdany rzut Porażenia bez efektu; Okaleczenie bez k20; Prestiż nie zdejmuje Okaleczenia; Seria: Korozja 5, Porażenie 6; Okaleczenie liczy się do Oklasków; Seria przenosi Porażenie z rzutem raz na cel; Przebicie nakłada Okaleczenie tylko przy oblanym rzucie; rzut Porażenia na Kondycję, ST 8 + biegłość + Charyzma.
- **Porażenie, wersja zapasowa:** rzut obronny w Lua w osobnym pliku, domyślnie wyłączona; włączana tylko, gdy rzut w statusie (`AT_SHOCK_SAVE`, VERIFY G2) nie zadziała w grze.
- **Druga akcja dodatkowa:** poziom 6, osobna pasywka (wzorzec vanilla `FastHands`, Shared `Passive.txt:768`). Przeliczenie balansu dopiero po testach w grze.
- **Doprecyzowanie (autor):** druga akcja dodatkowa to 1:1 vanillowa pasywka Złodzieja `FastHands` dodana w progresji na 6. poziomie (bez własnej pasywki AT).

## 2026-12-11 (02:40): decyzje autora po testach w grze
- **Bis Wielkiego finału:** Prestiż odpala się tylko na celu gotowym do detonacji (AT_DETONABLE, 3 z 5 rodzin), wariant A. Dotąd wybierał wroga z największą liczbą efektów.
- **Gwóźdź programu po zabójstwie:** domyślny tryb resetu to `remove` (`!at_aimed remove` zadziałało w grze, tryb zero nie). Po resecie postaci zabrakło ruchu, do zbadania.
- **Ruch postaci:** 5 m bazowego ruchu to za mało. Jeśli to wina klasy, ma być co najmniej 7 albo 9 m. Wybór wartości: rekomendacja na gałęzi `nocne/rekomendacje`.
- **Zgodność starych save'ów:** puste, ukryte wpisy `AT_Curtain` (pasywka) i `AT_QUICK_ON` (status), zdejmowane przez Lua po wczytaniu. Save z tymi wpisami wysypywał grę przy wczytaniu (pętla CrashDump).

## 2026-12-11 (rano): Gwóźdź programu, tylko koszt ruchu
- **Decyzja autora:** „kara ruchu z Gwoździa nie ma zabierać maksymalnego; postać ma 9 m/9 m, po użyciu Gwoździa ma mieć 6 m/9 m”.
- Gwóźdź programu (wszystkie rangi) kosztuje 3 m bieżącego ruchu (`COST_AIMED_MOVEMENT`).
- Nie nakłada już unieruchomienia (`AT_AIMED_ROOTED`) ani spowolnienia (`AT_AIMED_SLOWED`). Oba wpisy zostają jako puste wpisy zgodności starych save'ów.
- Skutek uboczny: Krok w cień nie jest już blokowany po Gwoździu.
- Rekomendacje nocne R1 (kara do końca tury) i R2 w części „zdejmuje karę ruchu” są przez to nieaktualne. Otwarte zostaje tylko: czy reset po zabójstwie ma zwracać 3 m ruchu.

## 2026-12-11: odpowiedzi autora 1–9
- **2. Reset Gwoździa:** reset po zabójstwie bez zwrotu 3 m ruchu.
- **3. Teleportujący strzał:** przyznany na poz. 9 (lista L9, `AddSpells`).
- **4. Teleport zostaje darmowy po Ukłonie.**
- **8. `SG_Condition` dla starych DoT-ów:** Krwawienie, Zatrucie (już miały) i Rozżarzenie dostają `StatusGroups SG_Condition`, jak nowe rodziny (Korozja, Porażenie, Okaleczenie, AT_SHOCK_DISADV).
- **9. Opisy biegłości moda usunięte:** wpisy ProgressionDescriptions dla `Proficiency(Shortbows)` i `Proficiency(LightCrossbows)` (uchwyty `h5b400f44`, `hbfa298a6`) wraz z loca EN/PL; zostają opisy vanilli. Biegłość nadawana bez zmian.
- **1, 5, 6, 7 w toku:** 1 propozycje rang Gwoździa; 5 nowa nazwa statusu `AT_SLEIGHT_CHEER`; 6 Wyparowanie do omówienia; 7 kara za powtarzanie: wdrażać dopiero po pokazaniu szans trafienia.

## 2026-12-11: odpowiedzi autora (2)
- **1. Rangi Gwoździa bez zmian (wariant A):** różnią się obrażeniami 2k8/3k8/4k8 i karą -1 na I.
- **5. Nazwa statusu `AT_SLEIGHT_CHEER`:** „Brawura” / „Bravado” (dawniej „Zręczne dłonie” / „Quick Hands”).
- **7. Najpierw twarde -1 do trafienia skilli z rzutem** (`SKILL_ATTACK_PENALTY`, pasywka `AT_Moc`, lista `ACE_ALL`); kara za powtarzanie odłożona do obejrzenia liczb w grze. Gwóźdź I ma łącznie -2 (z `AIMED_I_ATTACK_PENALTY`).
- **6. Wyparowanie w analizie:** autor: obecne nic nie daje, bo wróg podchodzi i wykrywa. Warianty: 100% uniku obrażeń albo twarda niewidzialność do następnego ataku.

## 2026-12-11: Gwóźdź programu bez rang kary
- **Stałe -1 do trafienia (`SKILL_ATTACK_PENALTY`, pasywka `AT_Moc`) na wszystkich rangach Gwoździa; rangi różnią się tylko obrażeniami (2k8/3k8/4k8).** Klucz `AIMED_I_ATTACK_PENALTY` usunięty (dodatkowa kara rangi I wycięta z `AT_Mastery_I`). Kara jest widoczna w opisie Atutu.

## 2026-12-11: Wyparowanie, niewidzialność twarda (W2)
- **Niewidzialność do następnego ataku postaci (atak lub szkodliwy czar; limit `VANISH_TURNS` = 2 tury), +`VANISH_STEALTH_BONUS` (20) do Skradania się, odporność na zdjęcie (Dispel Magic, See Invisibility, Faerie Fire, WET) wyłącznie w danych: `AT_VANISHED` bez `SG_Invisible`.** Teleport i koszt bez zmian. Usunięty mechanizm G9 w `Vanish.lua` (zdejmowanie na koniec tury atakującego); przerwanie ma `InterruptWhileInvisible`. VERIFY w grze: sekcja V checklisty.

## 2026-12-11: Wyparowanie, zamknięte
- **Decyzja autora:** niewidzialność z Wyparowania jest w zwykłej grupie niewidzialności (`SG_Invisible`).
- Czary ujawniające mogą ją zdejmować.
- Premia do Skradania się: `VANISH_STEALTH_BONUS` = 50, więc wykrywa tylko naturalna 20.
- Bez ponownego nakładania z Lua.
- Temat zamknięty.

## 2026-12-11 — Wyparowanie: zdejmowanie w Lua (poprawka po teście w grze)
- Test 3.10: `AT_VANISHED` znikał po 66 ms od nałożenia (zdejmował go sam rzut reakcji `AT_Vanish_Step`, mimo warunku `Harmful`); test `L7.VANISH.HARMLESS`: znikał też po nieszkodliwym Przetasowaniu.
- Poprawka (bez zmiany decyzji W2): w danych `RemoveEvents` tylko `OnCombatEnded`, bez `RemoveConditions`; atak lub szkodliwy czar postaci (flagi `IsAttack`/`IsHarmful`) zdejmuje status w `Mechanics/Vanish.lua` przy `CastedSpell` (po rzucie, więc ułatwienie działa na ten atak). Do sprawdzenia w grze po buildzie: 3.10.

## 2026-12-11 — opisy po testach w grze (decyzje autora)
- **Rozdanie:** szansa nałożenia efektu słownie zamiast „7 lub więcej na k20”: powyżej 70% „wysoka”, 40–70% „średnia”, poniżej „mała” (k20 z ułatwieniem). Słowo liczy `check_mod` z `K20_DEBUFF_DC` (modyfikator `szansa_adv` w `tools/balans_loca.json`), więc zmiana progu w balansie wymusi zmianę opisu.
- **Teleportujący strzał:** opis bez wzoru na ST.
- **Prestiż:** opis „teleportuj się za plecy celu” (zgodnie z mechaniką od 2026-12-10).
- **Ukłon przy 0 Trikach:** brak podświetlenia skilli zostaje (działa poprawnie).
- **Teleportujący strzał a Wyparowanie (1A):** Teleport bez flagi wrogości (działa też na sojuszników); rzucony na wroga zdejmuje Wyparowanie (Lua: `AT_TELE_LIVE` na wrogu, `Mechanics/Vanish.lua`).
- **Okaleczenie i utrudnienie z Porażenia:** bez zmian do testów balansu.
- **Numeracja Rytmu:** liczona od pierwszej zdolności w turze; opis Rytmu mówi to wprost („Pierwsza zdolność w turze zaczyna Rytm”).
- **Kara za powtarzanie skilla:** nie wprowadzamy (Rytm i Drabinka już nagradzają różne zdolności, jest stałe −1).
- **Start walki z Trikami:** pominięte (autor 2026-12-11), bez zmian w mechanice.

## 2026-12-11 — testy runda 2 (decyzje autora)
- **Ukłon nie dotyczy Prestiżu ani Gwoździa programu (autor, testy runda 2).** Gwóźdź programu I–III dostał flagę `bez_uklonu` w `tools/at_registry.json` (Prestiż miał ją od A4): poza listą TRICKS (nie zużywa Ukłonu, `AT_BOW_FREE` nie zeruje mu kosztu) i poza nową listą QUICK_BOW (QUICK bez `bez_uklonu`, warstwy `AT_QUICK_BOW_N`). Gwóźdź płaci normalnie, a przy Ukłonie nie ma wariantu Szybkich sztuczek ani zniżki cienia (warstwy te są wyłączone przy Ukłonie). Opis Ukłonu: „Nie dotyczy Prestiżu ani Gwoździa programu”.
- **Opisy w grze (jeden pakiet):** (1) Podniesienie kurtyny pokazuje źródło liczby: tymczasowe PW równe `CURTAIN_ACTIVE_PER_LEVEL` × poziom klasy (nie z modyfikatorów). (2) Przetasowanie (rangi I–III i Mistrzostwo trików I): „odzyskaj triki równe modyfikatorowi Charyzmy (co najmniej 1)” (`SLEIGHT_RESTORE` = max(1, mod. Charyzmy)). (3) Teleportujący strzał: przy udanym rzucie wróg „zostaje w miejscu”, usunięte „Bez obrażeń”. (4) Skille z obrażeniami bez liczb i kości w opisie (Gwóźdź programu, Rozdanie bez zmian, Deszcz sztuczek, Seria bez „pomniejszone o 2”, Prestiż): obrażenia pokazuje nagłówek tooltipu; Gwóźdź programu: „Obrażenia rosną z rangą.” Opisy Mistrzostwa trików II/III z kośćmi Gwoździa programu zostają. (5) Prestiż: tylko rodziny Krwawienie, Zatrucie, Rozżarzenie, Korozja, Porażenie; „aktywuje od razu wszystkie nałożone efekty”, bez wzmianki o Zgubie i Okaleczeniu. (6) Przebicie: „może powalić i okaleczyć przeciwnika”, bez „wszystkie”.

## 2026-12-11 — zasada opisów (PL i EN)
- **1A:** `Description` = bazowy efekt jak w vanilli; synergie z mechanikami moda przez tagi statusów/pasywek; `ExtraDescription` tylko dla wyjątków nie do wywnioskowania z pasywki/statusu.
- **2A:** opisy edytowane razem ze statami (`Tooltip*`, `DescriptionParams`), żeby karta nie dublowała liczb ani równań. Pełna treść: `docs/zasady/00_ZASADY_I_PULAPKI.md`, sekcja „Opisy zdolności i statusów”.

## 2026-12-11 — Wielki finał: darmowe użycia także przy wolnej akcji (wariant B, autor)
- **Decyzja autora:** Szybkie sztuczki działają tylko po zużyciu akcji, więc Wielki finał nic nie dawał, dopóki postać miała akcję. Od teraz od użycia Wielkiego finału `FINALE_FREE_USES` (3) kolejne zdolności z listy Szybkich sztuczek nie zużywają akcji ani dodatkowych Trików (płaci tylko bazowy koszt zdolności w Trickach), nawet gdy akcja jest wolna. Potem eskalacja `FINALE_COSTS` (1/4/8, dalej 8) tylko w normalnym trybie Szybkich sztuczek (akcja zużyta); 4. zdolność przy wolnej akcji kosztuje zwykłą akcję (bez dopłaty, licznik nie rośnie). Bis (darmowy Prestiż po ostatnim darmowym użyciu) i Rytm (powtórzenie nie przerywa) bez zmian.
- **Wdrożenie:** status progu 0 (`AT_QUICK_COST_0`, `AT_QUICK_SHADOW_0`) bez warunku akcji w Boosts; `AT_IN_SHADOW` (wariant przy wolnej akcji) ustępuje progowi 0 (bez dwóch wariantów tego samego skilla, G7); `Mechanics/QuickTricks.lua`: prog 0 zawsze „uzbrojony” (`ArmedFor`), odświeżenie `AT_IN_SHADOW` przy każdej zmianie progu 0 (T1.1). Warstwa Ukłonu (`AT_QUICK_BOW_0`) bez zmian: Ukłon przy wolnej akcji obsługuje `AT_BOW_FREE`. Opisy: `h0f36dc58…` (zdolność, ;7), `he0b38a51…` (status, ;5). Do sprawdzenia w grze: sekcja Wielki finał w `docs/CHECKLISTA_TESTU_GRA.md`.

## 2026-12-11 — opisy: Porażenie i Prestiż (autor)
- **Porażenie:** zdanie o rzucie obronnym na Kondycję (przy porażce upuszcza broń, bez broni utrudnienie w testach ataku na `SHOCK_DISADV_TURNS` turę; rzut raz na cel przy jednym użyciu zdolności) usunięte z opisów Rozdania: Porażenie (`h6a2afa4e…`, ;3) i Deszczu sztuczek: Porażenie (`h4cdef715…`, ;4). Opisy skilli: bazowy efekt + tag statusu Porażenia. Zdanie przeniesione do opisów statusów `AT_SHOCK_I..V` (osobne uchwyty: `h85923233…`, `hfcd04cfc…`, `he8859883…`, `h5f2c3e8b…` ;2, `h9bfa6f28…` ;3); wiązania `balans_loca.json` przeniesione razem z nimi.
- **Prestiż (`he9930d28…`, ;11):** „Teleportuj się za plecy celu gotowego do detonacji” z tagiem statusu `AT_DETONABLE` zamiast wyliczania 5 rodzin i „co najmniej trzech”; wyliczenie rodzin i warunek 3 różnych zostają w opisie `AT_DETONABLE`. Reszta opisu bez zmian.
- **Powtórzenia opis zdolności/status (Mignięcie, Mistrz ceremonii, Ukłon, Wielki finał) zostają; liczby dodatkowych kosztów i promieni w tekście zostają (pilnuje `check_mod`).**

## 2026-12-11 — usunięte sprzątanie starych save'ów (autor zrobił respec na każdym save)
- Autor zrobił respec na każdym save, więc zgodność wsteczna jest zbędna. Usunięte: puste wpisy `AT_Curtain` (pasywka), `AT_QUICK_ON`, `AT_AIMED_ROOTED`, `AT_AIMED_SLOWED` (statusy) z `tools/stats_src` oraz nieużywane już uchwyty loca „Pewny cel” i „Odmierzony krok” (uchwyt „Szybkie sztuczki” zostaje, używa go pasywka).
- Lua: usunięte `Shield.LEGACY_PASSIVE`, `QuickTricks.LEGACY_STATUS`, `AimedReset.LEGACY_STATUSES` i zdejmowanie ich po wczytaniu; ostrzeżenia `!at_obs` o starych wpisach; testy `S.BAL.BIS.NO_CURTAIN_PASSIVE`, sprawdzenia pustych statusów w `L7.AIMED_MOVE`, `L6.MOVE.*.NO_STATUS`, `L2.AIMED.NO_SELF_STATUS`.
- Zastępuje wpisy o zgodności starych save'ów z 2026-12-11 wyżej (dawna wzmianka o pętli CrashDump dotyczyła tylko save'ów sprzed respecu).
