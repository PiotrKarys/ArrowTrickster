# Plan ikon: przekolorowane ikony z gry (2026-12-03, do decyzji autora)

Kierunek (autor, 2026-12-03): własne ikony usunięte; każda ikona = ikona z gry, przekolorowana na paletę klasy. Bez rysowania od zera.
Stan teraz: ikony z gry 1:1 jako placeholder (`decyzje_i_zmiany.md`, 2026-12-03).

## Zasada koloru (propozycja: wariant 1)
- **Turkus (kolor klasy, decyzja autora 2026-12-03)**: każdy skill i pasywka bez żywiołu. Gra prawie nie używa turkusu (akcje bronią pomarańczowe, pasywki stalowo-srebrne), więc przekolorowana ikona nie powtarza oryginału.
- **Kolor żywiołu/efektu** zamiast turkusu, gdy wpis ma żywioł albo debuff: cała ikona w tym kolorze, bez znaczka w rogu.
- **Purpura + turkus**: grupa „pokazu” (Showman i pochodne), żeby czytała się jako jedna rodzina.
- **Cień (granat/fiolet)**: skille cienia i niewidzialności.
- Status = ta sama ikona co skill lub pasywka, która go nakłada (jedna ikona na pomysł, dziedziczenie przez `using`).

| Kolor | Dla | Orientacyjnie |
|---|---|---|
| turkus | klasa (domyślny) | #2fb5a5 |
| czerwień krwi | krwawienie, Mgła krwi | #b3262c |
| zieleń trucizny | trucizna | #7fbf2a |
| ciemna zieleń (nekrotyczna) | Zgnilizna | #3f6b1f |
| pomarańcz ognia | podpalenie, Żar | #e8731a |
| fiolet | Bane | #7a3fc2 |
| biel | spowolnienie | #e8eef2 |
| bursztyn | Expose | #e0a82e |
| purpura + turkus | pokaz | #6a2a7a / #2fb5a5 |
| granat cienia | cień, znikanie, krok | #3b3f8f |
| srebro / złoto | rangi II / III | #b8bec7 / #d9a441 |

Technika: **mapa gradientu** (jasność ikony z gry → gradient ciemny → kolor → jasny), nie przesunięcie barwy. Dzięki temu cała rodzina ma identyczną paletę bez względu na kolor oryginału. Robi to skrypt w buildzie z tabeli „klucz → ikona z gry + kolor”. Źródło: `Game.pak`, `GUI/Assets/Tooltips/Icons/<ikona>.DDS` (380 px).

Kandydaci na bazę oznaczeni „/”: do wyboru po arkuszu podglądu (wszystkie nazwy sprawdzone w `tools/.cache/vanilla_icons.txt`).

## A. Skille z paska

