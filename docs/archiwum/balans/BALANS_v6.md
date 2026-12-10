> NIEAKTUALNY: nie używać do liczb; źródłem prawdy są kod i `tools/balans.json` (stan z 2026-12-08).

# Balans v6 (obecna klasa = wersja boosted) — model Monte Carlo, 2026-12-04

Liczy: `python -I tools/balance_v6.py [--levels 5,9] [--n 3000] [-v] [--json plik]` (**NIE UŻYWAĆ do liczb — model nieaktualny**, patrz etykieta na górze). Bazy: `tools/vanilla_top_model.py` (te same założenia co `docs/BAZY_PORÓWNAWCZE.md`; nowa zmienna `ACS` = premia KP bossa).
**Zastępuje `docs/archiwum/balans/BALANS_v1.0.md`**: tamten model (`balance_model.py --v4`) liczył klasę sprzed przebudowy bez rang (stara Salwa, kubek bez poziomów, Seria na 5, Mistrzostwo 6/11).
Szacunek ±10–15% (polityka gracza, uproszczenia); służy do porównań, nie do pojedynczych liczb. Szum Monte Carlo przy n=3000: ok. ±1%.

Kolumna `NB` w tym raporcie pozostaje bazowym Nightbringerem bez dodatkowych modów wyposażenia. Osobne porównanie z paczką Nightbringer Weapons i pełnym Dreamvein setem (dwa miecze / włócznia poza Realm / włócznia w Realm) jest w `docs/BAZY_PORÓWNAWCZE.md`.

## Założenia (wspólne z bazami)
- 4 rundy, wartości oczekiwane, KP 13/14/15/16 (poz. 1–4 / 5–8 / 9–11 / 12+), łuk +0/+1/+2/+3 (1/5/9/12) tylko do trafienia skillami (obrażenia skilli bez magii łuku, jak w danych).
- Zr 3/4/5 (1/4/8), Cha 3/4/5 (1/12/16): po 16 Zr 20 i Cha 20 (decyzja autora 2026-12-04). Bez Sharpshootera, Haste, przedmiotów, towarzyszy, cienia, wysokiego terenu.
- Zwykły atak AT: krótki łuk 1k6 (ekwipunek startowy, decyzja autora 2026-12-03), jeden atak (klasa nie ma Dodatkowego ataku).
- Scenariusze: **1 cel**; **3 wrogów** skupionych (Salwa trafia wszystkich, Seria skacze po kolejnych, Przebicie trafia 2 z 3), wrogowie przeżywają 4 rundy; **boss** = 1 cel, KP +3, rzut na Siłę +3. Topki i Nightbringer w grupie liczone jak na 1 cel (w bazach nie mają ataków obszarowych); Nightbringer w scenariuszu boss z Północnymi łowami (od 10, ich „nova” na ważną walkę).

