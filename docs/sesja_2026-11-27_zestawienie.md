# Zestawienie AT vs vanilla (2026-11-27, rundy 1–6)

Kontekst i research: `claude/sesja_2026-11-27_balans_obrazen.md` (w projekcie claude.ai). Plan: 1 odniesienie vanilli, 2 modyfikatory, 3 rdzeń, 4 pula, 5 pasywki, 6 bilans + „do konceptu”.

> Kopia z projektu claude.ai „baldurs gate 3” (`claude/sesja_2026-11-27_zestawienie.md`), wrzucona na dysk 2026-11-28. Status: materiał roboczy; decyzje z niego **jeszcze nie są w koncepcie v5**. Plan wprowadzenia: następna sesja.

## Runda 1: odniesienie z vanilli (pojedynczy cel, obrażenia na turę)
Założenia wspólne (model, nie playtest): główna cecha 18/20/20, biegłość +3/+4/+4, broń +1/+2/+3, KP wroga 14/15/16 (poz. 5/9/12; potwierdzone tylko KP 16 Steel Watchera). Krytyk 5%, kości ×2. Bez przedmiotów przy trafieniu.

Zasady z bg3.wiki: Fighter Extra Attack 5 / Improved Extra Attack 11 (3 ataki); Hunter's Mark +1k6 na trafienie bronią; Sharpshooter −5/+10; Rogue Sneak Attack 3k6/5k6/6k6 (poz. 5/9/11), raz na turę, przy ułatwieniu; Thief Fast Hands +1 akcja bonusowa (poz. 3); Paladin Extra Attack 5, Divine Smite 2k8 + 1k8 za poziom slotu (maks. 5k8), Improved Divine Smite +1k8 do ataków melee od 11; Monk Extra Attack 5, Flurry 2 ciosy za 1 Ki, kość 1k6 (3) / 1k8 (9); Eldritch Blast 1k10 na promień, 2/3 promienie od 5/10, Agonizing +Cha; Fire Bolt 1k10/2k10/3k10 od 1/5/10; Haste: pełna dodatkowa akcja, koncentracja, potem Lethargic na 1 turę.

| Klasa (build) | poz. 5 | poz. 9 | poz. 12 |
|---|---|---|---|
| Fighter łuk (Archery) | 16,6 | 22,3 | 36,3 |
| **Fighter łuk + SS (odniesienie)** | **23,8** | **30,5** | **47,9** |
| Fighter + SS, tura z Action Surge / z Haste | 47,7 | 61,1 | 95,8 |
| Fighter + SS + Haste + Action Surge (szczyt gry) | 71,5 | 91,6 | 143,8 |
| Ranger łuk + Hunter's Mark | 22,9 | 29,3 | 31,2 |
| Ranger łuk + HM + SS | 28,4 | 35,8 | 37,2 |
| Rogue Thief, 2 ręczne kusze (Sneak Attack w 60% tur) | 19,9 | 29,3 | 33,9 |
| Paladin, miecz dwuręczny, bez smite | 18,7 | 24,5 | 33,9 |
| Paladin, tura z 2 smite (najwyższe sloty) | 39,0 | 55,1 | 64,5 |
| Monk Open Hand, 4 ciosy | 26,2 | 34,5 | 32,4 |
| Warlock EB + AB | 13,8 | 16,3 | 22,9 |
| Warlock EB + AB + Hex | 19,1 | 21,9 | 30,7 |
| Sorcerer Draconic, Fire Bolt | 8,2 | 12,6 | 15,9 |
| **AT pełna tura (v5)** | **22,7** | **48,6** | **71,1** |
| AT floor | — | — | 51,1 |

Wnioski:
- Sustained (co turę) w vanilli na poz. 12: 23–48. AT w pełnej turze 71, floor 51: powyżej każdej klasy vanilli w turze bez zasobów.
- Tury z zasobami: Action Surge / Haste ~96, paladin z 2 smite ~65, szczyt (Haste + Action Surge) ~144. AT 71 jest pomiędzy.
- Poz. 5: AT 22,7 = średnia vanilli (monk 26, ranger z SS 28). Nie w topce.
- Poz. 9: AT 48,6 = drugi po turze z Action Surge (61).
- Pominięte: czary z slotów i AoE (Fireball, Chain Lightning itd.) — model tylko pojedynczego celu.

## Runda 2: wspólne modyfikatory (stan ustalony, v5 + część 2)
Założenia statystyk: point buy Dex 17 / Cha 16; featy 4/8/12/16 jako premie do cech (Dex 18 na 4, 20 na 8; Cha 18 na 12, 20 na 16). Łuk +0/+1/+2/+3 (poz. 1/5/9/12+). KP 13/14/15/16 (poz. 1/5/9/12+, wrogowie po 12 zostają z Aktu 3).

