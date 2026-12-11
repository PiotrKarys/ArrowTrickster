# Rejestr UUID Arrow Trickster (budowa od zera)

Wszystkie UUID nowe (decyzja autora D1, 2026-12-01). Stary rejestr: repo `ArrowTrickster_old` (tag `bv2-final`), plik `uuid_registry.md`; tamte UUID nie wracają.
`check_mod.py`: każde UUID z lsx moda i z `Core/Constants.lua` musi tu być. Spelle, statusy, pasywki i uchwyty loca UUID nie mają (te ostatnie są w xml).

## Mod
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| d0f0c3a9-94e1-4132-acf9-7211431ea896 | mod ArrowTrickster (folder `ArrowTrickster_d0f0c3a9-…`) | `Mods/…/meta.lsx`, `Constants.lua` `MOD_UUID` | P0 |

## Klasa (zarezerwowane w P0, w danych od P1)
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| b7082d5b-d1d8-46ed-a777-7f56e002a233 | klasa `AT_ArrowTrickster` (ClassDescription) | `Constants.lua` `CLASS_UUID` | P0 (dane P1) |
| 1721cc40-8607-4cb9-bc82-ca69110ea8df | tabela progresji (`ProgressionTableUUID`) | `Constants.lua` `PROGRESSION_TABLE_UUID` | P0 (dane P1) |
| 8b7ef601-893c-4877-b3aa-6682e55f0cbe | zasób `AT_Tricks` (ActionResourceDefinition) | `Constants.lua` `RESOURCE_UUID` | P0 (dane P1) |

## Grafika
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| 5c469753-6172-4232-9bc4-e3c4debe82d8 | atlas ikon skilli `AT_Icons` (TextureBank, ID atlasu) | `tools/png_to_skill_icons.py` `ATLAS_UUID` → `Public/…/Content/[PAK]_ArrowTrickster/<UUID>.lsx`, `GUI/AT_Icons.lsx` | P0 |

