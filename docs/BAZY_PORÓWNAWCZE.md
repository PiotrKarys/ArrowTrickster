# Bazy porównawcze: topowe buildy BG3 i Nightbringer (stan 2026-12-06)

Stałe punkty odniesienia do balansu AT. Liczy je `python -I tools/vanilla_top_model.py`; zmiany założeń wpisywać tu i w skrypcie jednocześnie.

## Wspólne założenia (takie same jak w `tools/balance_model.py` dla AT)
- Walka 4 tur, 1 cel, wartości oczekiwane, krytyk 5% (podwaja kości).
- KP celu 13 / 14 / 15 / 16 (poz. 1–4 / 5–8 / 9–11 / 12+). Broń +0 / +1 / +2 / +3 (poz. 1 / 5 / 9 / 12).
- **Bez** Haste (poza kolumną „Wojownik + Haste”), eliksirów, przedmiotów „przy trafieniu” i przewagi z terenu. Z pełnym sprzętem Aktu 3 topki rosną o ok. 25–40% (AT też).
- Poz. 13–20: UnlockLevelCurve (`BG3Reference/UnlockLevelCurve/.../Progressions.lsx`). Multiclassy biorą dalej poziomy Wojownika (feat na 14, trzeci atak na akcję na 19).
- To szacunki modelu, nie pomiar w grze; rząd wielkości ±15%.

## Buildy
| Build | Podział i rdzeń | Dlaczego w bazie |
|---|---|---|
| **Throwzerker** | Barbarzyńca Berserker 1–5 (Tavern Brawler na 4) / Łotr Złodziej 6–8 / Wojownik 9+ (Action Surge na 10). Rzut k6, Str ×2 do trafienia i obrażeń, szał +2, rzut szału jako akcja dodatkowa, druga akcja dodatkowa od Złodzieja | najwyższe obrażenia ciągłe w rankingach |
| **Gloom Stalker / Assassin** | Łowca 1–5 (Archery, SS na 4) / Łotr Skrytobójca 6–8 / Wojownik 9+. Dwie kusze ręczne, Dread Ambusher, Sneak Attack, Assassinate (przewaga w 1. turze od 8) | najmocniejsza 1. tura; łucznik jak AT |
| **Wojownik łucznik** | Mistrz bitewny 1–20, Archery, SS na 4, dwie kusze ręczne, kości przewagi (1 na turę), Action Surge w turze 1 (od 17 także w 2.), ataki na akcję 1/2/3/4 (1/5/11/20) | klasyczny łucznik vanilli; „top” z sesji 28.11 |
| **Wojownik + Haste** | jak wyżej + dodatkowa akcja każdej tury (Haste od sojusznika) | sufit vanilli z buffem |
| **Mnich Otwartej Dłoni** | Mnich 1–20, Tavern Brawler na 4, Str 20 na 8, Grad ciosów co turę, kostka k4/k6/k8/k10 (1/5/11/17) | „Best Damage Dealer” w rankingach, najmocniejszy na 4–8 |
| **Nightbringer (bazowy model)** | Bez modów dodatkowej broni/zbroi: Cha 20 na 8, Ostrze z cienia (atak i obrażenia z Cha, Force), broń dwuręczna + GWF. Nightfall = broń + 1k4…10k4 (co 2 poziomy), wymaga Piętna Nocy i przewagi/sojusznika. Ataki na akcję 1/2/3 (1/5/11). | Pozostaje porównaniem klasy bez dodatkowego ekwipunku |
| **Nightbringer (boss, bazowy model)** | Jak wyżej + Północne łowy od 10 (raz na długi odpoczynek): podatność na Force, obrażenia ×2 | „Nova” na ważną walkę; bez paczek weapon/armor |

