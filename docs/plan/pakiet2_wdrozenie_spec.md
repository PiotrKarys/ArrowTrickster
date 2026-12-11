# Pakiet 2 — specyfikacja wdrożenia (Korozja, Porażenie, Okaleczenie, koszty wariantów, Prestiż, odporność)

Autor specyfikacji: agent Opus (plan, tylko odczyt), 2026-12-11; zapis: główna sesja. Branch `update/nowe-doty`, po zmianie Kurtyny→Oklaski z 2026-12-11 (już w drzewie). Numery linii: stan z 2026-12-11; gdy się przesuną, szukaj po nazwie wpisu / funkcji / id testu.

Skróty: `ST` = `tools/stats_src`; `LUA` = `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua`; `LOC` = `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/Localization`; `VAN` = `C:/Users/piotr/Documents/BG3Mods/BG3Tools/Multitool/UnpackedData/Shared/Public/Shared/Stats/Generated/Data` (tylko odczyt); `KHN` = `.../UnpackedData/Shared/Mods/Shared/Scripts/thoth/helpers/CommonConditions.khn`.

Zasady: po każdym kroku `python -I tools/check_mod.py`, od kroku 6 też `run_tests.py static` i `state`. Subagent: bez commit/push, `build.ps1`, mostu. Nazwy PL jak w grze (z loca): Rozdanie, Deszcz sztuczek, Gwóźdź programu, Przebicie, Seria, Prestiż, Ukłon, Bis, Oklaski, Krwawienie, Zatrucie, Rozżarzenie, Zguba, Korozja, Porażenie, Okaleczenie.

## 0. Decyzje wejściowe (decyzje_i_zmiany.md 2026-12-10/11)

| Nr | Decyzja |
|---|---|
| 5A | Korozja: kości 1k4/1k4/2k4/2k4/3k4, KP −1/−1/−2/−2/−3 |
| 6 | Porażenie: k6, liczba kości = stopień (1k6–5k6) |
| 7A | Koszty: Rozdanie z Korozją 1, Rozdanie z Porażeniem 2, Deszcz sztuczek z Porażeniem 3 |
| 8A | Rzut na upuszczenie broni raz na cel przy jednym użyciu skilla |
| 9A | Pula Przebicia: 5 rodzin DoT, bez Zguby |
| 10A | Ukłon zeruje cały koszt, także dopłatę wariantu |
| — | Okaleczenie: −50% ruchu, 1 tura (z Bisem 2), ponowne nałożenie przedłuża; nakładają Gwóźdź programu i Przebicie; nie liczy się do Prestiżu |
| — | Prestiż: 3 różne rodziny z 5 DoT; Zguba i Okaleczenie się nie liczą |
| — | Porażenie: rzut obronny, porażka → DISARM; cel bez broni → utrudnienie w testach ataku 1 turę; bez blokady reakcji |
| — | Nowe rodziny w losowych pulach |
| — | Odzysk Trika przy 100% odporności: po próbie technicznej (krok 11) |

**DO DECYZJI autora** (wykonawca stosuje domyślną i zostawia `// DO POTWIERDZENIA`; odpowiedzi autora — sekcja „Decyzje D” na końcu):
- D1. Zniżka w cieniu dla kosztu 3: domyślnie cień −1, min 1 (Rozdanie z Porażeniem 2→1, Deszcz z Porażeniem 3→2).
- D2. Zdany rzut Porażenia: domyślnie brak efektu.
- D3. Okaleczenie bez k20: domyślnie zawsze, gdy trafienie przeszło.
- D4. Prestiż nie zdejmuje Okaleczenia; Zgubę zdejmuje jak dotąd (ale Zguba nie liczy się do progu).
- D5. Priorytet przenoszenia w Serii: CORROSION 5, SHOCK 6.
- D6. Oklaski przy zabiciu celu z samym Okaleczeniem: liczy się jako własny efekt (AT_MAIMED w `moj_debuff`).
- D7. Seria i Porażenie: Seria przenosi SHOCK jak każdą rodzinę z priorytetem; rzut obronny raz na cel.
- D8 (główna sesja). Przebicie nakłada Okaleczenie tylko przy porażce rzutu (razem z Powaleniem) — domyślnie tak.
- D9 (główna sesja). Rzut obronny Porażenia na Kondycję (jak Heat Metal), ST 8 + biegłość + mod. Charyzmy strzelca — domyślnie tak.

