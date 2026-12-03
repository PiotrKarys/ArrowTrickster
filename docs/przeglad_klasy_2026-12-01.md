# Przegląd klasy 1–20 po pakiecie „balans v2 + rdzeń” (2026-12-01)

**Uwaga: stan sprzed rund 3–4.** Po rundzie 4 dodatkowo: Detonator raz na walkę, 2k10 za debuff bez limitu, bez rang i przeskoku; Salwa bez ułatwienia; Piercing 2 rangi; poz. 19 pusty. Po rundzie 3 (`decyzje_i_zmiany.md`, ostatni wpis z 2026-12-01; `docs/projekt_balans_v2.md` v3): Evasion na 1, Umbral Sentinel na 7 (ranga II), Szybka ręka na 4, Detonator na 10 za 1 Trick bez akcji, Sentinel III i Znikający łucznik znerfione, zwykły atak +1 Trick.

Na polecenie autora: rozkład skilli i pasywek, obrażenia, ryzyka, błędy, słabości, możliwości. Stan = dane po pakiecie 5 + wszystkie decyzje z 2026-12-01 (`docs/projekt_balans_v2.md`, jeszcze niewdrożone). Źródła: `Progressions.lsx` (dane), koncept v6 pkt 3–6, model `tools/balance_model.py`.

## 1. Co dochodzi na którym poziomie

| Poz. | Pula Tricków* | Skille | Pasywki / rangi |
|---|---|---|---|
| 1 | 2 (+1 z cech) | Lacerating I | Moc 1k4, Umbral Sentinel I (postawa) |
| 2 | | Salwa I, Umbral Step I | Tarcza ze sztuczek, średni pancerz |
| 3 | | Szybka ręka I | **Tempo I (+3 / +2)**, Showman |
| 4 | | Echo I | **Szybkie sztuczki**, Ace, feat |
| 5 | 4 | Splitting, Aimed I | drabinka zwrotów, Moc 2k4 |
| 6 | | rangi II: Lacerating, Salwa, Echo, Aimed, Umbral Step, Szybka ręka | Sentinel II |
| 7 | | | Cienisty łucznik, Evasion |
| 8 | | Piercing (od razu ranga II) | feat |
| 9 | 6 | Teleporting Shot | Znikający łucznik, Moc 3k4 (maks.) |
| 10 | | | **Tempo II: +2 / +1 i +3 m ruchu** (zamiast +1 akcji) |
| 11 | | rangi III: Lacerating, Salwa, Echo, Aimed, Umbral Step, Szybka ręka, Piercing; **Detonator I** (akcja bonusowa) | |
| 12 | | | Fabled Huntress (krytyk −1), feat — rdzeń kompletny |
| 13 | | | Sentinel III |
| 14 | | | Przepływ (Tempo +3 / +2) |
| 15 | | Detonator II | Długi pokaz (debuffy 3 tury) |
| 16 | | | Rozpęd (dopłaty 1/1/2/4/8, przyspieszony skill −1k8) |
| 17 | 8 | | Ostatni trik |
| 18 | | | Wielki pokaz |
| 19 | | Detonator III | |
| 20 | | Wielki finał | |

\* Pula = z poziomu + (mod Dex + mod Cha) / 4. W modelu (Dex 16 → 20, Cha 16 → 18): 3 / 5 / 8 / 10 na poz. 1 / 5 / 9 / 17.
Zawsze 1 akcja. Featy: 4, 8, 12 (16 usunięty).

## 2. Co robią i ile zadają
Średnie obrażenia **jednego trafienia** w cel z Twoim debuffem (czyli z Mocą). Założenia modelu: długi łuk 1k8, Dex 16 → 18 (4) → 20 (8), Cha 16 → 18 (12), łuk +0/+1/+2/+3 (1/5/9/12), Moc maks. 3k4. Szansa trafienia: KP 13/14/15/16.

