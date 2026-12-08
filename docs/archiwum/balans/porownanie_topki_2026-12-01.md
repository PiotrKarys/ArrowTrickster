# Arrow Trickster vs 2 topowe buildy BG3, poziom po poziomie (2026-12-01)

Cel: na którym poziomie AT robi się za mocny i co w **obecnych** mechanikach przykręcić. Wszystko to propozycje do decyzji autora; w danych nic nie zmieniono.

## 00. Wariant v2 (decyzja autora 2026-12-01, późny wieczór)
Zmiany względem danych po pakiecie 5: **zawsze 1 akcja** (bez +1 na poz. 10 i na 20), **premia Show = pełna Cha** (bez zmian), **Moc maks. 3k4** (bez 4k4 na 13; do 12 jak dotąd: 1k4 / 2k4 / 3k4 na 1 / 5 / 9). W danych jeszcze nie wdrożone.
Model: `python -I tools/balance_model.py --v2 --levels ...`. Bazy porównawcze (4 topki vanilli + Nightbringer): `docs/BAZY_PORÓWNAWCZE.md`.

| Poz. | AT v2 | Najlepsza topka (bez Haste) | **v2 / topka** | Wojownik + Haste | v2 / W+H | Nightbringer | NB boss | v2 / NB | AT v2: 1. tura | Topka: 1. tura |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 8,5 | 7,8 | 108% | 12,9 | 66% | 4,7 | 4,7 | 182% | 6,6 | 7,8 |
| 2 | 8,5 | 11,1 | 77% | 14,2 | 60% | 4,7 | 4,7 | 182% | 6,6 | 12,9 |
| 3 | 13,9 | 12,5 | 111% | 17,5 | 79% | 10,7 | 10,7 | 129% | 22,7 | 16,3 |
| 4 | 23,1 | 28,7 | 80% | 28,1 | 82% | 12,8 | 12,8 | 181% | 25,9 | 28,7 |
| 5 | 33,0 | 48,2 | 68% | 54,7 | 60% | 31,6 | 31,6 | 105% | 49,6 | 49,8 |
| 6 | 38,5 | 48,2 | 80% | 62,3 | 62% | 31,6 | 31,6 | 122% | 58,5 | 56,7 |
| 7 | 38,7 | 48,2 | 80% | 62,3 | 62% | 35,4 | 35,4 | 109% | 59,5 | 56,7 |
| 8 | 44,5 | 55,8 | 80% | 70,4 | 63% | 37,7 | 37,7 | 118% | 66,2 | 64,0 |
| 9 | 61,4 | 59,6 | 103% | 79,5 | 77% | 43,8 | 43,8 | 140% | 109,2 | 72,3 |
| 10 | 61,7 | 63,3 | 97% | 80,2 | 77% | 43,8 | 87,6 | 141% | 110,1 | 102,4 |
| 11 | 60,4 | 69,3 | 87% | 112,9 | 53% | 71,8 | 143,5 | 84% | 104,8 | 102,4 |
| 12 | 80,3 | 72,7 | 111% | 118,3 | 68% | 74,0 | 147,9 | 109% | 148,1 | 116,6 |
| 13 | 83,9 | 77,8 | 108% | 126,7 | 66% | 80,9 | 161,9 | 104% | 156,6 | 120,8 |
| 14 | 84,1 | 77,8 | 108% | 126,7 | 66% | 80,9 | 161,9 | 104% | 157,6 | 129,1 |
| 15 | 84,7 | 77,8 | 109% | 126,7 | 67% | 87,1 | 174,1 | 97% | 158,5 | 129,1 |
| **16** | **114,4** | 77,8 | **147%** | 126,7 | 90% | 87,1 | 174,1 | 131% | 188,7 | 129,1 |
| 17 | 111,4 | 96,0 | 116% | 148,1 | 75% | 93,8 | 187,7 | 119% | 201,8 | 132,1 |
| 18 | 112,6 | 96,0 | 117% | 148,1 | 76% | 93,8 | 187,7 | 120% | 206,5 | 132,1 |
| 19 | 114,3 | 97,6 | 117% | 148,1 | 77% | 100,0 | 200,0 | 114% | 207,5 | 174,1 |
| **20** | **172,4** | 122,0 | **141%** | 191,5 | 90% | 100,0 | 200,0 | 172% | 317,3 | 174,1 |

