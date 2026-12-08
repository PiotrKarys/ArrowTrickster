# Arrow Trickster — koncept aktualny (progresja v6)

Stan opisany na podstawie kodu i danych repozytorium: 2026-12-07. Ten dokument przedstawia bieżący zamysł klasy i jego implementację. Historia wariantów oraz decyzji autora znajduje się w [`decyzje_i_zmiany.md`](./decyzje_i_zmiany.md); obowiązujący układ poziomów opisuje [`docs/projekt_progresji.md`](./docs/projekt_progresji.md), a bieżące zadania i stan weryfikacji — [`docs/STAN_PROJEKTU.md`](./docs/STAN_PROJEKTU.md).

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

- Pula otrzymuje przyrost `TRICKS_PER_LEVEL = 3` na poziomach klasy 1, 4, 8, 12 i 16. Multiclass otrzymuje taki sam przyrost na poziomie 1.
- Pasywka `AT_TricksPool` dodaje po 1 Tricku za każde 4 punkty sumy modyfikatorów Zręczności i Charyzmy: progi 4/8/12/16/20.
- Krótki odpoczynek przywraca 50% maksymalnej puli; długi odpoczynek przywraca całość.
- Trafiony zwykły atak bronią zwraca 1 Trick raz na rundę walki. Wykonanie zwykłego ataku w swojej turze blokuje najbliższy zwrot z Tempa. Atak okazyjny poza własną turą może zwrócić Trick, ale nie blokuje następnego zwrotu z Tempa.

### Tempo i Rytm

Na poziomie 3 wybiera się Tempo albo Showmana; na poziomie 9 można wziąć drugą opcję.

- **Tempo:** na początku pierwszej tury walki daje 1 Trick. W kolejnych turach zwraca 3 Tricki, jeśli poprzednia tura zakończyła się z 0, albo 2 Tricki, jeśli została co najmniej 1. Zwykły atak wykonany we własnej turze blokuje ten zwrot.
- **Rytm (Showman):** kolejne różne zdolności użyte w turze budują ciąg. Od drugiej różnej zdolności kolejne ataki otrzymują premię do trafienia równą modyfikatorowi Charyzmy. Powtórzenie zdolności lub zwykły atak resetuje ciąg; Rytm nie przechodzi między turami.
- Czwarta różna zdolność wzmacnia ataki pobliskich sojuszników do początku następnej tury postaci. Pasywka Wielki pokaz na poziomie 18 dodaje premię do obrażeń z Charyzmy od piątej różnej zdolności ciągu.

### Szybkie sztuczki

Od poziomu 4 przełącznik pozwala używać zdolności kosztujących akcję bez wydawania akcji. Koszt w Trickach rośnie w danej turze: 1, 2, 4, 8 i dalej 8. Pasywka Cienisty łucznik obniża końcowy koszt o 1 w lekkim lub ciężkim zasłonięciu, do minimum 1. Zdolności nieobjęte listą Szybkich sztuczek, w tym Prestiż, nie są przyspieszane.

Wielki finał na poziomie 20 jest akcją dodatkową raz na walkę. Do końca tury pierwsze trzy użycia Szybkich sztuczek nie mają dopłaty; kolejne kosztują 1, 4, 8 i następnie 8 Tricków. W trakcie finału powtórzenie zdolności nie resetuje Rytmu.

## 3. Zdolności aktywne

Poziomy podano według bieżącej progresji i źródeł. Gwóźdź programu oraz Przetasowanie odblokowuje Mistrzostwo trików.

