# Pakiet nowych efektów: propozycja liczb z modelu balansu (2026-12-10)

Dotyczy: `decyzje_i_zmiany.md` („pakiet nowe efekty + Szybkie sztuczki bez przełącznika”), `docs/plan/pakiet_C_decyzje_2026-12-10.md` pkt 3a. Propozycja do decyzji autora. Kodu, `tools/balans.json` i `stats_src` nie zmieniano.

Oznaczenia: **[M]** = wyliczone z modelu (`balance_v7` na kopii kodu moda), **[S]** = szacunek poza modelem (założenia podane przy tabeli).

## 0. Jak liczone

- Kopia repo (Mods, Public, tools) w scratchpadzie. Rejestr kopii dostał rodziny CORROSION (kwas) i SHOCK (błyskawica), zadania `AT_DREQ_CORROSION`, `AT_DREQ_SHOCK`, `AT_VREQ_SHOCK` (Deszcz: para SHOCK+SHOCK), warianty `AT_Lacerating_Corrosion`, `AT_Lacerating_Shock`, `AT_Volley_Shock` na listach. Statusy Korozji i Porażenia oraz `AT_DETO_TICK_CORROSION/SHOCK_n` pochodzą z bieżących danych (dziś Nk4).
- Model `balans_v7x.lua` (kopia `tools/offline/balans_v7.lua`) dodaje:
  - **K** = Rozdanie z Porażeniem i **Q** = Deszcz z Porażeniem: osobne symbole z dopłatą `X.extra` Trików. Przeszukiwanie planów samo decyduje, czy warto dopłacać.
  - Regułę Rozdania „pierwsza brakująca rodzina” z Korozją jako 4. rodziną.
  - Gotowość Prestiżu jako „3 z 5 rodzin DoT”, bez Zguby.
  - Pulę Przebicia: 6 rodzin, czyli rejestr ze Zgubą, albo 5 rodzin bez Zguby.
  - Karę KP Korozji w rzucie ataku AT, także dla strzał 2–3 Deszczu.
- Jedna Rozdanie (L albo K) i jeden Deszcz (V albo Q) na turę, jak w modelu bazowym. Dla Deszczu to zgodne z grą („gra blokuje dwie Salwy naraz”).
- Bez tej blokady model grał K/Q jako drugie Rozdanie i drugi Deszcz w turze. Dawało to +46% na poz. 5 przy 3 celach. To artefakt modelu, nie wartość Porażenia, więc go odrzuciłem.
- **Szum przeszukiwania wynosi ±5–12%.** Przykład: „+12,5%” na poz. 8 przy 3 celach to lepszy plan znaleziony przypadkiem. Ten sam plan na starych zasadach daje 105,9 zamiast 106,6. Dlatego efekty pojedynczych zmian liczę **parami na stałym planie** (te same ziarna, n = 300).
- Model nie liczy obrażeń wroga, więc upuszczenia broni nie ma w modelu. Wycenia je szacunek [S].

## 1. Wynik zbiorczy: obrażenia AT na turę i procent baz [M]

Kolumny: „dziś” = obecny kod; „nowe (+1)” = nowe rodziny z Nk4, dopłata Porażenia +1 Trik, Prestiż „3 z 5”, Przebicie z 6 rodzin. Procenty = średnia AT z 4 tur / średnia bazy z 4 tur (`tools/vanilla_top_model.py`).

