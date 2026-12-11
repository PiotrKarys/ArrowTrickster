-- Rzut k20 lekkich debuffow i kubek (Mechanics/DebuffRoll.lua, OWNS: DebuffRoll): Rozdanie (4 warianty), CupApply.
-- Przebudowa bez rang 2026-12-04 (zad. 2): kubek tur (I-V / I-II), Bis +2 (Salwa od zad. 3: Tests/Cases/VolleyCases.lua),
-- Lacerating bez zwrotu, M.HasAnyMine / AnyMine ("moj debuff" bez zrodla dla Mocy, Asa i Publicznosci).
-- static: logika rzutu + dane; state: decyzje pakietu z wstrzyknietym RNG (bez gry) i zadanie na manekinie (wymuszony RNG);
-- live (flaky): prawdziwy Lacerating z wymuszonym RNG.
-- Wymuszanie: DR.ForceRolls({k20, ...}) - kolejka zuzywana po kolei, potem prawdziwy RNG (bez wycieku poza test).
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local BAL = R.balance
local DC, VDC = BAL.K20_DEBUFF_DC, BAL.K20_VOLLEY_DC
local A, AB, UP, RS, MX = BAL.CUP_ADD_TURNS, BAL.CUP_ADD_TURNS_BIS, BAL.CUP_LEVEL_UP_TURNS, BAL.CUP_RESET_TURNS, BAL.CUP_MAX_TURNS
local STEP_MS = 500
local CAST_MS = 4000

local s, yn, join, seq = K.s, K.yn, K.join, K.seq

local FAMS = {}
for _, f in ipairs(R.debuffFamilies or {}) do FAMS[f.id] = f end

-- Czas statusu. VERIFY: entity.ServerCharacter.StatusManager.Statuses[i].StatusId / .CurrentLifeTime / .LifeTime
local function statusLife(guid, status)
    local ok, cur, full = pcall(function()
        for _, st in pairs(U.Entity(guid).ServerCharacter.StatusManager.Statuses) do
            if st.StatusId == status then return st.CurrentLifeTime, st.LifeTime end
        end
    end)
    if ok then return cur, full end
    return nil
end

-- ---------------------------------------------------------------- static: rzut (czysta logika)
T.AddSync("static", {id = "S.DROLL2.BOUNDARY", name = "2 x k20: 6/6 porazka, 6/7 sukces, 20/1 sukces, 1/6 porazka", layer = "L2", check = function()
    local r = {DR.Roll({rng = seq({6, 6})}).ok, DR.Roll({rng = seq({6, 7})}).ok, DR.Roll({rng = seq({20, 1})}).ok, DR.Roll({rng = seq({1, 6})}).ok}
    local ok = r[1] == false and r[2] and r[3] and r[4] == false
    return ok and "PASS" or "FAIL", "false,true,true,false", ("%s,%s,%s,%s"):format(s(r[1]), s(r[2]), s(r[3]), s(r[4]))
end})

T.AddSync("static", {id = "S.DROLL2.EXACT_91", name = "2 x k20, sukces od DC: 400 - (DC-1)^2 z 400 par", layer = "L2", check = function()
    local n = 0
    for x = 1, 20 do for y = 1, 20 do
        if DR.Roll({rng = seq({x, y})}).ok then n = n + 1 end
    end end
    local want = 400 - (DC - 1) ^ 2   -- para porazka, gdy oba k20 < DC
    return n == want and "PASS" or "FAIL", s(want), s(n)
end})

T.AddSync("static", {id = "S.DROLL2.EXACT_70", name = "1 x k20 bez ulatwienia (Salwa, B18): sukces od DC = 21 - DC z 20", layer = "L2", check = function()
    local n, bExtra = 0, 0
    for x = 1, 20 do
        local r = DR.Roll({rng = seq({x, 20}), advantage = false})
        if r.ok then n = n + 1 end
        if r.b ~= nil then bExtra = bExtra + 1 end
    end
    return (n == 21 - DC and bExtra == 0) and "PASS" or "FAIL", (21 - DC) .. " sukcesow, 0 drugich kosci", ("%d, %d"):format(n, bExtra)
end})

T.AddSync("static", {id = "S.DROLL2.RNG_RANGE", name = "Ext.Math.Random(1,20): calkowite w [1,20], obie skrajne", layer = "SE", check = function()
    local lo, hi, bad = 99, 0, 0
    for _ = 1, 2000 do
        local v = Ext.Math.Random(1, 20)
        if type(v) ~= "number" or v < 1 or v > 20 or v ~= math.floor(v) then bad = bad + 1
        else
            if v < lo then lo = v end
            if v > hi then hi = v end
        end
    end
    return (bad == 0 and lo == 1 and hi == 20) and "PASS" or "FAIL", "1..20, 0 zlych", ("%d..%d, %d zlych"):format(lo, hi, bad)
end})

