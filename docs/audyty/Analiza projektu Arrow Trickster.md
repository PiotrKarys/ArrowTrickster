# Arrow Trickster – pełna analiza projektu (bez balansu i testów)

Stan: gałąź main, commit 083a25f, 2026-12-04. Repozytorium: https://github.com/PiotrKarys/ArrowTrickster
Zakres: składnia, wnętrze (Lua + dane), lore i opisy, skille, jakość, złożoność, nadmiar, cięcia i dodatki, build, zależności, ryzyka wysypania. Pominięte: balans, testy, nieaktualne dokumenty i pliki.

## 1. Werdykt

Projekt jest nietypowo dobrze zorganizowany jak na moda do BG3: jedno źródło prawdy (tools/at_registry.json), generator (gen_registry.py), twarde reguły w check_mod.py, nagłówki `-- OWNS:` w każdym pliku Lua, jeden punkt rejestracji listenerów (Core/Events.lua). Zweryfikowałem uruchomieniem: gen_registry --check = 0 różnic, check_mod = PASS (po wygenerowaniu ikon), testy offline static 1282 / state 1187 bez FAIL.

Słaby punkt nie leży w jakości kodu, tylko w tym, że cała klasa stoi na zachowaniach silnika, które nie są potwierdzone w grze, oraz na kruchej choreografii zdarzeń i timerów. Drugi problem to rozjazd motywu: nazwy PL (cyrk, magik, karty) i EN (cień, łowca) opisują dwie różne klasy. Trzeci to nadmiar małych systemów, które trudno wytłumaczyć graczowi.

## 2. Rozmiar i skład

- Lua: 8578 linii; mechaniki około 4700 linii w 26 plikach (TurnCounter 696, Splitting 569, Shield 463, DebuffRoll 454, Tempo 351, Detonator 336, Bridge 302). Generowane: Registry.lua (684), ProgressionData.lua.
- Dane: około 2900 linii stats; Status_BOOST.txt to 168 wpisów (1515 linii), czyli największy pojedynczy czynnik złożoności.
- Loca: 222 uchwyty, po 225 linii w PL i EN, zgodne 1:1 (różnica zbiorów uchwytów = pusta).
- Narzędzia Python: check_mod.py 1206 linii, card_icons 1432, balance_model 708.
- Progresja: poziomy 1–20, szkielet Łotrzyka, bez podklas. Pula Tricków 2, potem 4/6/8 na poziomach 5/9/17, plus 1 za każde 4 punkty modyfikatorów Zr+Cha.

## 3. Ryzyka techniczne (od najgroźniejszych)

### R1. Kubek debuffów stoi na niepotwierdzonym założeniu (krytyczne)
DebuffRoll.lua:355 – komentarz VERIFY: ponowne nałożenie tego samego statusu z dłuższym czasem ma ustawić nowy czas (nie sumować, nie brać starego). Cała mechanika poziomów DoT I–V i Zguba I–II oraz Atut, As w rękawie, Publiczność, Detonator (wszystko liczące "mój debuff") zależy od tego jednego zachowania. Jeśli gra sumuje lub ignoruje krótszy czas, kubek rozjedzie się po cichu, bez błędu w logu.
Naprawa tanio: przed każdym ApplyStatus wykonać RemoveStatus tego samego statusu (kolejność deterministyczna), albo zapisać w teście jedno potwierdzenie i usunąć VERIFY.

### R2. Atut (Moc) – kolejność zdarzeń i LevelMapValue
Power.lua:16–18. Nieprzetestowane: kolejność StatusApplied dla AT_MOC_EV względem AT_DREQ_* (Moc ma liczyć stan "sprzed strzału") oraz to, czy LevelMapValue w statusie nakładanym z Lua bierze poziom źródła (strzelca), a nie nosiciela statusu. Jeśli bierze poziom celu, główne obrażenia klasy będą złe na każdym poziomie. Zabezpieczenie FRESH_MS = 500 ms (Power.lua:31) to heurystyka czasowa, nie gwarancja.

