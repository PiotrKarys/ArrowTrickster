# Przebudowa rang: opcja A — plan do akceptacji (2026-12-03)

Decyzja autora (2026-12-03): jeden spell na skill (`AddSpells` raz), jedna widoczna pasywka **Mistrzostwo trików II** (6) i **III** (11, II zdejmowana). Ten plik to krok 1: co znika, jak każde wzmocnienie przechodzi na Mistrzostwo, wpływ na rejestr, statusy, Lua i testy. Kod dopiero po akceptacji i po próbie (krok 2).

## Decyzje autora (2026-12-03, po pierwszej wersji planu)
- **P1 Gwóźdź programu:** trzy wykluczające się `DealDamage` z `IF(HasPassive)` (wzorzec PrimalStrike, `SD Spell_Projectile.txt:2350`); tooltip przez opis + `ModifyTooltipDescription()`.
- **P3 Przetasowanie II:** obszar przez `UnlockSpellVariant(SpellId('AT_Sleight'),ModifyAreaRadius(AdditiveBase,6),…)` w Mistrzostwie (wzorzec `GD Status_BOOST.txt:11892`); na randze I bez okręgu.
- **P4 ikony rang:** autor pyta, czy pasywka może podmienić ikonę. Wzorzec jest: vanilla `WeaponThrow` (`S Passive.txt:137-142`, `UnlockSpellVariant(SpellId('Throw_Throw'),ModifyVisuals(Action_ThrowWeapon))`). Próba to sprawdza; jeśli działa, Mistrzostwo II/III podmienia ikony na `_R2/_R3`. Jeśli nie, ikony rang zostają w paku nieużywane.
- **P6 próba:** bez progresji (`!at_probe give`); ekran awansu z `AddSpells` potwierdza Detonator (poz. 10).
- **P2 (techniczne, bez pytania):** kara −1 Gwoździa na randze I w ukrytej `AT_TricksPool` z warunkiem `not M2+`. Nazwa `AT_Piercing_I` → `AT_Piercing` (bez rang, save'ów brak).

Skrót w warunkach: `M2+` = `(HasPassive('AT_Mastery_II',context.Source) or HasPassive('AT_Mastery_III',context.Source))`, `M3` = `HasPassive('AT_Mastery_III',context.Source)`. II znika na 11, więc „ranga co najmniej II” zawsze sprawdza obie.

## 1. Co znika

| Rodzaj | Wpisy | Ile |
|---|---|---|
| Spelle rang II/III | `AT_Lacerating_II` (+6 wariantów), `AT_Lacerating_III` (+6), `AT_Volley_II` (+2), `AT_Volley_III` (+3), `AT_UmbralStep_II/III`, `AT_Sleight_II/III`, `AT_Aimed_II/III`, `AT_Piercing_II` | 29 |
| Nośniki (ukryte pasywki z `UnlockSpell`) | `AT_Lacerating_I`, `AT_Unlock_L2`, `AT_Sleight_I`, `AT_Unlock_L5`, `AT_PiercingRank_I`, `AT_Ranks_II`, `AT_Ranks_III` | 7 |
| Pasywki informacyjne | `AT_Info_Lacerating/Volley/UmbralStep/Sleight/Aimed/Split/Piercing` | 7 |
| Uchwyty loca | nazwy/opisy spelli rang II/III i `AT_Info_*` (Info używa uchwytów spelli, więc nic) | ok. 22 |
| Ikony rang | `AT_Icon_*_R2/_R3` (Lacerating, Volley, UmbralStep, Sleight, Aimed, Piercing) — **pytanie P4** | 11 |

Zostają: `AT_Mastery_II/III` (dostają warunki i `UnlockSpellVariant`), kontenery z `IsLinkedSpellContainer` i celem niemożliwym, wszystkie statusy debuffów.

## 2. Progresja (nowe listy `AddSpells`, nowe UUID w `uuid_registry.md`)

| Poz. | Dziś | Po przebudowie |
|---|---|---|
| 1 (oba węzły, też multiclass) | `AT_Lacerating_I`, `AT_Info_Lacerating` | `AddSpells(<lista L1: AT_Lacerating>)` |
| 2 | `AT_Unlock_L2`, `AT_Info_Volley/UmbralStep` | `AddSpells(<L2: AT_Volley, AT_UmbralStep>)` |
| 3 | `PassivesRemoved` Info | bez zmian poza usunięciem Info |
| 4 | `AT_Sleight_I`, `AT_Info_Sleight` | `AddSpells(<L4: AT_Sleight>)` + `AT_QuickTricks` |
| 5 | `AT_Unlock_L5`, `AT_Info_Aimed/Split` | `AddSpells(<L5: AT_Aimed, AT_Split>)` + `AT_Split_Track` |
| 6 | `AT_Mastery_II;AT_Ranks_II`, zdejmuje nośniki I | `AT_Mastery_II` |
| 8 | `AT_PiercingRank_I`, `AT_Info_Piercing` | `AddSpells(<L8: AT_Piercing>)` + Drabinka |
| 9 | zdejmuje `AT_Info_Piercing` | tylko wybory i pula |
| 11 | `AT_Mastery_III;AT_Ranks_III`, zdejmuje II | `AT_Mastery_III`, `PassivesRemoved` `AT_Mastery_II` |

Jedna ramka „Akcje” na poziom (checklista pkt 5). Wzorzec `AddSpells` w `Selectors`: nasz Detonator (poz. 10) i Wielki finał (20), widoczne jako akcje w teście 2026-12-03.

## 3. Mapa „ranga → mechanizm”

| Skill (PL) | Ranga | Co się zmienia | Dziś | Po przebudowie |
|---|---|---|---|---|
| Rozdanie `AT_Lacerating` | II | inny mój debuff na celu → nowy od razu na II | Lua: `AT_Ranks_II/III` | Lua: `DebuffRoll.LACERATING_II_PASSIVES = {AT_Mastery_II, AT_Mastery_III}` |
| | III | po strzale moje debuffy +1 tura | Lua: `AT_Ranks_III` | Lua: `AT_Mastery_III` |
| Deszcz sztuczek `AT_Volley` | II | pełny Atut zamiast połowy | osobne warianty | dane: `IF(not M2+):ApplyStatus(AT_MOC_HALF_EV…)` i `IF(M2+):ApplyStatus(AT_MOC_EV…)` w każdym wariancie; rejestr `moc: "polowa_do_II"` (check_mod) |
| | III | trzeci zestaw Żar i zguba | osobny kontener III | wariant `AT_Volley_EmbersBane` w kontenerze od poz. 2, `RequirementConditions` `+ M3` (widoczny, wyszarzony do 11) |
| Mignięcie `AT_UmbralStep` | II | 2. użycie w turze za 2 triki | osobny spell + `AT_STEP_USED_*` | `RequirementConditions`: blokada po 1. użyciu `and not M2+`, po 2. `and not M3`; statusy `AT_STEP_USED_1/2`, `AT_STEP_SHADOW_1/2` → `UnlockSpellVariant(SpellId('AT_UmbralStep'),…)` (jeden spell w jednym polu: G7 OK) |
| | III | 3. użycie za 3 triki | jw. | jw. |
| Przetasowanie `AT_Sleight` | II | ty i sojusznicy 6 m: +1k4 do ataku 2 tury | osobny spell (AreaRadius 6) | **pytanie P3** |
| | III | następny skill nie jest powtórką dla Rytmu | rejestr `nastepny_nie_powtorka` na `_III` | rejestr `nastepny_nie_powtorka_od: 3`; `TurnCounter.lua` sprawdza `AT_Mastery_III` |
| Gwóźdź programu `AT_Aimed` | I | kara −1 do ataku | `AT_Unlock_L5` (`IF(SpellId('AT_Aimed')):RollBonus(…,-1)`) | ten sam Boost z `and not M2+` w istniejącej ukrytej pasywce poz. 1 (`AT_TricksPool`) — **pytanie P2** |
| | II/III | 3k8 / 4k8 zamiast 2k8 | osobne spelle | dane: trzy `DealDamage` z wykluczającymi się `IF` (2k8 / 3k8 / 4k8) — **pytanie P1** (tooltip) |
| | III | spowolnienie zamiast unieruchomienia | `SpellProperties` `_III` | `IF(not M3):ApplyStatus(SELF,AT_AIMED_ROOTED…)`, `IF(M3):ApplyStatus(SELF,AT_AIMED_SLOWED…)` |
| Przebicie `AT_Piercing_I` → `AT_Piercing` | II (poz. 11) | leży do końca następnej tury | `AT_Piercing_II` | `IF(M3):ApplyStatus(AT_PIERCE_PINNED,100,1)` w `SpellSuccess` |
| Seria `AT_Split` | — | bez rang (dziś 3× `UnlockSpell`) | `AT_Unlock_L5` / `AT_Ranks_II/III` | `AddSpells` na 5 |

Tooltip skilla: opis rangi I + jedno zdanie, co daje Mistrzostwo (jak „ta sztuczka wzmacnia się” w vanilli), a pasywka Mistrzostwa dodaje `UnlockSpellVariant(…,ModifyTooltipDescription())` (wzorzec `MageHandLegerdemain`, Shared `Passive.txt:1044`). Co dokładnie pokaże gra — sprawdza próba.

## 4. Rejestr i listy
- Usunięte wpisy spelli `*_II/_III`, `AT_Piercing_II`; pola `ranga`/`zastepuje` znikają (`QoL_ProgressionSync` i `Watch` dalej działają, bo bez rang nie ma czego wypierać). Pasywki: usunięte nośniki i Info, `AT_Mastery_II/III` dostają rolę „rangi”.
- Listy liczą się same z flag: `ACE`, `ACE_ALL`, `QUICK`, `QUICK_T1/T2`, `TRICKS`, `DMG` tracą warianty rang II/III (np. `QUICK`: z 28 do 10 pozycji), `ONCE_PER_TURN` = sam `AT_Aimed`. Statusy kosztów `AT_QUICK_COST_*`, `AT_QUICK_SHADOW_*`, `AT_QUICK_BOW_*`, `AT_BOW_FREE`, `AT_IN_SHADOW`, `AT_SHOW_ARMED`, `AT_SHOW_GRAND` zmieniają się tylko przez makra (krótsze listy).
- `AT_STEP_USED_1/2`, `AT_STEP_SHADOW_1/2`: `SpellId('AT_UmbralStep')` zamiast `_II/_III`.

## 5. Lua
- `DebuffRoll.lua`: pasywki rang → `AT_Mastery_II/III`.
- `UmbralStep.lua`: `M.SPELLS = {AT_UmbralStep = true}`.
- `TurnCounter.lua`: `freeNext` zależy od `AT_Mastery_III`.
- `Piercing.lua`, `Splitting.lua`, `Watch.lua`, `QoL_ProgressionSync.lua`: komentarze i nazwy `AT_Piercing_I` → `AT_Piercing`.
- Pomocnik `U.MasteryRank(char)` (1/2/3 z pasywek) w `Core/Util.lua`, używany przez mechaniki i testy.

## 6. Testy (sonnet według specyfikacji)
ok. 250 odwołań do rang w `Tests/Cases/*.lua` (najwięcej: `ExtraCases`, `DebuffRollCases`, `BalansCases`, `P3P4P5Cases`). Zmiana: zamiast „spell rangi II jest w spellbooku” — „`AT_Mastery_II` jest, spell ten sam”; nowe przypadki static: brak spelli rang, `AddSpells` na 1/2/4/5/8, warunki `M2+`/`M3` w danych (Aimed, Volley, Piercing, UmbralStep, EmbersBane), `S.BAL.PANEL` bez Info. `check_mod`: reguła „żadnego `UnlockSpell(` w pasywkach klasy poza Bis/Ukłonem”.

## 7. Animacje A (razem z pakietem danych)
Według `docs/ANIMACJE_PROPOZYCJE.md`, każdy wzorzec sprawdzony plikiem i linią w vanilli przed kodem (lista w sekcji 9). Salwa: `TargetEffect` dla Zgnilizny i Żaru do wskazania (pytanie P5).

## 8. Pakiety
1. **Próba** (krok 2): `AT_Probe_Aimed` (kopia Gwoździa) + `AT_Probe_Mastery_II` (warunek w obrażeniach, `UnlockSpellVariant(…ModifyTooltipDescription())`), `!at_probe give` — **pytanie P6**.
2. **Dane**: stats_src (spelle, Mistrzostwo, statusy kroku, kara Aimed), rejestr, progresja i listy `AddSpells`, loca EN/PL (opisy skilli + Mistrzostwo), UUID, animacje A, ikony.
3. **Lua + testy**: DebuffRoll, UmbralStep, TurnCounter, `U.MasteryRank`, testy, `check_mod`.
4. Po każdym: `gen_registry`, `gen_progression_lua`, `check_mod` PASS, offline static i state, build przy wyłączonej grze. Na końcu wpisy w `decyzje_i_zmiany.md`, `docs/projekt_progresji.md`, lista do sprawdzenia w grze (z U10, U12, U16).

## 9. Wzorce vanilli (sprawdzone 2026-12-03)
Ścieżki skrócone: `S` = Shared/Public/Shared, `SD` = Shared/Public/SharedDev, `GD` = Gustav/Public/GustavDev, `GX` = GustavX/Public/GustavX (`…/Stats/Generated/Data/`).

| Mechanizm | Wzorzec | Uwaga |
|---|---|---|
| Widoczna pasywka zmienia tooltip spella | `S Passive.txt:1038-1044` `MageHandLegerdemain`: `UnlockSpellVariant(SpellId('Target_MageHand'),ModifyTooltipDescription())` | co dokładnie pokazuje tooltip: próba |
| Pasywka zmienia efekt spella (`IF(HasPassive)` w funktorach) | `GD Spell_Target.txt:6251` (`IF(HasPassive('MageHandLegerdemain', context.Source)):Summon`) | ta sama para co wyżej |
| Wykluczające się `DealDamage` zależnie od pasywki | `SD Spell_Projectile.txt:2350`, `:2374`, `:2560` (`IF(not HasPassive('PrimalStrike',…)):DealDamage(…)`; `IF(HasPassive(…)):DealDamage(…,Magical)`) | wzorzec dla Gwoździa 2k8/3k8/4k8 |
| `UnlockSpellVariant` z kosztem w pasywce | `S Passive.txt:1082`, `:1096`, `:1145` (metamagia) | |
| `ModifyAreaRadius` | `GD Status_BOOST.txt:11892` (`ModifyAreaRadius(AdditiveBase,…)`) | opcja dla Przetasowania II |
| `TooltipDamageList` z `IF` | **brak w vanilli** | tooltip pokazuje kość rangi I |
| `HasPassive` w `RequirementConditions` spella | **brak w vanilli** | ryzyko: Mignięcie, Żar i zguba; sprawdza próba |
| Wariant kontenera zablokowany warunkiem | **brak w vanilli** | ryzyko: Żar i zguba; sprawdza próba |
| Animacje A (wszystkie 15 wpisów istnieją) | `S Spell_Projectile.txt:402` EnsnaringStrike, `:594` HamstringShot, `:2295` ArrowOfFire; `GX Spell_Projectile.txt:68` BurstingArrow, `:112` EnfeeblingArrow, `:136` GraspingArrow, `:160` SeekingArrow; `GX Spell_Zone.txt:1` PiercingArrow; `GX Spell_Shout.txt:31` Bladesong; `S Spell_Shout.txt:4760` SongOfRest; `SD Spell_Target.txt:3254` Countercharm, `:4623` ShadowStrike_Instant, `:10691` ShadowStep; `SD Spell_Shout.txt:945` HideInPlainSight; `SD Spell_Projectile.txt:191` DreadAmbusher | pola (`SpellAnimation`, efekty, `Trajectories`, dziedziczenie `using`) przepisuje pakiet danych z plikiem i linią |

Wniosek dla próby: oprócz tooltipu sprawdza też dwa mechanizmy bez wzorca w vanilli (`HasPassive` w `RequirementConditions` i zablokowany wariant kontenera).
