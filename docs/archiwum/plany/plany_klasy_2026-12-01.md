# Trzy plany klasy na obecnych skillach (2026-12-01)

> **Zastąpione (2026-12-01):** to propozycje Claude przed decyzjami autora. Obowiązują decyzje z `decyzje_i_zmiany.md` (wpisy 2026-12-01, rundy 1–4) i projekt `docs/projekt_balans_v2.md` v4.

Na polecenie autora: te same role skilli (`docs/rdzen_klasy_2026-12-01.md`), koszty i obrażenia dobrane przez Claude. Detonator we wszystkich planach: **akcja bonusowa** (pomysł przyjęty przez autora). Punkt wyjścia: decyzje v2 (1 akcja, pełna Cha w Show, Moc maks. 3k4, Rozpęd −1k8, bez featu na 16). W danych nic nie zmieniono.

Model: `tools/balance_model.py`, 1 cel, 4 tury, chciwie tura po turze (szum ±10%). **Nowość w modelu:** zwykły atak łukiem (akcja, 0 Tricków, bez Mocy, neutralny dla Show) — przy 1 akcji to ważna opcja zastępcza, której model wcześniej nie znał. Wyniki „dziś” się nie zmieniły (zwykły atak wybierany tylko na poz. 3).

## Czy darmowy Lacerating w każdej turze to za dużo?
Tak, zgadzam się. W wariancie z `rdzen_klasy` (Lacerating 0 Tricków za akcję) model używa go **w każdej turze** (5–6 razy na walkę) i to on robi nadwyżkę na 9–12 (116–119% topki). Dostajesz co turę za darmo: pełne obrażenia, debuff do wyboru, Moc dla reszty tury i paliwo dla Detonatora. To za dużo na jeden darmowy przycisk.
Ale klasa z 1 akcją potrzebuje **czegoś** taniego co turę, inaczej głoduje (przykład niżej: plan A na poz. 12). Są trzy sposoby, i to są trzy plany.

## Plany
| | **A: Budowniczy i wypłata** | **B: Darmowy, ale słaby builder** | **C: Dochód z tury** |
|---|---|---|---|
| Idea | płacisz za wszystko, zwroty tylko przy „przygotowanym” celu | Lacerating darmowy, ale to tylko klucz | żadnych zwrotów ze skilli; stały dochód Tricków co turę |
| Lacerating | 1 Trick; zwrot tylko, gdy cel ma **inny** Twój debuff niż nakładany (≈60% dzisiejszych zwrotów) | **0 Tricków za akcję**, bez zwrotu, −2 obrażeń, bez Mocy na sobie | 1 Trick, **bez zwrotu** |
| Echo | 1 Trick, zwrot jak Lacerating (inny debuff) | 1 Trick, zwrot jak dziś Lacerating | 1 Trick, powrót 50 / 75 / 100% (I / II / III) |
| Splitting | 1 Trick startowy | 1 Trick | 1 Trick |
| Salwa, Aimed, Piercing | bez zmian | bez zmian | bez zmian |
| Detonator | akcja bonusowa, zjada pozostałe tiki | akcja bonusowa, zjada tiki, 3 kości na debuff | akcja bonusowa, **+1 Trick** za detonację |
| Tempo | bez zmian | bez zmian | **+1 Trick na początku każdej tury od 2.** |

## Wyniki (średnia z 4 tur, 1 cel; w nawiasie % najlepszej topki bez Haste z `BAZY_PORÓWNAWCZE.md`)
| Poz. | Dziś v2 | Rdzeń (Lac 0 za akcję) | A | B | C |
|---|---|---|---|---|---|
| 3 | 15,1 | 21,1 | 16,5 | 18,8 | 21,9 |
| 5 | 33,0 (68%) | 36,2 (75%) | 29,4 (61%) | 31,2 (65%) | 38,4 (80%) |
| 9 | 61,4 (103%) | 69,3 (116%) | 61,8 (104%) | 57,3 (96%) | 59,6 (100%) |
| 12 | 80,3 (110%) | 86,6 (119%) | 60,3 (83%) | 61,9 (85%) | 88,1 (121%) |
| 15 | 84,7 (109%) | 110,4 (142%) | 77,3 (99%) | 105,4 (135%) | 102,2 (131%) |

**Użycia skilli na walkę (poz. 12):**
| | Lacerating | Echo | Salwa | Aimed | Detonator | Zwykły atak |
|---|---|---|---|---|---|---|
| Dziś v2 | 3 | 0 | 1 | 2 | 0 | 0 (+ Splitting 4) |
| Rdzeń | 5 | 1 | 4 | 1 | 3 | 0 |
| A | 2 | 1 | 4 | 1 | 3 | 0 |
| B | 2 | 1 | 4 | 1 | 2 | 0 |
| C | 1 | 1 | 4 | 4 | 3 | 1 |

## Ocena
**A: Budowniczy i wypłata.** Najbardziej „uczciwy” (każdy przycisk kosztuje), ale głoduje: na poz. 12 w turach 3–4 starcza tylko na Salwę + Detonator (26 obrażeń). Rytm: 1 wielka tura, potem susza. Dobry, jeśli autor chce klasy, która musi oszczędzać; wtedy trzeba podnieść pulę albo Tempo.

**B: Darmowy, ale słaby builder.** Lacerating zostaje „podstawowym strzałem” (darmowy debuff), ale słabszym niż zwykły atak z Mocą. Echo przejmuje rolę mocnego taniego skilla. Na 12 też głoduje (tura 3: 12 obrażeń), na 15 skacze (135%) przez Detonator z 3 kośćmi. Najbliżej Twojego „Lacerating/Echo jako podłoga”, ale wymaga dostrojenia puli.

**C: Dochód z tury.** Najrówniejszy rytm i **największa różnorodność**: na 12 w każdej turze Salwa → Detonator (bonus) → Aimed, Lacerating tylko do zbudowania pierwszego debuffu, zwykły atak, gdy nie warto płacić. Ekonomia jest najprostsza do zrozumienia dla gracza („co turę dostajesz 2 Tricki, wydaj je”), a skille nie mają ukrytych zwrotów. Na 12 i 15 o ok. 10 pkt. ponad cel; dźwignia: Detonator bez +1 Tricka na randze I albo Tempo +1 dopiero od poz. 5.

**Rekomendacja: C** (z jedną z dźwigni wyżej), bo:
- rozwiązuje problem „darmowy debuff co turę” bez głodzenia klasy,
- zostawia spam skilli (3–4 skille na turę od poz. 9),
- Detonator ma stałe miejsce w rytmie (akcja bonusowa co turę, gdy cel ma 2+ debuffy),
- Lacerating jest dalej najtańszym sposobem na pierwszy debuff, tylko już nie „wolnym strzałem”.

Gamedev: to wybór między dwoma modelami zasobu: „zwroty za warunki” (A, B; jak combo pointy, wymagają pilnowania stanu celu) i „stały dochód” (C; jak mana/energia w WoW albo energia w Slay the Spire). Dochód jest łatwiejszy do zbalansowania i czytelniejszy w turówce, bo gracz od razu widzi budżet tury.
