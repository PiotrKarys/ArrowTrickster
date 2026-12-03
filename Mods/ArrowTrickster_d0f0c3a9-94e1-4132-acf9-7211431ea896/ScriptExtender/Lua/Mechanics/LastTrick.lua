-- OWNS: LastTrick
-- Ostatni trik (poz. 17; koncept v6 pkt 6; stara klasa: pakiet 5 build 6, D5 + D11): przy starcie tury z 0 Trickow pierwszy skill w turze
-- ma ulatwienie. Warunek na stanie PRZED wyplata Tempo (po Tempo nigdy nie ma 0): Mechanics/Tempo.lua wola subskrybenta z `before`.
-- Dane: status AT_LAST_TRICK (IF(SpellId(skille z rzutem, lista premii Showmana)):Advantage(AttackRoll); wzorzec Shared Passive.txt:2381).
-- Lua: naklada status na poczatku tury, zdejmuje po pierwszym rzuconym skillu z grupa Showmana (CastedSpell, takze bez rzutu ataku;
-- D11: Krok w mroku i Szybka reka sa neutralne i go nie zjadaja), na koncu tury i po walce.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")

local M = {}
M.PASSIVE = "AT_LastTrick"
M.STATUS = "AT_LAST_TRICK"

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- Czy nalozyc ulatwienie: passive = ma AT_LastTrick, before = Tricki przed wyplata Tempo.
function M.Grant(passive, before)
    return passive == true and tonumber(before) ~= nil and tonumber(before) <= 0
end

-- Czy rzucony spell zjada ulatwienie (klasyfikacja licznika tury).
function M.Consumes(cls)
    return cls ~= nil and cls.kind == "skill" and cls.group ~= nil
end

-- ---------------------------------------------------------------- gra
local stats = {granted = 0, consumed = 0, expired = 0}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function drop(char, why)
    if U.HasStatus(char, M.STATUS) then
        U.Osi("RemoveStatus", char, M.STATUS)
        if why == "skill" then stats.consumed = stats.consumed + 1 else stats.expired = stats.expired + 1 end
        TC.Journal("last_trick_off", U.Guid(char), {why = why})
    end
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172; -1 = bez limitu (zdejmuje Lua).
Tempo.Subscribe(function(char, info)
    if not M.Grant(U.HasPassive(char, M.PASSIVE), info.before) then return end
    U.Osi("ApplyStatus", char, M.STATUS, -1.0, 1, char)
    stats.granted = stats.granted + 1
    TC.Journal("last_trick_on", U.Guid(char), {before = info.before, after = info.after})
    Log.Info("ostatni trik: start tury z 0 Trickow - ulatwienie na pierwszy skill")
end)

-- CastedSpell skilla (licznik tury: SkillDone). Kontener i warianty = grupa skilla.
TC.Subscribe("SkillDone", function(char, spell)
    if M.Consumes(TC.Classify(spell)) then drop(char, "skill") end
end)
TC.Subscribe("TurnEnd", function(char) drop(char, "koniec tury") end)
Events.On("LeftCombat", function(char) if TC.IsAT(char) then drop(char, "koniec walki") end end)

-- ---------------------------------------------------------------- konsola: !at_lasttrick
Events.Command("at_lasttrick", function()
    local host = U.Host()
    if host == nil then return end
    Log.Info("ostatni trik: pasywka", U.HasPassive(host, M.PASSIVE), "status", U.HasStatus(host, M.STATUS), "liczniki", M.Stats())
end)

return M
