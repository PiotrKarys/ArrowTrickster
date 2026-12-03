# Projekt pakietu „balans v2 + rdzeń” (2026-12-01, wersja 4, BEZ KODU)

Status: **ZBUDOWANY 2026-12-01 (buildy 1–10, `backup/ArrowTrickster_BV2_build*.pak`), czeka na test BV2** (`docs/TESTY_ZBIORCZE.md`). Decyzje: otwartych brak; poz. 19 pusty. **Po teście BV2 (2026-12-01): Detonator 3 Tricki i 12 m, Piercing i Strażnik — pełna zmiana ID rang (I/II), zwykły atak +1 Trick tylko przy trafieniu, panel awansu poprawiony (build 11).** Źródło: `decyzje_i_zmiany.md`, wpisy z 2026-12-01 (porównanie z topkami v2, rdzeń, rundy 2–4); koncept v6 pkt 3, 5, 6, 11. Tryb pakietowy: osobny build na mechanikę (`check_mod` PASS + test statyczny), jeden test w grze na koniec (save `AT_TEST_13` + UnlockLevelCurve). Save'y są testowe (autor akceptuje `!at_sync apply`).

Miejsca w plikach to punkty startowe z grepa; przed buildem sprawdzić całe pole (warianty kontenera, `using`).
`P` = `Public/ArrowTrickster_7c8468dd-.../`, `L` = `Mods/ArrowTrickster_7c8468dd-.../ScriptExtender/Lua/`.

## 1. Zmiany