### R3. Tarcza zapisuje Health.TemporaryHp wprost
Shield.lua:138–160. Komentarz sam mówi, że odczyt jest potwierdzony, a zapis nie. Zapis komponentu plus Replicate może się rozjechać z logiką gry (temp HP z zaklęć, pasek u klienta, multiplayer). Przy aktualizacji gry to pierwsze, co może przestać działać. Dodatkowo polityka końca walki (END_POLICY "shield_last") to założenie o kolejności zjadania temp HP, nie fakt z silnika.
Alternatywa: statusy z Boosts (TemporaryHP) – wariant "tiers" został usunięty w audycie, ale to bezpieczniejsza droga, jeśli zapis wprost zawiedzie.

### R4. Zasób AT_Tricks zapisywany z Lua
Util.lua:117–131 (U.SetResource + Replicate), użyte w Splitting.finalize (dopłaty po łańcuchu) i QuickTricks. Spadek zasobu jest też źródłem prawdy dla Tarczy (wykrywanie "wydano Tricka"). Zmiana struktury ActionResources w patchu gry zepsuje naraz koszt, Tarczę i dopłaty. Autor wyłączył multiplayer, więc ryzyko jest świadomie zawężone.

### R5. Seria (Splitting) odtwarza łańcuch z asynchronicznych zdarzeń
Splitting.lua:48–50 – CLOSE_MS 1500, START_MS 6000, STRAY_MS 800. Łańcuch skoków jest składany z pojedynczych StatusApplied, zamykany ciszą 1,5 s. Dopłaty są pobierane dopiero po zamknięciu łańcucha. Skutki skrajne: wolny komputer lub lag zamknie łańcuch za wcześnie (darmowe skoki lub zgubiony debuff), szybki zapis/wczytanie w środku zgubi dopłatę. W kodzie jest dobra obsługa anomalii (liczniki stray, latecrit, debt), więc awaria będzie widoczna w logu, ale gracz zobaczy złe koszty.

### R6. TurnCounter – heurystyka cofania po 5 s
TurnCounter.lua:22 – ABORT_MS = 5000 cofa stan Showmana, jeśli po UsingSpell nie przyjdzie CastedSpell. Zmierzone czasy to 1,2–1,6 s (n=8), więc zapas x3 jest rozsądny, ale długie okno reakcji przeciwnika lub przerwana animacja mogą dać fałszywe cofnięcie. DUP_WINDOW_MS 3000 (linia 23) łata podwójny TurnStarted po wczytaniu save'a.

### R7. Dużo timerów rozsianych po plikach
STAGGER_MS 350 (Constants.lua:34), PENDING_MS 1500 (DebuffRoll:46), FRESH_MS 500 (Power:31), DEFER_MS 4000 i LATE_SYNC_MS 3000 (QuickTricks:33–34), Vanish PENDING_MS 10000. Każdy jest uzasadniony pomiarem, ale razem tworzą zależność od wydajności komputera i kolejności zdarzeń. Jeden wspólny plik z tabelą timerów i opisem, co pęka, gdy rośnie, ułatwiłby diagnozę.

### R8. Inne niepotwierdzone wywołania
- Splitting.lua:324 – Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter") przy każdym zamknięciu łańcucha z DIAG_STOP: iteruje wszystkie encje poziomu. Jeśli diagnostyka jest włączona w release, to koszt wydajności; sprawdzić, że domyślnie jest wyłączona.
- Events.lua:162,186–190 – timer w menu i na ekranie ładowania, Ext.Entity.Subscribe/Unsubscribe.
- Tempo.lua:308,316 – czy zwykły atak i atak okazyjny uruchamiają hak OnAttack.
- Vanish.lua:8 – FindValidPosition i parametry wyjściowe.
- Sentinel.lua:10 – reakcja tylko z bliska, "niespójnie" wg starej klasy.
- Armor.ArmorClass zwraca nil w grze (są fallbacki); 2. i 3. strzała Salwy/Serii rzucają na trafienie w Lua (Zr + biegłość kontra AC) i ignorują zaklęcie łuku, styl Łucznictwo, Showmana i Rytm.
- Razem około 48 znaczników VERIFY w kodzie produkcyjnym (23 w Core, reszta w mechanikach). To jawna lista długu technicznego, co jest zaletą, ale ją trzeba zamknąć przed wydaniem.