**Wnioski v2:**
1. **Poz. 1–15 w normie:** 68–111% najlepszej topki (bez Haste). Skok na 10 zniknął (61 → 62). Poz. 4–8 wróciły do 80% (pełna Cha).
2. **Poz. 5:** 68% — najsłabszy punkt (mnich z Tavern Brawler 48). Do obserwacji, nie alarm.
3. **Poz. 16: jedyny duży skok** (85 → 114, 147%): Rozpęd, tańszy próg Szybkich sztuczek (1/1/2/4/8) i feat.
4. **Poz. 20: 141%**, 1. tura 317: Wielki finał działa nawet przy 1 akcji.
5. **Nightbringer:** w zwykłej walce AT v2 jest na podobnym poziomie od 11 (84–109%); NB z Północnymi łowami (raz na długi odpoczynek) ma od 10 ok. 2× AT. Na 1–9 AT jest wyraźnie mocniejszy, bo NB traci 1. turę na Klatkę i do 5 ma jeden atak.
6. **1. tura** nadal wysoko na 12–19 (127–160% topki): pula i Szybka ręka idą w otwarcie.

**Decyzja autora:** poz. 16 i 20 bez zmian. Mało kto tam dojdzie, a przegięcie po UnlockLevelCurve jest celowe.

**Skąd skok na 16 (rozbicie modelem, v2, średnia z 4 tur, bez SS / z SS):**

| Wariant poz. 16 | bez SS | z SS |
|---|---|---|
| pełny (Rozpęd + feat) | 98,3 | 114,4 |
| bez Rozpędu | 95,2 | 106,2 |
| bez featu (Cha −1) | 94,3 | 104,7 |
| bez obu | 82,3 | 85,4 |
| poz. 15 (dla porównania) | 81,6 | 84,7 |

Cały skok to Rozpęd + feat; biegłość się nie zmienia (+5 od 13 do 16). Każde z osobna daje +10…+25%, razem +35%: oszczędzony Trick z Rozpędu (2. przyspieszony skill za 1 zamiast 2) i +1 Trick z Szybkiej ręki (zwraca Cha) razem pozwalają opłacić **jeden skill więcej w każdej turze**. Najbardziej rosną tury 3–4 (z SS: 50–66 → 89–93), 1. tura o ok. 19%.

**Feat na 16 usunięty (decyzja autora, wdrożone w danych).** Model v2 bez featu: poz. 16 = 107,2 (było 114,4), 17 = 118,9, 18 = 119,9, 19 = 120,8. Skok 15 → 16 to teraz sam Rozpęd: 84,7 → 107,2 (+27%, 138% topki).

**Kara do obrażeń przy Rozpędzie (warianty, model v2 bez featu, średnia z 4 tur / 1. tura):**

| Wariant | Poz. 16 | Poz. 17 | Poz. 19 |
|---|---|---|---|
| bez kary | 107,2 / 171 | 118,9 / 199 | 120,8 / 201 |
| 2. przyspieszony skill w turze (ten tańszy) ×0,75 | 101,1 / 164 | 117,3 / 192 | 119,2 / 194 |
| 2. przyspieszony skill w turze ×0,5 | 98,2 / 157 | 100,9 / 153 | 103,7 / 155 |
| każdy przyspieszony skill od 16 ×0,85 | 98,7 / 161 | 113,2 / 185 | 115,1 / 187 |
| każdy przyspieszony skill od 16 ×0,75 | 95,2 / 154 | 109,4 / 176 | 111,3 / 177 |

Kara mnoży tylko obrażenia trafienia skilla (debuffy, Moc i zwroty bez zmian; skille z Wielkiego finału bez kary). Żaden wariant nie wraca do poz. 15 (84,7), bo dodatkowy skill nadal nakłada debuffy i drabinkę. Najmocniej tnie „2. przyspieszony ×0,5” na 17+ (−15%), najłagodniej „2. ×0,75”.
**Stała kara kością (pomysł autora):**

