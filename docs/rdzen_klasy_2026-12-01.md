# Rdzeń klasy: role skilli, kolejność użyć i styl gry (2026-12-01)

> **Zastąpione (2026-12-01):** propozycje sprzed decyzji autora (np. Lacerating 0 za akcję, Detonator za akcję bonusową — odrzucone lub zmienione). Obowiązują `decyzje_i_zmiany.md` (rundy 1–4) i `docs/projekt_balans_v2.md` v4.

Na polecenie autora. Punkt wyjścia: decyzje v2 (1 akcja, pełna Cha w Show, Moc maks. 3k4, Rozpęd −1k8, bez featu na 16). Model: `tools/balance_model.py` (opcje `--v2`, `deto_exact`, `split_cost`, `free_act`, `echo_refund`, `echo_frac`, `deto_ba`, `deto_dot`, `deto_n`, `deto_quick`). Wszystko poniżej to propozycja; w danych nic nie zmieniono.

Działają jak należy (decyzja autora, bez zmian): Umbral Step, Umbral Sentinel, Tarcza ze sztuczek, Szybka ręka, Teleporting Shot, pasywki (Showman, drabinka, Tempo, Ace, Znikający łucznik, Evasion), **Salwa, Aimed**.

## 1. Dlaczego Lacerating jest używany najczęściej
- **Prawie darmowy:** 1 Trick, ale zwrot, gdy cel ma Twój debuff. Koszt netto 0,20 / 0,10 / 0,05 Tricka (poz. 3 / 5 / 12).
- **Sam karmi swój zwrot:** nakłada debuff, więc następny Lacerating znowu się zwraca.
- **Otwiera Moc** dla wszystkich następnych skilli w turze (+Nk4 na każdym trafieniu).
- **Pełne obrażenia:** kość broni + Dex + łuk + Moc, bez limitu na turę.
Czyli Lacerating już robi to, co ma robić podłoga. Problem jest gdzie indziej: na 1 celu **Splitting za 0 Tricków** jest jeszcze tańszy (darmowa akcja z −2 obrażeń), więc model gra „Splitting za akcję + Lacerating przyspieszony”.

## 2. Dlaczego Echo jest słabe i jak je wzmocnić
- Kosztuje 1 Trick **bez zwrotu**, zadaje tyle co Lacerating, **nie nakłada** debuffu (tylko odświeża i wzmacnia), a powrót (25% na randze I) przychodzi dopiero w następnej turze.
- Warianty (model v2, średnia z 4 tur):

| Wariant | Poz. 5 | 9 | 12 | 15 | Użycia Echo (5 / 9 / 12 / 15) |
|---|---|---|---|---|---|
| dziś | 33,0 | 61,4 | 80,3 | 84,7 | 0 / 1 / 0 / 1 |
| Echo ze zwrotem jak Lacerating | 32,5 | 69,6 | 73,8 | 99,0 | 1 / 4 / 2 / 2 |
| Echo 50 / 75 / 100% powrotu | 32,8 | 62,1 | 78,3 | 85,9 | 3 / 1 / 1 / 2 |
| **Lacerating za 0 Tricków jako skill za akcję + Splitting 1 Trick** (pkt 4) | 36,2 | 69,3 | 79,2 | 107,6 | **3 / 4 / 3 / 1** |

Echo wraca do gry samo, gdy Splitting przestaje być darmowy: wtedy naturalna para to **Lacerating za akcję + Echo przyspieszone** (Lacerating nakłada, Echo odświeża i wzmacnia). Zwrot w Echo jest drugą dźwignią, ale razem z resztą robi się za mocno (pkt 5, wariant L).

## 3. Piercing: dlaczego 0 użyć i co z nim zrobić
- Na 1 celu zawsze przegrywa: 2 Tricki za samą kość broni (bez Dex), ok. 15 obrażeń na cel na poz. 12. Jego wartość to kontrola, a model jednego celu jej nie liczy.
- Pod rolę autora („średnie obrażenia, wąskie przejścia, spowolnienie, kontrola tłumu”):
  - **+ mod Dex do obrażeń:** ok. 20 na cel na poz. 12, czyli 60 na 3 celach w linii za 2 Tricki (Salwa: 46 na 3 celach za 1 Trick, ale bez Dex i jako utility).
  - **Spowolnienie zamiast utraty tury:** stałe Okulawienie na każdym trafionym (zamiast losowego debuffu), ranga III: −50% ruchu zamiast przygwożdżenia (pomysł 1a z `balans_2026-12-01.md`; dziś III odbiera turę).
  - Powalenie (II) zostaje jako kontrola z rzutem na Siłę.

## 4. Splitting: z darmowego ataku na roznoszenie
Rola autora: roznoszenie debuffów. Dziś na 1 celu to darmowa akcja i dlatego jest „podłogą”.
- **Propozycja:** koszt startowy 1 Trick (skoki jak dziś), a **Lacerating za 0 Tricków, gdy jest skillem za akcję** (przyspieszony nadal 1 Trick + dopłata; zwrot zostaje).
- Bez drugiej części klasa głoduje (sam Splitting 1 Trick: poz. 9 spada z 61 do 45, bo przy 1 akcji brakuje darmowego skilla). Z nią podłoga to Lacerating, a moc wraca do poziomu v2 (poz. 12: 79 vs 80).

