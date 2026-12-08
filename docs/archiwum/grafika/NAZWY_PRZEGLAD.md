# Przegląd nazw Arrow Trickster (2026-12-03, do decyzji autora)

Cel: nazwy pasujące do **działania** i do **konceptu**: sztukmistrz-showman (scena, pokaz, karty, zmyłka); łuk to obecna broń, możliwe kiedyś karty (pomysł autora, nie decyzja). Nazwy ikon dobieramy dopiero po tym przeglądzie.
Źródło działania: opisy EN z loca + `tools/at_registry.json`. Kolizje sprawdzone w loca gry (`BG3Reference/GameLoca`).

## Zasady do przyjęcia (propozycja)
1. **Bez kolizji z nazwą z gry**, chyba że to mechanika z gry (Unik/Evasion). Dziś kolidują: `Sleight of Hand` (umiejętność gry, PL „Zwinne dłonie”) i `Piercing Shot` (akcja broni z gry, PL „Przeszywający strzał”).
2. **Nazwa mówi, co robi**. Dziś nie mówi: „Rozdzierająca strzała” (tylko Krwawienie rozdziera, reszta to trucizna, ogień, Zguba, spowolnienie), „Kurtyna” (działa na początku walki, a Curtain Call to ukłon na końcu), „Drabinka zwrotów” (żargon mechaniki).
3. **Motyw sceny i kart tam, gdzie to naturalne**; słowo „strzała/strzał” tylko w skillach, które naprawdę są strzałem, tak żeby ewentualne karty nie wymagały zmiany połowy nazw.
4. **Terminy PL z gry**: Bane = „Zguba” (dziś wariant nazywa się „Niedola”), Bleeding = „Krwawienie”, Poisoned = „Zatrucie”, Evasion = „Odskok”, Ricochet = „Rykoszet”.

Legenda: **★** = moja rekomendacja; „zostaje” = obecna nazwa jest OK.

## A. Skille z paska

