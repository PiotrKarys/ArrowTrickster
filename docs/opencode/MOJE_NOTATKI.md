# MOJE NOTATKI — stan projektu Arrow Trickster (moja lektura wszystkich plików)

Ten plik jest moim zbiorczym raportem po przeczytaniu wszystkich plików technicznych projektu.
Nie zmieniam żadnych plików w repozytorium — tylko czytam i dokumentuję.

================================================================================
1. PROJEKT W PIGULCE
================================================================================
- Nazwa: Arrow Trickster — mod klasy do Baldur's Gate 3 (Patch 8+)
- Folder projektu: C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_new\
- Repozytorium: PiotrKarys/ArrowTrickster (nowe), stary: PiotrKarys/ArrowTrickster_old (tag bv2-final)
- Gałąź: main
- UUID moda: d0f0c3a9-94e1-4132-acf9-7211431ea896
- Folder modu: Mods/ArrowTrickster_d0f0c3a9-…/  oraz  Public/ArrowTrickster_d0f0c3a9-…/
- Klasa: łucznik bez czarowania, zasób Tricks (AT_Tricks), poziomy 1–20, szkielet łotra (tożsamość w dialogach)
- Autor podejmuje wszystkie decyzje; ja (Claude) doradzam i implementuję

================================================================================
2. ARCHITEKTURA — DATA + LUA
================================================================================
- Dane (Data) = UI i wizualne: klasa, zasób, progresja, listy, ikony, animacje, efekty, koszty na pasku, szkielety statusów, loca EN/PL (xml)
- Lua = logika: warunki, liczniki, zwroty zasobu, rzut k20, "mój debuff", Moc, Showman, drabinka, Tempo, Tarcza
- Podział jest twardy: koszt widoczny i blokada kosztu zostają w danych (UseCosts, ModifyUseCosts, Cooldown, warunki dostępności); Lua zwraca zasób po fakcie
- Żadna mechanika w dwóch miejscach: każdy plik Lua mechaniki ma w 1. linii "-- OWNS: <mechanika>", a check_mod.py ma wykrywacz w OWNS_DATA
- Lua: bez globali, stan w ModVars AT_State (klucze płaskie), zero Osi.* przy ładowaniu pliku, listenery silnika tylko w Core/Events.lua, niepewne API SE = "-- VERIFY:"

================================================================================
3. PIPELINE BUDOWY (build.ps1)
================================================================================
Kroki (w kolejności):
0. Ikony skilli: art/icons/AT_Icon_*.png -> atlas AT_Icons.dds + AT_Icons.lsx + TextureBank (lsx->lsf) + DDS per ikona + Tricks.DDS (narzędzie png_to_skill_icons.py, wymaga Pillow/numpy, uruchamiane przez -P)
0b. Generowane (P0): gen_registry.py (rejestr + stats_src -> Generated stats + Registry.lua), gen_progression_lua.py (ProgressionData.lua), gen_buildinfo.py (BuildInfo.lua)
0c. check_mod.py = PASS (bramka, brak buildu przy FAIL)
0d. Przy -Release: brak plików AT_PROBE_* w stats_src ani w RootTemplates ani w rejestrze (inaczej build odrzucany)
1. Lokalizacja: pakowana jako xml (english.xml, polish.xml), bez konwersji do .loca
2. Staging: tylko Mods + Public do folderu tymczasowego
2a. Kontrola: oba języki jako xml, brak .loca
2b. Metadane GUI (metadata.lsx -> metadata.lsf przez Divine)
2c. Zasoby Content (TextureBank): lsx -> lsf przez Divine
2d. MultiEffectInfos (efekty AT_): lsx -> lsf przez Divine
2e. RootTemplates (przywołany glif): lsx -> lsf przez Divine
3. Pak: Divine create-package z stagingu do .pak
3b. Kontrola: pak zawiera ScriptExtender/Config.json, BootstrapServer.lua, Core/Registry.lua
4. Instalacja: kopia .pak do %LocalAppData%\Larian Studios\Baldur's Gate 3\Mods (gra musi być wyłączona)
5. Wydanie: kopia paka z etykietą do release\ArrowTrickster_<etykieta>.pak

