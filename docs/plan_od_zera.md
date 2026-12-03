# Plan budowy Arrow Trickster od zera (2026-12-01, wersja 1, BEZ KODU)

Status: **decyzje D1–D9, R5, R11, R14 podjęte przez autora 2026-12-01** (pkt 4); projekt progresji przyjęty (`docs/projekt_progresji.md`); otwarte: R12, R15, R16 (przy swoich pakietach). Kodu moda nie ruszamy, nic nie commitujemy bez polecenia autora.
Podstawa: koncept v6 + decyzje BV2 (`docs/projekt_balans_v2.md` v4, `decyzje_i_zmiany.md` wpisy 2026-12-01), wyniki testu BV2-N (`docs/TESTY_ZBIORCZE.md` „BV2-N wyniki”), lista „Do przebudowy” R1–R17 (`docs/TEST_BV2_AWANS.md`), bazy balansu (`docs/BAZY_PORÓWNAWCZE.md`).
Założenie: autor nie ma save'ów z AT, więc nowe UUID niczego nie psują, a mechanizmy „dla save'a” (puste wpisy DEPRECATED, `at_sync apply`) przestają być potrzebne.

Skróty: `P` = `Public/ArrowTrickster_7c8468dd-…/`, `L` = `Mods/ArrowTrickster_7c8468dd-…/ScriptExtender/Lua/`, `UD` = `BG3Tools/Multitool/UnpackedData/`.

---

## 1. Inwentarz obecnego moda

### 1a. Przenosimy 1:1 (ew. z drobnym dopasowaniem ścieżek i UUID)
| Co | Pliki | Uwagi |
|---|---|---|
| Rdzeń Lua | `L/BootstrapServer.lua`, `L/Core/Util.lua` (ModVars `AT_State`), `L/Core/Log.lua` (`AT_ScriptLog.txt`), `L/Core/Events.lua` (jedyne miejsce listenerów) | `Core/Constants.lua`: struktura 1:1, UUID nowe (klasa, progresja) |
| Testy i most | `L/Tests/TestRunner.lua`, `L/Tests/Spawn.lua`, `L/Tests/Watch.lua`, `L/Mechanics/Bridge.lua`, `L/Tests/Cases/Bridge.lua`, `tools/bridge.py`, `docs/projekt_most.md` | most działa od 2026-11-29; `Tests/Cases/*` pozostałe: patrz 1b |
| Atrapa offline | `tools/offline/run_tests.py`, `tools/offline/prelude.lua` | bez zmian |
| Generatory i build | `build.ps1`, `tools/gen_registry.py`, `tools/gen_progression_lua.py`, `tools/gen_buildinfo.py`, `tools/gen_gui_metadata.py`, `tools/png_to_skill_icons.py`, `tools/png_to_class_icons.py`, `tools/gen_class_icons.py` | `gen_registry` rośnie (pkt 2b), reszta 1:1 |
| Kontrola | `tools/check_mod.py` (1457 linii) | reguły zostają (4000 znaków, ASCII, G7 „ten sam spell w dwóch `UnlockSpellVariant`”, kolejność `using`, OWNS, loca EN=PL, UUID, prefiksy, efekty spoza paku); usuwamy wyjątki `DEPRECATED_STUBS` i reguły po starych liczbach |
| Model balansu | `tools/balance_model.py` (`--bv2`), `tools/vanilla_top_model.py`, `docs/BAZY_PORÓWNAWCZE.md` | przeliczenie po każdym pakiecie (pamięć „bazy porównawcze”) |
| Grafika | `art/icons/*.png` (10 ikon), `art/ArrowTrickster_*px.png`, `Mods/.../GUI/Assets*/ClassIcons/AT_ArrowTrickster.DDS` | DDS skilli generuje build |
| Efekty skopiowane z DA | `P/MultiEffectInfos/*.lsx` (6), `P/Content/[PAK]_ArrowTrickster/*.lsx` (10 + atlas `AT_Icons`), `P/Assets/Effects/Effects_Banks/AT_VFX_*.lsfx` (10) | mają własne UUID z prefiksem `AT_`; nie kolidują z niczym, nie ma powodu ich zmieniać |
| Zasób | `P/ActionResourceDefinitions/ActionResourceDefinitions.lsx` (`AT_Tricks`) | UUID zasobu: do decyzji D1 |
| Lokalizacja | `Mods/.../Localization/English/english.xml`, `Polish/polish.xml` | przenosimy **tylko** uchwyty, których użyje nowa klasa (teksty po audycie tooltipów 2026-12-01 są dobre); reszta zostaje w historii git |
| Wiedza | `docs/` (wszystko), `decyzje_i_zmiany.md`, `uuid_registry.md`, `_archive/` | `uuid_registry.md` dostaje nową sekcję „od zera”, stara zostaje jako historia |

