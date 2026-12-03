# Balans v1.0 (progresja v4) — model, 2026-12-02

Liczy: `python -I tools/balance_model.py --v4` (`-v` = sekwencje tur; `--levels 5,8` = wybrane poziomy). BV2 dla porównania: `--bv2` (te same liczby co model starej klasy, sprawdzone na 2/5/9/12/16/20).
**To szacunek ±10–15%, nie pomiar w grze.** Służy do porównań wariantów między sobą i z bazami, nie do pojedynczych liczb.

## Założenia (jak `docs/BAZY_PORÓWNAWCZE.md`)
- 4 tury, 1 cel, wartości oczekiwane, krytyk 5% (od 12: 10%). KP 13/14/15/16, łuk +0/+1/+2/+3. Bez Haste, przedmiotów, wysokiego terenu i ciemności (Cienisty łucznik pominięty).
- Cechy: Zr 3/4/5 (feat na 4 i 8), Cha 3/4/5 (feat na 12 i 16). Pula 2/4/6/8 (1/5/9/17) + 1 za każde 4 pkt modów Zr+Cha.
- Wdrożone dane v1.0: Rozdzierająca 1k8+Zr+premia (1 Trick), Salwa 1k6+Zr+premia (2 Tricki, k20 bez ułatwienia: 70%, połowa Mocy na randze I), Przebijający 1k6+Zr+premia (2), Rozszczepiony max(1,1k8−2+Zr+premia) (1, tylko 1. cel), Wymierzony 1k8+poziom+2×Zr+2k8/3k8/4k8 (2, raz na turę), Strzał teleportujący 1k4 (1, raz na walkę). Premia `AT_SkillBonus` 0/1/2/3. Moc 1k4/2k4/3k4. 1 akcja zawsze.
- Tempo: 1. tura +1, potem +3 (poprzednia tura skończona z 0) / +2; zwykły atak je kasuje. Showman: +Cha do trafienia od 2. innego skilla ciągu. Szybkie sztuczki 1/2/4/8 i Szybka ręka od 4, Drabinka od 8 (tylko „4. inny skill w Show”), Detonator od 10 (3 Tricki, bez akcji, raz na walkę, tylko przy 3 DoT-ach, 2k10 za każdy debuff + reszta tików + Moc), Ostatni trik 17 (stan przed Tempo), Wielki pokaz 18, Wielki finał 20 (0/0/0/1/2/4/8).
- Zwykły atak: +1 Trick przy trafieniu. W wariancie z Tempem pominięty (kasuje Tempo, a model nie widzi następnej tury).
- Metoda: najlepsza sekwencja w turze, tura po turze; w v4 dodatkowo przeszukana „wartość Tricka zostawionego na koniec tury” (0–6) i wybrany najlepszy wynik 4 tur. Bez tego gracz z Showmanem bez Tempa wydaje całą pulę w 1. turze i model go zaniża. BV2 liczony jak dawniej (bez tego przeszukiwania; z Tempem różnica jest mała).
- Pominięte: As w rękawie (zwrot po pudle), zwroty Drabinki za krytyk i zabójstwo, zwrot Detonatora za zabójstwo, odbicia Rozszczepionego i Salwa na grupę (1 cel), Publiczność (w modelu 1 celu ok. 0), Kurtyna (obrona), Strażnik mroku, Znikający łucznik.

## Wynik główny: średnia z 4 tur i % najlepszej topki vanilli bez Haste
Top4 = najlepszy z: Throwzerker, Gloom/Assassin, wojownik łucznik, mnich. Kolumny v4 bez opcji B liczonej (Kurtyna lub Publiczność). Od 9 gracz ma oba wybory A, więc Tempo = Showman.

