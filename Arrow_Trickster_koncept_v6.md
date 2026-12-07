# Arrow Trickster – koncept klasy do BG3 (v6.5, aktualizacja 7.12.2026)

Wersja 6.5 konceptu aktualizuje stan projektu na 7.12.2026. Numer progresji pozostaje v6; wcześniejsze sekcje dokumentu opisują historię decyzji. Poprzednia: `_archive/Arrow_Trickster_koncept_v5.md`.

Dokument zbiera wszystkie ustalenia do kontynuacji w nowym czacie. Starsze sekcje opisują historię rozwiązania i poprzednie nazwy mechanik; przy sprzeczności wygrywają sekcja aktualizacji poniżej, aktualna progresja v6 oraz `decyzje_i_zmiany.md`.

### Aktualizacja stanu (7.12.2026)
| Warstwa | Zawartość | Stan |
|---|---|---|
| Szkielet i zasób | klasa, Tricks, progresja 1–20, ew. multiclass, ekwipunek, biegłości | zbudowane i przetestowane offline; część mechanik testowana w grze |
| Rdzeń gry | Rozdanie, Deszcz sztuczek, Mignięcie, Szybkie sztuczki, Tarcza, Rytm/Tempo, debuffy i kubek | zbudowane; wszystkie parametry obejmują aktualną przebudowę bez rang |
| Skille i doładowanie | Seria, Gwóźdź programu, Przebicie, Przetasowanie, Prestiż, Znikający łucznik | zbudowane; obrażenia broni i typy obrażeń są stopniowo wdrażane i wymagają końcowej weryfikacji w grze |
| Balans | pula i obrażenia sterowane `tools/balans.json`, bazy vanilli i Nightbringera | model v6 aktualny; wyniki warunkowe, bez zastępowania testów w grze |
| Wydanie | nowe nazwy EN/PL, tooltipy, ikony i pak | wydanie v2.1 ma pak z 5.12.2026; prace 6–7.12.2026 dodają balans i benchmarki bez nowego wydania |

**Aktualna decyzja zakresu:** klasa ma 1–20 bez podklas i bez czarowania. Jedyny mechanizm rangowy to Mistrzostwo trików I/II/III oraz skille Gwóźdź programu i Przetasowanie. Pozostałe skille nie mają rang.

### Aktualne zasady obrażeń i balansu
- Rozdanie, Gwóźdź programu, pierwszy cel Serii, Przebicie i pierwszy strzał Deszczu sztuczek korzystają z obrażeń i typu obrażeń głównej broni. Gwóźdź nie dodaje Zręczności drugi raz.
- Statusowe strzały 2/3 Deszczu sztuczek i skoki Serii zachowują stałe kości `tools/balans.json`; ich działanie przez `OnApplyFunctors` wymaga potwierdzenia w grze.
- Ukryty cios Prestiżu dodatkowo bierze obrażenia i typ obrażeń głównej broni białej; Force, Moc i tiki pozostają osobnymi składnikami.
- Pula, zwroty, limity Tarczy/Kurtyny i obrażenia są jednocześnie sterowane konfiguracją balansu, opisami i testami. Nie należy ponownie wpisywać ich ręcznie w wygenerowanych statach.
- Model v6 porównuje Arrow Trickster z topkami vanilli i Nightbringerem. Na 9–20 klasa mieści się blisko top4 na 1 celu i bossa, a na grupie ma przewagę; benchmark Nightbringera obejmuje teraz też dwie konfiguracje mieczy i włócznię w oraz poza Nightmare Realm.

---

## 0. Zasady współpracy
- Wszystkie decyzje podejmuje autor (Piotrek). Claude doradza: opcje, krótkie uzasadnienie, rekomendacja. Nic nie tworzy ani nie zmienia bez zgody.
- Rozmowa po polsku, zwięźle. Przy decyzjach projektowych komentarz, jak to się ma do gamedevu.
- Bazy i progresji nie otwieramy na nowo, chyba że wyjdzie realna sprzeczność albo problem techniczny. Wtedy nazywamy go wprost.
- **Etap obecny:** klasa 1–20 jest napisana i przechodzi walidację offline. Kolejnym etapem jest playtest i zbiorcza korekta mechanik, która zawiodła w realnym silniku BG3.
- **Źródła aktualnego stanu:** `docs/projekt_progresji.md` (wersja 6), `docs/STAN_PROJEKTU.md`, `docs/BALANS_v6.md`, `docs/BAZY_PORÓWNAWCZE.md` i `decyzje_i_zmiany.md`.
- **Dalsze kroki:**
  1. Potwierdzić w grze obrażenia broni i statusowe strzały/skoki.
  2. Sprawdzić ekonomię zasobu i tempo tury po aktualnej naprawie Tempa.
  3. Oceniać balans względem baz vanilli i Nightbringera z ekwipunkiem.
- **Dane i Lua:** liczby balansu pochodzą z `tools/balans.json`; `tools/gen_registry.py` rozwija je do statów i rejestru, a mechanika pozostaje w Lua.
- Multiclass na drugim planie. Klasa na razie bez podklas.

---

## 1. Fundamenty i technika
- **Nazwa klasy:** Arrow Trickster. **Zasób:** Tricks.
- **Broń:** głównie łuk, kusze obsługiwane.
- **Statystyki:** Dex i Cha na równi. **Kość HP:** k8.
- **Data + BG3SE (Lua).** Koszt widoczny i blokada kosztu w danych, Lua zwraca zasób po fakcie; migracja po jednej mechanice na build z testem; synchronizacja save'a tylko dodaje brakujące `AT_` (usuwanie komendą); runner testów static / state / live / combo. Klasa nie czaruje. Skille pełnią rolę jej „czarów”, więc może ich być dużo.
- **Multiclass ma działać technicznie.** Balans dipów (+1 akcja na 10, Sentinel na 1) jest na drugim planie.
- **Do poziomu 20** przez UnlockLevelCurve (Patch 8), GustavX na górze listy. Manager modów wbudowany w grę; awaryjnie BG3 Mod Manager tylko dla tego moda.
  - Klasa działa w pełni do 12 bez UnlockLevelCurve, a do 20 z nim. Od teraz testy z włączonym UnlockLevelCurve.
  - Mod: „UnlockLevelCurve - Level 13-20 | Patch 8”, UUID `a2ffd0e4-c407-8642-2611-c934ea0b0a77`, folder `UnlockLevelCurve_a2ffd0e4-c407-8642-2611-c934ea0b0a77` (źródło: jego `meta.lsx`).
  - **UnlockLevelCurve dopisuje 13–20 tylko klasom z vanilli.** Poziomy 13–20 definiujemy sami w progresji klasy.
- **Kolizje:**
  - Każdy stat ma własny prefiks.
  - Nowe UUID dostają: mod, klasa, progresje, listy, zasób, statusy, mapy poziomów i uchwyty lokalizacji.
  - Bez kolizji z: Duskblade, Nightbringer, Blood Mage, Mind Weaver, dwa Dark Knighty.
  - Żaden z tych modów nie ma nazw z „Trick”.
- **Save:** bazowy Duskblade zostaje włączony na stałe. Przejście na nową klasę respecem u Withersa.
- **Death Archer (Skirbie):**
  - Skille przepisane do klasy, bez zależności od moda DA.
  - Efekty i obiekty kopiowane z DA i Duskblade'a, tylko te używane, z nowymi UUID.
  - Z zestawem DA skille dublują się (klasa + ekwipunek). Ewentualnie stroimy później.
- **Krzywa poziomów:**
  - tożsamość klasy kompletna do 12,
  - 13–20 to stałe mocne pasywki (bez wyboru z puli) i capstone.

---

## 2. Filar klasy
**Spam skilli i odnawianie zasobów.** Mniejsze obrażenia, większa częstotliwość, brak zwykłych strzałów. **Debuffy są dodatkiem**, a nie osią klasy.

- Danymi nie da się zabrać postaci ataku bronią. Brak zwykłych strzałów **wymusza motywacja** (Tempo, Showman), a nie zakaz. **Od 2026-12-01: dopiero od poz. 3 (wejście Tempo); na 1–2 zwykły atak to normalna opcja, zawsze daje +1 Trick.**
- **Terminologia:**
  - **„Zwykły atak”** to podstawowy atak bronią (to, co karzą Tempo i Showman).
  - **„Rzut na trafienie bronią”** to każdy rzut na trafienie, także w skillach.
- Najważniejszy dokument balansu: **bilans Tricks na turę** (wpływy vs wydatki na danym poziomie).
- **Cel bilansu:** 2–3 pełne tury na walkę, potem **floor**. Floor = Tempo (tura startuje z min. 2 Tricków, gdy poprzednia skończyła się z 0 lub 1) + Splitting bez skoków (0 Tricków) + Detonator (0 Tricków). **Po pakiecie „balans v2 + rdzeń” (decyzje 2026-12-01):** floor = Tempo (na 3–9 ranga I: +3 / +2) + zwykły atak za +1 Trick (od 3 kasuje Tempo) + Detonator za 1 Trick bez akcji (od 10); Splitting i Lacerating kosztują 1 Trick bez zwrotu. Zawsze 1 akcja.