## 5. Detonator: propozycja „wypłata za akcję bonusową”
Wymóg: ma być użytkowy. Wyniki (model v2, z dokładnym liczeniem „co najmniej 2 debuffy”):

| Wariant | Poz. 11 | 12 | 15 | Użycia na walkę (12 / 15) |
|---|---|---|---|---|
| dziś (akcja, 2 kości, czyści debuffy) | 60,4 | 80,3 | 84,7 | 0 / 0 |
| akcja, zjada pozostałe tiki od razu, 3 kości | 62,8 | 85,5 | 104,5 | 1 / 2 |
| akcja bonusowa, 2 kości | — | 83,4 | 88,6 | 1 / 2 |
| **akcja bonusowa + zjada pozostałe tiki** | — | 84,5 | 104,6 | **2 / 3** |
| **rdzeń (pkt 6): Lacerating 0 za akcję + Splitting 1 + Detonator bonusowy + zjada tiki** | **82,2** | **86,6** | **110,4** | **3 / 2** |

**Propozycja:** Detonator za **akcję bonusową** (zamiast akcji), przy detonacji **od razu zadaje pozostałe tiki** Twoich DoT-ów, reszta bez zmian (2 kości na debuff, limit 2/3/4, czyści debuffy, raz na turę, 0 Tricków).
- Nie zabiera jedynej akcji, więc nie konkuruje z Laceratingiem ani Aimedem.
- **Prawdziwy wybór co turę:** akcja bonusowa to albo Detonator (wypłata), albo Krok w mroku (pozycja, wysoki teren), albo Szybka ręka (raz na walkę).
- Zjadanie tików daje sens DoT-om (pakiet B z `docs/debuffy_2026-12-01.md`) i usuwa stratę z czyszczenia.

## 6. Rdzeń klasy i kolejność użyć (propozycja)
**Poziomy mocy skilli:**
| Poziom | Skille | Koszt | Kiedy |
|---|---|---|---|
| **Podłoga** (co turę) | Lacerating (za akcję: 0 Tricków), Echo (przyspieszone: odświeża i wzmacnia), Krok w mroku | 0–1 | zawsze |
| **Średni** (sytuacyjne) | Salwa (debuffy na grupę, przygotowanie Detonatora), Splitting (roznoszenie po grupie), Piercing (linia, wąskie przejście, spowolnienie), Teleporting, Sentinel | 1–2 | gdy jest grupa, przejście, sojusznik w potrzebie |
| **Wysoki** (wypłata) | Aimed (raz na turę, 1 cel), Detonator (akcja bonusowa, wypłata za debuffy), Szybka ręka (raz na walkę), Wielki finał (20) | 2 / 0 / bonus | otwarcie, boss, dobicie |

**Rytm walki:**
1. **Otwarcie (tura 1):** Szybka ręka (bonus) → Lacerating (akcja) → Salwa / Echo / Aimed przyspieszone, dopóki starcza puli. Show rośnie z każdym innym skillem, drabinka oddaje zasoby.
2. **Tury 2+ (poz. 1–10):** Lacerating za akcję (darmowy, debuff) → Echo przyspieszone (odświeża, wzmacnia do II) → Krok w mroku na wysoki teren.
3. **Tury 2+ (poz. 11+):** Lacerating za akcję → Salwa przyspieszona (2 debuffy) → **Detonator za akcję bonusową** (wypłata). Albo Krok w mroku zamiast Detonatora, gdy trzeba się ruszyć.
4. **Grupa:** Salwa (debuffy na wszystkich) → Splitting (roznosi i dokłada) → Detonator (III przeskakuje na kolejnego).
5. **Boss:** Lacerating + Echo trzymają debuffy II, Aimed raz na turę, Detonator co turę, gdy cel ma 2+ debuffy.

**Siła rdzenia (model, 1 cel):** poz. 5: 36 (v2: 33), 9: 69 (61), 11: 82 (60), 12: 87 (80), 15: 110 (85).
Względem najlepszej topki bez Haste (`docs/BAZY_PORÓWNAWCZE.md`): poz. 5: 75%, 9: 116%, 12: 119%, 15: 142%. To o ok. 5–10 punktów procentowych ponad cel 110–115% na 9–12.
**Dźwignie, gdyby było za mocno:** Lacerating za 0 tylko bez zwrotu (zwrot tylko przy przyspieszonym), albo Detonator bez zjadania tików na randze I (wtedy 83,4 na 12). Do przeliczenia po decyzji.

Gamedev: to klasyczna pętla „builder → spender” (combo pointy łotra w WoW): tanie skille budują zasób na celu (debuffy), drogi skill go wydaje (Detonator). Pętla działa, gdy builder jest prawie darmowy, a spender oddaje więcej, niż zjada, i ma własny slot (tu: akcja bonusowa), żeby nie konkurował z builderem.