### Trafienie
- Rzut: k20 + biegłość + mod Dex + premia łuku.
- Kaganiec: −1 na poz. 1–4. Kary broni: kusza −1, broń melee w slocie −2, sztylet 0.
- Show (od poz. 3): 2., 3., 4. skill w turze +mod Cha. Po 4. skillu sojusznicy w 6 m +1.
- Ace (od 4): po pudle ułatwienie na następny atak w ten sam cel.
- Szybka ręka II (od 6): ty i sojusznicy w 6 m +1k4 przez 2 tury, raz na walkę.
- Aimed: −1 na randze I (poz. 4–5), 0 od 6.
- Ostatni trik (17): start tury z 0 Tricków → 1. skill z ułatwieniem.
- Krytyk: 20; Fabled Huntress (12): 19–20 (z łukiem DA 18–20).

| Poz. | biegł. | Dex | Cha | łuk | premia 1. skill | premia 2.+ | KP | traf. 1. | traf. 2.+ | traf. z Ace |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | +2 | +3 | +3 | +0 | +4 (z −1) | +4 (bez Show) | 13 | 60% | 60% | 84% |
| 5 | +3 | +4 | +3 | +1 | +8 | +11 | 14 | 75% | 90% | 94% |
| 9 | +4 | +5 | +3 | +2 | +11 | +14 | 15 | 85% | 95% | 98% |
| 12 | +4 | +5 | +4 | +3 | +12 | +16 | 16 | 85% | 95% | 98% |
| 16 | +5 | +5 | +5 | +3 | +13 | +18 | 16 | 90% | 95% | 99% |
| 20 | +6 | +5 | +5 | +3 | +14 | +19 | 16 | 95% | 95% | 100% |

### Obrażenia jednego skilla
- Wzór: kość broni (łuk 1k8) + mod Dex + premia łuku (założenie: `DealDamage(MainRangedWeapon)` ją wlicza) + Moc (cel z twoim debuffem; model: 75% trafień).
- Moc: 1k4 / 2k4 / 3k4 / 4k4 (poz. 1 / 5 / 9 / 13). Połowa Mocy: 1k4 / 1k4 / 1k4 / 2k4 (Salwa I, skoki Splittinga, cele poboczne Echa III).
- Krytyk: wszystkie kości ×2, modyfikatory raz.
- Wielki pokaz (18): po 4. skillu każdy kolejny różny skill +mod Cha do obrażeń.

| Poz. | Moc pełna / połowa (śr.) | obrażenia przy trafieniu (śr.) | średnio: 1. skill | średnio: 2.+ skill |
|---|---|---|---|---|
| 1 | 1k4 / 1k4 (2,5 / 2,5) | 9,4 | 5,9 | 5,9 |
| 5 | 2k4 / 1k4 (5 / 2,5) | 13,3 | 10,3 | 12,3 |
| 9 | 3k4 / 1k4 (7,5 / 2,5) | 17,1 | 15,1 | 16,8 |
| 12 | 3k4 / 1k4 (7,5 / 2,5) | 18,1 | 16,4 | 18,2 |
| 16 | 4k4 / 2k4 (10 / 5) | 20,0 | 19,2 | 20,2 |
| 20 | 4k4 / 2k4 (10 / 5) | 20,0 | 20,2 | 20,2 |

### Zasób i ekonomia akcji
- Pula: 2/4/6/8 (poz. 1/5/9/17) + (mod Dex + mod Cha)/4 w dół → 3 / 5 / 8 / 8 / 8 / 10 (poz. 1/5/9/12/16/20). Krótki odpoczynek 50%, długi 100%.
- Wpływy: Tempo +2 przy 0 / +1 przy 1+ (14: +3 / +2), 1. tura walki +1; Lacerating +1 (cel miał twój debuff); Ace +1; drabinka maks. 1 Trick na turę (od 5); Szybka ręka = mod Cha raz na walkę (od 3); Ciemność −1 do kosztu (od 7).
- Akcje: 1 (poz. 1–9), 2 (10–19), 3 (20); akcja bonusowa 1. Szybkie sztuczki (od 3): dopłata 1/2/4/8 (16: 1/1/2/4/8).
- Skille w pełnej turze (model): 1 / 2 / 3 / 4 / 4 / 5 (poz. 1/5/9/12/16/20).

### Obserwacje (bez zmian, do rundy 5)
- Od poz. 9 skille 2.+ trafiają w 95% (sufit k20). Premia Show i Szybka ręka II dla samego AT przestają dawać trafienie przy KP 15–16; działają przy wyższym KP, z karą za kuszę i dla sojuszników.
- Połowa Mocy = pełna Moc na poz. 1–4 (1k4).
- Premia łuku w `DealDamage` niepotwierdzona; bez niej obrażenia przy trafieniu −1/−2/−3 (poz. 5/9/12+).

## Runda 3: skille rdzenia
Liczby: średnio na cel, model z rundy 2. „1./2.+” = skill jako pierwszy w turze / z premią Show.