---

## 3. Zasób Tricks

### Pula
- **Z poziomu:** przyrost `TRICKS_PER_LEVEL = 3` na poziomach 1, 4, 8, 12 i 16; ta sama wartość obowiązuje w wierszu multiclass na poziomie 1.
- **Z modów:** suma modyfikatorów Zręczności i Charyzmy dzielona przez 4, w dół, z progami i premią z `AT_TricksPool`.
- **Odnowa:**
  - Krótki odpoczynek odnawia 50% puli, nigdy ponad maksimum.
  - Długi odpoczynek odnawia całość.
- **Technicznie:**
  - Zasób z `ReplenishType` długi odpoczynek.
  - Osobna pasywka `OnShortRest` z `RestoreResource(Tricks, 50%, 0)`. Wzorzec jest w Mind Weaverze (SoulEssence 50%).
  - Pula rośnie przez `ActionResource(Tricks,1,0)`.
  - Część puli z modów liczona progami statystyki (wzorzec `ArcaneChannelingMediumDefence`).

### Źródła Tricks
- **Tempo:** od poz. 3 zwraca +3 po turze z 0 Tricków albo +2 po turze z co najmniej 1 Trikiem; pierwsza tura walki daje +1. Zwykły atak daje `TRICKS_BASIC_ATTACK_GAIN = 1`, blokuje kolejny zwrot z Tempa i usuwa marker bloku po odczytaniu. Naprawa Tempa z 7.12 ma testy sekwencji i live.
- **Lacerating:** zwrot 1 Tricka, jeśli cel **miał już twój debuff przed strzałem**. Strzał w czysty cel nic nie zwraca. **Decyzja autora 2026-12-01 (do wdrożenia): zwrot usunięty, Lacerating kosztuje 1 Trick bez zwrotu.**
- **Ace:** trafienie **po wcześniejszym pudle** w cel z twoim debuffem zwraca 1 Trick.
- **Szybka ręka (Sleight of Hand):** mod Cha, raz na turę. Aktualny build zastąpił wcześniejszy limit raz na walkę limitem tur.
- **Drabinka zwrotów:** 3. szczebel w turze daje Tricka. Są 3 źródła i każde działa raz na turę, więc to maksymalnie 1 Trick na turę.
- **Ciemność (Cienisty łucznik):** −1 do kosztu (szczegóły pod tabelą).

### Koszty
| Skill | Koszt |
|---|---|
| Lacerating (I–III) | 1 |
| Salwa (AoE) | 1 |
| Aimed Shot | 2 |
| Splitting Shot | akcja + 0 za strzał startowy (**decyzja autora 2026-12-01, do wdrożenia: 1 Trick za strzał startowy**; rola: roznoszenie debuffów, nie darmowy atak na 1 cel); dopłata tylko za trafiony skok: cel 2 +1, cel 3 +2, cel 4 +2, cel 5 0 (razem 0/1/3/5/5, maks. 5 celów) |
| Piercing Shot | 2 |
| Teleporting Shot | 2 |
| Echo Arrow | 1 |
| Umbral Step | I: 1. użycie w turze za akcję bonusową; II: 2. użycie za 2 Tricks; III: 3. użycie za 3 Tricks |
| Umbral Sentinel | **2 rangi (decyzja autora 2026-12-01):** I (poz. 7): 2, drugie użycie w walce za 4; II (poz. 13): bez limitu, w walce 2/3/6/10/15 (dawne II/III; dawna I usunięta) |
| Detonator | **3 Tricki** (decyzja autora 2026-12-01 po teście BV2; wcześniej 1), bez akcji i bez akcji bonusowej, raz na walkę, zasięg 12 m |
| Szybka ręka | 0, akcja bonusowa |
| Szybkie sztuczki | dopłata do przyspieszonego skilla w turze: 1/2/4/8… (od poz. 16 Rozpęd: 1/1/2/4/8, przyspieszony skill −1k8 obrażeń) |
| Znikający łucznik | reakcja + 1 Trick |

- **Ciemność:** −1 od kosztu końcowego (razem z dopłatą Szybkich sztuczek), minimum 1. Nie podnosi kosztu 0 (Detonator, Splitting bez skoków zostają za 0; po pakiecie balans v2 Splitting kosztuje 1, więc w cieniu nadal 1). Nie obejmuje dopłat za skoki Splittinga.

### Wspólny mechanizm „wydano Tricka”
Jeden wzorzec podpięty do każdego płatnego skilla (także dopłat za skoki Splittinga). Słucha go tylko **Tarcza ze sztuczek** (Glyph usunięty 2026-11-30).

---

## 4. Debuffy
- **Własne statusy** z prefiksem, z grafiką z vanilli.
  - Potrzebne do poziomu II i do odróżnienia od debuffów z powierzchni.
  - Synergię z DA robimy osobno (statusy z vanilli odpadają).

### Lekkie
- Krwawienie, zatrucie (z utrudnieniem na ataki jak w vanilli), podpalenie, Bane, spowolnienie (-3 m), odsłonięcie (+1 do trafienia w cel).
- 2 tury (od poz. 15 Długi pokaz: 3 tury).
- **Wejście rzutem k20 z ułatwieniem (Lua), sukces od 7 (91%).** Bez rzutu obronnego celu. Rzut ma każde nowe nałożenie lekkiego debuffa:
  - Lacerating (także ranga II): jeden rzut;
  - Salwa: jeden rzut na cel na cały zestaw (**decyzja autora 2026-12-01, do wdrożenia: bez ułatwienia**, sukces od 7 = 70%);
  - Splitting: jeden rzut na skok, obejmuje przenoszenie i Okulawienie.
- Bez rzutu k20:
  - Echo: odświeża i wzmacnia debuffy, które już są;
  - Piercing: tylko rzut celu na Siłę (pkt 5).

### Wzmocnienie
- Ten sam debuff nałożony ponownie wchodzi na **poziom II (maksimum)**: krwawienie 1k4 → 2k4, spowolnienie -3 → -6 m itd. Wzmocnienie I → II wymaga tego samego rzutu k20 z ułatwieniem (sukces od 7), oprócz wzmocnienia przez Echo (bez rzutu).
- **Odsłonięcie zostaje na +1** (bez wzmocnienia).
- **Zatrucie II:** tylko więcej obrażeń, utrudnienie bez zmian.
- **Wzmocniony debuff liczy się jako 1** (warunki Lacerating i Detonatora).
- **Wynik rzutu k20 jest widoczny** (komunikat nad celem i w dzienniku walki, z wartością rzutu; brzmienie EN/PL proponuje Claude).
- **Nieudane wzmocnienie I → II:** debuff I zostaje, bez odświeżenia czasu.
- **Odsłonięcie:** ponowne nałożenie bez rzutu k20 (i tak nie ma poziomu II).
- **Salwa:** jeden rzut na przeciwnika; porażka zabiera temu przeciwnikowi cały zestaw.

### Ciężkie
- Jedyny ciężki debuff: **przewrócenie**. Własny status z prefiksem, **liczy się do Detonatora**.
- Rzut obronny na **Siłę**, ST = 8 + premia za biegłość + mod Cha.
- **Źródło:** Piercing, ranga II przewrócenie, ranga III przewrócenie z dłuższym leżeniem (pkt 5).
- Unieruchomienie wypadło z ciężkich debuffów (pkt 14). „Pewny cel” z Aimeda to osobny status na strzelcu, bez zmian.

---

## 5. Skille

### Reguły ogólne
- **Rangi w pakietach:**
  - **Ranga II na poz. 6, ranga III na poz. 11.**
  - Ranga zależy od poziomu klasy. Skill zdobyty później wchodzi od razu na aktualnej randze (Piercing na poz. 8 = ranga II).
  - Wyjątki: **Detonator** ma własne rangi (11/15/19); **Umbral Sentinel** ma rangę II na 6, a III na 13 (własna ranga, nie w pakiecie 11). **Po pakiecie balans v2 (2026-12-01):** Detonator bez rang (poz. 10); Sentinel od poz. 7 od razu na randze II, III na 13; Piercing 2 rangi (I na 8, II na 11).
  - **Bez rang (bez ewolucji):** Splitting, Teleporting.
- **Typ obrażeń:**
  - Każdy skill ma **stały, własny typ obrażeń**.
  - Skalowanie idzie z broni, technicznie `DealDamage(MainRangedWeapon, <typ>)`.
  - Konkretne typy ustalamy na końcu.
  - Do sprawdzenia: czy dodatkowe obrażenia z broni wchodzą dalej swoim typem.
- **Typ akcji:** wszystkie skille za akcję, oprócz Umbral Step i Szybkiej ręki (akcja bonusowa) oraz Umbral Sentinela (poza turą, bez reakcji, tylko Tricks). Szybkie sztuczki zdejmują koszt akcji.
- **Raz na turę:** Aimed Shot, Detonator, Teleporting.

### Opisy