| Wariant | Poz. 16 | Poz. 17 | Poz. 19 |
|---|---|---|---|
| tańszy 2. przyspieszony skill −1k4 | 103,0 / 169 | 118,3 / 196 | 120,2 / 198 |
| tańszy 2. przyspieszony skill −1k6 | 102,5 / 168 | 118,1 / 195 | 119,9 / 197 |
| każdy przyspieszony skill od 16 −1k4 | 100,1 / 164 | 114,8 / 189 | 116,6 / 191 |

**DECYZJA (temat zamknięty):** Rozpęd od 16: każdy przyspieszony skill −1k8 obrażeń, skill za akcję bez kary. Do wdrożenia (`docs/STAN_PROJEKTU.md` pkt 7).

**Kara −1k8 (propozycja autora 2026-12-01):**

| Wariant | Poz. 16 | Poz. 17 | Poz. 18 | Poz. 19 | Poz. 20 |
|---|---|---|---|---|---|
| bez kary (v2 bez featu) | 107,2 / 171 | 118,9 / 199 | 119,9 / 200 | 120,8 / 201 | nie przeliczone |
| **każdy przyspieszony skill od 16 −1k8** | 96,9 / 159 | 111,4 / 182 | 112,4 / 183 | 113,3 / 183 | 148,7 / 300 |
| każdy skill od 16 −1k8 (także za akcję) | 91,5 / 150 | 106,1 / 173 | 107,0 / 174 | 108,0 / 175 | 145,4 / 300 |

Przy „każdy przyspieszony −1k8” skok 15 → 16 maleje z +27% do +14% (84,7 → 96,9), a model dalej gra seriami 5–7 skilli w 1. turze. Skille za darmo z Wielkiego finału liczone bez kary (do decyzji, czy w grze też).

Efekt kary 1k4 mały (−1…−7%), bo skill zadaje ok. 25–35, a kara to 2,5 na 5–7 skilli w turze. Wzorzec w vanilli: `DamageBonus(-1d6,,false)` (`CUTTING_WORDS`, `Status_BOOST.txt:2284`), `CharacterWeaponDamage(-1d4)` (`REDUCE`, `Status_BOOST.txt:4428`). VERIFY: czy kara nie liczy się osobno dla Mocy i tików (potrzebny warunek typu `IsAttack()` / `HasDamageEffectFlag(DamageFlags.Hit)`).

Wdrożenie wariantów procentowych (do sprawdzenia): obrażenia procentowe w danych BG3 nie mają prostego boosta; najpewniej Lua (zdarzenie obrażeń BG3SE, `-- VERIFY:`), albo w danych płaska kara przez status po 1. przyspieszonym skillu (`DamageBonus` z wartością ujemną: VERIFY, czy gra to przyjmuje).

## 0. Przeliczenie propozycji autora (2026-12-01, wieczór)
Propozycja: **maks. 2 akcje** (usunięta +1 akcja z poz. 10, zostaje ta z poz. 20), **premia Show do trafienia = połowa Cha** (zaokrąglona w dół), **Moc wolniej: 1k4 (1–8) / 2k4 (9–12) / 3k4 (13+)**, połowa Mocy = połowa tego.
Model: `python -I tools/balance_model.py --nerf --levels ...`; porównanie: `python -I tools/vanilla_top_model.py`. Do topek doszli **mnich Otwartej Dłoni** (Tavern Brawler) i **wojownik łucznik** (Mistrz bitewny, SS, Action Surge; osobno z Haste). Wszyscy bez eliksirów i przedmiotów „przy trafieniu”.

