# Odrzucone — żeby nie wracać (docs/opencode/02_ODRZUCONE.md)

Źródło: `Arrow_Trickster_koncept_v6.md` sekcja 14 oraz dziennik `decyzje_i_zmiany.md`.

## Odrzucone mechaniki i skille

| # | Co odrzucone | Dlaczego | Data | Źródło |
|---|--------------|----------|------|--------|
| 1 | Glyph of Ominous Hex (strefa 8 m, 3 rundy, 3 Tricks, nowe debuffy w strefie) | usunięty po teście w grze, nie sprawdzał się | 2026-11-30 | koncept v6 pkt 14 |
| 2 | Detonator jako szarża (Rush) | porzucone na rzecz szybkiego teleportu + ciosu | 2026-11-30 | koncept v6 pkt 14 |
| 3 | Teleport z Lua w trakcie rzutu (Detonator) | zastąpione szybkim teleportem + osobnym ciosem | 2026-11-30 | koncept v6 pkt 14 |
| 4 | Wybór wariantu debuffu w Przebijającym strzale | zastąpione losowym lekkim debuffem | 2026-11-30 | koncept v6 pkt 14 |
| 5 | Trick Shot (Podstępny strzał, w każdej formie: okienko i przełącznik) | sesja 2026-11-27, nie w koncepcie | 2026-11-27 | koncept v6 pkt 14 |
| 6 | Pary debuffów Laceratinga | nie w koncepcie | 2026-11-27 | koncept v6 pkt 14 |
| 7 | Krytyk Salwy (obniżony próg krytyka AoE) | odrzucony | 2026-11-27 | koncept v6 pkt 14 |
| 8 | Przełącznik obrony | odrzucony | 2026-11-27 | koncept v6 pkt 14 |
| 9 | Odpowiedź ogniem | odrzucona | 2026-11-27 | koncept v6 pkt 14 |
| 10 | Przeskok Echa na najbliższego wroga | odrzucony | 2026-11-27 | koncept v6 pkt 14 |
| 11 | Odblokowanie Glypha przez X wydanych Tricków | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 12 | Opcja Detonatora „debuffy nie schodzą” | odrzucona | 2026-11-27 | koncept v6 pkt 14 |
| 13 | Unieruchomienie z Sentinela | odrzucone, zostaje samo przewrócenie | 2026-11-27 | koncept v6 pkt 14 |
| 14 | Unieruchomienie jako ciężki debuff | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 15 | Przeginki ze wspólnej puli | zastąpione stałymi pasywkami 14–18 | 2026-11-27 | koncept v6 pkt 14 |
| 16 | Rangi II/III Szybkich sztuczek | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 17 | Overdraw | zastąpiony przez Szybką rękę | 2026-11-27 | koncept v6 pkt 14 |
| 18 | Switcheroo | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 19 | Strzał za bonusową akcję na poz. 5 | zastąpiony drabinką zwrotów | 2026-11-27 | koncept v6 pkt 14 |
| 20 | Rangi rozłożone względem zdobycia skilla | zostają pakiety 6/11 | 2026-11-27 | koncept v6 pkt 14 |
| 21 | Decoy Shot, Odsłonięty cel, Pass the Trick, Dodge, efekt obronny na Show III | odrzucone z puli podklas i obrony | 2026-11-27 | koncept v6 pkt 14 |
| 22 | Quick Draw, podwójne ręczne kusze, losowanie „1 z 3” przy AoE | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 23 | Przełącznik Arcane Ammunition | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 24 | Ignorowanie odporności fizycznych | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 25 | Show przenoszone między turami | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 26 | Show z Dex | odrzucone | 2026-11-27 | koncept v6 pkt 14 |
| 27 | Featy 4/6/10/15/20 i 4/8/10/15/20 | odrzucone, zostają 4/8/12 | 2026-11-27 | koncept v6 pkt 14 |