**Lacerating Arrow** (poz. 1): wybór debuffa z kontenera (jak Chromatic Orb). Zawsze 1 lekki debuff, bez par.
- I: 1 lekki debuff.
- II (poz. 6): na cel z **innym** twoim debuffem nowy debuff wchodzi od razu na poziom II.
- III (poz. 11): przedłuża wszystkie twoje debuffy na celu o 1 turę.
- Zwrot Tricka według logiki z pkt 3.

**Salwa (AoE)** (poz. 2): akcja, 1 Trick, małe obrażenia.
- Nakłada zestawy debuffów z kontenera (np. „Krwawa mgła”: krwawienie + spowolnienie; „Zgnilizna”: zatrucie + odsłonięcie).
- I: strefa 4 m, 2 zestawy, połowa Mocy.
- II (poz. 6): pełna Moc.
- III (poz. 11): strefa 6 m, 3. zestaw.
- **Obrażenia: sama kość broni, bez mod Dex** (wyjątek autora dla AoE, decyzja 28.11 15:45; zgodne z danymi `Spell_Target.txt:21`). + Moc wg rangi.
- **Krytyk Salwy nie istnieje:** bez obniżonego progu krytyka (pkt 14).
- Krytyk na dowolnym celu (raz na rzut skilla) = szczebel drabinki zwrotów.
- **Cele i celowanie (decyzje autora 2026-11-30):** trafia wrogów i neutralnych (żółtych), **nie** sojuszników ani przedmiotów (mebli); można celować **w ziemię** (bez wskazywania przeciwnika). Rzut wymaga wyboru zestawu z kontenera.

**Echo Arrow** (poz. 4): akcja, 1 Trick.
- Na początku twojej następnej tury strzała wraca, zadaje obrażenia ponownie oraz **odświeża i wzmacnia twoje debuffy na celu** (bez własnych debuffów).
- I: 25% obrażeń powrotu. II (poz. 6): 50%. (Decyzja 28.11 15:45, wariant E1; zastępuje 50/100/150%.) **Decyzja autora 2026-12-01 (do wdrożenia): 50% / 75% / 100% (I / II / III).**
- III (poz. 11): 75% obrażeń powrotu; powrót wybucha w promieniu 4 m i zadaje 75% obrażeń powrotu wszystkim w strefie. Moc pełna na celu głównym, połowa na pozostałych. Wybuch zastępuje odświeżenie: czyści tylko twoje debuffy i tylko na celu głównym.
- Odświeżenie przez Echo nie uruchamia zwrotu z Lacerating.
- Wybuch Echa III trafia **tylko wrogów** (bez neutralnych, sojuszników i przedmiotów; 2026-11-30).

**Splitting Shot** (poz. 5): łańcuch, akcja, bez limitu na walkę, bez ewolucji. **Logika w Lua.**
- Koszt startowy: 1 akcja, 0 Tricków. Szybkie sztuczki: dopłata (pkt 6) do strzału startowego, skoki bez zmian.
- Łańcuch leci sam, **maks. 5 celów**. Kolejny cel **wybiera silnik gry**: wróg jeszcze nietrafiony w tym łańcuchu, w promieniu 9 m od poprzedniego celu (nie musi być najbliższy).
- Dopłata za trafiony skok: cel 2 +1, cel 3 +2, cel 4 +2, cel 5 za darmo (razem 0/1/3/5/5). Płacisz tylko za trafienie. Przed skokiem sprawdzane, czy stać Cię na dopłatę; jeśli nie, łańcuch staje. Dopłaty pobierane po końcu łańcucha.
- Stop: pudło, brak Tricków, brak celu w zasięgu albo 5 celów. Pudło skoku = brak obrażeń i efektów na tym celu.
- **Obrażenia −2 na każdym celu** (1. cel i skoki; decyzja autora 29.11, wariant −2 z zestawienia). Na 1 celu bije mniej niż Lacerating (ok. 90%); siła w wielu celach.
- Każdy skok ma prawdziwy rzut na trafienie z tą samą premią co strzał startowy, także z premią Showmana strzału startowego (doprecyzowanie 2026-11-29). Obrażenia skoków pełne (poza karą −2). **Moc pełna na 1. celu, połowa na skokach.** **Skoki mogą być krytyczne** (krytyk skoku: kości ×2, przybliżenie). Krytyk 1. celu liczy się do drabinki („krytyk dowolnego skilla”), krytyk skoku nie. Obrażenia skoków, Moc i debuffy nakłada Lua po zdarzeniu trafienia (test 2026-11-28: status bierze broń strzelca).
- Przenoszenie: 1 debuff z 1. celu (priorytet: Krwawa rana > Toksyna > Rozżarzenie > Niedola > Odsłonięcie) i bazowe Okulawienie na każdym trafionym celu. Przenoszony debuff wchodzi na poziomie I (II, gdy cel już go ma); jeden rzut k20 obejmuje przenoszony debuff i Okulawienie, także na 1. celu. Cel zabity skokiem: dopłata tak, debuffy nie.
- Ace: pudło skoku liczy się jako pudło (zostawia znacznik); trafiony skok w cel ze znacznikiem działa jak pełny Ace (ułatwienie na ten rzut, zwrot 1 Tricka, jeśli cel ma Twój debuff) i zdejmuje znacznik.
- Dopłaty za skoki liczą się jako wydane Tricki (Tarcza). Splitting w Showmanie liczy się raz.

**Aimed Shot** (poz. 5): pojedynczy cel, wysokie obrażenia, raz na turę.
- Koszt: akcja + 2 Tricks + 3 m ruchu.
- Obrażenia: kość broni + poziom + **2× mod Dex** (`MainRangedWeapon` zawiera już Dex, drugi Dex dodany osobno; wzór DA, decyzja autora) + **kości celowania 2k8 / 3k8 / 4k8** (ranga I / II / III; decyzja 28.11 13:25 C, potwierdzona 29.11). Ma bić mocniej od Echa.
- Kara do trafienia −1 (ranga I) → 0 (ranga II) → 0 (ranga III).
- Ranga I i II: po strzale unieruchomienie strzelca do następnej tury. **Blokuje też Umbral Step.**
- Ranga III (poz. 11): zamiast unieruchomienia −50% ruchu do następnej tury; Umbral Step dozwolony.
- Krytyk = szczebel drabinki zwrotów.

**Umbral Step** (poz. 2): teleport. Licznik użyć zeruje się co turę.
- I: 1 użycie w turze za akcję bonusową, zasięg 18 m.
- II (poz. 6): drugie użycie w turze za 2 Tricks, zasięg 21 m.
- III (poz. 11): trzecie użycie za 3 Tricks, zasięg 24 m.
- Neutralny dla Showmana. Zablokowany przez unieruchomienie z Aimed (ranga I i II).
- **Bez kosztu ruchu** (DA ma `Movement:Distance*0.2`; decyzja autora 2026-11-30, D3). Ruch postaci z DA ShadowStep.

**~~Glyph of Ominous Hex~~ — USUNIĘTY** (decyzja autora 2026-11-30, po teście w grze). Dawny opis: strefa 8 m na 3 rundy od 2. rundy walki, 3 Tricks, nowe debuffy w strefie +1 tura, +1 do limitu Detonatora (G1, G2). Usunięty z danych, Lua, progresji (poz. 7) i listy Szybkich sztuczek (F1).

**Piercing Shot** (poz. 8, wchodzi od razu na randze II; **decyzja autora 2026-12-01, do wdrożenia: tylko 2 rangi, wchodzi jako I = dzisiejsza II, ranga II na 11 = dzisiejsza III; dzisiejsza I znika**): linia, zasięg 20 m, akcja, 2 Tricks.
- **Bez rzutu na trafienie:** tylko jeden rzut celu na Siłę na wszystkie efekty rangi (bez k20). Lekki debuff zostaje na każdej randze.
- **Obrażenia: sama kość broni każdemu w linii** (bez mod Dex, jak Salwa; **decyzja autora 2026-12-01, do wdrożenia: + mod Dex**; efekty rang bez zmian), pełna Moc (potwierdzone 2026-11-30, P2). Cel, który wygra rzut na Siłę: pełne obrażenia (kość broni) bez efektów (P2).
- I: szerokość 1,5 m; przy nieudanym rzucie 1 lekki debuff z listy Lacerating.
- II: szerokość 2 m; przy nieudanym rzucie lekki debuff + przewrócenie.
- III (poz. 11): szerokość 2 m (jak II; pole szerokości w grze przyjmuje tylko liczby całkowite, decyzja autora 2026-11-30: 2 m dla obu, III różni się przygwożdżeniem); przy nieudanym rzucie lekki debuff + przewrócenie; cel leży przez swoją następną turę (traci tylko ruch) i wstaje w kolejnej za pół ruchu. Zgoda na uproszczenie (P4), ale cel w swojej następnej turze musi stracić ruch.
- Rangi I nie ma (wchodzi od razu na II, P1). Debuff **losowy** z lekkich (decyzja autora 2026-11-30, zastępuje P3 „z kontenera”: bez wyboru wariantów); trafia tylko wrogów.
- **Wykonanie (decyzje autora 2026-11-30):** jeden spell bez wariantów (losowy lekki debuff); trafia wrogów i neutralnych, nie sojuszników ani przedmiotów; szerokość 2 m dla II i III (III różni się przygwożdżeniem); **ruch, dźwięki i efekt z DA Pierce** (kopie efektów z nowym UUID), bez opóźnienia.

