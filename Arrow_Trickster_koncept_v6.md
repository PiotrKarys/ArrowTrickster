# Arrow Trickster — koncept aktualny (progresja v6)

Stan opisany na podstawie kodu i danych repozytorium: 2026-12-10. Liczby balansu podano w formie klucz (wartość), np. `TRICKS_PER_LEVEL` (3), z [`tools/balans.json`](./tools/balans.json); `check_mod` sprawdza, czy wartość w nawiasie zgadza się z plikiem. Ten dokument przedstawia bieżący zamysł klasy i jego implementację. Obowiązujące decyzje autora: [`decyzje_i_zmiany.md`](./decyzje_i_zmiany.md) (pełna historia: [archiwum](./docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md)); obowiązujący układ poziomów opisuje [`docs/projekt_progresji.md`](./docs/projekt_progresji.md), a bieżące zadania i stan weryfikacji — [`docs/STAN_PROJEKTU.md`](./docs/STAN_PROJEKTU.md).

## 1. Tożsamość klasy

Arrow Trickster to nieczarująca klasa łucznika do *Baldur's Gate 3*, rozwijana na poziomach 1–20. Jej styl opiera się na częstym używaniu aktywnych zdolności, zarządzaniu zasobem **Triki** (`AT_Tricks`) i budowaniu sekwencji różnych zdolności. Debuffy wspierają tę pętlę, ale nie są głównym źródłem tożsamości klasy.

- Bez podklas; klasa używa szkieletu i tożsamości dialogowej łotrzyka.
- Kość wytrzymałości k8; główne cechy to Zręczność i Charyzma.
- Rzuty obronne: Zręczność i Charyzma.
- Biegłości: lekki pancerz, broń prosta, łuki, kusze i sztylety. Klasa nie otrzymuje biegłości w średnim pancerzu.
- Poziomy 13–20 definiuje progresja klasy; do ich osiągnięcia wymagany jest UnlockLevelCurve.
- Multiclass jest obsługiwany przez dane, ale jego balans nie jest obecnym celem.

## 2. Zasób i przebieg walki

### Triki

- Pula otrzymuje przyrost `TRICKS_PER_LEVEL` (3) na poziomach klasy 1, 4, 8, 12 i 16. Multiclass otrzymuje taki sam przyrost na poziomie 1.
- Pasywka Pula trików (`AT_TricksPool`) dodaje `TRICKS_POOL_GAIN` (1) Trick za każdy próg sumy modyfikatorów Zręczności i Charyzmy: 4/8/12/16/20 (`TRICKS_POOL_THRESHOLD_1`…`_5`).
- Krótki odpoczynek (Oddech) przywraca `TRICKS_SHORT_REST_PERCENT` (50)% maksymalnej puli; długi odpoczynek przywraca całość.
- Trafiony zwykły atak bronią (Trik z ataku) zwraca `TRICKS_BASIC_ATTACK_GAIN` (1) Trick raz na rundę walki. Wykonanie zwykłego ataku w swojej turze blokuje najbliższy zwrot z Tempa. Atak okazyjny poza własną turą może zwrócić Trick, ale nie blokuje następnego zwrotu z Tempa.

### Tempo i Rytm

Na poziomie 3 wybiera się Styl występu: Tempo albo Rytm (`AT_Showman`); na poziomie 9 można wziąć drugą opcję.

- **Tempo:** na początku pierwszej tury walki daje `TRICKS_TEMPO_FIRST_TURN` (1) Trick. W kolejnych turach zwraca `TRICKS_TEMPO_EMPTY` (3) Tricki, jeśli poprzednia tura zakończyła się z 0, albo `TRICKS_TEMPO_NONEMPTY` (2), jeśli został co najmniej 1. Zwykły atak wykonany we własnej turze blokuje ten zwrot.
- **Rytm (`AT_Showman`):** kolejne różne zdolności użyte w turze budują ciąg. Od drugiej różnej zdolności kolejne ataki otrzymują premię do trafienia równą modyfikatorowi Charyzmy. Powtórzenie zdolności lub zwykły atak resetuje ciąg; Rytm nie przechodzi między turami.
- Czwarta różna zdolność (`SHOW_FINALE_AT` (4)) wzmacnia ataki pobliskich sojuszników do początku następnej tury postaci. Pasywka Wielki pokaz na poziomie 18 dodaje premię do obrażeń z Charyzmy od piątej różnej zdolności ciągu.