### Lacerating Arrow (poz. 1)
- Koszt: akcja, 1 Trick. Pojedynczy cel, rzut na trafienie. Zawsze 1 lekki debuff z kontenera (k20 z ułatwieniem, od 7 = 91%).
- Rangi: II (6) nowy debuff na cel z innym twoim debuffem wchodzi od razu na II; III (11) przedłuża twoje debuffy na celu o 1 turę.
- Zwrot 1 Tricka, jeśli cel miał już twój debuff.
- Obrażenia 1./2.+: 5,9/5,9 · 10,3/12,3 · 15,1/16,8 · 16,4/18,2 · 19,2/20,2 · 20,2/20,2 (poz. 1/5/9/12/16/20). Krwawienie: 1k4/turę (II: 2k4) przez 2 tury (od 15: 3); wartości innych debuffów po playteście.
- Odniesienie: jedna strzała łucznika z SS (poz. 5 ≈ 12, poz. 12 ≈ 16).

### Salwa (poz. 2)
- Koszt: akcja, 1 Trick. Strefa 4 m, zestaw 2 debuffów z kontenera (rzut k20 na cel).
- Rangi: I połowa Mocy; II (6) pełna Moc; III (11) strefa 6 m i 3. zestaw.
- Obrażenia na cel (2.+): I 5,9 · 10,6 (poz. 1/5); od II jak Lacerating 2.+: 16,8 · 18,2 · 20,2 · 20,2 (poz. 9/12/16/20).
- Odniesienie: Volley rangera Hunter (atak w każdy cel w strefie) i Fireball (8k6, rzut obronny na połowę; ~20 na cel). Salwa na poz. 12 ≈ 18 na cel za 1 Trick, bez limitu.

### Splitting Shot (poz. 5)
- Koszt: akcja, 0 za strzał startowy; dopłata za trafiony skok: cel 2 +1, cel 3 +2, cel 4 +2, cel 5 0. Maks. 5 celów, stop przy pudle. Bez rang.
- Skoki: pełne obrażenia, połowa Mocy, bez krytyka. 1. cel: pełna Moc, krytyk = szczebel drabinki. Przenoszenie 1 debuffa + Okulawienie.
- Oczekiwane obrażenia łącznie (jako 2.+ skill) i średni koszt w Trickach:

| Poz. | 1 cel | 2 cele | 3 cele | 5 celów |
|---|---|---|---|---|
| 5 | 12,3 (0) | 21,6 (0,8) | 29,8 (2,3) | 44,0 (3,6) |
| 9 | 16,8 (0) | 28,8 (0,9) | 40,3 (2,6) | 61,6 (4,2) |
| 12 | 18,2 (0) | 31,2 (0,9) | 43,5 (2,6) | 66,4 (4,2) |
| 16–20 | 20,2 (0) | 34,9 (0,9) | 48,8 (2,6) | 74,6 (4,2) |

- Odniesienie: 1 cel = strzała łucznika; pełny łańcuch = słabiej niż Chain Lightning (czar 6. poziomu), ale bez slotu.

### Detonator (poz. 11, rangi 15/19) — teleport do celu + cios sztyletem (decyzje autora 12:08 i 12:41)
- 0 Tricks, raz na turę, bez Szybkich sztuczek. Wymaga min. 2 twoich debuffów. 2 kości za każdy detonowany debuff: k6 / k8 / k10 (rangi I/II/III); limit debuffów liczonych do obrażeń 2/3/4. Czyści wszystkie twoje debuffy z celu. Bez kości broni, + Moc. Zasięg 24 → 30 m. III: wybuch przeskakuje na najbliższego wroga z debuffem i czyści też jego.
- **D1 (wybrane):** cios zawsze trafia, bez rzutu i bez krytyka.
- **Powrót teleportem na miejsce startu (tak).**
- **Teleport nie zużywa licznika Umbral Step; unieruchomienie z Aimeda I/II blokuje Detonatora (tak).**
- **Niewidzialność ze Znikającego łucznika zostaje (cios to nie strzał) (tak).**
- **Wymaga sztyletu w slocie melee; bez sztyletu niedostępny; kara −2 nie dotyczy (tak).**
- Kolejność: czyści debuffy → kolejne skille tracą Moc i zwrot Laceratinga; naturalnie ostatni w turze (przyjęte).
- Obrażenia (D1): poz. 11–12: 21,5 (2 debuffy); 15–16: 28,0 (2) / 37,0 (3); 19–20: 32,0 (2) / 54,0 (4).
- Odniesienie: poz. 11 ≈ Sneak Attack 6k6 (21); poz. 19 z 4 debuffami ≈ trafienie paladyna z 5k8 smite.
- Technicznie: teleport tam i z powrotem w Lua (pozycja startu, przeniesienie, powrót). Prototyp: najpierw cios bez teleportu, teleport osobnym buildem.

### Umbral Step (poz. 2)
- Koszt: I akcja bonusowa, 1. użycie w turze, 18 m; II (6) 2. użycie za 2 Tricks, 21 m; III (11) 3. użycie za 3 Tricks, 24 m. Neutralny dla Show. Blokowany przez unieruchomienie z Aimeda I/II. Bez obrażeń.
- Odniesienie: Misty Step (teleport za akcję bonusową, slot 2. poziomu; zasięgu nie sprawdzałem).