| Poz | Wariant | AT dziś | AT nowe (+1) | % Throwzerker | % Gloom | % Wojownik | % Woj+Haste | % Mnich | % Nightbringer |
|---|---|---|---|---|---|---|---|---|---|
| 5 | 1 cel | 43,4 | 43,4 | 113 → 113 | 141 → 141 | 123 → 124 | 79 → 79 | 90 → 90 | 137 → 138 |
| 8 | 1 cel | 59,7 | 58,5* | 114 → 112 | 154 → 151 | 134 → 131 | 85 → 83 | 107 → 105 | 159 → 155 |
| 12 | 1 cel | 108,3 | 108,6 | 161 → 161 | 181 → 181 | 149 → 149 | 92 → 92 | 161 → 161 | 146 → 147 |
| 20 | 1 cel | 132,0 | 130,1* | 135 → 133 | 138 → 136 | 108 → 107 | 69 → 68 | 185 → 182 | 132 → 130 |
| 5 | 3 cele | 76,3 | 76,4 | 199 → 199 | 248 → 248 | 217 → 217 | 139 → 140 | 158 → 158 | 242 → 242 |
| 8 | 3 cele | 94,7 | 106,6* | 181 → 204 | 244 → 275 | 212 → 239 | 135 → 152 | 170 → 191 | 251 → 283 |
| 12 | 3 cele | 170,3 | 169,3 | 253 → 251 | 284 → 282 | 234 → 233 | 144 → 143 | 253 → 251 | 230 → 229 |
| 20 | 3 cele | 209,6 | 214,5 | 215 → 220 | 219 → 224 | 172 → 176 | 109 → 112 | 294 → 300 | 210 → 215 |
| 5 | boss | 37,0 | 37,1 | 114 → 115 | 164 → 165 | 144 → 144 | 92 → 93 | 91 → 91 | 130 → 130 |
| 8 | boss | 47,8 | 54,4* | 108 → 123 | 161 → 184 | 139 → 158 | 88 → 100 | 90 → 103 | 138 → 157 |
| 12 | boss | 94,9 | 97,5 | 157 → 162 | 195 → 200 | 166 → 170 | 102 → 105 | 141 → 145 | 69 → 70 |
| 20 | boss | 125,9 | 127,0 | 129 → 130 | 153 → 154 | 127 → 128 | 81 → 81 | 176 → 178 | 65 → 66 |

\* Różnica z szumu przeszukiwania; sprawdzone parami na stałym planie (tabela niżej).

**Pary na stałym planie (te same ziarna) [M]:**

| Poz / wariant | Plany „dziś”: stare → nowe zasady (pula 6 / pula 5) | Plany „nowe”: stare → nowe zasady |
|---|---|---|
| 5 / 1 | 44,2 → 44,2 / 44,2 | 41,8 → 44,3 |
| 5 / boss | 37,4 → 37,5 / 37,5 | 34,8 → 37,6 |
| 8 / 1 | 59,9 → 59,9 / 59,9 | 58,3 → 58,5 |
| 8 / 3 | 95,4 → 95,6 / 95,7 | 105,9 → 106,6 |
| 8 / boss | 48,0 → 48,0 / 48,0 | 53,2 → 55,0 |
| 12 / 1 | 107,7 → 107,9 / 108,1 | 107,7 → 107,9 |
| 12 / 3 | 169,2 → 169,5 / 170,1 | 166,1 → 166,9 |
| 20 / 1 | 132,3 → 133,0 / 133,0 | 130,2 → 130,4 |
| 20 / 3 | 210,4 → 211,2 / 212,0 | 212,8 → 213,0 |

**Wniosek [M]:**
- Przy kości Nk4 nowe rodziny przesuwają obrażenia własne AT o **0…+1%** przy tej samej grze.
- Wyjątek: poz. 5–8 przy 1 celu i bossie, do **+5–8%**. Tam model gra Ukłon i zaraz po nim Deszcz z Porażeniem, a Ukłon zeruje dopłatę (pkt 3).
- Względem baz nic nie przekracza progów, które już mamy. Nowe efekty są wymianą w obrażeniach (sidegrade). Siła pakietu jest w karze KP i upuszczeniu broni, a tego model obrażeń AT nie widzi.
- Ograniczenie modelu: w walce 4 rund Korozja i Porażenie prawie nie wychodzą ponad poziom I. Kubek skacze o poziom przy 5 turach. Kość wyższych poziomów zmienia więc wynik tylko w długich walkach, z Bisem i w tikach detonacji Prestiżu.

## 2. Obrażenia tików i efekty dodatkowe (pkt 1 zadania)

### 2.1 Wartość kary KP Korozji

| Poziom postaci | AT sam, na −1 KP celu [M] | 1 sojusznik walczący wręcz lub z łuku bije ten cel, na −1 KP [S] | Tik 1k4 dla porównania |
|---|---|---|---|
| 5 | +2,0 obr./turę | +2,9 | 2,5 |
| 8 | +3,1 | +3,7 | 2,5 |
| 12 | +4,0 | +6,1 | 2,5 |
| 20 | ok. +1–2 (przewaga, krytyki 19–20) | +10,2 | 2,5 |

