# Arrow Trickster

**Sztukmistrz łuku** to nieczarująca klasa do *Baldur's Gate 3*, rozwijana na poziomach 1–20. Jej styl gry opiera się na używaniu zdolności łuczniczych, zarządzaniu zasobem **Triki** (`AT_Tricks`) i układaniu różnych zdolności w ciągi. Efekty nakładane na wrogów wspierają tę pętlę, ale nie zastępują jej jako głównego filaru klasy.

## Klasa w skrócie

- Bez podklas i bez czarowania; używa szkieletu oraz tożsamości dialogowej łotrzyka.
- Kość wytrzymałości k8; główne cechy: Zręczność i Charyzma.
- Rzuty obronne: Zręczność i Charyzma.
- Biegłości: lekki pancerz, broń prosta, łuki, kusze i sztylety.
- Poziomy 13–20 wymagają moda **UnlockLevelCurve**.
- **BG3 Script Extender** jest wymagany (minimum v33); mod nie ma wariantu bez BG3SE.

## Zdolności

### Aktywne

- **Rozdanie** — wybiera jeden z efektów: Krwawienie, Zatrucie, Rozżarzenie, Korozję, Porażenie albo Zgubę. Porażenie kosztuje więcej Tricków i daje trafionemu celowi rzut obronny na upuszczenie broni (bez broni: utrudnienie ataków). Rzut na nałożenie efektu ma ułatwienie.
- **Deszcz sztuczek** — strzela w wybrany obszar. Każdy cel może otrzymać do trzech strzał; dodatkowe strzały mają osobne rzuty na trafienie. Wariant Porażenie jest droższy, a kilka jego strzał w ten sam cel daje jeden rzut obronny.
- **Mignięcie** — teleportuje na wolne miejsce w zasięgu wzroku. Pierwsze użycie w turze kosztuje akcję dodatkową, następne Triki.
- **Seria** — strzela do celu, a trafienie może odbijać strzałę do kolejnych wrogów, maksymalnie do pięciu celów.
- **Szybkie sztuczki** — przełącznik pozwalający używać wybranych zdolności bez wydawania akcji; zamiast tego płaci się rosnącą liczbę Tricków w danej turze.
- **Ukłon** — raz na walkę przygotowuje następną zdolność, aby nie zużyła akcji ani Tricków. Nie obejmuje Prestiżu ani Gwoździa programu.
- **Gwóźdź programu** — mocny strzał raz na turę, za Triki i część ruchu. Mistrzostwo trików zwiększa jego obrażenia; kosztuje 3 m bieżącego ruchu, ale nie unieruchamia ani nie spowalnia strzelca.
- **Przetasowanie** — akcja dodatkowa odnawiająca Triki. Kolejne rangi wspierają testy ataku i zachowanie Rytmu.
- **Przebicie** — strzała atakująca wrogów w linii; nieudany rzut obronny na Siłę może powalić cel.
- **Prestiż** — raz na turę (zwrot Tricków za zabójstwo raz na rundę) teleportuje za plecy celu z co najmniej 3 różnymi efektami klasy (liczą się pięć rodzin obrażeń okresowych: Krwawienie, Zatrucie, Rozżarzenie, Korozja, Porażenie; Zguba i Okaleczenie się nie liczą) i wykonuje cios sztyletem. Rozlicza obrażenia za efekty, Atut i pozostałe tiki własnych efektów okresowych, a następnie usuwa efekty klasy z celu (Okaleczenie zostaje). Wymaga sztyletu w głównej ręce.
- **Wyparowanie** — reakcja raz na walkę po otrzymaniu obrażeń: niewidzialność i teleport od atakującego.
- **Wielki finał** — raz na walkę przygotowuje serię Szybkich sztuczek: pierwsze trzy użycia nie mają dopłaty w Trickach, kolejne są coraz droższe. Po ostatnim darmowym użyciu następuje darmowy Prestiż we wroga z największą liczbą efektów.

### Cechy i pasywki

- **Triki** — pula rośnie wraz z poziomami klasy i progami sumy modyfikatorów Zręczności oraz Charyzmy. Krótki odpoczynek odnawia połowę puli, długi całość. Trafiony zwykły atak bronią może raz na rundę zwrócić Trick.
- **Atut** zwiększa obrażenia przeciw celowi z własnym efektem klasy; **As w rękawie** zapewnia ułatwienie kolejnego ataku po chybieniu zdolnością i może zwrócić Trick po trafieniu oznaczonego celu.
- **Odskok** — udany rzut obronny na Zręczność przeciw efektowi, który normalnie zadaje połowę obrażeń, neguje je całkowicie.
- **Mistrz ceremonii** — wydawanie Tricków w walce daje tymczasowe punkty wytrzymałości, do limitu zależnego od poziomu klasy.
- **Styl występu: Tempo / Rytm** — wybór na poziomie 3; na poziomie 9 można zdobyć drugą opcję. Tempo odnawia Triki zależnie od ich stanu na koniec poprzedniej tury. Rytm nagradza używanie różnych zdolności w tej samej turze.
- **Numer sceniczny: Oklaski / Bis** — wybory na poziomach 3 i 9; w każdym wyborze dostępna jest jedna jeszcze niewybrana cecha. Dają odpowiednio zwrot Tricka za kwalifikujące się zabójstwo oraz aktywne Podniesienie kurtyny (tymczasowe PW) albo wydłużenie własnych efektów; Bis odblokowuje Ukłon.
- **Mistrzostwo trików I/II/III** — poziomy 5, 7 i 11; ulepsza Gwóźdź programu i Przetasowanie. To jedyne rangi zdolności.
- **Szybkie dłonie** — poziom 6; pasywka vanilli (`FastHands`) dająca drugą akcję dodatkową na turę.
- **Zgaszone światło** — widzenie w ciemności i obniżenie kosztu zdolności w zasłonięciu, do minimum 1 Tricka.
- **Owacja na stojąco** — kwalifikujące się krytyki, zabójstwa i ciąg Rytmu mogą zwracać akcje, akcję dodatkową lub Trick.
- **Odwrócenie uwagi** — postawa przechwytująca do dwóch ataków wymierzonych w sojuszników. Kolejne przechwycenia kosztują więcej Tricków.
- **Sokole oko** — ataki klasy trafiają krytycznie przy wyniku 19 lub 20.
- **Podwinięte rękawy** — po zakończeniu poprzedniej własnej tury z 0 Tricków pierwsza zdolność następnej tury otrzymuje ułatwienie.
- **Wielki pokaz** — wzmacnia kolejne różne zdolności po zbudowaniu Rytmu.

