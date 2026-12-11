# Pakiet 3: Teleportujący strzał, projekt techniczny (jeden skill)

Stan: projekt po decyzjach autora z 2026-12-10 (`docs/plan/pakiet_C_decyzje_2026-12-10.md` §2). Kodu w repo brak.
Decyzje: **jeden spell `AT_Teleporting`** typu Teleportation, bez wariantów, bez kontenera, bez drugiego kroku i bez skalowania. Koszt: akcja + 2 Triki, raz na walkę, cel w zasięgu broni. Przeniesienie **wspólne 12 m** dla każdego celu (`AreaRadius 12`, bez korekty w Lua). Wróg rzuca obronny na Charyzmę (ST 8 + biegłość + Cha); zdany rzut = brak przeniesienia, a limit i Triki przepadają. Bez obrażeń i leczenia. Cel tylko Średni lub mniejszy.
Źródła BV2: `ArrowTrickster_old/.../Spell_Teleportation.txt:9-41`; v1.0: `git show c07af67^:tools/stats_src/Spell_Teleportation.txt`, `…:Mechanics/Teleporting.lua`; U6/U7/U8: `git show c07af67:docs/TEST_2026-12-03_UWAGI.md`.
Skróty: `SD` = `UnpackedData/Shared/Public/SharedDev/Stats/Generated/Data`, `SH` = `UnpackedData/Shared/Public/Shared/Stats/Generated/Data`, `CC` = `UnpackedData/Shared/Mods/Shared/Scripts/thoth/helpers/CommonConditions.khn`, `GOALS` = `UnpackedData/Gustav/Mods/Gustav/Story/RawFiles/Goals`, `HDR` = `BG3Reference/MindWeaver/Mods/MindWeaver_63d2a82d-…/Story/RawFiles/story_header.div`.

## 0. Wnioski

- **Działanie zależy od celu, w jednym rzucie:** najpierw wybór postaci, potem punktu (typ Teleportation jak BV2 i Revivify).
  - **wróg:** rzut obronny, a przy porażce przeniesienie;
  - **żywy sojusznik:** przeniesienie bez rzutu;
  - **martwy lub powalony sojusznik z drużyny:** wskrzeszenie i przeniesienie, jak `Teleportation_Resurrection` (`SH/Spell_Teleportation.txt:1-27`).
- **U6 (sojusznik widział okno rzutu) ma rozwiązanie w vanilli:** `SpellAutoResolveOnAlly(ability, dc, result)` (`CC:618-626`). Funkcja pomija rzut sojusznika: przy `Ally()` zwraca `result` i nie woła `SavingThrow`. Wrogowi zwraca `~SavingThrow`.
  - Vanilla używa jej w jednym spellu na sojusznika i wroga: `Target_EnlargeReduce` (`SH/Spell_Target.txt:4585`), `Target_Light` (`SH/Spell_Target.txt:2680`, `Item() or Dead() or SpellAutoResolveOnAlly(...)`), Careful Spell (`SH/Passive.txt:1082`).
  - v1.0 pokazywało okno, bo `Ally() or not SavingThrow(...)` liczy obie strony.
  - `OriginSpellRoll` ma ten sam typ co `SpellRoll` (`RollConditions`, `Modifiers.txt:351` i `:404`). **VERIFY** w P1.
- **U7 (Teleportation przenosi cel zawsze) to główne ryzyko.** Vanilla ma jednak dokładnie ten wzorzec dla typu Throw: wskazanie istoty, punkt, rzut celu, a zdany rzut **przerywa** przeniesienie.
  - `Throw_Throw`: `ThrowableSpellRoll "ThrowableCheck()"` + flaga `AbortOnSecondarySpellRollFail` (`SH/Spell_Throw.txt:11, 27`).
  - `ThrowableCheck` daje sojusznikowi lub martwemu automatyczny sukces bez rzutu (`CC:1745-1753`).
  - Telekineza ma obie flagi `AbortOnSpellRollFail;AbortOnSecondarySpellRollFail` (`SD/Spell_Throw.txt:27, 43`).
  - Flagi to zwykłe `SpellFlags` (`Structure/Base/ValueLists.txt:1106-1107`), więc w Teleportation powinny się dać wpisać. Czy silnik czyta je przy `OriginSpellRoll`, nie wiadomo. Rozstrzyga próba P1.
  - Wpis w `docs/zasady/00_ZASADY_I_PULAPKI.md:78` („nie da się w danych”) powstał przed sprawdzeniem tej flagi. Do aktualizacji po P1 (główna sesja).