| Skill (koszt) | Co robi | 1 | 5 | 9 | 12 | 16 | 20 |
|---|---|---|---|---|---|---|---|
| **Lacerating** (1, bez zwrotu) | broń + Dex + Moc, 1 lekki debuff do wyboru (k20 od 7). II: na celu z innym debuffem od razu II. III: przedłuża Twoje debuffy o 1 turę | 10 | 14 | 19 | 20 | 20 | 20 |
| **Salwa** (1) | strefa 4 m (III: 6 m), sama kość broni + Moc (I: połowa), zestaw 2 debuffów na każdego | 7/cel | 8 | 14 | 15 | 15 | 15 |
| **Echo** (1) | jak Lacerating, bez debuffu; w następnej turze powrót 50/75/100% (broń + Dex), odświeża i wzmacnia debuffy; III: wybuch 4 m | — | 14 + 5 | 19 + 9 | 20 + 12 | 20 + 12 | 20 + 12 |
| **Splitting** (1 + skoki 1/2/2/0) | łańcuch do 5 celów (9 m), −2 obrażeń, skoki z połową Mocy, roznosi 1 debuff + Okulawienie | — | 12 / 10 | 17 / 12 | 18 / 13 | 18 / 13 | 18 / 13 |
| **Aimed** (2, raz na turę, 3 m ruchu) | broń + poziom + 2× Dex + 2k8/3k8/4k8 + Moc; I–II unieruchamia strzelca | — | 32 | 46 | 55 | 59 | 63 |
| **Piercing** (2) | linia 20 m, bez rzutu na trafienie; broń + **Dex** + Moc każdemu; rzut na Siłę: debuff + powalenie (III: przygwożdżenie) | — | — | 19/cel | 20 | 20 | 20 |
| **Teleporting** (2, raz na turę) | przenosi wroga lub sojusznika, bez obrażeń | | | | | | |
| **Detonator** (0, akcja bonusowa, +1 Trick) | teleport + sztylet, zawsze trafia; 2 kości na debuff (k6/k8/k10, limit 2/3/4) + Moc + **wszystkie pozostałe tiki DoT-ów**; czyści debuffy; III przeskakuje | — | — | — | 22 (+tiki) | 26–34 | 30–52 |
| **Umbral Step** (akcja bonusowa; II/III: +2/+3 Tricki) | teleport 18/21/24 m | | | | | | |
| **Umbral Sentinel** (2; II: 4; III: 2/3/6/10/15 na rundę) | anuluje atak wroga na sojusznika | | | | | | |
| **Szybka ręka** (akcja bonusowa, raz na walkę) | +mod Cha Tricków; II: +1k4 do trafienia drużynie | | | | | | |
| **Wielki finał** (akcja bonusowa, raz na walkę) | 4 przyspieszenia bez dopłaty i bez kary Rozpędu | | | | | | |

Szansa trafienia (bez Show / z Show = + mod Cha): poz. 1: 65/80%, 5: 75/90%, 9: 85/95%, 12+: 85–95%.
Tik DoT-a (Krwawienie, Toksyna, Rozżarzenie): 1k4 (I) / 2k4 (II) na turę, 2 tury (od 15: 3).
Lekkie debuffy: Krwawienie, Toksyna (utrudnienie na ataki), Rozżarzenie, Niedola (−1k4 do ataków i rzutów obronnych), Okulawienie (−3/−6 m), Odsłonięcie (+1 do trafienia). Ciężki: przewrócenie.

**Średnio na turę (model, 1 cel, 4 tury):**

| Poz. | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 19 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| AT | 6,6 | 6,6 | 8,5 | 29,6 | 37,3 | 44,3 | 48,9 | 60,7 | 57,0 | 75,6 | 77,4 | 79,1 | 97,2 | 105,6 | 99,8 | 124,8 | 131,9 | 159,0 |
| % najlepszej topki bez Haste | 84% | 59% | 68% | 103% | 77% | 92% | 88% | 102% | 90% | 109% | 107% | 102% | 125% | 136% | 128% | 130% | 135% | 130% |

## 3. Słabości
1. **Poz. 1–3 (59–84%) — najsłabszy punkt klasy.** 1 akcja, pula 3, Lacerating bez zwrotu, bez Tempo (1–2) i bez Szybkich sztuczek (do 3). W praktyce: 3 skille na walkę, potem zwykły atak. Showman na 3 nie ma czego liczyć (1 skill na turę). Gracz w Akcie 1 nie zobaczy filaru klasy („spam skilli”) aż do 4.
2. **Poz. 5 (77%):** topki dostają Dodatkowy atak, AT nie. Wyrównuje się na 6.
3. **Poz. 10 (90%):** Tempo traci +1, Detonatora jeszcze nie ma; tury 2–4 to głównie Aimed.
4. **Rytm „nova i susza”:** 1. tura 2–3× mocniejsza od kolejnych (poz. 12: 140 / 56 / 63 / 50). Długie walki (bossy) bolą bardziej niż 4-turowe.
5. **MAD:** Dex (trafienie, obrażenia, pula) i Cha (Show, Szybka ręka, ST powalenia, pula). Featy idą w cechy, mało miejsca na Sharpshootera.
6. **Typy obrażeń DoT-ów:** Trucizna (Toksyna) i ogień mają częste odporności (nieumarli, demony, żywiołaki). Tiki z Detonatora i Moc (Force) tego nie zmieniają.
7. **Melee:** Detonator zostawia postać przy celu (bez powrotu), łucznik z lekkim/średnim pancerzem kończy turę w zwarciu. Ratują: Umbral Step (ta sama akcja bonusowa co Detonator!), Znikający łucznik, Evasion.