**Teleporting Shot** (poz. 9): czysty utility, akcja, 2 Tricks, raz na turę, bez ewolucji.
- **Bez obrażeń, także na wrogu.** Cel: wróg, sojusznik lub punkt.
- Teleport 1:1 z DA (bez jego obrażeń). Przebudowa tylko, jeśli nie zadziała.
- **Przenosi tylko wroga albo sojusznika, bez teleportu siebie** (decyzja autora 2026-11-30, D6). Ruch postaci 1:1 DA Door.

**Szybka ręka (Sleight of Hand)** (poz. 4): akcja bonusowa, odnawia Tricks według premii Charyzmy, **raz na turę**, bez obrażeń. Neutralna dla Rytmu.
- II (poz. 6): ty i sojusznicy w 6 m macie +1k4 do trafienia przez 2 tury.
- III (poz. 11): twój następny skill w tej turze nie liczy się jako powtórzenie dla Showmana.

**Detonator** (poz. 11; **do wdrożenia: poz. 10**): ultimate, rangi II/III na 15/19. **Teleport do celu + cios sztyletem** (decyzje autora 28.11 12:08 i 12:41).
- 0 Tricks, **raz na turę**, bez Szybkich sztuczek. **Decyzja autora 2026-12-01 (runda 3, do wdrożenia): poz. 10 (zamiast 11), koszt 1 Trick i bez akcji (ani akcji, ani bonusowej), bez zwrotu.** Raz na turę zostaje. Rangi II/III (15/19) na razie bez zmian; do rozważenia: jedna ranga od 10 z bonusami rangi III.
- **Decyzja autora 2026-12-01 (do wdrożenia):** ~~za akcję bonusową~~ (zastąpione w rundzie 3: 1 Trick bez akcji). **Decyzja autora 2026-12-01:** przy detonacji od razu zadaje wszystkie pozostałe tiki Twoich DoT-ów na celu (każdy swoim typem obrażeń, na każdej randze), potem czyści debuffy jak dotąd; ~~oraz zwraca 1 Trick za użycie~~ (zastąpione w rundzie 3: Detonator kosztuje 1 Trick, bez zwrotu). Model: 11–13 bez zmian, 15–20 ok. +30% (127–134% najlepszej topki; celowo mocne po UnlockLevelCurve).
- **Teleport do celu i od razu cios sztyletem, za jedną akcję, płynnie** (decyzje autora 2026-11-30; szarża porzucona). Technicznie (F4): szybki teleport jak Krok w mroku, zaraz po nim pchnięcie sztyletem (wzorzec teleportu: vanillowy Shadow Strike mnicha): klikasz wroga z „Gotowy do detonacji”, postać ląduje obok niego i uderza; **zostaje przy celu, bez powrotu** (D3). Po drodze nic nie blokuje (teleport). Cel ma co najmniej 2 Twoje debuffy, więc wymóg „cel z debuffami w zasięgu po lądowaniu” jest spełniony z definicji. Zasięg 24 m.
- Cios **zawsze trafia, bez rzutu i bez krytyka**.
- Wymaga co najmniej 2 twoich debuffów na celu.
- **Wymaga sztyletu w slocie melee:** bez sztyletu niedostępny. Kara −2 za melee nie dotyczy.
- Teleport **nie zużywa licznika Umbral Step**. Unieruchomienie z Aimeda I/II **blokuje Detonatora**.
- Niewidzialność ze Znikającego łucznika **zostaje** (cios to nie strzał).
- **Decyzja autora 2026-12-01 po teście BV2: Detonator kosztuje 3 Tricki** (zamiast 1), zasięg 12 m; reszta bez zmian.
- **Decyzja autora 2026-12-01 (runda 4, do wdrożenia): Detonator bez rang** (II/III na 15/19 usunięte): od poz. 10, 1 Trick, bez akcji, **raz na walkę**, **2k10 za każdy Twój debuff, bez limitu**, **bez przeskoku**, + Moc + wszystkie pozostałe tiki DoT-ów; czyści debuffy. Zastępuje „raz na turę”, kości/limit rang i przeskok III poniżej.
- Obrażenia: **bez kości broni**, 2 kości za każdy detonowany debuff: 2k6 → 2k8 → 2k10, + Moc.
- **Limit 2 → 3 → 4 = limit debuffów liczonych do obrażeń** (maks. 4/6/8 kości), tylko twoje debuffy.
- **Czyści wszystkie twoje debuffy z celu**, także ponad limit. Kolejne skille tracą więc Moc i zwrot Laceratinga: Detonator jest naturalnie ostatni w turze.
- Zasięg 24 → 30 m. Ranga III: wybuch przeskakuje na najbliższego wroga z debuffem i czyści twoje debuffy także na nim.
- Balans przez niższe obrażenia bazowe.
- **Prototyp:** cios bez ruchu (build 5); teleport z Lua w trakcie rzutu (build 6) i szarża (build 7) porzucone; build 8: teleport + cios w danych (wzorzec Shadow Strike; ok. 6 s opóźnienia w grze); F4: szybki teleport + osobny cios odpalany zaraz po nim.
- Typ obrażeń: moc (Force) (pkt 16; D2 2026-11-30). Ranga II/III (poz. 15/19) odłożona poza prototyp (D1).

**Umbral Sentinel** (poz. 7, wdrożone w BV2; **decyzja autora 2026-12-01: 2 rangi, sama numeracja, pełna zmiana ID — ranga I (poz. 7) = dawna II, ranga II (poz. 13) = dawna III, dawna I usunięta; zasada: co wchodzi pierwszy raz, wchodzi jako ranga I**): postawa włączana za darmo, bez reakcji. Koszt w Tricks schodzi przy każdym przechwyceniu.
- Gdy wróg w zasięgu wzroku atakuje sojusznika: atak anulowany, twoje debuffy z atakującego znikają.
- **Bez obrażeń, bez unieruchomienia, bez rzutu.** Nie buduje Show.
- I: raz na walkę, koszt 2, kasuje Tempo na następną turę.
- II (poz. 6): drugie użycie w walce za 4, nadal kasuje Tempo.
- III (poz. 13, własna ranga): bez limitu, nie kasuje Tempo. **Decyzja autora 2026-12-01 (do wdrożenia, nerf): koszt rośnie z każdym przechwyceniem w walce, a nie w rundzie: 2 → 3 → 6 → 10 → 15, bez powrotu do 2 do końca walki** (zastępuje regułę rundy niżej). **Koszt rośnie z każdym przechwyceniem w tej samej rundzie: 2 → 3 → 6 → 10 → 15; nowa runda od 2** (decyzja autora 2026-11-30, D1). **6. i dalsze przechwycenie w rundzie: 15** (D9). **Runda = od początku tury postaci do początku jej następnej tury** (D10). Okienko pokazuje koszt 2, blokada wyższego progu w danych, nadwyżkę pobiera Lua zaraz po przechwyceniu (D8). Po każdym przechwyceniu (także II) napis nad głową z kosztem następnego.
- **Postawa = pasywka-przełącznik jak Szybkie sztuczki** (stan widać na pasku), włączenie za 0, **wyłącza się sama po każdej walce** (decyzja autora 2026-11-30, zastępuje D2 „skill-przełącznik”). Przechwycenie domyślnie z okienkiem, gracz może przestawić na automat; **odpala od razu po zamiarze wroga** (przed jego animacją).
- **Oprawa:** przy przechwyceniu ruch zwykłego strzału z łuku w atakującego, **bez obrażeń**; ten strzał **nie liczy się jako zwykły atak** (Tempo, Showman). Strzał ma być widoczny **przed** animacją atakującego (decyzja autora 2026-11-30; G3: oprawa przed anulowaniem, do sprawdzenia).
- Chroni tylko sojuszników (nie samego Arrow Trickstera), zgodnie z pkt 8; zmiana tylko decyzją autora.

---

## 6. Pasywki

**Tempo** (poz. 1; **po pakiecie balans v2: poz. 3**): opis w pkt 3. Uczy od startu, że zwykły atak się nie opłaca.

**Moc** (poz. 1, nazwa robocza; wzorowana na Arcane Channeling): działa automatycznie, bez okienka. Dodatkowe obrażenia od mocy (Force) przeciw celowi z **twoim** debuffem:

| Poziom klasy | 1–4 | 5–8 | 9–12 | 13–20 |
|---|---|---|---|---|
| Obrażenia | 1k4 | 2k4 | 3k4 | 4k4 (maks.; **decyzja 2026-12-01: 3k4, bez 4k4**) |

- **Połowa Mocy = max(1, n/2 w dół) kości:** 1k4 / 1k4 / 1k4 / 2k4 przy pełnej 1k4 / 2k4 / 3k4 / 4k4 (dane `AT_MocHalf` zgodne od 2026-11-29, etap 2). Dotyczy: Salwa ranga I, skoki Splittinga, cele poboczne wybuchu Echa III. Salwa od rangi II, 1. cel Splittinga i cel główny Echa III: pełna Moc.
- Własna mapa poziomów z prefiksem.