================================================================================
4. NARZĘDZIA W tools/
================================================================================
- gen_registry.py      Rejestr v2 (at_registry.json) -> dane Stats/Generated + Lua Registry.lua; makra {{SPELLID_OR:LISTA}}, {{NAMES:LISTA}}, {{VAL:KLUCZ}} z balans.json
- gen_progression_lua.py Progressions.lsx -> Core/ProgressionData.lua (AddSpells, resource, feat, boosts, selectors)
- gen_buildinfo.py     BuildInfo.lua (data, wersja moda z meta.lsx, SE RequiredVersion, release=true przy -Release)
- gen_gui_metadata.py  GUI/metadata.lsx z nagłówków DDS (MapKey, w, h, mipcount)
- png_to_skill_icons.py  art/icons/AT_Icon_*.png -> atlas 512x512 DXT5 + 4 rozmiary DDS per ikona (380/192/144/72 BC7) + AT_Icons.lsx + TextureBank + 6 plikow AT_Tricks.DDS (zasob)
- png_to_class_icons.py  art/ArrowTrickster_*px.png -> 3 pliki AT_ArrowTrickster.DDS (300/144/152)
- gen_class_icons.py   Placeholder ikony klasy (fiolet+zloto, strzała), nieskompresowane DDS
- check_mod.py         Kontrola spójności (1457 linii): staty ASCII/limit 4000 znaków, cudzysłowy, duplikaty, prefiksy AT_, loca EN=PL=użyte, UUID, referencje AT_*, G7 (ten sam spell w dwóch UnlockSpellVariant), proby AT_Probe_* poza progresją, D8 ("mój debuff" tylko w Lua), BG3SE (Config.json, Ext.Require, składnia Lua 5.4 przez lupa, literaly AT_, OWNS, most), efekty (MultiEffectInfos), pola całkowite, reguły mechanik (OWNS_DATA), most plikowy (biała lista, brak wykonywania kodu, at_sync bez apply, at_bridge tylko status, DONE_MAX=500), gen_registry --check, balans ({{VAL:}} w stats_src)
- bridge.py            Most plikowy agent -> gra (AT_Cmd.json, AT_CmdResult.json, AT_CmdDone.json, AT_BridgeAlive.json); kody wyjścia 0/1/2/3; biała lista komend; --safe dla komend tworzonych wrogów/manekinów; odrzuca at_sync apply i at_bridge poza status
- balance_model.py     Model balansu (walka 4 tury, 1 cel, DFS z pamięci); warianty base/ss/nerf/v2/v4; bazy porównawcze vanilli (Throwzerker, Gloom/Assassin, wojownik łucznik, mnich Otwartej Dłoni, Nightbringer)
- balance_v6.py        Model balansu v6 (Monte Carlo, 4 rundy, 1-3 wrogowie, boss KP+3); polityka "najlepszy nastepny ruch" z lambda ceny Tricka
- vanilla_top_model.py Szacunek DPR topbuildów vanilli (Throwzerker, Gloom/Assassin, wojownik łucznik, mnich OD, Nightbringer)
- complexity_model.py  Zlozonosc klas (wpisy panelu awansu, aktywne zdolnosci, zasoby, liczniki stanu)
- balans.json          Liczby balansu w jednym miejscu (TRICKS_PER_LEVEL, progi puli, DMG_* formuly, tarcza, Detonator)
- bridge.py, offline/run_tests.py (+prelude.lua, sim_klasa_v1.lua, sim_klasa_v1_brzegowe.lua), se/ScriptExtenderSettings.json

