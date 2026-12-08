# Pakiet 2: rangi II/III + 1 akcja na poz. 10 (projekt, wersja 2, 2026-11-30)

Status: **projekt wersja 2 (2026-11-30). Zgoda na kod 2026-11-30. Zrobione: build 0 (kopia + `AT_ExtraAction`, pkt 8), build 1 (R7, szkielet rang, `AT_Aimed_II`; bez pasywek-znaczników, patrz `decyzje_i_zmiany.md`). Teraz: krótka próba R8 w grze, potem build 2 (Aimed III).**
Źródło: koncept v6 pkt 5 (rangi skilli), pkt 7 (ekonomia akcji), pkt 11 (progresja). Poprzedni pakiet: `docs/projekt_licznik_tury.md` (zamknięty 2026-11-30).
Oznaczenia: **[V]** vanilla (plik:linia w `UnpackedData`), **[M]** mod, **[R]** BG3Reference, **nie wiem** = brak dowodu, wtedy VERIFY i test.

## 1. Zakres (koncept v6 pkt 5 i 7)
| Skill | Ranga II (poz. 6) | Ranga III (poz. 11) |
|---|---|---|
| Lacerating | na cel z **innym** moim debuffem nowy debuff wchodzi od razu na II | przedłuża wszystkie moje debuffy na celu o 1 turę |
| Salwa | pełna Moc (zamiast połowy) | strefa 6 m (zamiast 4 m) + 3. zestaw |
| Echo | powrót 50% (I: 25%) | powrót 75% + wybuch 4 m (75% wszystkim w strefie; Moc pełna na celu głównym, połowa na reszcie); wybuch zastępuje odświeżenie: czyści tylko moje debuffy i tylko na celu głównym |
| Aimed | kości 3k8 (I: 2k8), kara do trafienia 0 (I: −1), nadal unieruchomienie | 4k8, kara 0, zamiast unieruchomienia −50% ruchu do następnej tury |
| Szybka ręka | Ty i sojusznicy w 6 m: +1k4 do testów ataku przez 2 tury | Twój następny skill w tej turze nie liczy się jako powtórzenie dla Showmana |
| Ekonomia | poz. 10: **+1 akcja** (stała) | (poz. 20: +1 akcja, poza pakietem) |

Poza pakietem: Umbral Step i Sentinel (pakiet 3; Aimed III „Umbral Step dozwolony” dotyczy ich), Piercing (pakiet 4, wchodzi od razu na II), Detonator (własne rangi).