## Wyniki: średnia z 4 tur (w nawiasie 1. tura)
| Poz. | Throwzerker | Gloom/Assassin | Wojownik | Wojownik + Haste | Mnich | Nightbringer | Nightbringer boss |
|---|---|---|---|---|---|---|---|
| 1 | 5,7 (5,7) | 6,8 (6,8) | 7,8 (7,8) | 12,9 (12,9) | 7,4 (7,4) | 4,7 (2,4) | 4,7 |
| 2 | 5,7 (5,7) | 7,8 (7,8) | 9,1 (12,9) | 14,2 (17,9) | 11,1 (11,1) | 4,7 (2,4) | 4,7 |
| 3 | 10,0 (5,7) | 10,0 (16,3) | 12,5 (16,3) | 17,5 (21,3) | 11,1 (11,1) | 10,7 (0) | 10,7 |
| 4 | 21,6 (12,3) | 18,0 (26,0) | 19,7 (26,0) | 28,1 (34,5) | 28,7 (28,7) | 12,8 (0) | 12,8 |
| 5 | 38,4 (27,9) | 30,8 (40,0) | 35,1 (49,8) | 54,7 (69,4) | 48,2 (48,2) | 31,6 (0) | 31,6 |
| 6 | 38,4 (27,9) | 32,2 (41,4) | 39,8 (56,7) | 62,3 (79,2) | 48,2 (48,2) | 31,6 (0) | 31,6 |
| 7 | 38,4 (27,9) | 32,2 (41,4) | 39,8 (56,7) | 62,3 (79,2) | 48,2 (48,2) | 35,4 (0) | 35,4 |
| 8 | 52,3 (41,8) | 38,8 (64,0) | 44,7 (63,9) | 70,4 (89,6) | 55,8 (55,8) | 37,7 (0) | 37,7 |
| 9 | 55,9 (44,7) | 43,9 (70,7) | 50,5 (72,3) | 79,5 (101,3) | 59,6 (59,6) | 43,8 (0) | 43,8 |
| 10 | 63,3 (74,5) | 51,8 (102,4) | 51,2 (73,0) | 80,2 (102,0) | 59,6 (59,6) | 43,8 (0) | 87,6 |
| 11 | 63,3 (74,5) | 51,8 (102,4) | 69,3 (102,0) | 112,9 (145,6) | 63,6 (63,6) | 71,8 (0) | 143,5 |
| 12 | 67,4 (79,2) | 60,0 (116,6) | 72,7 (106,9) | 118,3 (152,6) | 67,4 (67,4) | 74,0 (0) | 147,9 |
| 13 | 67,4 (79,2) | 63,4 (120,8) | 77,8 (114,5) | 126,7 (163,4) | 67,4 (67,4) | 80,9 (0) | 161,9 |
| 14 | 75,4 (88,8) | 68,9 (129,1) | 77,8 (114,5) | 126,7 (163,4) | 67,4 (67,4) | 80,9 (0) | 161,9 |
| 15 | 75,4 (88,8) | 68,9 (129,1) | 77,8 (114,5) | 126,7 (163,4) | 67,4 (67,4) | 87,1 (0) | 174,1 |
| 16 | 75,4 (88,8) | 68,9 (129,1) | 77,8 (114,5) | 126,7 (163,4) | 67,4 (67,4) | 87,1 (0) | 174,1 |
| 17 | 75,4 (88,8) | 72,1 (132,1) | 96,0 (122,0) | 148,1 (174,2) | 71,4 (71,4) | 93,8 (0) | 187,7 |
| 18 | 75,4 (88,8) | 72,1 (132,1) | 96,0 (122,0) | 148,1 (174,2) | 71,4 (71,4) | 93,8 (0) | 187,7 |
| 19 | 97,6 (124,2) | 95,6 (174,1) | 96,0 (122,0) | 148,1 (174,2) | 71,4 (71,4) | 100,0 (0) | 200,0 |
| 20 | 97,6 (124,2) | 95,6 (174,1) | 122,0 (156,8) | 191,5 (226,3) | 71,4 (71,4) | 100,0 (0) | 200,0 |

