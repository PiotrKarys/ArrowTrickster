# Złożoność AT (wersja boosted = obecna klasa) na tle topek i Nightbringera (2026-12-04)

Liczy: `python -I tools/complexity_model.py` (`--dump` = lista wpisów per poziom do kontroli). Tylko odczyt danych gry, bez zmian w modzie.
Porównanie: buildy z `docs/BAZY_PORÓWNAWCZE.md` (Wojownik Mistrz bitewny, Mnich Otwartej Dłoni, Throwzerker, Gloom/Assassin) i Nightbringer. Paladyn pominięty (decyzja autora).

## Metoda
| Miara | Skąd | Uwagi |
|---|---|---|
| Wpisy w panelu awansu | dane: `Progressions.lsx` (Shared → SharedDev → Gustav → GustavX → UnlockLevelCurve, wiersze po `TableUUID` z `ClassDescriptions`), widoczne pasywki (bez `IsHidden`), spelle z `AddSpells`, wybory (`SelectPassives`/`SelectSpells`), feat | bez biegłości i atrybutów z kreatora; czary „do przygotowania” Nightbringera jako jeden wpis „pula” |
| Aktywne zdolności na pasku | dane: `AddSpells`, `UnlockSpell` z pasywek, wybrane spelle i manewry; rangi `_II/_III` = ta sama zdolność | bez utility poza walką (Disguise Self, Guidance…); AT bez zdolności z wyborów (Ukłon, Strażnik, Znikający łucznik) |
| Liczniki stanu | **ręcznie** (`STATES` w skrypcie) z danych i Lua: co gracz musi pamiętać w walce oprócz HP | ocena, nie pomiar; listy w skrypcie |
| Aktywacje na turę | AT: sekwencje `balance_model.py --v4 -v` (Tempo, 1 cel); reszta: struktura tur z `vanilla_top_model.py` | zwykły atak, atak drugą ręką i featy się nie liczą |
| Decyzje na turę | aktywacje + wybór wariantu (Rozdanie 4) / manewru / techniki + od poz. 4 AT: akcja czy Szybkie sztuczki | jak wyżej |

## Wyniki: pasma
| Pasmo | Build | Wpisy (suma) | Wybory | Aktywne (śr.) | Liczniki (śr.) | Aktywacje/turę | Decyzje/turę |
|---|---|---|---|---|---|---|---|
| 1–8 | **AT** | 17 | 4 | 4,5 | **10,0** | **1,75** | **3,69** |
| 1–8 | Nightbringer | 30 | 6 | 6,9 | 4,9 | 1,00 | 1,19 |
| 1–8 | Wojownik BM | 9 | 6 | 4,6 | 2,6 | 0,97 | 1,72 |
| 1–8 | Mnich OD | 27 | 2 | 7,2 | 2,2 | 0,88 | 1,62 |
| 1–8 | Throwzerker | 15 | 1 | 5,6 | 2,2 | 0,94 | 0,94 |
| 1–8 | Gloom/Assassin | 20 | 7 | 6,5 | 3,0 | 0,56 | 0,56 |
| 9–20 | **AT** | 13 | 5 | 8,0 | **19,5** | **2,25** | **4,21** |
| 9–20 | Nightbringer | 19 | 7 | 11,9 | 6,9 | 1,00 | 1,25 |
| 9–20 | Wojownik BM | 12 | 5 | 8,8 | 4,0 | 1,33 | 2,33 |
| 9–20 | Mnich OD | 14 | 3 | 13,0 | 3,0 | 1,00 | 2,00 |
| 9–20 | Throwzerker | 14 | 8 | 15,9 | 6,1 | 2,23 | 3,06 |
| 9–20 | Gloom/Assassin | 14 | 8 | 17,9 | 8,1 | 1,48 | 2,31 |

Na 20: AT ma 9 aktywnych zdolności i 22 liczniki; Throwzerker 19 / 7, Gloom 21 / 9, Nightbringer 14 / 7 (+ pula 51 czarów do przygotowania).

## Wnioski
1. **Panel awansu i liczba zdolności: AT nie jest bardziej złożony.** Wpisów ma mniej niż Mnich i Nightbringer na 1–8 i tyle co topki na 9–20; aktywnych zdolności ma najmniej od poz. 7 (multiclassy zbierają Hide/Dash/Disengage, manewry, czary).
2. **Złożoność AT siedzi w walce, nie w progresji.** Liczniki stanu: 10 na 1–8 (topki 2–5), ok. 20 na 9–20 (topki 3–8). Decyzje na turę: 3,7 na 1–8 (topki 0,6–1,7), 4,2 na 9–20 (topki 1,3–3,1). Skok na poz. 4 (Szybkie sztuczki): z 2,0 do 5,75 decyzji na turę.
3. Najbliżej AT w decyzjach jest Throwzerker od 11 (3,25), ale przy 6–7 licznikach zamiast ok. 20.
4. Przez to klasa „dużo mechanik” (boosted) różni się od waniliowej („jedna rzecz na poziom”) głównie zasadami walki: ciąg skilli w turze, dopłaty, warunki „mój debuff”, kubek, zwroty. Sama liczba wpisów na poziom jest waniliowa.

## Ograniczenia
- Liczniki stanu i decyzje to ocena według jawnych reguł (skrypt), nie pomiar w grze.
- Aktywacje AT pochodzą z modelu v4 (przed przebudową bez rang i v6). Ekonomia trików (pula, Tempo, dopłaty 1/2/4/8) jest ta sama, więc liczba aktywacji jest wiarygodna; skład skilli w turze już nie (model nie zna Serii na 4, nowej Salwy, kubka I–V).
- Model 1 celu: AT na grupie wykonuje więcej decyzji (Salwa, Seria, cele odbić).