| # | Zmiana (decyzja) | Dane | Lua | Uwagi / VERIFY |
|---|---|---|---|---|
| B1 | **Zawsze 1 akcja:** bez +1 akcji na 10 i 20 | `P/Progressions/Progressions.lsx`: poz. 10 `AT_ExtraAction`, poz. 20 `AT_ExtraAction_20` usunąć z `PassivesAdded`; wpisy w `Passive.txt` usunąć | `ProgressionData.lua` (generowany) | Istniejące postacie: `!at_sync` pokaże nadmiarowe, usunięcie `!at_sync apply` (autor). Drabinka: sprawdzić odwołania do liczby akcji (`Ladder.lua`). Loca poz. 10/20 |
| B2 | **Moc maks. 3k4** | `P/Levelmaps/LevelMapValues.lsx` `AT_Moc` / `AT_MocHalf` poz. 13–20 = 3k4 / 1k4 | — | Opis Mocy |
| B3 | **Rozpęd: każdy przyspieszony skill −1k8 obrażeń** od 16; skill za akcję bez kary; nie kumuluje się; **w Wielkim finale bez kary** | status-kara na strzelcu (np. `AT_MOMENTUM_PEN`, `Boosts "CharacterWeaponDamage(-1d8)"`, wzorzec Pomniejszenia: Shared `Status_BOOST.txt:4428`; flagi statusu pomocniczego) | `QuickTricks.lua`: nałożenie przy rzucie przyspieszonego skilla, zdjęcie po nim; `GrandFinale.lua` (bez kary) | Kara tylko z broni, raz na trafienie (Moc i tiki bez kary). VERIFY: moment nałożenia przed trafieniem; skoki Splittinga (status trwa czy nie) |
| B4 | **Lacerating: 1 Trick bez zwrotu** | `Spell_Projectile.txt` Lacerating I/II/III, wszystkie warianty: z `SpellSuccess` usunąć `IF(HasAnyStatus(...)):RestoreResource(SELF,AT_Tricks,1,0)`; rejestr `tools/at_registry.json` | — | Moc zostaje, Ace zostaje. Opisy Lacerating I–III i Echo („odświeżenie nie uruchamia zwrotu” → usunąć) |
| B5 | **Echo: powrót 50 / 75 / 100%** (I / II / III) | `Spell_Shout.txt` `AT_Echo_Return`, `_II`, `_III` (+ `AT_Echo_Burst`) | sprawdzić, czy ułamek liczy Lua | Opisy Echo I–III |
| B6 | **Detonator: poz. 10, koszt 1 Trick, bez akcji i bez akcji bonusowej, raz na walkę, bez rang: 2k10 za każdy debuff bez limitu, bez przeskoku** (rundy 3–4) | `Spell_Target.txt:249` `AT_Detonator` (+ rangi): `UseCosts` → `AT_Tricks:1` (bez `ActionPoint`); `Progressions.lsx`: `AddSpells` Detonatora z 11 na 10; lista Szybkich sztuczek i Tarcza (wydany Trick) | `Detonator.lua` (jeśli sprawdza akcję); `Shield.lua` (1 Trick = Tarcza) | `Cooldown "OncePerCombat"` zamiast raz na turę; `Detonator.lua`: `M.RANKS` → jedna ranga `{die=10, limit=nil}`, statusy obrażeń 2k10 × n (n do 7: nowe `AT_DETO_D10_5..7`), bez `M.Jump`; `Progressions.lsx`: usunąć `AT_DetonatorRank_II` (15) i `_III` (19), wpisy w `Passive.txt` i loca; zasięg 30 m z rangi II przenieść do bazowego spella albo zostawić 24 m (do decyzji przy buildzie). Cienisty łucznik: koszt 1 nie spada. Opis + `AT_DETONABLE` |
| B7 | **Detonator zadaje od razu wszystkie pozostałe tiki moich DoT-ów** (każdy swoim typem), potem czyści | nowe statusy-pomocnicy `AT_DETO_TICK_<BLEED/POISON/BURN>_<N>` (`OnApplyFunctors "DealDamage(Nd4,<Slashing/Poison/Fire>)"`, N = kości ticku × pozostałe tury, I = 1k4, II = 2k4 na tik; `StackId` osobny na rodzinę; flagi jak `AT_DETO_DMG_1`, `Status_BOOST.txt:1170`) | `Detonator.OnHit`: przed czyszczeniem dla każdego mojego DoT-a `DebuffRoll.StatusTurns` (`Osi.GetStatusTurns`, R4 potwierdzone 2026-11-30) → status `AT_DETO_TICK_*_N`; także cel przeskoku III | **Wykonalne** (oba klocki działają w grze). **Podwójne sprawdzenie tur** (decyzja autora): `Osi.GetStatusTurns` i `Ext.Entity` (`StatusManager.Statuses[i].CurrentLifeTime`, wzorzec `Tests/Cases/DebuffRoll.lua:38`); rozbieżność = log `[AT]` i mniejsza wartość. VERIFY: przesunięcie o 1 (tik bieżącej rundy). Maks. N: tury do 4 × 2 kości = 8, czyli do 24 statusów. Loca: 1 wspólna nazwa |
| B8 | ~~Detonator: +1 Trick za użycie~~ — **usunięte w rundzie 3** (zastąpione kosztem 1 Trick bez zwrotu, B6) | — | — | — |
| B9 | **Splitting: koszt startowy 1 Trick** | `Spell_Projectile.txt:388` `AT_Split`: `UseCosts` + `AT_Tricks:1`; warianty kosztu Szybkich sztuczek i cienia (`AT_QUICK_COST_*`, `AT_IN_SHADOW`) | `Splitting.lua` (skoki bez zmian), `ShadowArcher.lua` (min. 1), `Shield.lua` | G7: ten sam spell w dwóch `UnlockSpellVariant` jednego pola = crash |
| B10 | **Tempo w rangach:** 1–2: **bez Tempo** (odblokowanie na 3); **3–9 ranga I: +3 przy 0, +2 przy 1+**; **10 ranga II: +2 / +1 i +3 m ruchu**; 14 Przepływ +3 / +2 (bez zmian) | pasywka Tempo przeniesiona z poz. 1 na 3 (`Progressions.lsx`), pasywki `AT_Tempo_I` (znacznik, poz. 3) i `AT_Tempo_II` (poz. 10, `PassivesRemoved` `AT_Tempo_I`, Boosts `ActionResource(Movement,3,0)` — wzorzec `Mobile_PassiveBonuses`, Shared `Passive.txt:2248`) | `Tempo.lua`: +1, gdy `AT_Tempo_I` i nie ma `AT_Tempo_II`/Przepływu; 1. tura walki +1 bez zmian; kasowanie (zwykły atak, Sentinel I/II) kasuje całość | Sync save'a: na postaci > 9 `AT_Tempo_I` nie powinien zostać (sprawdzić `QoL_ProgressionSync` z `PassivesRemoved`). Loca 2 pasywek |
| B11 | **Szybkie sztuczki z poz. 3 na 4** | `Progressions.lsx` (przeniesienie wpisu `AT_QuickTricks`) | `QuickTricks.lua`, jeśli sprawdza poziom | Opis poz. 3/4 w ProgressionDescriptions (jeśli jest) |
| B12 | **Piercing: + mod Dex do obrażeń; 2 rangi: I (poz. 8) = dzisiejsza II, II (poz. 11) = dzisiejsza III** | `Spell_*` Piercing II/III: w `DealDamage` kości broni dopisać mod Dex (zapis skopiować z Laceratinga; pole do sprawdzenia przy buildzie) | — | Przemianować `AT_PiercingRank_II` → I i III → II (pasywki rang, progresja 8/11, loca, rejestr, testy `Piercing`); albo zostawić ID i zmienić tylko nazwy w loca (taniej, do decyzji przy buildzie). Opisy |
| B13 | **Evasion na poz. 1, Umbral Sentinel na poz. 7** (od razu ranga II: 2 użycia w walce, 2 i 4 Tricki, kasuje Tempo) | `Progressions.lsx`: `AT_Evasion` z 7 na 1; `AT_Sentinel_I` z 1 usunąć, `AT_SentinelRank_II` z 6 na 7 (+ skill postawy), `PassivesRemoved` na 6 bez `AT_Sentinel_I` | `Sentinel.lua` (ranga z pasywek; sprawdzić założenie „I od 1”) | Sync: postać 1–6 traci Sentinela (`!at_sync apply`). Opisy poz. 1/7 |
| B14 | **Umbral Sentinel III: koszt rośnie w walce** 2 → 3 → 6 → 10 → 15, bez powrotu do końca walki | blokada progu w danych (statusy progu jak dziś) | `Sentinel.lua`: licznik przechwyceń na walkę zamiast na rundę (reset na koniec walki); napis z kosztem następnego | Opis Sentinela III |
| B15 | **Znikający łucznik: raz na walkę** | `Interrupt.txt` / pasywka: limit raz na walkę (wzorzec vanilli `OncePerCombat` albo status-znacznik do końca walki) | `Vanish.lua` (jeśli liczy użycia) | Opis |
| B16 | **Szybka ręka: poz. 4** (z 3); rangi II/III 6/11 bez zmian | `Progressions.lsx`: `AT_Sleight_I` z 3 na 4 | — | Opisy poziomów |
| B17 | **Zwykły atak: zawsze +1 Trick** (akcja → Trick); od 3 nadal kasuje Tempo i zeruje Show | — | `Tempo.lua` (już wykrywa zwykły atak; `-- OWNS: Tempo`) → `RestoreResource` po zwykłym ataku (raz na atak, także przy pudle?) | VERIFY: wykrywanie zwykłego ataku poza walką (bez zwrotu poza walką). Do ustalenia przy buildzie: zwrot przy pudle (założenie: tak, to zamiana akcji na Tricka). Dodatkowy atak (np. z przedmiotów) = osobny zwykły atak? Założenie: +1 raz na turę |
| B18 | **Salwa: rzut k20 na debuffy bez ułatwienia** (sukces od 7 = 70%) | — | `DebuffRoll.lua` (opcja „bez ułatwienia” dla źródła Salwa) | Opis Salwy (rzut). Pozostałe źródła z ułatwieniem |

