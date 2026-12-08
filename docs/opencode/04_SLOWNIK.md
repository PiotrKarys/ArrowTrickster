# Słownik projektu Arrow Trickster (docs/opencode/04_SLOWNIK.md)

## Identyfikatory i prefiksy

| Element | Wartość | Uwagi |
|---------|---------|-------|
| Mod (folder) | `ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896` | `Mods/` i `Public/` |
| Mod UUID | `d0f0c3a9-94e1-4132-acf9-7211431ea896` | |
| Klasa | szkielet łotra (tag klasy łotra) | tożsamość łotra w dialogach |
| Zasób | `AT_Tricks` | ActionResource, pasek zasobu |
| ModTable Lua | `ArrowTrickster` | |
| ModVars | `AT_State` (klucze płaskie) | stan Lua |
| Logi | `[AT]` | prefix w konsoli SE |
| Komendy Lua | `at_*` | np. `at_test`, `at_sync`, `at_probe`, `at_bridge` |
| Prefiks statów/statusów | `AT_` | każdy nowy obiekt |
| Testy | `Tests/Cases/<Mechanika>.lua` | |

## Kluczowe UUID (do uzupełnienia z uuid_registry.md)

| Obiekt | UUID | Gdzie |
|--------|------|-------|
| Mod Arrow Trickster | `d0f0c3a9-94e1-4132-acf9-7211431ea896` | `Mods/`, `Public/` |
| Klasa Arrow Trickster | `AT_ArrowTrickster` | `uuid_registry.md` |
| Zasób Tricks | `AT_Tricks` | ActionResource |
| UnlockLevelCurve | `a2ffd0e4-c407-8642-2611-c934ea0b0a77` | mod referencyjny poziomów 13–20 |
| Duskblade | `0b9fe8cc-f707-9980-cd34-dad38c6640d3` | mod referencyjny |
| Death Archer | `5cb691ff-7296-7dab-f77e-52a87387a1c5` | mod referencyjny, `.pak` |
| Domyślne umiejętności poz. 1 | `aab8e130-…` (TableUUID), `a1f9b9ad-b807-47cc-ab02-f1543326e6b9` | `DefaultValues/Skills.lsx`, `uuid_registry.md` |
| Tag klasy (tymczasowy) | `f8a0608b-…` (Rogue vanilli) | do rewizji |
| EquipmentLists (wycofane) | `b1613885-e2cf-4970-84c7-7a9058e9d565` | lista Shortbow/Longbow, nie używać |
| ProgressionDescription AT_StartingBow (wycofane) | `5fcce273-4245-4c1e-84b2-f013fa4b2110` | nie używać |

## Nowe pojęcia z warstwy 1 i 2a (2026-11-25)

| Pojęcie | Znaczenie | Gdzie zdefiniowane |
|---------|-----------|-------------------|
| `AT_ArrowTrickster` | Klasa, k8, Dex+Cha, bez podklas | `uuid_registry.md` |
| `AT_Tricks` | Zasób klasy, odnowa długi odpoczynek | `ActionResourceDefinitions.lsx` |
| `AT_TricksPool` | Pulsy z modów (Dex+Cha / 4) | pasywka |
| `AT_TricksShortRest` | Krótki odpoczynek, +50% | `RestoreResource(Tricks, 50%, 0)` |
| `AT_Tempo` | +1 Trick na start tury jeśli brak znacznika | pasywka poz. 1 |
| `AT_Tempo_Track` | Znacznik `AT_TEMPO_ATTACKED` po zwykłym ataku | status |
| `AT_TEMPO_ATTACKED` | Znacznik wykonania zwykłego ataku | `Status_BOOST.txt` |
| `AT_Tempo_Reset` | Usuwa znacznik na `OnCombatStarted` | pasywka, `OnCombatStarted` |
| `AT_Lacerating_I` | Lacerating Arrow, poz. 1, przez `UnlockSpell` | `Spell_Projectile.txt` |
| `AT_Lacerating_Base` | Bazowy projectile, `using Projectile_MainHandAttack` | `Spell_Projectile.txt` |
| `AT_Lacerating` | Kontener (Chromatic Orb wzorzec), 6 wariantów | `ContainerSpells`, `IsLinkedSpellContainer` |
| `AT_Lacerating_Bleed/Poison/Burn/Bane/Slow/Expose` | Warianty debuffów kontenera | `SpellContainerID` |
| `AT_Moc` | Obrażenia Force, LevelMap `AT_Moc` | `Levelmaps/LevelMapValues.lsx`, 1k4→5k4 |
| `AT_TrickShot` | Przerwanie (okienko), `UnlockInterrupt` | `Interrupt.txt` |
| `AT_Interrupt_TrickShot` | `OnCastHit`, `YesNoDecision`, koszt Tricks:1 | `Interrupt.txt` |
| `AT_Debug_SpendTrick` | Debug skill, koszt 1 Trick, do usunięcia przed wydaniem | `Spell_Projectile.txt` |
| `AT_Debug_Unlock` | Pasywka odblokowująca debug skill | `UnlockSpell` |
| `AT_BLEEDING_I/II` | Krwawienie, 1k4/2k4 cięte/turę, 2 tury | `Status_BOOST.txt` |
| `AT_POISONED_I/II` | Zatrucie, 1k4/2k4 + utrudnienie ataki i testy cech | `Status_BOOST.txt` |
| `AT_BURNING_I/II` | Rozżarzenie, 1k4/2k4 ogień/turę | `Status_BOOST.txt` |
| `AT_BANE_I/II` | Niedola, -1k4/-1k6 ataki i rzuty obronne | `Status_BOOST.txt` |
| `AT_SLOWED_I/II` | Spowolnienie, -3/-6 m | `statIcons_Hamstring` |
| `AT_EXPOSED` | Odsłonięcie, AC −1, dla wszystkich atakujących | `Spell_Evocation_GuidingBolt` |
| `EQP_CC_AT_ArrowTrickster` | Ekwipunek startowy klasy | `Equipment.txt` |
| `HasAnyStatus(...)` | Wspólne sprawdzenie "mój debuff na celu" | 11 nazw, `context.Target, context.Source` |

## Nowe pojęcia z warstwy 2b (2026-11-26)

