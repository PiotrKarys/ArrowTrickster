# Pakiet 4: Glyph, Piercing, Detonator, Fabled Huntress (projekt, wersja 1, 2026-11-30)

Status: **projekt wersja 5 (2026-11-30): kod buildów 1–8 + poprawki F1–F5, G1–G6. Glyph USUNIĘTY (decyzja autora, F1). Detonator = szybki teleport + cios (F4). Przebijający strzał bez wariantów, losowy debuff, ruch i efekt z DA (F3, G2). Szczegóły i decyzje: `decyzje_i_zmiany.md` (wpisy z 2026-11-30), koncept v6 pkt 5–6, 14.**
Źródło: koncept v6 pkt 4 (przewrócenie), 5 (Glyph, Piercing, Detonator), 6 (Fabled Huntress), 11, 16 (prototyp do poz. 13). Poprzedni: `docs/projekt_pakiet3.md` (kod gotowy bez buildu 9, testy w grze odłożone).
Oznaczenia: **[V]** vanilla (`UnpackedData`, plik:linia), **[R]** BG3Reference (DA = Death Archer), **[M]** nasz mod, **VERIFY** = niepewne, test w grze.

## 1. Zakres
| Element | Poz. | Koszt | Gdzie logika |
|---|---|---|---|
| Fabled Huntress | 12 | pasywka | dane (`ReduceCriticalAttackThreshold(1)`) |
| Piercing Shot II / III | 8 (od razu II) / 11 | akcja + 2 Tricki | dane (strefa-linia, rzut celu na Siłę), debuff bez k20 |
| ~~Glyph of Ominous Hex~~ (usunięty 2026-11-30) | 7 | akcja + 3 Tricki, raz na turę, od 2. rundy | dane (przyzwany obiekt + aura), Lua (runda, +1 tura debuffów, +1 do limitu Detonatora) |
| Detonator I | 11 | 0 Tricków, akcja, raz na turę, bez Szybkich sztuczek | dane (spell, warunki), Lua (liczenie debuffów, obrażenia, czyszczenie, teleport do celu bez powrotu, D3) |

Poza pakietem: Detonator II/III (poz. 15/19, poza prototypem 1–13: D1), build 9 pakietu 3 (czeka na P3-A).

## 2. Fabled Huntress (koncept pkt 6)
`AT_FabledHuntress` (pasywka, `Highlighted`): `Boosts ReduceCriticalAttackThreshold(1)`, wzorzec [V] SharedDev `Passive.txt:2496` `ImprovedCritical` (ten sam boost w DA `DRC_Adapt`, [R] DA `Passive.txt:12`). Bez warunku: każdy atak (F1). Poz. 12. Ikona vanilla `PassiveFeature_ImprovedCritical`.