### R9. Stan w ModVars
Wszystko w jednej tabeli "AT_State", kopiowanej w całości przy każdym zapisie. Klucze AT_Turn_<pole>_<uuid> (17 pól na postać) nigdy nie są czyszczone (respec, usunięcie z drużyny). Przy 1–4 postaciach to bez znaczenia; przy dużym save'ie i wielu zapisach na turę zbędny koszt. Warto zrobić zapis grupowy per postać (już jest PVSetMany) i czyszczenie przy RespecCompleted.

### R10. Pozostałe
- Kontener Rozdania i klik bez wyboru wariantu (Spell_Projectile.txt, komentarz "VERIFY w grze: lista wariantów się otwiera, klik w ziemię nic nie rzuca").
- AutoEquip usunięty, więc łuk startowy gracz może musieć założyć ręcznie.
- AI (towarzysze sterowani przez grę) nie widzi zwrotów i odświeżeń; świadoma decyzja autora.
- Multiclass: wiersz LevelMapValue zostawiony bez zmian.
- Dwa równoległe źródła turns debuffu (Osiris GetStatusTurns i Ext.Entity) z regułą "weź mniejszą" przy rozbieżności; rozsądne, ale oznacza, że autor sam nie ufa żadnemu z nich.

## 4. Build i zależności

- build.ps1 działa tylko na Windows, ma zaszyte ścieżki (C:\Users\piotr\...\Divine.exe) i wymaga PowerShell 5.1. Zależności: Divine.exe (LSLib), Python z Pillow i numpy, folder gry. Brak requirements.txt i brak przypiętych wersji.
- Świeży klon nie przechodzi check_mod: AT_Tricks.DDS jest w .gitignore i powstaje dopiero w kroku 0 build.ps1 (png_to_skill_icons.py). Czyli check_mod nie jest samodzielny, a ewentualne CI nie ma szans bez dodatkowego kroku.
- Zatwierdzony plik Public/.../GUI/AT_Icons.lsx jest nieaktualny (52 ikony, po przebudowie 42; 10 nieużywanych przeniesiono do art/icons/_nieuzywane). Build go nadpisuje i brudzi drzewo robocze. Albo przestać go śledzić w git, albo zatwierdzać po każdym buildzie.
- check_mod bez biblioteki lupa sprawdza składnię Lua tylko heurystycznie (WARN "lupa unavailable"); dodaj lupa do wymagań.
- Wydanie: -Release usuwa Tests/ i Bridge.lua i ustawia BuildInfo.release=true; blokuje się, gdy są pliki probe. To dobre zabezpieczenie.
- Zależności moda: BG3SE v33 (RequiredVersion 33), GustavDev, GustavX, UnlockLevelCurve (poziomy 13–20), Patch 8. Najbardziej wrażliwe na patch: komponenty encji (Health, ActionResources, StatusManager, Classes) i sygnatury Osiris.
- Repozytorium: .git 128 MB; art/icons 66 MB (pliki źródłowe PNG po 5–6 MB: Moc, Tempo, Tricks, Lacerating_*, plus 10 nieużywanych, także w historii); docs 12 MB (ikony_arkusz); decyzje_i_zmiany.md 424 KB; tools/.cache około 2 MB; archiwum_przebudowa_rang 456 KB.

