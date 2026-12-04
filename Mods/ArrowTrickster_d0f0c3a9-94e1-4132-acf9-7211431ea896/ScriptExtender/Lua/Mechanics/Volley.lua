-- OWNS: Volley
-- Deszcz sztuczek (Salwa) po przebudowie bez rang (docs/PRZEBUDOWA_BEZ_RANG.md zad. 3, decyzje autora 2026-12-04).
-- Dane (tools/stats_src/Spell_Target.txt): 3 warianty = 3 pary DoT-ow; SpellSuccess na trafionym celu = Moc (AT_MOC_EV, raz na
-- cel), 1. strzala (1k4 klute bez premii + funktory broni) i na koncu zadanie AT_VREQ_<PARA> (czas 0, zrodlo = strzelec).
-- Tu: StatusApplied(cel, AT_VREQ_X, strzelec) -> losowo 2 albo 3 strzaly (50/50). Strzala k:
--   k >= 2: obrazenia 1k4 przez status AT_VOLLEY_SHOT_k (OnApplyFunctors DealDamage, dane),
--   kazda:  osobny k20 od M.DC (10, bez ulatwienia) na JEDEN losowy DoT pary -> kubek (DebuffRoll.CupApply; Bis liczy sie sam).
-- Strzaly idace po sobie co M.SHOT_MS (napisy wyniku k20 nie zlewaja sie); kubek pamieta wynik poprzedniej strzaly
-- (DebuffRoll.PENDING_MS), wiec kolejne licza od niego, nie od odczytu z gry. Runner testow: DebuffRoll.NO_STAGGER = bez odstepu.
-- Dodatkowe strzaly nie rzucaja na trafienie (trafienie rozstrzyga rzut Salwy na cel w danych).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.VERSION = "volley1"
M.DC = 10                 -- k20 od 10 (55%), bez ulatwienia (decyzja autora 2026-12-04)
M.SHOTS_MIN = 2
M.SHOTS_MAX = 3
M.SHOT_MS = 600           -- odstep strzal: > DebuffRoll.STAGGER_MS (debuff przed nastepna), cala seria < DebuffRoll.PENDING_MS
M.SHOT_STATUS = "AT_VOLLEY_SHOT_%d"   -- obrazenia strzaly k >= 2 (dane: Status_BOOST.txt)

-- Zadanie -> para rodzin (R.debuffFamilies). Wariant -> zadanie (dane: SpellSuccess wariantu konczy sie tym zadaniem).
M.PAIRS = {
    AT_VREQ_BLEED_POISON = {"BLEEDING", "POISONED"},   -- AT_Volley_BloodMist (Krwawa mgla)
    AT_VREQ_POISON_BURN = {"POISONED", "BURNING"},     -- AT_Volley_Rot (Zgnilizna)
    AT_VREQ_BLEED_BURN = {"BLEEDING", "BURNING"},      -- AT_Volley_Embers (Krwawy zar)
}
M.VARIANTS = {
    AT_Volley_BloodMist = "AT_VREQ_BLEED_POISON",
    AT_Volley_Rot = "AT_VREQ_POISON_BURN",
    AT_Volley_Embers = "AT_VREQ_BLEED_BURN",
}

-- ------------------------------------------------------------------ RNG (wstrzykiwany w testach)
local forced = nil        -- kolejka wymuszonych wynikow (liczba strzal, potem wybor DoT-u 1|2 na strzale), M.Force
local rngOverride = nil