| # | Pomysł | Wpisy | Baza z gry (kandydaci) | Kolor |
|---|---|---|---|---|
| 1 | Rozdzierająca strzała (kontener) | `AT_Lacerating`, `_Base`, `_I` | `Action_HamstringShot` / `Action_DivineStrike_Physical_Ranged` / `Action_DreadAmbusher_Ranged` / `Action_SlashingFlourish_Ranged` / `Action_Mag_BlindingShot` | turkus |
| 1a | Krwawa rana | `AT_Lacerating_Bleed`, `AT_BLEEDING_I` | ta sama baza co 1 | czerwień |
| 1b | Trucizna | `AT_Lacerating_Poison`, `AT_POISONED_I` | jw. | zieleń |
| 1c | Podpalenie | `AT_Lacerating_Burn`, `AT_BURNING_I` | jw. | pomarańcz |
| 1d | Bane | `AT_Lacerating_Bane`, `AT_BANE_I` | jw. | fiolet |
| 1e | Spowolnienie | `AT_Lacerating_Slow`, `AT_SLOWED_I` | jw. | biel |
| 1f | Odsłonięcie | `AT_Lacerating_Expose`, `AT_EXPOSED` | jw. | bursztyn |
| 2 | Salwa | `AT_Volley`, `_Base`, `AT_Unlock_L2` | `Action_Multiattack_Volley` / `Spell_Conjuration_ConjureBarrage` / `Action_HordeBreaker_Ranged` | turkus |
| 2a | Mgła krwi | `AT_Volley_BloodMist` | ta sama baza co 2 | czerwień |
| 2b | Zgnilizna | `AT_Volley_Rot` | jw. | ciemna zieleń |
| 2c | Żar (Salwa III) | `AT_Volley_III_EmbersBane` | jw. | pomarańcz |
| 3 | Celny strzał | `AT_Aimed`, `AT_AIMED_ROOTED/SLOWED` | `Action_CarefulShot` / `PassiveFeature_Sharpshooter_AllIn` | turkus |
| 4 | Rozszczepiony strzał | `AT_Split_Base`, `AT_SPLIT_DMG`, `AT_Unlock_L5` | `PassiveFeature_CurvingShot` / `Spell_Conjuration_HailOfThorns` | turkus |
| 5 | Detonator | `AT_Detonator`, `_Strike`, `AT_DETONABLE`, `AT_DETO_*` | `Spell_Abjuration_GlyphOfWarding_Detonation` / `PassiveFeature_Generic_Explosion` | turkus |
| 6 | Przebicie | `AT_Piercing_Base`, `AT_PiercingRank_I` | `Action_PiercingShot` | turkus |
| 6a | Przyszpilenie (status) | `AT_PIERCE_PINNED` | `Action_PinDown` | turkus |
| 7 | Szybka ręka | `AT_Sleight`, `_I`, `AT_SLEIGHT_CHEER` | `PassiveFeature_FastHands` / `Action_DirtyTrick_Disarm` | turkus |
| 8 | Strażnik | `AT_Sentinel`, `_Shot`, `AT_Interrupt_Sentinel`, `AT_SENTINEL_STANCE/NEXT_4` | `PassiveFeature_Sentinel_Attack` / `Action_Riposte` | turkus |
| 8a | Strażnik zużyty (status) | `AT_SENTINEL_SPENT` | `PassiveFeature_Sentinel_ZeroSpeed` | turkus |
| 9 | Krok w mroku | `AT_UmbralStep`, `AT_STEP_USED_1` | `Action_Monk_ShadowStep` / `Action_ShadowWalk` | granat |
| 10 | Teleportacja | `AT_Teleporting` | `Action_ShadowWalk` / `Spell_Conjuration_DimensionDoor` | granat |
| 11 | Znikający łucznik | `AT_Vanish_Step`, `AT_VanishingArcher`, `AT_Interrupt_Vanish`, `AT_VANISHED` | `Action_HideInPlainSight` / `Action_UmbralCloak` | granat |
| 12 | Ukłon | `AT_TakeABow`, `AT_BOW_FREE` | `Action_Panache` / `Action_Perform_Voice` | purpura + turkus |
| 13 | Wielki finał | `AT_GrandFinale`, `AT_GRAND_FINALE` | `Action_Perform_Drum` / `Action_CommandersStrike` | purpura + turkus |

## B. Pasywki i zasób