- **[M] AT sam:** para „kara KP włączona / wyłączona” na stałym planie z Korozją nakładaną jako pierwsza. Średnia kara przy ataku AT wynosiła 0,6 KP (Korozja I przez ok. 60% tur), a przyrost był od +0,8 do +2,6 obrażeń na turę. Wynik przeliczony na −1 KP.
- **[S] Sojusznik:** każde −1 KP to +5 pkt proc. trafień. Przy trafialności ok. 60% daje to +8,3% obrażeń z rzutów ataku. Sojusznik = baza „Wojownik łucznik” z `docs/BAZY_PORÓWNAWCZE.md` (35,1 / 44,7 / 72,7 / 122,0) bijąca w ten sam cel. Czarujący z rzutem obronnym nie zyskuje nic.
- **Wniosek:** już Korozja I (−1 KP) jest warta mniej więcej tyle co jej tik dla samego AT. Z sojusznikiem bijącym ten cel jest warta 2–5 razy więcej. Przy tej samej kości Korozja byłaby najlepszym wyborem rodziny w każdej sytuacji.

### 2.2 Wartość upuszczenia broni przez Porażenie [S]

Założenia:
- Rzut obronny na Kondycję (jak Heat Metal, `Shared Spell_Target.txt:4822-4823`) przeciw ST 8 + biegłość + Cha (jak Przebicie, `PIERCING_SAVE_DC_BASE`).
- Modyfikator rzutu wroga 2/2/3/5, boss +3.
- 70% wrogów z bronią. Upuszczenie zabiera 50–100% obrażeń jednej tury (środek 75%), bo podniesienie lub walka bez broni zależy od SI.
- 30% wrogów bez broni dostaje utrudnienie na 1 turę, czyli −35% obrażeń.
- Obrażenia wroga na turę: 10/15/22/35, boss 25/35/50/80.

| Poz | ST | Szansa porażki (boss) | Zapobiegnięte obrażenia wroga na 1 rzut obronny (boss) |
|---|---|---|---|
| 5 | 14 | 55% (40%) | 3,5 (6,3) |
| 8 | 14 | 55% (40%) | 5,2 (8,8) |
| 12 | 16 | 60% (45%) | 8,3 (14,2) |
| 20 | 19 | 65% (50%) | 14,3 (25,2) |

Dla porównania 1 Trik to w modelu ok. 5–8 obrażeń AT na poz. 5–8 i 8–15 na poz. 12 [M]. To różnica wyników przy dopłacie 0 i +1 na tym samym planie, podzielona przez liczbę dopłat. Jeden rzut obronny na użycie jest więc wart ok. 0,6–1 Trika, a przy bossie ok. 1–1,5 Trika.

**Warunek wyceny:** rzut obronny raz na cel na jedno użycie skilla, przy nałożeniu lub podniesieniu poziomu przez skill, **nie przy tiku**. Gdyby rzut był przy każdym tiku albo przy każdej strzale Deszczu:
- Porażenie V (4 tury) dawałoby 4 rzuty, czyli praktycznie stałe rozbrojenie.
- Deszcz z Porażeniem dawał w modelu ok. 2,7 nałożenia Porażenia na użycie przy 3 celach, a przy 1 celu ok. 1.

### 2.3 Rekomendacja kości tików

| Rodzina | Tik I/II/III/IV/V (średnia) | Efekt dodatkowy | Klucz `balans.json` |
|---|---|---|---|
| Krwawienie, Trucizna, Rozżarzenie (dziś) | 1k4…5k4 (2,5/5/7,5/10/12,5) | – | `DOT_DIE` (4) |
| **Korozja (rekomendacja)** | **1k4/1k4/2k4/2k4/3k4** (2,5/2,5/5/5/7,5): liczba kości = wartość kary KP | KP −1/−1/−2/−2/−3 | `DOT_DIE_CORROSION` = 4, `DOT_DICE_CORROSION` = [1, 1, 2, 2, 3] |
| **Porażenie (rekomendacja)** | **1k4…5k4** jak pozostałe | upuszczenie broni / utrudnienie 1 turę | `DOT_DIE_SHOCK` = 4 (domyślnie jak `DOT_DIE`) |