## Klasa 1-20 (2026-12-02, wg docs/projekt_progresji.md v4)
UUID deterministyczne ze skryptu rusztowania (uuid5); wszystkie nowe.
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| a67e45f5-3e52-41c2-8937-a3ee81b5fac1 | SpellList "AT Arrow Trickster L9 Teleporting Shot" (AddSpells poz. 9: AT_Teleporting; rekomendacja nocna R3) | `Public/…/Lists/SpellLists.lsx` | poz. 9 |
| 9c2258d5-419f-594b-8da8-c371853cb83d | SpellList "AT Arrow Trickster L10 Detonator" (AddSpells poz. 10: AT_Detonator) | `Public/…/Lists/SpellLists.lsx` | poz. 1-20 |
| 8b37b036-f768-5a78-a943-914d5457953f | SpellList "AT Arrow Trickster L20 Grand Finale" (AddSpells poz. 20: AT_GrandFinale) | `Public/…/Lists/SpellLists.lsx` | poz. 1-20 |
| 9bc7cdb2-1dd5-5365-89c7-63875f0d39e1 | PassiveList "AT Arrow Trickster Choice A (Performance Style)" (SelectPassives: AT_Tempo,AT_Showman) | `Public/…/Lists/PassiveLists.lsx` | poz. 1-20 |
| a9d677f5-0eb0-554a-8f20-99debc6c263f | PassiveList "AT Arrow Trickster Choice B (Stage Act)" (SelectPassives: AT_Audience,AT_LongShow) | `Public/…/Lists/PassiveLists.lsx` | poz. 1-20 |
| 10feaa8a-d74e-5a4e-8f04-b381ddbab728 | SkillList "AT Arrow Trickster Skill List" (SelectSkills poz. 1) | `Public/…/Lists/SkillLists.lsx` | poz. 1-20 |
| 08b92290-c3fb-52db-97e0-6e4d31657f1e | DefaultValue Abilities (Zr, Cha) | `Public/…/DefaultValues/Abilities.lsx` | poz. 1-20 |
| dd659c1b-7d4b-591d-ab18-73a768356466 | DefaultValue Skills | `Public/…/DefaultValues/Skills.lsx` | poz. 1-20 |
| 226e0819-fec1-521d-b7ba-1af43f9060e5 | LevelMapSeries AT_Moc (Moc 1k4/2k4/3k4 od 1/5/9) | `Public/…/Levelmaps/LevelMapValues.lsx` | poz. 1-20 |
| ccb8f088-32d8-5f75-bde7-e1433c9bb49d | LevelMapSeries AT_MocHalf (polowa Mocy: 1k4) | `Public/…/Levelmaps/LevelMapValues.lsx` | poz. 1-20 |
| 74e2110e-2ad8-5023-a429-348f9b11d0bc | LevelMapSeries AT_SkillBonus (premia skilli +1/+2/+3 od 5/9/12) | `Public/…/Levelmaps/LevelMapValues.lsx` | poz. 1-20 |
| 18c96caf-ebaa-554d-ab25-84af5429117a | Progression poz. 1 (multiclass) | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| bad0ef40-48b3-5b5d-a7ef-08ba3ba1d1c8 | Progression poz. 1 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 65a71734-a22c-5577-bd32-857bd89fd849 | Progression poz. 2 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 416c8a4b-af19-57a7-8635-9daf5dcb2d5d | Progression poz. 3 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| f7bacc46-042f-57fe-a359-b616d63d2170 | Progression poz. 4 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| efd8dba5-0221-5e4a-9ad1-6cc8eab97f26 | Progression poz. 5 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 0e993e7c-c66b-5b6e-8009-83877b3c3014 | Progression poz. 6 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 3729541a-493a-5ebb-af08-7f59fa8da203 | Progression poz. 7 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| e324c6f9-2278-5716-982e-5c7ec15ba227 | Progression poz. 8 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 9e1c7330-b08f-5f1c-a2f8-df104ecbaf62 | Progression poz. 9 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 48cb3f6c-5741-5162-9b58-8874d375dc89 | Progression poz. 10 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 6b94ab36-1c84-5285-9215-9d93d31ae9c7 | Progression poz. 11 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| c88d5520-434d-590f-bbd5-cec029ea47f1 | Progression poz. 12 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 2055d43f-8c8c-5194-bd69-41718ef5cdfd | Progression poz. 13 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 42e3e3b1-8fdd-5b5b-9dc8-b3fb052f2d95 | Progression poz. 14 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| ed669cce-9663-5d83-a6b8-0d21c7148323 | Progression poz. 15 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| dd89c256-b2dd-5278-aca7-4945b2141331 | Progression poz. 16 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| f5692068-cb82-586f-baa8-84e4ef102765 | Progression poz. 17 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| e2d7aa34-728c-5c68-88e7-bd0321a4bfcb | Progression poz. 18 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 5e74cbde-66ba-5a51-ac6f-97652b7a22ef | Progression poz. 19 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 74e18df5-133f-5634-97e3-1b38df3ec8b0 | Progression poz. 20 | `Public/…/Progressions/Progressions.lsx` | poz. 1-20 |
| 4eb0dc56-e844-587e-839f-18cfe30bf4a0 | ProgressionDescription pd.pool.progression.1 | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 50c0b7cd-e67c-5625-9aa1-97011ee9fbba | ProgressionDescription pd.pool.progression.1.multi | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 02ffdfbd-0e94-5041-ad6d-648b255042fb | ProgressionDescription pd.pool.progression.4 | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 0249dbcb-2e01-5715-9e43-2092969bca0f | ProgressionDescription pd.pool.progression.8 | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 9166b722-f9bf-5c29-b8a5-9e5ab4c1fcb8 | ProgressionDescription pd.pool.progression.12 | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| d7a2f184-1e43-4381-a48f-c7c1d7c0fbc8 | ProgressionDescription pd.pool.progression.16 | `Public/…/Progressions/ProgressionDescriptions.lsx` | 2026-12-06 |
| 4d51addb-54ea-52eb-89a8-2df9649f0f54 | ProgressionDescription pd.save.dex | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 73a42c1d-c9f7-56ec-addb-6a685a89c64c | ProgressionDescription pd.save.cha | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| d24a440e-cf44-549e-830b-bca55382098f | ProgressionDescription pd.armor.light | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| eea18782-1c1b-5e51-8bfc-1a8424099785 | ProgressionDescription pd.armor.medium — **usunięty 2026-12-02 (A10: bez średniego pancerza), nie używać ponownie** | — | — |
| 4bd742a2-e9af-5cf4-89d7-61993e849a8c | ProgressionDescription pd.weapon.bows | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 802ee181-874c-5fce-93dd-e637c987ce2f | ProgressionDescription pd.weapon.crossbows | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| a5e892fa-4867-56e9-9da1-019e2c144809 | ProgressionDescription pd.weapon.daggers | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| f0989a0c-ad81-58d4-9502-f4aed12809b7 | ProgressionDescription pd.weapon.simple | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| 68b790c8-e069-55cb-bf7d-5e0f397f933b | ProgressionDescription pd.choice.A | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |
| ad012e6b-5269-56d7-9e01-e01931f6285a | ProgressionDescription pd.choice.B | `Public/…/Progressions/ProgressionDescriptions.lsx` | poz. 1-20 |

