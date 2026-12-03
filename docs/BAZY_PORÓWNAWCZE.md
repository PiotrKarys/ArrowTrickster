# Bazy porównawcze: topowe buildy BG3 i Nightbringer (stan 2026-12-01)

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
| **Nightbringer** (mod) | Cha 20 na 8, Ostrze z cienia (atak i obrażenia z Cha, Force), miecz dwuręczny + GWF. Nightfall = broń + 1k4…10k4 (co 2 poziomy), wymaga Piętna Nocy i przewagi/sojusznika. Ataki na akcję 1/2/3 (1/5/11). Tura 1: Klatka ciemności (Piętno + Oślepienie = przewaga do końca walki), potem Nightfall | mod tej samej kategorii co AT (klasa z własną mechaniką i LevelMapami) |
| **Nightbringer (boss)** | jak wyżej + Północne łowy od 10 (raz na długi odpoczynek): podatność na Force, obrażenia ×2 | ich „nova” na ważną walkę |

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

## Nightbringer: źródło i niepewności
- Dane: `BG3Reference/Nightbringer/Public/NIGHTBRINGER_438_.../` — `Progressions.lsx` (ataki 5/11, sloty czarów do 9. kręgu), `LevelMapValues.lsx` (`Nightfall_NB438` 1k4…10k4, `EchoOfOblivion_NB438` 1k10…10k10), `Spell_Target.txt` (`Target_Nightfall_NB438`, `Target_CageOfDarkness_NB438`), `Status_BOOST.txt` (`SHADOWFORGEDBLADE_NB438`, `DEVOURINGNIGHT_NB438`), opisy z `english.xml`.
- Założone, niesprawdzone w grze: Dodatkowy atak działa z Nightfall (wskazówka: `AI_HELPER_EXTRAATTACK` w `SpellProperties`); obrażenia Ostrza z cienia liczą Cha (jak Pakt Ostrza); featy na 4/8/12 (progresja nie ma własnych); Klatka dostępna w każdej walce (wariant Oka Nocy raz na krótki odpoczynek).
- Pominięte: Echo zapomnienia (+Nk10 po zabójstwie Nightfall, nie działa na 1 cel), Pożerająca noc (maks. obrażenia Force przez 2 tury za akcję: w modelu wychodzi mniej więcej na zero), pełne czarowanie (Haste, Hold Monster, Banishment…: Haste koliduje z koncentracją Klatki).
- Wniosek o samym modzie: 1. tura bez obrażeń (Klatka), potem bardzo równe tury. Poza walkami z „Północnymi łowami” jest na poziomie wojownika łucznika; z nimi od 10 to ok. 2× topki vanilli.