## 2. Kolejność buildów
1. **B4 + B9** ekonomia rdzenia (Lacerating bez zwrotu, Splitting 1).
2. **B10 + B11** Tempo w rangach i Szybkie sztuczki na 4 (Lua + progresja).
3. **B5** Echo 50/75/100.
4. **B6** Detonator: poz. 10, 1 Trick bez akcji, raz na walkę, 2k10 bez limitu, bez rang i przeskoku.
5. **B7** Detonator: tiki (nowe statusy + Lua; test statyczny planu tików w `Tests/Cases/`).
6. **B1 + B2** progresja: 1 akcja, Moc 3k4; `!at_sync` suchy przebieg.
7. **B3** Rozpęd −1k8 (z wyjątkiem Wielkiego finału).
8. **B12** Piercing + Dex i 2 rangi; **B18** Salwa bez ułatwienia.
9. **B13 + B16** przesunięcia poziomów (Evasion, Sentinel, Szybka ręka); **B14 + B15** nerfy obrony; **B17** zwykły atak +1 Trick.
10. Loca EN/PL zmienionych opisów, `check_mod`, `gen_registry --verify`, sekcja BV2 w `docs/TESTY_ZBIORCZE.md`.

## 3. Test zbiorczy BV2 (szkic)
- Poz. 1: Evasion, brak Sentinela; zwykły atak +1 Trick, bez Tempo. Poz. 3: Tempo +3 przy 0 / +2 przy 1+ (log `[AT] Tempo`); brak Szybkich sztuczek i Szybkiej ręki. Poz. 4: obie są. Poz. 7: Sentinel II (2 użycia).
- Od 3: zwykły atak +1 Trick, a w następnej turze Tempo 0.
- Poz. 5 i 9: Lacerating bez zwrotu; Splitting pobiera 1 (w cieniu 1).
- Poz. 10: Tempo +2 / +1, ruch +3 m (pasek ruchu), 1 akcja; Detonator za 1 Trick, bez akcji (akcja i bonusowa zostają), bez zwrotu, raz na walkę (drugi raz zablokowany); na celu z 4 debuffami 8k10 + Moc + tiki; brak przeskoku; na 15/19 brak awansu Detonatora.
- Poz. 13+: Sentinel III: 2 → 3 → 6 → 10 → 15 w walce, bez resetu w nowej rundzie. Znikający łucznik raz na walkę.
- Detonator na celu z Krwawieniem II i Trucizną I: w dzienniku osobne obrażenia każdego DoT-a ze swoim typem, liczba kości = tik × pozostałe tury; potem debuffy znikają.
- Echo I/II/III: powrót 50/75/100%.
- Poz. 16+: przyspieszony skill −1k8, skill za akcję bez kary, w Wielkim finale bez kary.
- Moc na 13–20 = 3k4. Piercing: obrażenia z mod Dex, nazwy rang I/II. Salwa: rzut k20 bez ułatwienia (log `debuffroll`).
- Rozpęd: przyspieszony skill −1k8 tylko z broni (Moc pełna), skoki Splittinga — sprawdzić.
- Istniejąca postać: `!at_sync` pokazuje `AT_ExtraAction*` do usunięcia; autor `!at_sync apply`.