### Umbral Sentinel (poz. 1)
- Postawa włączana za darmo, bez reakcji. Gdy wróg w zasięgu wzroku atakuje sojusznika: atak anulowany, twoje debuffy z atakującego znikają. Bez obrażeń, bez rzutu, nie buduje Show.
- I: raz na walkę, 2 Tricki, kasuje Tempo na następną turę. II (6): 2. użycie za 4, kasuje Tempo. III (13): bez limitu, w rundzie 2/3/6/10/15, nie kasuje Tempo.
- Wartość: 1 anulowany atak wroga (Akt 3 rzędu 15–25 obrażeń; założenie). Koszt ukryty: utrata Tempa (1–2 Tricki) i debuffów na atakującym.
- Odniesienie: brak 1:1 w vanilli; najbliżej Warding Flare / styl Protection, ale pewne.

## Runda 4: skille z puli (wybór na poz. 4 / 7 / 9 / 14 / 18; Glyph i Piercing od 7)
Rangi wg pakietów: skill wybrany później wchodzi od razu na aktualnej randze (II od 6, III od 11).

### Echo Arrow (od 4)
- Koszt: akcja, 1 Trick. Trafienie teraz; na początku twojej następnej tury strzała wraca (bez rzutu), zadaje obrażenia ponownie, odświeża i wzmacnia twoje debuffy na celu.
- Rangi: I 50% obrażeń powrotu; II (6) 100%; III (11) powrót wybucha 4 m, 150% obrażeń powrotu wszystkim w strefie (Moc pełna na głównym, połowa na pozostałych), wybuch zastępuje odświeżenie i czyści twoje debuffy na celu głównym.
- Obrażenia (2.+, strzał + powrót): poz. 4: 10,0 + 4,8 = 14,8; 5: 12,3 + 6,0 = 18,3; 9: 16,8 + 16,3 = 33,0; 12: 18,2 + 25,8 (+20,5 na każdy inny cel); 16–20: 20,2 + 28,5 (+23,2 na każdy inny cel).
- Odniesienie: Echo II ≈ 2 strzały łucznika z SS rozłożone na 2 tury, za 1 Trick; Echo III ≈ opóźniony Fireball na grupie.

### Aimed Shot (od 4)
- Koszt: akcja + 2 Tricks + 3 m ruchu, raz na turę. Obrażenia: broń + poziom + Dex (+ premia łuku, + Moc).
- Kara do trafienia −1 (I) → 0 (II/III). I/II: unieruchomienie strzelca do następnej tury (blokuje Umbral Step i Detonatora). III (11): zamiast tego −50% ruchu, Umbral Step dozwolony. Krytyk = szczebel drabinki.
- Obrażenia (2.+): poz. 4: 12,6 · 5: 15,9 · 9: 25,3 · 12: 29,6 · 16: 35,4 · 20: 39,2.
- Odniesienie: poz. 12 ≈ 2 strzały łucznika z SS albo trafienie paladyna ze smite 3. slotu.

### Piercing Shot (od 7, wchodzi na randze II)
- Koszt: akcja, 2 Tricks. Linia 20 m. Jeden rzut celu na Siłę na wszystkie efekty, ST = 8 + biegłość + mod Cha.
- Rangi: I 1,5 m + lekki debuff przy porażce; II 2 m + lekki debuff + przewrócenie; III (11) 2,5 m, cel leży przez swoją następną turę (traci tylko ruch), wstaje w kolejnej za pół ruchu.
- ST: 15 (poz. 9) · 16 (12) · 18 (16) · 19 (20); porażka wroga przy Sile +3 (założenie): 55% · 60% · 70% · 75%.
- Obrażenia: wzoru w v5 nie ma; model roboczy = obrażenia skilla (2.+) każdemu w linii: 16,8 · 18,2 · 20,2 · 20,2 (poz. 9/12/16/20) na cel. Do potwierdzenia: czy jest rzut na trafienie (wzorzec DA `Zone_DRC_Pierce`, nie sprawdzałem).
- Odniesienie: Lightning Bolt (linia, czar 3. poziomu) + kontrola przewróceniem.

### Teleporting Shot (od 4)
- Koszt: akcja, 2 Tricks, raz na turę. Teleport do miejsca trafienia strzały; także na sojusznika (bez obrażeń). 1:1 z DA, bez rang.
- Obrażenia: w v5 nie określone; na wrogu wg DA (`Teleportation_DRC_Door`, wartości nie sprawdzałem).
- Odniesienie: Misty Step / Dimension Door (utility).

### Glyph of Ominous Hex (od 7)
- Koszt: akcja, 3 Tricks, raz na turę, od 2. rundy walki. Strefa 8 m na kilka tur, bez rang.
- Efekt: debuffy wrogów w strefie trwają turę dłużej. Od 11 (Detonator) +1 do detonacji w strefie.
- Wartość: +1 tura każdego debuffa (więcej tików krwawienia/zatrucia/podpalenia, dłuższa Moc) na grupie; +1 do detonacji = +2 kości Detonatora (+7 / +9 / +11 na rangach I/II/III).
- Odniesienie: brak bezpośredniego w vanilli; strefa wspierająca (bliżej Spirit Guardians bez obrażeń).