| Zdolność | Poziom | Działanie i koszt |
|---|---:|---|
| **Rozdanie** | 1 | Akcja, 1 Trick. Wybiera jeden z czterech wariantów: Krwawienie, Zatrucie, Rozżarzenie albo Zgubę. Rzut na nałożenie efektu to dwa k20, zachowywany jest wyższy wynik; próg sukcesu 7. |
| **Deszcz sztuczek** | 2 | Akcja, 2 Tricki. Wskazuje obszar i zestaw dwóch efektów. Każdy cel otrzymuje pierwszą strzałę oraz losowo jedną lub dwie dodatkowe; dodatkowe strzały mają osobne rzuty na trafienie. |
| **Mignięcie** | 2 | Pierwsze użycie w turze kosztuje akcję dodatkową. Następne użycia w tej turze kosztują 2 Tricki, a w cieniu 1. Licznik zeruje się co turę. |
| **Ukłon** | 3, przez Bis | Akcja dodatkowa, raz na walkę. Następna zdolność może nie zużyć akcji ani Tricków. Prestiż jest wyłączony z tego efektu. |
| **Seria** | 4 | Akcja i 1 Trick za strzał początkowy. Trafienia mogą uruchamiać łańcuch do pięciu celów. Dopłaty za kolejne trafione cele wynoszą 1/2/2/0 Tricków; pudło kończy łańcuch. Przeniesienie efektu z pierwszego celu na odbicie wymaga udanego rzutu k20 od 10. |
| **Gwóźdź programu** | 5, ulepszenia na 7 i 11 | Akcja, 2 Tricki i 3 m ruchu; raz na turę. Zadaje obrażenia główną bronią dystansową z premią zależną od rangi. Ranga I i II unieruchamiają strzelca po użyciu; ranga III zamiast tego ogranicza ruch. |
| **Przetasowanie** | 5, ulepszenia na 7 i 11 | Akcja dodatkowa, raz na turę; odnawia co najmniej 1 Trick, zależnie od modyfikatora Charyzmy. Ranga II wzmacnia testy ataku pobliskich sojuszników; ranga III sprawia, że następna zdolność w tej turze nie jest traktowana jako powtórzenie w Rytmie. |
| **Przebicie** | 8 | Akcja, 2 Tricki. Atakuje wrogów w linii i zadaje obrażenia bronią dystansową. Rzut obronny na Siłę chroni przed efektami; przy niepowodzeniu cel zostaje powalony i może otrzymać losowy lekki efekt po osobnym rzucie k20 od 10. |
| **Prestiż** | 10 | Raz na walkę, 3 Tricki, bez kosztu akcji. Wymaga co najmniej trzech różnych efektów z rodzin Krwawienia, Zatrucia, Rozżarzenia i Zguby oraz sztyletu w głównej ręce. Lua teleportuje postać do celu i uruchamia cios. Zadaje obrażenia za liczone efekty, Moc i pozostałe tiki własnych obrażeń okresowych, po czym usuwa własne efekty z celu. Zabicie ciosem zwraca 3 Tricki. |

## 4. Cechy pasywne i wybory

- **Atut sztukmistrza (poziom 1):**
  - **Moc** dodaje obrażenia od mocy, gdy cel ma już własny efekt klasy. Wartość rośnie z poziomem klasy: 1k4 na poziomach 1–4, 2k4 na 5–8 i 3k4 od 9. Przy niektórych trafieniach łańcuchowych używana jest połowa Mocy.
  - **As w rękawie** oznacza cel po chybieniu zdolnością. Następny atak w ten cel ma ułatwienie; trafienie celu z własnym efektem może zwrócić 1 Trick.
- **Odskok (poziom 1):** działa jak cecha łotrzyka; udany rzut obronny na Zręczność przeciw efektowi, który normalnie zadaje połowę obrażeń, neguje je całkowicie.
- **Tarcza ze sztuczek (poziom 3):** każdy wydany w walce Trick daje tymczasowe PW równe co najmniej 1 i zasadniczo modyfikatorom Zręczności plus Charyzmy; limit to 3 × poziom klasy.
- **Wybór sceniczny B (poziomy 3, 9 i 13):** na każdym poziomie wybierana jest jedna jeszcze niewybrana cecha z listy:
  - **Kurtyna:** na początku walki daje Tarczę jak za 2 wydane Tricki; limit Tarczy rośnie do 4 × poziom klasy.
  - **Oklaski:** zabójstwo celu z własnym efektem zwraca 1 Trick raz na rundę.
  - **Bis:** udane nałożenie własnego efektu zwiększa jego czas do 2 tur zamiast 1; odblokowuje Ukłon.