Atuty są dostępne na poziomach 4, 8, 12 i 16. Poziom 19 nie dodaje obecnie nowej cechy.

## Triki i sekwencje

Przyrost puli bazowej wynosi 3 Triki na poziomach klasy 1, 4, 8, 12 i 16. Dodatkowe Triki zapewniają progi sumy modyfikatorów Zręczności i Charyzmy. Trafiony zwykły atak bronią odnawia 1 Trick raz na rundę; Tempo, Oklaski, Przetasowanie i wybrane zdarzenia Owacji zapewniają dalsze zwroty.

Szybkie sztuczki kosztują kolejno 1, 2, 4 i 8 Tricków w turze (następne użycia pozostają przy koszcie 8). Zgaszone światło obniża końcowy koszt o 1 w lekkim lub ciężkim zasłonięciu, do minimum 1. Wielki finał daje 3 użycia bez dopłaty, a następne kosztują 1, 4, 8 i dalej 8 Tricków.

## Efekty i obrażenia

Własne rodziny efektów to Krwawienie, Zatrucie, Rozżarzenie, Korozja i Porażenie (stopnie I–V), Zguba (stopnie I–II) oraz Okaleczenie (jeden stopień: ruch zmniejszony do połowy, nakładane przez Gwóźdź programu i nieudany rzut celu przy Przebiciu). Rozdanie używa dwóch k20 i wybiera wyższy wynik; dodatkowe nałożenia z innych zdolności wykonują własne rzuty. Szczegóły działania efektów i formuł obrażeń opisuje [koncept klasy](./Arrow_Trickster_koncept_v6.md).

Główne strzały używają typu i obrażeń głównej broni dystansowej; dodatkowe strzały Deszczu sztuczek i odbicia Serii mają osobne formuły. Ich końcowa weryfikacja w grze pozostaje otwarta — nie należy traktować modelu balansu v6 jako przeliczenia wszystkich aktualnych formuł.

## Budowanie i testowanie

Edytowalne źródła statów znajdują się w `tools/stats_src/`, a [rejestr](./tools/at_registry.json) jest źródłem list zdolności, pasywek, statusów i czarów. `tools/gen_registry.py` generuje dane pochodne; plików oznaczonych jako generowane nie należy edytować ręcznie. `tools/check_mod.py` sprawdza spójność i jest bramką buildu.

```powershell
python -I tools/gen_registry.py
python -I tools/check_mod.py
python -P tools/offline/run_tests.py static
powershell -File .\build.ps1
```

Wydanie buduj parametrem `-Release <wersja>`. Build wydaniowy pomija testy i most diagnostyczny BG3SE.

## Dokumentacja

- [Folder dla agenta](./docs/agent/README.md) — przejęcie pracy przez nowego agenta: wprowadzenie, bieżący plan ze statusami, słownik nazw (kod ↔ gra PL ↔ EN), szablon przekazania.
- [Stan projektu](./docs/STAN_PROJEKTU.md) — aktualny etap, otwarte testy i build.
- [Koncept klasy](./Arrow_Trickster_koncept_v6.md) — mechaniki, techniczne szczegóły i mapa nazw.
- [Progresja v6](./docs/projekt_progresji.md) — tabela poziomów 1–20.
- [Zmiana balansu](./tools/BALANS_README.md) — wszystkie liczby w `tools/balans.json`.
- [Decyzje](./decyzje_i_zmiany.md) — wyciąg obowiązujących decyzji (pełna historia w archiwum).
- [Plan usprawnień offline](./docs/PLAN_USPRAWNIEN_OFFLINE.md) — wzorcowe tabele scenariuszy, losowe tury z niezmiennikami, model balansu z kodu.
- [Archiwum dokumentacji](./docs/archiwum/README.md) — dawne plany, audyty, testy, wydania i szkice.
- `Mods/` — dane moda, lokalizacja EN/PL i Lua dla BG3SE.
- `Public/` — dane gry, w tym wygenerowane statystyki.