### Obserwacje (do rundy 6)
- Echo II/III (1 Trick) przebija Aimed (2 Tricks) od poz. 9: 33 vs 25 na jednym celu, choć z opóźnieniem.
- Aimed na poz. 4 (ranga I, kaganiec): 12,6 — słabszy od Echo (14,8) i Laceratinga przy podwójnym koszcie.
- Glyph „+1 do detonacji”: do potwierdzenia znaczenie (+1 do limitu debuffów liczonych do obrażeń).

## Runda 5: pasywki (stan ustalony)
Wartości w modelu z rundy 2 (poz. 12: skill 2.+ ≈ 18; 1 Trick ≈ 1 dodatkowy skill ≈ 18 obrażeń).

| Pasywka (poz.) | Działanie | Wartość liczbowa | Odniesienie w vanilli |
|---|---|---|---|
| Tempo (1) | start tury: +2 przy 0 Tricków, +1 przy 1+; 1. tura walki +1; kasują zwykły atak i Sentinel I/II | ~1–2 Tricki/turę ≈ 1–2 skille/turę | brak odnowy co turę; najbliżej Ki/punkty czarodzieja, ale te są na odpoczynek |
| Moc (1) | + mocy (Force) na cel z twoim debuffem: 1k4/2k4/3k4/4k4 (1/5/9/13); połowa 1k4/1k4/1k4/2k4 | +2,5 / 5 / 7,5 / 10 na trafienie | Hunter's Mark 1k6 (3,5), Improved Divine Smite 1k8 (4,5); Moc bez koncentracji i bez akcji bonusowej, od 9 ok. 2× HM |
| Tarcza ze sztuczek (2) | każdy wydany Trick: tymczasowe HP = mod Dex + mod Cha; sumuje się do końca walki, limit 3 × poziom | poz. 5: 7/Trick, limit 15; poz. 12: 9/Trick, limit 36; poz. 20: 10/Trick, limit 60. Pełna tura (4–6 Tricków) dobija do limitu | Dark One's Blessing (warlock Fiend: Cha + poziom przy zabójstwie), Armour of Agathys |
| Showman (3) | 2.–4. różny skill w turze +mod Cha do trafienia; po 4. sojusznicy w 6 m +1; zeruje powtórka, zwykły atak, koniec tury | poz. 5: trafienie 75% → 90% (+~2 obrażeń na skill); od 9 sufit 95% (+~1,5) | Archery (+2), Bless (+1k4) |
| Szybkie sztuczki (3) | przełącznik: skill bez kosztu akcji, dopłata 1/2/4/8 w turze (16: 1/1/2/4/8); nie na Detonatora | +1 skill za 1 Trick, +2. za 2, +3. za 4 | Quickened Spell (metamagia, punkty czarodzieja) / Action Surge płacony zasobem |
| Szybka ręka (3, akcja bonusowa) | +mod Cha Tricków raz na walkę; II (6): ty i sojusznicy w 6 m +1k4 do trafienia przez 2 tury; III (11): następny skill nie liczy się jako powtórka dla Show | +3 / 3 / 4 / 5 Tricków (poz. 5/9/12/16) ≈ tyle skilli | II ≈ Bless na grupę |
| Ace (4) | po pudle ułatwienie na następny atak w ten sam cel; trafienie po pudle w cel z twoim debuffem +1 Trick | pudła 5–25% → ułatwienie podnosi np. 85% → 98% | brak 1:1 (bliżej Precision Attack Battle Mastera) |
| Drabinka zwrotów (5) | źródła: krytyk skilla, zabójstwo, 4. skill w Show (każde raz na turę); 1. zwrot = akcja, 2. = akcja bonusowa, 3. = Trick; tylko w twojej turze | 4. skill w Show (od 10 osiągalny co pełną turę) → +1 akcja → **5. skill w turze** (+~18 na poz. 12) | Elixir of Bloodlust (akcja za zabójstwo) |
| Cienisty łucznik (7) | widzenie w ciemności 18 m (także magicznej); w zasłonięciu skille −1 Trick (od kosztu końcowego z dopłatą Szybkich, min. 1, bez kosztu 0, bez skoków Splittinga) | w ciemności: Aimed 2 → 1, Lacerating przez Szybkie 2 → 1, 3. Szybki (2+1=3) → 2; ok. +1–2 skille/turę | Umbral Sight (ranger Gloom Stalker), Devil's Sight |
| Evasion (7) | jak w vanilli: udany rzut na Zręczność = 0 obrażeń, nieudany = połowa | — | Evasion łotrzyka/mnicha |
| Znikający łucznik (9) | reakcja + 1 Trick po otrzymaniu obrażeń: teleport 3 m, niewidzialność do następnego strzału | następny strzał z ułatwieniem; wrogowie mają utrudnienie | Misty Escape (warlock Archfey; szczegółów nie sprawdzałem) |
| Fabled Huntress (12) | próg krytyka −1 (19–20; z łukiem DA 18–20) | krytyk 5% → 10%: ok. +0,5 na skill | Improved Critical (fighter Champion) |
| Przepływ (14) | Tempo +3 przy 0, +2 przy 1+ | +1 Trick/turę | — |
| Długi pokaz (15) | twoje lekkie debuffy trwają 3 tury | +1 tik każdego debuffa, dłuższa Moc | — |
| Rozpęd (16) | dopłaty Szybkich 1/1/2/4/8 | −1 Trick na 2. Szybkim w turze | — |
| Ostatni trik (17) | start tury z 0 Tricków → 1. skill z ułatwieniem | 1. skill 95% → ~100% | — |
| Wielki pokaz (18) | po 4. skillu w Show każdy kolejny różny skill +mod Cha do obrażeń | +5 na 5. i dalszy skill | — |
| Wielki finał (20, capstone) | raz na walkę, akcja bonusowa: do końca tury Szybkie bez dopłat, powtórka nie zeruje Show | tura z 10–11 Trickami: ~3 akcje + ~10 skilli po 1 Tricku ≈ 150–220 | powyżej szczytu vanilli (~144: Haste + Action Surge) |