**Tarcza ze sztuczek** (poz. 2): każdy wydany Trick od razu (w chwili wydania) daje tymczasowe HP = mod Dex + mod Cha.
- Sumuje się do końca walki, limit 3 × poziom klasy.
  - Limit dotyczy **sumy** tymczasowego HP nadanego przez Tarczę w walce.
  - Minimum 1 tymczasowego HP za Trick (także przy mod Dex + mod Cha ≤ 0).
  - Tarcza **dokłada się** do tymczasowego HP z innych źródeł (nie „większe wygrywa”).
  - Po walce tymczasowe HP z Tarczy znika, nie przechodzi do następnej walki.
  - Tricki wydane poza walką nie dają Tarczy.
  - Plan zapasowy (zgoda autora): statusy-progi zamiast zapisu wprost, jeśli zapis okaże się niestabilny.
- Sumowanie w Lua.
- Ryzyko: sprawdzić, czy BG3SE pozwala ustawić tymczasowe HP (pkt 16).

**Showman** (poz. 3): zawsze aktywny.
- Każdy **inny** skill użyty w twojej turze podnosi Show. „Inny” = inny niż skille **bieżącego ciągu** (decyzja autora 2026-11-29, A1); wariant tego samego skilla to powtórka.
- **Premia do trafienia z Cha:** każdy kolejny inny skill od 2. (także 5. i dalsze) dostaje +pełny mod Cha (decyzja autora 2026-11-29).
- Po 4. skillu sojusznicy w 6 m mają +1 do trafienia do twojej następnej tury.
- **Zeruje się od razu**, gdy użyjesz tego samego skilla (także innego wariantu, np. Lacerating z innym debuffem) albo zwykłego ataku. Powtórka się nie liczy: Show = 0, nowy ciąg zaczyna następny inny skill (decyzja autora 2026-11-29). Reset zeruje ciąg i czyści jego listę skilli (A1). Zeruje się też na końcu tury. Nic nie przechodzi między turami.
- Neutralne: Umbral Step i Szybka ręka.
- Akcje poza turą (Sentinel, Znikający łucznik) nie budują.
- Premia z Show zastępuje Arcane Accuracy.

**Szybkie sztuczki** (poz. 3; **decyzja autora 2026-12-01, do wdrożenia: przeniesione na poz. 4**): jedna pasywka, bez rang, przełącznik.
- Każde użycie zdejmuje z przyspieszonego skilla koszt akcji, bez akcji bonusowej.
- Dopłata w Trickach rośnie z każdym użyciem w turze: 1/2/4/8… (od poz. 16 Rozpęd: 1/1/2/4/8). Bez limitu użyć.
- Działa na wszystko oprócz Detonatora.
- W ciemności zniżka obejmuje dopłatę (pkt 3).
- Technicznie: `UnlockSpellVariant`, `ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)` + `ModifyUseCosts(Add,Tricks,<dopłata>,0)` (wzorzec Extra Attack). Przełącznik bez flagi MetaMagic (własna kategoria). Rosnąca dopłata przy koszcie widocznym w danych (decyzja 1): mechanizm do ustalenia przy budowie.

**Ace** (poz. 4): po pudle ułatwienie na następny atak w ten sam cel. Trafienie po tym pudle w cel z twoim debuffem zwraca 1 Trick. Kompensuje karę do trafienia Aimeda.

**Drabinka zwrotów** (poz. 5, przed 5 nie działa):
- Źródła: krytyk dowolnego skilla, zabójstwo (każde przypisane AT w jego turze: skill, Moc, skok Splittinga, Detonator; decyzja autora 2026-11-29), 4. skill w Showmanie. Każde raz na turę.
- 1. zwrot w turze = akcja, 2. = akcja bonusowa, 3. = Trick.
- **Tylko w twojej turze.** Poza nią nic. Powrót Echa na starcie twojej tury liczy się do drabinki tej tury (A3; powrót nie ma rzutu, więc daje tylko zabójstwo).
- Szczebel „akcja”, gdy akcja nie jest wydana, przepada (bez przeskoku na następny szczebel; A2).

**Cienisty łucznik** (poz. 7): połączone Arcane Vision i Walka w ciemności.
- Widzenie w ciemności 18 m, także magicznej.
- W lekkim lub ciężkim zasłonięciu skille kosztują 1 Trick mniej (zasady w pkt 3: od kosztu końcowego, minimum 1, bez kosztu 0, bez dopłat za skoki Splittinga).
- Technicznie z Arcane Vision: `DarkvisionRangeMin(18)`, `StatusImmunity(BLINDED_DARKNESS)`, `IgnoreSurfaceCover(SurfaceDarknessCloud)`.
- Zniżka przez `ModifyUseCosts` z warunkiem. **Test w grze 2026-11-30: ujemna dopłata (`Add,AT_Tricks,-1`) nie działa** (status jest, koszt bez zmian). Druga próba w danych (G6): koszt Aimeda ustawiany na 1 (`Replace`). Jeśli i to nie zadziała: zwrot z Lua (D4b).
- **Decyzja autora 2026-11-30 (D4):** jedna próba zniżki w danych na samym Aimedzie (ujemna dopłata, tooltip). Jeśli nie zadziała: zwrot 1 Tricka z Lua po rzucie. **Ograniczenie wariantu z Lua:** gra blokuje rzut przy pełnym koszcie (np. 1 Trick w ciemności nie wystarczy na Aimeda za 2).

**Evasion** (poz. 7; **do wdrożenia 2026-12-01: poz. 1**, zamiana z Umbral Sentinelem): jak w vanilli.

**Znikający łucznik** (poz. 9): zwykła pasywka, bez rang, **raz na walkę** (decyzja autora 2026-12-01, do wdrożenia). Reakcja + 1 Trick po otrzymaniu obrażeń: teleport 3 m i niewidzialność do następnego strzału.
- **Wyzwalacz (2026-11-30, G4):** każde obrażenia od wroga, z trafienia atakiem **i** z rzutu obronnego (np. „Walnięcie”); bez reakcji na obrażenia z trwających statusów.
- **Kolejność (decyzja autora 2026-11-30, D5): najpierw niewidzialność, potem automatyczny teleport 3 m od atakującego** (wróg nie widzi, gdzie wylądowałeś). Niewidzialność jak kopia vanilli, kończy się przy następnym strzale lub skillu. Ruch postaci: rzucanie Misty Step.

**Fabled Huntress** (poz. 12): próg krytyka -1 dla każdego ataku (F1, 2026-11-30). Z łukiem DA krytyk od 18, zamierzone.

### Poziomy 13–20: stałe pasywki (bez wyboru z puli)
- **Bez hamulca mocy** (decyzja A, 28.11 13:25): świadomie > 1,5× AT 12.
- **Przepływ** (poz. 14): Tempo +3 przy 0 Tricków, +2 przy 1+.
- **Długi pokaz** (poz. 15): twoje lekkie debuffy trwają 3 tury.
- **Rozpęd** (poz. 16): dopłaty Szybkich sztuczek 1/1/2/4/8, ale każdy przyspieszony skill (użyty przez Szybkie sztuczki) zadaje −1k8 obrażeń (**technicznie: status na strzelcu na czas przyspieszonego skilla z `CharacterWeaponDamage(-1d8)`, wzorzec vanilli Pomniejszenie, Shared `Status_BOOST.txt:4428`; kara tylko z broni, raz na trafienie, bez Mocy i tików; decyzja autora 2026-12-01**); skill za akcję bez kary (decyzja autora 2026-12-01, do wdrożenia; Wielki finał bez kary).
- **Ostatni trik** (poz. 17): przy starcie tury z 0 Tricków pierwszy skill w turze ma ułatwienie.
- **Wielki pokaz** (poz. 18): po 4. skillu w Showmanie każdy kolejny różny skill w tej turze dostaje +mod Cha do obrażeń.
- **Wielki finał** (poz. 20, capstone): raz na walkę, akcja bonusowa. Do końca tury **maks. 4 użycia Szybkich sztuczek bez dopłaty**, potem dopłaty normalnie (zamyka pętlę Splittinga; decyzja 28.11 13:25 B), a powtórka skilla nie zeruje Show. **Skille przyspieszone w Wielkim finale bez kary Rozpędu** (decyzja autora 2026-12-01).

---

## 7. Ekonomia akcji
| Poziom | Zmiana |
|---|---|
| 5 | drabinka zwrotów z pkt 6 |
| 10 | +1 akcja |
| 20 | +1 akcja |

- **Akcja bonusowa zostaje jedna.** Korzystają z niej Szybka ręka i Umbral Step. Szybkie sztuczki jej nie zużywają.
- **Raz na turę:** Aimed Shot, Detonator, Teleporting. **Po pakiecie balans v2:** Detonator raz na walkę. **Po pakiecie balans v2:** Detonator raz na walkę.
- **Krzywa Showmana:**
  - poz. 3: 2 skille stałe (akcja + Szybkie za 1), 3. skill za 2 Tricks dopłaty (drugie użycie Szybkich),
  - poz. 5: drabinka (4. skill w Showmanie jest źródłem zwrotu),
  - poz. 10: 4 skille za dopłatę 1 + 2 (2 akcje + 2 użycia Szybkich),
  - poz. 20: 4 skille za dopłatę 1 (3 akcje + 1 użycie Szybkich).

