# Plan: usprawnienia offline (2026-12-10)

**Stan (2026-12-10): U1, U2, U3 wdrożone** (opis użycia w `CLAUDE.md`, Workflow pkt 3). Fuzz `--n 400 --seed 1` jest bramką `build.ps1`; `balance_v6.py` i `balance_model.py` usunięte (różnice v6↔v7 w `docs/BALANS_v7.md`). Otwarte: w v7 zwrot Pokazu sztuczek pojawia się w tabeli krok później (kosmetyka).

Cel: więcej sprawdzeń bez gry (kierunek autora 2026-12-10). Wszystkie trzy punkty budują na silniku scenariuszy (`tools/offline/scen.lua`, `tools/offline/run_scenarios.py`). Kolejność: U1 → U2 → U3 (od najmniejszego do największego). Każdy punkt kończy się osobnym commitem po decyzji autora.

## U1. Wzorcowe tabele scenariuszy (diff po zmianie balansu)

**Po co:** po każdej zmianie w `tools/balans.json` albo w mechanice widać od razu, które tury zmieniły Triki, koszty, zwroty i obrażenia, i o ile.

**Kroki**
1. `run_scenarios.py --save` zapisuje tabele wszystkich scenariuszy do `tools/offline/scenariusze/wzorce.json` (w repo, żeby różnica była widoczna w diffie commita).
2. `run_scenarios.py --baseline` porównuje bieżące tabele ze wzorcem komórka po komórce. Zmienione komórki są oznaczone `stara → nowa`, a na końcu jest podsumowanie: ile scenariuszy, wierszy i kolumn się zmieniło.
3. Nowy albo usunięty scenariusz lub krok to osobny wpis, nie błąd.
4. W `CLAUDE.md` (workflow) i `tools/BALANS_README.md`: po zmianie liczb uruchomić `--baseline`, a różnice opisać w commicie. Zmianę zamierzoną zatwierdza się przez `--save`.

**Gotowe, gdy:**
- zmiana `COST_VOLLEY` o 1 pokazuje różnicę tylko w krokach z Deszczem sztuczek i w ich skutkach;
- bez zmian wynik to „0 różnic”.

**Ryzyko:** wzorce trzeba zapisywać świadomie. Reguła: `--save` tylko razem ze zmianą, która go uzasadnia.

## U2. Losowe tury z niezmiennikami

**Po co:** wyłapać przypadki brzegowe, których nikt nie wpisze ręcznie (kolejność zdarzeń, powtórki, puste pule, finał, zabójstwa w tej samej rundzie).

**Kroki**
1. `tools/offline/fuzz.lua` tworzy losowe sekwencje kroków na silniku scenariuszy.
   - Losowany jest poziom 1–20 i wybory poziomów (np. Tempo albo Rytm).
   - Kroki: skill z puli postaci, z Szybkimi sztuczkami albo bez, zwykły atak, zabójstwo, Wielki finał, koniec tury.
   - Ziarno jest stałe i zapisane w wyniku (`math.randomseed`; `Ext.Math.Random` w atrapie korzysta z `math.random`).
2. Silnik: koszt większy niż pula = krok pominięty (jak w grze: zdolność niedostępna), a nie błąd.
3. Niezmienniki sprawdzane po każdym kroku:
   - 0 ≤ Triki ≤ maksimum;
   - Rytm ≤ liczba różnych skilli w turze;
   - dopłata Szybkich sztuczek nie maleje w turze, a po końcu tury wraca do `QUICK_COSTS[1]`;
   - po końcu tury pola stanu tury są startowe;
   - zwrot Prestiżu najwyżej raz na rundę, bis najwyżej raz na finał;
   - podsumowanie tury: wydane i odzyskane = suma z tabeli;
   - w logach brak wpisów „E”, a atrapa nie zgłasza nieznanych `Osi.*`.
4. Po FAIL: zmniejszanie sekwencji (usuwanie kroków, dopóki FAIL zostaje) i zapis najkrótszej wersji jako `tools/offline/scenariusze/regresja_<data>_<ziarno>.lua`. Błąd zostaje potem stałym scenariuszem.
5. Uruchamianie: `run_scenarios.py --fuzz N [--seed S]`.

**Gotowe, gdy:**
- 10 000 sekwencji zajmuje poniżej 2 minut;
- wynik to 0 FAIL albo każdy FAIL ma plik regresji i wpis w `docs/zasady/01_ODRZUCONE_I_OTWARTE.md`.

**Decyzja autora:** czy krótki przebieg (np. 300 sekwencji) ma być w `build.ps1` jako bramka.

## U3. Model balansu z prawdziwego kodu (zamiast `balance_v6`)

**Po co:** `tools/balance_v6.py` to osobny model w Pythonie, który rozjeżdża się z kodem (raport: `docs/archiwum/balans/BALANS_v6.md`, oznaczony jako nieaktualny). Nowy model liczy na tej samej Lua i tych samych danych co gra.

**Kroki**
1. Tryb wartości oczekiwanej w silniku:
   - szansa trafienia z KP i premii do ataku (założenia jak `docs/BAZY_PORÓWNAWCZE.md`: KP 13/14/15/16, Zr/Cha wg poziomu);
   - krytyki;
   - rzuty k20 debuffów przez losowanie ze stałym ziarnem i średnią z N przebiegów (Monte Carlo, jak `balance_v6`).
2. Polityka gracza: przeszukiwanie wiązką (beam search) najlepszej tury w ramach akcji, akcji dodatkowej, puli Trików i dopłat Szybkich sztuczek, na 4 rundy.
   - Warianty: 1 cel, 3 cele, boss (KP +3, rzut obronny +3).
   - Osobno dla każdego wyboru poziomów.
3. Raport `docs/BALANS_v7.md`: obrażenia na rundę na poziomach 1–20 w porównaniu z bazami z `tools/vanilla_top_model.py` (4 topki vanilli i Nightbringer). Liczby wyłącznie z `tools/balans.json` i danych.
4. Zgodność: na poziomach 5 i 9 porównać z `balance_v6` i wyjaśnić każdą różnicę powyżej 10%.
5. Potem usunąć `tools/balance_v6.py`, `tools/balance_model.py` i odnośniki do nich (zrobione 2026-12-10).

**Zależność:** obrażenia broni i ciosu Prestiżu potwierdzone w grze (`docs/STAN_PROJEKTU.md`, „Do zrobienia” pkt 1). Bez tego model liczy dobrze kod, ale nie wiadomo, czy kod robi w grze to, co w danych.

**Gotowe, gdy:**
- raport v7 powstaje jednym poleceniem;
- zmiana liczby w `balans.json` zmienia raport bez edycji modelu;
- stare modele są usunięte.

**Ryzyko:** polityka gracza ma największy wpływ na wynik. Wiązka ma być deterministyczna, a jej założenia trzeba opisać w raporcie.