### Obserwacje (do rundy 6)
- **Sprzeczność (realna): Wielki finał + Splitting.** Splitting kosztuje 0 Tricków za strzał startowy, a w Wielkim finale Szybkie nie mają dopłat i nie zużywają akcji → nieskończenie wiele Splittingów (bez skoków) w jednej turze. Trzeba limitu.
- **Drabinka nie była w modelu pełnej tury z rundy 1.** Od poz. 10 4. skill w Show daje akcję → 5. skill. Pełna tura poz. 12 prawdopodobnie ~89, nie 71 (przeliczę w rundzie 6).
- Tarcza dobija do limitu już w 1. pełnej turze; dalej nie rośnie.
- Show od poz. 9 daje już mało trafienia (sufit 95%); głównie wartość przy wysokim KP, z kuszą i dla sojuszników.

## Runda 6: bilans walki (symulacja 4 tur, 1 cel, 2026-11-28)
Model: wybór najlepszej tury z dostępnych skilli (greedy na turę), ekonomia Tricków (pula, 1. tura Tempo +1, Szybka ręka w 1. turze, Tempo, zwrot Laceratinga), Show (powtórka zeruje), drabinka z 4. skilla w Show (+1 akcja), Detonator jako finisher (≥ 2 debuffy, czyści), Moc gdy cel ma debuff przed strzałem, powrót Echa w następnej turze. Pomija: krytyki i zabójstwa w drabince, Ace, ciemność, pudła na 4. skillu, AoE. Pula: 4 Echo, 7 Piercing, 9 Aimed. Skrypt: obliczenia Claude'a w czacie (r6.py).

| | poz. 5 | poz. 9 | poz. 12 | poz. 16 | poz. 20 |
|---|---|---|---|---|---|
| AT tura 1 (nova) | 59,3 | 91,3 | 122,8 | 176,9 | 214–246 |
| AT floor (tury 3–4) | 24,9 | 35,4 | 52,8 | 106,0 | 140–172 |
| **AT średnio z 4 tur** | **35,1** | **49,4** | **70,3** | **131,8** | **192,9** |
| Fighter + SS + 1 Action Surge (średnio) | 29,8 | 38,1 | 59,9 | — | — |
| Paladin, 2 smite co turę (średnio, sloty) | ~34 | 55,1 | 64,5 | — | — |
| Top: Haste + SS + Action Surge (średnio) | ~54 | 68,7 | 107,8 | — | — |

Wnioski:
- Poz. 5–12: AT ma najwyższą średnią wśród buildów bez zewnętrznych buffów (poz. 12: 70 vs paladin 65, fighter 60); poniżej buildów z Haste (108). Haste na AT też daje +1 akcję → AT skaluje się podobnie.
- Floor poz. 12 (53) ≈ fighter z SS (48). Cel „floor ~1×” spełniony.
- **Poz. 13–20 rośnie szybciej niż zakładane ≤ 1,5× AT 12:** poz. 16 = 1,9×, poz. 20 = 2,75×. Główne źródła (symulacja): Przepływ (14) odblokowuje 4. skill → drabinkę we floorze (floor 16: 62 → 106); 3. akcja i Wielki pokaz na 20; Moc 4k4 i rangi Detonatora (same: poz. 16 ok. 96 średnio).
  - poz. 16 bez Przepływu: 99,1; bez Przepływu i Rozpędu: 96,3.
  - poz. 20 bez Przepływu, Rozpędu, 3. akcji i Wielkiego pokazu: 113,4.
- Wielki finał (20): nieskończona pętla Splittinga (koszt 0, bez dopłat). Wymaga limitu.

