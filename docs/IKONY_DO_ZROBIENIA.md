# Ikony do zrobienia: brief dla osobnej sesji (stan 2026-12-03)

Samodzielny opis: wszystko, co ustalił autor w rozmowie z 2026-12-03. Szczegóły i historia: `docs/IKONY_PLAN.md` (kolory, pomiary, wybory), `docs/NAZWY_PRZEGLAD.md` (nazwy), arkusze `docs/ikony_arkusz/*.png`.
Nazwy w tabeli = **nowe nazwy PL** (wdrożone w loca); EN bez zmian.

## Zasady (decyzje autora)
1. **Każda ikona = ikona z gry przekolorowana**, bez rysowania od zera. Reguła: jeśli po przeróbce wygląda jak skill z gry, nie robimy jej w tej formie.
2. **Kolor klasy: turkus** (#2fb5a5) dla skilli i pasywek bez żywiołu. Gra nie używa turkusu: akcje bronią są pomarańczowe (~17°), pasywki stalowo-srebrne (~203°).
3. **Kolory efektów:** Krwawienie czerwień #b3262c, Zatrucie zieleń #7fbf2a, Zgnilizna ciemna zieleń #3f6b1f, Rozżarzenie/Żar pomarańcz #e8731a, Zguba fiolet #7a3fc2, Okulawienie biel #e8eef2, Odsłonięcie bursztyn #e0a82e, cień granat #3b3f8f, grupa pokazu purpura + turkus (#6a2a7a / #2fb5a5).
4. **Warianty w kontenerze** (widoczne dopiero po kliknięciu kontenera, np. Rozdanie: Krwawienie): kolor może być jak w grze, ale **odbicie lustrzane** bazy. Kontener w turkusie.
5. **Rangi II i III** to ten sam skill: ta sama ikona + **mały kwadracik w narożniku z cyfrą rangi**, tylko II i III (ranga I bez kwadracika). Ikony ulepszeń przy awansie (`AT_Mastery_II/III`) też z kwadracikiem.
6. **Technika koloru: mapa gradientu** (jasność ikony → cień koloru → kolor → rozjaśniony kolor; dwubarwne: najjaśniejsze w 2. kolorze). Gotowe w `tools/icons/preview_sheet.py` (funkcja `gradient_map`); tam też opis wypakowania ikon z gry.
7. **Statusy** dziedziczą ikonę skilla/pasywki, która je nakłada (jedna ikona na pomysł; `using` w statach).
8. Unik (`AT_Evasion`) zostaje z ikoną z gry bez zmian (mechanika z gry).
9. Bazy „do zmiany” dobierać **po działaniu** (kolumna „co robi”), nie po nazwie.

## Tabela

| # | Nazwa PL (EN) | Wpisy | Co robi | Baza z gry | Kolor / dodatki |
|---|---|---|---|---|---|
| 1 | Rozdanie (Lacerating Arrow) | `AT_Lacerating`, `_Base`, `_I`, `_II`, `_III` | strzał + wybrany debuff z 6 | `Action_DreadAmbusher_Ranged` | turkus; II/III z kwadracikiem |
| 1a–f | Rozdanie: Krwawienie / Zatrucie / Rozżarzenie / Zguba / Okulawienie / Odsłonięcie | warianty `AT_Lacerating_*` + statusy `AT_BLEEDING/POISONED/BURNING/BANE/SLOWED_I/II`, `AT_EXPOSED` | nakłada status | ta sama, **lustro** | kolor efektu (pkt 3) |
| 2 | Deszcz sztuczek (Trick Volley) | `AT_Volley`, `_Base`, `_II`, `_III`, `AT_Unlock_L2` | deszcz strzał 3 m, zestaw 2 debuffów | `Spell_Conjuration_ConjureBarrage` | turkus; II/III kwadracik |
| 2a–c | Krwawa mgła / Zgnilizna / Żar i zguba | `AT_Volley_BloodMist`, `_Rot`, `_III_EmbersBane` | zestawy debuffów | ta sama, **lustro** | czerwień / ciemna zieleń / pomarańcz |
| 3 | Gwóźdź programu (Aimed Shot) | `AT_Aimed` (+II, III), statusy `AT_AIMED_ROOTED/SLOWED` | ciężki strzał, unieruchamia | `PassiveFeature_Sharpshooter_AllIn` | turkus; II/III kwadracik |
| 4 | Seria (Splitting Shot) | `AT_Split_Base`, `AT_SPLIT_DMG`, `AT_Unlock_L5` | strzała odbija się do 5 celów | `PassiveFeature_CurvingShot` (tylko 64 px, autor akceptuje) | turkus |
| 5 | Prestiż (Detonator) | `AT_Detonator`, `_Strike`, `AT_DETONABLE`, `AT_DETO_*` | teleport + cios sztyletem odpala debuffy | `Spell_Abjuration_GlyphOfWarding_Detonation` | turkus (decyzja autora 2026-12-03) |
| 6 | Przebicie (Piercing Shot) | `AT_Piercing_Base`, `AT_PiercingRank_I`, `_II` | linia 20 m, rzut Siły, powalenie | `Action_PiercingShot` | turkus; II kwadracik |
| 6a | Przygwożdżony (status) | `AT_PIERCE_PINNED` | leży do końca następnej tury | `Action_PinDown` | turkus |
| 7 | Przetasowanie (Sleight of Hand) | `AT_Sleight` (+II, III), `_I`, `AT_SLEIGHT_CHEER` | akcja dodatkowa: odzyskaj Triki; II +1k4 do ataku dla drużyny; III następna zdolność nie jest powtórką | **do wyboru wg działania** | turkus; II/III kwadracik |
| 8 | Odwrócenie uwagi (Umbral Sentinel) | `AT_Sentinel`, `AT_Interrupt_Sentinel`, `AT_Sentinel_Shot`, `AT_SENTINEL_STANCE/NEXT_4` | przełącznik: anuluje atak wroga na sojusznika | `PassiveFeature_Sentinel_Attack` | turkus |
| 8a | Odwrócenie uwagi wyczerpane | `AT_SENTINEL_SPENT` | status | `PassiveFeature_Sentinel_ZeroSpeed` | turkus |
| 9 | Mignięcie (Umbral Step) | `AT_UmbralStep` (+II, III), `AT_STEP_USED_*` | teleport 18 m, akcja dodatkowa | `Action_Monk_ShadowStep` | granat; II/III kwadracik |
| 10 | Asysta (Teleporting Shot) | `AT_Teleporting` | strzał przenosi stwora; sojusznik: leczenie i podniesienie, wróg: obrażenia + rzut Charyzmy | **do wyboru wg działania** | turkus |
| 11 | Wyparowanie (Vanishing Archer) | `AT_Vanish_Step`, `AT_VanishingArcher`, `AT_Interrupt_Vanish`, `AT_VANISHED` | reakcja: niewidzialność + teleport 3 m | `Action_HideInPlainSight` | granat |
| 12 | Ukłon (Take a Bow) | `AT_TakeABow`, `AT_BOW_FREE` | następna zdolność za 0 Trików | `Action_Panache` (tylko 64 px, autor akceptuje) | purpura + turkus |
| 13 | Wielki finał (Grand Finale) | `AT_GrandFinale`, `AT_GRAND_FINALE` | 3 Szybkie sztuczki bez dopłaty | `Action_Perform_Drum` | purpura + turkus |
| 14 | Rytm (Tempo) | `AT_Tempo` | +2 Triki na start tury | `Spell_Transmutation_Haste` | turkus |
| 15 | Atut (Trickster's Edge) | `AT_Moc`, `AT_MOC_DMG` | dodatkowe obrażenia na celach z moim debuffem | **do wyboru wg działania** | turkus |
| 16 | Mistrz ceremonii (Showman) | `AT_Showman`, `AT_SHOW_1/ALLY/FINALE` | różne zdolności z rzędu budują pokaz | `Action_Perform_Lute` | purpura + turkus |
| 17 | Oklaski (Audience) | `AT_Audience`, `AT_AUDIENCE_REFUND` | zabicie wroga z moim debuffem → +1 Trik | **do wyboru wg działania** | purpura + turkus |
| 18 | Ukłon (pasywka) | `AT_Bow` | daje skill Ukłon | **do wyboru** (albo ta sama co 12) | purpura + turkus |
| 19 | Podniesienie kurtyny (Curtain Call) | `AT_Curtain` | start walki: tymczasowe PW jak za 2 Triki | **do wyboru wg działania** | purpura + turkus |
| 20 | Wielki pokaz (Grand Show) | `AT_GrandShow` | po 4. zdolności pokazu + Charyzma do obrażeń | **do wyboru wg działania** | purpura + turkus |
| 21 | Bis (Long Show) | `AT_LongShow` | lekkie debuffy trwają 3 tury | `Action_Bard_SongOfRest` | purpura + turkus |
| 22 | Szybkie sztuczki (Quick Tricks) | `AT_QuickTricks`, `AT_QUICK_COST_*` | przełącznik: akcja kosztuje Triki (dopłata 1, 2, 4, 8) | `PassiveFeature_ReliableTalent` | turkus |
| 23 | Podwinięte rękawy (Last Trick) | `AT_LastTrick`, `AT_LAST_TRICK` | start tury z 0 Trików → przewaga | **do wyboru wg działania** | turkus |
| 24 | As w rękawie (Ace) | `AT_ACE_MARK`, `AT_ACE_REFUND` | pudło → przewaga na następny atak | `PassiveFeature_Lucky_RollAdditionalDie` | turkus |
| 25 | Owacja na stojąco (Refund Ladder) | `AT_Ladder`, `AT_LADDER_ACTION` | krytyk/zabójstwo/4. zdolność → zwrot akcji, akcji dodatkowej, Triku | **do wyboru wg działania** | turkus |
| 26 | Dym i lustra (Shield of Tricks) | `AT_ShieldOfTricks`, `AT_SHIELD_MARK` | wydany Trik → tymczasowe PW | **do wyboru wg działania** | turkus |
| 27 | Zgaszone światło (Shadow Archer) | `AT_ShadowArcher`, `AT_IN_SHADOW` | widzenie w ciemności; w zaciemnieniu tańsze zdolności | `PassiveFeature_Generic_Darkness` | granat |
| 28 | Odskok (Evasion) | `AT_Evasion` | mechanika z gry | `PassiveFeature_Evasion` **bez zmian** | — |
| 29 | Sokole oko (Fabled Huntress) | `AT_FabledHuntress` | krytyk na 19–20 | **do wyboru wg działania** | turkus |
| 30 | Mistrzostwo trików II / III | `AT_Mastery_II/III`, `AT_Ranks_II/III` | opis ulepszeń skilli | **do wyboru** | turkus + kwadracik II / III |
| 31 | Oddech (Catch Your Breath) | `AT_TricksShortRest` | krótki odpoczynek odnawia połowę Trików | **do wyboru wg działania** | turkus |
| 32 | Zasób Triki | `AT_Tricks` (6 plików `AT_Tricks.DDS`) | zasób klasy | **do wyboru** (ikony zasobów z gry: `GUI/Assets/Shared/Resources`) | turkus; osobny potok (`TRICKS` w `tools/png_to_skill_icons.py`) |

## Technika i potok
- Źródła: `Game.pak` → `Public/Game/GUI/Assets/Tooltips/Icons/<ikona>.DDS` (380 px, przezroczyste tło); ikony z patcha 8 tylko w atlasach 64 px (`Icons.pak`). Wypakowanie: nagłówek `tools/icons/preview_sheet.py`.
- Wyjście dla buildu: `art/icons/AT_Icon_<Nazwa>.png` + `data "Icon"` w `tools/stats_src`; `build.ps1` → `tools/png_to_skill_icons.py` (atlas + DDS). **Uwaga:** narzędzie wymaga PNG ≥ 1024 px (`MIN_SIZE`), a źródła z gry mają 380 px (i 64 px): trzeba zdecydować, czy skalować w górę przy generowaniu, czy obniżyć `MIN_SIZE` (dziś ostrzega też przy ≠ 2048).
- Ikony z gry trzymamy poza repo (pliki gry); w repo tylko wynik (PNG) i przepis (tabela „klucz → baza + kolor + lustro + kwadracik”), najlepiej jako generator w `tools/icons/`.
- Kwadracik rangi: wygląd do ustalenia z autorem (np. ciemne pole z turkusową ramką i cyfrą II/III w prawym dolnym rogu).
- Podgląd do akceptacji przed podpięciem: arkusz jak `docs/ikony_arkusz/`.

## Otwarte
- Bazy „do wyboru” (pozycje 7, 10, 15, 17–20, 23, 25, 26, 29–32): kandydaci z gry wg działania, arkusz do wyboru przez autora.
- Wygląd kwadracika rangi.
- Skalowanie 380 → PNG dla potoku.
- Mignięcie: zmiana oprawy teleportu (kolor dymu albo błysk zamiast dymu): osobne zadanie, `docs/NAZWY_PRZEGLAD.md`.