| Poz. | AT przed | **AT po** | Throwz. | Gloom/Ass. | Mnich | Wojownik | Wojownik + Haste | **Po / najlepszy bez Haste** | Po / wojownik + Haste | AT po: 1. tura | Top: 1. tura |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 8,5 | 8,5 | 5,7 | 6,8 | 7,4 | 7,8 | 12,9 | 108% | 66% | 6,6 | 7,8 |
| 2 | 8,5 | 8,5 | 5,7 | 7,8 | 11,1 | 9,1 | 14,2 | 77% | 60% | 6,6 | 12,9 |
| 3 | 13,9 | 13,3 | 10,0 | 10,0 | 11,1 | 12,5 | 17,5 | 107% | 76% | 22,2 | 16,3 |
| 4 | 23,1 | 15,2 | 21,6 | 18,0 | 28,7 | 19,7 | 28,1 | **53%** | 54% | 26,2 | 28,7 |
| 5 | 33,0 | 27,9 | 38,4 | 30,8 | 48,2 | 35,1 | 54,7 | **58%** | 51% | 42,1 | 49,8 |
| 6 | 38,5 | 35,4 | 38,4 | 32,2 | 48,2 | 39,8 | 62,3 | 73% | 57% | 53,0 | 56,7 |
| 7 | 38,7 | 36,2 | 38,4 | 32,2 | 48,2 | 39,8 | 62,3 | 75% | 58% | 54,0 | 56,7 |
| 8 | 44,5 | 40,2 | 52,3 | 38,8 | 55,8 | 44,7 | 70,4 | 72% | 57% | 63,7 | 64,0 |
| 9 | 61,4 | 54,9 | 55,9 | 43,9 | 59,6 | 50,5 | 79,5 | 92% | 69% | 98,1 | 72,3 |
| 10 | 85,4 | 56,6 | 63,3 | 51,8 | 59,6 | 51,2 | 80,2 | 89% | 71% | 99,0 | 102,4 |
| 11 | 93,0 | 54,4 | 63,3 | 51,8 | 63,6 | 69,3 | 112,9 | 78% | 48% | 96,5 | 102,4 |
| 12 | 107,3 | 64,9 | 67,4 | 60,0 | 67,4 | 72,7 | 118,3 | 89% | 55% | 124,0 | 116,6 |
| 13 | 119,2 | 80,4 | 67,4 | 63,4 | 67,4 | 77,8 | 126,7 | 103% | 63% | 145,1 | 120,8 |
| 14 | 123,6 | 81,2 | 75,4 | 68,9 | 67,4 | 77,8 | 126,7 | 104% | 64% | 146,0 | 129,1 |
| 15 | 124,1 | 81,8 | 75,4 | 68,9 | 67,4 | 77,8 | 126,7 | 105% | 65% | 146,9 | 129,1 |
| **16** | 148,9 | **113,1** | 75,4 | 68,9 | 67,4 | 77,8 | 126,7 | **145%** | 89% | 177,7 | 129,1 |
| 17 | 159,8 | 112,5 | 75,4 | 72,1 | 71,4 | 96,0 | 148,1 | 117% | 76% | 195,9 | 132,1 |
| 18 | 163,5 | 117,2 | 75,4 | 72,1 | 71,4 | 96,0 | 148,1 | 122% | 79% | 199,7 | 132,1 |
| 19 | 167,9 | 116,5 | 97,6 | 95,6 | 71,4 | 96,0 | 148,1 | 119% | 79% | 200,6 | 174,1 |
| **20** | 216,3 | **191,7** | 97,6 | 95,6 | 71,4 | 122,0 | 191,5 | **157%** | 100% | 315,4 | 174,1 |

AT = lepszy z wariantów bez SS / z SS. Szum modelu AT ok. ±10% (np. 11 niżej niż 10).

**Co wyszło:**
1. **Poz. 10–15: cel osiągnięty.** 78–105% najlepszej topki bez Haste (wcześniej 134–160%). Skok na poz. 10 zniknął (61 → 57 zamiast 61 → 85).
2. **Poz. 4–8: za słabo.** 53–75%. Winna jest połowa Cha: przy Cha 16 premia Show spada z +3 do +1, a na tych poziomach AT nie ma czym tego nadrobić. Mnich z Tavern Brawler jest tu najmocniejszy (48–56).
3. **Poz. 16: nowy skok.** 82 → 113 (+38%) w jeden poziom: Rozpęd, tańszy pierwszy próg Szybkich sztuczek (1/1/2/4/8) i feat (w buildzie z SS Cha 18 → Show +2). Robi 145% topki.
4. **Poz. 20: nadal 157%.** 1. tura 315: Wielki finał + 2. akcja. Na poz. 20 AT dorównuje wojownikowi z Haste i Action Surge (100%), ale bez żadnego buffa.
5. **Pierwsza tura** na 12–19: 107–150% najlepszej 1. tury topki bez Haste. Nova zostaje mocna, bo pula i Szybka ręka się nie zmieniły.