| Poz. | Wpis | Teraz EN / PL | Co robi | Propozycje EN / PL |
|---|---|---|---|---|
| 1 | `AT_Lacerating` (+II, III) | Lacerating Arrow / Rozdzierająca strzała | strzał + wybrany debuff (6 do wyboru) na 2 tury, k20 ≥ 7 z przewagą; ten sam debuff drugi raz → poziom II | ★ **Dealer's Choice / Wybór rozdającego** (gracz wybiera „kartę” efektu) · Trick Shot / Podstępny strzał · zostaje |
| 1 | warianty | …: Bleed / Krwawa rana, Poison / Toksyna, Ignite / Rozżarzenie, Bane / Niedola, Hobble / Okulawienie, Expose / Odsłonięcie | nazwa wariantu = nakładany status | ★ nazwa = nazwa statusu: Krwawienie, Zatrucie, Rozżarzenie, **Zguba** (termin z gry), Okulawienie, Odsłonięcie |
| 2 | `AT_Volley` (+II, III) | Trick Volley / Salwa sztuczek | deszcz strzał na 3 m, zestaw 2 debuffów na każdego (Krwawa mgła, Zgnilizna, od III Żar i Zguba) | zostaje · ★ **Rain of Tricks / Deszcz sztuczek** · Full House / Pełny dom (zestaw efektów naraz) |
| 2 | `AT_UmbralStep` (+II, III) | Umbral Step / Krok w mroku | teleport do 18 m, akcja dodatkowa; od II kolejne użycia za Triki | ★ zostaje (spójne z cieniem) · Blink / Mgnienie · Quick Change / Szybka przebiórka |
| 3 | `AT_Teleporting` | Teleporting Shot / Strzał teleportujący | strzał przenosi stwora do 9 m obok: sojusznik bez rzutu + leczenie i podniesienie, wróg obrażenia mocy i rzut obronny Charyzmy | ★ **Assistant's Trick / Sztuczka z asystentem** (magik przenosi asystenta) · Displacing Shot / Strzał przenoszący · zostaje |
| 3 (wybór B) | `AT_TakeABow` | Take a Bow / Ukłon | akcja dodatkowa, raz na walkę: następna zdolność w turze za 0 Trików | ★ zostaje |
| 4 | `AT_Sleight` (+II, III) | Sleight of Hand / Szybka ręka | akcja dodatkowa, raz na walkę: odzyskaj Triki = Charyzma; II: +1k4 do ataku dla siebie i sojuszników 6 m; III: następna zdolność nie jest powtórką | ★ **Reshuffle / Przetasowanie** (odnowa talii = odnowa Trików) · Palming / Podmiana · (EN zostać nie może: kolizja z umiejętnością gry) |
| 5 | `AT_Aimed` (+II, III) | Aimed Shot / Wymierzony strzał | ciężki strzał, duże obrażenia, unieruchamia (III: połowa ruchu) | ★ **Showstopper / Gwóźdź programu** · Bullseye / W dziesiątkę · zostaje |
| 5 | `AT_Split` | Splitting Shot / Rozszczepiony strzał | strzała odbija się do 5 celów, każde odbicie za Triki, niesie debuff | ★ **Ricochet / Rykoszet** (termin z gry) · Chain Trick / Łańcuszek · zostaje |
| 8 | `AT_Piercing_I` (+II) | Piercing Shot / Przebijający strzał | linia 20 m przez wszystkich wrogów, rzut Siły, powalenie + losowy debuff | ★ **Through and Through / Na wylot** · Skewer / Nadzianie · (EN zostać nie może: kolizja z akcją gry) |
| 10 | `AT_Detonator` | Detonator / Detonator | teleport do celu z Krwawieniem, Zatruciem i Rozżarzeniem, cios sztyletem odpala całe pozostałe obrażenia debuffów | ★ **The Prestige / Prestiż** (trzeci, ostatni akt sztuczki magicznej) · zostaje |
| 10 | `AT_Interrupt_Sentinel` + `AT_Sentinel` | Umbral Sentinel / Strażnik mroku | przełącznik: przechwytuje atak wroga na sojusznika (atak anulowany), za Triki | ★ **Misdirection / Odwrócenie uwagi** · zostaje |
| 14 | `AT_Interrupt_Vanish` + `AT_VanishingArcher` | Vanishing Archer / Znikający łucznik | reakcja po trafieniu: niewidzialność + teleport 3 m, przewaga w ataku | ★ **Vanishing Act / Numer ze zniknięciem** · zostaje |
| 20 | `AT_GrandFinale` | Grand Finale / Wielki finał | 3 kolejne Szybkie sztuczki bez dopłaty, powtórka nie zeruje pokazu | ★ zostaje |

## B. Pasywki i zasób