Uzasadnienie:
- **Korozja płaci za karę KP kośćmi od poziomu II.** Poziom I zostaje 1k4, bo k4 to najmniejsza kość obrażeń w danych gry. Vanilla nie ma `DealDamage(1d2/1d3)`, ale ma stałe obrażenia, np. `DealDamage(1,Acid)`.
- W walce 4 rund model nie widzi różnicy między Nk4 a [1,1,2,2,3]: 0,0 obrażeń na turę [M], bo Korozja rzadko wychodzi ponad poziom I. Zmiana działa więc w długich walkach, z Bisem i w detonacji, czyli tam, gdzie kara −2/−3 KP jest najsilniejsza.
- **Porażenie płaci za upuszczenie broni Trikiem** (pkt 3), więc kość zostaje.

**Wariant alternatywny:**
- (a) Korozja ze stałymi obrażeniami równymi karze KP (1/1/2/2/3 kwasu). To słabsza wersja, która wyrównuje także poziom I.
- (b) Korozja Nk4 jak pozostałe. Najprostsze, ale Korozja staje się najlepszą rodziną (pkt 2.1).

## 3. Detonacja Prestiżu (pkt 2 zadania)

### 3.1 Tiki detonacji nowych rodzin

- Tiki detonacji mają **tę samą kość co tik rodziny**: `AT_DETO_TICK_<RODZINA>_n` = n × k4, gdzie n = kości poziomu × pozostałe tury. Wtedy detonacja daje dokładnie wszystkie pozostałe tiki naraz.
- Przy rekomendacji Lua `Detonator.DOTS` musi brać liczbę kości z `DOT_DICE_CORROSION` zamiast numeru poziomu.
- Dziś `TICK_FAM` w `Mechanics/Detonator.lua:36` zna tylko BLEED/POISON/BURN. Trzeba dopisać `CORROSION` i `SHOCK`.

| Przykład | Nk4 | Rekomendacja |
|---|---|---|
| Korozja III, 3 tury | 9k4 (22,5) | 6k4 (15) |
| Korozja V, 4 tury | 20k4 (50) | 12k4 (30): statusy `_1.._12` wystarczą |
| Porażenie V, 4 tury | 20k4 (50) | 20k4 (50), bez zmian (statusy `_1.._20` są) |

Udział w modelu [M]: kości detonacji nowych rodzin to 0,1–0,6 na walkę, czyli najwyżej ok. 1,5 obrażenia na walkę. Wybór kości detonacji nie przesuwa balansu.

### 3.2 Częstotliwość Prestiżu („3 różne rodziny DoT z 5”)

| Poz / wariant | Użycia Prestiżu na walkę: dziś → nowe (Przebicie 6 / 5 rodzin) [M] | Detonowane debuffy na cios [M] |
|---|---|---|
| 12 / 1 | 0,45 → 0,42 / 0,45 | 3,29 → 3,53 |
| 12 / 3 | 0,98 → 0,94 / 0,99 | 3,18 → 3,26 |
| 12 / boss | 0,25 → 0,25 / 0,26 | 3,23 → 3,35 |
| 20 / 1 | 1,55 → 1,55 / 1,55 | 3,00 → 3,16 |
| 20 / 3 | 1,98 → 1,96 / 2,03 | 3,65 → 3,76 |

- **Częstotliwość bez zmian [M].** Gracz sam wybiera wariant Rozdania, a obecna reguła i tak liczy 3 rodziny. Zguby model i dziś nie używa do gotowości.
- **Moc ciosu rośnie:** każda dodatkowa grupa na celu to +2k10 (+11). W modelu średnio +0,1–0,25 grupy, czyli +1–3 obrażenia na cios.
- **Sufit ciosu rośnie [S]:** dziś najwyżej 5 grup (3 DoT + Zguba + Powalenie) = 10k10 (55). Po zmianie 7 grup (5 DoT + Zguba + Powalenie) = 14k10 (77). Okaleczenie, gdyby się liczyło, dawałoby 8 grup i przekroczyło 7 statusów `AT_DETO_D10_*`. Sufit wymaga celowego układania 5 rodzin, w walce 4 rund rzadkie.
- **Losowanie w Przebiciu [S]:** średnia liczba udanych losowań do 3 różnych rodzin liczących się do gotowości:
  - dziś (pula 4 ze Zgubą, Zguba się liczy): 4,33;
  - nowe zasady, pula 6 (rejestr ze Zgubą, Zguba się nie liczy): 4,70, czyli wolniej;
  - nowe zasady, pula 5 (bez Zguby): 3,92.