## Zasady AT w modelu (źródło w kodzie)
| Mechanika | Model | Źródło |
|---|---|---|
| Pula | 2/4/6/8 (1/5/9/17) + (Zr+Cha)/4 | `Progressions.lsx`, `Passive.txt` `AT_TricksPool` |
| Rozdanie | 1 trik, atak, 1k8+Zr+premia (0/1/2/3 na 1/5/9/12), Moc, debuff 2×k20 od 7 (91%) | `Spell_Projectile.txt:44`, LevelMapy, `DebuffRoll.lua:32` |
| Deszcz sztuczek | 2 triki, atak na każdy cel w 3 m, 1k4 (+Moc raz na cel); po trafieniu 1 albo 2 dodatkowe strzały (k20+Zr+biegłość, 20 = 2k4); każda trafiona: k20 od 10 na losowy DoT pary | `Spell_Target.txt:38`, `Volley.lua:24-29` |
| Seria | 1 trik, max(1,1k8−2+Zr+premia), skoki na cel 2/3 za 1/2 triki, skok = rzut ataku, połowa Mocy (1k4), przeniesienie debuffu k20 od 10 | `Spell_Projectile.txt:211`, `Splitting.lua:42,280` |
| Gwóźdź programu | 2 triki, raz na turę, 1k8+poziom+2×Zr+2k8/3k8/4k8 (5/7/11), ranga I −1 do trafienia | `Spell_Projectile.txt:139-172`, `Passive.txt` `AT_Mastery_I` |
| Przebicie | 2 triki, rzut na Siłę (ST 8+biegłość+Cha), obrażenia zawsze 1k6+Zr+premia + Moc; oblany: przewrócenie + losowy debuff k20 od 10 | `Spell_Zone.txt:20-55`, `Piercing.lua:18` |
| Prestiż | 3 triki bez akcji, raz na walkę, cel z 3 DoT-ami: 2k10 za każdą rodzinę (z Zgubą i przewróceniem) + Moc + wszystkie pozostałe tiki | `Detonator.lua:10-16` |
| Kubek | nowy = poziom I na 1 turę (Bis 2); jest = +1 (Bis +2); ≥4 tury i poziom < maks. = poziom +1 i 2 tury; tik na starcie tury celu = poziom×k4 | `DebuffRoll.lua:39-44`, `LongShow.lua:13-14`, `Status_BOOST.txt` |
| Moc | 1k4/2k4/3k4 (1/5/9), gdy cel ma mój debuff przed trafieniem | `Power.lua`, LevelMapa `AT_Moc` |
| As w rękawie | pudło skillem = ułatwienie na ten cel; trafienie oznaczonego celu z moim debuffem = +1 trik | `Ace.lua` |
| Zwykły atak | +1 trik raz na rundę przy trafieniu; kasuje Tempo następnej tury i Show | `Tempo.lua:35`, `TurnCounter.lua:177` |
| Tempo | 1. tura +1, potem +3 (tura skończona z 0) / +2 | `Tempo.lua:25-26` |
| Rytm (Showman) | +Cha do trafienia od 2. innego skilla w turze; powtórka zeruje ciąg | `TurnCounter.lua:155-166` |
| Szybkie sztuczki | skill bez akcji za dopłatę 1/2/4/8 w turze | `TurnCounter.lua:28` |
| Przetasowanie | akcja dodatkowa, raz na turę, +Cha trików; od 7 +1k4 do trafienia na 2 tury | `Spell_Shout.txt:15,43` |
| Owacja (8) | krytyk skilla / 4. inny skill w turze: zwrot akcji, potem akcji dodatkowej, potem triku | `Ladder.lua`, `TurnCounter.lua:171` |
| Bis | kubek +2; Ukłon: akcja dodatkowa raz na walkę, następny skill bez kosztu trików | `LongShow.lua`, `Bow.lua` |
| 12 / 17 / 18 / 20 | krytyk od 19; tura od 0 trików = ułatwienie 1. skilla; od 5. innego skilla +Cha do obrażeń; 3 Szybkie sztuczki bez dopłaty, potem 1/4/8 | `Passive.txt`, `LastTrick.lua`, `TurnCounter.lua:165`, `:186` |

**Gracz:** w każdej chwili wybiera ruch o najwyższej wartości oczekiwanej (obrażenia do końca walki, z przyszłymi tikami DoT) minus koszt w trikach × λ; λ przeszukane osobno dla każdego poziomu i konfiguracji (0–6). Akcja dodatkowa: Wielki finał w 1. turze, Przetasowanie, gdy zwrot nie przepada, Ukłon przed drogim skillem.
**Pominięte:** zabójstwa (Publiczność, zwrot Prestiżu, Owacja za zabójstwo), obrona (Tarcza, Kurtyna, Strażnik, Znikający łucznik), Mignięcie, cień (Zgaszone światło), premie dla sojuszników.

**Polityka (od 10):** przeszukane też warianty Prestiżu: gonić go (premia za nową rodzinę DoT), trzymać do ostatniej tury albo nie używać. W wynikach (`-v`) λ ma dopisek `/gon`, `/ost` albo `/bezP`.

## Wyniki (n=3000, średnie obrażenia na turę z 4 rund, suma po celach)
Kolumny: **Tempo** / **T+Bis** / **Rytm** / **R+Bis** = wybór z poz. 3 (Tempo albo Rytm) i z poz. 6 (Bis albo inna opcja); od 9 klasa ma Tempo i Rytm naraz. **top4** = średnia 4 topek vanilli (`BAZY_PORÓWNAWCZE.md`), **NB** = Nightbringer. **best** = najlepsza konfiguracja AT (w praktyce zawsze z Bis od 3).

