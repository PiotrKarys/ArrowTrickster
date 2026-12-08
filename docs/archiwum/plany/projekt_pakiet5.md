# Pakiet 5: „wszystko działa” (poziomy 14–20 + audyt 1–20)

Zgoda autora na projekt i kod: 2026-11-30 20:51. Źródła: koncept v6 (pkt 3, 5, 6, 7, 9, 11), `STAN_PROJEKTU.md`.
Zakres: każdy skill i pasywka z konceptu działa na poz. 1–20. Bez zmian liczb, nazw istniejących tekstów, ikon i VFX. Moc 4k4 na 13 pominięta (odłożona).

## 1. Mechaniki (plik / OWNS, dane vs Lua, testy, ryzyka)

| # | Mechanika (poz.) | Dane | Lua (plik, OWNS) | Testy | Ryzyko |
|---|---|---|---|---|---|
| 1 | Przepływ (14) | pasywka `AT_Flow` (znacznik + UI) | `Tempo.lua` (`Tempo`): tabela `flow` włączana pasywką zamiast `FLOW_ENABLED` | state `ST.P5.FLOW.*` (0→+3, 1+→+2, 1. tura +1, atak 0, Sentinel 0), static `S.P5.FLOW` | brak |
| 2 | Rozpęd (16) | pasywka `AT_Momentum` | `TurnCounter.lua` (`TurnCounter`): `QuickCost(uses, opts)` z tabelą 1/1/2/4/8; `QuickTricks.lua` (`QuickTricks`) podaje flagę | state `ST.P5.MOMENTUM.*` | brak (progi 1/2/4/8 już są w danych) |
| 3 | Pula 8 (17) | `ActionResource(AT_Tricks,2,0)` na 17 (już jest, jak 5 i 9) | — | static `S.P5.POOL` (2/4/6/8 na 1/5/9/17) | brak |
| 4 | Długi pokaz (15) | pasywka `AT_LongShow` | nowy `Mechanics/LongShow.lua` (`OWNS: LongShow`): po nałożeniu mojego lekkiego debuffa (I/II, każde źródło AT) czas < 3 tur → 3 tury; `DebuffRoll.turnsFor` od razu 3 | state `ST.P5.LONGSHOW.*`, static | `Osi.GetStatusTurns` (R4 potwierdzone w grze) |
| 5 | Detonator II (15) | pasywka `AT_DetonatorRank_II`: `UnlockSpellVariant(SpellId('AT_Detonator'),ModifyTargetRadius(Override,30))`; statusy `AT_DETO_D8_1..3` | `Detonator.lua` (`Detonator`): ranga z pasywki → limit 3, kości 2k8 | state `ST.P5.DETO.RANK*`, static | `ModifyTargetRadius` na spellu teleportu (wzorzec vanilla GustavDev `Status_BOOST.txt:11901`): do sprawdzenia w grze |
| 6 | Ostatni trik (17) | pasywka `AT_LastTrick`, status `AT_LAST_TRICK` (`IF(SpellId(skille)):Advantage(AttackRoll)`, wzorzec Shared `Passive.txt:2381`) | nowy `Mechanics/LastTrick.lua` (`OWNS: LastTrick`): Tempo zgłasza stan przed wypłatą; 0 → status; zdejmuje 1. skill AT (`SkillDone`), koniec tury, koniec walki | state `ST.P5.LASTTRICK.*`, static | kolejność listenerów (rozwiązane: Tempo woła subskrybentów) |
| 7 | Wielki pokaz (18) | pasywka `AT_GrandShow`, status `AT_SHOW_GRAND` (`IF(SpellId(skille)):DamageBonus(CharismaModifier)`, wzorzec GustavDev `Passive.txt:801`) | `TurnCounter.lua` (pole `grand`: Show przed użyciem ≥ 4), `Showman.lua` (status jak premia) | state `ST.P5.GRAND.*`, static | czy `DamageBonus` wchodzi do `DealDamage` z funktorów skilla: test w grze |
| 8 | Detonator III (19) | pasywka `AT_DetonatorRank_III` (zdejmuje II), statusy `AT_DETO_D10_1..4` | `Detonator.lua`: limit 4, 2k10; przeskok wybuchu (najbliższy wróg z moim debuffem w 9 m = `TargetRadius` `AT_Split_Hop`), ten sam wzór i limit + Moc, czyszczenie, bez łańcucha | state `ST.P5.DETO.JUMP.*` | wybór celu z `Ext.Entity.GetAllEntitiesWithComponent` (jak diagnostyka Splittinga, VERIFY) |
| 9 | +1 akcja (20) | pasywka `AT_ExtraAction_20` (`using AT_ExtraAction`, ten sam `Boosts`) | — | static | brak |
| 10 | Wielki finał (20) | spell `AT_GrandFinale` (Shout, akcja bonusowa, `OncePerCombat`), status `AT_GRAND_FINALE` (1 tura), statusy `AT_QUICK_COST_0` / `AT_QUICK_SHADOW_0`, lista spelli poz. 20 (nowe UUID) | `TurnCounter.lua` (pole `finale`), `QuickTricks.lua` (dopłata 0 dla 1.–4. użycia), Showman: powtórka bez zmian Show | state `ST.P5.FINALE.*`, static | brak nowych API |
| 11 | Progresja 14–20 | każdy build dopisuje swoją pasywkę do poziomu; build 11: feat na 16 (`AllowImprovement`, pkt 9) i test 1→20 | `ProgressionData.lua` (generowany) | static `S.P5.PROG.<poz.>` | brak |
| 12 | Audyt 1–20 | tabela w pkt 4 | — | luki = poprawka albo test | — |
| 13 | `L2.SPLIT.HITS` | — | test | live | przyczyna: test (pkt 3) |
| 14 | Drabinka poza turą | — | `TurnCounter.Ladder` (`poza tura`) | state `ST.LADDER.OFF_TURN*` | brak |