## 3. Piercing Shot (koncept pkt 5)
- **Kształt:** strefa-linia jak [V] GustavX `Spell_Zone.txt:1` `Zone_ArcaneShot_PiercingArrow` (`SpellType Zone`, `Shape Square`, `Range`, `Base` = szerokość, `FrontOffset`, `WeaponTypes Ammunition`, ruch łuku). Zasięg 20 m. Szerokość: 2 m dla II i III (`Base` jest całkowite, 2,5 niemożliwe; decyzja autora 2026-11-30: III różni się przygwożdżeniem). DA `Zone_DRC_Pierce` ([R] `Spell_Zone.txt:1`) nie jest linią (bez `Shape`), więc wzorcem jest Piercing Arrow.
- **Bez rzutu na trafienie, jeden rzut celu na Siłę:** `SpellRoll "not SavingThrow(Ability.Strength, <ST>)"` (wzorzec Siły: [V] Shared `Spell_Zone.txt:245` `Zone_GustOfWind`); `SpellSuccess` = nieudany rzut celu (efekty), `SpellFail` = udany. **ST = 8 + biegłość + mod Cha:** VERIFY formuły (`SourceSpellDC(…, Ability.Charisma)` w Piercing Arrow ma pierwszy argument 10; zapas: `8+ProficiencyBonus+CharismaModifier` wprost; sprawdzę przy buildzie wzorzec z liczbą).
- **Obrażenia:** sama kość broni każdemu w linii (bez mod Dex, jak Salwa) + pełna Moc na celu z moim debuffem. Udany rzut celu: pełne obrażenia, bez efektów (P2).
- **Debuff przy nieudanym rzucie (bez k20, koncept pkt 4):** 1 lekki debuff z listy Laceratinga: P3 (kontener jak Lacerating albo losowy). II i III: + przewrócenie.
- **Przewrócenie `AT_PRONE`:** własny status (koncept pkt 4: liczy się do Detonatora), `using PRONE` ([V] Shared `Status_KNOCKED_DOWN.txt:1`; czas z aplikacji, wzorzec `ApplyStatus(PRONE,100,1)` [V] Shared `Spell_Target.txt:1076` Trip Attack).
- **III, „leży przez następną turę (traci ruch), wstaje w kolejnej za pół ruchu” (P4, rozstrzygnięte przed buildem 3):** samo „PRONE na 2 tury” tego nie daje, bo vanilla `PRONE` znika, gdy postać ma co najmniej 50% ruchu (`RemoveConditions`, `Status_KNOCKED_DOWN.txt:13`), czyli cel wstaje na początku swojej tury za pół ruchu. Droga: przy III dodatkowy status `AT_PIERCE_PINNED` (`ActionResourceBlock(Movement)`, ten sam boost co [M] `AT_AIMED_ROOTED`, wzorzec [V] `Status_BOOST.txt:4560`) na 1 turę celu. Z zablokowanym ruchem warunek wstawania się nie spełnia: cel leży całą swoją następną turę i traci ruch; w kolejnej wstaje normalnie za pół ruchu. To pełna wersja z konceptu, bez uproszczenia. VERIFY (R4): czy czas 1 obejmuje całą następną turę celu.
- **Rangi:** I nie występuje (koncept: wchodzi od razu na II na poz. 8). `AT_Piercing_II` przez własną pasywkę `AT_PiercingRank_II` (poz. 8; `AT_Ranks_II` jest na 6, więc nie może jej nadać), zdejmowaną na 11; `AT_Piercing_III` w `AT_Ranks_III`.
- **Listy:** „mój debuff” (nowy `AT_PRONE` do 21 miejsc w danych + rejestr), Szybkie sztuczki (tak), Showman (grupa PIERCING), Ace (nie: brak rzutu ataku), Tarcza (tak), Moc (tak), zwrot Laceratinga: nie dotyczy.

## 4. ~~Glyph of Ominous Hex~~ (USUNIĘTY 2026-11-30, decyzja autora; opis poniżej tylko historycznie) (koncept pkt 5)
- **Obiekt:** jak DA ([R] `Spell_Target.txt:209` `Target_DRC_Glyph`): `GROUND:Summon(<RootTemplate>, <czas>, …, <stack>, AT_GLYPH_AURA)`. Kopia RootTemplate DA `afc07a5e-…` (`Helper_Spell_DRC_Glyph`, typ item, `ParentTemplateId` vanilla `06f96d65-…`, `VisualTemplate` `be7c3454-…`) z nowym UUID i nazwą `AT_` (koncept: „kopia przyzwanego obiektu z DA z nowym UUID”); VERIFY, czy `VisualTemplate` to vanilla (reguła 11 `check_mod` dostanie też RootTemplates).
- **Aura `AT_GLYPH_AURA`:** `using VOID_AURA` jak DA ([R] `Status_BOOST.txt:180`), `AuraRadius 8` (koncept: strefa 8 m), wrogowie w strefie dostają znacznik `AT_GLYPH_MARK` (bez obrażeń i bez Umbra Entangle z DA).
- **„Debuffy wrogów w strefie trwają turę dłużej”:** G1. Logika w Lua (`DebuffRoll` zna czas debuffu przy nakładaniu; Lacerating III już przedłuża przez `ExtendMine`).
- **Od 2. rundy walki:** Lua nakłada na postać `AT_GLYPH_READY` od 2. rundy (licznik tury zna rundę), `RequirementConditions HasStatus('AT_GLYPH_READY', context.Source)`. Raz na turę: `Cooldown OncePerTurn`. Czas strefy: G2.
- **Detonator:** cel z `AT_GLYPH_MARK` = limit debuffów +1 (koncept: od zdobycia Detonatora; liczy Lua).
- Ruch i efekty: DA (Glyph), z regułą 11 (`check_mod`): efekty DA kopiowane z nowym UUID tylko, jeśli nie są vanillą (jak build 5b).

