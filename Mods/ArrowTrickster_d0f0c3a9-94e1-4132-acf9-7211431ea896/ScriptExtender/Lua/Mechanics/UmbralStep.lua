-- OWNS: UmbralStep
-- Umbral Step: licznik uzyc w turze (pakiet 3, build 3; koncept v6 pkt 5; docs/projekt_pakiet3.md pkt 2).
-- Dane: AT_UmbralStep / _II / _III (koszt, zasieg, blokady w RequirementConditions), statusy AT_STEP_USED_1/2/3
-- (wspolny StackId; _1 i _2 podmieniaja koszt kolejnego uzycia rang II/III: akcja dodatkowa -> 2 / 3 Tricki).
-- Tu: po rzucie (licznik tury, SkillDone) nakladamy status nastepnego progu; poczatek i koniec tury oraz koniec walki zdejmuja.
-- Stan = status na postaci (przezywa zapis i wczytanie w trakcie tury), bez ModVars.
-- Poza walka licznik nie dziala (brak tur): Umbral Step kosztuje wtedy zawsze akcje dodatkowa.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}
M.SPELLS = {AT_UmbralStep = true, AT_UmbralStep_II = true, AT_UmbralStep_III = true}
M.USED = {"AT_STEP_USED_1", "AT_STEP_USED_2", "AT_STEP_USED_3"}

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- have = zbior statusow AT_STEP_USED_* na postaci -> liczba uzyc w tej turze (najwyzszy prog).
function M.Count(have)
    local n = 0
    for i, s in ipairs(M.USED) do if have[s] then n = i end end
    return n
end

-- Po uzyciu: status do nalozenia (prog min(n+1, 3)).
function M.After(n)
    return M.USED[math.min((tonumber(n) or 0) + 1, #M.USED)]
end

-- ---------------------------------------------------------------- gra
local stats = {uses = 0, resets = 0, outOfCombat = 0}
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
    local n = M.Count(have(char))
    local s = M.After(n)
    U.Osi("ApplyStatus", char, s, -1.0, 1, char)
    stats.uses = stats.uses + 1
    TC.Journal("step_used", U.Guid(char), {spell = spell, n = n + 1, status = s})
    Log.Info(("step: %s, uzycie %d w turze -> %s"):format(tostring(spell), n + 1, s))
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

-- ---------------------------------------------------------------- konsola: !at_step [reset]
Events.Command("at_step", function(arg)
    local char = U.Host()
    if char == nil then return Log.Warn("step: brak postaci gospodarza") end
    if arg == "reset" then M.Reset(char, "komenda") end
    local ranks = {}
    for name in pairs(M.SPELLS) do if U.HasSpell(char, name) then ranks[#ranks + 1] = name end end
    table.sort(ranks)
    local amount, max = U.GetResource(char)
    Log.Info("step: postac", U.Guid(char), "spelle", table.concat(ranks, ","), "uzycia w turze", M.Count(have(char)),
        "unieruchomienie", U.HasStatus(char, "AT_AIMED_ROOTED"), "walka", U.InCombat(char), "Tricki", tostring(amount) .. "/" .. tostring(max))
    Log.Info("step: liczniki", M.Stats())
end)

return M
