# Przegląd ekranu awansu 1–20 (2026-12-03)

Analiza danych bez zmian w modzie. Źródła: `Public/ArrowTrickster_d0f0c3a9-…/Progressions/Progressions.lsx` (P), `Lists/*.lsx`, `tools/stats_src/Passive.txt` (S), `docs/projekt_progresji.md` v4, testy starej klasy `docs/TESTY_ZBIORCZE.md`.

## Jak panel rysuje ramki „Akcje” (ustalone w starej klasie)
- **Osobna ramka dla każdego źródła spelli:** każda *widoczna* pasywka z `UnlockSpell` i każde `AddSpells(...)` w `Selectors`. Dowody: `TESTY_ZBIORCZE.md:427` (poz. 2, dwie pasywki = dwie ramki), `:480` (poz. 5, pasywka + `AddSpells` = dwie ramki, R7).
- **Ukryta pasywka (`IsHidden`) z `UnlockSpell` ramki nie rysuje:** `TESTY_ZBIORCZE.md:477` (poz. 6: „tylko Mistrzostwo trików”), `:466` (poz. 11). VERIFY z `decyzje_i_zmiany.md:2237` jest tym zamknięty.
- **Pasywka przełączana (`IsToggled`) nie tworzy ramki „Akcje”:** `TESTY_ZBIORCZE.md:443` (poz. 4: Szybkie sztuczki + `AT_Unlock_L4`, autor: jedna ramka).
- Vanilla też łączy kilka `AddSpells` w jednym `Selectors` (np. `UnpackedData/Shared/Public/Shared/Progressions/Progressions.lsx:478`), ale AT nigdzie tego nie robi.
- Jedna tabela progresji (`ClassDescriptions.lsx:20`, `TableUUID 1721cc40-…`), brak drugiej progresji na ten sam poziom poza parą poz. 1 (zwykła / `IsMulticlass`), z których gra bierze tylko jedną.
- `check_mod.py:760-791` liczy ramki tą samą regułą: obecnie **PASS** (najwyżej 1 ramka na poziom).

## Tabela poziomów
„Akcje” = liczba ramek. Pasywki ukryte (`IsHidden`) pominięte.

| Poz. | Akcje (źródło) | Ramki Akcje | Pasywki widoczne | Wybory | Inne |
|---|---|---|---|---|---|
| 1 | Rozdzierająca strzała (`AT_Lacerating_I`, P:13/24) | 1 | `AT_Moc`, `AT_Evasion` (+ `AT_Lacerating_I`) | `SelectSkills` 4 (multiclass: 1), `SelectAbilityBonus` | biegłości, Triki +2 (opis) |
| 2 | Salwa + Krok w mroku (`AT_Unlock_L2`, P:34) | 1 | — | — | — |
| 3 | Strzał teleportujący (`AddSpells 1427e7c6`, P:45) | 1 (**2 przy Ukłonie?** pkt 1) | `AT_ShieldOfTricks` | wybór A (Tempo/Showman), wybór B (Kurtyna/Ukłon/Publiczność/Długi pokaz) | — |
| 4 | Szybka ręka (`AT_Sleight_I`, P:53) | 1 | `AT_QuickTricks` (przełącznik) | feat | — |
| 5 | Wymierzony + Rozszczepiony (`AT_Unlock_L5`, P:63) | 1 | — | — | Triki +2 |
| 6 | rangi II z ukrytego `AT_Ranks_II` (P:72) | 0 | `AT_Mastery_II` | — | zdejmuje rangi I |
| 7 | — | 0 | `AT_ShadowArcher` | — | — |
| 8 | Przebijający strzał (`AT_PiercingRank_I`, P:91) | 1 | `AT_Ladder` | feat | — |
| 9 | — (Ukłon jako druga opcja B: pkt 1) | 0–1 | — | druga opcja A, druga opcja B (P:102) | Triki +2 |
| 10 | Detonator (`AddSpells 9c2258d5`, P:112) | 1 | `AT_Sentinel` (przełącznik) | — | — |
| 11 | rangi III z ukrytego `AT_Ranks_III` (P:120) | 0 | `AT_Mastery_III` | — | zdejmuje rangi II |
| 12 | — | 0 | `AT_FabledHuntress` | feat | — |
| 13 | — (Ukłon jako trzecia opcja B) | 0–1 | — | trzecia opcja B (P:140) | — |
| 14 | — (przerwanie, nie akcja) | 0 | `AT_VanishingArcher` (`UnlockInterrupt`) | — | pkt 2 |
| 15 | — | 0 | — | — | pusty poziom (zgodnie z v4) |
| 16 | — | 0 | — | feat | — |
| 17 | — | 0 | `AT_LastTrick` | — | Triki +2 |
| 18 | — | 0 | `AT_GrandShow` | — | — |
| 19 | — | 0 | — | — | pusty poziom (zgodnie z v4) |
| 20 | Wielki finał (`AddSpells 8b37b036`, P:201) | 1 | — | — | — |