## 5. Detonator I (koncept pkt 5)
- **Warunki (dane):** sztylet w slocie walki wręcz: `RequirementConditions IsWeaponOfProficiencyGroup('Daggers', GetItemInEquipmentSlot(EquipmentSlot.MeleeMainHand))` + `RequirementEvents OnEquip;OnUnequip` (wzorzec [V] Shared `Spell_Shout.txt:2502` Shillelagh; grupa `Daggers` z [V] `Weapon.txt:73` `WPN_Dagger`; użycie z `Daggers` VERIFY). Blokada `AT_AIMED_ROOTED`. Raz na turę, koszt 0 (bez `AT_Tricks`), poza listą Szybkich sztuczek. Zasięg 24 m.
- **Co najmniej 2 moje debuffy na celu:** dane nie liczą statusów, więc Lua utrzymuje na wrogach znacznik `AT_DETONABLE` (przy nałożeniu i zdjęciu moich debuffów, także `AT_PRONE`), `TargetConditions HasStatus('AT_DETONABLE')`.
- **Zawsze trafia, bez krytyka:** brak `SpellRoll`, obrażenia nie z rzutu (wzorzec braku rzutu: [V] Shared `Spell_Projectile.txt:1373` Magic Missile, obrażenia w `SpellProperties`). Kara −2 za melee nie dotyczy.
- **Obrażenia (Lua, jak skoki Splittinga: status z `OnApplyFunctors DealDamage`, [M] `Splitting.lua` `AT_SPLIT_DMG`):** 2k6 za każdy mój debuff, maks. 2 (+1 z Glyphem), + Moc. Statusy `AT_DETO_DMG_1/2/3` (2k6/4k6/6k6) + Moc. Typ obrażeń: moc (Force) (D2, koncept pkt 16).
- **Czyści wszystkie moje debuffy z celu** (także ponad limit), Lua.
- **Teleport do celu + cios w jednym rzucie (decyzja autora 2026-11-30, build 8; porzucone: teleport z Lua z buildu 6 i szarża z buildu 7):** wzorzec vanilla `SharedDev Spell_Target.txt:4623` `Target_ShadowStrike_Instant`: cel = wróg z `AT_DETONABLE`, `SpellProperties "GROUND:TeleportSource(true,true);ApplyStatus(AT_DETO_HIT,100,0)"` (teleport obok celu, potem znacznik ciosu), ruch i efekty 1:1 Shadow Strike, bez Lua w trakcie rzutu. Zasięg 24 m (Shadow Strike 9). Jeden cel na randze I (kliknięty). VERIFY R6: znaczenie `(true,true)`, brak miejsca obok celu.
- **Showman:** grupa DETONATOR. Drabinka: zabójstwo tak, krytyk nie (bez krytyka). Ruch ciosu: sztylet (wzorzec DA `Target_DRC_Smite` [R] `Spell_Target.txt:105`, `Sheathing Melee`).

