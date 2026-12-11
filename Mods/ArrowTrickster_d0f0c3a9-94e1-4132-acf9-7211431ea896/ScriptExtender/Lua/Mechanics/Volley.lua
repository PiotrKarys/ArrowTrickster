-- OWNS: Volley
-- Deszcz sztuczek (Salwa) po przebudowie bez rang (docs/PRZEBUDOWA_BEZ_RANG.md zad. 3, decyzje autora 2026-12-04).
-- Dane (tools/stats_src/Spell_Target.txt): 3 warianty = 3 pary DoT-ow; SpellSuccess na trafionym celu = Moc (AT_MOC_EV, raz na
-- cel), 1. strzala (1k4 klute bez premii + funktory broni) i na koncu zadanie AT_VREQ_<PARA> (czas 0, zrodlo = strzelec).
-- Tu: StatusApplied(cel, AT_VREQ_X, strzelec) -> losowo 2 albo 3 strzaly (50/50). Strzala k:
--   k = 1:  trafienie rozstrzygnal rzut ataku Salwy (dane),
--   k >= 2: rzut na trafienie w Lua (audyt B3, decyzja autora 2026-12-04): k20 + mod. Zrecznosci + premia z bieglosci
--           (bez magii luku) przeciw KP celu; 20 = trafienie krytyczne (2k4), 1 = pudlo; KP nieczytelne = M.FALLBACK_AC (13).
--           Napis nad celem (AT_VOLLEY_TXT_HIT/_CRIT/_MISS), przy trafieniu obrazenia 1k4 przez AT_VOLLEY_SHOT_k (krytyk: _CRIT),
--   kazda trafiona: osobny k20 od M.DC (10, bez ulatwienia) na JEDEN losowy DoT pary -> kubek (DebuffRoll.CupApply; Bis sam).
-- Strzaly idace po sobie co M.SHOT_MS (napisy wyniku k20 nie zlewaja sie); kubek pamieta wynik poprzedniej strzaly
-- (DebuffRoll.PENDING_MS), wiec kolejne licza od niego, nie od odczytu z gry. Runner testow: DebuffRoll.NO_STAGGER = bez odstepu.
-- Martwy cel konczy tylko swoja serie; pozostale cele w okregu dostaja swoje strzaly (kazdy cel ma osobne zadanie).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local R = Ext.Require("Core/Registry.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.VERSION = "volley2"
M.DC = R.balance.K20_VOLLEY_DC   -- balans.json; k20 od 10 (55%), bez ulatwienia (decyzja autora 2026-12-04)
M.SHOTS_MIN = R.balance.VOLLEY_SHOTS_MIN   -- balans.json
M.SHOTS_MAX = R.balance.VOLLEY_SHOTS_MAX
M.SHOT_MS = 600           -- odstep strzal: > DebuffRoll.STAGGER_MS (debuff przed nastepna), cala seria < DebuffRoll.PENDING_MS
M.SHOT_STATUS = "AT_VOLLEY_SHOT_%d"   -- obrazenia strzaly k >= 2 (dane: Status_BOOST.txt)
M.SHOT_CRIT = "AT_VOLLEY_SHOT_CRIT"   -- trafienie krytyczne strzaly k >= 2: 2k4
M.TXT = {hit = "AT_VOLLEY_TXT_HIT", crit = "AT_VOLLEY_TXT_CRIT", miss = "AT_VOLLEY_TXT_MISS"}   -- napisy nad celem
M.TXT_SEC = 6.0           -- czas napisu (jak DebuffRoll.SHOW_SEC)
M.FALLBACK_AC = 13   -- TECH: KP nieczytelne (U.ArmorClass nil): typowy przeciwnik (decyzja autora 2026-12-04)

-- Zadanie -> para rodzin (R.debuffFamilies), z rejestru (zadania_debuffow, skill AT_Volley; audyt E). Wariant -> zadanie: rejestr
-- (pole wariant), dane: SpellSuccess wariantu konczy sie tym zadaniem (check_mod).
M.PAIRS = {}
for name, z in pairs(R.debuffRequests or {}) do
    if z.skill == "AT_Volley" then M.PAIRS[name] = z.rodziny end
end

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

-- Kolejka wymuszonych k20 rzutu na trafienie (strzaly 2. i 3., po kolei). nil = wyczysc.
local forcedHits = nil
function M.ForceHits(list)
    if list == nil then forcedHits = nil return end
    forcedHits = {}
    for _, v in ipairs(list) do forcedHits[#forcedHits + 1] = math.max(1, math.min(20, math.floor(tonumber(v) or 1))) end
end
function M.ForcedHitsLeft() return forcedHits and #forcedHits or 0 end
local function hitDie()
    if forcedHits and #forcedHits > 0 then return table.remove(forcedHits, 1) end
    if rngOverride then return rngOverride(1, 20) end
    return Ext.Math.Random(1, 20)
end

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

-- Rzut na trafienie: d20 + bonus przeciw ac. d20 >= critMin (domyslnie 20) = trafienie krytyczne, 1 = pudlo (zasady 5e/BG3).
-- critMin 19: Basniowa lowczyni (AT_FabledHuntress, ReduceCriticalAttackThreshold(1); W10 planu naprawczego 2026-12-05).
-- Wynik: {d20, bonus, total, ac, hit, crit}.
M.CRIT_PASSIVE = "AT_FabledHuntress"
function M.CritMin(hasHuntress) return hasHuntress and 19 or 20 end
function M.HitRoll(d20, bonus, ac, critMin)
    d20, bonus, ac = tonumber(d20) or 1, tonumber(bonus) or 0, tonumber(ac) or M.FALLBACK_AC
    local total = d20 + bonus
    local crit = d20 >= (tonumber(critMin) or 20)
    local hit = crit or (d20 > 1 and total >= ac)
    return {d20 = d20, bonus = bonus, total = total, ac = ac, hit = hit, crit = crit}
end

-- Premia do trafienia strzal 2. i 3.: mod. Zrecznosci + premia z bieglosci (bez magii luku). Wynik: bonus, opis albo nil.
function M.AttackBonus(caster)
    local dex = U.AbilityModifier(caster, "Dexterity")
    local lvl = U.CharacterLevel(caster)
    if dex == nil or lvl == nil or lvl < 1 then return nil, ("Zr %s, poziom %s"):format(tostring(dex), tostring(lvl)) end
    local prof = U.ProficiencyBonus(lvl)
    return dex + prof, ("Zr %+d, bieglosc %+d"):format(dex, prof)
end

-- Opoznienie strzaly k (ms). 0 = od razu.
function M.Delay(k, noStagger)
    if noStagger then return 0 end
    return (k - 1) * M.SHOT_MS
end

-- ------------------------------------------------------------------ gra
local planSeq = 0   -- numer planu (klucz rzutu obronnego Porazenia: jeden na cel przy jednym uzyciu, Mechanics/Shock.lua)
local stats = {requests = 0, targets = 0, shots = 0, shots2 = 0, shots3 = 0, ok = 0, fail = 0, dead = 0, noCaster = 0,
    hits = 0, crits = 0, misses = 0, acFallback = 0, bonusFallback = 0}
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

-- Wykonanie w grze (podmieniane w testach state bez manekina: opts.cup / opts.hit / opts.text / opts.dead w M.Fire).
local function liveHit(caster, target, status)
    -- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172. Czas 0 = same OnApplyFunctors.
    U.Osi("ApplyStatus", target, status, 0.0, 1, caster)
end
local function liveText(caster, target, status)
    U.Osi("ApplyStatus", target, status, M.TXT_SEC, 1, caster)
end

-- k20 i kubek strzaly k (po trafieniu).
local function cupShot(caster, target, p, k, opts, res)
    stats.shots = stats.shots + 1
    -- key = plan celu: kilka strzal Porazenia w ten sam cel = jeden rzut obronny (decyzja autora 8A; Mechanics/Shock.lua)
    local d = (opts.cup or DR.CupApply)(caster, target, p.fams[k], {dc = M.DC, advantage = false, why = ("volley#%d"):format(k), key = p.key})
    local ok = d and d.roll and d.roll.ok
    if ok then stats.ok = stats.ok + 1 elseif d and d.rolled then stats.fail = stats.fail + 1 end
    local item = d and d.items and d.items[1]
    res.roll, res.ok = d and d.roll and d.roll.kept, ok == true
    res.status, res.turns, res.kind = item and item.applied and item.status or nil, item and item.turns, item and item.kind
end

-- Jedna strzala k planu p: k >= 2 rzut na trafienie (napis, obrazenia), potem przy trafieniu k20 i kubek.
local function shoot(caster, target, p, k, opts)
    if (opts.dead or isDead)(target) then
        stats.dead = stats.dead + 1
        p.results[k] = {fam = p.fams[k], dead = true}
        return
    end
    local res = {fam = p.fams[k]}
    p.results[k] = res
    if k < 2 then return cupShot(caster, target, p, k, opts, res) end
    local h = M.HitRoll((opts.hitDie or hitDie)(), p.bonus, p.ac, p.critMin)
    res.hit = h
    Log.Info(("volley#%d: trafienie k20 %d %+d = %d przeciw KP %d%s -> %s"):format(k, h.d20, h.bonus, h.total, h.ac,
        p.acSource and "" or " (zapas)", h.crit and "KRYTYK" or (h.hit and "trafienie" or "pudlo")))
    local text = opts.text or liveText
    if not h.hit then
        stats.misses = stats.misses + 1
        res.miss = true
        text(caster, target, M.TXT.miss)
        return
    end
    if h.crit then stats.crits = stats.crits + 1 else stats.hits = stats.hits + 1 end
    text(caster, target, h.crit and M.TXT.crit or M.TXT.hit)
    ;(opts.hit or liveHit)(caster, target, h.crit and M.SHOT_CRIT or M.SHOT_STATUS:format(k))
    -- napis rzutu triku po napisie trafienia (nie zlewaja sie nad glowa)
    local delay = (DR.NO_STAGGER or opts.noStagger) and 0 or (DR.STAGGER_MS or 0)
    local function go() cupShot(caster, target, p, k, opts, res) end
    if delay <= 0 or not Events.After(delay, go) then go() end
end

-- PUBLICZNE: salwa na jeden cel. pair = lista id rodzin. opts (testy): {plan = gotowy plan, cup = fn jak DR.CupApply,
-- hit = fn(caster, target, status) obrazen strzaly, text = fn(caster, target, status) napisu, dead = fn(target),
-- hitDie = fn() -> k20 trafienia, bonus = premia, ac = KP, noStagger = bool}. Zwraca plan z wynikami.
function M.Fire(caster, target, pair, opts)
    opts = opts or {}
    local p = opts.plan or M.Plan(pair)
    p.results, p.caster, p.target = {}, U.Guid(caster), U.Guid(target)
    if p.key == nil then planSeq = planSeq + 1; p.key = ("volley-plan#%d"):format(planSeq) end
    if p.shots >= 2 then
        local bonus, why = opts.bonus, "opts"
        if bonus == nil then bonus, why = M.AttackBonus(caster) end
        if bonus == nil then
            stats.bonusFallback = stats.bonusFallback + 1
            Log.Warn("volley: premia do trafienia nieczytelna (" .. tostring(why) .. ") - przyjeto +0")
            bonus = 0
        end
        local ac, src = opts.ac, "opts"
        if ac == nil then ac, src = U.ArmorClass(target) end
        if ac == nil then
            stats.acFallback = stats.acFallback + 1
            Log.Warn("volley: KP celu nieczytelne - przyjeto", M.FALLBACK_AC, tostring(p.target))
            ac = M.FALLBACK_AC
        end
        p.bonus, p.bonusWhy, p.ac, p.acSource = bonus, why, ac, src
        p.critMin = opts.critMin or M.CritMin(U.HasPassive(caster, M.CRIT_PASSIVE))
    end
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
Events.OnStatus("StatusApplied", M.PAIRS, function(obj, status, causee) M.OnRequest(obj, status, causee) end)

-- !at_volley          liczniki i ostatni plan
-- !at_volley force n a b c   nastepna salwa na cel: n strzal, wybory DoT-u (1|2) na strzalach; "force" = wyczysc
-- !at_volley hits a b        k20 trafienia strzal 2. i 3. (po kolei); "hits" = wyczysc
Events.Command("at_volley", function(sub, ...)
    local args = {...}
    if sub == "hits" then
        if #args == 0 then M.ForceHits(nil) Log.Info("at_volley: wymuszone trafienia wyczyszczone") return end
        M.ForceHits(args)
        Log.Info("at_volley: wymuszone k20 trafienia:", table.concat(args, " "))
        return
    end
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
            local hit = r and r.hit and ("trafienie %d+%d=%d/KP%d "):format(r.hit.d20, r.hit.bonus, r.hit.total, r.hit.ac) or ""
            parts[#parts + 1] = r and ("#%d %s %s%s"):format(k, tostring(r.fam), hit,
                r.dead and "martwy" or (r.miss and "PUDLO" or (r.ok and ("k20=" .. tostring(r.roll) .. " " .. tostring(r.status) .. "/" .. tostring(r.turns))
                    or ("k20=" .. tostring(r.roll) .. " porazka")))) or ("#%d (w toku)"):format(k)
        end
        Log.Info(("at_volley: ostatnio %s -> %s: %s"):format(tostring(p.caster), tostring(p.target), table.concat(parts, "; ")))
    end
end)

-- Audyt D9: ostatnie plany per cel (diagnostyka !at_volley); koniec walki czysci wszystko poza ostatnim planem.
Events.On("CombatEnded", function() last = {} end)

return M