================================================================================
5. STRUKTURA MODU (Mods/ + Public/)
================================================================================
Mods/<UUID>/:
  meta.lsx             (UUID d0f0c3a9-…, Version64=72057594037927936 = 2.0.0.0, zaleznosci GustavDev, GustavX, opis autora)
  ScriptExtender/
    Config.json          RequiredVersion 33, ModTable ArrowTrickster, FeatureFlags [Lua]
    Lua/
      BootstrapServer.lua  (tylko Ext.Require)
      Core/
        BuildInfo.lua        (generowane: data, wersja moda, seRequiredVersion, release=false)
        Constants.lua        (UUID własne = uuid_registry.md; vanilla = z UnpackedData)
        Events.lua           (jedyna rejestracja listenerow i komend; szyny TC.Subscribe / Tempo.Subscribe dozwolone)
        Log.lua              (Log.Info/Warn/Error/File; w wydaniu release=true milczy)
        ProgressionData.lua  (generowane: poziomy 1-20 + multiclass, AddSpells, resource, feat, boosts, selectors)
        Registry.lua         (generowane: schemat 2, mod, spells, passives, statuses, myDebuffs, debuffFamilies, debuffRequests, choices, interrupts, basicAttacks, lists, probe, balance)
        Util.lua             (pomocnicze: PVGetMany/PVSetMany, IsArrowTrickster z cache, itp.)
      Mechanics/
        Ace.lua              (-- OWNS: Ace; zwrot trika przy trafieniu celu z debuffem)
        Audience.lua         (-- OWNS: Audience; Publiczność: zabójstwo celu z moim debuffem +1 trik, raz na rundę; M.HeldAtDeath)
        Bow.lua              (-- OWNS: Bow; Ukłon: następny skill bez kosztu trików i bez akcji, raz na walkę; AT_BOW_FREE, AT_QUICK_BOW_N)
        Bridge.lua           (-- OWNS: Bridge; most plikowy: Events.Command, biała lista, at_sync bez apply, at_bridge tylko status, DONE_MAX=500)
        DebuffRoll.lua       (-- OWNS: DebuffRoll; rzut k20: sukces od 7 (91%), AT_DREQ_* zadania, AT_DROLL_OK_/FAIL_*, kubek DoT-ów, cup_apply, cup_up=5 tur)
        Detonator.lua        (-- OWNS: Detonator; teleport do celu + cios sztyletem, 3 triki, raz na walkę, 12 m, tiki DoT-ów, AT_DETO_NOAOO (IgnoreLeaveAttackRange), AT_DETO_D10_*)
        GrandFinale.lua      (-- OWNS: GrandFinale; akcja bonusowa, raz na walkę, AT_QUICK_COST_0 (0 triki) i AT_QUICK_SHADOW_0 (w cieniu 2->1), pole finale w TurnCounter)
        Ladder.lua           (-- OWNS: Ladder; drabinka zwrotów: krytyk, zabójstwo, 4. skill w Showman -> akcja / akcja dodatkowa / trik)
        LastTrick.lua        (-- OWNS: LastTrick; ułatwienie przy starcie tury z 0 trików, AT_LAST_TRICK, zdejmowane po 1. skille)
        LongShow.lua         (-- OWNS: LongShow; Bis: debuffy trwają 3 tury zamiast 2, kubek +2 tury, UnlockSpell(AT_TakeABow))
        Piercing.lua         (-- OWNS: PiercingDebuff; Przebicie: linia 20 m, rzut na Siłę, AT_PRONE (powalenie 1 turę), losowy debuff lekki k20 od 10 bez ułatwienia)
        Power.lua            (-- OWNS: Moc; obrażenia Force, LevelMap AT_Moc 1k4/2k4/3k4 (maks 3k4), AT_MocHalf, AT_MOC_EV/AT_MOC_HALF_EV zdarzenia)
        QoL_ProgressionSync.lua (-- OWNS: QoL_ProgressionSync; suchy przebieg at_sync, tylko dodaje brakujące AT_*, nie usuwa)
        QuickTricks.lua      (-- OWNS: QuickTricks; przełącznik Szybkich sztuczek, progi AT_QUICK_COST_1/2/4/8, AT_QUICK_SHADOW_*, AT_QUICK_BOW_*, AT_QUICK_ON, AT_QUICK_EV, AT_STEP_USED_/SHADOW_, koszt bazowy 1, w cieniu N-1, DisablePortraitIndicator)
        Sentinel.lua         (-- OWNS: Sentinel; przełącznik postawy, przechwycenie ataku na sojusznika, koszt 2->3->6->10->15 w walce, raz na walkę, AT_SENTINEL_NEXT_*, AT_SENTINEL_SPENT, AT_SENTINEL_TXT_*)
        ShadowArcher.lua     (-- OWNS: ShadowRecheck; Cienisty łucznik: AT_IN_SHADOW, AT_SHADOW_CHECK 300ms po teleporcie, widzenie w ciemności 18m)
        Shield.lua           (-- OWNS: Shield; Tarcza ze sztuczek: tymczasowe PW = mod Dex + mod Cha za wydany trik, limit 3 x poziom, AT_SHIELD_MARK, AT_SHIELD_TEMPHP, END_POLICY shield_last, Events.OnComponent)
        Showman.lua          (-- OWNS: Showman; Showman/Rytm: premia Cha do trafienia od 2. innego skilla w ciągu, AT_SHOW_ARMED, AT_SHOW_1..4, AT_SHOW_FINALE (aura 6m, +1 sojusznikom), AT_SHOW_TXT_2/3/4 napisy nad głową)
        Splitting.lua        (-- OWNS: SplitCarry/SplitSurcharge/SplitHopDamage; Seria: łańcuch do 5 celów, skok 9m, Okulawienie na każdym celu, przenoszenie 2 debuffów, dopłaty 0/1/3/5/5, AT_SPLIT_DMG/Critical/MOC_HALF, Moc połowiczna na skokach)
        Tempo.lua            (-- OWNS: Tempo; Tempo: +3 przy 0 trików / +2 przy 1+, 1. tura +1, kasowane przez zwykły atak i Strażnik I/II, AT_TEMPO_ATTACKED, AT_Tempo_Track, AT_TEMPO_TXT_0..3, DETECT="osiris" kandydat)
        TurnCounter.lua      (-- OWNS: TurnCounter; licznik tury w ModVars AT_Turn_<pole>_<uuid>, Showman, drabinka, Szybkie sztuczki, QUICK_COSTS={1,1,2,4,8}, FINALE_COSTS={0,0,0,1,4,8}, ABORT_MS=15s, LATE_MS)
        UmbralStep.lua       (-- OWNS: UmbralStep; Krok w mroku: 18/21/24m, BonusActionPoint:1 bez ruchu, AT_STEP_USED_1/2/3, AT_STEP_SHADOW_1/2, AT_UmbralStep_I (poz.2, zdejmowana na 6), reset na początku/końcu tury i po walce)
        Vanish.lua           (-- OWNS: Vanish; Znikający łucznik: reakcja + 1 trik, niewidzialność + teleport 3m od atakującego, AT_VANISH_FROM, AT_VANISHED, raz na walkę, TurnEnded atakującego zdejmuje AT_VANISHED)
        Volley.lua           (-- OWNS: Volley; Salwa: kontener 3 warianty (Krwawa mgła, Zgnilizna, Krwawy żar), 2-3 strzały, k20 od 10 bez ułatwienia, 1k4 obrażenia, AT_VREQ_*, AT_VOLLEY_SHOT_*, AT_VOLLEY_TXT_*)
      Tests/
        TestRunner.lua       (runner testow na 4 poziomach: static/state/live/combo, haki T.Hook, T.SetCostProbe, Ctx:Dummies zamrożenie manekinów)
        Cases/               (przypadki testowe: Class.lua, Mechanics.lua, Live.lua, Combo.lua, Watch.lua, LiveMore.lua, SweepCases.lua, Bridge.lua, Pakiet3.lua, Pakiet4.lua, Pakiet5.lua, BalansV2.lua, ExtraCases.lua, VolleyCases.lua)
        CaseUtil.lua         (pomocnicze testowe)
        CombatLog.lua        (!at_clog: dziennik walki, AttackedBy, zmiany HP/HP tymczasowe/Trików, statusy AT, zabójstwa, tury, walki)
        Diag.lua             (!at_diag on, !at_snap [opis]: migawka postaci AT, poziomy, HP, KP, Zr/Cha, Tricki, broń w slotach, pasywki/spelle/statusy AT z turami)
        Probe.lua            (!at_probe give|remove|spawn|clear|ac on/off|crit on/off|log|status, AT_ProbeLog.json)
        Spawn.lua            (S.CreateHostiles, S.Delete)
        Watch.lua            (!at_watch on|off|clear|status: dziennik prawdziwych rzutów, AT_WatchLog.json, koszty, akcje, statusy, cooldowny)