- **Rozmiar:** `TargetSizeEqualOrSmaller(Size.Medium)` (`CC:31-33`; w warunku celu `SH/Spell_Target.txt:8208` `Target_AnimateDead_NPC`, działa też na zwłokach). Lepsze niż tagi `WEIGHT_*` z Dimension Door (`SD/Spell_Teleportation.txt:11`): `ENLARGE` zmienia rozmiar (`ObjectSize(+1)`, `SH/Status_BOOST.txt:2593`), a tagu wagi nie.
- Zasięg: `AreaRadius` w vanilli i modach referencyjnych jest zawsze liczbą (grep: 0 wartości nieliczbowych). Jeden spell ma więc jeden zasięg, dlatego autor wybrał wspólne 12 m.

## 1. Rzut wroga: 3 sposoby w kolejności prób

| # | Sposób | Dowód | Lua | Zaliczone, gdy (P1/P2) |
|---|---|---|---|---|
| **A** (najpierw) | Teleportation + `OriginSpellRoll "SpellAutoResolveOnAlly(...)"` + `SpellFlags ...;AbortOnSpellRollFail;AbortOnSecondarySpellRollFail` | wzorzec Throw/Telekineza wyżej; `SpellAutoResolveOnAlly` `CC:618` | tylko bezpieczny grunt (§3) | wróg po zdanym rzucie **nie zmienia pozycji** (brak `Teleported` dla celu, pozycja ±0,3 m); wróg po porażce przeniesiony; sojusznik bez okna rzutu |
| **B** | jak A, ale `IgnoreTeleport "Yes"` (silnik nie przenosi nikogo, wzorzec `Teleportation_ArcaneGate`, `SD/Spell_Teleportation.txt:97`; pole `Modifiers.txt:319`). `OriginSpellSuccess` nakłada znacznik `AT_TELE_GO`, a Lua przenosi cel na kliknięty punkt (`FindValidPosition` + `TeleportToPosition`, wzór `Detonator.TeleportTo`) | ArcaneGate: tylko punkt jako 1. cel; postać jako 1. cel **niepotwierdzona** | punkt docelowy z `UsingSpellAtPosition` (`HDR:1268`), **VERIFY**, czy przychodzi dla Teleportation; zapas: `SpellCastState` w SE (**VERIFY**) | silnik nie rusza nikogo; Lua dostaje punkt ±0,5 m; wskrzeszenie z `OriginSpellProperties` działa mimo `IgnoreTeleport` |
| **C** (ostatni, **wymaga zgody autora**: to „teleport + cofnięcie” odrzucone wcześniej) | jak A bez flag abort; `OriginSpellFail` nakłada `AT_TELE_RESIST`; Lua cofa cel na **stare współrzędne ze zdarzenia `Teleported`** (`HDR:307`: `OldX/Y/Z`, `_Spell`; użycie `GOALS/Act1_DEN_AdventurersQuest.txt:59`) | U7 padło na braku zapisanej pozycji (`UsingSpellOnTarget`). `Teleported` podaje starą pozycję sam, bez zapisu | cofnięcie `TeleportToPosition(..., LeaveCombat 0, Snap 1)` | cofnięty ≤ 1 s, w walce, bez obrażeń; autor akceptuje mignięcie i U8 (zdjęte statusy także przy zdanym rzucie) |

Odrzucone bez prób:
- typ Throw: pokazuje lot ciała zamiast teleportu, ma obrażenia przy lądowaniu i nie ma oprawy BV2;
- osobny spell Target z punktem: decyzja autora „bez kroków”;
- własny rzut k20 w Lua (`Mechanics/DebuffRoll.lua`): zostaje tylko jako zapas do B, gdyby `OriginSpellRoll` zawiódł mimo `IgnoreTeleport`.

**Kryterium końcowe:** gdy A i B nie przejdą, a autor nie przyjmie C, **przeniesienie wroga usuwamy** (decyzja autora). Z `OriginTargetConditions` wypada wtedy gałąź `Enemy()`, `OriginSpellRoll` znika, a spell działa tylko na sojuszników żywych i martwych.

## 2. Spell (`tools/stats_src/Spell_Teleportation.txt`, nowy)

