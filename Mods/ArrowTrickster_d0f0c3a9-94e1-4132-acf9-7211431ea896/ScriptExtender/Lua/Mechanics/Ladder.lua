-- OWNS: Ladder
-- Drabinka zwrotow (poz. 8 wg v4; stara klasa: pakiet 1, build 4; docs/projekt_licznik_tury.md v2 pkt 6).
-- Tylko w Twojej turze i tylko z pasywka AT_Ladder (poz. 8). 4. skill w Show liczy licznik tury niezaleznie od pasywki Showman
-- (decyzja autora 2026-12-10: gracz z Tempem bez Showmana tez ma to zrodlo). Zrodla, kazde raz na ture (stan: Mechanics/TurnCounter.lua):
--   crit   znacznik AT_LADDER_EV_CRIT z haka AT_Ladder_Track (OnAttack, krytyk skilla AT bez skokow Splittinga),
--   kill   KilledBy: wlasciciel ataku albo atakujacy = AT (decyzja autora 3: kazde zabojstwo przypisane AT),
--   show4  4. inny skill ciagu Show: zwrot dopiero po CastedSpell tego skilla (po pobraniu kosztu; P1-A: CastedSpell po OnCast).
-- Szczeble: 1. zwrot = akcja, 2. = akcja dodatkowa, 3. = Trick. Lua naklada status zwrotu (OnApplyFunctors RestoreResource w danych).
-- A2: zwrot akcji, gdy akcja nie jest wydana, przepada (RestoreResource nie dodaje ponad maksimum), bez przeskoku.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}

M.PASSIVE = "AT_Ladder"
M.EV_CRIT = "AT_LADDER_EV_CRIT"
M.RUNG_STATUS = {action = "AT_LADDER_ACTION", bonus = "AT_LADDER_BONUS", trick = "AT_LADDER_TRICK"}
M.STATUS_SEC = 6.0   -- jak DebuffRoll.SHOW_SEC (napis nad glowa i wpis w dzienniku); zwrot w OnApplyFunctors

local stats = {crit = 0, kill = 0, show4 = 0, granted = 0, refused = 0}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172.
function M.Source(char, src, clear4)
    local gate = {passive = U.HasPassive(char, M.PASSIVE)}
    local rung, why = TC.LadderUse(char, src, gate, clear4)
    stats[src] = (stats[src] or 0) + 1
    if rung then
        stats.granted = stats.granted + 1
        U.Osi("ApplyStatus", char, M.RUNG_STATUS[rung], M.STATUS_SEC, 1, char)
        Log.Info(("ladder: %s -> zwrot %s"):format(src, rung))
    else
        stats.refused = stats.refused + 1
        Log.Info(("ladder: %s bez zwrotu (%s)"):format(src, tostring(why)))
    end
    return rung, why
end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357 (Core/Events.lua).
Events.OnStatus("StatusApplied", M.EV_CRIT, function(obj, status)
    if tostring(status) ~= M.EV_CRIT then return end
    if TC.IsAT(obj) then M.Source(obj, "crit") end
end)

-- Zabojstwo (licznik: KilledBy). Gate tury w TurnCounter.Ladder (poza tura: bez zwrotu).
TC.Subscribe("Kill", function(char) M.Source(char, "kill") end)

-- 4. skill ciagu: zwrot po CastedSpell w parze z UsingSpell.
TC.Subscribe("SkillDone", function(char, spell, st, matched)
    if matched and st and st.pending4 then M.Source(char, "show4", true) end
end)

-- ---------------------------------------------------------------- konsola: !at_ladder [crit|kill|show4]
Events.Command("at_ladder", function(src)
    local host = U.Host()
    if host == nil or not TC.IsAT(host) then return Log.Warn("ladder: gospodarz nie jest AT") end
    src = src and tostring(src):lower() or ""
    if TC.LADDER_SOURCES[src] then M.Source(host, src, src == "show4")
    elseif src ~= "" then return Log.Warn("ladder: !at_ladder [crit|kill|show4]") end
    local st = TC.Get(host)
    Log.Info(("ladder: %s pasywka %s, w turze %s, zrodla [%s], szczebel %s, czeka 4. %s"):format(U.Guid(host),
        tostring(U.HasPassive(host, M.PASSIVE)), tostring(st.inTurn == true), tostring(st.ladderSrc or ""),
        tostring(st.ladderStep or 0), tostring(st.pending4 == true)))
    Log.Info("ladder: liczniki", M.Stats())
end)

return M
