# Audyt klasy Arrow Trickster 1–20 (do zrobienia z autorem)

Stan na 2026-12-02: cała klasa 1–20 napisana naraz według `docs/plan_od_zera.md` i `docs/projekt_progresji.md` (wersja 4), bez testów w grze (decyzja autora: najpierw całość, potem audyt).
- `python -I tools/check_mod.py`: **PASS** (dane, Lua, nowe reguły mechanik).
- Offline: `static` **PASS 251 / FAIL 0** na poziomach 1, 3, 5, 9, 10, 12, 20 (SKIP 2: StaticData niedostępne w atrapie); `state` **25 / 1** (jedyny FAIL to `ST.DUMMY.SPAWN`: manekin powstaje tylko w grze).
- Build zainstalowany w `Mods\` (2026-12-02, gra wyłączona). **Niezacommitowane.** Nic nie wysłano do gry przez most.

## 1. Co wdrożone, poziom po poziomie
| Poz. | Panel (v4) | Technika (staty / Lua) |
|---|---|---|
| 1 | Triki (pula 2 + z modów, zwykły atak +1 Trick) | opis poziomu 1 (`ProgressionDescription`), `AT_TricksPool`, `AT_TricksShortRest`, ukryty hak `AT_WeaponTrick` → `Tempo.lua` (+1 raz na rundę, tylko trafienie) |
| 1 | Rozdzierająca strzała | `AT_Lacerating_I` → kontener `AT_Lacerating` (6 wariantów), 1 Trick, k20 z ułatwieniem (`DebuffRoll.lua`) |
| 1 | Atut sztukmistrza (Moc + As w rękawie) | `AT_Moc` (opis), Moc: `Power.lua` (zdarzenia `AT_MOC_EV`/`AT_MOC_HALF_EV`), As: haki `AT_Ace`, `AT_Ace_Miss` + `Ace.lua` |
| 1 | Odskok | `AT_Evasion` (vanilla) |
| 1 | biegłości, ekwipunek | łuki, kusze, sztylety, broń prosta, lekki pancerz; rzuty Zr/Cha; długi łuk + sztylet + pancerz, buty, 2 mikstury, Revivify, ubrania obozowe; szkielet łotra (tag, kolumny paska 5/9/2) |
| 2 | Akcje: Salwa + Krok w mroku | `AT_Unlock_L2`; Salwa 2 Tricki, strefa 3 m, 1k6 + premia bez Zr (A6), k20 bez ułatwienia, połowa Mocy; bez średniego pancerza (A10) |
| 3 | Tarcza ze sztuczek | `AT_ShieldOfTricks` + `Shield.lua` (limit 3 × poziom) |
| 3 | Strzał teleportujący | `AddSpells` (lista L3) → `AT_Teleporting` (typ Teleportation) + `Teleporting.lua` |
| 3 | wybór A: Tempo / Showman | `SelectPassives` (lista A, selektor `AT_PerformanceStyle`) |
| 3 | wybór B: Kurtyna / Ukłon / Publiczność / Długi pokaz | `SelectPassives` (lista B, `AT_StageAct`); `Shield.lua` (Kurtyna), `Bow.lua` + spell `AT_TakeABow`, `Audience.lua`, `LongShow.lua` + `DebuffRoll` |
| 4 | feat, Szybkie sztuczki, Szybka ręka | `AT_QuickTricks` (dopłata 1/2/4/8, `QuickTricks.lua`), `AT_Sleight_I` |
| 5 | Akcje: Wymierzony + Rozszczepiony, Większa pula | `AT_Unlock_L5` (kara −1 Wymierzonego rangi I), hak `AT_Split_Track`, `Splitting.lua`; pula 4; Moc 2k4; premia skilli +1 |
| 6 | Mistrzostwo trików II | `AT_Mastery_II` (opis) + ukryte `AT_Ranks_II`; rangi I zdejmowane (`PassivesRemoved`) |
| 7 | Cienisty łucznik | `AT_ShadowArcher` + `AT_IN_SHADOW` (zniżka w danych) |
| 8 | feat, Przebijający strzał, Drabinka | `AT_PiercingRank_I`, `AT_Ladder` + hak `AT_Ladder_Track`, `Ladder.lua` |
| 9 | Większa pula, druga opcja A, druga opcja B | pula 6, Moc 3k4, premia +2; `SelectPassives` A i B |
| 10 | Detonator, Strażnik mroku | `AddSpells` (lista L10) → `AT_Detonator` + `Detonator.lua`; przełącznik `AT_Sentinel` + `Sentinel.lua` |
| 11 | Mistrzostwo trików III | `AT_Mastery_III` + `AT_Ranks_III` (z Przebijającym II) |
| 12 | feat, Baśniowa łowczyni | `AT_FabledHuntress`; premia skilli +3 |
| 13 | trzecia opcja B | `SelectPassives` B (tylko z UnlockLevelCurve) |
| 14 | Znikający łucznik | `AT_VanishingArcher` + `Vanish.lua` (raz na walkę) |
| 15 | — | — |
| 16 | feat | — |
| 17 | Ostatni trik, Większa pula | `AT_LastTrick` + `LastTrick.lua`; pula 8 |
| 18 | Wielki pokaz | `AT_GrandShow` (+Cha do obrażeń, `Showman.lua`) |
| 19 | — | — |
| 20 | Wielki finał | `AddSpells` (lista L20) → `AT_GrandFinale` + `GrandFinale.lua` |

Usunięte (decyzje autora): Strzała echa, Rozpęd (feat na 16), Tempo II, Przepływ, rangi Detonatora, rangi Strażnika, Glyph, +1 akcja, wpisy DEPRECATED, debug w danych, próba R5 (`AT_PROBE_R5`).

## 2. Do decyzji autora — decyzje z audytu (2026-12-02)
Kolumna „Wdrożone” = stan po decyzjach; zmiany A2, A4, A6, A10 wdrożone 2026-12-02 (sesja `at-budowa-1-20`), teksty: `at-loca-v1`.

| # | Temat | Wdrożone | Gdzie zmienić | Decyzja autora |
|---|---|---|---|---|
| A1 | Strażnik mroku, jedna ranga | dawna ranga I: 2 przechwycenia w walce za 2 i 4 Tricki, każde kasuje następne Tempo | `Sentinel.lua` `M.COSTS`, `Interrupt.txt` (próg 4), opis `passive.sentinel.desc` | zatwierdzone jak wdrożone |
| A2 | Wielki finał: dopłaty | od aktywacji 0, 0, 0, potem 1, 4, 8 (dalej 8) | `TurnCounter.lua` `M.FINALE_FREE`, `M.FINALE_COSTS` | **zmiana:** 0/0/0/1/4/8 (było 0/0/0/1/2/4/8) — wdrożone |
| A3 | Kurtyna: liczby | na początku walki Tarcza jak za 2 Tricki (2 × max(1, Zr + Cha), w limicie), limit 4 × poziom | `Shield.lua` `CURTAIN_*` | zatwierdzone jak wdrożone |
| A4 | Ukłon: zakres | następny skill z kosztem w Trikach za 0 Tricków, **poza Detonatorem** (zawsze 3; Detonator nie zużywa Ukłonu); przy włączonych Szybkich sztuczkach bez akcji, ale **dopłata Szybkich sztuczek płatna** (`AT_QUICK_BOW_N`: koszt = N); dopłaty odbić Rozszczepionego nadal płatne | rejestr: flaga `bez_uklonu` → lista `TRICKS`; `Status_BOOST.txt` `AT_BOW_FREE`, `AT_QUICK_BOW_N`, `Bow.lua` | **zmiana:** bez Detonatora; po modelu balansu (2026-12-02) dopłata Szybkich sztuczek płatna — wdrożone |
| A5 | Publiczność: „raz na turę” | raz na **rundę** walki (też zabójstwa poza własną turą, np. tik Krwawej rany) | `Audience.lua` `M.RoundKey` | zatwierdzone jak wdrożone |
| A6 | Kości skilli | Rozdzierająca 1k8 + Zr + premia; Salwa **1k6 + premia, bez Zr** (jak dawne AoE); Przebijający 1k6 + Zr + premia; Rozszczepiony max(1, 1k8 − 2 + Zr + premia); Wymierzony 1k8 + poziom postaci + 2 × Zr + 2k8/3k8/4k8 (bez premii); typ obrażeń kłute | `stats_src/Spell_*.txt` (stałe `D8`, `D6`, `SPLIT`) | **zmiana:** Salwa bez Zr (było 1k6 + Zr + premia) — wdrożone; reszta zatwierdzona |
| A7 | Strzał teleportujący | 1k4 obrażeń od mocy wrogowi zawsze (przeniesienie tylko przy porażce); bez Mocy; sojusznik: 1k4 + Cha | `Spell_Teleportation.txt` | zatwierdzone jak wdrożone |
| A8 | As w rękawie | zwrot, gdy cel ma Twój debuff w chwili trafienia (bez dawnego warunku „debuff już przy pudle”, `AT_ACE_PRIMED`) | `Ace.lua` | zatwierdzone jak wdrożone |
| A9 | Drabinka bez Showmana | „4. skill w Show” działa także bez pasywki Showman (licznik Show liczy się zawsze, jak w starym kodzie) | `TurnCounter.lua` / `Ladder.lua` | zatwierdzone jak wdrożone |
| A10 | Średni pancerz | brak (tylko lekki pancerz, jak łotr) | `Progressions.lsx` poz. 2, `ProgressionDescriptions.lsx` | **zmiana:** usunięty (było: na 2 jak BV2) — wdrożone, uchwyt loca usunięty |
| A11 | Detonator | warunek: 3 rodziny DoT od dowolnej postaci AT; obrażenia 2k10 za każdy Twój debuff (nie tylko DoT) | `Detonator.lua` | zatwierdzone jak wdrożone |
| A12 | Panel poz. 1 | „Triki” = opis poziomu (pula + zasada zwykłego ataku), hak ataku ukryty; „Atut sztukmistrza” = jeden wpis Moc + As | `ProgressionDescriptions.lsx`, `Passive.txt` | zatwierdzone jak wdrożone |
| A13 | Nazwy | wybory „Styl występu” / „Numer sceniczny”; Kurtyna EN „Curtain Call”; Ukłon EN „Take a Bow” | loca EN/PL | zatwierdzone jak wdrożone |
| A14 | Ikony nowych wpisów | vanilla: Ukłon `Action_Perform_Flute` (skill) / `Action_Perform_Voice` (pasywka), Kurtyna `PassiveFeature_BardicInspiration_Defense`, Publiczność `Action_InspiringLeader`, Wymierzony + Rozszczepiony `Item_ARR_Arrow_Of_Ricochet` | `Passive.txt`, `Spell_Shout.txt` | zatwierdzone jak wdrożone |
| A15 | Ekonomia bez Tempa (Showman na 3–8) | bez zmian (v4: „po przeliczeniu modelem”); modelu nie przeliczałem | `tools/balance_model.py` | liczy sesja `at-balans-v4` (`docs/BALANS_v1.0.md`) |

## 3. VERIFY w grze
1. **R5 (kontenery, wariant C):** klik w Rozdzierającą strzałę i Salwę tylko otwiera listę wariantów (bez zwykłego ataku). Kontenery bez `IsAttack`/`WeaponTypes` (wzorzec `Projectile_ChromaticOrb`).
2. **Stała kość:** tooltip i obrażenia `1d8+DexterityModifier+LevelMapValue(AT_SkillBonus)` (premia 0 na 1–4 jako `"0"` w LevelMapie, wzorzec `WildShapeDamageLow`); `ExecuteWeaponFunctors(MainHand)` nadal odpala efekty łuku.
3. **Moc w Lua (D8):** `AT_MOC_EV` przychodzi przed `AT_DREQ_*` (pierwszy funktor); pierwszy strzał w czysty cel nie daje Mocy, drugi tak; Moc to osobny wpis dziennika (nie liczy się do krytyka).
4. **As w rękawie:** pudło skillem → ułatwienie; trafienie w cel z Twoim debuffem → status „As w rękawie: +1 trik”.
5. **Wybory:** panel poz. 3 pokazuje dwa wybory naraz, poz. 9 drugą opcję A (jedna do wyboru) i B, poz. 13 trzecią B; opisy selektorów (`SelectorId`).
6. **Panel:** jedna ramka „Akcje” na 2 i 5; Strzał teleportujący (3), Detonator (10) i Wielki finał (20) z `AddSpells`; czy wpis „Triki” (opis poziomu) się pokazuje.
7. **Rozszczepiony na 6 i 11:** spell przechodzi z `AT_Unlock_L5` do `AT_Ranks_II/III` (UnlockSpell w obu) — czy zostaje na pasku.
8. **Strzał teleportujący:** `OriginSpellRoll` działa przy `TeleportSelf No`; sojusznik bez rzutu (`Ally() or ...`); leczenie podnosi nieprzytomnego; utrudnienie wroga jako 1. skill (`AT_FIRST_SKILL`); `AreaRadius` 6 m liczony od celu; cofnięcie teleportu po udanym rzucie (`TeleportToPosition` po 1,2 s).
9. **Ukłon:** `ModifyUseCosts(Replace,AT_Tricks,0,0,AT_Tricks)` daje koszt 0; z włączonymi Szybkimi sztuczkami skill kosztuje samą dopłatę N i bez akcji (`AT_QUICK_BOW_N`); status znika po pierwszym skillu; Detonator płaci 3 i nie zdejmuje Ukłonu (A4).
10. **Kurtyna:** tymczasowe HP na `EnteredCombat` (czy `InCombat` już prawdziwe); limit 4 × poziom.
11. **Publiczność:** `KilledBy` po zabójstwie celu z debuffem (czy statusy są jeszcze na zwłokach; zapas 2 s po zdjęciu).
12. **Detonator:** znacznik „Gotowy do detonacji” dopiero przy 3 DoT-ach; zwrot 3 Tricków za zabójstwo ciosem (okno 3 s); sztylet w głównej ręce (R1).
13. **Wielki finał:** 3 użycia Szybkich sztuczek za 0 od aktywacji, potem 1/4/8 (A2).
14. **Tempo (R6):** walka otwarta własnym atakiem i dołączenie do cudzej walki — druga tura daje +3/+2, nie +1.
15. **Strażnik mroku (R10):** zasięg reakcji (stara klasa: tylko z bliska, niespójnie); oprawa przed animacją wroga.
16. **Wielki pokaz:** `DamageBonus(CharismaModifier,Force)` działa na obrażenia z funktorów skilla.
17. Ekwipunek z kreatora (łuk na plecach + `QoL_AutoEquip`), biegłości, ikona klasy, wiersz multiclass, efekty DA (Przebijający, Strzał teleportujący: ścieżki przepisane na nowy folder).

## 4. Ryzyka
- Gra nie łączy dwóch aktywnych wariantów kosztu: warstwy Ukłon / Szybkie sztuczki / cień wykluczają się warunkami `IF`; błąd w warunku = zły koszt na pasku (nie crash). Ten sam spell w dwóch wariantach jednego pola = crash (G7) — pilnuje `check_mod`.
- `OriginSpellRoll` z `Ally() or …` może rzucać kością także dla sojusznika (wtedy sojusznik bywa „odporny” na przeniesienie).
- Rozszczepiony na pasku może zmienić slot przy awansie na 6 i 11.
- Moc i zwroty z Lua zależą od kolejności zdarzeń Osiris (stara klasa: działało dla `AT_DREQ_*` i Splittinga).
- Teksty wielu opisów przeniesione 1:1 ze starej klasy (te same uchwyty); nowe teksty EN/PL do przeglądu stylu (P6).
- Model balansu nie przeliczony dla v4 (kości stałe, wybory, Detonator 3 DoT-y, Ukłon, Kurtyna, Publiczność).

## 5. Zalecana kolejność testu w grze
Nowa postać z kreatora, UnlockLevelCurve włączony (13–20), w konsoli SE `!at_bridge on`; agent przez most: `at_test static`, `at_sync` (po każdym awansie).
Automatycznie (po tym, jak autor napisze, że stoi bezpiecznie na save'ie testowym): `at_test live --safe` i `at_test combo --safe` na poziomach 1, 3, 5, 10 i 20 (manekiny, ok. 5–15 min; wynik `AT_TestReport.json`). Sprawdza bez ręcznej walki: koszt i bilans Rozdzierającej, Moc na 2. strzale, As w rękawie, Salwę (koszt, Moc), Szybkie sztuczki 1/2/4, Ukłon, znacznik 1. skilla, Kurtynę, Tempo, Tarczę, Rozszczepiony, rzut k20, Detonator (z zabójstwem), Przebijający, Strażnika (symulacja), Znikającego łucznika (symulacja). `Osi.UseSpell` omija koszt i cooldown: prawdziwe koszty podczas ręcznej gry loguje `!at_watch on` (`AT_WatchLog.json`, werdykt OK / ZŁY KOSZT / ZŁA BLOKADA na każdy rzut).
1. **Poz. 1:** ekwipunek i panel; Rozdzierająca (klik kontenera, wariant, napis k20), drugi strzał w cel z debuffem (Moc), pudło → ułatwienie → trafienie (As), zwykły atak +1 Trick raz na rundę.
2. **Poz. 2:** Salwa (2 Tricki, 3 m, 1k6 + premia bez Zr, k20 bez ułatwienia, połowa Mocy), Krok w mroku; brak średniego pancerza.
3. **Poz. 3:** oba wybory (zapisać, które); Tarcza; Strzał teleportujący na sojusznika, nieprzytomnego sojusznika i wroga (jako 1. skill i później); wybrana opcja B. Pozostałe opcje B testować na 9 i 13.
4. **Poz. 4:** Szybkie sztuczki 1/2/4/8, Szybka ręka, feat.
5. **Poz. 5:** Wymierzony (kara −1, unieruchomienie), Rozszczepiony (łańcuch, dopłaty), pula 4.
6. **Poz. 6:** rangi II (pasek, Mistrzostwo II), Rozszczepiony nadal na pasku.
7. **Poz. 7–9:** cień (Salwa i Wymierzony za 1), Przebijający, Drabinka, druga opcja A i B.
8. **Poz. 10:** Detonator (3 DoT-y, zabójstwo +3), Strażnik mroku (przechwycenie 2, potem 4).
9. **Poz. 11–12:** rangi III, Baśniowa łowczyni.
10. **Poz. 13–20 (UnlockLevelCurve):** trzecia opcja B, Znikający łucznik, Ostatni trik, Wielki pokaz, Wielki finał.

## 6. Czego nie zrobiono (na później)
- Uruchomienie testów `live`/`combo` w grze (napisane: `Tests/Cases/Live.lua`, `Combo.lua`; `!at_watch` przeniesiony). Strzał teleportujący (cel + punkt docelowy) i prawdziwe przechwycenia (Strażnik, Znikający łucznik) zostają do ręcznego testu.
- Przeliczenie modelu balansu (`tools/balance_model.py`) dla v4.
- Przegląd tooltipów w stylu vanilli dla nowych tekstów, ikony nowych skilli.
- **(audyt 2026-12-04, B1) Detonator + Bis — zamknięte:** autor wycofał „Bis dokłada 1 tik na DoT”; Bis działa tylko przez kubek (+2 tury).
- **(audyt 2026-12-04, B6) Rozszczepiony — zrobione:** przeniesienie debuffu na odbicie = k20 od 10 bez ułatwienia (`Splitting.CARRY_DC`). Strażnik: zdejmowanie wszystkich moich debuffów zostaje (decyzja autora). C1/C3 i sprzątanie E: zrobione (`decyzje_i_zmiany.md`, „audyt, reszta”).
- **(audyt 2026-12-04, decyzja autora) Obrażenia broni na skillach:** czy skille mają dokładać funktory broni (np. Salwa poza 1. strzałą). Autor: klasa ogólnie za mocna, punkt odłożony („do przemyślenia”). Dziś funktory broni tylko na 1. strzale Salwy.
- **(audyt 2026-12-04, D5) Dziennik walki — zamknięte (decyzja autora 2026-12-04: „zostawmy jak jest”).** Wyniki skilli (rzut k20, trafienie/pudło Salwy, progi) widać jako napisy nad głową; statusy pomocnicze zostają z `DisableCombatlog` (bez flagi wpis w dzienniku jest pusty, 2026-11-28 16:19). Nie wracać bez nowej decyzji autora.
