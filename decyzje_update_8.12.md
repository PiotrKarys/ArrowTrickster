Arrow Trickster: decyzje projektowe i plan rozwoju

#

1. Tożsamość klasy i kierunek rozwoju Kierunek zatwierdzony Klasa ma być
   Tricksterem, czyli wszechstronną postacią dysponującą narzędziami do
   rozwiązywania różnych problemów w walce.

Jej tożsamość nie opiera się na jednej dominującej mechanice. Ma mieć asa w
rękawie na różne sytuacje:

- zadawanie obrażeń,
- nakładanie i rozwijanie debuffów,
- kontrolowanie przeciwników,
- wspieranie sojuszników,
- ratowanie postaci z niebezpiecznych sytuacji,
- manipulowanie pozycją przeciwników i sojuszników,
- zapewnianie sobie przeżywalności. Obecna forma Aktualnie klasa korzysta z
  łuku. Jest to rozwiązanie tymczasowe, wynikające z ograniczeń technicznych i
  złożoności implementacji nowych tekstur oraz animacji. Docelowa forma:
  karciarz Etap przyszły Docelowo klasa otrzyma unikalną broń, która:
- zamieni podstawowe ataki strzeleckie na rzucanie kartami,
- będzie miała krótszy zasięg niż łuk,
- będzie wizualnie i mechanicznie związana z motywem karciarza. Realizacja
  wymaga nauki Blendera i przygotowania odpowiednich modeli, tekstur oraz
  animacji.

Nie wdrażać tego na obecnym etapie. Nie należy też projektować obecnych mechanik
tak, jakby klasa miała na zawsze pozostać łucznikiem.

#

2. Teleportujący strzał Decyzja o przywróceniu zatwierdzona Umiejętność ma
   wrócić do klasy. Funkcje
1. Teleport sojusznika

- Bez rzutu obronnego.
- Możliwość przeniesienia sojusznika w wybrane bezpieczne miejsce.

2. Teleport przeciwnika

- Przeciwnik wykonuje rzut obronny.
- Teleport wyłącznie na bezpieczny grunt.
- Brak możliwości zrzucenia przeciwnika w przepaść lub zabicia go poprzez wybór
  niebezpiecznej pozycji.

3. Ożywienie i teleport

- Umiejętność może wskrzesić sojusznika.
- Po wskrzeszeniu postać zostaje teleportowana w bezpieczne miejsce.
  Ograniczenia
- Bazowo raz na walkę.
- Możliwość rozwoju wraz z poziomami klasy.
- Do rozważenia zwiększenie liczby teleportowanych celów na wyższych poziomach.
  Do sprawdzenia przez agenta
- Techniczna możliwość wyboru bezpiecznego punktu teleportacji.
- Zachowanie przy przeszkodach, powierzchniach niebezpiecznych i braku
  prawidłowego miejsca docelowego.
- Możliwość połączenia wskrzeszenia i teleportacji w jednym efekcie.
- Skalowanie liczby celów bez tworzenia exploita.

#

3. Quick Tricks: zmiana pasywki Kierunek zatwierdzony Obecna koncepcja
   przełącznika Quick Tricks ma zostać zmieniona. Nowa mechanika

- Quick Tricks jest stale aktywną pasywką.
- Nie trzeba jej ręcznie włączać.
- Nie zużywa osobnej akcji na aktywację.
- Kolejne użycia mechaniki zwiększają koszt Trików.
- Koszt rośnie wraz z kolejnymi użyciami. Akceptowany kompromis Włączenie
  mechaniki może pozbawić postać możliwości wykonania ataku podstawowego na
  końcu rotacji.

Użytkownik akceptuje ten kompromis, ponieważ akcja i tak jest wykorzystywana
podczas używania umiejętności. Do ustalenia

- Czy koszt resetuje się na początku tury, czy po określonym czasie?
- Czy koszt rośnie dla wszystkich umiejętności korzystających z Quick Tricks,
  czy tylko dla wybranych?
- Czy istnieje maksymalny koszt?
- Jak mechanika współpracuje z Gwoździem programu i jego kolejnymi strzałami?
  Rekomendacja: reset kosztu na początku tury, z wyraźnie określonym limitem.
  Nie należy dopuścić do sytuacji, w której koszt narasta przez całą walkę.