## 2. Rozstrzygnięcia do akceptu autora

**D-domyślne (z polecenia, przyjęte do kodu):**
- **D1** Przepływ: zastępuje wartości Tempo (+3 przy 0, +2 przy 1+); 1. tura walki nadal +1; kasowanie przez zwykły atak / Sentinel I–II bez zmian.
- **D2** Długi pokaz: wszystkie Twoje lekkie debuffy (pkt 4 „Lekkie”) trwają 3 tury, z każdego źródła AT; dłuższy czas nie jest skracany.
- **D3** Rozpęd: dopłaty 1/1/2/4/8 (dalej 8).
- **D4** Pula 8: +2 do maks. (6→8) tym samym mechanizmem co 5 i 9.
- **D5** Ostatni trik: warunek na stanie przed wypłatą Tempo; ułatwienie na pierwszy skill AT w turze, schodzi po pierwszym rzuconym skillu AT (także bez rzutu ataku).
- **D6** Wielki pokaz: od 5. różnego skilla w ciągu Showmana +mod Cha do obrażeń (ta sama reguła znaku co premia Showmana, także ujemna); reset razem z Show.
- **D7** Detonator II/III: limit 3/4, kości 2k8/2k10, zasięg 30 m. III: jeden przeskok na najbliższego wroga z Twoim debuffem, promień = skok Splittinga (9 m), obrażenia z debuffów tego celu (ten sam wzór i limit), czyści Twoje debuffy na nim, bez łańcucha; przeskok i zabójstwo nim liczą się do drabinki.
- **D8** +1 akcja (20): ten sam mechanizm co poz. 10.
- **D9** Wielki finał: raz na walkę, akcja bonusowa, do końca tury; użycia Szybkich sztuczek 1.–4. z dopłatą 0, licznik liczy dalej (5. płaci jak 5. wg Rozpędu); powtórka w tej turze nie zeruje Show i go nie podnosi; nie działa na Detonatora.