### 1b. Przepisujemy (logika sprawdzona, ale do przeglądu albo w nowej strukturze)
| Co | Pliki dziś | Co się zmienia |
|---|---|---|
| Szkielet klasy | `P/ClassDescriptions/ClassDescriptions.lsx` | od wzorca łotrzyka (pkt 2c): dziś brak `ClassHotbarColumns`/`CommonHotbarColumns`/`ItemsHotbarColumns`, są pola czarującego (`CanLearnSpells`, `MustPrepareSpells`, `SpellCastingAbility 6`) — do sprawdzenia, czy potrzebne (ST Przebijającego liczy Cha wprost) |
| Ekwipunek | `P/Stats/Generated/Equipment.txt` | R1: długi łuk + sztylet; dziś 2× `WPN_Longbow` + `WPN_Rapier`, brak ubrań obozowych (`ARM_Camp_Body`, `ARM_Camp_Shoes`), które mają łowca i łotr |
| Progresja | `P/Progressions/Progressions.lsx` (214 l.), `ProgressionDescriptions.lsx` | od nowa, z UUID nowymi; kształt wg decyzji R2–R4, R13 (pkt 4) |
| Listy | `P/Lists/SpellLists.lsx` (4 listy), `SkillLists.lsx` | nowe UUID; listy skilli per poziom generowane z rejestru |
| Domyślne | `P/DefaultValues/Abilities.lsx`, `Skills.lsx` | 1:1 treść, nowe UUID i `TableUUID` |
| Mapy poziomów | `P/Levelmaps/LevelMapValues.lsx` (`AT_Moc`, `AT_MocHalf`) | nowe UUID, Moc maks. 3k4 |
| Statsy skilli | `P/Stats/Generated/Data/Spell_*.txt` (64 wpisy), `Passive.txt` (48), `Status_BOOST.txt` (157), `Interrupt.txt` (2), `Status_INVISIBLE.txt`, `Status_KNOCKED_DOWN.txt` | przepisane skill po skillu w pakietach; listy SpellId z generatora, „mój debuff” i Moc w Lua (pkt 2b, D8); rangi jak dziś (D5b) |
| Rejestr | `tools/at_registry.json` | nowy schemat v2 (pkt 2b) |
| Mechaniki Lua | `L/Mechanics/*.lua` (21 plików) | przenoszone **razem ze skillem**, w jego pakiecie, z przeglądem: `TurnCounter`, `QuickTricks` (bez Rozpędu, R13), `Showman`, `Ladder`, `DebuffRoll`, `Splitting`, `Shield`, `Tempo` (poprawka R6), `UmbralStep`, `Sentinel` (jedna ranga R15 + diagnostyka odmów R10), `Vanish`, `Detonator`, `Piercing`, `ShadowArcher`, `LongShow`, `LastTrick`, `GrandFinale` (tabela R16), `QoL_AutoEquip` (szablon łuku z nowego ekwipunku) |
| Testy przypadków | `L/Tests/Cases/*.lua` (21 plików: `Pakiet3/4/5`, `BalansV2`, `Live_P34`…) | nowe pliki per skill/mechanika (nie per pakiet historyczny); przypadki statyczne z rejestru, żeby nie starzały się jak 5 FAIL-i z L20.T |