| Poz. | Wpis | Teraz EN / PL | Co robi | Propozycje EN / PL |
|---|---|---|---|---|
| 1 | zasób `AT_Tricks` | Tricks / Triki | zasób klasy | ★ zostaje |
| 1 | `AT_TricksShortRest` | Catch Your Breath / Złap oddech | krótki odpoczynek odnawia połowę Trików | ★ **Intermission / Antrakt** (przerwa w przedstawieniu) · zostaje |
| 1 | `AT_Moc` | Trickster's Edge / Atut sztukmistrza | dodatkowe obrażenia zdolności klasy na celach z moim debuffem | ★ zostaje · Coup de Grâce / Cios łaski |
| 1 | `AT_Ace` (w opisie Mocy) | Ace in the Hole / As w rękawie | pudło → przewaga na następny atak w ten cel; trafienie zdolnością w cel z debuffem → +1 Trik | ★ zostaje |
| 1 | `AT_Evasion` | Evasion / Odskok | mechanika gry | zostaje (nazwa z gry) |
| 3 | `AT_ShieldOfTricks` | Shield of Tricks / Tarcza ze sztuczek | każdy wydany Trik daje tymczasowe PW (limit na walkę) | ★ **Smoke and Mirrors / Dym i lustra** · zostaje |
| 3 (A) | `AT_Tempo` | Tempo / Tempo | +2 Triki na start tury (+3 po turze na zero), nic po zwykłym ataku | ★ zostaje · Rhythm / Rytm |
| 3 (A) | `AT_Showman` | Showman / Showman | różne zdolności z rzędu budują Pokaz: Charyzma do ataku, po 4. sojusznicy +1 | ★ EN zostaje, PL **Mistrz ceremonii** · PL Popisowiec · zostaje |
| 3 (B) | `AT_Curtain` | Curtain Call / Kurtyna | na start walki tymczasowe PW jak za 2 Triki, wyższy limit Tarczy | ★ **Curtain Rise / Podniesienie kurtyny** · Opening Act / Akt otwarcia |
| 3 (B) | `AT_Bow` | Take a Bow / Ukłon | daje skill Ukłon | ★ zostaje (pasywka = nazwa skilla) |
| 3 (B) | `AT_Audience` | Audience / Publiczność | zabicie wroga z moim debuffem → +1 Trik, raz na rundę | ★ **Applause / Oklaski** · Crowd Pleaser / Ulubieniec publiczności |
| 3 (B) | `AT_LongShow` | Long Show / Długi pokaz | lekkie debuffy trwają 3 tury zamiast 2 | ★ **Encore / Bis** · zostaje |
| 4 | `AT_QuickTricks` | Quick Tricks / Szybkie sztuczki | przełącznik: akcja zamiast akcji kosztuje Triki (dopłata 1, 2, 4, 8) | ★ zostaje · No Intermission / Bez przerwy |
| 6 / 11 | `AT_Mastery_II/III` | Trick Mastery II/III / Mistrzostwo trików II/III | opis ulepszeń skilli | ★ zostaje |
| 7 | `AT_ShadowArcher` | Shadow Archer / Cienisty łucznik | widzenie w ciemności; w zaciemnieniu zdolności tańsze o 1 Trik | ★ **Lights Out / Zgaszone światła** · zostaje |
| 8 | `AT_Ladder` | Refund Ladder / Drabinka zwrotów | krytyk, zabójstwo, 4. zdolność pokazu → zwrot: akcja, potem akcja dodatkowa, potem Trik | ★ **Standing Ovation / Owacja na stojąco** · Momentum / Rozpęd |
| 12 | `AT_FabledHuntress` | Fabled Huntress / Baśniowa łowczyni | krytyk na 19–20 | ★ **Lucky Draw / Szczęśliwe rozdanie** · Dead Eye / Sokole oko |
| 17 | `AT_LastTrick` | Last Trick / Ostatni trik | start tury z 0 Trików → pierwsza zdolność z przewagą | ★ **Nothing Up My Sleeve / Nic w rękawie** · zostaje |
| 18 | `AT_GrandShow` | Grand Show / Wielki pokaz | po 4. zdolności pokazu kolejne różne zdolności + Charyzma do obrażeń | ★ zostaje |

## Do zgrania z nazwami
- Jeśli Detonator = **Prestiż**, można domknąć motyw trzech aktów sztuczki (Pledge / Turn / Prestige, PL Obietnica / Zwrot / Prestiż) w innych nazwach; na razie tylko Prestiż.
- Showman: słowo „Show” w opisach (licznik) → PL „Pokaz”; zostaje spójne z „Wielki pokaz”.
- Nazwa klasy „Arrow Trickster” bez zmian (ewentualne karty to osobna decyzja autora).
- Po decyzji: zmiana nazw = tylko loca EN/PL (uchwyty bez zmian), rejestr i kod bez zmian; ikony „do zmiany” dobieram do nowych nazw i działania.

## Nazwy ostateczne (decyzje autora, 2026-12-03) — WDROŻONE
**EN bez zmian** (decyzja autora: angielskie nazwy zostają jak były; propozycje EN wyżej nieaktualne). Zmienione tylko PL.
Bez zmian także PL: Ukłon, Szybkie sztuczki, As w rękawie, Wielki pokaz, Wielki finał, Mistrzostwo trików II/III, Odskok, Triki.
Szybka ręka → Przetasowanie: wybór Claude'a na prośbę autora.