**Nowe D (niejasność bez sprzeczności, rozstrzygnięta najprostszą drogą):**
- **D10 Nowe teksty.** Nowe pasywki, statusy i Wielki finał muszą mieć nazwę i opis (bez nich gra pokazuje puste pole, `check_mod` wymaga EN = PL). Nazwy wzięte z konceptu (PL) i przetłumaczone (EN: Flow, Long Show, Momentum, Last Trick, Grand Show, Grand Finale, Detonator II/III), opis = zdanie z konceptu pkt 6. Istniejących tekstów nie ruszam. **Do akceptu autora.**
- **D11 Ostatni trik schodzi tylko po skillu z grupą Showmana** (Krok w mroku i Szybka ręka są neutralne dla Showmana i nie zjadają ułatwienia, bo nie mają rzutu ataku). Detonator zjada (jest skillem z grupą).
- **D12 Wielki finał jest neutralny dla Showmana** (jak Szybka ręka: akcja bonusowa, bez rzutu), nie trafia na listy Ace ani Szybkich sztuczek.
- **D13 Detonator III, przeskok: + Moc** (część „tego samego wzoru”), kości z debuffów celu przeskoku; cel bez mojego debuffa nie jest celem przeskoku.
- **D14 Detonator II/III bez zmiany opisu skilla** (zakaz zmian tekstów): tooltip nadal pokazuje 2k6 i limit 2; obrażenia w grze wg rangi. Opis skilla wspomina też usunięty Glyph (stan sprzed pakietu, tekst nieruszany). Do poprawy przy etapie tekstów.
- **D15 Progresja per build:** każdy build 1–10 od razu dopisuje swoją pasywkę do poziomu (inaczej nie da się jej przetestować w grze); build 11 = feat na 16 + test całej progresji.
- **D16 Feat na 16:** w danych `AllowImprovement` na 16 jest `false`, koncept pkt 9 mówi „featy 4, 8, 12, 16” → poprawka w buildzie 11 (luka, nie sprzeczność).

## 3. `L2.SPLIT.HITS` (5 celów zamiast 3)
Przyczyna: **test**. Łańcuch liczy różne trafione cele (`order`), cel kolejnego skoku wybiera silnik (każdy wróg w 9 m). Przy 3 manekinach wynik 5 = skoki na 2 obce wrogie postacie w zasięgu (miejsce testu). Mechanika zgodna z konceptem („nie musi być najbliższy”). Poprawka: `HITS` w przedziale [min(3, maks.), maks.] i unikalne cele, osobno `HITS_DUMMIES` (3 manekiny trafione) i diagnostyka obcych celów.

## 4. Audyt 1–20 (build 12, 2026-11-30)
Kolumny: **dane** = wpis w Stats/listach; **progresja** = poziom w `Progressions.lsx` zgodny z pkt 11; **test** = przypadki static (S) / state (ST) / live (L); **gra** = przetestowane w grze (testy zbiorcze P1–P4, G1–G9). „P5” = do testu zbiorczego P5.