| # | Pomysł | Wpisy | Baza z gry (kandydaci) | Kolor |
|---|---|---|---|---|
| 14 | Tempo | `AT_Tempo` | `Spell_Transmutation_Haste` / `PassiveFeature_FancyFootwork` | turkus |
| 15 | Moc | `AT_Moc`, `AT_MOC_DMG` | `PassiveFeature_SavageAttacker` / `PassiveFeature_BrutalCritical` | turkus |
| 16 | Showman | `AT_Showman`, `AT_SHOW_1/ALLY/FINALE` | `Action_Perform_Lute` / `Action_Panache` | purpura + turkus |
| 17 | Publiczność | `AT_Audience`, `AT_AUDIENCE_REFUND` | `Action_InspiringLeader` | purpura + turkus |
| 18 | Ukłon (pasywka) | `AT_Bow` | `Action_Perform_Voice` | purpura + turkus |
| 19 | Kurtyna | `AT_Curtain` | `PassiveFeature_BardicInspiration_Defense` | purpura + turkus |
| 20 | Wielki pokaz | `AT_GrandShow` | `Action_Perform_Violin` / `Action_Perform_Lyre` | purpura + turkus |
| 21 | Długi pokaz | `AT_LongShow` | `PassiveFeature_DrunkenPerformance` / `Action_Bard_SongOfRest` | purpura + turkus |
| 22 | Szybkie sztuczki | `AT_QuickTricks`, `AT_QUICK_COST_*` | `Skill_Sorcerer_Passive_Metamagic_QuickenedSpell` / `PassiveFeature_ReliableTalent` | turkus |
| 23 | Ostatni trik | `AT_LastTrick`, `AT_LAST_TRICK` | `Skill_Sorcerer_Passive_BendLuck` / `Skill_Sorcerer_Passive_Metamagic_HeightenedSpell` | turkus |
| 24 | As w rękawie | `AT_ACE_MARK`, `AT_ACE_REFUND` | `PassiveFeature_Lucky_RollAdditionalDie` / `Action_Cleric_BlessingOfTheTrickster` | turkus |
| 25 | Drabinka | `AT_Ladder`, `AT_LADDER_ACTION` | `Skill_Fighter_ActionSurge` / `Action_Flurry` | turkus |
| 26 | Tarcza sztuczek | `AT_ShieldOfTricks`, `AT_SHIELD_MARK` | `Spell_Abjuration_ArmorOfAgathys` / `PassiveFeature_UncannyDodge` | turkus |
| 27 | Łucznik cienia | `AT_ShadowArcher`, `AT_IN_SHADOW` | `Action_ShroudedInShadow` / `PassiveFeature_Generic_Darkness` | granat |
| 28 | Unik | `AT_Evasion` | `PassiveFeature_Evasion` / `Action_Fighter_EvasiveFootwork` | turkus |
| 29 | Legendarna łowczyni | `AT_FabledHuntress` | `PassiveFeature_ImprovedCritical` | turkus |
| 30 | Ranga II | `AT_Ranks_II`, `AT_Mastery_II` | `PassiveFeature_ArcaneArcherLore` (wspólna baza II/III) | srebro |
| 31 | Ranga III | `AT_Ranks_III`, `AT_Mastery_III` | jw. | złoto |
| 32 | Odnowa Tricków | `AT_TricksShortRest` | `Action_Mag_KiRestoration` / `Action_Bard_RestoreBardicInspiration` | turkus |
| 33 | Zasób Tricks | `AT_Tricks` (6 plików DDS) | `SuperiorityDie` / `LuckPoint` (ikony zasobów) | turkus |

Razem 33 pomysły + 9 wariantów kolorystycznych (rodziny 1 i 2) = 42 obrazy, wszystkie z ok. 45 ikon z gry.

## Decyzje autora (2026-12-03)
- Detonator (Prestiż): turkus (najpierw złoto, gdy złoto było kolorem klasy; po zmianie klasy na turkus autor potwierdził turkus). Zgnilizna: ciemniejsza zieleń niż Trucizna. Grafika klasy autora usunięta (placeholder: ikona Łowcy z gry).
- Kolor klasy: **turkus**. Spowolnienie: **biel** (zamiast błękitu lodu).
- Expose: **bursztyn**. Grupa pokazu: **purpura + turkus** (bordo powtarzało instrumenty barda).
- Reguła: **jeśli ikona po przeróbce wygląda jak skill z gry, nie robimy jej w tej formie.**

## Sprawdzenie powtórzeń (pomiar koloru oryginałów, 2026-12-03)
Pomiar: dominujący odcień i nasycenie ikon z gry (380 px z `Game.pak`; ikony z patcha 8 tylko 64 px z atlasu `GustavX/Icons.dds`). Skrypt w scratchpadzie sesji.
Język kolorów gry:
- akcje bronią (Volley, PiercingShot, PinDown, Riposte, ActionSurge, Flurry, HailOfThorns): **pomarańcz ok. 17°**, mocno nasycone;
- pasywki i skille cienia (`PassiveFeature_*`, ShadowStep, HideInPlainSight, UmbralCloak): **stalowy błękit ok. 203°**, nasycenie niskie (srebrne);
- występy barda (Lute, Violin, Lyre, Drum, Voice): czerwień ok. 10°.