## Efekty DA (Przebijajacy strzal, Strzal teleportujacy)
Przeniesione 1:1 ze starej klasy (plan pkt 1a: wlasne UUID zasobow z prefiksem `AT_`, bez kolizji); sciezki w `Content/[PAK]_ArrowTrickster/*.lsx` przepisane na folder nowego moda. Opis z rejestru starej klasy:
| Co | UUID |
|---|---|
| Zasob efektu `AT_VFX_Spells_DRC_Shadow_Ribbon` (kopia DA bf8a9758-912c-0c9b-72f0-0f213c82ebc9, pakiet 3 build 5b, 2026-11-30; plik: Content/[PAK]_ArrowTrickster/6cf86eaa-fa70-40df-96df-8357e3991ce5.lsx; Assets/Effects/Effects_Banks/AT_VFX_Spells_DRC_Shadow_Ribbon.lsfx) | 6cf86eaa-fa70-40df-96df-8357e3991ce5 |
| Zasob efektu `AT_VFX_Dark_Body_PrepareEffect` (kopia DA 51991d53-e20c-3c14-074c-9d3302b7fc26, pakiet 3 build 5b, 2026-11-30; plik: Content/[PAK]_ArrowTrickster/995a68f2-9898-41f3-b892-915038d51836.lsx; Assets/Effects/Effects_Banks/AT_VFX_Dark_Body_PrepareEffect.lsfx) | 995a68f2-9898-41f3-b892-915038d51836 |
| Zasob efektu `AT_VFX_Spells_Cast_Monk_Projectile_FangOfFireSnake_CastFX_Textkey_01_DRC_WrXbow_Purple` (kopia DA a2da5582-e7df-0a9b-298f-9bba304d514a, pakiet 3 build 5b, 2026-11-30; plik: Content/[PAK]_ArrowTrickster/c51188b9-fb7e-403c-8252-544d438b0939.lsx; Assets/Effects/Effects_Banks/AT_VFX_Spells_Cast_Monk_..._WrXbow_Purple.lsfx) | c51188b9-fb7e-403c-8252-544d438b0939 |
| Zasob efektu `AT_VFX_Enemies_ShadowHound_UmbraEntangle_Cast_Root_Textkey_01_DRC_SingleTarget` (kopia DA 91c0d526-a0e6-10b3-fa78-7b46c2d44e04, pakiet 3 build 5b, 2026-11-30; plik: Content/[PAK]_ArrowTrickster/4556a22d-41ba-4035-a465-b2ee3047900d.lsx; Assets/Effects/Effects_Banks/AT_VFX_Enemies_..._DRC_SingleTarget.lsfx) | 4556a22d-41ba-4035-a465-b2ee3047900d |
| MultiEffectInfo `AT_Mark_PrepareEffect` (Teleporting PrepareEffect) (kopia DA 98b85075-f7b5-498f-96fe-9509d191dc81, pakiet 3 build 5b, 2026-11-30; plik: MultiEffectInfos/2908cce7-75fc-4974-a288-0838dd77b435.lsx) | 2908cce7-75fc-4974-a288-0838dd77b435 |
| MultiEffectInfo `AT_Door_CastEffect` (Teleporting CastEffect) (kopia DA daa8207c-4779-4a5d-b081-06764b82c291, pakiet 3 build 5b, 2026-11-30; plik: MultiEffectInfos/51159429-494a-43d7-ba48-89dbe6aa5f93.lsx) | 51159429-494a-43d7-ba48-89dbe6aa5f93 |
| MultiEffectInfo `AT_Door_PositionEffect` (Teleporting PositionEffect) (kopia DA 1fb9bce0-f7f2-424b-aa6d-3453964f2463, pakiet 3 build 5b, 2026-11-30; plik: MultiEffectInfos/85f0abae-ef16-4d90-bd70-54db7c3d65a5.lsx) | 85f0abae-ef16-4d90-bd70-54db7c3d65a5 |
| MultiEffectInfo `AT_Door_BeamEffect` (Teleporting DisappearEffect) (kopia DA d345a404-61a9-401c-a458-de51e7a89c59, pakiet 3 build 5b, 2026-11-30; plik: MultiEffectInfos/ab17058d-c01c-45d2-881a-a8f0618b8bfc.lsx) | ab17058d-c01c-45d2-881a-a8f0618b8bfc |
| Zasob efektu AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_HandFX_01_DRC (Przebijajacy strzal, poprawka G2; kopia DA 2416620b-02b9-0844-f496-50eae6734c08, plik Assets/Effects/Effects_Banks/AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_HandFX_01_DRC.lsfx) | df5b5d0d-5f82-4109-bfec-572b94177437 |
| Zasob efektu AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_ArcaneShot_Quiver_01_DRC (Przebijajacy strzal, poprawka G2; kopia DA be332d01-b267-5cbf-aff1-3825b89029f6, plik Assets/Effects/Effects_Banks/AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_ArcaneShot_Quiver_01_DRC.lsfx) | 2a19147d-a99a-4587-b6b5-7f137639cdfd |
| Zasob efektu AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_Arrow_01_DRC (Przebijajacy strzal, poprawka G2; kopia DA d2441215-645b-15d7-36aa-ee01668148cf, plik Assets/Effects/Effects_Banks/AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_Arrow_01_DRC.lsfx) | b2b92e91-5397-4125-bdd7-07d95bc77f6b |
| Zasob efektu AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_Arrow_02_DRC (Przebijajacy strzal, poprawka G2; kopia DA e9386689-83ed-580e-2e76-931ac27d9f54, plik Assets/Effects/Effects_Banks/AT_VFX_Spells_Prepare_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_Arrow_02_DRC.lsfx) | 0a3c3205-e8ec-4718-a4b2-fc4cae7a2712 |
| Zasob efektu AT_VFX_Spells_Cast_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_CastFX_01_DRC (Przebijajacy strzal, poprawka G2; kopia DA 2395b8ca-3f5b-a2f5-e49a-1b2fee0466ee, plik Assets/Effects/Effects_Banks/AT_VFX_Spells_Cast_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_CastFX_01_DRC.lsfx) | 571291c7-5cba-42c9-b653-380dbda5d37e |
| Zasob efektu AT_VFX_Spells_Cast_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_Arrow_01_DRC (Przebijajacy strzal, poprawka G2; kopia DA 2abcb0ab-2088-075d-093f-2ad509045e1b, plik Assets/Effects/Effects_Banks/AT_VFX_Spells_Cast_Fighter_ArcaneArcher_ArcaneShot_PiercingArrow_Arrow_01_DRC.lsfx) | 8e54bc4a-81be-4799-b5a9-a0b0ccf40ecb |
| MultiEffectInfo AT_Pierce_PrepareEffect (Przebijajacy strzal, poprawka G2; kopia DA b4521ea2-287e-472d-9d81-af57f6d0e890) | cd8aef7b-9f65-4cf3-a074-0f6413df2212 |
| MultiEffectInfo AT_Pierce_CastEffect (Przebijajacy strzal, poprawka G2; kopia DA 9055902c-42c1-481a-bd31-7cff322374b8) | a59737e7-fe62-4eb3-9029-1a374dbc96b1 |


