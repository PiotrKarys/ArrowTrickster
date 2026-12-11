-- Arrow Trickster (BG3SE, serwer). Tylko Ext.Require: Core -> Mechanics -> Tests.
-- Klasa 1-20 (budowa od zera, 2026-12-02; docs/projekt_progresji.md v6). Kolejnosc mechanik = kolejnosc listenerow.
Ext.Require("Core/Constants.lua")
Ext.Require("Core/Log.lua")
Ext.Require("Core/BuildInfo.lua")
Ext.Require("Core/Registry.lua")
Ext.Require("Core/ProgressionData.lua")
Ext.Require("Core/Util.lua")
Ext.Require("Core/Events.lua")

Ext.Require("Mechanics/QoL_ProgressionSync.lua") -- !at_sync suchy przebieg (OWNS: QoL_ProgressionSync, D7)
Ext.Require("Mechanics/Tempo.lua")               -- Tempo + zwykly atak +1 Trick (OWNS: Tempo)
Ext.Require("Mechanics/DebuffRoll.lua")          -- rzut k20 lekkich debuffow, "moj debuff" (OWNS: DebuffRoll)
Ext.Require("Mechanics/ShockFallback.lua")      -- Porazenie: zapasowy rzut w Lua, domyslnie wylaczony (OWNS: ShockFallback)
Ext.Require("Mechanics/Shock.lua")               -- Porazenie: rzut obronny, upuszczenie broni (OWNS: ShockDisarm)
Ext.Require("Mechanics/TurnCounter.lua")         -- licznik tury (OWNS: TurnCounter)
Ext.Require("Mechanics/Power.lua")               -- Moc (OWNS: Moc, D8)
Ext.Require("Mechanics/Ace.lua")                 -- As w rekawie: zwrot (OWNS: AceRefund)
Ext.Require("Mechanics/AimedReset.lua")          -- Gwozdz programu: zabojstwo zdejmuje cooldown (OWNS: AimedKillReset)
Ext.Require("Mechanics/Splitting.lua")           -- Rozszczepiony strzal (OWNS: SplitCarry, SplitSurcharge, SplitHopDamage)
Ext.Require("Mechanics/Shield.lua")              -- Tarcza ze sztuczek + Kurtyna (OWNS: Shield)
Ext.Require("Mechanics/QuickTricks.lua")         -- Szybkie sztuczki 1/2/4/8 (OWNS: QuickTricks)
Ext.Require("Mechanics/Showman.lua")             -- Showman, Wielki pokaz (OWNS: Showman)
Ext.Require("Mechanics/Ladder.lua")              -- drabinka zwrotow (OWNS: Ladder)
Ext.Require("Mechanics/UmbralStep.lua")          -- licznik Kroku w mroku (OWNS: UmbralStep)
Ext.Require("Mechanics/Bow.lua")                 -- Uklon (OWNS: Bow)
Ext.Require("Mechanics/Audience.lua")            -- Publicznosc (OWNS: Audience)
Ext.Require("Mechanics/Sentinel.lua")            -- Straznik mroku (OWNS: Sentinel)
Ext.Require("Mechanics/Vanish.lua")              -- Znikajacy lucznik: teleport (OWNS: Vanish)
Ext.Require("Mechanics/Teleporting.lua")         -- Teleportujacy strzal: ladowanie, przelacznik sposobow, diagnostyka (OWNS: Teleporting)
Ext.Require("Mechanics/Detonator.lua")           -- Detonator (OWNS: Detonator)
Ext.Require("Mechanics/Piercing.lua")            -- Przebijajacy strzal: losowy debuff (OWNS: PiercingDebuff)
Ext.Require("Mechanics/Maimed.lua")             -- Okaleczenie: kubek bez k20 po AT_MAIM_REQ (OWNS: Maimed)
Ext.Require("Mechanics/Volley.lua")              -- Deszcz sztuczek: 2-3 strzaly, k20 na DoT pary (OWNS: Volley)
Ext.Require("Mechanics/LongShow.lua")            -- Bis (OWNS: LongShow)
Ext.Require("Mechanics/LastTrick.lua")           -- Ostatni trik (OWNS: LastTrick)
Ext.Require("Mechanics/GrandFinale.lua")         -- Wielki final (OWNS: GrandFinale)
Ext.Require("Mechanics/TurnSummary.lua")         -- podsumowanie tury w dzienniku walki (OWNS: TurnSummary; build testowy)
Ext.Require("Mechanics/ShadowArcher.lua")        -- Cienisty lucznik: diagnostyka !at_shadow (cien liczy pasywka w danych)
-- Audyt D5: narzedzia deweloperskie (most plikowy, testy, diagnostyka) tylko poza wydaniem; build.ps1 -Release usuwa
-- je z paka (Tests/, Mechanics/Bridge.lua), a BuildInfo.release = true w paku pomija ich ladowanie.
local BuildInfo = Ext.Require("Core/BuildInfo.lua")
if BuildInfo.release ~= true then
    Ext.Require("Mechanics/Bridge.lua")              -- most plikowy (OWNS: Bridge), po mechanikach

    Ext.Require("Tests/TestRunner.lua")
    Ext.Require("Tests/Cases/Core.lua")
    Ext.Require("Tests/Cases/Bridge.lua")
    Ext.Require("Tests/Cases/Class.lua")
    Ext.Require("Tests/Cases/Mechanics.lua")
    Ext.Require("Tests/Cases/TempoCases.lua")
    Ext.Require("Tests/Cases/TurnCounterCases.lua")
    Ext.Require("Tests/Cases/ShieldCases.lua")
    Ext.Require("Tests/Cases/SplittingCases.lua")
    Ext.Require("Tests/Cases/DebuffRollCases.lua")
    Ext.Require("Tests/Cases/VolleyCases.lua")      -- Salwa: 3 pary DoT-ow, 2-3 strzaly, k20 od 10 (zad. 3)
    Ext.Require("Tests/Cases/QuickShowLadderCases.lua")
    Ext.Require("Tests/Cases/AimedCases.lua")      -- Gwozdz programu: zabojstwo zdejmuje cooldown (2026-12-10)
    Ext.Require("Tests/Cases/P3P4P5Cases.lua")
    Ext.Require("Tests/Cases/BalansCases.lua")
    Ext.Require("Tests/Cases/Live.lua")         -- live: kluczowe mechaniki v1.0 na manekinach (Moc, As, Salwa, Szybkie 1/2/4, Detonator...)
    Ext.Require("Tests/Cases/Combo.lua")        -- combo: As + Wymierzony, Szybkie sztuczki x skill, Uklon + Szybkie
    Ext.Require("Tests/Cases/SweepCases.lua")   -- combo: przeglad wszystkich skilli postaci (CastedSpell, czas, koszt, akcja, obrazenia)
    Ext.Require("Tests/Cases/LiveMore.lua")     -- live/combo: Publicznosc, Bis, Showman, drabinka, Wielki final...
    Ext.Require("Tests/CombatLog.lua")      -- !at_clog: dziennik walki (obrazenia, HP, statusy, Tricki) do AT_ScriptLog
    Ext.Require("Tests/Watch.lua")          -- !at_watch: dziennik prawdziwych rzutow (koszt, akcja, cooldown)
    Ext.Require("Tests/Diag.lua")           -- !at_diag (clog + watch + migawki, auto po wczytaniu), !at_snap
    Ext.Require("Tests/Cases/WatchCases.lua")   -- state: wyrocznia kosztu !at_watch wg warstw z danych
    Ext.Require("Tests/Cases/ExtraCases.lua")   -- state/static: brzegi funkcji czystych, spojnosc danych z rejestrem
    Ext.Require("Tests/Cases/TurnSummaryCases.lua") -- state/static: podsumowanie tury (2026-12-10)
    Ext.Require("Tests/Cases/TeleportingCases.lua") -- state/static: Teleportujacy strzal (pakiet C, 2026-12-11)
    Ext.Require("Tests/Obs.lua")            -- !at_obs: zrzut stanu postaci i moda do AT_Obs.json (tylko odczyt, 2026-12-11)
    Ext.Require("Tests/Cases/LiveEngine.lua")   -- live/combo L6: surowe pomiary silnika (ruch/H1, Uklon 0 Trikow, bis, Porazenie...)
    Ext.Require("Tests/Cases/LiveL7.lua")      -- L7: Wyparowanie W2, kara skilli, Brawura, Teleport poz. 9, SG_Condition (2026-12-11)
    Ext.Require("Tests/Cases/ObsCases.lua")     -- state: !at_obs zbiera zrzut bez bledu
    Ext.Require("Tests/Spawn.lua")
    Ext.Require("Tests/Force.lua")          -- !at_force: wymuszone pudlo (As w rekawie) i proba ataku okazyjnego (2026-12-11)
    Ext.Require("Tests/Probe.lua")          -- !at_probe: proby techniczne (P0; R5 usunieta)
end
