# Balans v4 (progresja v4 po audycie v1.0) — przeliczenie modelu, 2026-12-03

Liczy: `python -I tools/balance_model.py --v4` (pełna tabela poz. 1–20, ok. 1 min; `-v` = sekwencje tur) i `--skills` (skill/poziom). Zmieniony tylko `tools/balance_model.py`; staty, loca i testy nietknięte. **Szacunek ±10–15%** (4 tury, 1 cel, wartości oczekiwane, bez Haste), służy do porównań z bazami (`docs/BAZY_PORÓWNAWCZE.md`), nie do pojedynczych liczb. Poprzednie przeliczenie: `docs/BALANS_v1.0.md` (stan sprzed decyzji A2/A4/A6 w modelu).

## Co zmieniono w modelu (zgodnie z danymi i Lua v1.0)
| Zmiana | Przed | Teraz | Źródło |
|---|---|---|---|
| **Ukłon (A4)** | zwalniał też z dopłaty Szybkich sztuczek | zwalnia tylko z kosztu w Trikach; **dopłata płatna**; Detonator poza Ukłonem (zawsze 3) | `Spell_Shout.txt:53`, `Status_BOOST.txt:420`, rejestr `bez_uklonu` |
| **Wielki finał (A2)** | po 3 darmowych dopłaty 1/2/4/8 | po 3 darmowych **1, 4, 8** (dalej 8) | `TurnCounter.lua:185-205` |
| **Salwa (A6)** | 1k6 + Zr + premia | **1k6 + premia, bez Zr** | `Spell_Target.txt:7,18` |
| Stare zachowanie | — | opcje `bow_waive`, `gf_old` w `opts` | — |
Już były w modelu (bez zmian): stałe kości (Rozdz. 1k8+Zr+premia, Wymierzony 1k8+poziom+2×Zr+2k8/3k8/4k8, Rozszcz. max(1,1k8−2+Zr+premia), Przebijający 1k6+Zr+premia, Teleport 1k4), Moc 1k4/2k4/3k4 (D8), wybory A/B, Tempo v4, Szybkie sztuczki 1/2/4/8, Drabinka od 8, Detonator (3 DoT-y, 3 Tricki, 2k10/debuff), Ostatni trik, Wielki pokaz, 1 akcja. Nowe: `--skills`, opcje `aimed_kd`, `aimed_cost` (warianty Wymierzonego).
Pominięte w modelu (1 cel, brak wpływu albo nieliczone): zwrot 3 Tricków za zabójstwo Detonatorem (zabójstwo na końcu walki), Publiczność, Kurtyna, Strażnik, Znikający łucznik, As w rękawie, krytyk/zabójstwo w Drabince. Szum modelu: np. poz. 20 po zmianie finału wyszło 124 zamiast 120 (to samo T1, różnica w turach 2–4 z chciwego wyboru) — nie czytać jako poprawy.

## Tabela: średnia z 4 tur i % najlepszej topki vanilli bez Haste (top4)
Top4 = max(Throwzerker, Gloom/Assassin, wojownik łucznik, mnich). Od 9 oba wybory A, więc Tempo = Showman. Kolumny „+ Ukłon / + Długi” = wybór B (Kurtyna i Publiczność ≈ 0 w modelu 1 celu).