## 1. Fakty wzorcowe (sprawdzone przez planistę)

Vanilla:
- Heat Metal `VAN/Spell_Target.txt:4814`: :4822 `SpellRoll "HeatMetalInitialCheck(Ability.Constitution, SourceSpellDC())"`, :4823 `SpellSuccess "ApplyStatus(DISARM,100,0)"`, :4824 `SpellFail "ApplyStatus(HEAT_METAL_DISADVANTAGE,100,1)"`.
- `KHN:649` HeatMetalInitialCheck: bez broni → false (gałąź Fail). `KHN:755` `HasWeaponInMainHand()` = `WieldingWeapon('Melee') | WieldingWeapon('Ammunition')`.
- Warunek broni w funktorze: `VAN/Spell_Zone.txt:208` (Zone_Fear): `ApplyStatus(FEARED,100,2);IF(HasWeaponInMainHand()):ApplyStatus(DISARM,100,1)`; `VAN/Spell_Target.txt:1155` (Target_HinderingSmash): `IF(Character() and HasWeaponInMainHand() and not SavingThrow(...)):ApplyStatus(...)`.
- SavingThrow w statusie z `context.Source`: `VAN/Status_BOOST.txt:3310` (HORRIFIC_VISAGE): `OnApplyFunctors "IF(not SavingThrow(Ability.Intelligence, CalculateSpellDC(..., GetSummoner(context.Source)))):DealDamage(...)"`; prostszy :7669 `IF(not SavingThrow(Ability.Constitution,10)):ApplyStatus(POISONED,100,10)`.
- `DISARM` `VAN/Status_BOOST.txt:63` (`OnApplyFunctors "DisarmWeapon()"`); `HEAT_METAL_DISADVANTAGE` :3023 (`TickType StartTurn`, `Boosts "Disadvantage(AttackRoll);Disadvantage(AllAbilities)"`).
- Koszt per wariant w kontenerze: `VAN/Spell_Shout.txt` Shout_CreateSpellSlot :474 (SorceryPoint:2 :488), `_1` :496/:506, `_2` :509/:516 (SorceryPoint:3), `_3` :522/:529 (SorceryPoint:5).
- Osiris `StatusAttemptFailed(char,status,causee,storyActionID)`: `Gustav/Mods/GustavDev/Story/RawFiles/Goals/Act2_SCL_ShadowCurse.txt:945`.
- PL loca vanilli: DISARM = „Rozbrojenie”; HEAT_METAL_DISADVANTAGE = „Rozgrzanie metalu: Utrudnienie”; zwrot `<LSTag Tooltip="Disadvantage">utrudnienie</LSTag> w <LSTag Tooltip="AttackRoll">testach ataku</LSTag>`.

Repo: ikony `AT_Icon_Lacerating_Corrosion`, `AT_Icon_Lacerating_Shock`, `AT_Icon_Maimed`, `AT_Icon_Volley_Shock` są w atlasie `Public/*/GUI/AT_Icons.lsx`; PNG w `art/icons/` nieśledzone (do gita przy commicie autora).

## Krok 1. Klucze balansu i walidator (`tools/balans.json`, `tools/gen_registry.py`)
1. `balans.json`, z komentarzami w stylu pliku:
   - `_kosci_i_czasy` (obok `DOT_DIE`): `DOT_DIE_CORROSION: 4`; `DOT_DICE_CORROSION: [1,1,2,2,3]`; `CORROSION_AC_PENALTY: [1,1,2,2,3]` (dodatnie, minus w statach); `DOT_DIE_SHOCK: 6`; `MAIMED_SLOW_PERCENT: 50` (osobny od `AIMED_SLOW_PERCENT`, który dotyczy AT_AIMED_SLOWED); `SHOCK_SAVE_DC_BASE: 8` (wzór ST z `ST/Spell_Zone.txt:20`); `SHOCK_DISADV_TURNS: 1`.
   - `_koszty`: `COST_LACERATING_SHOCK: 2`, `COST_VOLLEY_SHOCK: 3`. Rozdanie z Korozją = istniejący `COST_LACERATING`.
   - NIE dodawaj `MAIMED_TURNS` (czas daje kubek `CUP_ADD_TURNS`/`_BIS`; nieużywany klucz = FAIL w check_mod ok. :1318).