## Odrzucone z Death Archera

Umbral Shot, Twilight Scare, Greater Darkness, Ominous Shroud, Minor Illusion, Speak with Dead, Disguise, skille miecza poza Glyphem (Bitter Cold, Umbral Smite, Shadowfowl Barrage, Riposte, Double Attack), przełączniki pochwy i postawy.

## Odrzucone z Spelleye (Duskblade)

Spell Power, Arcane Volley, Arcane Impairment, Arcane Ammunition (wycięta w całości), Arcane Accuracy (zastąpiona premią z Show).

## Odrzucone z 2026-11-25 (warstwa 1)

| # | Co odrzucone | Dlaczego | Data | Źródło |
|---|--------------|----------|------|--------|
| O28 | `WPN_Longbow` w ekwipunku startowym (jako pojedyncza grupa) | longbow nie pojawia się w ekwipunku CC gry; zmienione na `WPN_Longbow ×2` (wzorzec Mind Weaver Strider) | 2026-11-25 | decyzje_i_zmiany.md |
| O29 | `WPN_Shortbow` w ekwipunku startowym (wariant A) | zastąpione przez `WPN_Longbow ×2` (decyzja autora po teście longbow) | 2026-11-25 | decyzje_i_zmiany.md |
| O30 | `RestoreResource` z `SELF` (`RestoreResource(SELF,Tricks,1,0)`) | ujednolicone na formę bez SELF, zgodną z vanillą i Mind Weaverem | 2026-11-25 | decyzje_i_zmiany.md |
| O31 | Debug skill `AT_Debug_SpendTrick` + pasywka `AT_Debug_Unlock` i plik `AT_DEBUG.txt` | do usunięcia przed wydaniem | 2026-11-25 | decyzje_i_zmiany.md |
| O32 | Format lokalizacji `.loca` (tylko `.loca`, bez `.xml`) | gra nie przyjmowała `.loca`; wszystkie mody referencyjne używają `english.xml`/`polish.xml` | 2026-11-25 | decyzje_i_zmiany.md |
| O33 | Wybór łuku w kreatorze (`SelectEquipment`, lista Shortbow/Longbow) | nie dał łuku na starcie; UUID `b1613885-…` i `5fcce273-…` wycofane | 2026-11-25 | decyzje_i_zmiany.md |
| O34 | Puste `SpellRoll`/`SpellSuccess`/`SpellFail` w kontenerze Laceratinga | nie pomogły; gra nadal strzelała kontenerem bez debuffa | 2026-11-25 | decyzje_i_zmiany.md |
| O35 | Własny `SpellSuccess` w kontenerze (kopia z `AT_Lacerating_Bleed`) | nie zadziałał; przyczyna nieustalona | 2026-11-25 | decyzje_i_zmiany.md |

## Odrzucone z 2026-11-26 (warstwa 2b, przegląd Faza 3)

| # | Co odrzucone | Dlaczego | Data | Źródło |
|---|--------------|----------|------|--------|
| O36 | `OnActionResourcesChanged` jako słuchacz „Wydano Tricka" | odpala też przy przywracaniu zasobu, nie tylko przy wydaniu | 2026-11-26 | decyzje_i_zmiany.md |
| O37 | `OnInterruptUsed` jako słuchacz „Wydano Tricka" | zero wzorców w danych | 2026-11-26 | decyzje_i_zmiany.md |
| O38 | Plan B Splittinga: warianty skoku per kombinacja (~88 wpisów, generator `_staging/I3/gen_i3.py`) | przygotowany ale nieużywany; sekwencyjna integracja wystarczyła | 2026-11-26 | decyzje_i_zmiany.md |
| O39 | Used/Missing dla Tricks ciemniejsze niż baza | błędna notatka z Mind Weaver; w MW Used i Missing to odbarwiona kopia bazy, nie przyciemniona | 2026-11-26 | decyzje_i_zmiany.md |
| O40 | Wyostrzanie ikon 64/72 px (USM Lanczos 0,6/50/0 lub 1,0/60/1) | `SHARPEN = None`; Lanczos nie rozmywa, łańcuchy i obrysy czytelne | 2026-11-26 | decyzje_i_zmiany.md |
| O41 | Kontener Laceratinga dziedziczący nazwę/ikonę z `AT_Lacerating_Bleed` | dwie „Krwawe rany” na pasku (kontener + wariant) | 2026-11-26 | decyzje_i_zmiany.md |