**Możliwe poprawki do tej propozycji (do decyzji):**
- Poz. 4–8: Show = pełna Cha do poz. 9, połowa od 10 (albo Show min. +2). Wraca ok. 20–30% na 4–8.
- Poz. 16: Rozpęd słabszy albo przesunięty na 17 (rozłożenie skoku).
- Poz. 20: Wielki finał na 3 skille (pomysł 10 z sekcji 4).

Sekcje 1–6 niżej to wcześniejsza wersja (przed propozycją, bez mnicha i wojownika).

## 1. Metoda
- **AT:** `tools/balance_model.py` (bez SS i z SS; brany lepszy wynik).
- **Topki:** `tools/vanilla_top_model.py`, ta sama metoda (założenia: sekcja 6): 4 tury, 1 cel, wartości oczekiwane, KP 13/14/15/16 (poz. 1–4/5–8/9–11/12+), broń +0/+1/+2/+3 (poz. 1/5/9/12). **Bez Haste, eliksirów i przedmiotów „przy trafieniu”**, tak jak model AT.
  - **Throwzerker:** Barbarzyńca 1–5 (Berserker, Tavern Brawler na 4), Łotr 6–8 (Złodziej), Wojownik 9–12 (Action Surge na 10). Najmocniejsze obrażenia ciągłe w rankingach.
  - **Gloom Stalker / Assassin:** Łowca 1–5 (Archery, SS), Łotr 6–8 (Assassin), Wojownik 9–12. Najmocniejsza 1. tura w rankingach; też łucznik.
  - **Poz. 13–20 (UnlockLevelCurve):** obaj dalej biorą poziomy Wojownika: feat na 14 (cecha 20), trzeci atak na akcję na 19. ULC daje Wojownikowi na 13–20 tylko Indomitable i Extra Attack 3 na poz. 20 klasy (`Progressions.lsx` ULC).
- W poprzedniej wersji tego pliku Throwzerker miał ~95 na poz. 12, bo liczyłem go z eliksirem Siły i sprzętem Aktu 3. Tu wszyscy są na tych samych gołych założeniach. Z pełnym sprzętem topki rosną o ok. 25–40%, ale AT też (przedmioty „przy trafieniu” × 5–9 trafień w turze).

## 2. Tabela: średnia z 4 tur i 1. tura

| Poz. | Co dochodzi u AT | AT | Throwzerker | Gloom/Assassin | **AT / lepszy** | AT 1. tura | Top 1. tura |
|---|---|---|---|---|---|---|---|
| 1 | szkielet, Tempo | 8,5 | 5,7 | 6,8 | 124% | 6,6 | 6,8 |
| 2 | Salwa, Umbral Step | 8,5 | 5,7 | 7,8 | 108% | 6,6 | 7,8 |
| 3 | Showman, Szybkie sztuczki, Szybka ręka | 13,9 | 10,0 | 10,0 | 139% | 22,7 | 16,3 |
| 4 | feat, Echo, Ace | 23,1 | 21,6 | 18,0 | 107% | 25,9 | 26,0 |
| 5 | drabinka, Splitting, Aimed, pula 4, Moc 2k4 | 33,0 | 38,4 | 30,8 | 86% | 49,6 | 40,0 |
| 6 | rangi II | 38,5 | 38,4 | 32,2 | 100% | 60,1 | 41,4 |
| 7 | Cienisty łucznik, Evasion | 38,7 | 38,4 | 32,2 | 101% | 61,1 | 41,4 |
| 8 | feat, Piercing | 44,5 | 52,3 | 38,8 | 85% | 67,4 | 64,0 |
| 9 | pula 6, Moc 3k4, Teleporting | 61,4 | 55,9 | 43,9 | 110% | 109,2 | 70,7 |
| **10** | **+1 akcja** | 85,4 | 63,3 | 51,8 | **135%** | 133,0 | 102,4 |
| 11 | rangi III | 93,0 | 63,3 | 51,8 | 147% | 138,4 | 102,4 |
| 12 | feat, Fabled Huntress | 107,3 | 67,4 | 60,0 | 159% | 155,2 | 116,6 |
| 13 | Sentinel III, Moc 4k4 | 119,2 | 67,4 | 63,4 | 177% | 169,8 | 120,8 |
| 14 | Przepływ | 123,6 | 75,4 | 68,9 | 164% | 170,7 | 129,1 |
| 15 | Detonator II, Długi pokaz | 124,1 | 75,4 | 68,9 | 165% | 171,7 | 129,1 |
| 16 | feat, Rozpęd | 148,9 | 75,4 | 68,9 | 197% | 195,4 | 129,1 |
| 17 | pula 8, Ostatni trik | 159,8 | 75,4 | 72,1 | 212% | 197,6 | 132,1 |
| 18 | Wielki pokaz | 163,5 | 75,4 | 72,1 | 217% | 199,2 | 132,1 |
| 19 | Detonator III | 167,9 | 97,6 | 95,6 | 172% | 200,2 | 174,1 |
| 20 | +1 akcja, Wielki finał | 216,3 | 97,6 | 95,6 | 222% | 341,3 | 174,1 |