2. `gen_registry.py`: klucze do `BALANCE_INTS` (ok. :78–105), listy do `BALANCE_INT_LISTS` (:107–110); `validate_balance` (:124): listy długości 5, wartości ≥1, niemalejące; `DOT_DIE_*` ∈ {4,6,8,10,12}; `MAIMED_SLOW_PERCENT` ∈ [1,99]; `COST_LACERATING_SHOCK`, `COST_VOLLEY_SHOCK` ∈ {1,2,3}.
3. PASS: generator przechodzi; check_mod może zgłaszać tylko „nieużywany klucz” do kroków 2–4 (kroki 1–4 w jednej serii).

## Krok 2. Statusy (`ST/Status_BOOST.txt`)
1. Usuń komentarz o „uśpionych rodzinach” (ok. :225).
2. AT_CORROSION_I–V: TickFunctors, DescriptionParams, TooltipDamage → `DealDamage({{IDX:DOT_DICE_CORROSION:N}}d{{VAL:DOT_DIE_CORROSION}},Acid)` (N=1..5). Jeśli makra `IDX` nie ma w `expand` (`gen_registry.py` ok. :192–232), dodaj: `{{IDX:KLUCZ:n}}` = element n (od 1). Boosts: literały `AC(-1/-1/-2/-2/-3)` → `AC(-{{IDX:CORROSION_AC_PENALTY:N}})`. Reszta bez zmian.
3. AT_SHOCK_I–V: `{{VAL:DOT_DIE}}` → `{{VAL:DOT_DIE_SHOCK}}` (liczba kości N zostaje).
4. `AT_DETO_TICK_CORROSION_1..20` → `{{VAL:DOT_DIE_CORROSION}}`; `AT_DETO_TICK_SHOCK_1..20` → `{{VAL:DOT_DIE_SHOCK}}` (liczbę kości tiku liczy PlanTicks, krok 7).
5. AT_MAIMED: `ActionResourceMultiplier(Movement,{{VAL:MAIMED_SLOW_PERCENT}},0)`; dodaj `StackType "Overwrite"` (czas ustawia Lua). VERIFY G1: czy status bez TickType schodzi jak DoT-y; w razie potrzeby `TickType "StartTurn"` (wzór HEAT_METAL_DISADVANTAGE).
6. Statusy zadań (wzór AT_DREQ_BLEED, AT_VREQ_*): `AT_DREQ_SHOCK` (`using "AT_DREQ_BLEED"`; AT_DREQ_CORROSION już jest), `AT_VREQ_SHOCK` (`using "AT_DREQ_BLEED"`), `AT_MAIM_REQ` (wzór AT_PIERCE_REQ, czas 0, flagi pomocnicze).
7. Porażenie:
```
new entry "AT_SHOCK_SAVE"            // pomocniczy; naklada Lua (Mechanics/Shock.lua), zrodlo = strzelec
type "StatusData"
data "StatusType" "BOOST"
using "AT_DREQ_BLEED"
data "OnApplyFunctors" "IF(not SavingThrow(Ability.Constitution,{{VAL:SHOCK_SAVE_DC_BASE}}+context.Source.ProficiencyBonus+GetModifier(context.Source.Charisma))):ApplyStatus(AT_SHOCK_FAILED,100,0)"

new entry "AT_SHOCK_FAILED"          // pomocniczy
type "StatusData"
data "StatusType" "BOOST"
using "AT_DREQ_BLEED"
data "OnApplyFunctors" "IF(HasWeaponInMainHand()):ApplyStatus(DISARM,100,0);IF(not HasWeaponInMainHand()):ApplyStatus(AT_SHOCK_DISADV,100,{{VAL:SHOCK_DISADV_TURNS}})"

new entry "AT_SHOCK_DISADV"          // widoczny; wzor HEAT_METAL_DISADVANTAGE VAN/Status_BOOST.txt:3023
type "StatusData"
data "StatusType" "BOOST"
data "DisplayName" "<nowy uchwyt>;1"
data "Description" "<nowy uchwyt>;1"
data "Icon" "AT_Icon_Lacerating_Shock"
data "TickType" "StartTurn"
data "Boosts" "Disadvantage(AttackRoll)"
data "StackId" "AT_SHOCK_DISADV"
data "StatusGroups" "SG_Condition"
```
   DISARM z czasem 0 jak Heat Metal. VERIFY G2: rzut z OnApplyFunctors widać w dzienniku, `context.Source` = strzelec (status nakładany z Lua z podanym źródłem, wzór HORRIFIC_VISAGE). Zapas, gdyby `context.Source` było puste: rzut po stronie Lua (własny k20 z `DebuffRoll`) i od razu AT_SHOCK_FAILED. Zweryfikuj przed użyciem składnię `context.Source.ProficiencyBonus` / `GetModifier(context.Source.Charisma)` we vanilli (grep `Status_BOOST.txt`, `Spell_*.txt`); jeśli inna, użyj składni z vanilli i podaj plik:linia.
