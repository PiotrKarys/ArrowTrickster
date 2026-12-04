-- OWNS: Moc
-- Moc (Atut sztukmistrza, poz. 1). Decyzja autora D8: warunek "cel ma moj debuff" i Moc licza sie w Lua, nie w danych.
-- Mapa poziomow AT_Moc: 1k4 / 2k4 / 3k4 (poz. 1-4 / 5-8 / 9-20), polowa AT_MocHalf: 1k4.
-- Dane: SpellSuccess (i SpellFail Przebijajacego) skilli ma jako PIERWSZY funktor zdarzenie na celu (czas 0, zrodlo = strzelec):
--   AT_MOC_EV (pelna Moc; zdarzenie polowy usuniete z rangami 2026-12-04, audyt E). Odbicia Rozszczepionego: polowa przez M.Apply z Splitting.lua,
--   Detonator: pelna przez M.Apply z Detonator.lua.
-- Tu: StatusApplied(cel, AT_MOC_EV, strzelec) -> strzelec ma pasywke AT_Moc i cel ma MOJ debuff (DebuffRoll.HasAnyMine) -> status
--   obrazen AT_MOC_DMG / AT_MOC_HALF_DMG (OnApplyFunctors DealDamage(LevelMapValue(...),Force,Magical)), zrodlo = strzelec.
--   Wzorzec: stara klasa AT_SPLIT_MOC_HALF / AT_DETO_MOC (status z OnApplyFunctors nakladany z Lua, sprawdzony w grze).
-- "Stan sprzed strzalu": debuff z tego samego strzalu naklada Mechanics/DebuffRoll.lua dopiero po zadaniu AT_DREQ_* (pozniejszy funktor
--   SpellSuccess) i z odstepem napisow (DebuffRoll.STAGGER_MS), wiec ten strzal nie daje sobie Mocy.
-- Audyt C1 (decyzja autora 2026-12-04, zabezpieczenie w kodzie): Przebicie naklada AT_PRONE w tym samym SpellSuccess co AT_MOC_EV.
--   Jesli gra odpala StatusApplied po wszystkich funktorach, przewrocenie byloby juz na celu przy decyzji o Mocy. Dlatego status z
--   M.FRESH liczy sie do Mocy dopiero, gdy jego StatusApplied przyszlo co najmniej M.FRESH_MS wczesniej (brak zapisu = swiezy).
--   Koszt: AT_PRONE sprzed wczytania save'a nie daje Mocy (1 tura, rzadkie).
-- VERIFY (test w grze): kolejnosc StatusApplied AT_MOC_EV przed AT_DREQ_*; Moc jako osobny wpis w dzienniku (plan pkt 5 ryzyko 4:
--   nie liczy sie do krytyka trafienia); LevelMapValue w statusie nakladanym z Lua bierze poziom zrodla (PreferredClassUUID).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.PASSIVE = "AT_Moc"
M.EV = {AT_MOC_EV = "full"}
M.DMG = {full = "AT_MOC_DMG", half = "AT_MOC_HALF_DMG"}
M.STATUS_SEC = 0.0   -- status obrazen: tylko OnApplyFunctors (jak AT_SPLIT_DMG starej klasy)
M.FRESH = {AT_PRONE = true}   -- moje debuffy nakladane z danych w tym samym SpellSuccess co AT_MOC_EV (audyt C1)
M.FRESH_MS = 500

-- Czyste (testy state): ktore statusy z M.FRESH pominac. seen = {status -> czas StatusApplied albo nil}, nowMs = teraz.
function M.FreshExcept(seen, nowMs)
    local out = nil
    for st in pairs(M.FRESH) do
        local t = seen and seen[st]
        if t == nil or (nowMs - t) < M.FRESH_MS then
            out = out or {}
            out[st] = true
        end
    end
    return out
end

-- ---------------------------------------------------------------- czysta logika (testy state)
-- passive = strzelec ma Atut sztukmistrza, mine = cel ma moj debuff (stan sprzed strzalu). Wynik: status obrazen albo nil.
function M.Decide(kind, passive, mine)
    if not M.DMG[kind] then return nil, "nieznany rodzaj" end
    if passive ~= true then return nil, "brak pasywki" end
    if mine ~= true then return nil, "cel bez mojego debuffa" end
    return M.DMG[kind], "ok"
