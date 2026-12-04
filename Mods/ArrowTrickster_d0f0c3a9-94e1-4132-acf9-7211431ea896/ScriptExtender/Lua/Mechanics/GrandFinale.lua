-- OWNS: GrandFinale
-- Wielki final (poz. 20, capstone; koncept v6 pkt 6; pakiet 5 build 10, D9, D12).
-- Dane: spell AT_GrandFinale (akcja bonusowa, raz na walke) naklada na siebie AT_GRAND_FINALE.
-- Lua (tu): StatusApplied AT_GRAND_FINALE -> licznik tury: pole finale = true. Skutki w innych plikach:
--   Mechanics/TurnCounter.lua  QuickCost: od aktywacji (pole finaleAt) 3 uzycia Szybkich sztuczek z doplata 0 (prog AT_QUICK_COST_0),
--                              potem 1, 4, 8, dalej 8 (decyzja autora A2, 2026-12-02);
--                              OnUse: powtorka skilla nie zeruje Show i go nie podnosi,
--   Mechanics/QuickTricks.lua  prog 0 (status AT_QUICK_COST_0 / AT_QUICK_SHADOW_0 w danych).
-- Koniec tury: licznik czysci pole (ResetTurnFields), tu zdjecie statusu. Detonator poza Szybkimi sztuczkami (bez zmian).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}
M.SPELL = "AT_GrandFinale"
M.STATUS = "AT_GRAND_FINALE"

local stats = {started = 0, ended = 0, outOfTurn = 0}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357 (Core/Events.lua).
Events.OnStatus("StatusApplied", M.STATUS, function(obj, status)
    if tostring(status) ~= M.STATUS or not TC.IsAT(obj) then return end
    local st = TC.Get(obj)
    if st == nil or not st.inTurn then
        stats.outOfTurn = stats.outOfTurn + 1
        Log.Warn("wielki final: poza tura postaci - bez skutku")
        return
    end
    TC.Modify(obj, "Wielki final", function(s)
        s.finale = true
        s.finaleAt = tonumber(s.quick) or 0   -- uzycia przed aktywacja nie zjadaja darmowych
        return s
    end)
    stats.started = stats.started + 1
    Log.Info("wielki final: do konca tury 3 uzycia Szybkich sztuczek bez doplaty (potem 1/4/8), powtorka nie zeruje Show")
end)

local function drop(char)
    if U.HasStatus(char, M.STATUS) then
        U.Osi("RemoveStatus", char, M.STATUS)
        stats.ended = stats.ended + 1
    end
end
TC.Subscribe("TurnEnd", function(char) drop(char) end)
Events.On("LeftCombat", function(char) if TC.IsAT(char) then drop(char) end end)

-- ---------------------------------------------------------------- konsola: !at_finale
Events.Command("at_finale", function()
    local host = U.Host()
    if host == nil or not TC.IsAT(host) then return Log.Warn("wielki final: gospodarz nie jest AT") end
    local st = TC.Get(host)
    Log.Info("wielki final: status", U.HasStatus(host, M.STATUS), "pole finale", tostring(st and st.finale), "uzyc Szybkich",
        tostring(st and st.quick), "liczniki", M.Stats())
end)

return M