| Wpis | EN (bez zmian) | PL było | PL jest |
|---|---|---|---|
| `AT_Lacerating` (+II, III) | Lacerating Arrow | Rozdzierająca strzała | Rozdanie |
| warianty Lacerating | Lacerating Arrow: Bleed / Poison / Ignite / Bane / Hobble / Expose | Rozdzierająca strzała: Krwawa rana / Toksyna / Rozżarzenie / Niedola / Okulawienie / Odsłonięcie | Rozdanie: Krwawienie / Zatrucie / Rozżarzenie / Zguba / Okulawienie / Odsłonięcie |
| statusy `AT_BLEEDING/POISONED/BANE_*` | bez zmian | Krwawa rana / Toksyna / Niedola (I, II) | Krwawienie / Zatrucie / Zguba (I, II) |
| `AT_Volley` (+II, III) | Trick Volley | Salwa sztuczek | Deszcz sztuczek |
| Salwa III: zestaw | Embers and Bane | Żar i niedola | Żar i zguba |
| `AT_UmbralStep` (+II, III) | Umbral Step | Krok w mroku | Mignięcie |
| `AT_Teleporting` | Teleporting Shot | Strzał teleportujący | Asysta |
| `AT_Sleight` (+II, III) | Sleight of Hand | Szybka ręka | Przetasowanie |
| `AT_Aimed` (+II, III) | Aimed Shot | Wymierzony strzał | Gwóźdź programu |
| `AT_Split` | Splitting Shot | Rozszczepiony strzał | Seria |
| `AT_Piercing_*` | Piercing Shot | Przebijający strzał | Przebicie |
| `AT_Detonator` (+ Cios) | Detonator | Detonator / Cios Detonatora | Prestiż / Cios Prestiżu |
| `AT_Sentinel` + przerwanie, `AT_Sentinel_Shot` | Umbral Sentinel / Sentinel Shot | Strażnik mroku / Strzał strażnika | Odwrócenie uwagi / Odwrócenie uwagi: strzał |
| `AT_VanishingArcher` + przerwanie | Vanishing Archer | Znikający łucznik | Wyparowanie |
| `AT_TricksShortRest` | Catch Your Breath | Złap oddech | Oddech |
| `AT_Moc` | Trickster's Edge | Atut sztukmistrza | Atut |
| `AT_ShieldOfTricks` | Shield of Tricks | Tarcza ze sztuczek | Dym i lustra |
| `AT_Tempo` | Tempo | Tempo | Rytm |
| `AT_Showman` | Showman | Showman | Mistrz ceremonii |
| `AT_Curtain` | Curtain Call | Kurtyna | Podniesienie kurtyny |
| `AT_Audience` | Audience | Publiczność | Oklaski |
| `AT_LongShow` | Long Show | Długi pokaz | Bis |
| `AT_ShadowArcher` | Shadow Archer | Cienisty łucznik | Zgaszone światło |
| `AT_Ladder` | Refund Ladder | Drabinka zwrotów | Owacja na stojąco |
| `AT_FabledHuntress` | Fabled Huntress | Baśniowa łowczyni | Sokole oko |
| `AT_LastTrick` | Last Trick | Ostatni trik | Podwinięte rękawy |

Wdrożenie (2026-12-03): `polish.xml` 111 tekstów (nazwy + odwołania w opisach, odmiana i rodzaj gramatyczny poprawione), `version` +1 tych uchwytów w EN i PL oraz w odwołaniach (`tools/stats_src`, `ProgressionDescriptions.lsx`). `check_mod` PASS, offline static PASS.
Uwaga: Krwawienie i Zatrucie mają teraz te same nazwy PL co statusy z gry (Bleeding/Poisoned); to inne statusy (`AT_`), więc na celu mogą stać dwa „Krwawienia”.

## Do zrobienia w osobnej sesji
- **Mignięcie (dawny Krok w mroku):** zmiana oprawy teleportu: kolor dymu albo styl z dymu na błysk. Pliki efektów `AT_VFX_*` w `Public/<mod>/Assets/Effects/` (MultiEffectInfos), wpis `AT_UmbralStep*` w `tools/stats_src`.
