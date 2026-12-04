-- OWNS: UmbralStep
-- Migniecie (Umbral Step): licznik uzyc w turze (pakiet 3, build 3; od 2026-12-04 jeden spell bez rang, PRZEBUDOWA_BEZ_RANG.md zad. 4).
-- Dane: AT_UmbralStep (koszt 1. uzycia = akcja dodatkowa, zasieg, blokada tylko AT_AIMED_ROOTED) i status AT_STEP_USED_1
-- (wariant kosztu: kazde nastepne uzycie w turze 2 Tricki bez akcji dodatkowej, w cieniu 1 przez AT_STEP_SHADOW_1; bez limitu).
-- Tu: po rzucie (licznik tury, SkillDone) nakladamy AT_STEP_USED_1, jesli go nie ma; poczatek i koniec tury, koniec walki
-- oraz wczytanie save'a poza walka (audyt C5) zdejmuja.
-- Liczba uzyc w turze tylko w pamieci (dziennik i !at_step); stan kosztu = status na postaci (przezywa zapis i wczytanie), bez ModVars.
-- Poza walka licznik nie dziala (brak tur): Migniecie kosztuje wtedy zawsze akcje dodatkowa.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}
M.SPELLS = {AT_UmbralStep = true}
M.USED = {"AT_STEP_USED_1"}
-- Koszt 2. i kolejnych uzyc w turze (2 Tricki, w cieniu 1) jest tylko w danych (AT_STEP_USED_1 / AT_STEP_SHADOW_1); model kosztu
-- dla testow: Tests/CaseUtil.lua K.StepNextCost (audyt E).

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- have = zbior statusow AT_STEP_USED_* na postaci -> 1, gdy Migniecie bylo juz uzyte w tej turze (prog kosztu aktywny), inaczej 0.
function M.Count(have)
    local n = 0
    for i, s in ipairs(M.USED) do if have[s] then n = i end end
    return n
end

-- Po uzyciu: status progu (jeden prog na wszystkie kolejne uzycia, bez limitu).
function M.After(n)
    return M.USED[math.min((tonumber(n) or 0) + 1, #M.USED)]
end

-- ---------------------------------------------------------------- gra
local stats = {uses = 0, resets = 0, outOfCombat = 0}
local turnUses = {}      -- guid -> uzycia w tej turze (tylko dziennik i !at_step; koszt trzyma status)
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function have(char)
    local h = {}
    for _, s in ipairs(M.USED) do if U.HasStatus(char, s) then h[s] = true end end
    return h
end

function M.Reset(char, why)
    turnUses[U.Guid(char)] = nil
    local h = have(char)
    if next(h) == nil then return end
    for s in pairs(h) do U.Osi("RemoveStatus", char, s) end
    stats.resets = stats.resets + 1
    TC.Journal("step_reset", U.Guid(char), {why = why})
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172; -1 = bez limitu (zdejmuje Lua).
function M.OnUsed(char, spell)
    if not U.InCombat(char) then
        stats.outOfCombat = stats.outOfCombat + 1
        return nil
    end
    local g = U.Guid(char)
    local n = M.Count(have(char))
    local k = math.max((turnUses[g] or 0), n) + 1
    turnUses[g] = k
    local s = M.After(n)
    if n == 0 then U.Osi("ApplyStatus", char, s, -1.0, 1, char) end
    stats.uses = stats.uses + 1
    TC.Journal("step_used", g, {spell = spell, n = k, status = s})
    Log.Info(("step: %s, uzycie %d w turze -> %s (nastepne za triki wg danych)"):format(tostring(spell), k, s))
    return s
end

TC.Subscribe("SkillDone", function(char, spell)
    if M.SPELLS[tostring(spell)] then M.OnUsed(char, tostring(spell)) end
end)
TC.Subscribe("TurnStart", function(char) M.Reset(char, "poczatek tury") end)
TC.Subscribe("TurnEnd", function(char) M.Reset(char, "koniec tury") end)
Events.On("LeftCombat", function(char)
    if TC.IsAT(char) then M.Reset(char, "koniec walki") end
end)

-- Audyt C5: status doplaty zdejmuje tylko Lua; gdy LeftCombat nie przyszlo (walka skonczona przy wczytaniu, dialogiem,
-- teleportem), wczytanie save'a poza walka zdejmuje go (wzorzec Mechanics/Sentinel.lua, LevelGameplayStarted + 2,5 s).
function M.ResetOutOfCombat()
    local n = 0
    for _, p in ipairs(U.PartyMembers()) do
        if TC.IsAT(p) and not U.InCombat(p) and next(have(p)) ~= nil then
            M.Reset(p, "wczytanie poza walka")
            n = n + 1
        end
    end
    return n
end
Events.On("LevelGameplayStarted", function()
    Events.After(2500, function() M.ResetOutOfCombat() end)
end)

-- ---------------------------------------------------------------- konsola: !at_step [reset]
Events.Command("at_step", function(arg)
    local char = U.Host()
    if char == nil then return Log.Warn("step: brak postaci gospodarza") end
    if arg == "reset" then M.Reset(char, "komenda") end
    local ranks = {}
    for name in pairs(M.SPELLS) do if U.HasSpell(char, name) then ranks[#ranks + 1] = name end end
    table.sort(ranks)
    local amount, max = U.GetResource(char)
    Log.Info("step: postac", U.Guid(char), "spelle", table.concat(ranks, ","), "uzycia w turze", turnUses[U.Guid(char)] or 0, "prog kosztu", M.Count(have(char)),
        "unieruchomienie", U.HasStatus(char, "AT_AIMED_ROOTED"), "walka", U.InCombat(char), "Tricki", tostring(amount) .. "/" .. tostring(max))
    Log.Info("step: liczniki", M.Stats())
end)

return M