================================================================================
6. REJESTR v2 (tools/at_registry.json) — kluczowe fakty
================================================================================
- Schemat 2, "_opis": rejestr v2 jako jedyne źródło prawdy
- mod: nazwa ArrowTrickster, prefiks AT_, zasób AT_Tricks
- spells: 31 wpisów (AT_Lacerating, AT_Volley, AT_UmbralStep, AT_TakeABow, AT_Sleight, AT_Aimed, AT_Split, AT_Piercing_I, AT_Detonator, AT_Detonator_Strike, AT_Sentinel_Shot, AT_Vanish_Step, AT_GrandFinale + warianty i rangi II/III)
  Każdy ma: name, poziom, warianty, koszt, grupa_showmana, flagi (ma_rzut_na_trafienie, kosztuje_akcje, zadaje_obrazenia, moc, neutralny_show, wewnetrzny, raz_na_ture, raz_na_walke, ranga, zastepuje, nastepny_nie_powtorka, bez_uklonu)
- interrupts: 2 (AT_Interrupt_Sentinel koszt AT_Tricks:2, AT_Interrupt_Vanish koszt ReactionActionPoint:1;AT_Tricks:1, cooldown OncePerCombat)
- passives: 26 wpisów (AT_WeaponTrick, AT_TricksPool, AT_TricksShortRest, AT_TrickSpent_Track, AT_Moc, AT_Ace, AT_Ace_Miss, AT_Evasion, AT_ShieldOfTricks, AT_Tempo, AT_Showman, AT_Curtain, AT_Audience, AT_LongShow, AT_QuickTricks, AT_Split_Track, AT_Mastery_I/II/III, AT_ShadowArcher, AT_Ladder, AT_Ladder_Track, AT_Sentinel, AT_FabledHuntress, AT_VanishingArcher, AT_LastTrick, AT_GrandShow)
- wybory: A (AT_PerformanceStyle: AT_Tempo, AT_Showman na 3,9), B (AT_StageAct: AT_Curtain, AT_Audience, AT_LongShow na 3,9,13)
- statuses: AT_BLEEDING_I..V, AT_POISONED_I..V, AT_BURNING_I..V, AT_BANE_I/II, AT_PRONE, AT_MOC_EV/DMG/HALF_DMG, AT_ACE_MARK/EV, AT_TEMPO_ATTACKED, AT_BASIC_HIT, AT_TRICK_SPENT, AT_BOW_FREE, AT_DETONABLE (wszystkie moj_debuff=true poza AT_MOC_*, AT_ACE_*, AT_TEMPO_ATTACKED, AT_BASIC_HIT, AT_TRICK_SPENT, AT_BOW_FREE, AT_DETONABLE)
- rodziny_debuffow: BLEEDING (5 poziomów, priorytet 1, Slashing), POISONED (5, priorytet 2, Poison), BURNING (5, priorytet 3, Fire), BANE (2, priorytet 4)
- zadania_debuffow: 7 zadań (AT_DREQ_BLEED/POISON/BURN/BANE, AT_VREQ_BLEED_POISON/POISON_BURN/BLEED_BURN) — audyt E: każdy wariant Rozdania i Salwy ma dokładnie jedno zadanie
- splitting: koszty skoków [0,1,2,2,0], promień 9m
- zwykle_ataki: Projectile_MainHandAttack, Target_MainHandAttack, Projectile_OffhandAttack, Target_OffhandAttack
- listy: ACE, ACE_ALL, QUICK, QUICK_T1/T2, TRICKS (bez bez_uklonu: Detonator), DMG, ONCE_PER_TURN
- probe: spells: [] (proby techniczne usunięte)

