-- OWNS: PiercingDebuff
-- Przebijajacy strzal: losowy lekki debuff przy nieudanym rzucie celu na Sile (poprawka F3, decyzja autora 2026-11-30:
-- bez wyboru wariantow, losowo 1 z lekkich debuffow). Debuff z rzutem k20 od 10 bez ulatwienia (decyzja autora 2026-12-04, audyt B2).
-- Dane (Spell_Zone.txt AT_Piercing_I/III): SpellSuccess naklada znacznik AT_PIERCE_REQ (czas 0, zrodlo = strzelec).
-- Tu: losujemy rodzine z rejestru (R.debuffFamilies z polem dot: Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie; pula 5 rodzin,
-- bez Zguby i bez Okaleczenia, decyzja autora 9A 2026-12-11), rzut k20 od M.DC (jak strzala
-- Salwy) i przy sukcesie kubek (DebuffRoll.RollAndApply: brak debuffu = poziom I na 1 ture, jest = +1 tura, przy 4 poziom wyzej; Bis +2).
-- Okaleczenie przy porazce rzutu celu daje osobny znacznik AT_MAIM_REQ (dane, Mechanics/Maimed.lua; decyzja autora 2026-12-11 (D8)).
-- Przebudowa bez rang 2026-12-04 (zad. 2): dawne "2 tury, ma I -> II" zastapil kubek.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.REQ = "AT_PIERCE_REQ"
M.FAMS = {}   -- pula losowania: rodziny DoT z rejestru (pole dot), 5 rodzin; Zguba i Okaleczenie poza pula (decyzja autora 9A)
for _, f in ipairs(R.debuffFamilies or {}) do
    if f.dot then M.FAMS[#M.FAMS + 1] = f end
end
M.DC = R.balance.K20_PIERCING_DC   -- balans.json; k20 od 10 (55%), bez ulatwienia (decyzja autora 2026-12-04, audyt B2)

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- r w [0, 1) -> rodzina (losowanie rowne). Wynik: id rodziny, rodzina.
function M.Pick(r)
    local n = #M.FAMS
    if n == 0 then return nil end
    local f = M.FAMS[math.min(n, math.floor((tonumber(r) or 0) * n) + 1)]
    return f.id, f
end

-- ---------------------------------------------------------------- gra
local stats = {requests = 0, applied = 0, fail = 0}
local last
function M.Stats() return {requests = stats.requests, applied = stats.applied, fail = stats.fail, last = last} end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357.
-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172.
Events.OnStatus("StatusApplied", M.REQ, function(obj, status, causee)
    if tostring(status) ~= M.REQ or causee == nil or not TC.IsAT(causee) then return end
    local id = M.Pick(Ext.Math.Random(0, 999999) / 1000000)
    if id == nil then return end
    local d = DR.RollAndApply(causee, obj, {id}, {why = "piercing", dc = M.DC, advantage = false})
    local item = d and d.items and d.items[1]
    local st = item and item.applied and item.status or nil
    local roll = d and d.roll
    stats.requests = stats.requests + 1
    if st then stats.applied = stats.applied + 1 else stats.fail = stats.fail + 1 end
    last = {target = U.Guid(obj), family = id, status = st, roll = roll and roll.kept, ok = roll and roll.ok == true}
    Log.Info("piercing: losowy debuff", id, "k20", tostring(roll and roll.kept), "->", tostring(st), "->", U.Guid(obj))
end)

-- !at_piercing  liczniki i ostatni rzut (diagnostyka, audyt E; biala lista mostu)
Events.Command("at_piercing", function()
    Log.Info("piercing: DC", M.DC, "rodziny", #M.FAMS, "liczniki", {requests = stats.requests, applied = stats.applied, fail = stats.fail})
    Log.Info("piercing: ostatnio", last or "brak")
end)

return M