## Skille przez AddSpells (2026-12-04, przebudowa bez rang, zadanie 1)
Nowe listy `AddSpells` (uuid4). Tagi `AT_SKILL_*` i ich 7 wpisów ProgressionDescription (968acd08, baf46b72, 4df2e8a6, 0d4ca98c, 99c0f138, d7ddf2ef, 9ac6981c) usunięte; UUID nie wracają.
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| 74e64130-c12d-4036-a5e6-9fc9f9adbbd0 | SpellList "AT Arrow Trickster L1 Lacerating" (AddSpells poz. 1, oba węzły: AT_Lacerating) | `Public/…/Lists/SpellLists.lsx` | 2026-12-04 |
| 7d0ccb84-4351-4b8a-aed1-7a95e21eb4d5 | SpellList "AT Arrow Trickster L2 Volley Umbral Step" (AddSpells poz. 2: AT_Volley, AT_UmbralStep) | `Public/…/Lists/SpellLists.lsx` | 2026-12-04 |
| fd0f9cb3-a0af-44be-8b75-c3f2020ffa2c | SpellList "AT Arrow Trickster L5 Split" (AddSpells poz. 4: AT_Split; nazwa listy historyczna, audyt E) | `Public/…/Lists/SpellLists.lsx` | 2026-12-04 |
| 4c8b5c63-6f47-4ff0-b925-5eec4cbceb10 | SpellList "AT Arrow Trickster L8 Piercing" (AddSpells poz. 8: AT_Piercing_I) | `Public/…/Lists/SpellLists.lsx` | 2026-12-04 |