#

4. System debuffów Zestaw zaakceptowany Klasa będzie korzystać z następujących
   rodzin efektów: Debuff Efekt Krwawienie Obrażenia DoT Trucizna Obrażenia DoT
   i osłabienie ataków Podpalenie Obrażenia DoT Korozja Obrażenia Acid DoT i
   obniżenie KP Porażenie Obrażenia Lightning DoT i dodatkowy efekt kontroli
   Zguba Kara do rzutów obronnych Okaleczenie Zmniejszenie szybkości ruchu

Szczegółowe efekty Krwawienie

- Zadaje obrażenia w czasie.

Trucizna

- Zadaje obrażenia w czasie.
- Zachowuje osłabienie ataków. Podpalenie

- Zadaje obrażenia w czasie.

Korozja

- Zadaje obrażenia Acid.
- Obniża KP przeciwnika.
- Proponowana redukcja: -1 KP.
- Redukcja KP nie powinna kumulować się bez ograniczeń.
- Ponowne nałożenie powinno przede wszystkim przedłużać czas trwania. Porażenie
- Zadaje obrażenia Lightning DoT.
- Proponowany dodatkowy efekt: blokada reakcji przeciwnika.
- Efekt kontroli nie powinien kumulować się bez ograniczeń.
- Wymaga testów na bossach i przeciwnikach odpornych na kontrolę. Zguba
- Kara do rzutów obronnych.
- Do rozważenia usunięcie kary do ataków, ponieważ częściowo dubluje efekt
  Trucizny. Okaleczenie
- Zmniejsza szybkość ruchu.
- Proponowana wartość: 50%.
- Czas trwania: 1 tura.
- Nie unieruchamia całkowicie przeciwnika.

#

5. Rozłożenie debuffów na umiejętnościach Rozdanie

- Trzy obecne DoT-y pozostają.
- Dodajemy Korozję. Salwa
- Zachowuje obecne trzy miksy debuffów.
- Nie zmieniamy obecnej koncepcji rozdzielania efektów. Gwoźdź programu Nowa
  mechanika do zaprojektowania Każdy kolejny strzał ma nakładać inny debuff.

Przykładowy schemat: Strzał Debuff Obrażenia Koszt Trików 1 Debuff 1 Najwyższe
Bazowy 2 Debuff 2 Niższe Bazowy +1 3 Debuff 3 Najniższe Bazowy +2

Ważne:

- Obrażenia maleją z każdym kolejnym strzałem.
- Koszt rośnie o 1 Trik na kolejny strzał.
- Każdy strzał nakłada inny debuff.
- Unieruchomienie własnej postaci pozostaje. Nie ustalono jeszcze dokładnych
  mnożników obrażeń ani kosztu bazowego. Przebicie
- Otrzymuje Porażenie. Seria
- Otrzymuje Porażenie.

#

6. DoT i odporności Ignorowanie odporności na obrażenia Kierunek zaakceptowany
   do projektu Po prawidłowym nałożeniu DoT jego tick ma ignorować zwykłą
   odporność przeciwnika na dany typ obrażeń.

Trzeba jednak rozróżnić trzy mechanizmy: Mechanizm Znaczenie Resistance Redukuje
obrażenia, zwykle o 50% Damage Immunity Całkowicie blokuje obrażenia danego typu
Condition Immunity Uniemożliwia nałożenie danego statusu

Saving Throw jest osobnym mechanizmem. Przeciwnik może zdać rzut i uniknąć
debuffa.

Nie należy automatycznie omijać:

- rzutów obronnych,
- immunitetu na status,
- pełnej immunizacji na obrażenia. Zwrot Trików przy pełnej immunizacji Decyzja
  zatwierdzona Zwrot Trików następuje wyłącznie wtedy, gdy próba nałożenia
  konkretnego debuffa została zablokowana przez pełną immunizację przeciwnika na
  ten status. Sytuacja Zwrot Trików Pełna immunizacja na status Tak Nieudany
  saving throw Nie Pudło / brak trafienia Nie Zwykła odporność na obrażenia Nie
  Pełna odporność na typ obrażeń Nie Status został prawidłowo nałożony Nie

Przykład:

Przeciwnik ma immunitet na Poisoned. Trickster trafia go i próbuje nałożyć
Truciznę. Gra blokuje aplikację przez immunitet. Trickster odzyskuje koszt
Trików przeznaczony na tę próbę. Wymagania implementacyjne Agent nie może po
prostu sprawdzać, czy przeciwnik ma status po ataku.

Brak statusu może wynikać z:

- udanego rzutu obronnego,
- pełnej immunizacji,
- nieudanego trafienia,
- innych warunków aplikacji. Trzeba rozpoznać rzeczywistą przyczynę.

Jeśli API lub zdarzenia BG3 nie udostępniają przyczyny odrzucenia, należy
sprawdzić możliwość własnej kontroli immunitetu przed aplikacją statusu.

Implementacja wymaga weryfikacji technicznej. Sama reguła projektowa jest
zatwierdzona.

#

7. Prestiż i detonacja DoT Zasada liczenia zatwierdzona Do detonacji liczą się
   wyłącznie debuffy, które rzeczywiście zadają obrażenia w czasie.

Nie wszystkie debuffy mają być traktowane jednakowo. Rodziny liczące się do
detonacji

- Krwawienie.
- Trucizna.
- Podpalenie.
- Korozja.
- Porażenie, jeśli ostateczna implementacja zawiera obrażenia DoT. Efekty
  niewliczane
- Zguba.
- Okaleczenie. Zguba i Korozja mają być zużywane lub aktywowane jednorazowo
  podczas mechaniki detonacji, ale nie powinny zwiększać liczby rodzin DoT ani
  obrażeń detonacji.

Okaleczenie nie uczestniczy w detonacji. Wymóg aktywacji

- 3 różne rodziny DoT spośród 5 dostępnych. Obrażenia W poprzedniej analizie
  mechanika bazowała na 2k10 Force za każdy liczony debuff.

Proponowany model:

- liczymy wyłącznie rodziny DoT,
- maksymalnie 5 rodzin,
- nie doliczamy utility debuffów. Poziomy Prestiżu Prestiż ma zostać
  przeniesiony do systemu pasywek i posiadać dwa poziomy:
- poziom 1 od poziomu klasy 8,
- poziom 2 od poziomu klasy 12. Drugi poziom ma rozprowadzać DoT-y na obszar 6
  metrów. Do weryfikacji Trzeba sprawdzić:
- czy obszar 6 m dotyczy detonacji, nakładania debuffów czy obu,
- czy rozprowadzenie dotyczy wszystkich rodzin DoT,
- czy rozprowadzone efekty zachowują aktualny poziom i czas trwania,
- czy bossowie i przeciwnicy odporni na statusy są prawidłowo obsługiwani.

#

8. Progi pasywek Progi zatwierdzone Nowe progi rozwoju: Poziom klasy
   Odblokowanie 5 Pasywka 8 Pasywka, Prestiż poziom 1 12 Pasywka, Prestiż poziom
   2

Agent musi sprawdzić aktualne Progressions i listy pasywek, żeby nie pozostawić
starych progów ani nie stworzyć konfliktów z istniejącymi zdolnościami.

#

9. Tarcza i przeżywalność Kierunek zaakceptowany, szczegóły otwarte Obecny
   system zapewniania tymczasowego HP jest zbyt mocny.

W analizowanej wersji:

- wydawanie Trików generuje tymczasowe HP,
- Kurtyna dodatkowo zwiększa limit tarczy,
- możliwe jest łączenie tego z innymi źródłami tymczasowego HP. To może
  prowadzić do nadmiernej przeżywalności klasy. Proponowane zmiany

1. Ograniczyć lub usunąć automatyczne generowanie tarczy za wydawanie Trików.
2. Zastąpić pasywkę tarczy aktywną umiejętnością.
3. Umiejętność daje jednorazowo tymczasowe HP.
4. Rozważyć połączenie jej z Kurtyną lub inną pasywką, aby nie mnożyć liczby
   pasywek. HP klasy Do rozważenia:

- 6 HP na poziom,
- 7 HP na poziom. Nie została jeszcze podjęta ostateczna decyzja. Parametry
  testowe Użytkownik posiada amulet ustawiający Kondycję na 23.

Testy przeżywalności należy wykonywać przy:

- 150 HP postaci,
- amulecie ustawiającym Kondycję na 23,
- aktualnym ekwipunku i źródłach tymczasowego HP. Nie wolno oceniać
  przeżywalności wyłącznie na podstawie standardowej postaci bez tego amuletu.
  Dotychczasowy punkt odniesienia W poprzedniej analizie proponowano:
- usunięcie generowania tarczy za każdy wydany Trik,
- zachowanie jednorazowej tarczy Kurtyny,
- ograniczenie jej do 2 × poziom klasy. To pozostaje propozycją, a nie
  ostateczną decyzją.

#

10. Wstępne szacunki wpływu na obrażenia Wartości poniżej są szacunkami
    planistycznymi, nie wynikami symulacji. Zmiana Szacowany wpływ Dwie
    dodatkowe rodziny DoT +5–15% typowo Dwa dodatkowe DoT przy pełnym
    przygotowaniu +10–20% Korozja i -1 KP +2–5% obrażeń całej tury Gwoźdź, trzy
    strzały +25–40% burst całej tury Gwoźdź, średnia z kilku tur +8–15% Cały
    pakiet przy przygotowanym burst +30–45% Cały pakiet, średnie obrażenia w
    kilku turach +15–25%

Ważne ograniczenia

- Nowe DoT-y wymagają czasu na rozwinięcie.
- W krótkich walkach ich wpływ będzie mniejszy.
- Koszt Trików może ograniczać kolejne użycia.
- Prestiż może istotnie zwiększać obrażenia przygotowanej tury.
- Porażenie może zwiększyć kontrolę, ale niekoniecznie DPS bezpośrednio. Każdą
  zmianę trzeba ostatecznie ocenić na podstawie modelu obrażeń i testów w grze.

#

11. Plan wdrożenia dla agenta AI Poniższa kolejność ogranicza ryzyko, że jedna
    zmiana zepsuje kilka innych mechanik. Etap 1: Audyt aktualnej architektury
    Agent powinien najpierw:

- pobrać aktualne repozytorium,
- porównać zmiany od wcześniejszego audytu,
- ustalić aktualne identyfikatory statusów i umiejętności,
- prześledzić przepływ Trików,
- prześledzić nakładanie debuffów,
- sprawdzić system pasywek i poziomów,
- prześledzić mechanikę Prestiżu,
- prześledzić mechanikę tarczy. Nie wprowadzać zmian przed przygotowaniem
  raportu zależności. Etap 2: Debuffy Obszary do sprawdzenia:
- tools/stats_src/Status_BOOST.txt
- tools/stats_src/Spell_Projectile.txt
- aktualne pliki statusów i czarów w Stats
- mechanika nakładania debuffów w Mechanics Zadania:

1. Dodać Korozję.
2. Dodać Porażenie.
3. Dodać Okaleczenie.
4. Zachować istniejące trzy DoT-y.
5. Ustalić poziomy i czas trwania.
6. Sprawdzić odporności i immunitety. Etap 3: Gwoźdź programu Sprawdzić:

- aktualną definicję AT_Aimed,
- SpellProperties,
- koszt Trików,
- ograniczenia użycia,
- self-root,
- powiązania z Quick Tricks. Wdrożyć:
- maksymalnie trzy kolejne strzały,
- różne debuffy na każdym strzale,
- malejące obrażenia,
- koszt rosnący o 1 Trik,
- zachowanie unieruchomienia. Mnożniki obrażeń i koszt bazowy pozostają do
  ustalenia. Etap 4: Prestiż Sprawdzić:
- Mechanics/Detonator.lua,
- mapowanie rodzin DoT,
- R.myDebuffs,
- warunki aktywacji,
- sposób liczenia obrażeń. Zmienić:
- liczenie tylko rzeczywistych rodzin DoT,
- warunek trzech różnych rodzin spośród pięciu,
- wyłączenie Zguby i Okaleczenia z liczenia,
- osobne zużywanie Zguby i Korozji,
- dwa poziomy Prestiżu,
- rozwój od poziomów 8 i 12. Etap 5: Quick Tricks Przeanalizować:
- obecny przełącznik,
- koszty akcji,
- system Trików,
- miejsca, w których Quick Tricks modyfikuje użycie umiejętności. Wdrożyć stale
  aktywną pasywkę z narastającym kosztem kolejnych użyć. Etap 6: Teleportujący
  strzał Odtworzyć:
- teleport sojusznika,
- teleport przeciwnika z rzutem obronnym,
- kontrolę bezpiecznego miejsca,
- brak możliwości zrzucenia w przepaść,
- wskrzeszenie i teleport. Osobno przetestować scenariusze bez dostępnego
  bezpiecznego miejsca. Etap 7: Tarcza i przeżywalność Sprawdzić:
- Mechanics/Shield.lua,
- AT_ShieldOfTricks,
- AT_Curtain,
- wszystkie wywołania generowania tymczasowego HP. Następnie:
- usunąć nadmierne generowanie tarczy,
- przygotować aktywną umiejętność defensywną,
- przetestować HP 150 i Kondycję 23,
- porównać wariant 6 i 7 HP na poziom. Etap 8: Testy balansu Testować osobno:
- pojedynczy cel,
- kilku przeciwników,
- przeciwnika z odpornością na obrażenia,
- przeciwnika z immunitetem na status,
- przeciwnika z wysokimi rzutami obronnymi,
- bossa,
- walkę krótką,
- walkę długą. Mierzyć:
- obrażenia jednej tury,
- obrażenia średnie w 3–4 turach,
- zużycie Trików,
- skuteczność debuffów,
- liczbę aktywacji Prestiżu,
- efektywne HP.

#

12. Przyszły etap: broń karciarza Nie wdrażać w aktualnym pakiecie zmian.

Po opanowaniu Blendera:

1. Przygotować model talii kart.
2. Przygotować model broni zgodny z systemem ekwipunku BG3.
3. Zmienić podstawowy atak na rzut kartą.
4. Zmniejszyć zasięg ataku.
5. Przygotować animację rzutu.
6. Dodać efekty wizualne.
7. Zweryfikować kompatybilność z istniejącymi umiejętnościami. To powinien być
   osobny projekt techniczny, ponieważ wymaga pracy nad modelem, animacjami i
   zachowaniem broni.

8. Zasady pracy agenta AI
9. Nie zmieniać mechanik bez przedstawienia wpływu na inne systemy.
10. Nie usuwać istniejących zdolności bez wskazania zależności.
11. Nie zakładać, że brak statusu oznacza immunitet.
12. Nie traktować odporności na obrażenia jako immunitetu na status.
13. Nie dodawać nowych debuffów do Prestiżu automatycznie.
14. Nie wprowadzać kilku dużych zmian naraz bez testów pośrednich.
15. Nie zmieniać docelowej tożsamości klasy na zwykłego łucznika.
16. Każda zmiana balansu powinna mieć szacowany wpływ na obrażenia jednej tury i
    kilka tur.
17. Szacunki należy odróżniać od wyników testów.
18. Najpierw raport zależności, potem plan zmian, następnie implementacja.

19. Otwarte decyzje do rozstrzygnięcia Temat Status Dokładne obrażenia trzech
    strzałów Gwoździa Do ustalenia Bazowy koszt Trików Gwoździa Do ustalenia
    Reset narastającego kosztu Quick Tricks Do ustalenia Dodatkowy efekt
    Porażenia Do testów Redukcja KP przez Korozję Propozycja -1 Prestiż poziom
    2: dokładne działanie AoE 6 m Do ustalenia HP klasy: 6 czy 7 na poziom Do
    ustalenia Wartość tymczasowego HP z aktywnej tarczy Do ustalenia Skalowanie
    teleportu z poziomami Do ustalenia Techniczny sposób wykrywania condition
    immunity Do audytu Techniczna realizacja broni karciarza Przyszły etap

Najważniejsza zasada: nie próbujemy zrobić z Trickstera postaci, która ma
najwyższe obrażenia w każdej sytuacji. Projektujemy klasę, która potrafi zmienić
sposób działania zależnie od przeciwnika i sytuacji. Jej siłą jest zestaw
narzędzi, a nie jedna sztuczka.

To jest obecna specyfikacja koncepcyjna. Nie zawiera potwierdzonych ścieżek
wszystkich plików aktualnego repozytorium, ponieważ nie wykonano w tej rozmowie
ponownego audytu kodu. Ścieżki wymienione wyżej pochodzą z wcześniejszej analizy
i wymagają sprawdzenia względem bieżącej wersji.
