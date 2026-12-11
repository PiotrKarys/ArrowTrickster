-- OWNS: Maimed
-- Okaleczenie (AT_MAIMED): ruch spada DO MAIMED_SLOW_PERCENT% normalnego, jeden poziom, czas z kubka (pakiet 2, decyzje autora 2026-12-11).
-- Dane (tools/stats_src): SpellSuccess Gwozdzia programu (I-III) i galezi porazki rzutu Przebicia naklada znacznik AT_MAIM_REQ
-- (czas 0, zrodlo = strzelec; Przebicie: decyzja autora 2026-12-11 (D8)). Tu: StatusApplied(cel, AT_MAIM_REQ) -> DebuffRoll.RollAndApply bez k20
-- (decyzja autora 2026-12-11 (D3): zawsze, gdy trafienie przeszlo) dla rodziny MAIMED. Kubek dla rodziny z 1 poziomem (DebuffRoll.Cup, maxLevel 1):
-- nowe nalozenie = CUP_ADD_TURNS (Bis: CUP_ADD_TURNS_BIS, Mechanics/LongShow.lua przez DebuffRoll.AddFor), ponowne nalozenie dodaje
-- tyle samo, maks. CUP_MAX_TURNS. Okaleczenie nie liczy sie do Prestizu i nie jest przenoszone przez Serie (rejestr: poza_prestizem,
-- brak split_priorytet). Wzorzec: Mechanics/Piercing.lua.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.REQ = "AT_MAIM_REQ"
M.FAMILY = "MAIMED"

local stats = {requests = 0, applied = 0, noCaster = 0}
local last
function M.Stats() return {requests = stats.requests, applied = stats.applied, noCaster = stats.noCaster, last = last} end

-- Obsluga zadania (wydzielona dla testow bez gry). Zwraca decyzje DebuffRoll albo nil.
function M.OnRequest(obj, status, causee)
    if tostring(status) ~= M.REQ then return nil end
    if causee == nil or not TC.IsAT(causee) then
        stats.noCaster = stats.noCaster + 1
        return nil
    end
    stats.requests = stats.requests + 1
    local d = DR.RollAndApply(causee, obj, {M.FAMILY}, {why = "maimed", noRoll = true})
    local item = d and d.items and d.items[1]
    if item and item.applied then stats.applied = stats.applied + 1 end
    last = {target = U.Guid(obj), status = item and item.status, turns = item and item.turns, kind = item and item.kind}
    Log.Info("maimed: okaleczenie", tostring(last.status), "tury", tostring(last.turns), tostring(last.kind), "->", tostring(last.target))
    return d
end

-- StatusApplied (object, status, causee, storyActionID): Core/Events.lua (Gustav Act1_CHA_Chapel.txt:2357).
Events.OnStatus("StatusApplied", M.REQ, function(obj, status, causee) M.OnRequest(obj, status, causee) end)

-- !at_maimed  liczniki i ostatnie nalozenie (diagnostyka; biala lista mostu)
Events.Command("at_maimed", function()
    Log.Info("maimed: liczniki", M.Stats())
end)

return M