Szkic dla sposobu A. Oprawę (dźwięki, `SpellAnimation`, `PreviewCursor`, `CastTextEvent`, `WeaponTypes`, `VerbalIntent`, `SpellStyleGroup`, `Sheathing`) przenosimy 1:1 z BV2 `:23-39`. Efekty dostają **nowe** MEI (§6).

```
// Strzal teleportujacy (poz. 9). Jeden spell: wrog = rzut na Charyzme i przeniesienie, zywy sojusznik = przeniesienie,
// martwy/powalony sojusznik z druzyny = wskrzeszenie (Revivify) i przeniesienie. Wzorce: BV2 Spell_Teleportation.txt:9-41,
// SH Spell_Teleportation.txt:1-27 (Teleportation_Resurrection), CC:618 (SpellAutoResolveOnAlly), SH Spell_Throw.txt:27 (abort).
new entry "AT_Teleporting"
type "SpellData"
data "SpellType" "Teleportation"
data "Cooldown" "OncePerCombat"                       // DA Teleportation_DRC_Door:4
data "AIFlags" "CanNotUse"
data "TargetRadius" "RangedMainWeaponRange"           // BV2 / DA :6
data "AreaRadius" "{{VAL:TELE_AREA}}"                 // 12 (decyzja autora), wspolny dla wszystkich celow
data "LineOfSightFlags" "AddSourceHeight"
data "TargetConditions" "CanStand('') and not Character() and not Surface('SurfaceChasm')"   // SD :10; SH Spell_Projectile.txt:1559
data "OriginTargetConditions" "not Self() and Character() and not Grounded() and TargetSizeEqualOrSmaller(Size.Medium) and ((not Dead() and not IsDowned() and (Enemy() or Ally())) or ((Dead() or IsDowned()) and Tagged('PLAYABLE') and not Tagged('BLOCK_RESURRECTION')))"
                                                       // rozmiar CC:31; wskrzeszenie SH :11 (bez PETRIFIED: tylko martwy/powalony)
data "OriginSpellRoll" "SpellAutoResolveOnAlly(Ability.Charisma,{{VAL:TELE_SAVE_DC_BASE}}+context.Source.ProficiencyBonus+GetModifier(context.Source.Charisma),true)"
data "OriginSpellProperties" "IF(not Dead() and not IsDowned()):ApplyStatus(AT_TELE_LIVE,100,1);IF(not HasStatus('AT_TELE_LIVE')):RegainHitPoints(1);IF(not HasStatus('AT_TELE_LIVE')):Resurrect(100,1);IF(not HasStatus('AT_TELE_LIVE')):RestoreResource(Movement,100%,0);IF(not HasStatus('AT_TELE_LIVE')):UseActionResource(ActionPoint,100%,0);IF(not HasStatus('AT_TELE_LIVE')):UseActionResource(BonusActionPoint,100%,0);IF(not HasStatus('AT_TELE_LIVE')):ApplyStatus(RESURRECTING,100,1)"
data "OriginSpellFail" "ApplyStatus(AT_TELE_RESIST,100,1)"   // znacznik dla Lua/dziennika; czy wykona sie przy abort: VERIFY P1
data "TeleportSelf" "No"
data "TeleportSurface" "No"
data "TooltipAttackSave" "Charisma"
data "UseCosts" "{{COST:AT_Teleporting}}"            // ActionPoint:1;AT_Tricks:2
data "SpellFlags" "HasHighGroundRangeExtension;RangeIgnoreVerticalThreshold;CannotTargetItems;Stealth;IgnorePreviouslyPickedEntities;AbortOnSpellRollFail;AbortOnSecondarySpellRollFail;CombatLogSetSingleLineRoll"
data "Icon" "AT_Icon_Teleporting"
data "PrepareEffect" / "CastEffect" / "PositionEffect" / "DisappearEffect"  <nowe MEI>
// + oprawa BV2 :23-39
```

Uwagi do szkicu:
- **Wskrzeszenie w jednym spellu.** Funktory wskrzeszenia vanilli (`SH :10`) zabrałyby żywemu celowi akcję, więc trzeba je zabezpieczyć warunkiem. Zwykły warunek `IF(Dead() or IsDowned())` nie wystarczy: każdy funktor sprawdza `IF` osobno, a po `RegainHitPoints`/`Resurrect` cel przestaje być martwy, więc kolejne funktory by się nie wykonały. Dlatego najpierw znacznik `AT_TELE_LIVE` na **żywych** celach (wróg i sojusznik), a funktory wskrzeszenia biegną tylko bez znacznika. Warunek nie zmienia się w trakcie.
  - `IF(` w `OriginSpellProperties` nie ma w vanilli, ale typ pola to ten sam `StatsFunctors` (`Modifiers.txt:350`). **VERIFY** w P3.
  - Zapas: same funktory bez warunków, bez odbierania akcji; `Resurrect` na żywym nic nie robi, `RegainHitPoints(1)` leczy żywego o 1 PW. Odebranie akcji wskrzeszonemu robi wtedy Lua po zdarzeniu `Resurrected` (`HDR:313`).