| Poz. | Top4 | Tempo | % | Showman | % | Tempo+Ukłon | % | Tempo+Długi | % | BV2 (stara klasa) |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 7,8 | 7,8 | 100% | 7,8 | 100% | 7,8 | 100% | 7,8 | 100% | 100% |
| 2 | 11,1 | 7,8 | 71% | 7,8 | 71% | 7,8 | 71% | 7,8 | 71% | 71% |
| 3 | 12,5 | 8,5 | **68%** | 7,8 | **62%** | 8,5 | 68% | 9,4 | 75% | 68% |
| 4 | 28,7 | 21,9 | 76% | 14,3 | **50%** | 21,9 | 76% | 23,6 | 82% | 101% |
| 5 | 48,2 | 31,3 | **65%** | 23,1 | **48%** | 33,9 | 70% | 31,9 | 66% | 81% |
| 6 | 48,2 | 39,3 | 82% | 24,4 | **51%** | 44,0 | 91% | 39,8 | 83% | 90% |
| 7 | 48,2 | 37,5 | 78% | 24,6 | **51%** | 44,7 | 93% | 40,3 | 84% | 91% |
| 8 | 55,8 | 50,8 | 91% | 32,0 | **57%** | 54,0 | 97% | 51,7 | 93% | 88% |
| 9 | 59,6 | 63,9 | 107% | 63,9 | 107% | 64,2 | 108% | 65,4 | 110% | 102% |
| 10 | 63,3 | 64,6 | 102% | 64,6 | 102% | 64,3 | 102% | 66,1 | 104% | 90% |
| 11 | 69,3 | 72,7 | 105% | 72,7 | 105% | 73,2 | 106% | 66,9* | 97% | 98% |
| 12 | 72,7 | 70,5 | 97% | 70,5 | 97% | 76,7 | 106% | 71,6 | 98% | 101% |
| 13 | 77,8 | 73,4 | 94% | 73,4 | 94% | 79,5 | 102% | 74,5 | 96% | 97% |
| 14 | 77,8 | 74,3 | 95% | 74,3 | 95% | 80,5 | 103% | 75,4 | 97% | 102% |
| 15 | 77,8 | 75,2 | 97% | 75,2 | 97% | 81,4 | 105% | 76,3 | 98% | 106% |
| 16 | 77,8 | 76,1 | 98% | 76,1 | 98% | 83,8 | 108% | 79,4 | 102% | 118% |
| 17 | 96,0 | 86,2 | 90% | 86,2 | 90% | 93,5 | 97% | 88,8 | 92% | 98% |
| 18 | 96,0 | 87,1 | 91% | 87,1 | 91% | 94,5 | 98% | 89,7 | 93% | 97% |
| 19 | 97,6 | 88,1 | 90% | 88,1 | 90% | 95,4 | 98% | 90,7 | 93% | 96% |
| 20 | 122,0 | 124,4 | 102% | 124,4 | 102% | 124,4 | 102% | 126,7 | 104% | 117% |

\* spadek względem Tempa na 11 to artefakt chciwej tury, czytać „bez zmian”. Dla skali: wojownik + Haste 17,5 / 54,7 / 79,5 / 126,7 / 191,5 (poz. 3/5/9/13/20). Gracz z Showmanem bez Tempa (poz. 3–8) wymaga 2. skilla w turze: bez Szybkich sztuczek (od 4) i bez dochodu tury gra głównie jednym skillem + zwykłym atakiem.

## Wynik w skrócie
- **Nic nie przekracza 130%.** Maks.: Tempo+Długi 110% (9), Tempo+Ukłon 108% (9, 16). Średnia 9–20: ok. 98% topki (Tempo/Showman), 103% z Ukłonem.
- **Ukłon po A4 jest uczciwy:** +0–12% (Tempo), Showman +9–31% na 3–8. Poprzednie „+14–29%” z `BALANS_v1.0.md` jest nieaktualne (liczyło darmową dopłatę). Na 4, 9, 11, 20 praktycznie 0 (drogie dopłaty zjadają zysk).
- **Najsłabsze przedziały:** Showman bez Tempa na 3–8 (48–62%), Tempo na 3 (68%) i 5 (65%), poz. 2 (71%), poz. 17–19 (90%, topka skacze na 17 i 19 przez wojownika/Gloom).
- **Skok 8→9:** Tempo 91% → 107% (drugi wybór A + trzeci skill pod ręką). Poz. 9 to najmocniejszy punkt klasy względem topki.

## Tabela skill/poziom (`--skills`): obrażenia jednego użycia, cel z moim debuffem, trafienie z Showmanem
Komórka: dmg na użycie / dmg na 1 Trick / % średniej tury top4 (skill za akcję ≈ cała tura). 1 cel; Salwa i Przebijający są skillami grupowymi (×2–4 cele), Teleport to narzędzie.

