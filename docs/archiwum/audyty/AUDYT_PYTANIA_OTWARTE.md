# Audyt: pytania otwarte do autora (stan 2026-12-03)

Źródła: `docs/AUDYT_DO_ZROBIENIA.md` sekcja 2 (A1–A15), `decyzje_i_zmiany.md` (wpisy 2026-12-02 i 2026-12-03), `docs/BALANS_v1.0.md`. Dokument tylko doradczy: decyzje należą do autora.

## 1. Wynik: żadna decyzja A1–A15 nie jest już otwarta

| # | Status | Dowód |
|---|---|---|
| A1, A3, A5, A7, A8, A9, A11–A14 | zatwierdzone jak wdrożone | `decyzje_i_zmiany.md` wpis „audyt v1.0: decyzje autora A1–A14” |
| A2, A4, A6, A10 | zmienione przez autora, wdrożone | ten sam wpis + „wdrożenie decyzji A2, A4, A6, A10” |
| A4 (ponownie) | Ukłon zdejmuje tylko koszt skilla; dopłata Szybkich sztuczek płatna | wpis „balans v1.0 (A15)” |
| A15 | rozstrzygnięte: Showman bez Tempa na 3–8 zostaje (autor świadomie akceptuje), poz. 5 zostaje, do oceny w grze | ten sam wpis, 2 punkty |

Do poprawy w dokumentach (nie decyzje, tylko nieaktualne opisy):
- `AUDYT_DO_ZROBIENIA.md` wiersz A15: nadal „liczy sesja `at-balans-v4`”, a decyzja jest podjęta.
- `AUDYT_DO_ZROBIENIA.md` wiersz A1 i kolumna „Decyzja autora” sekcji 2 w nagłówku wciąż mówią „Do decyzji”.
- `BALANS_v1.0.md`: założenia opisują Wielki finał 0/0/0/1/2/4/8, Salwę z Zr i Ukłon z darmową dopłatą (model liczony przed A2, A4, A6). Autor wie o tym (wpis 2026-12-02), ale model nie został przeliczony.

## 2. Pytania, które faktycznie czekają na autora (spoza A1–A15)

### Q1. Nazwy „sztuczki” vs „Triki” (Salwa sztuczek, Tarcza ze sztuczek, Szybkie sztuczki)
Kontekst: słowniczek PL odrzucał „sztuczki” (w grze to Cantrips), a zasób nazywa się „Triki”. Nazwy wcześniej zatwierdzone, do potwierdzenia (`decyzje_i_zmiany.md:2340`).
- **A. Zostawić** (+) zero pracy, spójne z EN „Tricks”; (−) kolizja terminu z Cantrips.
- **B. Przejść na „Triki”** (Salwa trików, Tarcza z trików, Szybkie triki) (+) jedno słowo dla zasobu i skilli, jak „Superiority Dice” w nazwach manewrów; (−) gorzej brzmi po polsku, zmiana ~15 uchwytów.
- **C. Zmienić tylko nazwę zasobu** na „Sztuczki” (+) brak kolizji z nazwami skilli; (−) „Sztuczki” = Cantrips w UI gry, zasób na pasku mylący.
- **Rekomendacja: A.** Skille to nazwy własne, nie terminy mechaniki; ryzyko pomyłki z Cantrips jest niskie, bo klasa nie czaruje.

### Q2. Terminy bez odpowiednika w grze: „Show/Showman”, „debuff” (EN), „Ranga I/II/III”, „przełącznik”, „dopłata” (`decyzje_i_zmiany.md:2391`)
Kontekst: CLAUDE.md wymaga terminów PL tylko oficjalnych z gry; te słowa ich nie mają.
- **A. Zostawić jako żargon klasy** (+) czytelne, są w całym projekcie; (−) łamie regułę „tylko oficjalne”.
- **B. Zamienić na odpowiedniki z gry** (np. „debuff” → „osłabienie”/nazwa statusu, „Ranga” → „Stopień”, „dopłata” → „koszt dodatkowy”) (+) spójność z vanillą; (−) zmiana opisów i testów loca, ryzyko nowych niejednoznaczności.
- **C. Wybiórczo:** zmienić tylko to, co gra ma (debuff, przełącznik), resztę zostawić (+) tanio; (−) niespójnie.
- **Rekomendacja: C.** Najpierw sprawdzić grepem `polish.xml`, czy odpowiedniki istnieją; „Show/Showman” zostaje jako nazwa pasywki.