## Próba: karta jako pocisk (2026-12-03, do usunięcia po próbie)
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| 1d62a4ba-f511-468b-9e35-7ec34c895bcc | pocisk (RootTemplate projectile) `AT_Probe_Projectile_Card`, model vanilli DEC_GEN_Cards_A, Scale 1 | `Public/…/RootTemplates/1d62a4ba-….lsx`, `AT_Probe_CardShot` Trajectories | próba karty, **usunięta 2026-12-04** (audyt A1; pliki w `backup/proba_card_2026-12-04/`, poza gitem) |
| 7421b3ba-e073-40ce-9922-ea398fd980de | pocisk `AT_Probe_Projectile_CardBig`, ten sam model, Scale 3 | `Public/…/RootTemplates/7421b3ba-….lsx`, `AT_Probe_CardShotBig` Trajectories | próba karty, **usunięta 2026-12-04** (audyt A1; pliki w `backup/proba_card_2026-12-04/`, poza gitem) |
| ad225e96-3099-467c-af80-cc7388b36adf | postać (RootTemplate character) `AT_TestDummy` „Manekin AT”, dziecko vanilli `Humans_Female_Teaser` (dc0bfbbe-…, Stats Commoner) z `DisplayName` | `Public/…/RootTemplates/ad225e96-3099-467c-af80-cc7388b36adf.lsx`, `Core/Constants.lua` `C.TEMPLATES.DUMMY` | manekin testów |

