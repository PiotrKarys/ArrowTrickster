-- OWNS: PiercingDebuff
-- Przebijajacy strzal: losowy lekki debuff przy nieudanym rzucie celu na Sile (poprawka F3, decyzja autora 2026-11-30:
-- bez wyboru wariantow, losowo 1 z lekkich debuffow). Koncept v6 pkt 4: Piercing bez rzutu k20 (tylko rzut celu na Sile).
-- Dane (Spell_Zone.txt AT_Piercing_I/III): SpellSuccess naklada znacznik AT_PIERCE_REQ (czas 0, zrodlo = strzelec).
-- Tu: losujemy rodzine z rejestru (R.debuffFamilies: Krwawa rana, Toksyna, Rozzarzenie, Niedola, Okulawienie, Odsloniecie);
-- cel ma juz I albo II tej rodziny -> II (Odsloniecie bez II), inaczej I; 2 tury (jak lekkie debuffy, koncept pkt 4).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.REQ = "AT_PIERCE_REQ"
M.TURNS = 2
M.FAMS = R.debuffFamilies or {}

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- r w [0, 1) -> rodzina; has(status) -> bool. Wynik: status do nalozenia.
function M.Pick(r, has)
    local n = #M.FAMS
    if n == 0 then return nil end
    local f = M.FAMS[math.min(n, math.floor((tonumber(r) or 0) * n) + 1)]
    if f.II and (has(f.I) or has(f.II)) then return f.II, f end
    return f.I, f
end

-- ---------------------------------------------------------------- gra
local stats = {applied = 0}
local last
function M.Stats() return {applied = stats.applied, last = last} end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357.
-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172.
Events.On("StatusApplied", function(obj, status, causee)
    if tostring(status) ~= M.REQ or causee == nil or not TC.IsAT(causee) then return end
    local s = M.Pick(Ext.Math.Random(0, 999999) / 1000000, function(x) return U.HasStatus(obj, x) end)
    if s == nil then return end
    U.Osi("ApplyStatus", obj, s, M.TURNS * (DR.SEC_PER_TURN or 6), 1, causee)
    stats.applied = stats.applied + 1
    last = {target = U.Guid(obj), status = s}
    Log.Info("piercing: losowy debuff", s, "->", U.Guid(obj))
end)

return M