### Szybkie sztuczki

Od poziomu 4 pasywka (zawsze włączona, bez przełącznika; decyzja 2026-12-11) pozwala używać zdolności kosztujących akcję, gdy akcja jest już zużyta. Koszt w Trickach rośnie w danej turze: `QUICK_COSTS` (1/2/4/8), dalej ostatnia wartość. Pasywka Zgaszone światło (`AT_ShadowArcher`) obniża końcowy koszt o `SHADOW_DISCOUNT` (1) w lekkim lub ciężkim zasłonięciu, do minimum 1. Zdolności nieobjęte listą Szybkich sztuczek, w tym Prestiż, nie są przyspieszane.

Wielki finał na poziomie 20 jest akcją dodatkową raz na walkę. Do końca tury pierwsze `FINALE_FREE_USES` (3) użycia Szybkich sztuczek nie zużywają akcji ani dopłaty, także gdy postać ma jeszcze akcję (wariant B, autor 2026-12-11; płaci tylko bazowy koszt zdolności w Trickach); kolejne kosztują `FINALE_COSTS` (1/4/8), dalej ostatnia wartość. Po ostatnim darmowym użyciu następuje darmowy Prestiż (bis): bez kosztu i odnowienia, tylko w wroga gotowego do detonacji (3 z 5 rodzin, jak zwykły Prestiż) w zasięgu Prestiżu, z największą liczbą efektów klasy; bez takiego wroga bis nie odpala. W trakcie finału powtórzenie zdolności nie resetuje Rytmu.

## 3. Zdolności aktywne

Poziomy podano według bieżącej progresji i źródeł. Gwóźdź programu oraz Przetasowanie odblokowuje Mistrzostwo trików.