### 1c. Wyrzucamy
| Co | Gdzie | Dlaczego |
|---|---|---|
| Resztki szablonu w ekwipunku | `Equipment.txt:6` (drugi łuk), `:8` (rapier) | R1 |
| Biegłość w rapierach i mieczach półtoraręcznych | koncept pkt 9, progresja poz. 1 | D9: zostają łuki, kusze, sztylety, broń prosta |
| Puste wpisy DEPRECATED „dla save'a” | `Passive.txt:222, 242, 293, 451, 475, 483`; `Status_BOOST.txt:445, 456, 467, 478` (nośniki `AT_SPLIT_CARRY_*`, `AT_ExtraAction*`, `AT_DetonatorRank_II/III`) | save'ów brak |
| Debug | `P/Stats/Generated/Data/AT_DEBUG.txt` (3 wpisy) + `AT_Debug_Unlock` w progresji + 6 uchwytów `[DEBUG]` | zastąpić komendą testową w Lua (`at_*`), nie wpisami w danych |
| Mechaniki usunięte decyzjami | Rozpęd (`AT_Momentum`, `AT_MOMENTUM_PEN`, część `QuickTricks.lua`, R13), Strażnik ranga II (R15), rangi Detonatora, +1 akcja 10/20, Glyph, Trick Shot | decyzje autora 2026-11-30 i 2026-12-01 |
| Kopie warunku „mój debuff” | `HasAnyStatus({'AT_BLEEDING_I'…})`: 21 kopii w 14 polach (`Spell_Projectile.txt` 14, `Spell_Target.txt` 5, `Spell_Zone.txt` 3, `Passive.txt` 2, `Spell_Shout.txt` 1) | logika „mój debuff” to Lua wg `CLAUDE.md`; w danych zostaje najwyżej jedna generowana kopia (pkt 2b) |
| Ręczne listy SpellId | `AT_Ace` (3× StatsFunctors), `AT_Ace_Miss`, `AT_QuickTricks`, `AT_QUICK_COST_1/2/4/8`, `AT_QUICK_SHADOW_*`, `AT_STEP_SHADOW_*` | generowane z rejestru (dziś `gen_registry --verify` tylko porównuje) |
| Narzędzia jednorazowe | `tools/integrate.py`, `tools/prog_add.py`, `tools/spellid_add.py`, `tools/add_loca.py`, `tools/cut_feature.py`, `tools/tooltips_vanilla_2026-12-01.py`, `tools/.cache/*` | zastąpione generatorem; zostają w historii git |
| Synchronizacja save'a (część) | `L/Mechanics/QoL_ProgressionSync.lua` | D7: zostaje tylko suchy przebieg `at_sync` (diagnostyka panelu awansu); automat i `apply` wyrzucone |

---

## 2. Docelowa architektura

### 2a. Podział Data / Lua (bez zmian względem `CLAUDE.md`, ale od pierwszego dnia)
- **Dane:** klasa, zasób, progresja, listy, ikony, efekty, loca, szkielety spelli i statusów, **koszt widoczny i jego blokada** (`UseCosts`, `ModifyUseCosts`, `Cooldown`, warunki dostępności).
- **Lua:** zwroty zasobu, liczniki, rzut k20, Moc, „mój debuff”, Showman, drabinka, Tempo, Tarcza, rangi z logiką.
- Każda mechanika w jednym miejscu: plik Lua z `-- OWNS:` i reguła `check_mod` od pierwszego buildu (nie po migracji).
- Komendy `at_*`, stan w ModVars `AT_State`, logi `[AT]` do pliku, `-- VERIFY:` przy niepewnym API.