| Poz. | Top4 | v4 Tempo | % | v4 Showman | % | BV2 | % |
|---|---|---|---|---|---|---|---|
| 1 | 7,8 | 7,8 | 100% | 7,8 | 100% | 7,8 | 100% |
| 2 | 11,1 | 7,8 | 71% | 7,8 | 71% | 7,8 | 71% |
| 3 | 12,5 | 8,5 | **68%** | 7,8 | **63%** | 8,5 | 68% |
| 4 | 28,7 | 21,9 | 76% | 14,3 | **50%** | 29,0 | 101% |
| 5 | 48,2 | 31,3 | **65%** | 23,1 | **48%** | 39,1 | 81% |
| 6 | 48,2 | 39,3 | 82% | 24,4 | **51%** | 43,5 | 90% |
| 7 | 48,2 | 37,5 | 78% | 24,6 | **51%** | 43,7 | 91% |
| 8 | 55,8 | 50,8 | 91% | 32,0 | **57%** | 48,9 | 88% |
| 9 | 59,6 | 63,9 | 107% | 63,9 | 107% | 60,7 | 102% |
| 10 | 63,3 | 64,6 | 102% | 64,6 | 102% | 57,0 | 90% |
| 11 | 69,3 | 72,7 | 105% | 72,7 | 105% | 67,7 | 98% |
| 12 | 72,7 | 70,5 | 97% | 70,5 | 97% | 73,4 | 101% |
| 13 | 77,8 | 73,4 | 94% | 73,4 | 94% | 75,8 | 97% |
| 14 | 77,8 | 74,3 | 95% | 74,3 | 95% | 79,3 | 102% |
| 15 | 77,8 | 75,2 | 97% | 75,2 | 97% | 82,6 | 106% |
| 16 | 77,8 | 76,5 | 98% | 76,5 | 98% | 91,7 | 118% |
| 17 | 96,0 | 86,2 | 90% | 86,2 | 90% | 94,3 | 98% |
| 18 | 96,0 | 87,1 | 91% | 87,1 | 91% | 93,0 | 97% |
| 19 | 97,6 | 88,1 | 90% | 88,1 | 90% | 94,0 | 96% |
| 20 | 122,0 | 120,1 | 98% | 120,1 | 98% | 142,9 | 117% |

Dla skali: wojownik + Haste 17,5 / 54,7 / 79,5 / 126,7 / 191,5 (poz. 3/5/9/13/20); Nightbringer 31,6 / 43,8 / 80,9 / 100 (5/9/13/20).

### Poniżej 70% i powyżej 130%
- **Poniżej 70%:** Tempo: poz. 3 (68%) i **5 (65%)**; poz. 2 na granicy (71%). Showman bez Tempa: **3–8 cały przedział (48–63%)**. Z Ukłonem (patrz niżej) Showman na 4–8 nadal 60–75%.
- **Powyżej 130%:** brak. Najwyżej Tempo/Showman + Ukłon: 127% (11), 124% (12, 16), 122–123% (9, 13–15).
- **v4 vs BV2:** 4–7 słabsze o 10–25 pkt % (Drabinka przeniesiona na 8, brak Strzały echa i Tempa I na 4–7 w tej postaci), 9–11 mocniejsze (oba wybory A naraz), 16 i 20 słabsze (BV2 miał tam feat Rozpędu / inny Wielki finał). Średnio 9–20: v4 97% topki, BV2 102%.

## Opcje B (wybór na 3, druga na 9, trzecia na 13)
| Poz. | Tempo | + Ukłon | + Długi pokaz | Showman | + Ukłon | + Długi pokaz |
|---|---|---|---|---|---|---|
| 3 | 8,5 | 8,5 | 9,6 | 7,8 | 8,5 | 8,7 |
| 4 | 21,9 | 25,0 (+14%) | 23,6 | 14,3 | 17,8 | 15,8 |
| 5 | 31,3 | 37,0 (+18%) | 31,9 | 23,1 | 28,8 | 24,0 |
| 6 | 39,3 | 47,7 (+21%) | 39,8 | 24,4 | 35,7 | 26,6 |
| 8 | 50,8 | 57,9 (+14%) | 51,7 | 32,0 | 42,0 | 36,7 |
| 9 | 63,9 | 73,6 (+15%) | 65,4 | = Tempo | | |
| 11 | 72,7 | 87,8 (+21%) | 66,9* | | | |
| 13 | 73,4 | 94,8 (+29%) | 74,5 | | | |
| 16 | 76,5 | 96,7 (+26%) | 80,6 | | | |
| 20 | 120,1 | 131,7 (+10%) | 122,4 | | | |