| Zdolność | Poziom | Działanie i koszt |
|---|---:|---|
| **Rozdanie** | 1 | Akcja, `COST_LACERATING` (1) Trick; wariant Porażenie kosztuje `COST_LACERATING_SHOCK` (2). Wybiera jeden z sześciu wariantów: Krwawienie, Zatrucie, Rozżarzenie, Korozję, Porażenie albo Zgubę. Rzut na nałożenie efektu to dwa k20, zachowywany jest wyższy wynik; próg sukcesu `K20_DEBUFF_DC` (7). |
| **Deszcz sztuczek** | 2 | Akcja, `COST_VOLLEY` (2) Tricki. Wskazuje obszar (promień `VOLLEY_AREA_RADIUS` (3) m) i zestaw dwóch efektów. Wariant Porażenie (samo Porażenie zamiast pary) kosztuje `COST_VOLLEY_SHOCK` (3) Tricki. Każdy cel otrzymuje łącznie `VOLLEY_SHOTS_MIN` (2) albo `VOLLEY_SHOTS_MAX` (3) strzały; dodatkowe strzały mają osobne rzuty na trafienie. |
| **Mignięcie** | 2 | Pierwsze użycie w turze kosztuje akcję dodatkową. Następne użycia w tej turze kosztują `STEP_EXTRA_COST` (2) Tricki, a w cieniu o `SHADOW_DISCOUNT` (1) mniej. Licznik zeruje się co turę. |
| **Ukłon** | 3, przez Bis (Numer sceniczny) | Akcja dodatkowa, raz na walkę. Następna zdolność może nie zużyć akcji ani Tricków. Prestiż i Gwóźdź programu (I–III) są wyłączone z tego efektu (flaga `bez_uklonu`; decyzja autora 2026-12-11). |
| **Seria** | 4 | Akcja i `COST_SPLIT` (1) Trick za strzał początkowy. Trafienia mogą uruchamiać łańcuch do pięciu celów w promieniu `SPLIT_HOP_RADIUS` (9) m. Dopłaty za cele 1–5: `SPLIT_HOP_COSTS` (0/1/2/2/0); pudło kończy łańcuch. Przeniesienie efektu z pierwszego celu na odbicie wymaga rzutu k20 od `K20_SPLIT_CARRY_DC` (10). |
| **Gwóźdź programu** | 5, ulepszenia na 7 i 11 | Akcja, `COST_AIMED` (2) Tricki i `COST_AIMED_MOVEMENT` (3) m ruchu; raz na turę. Zadaje obrażenia główną bronią dystansową z premią zależną od rangi. Kosztuje tylko `COST_AIMED_MOVEMENT` (3) m bieżącego ruchu (maksimum bez zmian: przy 9 m/9 m zostaje 6 m/9 m, następna tura od pełnego ruchu); nie unieruchamia ani nie spowalnia strzelca na żadnej randze (decyzja autora 2026-12-11). |
| **Przetasowanie** | 5, ulepszenia na 7 i 11 | Akcja dodatkowa, raz na turę; odnawia co najmniej 1 Trick, zależnie od modyfikatora Charyzmy. Ranga II wzmacnia testy ataku pobliskich sojuszników; ranga III sprawia, że następna zdolność w tej turze nie jest traktowana jako powtórzenie w Rytmie. |
| **Przebicie** | 8 | Akcja, `COST_PIERCING` (2) Tricki. Atakuje wrogów w linii i zadaje obrażenia bronią dystansową. Rzut obronny na Siłę chroni przed efektami; przy niepowodzeniu cel zostaje powalony i może otrzymać losowy lekki efekt po osobnym rzucie k20 od `K20_PIERCING_DC` (10). |
| **Prestiż** | 10 | Raz na turę, `COST_DETONATOR` (3) Tricki, bez kosztu akcji. Wymaga co najmniej `DETONATOR_MIN_DEBUFFS` (3) różnych efektów z pięciu rodzin obrażeń okresowych (Krwawienie, Zatrucie, Rozżarzenie, Korozja, Porażenie; Zguba i Okaleczenie się nie liczą) oraz sztyletu w głównej ręce. Lua teleportuje postać za plecy celu (po drugiej stronie niż postać; od 2026-12-10, wcześniej między celem a postacią) i uruchamia cios. Zadaje obrażenia za liczone efekty (`DETONATOR_DICE_PER_DEBUFF` (2) k`DETONATOR_DIE` (10) za rodzinę), Atut i pozostałe tiki własnych obrażeń okresowych, po czym usuwa własne efekty z celu (Zguba tak, Okaleczenie zostaje). Zabicie ciosem zwraca `TRICKS_DETONATOR_REFUND` (3) Tricki, najwyżej raz na rundę. |

## 4. Cechy pasywne i wybory

- **Atut (poziom 1, `AT_Moc`):**
  - **Atut** (w kodzie: Moc) dodaje obrażenia od mocy, gdy cel ma już własny efekt klasy. Wartość rośnie z poziomem klasy: 1k4 na poziomach 1–4, 2k4 na 5–8 i 3k4 od 9 (LevelMapa `AT_Moc` z `MOC_BY_LEVEL`). Przy niektórych trafieniach łańcuchowych używana jest połowa (`MOC_HALF_BY_LEVEL`).
  - **As w rękawie** oznacza cel po chybieniu zdolnością. Następny atak w ten cel ma ułatwienie; trafienie celu z własnym efektem może zwrócić `TRICKS_ACE_REFUND` (1) Trick.