### 1 cel
| Poz. | Tempo | T+Bis | Rytm | R+Bis | top4 | best % top4 | NB | best % NB |
|---|---|---|---|---|---|---|---|---|
| 1 | 6,5 | – | – | – | 7,8 | 82% | 4,7 | 138% |
| 2 | 6,5 | – | – | – | 11,1 | **58%** | 4,7 | 138% |
| 3 | 7,0 | 9,1 | 6,5 | 9,1 | 12,5 | 73% | 10,7 | 85% |
| 4 | 19,0 | 22,6 | 10,1 | 12,4 | 28,7 | 79% | 12,8 | 177% |
| 5 | 27,9 | 35,2 | 20,1 | 25,0 | 48,2 | 73% | 31,6 | 111% |
| 6 | 28,7 | 35,7 | 20,4 | 25,1 | 48,2 | 74% | 31,6 | 113% |
| 7 | 34,4 | 43,5 | 23,4 | 30,3 | 48,2 | 90% | 35,4 | 123% |
| 8 | 40,6 | 53,4 | 26,4 | 37,2 | 55,8 | 96% | 37,7 | 142% |
| 9 | 56,4 | 63,7 | | | 59,6 | 107% | 43,8 | 146% |
| 10 | 52,6 | 64,6 | | | 63,3 | 102% | 43,8 | 148% |
| 11 | 57,2 | 69,8 | | | 69,3 | 101% | 71,8 | 97% |
| 12 | 67,6 | 75,5 | | | 72,7 | 104% | 74,0 | 102% |
| 13 | 70,4 | 78,1 | | | 77,8 | 100% | 80,9 | 96% |
| 14 | 71,3 | 79,0 | | | 77,8 | 102% | 80,9 | 98% |
| 15 | 72,1 | 80,0 | | | 77,8 | 103% | 87,1 | 92% |
| 16 | 73,6 | 85,0 | | | 77,8 | 109% | 87,1 | 98% |
| 17 | 81,6 | 94,1 | | | 96,0 | 98% | 93,8 | 100% |
| 18 | 82,6 | 95,1 | | | 96,0 | 99% | 93,8 | 101% |
| 19 | 83,5 | 96,0 | | | 97,6 | 98% | 100,0 | 96% |
| 20 | 100,5 | 112,5 | | | 122,0 | 92% | 100,0 | 113% |

### 3 wrogów (skupieni, bez zabójstw; topki i NB jak na 1 cel)
| Poz. | Tempo | T+Bis | Rytm | R+Bis | top4 | best % top4 | best % NB |
|---|---|---|---|---|---|---|---|
| 1 | 6,5 | – | – | – | 7,8 | 82% | 138% |
| 2 | 9,5 | – | – | – | 11,1 | 86% | 204% |
| 3 | 17,2 | 23,1 | 9,5 | 16,2 | 12,5 | **185%** | 215% |
| 4 | 19,0 | 36,2 | 11,1 | 18,5 | 28,7 | 126% | 283% |
| 5 | 33,9 | 59,0 | 22,3 | 41,3 | 48,2 | 122% | 187% |
| 6 | 33,5 | 59,0 | 22,3 | 41,3 | 48,2 | 122% | 187% |
| 7 | 37,5 | 61,5 | 23,8 | 43,7 | 48,2 | 128% | 174% |
| 8 | 45,6 | 72,6 | 28,6 | 48,3 | 55,8 | 130% | 193% |
| 9 | 59,9 | 93,5 | | | 59,6 | **157%** | 213% |
| 10 | 60,1 | 93,6 | | | 63,3 | 148% | 214% |
| 11 | 60,8 | 93,9 | | | 69,3 | 135% | 131% |
| 12 | 73,3 | 100,9 | | | 72,7 | 139% | 136% |
| 13 | 76,9 | 106,1 | | | 77,8 | 136% | 131% |
| 14 | 78,0 | 106,0 | | | 77,8 | 136% | 131% |
| 15 | 79,0 | 105,9 | | | 77,8 | 136% | 122% |
| 16 | 82,7 | 107,9 | | | 77,8 | 139% | 124% |
| 17 | 92,5 | 123,6 | | | 96,0 | 129% | 132% |
| 18 | 93,3 | 122,2 | | | 96,0 | 127% | 130% |
| 19 | 94,3 | 122,7 | | | 97,6 | 126% | 123% |
| 20 | 120,7 | 152,8 | | | 122,0 | 125% | 153% |

### Boss (1 cel, KP +3, rzut na Siłę +3; NB z Północnymi łowami od 10)
| Poz. | Tempo | T+Bis | Rytm | R+Bis | top4 | best % top4 | NB | best % NB |
|---|---|---|---|---|---|---|---|---|
| 1 | 5,4 | – | – | – | 6,3 | 85% | 3,7 | 148% |
| 2 | 5,4 | – | – | – | 8,6 | **63%** | 3,7 | 148% |
| 3 | 5,9 | 7,5 | 5,4 | 7,5 | 10,1 | 74% | 9,3 | 80% |
| 4 | 15,6 | 18,9 | 7,9 | 10,2 | 24,0 | 79% | 11,3 | 167% |
| 5 | 23,9 | 29,7 | 16,6 | 21,8 | 40,7 | 73% | 28,5 | 104% |
| 6 | 24,1 | 30,0 | 16,8 | 20,4 | 40,7 | 74% | 28,5 | 105% |
| 7 | 29,2 | 37,6 | 18,3 | 25,4 | 40,7 | 92% | 32,0 | 117% |
| 8 | 35,1 | 46,4 | 23,1 | 32,6 | 52,9 | 88% | 34,7 | 134% |
| 9 | 44,8 | 58,1 | | | 59,6 | 97% | 41,0 | 142% |
| 10 | 46,3 | 58,8 | | | 59,6 | 99% | 82,0 | **72%** |
| 11 | 50,8 | 63,4 | | | 63,6 | 100% | 134,3 | 47% |
| 12 | 60,7 | 69,7 | | | 67,4 | 103% | 138,4 | 50% |
| 13 | 64,3 | 72,8 | | | 67,4 | 108% | 153,9 | 47% |
| 14 | 65,1 | 73,6 | | | 75,4 | 98% | 153,9 | 48% |
| 15 | 65,8 | 74,4 | | | 75,4 | 99% | 165,6 | 45% |
| 16 | 67,0 | 78,6 | | | 75,4 | 104% | 165,6 | 47% |
| 17 | 76,1 | 87,9 | | | 78,2 | 112% | 181,1 | 49% |
| 18 | 76,9 | 88,7 | | | 78,2 | 114% | 181,1 | 49% |
| 19 | 77,8 | 89,6 | | | 97,6 | 92% | 193,0 | 46% |
| 20 | 95,9 | 107,8 | | | 99,4 | 108% | 193,0 | 56% |