-- ---------------------------------------------------------------- static: dane
T.Add("static", {id = "S.DROLL2.DATA", name = "dane rzutu: zadania, rodziny, statusy wyniku 1..20", layer = "L2", run = function(ctx, done)
    for req, ids in pairs(DR.PACKS) do
        K.exists(ctx, "S.DROLL2.REQ." .. req, req)
        for _, id in ipairs(ids) do
            ctx:Check("S.DROLL2.FAM." .. req .. "." .. id, "rodzina " .. id .. " w rejestrze", FAMS[id] ~= nil, "jest", FAMS[id] and "jest" or "brak")
        end
    end
    local missing = {}
    for _, dc in ipairs({DR.DC, R.balance.K20_VOLLEY_DC}) do   -- pojedyncze strzaly Salwy (CupApply dc = K20_VOLLEY_DC)
        for n = 1, DR.DIE do
            local name = DR.ShowStatus({ok = n >= dc, kept = n})
            if name ~= nil and Ext.Stats.Get(name) == nil then missing[#missing + 1] = name end
        end
    end
    ctx:Check("S.DROLL2.SHOW_STATUSES", "status porazki dla 1..20 (DC " .. DR.DC .. " i " .. R.balance.K20_VOLLEY_DC .. ")", #missing == 0, "0 brakow", #missing, join(missing))
    -- SpellSuccess wariantow: zadanie zamiast bezposredniego ApplyStatus debuffa (funktory jako JSON; nieczytelne = SKIP)
    for _, base in ipairs({"AT_Lacerating"}) do
        for _, sp in ipairs((R.spells[base] or {}).warianty or {}) do
            local v, ex = K.field(sp, "SpellSuccess")
            local id = "S.DROLL2.SPELL." .. sp
            if not ex then ctx:Check(id, sp .. " istnieje", false, "istnieje", "brak")
            elseif v == nil or not tostring(v):find("AT_", 1, true) then ctx:Skip(id, sp .. ": zadanie w SpellSuccess", "pole nieczytelne w Ext.Stats (VERIFY)")
            else
                local direct = false
                for _, f in pairs(FAMS) do
                    for _, st in ipairs(f.poziomy or {}) do
                        if tostring(v):find('"' .. st .. '"', 1, true) then direct = true end
                    end
                end
                ctx:Check(id, sp .. ": AT_DREQ_* zamiast ApplyStatus debuffa", tostring(v):find("_DREQ_", 1, true) ~= nil and not direct,
                    "AT_DREQ_*, bez debuffa", direct and "bezposredni debuff" or "brak zadania")
            end
        end
    end
    -- Salwa (zad. 3): zadania AT_VREQ_* i strzaly w Tests/Cases/VolleyCases.lua
    done()
end})

-- Kubek w danych: poziomy rodzin istnieja, DoT I-V, Zguba I-II; usuniete Spowolnienie i Odsloniecie (zad. 2).
T.AddSync("static", {id = "S.DROLL2.CUP.LEVELS", name = "kubek: 5 DoT-ow x 5 poziomow, Zguba 2, Okaleczenie 1, statusy w danych", layer = "L2", check = function()
    local bad = {}
    local want = {BLEEDING = 5, POISONED = 5, BURNING = 5, BANE = 2, CORROSION = 5, SHOCK = 5, MAIMED = 1}   -- pakiet 2
    local n = 0
    for id, f in pairs(FAMS) do
        n = n + 1
        local lv = f.poziomy or {}
        if want[id] ~= #lv then bad[#bad + 1] = id .. ":" .. #lv end
        for _, st in ipairs(lv) do if Ext.Stats.Get(st) == nil then bad[#bad + 1] = st .. "(brak)" end end
    end
    if n ~= 7 then bad[#bad + 1] = "rodzin " .. n end
    for _, st in ipairs({"AT_" .. "SLOWED_I", "AT_" .. "SLOWED_II", "AT_" .. "EXPOSED", "AT_" .. "DREQ_SLOW", "AT_" .. "DREQ_EXPOSE"}) do
        if Ext.Stats.Get(st) ~= nil then bad[#bad + 1] = st .. "(zostal)" end
    end
    return #bad == 0 and "PASS" or "FAIL", "7 rodzin 5/5/5/5/5/2/1, bez Spowolnienia i Odsloniecia", #bad == 0 and "ok" or join(bad)
end})

-- ---------------------------------------------------------------- state: kubek (czysty)
-- {id, poziom, tury, dodaj, maks, oczekiwany poziom, tury, rodzaj}
local CUP = {
    {"NEW", 0, nil, A, 5, 1, A, "new"},
    {"NEW_BIS", 0, nil, AB, 5, 1, AB, "new"},
    {"ADD", 1, 1, A, 5, 1, 1 + A, "add"},
    {"ADD_3", 1, 2, A, 5, 1, 2 + A, "add"},
    {"ADD_4", 1, UP - 1 - A, A, 5, 1, UP - 1, "add"},
    {"UP_AT_5", 1, UP - A, A, 5, 2, RS, "up"},
    {"UP_II_III", 2, UP - A, A, 5, 3, RS, "up"},
    {"UP_IV_V", 4, UP - A, A, 5, 5, RS, "up"},
    {"MAX_ADD", 5, MX - 1 - A, A, 5, 5, MX - 1, "add"},
    {"MAX_4", 5, MX - A, A, 5, 5, MX, "add"},
    {"MAX_CAP", 5, MX, A, 5, 5, MX, "cap"},
    {"BIS_ADD", 1, 1, AB, 5, 1, 1 + AB, "add"},
    {"BIS_ADD_4", 1, UP - 1 - AB, AB, 5, 1, UP - 1, "add"},
    {"BIS_UP", 1, UP - AB, AB, 5, 2, RS, "up"},
    {"BIS_MAX_CAP", 5, MX - 1, AB, 5, 5, MX, "cap"},
    {"BANE_UP", 1, UP - A, A, 2, 2, RS, "up"},
    {"BANE_MAX", 2, MX - A, A, 2, 2, MX, "add"},
    {"BANE_MAX_CAP", 2, MX, A, 2, 2, MX, "cap"},
    {"UNREAD_AS_1", 1, nil, A, 5, 1, 1 + A, "add"},
    {"ZERO_TURNS", 1, 0, A, 5, 1, A, "add"},
}
T.Add("state", {id = "ST.DROLL2.CUP", name = "kubek: tury za nalozenie, skok na progu, maksimum V/II, Bis (wszystko z balansu CUP_*)", layer = "L2", run = function(ctx, done)
    for _, c in ipairs(CUP) do
        local r = DR.Cup(c[2], c[3], c[4], c[5])
        local want = ("%d/%d %s"):format(c[6], c[7], c[8])
        local got = ("%s/%s %s"):format(s(r.level), s(r.turns), s(r.kind))
        ctx:Check("ST.DROLL2.CUP." .. c[1], c[1], want == got, want, got)
    end
    -- sekwencje z czystego celu (bez zmiany tur miedzy nalozeniami): bez Bis I1 I2 I3 I4 II2 II3; z Bis I2 I4 II2 II4 III2 III4
    local function run(add, n, maxL)
        local lv, t, out = 0, nil, {}
        for _ = 1, n do
            local r = DR.Cup(lv, t, add, maxL)
            lv, t = r.level, r.turns
            out[#out + 1] = lv .. ":" .. t
        end
        return table.concat(out, " ")
    end
    -- wzorzec: osobny model kubka liczony z balansu (nowy: poziom 1 na add tur; dalej +add; >= UP: poziom + 1 na RS; maksimum: do MX)
    local function model(add, n, maxL)
        local lv, t, out = 0, nil, {}
        for _ = 1, n do
            if lv == 0 then lv, t = 1, add
            elseif lv >= maxL then t = math.min(t + add, MX)
            elseif t + add >= UP then lv, t = lv + 1, RS
            else t = t + add end
            out[#out + 1] = lv .. ":" .. t
        end
        return out
    end
    local function join_(o, from, to) return table.concat(o, " ", from, to) end
    local a, b = run(A, 6, 5), run(AB, 6, 5)
    local ma, mb = model(A, 6, 5), model(AB, 6, 5)
    ctx:Check("ST.DROLL2.CUP.SEQ", "6 nalozen bez Bis (model z balansu)", a == join_(ma, 1, 6), join_(ma, 1, 6), a)
    ctx:Check("ST.DROLL2.CUP.SEQ_BIS", "6 nalozen z Bis (model z balansu)", b == join_(mb, 1, 6), join_(mb, 1, 6), b)
    local c = run(A, 15, 5)
    local mc = model(A, 15, 5)
    ctx:Check("ST.DROLL2.CUP.SEQ_V", "15 nalozen bez Bis: koniec na maksimum V (model z balansu)", c:sub(-#join_(mc, 14, 15)) == join_(mc, 14, 15),
        "... " .. join_(mc, 14, 15), c)
    done()
end})

-- ---------------------------------------------------------------- state: decyzja pakietu (czysta, bez gry)
-- {id, pakiet, stan celu (id -> {level, turns}), k20 (wymuszone), opts, nalozone (status/tury), utracone, rzut?, k20 uzyte}
local B, P, BU, BN = "BLEEDING", "POISONED", "BURNING", "BANE"
local DECIDE = {
    {"CLEAN_OK",          {B}, {},                          {20, 20}, nil, {"AT_BLEEDING_I/" .. A},  {},                 true},
    {"CLEAN_FAIL",        {B}, {},                          {1, DC - 1},   nil, {},                   {"AT_BLEEDING_I"},  true},
    {"ADD_OK",            {B}, {[B] = {level = 1, turns = 1}}, {3, DC}, nil, {"AT_BLEEDING_I/" .. (1 + A)},  {},                 true},
    {"ADD_FAIL",          {B}, {[B] = {level = 1, turns = 2}}, {DC - 1, DC - 1}, nil, {},                   {"AT_BLEEDING_I"},  true},
    {"UP_OK",             {P}, {[P] = {level = 1, turns = UP - A}}, {DC + 2, DC + 2}, nil, {"AT_POISONED_II/" .. RS}, {},                 true},
    {"UP_FAIL",           {P}, {[P] = {level = 1, turns = UP - A}}, {1, 2}, nil, {},                   {"AT_POISONED_II"}, true},
    {"V_CAP",             {BU}, {[BU] = {level = 5, turns = MX}}, {20, 1}, nil, {"AT_BURNING_V/" .. MX}, {},                 true},
    {"BANE_UP",           {BN}, {[BN] = {level = 1, turns = UP - A}}, {DC + 1, 1}, nil, {"AT_BANE_II/" .. RS},   {},                 true},
    {"BANE_II_ADD",       {BN}, {[BN] = {level = 2, turns = 2}}, {DC + 1, 1}, nil, {"AT_BANE_II/" .. (2 + A)},   {},                 true},
    {"BIS_NEW",           {B}, {},                          {20, 20}, {add = AB}, {"AT_BLEEDING_I/" .. AB}, {},              true},
    {"BIS_UP",            {B}, {[B] = {level = 1, turns = UP - AB}}, {20, 20}, {add = AB}, {"AT_BLEEDING_II/" .. RS}, {},          true},
    {"NOROLL",            {B}, {[B] = {level = 2, turns = 1}}, {},     {noRoll = true}, {"AT_BLEEDING_II/" .. (1 + A)}, {},      false},
    -- Salwa (B18): jeden k20 bez ulatwienia, sukces od DC
    {"VOLLEY_NOADV_OK",   {B}, {},                          {DC},      {advantage = false}, {"AT_BLEEDING_I/" .. A}, {}, true, 1},
    {"VOLLEY_NOADV_FAIL", {B}, {},                          {DC - 1},      {advantage = false}, {}, {"AT_BLEEDING_I"}, true, 1},
    {"VOLLEY_NOADV_BLOCKS_ADV", {B}, {},                    {DC - 2, 20},  {advantage = false}, {}, {"AT_BLEEDING_I"}, true, 1},
    -- pojedyncza strzala Salwy (zad. 3): k20 od K20_VOLLEY_DC bez ulatwienia
    {"DC10_FAIL_9",       {P}, {},                          {VDC - 1},      {advantage = false, dc = VDC}, {}, {"AT_POISONED_I"}, true, 1},
    {"DC10_OK_10",        {P}, {},                          {VDC},     {advantage = false, dc = VDC}, {"AT_POISONED_I/" .. A}, {}, true, 1},
}

T.Add("state", {id = "ST.DROLL2.DECIDE", name = "decyzja pakietu: kubek, porazka bez zmian, Bis, bez rzutu, Salwa (bez gry)", layer = "L2", run = function(ctx, done)
    for _, c in ipairs(DECIDE) do
        local opts = {}
        for k, v in pairs(c[5] or {}) do opts[k] = v end
        local calls = 0
        local rolls = c[4]
        opts.rng = function() calls = calls + 1 return rolls[calls] or 20 end
        local d = DR.Decide(FAMS, c[2], c[3], opts)
        local applied = {}
        for _, it in ipairs(d.items) do if it.applied then applied[#applied + 1] = it.status .. "/" .. it.turns end end
        local want = join(c[6]) .. " | " .. join(c[7]) .. " | rzut " .. s(c[8])
        local got = join(applied) .. " | " .. join(d.lost) .. " | rzut " .. s(d.rolled)
        local wantCalls = c[8] and (c[9] or 2) or 0
        ctx:Check("ST.DROLL2.DECIDE." .. c[1], c[1], want == got and calls == wantCalls, want, got, "k20 uzyte: " .. calls .. " (oczekiwane " .. wantCalls .. ")")
    end
    done()
end})

T.Add("state", {id = "ST.DROLL2.SHOW_NAME", name = "nazwa statusu wyniku", layer = "L2", run = function(ctx, done)
    local a, b, c = DR.ShowStatus({ok = true, kept = DR.DIE}), DR.ShowStatus({ok = false, kept = DR.DC - 1}), DR.ShowStatus({ok = true, kept = DR.DC})
    ctx:Check("ST.DROLL2.SHOW_NAME", "sukces bez napisu, porazka AT_DROLL_FAIL (Odparte)", a == nil and b == "AT_DROLL_FAIL" and c == nil,
        "nil,AT_DROLL_FAIL,nil", s(a) .. "," .. s(b) .. "," .. s(c))
    done()
end})

T.Add("state", {id = "ST.DROLL2.FORCE", name = "wymuszone k20: kolejka zuzyta, potem RNG", layer = "L2", run = function(ctx, done)
    DR.SetRng(function() return 11 end)   -- "prawdziwy" RNG w tym tescie
    DR.ForceRolls({1, 2, 30})
    local r1 = DR.Roll()
    local left = DR.ForcedLeft()
    local r2 = DR.Roll()
    DR.SetRng(nil) DR.ForceRolls(nil)
    local ok = r1.a == 1 and r1.b == 2 and not r1.ok and left == 1 and r2.a == 20 and r2.b == 11 and r2.ok
    ctx:Check("ST.DROLL2.FORCE", "1/2 porazka, potem 20 (przyciete z 30) i RNG 11", ok, "1,2,false,1 | 20,11,true",
        ("%d,%d,%s,%d | %d,%d,%s"):format(r1.a, r1.b, s(r1.ok), left, r2.a, r2.b, s(r2.ok)))
    done()
end})

-- "Moj debuff" (D8): jedno zrodlo prawdy dla Mocy, Asa w rekawie i Publicznosci (DebuffRoll.AnyMine / HasAnyMine)
T.Add("state", {id = "ST.DROLL2.ANYMINE", name = "moj debuff: lista z rejestru (29 statusow), wyjatki, pierwszy znaleziony", layer = "L3", run = function(ctx, done)
    local mine = R.myDebuffs or {}
    ctx:Check("ST.DROLL2.ANYMINE.LIST", "rejestr: 5 DoT-ow x 5 + Zguba x 2 + Okaleczenie + AT_PRONE = 29", #mine == 29, 29, #mine)
    for _, st in ipairs({"AT_BLEEDING_I", "AT_BLEEDING_V", "AT_POISONED_III", "AT_BURNING_II", "AT_BANE_I", "AT_BANE_II", "AT_PRONE"}) do
        local ok, found = DR.AnyMine(mine, function(x) return x == st end)
        ctx:Check("ST.DROLL2.ANYMINE.HAS." .. st, st .. " liczy sie", ok and found == st, st, s(found))
    end
    for _, st in ipairs({"AT_TEMPO_ATTACKED", "AT_ACE_MARK", "AT_SPLIT_VISITED", "AT_DROLL_FAIL", "AT_" .. "SLOWED_I", "AT_" .. "EXPOSED"}) do
        local ok = DR.AnyMine(mine, function(x) return x == st end)
        ctx:Check("ST.DROLL2.ANYMINE.NOT." .. st, st .. " nie liczy sie", not ok, "nie", s(ok))
    end
    local none = DR.AnyMine(mine, function() return false end)
    ctx:Check("ST.DROLL2.ANYMINE.NONE", "bez statusow: false", none == false, "false", s(none))
    done()
end})

-- "Moj debuff" bez zrodla (decyzja autora 2026-12-04): HasAnyMine / HasMine nie pytaja o U.StatusSource.
T.Add("state", {id = "ST.DROLL2.NO_SOURCE", name = "moj debuff bez sprawdzania zrodla statusu", layer = "L3", run = function(ctx, done)
    local oldSrc, oldHas = U.StatusSource, U.HasStatus
    local asked = 0
    U.StatusSource = function() asked = asked + 1 return "00000000-obcy" end
    U.HasStatus = function(_, st) return st == "AT_BURNING_IV" end
    local ok1, res1, st1 = pcall(DR.HasAnyMine, "cel", "strzelec")
    local ok2, res2 = pcall(DR.HasMine, "cel", "strzelec", "AT_BURNING_IV")
    U.StatusSource, U.HasStatus = oldSrc, oldHas
    ctx:Check("ST.DROLL2.NO_SOURCE.ANY", "status obcego zrodla liczy sie (HasAnyMine)", ok1 and res1 == true and st1 == "AT_BURNING_IV", "true AT_BURNING_IV",
        s(res1) .. " " .. s(st1))
    ctx:Check("ST.DROLL2.NO_SOURCE.ONE", "HasMine bez zrodla", ok2 and res2 == true, "true", s(res2))
    ctx:Check("ST.DROLL2.NO_SOURCE.NOT_ASKED", "U.StatusSource nie wolany", asked == 0, 0, asked)
    done()
end})

-- ---------------------------------------------------------------- state: zadanie na manekinie (gra)
-- AT_DREQ_* nakladane przez Osi.ApplyStatus (czas 0, zrodlo = postac), RNG wymuszony. Kubek: I na M.ADD tur (Bis 2), +tura,
-- skok przy 5 na 2 tury, maksimum 4 tury; porazka bez zmian. Pamiec kubka czyszczona przed recznym nalozeniem (DR.ClearPending).
T.Add("state", {id = "ST.DROLL2.REQUEST", name = "zadanie AT_DREQ_*: kubek (I, +tura, skok, maksimum), porazka bez zmian",
    layer = "L2", needsAT = true, timeout = 30000, run = function(ctx, done)
    local d
    local add = DR.AddFor(ctx.char)
    local function req(status) U.Osi("ApplyStatus", d, status, 0.0, 1, ctx.char) end
    local function life(st)
        local _, full = statusLife(d, st)
        return full
    end
    local function checkTurns(id, st, turns)
        local full = life(st)
        if full == nil then ctx:Skip(id, st .. " na " .. turns .. " tur", "LifeTime nieczytelne (VERIFY)")
        else ctx:Check(id, st .. " na " .. turns .. " tur", full == turns * 6 or full == turns, turns * 6 .. " (s) albo " .. turns, s(full)) end
    end
    T.Seq(ctx, {
        function(nxt) ctx:Dummies(1, function(list, why)
            if not list then ctx:Skip("ST.DROLL2.REQUEST", "zadanie", why) return done() end
            d = list[1] ctx:CleanDummy(d) DR.ClearPending() nxt() end) end,
        function(nxt)   -- czysty cel, sukces -> I na `add` tur
            DR.ForceRolls({20, 20}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                local last = DR.Last(d)
                ctx:Check("ST.DROLL2.EVENT", "StatusApplied dla zadania z czasem 0 (F13)", last ~= nil and last.why == "AT_DREQ_BLEED",
                    "decyzja AT_DREQ_BLEED", last and s(last.why) or "brak", "brak = plan B: czas 1 w danych")
                ctx:Check("ST.DROLL2.OK_I", "sukces: AT_BLEEDING_I", U.HasStatus(d, "AT_BLEEDING_I"), "jest", yn(U.HasStatus(d, "AT_BLEEDING_I")))
                ctx:Check("ST.DROLL2.SHOW", "sukces: bez napisu wyniku (napis daje debuff)", last ~= nil and last.show == nil, "nil", last and s(last.show) or "-")
                checkTurns("ST.DROLL2.DURATION", "AT_BLEEDING_I", add)
                ctx.drLife = statusLife(d, "AT_BLEEDING_I")
                nxt()
            end)
        end,
        function(nxt)   -- porazka -> bez zmian (bez odswiezenia czasu)
            DR.ForceRolls({1, DR.DC - 1}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                local hasI, hasII = U.HasStatus(d, "AT_BLEEDING_I"), U.HasStatus(d, "AT_BLEEDING_II")
                ctx:Check("ST.DROLL2.FAIL_I_STAYS", "porazka: I zostaje, bez II", hasI and not hasII, "I, bez II",
                    ("I %s, II %s"):format(s(hasI), s(hasII)))
                local cur = statusLife(d, "AT_BLEEDING_I")
                if cur == nil or ctx.drLife == nil then ctx:Skip("ST.DROLL2.FAIL_NO_REFRESH", "bez odswiezenia czasu", "CurrentLifeTime nieczytelne (VERIFY)")
                else ctx:Check("ST.DROLL2.FAIL_NO_REFRESH", "porazka: czas I nie odswiezony", cur <= ctx.drLife + 0.01, "<= " .. s(ctx.drLife), s(cur)) end
                local last = DR.Last(d)
                ctx:Check("ST.DROLL2.SHOW_FAIL", "porazka: AT_DROLL_FAIL", last ~= nil and last.show == "AT_DROLL_FAIL", "AT_DROLL_FAIL", last and s(last.show) or "-")
                nxt()
            end)
        end,
        function(nxt)   -- I z 3 turami (recznie), sukces -> II na 2 tury bez I
            ctx:CleanDummy(d) DR.ClearPending() ctx:Apply(d, "AT_BLEEDING_I", 3)
            DR.ForceRolls({DR.DC, 1}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                ctx:Check("ST.DROLL2.UP", "4 tury: I -> II", U.HasStatus(d, "AT_BLEEDING_II") and not U.HasStatus(d, "AT_BLEEDING_I"),
                    "II bez I", ("II %s, I %s"):format(s(U.HasStatus(d, "AT_BLEEDING_II")), s(U.HasStatus(d, "AT_BLEEDING_I"))))
                checkTurns("ST.DROLL2.UP.TURNS", "AT_BLEEDING_II", 2)
                nxt()
            end)
        end,
        function(nxt)   -- II (2 tury) + sukces -> II na 2 + add (bez Bis 3; z Bis skok na III)
            DR.ForceRolls({20, 20}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                local c = DR.Cup(2, 2, add, 5)
                local st = FAMS.BLEEDING.poziomy[c.level]
                ctx:Check("ST.DROLL2.ADD", "kolejne nalozenie: " .. st .. " (" .. c.turns .. ")", U.HasStatus(d, st), st, yn(U.HasStatus(d, st)))
                checkTurns("ST.DROLL2.ADD.TURNS", st, c.turns)
                nxt()
            end)
        end,
        function(nxt)   -- maksimum: V na 4 tury + sukces -> V na 4 tury
            ctx:CleanDummy(d) DR.ClearPending() ctx:Apply(d, "AT_BURNING_V", BAL.CUP_MAX_TURNS)
            DR.ForceRolls({20, 20}) req("AT_DREQ_BURN")
            ctx:Wait(STEP_MS, function()
                local last = DR.Last(d)
                local it = last and last.items and last.items[1]
                ctx:Check("ST.DROLL2.MAX", "V: zostaje V, maks. CUP_MAX_TURNS tur", U.HasStatus(d, "AT_BURNING_V") and it ~= nil and it.kind == "cap",
                    "V, cap", yn(U.HasStatus(d, "AT_BURNING_V")) .. ", " .. s(it and it.kind))
                checkTurns("ST.DROLL2.MAX.TURNS", "AT_BURNING_V", BAL.CUP_MAX_TURNS)
                ctx:CleanDummy(d) DR.ClearPending()
                nxt()
            end)
        end,
        function(nxt)   -- czysty cel, porazka -> nic
            DR.ForceRolls({1, 1}) req("AT_DREQ_POISON")
            ctx:Wait(STEP_MS, function()
                ctx:Check("ST.DROLL2.FAIL_CLEAN", "porazka na czystym celu: brak Zatrucia", not U.HasStatus(d, "AT_POISONED_I"), "brak", yn(U.HasStatus(d, "AT_POISONED_I")))
                ctx:CleanDummy(d) DR.ClearPending()
                nxt()
            end)
        end,
    }, function() DR.ForceRolls(nil) DR.SetRng(nil) DR.ClearPending() done() end)
end})

-- ---------------------------------------------------------------- live: Lacerating z wymuszonym rzutem
-- Uzupelnia L2.LACERATING (tam sukces wymuszony): porazka na czystym celu, porazka przy I, sukces przy I z 3 turami = II.
T.Add("live", {id = "L2.DROLL2.LACERATING", name = "Lacerating: porazka rzutu (czysty cel, przy I), skok I -> II", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Lacerating"), timeout = 40000,
    run = function(ctx, done)
        local d, a
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L2.DROLL2.LACERATING", "Lacerating", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)   -- czysty cel, porazka: koszt bez zwrotu, brak debuffa, wynik FAIL
                ctx:CleanDummy(d) DR.ClearPending() ctx:PrepTricks() ctx:ForceHit() a = ctx:Tricks()
                DR.ForceRolls({2, 3})
                ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L2.DROLL2.LACERATING", "rzut", why) return done() end
                    local last = DR.Last(d)
                    ctx:CheckTricks("L2.DROLL2.FAIL_CLEAN.TRICKS", "porazka: sam koszt, bez zwrotu", ctx:Tricks() == a - BAL.COST_LACERATING, a - BAL.COST_LACERATING, ctx:Tricks())
                    ctx:Check("L2.DROLL2.FAIL_CLEAN.NO_DEBUFF", "porazka: brak Krwawienia", not U.HasStatus(d, "AT_BLEEDING_I"), "brak", yn(U.HasStatus(d, "AT_BLEEDING_I")))
                    ctx:Check("L2.DROLL2.FAIL_CLEAN.SHOW", "porazka: AT_DROLL_FAIL", last ~= nil and last.show == "AT_DROLL_FAIL", "AT_DROLL_FAIL",
                        last and s(last.show) or "brak decyzji (zadanie nie doszlo?)")
                    nxt()
                end)
            end,
            function(nxt)   -- cel z I (3 tury), porazka: bez zwrotu (koszt 1), I zostaje, bez II
                DR.ClearPending() ctx:Apply(d, "AT_BLEEDING_I", 3) ctx:PrepTricks() a = ctx:Tricks()
                DR.ForceRolls({DR.DC - 1, 1})
                ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function()
                    ctx:CheckTricks("L2.DROLL2.FAIL_PROMOTE.COST", "debuff sprzed strzalu, porazka: sam koszt, bez zwrotu", ctx:Tricks() == a - BAL.COST_LACERATING, a - BAL.COST_LACERATING, ctx:Tricks())
                    ctx:Check("L2.DROLL2.FAIL_PROMOTE.I_STAYS", "porazka: I zostaje, bez II", U.HasStatus(d, "AT_BLEEDING_I") and not U.HasStatus(d, "AT_BLEEDING_II"),
                        "I bez II", ("I %s, II %s"):format(s(U.HasStatus(d, "AT_BLEEDING_I")), s(U.HasStatus(d, "AT_BLEEDING_II"))))
                    nxt()
                end)
            end,
            function(nxt)   -- sukces: I (3 tury, zwykle 2-3 po turze) + 1 -> przy 4 II; mniej = I z +1 (kubek)
                DR.ClearPending() ctx:Apply(d, "AT_BLEEDING_I", 3) ctx:PrepTricks()
                DR.ForceRolls({19, 4})
                ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function()
                    ctx:Check("L2.DROLL2.OK_PROMOTE", "sukces przy I z 3 turami: II", U.HasStatus(d, "AT_BLEEDING_II") and not U.HasStatus(d, "AT_BLEEDING_I"),
                        "II bez I", ("II %s, I %s"):format(s(U.HasStatus(d, "AT_BLEEDING_II")), s(U.HasStatus(d, "AT_BLEEDING_I"))))
                    ctx:Unforce()
                    nxt()
                end)
            end,
        }, function() DR.ForceRolls(nil) DR.ClearPending() done() end)
    end})

-- Salwa (zad. 3, 2026-12-04): Tests/Cases/VolleyCases.lua (L2.VOLLEY3.*).


-- W7a (plan naprawczy 2026-12-05): przeliczenie czasu statusu z Ext.Entity na tury w gore (jak Osiris / portret)
T.AddSync("static", {id = "S.DROLL.SEC_TO_TURNS", name = "Ext.Entity: sekundy -> tury w gore (8,9 s z 12 s = 2, 6 s = 1, 12 s = 2, -1 = bez konca)", layer = "L2", check = function()
    local got = table.concat({tostring(DR.SecToTurns(8.9, 12)), tostring(DR.SecToTurns(6, 12)), tostring(DR.SecToTurns(12, 12)),
        tostring(DR.SecToTurns(0.5, 12)), tostring(DR.SecToTurns(-1, 12)), tostring(DR.SecToTurns(1.4, 2)), tostring(DR.SecToTurns(nil, 12))}, ",")
    local want = "2,1,2,1,-1,2,nil"
    return got == want and "PASS" or "FAIL", want, got
end})


-- W2 (plan naprawczy 2026-12-05): wpis wyniku rzutu w dzienniku - nazwa statusu z liczba k20, wpisy w danych dla kazdego wyniku.
-- P7 faza A (2026-12-08): wpis wylaczony (M.LOG_ROLL = false), wiec test pilnuje WYLACZNIKA i kompletow danych na faze B
-- (statusy i loca zostaja; faza B = decyzja autora o usunieciu).
T.AddSync("static", {id = "S.DROLL.LOG", name = "faza A: wpis k20 wylaczony (LOG_ROLL false); dane AT_DROLL_OK_nn/FAIL_nn kompletne na faze B", layer = "L2", check = function()
    local miss = {}
    for k = 1, 20 do
        for _, dc in ipairs({DR.DC, R.balance.K20_VOLLEY_DC}) do
            local n = DR.LogStatus({kept = k, ok = k >= dc})
            if Ext.Stats.Get(n) == nil then miss[#miss + 1] = n end
        end
    end
    local f = (Ext.Stats.Get(DR.LogStatus({kept = 14, ok = true})) or {}).StatusPropertyFlags
    local txt = type(f) == "table" and table.concat(f, ";") or tostring(f)
    local ok = DR.LOG_ROLL == false and #miss == 0 and txt:find("DisableOverhead", 1, true) and not txt:find("DisableCombatlog", 1, true)
    return ok and "PASS" or "FAIL", "LOG_ROLL false, komplet, DisableOverhead, bez DisableCombatlog",
        ("LOG_ROLL %s, brak %s, flagi %s"):format(s(DR.LOG_ROLL), table.concat(miss, "/"), txt)
end})

return true