### Rozbieżności dane ↔ koncept (z logu, scenariusz testu 2b)
- Salwa w danych: sama kość broni (bez mod Dex). Koncept (pkt 16): obrażenia skilli = kość broni + mod Dex. Mod Dex jest na liście modyfikatorów nienaruszalnych.
- Aimed w danych: kość + 2× mod Dex + poziom. Koncept: „broń + poziom + Dex (wzór z DA bez Str)” — niejednoznaczne (czy „broń” zawiera już mod Dex). Model zestawienia liczył 1× Dex (poz. 12: 29,6; z 2× Dex ok. 34).

## Stan moda na dysku vs ustalenia (sprawdzone 2026-11-28 12:45, pliki z folderu ArrowTrickster)
Zgodne: Tempo (Tempo.lua: +2/+1, 1. tura +1; Przepływ jako wyłączona tabela); Lacerating = DealDamage(MainRangedWeapon) (kość + mod); Moc 1k4/2k4/3k4/4k4 na 1/5/9/13; pula 2/+2 na 5/9/17 + (Dex+Cha)/4; Aimed: kara −1, 2 Tricki, 3 m, raz na turę.
Rozbieżności / brak wdrożenia:
1. Aimed: `MainRangedWeapon+Level+DexterityModifier` (Spell_Projectile.txt:156) = 2× mod Dex (1:1 z DA). Model zestawienia liczył 1× (poz. 12 ok. 30 zamiast ok. 34).
2. Salwa: `max(1,MainRangedWeapon-DexterityModifier)` (Spell_Target.txt:21) = sama kość; koncept: kość + mod Dex.
3. Salwa: `ReduceCriticalAttackThreshold(1)` (Passive.txt:144, AT_Volley_I) — krytyk Salwy usunięty w decyzjach 27.11.
4. Moc: LevelMap 17–20 = 5k4 (LevelMapValues.lsx); decyzja: maks. 4k4.
5. Połowa Mocy: 9–16 = 2k4, 17–20 = 3k4; decyzja: 1k4 do poz. 12, 2k4 od 13.
6. Splitting: stary model kosztów (AT_Split kontener 2/3/4/5 celów, `AT_Tricks:1`); nowy (0 + dopłata za trafiony skok) do przebudowy (koncept pkt 0).
7. Biegłości: łuki, kusze, rapier, Longswords; brak sztyletów (Progressions.lsx).
8. Kary broni (kusza −1, melee −2, sztylet 0) i kaganiec −1 na poz. 1–4: brak w danych.
9. Progresja: poz. 6–20 puste poza pulą Tricków; brak systemu wyboru z puli; Echo i Aimed nadawane na stałe (4, 5).
10. Detonator, Piercing, Glyph, Teleporting, Umbral Step, Sentinel, Cienisty/Znikający łucznik, Evasion, Fabled Huntress, 13–20: niezbudowane.
11. Trick Shot: pasywki nadal w Passive.txt (AT_TrickShot*), nienadawane w progresji — do usunięcia (decyzja: usunięty).

## Porównanie % względem topki vanilli (2026-11-28 13:00, symulacja 4 tur, 1 cel, Aimed 2× Dex wg danych)
Top vanilli = 100%: fighter łuk + SS + Haste + Action Surge (średnio z 4 tur). Wszystko to model (zasady z bg3.wiki, KP i ekwipunek założone), bez czarów ze slotów i bez AoE.

| Klasa / build | poz. 5 | poz. 9 | poz. 12 |
|---|---|---|---|
| Top: fighter + SS + Haste + Action Surge | 53,7 (100%) | 68,7 (100%) | 107,8 (100%) |
| Fighter łuk + SS + 1 Action Surge | 29,8 (55%) | 38,2 (56%) | 59,9 (56%) |
| Paladin, smite ze wszystkich slotów | 30,5 (57%) | 46,5 (68%) | 57,8 (54%) |
| Ranger łuk + HM + SS | 28,4 (53%) | 35,8 (52%) | 37,2 (35%) |
| Monk Open Hand | 26,2 (49%) | 34,5 (50%) | 32,4 (30%) |
| Rogue Thief, 2 ręczne kusze | 19,9 (37%) | 29,3 (43%) | 33,9 (31%) |
| Warlock EB + AB + Hex | 19,1 (36%) | 21,9 (32%) | 30,7 (28%) |
| Sorcerer Fire Bolt (bez slotów) | 8,2 (15%) | 12,6 (18%) | 15,9 (15%) |
| **AT (koncept v5 = ustalenia czatu)** | **35,1 (65%)** | **55,9 (81%)** | **82,4 (76%)** |
| AT poz. 16 / 20 (vs top poz. 12) | — | — | 133,0 (123%) / 183,5 (170%) |
- v5 i wersja z czatu dają tę samą wartość na 1 cel: pula w czacie zostawia 3 z 5 skilli, a v5 daje wszystkie, ale najlepszy wybór 3 skilli (Echo, Piercing, Teleporting jako „wypełniacz” Show do drabinki) daje tyle samo albo więcej (symulacja greedy na turę zaniża v5).
- Teleporting liczony z obrażeniami 0 (wartości DA nie sprawdzone).