Wynik dla złota (40°): **tak, część się powtórzy** (różnica odcienia < 30°, rysunek ten sam):
- akcje bronią: Volley, ConjureBarrage, HailOfThorns, PiercingShot, PinDown, Riposte, ActionSurge, Flurry, EnfeeblingArrow, Generic_Explosion;
- już złote w grze: Haste (Tempo), ArmorOfAgathys (Tarcza), BendLuck (Ostatni trik), BlessingOfTheTrickster (As);
- bordo + złoto vs instrumenty barda: Lute, Violin, Lyre, Drum, Voice, Panache.
Bez powtórzenia: pasywki ze stalowego błękitu na złoto, granat cienia (z niskiego nasycenia na nasycony granat), warianty żywiołów.
Uwaga: przekolorowanie nigdy nie zmienia rysunku; odróżnia tylko kolor.

## Arkusz podglądu (2026-12-03)
`docs/ikony_arkusz/1_rodziny.png`, `2_skille.png`, `3_pasywki.png` (skrypt w scratchpadzie sesji; mapa gradientu: cienie → kolor → rozjaśniony kolor, dwubarwne: najjaśniejsze w 2. kolorze).
- Ikony tylko z atlasu 64 px (`SharedDev`, `GustavX`: PuncturingShot, CripplingShot, CarefulShot, EnfeeblingArrow, CurvingShot, Disarm, ShadowWalk, Panache, FancyFootwork, DrunkenPerformance, ArcaneArcherLore) to kafelki z tłem, inny styl niż reszta (świecący kontur na przezroczystym) i za mała rozdzielczość na tooltip 380 px. Odrzucone jako bazy; kandydaci Rozdzierającej zamienieni na ikony 380 px.

## Wybory autora, runda 2 (2026-12-03)
Zasady:
- Rangi II/III to ten sam skill: ta sama ikona + mały kwadracik w narożniku z cyfrą rangi, **tylko II i III** (ranga I bez kwadracika). Ikony ulepszeń przy awansie (`AT_Mastery_II/III`) też z kwadracikiem.
- Warianty widoczne dopiero po kliknięciu kontenera: kolor może być jak w grze, ale **odbicie lustrzane**. Turkus (klasa) i fiolet zaakceptowane.
- Nazwy skilli są robocze: przed tworzeniem ikon przegląd nazw (działanie + koncept klasy). Bazy „do zmiany” dobierać po działaniu, nie po nazwie.

| # | Pomysł | Wybór |
|---|---|---|
| 1 | Rozdzierająca strzała | `Action_DreadAmbusher_Ranged` |
| 2 | Salwa | `Spell_Conjuration_ConjureBarrage` |
| 3 | Celny strzał | `PassiveFeature_Sharpshooter_AllIn` |
| 4 | Rozszczepiony | `PassiveFeature_CurvingShot` (tylko 64 px z atlasu; autor: zostaje mimo to) |
| 5 | Detonator | `Spell_Abjuration_GlyphOfWarding_Detonation` |
| 6, 6a, 8a | Przebicie, Przyszpilenie, Strażnik zużyty | bez uwag (jak w tabeli) |
| 7 | Szybka ręka | do zmiany (wg działania) |
| 8 | Strażnik | `PassiveFeature_Sentinel_Attack` |
| 9 | Krok w mroku | `Action_Monk_ShadowStep` |
| 10 | Teleportacja | do zmiany (wg działania) |
| 11 | Znikający łucznik | `Action_HideInPlainSight` |
| 12 | Ukłon (skill) | `Action_Panache` (tylko 64 px z atlasu; autor: zostaje mimo to) |
| 13 | Wielki finał | `Action_Perform_Drum` |
| 14 | Tempo | `Spell_Transmutation_Haste` |
| 15 | Moc | do zmiany |
| 16 | Showman | `Action_Perform_Lute` |
| 17–20 | Publiczność, Ukłon (pasywka), Kurtyna, Wielki pokaz | do zmiany |
| 21 | Długi pokaz | `Action_Bard_SongOfRest` |
| 22 | Szybkie sztuczki | `PassiveFeature_ReliableTalent` |
| 23 | Ostatni trik | do zmiany |
| 24 | As w rękawie | `PassiveFeature_Lucky_RollAdditionalDie` |
| 25 | Drabinka | do zmiany |
| 26 | Tarcza sztuczek | do zmiany |
| 27 | Łucznik cienia | `PassiveFeature_Generic_Darkness` |
| 28 | Unik | ikona z gry bez zmian (`PassiveFeature_Evasion`; mechanika vanilli) |
| 29 | Legendarna łowczyni | do zmiany |
| 30–31 | Rangi | do zmiany (kwadracik z cyfrą) |
| 32 | Odnowa Tricków | do zmiany |
| 33 | Zasób Tricks | do zmiany |