| Poz. | Skill / pasywka | Dane | Progresja | Test | Gra |
|---|---|---|---|---|---|
| 1 | Zasób Tricks, pula 2, odnowa (długi / krótki 50%), pula z modów | ✔ | ✔ | S.E14, S.RESOURCE, **S.P5.AUDIT.POOL_MODS / SHORT_REST** (nowe), S.P5.POOL | ✔ (pula); krótki odpoczynek: P5 |
| 1 | Biegłości (rzuty Dex+Cha, lekki pancerz, łuki, kusze, rapier, miecz, **sztylety**) | ✔ (**sztylety dopisane w P5**, luka) | ✔ | **S.P5.AUDIT.PROF_*** (nowe) | sztylety: P5 (nowa postać / respec) |
| 1 | Tempo | ✔ | ✔ | S.TEMPO, ST.TEMPO.*, L1.TEMPO | ✔ |
| 1 | Lacerating I (kontener) | ✔ | ✔ | S.LISTS, ST.DROLL.*, L2.LACERATING | ✔ |
| 1 | Moc 1k4/2k4/3k4 (4k4 na 13 odłożone) | ✔ | ✔ | S (Static, Splitting) | ✔ |
| 1 | Umbral Sentinel I | ✔ | ✔ | S.P3.SENTINEL, ST.P3.SENTINEL, L4.SENTINEL | ✔ |
| 2 | Salwa I, Tarcza, Umbral Step I, średni pancerz | ✔ | ✔ | S.DROLL.VOLLEY, S.SHIELD, ST.SHIELD.*, S.P3.STEP, **S.P5.AUDIT.PROF_L2** | ✔ |
| 3 | Showman, Szybkie sztuczki, Szybka ręka | ✔ | ✔ | S.SHOW, ST.SHOW, S.QUICK, ST.QUICK, ST.TURN.* | ✔ |
| 4 | feat, Echo, Ace | ✔ | ✔ (feat) | S.P5.PROG.FEATS, L2.ECHO.RETURN, S.LISTS, C.ECHO_LACERATING | ✔ |
| 5 | Drabinka, Splitting, Aimed, pula 4, Moc 2k4 | ✔ | ✔ | S.LADDER, ST.LADDER, S.SPLIT, ST.SPLIT.*, L2.SPLIT, L2.AIMED | ✔ |
| 6 | Rangi II (7 skilli) | ✔ | ✔ | S.RANK, S.P3.SENTINEL | ✔ |
| 7 | Cienisty łucznik, Evasion | ✔ | ✔ | S.P3.SHADOW*, **S.P5.AUDIT.EVASION** (nowy) | ✔ (Evasion: brak osobnego testu w grze, vanilla 1:1) |
| 8 | feat, Piercing II | ✔ | ✔ | S.P4.PIERCING, L4.PIERCE | ✔ |
| 9 | Znikający łucznik, Teleporting, pula 6, Moc 3k4 | ✔ | ✔ | S.P3.VANISH, S.P3.TELEPORT, L4.VANISH | ✔ |
| 10 | +1 akcja | ✔ | ✔ | S.P5.ACTION20.L10 | ✔ |
| 11 | Rangi III, Detonator I | ✔ | ✔ | S.RANK, S.P4.DETO, ST.P4.DETO, L4.DETO | ✔ |
| 12 | feat, Fabled Huntress | ✔ | ✔ | S.P4.HUNTRESS, S.P5.PROG.FEATS | ✔ (krytyk przy 19) |
| 13 | Sentinel III | ✔ | ✔ | S.P3.SENTINEL3, ST.P3.SENTINEL3, S.P5.PROG.13 | ✔ |
| 13 | Moc 4k4 | — (odłożone decyzją autora) | — | — | — |
| 14 | Przepływ | ✔ | ✔ | S.P5.FLOW, ST.P5.FLOW.* | P5 |
| 15 | Długi pokaz | ✔ | ✔ | S.P5.LONGSHOW, ST.P5.LONGSHOW.* | P5 |
| 15 | Detonator II | ✔ | ✔ | S.P5.DETO2, ST.P5.DETO.RANK2.* | P5 |
| 16 | feat (**dopisany w P5**, luka), Rozpęd | ✔ | ✔ | S.P5.PROG.FEATS, S.P5.MOMENTUM, ST.P5.MOMENTUM.* | P5 |
| 17 | pula 8, Ostatni trik | ✔ | ✔ | S.P5.POOL, S.P5.LASTTRICK, ST.P5.LASTTRICK.* | P5 |
| 18 | Wielki pokaz | ✔ | ✔ | S.P5.GRAND, ST.P5.GRAND.* | P5 |
| 19 | Detonator III | ✔ | ✔ | S.P5.DETO3, ST.P5.DETO.JUMP.* | P5 |
| 20 | +1 akcja, Wielki finał | ✔ | ✔ | S.P5.ACTION20, S.P5.FINALE, ST.P5.FINALE.* | P5 |
| — | Drabinka poza turą (decyzja autora) | — | — | ST.LADDER.OFF_TURN, **ST.P5.LADDER_OFF_TURN.*** (nowe) | P5 |

**Luki znalezione i zamknięte w P5:** biegłość w sztyletach (pkt 9) brakowała w danych; feat na 16 (pkt 9) był wyłączony; brak testów puli z modów, krótkiego odpoczynku, biegłości i Evasion. **Zostaje:** Moc 4k4 (odłożona); opis Detonatora (wspomina Glyph, pokazuje 2k6/limit 2 na każdej randze, D14); biegłość dopisana do poz. 1 może nie wejść na istniejącą postać bez respecu (nie wiem, jak gra traktuje zmienione boosty progresji na starym save'ie; sprawdzić w P5).

## 5. Kolejność buildów
1 Przepływ → 2 Rozpęd → 3 pula 8 → 4 Długi pokaz → 5 Detonator II → 6 Ostatni trik → 7 Wielki pokaz → 8 Detonator III → 9 +1 akcja → 10 Wielki finał → 11 progresja → 12 audyt → 13 `L2.SPLIT.HITS` → 14 drabinka. Każdy: `check_mod` PASS, testy offline (`python -P tools/offline/run_tests.py static|state`, atrapa BG3SE, nowa w P5), `build.ps1`, wpis w `decyzje_i_zmiany.md`, kopia `backup/ArrowTrickster_P5_buildN.pak`.