| Pojęcie | Znaczenie | Gdzie zdefiniowane |
|---------|-----------|-------------------|
| UUID atlasu ikon | `25fc6806-1fbf-4c72-ac7f-dc37079120e9` | `uuid_registry.md` |
| `AT_Icons.lsx` | IconUVList (10) + TextureAtlasInfo | `Public/…/GUI/` |
| `TextureBank` | Zasób tekstury atlasu, schemat 1:1 BM/DA/NB | `Content/[PAK]_ArrowTrickster/25fc6806-….lsf` |
| `png_to_skill_icons.py` | Narzędzie generujące ikony (Lanczos, BC7, SHA-1 stempel) | `tools/` |
| `AT_MocHalf` | LevelMap połowy Mocy (1k4 1–8, 2k4 9–16, 3k4 17–20) | `Levelmaps/LevelMapValues.lsx` |
| `AT_TRICK_SPENT` | Status zdarzenia „wydano Tricka" (czas 0) | `Status_BOOST.txt` |
| `AT_TrickSpent_Track` | Pasywka nakładająca `AT_TRICK_SPENT` (`OnCast` + `HasUseCosts('Tricks', true)`) | `Passive.txt` |
| `AT_ACE_MARK` | Znacznik Ace (wzorzec TRUE_STRIKE) | status |
| `AT_AIMED_ROOTED` | Znacznik unieruchomienia Aimeda (wzorzec SENTINEL/RECKLESS_ATTACK, „Pewny cel") | status |
| `AT_Volley` | Kontener Salwy, typ Target, warianty `AT_Volley_BloodMist` (domyślny), `AT_Volley_Rot` | `Spell_Target.txt` |
| `AT_Echo` | Echo Arrow, poz. 4 | `Spell_Projectile.txt` |
| `AT_Echo_Return` | Powrót Echa (Shout, 30 m) | `Spell_Shout.txt` |
| `AT_ECHO_MARK` / `AT_ECHO_OWNER` | Znaczniki Echa (cel, właściciel) | statusy |
| `AT_Ace` / `AT_Ace_Miss` / `AT_ACE_PRIMED` | Ak, znacznik pudła, znacznik PRIMED | `Spell_Projectile.txt` / statusy |
| `AT_QuickTricks` / `AT_QUICK_USED` | Szybkie sztuczki (przełącznik, MW AethericHaste wzorzec) | `Passive.txt` |
| `AT_Split` / `AT_Split_2..5` / `AT_Split_Hop1..4` / `AT_Split_Track` | Splitting Shot (kontener, warianty, skoki, nośnik) | `Spell_Projectile.txt` |
| `AT_SPLIT_HIT` / `AT_SPLIT_CARRY_*` | Znacznik trafienia Splittinga, nośniki przeniesionych debuffów | statusy |
| `AT_ShieldOfTricks` / `AT_SHIELD_TEMPHP` | Tarcza ze sztuczek (znacznik + tymczasowe HP) | `Passive.txt` / status |
| `AT_Sleight` / `AT_Sleight_I` | Szybka ręka (Shout, `Cooldown OncePerCombat`) | `Spell_Shout.txt` |
| `AT_Aimed` / `AT_Aimed_I` | Wymierzony strzał (poz. 5, `OncePerTurn`, `Movement:3`) | `Spell_Projectile.txt` |
| `check_mod.py` | Walidacja modu (bramka przed buildem) | `tools/` |
| `add_loca.py` / `integrate.py` / `prog_add.py` / `spellid_add.py` | Narzędzia orkiestratora warstwy 2b | `tools/` |
| `AT_Split_Carry1` / `AT_Split_Carry2` | Ukryte pasywki nośników debuffów Splittinga (kontekst `OnAttack`, warunek `SpellId('AT_Split')`) | `Passive.txt` |
| `AT_Split_Hop` | Pojedynczy skok Splittinga, `ProjectileCount "4"`, bez `IsAttack` | `Spell_Projectile.txt` |
| `AT_Split_Track` | Warunek `SpellId('AT_Split')` na pasywkach nośników | `Passive.txt` |
| `AT_Debug_RestoreTricks` | Shout, `RestoreResource(SELF,Tricks,100%,0)`, bez kosztu, do usunięcia przed wydaniem | `Spell_Shout.txt` |
| `TRICKSHOT_EXEMPT` | Wyjątek Trick Shota dla 3× Volley | `check_mod.py` |
| `AT_Ace_Miss` | Znacznik pudła Ace (wzorzec potwierdzony w grze) | status |
| `AT_Tricks` | Zasób klasy z prefiksem AT_ (zamiana z `Tricks`), UUID `11b8b6ea-c002-4264-87d5-fa6f119879d8` | `ActionResourceDefinitions.lsx`, ikony `AT_Tricks.DDS` |
| `SelectAbilityBonus` | Selektor bonusu cech +2/+1 (UUID vanilli `b9149c8e-52c8-46e5-9cb6-fc39301c05fe`) na końcu `Selectors` poz. 1 | `Progressions.lsx` |
| BG3SE v33.0.0.0 | Script Extender, loader `DWrite.dll`, pakiet `ScriptExtender\33.0.0.0_*` | `G:\SteamLibrary\…\bin\` |
| `ScriptExtender/Config.json` | `RequiredVersion 33`, `ModTable ArrowTrickster`, `FeatureFlags [Lua]` | `Mods/ArrowTrickster_…/` |
| `BootstrapServer.lua` | tylko `Ext.Require` | `ScriptExtender/Lua/` |
| `Core/Constants.lua`, `Log.lua`, `Util.lua`, `Events.lua` | stałe, logowanie, util, jedyna rejestracja listenerów i komend | `ScriptExtender/Lua/Core/` |
| `BuildInfo.lua`, `Registry.lua`, `ProgressionData.lua` | generowane (nie edytować) | `ScriptExtender/Lua/Core/` |
| `QoL_AutoEquip.lua` / `QoL_ProgressionSync.lua` | QoL: auto-equip raz na postać, synchronizacja progresji (`-- OWNS:`) | `ScriptExtender/Lua/Mechanics/` |
| `Tests/TestRunner.lua`, `Static.lua`, `State.lua`, `Live.lua`, `Combo.lua` | runner testów na 4 poziomach | `ScriptExtender/Lua/Tests/` |
| `gen_registry.py` / `gen_progression_lua.py` / `gen_buildinfo.py` | generatory rejestru, progresji Lua, BuildInfo | `tools/` |
| `RequiredVersion 33` | wersja SE w Config.json; starsze SE odmówią wczytania | `Config.json` |
| `PersistentVars` | deprecjowane w v33 (zalecane ModVars/UserVars), zostaje zgodnie z zadaniem | SE v33 |
| `ActionPoint` / `BonusActionPoint` | UUID `734cbcfb-…` / `420c8df5-…` | `ActionResourceDefinitions.lsx` |
| `Projectile_MainHandAttack` / `Projectile_OffhandAttack` / `Target_MainHandAttack` / `Target_OffhandAttack` | zwykłe ataki (wzory dla Tempo i wykrywania ataku) | `Spell_Projectile.txt:1`, `Spell_Target.txt:1` |
| `AT_TrickShot_I` | Przełącznik Trick Shota (ToggleOnFunctors ApplyStatus AT_TRICKSHOT_ON, bez ToggleOffContext/EnabledConditions z zasobem) | `Passive.txt` |
| `AT_TrickShot_Hit` | Ukryta pasywka OnAttack (trafienie + AT_TRICKSHOT_ON + lista SpellId → AT_TRICKSHOT_MARK na cel) | `Passive.txt` |
| `AT_TRICKSHOT_ON` / `AT_TRICKSHOT_MARK` / `AT_TRICKSHOT_DMG_I` | Statusy Trick Shota (czas 0); DMG_I: DealDamage(1d6,Piercing) | `Status_BOOST.txt` |
| `AT_TRICK_SPENT` | Status wydania Tricka (Tarcza słucha) | `Status_BOOST.txt` |
| `AT_Probe_Ctrl` / `AT_Probe_Ctrl_Hop1..4` | Build próbny skoków Splittinga (do usunięcia po próbie), baza `using Projectile_MainHandAttack` bez `IsAttack` | `AT_PROBE.txt` |
| `AT_PROBE_HIT` | Wykluczenie już trafionych celów w skokach | `SpellProperties` / `TargetConditions` |
| `AT_PROBE_NOCRIT` / `AT_PROBE_AC100` / `AT_PROBE_CRIT` | Znaczniki: brak krytyka, wymuszone pudło, próg krytyka 1 | na strzelcu |
| `AT_Probe_Watch` | Ukryta pasywka OnAttack → AT_PROBE_SAW_HIT/MISS/CRIT (czy skoki docierają do OnAttack) | `Passive.txt` |
| `Tests/Probe.lua` | `!at_probe give|remove|spawn|clear|ac on/off|crit on/off|log|status`, log `AT_ProbeLog.json` | `Tests/` |
| `Tests/Spawn.lua` | Wspólne `S.CreateHostiles` i `S.Delete` | `Tests/` |
| `Tests/Diag.lua` | `!at_diag trickshot` (tylko odczyt, zapis `AT_Diag.json`) | `Tests/` |
| `Tests/Watch.lua` | `!at_watch on|off|clear|status`, dziennik rzutów `AT_WatchLog.json` | `Tests/` |
| `UsingSpell` / `CastedSpell` / `StatusApplied` / `TurnEnded` / `CombatRoundStarted` / `CombatEnded` | Zdarzenia Gustav Goals (wzory w `Gustav\Mods\*\Story\RawFiles\Goals\*.txt`) | SE v33 |
| `EnterCombat` / `SetRelationTemporaryHostile` / `IsEnemy` / `EndTurn` / `UseSpell` / `GetDistanceTo` / `GetPosition` / `CreateAt` / `SetHitpointsPercentage` / `ApplyStatus` / `RemoveStatus` / `RequestDeleteTemporary` / `TurnStarted` / `UsingSpellOnTarget` / `LevelGameplayStarted` / `RespecCompleted` / `LeveledUp` / `CombatStarted` | Wzorce Osiris (plik:linia w Goals) | SE v33 |
| `lupa` | Kompilacja Lua 5.4 przez `load()` (jak `luac -p`) w `check_mod`, `pip install --user lupa` | `tools/` |
| `AT_DREQ_*` | Zadania rzutu k20 Laceratinga (SpellSuccess, 66x znaków) | `Spell_Projectile.txt` |
| `AT_DROLL_OK_07..20` / `AT_DROLL_FAIL_01..06` | Statusy sukcesu/porażki rzutu k20 (sukces od 7) | `Status_BOOST.txt` |
| `Mechanics/Tempo.lua` / `Tests/Cases/Tempo.lua` | Migracja 1: logika Tempa w Lua (-- OWNS: Tempo) | `ScriptExtender/Lua/Mechanics/`, `Tests/Cases/` |
| `Mechanics/DebuffRoll.lua` / `Tests/Cases/DebuffRoll.lua` | Migracja 2: rzut k20 Laceratinga (-- OWNS: DebuffRoll) | `ScriptExtender/Lua/Mechanics/`, `Tests/Cases/` |
| `AT_TempoLog.json` | Dziennik Tempa zapisywany przez `Mechanics/Tempo.lua` (konsola SE nie jest zapisywana) | `Mechanics/` |
| `AT_ProbeLog.json` | Log próby skoków Splittinga (`!at_probe log`) | `Tests/` |
| `AT_PROBE_SAW_HIT` / `_MISS` / `_CRIT` | Wynik obserwacji skoku przez `AT_Probe_Watch` (OnAttack) | statusy |
| `DisableOverhead;DisableCombatlog;DisablePortraitIndicator;IgnoreResting` | Zasada: wszystkie ukryte znaczniki/statusy próbne mają te flagi (nie zaśmiecają dziennika walki) | `Status_BOOST.txt` |
| `DETECT = "osiris"` | Kandydat detekcji zwykłego ataku przez Osiris (CastedSpell/UsingSpell, Projectile_MainHandAttack) zamiast hooka w danych | `Mechanics/Tempo.lua` |
| `EnteredCombat = 2` / `LeftCombat = 2` | Zdarzenia w `Core/Events.lua` dla migracji Tempa | `Core/Events.lua` |
| `EQ_MAX` | Poprawiona etykieta testu (zastępuje `AT_MAX`, które check_mod traktowało jak literał statu) | `check_mod.py` |
| `AT_ExtraAction` | Pasywka +1 akcja na poziomie 10 (`Boosts` `ActionResource(ActionPoint,1,0)`, wzorzec [V] Gustav `Low_GithProdigy_UnnaturalGrowth`, ikona vanilli `GenericIcon_Intent_Buff`) | `Passive.txt`, poz. 10 |
| `AT_Ranks_II` / `AT_Ranks_III` | Ogólna pasywka rangi (poz. 6 / 11), `UnlockSpell` wszystkich spelli danej rangi; `PassivesRemoved: AT_Ranks_II` na 11 | `Progressions.lsx`, `Passive.txt` |
| `AT_Aimed_II` / `AT_Aimed_III` | Wymierzony strzał II (3k8, bez kary −1) / III (4k8, `AT_AIMED_SLOWED`, 50% ruchu) | `Spell_Projectile.txt` |
| `AT_AIMED_SLOWED` | Status „Odmierzony krok" / „Measured Step" (`ActionResourceMultiplier(Movement,50,0)`, wzorzec [V] GustavDev `Status_BOOST.txt:3011`) | `Status_BOOST.txt` |
| `AT_Volley_II` / `AT_Volley_III` | Kontenery Salwy II/III (`using AT_Volley` / `using AT_Volley_II`), `SpellContainerID AT_Volley_II` | `Spell_Target.txt` |
| `AT_Volley_III_EmbersBane` | Wariant Salwy III „Żar i niedola" (Rozżarzenie + Niedola, żądanie `AT_DREQ_EMBERBANE`) | `Spell_Target.txt` |
| `AT_Echo_II` / `AT_Echo_III` | Echo II/III, zegary `AT_ECHO_OWNER_II` / `AT_ECHO_OWNER_III`, powroty `AT_Echo_Return_II` / `_III` | `Spell_Shout.txt` |
| `AT_Echo_Burst` | Pocisk-wybuch Echo III (`AreaRadius/ExplodeRadius 4`, `IsTrap`, 75% broni, połowa Mocy na pobocznych) | `Spell_Projectile.txt` |
| `AT_Lacerating_II` / `AT_Lacerating_III` | Kontenery Laceratinga II/III + 6 wariantów każdy (`using` wariantów niższej rangi, `SpellContainerID`) | `Spell_Projectile.txt` |
| `AT_Sleight_II` / `AT_Sleight_III` | Szybka ręka II/III (II: `using AT_Sleight`, `AreaRadius 6`, zwrot tylko `IF(Self())`, status `AT_SLEIGHT_CHEER` `RollBonus(Attack,1d4)` 2 tury; III: `using AT_Sleight_II`, flaga `nastepny_nie_powtorka`) | `Spell_Shout.txt` |
| `AT_QUICK_COST_1/2/4/8` | Statusy progu Szybkich sztuczek (`IF(HasStatus('AT_QUICK_ON',context.Source)):UnlockSpellVariant(...)`) | `Status_BOOST.txt` |
| `AT_QUICK_ON` / `AT_QUICK_EV` | Znacznik przełącznika Szybkich sztuczek / zdarzenie OnCast (czas 0) | `Passive.txt` / status |
| `AT_Turn_<pole>_<uuid>` | Stan tury w ModVars (walka, runda, w turze, ciąg Show, Show, premia uzbrojona, użycia Szybkich sztuczek, źródła i szczebel drabinki, 4. skill) | `ModVars AT_State`, `TurnCounter.lua` |
| `AT_TurnLog.json` | Dziennik licznika tury | `Mechanics/TurnCounter.lua` |
| `AT_Showman` / `AT_SHOW_ARMED` / `AT_SHOW_1..4` / `AT_SHOW_FINALE` / `AT_SHOW_ALLY` | Showman: premia `RollBonus(Attack,CharismaModifier)`, wskaźnik 1-4, aura finału 6m, sojusznicy +1 | `Mechanics/Showman.lua` |
| `AT_Ladder` / `AT_Ladder_Track` / `AT_LADDER_EV_CRIT` / `AT_LADDER_ACTION/BONUS/TRICK` | Drabinka zwrotów (poz. 5, hak `OnAttack` `IF(IsCritical())` na 13 SpellId bez skoków) | `Mechanics/Ladder.lua` |
| `AT_SENTINEL` / `AT_SENTINEL_STANCE` / `AT_SENTINEL_HIT` | Umbral Sentinel: postawa (`UnlockInterrupt`), znacznik trafienia na atakującym | `Interrupt.txt`, `Mechanics/Sentinel.lua` |
| `AT_SENTINEL_TXT_2/3/4/6/10/15/SPENT` | Napisy Sentinela nad głową („Sentinel: next N" / „Strażnik: następne N", „Sentinel: spent" / „Strażnik: wyczerpany") | `Status_BOOST.txt` |
| `AT_SENTINEL_NEXT_3/4/6/10/15` | Statusy progu kosztu Sentinela (2 → 3 → 6 → 10 → 15 w rundzie) | `Status_BOOST.txt` |
| `AT_SENTINEL_SPENT` | Status wyczerpania Sentinela | `Status_BOOST.txt` |
| `AT_SentinelRank_II` | Ranga II Sentinela (poz. 6) | `Passive.txt` |
| `AT_UmbralStep` / `_II` / `_III` | Krok w mroku (18/21/24 m, `BonusActionPoint:1` bez ruchu, flagi z DA) | `Spell_Target.txt` |
| `AT_STEP_USED_1/2/3` | Statusy użyć Kroku w mroku (wspólny `StackId`, warianty kosztu `Replace,BonusActionPoint` + `Add,AT_Tricks,2|3`) | `Status_BOOST.txt` |
| `AT_UmbralStep_I` | Ranga I Kroku w mroku (poz. 2, zdejmowana na 6) | `Passive.txt` |
| `AT_Teleporting` | Strzał teleportujący (nowy plik `Spell_Teleportation.txt`, 1:1 DA Door, `TeleportSelf No`, 15 m, `ActionPoint:1;AT_Tricks:2`, `OncePerTurn`) | `Spell_Teleportation.txt` |
| `AT_IN_SHADOW` | Znacznik Cienistego łucznika przy zasłonięciu (`OnMovedDistance;OnObscurityChanged`, wzorzec vanilla `ShadowyRetreat`/`ShadowStealth`) | `Mechanics/ShadowArcher.lua` |
| `AT_SHOW_TXT_2/3/4` | Napisy Show II/III/IV! nad głową (`DisablePortraitIndicator;IgnoreResting;DisableCombatlog`, wspólny `StackId AT_SHOW_TXT`, 6 s) | `Status_BOOST.txt` |
| `AT_DREQ_*` | Zadania rzutu k20 (DebuffRoll, 6 wariantów Laceratinga, Salwa, Emberbane) | `Spell_Projectile.txt` |
| `AT_DROLL_OK_07..20` / `AT_DROLL_FAIL_01..06` | Statusy sukcesu/porażki rzutu k20 (sukces od 7) | `Status_BOOST.txt` |
| Bridge: `AT_Cmd.json` / `AT_CmdResult.json` / `AT_CmdDone.json` / `AT_BridgeAlive.json` | Most plikowy agent ↔ gra: komenda, wynik, wykonane id (500), puls co 5 s | `Mechanics/Bridge.lua`, `tools/bridge.py` |
| `!at_bridge on|off|status` / `AT_Bridge_on` | Komenda mostu (domyślnie wyłączony; przez most tylko `status`) | `Core/Events.lua` |
| `Ext.Require` | Działa tylko przy ładowaniu plików, nie w trakcie gry | SE v33 |
| `Ext.StaticData.Get(uuid, "LevelMap")` | Odczyt definicji LevelMapy (VERIFY: przy nieznanym układzie SKIP ze zrzutem) | SE v33 |
| `Osi.GetStatusTurns` | Odczyt liczby tur statusu (VERIFY R4: parametr wyjściowy jako wynik) | Osiris |
| `ValueLists.txt:1730` | Brak kontekstu przerwania po obrażeniach (reakcja odpala przy trafieniu) | `Shared/.../Structure/Base/ValueLists.txt` |
| Pakiet 1 / Pakiet 2 / Pakiet 3 | Kolejka wdrożeń mechanik (osobny build na każdą mechanikę, test w grze zbiorczo na końcu pakietu) | `docs/projekt_licznik_tury.md`, `docs/projekt_pakiet2.md`, `docs/projekt_pakiet3.md` |
| Pakiet 4 / Pakiet 5 | Pakiet 4 (Fabled Huntress, Piercing II/III, Detonator, Strażnik, Znikający łucznik, zniżka cienia) / Pakiet 5 (poziomy 14–20 + audyt: Przepływ, Rozpęd, pula 8, Długi pokaz, Detonator II/III, Ostatni trik, Wielki pokaz, +1 akcja, Wielki finał, progresja 13–20) | `docs/projekt_pakiet4.md`, `docs/projekt_pakiet5.md` |
| Pakiet BV2 (balans v2 + rdzeń) | Pakiet balansu i rdzenia klasy (wg `docs/projekt_balans_v2.md` v4, buildy 1–12, niezacommitowane): Lacerating bez zwrotu, Splitting koszt 1 Trick, Tempo w rangach (poz. 3–9 I, poz. 10 II +3 m ruchu), Echo 50/75/100%, Detonator poz. 10 (1 Trick, bez akcji, raz na walkę, 2k10 bez limitu, 12 m, od razu wszystkie tiki DoT-ów), zawsze 1 akcja, Moc maks. 3k4, Rozpęd −1k8 bez kary w finale, Piercing +Dex i 2 rangi, Salwa bez ułatwienia, zwykły atak +1 Trick (`AT_BASIC_HIT`), Szybkie sztuczki na 4, Strażnik 2 rangi (full change ID), Wielki finał bez kary Rozpędu | `docs/projekt_balans_v2.md`, `Tests/Cases/BalansV2.lua` |
| Plan naprawczy 2026-12-05 | Oprawa skilli 1:1 ze starej klasy (W3, W7, W13, V4); `AT_BOW_FREE` też `ActionPoint 0`; `AT_QUICK_BOW_n` `Replace,AT_Tricks,0` (Ukłon wygrywa z Szybkimi); progi Szybkich wspólne StackId, widoczne na portrecie; `AT_SHADOW_CHECK` 300 ms po teleporcie; nowe statusy `AT_TEMPO_TXT_0..3`, `AT_DROLL_OK/FAIL_*`; Lua: TurnCounter `LATE_MS` 15 s, Shield `CURTAIN_ANY`, ShadowArcher, LastTrick, Volley krytyk 19, Detonator gotowość 3/4 rodzin, DebuffRoll sekundy→tury, Splitting wynik k20 | `docs/PLAN_NAPRAWCZY_2026-12-05.md` | 2026-12-05 |
| `AT_TEMPO_TXT_0..3` | Status Tempo na turę (Z2), widoczny na portrecie, znika na koniec tury | `Status_BOOST.txt`, `Mechanics/Tempo.lua` |
| `AT_DROLL_OK_07..20` / `AT_DROLL_FAIL_01..09` | Statusy wpisu k20 do dziennika walki (W2) | `Status_BOOST.txt`, `Mechanics/DebuffRoll.lua` |
| `AT_DETO_NOAOO` | Status Prestiżu: `Boosts IgnoreLeaveAttackRange()`, nakładany przed teleportem, zdejmowany 800 ms po detonacji, ukryty | `Status_BOOST.txt`, `Mechanics/Detonator.lua` |
| `AT_QUICK_BOW_0/1/2/4/8` | Osobny status progu dopłaty Szybkich sztuczek przy Ukłonie (bo jeden spell tylko raz w jednym polu `Boosts`) | `Status_BOOST.txt` |
| `SweepCases.lua` | Nowy plik testów sweep, poziom combo, filtr `!at_test combo sweep`; każdy skill postaci, osobny przypadek `C.SWEEP.<spell>` | `Tests/Cases/SweepCases.lua` |
| `AT_Probe_Strike_*` / `C.DETO_PROBE` | Próba ciosu Prestiżu (do usunięcia po próbie w grze) | `Tests/` |
| `build.ps1 -Release` | Wydanie bez logów (diagnostyka wyłączona przez `BuildInfo.release`, bez `Tests/` i mostu) | `build.ps1` |
| Nazwy EN skilli (v2, zatwierdzone 2026-12-05) | Aimed→Showstopper, Lacerating→Dealer's Choice, Detonator→The Prestige, Umbral Step→Flicker, Umbral Sentinel→Misdirection, Shadow Archer→Lights Out, Fabled Huntress→Hawkeye, Trickster's Edge→Trump Card, Vanishing Archer→Vanishing Act, Refund Ladder→Standing Ovation, Last Trick→Nothing Up My Sleeve, Long Show→Encore, Audience→Applause, Sleight→Shuffle; statusy Show N→Rhythm N, Surcharge→Cost | `english.xml`, `polish.xml` (128 uchwytów) |
| `TRICKS_PER_LEVEL=3` | Przyrost puli Tricków na poziomach 1, 4, 8, 12, 16 (też multiclass poz. 1) | `tools/balans.json`, `{{VAL:KLUCZ}}` |
| `tools/balans.json` | Źródło wartości obrażeń, rozwijane w źródłach statów przez `{{VAL:KLUCZ}}` | `tools/` |
| `AT_BASIC_HIT` | Znacznik zwykłego ataku (czas 0, flagi pomocnicze); `Tempo.lua` zwraca +1 Trick po `StatusApplied AT_BASIC_HIT` (raz na rundę walki, tylko w walce, także przy pudle) | `Status_BOOST.txt`, `Mechanics/Tempo.lua` |
| `AT_Tempo_I` / `AT_Tempo_II` | Tempo ranga I (poz. 3: +3 przy 0 / +2 przy 1+) / ranga II (poz. 10: +2/+1 +3 m ruchu pasywnie); `AT_Tempo_Track` widoczny jako „Trik z ataku" od poz. 1 | `Passive.txt`, `Mechanics/Tempo.lua` |
| `AT_ExtraAction` / `AT_ExtraAction_20` | +1 akcja na poz. 10 / 3 akcje na poz. 20 → puste wpisy DEPRECATED (zawsze 1 akcja) | `Passive.txt` (DEPRECATED) |
| `AT_DetonatorRank_II` / `AT_DetonatorRank_III` | Rangi Detonatora → puste wpisy DEPRECATED (Detonator bez rang) | `Passive.txt` (DEPRECATED) |
| `AT_DETO_TICK_<BLEED|POISON|BURN>_<1..8>` | 24 statusy tików DoT-ów Detonatora (czas 0, `OnApplyFunctors "DealDamage(Nd4,<typ>)"`, osobny `StackId` na rodzinę) | `Status_BOOST.txt`, `Mechanics/Detonator.lua` |
| `AT_DETO_D10_5..7` | Statusy obrażeń Detonatora rangi 3 (10/12/14k10) | `Status_BOOST.txt` |
| `AT_MOMENTUM_PEN` | Kara Rozpędu: `CharacterWeaponDamage(-1d8)` na strzelcu na czas przyspieszonego skilla | `Status_BOOST.txt` |
| `AT_Momentum` / `AT_Flow` / `AT_LongShow` / `AT_LastTrick` / `AT_GrandShow` | Pakiet 5: Rozpęd (16), Przepływ (14), Długi pokaz (15), Ostatni trik (17), Wielki pokaz (18) | `Mechanics/Tempo.lua`, `Mechanics/LongShow.lua`, `Mechanics/LastTrick.lua` |
| `AT_LAST_TRICK` | Status Ostatniego trika: `IF(<lista premii Showmana>):Advantage(AttackRoll)` | `Status_BOOST.txt`, `Mechanics/LastTrick.lua` |
| `AT_SHOW_GRAND` | Status Wielkiego pokazu: `IF(<lista premii>):DamageBonus(CharismaModifier)` | `Status_BOOST.txt` |
| `AT_Unlock_L2` / `AT_Unlock_L4` | Ukryte znaczniki rang bez Boosts (panel awansu v2: jedna ramka „Akcje" na poziom) | `Passive.txt` |
| `AT_Mastery_II` / `AT_Mastery_III` | Widoczne pasywki Mistrzostwo trików II/III (panel awansu, opis = lista „skill: co nowego" z LSTag) | `Passive.txt` |
| `AT_PiercingRank_I` / `AT_Piercing_I` / `AT_Piercing_II` | Przebijający strzał: pełna zmiana ID (II→I, III→II); ranga I poz. 8, ranga II przez `AT_Ranks_III` poz. 11 | `Spell_Zone.txt`, `Progressions.lsx` |
| `AT_SentinelRank_I` / `AT_SentinelRank_II` | Strażnik mroku: 2 rangi, pełna zmiana ID; ranga I poz. 7, ranga II poz. 13 (zdejmuje I) | `Passive.txt`, `Mechanics/Sentinel.lua` |
| `AT_Sentinel_I` | Usunięte (Strażnik 2 rangi, poziom 1 usuwany) | `Passive.txt` (USUNIĘTE) |
| `AT_Detonator` (BV2) | 3 Tricki, bez akcji, raz na walkę, 2k10 bez limitu (maks. 7 grup: 6 lekkich + przewrócenie), bez przeskoku, + Moc + wszystkie pozostałe tiki DoT-ów, czyści debuffy, zasięg 12 m (decyzja autora po buildzie 10) | `Spell_Target.txt`, `Mechanics/Detonator.lua` |
| `AT_QUICK_SHADOW_1` / `AT_STEP_SHADOW_1/2` | Warianty cienia dla Szybkich sztuczek (N−1) i Kroku w mroku (+1/+2), nakładane/zdejmowane przez status progu | `Status_BOOST.txt` |
| `AT_QUICK_COST_0` / `AT_QUICK_SHADOW_0` | Progi Wielkiego finału: akcja 0 bez dopłaty / w cieniu skille za 2 → 1 przez `Replace` | `Status_BOOST.txt` |
| `Mechanics/Detonator.lua` (BV2) | `M.DMG` = D10_1..7, `PlanHit(n, moc)` bez limitu, `M.DOTS` (status → rodzina, kości tiku, typ), `PlanTicks` (kości × tury, przycięcie do 8), `PickTurns(osi, ent)`, `EntityTurns` (`StatusManager.Statuses[i].CurrentLifeTime`, `TICK_OFFSET = 0`), `OnHit` po obrażeniach i Mocy przed czyszczeniem | `ScriptExtender/Lua/Mechanics/` |
| `Mechanics/LongShow.lua` / `Mechanics/LastTrick.lua` / `Mechanics/GrandFinale.lua` | Pakiet 5: Długi pokaz (`Osi.GetStatusTurns`, ponowne nałożenie na 3 tury), Ostatni trik (`M.Subscribe(fn)`, `before == 0` → status), Wielki finał (pole `finale` licznika tury, `AT_QUICK_COST_0`/`AT_QUICK_SHADOW_0`) | `ScriptExtender/Lua/Mechanics/` |
| `Mechanics/Piercing.lua` / `Mechanics/Sentinel.lua` / `Mechanics/Vanish.lua` | Pakiet 4 zmodyfikowane: Piercing (losowa rodzina lekka, I albo II, 2 tury), Sentinel (`M.PER_ROUND = false`, koszt 2→3→6→10→15→15 w walce, `Cooldown OncePerCombat` na przerwaniu Vanish), Vanish (Cooldown OncePerCombat) | `ScriptExtender/Lua/Mechanics/` |
| `Mechanics/QuickTricks.lua` (BV2) | `AT_QUICK_SHADOW_1` (Split bez dopłaty), progi 2/4/8 w cieniu i bez cienia (`Add` do bazy 1), kara Rozpędu `AT_MOMENTUM_PEN` przy `AT_QUICK_EV` | `ScriptExtender/Lua/Mechanics/` |
| `Tools/balance_model.py` / `Tools/vanilla_top_model.py` | Model balansu (walka 4 tur, 1 cel, zestaw `BV2` / `bv2_opts(L)`, opcje `tempo_from`, `quick_from`, `sleight_from`, `gf_pen`, `deto_from`, `deto_cost`, `deto_free`, `deto_tuple`, `deto_combat`, `basic_trick`, `salwa_q`); uruchomienie `python -I tools/balance_model.py --bv2 --levels 1,5,12` | `tools/` |
| `Tools/tooltips_vanilla_2026-12-01.py` | Narzędzie jednorazowe: przepisanie 78 uchwytów EN+PL na styl vanilli (audyt 2026-12-01) | `tools/` |
| `Tools/gen_progression_lua.py` | Generator progresji Lua; pola `feat` i `boosts` w `ProgressionData.lua` | `tools/` |
| `Tests/Cases/BalansV2.lua` | Testy pakietu BV2 (`S.BV2.*`, `ST.BV2.*`) | `Tests/Cases/` |
| `Tests/Cases/Core.lua` / `Tests/Probe.lua` | P0: testy rdzenia i `!at_probe` | `Tests/Cases/`, `Tests/` |
| `tests S.BRIDGE.NO_SYNC_APPLY` | Test mostu działa też bez `at_sync` | `Tests/Cases/Bridge.lua` |
| `test S.P5.PROG.FEATS` → „4,8,12" | Featy na 4/8/12/16 (feat na 16 usunięty) | `Tests/Cases/Pakiet5.lua` |
| `tests S.P5.AUDIT` / `ST.P5.LADDER_OFF_TURN` | Audyt pakietu 5: biegłości 1/2/multiclass, pula z modów, krótki odpoczynek, Evasion; drabinka poza turą = brak zwrotu | `Tests/Cases/Pakiet5.lua` |
| `docs/AUDYT_2026-12-01.md` | Audyt repozytorium (4 zadania, 78 uchwytów tooltipów na styl vanilli, `version` +1 w obu xml) | `docs/` |
| `docs/balans_2026-12-01.md` | Ponowna analiza balansu skilli (po pakiecie 5) | `docs/` |
| `docs/porownanie_topki_2026-12-01.md` | Porównanie z topkami BG3 (Throwzerker, Gloom Stalker/Assassin, wojownik łucznik ±Haste, mnich Otwartej Dłoni, mod Nightbringer) | `docs/` |
| `docs/przeglad_klasy_2026-12-01.md` | Przegląd klasy 1–20 | `docs/` |
| `docs/rdzen_klasy_2026-12-01.md` / `docs/plany_klasy_2026-12-01.md` / `docs/skille_2026-12-01.md` / `docs/debuffy_2026-12-01.md` | Rdzeń klasy: 3 otwarte punkty rozstrzygnięte (model `balance_model.py`) | `docs/` |
| `docs/projekt_balans_v2.md` | Projekt pakietu balansu v2 (wersja 4, czeka na zgodę na kod) | `docs/` |
| `docs/projekt_progresji.md` | Progresja nowej klasy (wersje 1–4: szkielet na łotrze, Strzał teleportujący poz. 3, dwa wybory na 3, stała kość 1k8+Zr+`AT_SkillBonus`) | `docs/` |
| `docs/plan_od_zera.md` | Plan budowy klasy od zera (decyzje D1–D9, R1–R17) | `docs/` |
| `docs/TEST_P0.md` | Testy P0 | `docs/` |
| `docs/TEST_BV2_AWANS.md` | Test BV2 od nowej postaci (panel awansu v2) | `docs/` |
| `docs/TESTY_ZBIORCZE.md` | Sekcje BV2 i BV2-N | `docs/` |
| `docs/STAN_PROJEKTU.md` | Zaktualizowane po audycie i BV2 | `docs/` |
| `uuid_registry.md` | Nowe UUID (BV2, nowa progresja, P0) | |
| Repozytoria `PiotrKarys/ArrowTrickster_old` / `PiotrKarys/ArrowTrickster` | Stare repo (przemienowane, tag `bv2-final`, commit `c890ceb`) / nowe repo (commit startowy `a2878df`) | GitHub |
| Foldery `ArrowTrickster_old` / `ArrowTrickster_new` → `ArrowTrickster` | Stary folder / nowy folder (do zmiany przez autora, Windows blokuje) | |
| Koncepcja v6 (zaktualizowana) | Stan warstw: warstwy 1–4 przetestowane, 13–20 i capstone zbudowane w P5; decyzje D10–D16 do konceptu dopiero po akcepcie autora | `Arrow_Trickster_koncept_v6.md` |
| `AT_Info_Lacerating` / `AT_Info_Volley` / `AT_Info_UmbralStep` / `AT_Info_Sleight` / `AT_Info_Aimed` / `AT_Info_Split` / `AT_Info_Piercing` | Pasywki informacyjne na ekranie awansu (`Highlighted`, bez Boosts; nazwa, opis i ikona = uchwyty spella). Dodawane na poziomie skilla, zdejmowane na następnym (`PassivesRemoved`): Lacerating 1→2 (oba węzły poz. 1, też multiclass), Volley+UmbralStep 2→3, Sleight 4→5, Aimed+Split 5→6, Piercing 8→9 | `Passive.txt`, `Progressions.lsx` |
| `AT_Mastery_II` / `AT_Mastery_III` | Widoczne pasywki Mistrzostwo trików II/III (Mistrzostwo II od 6, zdejmowane na 11; Mistrzostwo III od 11 do końca) | `Passive.txt` |
| `AT_Bow` | Pasywka Ukłonu, ukryta (`IsHidden` zamiast `Highlighted`) | `Passive.txt` |
| `AT_TestDummy` `ad225e96-…` | Nowy szablon manekina (dziecko vanillowego `Humans_Female_Teaser`, sam `DisplayName`; wzór vanilla „Tadpole Supreme"), uchwyt EN „AT Test Dummy" / PL „Manekin AT", `C.TEMPLATES.DUMMY` | `uuid_registry.md`, `Core/Events.lua` |
| `AT_Probe_CardShot` / `AT_Probe_CardShotBig` | Spelle probes (z mostu `at_probe give`) | `Tests/Probe.lua` |
| `!at_clog` / `Tests/CombatLog.lua` | Dziennik walki (diagnostyka, bez OWNS): rzuty drużyny z Trickami, `AttackedBy` (kwota, typ, atakujący), zmiany HP/temp HP i Tricków (próbkowanie 300 ms), statusy (`AT_*`), zabójstwa, tury, walki; zapis do `AT_ScriptLog.txt` jako `clog` | `Tests/CombatLog.lua`, `Core/Events.lua` (`AttackedBy = 7`) |
| `!at_diag on` / `!at_snap [opis]` / `Tests/Diag.lua` | Diagnostyka: flaga `DiagAuto` w ModVars (po wczytaniu save'a włącza `at_clog` + `at_watch`); migawka postaci AT (poziomy, HP, KP, Zr/Cha, Tricki, broń w slotach, pasywki/spelle/statusy AT z turami, różnica od poprzedniej migawki). Automatycznie: kreator, wczytanie, awans (+ `at_sync`), respec, start/koniec walki | `Tests/Diag.lua` |
| `AT_Tricks` placeholder | 6 plików `AT_Tricks.DDS` = kopie `SuperiorityDie.DDS` z `Game.pak` (placeholder, poza gitem) | `GUI/Assets/…/Tricks.DDS` |
| `AT_ArrowTrickster` placeholder | 3 pliki `AT_ArrowTrickster.DDS` = kopie `Ranger.DDS` z `Game.pak` (placeholder) | `GUI/Assets/ClassIcons/…` |
| `AT_Icon_*` | 52 ikony kartowe w atlasie + `AT_Icon_Tricks` (zasób), rysowane od zera w motywie kart (jasna linia + poświata), narzędzie `tools/icons/card_icons.py` (tabela klucz → rysunek + kolor + lustro + ranga), źródła `tools/icons/vanilla_src/`, arkusze `docs/ikony_arkusz/` | `art/icons/`, `Public/…/Assets/Textures/Icons/AT_Icons.dds`, `Public/…/GUI/AT_Icons.lsx` |
| Szybka ręka → Przetasowanie (PL) | Zmiana nazwy PL na prośbę autora (wybór Claude'a); EN bez zmian | `polish.xml`, `tools/stats_src/*.txt`, `ProgressionDescriptions.lsx` |
| Statusy PL: Krwawienie / Zatrucie / Zguba | Były: Krwawa rana / Toksyna / Niedola. Terminy z gry; uwaga: te same nazwy PL co statusy gry | `polish.xml` (111 tekstów, `version` +1) |
| `AT_Tempo` = „Tempo" / `AT_Showman` = „Rytm" / `AT_ShieldOfTricks` = „Mistrz ceremonii" | Nowe nazwy pasywek (decyzja autora 2026-12-03, T3/T4); widoczne w pasywkach (nie ukrywane). EN: Tempo / Rhythm / Master of Ceremonies | `polish.xml`, `english.xml` |
| WPN_Shortbow ×2 | Krótki łuk na starcie (dwie pierwsze grupy `EQP_CC_AT_ArrowTrickster`, wzór MW `Equipment.txt:107-112`); założenie do slotu robi `QoL_AutoEquip.lua` | `Equipment.txt`, CLAUDE.md |
| `C.TEMPLATES.LONGBOW` → `SHORTBOW` `c5403c1d-…` | Zamiast longbowa (pierwsza grupa przepada, znana pułapka) | `Shared/…/Weapon.txt:424` |
| `AT_SkillBonus` | Nowa LevelMap (0/1/2/3 od 1/5/9/12; wartość „0" jak vanilla `WildShapeDamageLow`) | `Levelmaps/LevelMapValues.lsx` |
| `AT_MOC_EV` / `AT_MOC_HALF_EV` | Zdarzenie Mocy (D8) | dane, Lua |
| `AT_ACE_EV` | As w rękawie (zdarzenie) | dane, Lua |
| `AT_DETO_REFUND` | Zwrot Detonatora | dane |
| `AT_DETONABLE` | „Gotowy do detonacji", widoczny na portrecie wroga | `Status_BOOST.txt` |
| `AT_BOW_FREE` / `AT_BOW_FREE_Q` | Usunięte (zastąpione przez `AT_QUICK_BOW_0/1/2/4/8`) | (USUNIĘTE) |
| `AT_QUICK_COST_N` / `AT_QUICK_SHADOW_N` / `AT_IN_SHADOW` | Statusy progu Szybkich sztuczek i cienia | `Status_BOOST.txt` |
| `M.FINALE_COSTS = {1, 4, 8}` | Wielki finał: od aktywacji dopłaty 0, 0, 0, potem 1, 4, 8 (dalej 8) | `TurnCounter.lua` |
| `AT_DETO_D10_4` | Cios Detonatora (próg 3 DoT-ów) | `Status_BOOST.txt` |
| `R.lists.TEMPO` → `R.basicAttacks` | Wykrycie zwykłego ataku przez rejestr `zwykle_ataki` (zamiast nieistniejącej listy `R.lists.TEMPO`) | `Mechanics/Tempo.lua`, rejestr |
| `AT_DROLL_*` | 20 statusów rzutu k20 (`AT_DROLL_OK_07..20`, `AT_DROLL_FAIL_01..06`) | `Status_BOOST.txt` |
| `AT_DREQ_*` | Zadania rzutu k20 (6 wariantów Laceratinga, Salwa, Emberbane) | `Spell_Projectile.txt` |
| `AT_PerformanceStyle` / `AT_StageAct` | Selektory `ProgressionDescriptions` (wybór stylu występu) | `ProgressionDescriptions.lsx` |
| `docs/PORÓWNANIE_v1.0.md` | Porównanie ze starą klasą (wpisy tylko w starej 55, różnice pól 46) | `docs/` |
| `docs/WYDANIE_v1.0.md` | Wydanie v1.0 (etykieta, `build.ps1 -Release <etykieta>`, kopia w `release\`) | `docs/` |
| `docs/NAZWY_PRZEGLAD.md` / `docs/IKONY_PRZEGLAD.md` / `docs/IKONY_DO_ZROBIENIA.md` / `docs/IKONY_PLAN.md` | Nazwy ostateczne PL (111 tekstów), przegląd ikon, brief ikon, plan przekolorowania | `docs/` |
| `docs/ANIMACJE_PROPOZYCJE.md` | Propozycje animacji (wszystkie warianty A zaakceptowane przez autora) | `docs/` |
| `docs/TEKSTY_KARTY_PROPOZYCJA.md` | Propozycja wariantów tekstów pod karty (rekomendacja: 5A łuk zostaje, karta w opisie klasy i zasobu; 3A; 4B) | `docs/` |
| `docs/AWANS_PRZEGLAD.md` | Sprawdzenie ekranu awansu (ryzyko: poz. 3 z Ukłonem) | `docs/` |
| `docs/TEST_2026-12-03_UWAGI.md` | Zbiorcze poprawki po teście 2026-12-03 (lista i stan: U1–U19, T1–T6) | `docs/` |
| `docs/BALANS_v1.0.md` | Model balansu v1.0 (sesja `at-balans-v4`) | `docs/` |
| `docs/AUDYT_DO_ZROBIENIA.md` | Lista audytu z autorem (A1–A15, kolumna „Decyzja autora") | `docs/` |
| `release\` | Kopie buildów `build.ps1 -Release <etykieta>` | `release/` |
| commit `d6da638` | Stan przed dopracowaniem bez gry (sesja `at-budowa-1-20`) | Git |
| Sesje `at-budowa-1-20` / `at-balans-v4` / `at-loca-v1` | Praca równoległa 2026-12-02 (dokończenie v1.0 / model / tooltipy Sonnet) | |
| `backup/pre_integration_2026-11-28/` / `backup/pre_etap2_2026-11-29/` / `backup/pre_pakiet1_2026-11-29/` / `backup/pre_pakiet2_2026-11-30/` | Kopie drzewa sprzed wielkich zmian | `backup/` |
| `backup/ArrowTrickster_P*_build*.pak` / `backup/ArrowTrickster_G*.pak` / `backup/ArrowTrickster_G9b.pak` | Buildy pakietów 1–5 i poprawek G5–G9 (nie wszystkie zainstalowane – sprawdzić `git status` i folder `Mods\`) | `backup/` |
| `AT_Glyph` / `AT_GLYPH_AURA` / `AT_GLYPH_MARK` / `AT_GLYPH_READY` / `AT_GLYPH_STACK` | Glyph (USUNIĘTY F1): strefa 3 rundy, aura 8 m, gotowość od 2. tury, `using VOID_AURA` | `Spell_Target.txt`, `Mechanics/Glyph.lua` (USUNIĘTE) |
| `AT_Helper_Glyph` `0d795b1f-8f48-469d-bd5b-a2fe6bfb73e4` | RootTemplate Glypha (USUNIĘTY F1) | `Public/…/RootTemplates/` (USUNIĘTY) |
| `AT_Detonator` / `AT_Detonator_Strike` | Detonator: teleport obok celu (`GROUND:TeleportSource(true,true)`) + cios sztyletem (`Target_PiercingThrust`, bez kosztu, bez rzutu, znacznik `AT_DETO_HIT`); po `CastedSpell` Detonatora `Osi.UseSpell(strzelec, AT_Detonator_Strike, cel)` po 50 ms | `Spell_Target.txt`, `Mechanics/Detonator.lua` (`OWNS: Detonator`) |
| `AT_DETO_HIT` / `AT_DETO_DMG_1/2/3` / `AT_DETO_D8_1..3` / `AT_DETO_D10_1..4` / `AT_DETO_MOC` | Statusy Detonatora: znacznik trafienia, obrażenia 2d6/4d6/6d6 (rank 1), 2d8/4d8/6d8 (rank 2), 2d10/4d10/6d10/8d10 (rank 3), pełna Moc | `Status_BOOST.txt` |
| `AT_DETONABLE` | „Gotowy do detonacji", ikona vanilla `Item_ARR_Arrow_Of_Detonation`, widoczny na portrecie wroga, próg 2 moje debuffy (limit 2/3/4 = kości detonowane) | `Status_BOOST.txt` |
| `AT_PRONE` | Powalenie (nowy plik `Status_KNOCKED_DOWN.txt`, `using PRONE`, oficjalne teksty gry EN „Prone" / PL „Powalenie"); rejestr `moje_debuffy.ciezkie` z `AT_PRONE` w `MY_DEBUFF`, poza `ECHO_REFRESH` | `Status_BOOST.txt` |
| `AT_PIERCE_PINNED` | Przygwożdżony (Piercing III): `ActionResourceBlock(Movement)` na 1 turę celu (cel leży całą swoją następną turę, w kolejnej wstaje za pół ruchu) | `Status_BOOST.txt` |
| `AT_PIERCE_REQ` | Znacznik Przebijającego strzała | status |
| `AT_Piercing_Base` / `AT_Piercing_II` / `AT_Piercing_III` / `AT_PiercingRank_II` | Przebijający strzał: nowy plik `Spell_Teleportation.txt`? Nie – `Spell_Zone.txt`, Zone linia 1:1 vanilla `Zone_ArcaneShot_PiercingArrow`, `Range 20`, rzut na Siłę z ST 8+biegłość+mod Cha, `SpellFail` = zdany rzut: Moc + kość broni bez efektów; kontenery II/III + 6 wariantów, `UseCosts` wpisane wprost, `AT_PIERCE_PINNED` 1 turę; ranga II poz. 8, ranga III przez `AT_Ranks_III` poz. 11 | `Spell_Zone.txt` |
| `AT_FabledHuntress` | Fabled Huntress (poz. 12, `Highlighted`, `ReduceCriticalAttackThreshold(1)` bez warunku; wzorzec vanilla `SharedDev Passive.txt:2496` `ImprovedCritical`); nazwa robocza PL „Baśniowa łowczyni" | `Passive.txt` |
| `AT_ExtraAction` / `AT_ExtraAction_20` | +1 akcja na poziomie 10 / 3 akcje na poziomie 20 (`Boosts` `ActionResource(ActionPoint,1,0)`, wzorzec [V] Gustav `Low_GithProdigy_UnnaturalGrowth`, ikona vanilli `GenericIcon_Intent_Buff`) | `Passive.txt`, poz. 10 / 20 |
| `AT_Flow` / `AT_Momentum` / `AT_LongShow` / `AT_LastTrick` / `AT_GrandShow` | Pakiet 5: Przepływ (14, znacznik + UI, ikona Tempo), Rozpęd (16, `QUICK_COSTS_RUSH = {1,1,2,4,8}`), Długi pokaz (15, lekkie debuffy 3 tury przez `Osi.GetStatusTurns` + ponowne nałożenie), Ostatni trik (17, ułatwienie przy starcie tury z 0 Tricków), Wielki pokaz (18, +mod Cha do obrażeń od 5. innego skillu w turze) | `Mechanics/Tempo.lua`, `Mechanics/LongShow.lua`, `Mechanics/LastTrick.lua`, `Mechanics/GrandShow?` |
| `AT_LAST_TRICK` | Status Ostatniego trika: `IF(<lista premii Showmana>):Advantage(AttackRoll)`, zdejmowane przez `CastedSpell` skilla z grupą Showmana (Krok w mroku i Szybka ręka nie), koniec tury, koniec walki | `Status_BOOST.txt`, `Mechanics/LastTrick.lua` (`OWNS: LastTrick`) |
| `AT_SHOW_GRAND` | Status Wielkiego pokazu: `IF(<lista premii>):DamageBonus(CharismaModifier)`, do następnego `UsingSpell` | `Status_BOOST.txt` |
| `AT_GrandFinale` / `AT_GRAND_FINALE` | Wielki finał (20, Shout, akcja bonusowa, `OncePerCombat`, `Requirements Combat`, wzorzec `AT_Sleight`); status 1 tura → pole `finale` licznika tury; progi `AT_QUICK_COST_0` (akcja 0, bez dopłaty) i `AT_QUICK_SHADOW_0` (w cieniu: skille za 2 → 1 przez `Replace`) | `Spell_Shout.txt`, `Mechanics/GrandFinale.lua` (`OWNS: GrandFinale`) |
| `AT_QUICK_COST_0` / `AT_QUICK_SHADOW_0` | Progi Wielkiego finału: akcja 0 bez dopłaty / w cieniu skille za 2 → 1 | `Status_BOOST.txt` |
| `AT_QUICK_SHADOW_<N>` / `AT_STEP_SHADOW_1/2` | G7b: warianty cienia dla Szybkich sztuczek (N−1) i Kroku w mroku (+1/+2), nakładane/zdejmowane przez status progu; `AT_STEP_USED_3` z pustymi funktorami (nie dziedziczy z `using`) | `Status_BOOST.txt` |
| `AT_VANISH_FROM` | Znikający łucznik: zapamiętany atakujący z reakcji; `TurnEnded` atakującego zdejmuje `AT_VANISHED`; funkcja `M.Expire`, licznik `expired`; niewidzialność tylko na 1 turę | `Mechanics/Vanish.lua` (`OWNS: Vanish`) |
| `MinimumRollResult` | Podejrzany o crash przy wczytywaniu save'a (typ rzutu ataku); nieużywany, niepotwierdzony (crash był od G7) | `Mechanics/DebugRoll.lua` (USUNIĘTE) |
| `InterruptFlags "InterruptWhileInvisible"` | Bez flagi gra nie pyta niewidzialnego obserwatora o przerwanie (wzorzec vanilla GustavDev `Interrupt.txt:16` `Interrupt_AccursedSpecter`) | `Interrupt.txt` |
| `InterruptContext OnSpellCast` / `HasStringInSpellRoll('Attack')` | Przerwanie Strażnika od razu po zamiarze wroga (zamiast `IsAttack()`); wzorzec vanilla `SharedDev Interrupt.txt:94` `Interrupt_InstinctiveCharm` | `Interrupt.txt` |
| `InterruptContext OnPreDamage` | Przerwanie Znikającego łucznika na obrażenia od wroga (trafienie lub rzut obronny); wzorce vanilla `Interrupt_GithyankiParry` (Hit) i `Interrupt_ShieldMaster` (SavingThrow) | `Interrupt.txt` |
| `HasDamageEffectFlag(DamageFlags.Hit)` / `(SavingThrow)` | Flagi obrażeń dla przerwania Znikającego łucznika; DoT bez reakcji | `Interrupt.txt` |
| `GROUND:ExecuteWeaponFunctors(MainHand)` | Salwa w ziemię (jak vanilla `Target_Volley`); cele `Character() and not Self() and not Ally() and not Dead()` (wrogowie i neutralni) | `Spell_Target.txt` |
| `GROUND:TeleportSource(true,true)` | Teleport + cios w jednym spellu (wzorzec vanilla `SharedDev Spell_Target.txt:4623` `Target_ShadowStrike_Instant`) | `Spell_Target.txt` |
| `ModifyTargetRadius(Override,30)` | Detonator II: zasięg teleportu 30 m (VERIFY w grze) | `Passive.txt` |
| `ActionResourceBlock(Movement)` | Przygwożdżenie (Piercing III): blokada ruchu na 1 turę | `Status_BOOST.txt` |
| `Zone_ArcaneShot_PiercingArrow` / `Zone_GustOfWind` / `Zone_DRC_Pierce` / `ShockwaveCloud` | Wzorce Przebijającego strzału (linia, Siła, fala 1 tura bez rośnięcia) | vanilia / DA |
| `Target_OminousBite` | Efekty rzutu i trafienia strzału Strażnika (vanilla GustavX `Spell_Target.txt:993-994`, te same co w DA) | vanilia / DA |
| `Spell_Teleportation.txt` | Nowy plik Strzału teleportującego (1:1 DA Door: `TeleportSelf No`, 15 m, zasięg broni; `ActionPoint:1;AT_Tricks:2`, `OncePerTurn`) | `Spell_Teleportation.txt` |
| `Spell_Rush.txt` | Plik Detonatora jako szarży (USUNIĘTY O51) | (USUNIĘTE) |
| `Status_INVISIBLE.txt` | Niewidzialność Znikającego łucznika (kopia `INVISIBILITY`, znika przy rzucie bez flagi `Invisible` i z końcem walki, nie od obrażeń) | `Status_INVISIBLE.txt` |
| `Status_KNOCKED_DOWN.txt` | Powalenie (`using PRONE`, oficjalne teksty gry) | `Status_KNOCKED_DOWN.txt` |
| `Osi.TogglePassive` | Wyłączenie postawy Strażnika po walce (`LeftCombat`) i po wczytaniu save'a poza walką; zapas: zdjęcie statusu po 500 ms | `Mechanics/Sentinel.lua` |
| `docs/projekt_pakiet4.md` / `docs/projekt_pakiet5.md` | Projekty pakietów 4 i 5 (mechaniki, decyzje D1–D16) | `docs/` |
| `AT_SHIELD_MARK` | Znacznik Tarczy (ikona i nazwa Tarczy, opis uchwyt `he8cc5ddc…` EN/PL, bez Boosts, `RemoveConditions not HasTemporaryHP()`/`RemoveEvents OnDamage`, bez napisu i wpisu w dzienniku) | `Status_BOOST.txt`, `Shield.lua` |
| `M.SHOW_SEC` | Czas wyświetlania napisu wyniku rzutu k20 (6.0 s) | `Core/Log.lua` / stan |
| `M.STAGGER_MS` | Odstęp między nakładaniem statusów rzutu k20 (350 ms) | `DebuffRoll.lua` |
| `DR.NO_STAGGER` | Flaga wyłączająca odstęp napisów na czas przypadku testowego (`TestRunner.start` / `cleanup`) | `TestRunner.lua` |
| `AT_SPLIT_DMG` / `_CRIT` / `_MOC_HALF` | Statusy obrażeń Splittinga (z `DisableCombatlog`, przez `using`) | `Status_BOOST.txt` |
| `AT_PROBE_DMG_*` | Statusy próby obrażeń rundy 3 (do usunięcia po próbie) | `AT_PROBE_DMG.txt` |
| `AT_DROLL_*` | Statusy rzutu k20 (z `DisableCombatlog`) | `Status_BOOST.txt` |
| `Core/Log.lua` | Log `[AT]` do `AT_ScriptLog.txt` (bufor 8000 linii, zapis 1 s, dołącza poprzedni, znacznik „NOWA SESJA LUA"); `Log.File` tylko do pliku | `ScriptExtender/Lua/Core/` |
| `AT_ScriptLog.txt` | Główny log Lua moda | `Script Extender/` |
| `M.BACKEND` / `M.DETECT` / `M.SHOW` / `DMG_MODE` / `MOC_MODE` | Przełączniki mechanik w buildzie zbiorczym (regresję da się przypisać) | `Core/` |
| `backup/pre_integration_2026-11-28/` | Kopia drzewa sprzed integracji zbiorczej 28.11 | `backup/` |
| `docs/TESTY_ZBIORCZE.md` | Lista testów dla autora po buildzie zbiorczym | `docs/` |
| `AT_ShieldProbe.json` / `AT_ProbeDmgLog.json` | Logi sond Tarczy i obrażeń | `Script Extender/` |
| `FALSE_LIFE` | Status vanilla nadpisujący temp HP Tarczy (65 → 7) | vanilia |
| `END_POLICY shield_last` / `Events.OnComponent` / `env.mark` | Backend Tarczy (zapis wprost `health`) | `Shield.lua` |
| `fcheck` | N/A dla pól funktorów zwracanych przez SE v33 jako `Array<stats::FunctorGroup>` | `TestRunner.lua` |
| `_archive/STAN_PROJEKTU_do_2026-11-28.md` | Stary `docs/STAN_PROJEKTU.md` przed przepisaniem 28.11 | `_archive/` |
| `docs/sesja_2026-11-27_zestawienie.md` | Zestawienie balansu AT vs vanilla (sesja 27–28.11, rundy 1–6, decyzje autora 13:25 i 15:45) | `docs/` |
| `_archive/Arrow_Trickster_koncept_v5.md` | Koncept v5 przed konwersją na v6 (29.11) | `_archive/` |

## Terminologia (po polsku, jak w grze)

| Term | Znaczenie |
|------|-----------|
| Tricks | Zasób klasy (skrót: AT_Tricks) |
| Tempo | Pasywka odnawiania Tricks (poz. 3 po pakiecie v2) |
| Showman / Rytm | Pasywka budująca Show przy różnych skillach (poz. 3) |
| Tarcza ze sztuczek / Mistrz ceremonii | Tymczasowe HP za wydany Trick (poz. 2) |
| Umbral Step | Teleport, akcja bonusowa (poz. 2) |
| Umbral Sentinel | Ochrona sojuszników, anulowanie_ataku (poz. 7) |
| Znikający łucznik | Niewidzialność + teleport po otrzymaniu obrażeń (poz. 9) |
| Detonator | Teleport do celu + cios sztyletem, konsumuje debuffy (poz. 10) |
| Splitting Shot | Łańcuch strzałów, maks. 5 celów (poz. 5) |
| Lacerating Arrow | Wybór debuffa z kontenera (poz. 1) |
| Salwa | AoE, zestawy debuffów (poz. 2) |
| Aimed Shot | Pojedynczy cel, wysokie obrażenia (poz. 5) |
| Piercing Shot | Linia, rzut na Siłę celu (poz. 8) |
| Teleporting Shot | Teleport celu, utility (poz. 9) |
| Echo Arrow | Powrót strzały, odświeża debuffy (poz. 4) |
| Ace | Ułatwienie po pudle, zwrot Tricka (poz. 4) |
| Drabinka zwrotów | Akcja / bonus / Trick za źródła w turze (poz. 5) |
| Cienisty łucznik | Widzenie w ciemności, zniżka kosztów (poz. 7) |
| Evasion | Unik, jak vanilli (poz. 1 po pakiecie v2) |
| Fabled Huntress | Próg krytyka -1 (poz. 12) |
| Szybka ręka / Sleight of Hand | Odnawia Tricks, premia Cha (poz. 4) |
| Szybkie sztuczki / Quick Tricks | Zdejmuje koszt akcji, rosnąca dopłata Tricks (poz. 4) |
| Moc | Dodatkowe obrażenia Force przy debuffie (poz. 1) |
| Przepływ | Tempo +3/+2 (poz. 14) |
| Długi pokaz | Lekkie debuffy 3 tury (poz. 15) |
| Rozpęd | Dopłaty 1/1/2/4/8, kara −1k8 (poz. 16) |
| Ostatni trik | Ułatwienie przy starcie z 0 Tricków (poz. 17) |
| Wielki pokaz | +mod Cha do obrażeń po 4. skillu (poz. 18) |
| Wielki finał | Capstone, max 4 Szybkie sztuczki bez dopłaty (poz. 20) |

## Ścieżki kluczowe

| Ścieżka | Przeznaczenie |
|---------|---------------|
| `tools/stats_src/*.txt` | Źródło statów (edycja ręczna) |
| `tools/at_registry.json` | Rejestr spelli, pasywek, list |
| `tools/gen_registry.py` | Generator statów i rejestru |
| `tools/check_mod.py` | Walidacja modu (bramka przed buildem) |
| `build.ps1` | Build: generatory, ikony, pak → `Mods\` |
| `tools/bridge.py` | Most do gry (komendy przez `send`) |
| `tools/offline/run_tests.py` | Testy offline (static/state) |
| `Public/ArrowTrickster_…/Stats/Generated/` | Wygenerowane staty (NIE edytować) |
| `Mods/ArrowTrickster_…/ScriptExtender/Lua/` | Lua: Bootstrap → Core → Mechanics → Tests |
| `docs/opencode/` | Baza wiedzy OpenCode (ten plik i rodzeństwo) |
