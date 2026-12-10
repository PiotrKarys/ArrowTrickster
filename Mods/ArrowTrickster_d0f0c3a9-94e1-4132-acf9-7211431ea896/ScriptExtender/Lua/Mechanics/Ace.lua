-- OWNS: AceRefund
-- As w rekawie (czesc Atutu sztukmistrza, poz. 1; v1: As wbudowany w Atut, od poz. 1).
-- Dane (Passive.txt): AT_Ace_Miss - pudlo skillem (lista ACE_ALL, z odbiciami Rozszczepionego) -> AT_ACE_MARK na celu (ulatwienie
--   nastepnego ataku strzelca w ten cel, SourceAdvantageOnAttack, TickingWithSource); AT_Ace - trafienie skillem oznaczonego celu ->
--   AT_ACE_EV na celu (czas 0, zrodlo = strzelec) i zdjecie znacznika (zwykly atak zdejmuje znacznik takze pudlem).
-- Tu: AT_ACE_EV -> +1 Trick (status AT_ACE_REFUND, RestoreResource w OnApplyFunctors), gdy strzelec ma Atut sztukmistrza (AT_Moc)
--   i cel ma MOJ debuff (D8: warunek tylko w Lua; DebuffRoll.HasAnyMine).
-- Uproszczenie wzgledem starej klasy (DO AUDYTU): bez warunku "cel mial moj debuff juz w chwili pudla" (dawny AT_ACE_PRIMED);
--   liczy sie stan w chwili trafienia (debuff z tego samego strzalu wchodzi pozniej: DebuffRoll z odstepem napisow).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.PASSIVE = "AT_Moc"
M.EV = "AT_ACE_EV"
M.REFUND = "AT_ACE_REFUND"
M.REFUND_SEC = 0.0
M.DEAD_MEMORY_MS = 2000   -- TECH: okno pamieci debuffa na celu zabitym tym trafieniem (DebuffRoll.RecentMine)

-- VERIFY: Osi.IsDead(obj) -> 1/0 (Gustav Act1_GOB_SpiderNest.txt:48; wzorzec Mechanics/Splitting.lua:378). Brak odczytu = zywy.
local function isDead(obj)
    local ok, v = U.Osi("IsDead", obj)
    return ok and U.Truthy(v)
end

-- Czysta decyzja (testy state): passive = Atut sztukmistrza, mine = cel ma moj debuff.
function M.Decide(passive, mine)
    if passive ~= true then return false, "brak pasywki" end
    if mine ~= true then return false, "cel bez mojego debuffa" end
    return true, "ok"
end

local stats = {events = 0, refunds = 0, refused = 0}
local last = nil
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end
function M.Last() return last end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): status zwrotu na strzelcu (wzorzec Mechanics/Ladder.lua, AT_LADDER_TRICK).
function M.OnHit(target, caster)
    stats.events = stats.events + 1
    local mine, st = DR.HasAnyMine(target, caster)
    if not mine and isDead(target) then
        -- T9 (2026-12-10): trafienie zabija cel, statusy znikaja przed AT_ACE_EV; liczy sie debuff widziany tym strzalem (Moc).
        local seenSt = DR.RecentMine(target, M.DEAD_MEMORY_MS)
        if seenSt then mine, st = true, seenSt .. " (przed smiercia)" end
    end
    local ok, why = M.Decide(U.HasPassive(caster, M.PASSIVE), mine)
    last = {target = U.Guid(target), caster = U.Guid(caster), refund = ok, why = why, because = st}
    if not ok then
        stats.refused = stats.refused + 1
        Log.Info("as w rekawie: trafienie oznaczonego celu bez zwrotu (" .. why .. ")")
        return false, why
    end
    U.Osi("ApplyStatus", caster, M.REFUND, M.REFUND_SEC, 1, caster)
    stats.refunds = stats.refunds + 1
    TC.Journal("ace_refund", U.Guid(caster), {target = U.Guid(target), because = st})
    Log.Info(("as w rekawie: +%d Trick (cel ma %s)"):format(R.balance.TRICKS_ACE_REFUND, tostring(st)))
    return true, "ok"
end

-- StatusApplied (object, status, causee, storyActionID): Gustav Act1_CHA_Chapel.txt:2357. obj = cel, causee = strzelec.
Events.OnStatus("StatusApplied", M.EV, function(obj, status, causee)
    if tostring(status) ~= M.EV or causee == nil or not TC.IsAT(causee) then return end
    M.OnHit(obj, causee)
end)

Events.Command("at_ace", function()
    Log.Info("as w rekawie: liczniki", M.Stats(), "ostatnio", last or "brak")
end)

return M