end

-- ---------------------------------------------------------------- gra
local stats = {events = 0, full = 0, half = 0, noPassive = 0, clean = 0, notAT = 0, freshSkipped = 0}
local last = nil
local seenAt = {}   -- guid celu -> {status z M.FRESH -> czas StatusApplied} (audyt C1)

local function now() return Ext.Utils.MonotonicTime() end
function M.ClearMemory() seenAt = {} end
function M.NoteApplied(target, status, t)   -- publiczne dla testow state
    local g = U.Guid(target)
    if g == nil then return end
    seenAt[g] = seenAt[g] or {}
    seenAt[g][status] = t or now()
end
function M.NoteRemoved(target, status)
    local g = U.Guid(target)
    if g and seenAt[g] then seenAt[g][status] = nil end
end

function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

function M.Last() return last end

-- Publiczne (Splitting, Detonator): Moc `kind` ("full" | "half") od strzelca na cel. Zwraca nalozony status albo nil, powod.
-- Osi.ApplyStatus(obj, status, durationSec, force, source): wzorzec starej klasy (Mechanics/Splitting.lua hopDamage).
function M.Apply(caster, target, kind, why)
    local except = M.FreshExcept(seenAt[U.Guid(target)], now())
    local mine, st = DR.HasAnyMine(target, caster, except)
    if not mine and except and DR.HasAnyMine(target, caster) then stats.freshSkipped = stats.freshSkipped + 1 end
    local dmg, reason = M.Decide(kind, U.HasPassive(caster, M.PASSIVE), mine)
    if dmg == nil then
        if reason == "brak pasywki" then stats.noPassive = stats.noPassive + 1 else stats.clean = stats.clean + 1 end
        last = {why = why, kind = kind, target = U.Guid(target), applied = false, reason = reason}
        return nil, reason
    end
    U.Osi("ApplyStatus", target, dmg, M.STATUS_SEC, 1, caster)
    stats[kind] = (stats[kind] or 0) + 1
    last = {why = why, kind = kind, target = U.Guid(target), applied = true, status = dmg, because = st}
    Log.Info(("moc[%s]: %s -> %s (%s, cel ma %s)"):format(tostring(why), tostring(U.Guid(caster)), tostring(U.Guid(target)), dmg, tostring(st)))
    return dmg, "ok"
end

-- StatusApplied (object, status, causee, storyActionID): Gustav Act1_CHA_Chapel.txt:2357 (Core/Events.lua). causee = strzelec
-- (status z SpellSuccess na cel; stara klasa: AT_DREQ_* i AT_ACE_MARK z causee = postac AT, AT_WatchLog 23:01). VERIFY F13: czas 0.
Events.OnStatus("StatusApplied", M.EV, function(obj, status, causee)
    local kind = M.EV[tostring(status)]
    if kind == nil or causee == nil then return end
    stats.events = stats.events + 1
    if not TC.IsAT(causee) then
        stats.notAT = stats.notAT + 1
        return
    end
    M.Apply(causee, obj, kind, tostring(status))
end)

-- Audyt C1: czas nalozenia statusow z M.FRESH (przewrocenie Przebicia) na celu.
Events.OnStatus("StatusApplied", M.FRESH, function(obj, status) M.NoteApplied(obj, tostring(status)) end)
Events.OnStatus("StatusRemoved", M.FRESH, function(obj, status) M.NoteRemoved(obj, tostring(status)) end)
Events.On("CombatEnded", function() M.ClearMemory() end)
Events.On("LevelGameplayStarted", function() M.ClearMemory() end)

-- !at_moc  liczniki i ostatnia decyzja (diagnostyka)
Events.Command("at_moc", function()
    local host = U.Host()
    Log.Info("moc: pasywka", host and U.HasPassive(host, M.PASSIVE), "liczniki", M.Stats())
    Log.Info("moc: ostatnio", last or "brak")
    Log.Info("moc: zrodlo statusu (StatusSource)", U.StatusSourceStats())
end)

return M