## Odrzucone z 2026-11-26 (Splitting, zamknięcie 2b)

| # | Co odrzucone | Dlaczego | Data | Źródło |
|---|--------------|----------|------|--------|
| O42 | Splitting warianty `AT_Split_2..4` | jeden skill do 5 celów zamiast wariantów 2/3/4/5 celów | 2026-11-26 | decyzje_i_zmiany.md |
| O43 | `AT_Split_Hop1..4` | zastąpione jednym `AT_Split_Hop` z `ProjectileCount "4"` (wzorzec Death Archera) | 2026-11-26 | decyzje_i_zmiany.md |
| O44 | `AT_SPLIT_CARRY_SLOW` | każdy cel i tak dostaje Okulawienie; 2 sloty przenoszenia idą na inne debuffy | 2026-11-26 | decyzje_i_zmiany.md |
| O45 | Łańcuch Splittinga w stylu vanilla Ricochet / Ennervation Ray | skok nie przechodził mimo wroga w zasięgu; wzorzec Death Archera (`ProjectileCount "4"`, `IgnorePreviouslyPickedEntities`) wybrany zamiast łańcucha | 2026-11-26 | decyzje_i_zmiany.md |
| O46 | Warstwy 3 w danych (L3: Showman, drabinka, rangi II/III) | projekt przechodzi na Data + BG3SE (Lua); logika powstaje w Lua, dane zostawiają tylko elementy DANE | 2026-11-26 | decyzje_i_zmiany.md |

## Odrzucone z 2026-11-27 (koncept v5, krok 0)

| # | Co odrzucone | Dlaczego | Data | Źródło |
|---|--------------|----------|------|--------|
| O47 | Trick Shot (całkowicie): pasywki `AT_TrickShot`/`_I`/`_Hit`, statusy `AT_TRICKSHOT_ON`/`_MARK`/`_DMG_I`, Lua `Mechanics/TrickShot.lua`, testy `S.TRICKSHOT.*`/`L2.TRICKSHOT.*`/`C.SHIELD_TRICKSHOT.NO_STACK`, ikona `AT_Icon_TrickShot.png` | usunięty z konceptu v5 (pkt 14) i z moda w kroku 0 migracji; puste wpisy DEPRECATED zostają dla zgodności save'ów | 2026-11-27 | decyzje_i_zmiany.md |
| O48 | Unieruchomienie jako ciężki debuff | wypada z ciężkich debuffów, zostaje tylko przewrócenie (liczy się do Detonatora) | 2026-11-27 | decyzje_i_zmiany.md (Q7) |

## Odrzucone z 2026-11-28 (zamknięcie etapu, sprzątanie)

| # | Co odrzucone / usunięte | Dlaczego | Data | Źródło |
|---|-------------------------|----------|------|--------|
| O49 | Pliki próby rundy 3: `AT_PROBE.txt`, `AT_PROBE_DMG.txt`, `Tests/Probe.lua`, `Tests/Probe_Dmg.lua` (+ `Ext.Require`), `AttackedBy` z `Core/Events.lua`, test `S.PROBE.STATS`, wpisy `probe` w `at_registry.json`, 21 uchwytów loca (próba + nazwa pustych wpisów) | zamknięcie etapu, zgoda autora na sprzątanie | 2026-11-28 | decyzje_i_zmiany.md |
| O50 | 3 puste wpisy `AT_TrickShot*` (`DEPRECATED_STUBS = set()`) | usunięte przy zamknięciu etapu (pozostały tylko w `DEPRECATED_STUBS` w `check_mod.py`) | 2026-11-28 | decyzje_i_zmiany.md |