---

## 8. Obrona
- **Tarcza ze sztuczek** (poz. 2), **Evasion** (poz. 7), **Znikający łucznik** (poz. 9), **Umbral Sentinel** (poz. 1, ochrona sojuszników).

---

## 9. Biegłości
- **Rzuty obronne:** Dex + Cha.
- **Pancerz:** lekki od poz. 1, średni od poz. 2.
- **Broń:** łuki, kusze, rapier, miecz półtoraręczny, **sztylety** (pod Detonatora; wdrożenie razem z Detonatorem).
- **Umiejętności:** 4 do wyboru z: Zwinne dłonie, Skradanie, Percepcja, Oszustwo, Perswazja, Przetrwanie, Intuicja, Śledztwo. Śledztwo jest pod ukryte rzeczy na mapie.
- **Multiclass (jako druga klasa):** lekki pancerz, łuki i kusze, 1 umiejętność.
- **Featy:** poz. 4, 8, 12 (feat na 16 usunięty decyzją autora 2026-12-01, balans poz. 16).

---

## 10. Rola statystyk
- **Dex:** trafienie i obrażenia broni oraz skilli, tymczasowe HP z Tarczy.
- **Cha:**
  - ST rzutów obronnych (Piercing),
  - pula Tricks,
  - odnowa z Szybkiej ręki,
  - tymczasowe HP z Tarczy,
  - **premia do trafienia z Show**, premia do obrażeń z Wielkiego pokazu.
- **Obrażenia „od mocy”** to kości z tabeli poziomów, a nie mod Cha.

---

## 11. Progresja 1–20 (ustalona)

### Skok 1: poz. 1–5 (Akt 1), nauka spamu
Szczyt na 5: cały zestaw do spamu + drabinka.

| Poz. | Co dochodzi |
|---|---|
| 1 | szkielet: klasa, zasób Tricks (pula, odnowa), biegłości, Tempo (**do wdrożenia 2026-12-01: Tempo przeniesione na poz. 3; Umbral Sentinel → 7, Evasion z 7 na 1**) | zbudowane; Tempo w Lua (2026-11-28); kasowanie przez Sentinel I/II: hak gotowy, Sentinel do zbudowania |
| 2 | Salwa, Tarcza ze sztuczek, Umbral Step I, średni pancerz |
| 3 | Showman, Szybkie sztuczki, Szybka ręka (**do wdrożenia, 2026-12-01:** Szybkie sztuczki i Szybka ręka → poz. 4; na 3 Tempo ranga I: +3 / +2) |
| 4 | feat, Echo Arrow, Ace (+ Szybkie sztuczki i Szybka ręka od pakietu balans v2) |
| **5** | drabinka zwrotów, Splitting Shot, Aimed Shot, pula 4, Moc 2k4 |

### Skok 2: poz. 6–12 (Akt 2–3), cień i pełna moc
Szczyt na 10–11.

| Poz. | Co dochodzi |
|---|---|
| 6 | ranga II (Lacerating, Salwa, Echo, Aimed, Umbral Step, Szybka ręka, Sentinel) |
| 7 | Cienisty łucznik, Umbral Sentinel I (Evasion na poz. 1; wdrożone BV2, numeracja rang 2026-12-01) |
| 8 | feat, Piercing Shot (ranga II) |
| 9 | Znikający łucznik, Teleporting Shot, pula 6, Moc 3k4 |
| **10** | ~~+1 akcja~~ (usunięta, balans v2) → **Tempo ranga II: +3 m ruchu, bez dodatkowego Tricka; Detonator** (do wdrożenia) |
| **11** | ranga III (bez Sentinela), Detonator (**do wdrożenia: Detonator → poz. 10**) |
| 12 | feat, Fabled Huntress — **rdzeń kompletny** |

### Skok 3: poz. 13–20, mocne pasywki i capstone
Szczyt na 20.

| Poz. | Co dochodzi |
|---|---|
| 13 | Sentinel II (dawna III; 2 rangi od 2026-12-01), ~~Moc 4k4~~ (Moc maks. 3k4, decyzja 2026-12-01) |
| 14 | Przepływ |
| 15 | ~~Detonator II~~ (usunięty 2026-12-01), Długi pokaz |
| 16 | Rozpęd (feat usunięty 2026-12-01) |
| 17 | pula 8, Ostatni trik |
| 18 | Wielki pokaz |
| 19 | ~~Detonator III~~ (usunięty 2026-12-01) — **poziom pusty (decyzja autora 2026-12-01)** |
| **20** | ~~+1 akcja~~ (usunięta, balans v2), Wielki finał |

**Dopasowanie do historii:**
- Akt 1: uczysz się trików; Umbral Step (poz. 2).
- Akt 2 (Ziemie Przeklęte Cieniem): Cienisty łucznik.
- Akt 3 (miasto): ~~druga akcja~~ (usunięta 2026-12-01), Piercing, Detonator (od 10). Teleporting pod pionowe mapy.

---

## 12. Wygląd
- **Motyw i paleta:** fiolet (cień) i złoto (scena, pokaz).
- **Ikony:**
  - kopie ikon z DA pod nowymi nazwami, z własnym atlasem ikon,
  - braki uzupełniamy ikonami z vanilli,
  - ewentualna zmiana kolorystyki pod paletę.
- **Efekty (VFX) i dźwięk:**
  - Bazą są efekty z vanilli, podpięte po UUID (bez kopiowania).
  - Efekt wynika z typu obrażeń skilla, więc wybieramy go po ustaleniu typów.
  - Efekty DA (`_DRC`, 34 z 47 to własne, przerobione z vanilli) kopiujemy wybiórczo pod nasze skille, z nowym UUID. Są ciemne, więc pasują do „cienia”.
  - **Paleta fiolet + złoto przez przemalowanie** (wzorzec Mind Weavera: Guiding Bolt w wersji fioletowej i cyjanowej). Kopia efektu z vanilli, zmiana kolorów, nowe UUID. Edycja w edytorze efektów narzędzia modderskiego Larian albo przez LSLib.
  - Wzorce spójnego stylu: Duskblade (wszystko własne, seria Arcane_*_Glow), Nightbringer (jeden „nocny” motyw).
  - Kopie efektów ważą najwięcej (Mind Weaver ma 176 MB), więc kopiujemy tylko to, czego używamy.
- **W prototypie:** tylko efekty i ikony z vanilli albo DA po UUID, bez przemalowań.
- **Ikony z vanilli do czasu własnych PNG** (decyzja autora 2026-11-30, D7).
- **Kolejność oprawy:** ruchy postaci → ikony → efekty i kolory.
  - **Wyjątek (decyzja autora 2026-11-30, pakiet 3, build 5b):** efekty DA dla Kroku w mroku i Strzału teleportującego weszły przed P3-A, przed ikonami. Krok w mroku: efekty Shadow Stepa DA to w całości vanilla (GustavX, `Sorcerer_Shadow_*`), podpięte po UUID bez kopiowania. Strzał teleportujący: 4 `MultiEffectInfo` i 4 zasoby efektów DA (0,58 MB, bez tekstur i modeli) skopiowane z nowymi UUID i prefiksem `AT_`, reszta zależności to vanilla. `check_mod` pilnuje, że żaden UUID efektu nie wskazuje zasobu spoza naszego paku i vanilli (brak DA w load orderze nie zostawia pustego odwołania).
- **Animacje:** tylko z vanilli (strzały z łuku, Volley itp.).
- **Statusy debuffów:** grafika z vanilli.

---

## 13. Otwarte tematy
- Obrażenia bazowe wszystkich skilli, zwłaszcza Detonatora bez debuffów.
- Typ obrażeń każdego skilla (w tym Detonatora).
- Wartości debuffów po playteście.
- Kary broni (kusza −1, melee −2, sztylet 0) i kaganiec −1 na poz. 1–4: po playteście.
- Rewizja balansu v5 (klasa za mocna): przeprowadzona w zestawieniu 27–28.11, decyzje w v6; weryfikacja po playteście.
- Sumowanie premii do trafienia: Show, Szybka ręka II, ułatwienie z Ace. Sprawdzić przy liczbach.
- ~~Tempo w pierwszej turze walki (czy daje +1).~~ Rozstrzygnięte w v4: daje +1.
- Nazwa pasywki „Moc”.
- Synergia z DA (już bez statusów z vanilli) i dublowanie skilli z zestawem DA.
- Multiclass: balans dipów, w tym dip Sentinela na poz. 1 (drugi plan).
- Podklasy: odłożone. Pomysły w poczekalni: Contagion, kierunek „skaler”.
- **Balans (pakiet 3, S11):** niewidzialność Znikającego łucznika nie znika od obrażeń (reakcja odpala przy trafieniu, przed obrażeniami), trwa do Twojego strzału lub skilla: mocniejsza od vanilli. Ocena po playteście.