## 2. Wspólny mechanizm rang (decyzja autora P2.1: ranga widoczna na skillu)
> **Stan po P2-A (2026-11-30), zastępuje punkty o nadawaniu i zdejmowaniu poniżej:** R8 = NIE (`Osi.RemoveSpell` nie trzyma, gra przebudowuje księgę z progresji). Decyzja autora: ogólne pasywki rang `AT_Ranks_II` (poz. 6) i `AT_Ranks_III` (poz. 11) z `UnlockSpell` spelli rangi; ranga I przez `UnlockSpell` w `AT_X_I`, zdejmowane `PassivesRemoved` (I na 6, `AT_Ranks_II` na 11). Bez pasywek-znaczników `AT_X_II/III` (kolizja nazw ze spellami). Lua tylko raportuje.
**Decyzja autora:** ranga ma być widoczna **na samym skillu**: „Wymierzony strzał II” zastępuje „Wymierzony strzał” (I) automatycznie, a skill niższej rangi znika z paska i księgi.
- **Osobny spell na rangę:** `AT_<Skill>_II`, `AT_<Skill>_III` (dla kontenerów także warianty: `AT_Lacerating_II_Bleed` itd.), `using` spella niższej rangi, własne `DisplayName` („… II”), opis i różnice (kości, Moc, strefa). Dane rangi są wtedy w tooltipie (koniec ryzyka R1 z wersji 1).
- **Nadawanie:** `AddSpells(<lista rangi>)` w `Selectors` poz. 6 i 11 (widać na ekranie awansu; nowe listy i UUID do `uuid_registry.md`, checklista pkt 6).
- **Zdejmowanie niższej rangi:** Lua (`QoL_ProgressionSync` rozszerzony o tabelę rang z rejestru): postać ma `AT_X_II` → `Osi.RemoveSpell(char, AT_X)` (wzorzec [V] Gustav `Goals/Act1_PLA_DyingHyenas.txt:612`; funkcja już jest w [M] QoL_ProgressionSync.lua:125). Przy wczytaniu, awansie i respecu. **R8 (VERIFY):** czy gra nie przywraca spella nadanego progresją poz. 1–5 przy wczytaniu/awansie. Zapas: spelle bazowe nadawane jak Lacerating, przez `UnlockSpell` w pasywce rangi (`AT_X_I` z warunkiem „brak wyższej rangi”, zdejmowana przez Lua), albo pasywka `RemoveSpell` w Boosts (szukam wzorca).
- **Pasek akcji:** nowy spell trafia na pasek tak jak nowy spell z awansu; **nie wiem**, czy na miejsce starego. Test.
- **Pasywki rang** `AT_X_II/III` zostają jako ukryte znaczniki (Lua, warunki `HasPassive`), widoczna jest ranga skilla.
- **Rejestr:** każdy spell rangi to osobny wpis (`ranga`, `zastepuje`), a wszystkie listy (Ace, Szybkie sztuczki, Showman, drabinka, „mój debuff” bez zmian) liczą się z rejestru. Licznik tury: ranga II i I tego samego skilla = **ta sama grupa Showmana** (powtórka).
- **R7, długość pól:** listy SpellId rosną z 17 do ok. 45 nazw (ok. 1 200 znaków). `AT_Ace.StatsFunctors` ma listę 3 razy (dziś 1 988 znaków) → ok. 4 700, **ponad limit 4000**. Rozwiązanie w buildzie 1: zamiast listy nazw jeden warunek wspólny dla wszystkich skilli AT. Opcje: (a) każdy skill AT dostaje `SpellFlags`/`SpellSchool`, którego vanilla nie używa (szukam warunku w stylu `IsSpellOfSchool` / `HasSpellFlag` przy buildzie), (b) rozbicie `AT_Ace` na 3 pasywki (po jednej liście), (c) zwrot Ace w Lua (`OWNS: AceRefund` już przewidziane w `check_mod`). Kolejność wyboru: (a), jeśli jest wzorzec; inaczej (b).
- **Na istniejącym save'ie:** Karlach (AT 13) dostaje rangi II i III (zostaje III), Duergarka (AT 8) rangę II.

## 3. Lacerating II i III (Lua, `Mechanics/DebuffRoll.lua`, OWNS: DebuffRoll)
- **II:** hak już jest: `M.LACERATING_II_PASSIVE = nil -- TODO(autor)` ([M] DebuffRoll.lua:32), funkcja `promote` (:202–208) sprawdza „inny mój debuff na celu”. Build: ustawić `"AT_Lacerating_II"` + pasywka + test state (`Decide` z `promote`).
- **III:** po strzale Laceratinga Lua przedłuża **wszystkie** moje debuffy na celu o 1 turę, także ten z tego strzału (decyzja P2.2), także przy nieudanym rzucie k20 (wtedy przedłuża tylko wcześniejsze; przedłużenie to cecha rangi, nie wynik rzutu): odczyt tur `Osi.GetStatusTurns(obj, status, _Turns)` ([V] Gustav `Goals/Act1_UND_KuoToaGod_Combat.txt:66`), ponowne `ApplyStatus` z `(tury + 1) × 6 s`. **Nie wiem**, jak SE zwraca parametr wyjściowy w Lua (VERIFY, jak `CombatGetGuidFor` w Tempo), ani czy ponowne nałożenie II nie odpala ponownie `OnApplyFunctors` (II zdejmuje I: bez skutku, bo I już nie ma). Zapas: przedłużenie przez `Ext.Entity` (pole czasu statusu, VERIFY).

## 4. Salwa II i III (dane)
- **II, pełna Moc:** `AT_Volley_II_*` mają w `SpellSuccess` `LevelMapValue(AT_Moc)` zamiast `AT_MocHalf` (osobny spell rangi, bez warunku na pasywkę).
- **III, 3. zestaw (decyzja P2.3, wybór agenta):** „Żar i niedola” (EN robocze „Embers and Bane”): **Rozżarzenie + Niedola** (dwie rodziny, których Salwa jeszcze nie używa; Krwawa mgła = krwawienie + spowolnienie, Zgnilizna = zatrucie + odsłonięcie). Przy osobnym spellu na rangę (pkt 2) zestaw jest po prostu wariantem kontenera `AT_Volley_III` (bez blokady przed 11, koniec R5).
- **III, strefa 6 m:** przy osobnym spellu rangi `AreaRadius 6` w `AT_Volley_III_*` zamiast `ModifyAreaRadius` (koniec R2).