AT = lepszy z wariantów bez SS / z SS. Szum modelu AT ok. ±10% (stąd np. 18–19 niżej niż 17 bez SS).

## 3. Gdzie AT robi się „too OP”
Próg (propozycja): AT ma kontrolę i mobilność gratis, więc w samych obrażeniach powinien być **≤ 110–115% lepszej topki**. Strefy: zielona ≤ 115%, żółta 115–130%, czerwona > 130%.

| Poziomy | Strefa | Komentarz |
|---|---|---|
| 1–2 | zielona (liczby małe) | 124% na poz. 1 to różnica 2 obrażeń |
| 3 | żółta | Showman i Szybkie sztuczki: 1. tura 22,7 vs 16,3 (+39%). Krótko, do poz. 4 |
| 4–9 | **zielona** | 85–110%. Tu jest dobrze |
| **10** | **czerwona: start problemu** | +1 akcja: skok 61 → 85 (+39%) w jeden poziom |
| 11–12 | czerwona | rangi III i feat: 147–159% |
| 13–18 | mocno czerwona | 164–217%: Moc 4k4, Przepływ, Rozpęd, pula 8 |
| 19–20 | czerwona | topki dostają 3. atak (poz. 19), ale AT 20 ma +1 akcję i Wielki finał: 222% |

Potrzebne cięcia, żeby wejść w 115%: poz. 10 ok. −15%, poz. 12 ok. −28%, poz. 16 ok. −42%, poz. 20 ok. −48%.

## 4. Dziesięć pomysłów (tylko obecne mechaniki, zmiana liczb lub warunków)
Kolejność według poziomu, na który działają. Efekt to szacunek; każdy do sprawdzenia modelem przed decyzją.