Rekomendacja: zmniejszyć źródła PNG (lub Git LFS), usunąć tools/.cache z repo, przenieść archiwa i stare dokumenty na gałąź/tag "archiwum". decyzje_i_zmiany.md (424 KB) i docs/audyty/Audyt_Klasy_Arrow_Trickster.md (454 KB, głównie base64, raport zewnętrznego LLM, który sam przyznaje, że nie czytał plików) są ciężarem dla każdego agenta AI, który ma "przeczytać dokumenty" wg CLAUDE.md. README.md i docs/STAN_PROJEKTU.md są nieaktualne i wprowadzają w błąd.

## 5. Architektura – co jest dobre, co ryzykowne

Dobre:
- Podział: dane = UI, koszt, blokady, progresja; Lua = logika (zwroty zasobów, Moc, k20, Showman). Czysty podział czystych funkcji (Cup, Decide, Plan, DetectSpent) i warstwy "gra", więc logika jest testowalna bez silnika.
- Generator z makrami SPELLID_OR/NAMES eliminuje ręczne listy; check_mod wymusza spójność rejestru, loca i danych.
- Dobre logowanie i komendy diagnostyczne (!at_droll, !at_split, !at_quick, !at_moc) z licznikami.
- Martwy kod usunięty w audycie 2026-12-04 (D1–D11).

Ryzykowne:
- Wzorzec "pseudo-zdarzeń": statusy-znaczniki (AT_*_EV, czas 0) nakładane z danych i konsumowane w Lua. Działa, ale każde z nich zależy od VERIFY F13 (czy StatusApplied przychodzi dla statusu o czasie 0). Jeśli F13 jest prawdziwe (a stara klasa to potwierdziła), cała architektura jest spójna; jeśli nie, pęka wszystko naraz.
- Skrajna dekompozycja: jedna akcja gracza (np. Rozdanie) przechodzi przez SpellSuccess, AT_MOC_EV, AT_DREQ_*, StatusApplied w Lua, rzut k20, ApplyStatus z opóźnieniem 350 ms, znacznik FRESH, odczyt tur dwiema drogami. Każdy krok jest uzasadniony, ale diagnoza błędu w grze wymaga znajomości całego łańcucha.
- Pozostałe magistrale TC.Subscribe/Tempo.Subscribe zostawione decyzją autora; ok, byle opisane.

## 6. Złożoność i nadmiar

Systemów nakładających się na siebie jest za dużo jak na klasę 1–20 bez podklas:

1. Łańcuch Show/Rytm (Showman) – licznik tury z progami i skillami "neutralnymi".
2. Tempo (alternatywa dla Rytmu).
3. Szybkie sztuczki z dopłatami 1/2/4/8 oraz Wielki finał z dopłatą 0/0/0/1/4/8.
4. Drabinka (Owacja na stojąco) – zwroty za krytyk, akcję, bonus.
5. Tarcza ze sztuczek (Mistrz ceremonii) + Kurtyna (limity 3x/4x poziom).
6. Odwrócenie uwagi (przechwycenie za 2, drugie za 4 Tricki).
7. Kubek debuffów: DoT I–V w trzech rodzinach, Zguba I–II, skoki poziomu co 4 tury.
8. k20 przy każdej strzale (7+ z przewagą, 10+ dla dodatków).
9. As w rękawie, Podwinięte rękawy, Wielki pokaz, Sokole oko, Atut, Bis, Oklaski, Ukłon.

Gracz musi mieć w głowie: koszt w Trickach, dopłatę zależną od liczby użyć w turze, stan Show, poziom kubka każdego debuffu i limit tarczy. Statusów technicznych jest 168, z czego znaczna część to znaczniki kosztu i zdarzeń.

