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