8. PASS: generator; brak `{{` w Public; Korozja III ma `2d4` i `AC(-2)`; SHOCK_V ma `5d6`.

## Krok 3. Rejestr (`tools/at_registry.json`)
1. `rodziny_debuffow`: `{"id":"CORROSION","poziomy":["AT_CORROSION_I",…,"AT_CORROSION_V"],"dot":"Acid","split_priorytet":5}`, `{"id":"SHOCK",…,"dot":"Lightning","split_priorytet":6}`, `{"id":"MAIMED","poziomy":["AT_MAIMED"],"poza_prestizem":true}` (bez dot i priorytetu). Opisz flagę `poza_prestizem` w `_flagi`.
2. `statuses`: `moj_debuff` dla CORROSION I–V, SHOCK I–V, AT_MAIMED; AT_SHOCK_DISADV `moj_debuff: false`.
3. `zadania_debuffow`: `AT_DREQ_CORROSION`→`["CORROSION"]`, `AT_DREQ_SHOCK`→`["SHOCK"]`, `AT_VREQ_SHOCK`→`["SHOCK"]`.
4. `spells`: AT_Lacerating `warianty` = `AT_Lacerating_Bleed;Poison;Burn;Corrosion;Shock;Bane`; AT_Volley `warianty` = `BloodMist;Rot;Embers;Shock`. Nowe pole `koszt_wariantow`: AT_Lacerating `{"AT_Lacerating_Shock":"ActionPoint:1;AT_Tricks:{{VAL:COST_LACERATING_SHOCK}}"}`, AT_Volley `{"AT_Volley_Shock":"ActionPoint:1;AT_Tricks:{{VAL:COST_VOLLEY_SHOCK}}"}` (sprawdź, jak zapisany jest koszt rodzica, i użyj tego samego formatu). Opisz pole w `_flagi`.

## Krok 4. Generator: koszt per wariant, lista QUICK_T3 (`tools/gen_registry.py`)
1. `load_registry`: rozwijaj makra w `koszt_wariantow[*]`.
2. `expand`: `{{COST:X}}` najpierw w `koszt_wariantow`; gdy X jest wariantem bez nadpisania → koszt rodzica; potem obecna ścieżka.
3. `tricks_cost_of(name)`: wariant z nadpisaniem → `tricks_cost` z kosztu wariantu; inaczej koszt rodzica.
4. `lists()`: filtry kosztu (QUICK_T1/T2/TRICKS) per nazwa (rodzic i każdy wariant osobno); nowa `QUICK_T3` (koszt 3, kosztuje akcję), definicja jak QUICK_T2 z `koszt_trikow: 3`.
5. `gen_lua`: emituj `koszt_wariantow` i `R.variantTricks = {AT_Lacerating_Shock=2, AT_Volley_Shock=3}` (z balansu).
6. `Core/Util.lua`: `U.TricksCost(name)` = `R.variantTricks[name]` albo `koszt_trikow` rodzica (po `warianty`). Grep `koszt_trikow` w `LUA/` (poza Registry i testami): odczyty kosztu po nazwie wariantu → `U.TricksCost`.
7. `check_requests`: bez zmian; nowe warianty mają po jednym zadaniu.
8. PASS: `QUICK_T3 = {AT_Volley_Shock}`; QUICK_T2 zawiera AT_Lacerating_Shock; QUICK_T1 zawiera AT_Lacerating_Corrosion; TRICKS ma wszystkie 3.