### Co można ściąć lub scalić
- Dopłaty Szybkich sztuczek i Wielkiego finału: jedna tabela zamiast dwóch (np. 1/2/4 bez 8, a finał po prostu zeruje dopłaty). Usunie to status AT_QUICK_COST_0/8 i część synchronizacji (QuickTricks.lua ma tryby GATE i SWAP tylko do testów P1-A; po rozstrzygnięciu testów zostawić jeden tryb i skasować resztę).
- Kubek: ograniczyć do 3 poziomów DoT zamiast 5 (30–40 statusów mniej w Status_BOOST) albo zostawić 5, ale skrócić opis.
- Dwa mechanizmy "mały zwrot lub bonus po warunku" (As w rękawie, Podwinięte rękawy, Oklaski) połączyć w jeden z wyborem w pasywce.
- Wyjątek kosztowy Odwrócenia uwagi (2, potem 4, potem koniec): uprościć do stałego kosztu 2 i limitu raz na rundę.
- Mastery I/II/III + Aimed I–III + Sleight I–III: trzy rangi dwóch skilli przez statusy zdejmowane na poziomach 7 i 11 generują wiele wpisów w stats, a efekt to głównie więcej kości; rozważyć jeden skill ze skalowaniem przez LevelMapValue zamiast zastępowania rangami.
- Tryby debugowe (DMG_MODE, MOC_MODE, DIAG_STOP, GATE, SWAP) po wydaniu usunąć albo schować za release=false.

### Co dobrze dodać
- Jedna plansza "Jak się gra" (pasywka-wprowadzenie na poziomie 1 z krótkim tekstem o Tricksach, Show i debuffach).
- Mały użytek poza walką (np. biegłość w Sztuczkach dłoni/Oszustwie lub bonus do Sleight of Hand), bo klasa o cyrkowym motywie nie ma żadnej umiejętności poza walką.
- Wskaźnik stanu Show na pasku statusów z krótką nazwą (obecnie mieszanka "Show 1/2/3", "Show II/III/IV!", "Show 4+").
- Test regresyjny na wersję gry (hash sygnatur komponentów) wywoływany przy starcie Lua i ostrzegający, gdy API się zmieniło.

## 7. Opisy, lore, nazewnictwo

### Długość opisów
94 opisy, mediana 141 znaków. Ściany tekstu: Deszcz sztuczek 581, Prestiż 464, Seria 456, Showman/Rytm 389, Mistrzostwo I 382, Przebicie 362, Mistrzostwo III 310, Wyparowanie 308, Rozdanie 307, Atut 299. Dla porównania opisy vanilla BG3 rzadko przekraczają 250 znaków. Cięcie: przenieść szczegóły do opisów statusów lub kolejnych zdań w tooltipie, w opisie głównym zostawić efekt i koszt.

### Dwa motywy w jednej klasie
Nazwy PL są cyrkowo-magiczne (Rozdanie, Prestiż, Seria, Gwóźdź programu, Przetasowanie, Odwrócenie uwagi, Owacja na stojąco, Podwinięte rękawy, Wielki pokaz, Oklaski, Bis). Nazwy EN to w znacznej części cień i łowca: Umbral Step, Umbral Sentinel, Shadow Archer, Fabled Huntress, Vanishing Archer, Lacerating Arrow, Detonator, Refund Ladder. Te same uchwyty znaczą co innego w obu językach:
- Rozdanie = Lacerating Arrow
- Mignięcie = Umbral Step
- Odwrócenie uwagi = Umbral Sentinel
- Sokole oko = Fabled Huntress
- Prestiż = Detonator
- Owacja na stojąco = Refund Ladder (nazwa wewnętrzna, nie do gracza)
- Atut = Trickster's Edge

Do tego identyfikatory (AT_Moc, AT_Sentinel, AT_ShadowArcher) i część mechanik (Zgaszone światło, Wyparowanie, Mignięcie) są cieniowe, a ikony i nazwy PL kartowe. Klasa ma trzy tożsamości: taktyczny łucznik-kombo, aktor/iluzjonista i łucznik cienia. Trzeba wybrać jedną dominującą (wg PL: iluzjonista-łucznik) i przerobić nazwy EN oraz nazwy cienia (Zgaszone światło można zostawić jako "światła reflektorów", Wyparowanie jako "Znikający numer").