### 2b. Rejestr jako jedyne źródło prawdy i generowanie danych
Dziś `tools/at_registry.json` ma 37 spelli i 45 pasywek, a `gen_registry.py` generuje tylko `Registry.lua` i **porównuje** ręczne listy w danych. Cel:
1. **Rejestr v2** opisuje: skill (warianty, koszt, akcja, grupa Showmana, ranga i poziom wejścia, flagi: Ace, Szybkie sztuczki, cień, „raz na turę/walkę”), debuffy (rodzina, poziomy I/II, DoT: kość i typ), pasywki (poziom, widoczność, ikona), **progresję** (poziom → co dochodzi, feat, pula), uchwyty loca.
2. **Generator pisze pliki danych**, nie tylko je sprawdza: `Stats/Generated/Data/AT_Gen_Lists.txt` (pola z listami SpellId: Ace, Szybkie sztuczki, warianty cienia), `Progressions.lsx`, `SpellLists.lsx`, `Core/Registry.lua`, `Core/ProgressionData.lua`. Pliki generowane mają nagłówek „nie edytuj” i `check_mod` sprawdza, że są aktualne.
3. **„Mój debuff” i Moc w Lua** (decyzja autora D8): warunek znika z pól `SpellSuccess`; Moc nakłada Lua po trafieniu przez status-pomocnik z `DealDamage(LevelMapValue(AT_Moc),Force)` (sprawdzone w grze: obrażenia skoków Splittinga z Lua, `L/Mechanics/Splitting.lua`, i statusy obrażeń Detonatora `AT_DETO_*`). Alternatywa: warunek zostaje w danych, ale generator wstawia go do wszystkich pól z jednej definicji.
4. Loca: generator sprawdza zestaw uchwytów EN = PL = użyte w `Public/` (jak dziś) i wersje.

Gamedev: to klasyczny data-driven pipeline (źródło → build → artefakty), jak tabele w Unity/Unreal eksportowane do assetów; ręczne kopie tej samej reguły są głównym źródłem regresji (21 kopii warunku = 21 miejsc na błąd).

### 2c. Szkielet według wzorców vanilli (potwierdzone w `UD`)
| Element | Wzorzec | Plik:linia |
|---|---|---|
| `ClassDescription` — **szkielet na łotrze** (decyzja autora 2026-12-01, korekta: wcześniej pomylony z łowcą): tag klasy łotra `f8a0608b-666c-4be6-a49c-03b369c10bd2`, `SoundClassType Rogue`, kolumny paska 5/9/2 jak łotr; tożsamość łotra w dialogach | łotr `Rogue` | `UD/Shared/Public/Shared/ClassDescriptions/ClassDescriptions.lsx:455-476` |
| Wybór 1 z listy, powtarzany na późniejszym poziomie (gra nie pokazuje już wybranych) | łowca `SelectPassives(d0f13dda-…,1,FavoredEnemy)` na kolejnych poziomach | `UD/Shared/Public/SharedDev/Progressions/Progressions.lsx:1861, 1871, 1904, 1942` |
| Ekwipunek startowy z łukiem (`initialweaponset "Ranged"`, łuk + broń biała, pancerz, mikstury, ubrania obozowe) | łowca `EQP_CC_Ranger`, łotr `EQP_CC_Rogue` | `UD/Shared/Public/Shared/Stats/Generated/Equipment.txt:242`, `:271` |
| Broń startowa | `WPN_Longbow`, `WPN_Dagger` | `UD/Shared/Public/Shared/Stats/Generated/Data/Weapon.txt:282`, `:73` |
| Progresja poz. 1 (biegłości w `Boosts`, `SelectSkills(…,4)`, `AddSpells(…)`) | łotr | `UD/Shared/Public/Shared/Progressions/Progressions.lsx:883-889` |
| Progresja poz. 1 łowcy (`SelectSkills(…,3)`, `SelectPassives`) | łowca | tamże `:757-763` |
| Wiersz multiclass (`IsMulticlass true`, okrojone biegłości + zasób) | łotr | `UD/GustavX/Public/GustavX/Progressions/Progressions.lsx:754-757` |
| Feat (`AllowImprovement`) | łotr poz. 4 | `UD/Shared/Public/Shared/Progressions/Progressions.lsx:921-922` |
| Zasób jak ki | `KiPoint` | `UD/Shared/Public/Shared/ActionResourceDefinitions/ActionResourceDefinitions.lsx` (wzorzec potwierdzony w BV2, build 11) |
| Widoczna pasywka z `UnlockSpell` (wpis w panelu awansu) | `RageUnlock` | Shared `Passive.txt:1272` (z wpisu build 11) |
| Rangi: osobny spell na rangę, panel z jedną pasywką ulepszenia (D5b) | dzisiejszy build 12 (`AT_Mastery_II/III`, wzorzec opisu Nightbringer `SummonNightEyeII_NB438`), zamiana przez `PassivesAdded`/`PassivesRemoved` | Shared `Progressions.lsx:64-65` (z wpisu build 11) |
| Kontener bez własnego efektu (R5) | Chromatic Orb / Nightbringer | **do znalezienia w pakiecie 0** (dziś kontener dziedziczy po `Projectile_MainHandAttack`, `P/Stats/Generated/Data/Spell_Projectile.txt:11`) |