## 5. Echo II i III (dane, osobny powrót na rangę)
- Dziś: `AT_ECHO_OWNER` przy wygaśnięciu odpala `UseSpell(AT_Echo_Return,…)` ([M] Status_BOOST.txt:258), powrót 25% (`(MainRangedWeapon/2)/2`).
- **Propozycja:** `AT_Echo_II` / `AT_Echo_III` (osobne spelle rangi) nakładają własny zegar `AT_ECHO_OWNER_II` / `_III`, który odpala własny powrót `AT_Echo_Return_II` (50%) / `_III` (75% + wybuch). Bez warunku na pasywkę (koniec R3). Wersja z jednym zegarem i wyborem w `OnRemoveFunctors`, dla porównania: `IF(RemoveCause(StatusRemoveCause.TimeOut) and HasPassive('AT_Echo_III',context.Source)):UseSpell(AT_Echo_Return_III,…);IF(… and HasPassive('AT_Echo_II') and not HasPassive('AT_Echo_III')):…;IF(… not II):UseSpell(AT_Echo_Return,…)`. Wszystko w danych, licznik tury bez zmian (`wewnetrzny` dla nowych powrotów w rejestrze). Ryzyko R3: `HasPassive(...,context.Source)` w `OnRemoveFunctors` statusu: **nie wiem**, kto jest `context.Source` przy wygaśnięciu (status nakłada strzelec na siebie, więc powinien być strzelcem). Zapas: Lua przy `StatusRemoved(AT_ECHO_OWNER)` (licznik już go słucha) woła `Osi.UseSpell` właściwego powrotu.
- **III, wybuch 4 m:** pole `AreaRadius`/eksplozja wokół celu głównego: wzorzec `CreateExplosion(Projectile_…)` [V] GustavDev `Status_BOOST.txt:5448`; Moc pełna na celu głównym, `AT_MocHalf` na pozostałych; czyszczenie moich debuffów tylko na celu głównym (zamiast odświeżenia). Szczegół techniczny (eksplozja w danych czy w Lua) ustalę przy buildzie po przeszukaniu wzorców; jeśli brak wzorca: Lua (jak skoki Splittinga: statusy obrażeń na celach w 4 m).

## 6. Aimed II i III (pasywki rang + dane)
- **II/III:** `AT_Aimed_II` (3k8) i `AT_Aimed_III` (4k8) jako osobne spelle: kości w `SpellSuccess` i `TooltipDamageList`. Kara −1 rangi I zostaje tylko dla `AT_Aimed` (`AT_Aimed_I` ma `IF(SpellId('AT_Aimed'))`), więc II/III są bez kary bez dodatkowego boosta.
- **III, ruch zamiast unieruchomienia:** `AT_Aimed_III.SpellProperties` = `ApplyStatus(SELF,AT_AIMED_SLOWED,100,1)` zamiast `AT_AIMED_ROOTED`; `AT_AIMED_SLOWED` z −50% ruchu (wzorzec `ActionResourceMultiplier(Movement,…)`: szukam przy buildzie; zapas: `ActionResource(Movement,-…)`).

## 7. Szybka ręka II i III
- **II:** +1k4 do testów ataku przez 2 tury Tobie i sojusznikom w 6 m. Propozycja **Lua** (licznik: `SkillDone` dla `AT_Sleight` + `HasPassive('AT_Sleight_II')`): `ApplyStatus` statusu `AT_SLEIGHT_CHEER` (`RollBonus(Attack,1d4)`, wzorzec [V] GustavDev `Status_BOOST.txt:6405`) na członkach drużyny w 6 m (`U.Distance`, `U.PartyMembers`). Zapas w danych: spell z `AreaRadius 6` i `IF(Ally())`.
- **III (decyzja P2.4, wybór agenta: wariant a):** licznik tury (`Mechanics/TurnCounter.lua`) dostaje znacznik „następny skill nie jest powtórką”, ustawiany przez `AT_Sleight_III`, zużywany przez najbliższy skill w tej turze: powtórka liczy się wtedy **jak nowy skill** (Show +1, premia z Cha, może dać 4. skill i aurę). Wariant (b) „tylko nie zeruje” byłby słabszy i mniej czytelny dla gracza.