### Kolizje nazw
- "Atut" jest nazwą mechaniki Mocy, a w polskim BG3 "atut" to także feat; w tabeli poziomów mamy "Atut (feat)" na 4/8/12/16 (poziomy z AllowImprovement). Gracz zobaczy dwa różne "Atuty". Zmienić nazwę mechaniki (np. "Mocny atut" lub "Karta atutowa").
- Statusy: "Show 1/2/3", "Show II/III/IV!", "Show 4+", "Show: brawa", "Finał Show" – cyfry arabskie i rzymskie wymieszane oraz angielskie "Show" w polskim tekście. Ujednolicić (np. "Pokaz 1–4+").
- Tryb "Przetasowanie" ma w PL tę samą nazwę dla rang I/II/III (jest to zamierzone; w EN "Sleight of Hand" też), ale opis Mistrzostwa mówi o karze -1 do Gwoździa rangi I. Mistrzostwo, które daje karę, brzmi sprzecznie.
- Nazwy techniczne w grze: "Trik z ataku", "Licznik wydanych trików", "As w rękawie: licznik pudeł" widać na karcie postaci; ukryć (bez ikony i opisu w UI) albo nazwać tak, by gracz je rozumiał.
- Wewnętrzna rozbieżność: opis Odwrócenia uwagi mówi "pierwsze przechwycenie kosztuje 2 triki, drugie 4, kolejnych nie ma", a status mówi "następne 4"; sprawdzić, czy oba teksty opisują ten sam stan.
- Zwroty powtarzane w opisach: "Na tym się nie kończy." w obu wyborach, "tylko podczas walki. Raz na walkę." doklejane do wielu opisów.
- Nazwy z listy oficjalnych terminów (CLAUDE.md wymaga oficjalnych): "Zniknięcie", "Wyparowanie", "Odskok" sprawdzić ze słownikiem polskiego BG3.

### Lore
Cały lore to trzyzdaniowy opis klasy: "Łucznicy, którzy nigdy nie rzucają czarów…". Brak pochodzenia, bóstwa, frakcji, cytatu. BG3 też ma krótkie opisy klas, więc to nie błąd, ale w klasie z tak mocnym motywem (cyrk, karty, pokaz) brakuje spójnej historii. Dodatki o niskim koszcie: dwu-trzyzdaniowy opis tła klasy, jedna linia fabularna na każdy wybór (Tempo/Rytm, Kurtyna/Oklaski/Bis) i nawiązania do vanilli (Cyrk Ostatnich Dni, Tymora jako bogini szczęścia dla Atutu).

## 8. Skill po skillu