---

## 14. Odrzucone (żeby nie wracało)
- **2026-11-30:** Glyph of Ominous Hex (usunięty po teście w grze); Detonator jako szarża (Rush) i teleport z Lua w trakcie rzutu (zastąpione szybkim teleportem + ciosem); wybór wariantu debuffu w Przebijającym strzale (zastąpiony losowym).
- **Z Death Archera:** Umbral Shot, Twilight Scare, Greater Darkness, Ominous Shroud, Minor Illusion, Speak with Dead, Disguise, skille miecza poza Glyphem (Bitter Cold, Umbral Smite, Shadowfowl Barrage, Riposte, Double Attack), przełączniki pochwy i postawy.
- **Ze Spelleye (Duskblade):** Spell Power, Arcane Volley, Arcane Impairment, **Arcane Ammunition** (wycięta w całości), **Arcane Accuracy** (zastąpiona premią z Show).
- **Z propozycji Claude'a:** Overdraw (zastąpiony przez Szybką rękę), Switcheroo, strzał za bonusową akcję na poz. 5 (zastąpiony drabinką zwrotów), rangi rozłożone względem zdobycia skilla (zostają pakiety 6/11).
- **Z puli podklas i obrony:** Decoy Shot, Odsłonięty cel, Pass the Trick, Dodge, efekt obronny na Show III.
- **Sesja 2026-11-27:** Trick Shot (Podstępny strzał, w każdej formie: okienko i przełącznik), pary debuffów Laceratinga, Krytyk Salwy (obniżony próg krytyka AoE), przełącznik obrony, Odpowiedź ogniem, przeskok Echa na najbliższego wroga, odblokowanie Glypha przez X wydanych Tricków, opcja Detonatora „debuffy nie schodzą”, unieruchomienie z Sentinela, unieruchomienie jako ciężki debuff (zostaje samo przewrócenie), przeginki ze wspólnej puli (zastąpione stałymi pasywkami 14–18), rangi II/III Szybkich sztuczek.
- **Inne:** Quick Draw, podwójne ręczne kusze, losowanie „1 z 3” przy AoE (zastąpione drabinką), przełącznik Arcane Ammunition, ignorowanie odporności fizycznych, Show przenoszone między turami, Show z Dex, featy 4/6/10/15/20 i 4/8/10/15/20.
- **Wcześniejsze kierunki:** przerabianie Duskblade'a na Spellarrow/Deadeye.

---

## 15. Ściąga techniczna

### Death Archer (`DaRCher_5cb691ff-7296-7dab-f77e-52a87387a1c5.pak`)
Wszystko w `Public/DaRCher_.../Stats/Generated/Data/`. Mod przedmiotów, bez progresji.
- **Aimed Shot:** `Projectile_DRC_Aimed` (using `Projectile_DRC_MH_Atk`).
- **Multi-Shot** (baza pod Salwę): `Projectile_DRC_Multi`.
- **Piercing Shot:** `Zone_DRC_Pierce` (using `Zone_Mag_WeaponAction_GiantBlade`); Range 20.
- **Umbral Sentinel:** `Shout_DRC_Overwatch` → `DRC_OVERWATCHING` → `Interrupt_DRC_Overwatch` (`Counterspell()`) → `Target_DRC_Overwatch_Atk` + `DRC_UMBRA_ENTANGLED`. U nas bez obrażeń, bez unieruchomienia i bez rzutu; anuluje atak i czyści twoje debuffy z atakującego.
- **Splitting Shot:** `Projectile_DRC_Ricochet` + `Projectile_DRC_Ricochet_Splode` (`SpawnExtraProjectiles`). Od v4 łańcuch prowadzi Lua (pkt 5), wzorzec DA tylko referencyjnie.
- **Teleporting Shot:** `Teleportation_DRC_Door`.
- **Glyph:** `Target_DRC_Glyph` (Summon `afc07a5e-2fbc-4bde-9c17-03a7d8753c31`), `DRC_GLYPH_AURA`, `DRC_HEXED`, `DRC_HEX_TICK`, `DRC_GLYPH_DAMAGED`.
- **Umbral Step:** `Target_DRC_ShadowStep` (TargetRadius 22; u nas zasięg wg rang, pkt 5).
- **Lacerating:** `DRC_Bleed` (rzut na Con DC 15) do przebudowy; u nas rzut k20 z ułatwieniem w Lua (pkt 4).
- **Fabled Huntress:** `DRC_Adapt`.
- **Wzorzec ponownego użycia:** `Target_DRC_Darkness_Recast` + `DRC_DARKNESS_RECAST` (`UnlockSpell`, `RemoveEvents=OnTurn`).
- **Ikony:** własne DDS w `Mods/DaRCher_.../GUI/Assets/Tooltips/Icons/` (DRC_Aimed, DRC_Multi, DRC_Pierce, DRC_Door, DRC_Glyph, DRC_Mark…).
- **Efekty:** 34 z 47 odwołań w statach to własne MultiEffectInfo DA (`Public/DaRCher_.../MultiEffectInfos/<UUID>.lsf`, banki `.lsfx` z dopiskiem `_DRC` w `Assets/Effects/Effects_Banks/`), 13 to vanilla. Własne to przeróbki vanilli (Fang of the Fire Snake, Umbra Entangle Shadow Hounda, Deathbringer Orin, Cazador, Drider Sanctuary). Bez Death Archera w load orderze odwołania do jego efektów nie zadziałają, więc trzeba je skopiować z nowym UUID albo podmienić na vanillę.

### Duskblade (`Duskblade_0b9fe8cc-f707-9980-cd34-dad38c6640d3.pak`)
- **Arcane Channeling (Ranged) → szablon pasywki „Moc”:**
  - `Interrupt_ArcaneChannelingRanged`: `InterruptContext OnCastHit`, `Container YesNoDecision`, **bez kosztu i bez reakcji**, `DealDamage(LevelMapValue(ArcaneChanneling),Force,Magical,...)`.
  - „Moc”: automatyczny bonus z warunkiem „cel ma twój debuff”, bez okienka.
- **Mapa poziomów:** `Levelmaps/LevelMapValues.lsx`, Name `ArcaneChanneling`, UUID `88fee3a9-914f-4cab-8a4a-f7fd7e39624d`, PreferredClassUUID `8a402684-6af3-42a1-9a3e-c677550e8894` (Duskblade). **Kolizja nazwy, robimy własną** z prefiksem i UUID naszej klasy.
- **Arcane Vision:** `DarkvisionRangeMin(18)`, `ActiveCharacterLight(233033a1-...)`, `StatusImmunity(BLINDED_DARKNESS)`, `IgnoreSurfaceCover(SurfaceDarknessCloud)` → do Cienistego łucznika.
- **Wzorzec poziomów statusu I…IX:** `ArcaneStrike_I..IX` / `ARCANE_STRIKE_I..IX`.
- **Wzorzec progów statystyki:** `ArcaneChannelingMediumDefence` (warunki `Intelligence == X`).
- **Progresja:** featy 4/8/12/16/19, podklasy 3/7/10/14/18, poziomy 13–20 zdefiniowane w samym modzie.
- **Ostrzeżenie:** generyczne nazwy bez prefiksu (`QuickCast`, `CombatCasting`, `SpellPower`, `SPELL_POWER`, `ArcaneAccuracy`, `ArcaneVision`, `ArcaneAmmunition`, `ImprovedWeaponCritical`, mapa `ArcaneChanneling`…). Kopia bez zmiany nazwy nadpisze je i zepsuje obecną postać.

### Wnioski z modów referencyjnych (Mind Weaver, Nightbringer, Blood Mage, 2× Dark Knight, UnlockLevelCurve)
- **Rangi skilli:**
  - Pasywka daje skill przez `UnlockSpell(X)`.
  - Awans = wiersz progresji z `PassivesRemoved` (stara ranga) + `PassivesAdded` (nowa).
  - Mind Weaver awansuje na 5/10, Dark Knight na 5/11.
- **Zasób:** `ActionResourceDefinitions.lsx` (Name, `ReplenishType`: Rest / ShortRest / Turn, `ShowOnActionResourcePanel`). Pula rośnie przez `ActionResource(X,1,0)` w progresji.
- **Częściowa odnowa:** `RestoreResource(X, 50%, 0)` w pasywce `StatsFunctorContext OnShortRest` (Mind Weaver).
- **Zamiana kosztu i dopłata:** `UnlockSpellVariant(<warunek>, ModifyUseCosts(Replace,BonusActionPoint,1,0,ActionPoint), ModifyUseCosts(Add,<zasób>,1,0), ModifyIconGlow())` (Mind Weaver).
- **Wybór z listy:**
  - `SelectPassives(<UUID listy>,1,<nazwa>)`.
  - Nightbringer (klasa bez podklas) wypełnia tak poziomy 8/14/17/20.
  - Mind Weaver, Blood Mage i Dark Knight robią to co 2–3 poziomy.