- Sposób B: dochodzi `data "IgnoreTeleport" "Yes"`, w `OriginSpellSuccess` `IF(HasStatus('AT_TELE_LIVE')):ApplyStatus(AT_TELE_GO,100,1)` (wskrzeszony też dostaje GO przez osobny warunek), a flagi abort są zbędne.
- Sposób C: flagi abort wypadają.
- Statusy (`Status_BOOST`, techniczne, `DisableCombatlog;DisableOverhead;DisablePortraitIndicator;IgnoreResting`, bez Boosts):
  - `AT_TELE_LIVE` (Lua zdejmuje po rzucie);
  - `AT_TELE_RESIST`;
  - w B także `AT_TELE_GO`.
  - Napisy do dziennika (6 s, `STAGGER_MS`): „przeniesiony”, „odparł”, „brak bezpiecznego miejsca”.

## 3. Lua (`Mechanics/Teleporting.lua`, `-- OWNS: Teleporting`)
Rzut robią dane. Lua pilnuje tylko lądowania.
1. **`Teleported(target, cause, ox, oy, oz, nx, ny, nz, spell)`** (`HDR:307`, nowe w `Core/Events.lua` OSIRIS, arność 9), gdy `spell == AT_Teleporting` (**VERIFY** treść `_Spell`):
   - `IsInDangerousSurfaceFor(nx, ny, nz, target, 0.5, 1)` (`HDR:201`) = 1 → `FindValidPosition(nx, ny, nz, SEARCH, target, 1)` (`HDR:654`, 6. argument `AvoidDangerousSurfaces = 1`; vanilla `GOALS/Act1_HAG_HagLair_Combat.txt:916`);
   - wynik przyjęty, gdy `|vy - ny| <= DY_MAX` (TECH 1,0 m): wtedy `TeleportToPosition(target, vx, vy, vz, "", 0, 0, 0, 0, 1)` (`HDR:595`, `LeaveCombat 0`, `SnapToGround 1`); inaczej zostaje na miejscu z logiem `[AT]`;
   - na koniec: zdjęcie `AT_TELE_LIVE`, wpis `TC.Journal`, napis „przeniesiony”.
   - Zrzutu z wysokości nie ma: teleport stawia cel na gruncie wskazanego punktu (`CanStand`). Dawne D-12 odpada.
2. **Przepaść:** dane blokują punkt (`not Surface('SurfaceChasm')`). Siatka bezpieczeństwa: `EnteredChasm(obj, cause, chasm, fx, fy, fz)` (`HDR:1236`, arność 6) dla celu przeniesionego przez nas w ostatnich `CHASM_MS` (TECH 3000), a wtedy `EnterChasmProcessed(obj, 1)` (`HDR:905`) i `TeleportToPosition(obj, fx, fy, fz, …)`. To wzorzec 1:1 z `GOALS/Act1_FOR_BottomlessWell.txt:683-697`. **VERIFY:** czy listener SE zdąży przed śmiercią.
3. `StatusApplied(AT_TELE_RESIST)` → napis „odparł”, `TC.Journal`, zdjęcie `AT_TELE_LIVE`.
4. Tylko B: `UsingSpellAtPosition` (`HDR:1268`, arność 8) zapisuje punkt; `StatusApplied(AT_TELE_GO)` → walidacja z pkt 1 przed ruchem, potem `TeleportToPosition` i `PlayEffectAtPosition` (`HDR:660`) z nowym zasobem efektu.
5. Tylko C: `AT_TELE_RESIST` + `Teleported` tego celu w oknie 2 s (kolejność dowolna) → `TeleportToPosition(ox, oy, oz)`.
6. Komenda `!at_tele [spot [dist]]` (diagnostyka i P2) na białej liście `Mechanics/Bridge.lua`. Czyste funkcje dla testów state: `M.Accept(v, n)` (DY_MAX), `M.ChasmWindow(t)`, `M.IsOurs(spell)`.

