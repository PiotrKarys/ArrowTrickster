-- OWNS: PiercingDebuff
-- Przebijajacy strzal: losowy lekki debuff przy nieudanym rzucie celu na Sile (poprawka F3, decyzja autora 2026-11-30:
-- bez wyboru wariantow, losowo 1 z lekkich debuffow). Koncept v6 pkt 4: Piercing bez rzutu k20 (tylko rzut celu na Sile).
-- Dane (Spell_Zone.txt AT_Piercing_I/III): SpellSuccess naklada znacznik AT_PIERCE_REQ (czas 0, zrodlo = strzelec).
-- Tu: losujemy rodzine z rejestru (R.debuffFamilies: Krwawienie, Zatrucie, Rozzarzenie, Zguba) i ladujemy kubek bez rzutu k20
-- (DebuffRoll.RollAndApply noRoll: brak debuffu = poziom I na 1 ture, jest = +1 tura, przy 4 poziom wyzej; Bis +2).
-- Przebudowa bez rang 2026-12-04 (zad. 2): dawne "2 tury, ma I -> II" zastapil kubek.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.REQ = "AT_PIERCE_REQ"
M.FAMS = R.debuffFamilies or {}

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- r w [0, 1) -> rodzina (losowanie rowne). Wynik: id rodziny, rodzina.
function M.Pick(r)
    local n = #M.FAMS
    if n == 0 then return nil end
    local f = M.FAMS[math.min(n, math.floor((tonumber(r) or 0) * n) + 1)]
    return f.id, f
end

-- ---------------------------------------------------------------- gra
local stats = {applied = 0}
local last
function M.Stats() return {applied = stats.applied, last = last} end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357.
-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172.
Events.On("StatusApplied", function(obj, status, causee)
    if tostring(status) ~= M.REQ or causee == nil or not TC.IsAT(causee) then return end
    local id = M.Pick(Ext.Math.Random(0, 999999) / 1000000)
    if id == nil then return end
    local d = DR.RollAndApply(causee, obj, {id}, {why = "piercing", noRoll = true, show = false})
    local st = d and d.apply and d.apply[1]
    stats.applied = stats.applied + 1
    last = {target = U.Guid(obj), family = id, status = st}
    Log.Info("piercing: losowy debuff", id, tostring(st), "->", U.Guid(obj))
end)

return M