| # | Co zmienić | Działa na poz. | Szacowany efekt | Gdzie |
|---|---|---|---|---|
| 1 | **Szybkie sztuczki: wyższe dopłaty** (progi 1/2/4/8 → np. 1/3/5/8 albo próg od 3. skilla zamiast od 2.) | 3–20 | −5…−10% wszędzie, najwięcej w 1. turze | dane (`AT_QUICK_COST_*`) |
| 2 | **Premia Show do trafienia: połowa Cha albo maks. +3** | 3–20 | −5…−10%, więcej na bossach (dziś KP +3 kosztuje AT tylko 4–12%) | dane/Lua Show |
| 3 | **Moc wolniej:** 2k4 / 3k4 / 4k4 → 1k4 (5) / 2k4 (9) / 3k4 (13) | 5–20 | ok. −2,5 na trafienie z debuffem: −8…−12% | LevelMap `AT_Moc` |
| 4 | **+1 akcja z poz. 10 przesunąć na 11** albo ograniczyć: dodatkowa akcja tylko na skill za ≤ 1 Trick (albo atak podstawowy) | 10–20 | poz. 10: z 85 do ok. 62–70 (z powrotem do 110%) | progresja / warunek |
| 5 | **Pula mniejsza:** 6 → 5 (poz. 9), 8 → 7 (poz. 10–16), 10 → 8 (poz. 17) | 9–20 | 1. tura −10…−15%, średnia −5…−8% | ActionResource / LevelMap puli |
| 6 | **Szybka ręka raz na turę** (albo nie w 1. turze walki) | 3–20 | 1. tura −10…−15% | dane/Lua Szybkiej ręki |
| 7 | **Sharpshooter tylko na pierwszy skill w turze** (−5/+10 na kolejne nie działa) | 4–20 | od 11: −10…−14% (dziś SS daje +16% na 12) | Lua |
| 8 | **Rangi III słabsze:** zwłaszcza Aimed III (najlepszy przelicznik Trick → obrażenia; kara −50% ruchu nic nie kosztuje przez teleport). Np. Aimed III 3 Tricki albo kości o stopień niżej | 11–20 | −5…−10% | dane spelli `_III` |
| 9 | **Hamulec 13–18:** Przepływ i Rozpęd dają maks. 1 Trick na turę; pula 8 na 17 zostaje 7 | 14–20 | −15…−25% na 16–18 | Lua Przepływ/Rozpęd |
| 10 | **Wielki finał:** „następne 3 skille bez dopłat” zamiast „do końca tury” | 20 | 1. tura poz. 20: z 341 do ok. 230–250 | Lua Wielkiego finału |

Uwaga: 9 i 10 zmieniają decyzję A z 28.11 („bez hamulca” na 13–20), więc wymagają decyzji wprost.

## 5. Zestawy (propozycja do przeliczenia)
- **Lekki (poz. 1–12):** 2 + 4 + 6. Celuje w poz. 10–12: z 135–159% do ok. 110–125%. Poz. 4–9 prawie bez zmian.
- **Średni (1–12 w zielonej):** lekki + 3 + 7. Poz. 12 ok. 105–115%.
- **13–20:** średni + 5 + 9 + 10. Poz. 16 i 20 ok. 130–150%: dalej ponad vanillę, ale w skali „power fantasy po 12”, a nie 2×.

Gamedev: najtańsze w utrzymaniu są cięcia tam, gdzie zaczyna się skok (poz. 10: +1 akcja), a nie równe −20% na wszystko. Krzywa mocy z nagłym skokiem psuje balans spotkań w jednym akcie, a płaskie cięcia psują poziomy, które już są dobre (4–9).

## 6. Kod porównania topek
`python -I tools/vanilla_top_model.py` (liczby AT wpisane na sztywno z `balance_model.py` z 2026-12-01). Kluczowe założenia:
- Throwzerker: rzut k6, Tavern Brawler = Str ×2 do trafienia i obrażeń, szał +2, Szał Berserkera jako akcja dodatkowa (w 1. turze idzie na wejście w szał), druga akcja dodatkowa od Złodzieja (8), Action Surge w 1. turze od 10.
- Gloom/Assassin: dwie kusze ręczne, Archery +2, SS włączany, gdy się opłaca, Dread Ambusher (+1 atak, +1k8 w 1. turze), Sneak Attack 1k6/2k6 (70% szans na warunek w turach 2–4, 100% w 1. turze z Assassinate od 8), Action Surge od 10.
- Obaj: krytyk 5%, bez przewagi z Reckless Attack (rzut to atak dystansowy).

## Źródła
- [bg3.wiki: Guide:Sharpshooter](https://bg3.wiki/wiki/Guide:Sharpshooter) (build Gloom/Assassin, ok. 20 obrażeń na atak z SS)
- [hacktheminotaur: BG3 best builds for Honor Mode ranked](https://hacktheminotaur.com/baldurs-gate-3/bg3-best-builds-for-honor-mode-ranked/) (tiery, podział Gloom 5 / Assassin 3 / Fighter 4)
- [PC Gamer: best Baldur's Gate 3 builds](https://www.pcgamer.com/best-baldurs-gate-3-build-skills)
- [Dot Esports: best Sharpshooter builds](https://dotesports.com/baldurs-gate/news/baldurs-gate-3-best-sharpshooter-builds-in-bg3)
- UnlockLevelCurve: `BG3Reference/UnlockLevelCurve/.../Progressions/Progressions.lsx`