## Odrzucone z 2026-11-30 (pakiet 4, poprawki F1–F5, G1–G9, bisekcja crasha)

| # | Co odrzucone / usunięte | Dlaczego | Data | Źródło |
|---|-------------------------|----------|------|--------|
| O51 | Detonator jako szarża (build 7 pakietu 4) | autor: to był tylko pomysł, nie decyzja (zrobione 1:1 bez pytania — błąd procesu); po omówieniu wariantów decyzja: wariant A (teleport + cios w jednym rzucie) | 2026-11-30 | decyzje_i_zmiany.md |
| O52 | Glyph (całkowicie): `AT_Glyph`, `AT_GLYPH_AURA/MARK/READY`, RootTemplate `0d795b1f-…`, lista `AT Arrow Trickster L7 Glyph`, `Mechanics/Glyph.lua`, komenda `at_glyph`, `OWNS Glyph`, 7 uchwytów loca, Glif z list Szybkich sztuczek (5 miejsc), rejestr | test ręczny autora: Glif usunięty („do wyrzucenia"); Detonator bez +1 do limitu z glifu (limit 2); na istniejącym save'ie spell `AT_Glyph` zostaje z progresji: `!at_sync apply` (autor) go zdejmie | 2026-11-30 | decyzje_i_zmiany.md |
| O53 | Test rzutu krytyka przy 19 (debug): status `AT_DEBUG_ROLL19` (`MinimumRollResult(Attack,19);MinimumRollResult(RangedWeaponAttack,19)`), komenda `!at_roll19 on|off` (`Mechanics/DebugRoll.lua`), 2 uchwyty loca `[DEBUG]` | crash przy wczytywaniu save'a (build 20:03:32, gra zamknęła się przed `LevelGameplayStarted`); `MinimumRollResult` z typem rzutu ataku podejrzany o crash, nieużywany, niepotwierdzony (crash był od G7) | 2026-11-30 | decyzje_i_zmiany.md |
| O54 | Plik `Spell_Rush.txt` (Detonator jako szarża) | usunięty przy powrocie Detonatora do `Spell_Target.txt` (teleport + cios, wzorzec Shadow Strike `GROUND:TeleportSource(true,true)`) | 2026-11-30 | decyzje_i_zmiany.md |

## Odrzucone z 2026-12-01 do 02 (balans v2, pakiet BV2, progresja nowej klasy)

| # | Co odrzucone / usunięte | Dlaczego | Data | Źródło |
|---|-------------------------|----------|------|--------|
| O55 | Feat na poziomie 16 (`AllowImprovement` → `false` w `Progressions.lsx`) | skok na 16 (85 → 114 w modelu) to w całości Rozpęd + feat; razem dają +1 skill w każdej turze | 2026-12-01 | decyzje_i_zmiany.md |
| O56 | `AT_Tempo` na poziomie 1 (oba wiersze) w pakiecie BV2 | Tempo odblokowane dopiero na poz. 3 (ranga I: +3/+2), żeby nie było szybkiej ewolucji 1 → 3; hook `AT_Tempo_Track` zostaje na 1 | 2026-12-01 | decyzje_i_zmiany.md |
| O57 | `AT_Tempo_II` +3 m ruchu na poz. 10 (decyzja runda 2) | zastąpione: poz. 10 ranga II (+2/+1), +3 m ruchu pasywnie wypełnia poz. 10 po zdjęciu +1 akcji | 2026-12-01 | decyzje_i_zmiany.md |
| O58 | `AT_ExtraAction` i `AT_ExtraAction_20` → puste wpisy DEPRECATED (pakiet BV2 Build 6) | zawsze 1 akcja (decyzja autora v2); poz. 20 = sam Wielki finał | 2026-12-01 | decyzje_i_zmiany.md |
| O59 | `AT_DetonatorRank_II` / `AT_DetonatorRank_III` → puste wpisy DEPRECATED (pakiet BV2 Build 4) | Detonator bez rang (poz. 10, 1 Trick, raz na walkę, 2k10 bez limitu) | 2026-12-01 | decyzje_i_zmiany.md |
| O60 | Echo I 25% → 50/75/100% (pakiet BV2 Build 3) | decyzja autora balansu v2 | 2026-12-01 | decyzje_i_zmiany.md |
| O61 | Lacerating zwrot Tricka (pakiet BV2 Build 1) | Lacerating: 1 Trick, bez zwrotu (decyzja autora rdzeń klasy) | 2026-12-01 | decyzje_i_zmiany.md |
| O62 | Tempo II i Przepływ z progresji v2 (wersje 1–3) | Tempo stałe na 3 (+3/+2, 1. tura +1) od 3 do 20, bez rang, bez +3 m ruchu | 2026-12-01 | decyzje_i_zmiany.md |
| O63 | `AT_Sentinel_I` (pakiet BV2 Build 11) | Strażnik mroku: 2 rangi, pełna zmiana ID; poziom 1 usuwany, poziom 2 staje się 1, poziom 3 staje się 2 | 2026-12-01 | decyzje_i_zmiany.md |

## Odrzucone z 2026-12-02 do 03 (v1.0, ikony, ekran awansu, diagnostyka)

| # | Co odrzucone / usunięte | Dlaczego | Data | Źródło |
|---|-------------------------|----------|------|--------|
| O64 | Strzał teleportujący (całkowicie): `AT_Teleporting`, `AT_TELE_RESIST`, `AT_FIRST_SKILL`, lista `1427e7c6` (poz. 3), `Mechanics/Teleporting.lua`, `at_tele`, testy, ikona, model balansu | Rzutu wroga przed teleportem nie da się zrobić w danych (typ `Teleportation` zawsze przenosi); autor: „usuwamy całkowicie teleport, i tak jest za dużo skilli" | 2026-12-03 | decyzje_i_zmiany.md |
| O65 | Ikony autorów (10 PNG w `art/icons/`, 36 wygenerowanych DDS `AT_Icon_*`, atlas `AT_Icons` pusty) | Wyglądały jak AI slop; kierunek = ikony jak najbliżej vanilli (wzięte lub przerobione z gry) | 2026-12-03 | decyzje_i_zmiany.md |
| O66 | Nośniki rang widoczne (`Highlighted`) → ukryte (`IsHidden`): `AT_Lacerating_I` („Rozdanie"), `AT_Unlock_L2`, `AT_Sleight_I`, `AT_Unlock_L5`, `AT_PiercingRank_I` | W pasywkach widoczne tylko efekty bierne, nie skille do rzucenia; widoczne zostają opisy rang Mistrzostwo II/III | 2026-12-03 | decyzje_i_zmiany.md |
| O67 | Średni pancerz (`Proficiency(MediumArmor)` na poz. 2, opis progresji `eea18782-…`, uchwyt `h6cbe1fcd…`) | Decyzja autora A10: tylko lekki pancerz | 2026-12-02 | decyzje_i_zmiany.md |
| O68 | Wielki finał 0/0/0/1/2/4/8 → 0/0/0/1/4/8 | Decyzja autora A2 (po 3 użyciach bez dopłaty „potem 1, 4, 8") | 2026-12-02 | decyzje_i_zmiany.md |

## Uwaga

Te elementy **nie wracają do projektu bez wyraźnej decyzji autora**. Jeśli autor chce coś przywrócić, trafia to do `decyzje_i_zmiany.md` i kolejnej kondensacji.