## Krok 5. Staty skilli, kontenery, warstwy kosztu
1. `ST/Spell_Projectile.txt`: `AT_Lacerating_Corrosion` i `AT_Lacerating_Shock` na wzór AT_Lacerating_Burn: `SpellSuccess "ApplyStatus(AT_MOC_EV,100,0);DealDamage({{VAL:DMG_LACERATING}});ExecuteWeaponFunctors(MainHand);ApplyStatus(AT_DREQ_CORROSION|SHOCK,100,0)"` (skopiuj dokładnie SpellSuccess z Burn, podmień tylko DREQ), `TooltipStatusApply` I stopnia, ikony, nowe uchwyty. AT_Lacerating_Shock: `UseCosts "{{COST:AT_Lacerating_Shock}}"` i `DualWieldingUseCosts` tak samo (wzór `VAN/Spell_Shout.txt:516`). Kontener AT_Lacerating: `ContainerSpells` w kolejności rejestru.
2. `ST/Spell_Target.txt`: `AT_Volley_Shock` na wzór AT_Volley_Embers, SpellSuccess kończy się `ApplyStatus(AT_VREQ_SHOCK,100,0)`, ikona `AT_Icon_Volley_Shock`, `UseCosts`/`DualWieldingUseCosts` `{{COST:AT_Volley_Shock}}`; dopisz do kontenera.
3. Okaleczenie: na końcu SpellSuccess AT_Aimed, AT_Aimed_II, AT_Aimed_III dopisz `;ApplyStatus(AT_MAIM_REQ,100,0)`. AT_Piercing_I (`ST/Spell_Zone.txt`): w gałęzi porażki rzutu celu (tam gdzie AT_PRONE, D8). Sprawdź warianty `using "AT_Piercing`.
4. Cień (D1), `ST/Status_BOOST.txt`: `AT_IN_SHADOW` — człon dla `{{SPELLID_OR:QUICK_T3}}` z `ModifyUseCosts(Replace,AT_Tricks,2,0,AT_Tricks)` (pełna składnia jak człon T2); `AT_QUICK_COST_0`/`AT_QUICK_SHADOW_0` — klauzula T3 Replace 2 obok T2 Replace 1; komentarz o QUICK_T3. Pozostałe progi idą z list. Ukłon (Replace 0) bez zmian (10A).
5. PASS: w Public AT_Lacerating_Shock `UseCosts "ActionPoint:1;AT_Tricks:2"`, AT_Volley_Shock `...:3`; AT_IN_SHADOW zawiera AT_Volley_Shock z Replace 2.

## Krok 6. check_mod (`tools/check_mod.py`)
1. `_LIGHT`: `AT_(?:BLEEDING|POISONED|BURNING|CORROSION|SHOCK)_(?:I|II|III|IV|V)|AT_BANE_I{1,2}|AT_MAIMED|AT_SHOCK_DISADV`.
2. `HELPER_STATUS_RE`: + `AT_SHOCK_SAVE`, `AT_SHOCK_FAILED`, `AT_MAIM_REQ`.
3. `_rules_errors`: T1|T2|T3 == QUICK, rozłączne parami; `set(_ids(AT_IN_SHADOW)) == t2 | t3`.
4. `_mechanics_errors`: każdy wariant z `koszt_wariantow` ma w danych `UseCosts` = koszt z rejestru; wariant bez nadpisania nie ma innego `UseCosts` niż rodzic.
5. OWNS_DATA: wykrywacze `ShockDisarm` (dane zawierają `AT_SHOCK_SAVE`), `Maimed` (`AT_MAIM_REQ`).
6. Literały: wykrywaj `AC\(-?\d+\)` i `ActionResourceMultiplier\(Movement,\d+` we wpisach AT_* (bez wyjątków).
7. PASS: 0 FAIL.