Zgodność z v4 (`projekt_progresji.md:156-176`): wszystkie poziomy pokrywają się z tabelą.

## Problemy
**Błędu ze starej klasy (dwie ramki „Akcje” ze stałych wpisów) nie ma na żadnym poziomie.** Zostają ryzyka niewidoczne dla `check_mod`:

1. **Poz. 3: Ukłon może dać drugą ramkę „Akcje”** (ryzyko, nie potwierdzone).
   - `AT_Bow` jest widoczny i ma `UnlockSpell(AT_TakeABow)` (`tools/stats_src/Passive.txt:149-155`), a poz. 3 ma już ramkę z `AddSpells` Strzału teleportującego (`Progressions.lsx:45`). Jeśli panel traktuje wybraną pasywkę jak `PassivesAdded`, gracz z Ukłonem zobaczy dwie ramki (ten sam układ co R7 na poz. 5). Na poz. 9 i 13 nie ma innej ramki, więc tam najwyżej 1.
   - `check_mod.py:777-787` liczy tylko `PassivesAdded` i `AddSpells`, pomija `SelectPassives`.
   - Stara klasa tego nie sprawdziła (`TESTY_ZBIORCZE.md:435`: „screen panelu czeka na autora”).
   - **Do zrobienia:** test w grze, poz. 3 z wyborem Ukłonu (screen). Gdy są dwie ramki, warianty dla autora: (a) zostawić (ramka z wyboru wygląda jak potwierdzenie wyboru); (b) Ukłon bez `UnlockSpell`, spell nadawany przez Lua po wyborze (`Osi.AddSpell`, ryzyko: spell spoza progresji, respec); (c) Strzał teleportujący przenieść do widocznej pasywki z `UnlockSpell` — nie pomaga, nadal dwie. Rekomendacja: najpierw screen, potem decyzja.
   - Dodatkowo: rozszerzyć regułę `check_mod` o ostrzeżenie (WARN), gdy poziom z ramką „Akcje” ma `SelectPassives` z listą, w której jest widoczna pasywka z `UnlockSpell`.

2. **Poz. 14: `UnlockInterrupt` w widocznej pasywce** (`Passive.txt:320-327`) — panel może narysować ramkę „Reakcje”. To nie łamie zasady „jedna ramka Akcje”, ale warto potwierdzić screenem; wzorzec vanilli z `UnlockInterrupt` w pasywce: `SharedDev Passive.txt:319` (komentarz `Passive.txt:318`).

3. **Reguła `check_mod` pomija węzeł `IsMulticlass`** (`check_mod.py:774-775`). Dziś obie progresje poz. 1 mają identyczne `PassivesAdded` (`Progressions.lsx:13` i `:24`), więc bez skutku; przy przyszłej zmianie tylko jednej z nich błąd przejdzie niezauważony. Poprawka: liczyć ramki dla obu węzłów.

4. **Drobne, nie dotyczą ramek:**
   - Biegłości łuk długi / kusza ręczna / ciężka nie mają własnych `ProgressionDescription` — celowo zgrupowane jako „Biegłość w łukach / kuszach” (`ProgressionDescriptions.lsx:66,73`). OK.
   - Poz. 15 i 19 puste w panelu (tylko PŻ) — zgodne z v4; jeśli autor chce, by coś tam było widać, to decyzja projektowa.

## Do testu w grze (jednorazowo)
- Poz. 3 z Ukłonem: liczba ramek „Akcje” (pkt 1).
- Poz. 14: czy jest ramka „Reakcje” i czy wygląda czytelnie (pkt 2).
