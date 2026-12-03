-- OWNS: LongShow
-- Dlugi pokaz (wybor B, v4; stara klasa poz. 15, D2): Twoje lekkie debuffy trwaja 3 tury, z kazdego zrodla AT
-- (Lacerating, Salwa, Splitting, Piercing), dluzszy czas nie jest skracany.
-- Dwie drogi:
--   (1) debuffy nakladane z Lua (Mechanics/DebuffRoll.lua RollAndApply) od razu na 3 tury (DebuffRoll.LONG_SHOW_PASSIVE),
--   (2) pozostale (dane: ApplyStatus(X,100,2), Echo, przenoszenie): po StatusApplied odczyt tur (Osi.GetStatusTurns, R4 potwierdzone
--       w grze 2026-11-30) i ponowne nalozenie na 3 tury, gdy zostalo mniej. Ponowne nalozenie wywoluje StatusApplied z 3 turami = koniec.
-- Bez stanu trwalego. Liczniki w pamieci (!at_longshow).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.PASSIVE = "AT_LongShow"
M.TURNS = 3
M.SEC_PER_TURN = 6.0
M.DELAY_MS = 50       -- po klatce (jak Detonator.Refresh): stan statusu ustalony, II zdjelo I

-- Lekkie debuffy: rodziny z rejestru (I i II). Ciezki (AT_PRONE) nie jest lekki.
M.LIGHT = {}
for _, f in ipairs(R.debuffFamilies or {}) do
    M.LIGHT[f.I] = true
    if f.II then M.LIGHT[f.II] = true end
end

-- ---------------------------------------------------------------- funkcja czysta (testy state)
-- turns = pozostale tury (nil = nieczytelne, <= 0 = bez czasu / konczy sie). Wynik: nowe tury albo nil (bez zmian).
function M.Plan(turns)
    turns = tonumber(turns)
    if turns == nil or turns <= 0 then return nil end
    if turns < M.TURNS then return M.TURNS end
    return nil
end

-- ---------------------------------------------------------------- gra
local stats = {seen = 0, extended = 0, unread = 0, kept = 0, gone = 0, foreign = 0}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

-- Czy status na celu jest nadal moj (zrodlo = caster). Zrodlo nieczytelne = przyjmij (jak DebuffRoll.hasMine).
local function stillMine(target, caster, status)
    if not U.HasStatus(target, status) then return false end
    local src = U.StatusSource(target, status)
    return src == nil or U.Guid(src) == U.Guid(caster)
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172.
function M.Check(target, caster, status)
    if not stillMine(target, caster, status) then
        stats.gone = stats.gone + 1
        return nil
    end
    local t = DR.StatusTurns(target, status)
    if t == nil then
        stats.unread = stats.unread + 1
        Log.Warn("longshow: nie odczytano tur", status, U.Guid(target))
        return nil
    end
    local new = M.Plan(t)
    if new == nil then
        stats.kept = stats.kept + 1
        return nil
    end
    U.Osi("ApplyStatus", target, status, new * M.SEC_PER_TURN, 1, caster)
    stats.extended = stats.extended + 1
    Log.Info(("longshow: %s na %s %d -> %d tur"):format(status, tostring(U.Guid(target)), t, new))
    return new
end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357 (Core/Events.lua).
Events.On("StatusApplied", function(obj, status, causee)
    status = tostring(status)
    if not M.LIGHT[status] or causee == nil then return end
    if not TC.IsAT(causee) then return end
    if not U.HasPassive(causee, M.PASSIVE) then
        stats.foreign = stats.foreign + 1
        return
    end
    stats.seen = stats.seen + 1
    local function run() M.Check(obj, causee, status) end
    if not Events.After(M.DELAY_MS, run) then run() end
end)

-- ---------------------------------------------------------------- konsola: !at_longshow
Events.Command("at_longshow", function()
    local host = U.Host()
    Log.Info("longshow: pasywka", host and U.HasPassive(host, M.PASSIVE), "tury", M.TURNS, "liczniki", M.Stats())
end)

return M
