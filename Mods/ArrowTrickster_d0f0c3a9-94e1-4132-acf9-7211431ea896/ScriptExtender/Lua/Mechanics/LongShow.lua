-- OWNS: LongShow
-- Bis (wybor B, pasywka AT_LongShow; dawniej "Dlugi pokaz"). Od przebudowy bez rang (2026-12-04, PRZEBUDOWA_BEZ_RANG.md zad. 2,
-- decyzja autora "jedno nalozenie wiecej"): kazde udane nalozenie mojego debuffu laduje kubek o +2 tury zamiast +1
-- (pierwsze nalozenie: 2 tury zamiast 1). Dawne "3 tury zamiast 2" i przedluzanie po StatusApplied usuniete.
-- Kubek liczy Mechanics/DebuffRoll.lua (RollAndApply / CupApply): pyta tu o liczbe tur za nalozenie (M.Add).
-- Akcja Uklon (UnlockSpell w tej pasywce): Mechanics/Bow.lua. Bez stanu. Ten plik nie wymaga DebuffRoll (DebuffRoll wymaga jego).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local R = Ext.Require("Core/Registry.lua")

local M = {}
M.PASSIVE = "AT_LongShow"
M.ADD = R.balance.CUP_ADD_TURNS          -- tury kubka za nalozenie bez Bis (balans.json)
M.ADD_BIS = R.balance.CUP_ADD_TURNS_BIS   -- z Bis (balans.json)

-- ---------------------------------------------------------------- funkcja czysta (testy state)
-- hasBis = strzelec ma pasywke Bis. Wynik: tury kubka za jedno udane nalozenie.
function M.Plan(hasBis)
    return hasBis == true and M.ADD_BIS or M.ADD
end

-- ---------------------------------------------------------------- gra
local stats = {asked = 0, bis = 0}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

-- Tury kubka za nalozenie dla strzelca (DebuffRoll.AddFor). caster nil = bez Bis.
function M.Add(caster)
    stats.asked = stats.asked + 1
    local bis = caster ~= nil and U.HasPassive(caster, M.PASSIVE) == true
    if bis then stats.bis = stats.bis + 1 end
    return M.Plan(bis)
end

-- ---------------------------------------------------------------- konsola: !at_longshow
Events.Command("at_longshow", function()
    local host = U.Host()
    local bis = host and U.HasPassive(host, M.PASSIVE) == true
    Log.Info("bis: pasywka", bis, "tury kubka za nalozenie", M.Plan(bis), "liczniki", M.Stats())
end)

return M