## 4. Oczekiwana krzywa (model, 1 cel, średnia z 4 tur; % najlepszej topki bez Haste)
| Poz. | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 19 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| v2 bez rdzenia | 8,5 | 8,5 | 13,9 | 23,1 | 33,0 | 37,7 | 43,5 | 61,4 | 61,7 | 60,4 | 72,4 | 70,8 | 80,9 | 81,6 | 94,3 | 103,3 | 106,1 | 145,4 |
| **pakiet (v4)** | 7,8 | 7,8 | 8,5 | 29,6 | 39,1 | 44,3 | 48,9 | 60,7 | 57,0 | 67,7 | 73,4 | ~77 | ~80 | 82,6 | ~95 | ~99 | 94,0 | 142,9 |
| % topki | 100% | 71% | 68% | 103% | 81% | 92% | 88% | 102% | 90% | 98% | 101% | ~100% | ~103% | 106% | ~122% | ~103% | 96% | 117% |

Model chciwy, szum ±10%; Piercing, ruch, Evasion, Sentinel i Znikający nie liczone (1 cel). Wiersz v4 (Detonator raz na walkę, Salwa 70%; „~” = przeniesione z v3, nieprzeliczone): gracz nie używa zwykłego ataku od poz. 3 (model chciwy, który go używa, spada na 9–19 do 56–80% przez utratę Tempo). 1–13 ok. 70–110%; 14–20 celowo powyżej (UnlockLevelCurve).

## 5. Ryzyka (do oceny w teście, bez otwartych decyzji)
- **Poz. 3 = 68% topki:** bez Szybkich sztuczek jedna akcja = jeden skill, Tempo +3/+2 nie ma na co iść (pula się zapełnia). Dźwignia, gdyby w grze było nudno: Szybkie sztuczki z powrotem na 3 (wtedy poz. 3 = 175%) albo ranga I Tempo dopiero na 4.
- **Poz. 10 (90%):** Detonator za 1 Trick w modelu przegrywa z Aimedem (prawie nieużywany na 10); ruch +3 m nie wchodzi do modelu.
- **Zwykły atak +1 Trick od poz. 3 to pułapka** (kasuje Tempo +2/+3): opis musi to mówić wprost.
- B7: przesunięcie o 1 w `GetStatusTurns`; B3: ujemna kość w Boosts.
- **Poz. 19 pusty** po usunięciu Detonatora III (decyzja autora: zostaje pusty). W `Progressions.lsx` wpis poz. 19 bez pasywek.
- **Detonator raz na walkę bez limitu:** sufit na celu z 7 debuffami ≈ 95 jednym ciosem na poz. 10 (+ tiki do ok. +40 na 15+). Na bossie po 3–4 turach budowania to celowa „wypłata”.