## Efekty Teleportujacego strzalu (2026-12-11, pakiet C, nowe UUID zamiast AT_Mark_*/AT_Door_*)
Kopie oprawy DA / BV2 (`Teleportation_DRC_Door`) z nowymi UUID; stare MEI `AT_Mark_*`/`AT_Door_*` i ich zasoby (sekcja wyzej) zostaja do osobnego kroku porzadkowego. Spell `AT_Teleporting` (`tools/stats_src/Spell_Teleportation.txt`).
| UUID | Co | Gdzie | Od |
|---|---|---|---|
| 4e7a725a-0690-4d11-93ec-ffe0bd4c2f03 | Zasob efektu `AT_VFX_Tele_Ribbon` (kopia DA bf8a9758-912c-0c9b-72f0-0f213c82ebc9; Teleportujacy strzal) | `Content/[PAK]_ArrowTrickster/4e7a725a-0690-4d11-93ec-ffe0bd4c2f03.lsx`, `Assets/Effects/Effects_Banks/AT_VFX_Tele_Ribbon.lsfx` | pakiet C |
| c5337741-428c-420f-8e92-cec35379cdb8 | Zasob efektu `AT_VFX_Tele_DarkBody` (kopia DA 51991d53-e20c-3c14-074c-9d3302b7fc26; Teleportujacy strzal) | `Content/[PAK]_ArrowTrickster/c5337741-428c-420f-8e92-cec35379cdb8.lsx`, `Assets/Effects/Effects_Banks/AT_VFX_Tele_DarkBody.lsfx` | pakiet C |
| b5419a04-50e0-4a3c-b8b1-9252356bd431 | Zasob efektu `AT_VFX_Tele_Purple` (kopia DA a2da5582-e7df-0a9b-298f-9bba304d514a; Teleportujacy strzal) | `Content/[PAK]_ArrowTrickster/b5419a04-50e0-4a3c-b8b1-9252356bd431.lsx`, `Assets/Effects/Effects_Banks/AT_VFX_Tele_Purple.lsfx` | pakiet C |
| 7b9b288d-6919-423b-9d51-6de35d5638c3 | Zasob efektu `AT_VFX_Tele_Umbra` (kopia DA 91c0d526-a0e6-10b3-fa78-7b46c2d44e04; Teleportujacy strzal) | `Content/[PAK]_ArrowTrickster/7b9b288d-6919-423b-9d51-6de35d5638c3.lsx`, `Assets/Effects/Effects_Banks/AT_VFX_Tele_Umbra.lsfx` | pakiet C |
| 2093b258-645f-4ccd-81eb-bf13f375a6eb | MultiEffectInfo `AT_Tele_PrepareEffect` (PrepareEffect Teleportujacego strzalu; kopia DA 98b85075-f7b5-498f-96fe-9509d191dc81) | `MultiEffectInfos/2093b258-645f-4ccd-81eb-bf13f375a6eb.lsx` | pakiet C |
| 2114f07d-3d6b-4e60-b796-674324e6942d | MultiEffectInfo `AT_Tele_CastEffect` (CastEffect Teleportujacego strzalu; kopia DA daa8207c-4779-4a5d-b081-06764b82c291) | `MultiEffectInfos/2114f07d-3d6b-4e60-b796-674324e6942d.lsx` | pakiet C |
| ee99ffc0-6f20-4d12-a410-46ba75d6ea82 | MultiEffectInfo `AT_Tele_PositionEffect` (PositionEffect Teleportujacego strzalu; kopia DA 1fb9bce0-f7f2-424b-aa6d-3453964f2463) | `MultiEffectInfos/ee99ffc0-6f20-4d12-a410-46ba75d6ea82.lsx` | pakiet C |
| 4dda3787-3e8e-4c16-a19e-484cdf0daf7b | MultiEffectInfo `AT_Tele_DisappearEffect` (DisappearEffect Teleportujacego strzalu; kopia DA d345a404-61a9-401c-a458-de51e7a89c59) | `MultiEffectInfos/4dda3787-3e8e-4c16-a19e-484cdf0daf7b.lsx` | pakiet C |
