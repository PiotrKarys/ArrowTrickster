# Porównanie: stara klasa (BV2 build 12) i nowa klasa v1.0

Stara: `ArrowTrickster_old` (tag `bv2-final`, ostatni build 2026-12-01 17:43, test BV2-N). Nowa: `ArrowTrickster_new`, wersja 1.0 (2026-12-02), budowana od zera wg `docs/projekt_progresji.md` v4.
Porównanie zrobione skryptami (staty po rozwinięciu `using`, funkcje i komendy Lua, panel awansu, testy) oraz ręcznie (teksty, liczby).

## 1. Panel awansu
| Poz. | Stara (BV2 build 12) | Nowa v1.0 |
|---|---|---|
| 1 | Trik z ataku, Rozdzierająca strzała, Atut sztukmistrza (Moc), Odskok | **Triki** (opis z zasadą zwykłego ataku), Rozdzierająca strzała, Atut sztukmistrza (**Moc + As w rękawie**), Odskok |
| 2 | Tarcza ze sztuczek, Akcje: Salwa + Krok w mroku, średni pancerz | Akcje: Salwa + Krok w mroku (**bez średniego pancerza**, A10) |
| 3 | Showman, Tempo (ranga I) | **Tarcza ze sztuczek, Strzał teleportujący, wybór A (Tempo / Showman), wybór B (Kurtyna / Ukłon / Publiczność / Długi pokaz)** |
| 4 | feat, As w rękawie, Szybkie sztuczki, Akcje: Strzała echa + Szybka ręka | feat, Szybkie sztuczki, Szybka ręka |
| 5 | Wymierzony (ramka), Rozszczepiony (druga ramka, R7), Drabinka, pula | **jedna ramka**: Wymierzony + Rozszczepiony, pula |
| 6 | Mistrzostwo trików II | Mistrzostwo trików II |
| 7 | Cienisty łucznik, Strażnik mroku I | Cienisty łucznik |
| 8 | feat, Przebijający strzał | feat, Przebijający strzał, **Drabinka** |
| 9 | Znikający łucznik, Strzał teleportujący, pula | pula, **druga opcja A, druga opcja B** |
| 10 | Tempo II, Detonator | Detonator, **Strażnik mroku** |
| 11 | Mistrzostwo trików III | Mistrzostwo trików III |
| 12 | feat, Baśniowa łowczyni | feat, Baśniowa łowczyni |
| 13 | Strażnik mroku II | **trzecia opcja B** |
| 14 | Przepływ | **Znikający łucznik** |
| 15 | Długi pokaz | — (Długi pokaz jest w wyborze B) |
| 16 | Rozpęd | **feat** |
| 17 | Ostatni trik, pula | Ostatni trik, pula |
| 18 | Wielki pokaz | Wielki pokaz |
| 19 | — | — |
| 20 | Wielki finał | Wielki finał |

## 2. Zdolności: koszt, poziom, zmiany
| Zdolność | Stara | Nowa v1.0 |
|---|---|---|
| Rozdzierająca strzała | 1 Trick, kość łuku + Zr | 1 Trick, **1k8 + Zr + premia (+1/+2/+3 od 5/9/12)** |
| Salwa sztuczek | 1 Trick, 4 m (III: 6 m), kość łuku bez Zr | **2 Tricki, 3 m na każdej randze, 1k6 + premia, bez Zr** (A6) |
| Krok w mroku | bez zmian (akcja dodatkowa; II: 2. użycie za 2, III: 3. za 3) | bez zmian |
| Strzała echa | poz. 4, 1 Trick, powrót 50/75/100% | **usunięta** |
| Szybka ręka | poz. 4, raz na walkę | bez zmian |
| Wymierzony strzał | broń + poziom + Zr + 2k8/3k8/4k8 (łuk liczony) | **1k8 + poziom + 2 × Zr + 2k8/3k8/4k8 (bez premii łuku)** |
| Rozszczepiony strzał | 1 Trick, broń − 2, dopłaty 0/1/3/5/5 | 1 Trick, **max(1, 1k8 − 2 + Zr + premia)**, dopłaty bez zmian |
| Przebijający strzał | poz. 8, 2 Tricki, broń + Zr | poz. 8, 2 Tricki, **1k6 + Zr + premia** |
| Strzał teleportujący | poz. 9, 2 Tricki, raz na turę, bez obrażeń, 15 m przeniesienia | **poz. 3, 1 Trick, raz na walkę, cel 9 m, przeniesienie 6 m; sojusznik: leczenie 1k4 + Cha i podniesienie; wróg: 1k4 od mocy, rzut na Cha (z utrudnieniem jako 1. skill), przeniesienie przy porażce** |
| Detonator | poz. 10, 3 Tricki, cel z 2 Twoimi debuffami | poz. 10, 3 Tricki, **cel z 3 różnymi Twoimi DoT-ami, zabójstwo zwraca 3 Tricki** |
| Strażnik mroku | poz. 7 ranga I (2, 4), poz. 13 ranga II (2/3/6/10/15) | **poz. 10, jedna ranga: 2, potem 4, kasuje Tempo** (A1) |
| Znikający łucznik | poz. 9 | **poz. 14** |
| Tempo | poz. 3: +3/+2, poz. 10: +2/+1 i +3 m, poz. 14 Przepływ: +3/+2 | **wybór A: +3/+2 od zdobycia, bez rang** (Przepływ i Tempo II usunięte); poprawka R6 |
| As w rękawie | poz. 4, osobna pasywka | **w Atucie sztukmistrza od poz. 1** |
| Rozpęd | poz. 16 (dopłaty 1/1/2/4/8, kara −1k8) | **usunięty, feat na 16** |
| Wielki finał | 4 użycia Szybkich sztuczek bez dopłaty | **3 bez dopłaty od aktywacji, potem 1/4/8** (A2) |
| Nowe | — | **Kurtyna, Ukłon (bez Detonatora, A4; dopłata Szybkich sztuczek płatna), Publiczność** (wybór B), Długi pokaz przeniesiony do wyboru B |

