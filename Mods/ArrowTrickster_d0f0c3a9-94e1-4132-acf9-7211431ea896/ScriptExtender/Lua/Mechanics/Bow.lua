-- OWNS: Bow
-- Uklon (akcja z pasywki Bis, wybor B; autor 2026-12-03): akcja dodatkowa, raz na walke, nastepny skill w tej turze bez kosztu Trickow
-- i bez akcji (Z1, decyzja autora 2026-12-05).
-- Dane: spell AT_TakeABow (UnlockSpell w pasywce AT_LongShow = Bis) naklada na siebie AT_BOW_FREE (1 tura, TickType EndTurn); status trzyma
--   warianty kosztu 0 i akcji 0 (AT_BOW_FREE bez Szybkich sztuczek; z nimi AT_QUICK_BOW_N: tez 0, Uklon wygrywa - Z1 2026-12-05;
--   Status_BOOST.txt). Koszt i blokada w danych.
-- Tu: zdjecie AT_BOW_FREE po pierwszym skillu (CastedSpell skilla z grupa Showmana: licznik tury SkillDone; sam Uklon jest neutralny),
--   na koncu tury i po walce.
-- Skill = skill z listy TRICKS rejestru (koszt w Trikach); Detonator poza lista i nie zuzywa Uklonu (A4, decyzja autora 2026-12-02:
--   Detonator zawsze 3 Tricki). Doplaty odbic Rozszczepionego dalej platne (Lua).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local C = Ext.Require("Core/Constants.lua")

local M = {}

M.PASSIVE = "AT_LongShow"   -- Bis: daje akcje Uklon (UnlockSpell)
M.STATUS = "AT_BOW_FREE"

local FREE = U.SetOf((R.lists or {}).TRICKS)   -- te same spelle co warianty kosztu 0 w danych (AT_BOW_FREE)
function M.Consumes(cls) return cls ~= nil and cls.kind == "skill" and cls.group ~= nil and FREE[cls.root] == true end

local stats = {used = 0, expired = 0}
function M.Stats() return {used = stats.used, expired = stats.expired} end

local function drop(char, why)
    if not U.HasStatus(char, M.STATUS) then return false end
    U.Osi("RemoveStatus", char, M.STATUS)
    if why == "skill" then stats.used = stats.used + 1 else stats.expired = stats.expired + 1 end
    TC.Journal("bow_off", U.Guid(char), {why = why})
    Log.Info("uklon: zuzyty (" .. tostring(why) .. ")")
    return true
end
M.Drop = drop

TC.Subscribe("SkillDone", function(char, spell)
    if M.Consumes(TC.Classify(spell)) then drop(char, "skill") end
end)
TC.Subscribe("TurnEnd", function(char) drop(char, "koniec tury") end)
Events.On("LeftCombat", function(char) if TC.IsAT(char) then drop(char, "koniec walki") end end)

-- Diagnostyka bledu z testu 2026-12-11 (Uklon przy 0 Trikow blokuje skill): stan pul i statusow warstw kosztu w chwili wolania.
-- Procedura w grze: 0 Trikow, Uklon, potem !at_bow; w tym samym momencie sprawdzic, czy skill jest aktywny na pasku
-- (z akcja i po zuzyciu akcji). Rozstrzyga, czy aktywna jest warstwa darmowa (AT_BOW_FREE albo AT_QUICK_BOW_N), czy platna (AT_QUICK_COST_N).
Events.Command("at_bow", function()
    local h = U.Host()
    Log.Info("uklon: status", h and U.HasStatus(h, M.STATUS), "pasywka", h and U.HasPassive(h, M.PASSIVE), "liczniki", M.Stats())
    if h == nil then return end
    local have = {}
    for _, n in ipairs(QT.ALL) do
        for _, pre in ipairs({"", "AT_QUICK_SHADOW_", "AT_QUICK_BOW_"}) do
            local name = pre == "" and n or (pre .. n:match("(%d+)$"))
            if U.HasStatus(h, name) then have[#have + 1] = name end
        end
    end
    if U.HasStatus(h, "AT_IN_SHADOW") then have[#have + 1] = "AT_IN_SHADOW" end
    table.sort(have)
    Log.Info(("uklon[diag]: Triki %s, akcja %s, warstwy kosztu [%s], prog w danych %s, armed %s"):format(
        tostring(U.GetResource(h)), tostring(U.GetResource(h, C.VANILLA_RESOURCES.ActionPoint)),
        table.concat(have, ","), tostring(QT.CurrentCost(h)), tostring(QT.Armed(h))))
end)

return M