- **Deszcz z samym Porażeniem** to 1 rodzina zamiast 2, więc do gotowości Prestiżu jest słabszy niż mieszanki.
- **Rekomendacja:** pula Przebicia = 5 rodzin DoT (bez Zguby), zgodnie z „Zguba się nie liczy”. Wariant alternatywny: zostawić Zgubę w puli dla jej efektu (rzuty obronne), kosztem nieco wolniejszego Prestiżu z Przebicia.
- **Okaleczenie poza liczeniem obrażeń ciosu:** dziś `Detonator.M.GROUPS` liczy każdy status z `myDebuffs` (`Detonator.lua:86-100`, statusy spoza rodzin: linia 98). Samo wyłączenie z `READY_GROUPS` nie wystarczy.

## 4. Koszt w Trikach (pkt 3 zadania, pakiet C pkt 3a)

| Wariant | Dziś | Propozycja | Klucz |
|---|---|---|---|
| Rozdanie: Krwawienie/Trucizna/Rozżarzenie/Zguba | `COST_LACERATING` (1) | bez zmian | – |
| **Rozdanie z Korozją** | – | **1, jak pozostałe warianty** | `COST_LACERATING` |
| **Rozdanie z Porażeniem** | – | **2** (1 + 1) | `COST_SHOCK_EXTRA` = 1 (wariant: `COST_LACERATING_SHOCK` = 2) |
| Deszcz: 3 mieszanki | `COST_VOLLEY` (2) | bez zmian | – |
| **Deszcz z Porażeniem** | – | **3** (2 + 1) | `COST_SHOCK_EXTRA` (wariant: `COST_VOLLEY_SHOCK` = 3) |

Uzasadnienie liczbowe:
- **+1 Trik ≈ wartość jednego rzutu obronnego na upuszczenie.** Kosztuje 5–15 obrażeń AT [M], a rzut obronny daje 3,5–14 zapobiegniętych obrażeń wroga, przy bossie 6–25 [S].
- **Model z dopłatą 0/+1/+2 [M]:** przy +0 sięga po K/Q częściej (L5: K 1, Q 2,2 na walkę). Przy +1 i +2 prawie wyłącznie przez Ukłon (Q 1,0 na walkę). Dopłata +1 na stałym planie kosztuje 2–2,5 obrażenia na turę przy 1 celu (poz. 5–12) i 7,7 przy 3 celach (poz. 12, K i Q w jednej walce). Wybór Porażenia jest wtedy decyzją „płacę za kontrolę”, a nie darmową wymianą.
- **Korozja bez dopłaty**, bo płaci kośćmi (pkt 2.3).
- **Wariant alternatywny dla Deszczu:** +2 (koszt 4), jeśli rzut obronny ma być przy każdej strzale albo Deszcz ma rozbrajać kilka celów naraz. Przy 3 celach to do 3 rzutów obronnych na użycie, czyli 2–3 Triki wartości [S].

**Do decyzji autora: Ukłon a dopłata.** Model gra Ukłon i zaraz po nim Deszcz z Porażeniem za darmo (plany `BQ…` na poz. 5–8), bo Ukłon zeruje cały koszt. Do wyboru:
- (a) zostawić, bo to nagroda za Bis;
- (b) Ukłon zeruje tylko koszt bazowy, a dopłata Porażenia zostaje (`ModifyUseCosts Replace` na 1 dla wariantów z Porażeniem).

Technicznie dziś koszt jest na kontenerze (`at_registry.json` → `koszt` skilla). Model offline (`scen.lua` `S.cost`) i dopłata Szybkich sztuczek czytają koszt korzenia, więc wariant z innym kosztem wymaga pola kosztu na wariancie w rejestrze. Do wdrożenia, VERIFY: czy pasek pokazuje koszt wariantu.