Średnie obrażenia jednego użycia (bez Mocy i krytyka; założenia modelu balansu: Zr 3/4/5 od 1/4/8, łuk +1/+2/+3 od 5/9/12):

| Skill | poz. 1 | poz. 3 | poz. 5 | poz. 9 | poz. 12 | poz. 20 |
|---|---|---|---|---|---|---|
| Rozdzierająca | 7,5 → 7,5 | 7,5 → 7,5 | 9,5 → 9,5 | 11,5 → 11,5 | 12,5 → 12,5 | 12,5 → 12,5 |
| Salwa (na cel) | — | 4,5 → **3,5** | 5,5 → **4,5** | 6,5 → **5,5** | 7,5 → **6,5** | 7,5 → **6,5** |
| Rozszczepiony (cel) | — | — | 7,5 → 7,5 | 9,5 → 9,5 | 10,5 → 10,5 | 10,5 → 10,5 |
| Wymierzony | — | — | 27,5 → 26,5 | 39,0 → 37,0 | 47,5 → 44,5 | 55,5 → 52,5 |
| Przebijający | — | — | — | 11,5 → 10,5 | 12,5 → 11,5 | 12,5 → 11,5 |
| Strzał teleportujący | — | 0 → 2,5 | 0 → 2,5 | 0 → 2,5 | 0 → 2,5 | 0 → 2,5 |

Wniosek: stała kość z premią daje to samo co łuk +1/+2/+3 (zgodnie z założeniem v4), poza Salwą (−1 na cel: k6 zamiast kości łuku, bez Zr, A6; koszt podniesiony do 2 Tricków) i Wymierzonym/Przebijającym (−1…−3, bo bez premii łuku albo z k6). Model balansu całych tur (`tools/balance_model.py`) nie był przeliczany dla v4.

## 3. Technika
| Obszar | Stara | Nowa v1.0 |
|---|---|---|
| Moc i „mój debuff” | w danych (21 kopii warunku w 14 polach) | **w Lua** (`Power.lua`, `DebuffRoll.HasAnyMine`), w danych tylko zdarzenia (D8) |
| Listy SpellId | ręczne, porównywane przez `gen_registry --verify` | **generowane** z rejestru makrami (`ACE`, `QUICK`, `QUICK_T1/T2`, `TRICKS`, `DMG`…) |
| Staty | edytowane w `Public/` | tylko `tools/stats_src` → generator (ręczna zmiana w `Public` = FAIL) |
| Kontenery | `IsAttack` (klik = zwykły atak) | wariant C bez `IsAttack` (R5, VERIFY w grze) |
| Koszty | warstwy: Szybkie sztuczki, cień | + warstwa Ukłonu; wszystkie wykluczające się warunkami (G7) |
| check_mod | 1457 linii, reguły po starych liczbach | reguły ogólne + wykrywacze `OWNS_DATA` 26 mechanik + reguły mechanik (koszty, Moc, zadania k20, progi łańcucha, kontenery, warstwy kosztów, Showman, drabinka, flagi statusów pomocniczych, panel: jedna ramka „Akcje” i unikalne ikony) |
| Zapis save'a | `at_sync apply`, wpisy DEPRECATED | brak (save'ów z AT brak); `at_sync` tylko suchy przebieg (D7) |
| Uchwyty loca | 330 | 256 (teksty bez zmian na starych uchwytach, nowe teksty na nowych) |

## 4. Regresje znalezione w porównaniu i poprawione
- `AT_Split_Hop5`: brak `ExtraProjectileTargetConditions ""` (stara klasa: ostatni skok bez dodatkowych celów) — dodane.
- Opisy PL: biernik w wariantach Rozdzierającej strzały (Krwawą ranę, Toksynę, Niedolę), dopełniacz w Salwie („połowę Atutu sztukmistrza”).
- Diagnostyka `!at_watch` (zapis zdarzeń do `AT_WatchLog.json`) i testy starej klasy przeniesione (patrz `docs/STAN_PROJEKTU.md`).

Wszystkie pozostałe różnice w statach (55 wpisów tylko w starej, 19 tylko w nowej, różnice pól w 46 wpisach) wynikają z decyzji autora albo z przeniesienia Mocy do Lua — przejrzane skryptem jedna po drugiej.

## 5. Do decyzji autora i test w grze
Decyzje z audytu 2026-12-02: `docs/AUDYT_DO_ZROBIENIA.md` sekcja 2 (zmiany A2, A4, A6, A10 wdrożone, reszta zatwierdzona, A15: `docs/BALANS_v1.0.md`); lista VERIFY (sekcja 3), kolejność testu (sekcja 5).