## Otwarte
- Wybór bazy tam, gdzie jest kilku kandydatów (arkusz podglądu ikon z gry).
- Ikona klasy: projekt autora (as pik), ocena 2026-12-03 w czacie; do poprawek przed wstawieniem.

## Runda 3: kandydaci wg działania (2026-12-03, do wyboru przez autora)
Arkusze: `docs/ikony_arkusz/4_kandydaci_a.png`, `5_kandydaci_b.png` (oryginał 128 | kolor 128/64/32), `6_kwadracik_rangi.png`, `7_zasob_triki.png`. Wszystkie bazy sprawdzone w `tools/.cache/vanilla_icons.txt` i w `Game.pak` 380 px (poza `Action_Panache`: atlas 64 px).

| # | Nazwa | a) | b) | c) |
|---|---|---|---|---|
| 7 | Przetasowanie | `PassiveFeature_FastHands` | `Skill_Sorcerer_CreateSorceryPoints_1` | `Spell_Transmutation_EnhanceAbility_FoxsCunning` |
| 10 | Asysta | `Spell_Transmutation_Telekinesis` | `Action_BenignTransposition_Swap` | `Action_Monk_MobileFlourish_Teleport` |
| 15 | Atut | `Action_MagicItem_PierceTheWeak` | `TadpoleSuperPower_CullTheWeak` | `Spell_Necromancy_BestowCurse_ExtraDamage` |
| 17 | Oklaski | `PassiveFeature_DarkOnesBlessing` | `Skill_Fighter_Rally` | `PassiveFeature_FontOfInspiration` |
| 18 | Ukłon (pasywka) | `Action_Panache` (= skill 12) | `Action_Perform_Voice` | `Spell_Enchantment_Heroism` |
| 19 | Podniesienie kurtyny | `Spell_Necromancy_FalseLife` | `PassiveFeature_BardicInspiration_Defense` | `Spell_Enchantment_Heroism` |
| 20 | Wielki pokaz | `Action_Song_BardDance` | `PassiveFeature_BardicInspiration_Damage` | `Action_Perform_Violin` |
| 23 | Podwinięte rękawy | `Action_Barbarian_RecklessAttack` | `Skill_Sorcerer_Passive_TidesOfChaos` | `PassiveFeature_RelentlessEndurance` |
| 25 | Owacja na stojąco | `Skill_Fighter_ActionSurge` | `PassiveFeature_ExtraAttack` | `PassiveFeature_Generic_MultiAttackInfo` |
| 26 | Dym i lustra | `Spell_Illusion_MirrorImage` | `Spell_Illusion_Blur` | `Spell_Illusion_MinorIllusion` |
| 29 | Sokole oko | `PassiveFeature_ImprovedCritical` | `PassiveFeature_Sharpshooter_Bonuses` | `Spell_Divination_ArcaneEye` |
| 30 | Mistrzostwo trików II/III | `PassiveFeature_Generic_Tactical` | `PassiveFeature_Skilled` | `Skill_Sorcerer_Passive_Metamagic_EmpoweredSpell` |
| 31 | Oddech | `Skill_Druid_NaturalRecovery` | `Skill_Wizard_ArcaneRecovery` | `Action_Mag_KiRestoration` |
| 32 | Zasób Triki | `TidesOfChaos` | `ReactionActionPoint` | `SuperiorityDie` |

Kwadracik rangi: wariant A (ciemne pole, turkusowa ramka, II/III) albo B (pole srebrne/złote, cyfra 2/3); rysowany na 380 px w prawym dolnym rogu (35% boku).
Zasób w grze ma 3 różne obrazy: symbol bez tła (`Shared/Resources` 48), symbol na kamiennej ramce (`CC/icons_resources` 128), kolorowy prostokąt na pasku (`ActionResources_c` 44). Dziś `png_to_skill_icons.py` wstawia jeden obraz do wszystkich 6 plików.
Skalowanie (propozycja): generator zapisuje PNG 380 px (źródła 64 px skalowane w górę do 380 Lanczosem), `MIN_SIZE` w `png_to_skill_icons.py` obniżony do 380 i bez ostrzeżenia ≠ 2048.