-- Kolejka liczb zuzywanych po kolei przez rng (liczba strzal i wybory par). nil = wyczysc.
function M.Force(list)
    if list == nil then forced = nil return end
    forced = {}
    for _, v in ipairs(list) do forced[#forced + 1] = math.floor(tonumber(v) or 1) end
end
function M.ForcedLeft() return forced and #forced or 0 end
function M.SetRng(fn) rngOverride = fn end

local function liveRng(lo, hi)
    if forced and #forced > 0 then
        local v = table.remove(forced, 1)
        return math.max(lo, math.min(hi, v))
    end
    if rngOverride then return rngOverride(lo, hi) end
    return Ext.Math.Random(lo, hi)   -- VERIFY: calkowita z [lo, hi] (jak DebuffRoll liveRng)
end

-- ------------------------------------------------------------------ czysta logika
-- Plan strzal dla jednego celu: {shots = 2|3, fams = {id rodziny na strzale 1..n}}. pair = lista 2 id; rng(lo, hi).
function M.Plan(pair, rng)
    rng = rng or liveRng
    local n = rng(M.SHOTS_MIN, M.SHOTS_MAX)
    if n < M.SHOTS_MIN then n = M.SHOTS_MIN elseif n > M.SHOTS_MAX then n = M.SHOTS_MAX end
    local fams = {}
    for k = 1, n do
        local i = (#pair > 1) and rng(1, #pair) or 1
        fams[k] = pair[i] or pair[1]
    end
    return {shots = n, fams = fams}
end

-- Opoznienie strzaly k (ms). 0 = od razu.
function M.Delay(k, noStagger)
    if noStagger then return 0 end
    return (k - 1) * M.SHOT_MS
end

-- ------------------------------------------------------------------ gra
local stats = {requests = 0, targets = 0, shots = 0, shots2 = 0, shots3 = 0, ok = 0, fail = 0, dead = 0, noCaster = 0}
function M.Stats()
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    return out
end

local last = {}           -- guid celu -> ostatni plan z wynikami strzal
local lastAny = nil
function M.Last(target)
    if target == nil then return lastAny end
    return last[U.Guid(target)]
end

-- VERIFY: Osi.IsDead(obj) -> 1/0 (jak DebuffRoll).
local function isDead(obj)
    local ok, v = U.Osi("IsDead", obj)
    return ok and U.Truthy(v)
end

-- Wykonanie w grze (podmieniane w testach state bez manekina: opts.cup / opts.hit / opts.dead w M.Fire).
local function liveHit(caster, target, status)
    -- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172. Czas 0 = same OnApplyFunctors.
    U.Osi("ApplyStatus", target, status, 0.0, 1, caster)
end

-- Jedna strzala k planu p (obrazenia dla k >= 2, potem k20 i kubek).
local function shoot(caster, target, p, k, opts)
    if (opts.dead or isDead)(target) then
        stats.dead = stats.dead + 1
        p.results[k] = {fam = p.fams[k], dead = true}
        return
    end
    if k >= 2 then (opts.hit or liveHit)(caster, target, M.SHOT_STATUS:format(k)) end
    stats.shots = stats.shots + 1
    local d = (opts.cup or DR.CupApply)(caster, target, p.fams[k], {dc = M.DC, advantage = false, why = ("volley#%d"):format(k)})
    local ok = d and d.roll and d.roll.ok
    if ok then stats.ok = stats.ok + 1 elseif d and d.rolled then stats.fail = stats.fail + 1 end
    local item = d and d.items and d.items[1]
    p.results[k] = {fam = p.fams[k], roll = d and d.roll and d.roll.kept, ok = ok == true,
        status = item and item.applied and item.status or nil, turns = item and item.turns, kind = item and item.kind}
end

-- PUBLICZNE: salwa na jeden cel. pair = lista id rodzin. opts (testy): {plan = gotowy plan, cup = fn jak DR.CupApply,
-- hit = fn(caster, target, status) obrazen strzaly, dead = fn(target), noStagger = bool}. Zwraca plan z wynikami.
function M.Fire(caster, target, pair, opts)
    opts = opts or {}
    local p = opts.plan or M.Plan(pair)
    p.results, p.caster, p.target = {}, U.Guid(caster), U.Guid(target)
    stats.targets = stats.targets + 1
    if p.shots == 3 then stats.shots3 = stats.shots3 + 1 else stats.shots2 = stats.shots2 + 1 end
    last[p.target] = p
    lastAny = p
    Log.Info(("volley: %s -> %s, %d strzaly: %s"):format(tostring(p.caster), tostring(p.target), p.shots, table.concat(p.fams, ",")))
    for k = 1, p.shots do
        local delay = M.Delay(k, DR.NO_STAGGER or opts.noStagger)
        local function go() shoot(caster, target, p, k, opts) end
        if delay <= 0 or not Events.After(delay, go) then go() end
    end
    return p
end

-- Obsluga zadania (wydzielona dla testow).
function M.OnRequest(obj, status, causee)
    local pair = M.PAIRS[tostring(status)]
    if pair == nil then return nil end
    stats.requests = stats.requests + 1
    U.Osi("RemoveStatus", obj, status)   -- plan B jak DebuffRoll (zadanie z czasem > 0)
    if causee == nil or not TC.IsAT(causee) then
        stats.noCaster = stats.noCaster + 1
        Log.Warn("volley: brak strzelca AT", tostring(status), "na", tostring(obj), "- pominiete")
        return nil
    end
    return M.Fire(causee, obj, pair)
end

-- StatusApplied (object, status, causee, storyActionID): Core/Events.lua (Gustav Act1_CHA_Chapel.txt:2357).
Events.On("StatusApplied", function(obj, status, causee) M.OnRequest(obj, status, causee) end)

-- !at_volley          liczniki i ostatni plan
-- !at_volley force n a b c   nastepna salwa na cel: n strzal, wybory DoT-u (1|2) na strzalach; "force" = wyczysc
Events.Command("at_volley", function(sub, ...)
    local args = {...}
    if sub == "force" then
        if #args == 0 then M.Force(nil) Log.Info("at_volley: wymuszenie wyczyszczone") return end
        M.Force(args)
        Log.Info("at_volley: wymuszone:", table.concat(args, " "), "(liczba strzal, potem wybory 1|2)")
        return
    end
    Log.Info("at_volley:", M.VERSION, "liczniki", M.Stats())
    local p = M.Last()
    if p then
        local parts = {}
        for k = 1, p.shots do
            local r = p.results[k]
            parts[#parts + 1] = r and ("#%d %s k20=%s %s"):format(k, tostring(r.fam), tostring(r.roll),
                r.dead and "martwy" or (r.ok and (tostring(r.status) .. "/" .. tostring(r.turns)) or "porazka")) or ("#%d (w toku)"):format(k)
        end
        Log.Info(("at_volley: ostatnio %s -> %s: %s"):format(tostring(p.caster), tostring(p.target), table.concat(parts, "; ")))
    end
end)

return M