## 6. Progresja, rejestr
- Poz. 7: Glyph (`AddSpells`, lista + UUID). Poz. 8: `AT_PiercingRank_II`. Poz. 11: Detonator (`AddSpells`), `AT_Ranks_III` + `AT_Piercing_III`, `PassivesRemoved AT_PiercingRank_II`. Poz. 12: `AT_FabledHuntress`.
- Rejestr: nowe skille i grupy Showmana, `AT_PRONE` w `moje_debuffy`, listy Szybkich sztuczek (Piercing, Glyph; bez Detonatora), loca EN/PL, ikony vanilla.

## 7. Decyzje autora (2026-11-30)
- **F1.** Fabled Huntress: próg krytyka −1 dla każdego ataku.
- **P1.** Piercing bez rangi I.
- **P2.** Wygrany rzut na Siłę: pełne obrażenia (kość broni) bez efektów. Moc na Piercingu pełna.
- **P3.** ~~Debuff z kontenera jak Lacerating.~~ Zmiana 2026-11-30 (F3): losowy lekki debuff, bez wariantów (Lua `Mechanics/Piercing.lua`).
- **P4.** Zgoda na uproszczenie pod warunkiem, że cel w swojej następnej turze traci ruch. Rozwiązanie: `AT_PIERCE_PINNED` (pkt 3), bez uproszczenia.
- **G1.** (a): mój nowy debuff nałożony na wroga w strefie dostaje +1 turę.
- **G2.** Strefa 3 rundy; nakładające się strefy się nie sumują (jeden znacznik `AT_GLYPH_MARK`: +1 do czasu i +1 do limitu Detonatora tylko raz).
- **D1.** Detonator II/III odłożone.
- **D2.** Typ obrażeń Detonatora: moc (Force), zgodnie z konceptem pkt 16.
- **D3.** Detonator bez powrotu: teleport do celu, cios, postać zostaje przy celu.

## 8. Kolejność buildów (tryb pakietowy)
1. Fabled Huntress (najprostszy; poz. 12).
2. `AT_PRONE` + lista „mój debuff” (21 miejsc) + `AT_DETONABLE` w Lua (fundament Detonatora).
3. Piercing II/III (dane + kontener wg P3).
4. Glyph (RootTemplate, aura, `AT_GLYPH_READY`, +1 tura wg G1).
5. Detonator I: cios bez teleportu (warunki, obrażenia z Lua, czyszczenie, +1 z Glypha).
6. Detonator: teleport do celu (build 6, usunięty). 7. Detonator: szarża (`Rush`, porzucona). 8. Detonator: teleport + cios w jednym rzucie (wzorzec Shadow Strike; w grze ok. 6 s opóźnienia). F4: szybki teleport (ruch Kroku w mroku) + `AT_Detonator_Strike` rzucany przez Lua po `CastedSpell`, zapas: detonacja bez animacji po 3 s.
7. Test zbiorczy P3 + P4 (razem, autor odłożył testy).

## 9. Ryzyka (VERIFY)
| # | Ryzyko | Sprawdzenie |
|---|---|---|
| R1 | `IsWeaponOfProficiencyGroup('Daggers', …)` (wzorzec tylko z Clubs/Quarterstaffs) | build 5, przedmiot w slocie |
| R2 | ST na Siłę 8 + biegłość + Cha (formuła `SourceSpellDC`) | build 3, tooltip |
| R3 | `Summon` z kopią RootTemplate (pliki .lsf, `VisualTemplate`) | build 4 |
| R4 | blokada wstawania z przewrócenia na 1 turę (Piercing III) | build 3 |
| R5 | obrażenia Detonatora bez rzutu i bez krytyka przez status z Lua | build 5 |
| R6 | `TeleportSource(true,true)` na 24 m: lądowanie obok celu (< 3 m), brak miejsca obok celu; znacznik po teleporcie | build 8, test live L4.DETO |
| R7 | lista „mój debuff” rośnie (21 kopii pól, limit 4000 znaków) | build 2, `check_mod` |