Na poz. 9 bez Bis (1 cel) zachłanna polityka trafia przy jednym λ na wyjątkowo dobrą sekwencję (55,8 zamiast ok. 50,5 przy innych λ), więc „dołek” na 10 to w rzeczywistości pik na 9: artefakt polityki gracza, ok. ±5%.

## Pasma (średnie z poziomów)
| Scenariusz | Pasmo | best % top4 | Tempo bez Bis % top4 | Rytm % top4 (3–8 bez Tempa) | best % NB | Bis vs bez Bis |
|---|---|---|---|---|---|---|
| 1 cel | 1–8 | **78%** | 65% | 61% | 128% | +25% |
| 1 cel | 9–20 | **101%** | 88% | 101% | 107% | +14% |
| 3 wrogów | 1–8 | **123%** | 78% | 89% | 198% | +62% |
| 3 wrogów | 9–20 | **136%** | 98% | 136% | 145% | +37% |
| boss | 1–8 | **78%** | 65% | 62% | 125% | +25% |
| boss | 9–20 | **103%** | 88% | 103% | 58% | +17% |

## Wnioski (bez propozycji zmian: wersja boosted zostaje)
1. **1–8: AT jest słabszy od topek na pojedynczym celu i bossie (ok. 78%)**, ale już silniejszy na grupie (123%). Najsłabsze poziomy: **2** (58–63%: AT na 2 nie zyskuje obrażeń, topki tak) i **5–6** (73–74%: topki dostają Dodatkowy atak, AT nie). Od 7 (Gwóźdź II, Przetasowanie +1k4) i 8 dochodzi do 90–96%.
2. **9–20: AT na poziomie topek na 1 celu i bossie (98–114%)**, z przewagą ok. 1/3 na grupie (125–157%). Najwięcej ponad topkami: 9 (skok puli i Moc 3k4), 16–18 na bossie.
3. **Bis to najmocniejszy wybór klasy:** +14–25% na 1 celu, +37–62% w grupie (kubek +2 przedłuża DoT-y na wszystkich celach). Rytm bez Tempa na 3–8 wyraźnie słabszy (61% top4 na 1 celu); od 9 oba są naraz.
4. **Nightbringer:** AT go przewyższa poza bossem (107–198%), bo NB w bazie nie używa swoich zasobów na zwykłe walki. Na bossa z Północnymi łowami (od 10) NB ma ok. 2× tyle co AT (AT = 45–72% NB).
5. **Siła a złożoność** (`docs/archiwum/analizy/ZLOZONOSC.md`): AT podejmuje 3,7 decyzji na turę na 1–8 (topki 0,6–1,7) i 4,2 na 9–20 (topki 1,3–3,1), przy 10 i ok. 20 licznikach stanu. Za tę złożoność na 1–8 dostaje mniej obrażeń niż topki na 1 celu; na 9–20 tyle samo na 1 celu i ok. +35% na grupie. Odczucie „za mocna” bierze się głównie z walk grupowych (DoT-y, Salwa, Seria) i z poz. 9+.

## Zastrzeżenia
- Topki w grupie bez ataków obszarowych (Throwzerker, Gloom w praktyce też trafiają kilka celów), więc przewaga AT na grupie jest **zawyżona**; zabójstwa pominięte po obu stronach (AT ma za nie zwroty, więc to go **zaniża**).
- Polityka gracza zachłanna z przeszukanym λ: dobry gracz może grać lepiej (szczególnie Prestiż, Ukłon, Szybkie sztuczki). Szacunek ±10–15%.
- Bez ekwipunku, Haste, towarzyszy; kolumna Woj+Haste tylko orientacyjnie.