## Krok 7. Lua
1. `Mechanics/Detonator.lua`: komentarz (5 rodzin; Zguba i Okaleczenie poza progiem); `M.TICK_FAM` + `CORROSION="CORROSION", SHOCK="SHOCK"`; `M.DOTS` kości: Korozja z `R.balance.DOT_DICE_CORROSION[i]`, inne `i`; Ready liczy tylko rodziny z `f.dot`; rodziny `poza_prestizem` pomijane w GROUPS i w M.MINE (OnHit) — Okaleczenie zostaje po Prestiżu (D4), Zguba zdejmowana jak dotąd; sprawdź, że statusy spoza rodzin (np. AT_PRONE) nie liczą się do progu; PlanTicks: suma kości Korozji z listy.
2. `Mechanics/Piercing.lua` `M.FAMS` = rodziny z `f.dot` (9A).
3. Nowy `Mechanics/Shock.lua` (`-- OWNS: ShockDisarm`, leaf): `M.Try(src, tgt, key)` — znacznik `done[key..":"..tgt]`, potem `ApplyStatus(tgt, "AT_SHOCK_SAVE", 0, 1, src)`; jeden `key` na rzucenie (8A); czyszczenie na TurnEnded albo po 1 s. Wołane po udanym nałożeniu stopnia SHOCK z: `DebuffRoll.OnRequest` (key = id zadania), `Volley.cupShot` (key = id planu; nadaj w Plan, jeśli brak), Piercing i Splitting. Sprawdź, czy `DR.RollAndApply` zwraca wynik nałożenia; jeśli nie, dodaj. `BootstrapServer.lua`: require po DebuffRoll.
4. Nowy `Mechanics/Maimed.lua` (`-- OWNS: Maimed`): listener AT_MAIM_REQ (wzór Piercing), `DR.RollAndApply(causee, obj, {"MAIMED"}, {noRoll=true, why="maimed"})` (D3); kubek dla maxLevel 1: nowe nałożenie `CUP_ADD_TURNS` (Bis `_BIS`), ponowne +tura, limit `CUP_MAX_TURNS`. Require po Piercing. Listenery silnika tylko w `Core/Events.lua`.
5. `Mechanics/Volley.lua` PAIRS: + pojedyncza `{"SHOCK"}`.
6. `Mechanics/Splitting.lua`: bez zmian (priorytety z rejestru; MAIMED się nie przenosi).
7. `Core/Events.lua`: `StatusAttemptFailed = 4` (na krok 11).
8. PASS: static/state bez nowych FAIL poza testami poprawianymi w kroku 8.

## Krok 8. Testy offline
1. Istniejące: `Tests/Cases/ExtraCases.lua` (liczba rodzin = 5 z dot; GROUPS bez `poza_prestizem`; READY bez BANE; DOTS.REGISTRY kość Korozji z listy; DOTS.N 25; AUDIT „4 plany Salwy”; S.EXTRA.REG.LISTS koszt per nazwa, QUICK_T3, rozłączność; S.EXTRA.STATS.VARIANTS koszt = `koszt_wariantow[v] or sp.koszt`); `DebuffRollCases.lua` `want` + CORROSION=5, SHOCK=5, MAIMED=1; `P3P4P5Cases.lua` liczności rodzin + test QUICK_T3.
2. Nowe state: CUP.MAIMED, SHOCK.ONCE (3 strzały, jeden key → 1× AT_SHOCK_SAVE; dwa rzucenia → 2×), DETO.CORROSION (Korozja III przez 3 tury → 6k4), DETO.READY (Bleed+Bane+Maimed nie; Bleed+Corrosion+Shock tak), PIERCING.POOL, COST.VARIANT.
3. Narzędzia: `tools/offline/scen.lua` (`S.cost` z `koszt_wariantow`/rodzica), `fuzz.lua` (VARFAM + nowe warianty; FAMS bez `poza_prestizem`; koszt wariantu), `balans_v7.lua` (LAC_FAM + CORROSION/SHOCK; koszt wariantu).
4. Scenariusz `tools/offline/scenariusze/10_porazenie_koszty.lua` (wzór `06_powtorka_i_doplaty.lua`): koszty 2/3/1, z Szybkimi +Q[1], po Ukłonie 0, w cieniu 1/2.
5. `run_scenarios.py --baseline`, potem `--save` tylko dla zamierzonych zmian.
6. PASS: static/state 0 FAIL, scenariusze 0 FAIL, fuzz 400/seed 1 0 FAIL; liczby do `docs/STAN_PROJEKTU.md`.