================================================================================
7. PLIKI ŹRÓDŁA STATÓW (tools/stats_src/)
================================================================================
- Equipment.txt          Ekwipunek startowy (EQP_CC_AT_ArrowTrickster: WPN_Longbow ×2 jako dwie pierwsze grupy + sztylet; initialweaponset "Ranged"; pierwsza grupa "przepada" — znana pułapka)
- Interrupt.txt          Przerwania (AT_Interrupt_Sentinel, AT_Interrupt_Vanish)
- Passive.txt            Pasywki (48 wpisów; AT_Mastery_I/II/III, AT_ShieldOfTricks, AT_Tempo, AT_Showman, AT_Curtain, AT_Audience, AT_LongShow, AT_QuickTricks, AT_Split_Track, AT_WeaponTrick, AT_TricksPool, AT_TricksShortRest, AT_TrickSpent_Track, AT_Evasion, AT_ShadowArcher, AT_Ladder, AT_Ladder_Track, AT_Sentinel, AT_FabledHuntress, AT_VanishingArcher, AT_LastTrick, AT_GrandShow)
- Spell_Projectile.txt   Pociski (Lacerating, Aimed, Splitting, Volley kontenery i warianty)
- Spell_Shout.txt        Krzyki (Szybka ręka, Ukłon, powrót Echa)
- Spell_Target.txt       Cele (Seria, Przebicie, Detonator cios, Strzał teleportujący)
- Spell_Zone.txt         Strefy (Przebijający linia)
- Status_BOOST.txt       Statusy (debuffy I–V, Moc, kubek, napisy k20, Tarcza, Detonator tiki)
- Status_INVISIBLE.txt   Niewidzialność (kopia INVISIBILITY)
- Status_KNOCKED_DOWN.txt Powalenie (używane przez Przebicie)