## Nightbringer: źródło i niepewności bazowego modelu
- Dane: `BG3Reference/Nightbringer/Public/NIGHTBRINGER_438_.../` — `Progressions.lsx` (ataki 5/11, sloty czarów do 9. kręgu), `LevelMapValues.lsx` (`Nightfall_NB438` 1k4…10k4, `EchoOfOblivion_NB438` 1k10…10k10), `Spell_Target.txt` (`Target_Nightfall_NB438`, `Target_CageOfDarkness_NB438`), `Status_BOOST.txt` (`SHADOWFORGEDBLADE_NB438`, `DEVOURINGNIGHT_NB438`), opisy z `english.xml`.
- Założone, niesprawdzone w grze: Dodatkowy atak działa z Nightfall (wskazówka: `AI_HELPER_EXTRAATTACK` w `SpellProperties`); obrażenia Ostrza z cienia liczą Cha (jak Pakt Ostrza); featy na 4/8/12 (progresja nie ma własnych); Klatka dostępna w każdej walce (wariant Oka Nocy raz na krótki odpoczynek).
- Pominięte: Echo zapomnienia (+Nk10 po zabójstwie Nightfall, nie działa na 1 cel), Pożerająca noc (maks. obrażenia Force przez 2 tury za akcję: w modelu wychodzi mniej więcej na zero), pełne czarowanie (Haste, Hold Monster, Banishment…: Haste koliduje z koncentracją Klatki).
- Wniosek o samym modzie: 1. tura bez obrażeń (Klatka), potem bardzo równe tury. Poza walkami z „Północnymi łowami” jest na poziomie wojownika łucznika; z nimi od 10 to ok. 2× topki vanilli.

## Nightbringer z bronią i pełnym setem — dodatkowy benchmark (2026-12-06)

Bazowe tabele wyżej nadal izolują klasę od ekwipunku. Poniższe wyniki to osobny, „wyekwipowany” punkt odniesienia dla Arrow Trickster; liczby wylicza `python -I tools/vanilla_top_model.py`.

### Konfiguracje
- **Pełny set Dreamvein:** `Armor_NB438` (napierśnik), `Gloves_NB438`, `Boots2_NB438` (Dreamstrider), `Helmet_NB438` (Dreamvein Diadem), `Cape_NB438` (Dreamvein Cloak). To dokładnie zawartość `Chest_NB438_TT`; użycie `Boots2_NB438` wraz z napierśnikiem aktywuje aurę setu.
- **Miecze:** `VorrakSul_Final_NB438` w głównej ręce + `VorrakNox_Final NB438` w drugiej, oba z „Nightbringer Weapons (New Version)”. Oba mają 1k6, zaklęcie broni +3 i `Balancing_NB438`; Nox odblokowuje Nightfall z drugiej ręki.
- **Włócznia:** `Spear_NB438` z tej samej nowej skrzyni. Ma 2k6, +3, używa Spellcasting Ability i zadaje Force. Poza Nightmare Realm nakłada dodatkowo −10 do trafienia i obrażeń.
- **Styl walki:** tabela zakłada Two-Weapon Fighting od poziomu 4 dla obu konfiguracji, aby zachować ten sam wybór klasy przy zamianie broni. Włócznia nie dostaje więc bonusu Great Weapon Fighting; można policzyć go jako odrębny build przez `nightbringer_equipped(..., style="great_weapon")`.
- **Źródła:** weapon chest 2: `TreasureTable.txt:22`; miecze/włócznia: weapon `Weapon.txt:149`, `:172`, `:243`; chest z pełnym setem: armor `TreasureTable.txt:2`, itemy `Armor.txt:21`, `:40`, `:61`, `:80`, `:99`. Nightfall i kość z poziomu: `Nightbringer/Stats/Generated/Data/Spell_Target.txt:1`, `Nightbringer/Levelmaps/LevelMapValues.lsx:28`; Extra Attack: `Nightbringer/Progressions/Progressions.lsx:63`, `:125`. Modyfikatory broni: weapon `Passive.txt:45`, `:50`, `Status_BOOST.txt:9`; efekty zbroi: armor `Passive.txt:16`, `:44`, `:54`, `:58`, `Status_BOOST.txt:36`, downed status `Status_DOWNED.txt:18`.

### Wyniki — średnie obrażenia na turę, 4 rundy, 1 cel