## 5. Okaleczenie (pkt 4 zadania, krótko) [S]

- −50% ruchu na 1 turę (z Bisem 2), nakładane przez Gwóźdź i Przebicie. Model obrażeń tego nie liczy.
- **Obrona:** wróg walczący wręcz z 9 m ruchu ma 4,5 m. Łucznik oddalony o więcej niż ok. 5 m zyskuje turę bez ciosów tego wroga. Około 0,3–0,5 tury obrażeń jednego wroga na nałożenie (3–17 obrażeń wroga na poz. 5–20), jeśli wróg jest wręcz i daleko. Przeciw strzelcom i czarującym prawie nic.
- **Przebicie:** Powalenie już zjada połowę ruchu na wstanie, więc Okaleczenie z tego samego strzału częściowo się dubluje.
- **Ukryta wartość:** Okaleczenie jest „moim debuffem” (status `AT_`). Włącza Moc i Asa w rękawie na celu bez innych debuffów. Liczone w grupach Prestiżu dawałoby +2k10 (+11) na cios. Dlatego musi być wyłączone także z `Detonator.M.GROUPS` (pkt 3.2).
- **Kosztu nie zmieniać.** Wartość to ok. 0,3–0,6 Trika w walkach z wrogami walczącymi wręcz, a koszt Gwoździa (2) i Przebicia (2) już obejmuje efekt.
- `AIMED_SLOW_PERCENT` (50) to dziś spowolnienie Gwoździa. Jeśli Okaleczenie je zastępuje, jeden klucz `MAIMED_SLOW_PERCENT` = 50 i `MAIMED_TURNS` = 1 (Bis: +1 z kubka) zamiast dwóch.

## 6. Rekomendacja w skrócie (nowe klucze `balans.json`)

| Klucz | Wartość | Alternatywa |
|---|---|---|
| `DOT_DIE_CORROSION` | 4 | – |
| `DOT_DICE_CORROSION` | [1, 1, 2, 2, 3] | stałe 1/1/2/2/3 kwasu albo [1, 2, 3, 4, 5] |
| `CORROSION_AC_PENALTY` | [-1, -1, -2, -2, -3] (decyzja autora) | – |
| `DOT_DIE_SHOCK` | 4 (Nk4 jak pozostałe) | – |
| `COST_SHOCK_EXTRA` | 1 (Rozdanie 2, Deszcz 3) | Deszcz +2 przy rzucie obronnym na każdą strzałę |
| `SHOCK_SAVE_DC_BASE` | 8 (ST 8 + biegłość + Cha, Kondycja) | wspólny z `PIERCING_SAVE_DC_BASE` |
| `SHOCK_DISADV_TURNS` | 1 | – |
| `MAIMED_SLOW_PERCENT` | 50 | wspólny z `AIMED_SLOW_PERCENT` |
| `MAIMED_TURNS` | 1 | – |

Warunki, od których zależy wycena:
1. Rzut obronny na upuszczenie raz na cel na użycie skilla, nie przy tiku.
2. Pula Przebicia bez Zguby.
3. Okaleczenie poza `READY_GROUPS` i `GROUPS` Prestiżu.
4. Tiki detonacji z tą samą kością i liczbą kości co tik rodziny.
5. Decyzja „Ukłon a dopłata Porażenia”.

## 7. Pliki i odtworzenie

- Kopia i skrypty (poza repo):
  - `C:\Users\piotr\AppData\Local\Temp\claude\s\755040250434\scratchpad\patch_copy.py` (łatka rejestru i statów kopii);
  - `...\scratchpad\repo\tools\offline\balans_v7x.lua` (model z K/Q, karą KP i instrumentacją);
  - `...\scratchpad\run_x.py` (przeszukiwanie, konfiguracje A–G);
  - `...\scratchpad\run_fixed.py` (pary na stałym planie);
  - wyniki `...\scratchpad\out_*.json`, `fx_*.json`, `log_*.txt`.
- Konfiguracje: A dziś; B nowe +1; C +0; D +2; E Korozja nakładana jako pierwsza; F bez kary KP; G Przebicie z 5 rodzin. Wszystkie: poz. 5/8/12/20, warianty 1/3/boss, n = 100. Pary: n = 300.