## Decyzje autora 2026-11-28 13:25
- A: poz. 13–20 bez hamulca (nic nie zmieniamy).
- B: Wielki finał — maks. 4 Szybkie sztuczki bez dopłaty (potem dopłaty normalnie).
- C (Aimed): ma bić mocno, na pewno więcej od Echa. Propozycja Claude'a (model): Aimed + kości celowania 2k8/3k8/4k8 (rangi I/II/III) do obecnego wzoru (kość + poziom + 2× Dex): poz. 5/9/12/16/20 = 27,4/43,6/53,3/59,0/62,8 vs Echo 18,9/34,8/46,7/52,3/52,3. Średnia walki AT prawie bez zmian (poz. 12: 82,4 → 83,2).
- C1 (Salwa bez mod Dex w danych): bez odpowiedzi.
- D: Glyph „+1 do detonacji” = +1 do limitu debuffów liczonych do obrażeń.
- Multiclass AT 12 + Fighter 2 (Action Surge, bg3.wiki: Fighter poz. 2, odnowa na krótkim odpoczynku): model średnio 80,5 (bez Archery) / 89,5 (jeśli Archery +2 działa na skille AT) vs AT 14: 88,5. Niesprawdzone: multiclass powyżej 12 z ULC; czy LevelMap Mocy liczy poziom klasy czy postaci.

## Hierarchia skilli (2026-11-28 13:4x, na kartce, propozycje Claude'a do decyzji autora)
Obrażenia na cel, skill jako 2.+ w turze, poz. 5 / 9 / 12. Propozycje: Aimed +2/3/4k8; Echo E1 (powrót 25/50/75%); Salwa S1 (sama kość, jak w danych).
| Tier | Skill | Rola | Koszt | Obrażenia na cel | Zastosowanie |
|---|---|---|---|---|---|
| S | Detonator | payoff / finisher | 0, raz na turę | — / — / 21,5 (2 debuffy); 15: 37; 19: 54 | koniec tury, wypłata za setup |
| S | Aimed | burst 1 cel | 2 + 3 m, raz na turę | 27,4 / 43,6 / 53,3 | boss, cel do zabicia teraz |
| A | Echo (E1) | opóźniony DPS + utrzymanie debuffów | 1 | 15,6 / 25,8 / 32,5 | cel, który przeżyje turę |
| B | Lacerating | setup / spam debuffa | 1 (zwrot 1) | 12,3 / 16,8 / 18,2 | otwarcie, pierwszy debuff |
| B | Splitting | darmowy filler, wiele celów | 0 + skoki | 1 cel jak Lacerating; 3 cele poz. 12: 43,5 | floor, grupa |
| B | Piercing | kontrola (przewrócenie) + linia | 2 | — / ~16,8 / ~18,2 (wzór nieustalony) | wróg w linii, zatrzymanie |
| C | Salwa (S1) | AoE setup (2 debuffy na cel) | 1 | 7,0 / 12,0 / 13,5 | grupa pod Splitting / Detonator |
| U | Teleporting | mobilność | 2, raz na turę | nieustalone (DA) | pozycja, ucieczka, sojusznik |
| U | Glyph | wsparcie strefy | 3, raz na turę | 0 | walka z grupą, +1 limit Detonatora |
| U | Umbral Step | mobilność | akcja bonusowa | 0 | pozycja |
| U | Sentinel | ochrona sojuszników | 2 / 4 | 0 | anulowanie ataku |
- Echo opcje (poz. 12): teraz 46,7; E1 32,5; E2 (strzał bez kości) 42,0; E3 (powrót 1–3k8 bez Dex) 38,2.
- Salwa opcje (poz. 12, na cel): koncept 18,2; S1 bez Dex (dane) 13,5; S2 zawsze połowa Mocy 14,3; S3 1k4 + Dex 16,1. S1 i S2 łamią zasadę „modyfikatorów nie ruszamy” (mod Dex / połowa Mocy) — wymaga wyjątku autora.
- Średnia walki po zmianach (model, szum greedy ok. ±5%): poz. 5 / 9 / 12 = 34,8 / 60,2 / 86,8 → 65% / 88% / 81% topki vanilli.

## Decyzje autora 2026-11-28 15:45 (na kartce)
- Echo: E1 — powrót 25% / 50% / 75% (rangi I/II/III); III wybuch 75% wszystkim w 4 m. Poz. 5/9/12: 15,6 / 25,8 / 32,5.
- Salwa: S1 — sama kość broni, bez mod Dex (wyjątek autora od zasady „modyfikatorów nie ruszamy” dla AoE; zgodne z danymi `Spell_Target.txt:21`). Na cel 7,0 / 12,0 / 13,5.
- Splitting: ma bić delikatnie mniej niż Lacerating. Propozycja Claude'a: −1 do obrażeń (1. cel i skoki), np. `MainRangedWeapon-1` (wzorzec jak Salwa): 1 cel 95% Laceratinga (poz. 12: 17,3 vs 18,2); 3 cele 40,8; 5 celów 62,1. Wariant −2: 90% (16,3).
- Aimed +2/3/4k8: zaproponowane, czeka na potwierdzenie.