- **Odskok (poziom 1):** działa jak cecha łotrzyka; udany rzut obronny na Zręczność przeciw efektowi, który normalnie zadaje połowę obrażeń, neguje je całkowicie.
- **Mistrz ceremonii (poziom 3, `AT_ShieldOfTricks`, w kodzie: Tarcza):** każdy wydany w walce Trick daje tymczasowe PW równe co najmniej `SHIELD_MIN_THP_PER_TRICK` (1) i zasadniczo modyfikatorom Zręczności plus Charyzmy; limit to `SHIELD_CAP_PER_LEVEL` (3) × poziom klasy.
- **Numer sceniczny (poziomy 3 i 9; od 2026-12-11 dwie opcje, bez wyboru na 13):** na każdym z tych poziomów wybierana jest jedna jeszcze niewybrana cecha z listy, więc od poziomu 9 gracz ma obie:
  - **Oklaski:** zabójstwo celu z własnym efektem zwraca `TRICKS_AUDIENCE_REFUND` (1) Trick raz na rundę. Odblokowują też aktywną zdolność **Podniesienie kurtyny** (`AT_Curtain_Active`; decyzja autora 2026-12-10, źródło zmienione 2026-12-11; osobnej pasywki Kurtyny nie ma): za `COST_CURTAIN` (2) Tricki, bez akcji, raz na walkę; daje `CURTAIN_ACTIVE_PER_LEVEL` (2) × poziom klasy tymczasowego PW poza limitem Tarczy. Tricki wydane na Kurtynę zasilają Tarczę jak każde wydane (w jej limicie); Kurtyna nie wymaga Tarczy; neutralna dla Rytmu.
  - **Bis:** udane nałożenie własnego efektu zwiększa jego czas o `CUP_ADD_TURNS_BIS` (2) tury zamiast `CUP_ADD_TURNS` (1); odblokowuje Ukłon.
- **Mistrzostwo trików I/II/III (poziomy 5/7/11):** widoczne pasywki, które kolejno zastępują poprzedni stopień i odblokowują/ulepszają Gwóźdź programu oraz Przetasowanie. To jedyne rangi zdolności.
- **Szybkie dłonie (poziom 6, `FastHands`, vanilla Złodzieja 1:1; decyzja autora 2026-12-11):** druga akcja dodatkowa na turę (`ActionResource(BonusActionPoint,1,0)`), bez własnej pasywki AT_*. Dodana wprost w `PassivesAdded` poziomu 6; wyjątek w `tools/check_mod.py` (`VANILLA_PASSIVES_OK`). Balans do przeliczenia po testach w grze.
- **Zgaszone światło (poziom 7, `AT_ShadowArcher`):** widzenie w ciemności oraz zniżka kosztu zdolności w zasłonięciu.
- **Owacja na stojąco (poziom 8):** zwroty akcji, akcji dodatkowej lub Tricka z kwalifikujących się zdarzeń, takich jak krytyk, zabójstwo i czwarta różna zdolność; każdy szczebel i źródło ma ograniczenia na turę. Zwrot Tricka z samej Owacji (początek następnej tury po turze z 0 Tricków) nakłada własny status `AT_OVATION_TRICK`, widoczny w dzienniku walki jako Owacja na stojąco; to kopia statusu szczebla `AT_LADDER_TRICK`.
- **Odwrócenie uwagi (poziom 10, `AT_Sentinel`, w kodzie: Strażnik):** przełączana postawa ochrony sojuszników. Może przechwycić dwa ataki w walce: koszty kolejnych przechwyceń `SENTINEL_COSTS` (2/4); nie zadaje obrażeń i usuwa własne efekty z atakującego. Nie chroni samego łucznika.
- **Sokole oko (poziom 12):** ataki klasy trafiają krytycznie przy wyniku 19 lub 20.
- **Wyparowanie (poziom 14, `AT_VanishingArcher`):** raz na walkę reakcja kosztująca reakcję i `COST_VANISH` (1) Trick po otrzymaniu obrażeń od wroga; nakłada niewidzialność i teleportuje postać `VANISH_TELEPORT_DIST` m od atakującego. Niewidzialność „twarda” (decyzja autora 2026-12-11, wariant W2): trwa do następnego ataku postaci albo szkodliwego czaru (maks. `VANISH_TURNS` tury), daje +`VANISH_STEALTH_BONUS` do Skradania się (wykrycie tylko na naturalnej 20); to zwykła niewidzialność w grupie `SG_Invisible`, czary ujawniające mogą ją zdjąć (decyzja autora, temat zamknięty); reakcje działają przy niewidzialności (`InterruptWhileInvisible`).
- **Podwinięte rękawy (poziom 17, `AT_LastTrick`, w kodzie: Ostatni trik):** jeśli poprzednia własna tura skończyła się z 0 Tricków, pierwszy skill w następnej turze otrzymuje ułatwienie.
- **Wielki pokaz (poziom 18):** po czwartej różnej zdolności w Rytmie dodaje premię do obrażeń równą modyfikatorowi Charyzmy do następnych różnych zdolności w tym ciągu.