## 4. Gdzie może być za mocno (OP)
1. **Grupy (model ich nie liczy):** Salwa za 1 Trick = 15 × 3–4 cele + 2 debuffy na każdym → każdy cel „gotowy do detonacji”; Splitting roznosi; Echo III wybucha; Piercing w linii. Na grupach AT może być 1,5–2× powyżej modelu.
2. **Detonator 15–20:** tiki DoT-ów × Długi pokaz (3 tury) × Lacerating III (+1) = do 4 tur × 2k4 × 3 DoT-y ≈ +60 na jednym ciosie, a III przeskakuje. 1. tura na 20 ≈ 330.
3. **Wielki finał (20):** 4 darmowe przyspieszenia bez kary + Splitting + Detonator III. Celowe, ale to jedna tura ≈ 2,5× topki.
4. **Umbral Sentinel III (13+):** anuluje atak bossa za 2 Tricki raz na rundę (kolejne drożej). Przeciw jednemu mocnemu wrogowi to bardzo silna obrona drużyny.
5. **Znikający łucznik + Evasion:** reakcja za 1 Trick po każdym trafieniu = niewidzialność + odskok; wróg traci cel, AT ma ułatwienie na następny strzał.
6. **Fabled Huntress z łukami DA:** krytyk od 18, krytyk = szczebel drabinki (akcja!). Z dobrym sprzętem drabinka może dawać +1 akcję prawie co turę.
7. **Sprzęt Aktu 3:** model jest bez przedmiotów „przy trafieniu”; klasa z wieloma trafieniami na turę (spam) zyskuje na nich bardziej niż topki z 2–3 atakami.

## 5. Ryzyka i możliwe błędy (techniczne)
- **Pakiet balans v2:** usunięcie zwrotu Laceratinga ze wszystkich wariantów (I/II/III × 7), Splitting `AT_Tricks:1` we wszystkich wariantach kosztu (G7: dwa `UnlockSpellVariant` tego samego spella = crash), ujemna kość w Rozpędzie (VERIFY), `GetStatusTurns` o 1 za dużo przy tikach (VERIFY), `PassivesRemoved` Tempo I na 10 i synchronizacja save'a (automat tylko dodaje).
- **Umbral Sentinel I na poz. 1–2 bez kosztu ukrytego:** karą Sentinela I/II jest utrata Tempo, a na 1–2 Tempo nie ma. Na 1–2 Sentinel kosztuje tylko 2 Tricki (z 3).
- **Szybka ręka na 3 bez Szybkich sztuczek:** +mod Cha Tricków przy 1 akcji na turę słabo się przydaje (nie ma ich jak wydać w tej samej turze).
- **Zaległe VERIFY z P5** (`docs/STAN_PROJEKTU.md`): zasięg Detonatora 30 m, `DamageBonus(CharismaModifier)` Wielkiego pokazu, lista postaci do przeskoku III, biegłość w sztyletach na starej postaci.
- **Detonator wymaga sztyletu w slocie melee** — bez niego skill znika z rotacji (gracz może nie wiedzieć).
- **Model:** chciwy, 1 cel, bez ruchu, bez zachowania wroga i odporności; ±10–15%. Liczby to kierunek, nie pomiar.

## 6. Możliwości (do decyzji autora, nie propozycje do wdrożenia)
**Early game 1–3** (autor rozważa): problemem jest brak budżetu, nie brak skilli. Kierunki:
- **A. Tańszy start:** pierwszy skill w każdej walce za 0 Tricków (pasywka 1–3, potem znika albo zostaje). Mała zmiana, wyraźny efekt w 1. turze.
- **B. Zwykły atak jako builder na 1–2:** zwykły atak daje +1 Trick (tylko do poz. 2, przed Tempo). Uczy pętli „buduj → wydaj”, ale kłóci się z filarem „bez zwykłych strzałów”.
- **C. Większa pula na 1–3:** +1 Trick puli (3 → 4). Najprostsze, ale tylko o 1 skill więcej na walkę.
- **D. Szybkie sztuczki „mini” na 3:** jedno przyspieszenie na turę za 2 Tricki (bez rosnącej dopłaty), pełne od 4. Daje Showmanowi sens na 3.
- **Poz. 10:** Tempo II (+3 m) jest mało widoczne; miejsce na drobny bonus utility, jeśli w grze poziom będzie „pusty”.
- **Grupy:** jeśli test pokaże przewagę na grupach, dźwignia to Salwa bez Mocy na celach 2+ albo 1 zestaw na randze I.
- **Odporności DoT-ów:** Detonator może zadawać tiki jako Force (jednolicie) zamiast typem debuffu — prostsze i odporne na odporności (zmiana decyzji „każdy swoim typem”, tylko jeśli autor chce).
