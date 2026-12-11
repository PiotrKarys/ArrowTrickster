-- OWNS: GrandFinale
-- Wielki final (poz. 20, capstone; koncept v6 pkt 6; pakiet 5 build 10, D9, D12).
-- Dane: spell AT_GrandFinale (akcja bonusowa, raz na walke) naklada na siebie AT_GRAND_FINALE.
-- Lua (tu): StatusApplied AT_GRAND_FINALE -> licznik tury: pole finale = true. Skutki w innych plikach:
--   Mechanics/TurnCounter.lua  QuickCost: od aktywacji (pole finaleAt) 3 uzycia Szybkich sztuczek z doplata 0 (prog AT_QUICK_COST_0),
--                              potem 1, 4, 8, dalej 8 (decyzja autora A2, 2026-12-02);
--                              OnUse: powtorka skilla nie zeruje Show i go nie podnosi,
--   Mechanics/QuickTricks.lua  prog 0 (status AT_QUICK_COST_0 / AT_QUICK_SHADOW_0 w danych).
--                              Wariant B (autor 2026-12-11): prog 0 bez warunku akcji w danych = darmowe uzycia takze przy wolnej akcji
--                              (nie zuzywaja akcji ani dodatkowych Trikow); 4. uzycie przy wolnej akcji = zwykla akcja (prog 1, bez liczenia).
--                              VERIFY (gra): IF(HasActionResource) w progach 1/2/4/8 odswiezany przy nalozeniu (T1.1), AT_IN_SHADOW ustepuje progowi 0.
-- Koniec tury: licznik czysci pole (ResetTurnFields), tu zdjecie statusu. Detonator poza Szybkimi sztuczkami (bez zmian).
-- Bis (decyzja autora 2026-12-10): po ostatnim darmowym uzyciu Szybkich sztuczek z finalu (FINALE_FREE_USES) darmowy Prestiz
--   (Detonator.Encore: bez kosztu, bez cooldownu) tylko w cel GOTOWY do detonacji (Detonator.ReadyOn: 3 z 5 rodzin, jak AT_DETONABLE;
--   decyzja autora 2026-12-11, wariant A) w zasiegu Prestizu; wiecej efektow wygrywa, remis: blizszy. Brak takiego celu = brak bisu (log). Raz na finale. VERIFY (gra): licznik uzyc rosnie przed CastedSpell skilla (znacznik AT_QUICK_EV).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local Split = Ext.Require("Mechanics/Splitting.lua")

local M = {}
M.SPELL = "AT_GrandFinale"
M.STATUS = "AT_GRAND_FINALE"

M.ENCORE_RANGE = R.balance.DETONATOR_RANGE   -- balans.json (zasieg Prestizu)
M.ENCORE_DELAY_MS = 1500   -- TECH: po CastedSpell ostatniego darmowego uzycia czekamy na trafienia i debuffy skilla

local stats = {started = 0, ended = 0, outOfTurn = 0, encores = 0, encoreNoTarget = 0}
local encored = {}   -- g -> true: bis w tym finale juz byl (czyszczone na koniec tury)

-- Czy po tym skillu nalezy sie bis: finale aktywny, darmowe uzycia wyczerpane, bis jeszcze nie byl (czysta).
function M.EncoreDue(st, done)
    if done or st == nil or st.finale ~= true then return false end
    return (tonumber(st.quick) or 0) - (tonumber(st.finaleAt) or 0) >= TC.FINALE_FREE
end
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

local function encore(char)
    local list = Split.NearbyEnemies(char, char, M.ENCORE_RANGE) or {}
    local cands = {}
    for _, e in ipairs(list) do
        if e.enemy and not e.dead then cands[#cands + 1] = {g = e.g, n = Deto.CountOn(e.g), ready = Deto.ReadyOn(e.g), d = U.Distance(char, e.g)} end
    end
    local best = Deto.PickEncore(cands)
    if best == nil then
        stats.encoreNoTarget = stats.encoreNoTarget + 1
        return Log.Info("wielki final: bis - brak wroga gotowego do detonacji (3 z 5 rodzin) w zasiegu, Prestiz nie odpala")
    end
    stats.encores = stats.encores + 1
    Log.Info("wielki final: bis - darmowy Prestiz w", best.g, "efekty", best.n)
    Deto.Encore(char, best.g)
end

TC.Subscribe("SkillDone", function(char, spell, st)
    local g = U.Guid(char)
    if not M.EncoreDue(st, encored[g]) then return end
    encored[g] = true
    if not Events.After(M.ENCORE_DELAY_MS, function() encore(char) end) then encore(char) end
end)

local function drop(char)
    if U.HasStatus(char, M.STATUS) then
        U.Osi("RemoveStatus", char, M.STATUS)
        stats.ended = stats.ended + 1
    end
end
TC.Subscribe("TurnEnd", function(char) encored[U.Guid(char)] = nil drop(char) end)
Events.On("LeftCombat", function(char) if TC.IsAT(char) then encored[U.Guid(char)] = nil drop(char) end end)

-- ---------------------------------------------------------------- konsola: !at_finale
Events.Command("at_finale", function()
    local host = U.Host()
    if host == nil or not TC.IsAT(host) then return Log.Warn("wielki final: gospodarz nie jest AT") end
    local st = TC.Get(host)
    Log.Info("wielki final: status", U.HasStatus(host, M.STATUS), "pole finale", tostring(st and st.finale), "uzyc Szybkich",
        tostring(st and st.quick), "liczniki", M.Stats())
end)

return M