Atuty są dostępne na poziomach 4, 8, 12 i 16. Poziom 19 nie dodaje obecnie nowej cechy.

## 5. Efekty i formuły obrażeń

- Własne rodziny efektów: Krwawienie, Zatrucie, Rozżarzenie, Korozja (obrażenia kwasem co turę: `DOT_DICE_CORROSION` kości k`DOT_DIE_CORROSION` (4) i spadek KP o `CORROSION_AC_PENALTY` wg stopnia) i Porażenie (obrażenia błyskawicą, k`DOT_DIE_SHOCK` (6) na stopień) mają stopnie I–V; Zguba ma stopnie I–II; Okaleczenie ma jeden stopień (ruch zmniejszony do `MAIMED_SLOW_PERCENT` (50)%, czas z kubka, bez rzutu k20; nakładają je trafienie Gwoździa programu i nieudany rzut obronny celu przy Przebiciu; nie liczy się do Prestiżu i nie jest przenoszone przez Serię). Porażenie: po nałożeniu cel rzuca obronny na Kondycję (ST `SHOCK_SAVE_DC_BASE` (8) + biegłość + modyfikator Charyzmy strzelca), przy porażce traci broń z głównej ręki, a bez broni ma utrudnienie ataków na `SHOCK_DISADV_TURNS` (1) turę; przy Deszczu sztuczek i Serii jeden rzut na cel na użycie. Ponowne nakładanie rozwija tzw. kubek efektu: +`CUP_ADD_TURNS` (1) tura za nałożenie, przy `CUP_LEVEL_UP_TURNS` (5) turach stopień w górę i czas `CUP_RESET_TURNS` (2), na najwyższym stopniu maks. `CUP_MAX_TURNS` (4) tury. Bis zwiększa czas pojedynczego nałożenia.
- Rozdanie wykonuje rzut 2×k20 z ułatwieniem, próg `K20_DEBUFF_DC` (7). Dodatkowe nałożenia używają k20 bez ułatwienia: Deszcz sztuczek `K20_VOLLEY_DC` (10), Seria `K20_SPLIT_CARRY_DC` (10), Przebicie `K20_PIERCING_DC` (10).
- Rozdanie, Gwóźdź programu, pierwszy cel Serii, Przebicie i pierwsza strzała Deszczu sztuczek używają obrażeń oraz typu obrażeń głównej broni dystansowej. Gwóźdź nie dodaje Zręczności drugi raz.
- Dodatkowe strzały Deszczu sztuczek i odbicia Serii mają osobne stałe formuły obrażeń. Prestiż rozlicza osobno cios sztyletem, Atut i pozostałe tiki efektów okresowych.
- Formuły i wszystkie liczby są w `tools/balans.json` (instrukcja: `tools/BALANS_README.md`). Zachowanie formuł broni w statusowych strzałach i odbiciach wymaga końcowej weryfikacji w grze; model balansu v6 nie obejmuje jeszcze wszystkich zmian z 6 grudnia.

## 6. Implementacja i źródła danych

- **Data + BG3SE (Lua)**: dane definiują klasę, koszty, blokady, progresję, UI, efekty i lokalizację; Lua realizuje logikę warunkową, stan i rozliczenia mechanik. BG3SE jest wymagany, bez fallbacku.
- `tools/at_registry.json` jest rejestrem spelli, pasywek, statusów, list i flag.
- Edytowalne źródła statów są w `tools/stats_src/`. `tools/gen_registry.py` generuje z nich staty pochodne w `Public/` oraz część danych Lua. Pliki oznaczone jako generowane nie są ręcznym źródłem zmian.
- Mechaniki Lua są w `Mods/ArrowTrickster_…/ScriptExtender/Lua/Mechanics/`; pliki źródłowe statów znajdują się w `tools/stats_src/`; lokalizacja EN/PL — w `Mods/ArrowTrickster_…/Localization/`.
- `tools/check_mod.py` waliduje spójność projektu i jest bramką buildu. Testy offline uruchamia się przez `tools/offline/run_tests.py`; testy w grze istnieją, ale wyniki dla najnowszego stanu kodu nie są jeszcze potwierdzone.
- Wymagania: BG3 Script Extender co najmniej v33 oraz UnlockLevelCurve dla poziomów 13–20.

