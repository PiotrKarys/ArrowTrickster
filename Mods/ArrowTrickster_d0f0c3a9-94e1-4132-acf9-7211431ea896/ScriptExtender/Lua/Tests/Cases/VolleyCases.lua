-- Deszcz sztuczek / Salwa (Mechanics/Volley.lua, OWNS: Volley; zad. 3 przebudowy bez rang, 2026-12-04).
-- static: dane (3 warianty = 3 pary DoT-ow, zadania AT_VREQ_*, statusy strzal), plan strzal (czysty, wstrzykniety RNG);
-- state: zadanie na manekinie z wymuszonym RNG (liczba strzal 2-3, k20 od 10 na strzale, kubek z pamiecia miedzy strzalami);
-- live (flaky): prawdziwa Salwa w manekina.
-- Wymuszanie: Volley.Force({liczba strzal, wybor 1|2 na strzale...}), Volley.ForceHits({k20 trafienia 2. i 3.}),
-- DR.ForceRolls({k20 triku na trafionej strzale...}).
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Volley = Ext.Require("Mechanics/Volley.lua")

local BAL = R.balance
local VDC, SMIN, SMAX = BAL.K20_VOLLEY_DC, BAL.VOLLEY_SHOTS_MIN, BAL.VOLLEY_SHOTS_MAX
local A, AB, RS = BAL.CUP_ADD_TURNS, BAL.CUP_ADD_TURNS_BIS, BAL.CUP_RESET_TURNS
local STEP_MS = 500
local CAST_MS = 4000

local s, yn, join, seq = K.s, K.yn, K.join, K.seq

local FAMS = {}
for _, f in ipairs(R.debuffFamilies or {}) do FAMS[f.id] = f end
local DOTS = {BLEEDING = true, POISONED = true, BURNING = true, CORROSION = true, SHOCK = true}
-- koszt wariantu w Trikach: wlasny (rejestr koszt_wariantow, Porazenie) albo koszt Salwy
local function vcost(v) return U.TricksCost(v) end