- **Mistrzostwo trików I/II/III (poziomy 5/7/11):** widoczne pasywki, które kolejno zastępują poprzedni stopień i odblokowują/ulepszają Gwóźdź programu oraz Przetasowanie. To jedyne rangi zdolności.
- **Cienisty łucznik (poziom 7):** widzenie w ciemności oraz zniżka kosztu zdolności w zasłonięciu.
- **Owacja na stojąco (poziom 8):** zwroty akcji, akcji dodatkowej lub Tricka z kwalifikujących się zdarzeń, takich jak krytyk, zabójstwo i czwarta różna zdolność; każdy szczebel i źródło ma ograniczenia na turę.
- **Strażnik mroku (poziom 10):** przełączana postawa ochrony sojuszników. Może przechwycić dwa ataki w walce: pierwsze przechwycenie kosztuje 2 Tricki, drugie 4; nie zadaje obrażeń i usuwa własne efekty z atakującego. Nie chroni samego łucznika.
- **Sokole oko (poziom 12):** ataki klasy trafiają krytycznie przy wyniku 19 lub 20.
- **Znikający łucznik (poziom 14):** raz na walkę reakcja kosztująca reakcję i 1 Trick po otrzymaniu obrażeń od wroga; nakłada niewidzialność i teleportuje postać od atakującego.
- **Ostatni trik (poziom 17):** jeśli poprzednia własna tura skończyła się z 0 Tricków, pierwszy skill w następnej turze otrzymuje ułatwienie.
- **Wielki pokaz (poziom 18):** po czwartej różnej zdolności w Rytmie dodaje premię do obrażeń równą modyfikatorowi Charyzmy do następnych różnych zdolności w tym ciągu.

Atuty są dostępne na poziomach 4, 8, 12 i 16. Poziom 19 nie dodaje obecnie nowej cechy.

## 5. Efekty i formuły obrażeń

- Własne rodziny efektów: Krwawienie, Zatrucie i Rozżarzenie mają stopnie I–V; Zguba ma stopnie I–II. Ponowne nakładanie rozwija tzw. kubek efektu — czas i stopień zależą od wcześniejszych nałożeń. Bis zwiększa czas pojedynczego nałożenia.
- Rozdanie wykonuje rzut 2×k20 z ułatwieniem, próg 7. Dodatkowe nałożenia z Deszczu sztuczek, Serii i Przebicia używają k20 bez ułatwienia, próg 10.
- Rozdanie, Gwóźdź programu, pierwszy cel Serii, Przebicie i pierwsza strzała Deszczu sztuczek używają obrażeń oraz typu obrażeń głównej broni dystansowej. Gwóźdź nie dodaje Zręczności drugi raz.
- Dodatkowe strzały Deszczu sztuczek i odbicia Serii mają osobne stałe formuły obrażeń. Prestiż rozlicza osobno cios sztyletem, Moc i pozostałe tiki efektów okresowych.
- Formuły są skonfigurowane w `tools/balans.json`. Zachowanie formuł broni w statusowych strzałach i odbiciach wymaga końcowej weryfikacji w grze; model balansu v6 nie obejmuje jeszcze wszystkich zmian z 6 grudnia.

## 6. Implementacja i źródła danych

- **Data + BG3SE (Lua)**: dane definiują klasę, koszty, blokady, progresję, UI, efekty i lokalizację; Lua realizuje logikę warunkową, stan i rozliczenia mechanik. BG3SE jest wymagany, bez fallbacku.
- `tools/at_registry.json` jest rejestrem spelli, pasywek, statusów, list i flag.
- Edytowalne źródła statów są w `tools/stats_src/`. `tools/gen_registry.py` generuje z nich staty pochodne w `Public/` oraz część danych Lua. Pliki oznaczone jako generowane nie są ręcznym źródłem zmian.
- Mechaniki Lua są w `Mods/ArrowTrickster_…/ScriptExtender/Lua/Mechanics/`; pliki źródłowe statów znajdują się w `tools/stats_src/`; lokalizacja EN/PL — w `Mods/ArrowTrickster_…/Localization/`.
- `tools/check_mod.py` waliduje spójność projektu i jest bramką buildu. Testy offline uruchamia się przez `tools/offline/run_tests.py`; testy w grze istnieją, ale wyniki dla najnowszego stanu kodu nie są jeszcze potwierdzone.
- Wymagania: BG3 Script Extender co najmniej v33 oraz UnlockLevelCurve dla poziomów 13–20.

## 7. Stan weryfikacji (2026-12-07)

Kod i dane obejmują klasę 1–20, progresję v6, obecne zdolności i zmiany formuł obrażeń. Ostatni zapis `BuildInfo.lua` wskazuje build developerski z 2026-12-06; najnowszy pak wydaniowy v2.1 jest starszy. Nie ma potwierdzenia świeżego buildu ani testu w grze obejmującego wszystkie zmiany z 6–7 grudnia. Testy offline i testy BG3SE są częścią projektu, ale ich istnienie nie oznacza, że najnowszy kod został już przetestowany w grze.