### Q3. Opis Wymierzonego bez kosztu 3 m ruchu (`decyzje_i_zmiany.md:2342`)
Kontekst: `Movement:3` jest w `UseCosts`, pasek go pokazuje, opis nie.
- **A. Nie dopisywać** (+) krótszy tooltip, jak w vanilli (koszty ruchu pokazuje pasek); (−) gracz czyta koszt dopiero z paska.
- **B. Dopisać zdanie** (+) pełna informacja; (−) dłuższy tooltip, kolejny uchwyt do utrzymania.
- **Rekomendacja: A.** Vanilla też nie powtarza kosztów z paska.

### Q4. Wybór nazwy poziomu 3: ryzyko ekranu awansu z Ukłonem (`docs/AWANS_PRZEGLAD.md`)
Kontekst: z A13 poz. 3 daje dwa wybory naraz, a listy A i B korzystają z tego samego selektora na 3 i 9 (decyzja autora 2026-12-03: na 9 dostaje się niewybraną opcję A).
- **A. Zostawić i sprawdzić w grze** (+) nic nie kosztuje, test jest w VERIFY pkt 5; (−) jeśli UI zepsuje, poprawka dopiero po teście.
- **B. Rozdzielić listy A na 3 i A na 9** (+) UI niezależne od zachowania gry; (−) dwa UUID więcej, gracz mógłby wybrać tę samą opcję dwa razy.
- **Rekomendacja: A.** Wzorzec vanilli (Fighter 1 / Champion 10 na tej samej liście) jest potwierdzony; wracać do B tylko po nieudanym teście.

### Q5. Tempo na poz. 5 (65% topki) i poz. 3 (68%) oraz Showman bez Tempa (48–63% na 3–8)
Kontekst: formalnie rozstrzygnięte (autor akceptuje), ale model BALANS_v1.0 pokazuje „pułapkę” przy Showmanie. Decyzja była przed pomiarem w grze.
- **A. Zostawić do testu w grze** (+) model to ±10–15%, a Ukłon po zmianie i tak zbliża opcje; (−) pułapka wyboru na 3–8, jeśli model ma rację.
- **B. Pula +1 na 3–8 dla wszystkich** (+) Tempo 70% na 5 i 91–93% na 6–7 bez zmiany na 3 i 8, prosta zmiana liczb; (−) Showman dalej słaby.
- **C. Showman: +1/+2 Tricki na początku tury od 2. tury** (+) wyrównuje Showmana do 70–89%; (−) nowa mechanika Lua, drugi dochód obok Tempa.
- **Rekomendacja: A,** potem C, jeśli test w grze potwierdzi pułapkę. To jedyna sprawa, w której model wskazuje realny problem.

### Q6. Ikony: wybory A/B z rund 5–14 oraz teksty kart
Kontekst: arkusze `docs/ikony_arkusz/13_do_wyboru.png` i dalsze (Sentinel A/B, Ukłon, Pinned, ShieldOfTricks, kwadracik rangi). Teksty „pod karty”: `docs/TEKSTY_KARTY_PROPOZYCJA.md` (loca bez zmian do decyzji).
- **A. Przyjąć rekomendacje z propozycji** (5A łuk zostaje i karta w opisie klasy i zasobu; 3A; 4B) (+) szybko domyka P6; (−) autor nie przeglądał każdego wariantu.
- **B. Przejść wszystkie arkusze z autorem** (+) pełna kontrola; (−) czas, wymaga podglądu w grze.
- **Rekomendacja: A dla tekstów, B dla ikon** (ikony wymagają oceny wzrokowej, a atlas w grze jest niesprawdzony).

## 3. Co zostaje do testu w grze, nie do decyzji
Lista VERIFY z `AUDYT_DO_ZROBIENIA.md` sekcja 3 (R5, Moc w Lua, Ukłon i Szybkie sztuczki, Detonator, Strażnik, Tempo R6) oraz oceny „w grze” z balansu (poz. 5, Showman). Nie wymagają decyzji projektowych, dopóki test nie pokaże błędu.