- **13–20:** Dark Knight (27ae…) ma progresję tylko do 12. UnlockLevelCurve dopisuje 13–20 tylko klasom z vanilli.
- **Featy w modach:** Nightbringer 4/6/8/12/16/20, Dark Knight (30419…) 4/8/11. Feat na dowolnym poziomie działa (`AllowImprovement`).

### Ustalenia z budowy (v4)
- **Nadawanie skilli:** przez `AddSpells(<SpellList>)` w `Selectors` progresji (widoczne na ekranie awansu); pasywki rang `AT_<Skill>_I/II/III` jako znaczniki i nośniki boostów. Przy zmianie nadawania respec u Withersa obowiązkowy.
- **Limit długości:** wartość `data` maks. ok. 4000 znaków (dłuższe zawieszały wczytywanie na 80–90%). Stats tylko ASCII.
- **Podział Data / Lua:** logika Showmana, drabinki i rang w Lua. W danych zostają spelle, statusy, LevelMapy, listy i koszty (klasyfikacja: `docs/raport_zamkniecia_2b.md` pkt 1c). Opisy mechanizmów poniżej to wzorce danych z v3.

### Mechanizmy do zbudowania
- **Drabinka zwrotów:**
  - Flagi statusów na turę (akcja zwrócona, bonusowa akcja zwrócona, flaga każdego źródła).
  - Warunki sprawdzane w **odwrotnej kolejności** (Trick → bonusowa akcja → akcja), żeby status nałożony w tym samym łańcuchu nie odpalił dwóch szczebli.
  - Przywracanie przez `RestoreResource`.
  - Złożoność 3/5.
- **„Wydano Tricka”:** jeden wzorzec w każdym płatnym skillu; słucha go tylko Tarcza (sumowanie tymczasowego HP w Lua).
- **Lacerating, logika A:** warunek „cel ma już twój debuff” sprawdzany przed `ApplyStatus`.
- **Rzut k20 lekkich debuffów:** w Lua, wspólna funkcja, k20 z ułatwieniem, sukces od 7; każde nowe nałożenie (Lacerating, Salwa: rzut na cel na zestaw, Splitting: rzut na skok) i wzmocnienie I → II; bez rzutu: Echo, Piercing (rzut na Siłę).
- **Showman:** status licznika na turę + flagi użytych skilli. Zerowanie po powtórce lub zwykłym ataku (warunek na `Projectile_MainHandAttack` / `Target_MainHandAttack`).
- **Tempo:** wykrywanie zwykłego ataku tym samym warunkiem co w Showmanie; kasowanie przez Sentinel I/II.
- **Debuffy „twoje”:** `HasStatus('X', context.Target, context.Source)`.
- **Typ obrażeń skilla:** `DealDamage(MainRangedWeapon, <typ>)`.

### Narzędzia
- **Rozpakowanie .pak w środowisku Claude'a (Linux, Python, `pip install lz4 zstandard`):**
  - LSPK v18. Nagłówek: `LSPK` + `<IQI` (wersja, offset listy plików, rozmiar).
  - Pod offsetem: `<II` (liczba plików, rozmiar skompresowany), potem lista skompresowana LZ4 block. Wpis ma 272 B: nazwa 256 B + `<IHBBII` (offset low, offset high, part, flagi, rozmiar na dysku, rozmiar po rozpakowaniu).
  - Flagi & 0x0F: 0 = brak, 1 = zlib, 2 = LZ4 block, 3 = zstd.
  - Pliki .lsx i .txt są tekstowe. `.lsf` i `.loca` są binarne, do odczytu przez LSLib.
- **Pakowanie i konwersja** (.loca z .xml, .lsf): LSLib / Divine (Windows) albo własny packer LSPK w Pythonie (do napisania w razie potrzeby).
- Moda instalujemy przez wbudowany manager modów (folder `%LocalAppData%\Larian Studios\Baldur's Gate 3\Mods`).

### Do dostarczenia w nowym czacie
- Ten dokument (v6).
- `.pak` Death Archera i Duskblade'a (pliki nie przechodzą między czatami).
- Opcjonalnie paki referencyjne: Mind Weaver (wzorce zasobu, `ModifyUseCosts`, rang), Nightbringer (klasa bez podklas), UnlockLevelCurve.
- `modsettings.lsx` (kolejność ładowania).

---

## 16. Prototyp do playtestu (poz. 13)

### Cel
Klasa działa na obecnym save'ie, postać przechodzi na nią respecem u Withersa i gra na **poz. 13**. Liczby są robocze, oprawa z vanilli. Sprawdzamy, czy spam „czuje się” dobrze, a nie czy jest zbalansowany.

### Zakres
- **Progresja 1–13 w całości** (pkt 11), łącznie z Umbral Sentinel I na 1 i Sentinel III na 13.
- **Poziomy 14–20 jako puste wpisy progresji**, żeby nic się nie sypało przy dalszym awansie. Pasywki 14–18 i capstone (Wielki finał) pomijamy.
- **Wiersz multiclass na poz. 1** w wersji minimalnej (biegłości z pkt 9). Bez testów multiclassu.
- **Pliki moda:** `meta.lsx`, ClassDescriptions, Progressions (+ ProgressionDescriptions), ActionResourceDefinitions (Tricks), Lists (umiejętności, pasywki, ekwipunek startowy), Levelmaps (Moc), Stats (Passive, Status, Spell_*), lokalizacja, Lua w `ScriptExtender/`.
- **Ikony:** nazwy ikon z vanilli albo DA. Kopie ikon DA dopiero, gdy prototyp działa.

### Wartości robocze (do zmiany po playteście)
- **Typy obrażeń:** typ broni (kłute) we wszystkich skillach, Moc = moc (Force), Detonator = moc (Force).
- **Obrażenia skilli:** kość broni + mod Dex. Wyjątki wg pkt 5: Aimed (2× Dex + kości celowania), Salwa i Piercing (sama kość broni), Splitting (−2), Detonator (bez kości broni), Teleporting (bez obrażeń). Salwa I i skoki Splittinga w połowie Mocy; 1. cel Splittinga i Salwa od rangi II pełna Moc.
- **Tempo:** +2 po turze zakończonej z 0 Tricków, +1 z 1 lub więcej; w pierwszej turze walki +1; kasowane przez zwykły atak i Sentinel I/II.
- **Znikający łucznik:** 1 Trick.
- **Lekkie debuffy:** k20 z ułatwieniem, sukces od 7.
- **Reszta liczb** według dokumentu (Detonator 2k6 → 2k8 → 2k10, Moc do 4k4 itd.).

### Kolejność budowy (warstwami, każda testowalna w grze)
1. **Szkielet:** klasa widoczna u Withersa, zasób Tricks na pasku, pula z poziomu i modów, odnowa (krótki 50%, długi całość), biegłości, Tempo.
2. **Rdzeń spamu:** Lacerating, Salwa, Echo, Splitting, Aimed, Szybka ręka, Szybkie sztuczki, Tarcza, Moc, Ace.
3. **Kombo:** Showman, drabinka zwrotów, rangi II/III, +1 akcja. Logika Showmana, drabinki i rang w Lua. W danych zostają spelle, statusy, LevelMapy, listy i koszty (klasyfikacja: `docs/raport_zamkniecia_2b.md` pkt 1c).
4. **Reszta do 13:** Umbral Step, Cienisty łucznik, Evasion, Piercing, Znikający łucznik, Teleporting, Detonator, Fabled Huntress, Sentinel (I–III).

### Ryzyka techniczne do sprawdzenia w grze
- Wykrywanie zwykłego ataku (Tempo, zerowanie Show).
- Liczniki Showmana i drabinki w jednym łańcuchu zdarzeń.
- `ModifyUseCosts` z ujemną dopłatą (Cienisty łucznik).
- Rosnąca dopłata Szybkich sztuczek (1/2/4/8) przy koszcie widocznym w danych.
- Częściowa odnowa 50% na krótkim odpoczynku.
- `Counterspell()` z Sentinela na atakach bronią.
- Przerywanie łańcucha Splittinga po pudle.
- `DealDamage(MainRangedWeapon, <typ>)` z własnym typem.
- Skille DA bez moda DA (efekty): Glyph usunięty, efekty Door i Pierce skopiowane z nowym UUID.
- Respec u Withersa na poz. 13: czy przyznaje wszystkie poziomy i wybory po kolei.
- Tarcza: czy BG3SE pozwala ustawić tymczasowe HP (sumowanie z limitem 3 × poziom w Lua).

### Lista playtestu
- Ile Tricks mam na start walki i po 3 turach? Czy starcza na 2–3 pełne tury, a potem floor (Tempo, Splitting bez skoków, Detonator) daje grywalną turę?
- Czy zwykły atak w ogóle kusi?
- Ile skilli rzucam średnio na turę? Czy Show II/III wpada regularnie?
- Czy któryś skill nigdy nie jest używany?
- Czy tury nie trwają za długo (np. długie łańcuchy Splittinga)? Czy dopłaty Szybkich (1/2/4) nie drenują Tricków za szybko?
- Czy Sentinel I (raz na walkę, utrata Tempo) jest wart użycia?
- Czy Detonator jest „momentem”, czy formalnością?