## 8. +1 akcja na poz. 10
- Pasywka `AT_ExtraAction` (poz. 10, widoczna): `Boosts` `ActionResource(ActionPoint,1,0)`. Wzorzec [V] GustavDev `Passive.txt:535` (LOW_GithProdigy_UnnaturalGrowth). Interakcja z drabinką: szczebel „akcja” przywraca 1 akcję, nie ponad maksimum (A2 bez zmian).

## 9. Decyzje autora (2026-11-30)
- **P2.1** Ranga widoczna **na skillu**: „X II” zastępuje „X” automatycznie, niższa ranga znika (pkt 2: osobny spell na rangę).
- **P2.2** (wybór agenta) Lacerating III przedłuża **wszystkie** moje debuffy na celu, także z tego strzału; przy nieudanym k20 przedłuża wcześniejsze.
- **P2.3** (wybór agenta) Salwa III, 3. zestaw: **Rozżarzenie + Niedola** („Żar i niedola”, nazwa robocza).
- **P2.4** (wybór agenta) Szybka ręka III: następna powtórka w tej turze liczy się **jak nowy skill** (wariant a).
- **P2.5** (wybór agenta) Ponowne nałożenie II tej samej rodziny: **bez rzutu k20** (odświeżenie czasu, jak ponowne Odsłonięcie); `DebuffRoll.lua:40` `iiRefreshRolls = false`.
- **P2.6** Echo III: Moc na celach pobocznych wybuchu **tylko przy moim debuffie** (połowa Mocy), jak wszędzie.

## 10. Kolejność buildów (tryb pakietowy: build na mechanikę, jeden test w grze na koniec)
0. Kopia drzewa: `backup/pre_pakiet2_<data>/`.
1. **Szkielet rang + listy:** wspólny warunek „skill AT” zamiast list nazw (R7), tabela rang w rejestrze, zamiana spelli w `QoL_ProgressionSync` (zdejmowanie niższej rangi, R8), pasywki-znaczniki `_II`/`_III`, **+1 akcja na 10**. **Próba w grze na jednym skillu (Aimed II)** zaraz po tym buildzie: wyjątek od trybu pakietowego jak P1-A, bo od R8 zależy cała reszta (krótki test, przez most).
2. **Aimed II/III** (kości, ruch III).
3. **Lacerating II/III** (DebuffRoll: promocja II, przedłużenie III, P2.5).
4. **Salwa II/III** (Moc, 6 m, „Żar i niedola”).
5. **Echo II/III** (własne zegary i powroty, wybuch).
6. **Szybka ręka II/III** (aura +1k4, znacznik w liczniku).
7. → **Test zbiorczy P2** (`docs/TESTY_ZBIORCZE.md`, sekcja P2): Karlach (AT 13, rangi III) i Duergarka (AT 8, rangi II); tooltipy nazw i liczb, pasek akcji, dziennik, `AT_WatchLog.json`, most.

Każdy build: `check_mod` PASS (pola < 4000), `gen_registry --verify`, testy offline (atrapa Lua ze statami moda) + `at_test static` przez most, wpis w `decyzje_i_zmiany.md`.

## 11. Ryzyka (VERIFY)
1. **R7** długość list SpellId po dodaniu spelli rang (`AT_Ace.StatsFunctors` ok. 4 700 > 4000): wspólny warunek „skill AT” albo podział (pkt 2).
2. **R8** czy `Osi.RemoveSpell` trwale zdejmuje spell nadany progresją (poz. 1–5), także po wczytaniu i awansie; próba w buildzie 1.
3. **R9** pasek akcji: czy spell wyższej rangi zajmuje miejsce starego.
4. **R3** (tylko przy jednym zegarze Echa) `HasPassive` w `OnRemoveFunctors`; w wersji z osobnymi zegarami nie dotyczy.
5. **R4** `Osi.GetStatusTurns` z parametrem wyjściowym w Lua (Lacerating III).
6. **R6** wybuch Echa III: wzorzec eksplozji wokół celu (dane) albo Lua.
7. Cooldown „raz na turę” (Aimed) i „raz na walkę” (Szybka ręka) przy zamianie spella w trakcie walki: nie dotyczy (zamiana tylko przy awansie i wczytaniu poza walką).