| Poz. | Top4/tura | Rozdzierająca (1T) | Salwa (2T) | Wymierzony (2T) | Rozszczepiony (1T) | Przebijający (2T) | Teleport (1T) | Detonator (3T) | Zwykły atak |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 7,8 | 8,3 / 8,3 / 107% | – | – | – | – | – | – | 5,1 / 65% |
| 2 | 11,1 | 8,3 / 8,3 / 75% | 4,0 / 2,0 / 36% | – | – | – | – | – | 5,1 / 46% |
| 3 | 12,5 | 8,3 / 8,3 / 67% | 4,0 / 2,0 / 32% | – | – | – | 2,5 / 2,5 / 20% | – | 5,1 / 41% |
| 5 | 48,2 | 13,5 / 13,5 / 28% | 6,6 / 3,3 / 14% | 27,7 / 13,8 / 57% | 11,6 / 11,6 / 24% | – | 2,5 / 5% | – | 7,3 / 15% |
| 6 | 48,2 | 13,5 / 13,5 / 28% | 9,0 / 4,5 / 19% | 34,5 / 17,2 / 71% | 11,6 / 24% | – | 2,5 / 5% | – | 7,3 / 15% |
| 8 | 55,8 | 15,2 / 15,2 / 27% | 9,4 / 4,7 / 17% | 40,1 / 20,1 / 72% | 13,2 / 24% | 14,5 / 7,2 / 26% | 2,5 / 4% | – | 8,6 / 15% |
| 9 | 59,6 | 18,6 / 18,6 / 31% | 12,9 / 6,4 / 22% | 43,5 / 21,8 / 73% | 16,6 / 28% | 18,0 / 9,0 / 30% | 2,5 / 4% | – | 10,0 / 17% |
| 10 | 63,3 | 18,6 / 29% | 12,9 / 20% | 44,5 / 22,2 / 70% | 16,6 / 26% | 18,0 / 28% | 2,5 / 4% | 55,5 / 18,5 / 88% | 10,0 / 16% |
| 12 | 72,7 | 20,2 / 28% | 14,4 / 20% | 52,4 / 26,2 / 72% | 18,1 / 25% | 19,0 / 26% | 2,5 / 3% | 55,5 / 18,5 / 76% | 11,1 / 15% |
| 13 | 77,8 | 20,2 / 26% | 14,4 / 19% | 53,3 / 26,7 / 69% | 18,1 / 23% | 19,0 / 24% | 2,5 / 3% | 55,5 / 71% | 11,7 / 15% |
| 16 | 77,8 | 20,2 / 26% | 14,4 / 19% | 56,2 / 28,1 / 72% | 18,1 / 23% | 19,0 / 24% | 2,5 / 3% | 55,5 / 71% | 11,7 / 15% |
| 17 | 96,0 | 20,2 / 21% | 14,4 / 15% | 57,1 / 28,6 / 60% | 18,1 / 19% | 19,0 / 20% | 2,5 / 3% | 55,5 / 58% | 12,3 / 13% |
| 20 | 122,0 | 20,2 / 17% | 14,4 / 12% | 60,0 / 30,0 / 49% | 18,1 / 15% | 19,0 / 16% | 2,5 / 2% | 55,5 / 45% | 12,3 / 10% |

(Poz. 4, 7, 11, 14–15, 18–19 jak sąsiednie bez zmiany skilli: `python -I tools/balance_model.py --skills`.) Detonator: 2k10 × 3 DoT-y + tiki + Moc, raz na walkę, 0 akcji.

## Lista odstających
**Za mocne**
1. **Wymierzony strzał (poz. 5+): 2,0× (poz. 5) do 3,0× (poz. 20) Rozdzierająca za użycie, 1,0–1,5× na Tricka.** W modelu na 13+ cała tura 2–4 to Wymierzony (`-v`), pozostałe skille są dopełnieniem. 57–73% całej tury topki w jednym skillu raz na turę; z kośćmi celowania skaluje się z poziomem lepiej niż reszta (poz. 17–20 nadal 49–60% tury).
2. **Ukłon:** najmocniejszy wybór B (+0–12%, Showman +9–31%), choć po A4 już nie psuje balansu. Nadal wybór B jest nierówny: Publiczność i Kurtyna w modelu ≈ 0.
3. **Poz. 9:** 107–110% (skok o ~15 pkt % z 8); nie przekracza 130%, ale to wyraźny „szczyt” między słabszymi 5–8 i 12–19.

**Za słabe**
4. **Showman bez Tempa, poz. 3–8: 48–62% topki** (Tempo 65–91%). Showman nic nie daje bez 2. skilla w turze, a Szybkie sztuczki są dopiero na 4. To pułapka wyboru A (świadomie zaakceptowane w A15 — niżej warianty).
5. **Tempo poz. 3 (68%) i 5 (65%), poz. 2 (71%).** Poz. 5 to skok topki (Dodatkowy atak, mnich 48,2) bez odpowiedzi klasy; poz. 2–3 to rozbieg.
6. **Detonator w praktyce nieużywany na 10–19 w modelu** (sekwencje `-v` bez `X`, poza Ukłonem na 10): wymaga Krwawienia + Trucizny + Płonięcia naraz, a model woli Wymierzony. Gdy warunek spełniony: 55,5 dmg za 0 akcji (71–88% tury), więc tylko przy dobrym przygotowaniu opłaca się trzem Rozdzierającym. W grze to skill „na końcówkę”, w modelu zero.
7. **Poz. 17–19 (90–91%)** — topka skacze (wojownik 96 na 17, Gloom 95,6 na 19), AT stoi; Rozdzierająca ma wtedy 17–21% tury.
8. Rozszczepiony (24%/tura) i Przebijający (24–30%) na 1 cel to tylko dopełnienia — zgodnie z rolą (grupa/linia), bez korekty. Teleport 2,5 dmg: narzędzie.