| Skill / pasywka | Poz. | Ocena techniczna | Uwagi |
|---|---|---|---|
| Rozdanie (4 warianty) | 1 | Dobre, czyste dane; kontener R5 nieprzetestowany | 4 warianty z różną oprawą (Hamstring, Grasping, Arrow of Fire, Enfeebling); wygląd i nazwy EN rozjeżdżają się z PL |
| Deszcz sztuczek | 2 | Najdłuższy opis (581 zn.), osobne k20 na strzałę | Opis do skrócenia; 3 warianty Krwawa mgła / Zgnilizna / Krwawy żar (EN: Blood Mist/Rot/Blood Embers) |
| Mignięcie | 2 | Prosty teleport, koszt akcji dodatkowej | Nazwa cieniowa; w EN "Umbral Step" |
| Seria (Split) | 4 | Najbardziej krucha mechanika (R5) | 3 timery, odroczone dopłaty, cele wybiera silnik; opis 456 zn. |
| Gwóźdź programu I–III | 5/7/11 | Dobre, rangi przez zastępowanie | Mistrzostwo I z karą -1 to dziwny wzorzec |
| Przetasowanie I–III | 5/7/11 | Proste | Brak powiązania z motywem kart w mechanice |
| Przebicie | 8 | Mała Moc, przewrócenie, FRESH dla Mocy (C1) | Zależy od kolejności zdarzeń |
| Prestiż (Detonator) | 10 | Skomplikowany odczyt tur (B7: czy GetStatusTurns liczy tik rundy) | Opis 464 zn. |
| Wielki finał | 20 | Zeruje dopłaty, raz na walkę | Interakcja z Szybkimi sztuczkami podwaja tabelę progów |
| Ukłon | z Bis | Bez Showmana, bez obniżki kosztu (decyzja A4) | Mała, ale wymaga własnych wyjątków w Bow.lua |
| Atut (Moc) | 1 | Rdzeń obrażeń; R2 | Kolizja nazwy z feat |
| As w rękawie | 1 | Dwa haki, ślad na celu | Do scalenia z Podwiniętymi rękawami |
| Tempo / Rytm (Showman) | 3 | TurnCounter 696 linii, najcięższy plik | Wybór ma różne mechaniki zasilania, trudny do wytłumaczenia |
| Mistrz ceremonii (Tarcza) + Kurtyna | 3 | R3, zapis temp HP wprost | Najkruchsze API poza zasobem |
| Szybkie sztuczki | 4 | Dopłata przez statusy progu z IF w Boosts | Do uproszczenia (sekcja 6) |
| Zgaszone światło | 7 | Prosty status z danych | Motyw cienia; podobne do Wyparowania |
| Owacja na stojąco (Drabinka) | 8 | Zwroty za krytyk i koszt | Nazwa EN "Refund Ladder" |
| Odwrócenie uwagi | 10 | Reakcja z progresją kosztu 2/4 | Rozbieżność tekstów |
| Sokole oko | 12 | Prosty | – |
| Wyparowanie | 14 | Teleport przez FindValidPosition (S6) | Reakcja raz na walkę |
| Podwinięte rękawy | 17 | Pasywka | Scalić z As |
| Wielki pokaz | 18 | Bonus do skilli zadających obrażenia | Nazwa EN "Grand Show" |

## 9. Priorytety (co zrobić najpierw)

1. Zamknąć w grze trzy krytyczne VERIFY: R1 (reaplikacja statusu nadpisuje czas), R2 (LevelMapValue źródła i kolejność StatusApplied), R3/R4 (zapis temp HP i zasobu). Do czasu zamknięcia dodać RemoveStatus przed ApplyStatus w DebuffRoll.
2. Wybrać jeden motyw i ujednolicić nazwy EN/PL oraz identyfikatory widoczne dla gracza (sekcja 7). Zmienić "Atut".
3. Skrócić opisy ponad 300 znaków (Deszcz sztuczek, Prestiż, Seria, Rytm, Mistrzostwa).
4. Uproszczenie: jedna tabela dopłat (Szybkie sztuczki + Wielki finał), mniej poziomów kubka, scalenie małych zwrotów (As, Podwinięte rękawy, Oklaski).
5. Build: usunąć zaszyte ścieżki, dodać requirements.txt (Pillow, numpy, lupa), przestać śledzić AT_Icons.lsx lub dodać go do kroku buildu, i naprawić check_mod na świeżym klonie (generacja ikon jako pierwszy krok).
6. Higiena repo: zmniejszyć PNG (66 MB), wyrzucić tools/.cache, zarchiwizować stare dokumenty, odświeżyć README i STAN_PROJEKTU. Wydać wersję z jednym aktualnym dokumentem startowym.
7. Po wydaniu 2.0: czyszczenie ModVars przy respecie, usunięcie trybów debugowych z kodu wydania, jedna tabela timerów.

## 10. Czego nie sprawdziłem

Nie czytałem w całości: Tempo.lua, Detonator.lua, Sentinel.lua, Vanish.lua, UmbralStep.lua, Volley.lua, Ace, Audience, Ladder, LastTrick, GrandFinale, Piercing, ShadowArcher, QoL_ProgressionSync, check_mod.py, gen_registry.py, ani wszystkich 168 statusów w Status_BOOST.txt. Oceny tych elementów opierają się na nagłówkach plików, rejestrze, grepie po VERIFY i opisach w loca. Nie uruchamiałem gry, więc wszystkie wnioski o zachowaniu silnika są wnioskami z kodu i komentarzy autora, nie pomiarami.