\* spadek na 11 to artefakt modelu (chciwa tura), czytać jako „bez zmian”.
- **Ukłon** to w modelu najmocniejsza opcja B: +14–29% średniej z 4 tur, bo zwalnia drogi skill w Szybkich sztuczkach (dopłata 4 albo 8 + koszt). W dłuższej walce (raz na walkę) udział maleje.
- **Długi pokaz:** +1–5% (DoT-y dłużej, Detonator częściej spełnia warunek 3 DoT-ów).
- **Publiczność:** w modelu 1 celu ok. 0 (zabójstwo jest jedno, na końcu); wartość dopiero w walkach z wieloma słabymi wrogami. **Kurtyna:** obrona, poza modelem.
- Wynik: wybór B nie jest równy. Na 9+ niemal każdy weźmie Ukłon.

## Dźwignie do decyzji autora (propozycje, bez zmian w danych)
Liczby: Showman bez Tempa, % top4 na poz. 4 / 5 / 6 / 7 / 8 (dziś 50 / 48 / 51 / 51 / 57; Tempo dla porównania 76 / 65 / 82 / 78 / 91).

| Wariant dla gracza z Showmanem bez Tempa (3–8) | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|
| pula +2 | 60 | 55 | 66 | 67 | 68 |
| pula +4 | 63 | 65 | 74 | 75 | 77 |
| +1 Trick na początku tury (od 2. tury) | 60 | 61 | 70 | 71 | 74 |
| 2. inny skill ciągu zwraca 1 Trick | 50 | 55 | 60 | 60 | 66 |
| +1 na turę i pula +2 | 71 | 67 | 82 | 84 | 80 |
| **+2 Tricki na początku tury (od 2. tury)** | 70 | 69 | 87 | 89 | 89 |
| +2 na turę i pula +2 | 79 | 77 | 97 | 99 | 101 |

1. **Showman na 3–8: dochód na turę, nie sama pula.** Większa pula (pomysł autora) pomaga mało (+2 → 55–68%, +4 → 63–77%), bo brakuje Tricków co turę, a pula daje je raz na walkę. Najbliżej Tempa jest „Showman bez Tempa: +2 Tricki na początku tury od 2. tury” (69–89%, Tempo 65–91%) albo „+1 na turę i pula +2”. W gamedevie: wybór A powinien zmieniać styl, nie poziom mocy — dziś Showman na 3–8 to pułapka (ok. 2/3 mocy Tempa). Prostsza alternatywa bez nowej liczby: Tempo stałe na 3, a wybór A = Showman albo inna opcja (jak w v3).
2. **Ukłon: zwolnić tylko z kosztu, nie z dopłaty Szybkich sztuczek** (interpretacja A4 do zmiany). Przewaga Ukłonu nad innymi opcjami B spada z +14–29% do +1–15% (9: 108%, 11: 111%, 13: 108%, 16: 109% topki), a skill za 0 nadal jest odczuwalny. Druga droga: Ukłon zostaje, a Publiczność / Kurtyna dostają coś na 1 cel.
3. **Poz. 5 (Tempo 65%) i 3 (68%).** Poz. 5 to skok vanilli (Dodatkowy atak, mnich 48,2). Z próbek: pula +1 na 3–8 dla wszystkich daje Tempu 70% na 5 i 91–93% na 6–7 (bez zmiany na 3 i 8); Drabinka z powrotem na 5 nic nie daje (4 różne skille w turze są rzadkie). Na 3 Showman nic nie robi (2. skill w turze wymaga Szybkich sztuczek z 4); Szybkie sztuczki na 3 to za dużo (Tempo 135% na 3). Poz. 2–3 na poziomie BV2 (68–71%) — do zaakceptowania jako „rozbieg” albo do podbicia samą pulą.

## Do sprawdzenia w grze (wpływ na model)
- Czy gracz faktycznie rozkłada Tricki (model przeszukuje to sztucznie); dla Showmana bez Tempa bez tego przeszukiwania wychodzi kilka punktów % mniej (np. poz. 5: 44% zamiast 48%).
- Ukłon z Szybkimi sztuczkami (A4) i Detonator przy 3 DoT-ach (w modelu rzadki: wymaga Krwawienia, Trucizny i Płonięcia naraz).
- Opcja `--boss` (KP +3) liczy AT, ale bazy w `BAZY_PORÓWNAWCZE.md` są tylko dla zwykłego KP; % z niej nie zestawiać.