## 7. Stan weryfikacji

Stan buildu, testów i weryfikacji w grze: [`docs/STAN_PROJEKTU.md`](./docs/STAN_PROJEKTU.md).

## Mapa nazw

Nazwy PL i EN z `DisplayName` w loca moda (stan 2026-12-10). W tekstach dla gracza i w dokumentacji używaj nazwy PL z gry; nazwy wewnętrzne występują w kodzie, komentarzach i starszych dokumentach.

| Nazwa wewnętrzna (kod, archiwum) | PL w grze | EN w grze | ID |
|---|---|---|---|
| Rozdanie, Lacerating | Rozdanie | Dealer's Choice | `AT_Lacerating` |
| Salwa, Volley | Deszcz sztuczek | Trick Volley | `AT_Volley` |
| UmbralStep, Step | Mignięcie | Flicker | `AT_UmbralStep` |
| Splitting, Rozszczepiony | Seria | Splitting Shot | `AT_Split` |
| Aimed | Gwóźdź programu | Showstopper | `AT_Aimed` |
| Sleight | Przetasowanie | Shuffle | `AT_Sleight` |
| Piercing | Przebicie | Piercing Shot | `AT_Piercing_I` |
| Detonator | Prestiż | The Prestige | `AT_Detonator` |
| Bow | Ukłon | Take a Bow | `AT_TakeABow` |
| Finale | Wielki finał | Grand Finale | `AT_GrandFinale` |
| Moc, Atut sztukmistrza | Atut | Trump Card | `AT_Moc` |
| Ace | As w rękawie | Ace | `AT_Ace` |
| Evasion | Odskok | Evasion | `AT_Evasion` |
| Sleight Cheer (status premii po Przetasowaniu) | Brawura | Bravado | `AT_SLEIGHT_CHEER` |
| Tarcza, Tarcza ze sztuczek | Mistrz ceremonii | Master of Ceremonies | `AT_ShieldOfTricks` |
| Showman | Rytm | Rhythm | `AT_Showman` |
| Tempo | Tempo | Tempo | `AT_Tempo` |
| Kurtyna (zdolność odblokowana przez Oklaski) | Podniesienie kurtyny | Curtain Call | `AT_Curtain_Active` |
| Publiczność, Audience | Oklaski | Applause | `AT_Audience` |
| LongShow | Bis | Encore | `AT_LongShow` |
| Wybór A / Wybór sceniczny B | Styl występu / Numer sceniczny | — | `AT_PerformanceStyle` / `AT_StageAct` |
| Cienisty łucznik, ShadowArcher | Zgaszone światło | Lights Out | `AT_ShadowArcher` |
| FastHands (pasywka vanilla Złodzieja) | Szybkie dłonie | Fast Hands | `FastHands` |
| Drabinka, Ladder | Owacja na stojąco | Standing Ovation | `AT_Ladder` |
| Strażnik mroku, Sentinel | Odwrócenie uwagi | Misdirection | `AT_Sentinel`, `AT_Interrupt_Sentinel` |
| Fabled Huntress | Sokole oko | Hawkeye | `AT_FabledHuntress` |
| Znikający łucznik, Vanish | Wyparowanie | Vanishing Act | `AT_VanishingArcher`, `AT_Interrupt_Vanish` |
| Teleportujący strzał, Teleporting (poz. 9, rekomendacja nocna do decyzji autora) | Teleportujący strzał | Teleporting Shot | `AT_Teleporting` |
| Ostatni trik, LastTrick | Podwinięte rękawy | Nothing Up My Sleeve | `AT_LastTrick` |
| Wielki pokaz | Wielki pokaz | Grand Show | `AT_GrandShow` |
| Pula, krótki odpoczynek | Pula trików, Oddech | Trick Pool, Catch Your Breath | `AT_TricksPool`, `AT_TricksShortRest` |