---

## 3. Kolejność budowy (tryb pakietowy)
Każdy pakiet: osobny build na mechanikę (`check_mod` PASS + test statyczny/offline), jeden test w grze na końcu, **nowa postać z kreatora** (bez respecu). Pakiety 1–4 grywalne bez UnlockLevelCurve.

### Krok przed P0 (na polecenie autora)
1. Commit stanu BV2 w starym repo (D3), push.
2. Stary folder → `Documents\BG3Mods\ArrowTrickster_old`, repo na GitHubie → `ArrowTrickster_old` (zmiana nazwy repo robi autor albo agent na polecenie; widoczność bez zmian). Uwaga: ścieżka projektu Claude Code (pamięć, sesje) jest przypięta do nazwy folderu — pamięć przenieść/skopiować do nowej ścieżki.
3. Nowy folder `Documents\BG3Mods\ArrowTrickster` + `git init` + prywatne repo `PiotrKarys/ArrowTrickster` (po zmianie nazwy starego), `CLAUDE.md` przepisany pod nowy układ.
4. Stary pak usunięty z `Mods\` i z Mod Managera (ryzyko 1).

### P0. Fundament (bez klasy w grze)
**Stan 2026-12-02: zbudowany, czeka na test w grze (`docs/TEST_P0.md`).** Projekt progresji przyjęty (v4). Efekty DA przenoszone razem ze swoimi skillami, nie w P0.
- **Zakres:** nowy szkielet moda z nowymi UUID (D1), `meta.lsx`, kopie z `_old` według pkt 1a, rdzeń Lua + most + runner + atrapa, rejestr v2 + generator danych (pkt 2b), `check_mod` na nowym rejestrze. Próba techniczna w osobnym wpisie `AT_Probe_*` (usuwany po próbie): **R5** kontener, którego klik nie wykonuje zwykłego ataku. **Projekt progresji 1–20** (D6: mniej wpisów, featy 4/8/12/16) jako dokument do akceptacji autora.
- **Gotowe gdy:** `check_mod` PASS, generator odtwarza listy deterministycznie, atrapa `static` PASS, gra wczytuje mod, `bridge.py status` OK, `at_test static` PASS; wynik próby R5 zapisany; projekt progresji zaakceptowany.
- **Test:** autor: wczytanie dowolnego save'a, `!at_bridge on`; reszta przez most.

### P1. Szkielet klasy, poz. 1–3
- **Zakres:** klasa w kreatorze (ikona, opis), ekwipunek jak łowca (długi łuk + sztylet, D4), biegłości (łuki, kusze, sztylety, broń prosta; D9), umiejętności, wiersz multiclass, zasób Tricks (pula 2, z modów, odnowa 50% / 100%), `QoL_AutoEquip`. Zawartość poz. 1–3 według zaakceptowanego projektu progresji; punkt wyjścia BV2: poz. 1 Trik z ataku (+1 przy trafieniu), Rozdzierająca strzała (kontener wg R5, rzut k20 `DebuffRoll`), Moc (Lua, D8), Odskok (Evasion); poz. 2 Tarcza ze sztuczek, Salwa (2 Tricki, 3 m; R14), Krok w mroku, średni pancerz; poz. 3 Showman, Tempo I (`TurnCounter`, `Tempo` z poprawką R6). Wskaźnika Tempa brak (R11). `at_sync` tylko suchy przebieg (D7).
- **Gotowe gdy:** panel awansu 1–3 zgodny z tabelą poziomów (bez duplikatów ikon, jedna ramka „Akcje” na poziom), testy statyczne skilli z rejestru PASS, offline `state` PASS.
- **Test w grze:** nowa postać → ekwipunek, panel 1–3, walka na 1 (atak +1, Lacerating, k20), na 2 (Salwa, Tarcza), na 3 (Tempo +1/+3/+2 także w walce otwartej własnym atakiem i przy dołączeniu do cudzej walki — R6).

### P2. Poz. 4–5 (pełny zestaw do spamu)
- **Zakres:** feat 4, Szybkie sztuczki, Szybka ręka, Echo (50% i przegląd zegarów R8), Ace; poz. 5: drabinka zwrotów, Splitting (1 Trick), Wymierzony strzał, pula 4, Moc 2k4; jedna ramka „Akcje” na 5 (R7).
- **Gotowe gdy:** jw. + model `balance_model.py` dla 1–5 zgodny z krzywą BV2 ±10% albo różnica opisana.
- **Test:** walki na 4 i 5 (dopłaty 1/2/4/8, łańcuch Splittinga, Ace, drabinka).

### P3. Poz. 6–9 (rangi II, cień, obrona)
- **Zakres:** rangi II (osobne spelle, Mistrzostwo trików II; D5b), Cienisty łucznik, Strażnik mroku (jedna ranga, R15; monit kosztu w danych R9; diagnostyka odmów R10), Przebijający strzał, feat 8, Znikający łucznik (raz na walkę), Strzał teleportujący, pula 6, Moc 3k4.
- **Test:** walki na 6 (Echo II faktycznie zadaje obrażenia), 7 (Strażnik z 18 m, kilku obserwatorów), 8, 9.

### P4. Poz. 10–12 (rdzeń kompletny)
- **Zakres:** (Tempo II usunięte, `docs/projekt_progresji.md`) Detonator (3 Tricki, raz na walkę, 12 m, tiki DoT, warunek wg R12), rangi III, Baśniowa łowczyni, feat 12 (bez dodatkowego featu, D6).
- **Test:** walka na 10 i 11 (Detonator, Echo III), krótki test **bez** UnlockLevelCurve (klasa kompletna na 12).

### P5. Poz. 13–20
- **Zakres:** wg `docs/projekt_progresji.md` i decyzji R16 (13, 14, 19 puste; Przepływ usunięty): Długi pokaz, feat 16 zamiast Rozpędu, Ostatni trik, pula 8, Wielki pokaz, Wielki finał (nowa tabela dopłat), poz. 19 (pusty czy coś, R4).
- **Test:** z UnlockLevelCurve, awans do 20, walki 14 / 17 / 20.

### P6. Oprawa i porządki
- Tooltipy EN/PL (styl vanilli), ikony brakujących skilli, przegląd balansu z bazami, zestaw testów `live`/`combo` z manekinami.

---

## 4. Decyzje do podjęcia przez autora
Zalecany wariant oznaczony „(rek.)”. Decyzje D1–D9 blokują P0/P1; R-ki przy pakiecie, w którym są potrzebne.

| # | Pytanie | Warianty | Decyzja autora |
|---|---|---|---|
| D1 | Tożsamość moda | (a) nowe UUID moda, klasy, progresji, list, zasobu; nazwa „Arrow Trickster”, prefiks `AT_` bez zmian (rek.: czysty start, zero resztek); (b) zachować UUID moda i folder, nowe tylko klasa/progresje; (c) wszystko zachować | **(a)** nowe UUID wszędzie; nazwa i prefiks `AT_` zostają |
| D2 | Git i katalogi | (a) ten sam repo i `main`: najpierw commit stanu BV2 + tag `bv2-final`, potem budowa na miejscu (stare pliki usunięte, historia w tagu) (rek.); (b) ten sam repo, branch `rebuild` do końca P1, potem merge; (c) nowy repo | **(c) nowy repo**, prywatny GitHub. Stary folder i repo → `ArrowTrickster_old` (archiwum, źródło narzędzi), nowy dostaje nazwę `ArrowTrickster` |
| D3 | Niezacommitowane zmiany BV2 (build 12, 15 plików) | (a) commit jako ostatni stan starej klasy (rek., gdy D2a/b); (b) odrzucić | **(a)** commit jako stan końcowy starej klasy (wykonanie na polecenie autora, przed P0) |
| D4 | Ekwipunek startowy (R1) | (a) długi łuk + sztylet + pancerz skórzany, buty, 2 mikstury, Revivify, ubrania obozowe jak łowca (rek.); (b) jw. bez ubrań obozowych; (c) inaczej | **(a)** jak łowca |
| D5 | Rangi skilli (R2) | (a) jeden spell na skill, ranga warunkiem (Nightbringer), jeśli próba P0 przejdzie; inaczej (b) (rek.); (b) jak dziś: osobny spell na rangę, podmiana na pasku, cyfry ukryte w nazwach | **(b) jak dziś** (osobny spell na rangę, nazwy bez cyfr, Mistrzostwo trików II/III w panelu); próba Nightbringera w P0 odpada |
| D6 | Kształt progresji (R4, R3) | (a) jak BV2 (coś na każdym poziomie); (b) mniej wpisów: część poziomów tylko pula/ranga/Moc, poziomy „puste” jak w vanilli (rek.: zgodne z D&D, lepszy rytm); dodatkowy feat: (x) brak, (y) poz. 6 jak wojownik, (z) poz. 10 jak łotr | **(b) mniej wpisów** (układ poziom po poziomie: projekt progresji przed P1); **feat bez dodatkowego** — featy 4/8/12/16 |
| D7 | `at_sync` / ProgressionSync | (a) zostaje tylko suchy przebieg (diagnostyka panelu) (rek.); (b) jak dziś (dodaje brakujące); (c) usunąć | **(a)** tylko suchy przebieg |
| D8 | „Mój debuff” i Moc | (a) w Lua, warunek znika z danych (rek.); (b) w danych, generowane z jednej definicji | **(a)** w Lua |
| D9 | Biegłości broni | (a) łuki, kusze, sztylety + broń prosta (rek.); (b) jak koncept (+ rapier, miecz półtoraręczny) | **(a)** łuki, kusze, sztylety + broń prosta |
| R5 | Kontener (klik bez wariantu) | (a) klik tylko otwiera listę (wzorzec z P0) (rek.); (b) zostaje | **(a)** klik tylko otwiera listę |
| R11 | Wskaźnik Tempa | (1) status „Tempo aktywne”; (2) status „Tempo wstrzymane”; (3) napis nad głową; (4) kolor Tricków (VERIFY); (0) bez | **zostaje jak jest**; autor wróci do tematu przy oprawie skilli i ikon (P6) |
| R14 | Salwa: osłabienie | liczba celów / szansa debuffa / koszt | **koszt 2 Tricki, strefa 3 m** (z 4 m); otwarte: strefa rangi III (dziś 6 m) |
| R12 | Detonator: warunek | dziś cel z moim debuffem; np. 2–3 różne debuffy, konkretne | przed P4 |
| R17 | Tempo II: ruch +3 m | zostaje / zdjąć / oddzielić od Tempa | **zamknięte:** Tempo II i Przepływ usunięte, Tempo +3/+2 od 3 do 20 (`docs/projekt_progresji.md`) |
| D6 | Projekt progresji poz. po poz. | `docs/projekt_progresji.md` | **przyjęty 2026-12-01** (wersja 1) |
| R13 | Poz. 16 | feat zamiast Rozpędu (decyzja jest), potwierdzić | przed P5 |
| R16 | Wielki finał: dopłaty | 0/0/0/niższa/normalna/4/8 — dokładne liczby | przed P5 |
| R15 | Strażnik mroku | jedna ranga (decyzja jest): które parametry (koszt 2→4? limit?) | przed P3 |

Bez decyzji (błędy, naprawiane w przenoszonym kodzie): R6 Tempo i kolejność `TurnStarted`/`EnteredCombat`, R8 Echo II/III 0 obrażeń, R10 Strażnik niespójny, R7 dwie ramki na 5, 5 nieaktualnych testów z L20.T.

---

## 5. Ryzyka
1. **Kolizja starego i nowego paka:** obie wersje mają te same nazwy statów `AT_*`; jednoczesne włączenie = nadpisania. Stary pak usunąć z `Mods\` i z Mod Managera przed pierwszym testem P0 (`build.ps1` może to sprawdzać).
2. **Regresja naprawionych błędów** (G7 crash przy ładowaniu, zniżka `Replace` zamiast ujemnego `Add`, `InterruptWhileInvisible`, flagi statusów pomocniczych, limit 4000 znaków): reguły `check_mod` i „Znane ograniczenia” z `docs/STAN_PROJEKTU.md` przenosimy przed pierwszym skillem.
3. **Rangi jako osobne spelle (D5b):** każdy wariant rangi to osobny `SpellId` na listach (Ace, Szybkie sztuczki, cień) — dlatego listy muszą być generowane (pkt 2b), inaczej wraca ręczne dopisywanie wariantów.
4. **Moc w Lua (D8a):** obrażenia po zdarzeniu trafienia mogą wejść osobnym wpisem w dzienniku i nie liczyć się do krytyka; sprawdzone dla Splittinga, ale nie dla każdego skilla (Salwa AoE, Przebijający bez rzutu).
5. **Generator danych** to nowy kod: błąd w generatorze psuje wszystkie skille naraz. Łagodzenie: testy generatora w atrapie, diff wygenerowanych plików w każdym buildzie.
6. **Czas:** przebudowa powtarza pracę pakietów 1–5 i BV2 (dni, nie godziny). Łagodzenie: przenosimy Lua z testami, pakiety mniejsze niż wtedy.
7. **Utrata „sprawdzonego w grze”:** każda mechanika wraca do statusu „nieprzetestowana” do testu pakietu.
8. **Panel awansu:** zachowanie silnika (ramki „Akcje”, ukryte pasywki z `UnlockSpell`) znamy tylko z prób BV2; wzorce z build 12 trzeba zachować od P1.
9. **UnlockLevelCurve** dopisuje 13–20 tylko vanilli: nasza progresja 13–20 musi być kompletna; test P5 tylko z modem.
10. **Decyzje balansu z BV2** liczone modelem na starej strukturze; po zmianie kształtu progresji (D6) krzywa do przeliczenia.