## 4. Próby (`tools/stats_src/AT_PROBE_TELE.txt` + `probe` w rejestrze, `!at_probe give`)
Warunki: build, gra, `!at_bridge on` (autor). Manekiny (`at_spawn`) tylko z `--safe` i po zgodzie autora w czacie. Logi `[AT] probe tele:` dla `UsingSpellOnTarget`, `UsingSpellAtPosition`, `Teleported`, `Resurrected`, `StatusApplied` (z czasem). Wpisy prób usuwa się po próbach.

| Id | Wpisy | Manekiny | Co zrobić | Zaliczone, gdy |
|---|---|---|---|---|
| P1 | `AT_Probe_TeleA_Save` (szkic §2, ST 1: wróg zawsze zdaje), `AT_Probe_TeleA_Fail` (ST 99: zawsze oblewa) | **tak** | po 3 rzuty w manekina; potem towarzysz | Save: manekin się nie rusza (sposób A działa); Fail: przeniesiony ≤ 12 m; towarzysz bez okna rzutu i przeniesiony; zapisać, czy `OriginSpellFail` wykonał się przy przerwaniu i czy koszt oraz limit zeszły |
| P2 | jeśli P1-Save rusza manekina: `AT_Probe_TeleB` (`IgnoreTeleport`) i Lua próby B; potem tryb C (`!at_tele undo on`) na `AT_Probe_TeleA_Save` bez flag | **tak** | jak P1 | B: nikt się nie rusza sam, Lua ma punkt ±0,5 m i przenosi manekina przy porażce. C: cofnięcie ≤ 1 s, manekin w walce |
| P3 | `AT_Probe_TeleA_Fail` | nie (save testowy z martwym i powalonym towarzyszem) | martwy, potem powalony towarzysz | wstaje we wskazanym punkcie z 1 PW, bez akcji; żywy sojusznik w P1 **nie** stracił akcji (`IF` + `AT_TELE_LIVE` działa) |
| P4 | to samo | **tak** | `!at_tele big` nakłada vanillowy `ENLARGE` na manekina | manekin z `ENLARGE` (Duży) nie daje się wybrać, bez niego tak |
| P5 | `!at_tele spot` | nie | stanąć przy ogniu, kwasie i krawędzi przepaści | avoid=1 omija ogień i kwas; `IsInDangerousSurfaceFor` = 1 na nich; przy krawędzi punkt na lądzie, dy < 1 m |
| P6 | `AT_Probe_TeleA_Fail` poza walką + nowe MEI | nie | 2× poza walką, potem wejść w walkę; obejrzeć efekty | zapisać zachowanie `OncePerCombat` poza walką; oprawa jak BV2 |

Kolejność: P5 i P6 bez manekinów, potem P3 (save z martwym towarzyszem), na końcu P1 → P2 → P4 z manekinami w jednej sesji.
Wynik prób:
- P1 zaliczone → sposób A;
- P1 nie, B tak → B;
- B nie → C (tylko po zgodzie autora);
- żaden nie przechodzi → wróg usunięty (§1).