## Warianty korekt dla autora (nic nie zmieniam; decyzja Twoja)
**W1. Showman bez Tempa na 3–8** (% top4 na poz. 3 / 4 / 5 / 6 / 7 / 8; dziś 62 / 50 / 48 / 51 / 51 / 57; Tempo 68 / 76 / 65 / 82 / 78 / 91):
| Wariant | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|
| pula +2 (3–8) | 68 | 60 | 55 | 66 | 67 | 68 |
| pula +4 | 68 | 67 | 65 | 74 | 75 | 77 |
| 2. skill ciągu zwraca 1 Trick | 62 | 50 | 55 | 60 | 60 | 66 |
| +1 Trick na początku tury (od 2. tury) | 68 | 60 | 61 | 70 | 71 | 74 |
| +1 na turę i pula +2 | 68 | 67 | 67 | 82 | 84 | 80 |
| **+2 na początku tury** | 68 | 70 | 69 | 87 | 89 | 89 |
| +2 na turę i pula +2 | 68 | 77 | 77 | 97 | 99 | 101 |
Rekomendacja modelu: **dochód na turę, nie sama pula** (pula daje Tricki raz na walkę, a Showmanowi brakuje ich co turę). „+2 na początku tury” albo „+1 na turę i pula +2” zbliża Showmana do Tempa (stylem inaczej: Tempo = rytm z zerem, Showman = stały dochód). Alternatywa bez nowej liczby: Tempo stałe na 3, wybór A = Showman albo inna opcja (jak v3).
**W2. Wymierzony strzał** (Tempo, % top4; poz. 5 / 6 / 9 / 12 / 13 / 16 / 20): baza 65 / 82 / 107 / 97 / 94 / 98 / 102; **−1 kość celowania** (1k8→…, 2k8/3k8/4k8 → 1k8/2k8/3k8) 63 / 78 / 102 / 91 / 88 / 92 / 99; **koszt 3 Tricki** 65 / 82 / 99 / 94 / 93 / 98 / 98; oba 63 / 78 / 95 / 90 / 88 / 92 / 95. Łagodny nerf spłaszcza rozstrzał skilli, ale obniża całą klasę (poz. 12–16 do ok. 90%); jeśli robić, to razem z podbiciem ekonomii (W1/W5), inaczej nie.
**W3. Detonator:** (a) wystarczą 2 różne DoT-y + dowolny inny debuff; (b) 3 DoT-y bez wymogu „różnych” (np. ranga II tego samego); (c) zostaje jak jest — wtedy Detonator to skill „premium” i do oceny w grze (w modelu 0 użyć). Nie przeliczone modelem (zmiana warunku wymaga edycji kodu modelu, mogę dodać opcją).
**W4. Wybór B:** żeby Publiczność/Kurtyna nie przegrywały z Ukłonem, dać im wartość na 1 cel (np. Publiczność: +1 Trick także za trafienie krytyczne / Kurtyna: Tarcza liczona też z Tricków wydanych przez Ukłon). Bez przeliczenia — to decyzja o roli opcji (obrona/grupa), nie o dmg na manekinie.
**W5. Poz. 5 i 3:** pula +1 na 3–8 dla wszystkich (z `BALANS_v1.0.md`: Tempo 70% na 5, 91–93% na 6–7); Drabinka z powrotem na 5 nic nie daje (4 różne skille w turze są rzadkie, `T drab.5` = 65%).
**W6. Poz. 17–19:** brak korekty (90–91% mieści się w ±15% modelu); jeśli autor chce, +1 Trick puli albo wyższa premia `AT_SkillBonus` od 17 — nieliczone.

## Do sprawdzenia w grze
- Czy gracz rozkłada Tricki między tury (model przeszukuje „wartość Tricka na koniec tury” 0–6 — bez tego Showman bez Tempa wypada kilka pkt % gorzej).
- Ukłon z Szybkimi sztuczkami (płatna dopłata), Detonator przy 3 DoT-ach i zwrot 3 Tricków za zabójstwo, Wielki finał 0/0/0/1/4/8.
- `--boss` (KP +3) liczy AT, ale bazy w `BAZY_PORÓWNAWCZE.md` są tylko dla zwykłego KP.