| Poz. | Dwa miecze, poza Realm | Włócznia, poza Realm | Włócznia, Realm przez 2 rundy* | Włócznia, Realm przez 4 rundy** |
|---|---:|---:|---:|---:|
| 1 | 6,5 | 1,9 | 15,9 | 29,8 |
| 2 | 6,5 | 1,9 | 15,9 | 29,8 |
| 3 | 20,0 | 3,3 | 19,0 | 35,8 |
| 4 | 25,0 | 4,0 | 20,6 | 38,5 |
| 5 | 46,0 | 12,2 | 39,6 | 71,1 |
| 6 | 46,0 | 12,2 | 39,6 | 71,1 |
| 7 | 53,2 | 14,8 | 45,1 | 80,4 |
| 8 | 56,5 | 17,0 | 47,9 | 84,5 |
| 9 | 63,8 | 19,9 | 53,6 | 93,9 |
| 10 | 67,0 | 22,4 | 56,4 | 97,9 |
| 11 | 96,7 | 38,2 | 84,3 | 143,2 |
| 12 | 95,6 | 35,4 | 82,7 | 141,7 |
| 13 | 106,3 | 42,9 | 92,2 | 155,9 |
| 14 | 106,3 | 42,9 | 92,2 | 155,9 |
| 15 | 115,9 | 47,5 | 100,1 | 168,6 |
| 16 | 115,9 | 47,5 | 100,1 | 168,6 |
| 17 | 126,3 | 55,8 | 109,8 | 182,4 |
| 18 | 126,3 | 55,8 | 109,8 | 182,4 |
| 19 | 135,9 | 60,8 | 117,8 | 195,1 |
| 20 | 135,9 | 60,8 | 117,8 | 195,1 |

- `Realm przez 2 rundy`: model aktywuje Realm w dwóch ostatnich rundach; to ilustracja okna, nie gwarantowany uptime.
- `Realm przez 4 rundy`: górny pułap, Realm aktywny od początku walki. Opis płaszcza deklaruje warunkowe wywołanie Realm po zejściu do 0 PW; dokładny trigger wymaga testu w grze.

### Co model obejmuje
- Nightfall używa bazowych kości broni + `Nightfall_NB438` (1k4…10k4), +3 z enchantu oraz Charyzmy z Ostrza z cienia. Miecze mają karę `Balancing`: −2 na poz. 1–4, −1 na 5–9, 0 od 10; włócznia poza Realm ma dodatkowe −10.
- `NightmareCritical_NB438`: próg krytyka −1, a w Realm −2; korzyść z przewagi po Klatce albo przez status Realm jest uwzględniona.
- Miecze korzystają z jednego ataku z drugiej ręki na akcję dodatkową; Realm włóczni wykorzystuje hełmowy efekt zamiany akcji i akcji dodatkowej do jednego dodatkowego użycia Nightfall. Poziomy Extra Attack liczone jak w bazowym modelu.
- Pełny set daje również obronę/użyteczność, których nie przeliczamy na DPR: napierśnik czyni noszącego podatnym na wszystkie typy obrażeń, płaszcz dodaje 2 obrażenia otrzymywane przy trafieniu, rękawice ustawiają minimum Zręczności (16/18/20 na poziomach 1/5/10), hełm daje reakcję, a buty ruch i aurę.

### Ograniczenia i interpretacja
- To nadal szacunek modelowy, nie test w grze. Założenie, że Extra Attack zwiększa liczbę ataków Nightfall, pozostaje niepotwierdzone. Dodatkowa akcja z hełmu została policzona jako jedno dodatkowe użycie Nightfall, nie jako pełny kolejny pakiet Extra Attack.
- Kolumna „Realm przez 2 rundy” zakłada korzystne okno w rundach 3–4. Rzeczywisty moment wyzwolenia zależy od zejścia do 0 PW i późniejszego zabójstwa; efekt może nie wystąpić w danej walce.
- W danych płaszczowy status downed usuwa `CLOAKDOWNED_NB438` przy odzyskaniu PW (`Status_DOWNED.txt:18`), a pasywka Realm sprawdza ten status przy killing blow (`Passive.txt:58`); powiązanie wymaga potwierdzenia w grze.
- Pominięto zabójstwa, Echo, leczenie włóczni, obrażenia zwrotne/podatność setu, czary poboczne i sojuszników. Północne łowy pozostają osobnym wariantem bossowym starej tabeli.
- Nie używać kolumny „Realm przez 4 rundy” jako stałej bazowej siły Nightbringera. Dla zwykłej walki najbardziej reprezentatywna jest para mieczy; włócznia jest warunkowym narzędziem w krótkim oknie Realm.