## Krok 9. Loca EN/PL, `tools/balans_loca.json`
1. Nowe uchwyty: „Rozdanie: Korozja”, „Rozdanie: Porażenie”, „Deszcz sztuczek: Porażenie” (EN wg istniejących nazw wariantów). Opisy wg istniejących wariantów; Porażenie: „Cel wykonuje rzut obronny na Kondycję; porażka: upuszcza broń, a bez broni ma utrudnienie w testach ataku przez [n] turę.” AT_SHOCK_DISADV: „Porażenie: Utrudnienie” / „Shock: Disadvantage”, opis ze zwrotem z loca vanilli.
2. Opisy Korozji I–V: kara KP jako parametr powiązany z `CORROSION_AC_PENALTY[n]`. AT_MAIMED: „50%” powiązane z `MAIMED_SLOW_PERCENT`.
3. Aktualizacje: Detonator (5 rodzin, „co najmniej trzema różnymi”, Zguba się nie liczy), AT_DETONABLE, Przebicie (losowe z 5 rodzin; przy porażce rzutu także Okaleczenie), Gwóźdź programu I–III („nakłada Okaleczenie”), Rozdanie i Deszcz (liczba wariantów), Bis (przedłuża też Okaleczenie).
4. EN i PL, podnieś `version`. PASS: sekcje loca w check_mod bez FAIL; w PL brak literałów powiązanych kluczami.

## Krok 10. Dokumenty sprawdzane przez check_mod
README (warianty Rozdania, rodziny), `Arrow_Trickster_koncept_v6.md` (Rozdanie z kosztami `COST_LACERATING_SHOCK`, Prestiż 3 z 5, rodziny, Deszcz 4. wariant `COST_VOLLEY_SHOCK`, Okaleczenie przy Gwoździu i Przebiciu), `docs/projekt_progresji.md`, `docs/CHECKLISTA_TESTU_GRA.md` (+ VERIFY G1–G7), `docs/STAN_PROJEKTU.md`, `docs/zasady/01_ODRZUCONE_I_OTWARTE.md` (zamknij Przebicie 9A; Seria = D7).

## Krok 11 (po próbie technicznej). Odzysk Trika przy 100% odporności
Próba (autor w grze): tymczasowy log `StatusAttemptFailed` w `Events.lua`; manekin odporny na SG_Poisoned + Rozdanie: Zatrucie — (a) zdarzenie dla AT_POISONED_I z causee = strzelec, (b) brak zdarzenia przy przegranym k20, (c) gdzie w encji lista odporności. To samo dla DISARM. Wdrożenie po pozytywnej próbie (osobny commit): znacznik próby w `DebuffRoll.RollAndApply`; `StatusAttemptFailed` dla `moj_debuff` od strzelca po udanym k20 → zwrot `U.TricksCost(spell)` raz na użycie, klucz `TRICKS_IMMUNE_REFUND`; test state. Próba negatywna → wpis w `01_ODRZUCONE_I_OTWARTE.md`.

## VERIFY w grze
- G1 AT_MAIMED: ruch −50%, schodzi po 1 turze (Bis 2), ponowne przedłuża; czy potrzebny TickType.
- G2 Porażenie: rzut na Kondycję w dzienniku, ST = 8 + biegłość + Cha strzelca; porażka z bronią → upuszczona; bez broni → AT_SHOCK_DISADV 1 tura; zdany → nic.
- G3 Deszcz z Porażeniem: 3 strzały w ten sam cel → jeden rzut.
- G4 Koszty na pasku: 1/2/3; Szybkie + dopłata; Ukłon 0; cień 1/2.
- G5 Prestiż: Krwawienie+Zguba+Okaleczenie niedostępny; Krwawienie+Korozja+Porażenie dostępny; tiki Korozji III 2k4/turę; Okaleczenie zostaje.
- G6 Korozja: KP −1/−1/−2/−2/−3, kwas.
- G7 Przebicie: przy porażce rzutu Powalenie i Okaleczenie, losowa rodzina z 5.

## Kolejność
Kroki 1–5 w jednej serii; pierwszy zielony check_mod po kroku 6; potem 7, 8, 9, 10. Krok 11 osobno po próbie. Commity tylko na polecenie autora.

## Decyzje D (odpowiedzi autora)
2026-12-11: autor przyjął D1–D9 w wariancie A (domyślne). Rzut Porażenia: wersja zapasowa w Lua, osobny plik, domyślnie wyłączona.