================================================================================
7b. PLIKI WYGENEROWANE (nie edytować ręcznie)
================================================================================
- Public/<UUID>/Stats/Generated/Data/*.txt  (z tools/stats_src przez gen_registry.py, nagłówek "GENEROWANE… NIE EDYTOWAĆ")
- Mods/<UUID>/ScriptExtender/Lua/Core/Registry.lua
- Mods/<UUID>/ScriptExtender/Lua/Core/ProgressionData.lua
- Mods/<UUID>/ScriptExtender/Lua/Core/BuildInfo.lua
- .gitattributes wymusza eol=lf dla wygenerowanych plikow (A6 z audytu)

================================================================================
8. LOKALIZACJA
================================================================================
- Mods/<UUID>/Localization/English/english.xml  (256 uchwytów, version +1 przy zmianach)
- Mods/<UUID>/Localization/Polish/polish.xml    (256 uchwytów, te same contentuid i version co EN)
- Kontrola: EN = PL = użyte w Public, wszystkie uchwyty mają version identyczne, brak pustych tekstów, placeholdery [n] zgodne
- Nazwy EN (zatwierdzone 2026-12-05): Showstopper, Dealer's Choice, The Prestige, Flicker, Misdirection, Lights Out, Hawkeye, Trump Card, Vanishing Act, Standing Ovation, Nothing Up My Sleeve, Encore, Applause, Shuffle; Rhythm N, Cost
- Nazwy PL (zmienione 2026-12-03, tylko PL): Krwawienie (było Krwawa rana), Zatrucie (było Toksyna), Zguba (było Niedola), Rytm (było Showman/Tempo/Mistrz ceremonii), Owacja (było Zwrot), koszt (było dopłata)
- Szybka ręka → Przetasowanie (PL, wybór Claude'a)
- Uwaga: te same nazwy PL co statusy vanilli (Krwawienie, Zatrucie, Zguba)

================================================================================
9. GIT
================================================================================
- Repo: PiotrKarys/ArrowTrickster (nowe, commit startowy a2878df), stary: PiotrKarys/ArrowTrickster_old (tag bv2-final, commit c890ceb)
- Gałąź: main
- Commit i push TYLKO na polecenie autora; wiadomość: <obszar>: <co zmienione>
- Nigdy push --force, nigdy commit .pak ani .loca
- Generowane DDS ikon w .gitignore; generowane Lua i staty z Public/ są w repo
- Niezacommitowane: pakiet BV2 (build 12), P0 (klasa 1-20), zmiany po audycie 2026-12-04

================================================================================
10. ŚCIEŻKI ZEWNĘTRZNE (z CLAUDE.md)
================================================================================
- Workspace: C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_new\
- BG3SE: G:\SteamLibrary\steamapps\common\Baldurs Gate 3\bin\DWrite.dll, bin\ScriptExtenderSettings.json (CreateConsole: true; wzór tools/se/ScriptExtenderSettings.json)
- Dane gry (TYLKO ODCZYT): C:\Users\piotr\Documents\BG3Mods\BG3Tools\Multitool\UnpackedData\ (Shared, Gustav, GustavX)
- Lokalizacja gry: C:\Users\piotr\Documents\BG3Mods\BG3Reference\GameLoca\EN\english.xml, …\PL\polish.xml
- Mody referencyjne: C:\Users\piotr\Documents\BG3Mods\BG3Reference\ (DeathArcher, Duskblade, MindWeaver, Nightbringer, BloodMage, UnlockLevelCurve) — NIE pakować do moda
- Mody gry: %LocalAppData%\Larian Studios\Baldur's Gate 3\Mods\
- Narzędzia: C:\Users\piotr\Documents\BG3Mods\BG3Tools\ (Multitool, LSLib\Tools\Divine.exe, ModManager\BG3ModManager.exe)
- Most czyta wyniki z: %LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\ (AT_ScriptLog.txt, AT_TestReport.json)

================================================================================
11. STAN PROJEKTU (z STAN_PROJEKTU.md + plan_od_zera.md + PLAN_PO_AUDYCIE.md + WYDANIE_v2.0.md)
================================================================================
- Faza: klasa 1-20 napisana w całości (P1-P5 naraz), czeka na audyt z autorem i test w grze
- check_mod PASS, offline static 251/0 (poz. 1/3/5/9/10/12/20), state 25/1 (FAIL ST.DUMMY.SPAWN = manekin tylko w grze)
- Build zainstalowany w Mods\, NIEzacommitowane
- Lista audytu: docs/AUDYT_DO_ZROBIENIA.md (pkt 2: decyzje A1-A15, wszystkie zatwierdzone/wdrożone)
- Następny etap: 1. Audyt z autorem, 2. Test w grze (most: at_test static, at_sync; z manekinami tylko po zgodzie autora), 3. Commit (na polecenie autora), 4. P6: tooltipy, ikony, model balansu
- Plan po audycie 2026-12-04: obszary 1-9; autor wybrał kolejność: 1 Czytelność → 6 Odczucie → 2 Synergie → 4 AI → 5 AutoEquip → 3 Środowisko → 7 MCM → 8 Wydanie → 9 Card Trickster
- Obszary zrobione: 1 Czytelność (tooltipy skrócone, liczby przez DescriptionParams), 5 AutoEquip (usunięty QoL_AutoEquip.lua), 6 Odczucie (animacje warianty A z ANIMACJE_PROPOZYCJE.md, dźwięk Detonatora i Finału przez efekt vanilli)
- Obszary otwarte: 2 Synergie (raport, bez zmian kodu), 3 Środowisko (multiclass, respec, wczytanie, Honor), 4 AI (pominięte — tylko notatka), 7 MCM (nie teraz), 8 Wydanie (v2.0, EN+PL, build -Release v2.0 po teście w grze), 9 Card Trickster (Faza A po wydaniu, potrzebny plik spec od autora)
- Wydanie v2.0: meta.lsx Version64=2.0.0.0 (72057594037927936); build.ps1 -Release v2.0; bramka check_mod; wersja bez diagnostyki (BuildInfo.release, bez Tests/ i mostu); Nexus opis EN + PL; zrzuty ekranu (7 punktów); commit + tag v2.0 na polecenie autora

================================================================================
12. KLUCZOWE DECYZJE AUTORA (z decyzje_i_zmiany.md, skondensowane)
================================================================================
- Data + BG3SE (Lua), twarda zależność, bez fallbacku
- Prefiks AT_ na wszystko; nowe UUID dla każdego obiektu
- Klasa 1-20 bez podklas i bez czarowania; jedyny mechanizm rangowy: Mistrzostwo trików I/II/III + Gwóźdź programu i Przetasowanie
- Pula Tricks: +3 na poziomach 1,4,8,12,16 (decyzja 2026-12-06); odnowa 50% na krótki, 100% na długi
- Detonator: poz. 10, koszt 3 Triki (decyzja po buildzie 11), bez akcji, raz na walkę, bez zwrotu, 2k10 za debuff bez limitu, bez rang, bez przeskoku, tiki DoT-ów od razu
- Wielki finał: dopłaty 0,0,0, potem 1,4,8 (dalej 8); skille przyspieszone w finale bez kary Rozpędu
- Tempo: poz. 3-9 ranga I (+3/+2), poz. 10 ranga II (+2/+1 +3m ruchu pasywnie), od 14 Przepływ +3/+2 (usunięto Tempo II i Przepływ jako osobne)
- Zwykły atak: zawsze +1 trik (kasuje Tempo i zeruje Show, tylko w walce, raz na rundę, także przy pudle)
- Salwa: koszt 2 triki, strefa 3m, 1k6 + premia bez Zręczności, k20 bez ułatwienia (sukces od 7 = 70%)
- Piercing: 2 rangi (I na 8, II na 11), wchodzi jako I; tylko +mod Dex do obrażeń; rzut na Siłę celu; przewrócenie/przygwożdżenie
- Moc: maks 3k4 (1k4/2k4/3k4 od 1/5/9; połowa 1k4/1k4/1k4/2k4); tylko skille AT_; Lua po trafieniu
- Ukłon: następny skill bez kosztu trików i bez akcji (poza Detonatorem); przy włączonych Szybkich sztuczkach dopłata płatna (N)
- Atak okazyjny w turze wroga: +1 trik (raz na rundę), ale NIE blokuje odzysku Tempa
- Ostatni trik: liczy koniec poprzedniej własnej tury (0 trików)
- Znikający łucznik: raz na walkę, niewidzialność 1 turę, teleport 3m od atakującego
- Strażnik mroku: jedna ranga, przechwycenie koszt 2->4, kasuje Tempo; przełącznik, wyłącza się po walce; chroni tylko sojuszników
- Mignięcie: bez blokady po użyciu; 1. użycie = akcja dodatkowa, kolejne = 2 triki (w cieniu 1); bez kosztu ruchu
- Ciemność: zniżka tylko przez Replace (ujemny Add nie działa); tylko skille za 2 triki (Aimed I-III, Teleporting, Piercing II/III)
- Rzut k20 debuffów: Lacerating od 7 z ułatwieniem; Salwa od 10 bez ułatwienia; Przebicie od 10 bez ułatwienia; przeniesienie na odbicie Serii od 10 bez ułatwienia
- Wynik rzutu k20 widoczny jako napis nad celem (nazwa efektu, bez liczby); porażka = "Odparte"
- Kubek debuffów: skok poziomu przy 5 turach (z Bis +2); poziomy I-V, tik 1k4..5k4
- Publiczność: raz na rundę; zabójstwo Detonatorem też się liczy (+3 +1)
- Save'ów z AT brak; bez wpisów DEPRECATED; at_sync tylko suchy przebieg
- Stary pak nigdy razem z nowym

================================================================================
13. OTWARTE PYTANIA / RYZYKA (z 03_BACKLOG.md)
================================================================================
- R92: Prestiż — cios przez zapas 3s po teleporcie w grze ręcznej autora (postać odsuwa się, atak okazyjny); wariant (a) wdrożony, wymaga VERIFY w grze
- R93: L2.VOLLEY3.SHOTS/DOTS FAIL w pełnym przebiegu (niestabilność terenu)
- R94: L2.ACE.* pudło (wymuszone AC(100) nie działa); As przy zabójstwie niezbadany
- R95: Atak okazyjny w turze wroga: +1 trik z Tempa (aktualnie tak) — pytanie do autora
- R96/R97: AT_Probe_Strike_* + C.DETO_PROBE do usunięcia po próbie w grze
- R73/R79: Pakiet BV2 i P0 niezacommitowane
- R74: Detonator zasięg 12m w danych, ale bez buildu (gra testuje build 10)
- R75: Piercing pełna zmiana ID (stary save: at_sync pokaże nadmiar starych ID)
- R76: Panel awansu v2 — VERIFY: ukryta pasywka z UnlockSpell nie rysuje ikon w panelu
- R77: Zmiana nazw folderów przez autora (Windows blokuje, dopóki sesje mają folder otwarty)
- R78: P0 — klasa 1-20 napisana, bez testu w grze
- R80: at_probe dopisany do białej listy mostu (wejdzie w następnym buildzie)
- R78-R91: różne otwarte (patrz 03_BACKLOG.md)

================================================================================
14. PUŁAPKI SILNIKA (z CLAUDE.md / AGENTS.md)
================================================================================
- Ten sam spell w dwóch UnlockSpellVariant jednego pola = crash przy ładowaniu (reguła check_mod G7)
- Ujemny ModifyUseCosts(Add,…) nie działa (zniżka przez Replace)
- Przerwania nie pytają niewidzialnej postaci bez InterruptWhileInvisible
- Statusy pomocnicze z DisableCombatlog (znaczniki też DisableOverhead;DisablePortraitIndicator;IgnoreResting)
- Ext.Require tylko przy ładowaniu pliku (wewnątrz funkcji = błąd)
- Osi.RemoveSpell na spellu z AddSpells nie trzyma
- Gra nie łączy dwóch aktywnych wariantów kosztu na jednym spellu (warstwy wykluczają się warunkami IF)
- Osi.UseSpell omija koszt, akcję i cooldown (w walce); prawdziwe koszty loguje !at_watch
- MinimumRollResult z typem rzutu ataku może crashować grę przy wczytywaniu save'a (nieużywane, niepotwierdzone)

================================================================================
KONIEC NOTATEK
================================================================================