-- ---------------------------------------------------------------- static: dane
T.Add("static", {id = "S.VOLLEY3.DATA", name = "Salwa: 3 warianty = 3 pary DoT-ow, zadania AT_VREQ_*, strzaly SHOTS_MIN..SHOTS_MAX", layer = "L2", run = function(ctx, done)
    local vars = (R.spells.AT_Volley or {}).warianty or {}
    local want = {}
    local VARIANTS = K.RequestsBySkill("AT_Volley")   -- rejestr zadania_debuffow (audyt E)
    for v in pairs(VARIANTS) do want[#want + 1] = v end
    table.sort(want)
    local got = {}
    for _, v in ipairs(vars) do got[#got + 1] = v end
    table.sort(got)
    ctx:Check("S.VOLLEY3.VARIANTS", "rejestr: warianty AT_Volley = warianty zadan AT_VREQ_* (4; pakiet 2: + Porazenie)", join(got) == join(want) and #got == 4, join(want), join(got))
    local pairsSeen = {}
    for _, v in ipairs(vars) do
        local req = VARIANTS[v]
        local pair = req and Volley.PAIRS[req]
        K.exists(ctx, "S.VOLLEY3.SPELL." .. v, v)
        ctx:Check("S.VOLLEY3.CONTAINER." .. v, v .. ".SpellContainerID = AT_Volley", K.field(v, "SpellContainerID") == "AT_Volley", "AT_Volley", s(K.field(v, "SpellContainerID")))
        ctx:Check("S.VOLLEY3.COST." .. v, v .. ".UseCosts", K.field(v, "UseCosts") == "ActionPoint:1;AT_Tricks:" .. vcost(v), "ActionPoint:1;AT_Tricks:" .. vcost(v), s(K.field(v, "UseCosts")))
        if req then K.exists(ctx, "S.VOLLEY3.REQ." .. req, req) end
        -- para 2 roznych DoT-ow; Porazenie = pojedyncza rodzina (pakiet 2, decyzja autora 8A)
        local okPair = pair ~= nil and #pair >= 1 and #pair <= 2 and (#pair == 1 or pair[1] ~= pair[2]) and FAMS[pair[1]] ~= nil and (pair[2] == nil or FAMS[pair[2]] ~= nil)
        for _, f in ipairs(pair or {}) do if not DOTS[f] then okPair = false end end
        ctx:Check("S.VOLLEY3.PAIR." .. v, v .. ": para 2 roznych DoT-ow (Porazenie: 1 rodzina) z rejestru", okPair == true, "1-2 DoT-y", pair and join(pair) or "brak")
        if pair and #pair == 2 then
            local key = (pair[1] < pair[2]) and (pair[1] .. "+" .. pair[2]) or (pair[2] .. "+" .. pair[1])
            pairsSeen[key] = (pairsSeen[key] or 0) + 1
        end
        local v2 = K.field(v, "SpellSuccess")
        local id = "S.VOLLEY3.SUCCESS." .. v
        if v2 == nil or not tostring(v2):find("AT_", 1, true) then ctx:Skip(id, v .. ": zadanie w SpellSuccess", "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)")
        else ctx:Check(id, v .. ": zadanie " .. s(req), tostring(v2):find(s(req), 1, true) ~= nil, s(req), tostring(v2):sub(1, 200)) end
    end
    local n = 0
    for _, c in pairs(pairsSeen) do if c == 1 then n = n + 1 end end
    ctx:Check("S.VOLLEY3.PAIRS_DISTINCT", "3 rozne pary (Krwawienie+Zatrucie, Zatrucie+Rozzarzenie, Krwawienie+Rozzarzenie)", n == 3, 3, n)
    for k = 2, Volley.SHOTS_MAX do K.exists(ctx, "S.VOLLEY3.SHOT_STATUS." .. k, Volley.SHOT_STATUS:format(k)) end
    K.exists(ctx, "S.VOLLEY3.SHOT_CRIT", Volley.SHOT_CRIT)
    for _, st in pairs(Volley.TXT) do K.exists(ctx, "S.VOLLEY3.TXT." .. st, st) end
    ctx:Check("S.VOLLEY3.DC", "balans: k20 od K20_VOLLEY_DC, strzaly SHOTS_MIN..SHOTS_MAX", Volley.DC == VDC and Volley.SHOTS_MIN == SMIN and Volley.SHOTS_MAX == SMAX, VDC .. ", " .. SMIN .. ".." .. SMAX,
        ("%s, %s..%s"):format(s(Volley.DC), s(Volley.SHOTS_MIN), s(Volley.SHOTS_MAX)))
    local missing = {}
    for kept = 1, DR.DIE do
        local name = DR.ShowStatus({ok = kept >= Volley.DC, kept = kept})
        if name ~= nil and Ext.Stats.Get(name) == nil then missing[#missing + 1] = name end
    end
    ctx:Check("S.VOLLEY3.SHOW", "status porazki k20 dla DC Salwy (1..20)", #missing == 0, "0 brakow", join(missing))
    done()
end})

-- ---------------------------------------------------------------- static: plan strzal (czysty)
T.AddSync("static", {id = "S.VOLLEY3.PLAN", name = "plan: 2 albo 3 strzaly, kazda jeden DoT z pary, przyciecie poza SHOTS_MIN..SHOTS_MAX", layer = "L2", check = function()
    local pair = {"BLEEDING", "BURNING"}
    local p2 = Volley.Plan(pair, seq({2, 1, 2}))
    local p3 = Volley.Plan(pair, seq({3, 2, 2, 1}))
    local lo = Volley.Plan(pair, seq({1, 1, 1}))
    local hi = Volley.Plan(pair, seq({9, 2, 2, 2}))
    local got = ("%d:%s|%d:%s|%d|%d"):format(p2.shots, table.concat(p2.fams, ","), p3.shots, table.concat(p3.fams, ","), lo.shots, hi.shots)
    local want = "2:BLEEDING,BURNING|3:BURNING,BURNING,BLEEDING|" .. SMIN .. "|" .. SMAX   -- przyciecie: 1 -> SHOTS_MIN, 9 -> SHOTS_MAX
    return got == want and "PASS" or "FAIL", want, got
end})

T.AddSync("static", {id = "S.VOLLEY3.RANDOM", name = "prawdziwy RNG: 2 i 3 strzaly po ok. 50%, oba DoT-y pary", layer = "L2", check = function()
    local n, three, first = 2000, 0, 0
    local pair = {"POISONED", "BURNING"}
    for _ = 1, n do
        local p = Volley.Plan(pair, function(a, b) return Ext.Math.Random(a, b) end)
        if p.shots == 3 then three = three + 1 end
        for _, f in ipairs(p.fams) do if f == "POISONED" then first = first + 1 end end
    end
    local pct = 100 * three / n
    local ok = pct > 44 and pct < 56 and first > 0
    return ok and "PASS" or "FAIL", "3 strzaly 44..56%, oba DoT-y", ("%.1f%%, POISONED x%d"):format(pct, first)
end})

T.AddSync("static", {id = "S.VOLLEY3.DELAY", name = "odstep strzal: 0, SHOT_MS, 2xSHOT_MS (runner: 0); seria < pamiec kubka, odstep > STAGGER_MS", layer = "L2", check = function()
    local ok = Volley.Delay(1) == 0 and Volley.Delay(2) == Volley.SHOT_MS and Volley.Delay(3) == 2 * Volley.SHOT_MS
        and Volley.Delay(3, true) == 0 and (Volley.SHOTS_MAX - 1) * Volley.SHOT_MS < DR.PENDING_MS and Volley.SHOT_MS > (DR.STAGGER_MS or 0)
    return ok and "PASS" or "FAIL", "0/" .. Volley.SHOT_MS .. "/" .. 2 * Volley.SHOT_MS .. ", < " .. DR.PENDING_MS,
        ("%s/%s/%s, runner %s"):format(s(Volley.Delay(1)), s(Volley.Delay(2)), s(Volley.Delay(3)), s(Volley.Delay(3, true)))
end})

-- ---------------------------------------------------------------- static: rzut na trafienie 2. i 3. strzaly (audyt B3)
T.AddSync("static", {id = "S.VOLLEY3.HITROLL", name = "trafienie: k20 + premia >= KP; 20 krytyk, 1 pudlo; zapas KP 13", layer = "L2", check = function()
    local function f(d, b, ac)
        local h = Volley.HitRoll(d, b, ac)
        return (h.crit and "C" or (h.hit and "H" or "M")) .. h.total
    end
    local got = table.concat({f(10, 5, 15), f(9, 5, 15), f(1, 30, 5), f(20, -5, 30), f(19, 0, 20), f(13, 0, nil)}, ",")
    local want = "H15,M14,M31,C15,M19,H13"
    return (got == want and Volley.FALLBACK_AC == 13) and "PASS" or "FAIL", want .. ", zapas 13", got .. ", zapas " .. s(Volley.FALLBACK_AC)
end})

-- W10 (plan naprawczy 2026-12-05): Basniowa lowczyni = krytyk od 19 takze na wlasnym rzucie 2. i 3. strzaly Deszczu
T.AddSync("static", {id = "S.VOLLEY3.CRIT19", name = "Basniowa lowczyni: krytyk 2./3. strzaly od 19 (bez pasywki od 20)", layer = "L2", check = function()
    local a = Volley.HitRoll(19, 0, 30, Volley.CritMin(true))
    local b = Volley.HitRoll(19, 0, 30, Volley.CritMin(false))
    local c = Volley.HitRoll(18, 0, 30, Volley.CritMin(true))
    local got = ("%s/%s/%s"):format(a.crit and "C" or "-", b.crit and "C" or "-", c.crit and "C" or "-")
    return got == "C/-/-" and "PASS" or "FAIL", "C/-/-", got
end})

T.AddSync("static", {id = "S.VOLLEY3.PROF", name = "premia z bieglosci wg poziomu postaci (1:2, 4:2, 5:3, 9:4, 13:5, 17:6, 20:6)", layer = "L2", check = function()
    local got = {}
    for _, l in ipairs({1, 4, 5, 9, 13, 17, 20}) do got[#got + 1] = s(U.ProficiencyBonus(l)) end
    local g = table.concat(got, ",")
    return g == "2,2,3,4,5,6,6" and "PASS" or "FAIL", "2,2,3,4,5,6,6", g
end})

-- ---------------------------------------------------------------- state: strzaly bez gry (wstrzykniety kubek i obrazenia)
-- Kubek z pamiecia jak DebuffRoll (stan rodziny po kazdej strzale), k20 przez DR.Decide z wymuszona kolejka (bez ulatwienia, DC z opts).
local function fakeWorld(add)
    local w = {has = {}, hits = {}, calls = {}, texts = {}}
    w.cup = function(caster, target, famId, o)
        w.calls[#w.calls + 1] = ("%s/dc%s/%s/%s"):format(famId, s(o.dc), s(o.advantage), s(o.why))
        local d = DR.Decide(FAMS, {famId}, w.has, {dc = o.dc, advantage = o.advantage, add = add})
        local it = d.items[1]
        if it and it.applied then w.has[famId] = {level = it.level, turns = it.turns} end
        return d
    end
    w.hit = function(caster, target, status) w.hits[#w.hits + 1] = status end
    w.text = function(caster, target, status) w.texts[#w.texts + 1] = status end
    w.dead = function() return false end
    return w
end

-- opts Fire bez gry: premia +5 przeciw KP 15, k20 trafienia z listy (12 = trafienie 17).
local function fopts(w, dice, extra)
    local i = 0
    local o = {cup = w.cup, hit = w.hit, text = w.text, dead = w.dead, noStagger = true, bonus = 5, ac = 15,
        hitDie = function() i = i + 1 return dice and dice[i] or 12 end}
    for k, v in pairs(extra or {}) do o[k] = v end
    if o.ac == false then o.ac = nil end   -- false = odczyt KP z gry (U.ArmorClass)
    return o
end

T.Add("state", {id = "ST.VOLLEY3.SHOTS", name = "Salwa (bez gry): strzaly, obrazenia 2. i 3., k20 od K20_VOLLEY_DC bez ulatwienia, kubek", layer = "L2", run = function(ctx, done)
    local I = "ST.VOLLEY3.SHOTS."
    local pair = Volley.PAIRS.AT_VREQ_BLEED_POISON
    -- 3 strzaly: Krwawienie, Krwawienie, Zatrucie; k20 DC / DC+5 / DC-1
    local w = fakeWorld(1)
    Volley.Force({3, 1, 1, 2})
    DR.ForceRolls({VDC, VDC + 5, VDC - 1})
    local p = Volley.Fire("S_VolleyCaster", "S_VolleyTarget", pair, fopts(w))
    local r = p.results
    ctx:Check(I .. "N3", "3 strzaly: Krwawienie, Krwawienie, Zatrucie", p.shots == 3 and join(p.fams) == "BLEEDING,BLEEDING,POISONED", "3: BLEEDING,BLEEDING,POISONED",
        ("%s: %s"):format(s(p.shots), join(p.fams)))
    ctx:Check(I .. "HITS3", "obrazenia przez AT_VOLLEY_SHOT_2 i _3 (1. strzala w danych)", join(w.hits) == "AT_VOLLEY_SHOT_2,AT_VOLLEY_SHOT_3", "AT_VOLLEY_SHOT_2,AT_VOLLEY_SHOT_3", join(w.hits))
    ctx:Check(I .. "TXT3", "napis Trafienie na 2. i 3. strzale (1. bez rzutu Lua)", join(w.texts) == "AT_VOLLEY_TXT_HIT,AT_VOLLEY_TXT_HIT", "HIT,HIT", join(w.texts))
    ctx:Check(I .. "HITROLL", "2. strzala: 12 + 5 = 17 przeciw KP 15", r[2].hit and r[2].hit.total == 17 and r[2].hit.ac == 15 and r[2].hit.hit == true and r[1].hit == nil,
        "17/15 trafienie", r[2].hit and ("%s/%s %s"):format(s(r[2].hit.total), s(r[2].hit.ac), s(r[2].hit.hit)) or "brak")
    ctx:Check(I .. "CALLS", "kazda strzala: CupApply z DC Salwy, bez ulatwienia, why volley#k", join(w.calls) ==
        ("BLEEDING/dc%d/false/volley#1,BLEEDING/dc%d/false/volley#2,POISONED/dc%d/false/volley#3"):format(VDC, VDC, VDC), "dc" .. VDC .. "/false x3", join(w.calls))
    ctx:Check(I .. "KUBEK", "Krwawienie I: A tur, potem 2A tur; Zatrucie porazka (DC-1)", r[1].status == "AT_BLEEDING_I" and r[1].turns == A
        and r[2].status == "AT_BLEEDING_I" and r[2].turns == 2 * A and r[3].ok == false and r[3].status == nil, "I/" .. A .. ", I/" .. 2 * A .. ", porazka",
        ("%s/%s, %s/%s, %s"):format(s(r[1].status), s(r[1].turns), s(r[2].status), s(r[2].turns), s(r[3].ok)))
    ctx:Check(I .. "ROLLS", "zuzyte 3 k20 (jeden na strzale)", DR.ForcedLeft() == 0 and Volley.ForcedLeft() == 0, "0/0", ("%d/%d"):format(DR.ForcedLeft(), Volley.ForcedLeft()))
    -- 2 strzaly: obie Zatrucie, 20 / 20 -> I/1, I/2; jedna strzala obrazen dodatkowych
    local w2 = fakeWorld(1)
    Volley.Force({2, 2, 2})
    DR.ForceRolls({20, 20})
    local p2 = Volley.Fire("S_VolleyCaster", "S_VolleyTarget", pair, fopts(w2))
    ctx:Check(I .. "N2", "2 strzaly, obie Zatrucie, 1 dodatkowe obrazenie", p2.shots == 2 and join(p2.fams) == "POISONED,POISONED" and join(w2.hits) == "AT_VOLLEY_SHOT_2",
        "2: POISONED,POISONED; AT_VOLLEY_SHOT_2", ("%s: %s; %s"):format(s(p2.shots), join(p2.fams), join(w2.hits)))
    ctx:Check(I .. "N2.CUP", "Zatrucie I/2 po 2 sukcesach", w2.has.POISONED and w2.has.POISONED.level == 1 and w2.has.POISONED.turns == 2 * A, "1/" .. 2 * A,
        w2.has.POISONED and ("%s/%s"):format(s(w2.has.POISONED.level), s(w2.has.POISONED.turns)) or "brak")
    -- Bis (+2): 3 sukcesy na tej samej rodzinie: I/2, 2+2=4 -> I/4, 4+2=6 -> II/2 (prog 5)
    local wantBis = ("AT_BLEEDING_I/%d/new,AT_BLEEDING_I/%d/add,AT_BLEEDING_II/%d/up"):format(AB, 2 * AB, RS)
    local w3 = fakeWorld(2)
    Volley.Force({3, 1, 1, 1})
    DR.ForceRolls({12, 12, 12})
    local p3 = Volley.Fire("S_VolleyCaster", "S_VolleyTarget", pair, fopts(w3))
    local k3 = {}
    for k = 1, p3.shots do k3[#k3 + 1] = ("%s/%s/%s"):format(s(p3.results[k].status), s(p3.results[k].turns), s(p3.results[k].kind)) end
    ctx:Check(I .. "BIS", "Bis: I/AB new, I/2AB add, II/RESET up", join(k3) == wantBis, wantBis, join(k3))
    -- audyt B3: pudlo 2. strzaly (9 + 5 = 14 < 15) = bez obrazen i bez k20 triku; krytyk 3. strzaly (20) = 2k4 i k20 triku
    local w5 = fakeWorld(1)
    Volley.Force({3, 1, 1, 1})
    DR.ForceRolls({VDC, VDC})
    local p5 = Volley.Fire("S_VolleyCaster", "S_VolleyTarget", pair, fopts(w5, {9, 20}))
    local r5 = p5.results
    ctx:Check(I .. "MISS", "pudlo: napis Pudlo, bez obrazen i bez rzutu triku", r5[2].miss == true and r5[2].roll == nil and #w5.calls == 2, "pudlo, 2 rzuty triku",
        ("%s, %d rzuty"):format(s(r5[2].miss), #w5.calls))
    ctx:Check(I .. "CRIT", "20: trafienie krytyczne (AT_VOLLEY_SHOT_CRIT, napis _CRIT)", join(w5.hits) == "AT_VOLLEY_SHOT_CRIT" and join(w5.texts) == "AT_VOLLEY_TXT_MISS,AT_VOLLEY_TXT_CRIT",
        "SHOT_CRIT; MISS,CRIT", join(w5.hits) .. "; " .. join(w5.texts))
    ctx:Check(I .. "MISS_CUP", "kubek: 1. i 3. strzala sukces -> Krwawienie I/2A", w5.has.BLEEDING and w5.has.BLEEDING.turns == 2 * A, "I/" .. 2 * A,
        w5.has.BLEEDING and ("%s/%s"):format(s(w5.has.BLEEDING.level), s(w5.has.BLEEDING.turns)) or "brak")
    -- KP nieczytelne: zapas 13 (13 + 0 = 13 trafia)
    local w6 = fakeWorld(1)
    local oldAC = U.ArmorClass
    U.ArmorClass = function() return nil end
    Volley.Force({2, 1, 1})
    DR.ForceRolls({1, 1})
    local before = Volley.Stats().acFallback
    local ok6, p6 = pcall(Volley.Fire, "S_VolleyCaster", "S_VolleyTarget", pair, fopts(w6, {13}, {ac = false, bonus = 0}))
    U.ArmorClass = oldAC
    local h6 = ok6 and p6.results[2] and p6.results[2].hit
    ctx:Check(I .. "AC_FALLBACK", "KP nieczytelne: zapas 13, licznik +1", h6 ~= nil and h6.ac == 13 and h6.hit == true and Volley.Stats().acFallback == before + 1,
        "KP 13 trafienie, +1", ok6 and h6 and ("KP %s %s, +%d"):format(s(h6.ac), s(h6.hit), Volley.Stats().acFallback - before) or tostring(p6))
    -- martwy cel: bez strzal i bez obrazen
    local w4 = fakeWorld(1)
    Volley.Force({3, 1, 1, 1})
    local p4 = Volley.Fire("S_VolleyCaster", "S_VolleyTarget", pair, fopts(w4, nil, {dead = function() return true end}))
    ctx:Check(I .. "DEAD", "martwy cel: bez rzutow i obrazen", #w4.calls == 0 and #w4.hits == 0 and p4.results[1].dead == true, "0/0, dead", ("%d/%d"):format(#w4.calls, #w4.hits))
    Volley.Force(nil) Volley.ForceHits(nil) DR.ForceRolls(nil)
    done()
end})

-- ---------------------------------------------------------------- state: strzaly na manekinie (wymuszony RNG)
-- Krwawa mgla: 3 strzaly, wszystkie na Krwawienie; k20 10 / 10 / 9 -> sukces, sukces (kubek od zapamietanej 1. strzaly), porazka.
T.Add("state", {id = "ST.VOLLEY3.FIRE", name = "Salwa: 3 strzaly, k20 od 10 na kazdej, kubek liczy od poprzedniej strzaly", layer = "L2", needsAT = true,
    timeout = 20000, run = function(ctx, done)
    local d
    T.Seq(ctx, {
        function(nxt) ctx:Dummies(1, function(list, why)
            if not list then ctx:Skip("ST.VOLLEY3.FIRE", "Salwa", why) return done() end
            d = list[1] ctx:CleanDummy(d) DR.ClearPending() nxt() end) end,
        function(nxt)
            local add = DR.AddFor(ctx.char)
            local maxB = #((FAMS.BLEEDING or {}).poziomy or {})
            local e1 = DR.Cup(0, nil, add, maxB)
            local e2 = DR.Cup(e1.level, e1.turns, add, maxB)
            Volley.Force({3, 1, 1, 1})
            DR.ForceRolls({VDC, VDC, VDC - 1})
            Volley.ForceHits({20, 20})   -- trafienia 2. i 3. strzaly (audyt B3): 20 = zawsze trafia
            local p = Volley.Fire(ctx.char, d, Volley.PAIRS.AT_VREQ_BLEED_POISON)
            ctx:Wait(STEP_MS, function()
                local r = p.results or {}
                local r1, r2, r3 = r[1] or {}, r[2] or {}, r[3] or {}
                ctx:Check("ST.VOLLEY3.FIRE.SHOTS", "3 strzaly, wszystkie Krwawienie", p.shots == 3 and r1.fam == "BLEEDING" and r3.fam == "BLEEDING",
                    "3 x BLEEDING", ("%s: %s"):format(s(p.shots), join(p.fams)))
                ctx:Check("ST.VOLLEY3.FIRE.DC10_OK", "k20 = DC: sukces", r1.ok == true and r1.roll == VDC, VDC .. " sukces", ("%s %s"):format(s(r1.roll), s(r1.ok)))
                ctx:Check("ST.VOLLEY3.FIRE.DC10_FAIL", "k20 = DC-1: porazka", r3.ok == false and r3.roll == VDC - 1, (VDC - 1) .. " porazka", ("%s %s"):format(s(r3.roll), s(r3.ok)))
                ctx:Check("ST.VOLLEY3.FIRE.CUP_1", "1. strzala: kubek od zera", r1.status == FAMS.BLEEDING.poziomy[e1.level] and r1.turns == e1.turns,
                    ("%s/%d"):format(FAMS.BLEEDING.poziomy[e1.level], e1.turns), ("%s/%s"):format(s(r1.status), s(r1.turns)))
                ctx:Check("ST.VOLLEY3.FIRE.CUP_2", "2. strzala: kubek od wyniku 1. (pamiec)", r2.status == FAMS.BLEEDING.poziomy[e2.level] and r2.turns == e2.turns,
                    ("%s/%d"):format(FAMS.BLEEDING.poziomy[e2.level], e2.turns), ("%s/%s"):format(s(r2.status), s(r2.turns)))
                local st = FAMS.BLEEDING.poziomy[e2.level]
                ctx:Check("ST.VOLLEY3.FIRE.STATUS", st .. " na celu", U.HasStatus(d, st), "jest", yn(U.HasStatus(d, st)))
                ctx:Check("ST.VOLLEY3.FIRE.NO_POISON", "bez Zatrucia (wybor 1 = Krwawienie)", not U.HasStatus(d, "AT_POISONED_I"), "brak", yn(U.HasStatus(d, "AT_POISONED_I")))
                ctx:Check("ST.VOLLEY3.FIRE.QUEUES", "zuzyte: 4 wymuszenia planu, 3 k20 (bez ulatwienia), 2 trafienia", Volley.ForcedLeft() == 0 and DR.ForcedLeft() == 0 and Volley.ForcedHitsLeft() == 0,
                    "0/0", ("%d/%d"):format(Volley.ForcedLeft(), DR.ForcedLeft()))
                Volley.Force(nil) Volley.ForceHits(nil) DR.ForceRolls(nil)
                ctx:CleanDummy(d) DR.ClearPending()
                nxt()
            end)
        end,
        function(nxt)   -- zadanie z danych (StatusApplied): Zgnilizna, 2 strzaly na Zatrucie i Rozzarzenie, oba sukcesy
            Volley.Force({2, 1, 2})
            DR.ForceRolls({20, 20})
            Volley.ForceHits({20, 20})   -- trafienia 2. i 3. strzaly (audyt B3): 20 = zawsze trafia
            U.Osi("ApplyStatus", d, "AT_VREQ_POISON_BURN", 0.0, 1, ctx.char)
            ctx:Wait(STEP_MS, function()
                local p = Volley.Last(d)
                ctx:Check("ST.VOLLEY3.REQ.PLAN", "zadanie AT_VREQ_POISON_BURN -> 2 strzaly", p ~= nil and p.shots == 2, 2, p and p.shots)
                ctx:Check("ST.VOLLEY3.REQ.POISON", "Zatrucie I", U.HasStatus(d, "AT_POISONED_I"), "jest", yn(U.HasStatus(d, "AT_POISONED_I")))
                ctx:Check("ST.VOLLEY3.REQ.BURN", "Rozzarzenie I", U.HasStatus(d, "AT_BURNING_I"), "jest", yn(U.HasStatus(d, "AT_BURNING_I")))
                ctx:Check("ST.VOLLEY3.REQ.CLEAR", "zadanie zdjete z celu", not U.HasStatus(d, "AT_VREQ_POISON_BURN"), "brak", yn(U.HasStatus(d, "AT_VREQ_POISON_BURN")))
                Volley.Force(nil) Volley.ForceHits(nil) DR.ForceRolls(nil)
                ctx:CleanDummy(d) DR.ClearPending()
                nxt()
            end)
        end,
        function(nxt)   -- brak strzelca: bez strzal
            local before = Volley.Stats().noCaster
            local r = Volley.OnRequest(d, "AT_VREQ_BLEED_BURN", nil)
            ctx:Check("ST.VOLLEY3.NO_CASTER", "zadanie bez strzelca: pominiete", r == nil and Volley.Stats().noCaster == before + 1, "nil, +1", ("%s, +%d"):format(s(r), Volley.Stats().noCaster - before))
            ctx:Check("ST.VOLLEY3.OTHER_STATUS", "inny status: brak reakcji", Volley.OnRequest(d, "AT_DREQ_BLEED", ctx.char) == nil, "nil", "plan")
            nxt()
        end,
    }, function() Volley.Force(nil) Volley.ForceHits(nil) DR.ForceRolls(nil) DR.ClearPending() done() end)
end})

-- ---------------------------------------------------------------- live: prawdziwa Salwa (Krwawy zar) w 1 manekina
T.Add("live", {id = "L2.VOLLEY3", name = "Salwa: 3 strzaly w cel, Krwawienie i Rozzarzenie z k20 od 10", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Volley"), timeout = 30000,
    run = function(ctx, done)
        local d
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L2.VOLLEY3", "Salwa", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                ctx:CleanDummy(d) DR.ClearPending() ctx:PrepTricks() ctx:ForceHit()
                Volley.Force({3, 1, 2, 1})
                DR.ForceRolls({20, 20, 20})
                Volley.ForceHits({20, 20})   -- trafienia 2. i 3. strzaly (audyt B3): 20 = zawsze trafia
                -- Kolejka Volley.Force jest globalna i idzie do PIERWSZEGO celu, ktory silnik obsluzy; ctx.dummies trzyma wszystkie manekiny
                -- przebiegu (cache), a strefa Deszczu obejmuje kilka. Raporty 2026-12-11 R2.2: forsowany plan (3 strzaly, Krwawienie+Rozzarzenie)
                -- dostal sasiedni manekin, a d dostal losowy (2 strzaly BURNING,BURNING) = FAIL SHOTS i DOTS (blad testu, Salwa dziala
                -- wg danych: Embers = BLEEDING+BURNING). Szukamy wiec NOWEGO planu 3-strzalowego na dowolnym manekinie i na nim sprawdzamy DoT-y.
                local s0 = Volley.Stats()
                local before = {}
                for _, m in ipairs(ctx.dummies) do before[m] = Volley.Last(m) end
                ctx:Cast("AT_Volley_Embers", d, CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L2.VOLLEY3", "rzut", why) return done() end
                    ctx:Wait(1500, function()
                        local s1 = Volley.Stats()
                        local hit, fresh = nil, 0
                        for _, m in ipairs(ctx.dummies) do
                            local pm = Volley.Last(m)
                            if pm ~= nil and pm ~= before[m] then
                                fresh = fresh + 1
                                if pm.shots == 3 and hit == nil then hit = m end
                            end
                        end
                        local p1 = hit and Volley.Last(hit) or Volley.Last(d)
                        ctx:Check("L2.VOLLEY3.SHOTS", "3 strzaly na cel (wymuszone; kolejke bierze pierwszy cel strefy, inne losuja)", hit ~= nil, "nowy plan 3-strzalowy na jednym z manekinow",
                            ("%d nowych planow, %s (lacznie +%d strzal, %d cel z 3)"):format(fresh, tostring(p1 and p1.shots),
                                s1.shots - s0.shots, s1.shots3 - s0.shots3), "brak planu = pudlo albo zadanie AT_VREQ_* nie doszlo")
                        -- V2 (test 2026-12-04): z Bisem dwa Krwawienia daja od razu II, wiec dowolny poziom rodziny (I-V)
                        local function famOn(fam)
                            for _, st in ipairs((FAMS[fam] or {}).poziomy or {}) do if U.HasStatus(hit or d, st) then return true end end
                            return false
                        end
                        ctx:Check("L2.VOLLEY3.DOTS", "Krwawienie i Rozzarzenie na celu 3-strzalowym (dowolny poziom)", hit ~= nil and famOn("BLEEDING") and famOn("BURNING"),
                            "oba", ("%s/%s"):format(yn(famOn("BLEEDING")), yn(famOn("BURNING"))))
                        Volley.Force(nil) Volley.ForceHits(nil)
                        ctx:Unforce()
                        nxt()
                    end)
                end)
            end,
        }, function() Volley.Force(nil) Volley.ForceHits(nil) DR.ForceRolls(nil) DR.ClearPending() done() end)
    end})

return true