## 5. Pliki
| Plik | Zmiana |
|---|---|
| `tools/at_registry.json` | spell `AT_Teleporting` (poziom 9, `grupa_showmana: "TELEPORT"`, `kosztuje_akcje`, `raz_na_walke`); statusy `AT_TELE_LIVE`, `AT_TELE_RESIST` (+ `AT_TELE_GO` w B), napisy; sekcja `probe` (potem usunąć) |
| `tools/balans.json` | `COST_TELEPORTING = 2`, `TELE_SAVE_DC_BASE = 8`, `TELE_AREA = 12` |
| `tools/stats_src/Spell_Teleportation.txt` (nowy) | §2 |
| `tools/stats_src/Status_BOOST.txt` | statusy i napisy |
| `tools/stats_src/AT_PROBE_TELE.txt` (tymczasowy) | P1-P4 |
| `Public/…/MultiEffectInfos/*.lsx`, `Content/[PAK]_ArrowTrickster/*.lsx`, `Assets/Effects/Effects_Banks/*.lsfx` | 4 nowe MEI i 4 nowe zasoby efektów (kopie oprawy BV2/DA z nowymi UUID, nazwy `AT_VFX_Tele_*`) |
| `Public/…/Lists/SpellLists.lsx`, `Progressions/Progressions.lsx` | lista L9 z `AT_Teleporting`; poz. 9: `AddSpells(<L9>)` |
| `Localization/English/english.xml`, `Polish/polish.xml` | nazwa, opis (3 przypadki celu, 12 m, ST na Charyzmę), 3 napisy: ok. 5 uchwytów (+2 dla prób) |
| `tools/balans_loca.json` | liczby w opisie (12 m, ST, koszt) |
| `Lua/Mechanics/Teleporting.lua` (nowy), `Lua/BootstrapServer.lua` | §3; `Ext.Require` po Vanish |
| `Lua/Core/Events.lua` | OSIRIS: `Teleported = 9`, `EnteredChasm = 6`, `Resurrected = 1` (+ `UsingSpellAtPosition = 8` w B i w próbach) |
| `Lua/Mechanics/Bridge.lua` | `at_tele` na białej liście |
| `Lua/Tests/Cases/TeleportingCases.lua` (nowy), `Tests/Probe.lua` | §7, diagnostyka prób |
| `tools/check_mod.py` | `OWNS_DATA['Teleporting']` (wykrywacz `TeleportToPosition`/`Teleported` w Lua); strażnik U6: `OriginSpellRoll` w `AT_Teleporting` musi zawierać `SpellAutoResolveOnAlly` i nie może mieć gołego `SavingThrow` |
| `uuid_registry.md`, `decyzje_i_zmiany.md`, `docs/projekt_progresji.md`, `docs/zasady/00_ZASADY_I_PULAPKI.md:78` | wpisy (główna sesja) |

## 6. UUID do wygenerowania (nie generowane tutaj)
- 1 × SpellList L9 „AT Arrow Trickster L9 Teleporting Shot” (stare `210246c2-…` z BV2 nie używać).
- 4 × MultiEffectInfo (Prepare, Cast, Position, Disappear) zamiast `2908cce7`, `51159429`, `85f0abae`, `ab17058d` (`uuid_registry.md:83-86`) + nowe UUID węzłów `EffectInfo` (poza rejestrem, `check_mod.py:334`).
- 4 × zasób efektu zamiast `6cf86eaa`, `995a68f2`, `c51188b9`, `4556a22d` (`uuid_registry.md:79-82`).
- Stare MEI `AT_Mark_*`/`AT_Door_*` i ich zasoby usuwa osobny krok porządkowy (decyzja autora).

## 7. Testy
- **static:**
  - jeden spell `AT_Teleporting`, `SpellType Teleportation`, `Cooldown OncePerCombat`, koszt i `AreaRadius` z `R.balance`;
  - `OriginSpellRoll` z `SpellAutoResolveOnAlly` (U6);
  - w A: obie flagi abort;
  - `TargetSizeEqualOrSmaller(Size.Medium)` w `OriginTargetConditions`;
  - L9 w `ProgressionData` poziom 9;
  - brak wpisów `AT_Probe_Tele*` poza sekcją `probe`.
- **state:** `M.Accept` (DY_MAX), okno przepaści, `Teleported` od obcego spella ignorowane, zdjęcie `AT_TELE_LIVE`; w B/C: cykl punkt → ruch / znacznik → cofnięcie.
- **live** (`--safe` po zgodzie autora): `Osi.UseSpell` na towarzyszu (koszt 2 Triki, brak rzutu, pozycja zmieniona); wróg ręcznie (autor), bo rzut i punkt wybiera gracz.
- Offline: scenariusz `tools/offline/scenariusze/teleport.lua` (2 Triki → Tarcza, Showman `TELEPORT`). `check_mod` PASS, offline static PASS.

## 8. Szacunek
- Próby: ok. 3 h agenta (wpisy prób, logi, `!at_tele`), 1 sesja autora (ok. 45 min).
- Wdrożenie (sposób A): staty, rejestr, balans 1,5 h; MEI i efekty 2 h; Lua i Events 2 h; loca 0,5 h; testy i check_mod 2 h. Razem **ok. 1 dnia**.
- Sposób B: +3 h (punkt docelowy, efekty z Lua). Sposób C: +1 h. Usunięcie wroga: −1 h.

## 9. Pytania do autora
1. Sposób C (przeniesienie i natychmiastowe cofnięcie wroga, który zdał rzut, ze zdjęciem jego statusów) jako ostatnia deska ratunku: dopuszczasz go, czy wtedy od razu usuwamy wroga?
