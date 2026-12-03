-- Rzut k20 lekkich debuffow (Mechanics/DebuffRoll.lua, OWNS: DebuffRoll): Lacerating (6 wariantow) i Salwa (zestawy). Przeniesione
-- ze starej klasy (DebuffRoll.lua + DebuffRoll_Volley.lua) wg v4: Salwa jeden k20 bez ulatwienia (B18), ponowne II bez rzutu,
-- Lacerating bez zwrotu, M.HasAnyMine / AnyMine ("moj debuff" dla Mocy, Asa i Publicznosci).
-- static: logika rzutu + dane; state: decyzje pakietu z wstrzyknietym RNG (bez gry) i zadanie na manekinie (wymuszony RNG);
-- live (flaky): prawdziwy Lacerating i Salwa z wymuszonym RNG.
-- Wymuszanie: DR.ForceRolls({k20, ...}) - kolejka zuzywana po kolei, potem prawdziwy RNG (bez wycieku poza test).
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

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

T.AddSync("static", {id = "S.DROLL2.EXACT_91", name = "2 x k20, sukces od 7: 364/400 par = 91%", layer = "L2", check = function()
    local n = 0
    for x = 1, 20 do for y = 1, 20 do
        if DR.Roll({rng = seq({x, y})}).ok then n = n + 1 end
    end end
    return n == 364 and "PASS" or "FAIL", "364", s(n)
end})

T.AddSync("static", {id = "S.DROLL2.EXACT_70", name = "1 x k20 bez ulatwienia (Salwa, B18): sukces od 7 = 14/20 = 70%", layer = "L2", check = function()
    local n, bExtra = 0, 0
    for x = 1, 20 do
        local r = DR.Roll({rng = seq({x, 20}), advantage = false})
        if r.ok then n = n + 1 end
        if r.b ~= nil then bExtra = bExtra + 1 end
    end
    return (n == 14 and bExtra == 0) and "PASS" or "FAIL", "14 sukcesow, 0 drugich kosci", ("%d, %d"):format(n, bExtra)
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

T.AddSync("static", {id = "S.DROLL2.NO_ADVANTAGE_SET", name = "Salwa bez ulatwienia (B18): 3 zestawy; Lacerating z ulatwieniem", layer = "L2", check = function()
    local want = {"AT_DREQ_BLOODMIST", "AT_DREQ_ROT", "AT_DREQ_EMBERBANE"}
    local bad = {}
    for _, r in ipairs(want) do if DR.NO_ADVANTAGE[r] ~= true then bad[#bad + 1] = r end end
    if DR.NO_ADVANTAGE.AT_DREQ_BLEED ~= nil then bad[#bad + 1] = "BLEED z ulatwieniem?" end
    return #bad == 0 and "PASS" or "FAIL", "3 zestawy bez ulatwienia", #bad == 0 and "ok" or table.concat(bad, ",")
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
    for n = 1, DR.DIE do
        local name = DR.ShowStatus({ok = n >= DR.DC, kept = n})
        if Ext.Stats.Get(name) == nil then missing[#missing + 1] = name end
    end
    ctx:Check("S.DROLL2.SHOW_STATUSES", "statusy wyniku dla 1..20 (DC " .. DR.DC .. ")", #missing == 0, "0 brakow", #missing, join(missing))
    -- SpellSuccess wariantow: zadanie zamiast bezposredniego ApplyStatus debuffa (funktory jako JSON; nieczytelne = SKIP)
    for _, base in ipairs({"AT_Lacerating", "AT_Lacerating_II", "AT_Lacerating_III"}) do
        for _, sp in ipairs((R.spells[base] or {}).warianty or {}) do
            local v, ex = K.field(sp, "SpellSuccess")
            local id = "S.DROLL2.SPELL." .. sp
            if not ex then ctx:Check(id, sp .. " istnieje", false, "istnieje", "brak")
            elseif v == nil or not tostring(v):find("AT_", 1, true) then ctx:Skip(id, sp .. ": zadanie w SpellSuccess", "pole nieczytelne w Ext.Stats (VERIFY)")
            else
                local direct = false
                for _, f in pairs(FAMS) do
                    if tostring(v):find('"' .. f.I .. '"', 1, true) or (f.II and tostring(v):find('"' .. f.II .. '"', 1, true)) then direct = true end
                end
                ctx:Check(id, sp .. ": AT_DREQ_* zamiast ApplyStatus debuffa", tostring(v):find("_DREQ_", 1, true) ~= nil and not direct,
                    "AT_DREQ_*, bez debuffa", direct and "bezposredni debuff" or "brak zadania")
            end
        end
    end
    -- Salwa: zadania zestawow
    for _, c in ipairs({{"AT_Volley_BloodMist", "AT_DREQ_BLOODMIST"}, {"AT_Volley_Rot", "AT_DREQ_ROT"}, {"AT_Volley_III_EmbersBane", "AT_DREQ_EMBERBANE"}}) do
        ctx:Check("S.DROLL2.VOLLEY.PACK." .. c[2], c[2] .. " ma pakiet i status", Ext.Stats.Get(c[2]) ~= nil and DR.PACKS[c[2]] ~= nil, "status + pakiet", "brak")
        local v, ex = K.field(c[1], "SpellSuccess")
        local id = "S.DROLL2.VOLLEY.SPELL." .. c[1]
        if not ex then ctx:Check(id, c[1] .. " istnieje", false, "istnieje", "brak")
        elseif v == nil or not tostring(v):find("AT_", 1, true) then ctx:Skip(id, c[1] .. ": zadanie", "pole nieczytelne w Ext.Stats (VERIFY)")
        else ctx:Check(id, c[1] .. ": zadanie " .. c[2], tostring(v):find(c[2], 1, true) ~= nil, c[2], tostring(v):sub(1, 200)) end
    end
    done()
end})

-- ---------------------------------------------------------------- state: decyzja pakietu (czysta, bez gry)
-- {id, pakiet, stan celu (id -> {I, II}), k20 (wymuszone), opts, oczekiwane nalozone, oczekiwane utracone, rzut?}
local B, P, E, S, BN = "BLEEDING", "POISONED", "EXPOSED", "SLOWED", "BANE"
local DECIDE = {
    {"CLEAN_OK",          {B}, {},                    {20, 20}, nil, {"AT_BLEEDING_I"},  {},                 true},
    {"CLEAN_FAIL",        {B}, {},                    {1, 6},   nil, {},                 {"AT_BLEEDING_I"},  true},
    {"PROMOTE_OK",        {B}, {[B] = {I = true}},    {3, 7},   nil, {"AT_BLEEDING_II"}, {},                 true},
    {"PROMOTE_FAIL_I_STAYS", {B}, {[B] = {I = true}}, {6, 6},   nil, {},                 {"AT_BLEEDING_II"}, true},
    {"II_REFRESH_OK",     {B}, {[B] = {II = true}},   {20, 1},  {iiRefreshRolls = true}, {"AT_BLEEDING_II"}, {},                 true},
    {"II_REFRESH_FAIL",   {B}, {[B] = {II = true}},   {2, 2},   {iiRefreshRolls = true}, {},                 {"AT_BLEEDING_II"}, true},
    {"II_REFRESH_DEFAULT", {B}, {[B] = {II = true}},  {1, 1},   nil, {"AT_BLEEDING_II"}, {}, false},   -- P2.5: domyslnie bez rzutu
    {"II_REFRESH_NOROLL", {B}, {[B] = {II = true}},   {1, 1},   {iiRefreshRolls = false}, {"AT_BLEEDING_II"}, {}, false},
    {"EXPOSE_NEW_OK",     {E}, {},                    {7, 1},   nil, {"AT_EXPOSED"},     {},                 true},
    {"EXPOSE_NEW_FAIL",   {E}, {},                    {1, 1},   nil, {},                 {"AT_EXPOSED"},     true},
    {"EXPOSE_REAPPLY_NOROLL", {E}, {[E] = {I = true}}, {1, 1},  nil, {"AT_EXPOSED"},     {},                 false},
    {"LAC_II_PROMOTE",    {P}, {},                    {9, 9},   {promote = function() return true end}, {"AT_POISONED_II"}, {}, true},
    {"PACK_OK",           {B, S}, {[S] = {I = true}}, {15, 4},  nil, {"AT_BLEEDING_I", "AT_SLOWED_II"}, {}, true},
    {"PACK_FAIL_ALL",     {B, S}, {[S] = {I = true}}, {4, 5},   nil, {}, {"AT_BLEEDING_I", "AT_SLOWED_II"}, true},
    {"ROT_FAIL_EXPOSE_LOST", {P, E}, {[E] = {I = true}}, {1, 2}, {freeSurvivesFail = false}, {}, {"AT_POISONED_I", "AT_EXPOSED"}, true},
    {"ROT_FAIL_EXPOSE_KEPT", {P, E}, {[E] = {I = true}}, {1, 2}, {freeSurvivesFail = true}, {"AT_EXPOSED"}, {"AT_POISONED_I"}, true},
    {"ROT_ONLY_FREE",     {E}, {[E] = {I = true}},    {},       nil, {"AT_EXPOSED"},     {},                 false},
    -- Salwa (B18): jeden k20 bez ulatwienia, sukces od 7
    {"VOLLEY_NOADV_OK",   {B, S}, {},                 {7},      {advantage = false}, {"AT_BLEEDING_I", "AT_SLOWED_I"}, {}, true, 1},
    {"VOLLEY_NOADV_FAIL", {B, S}, {},                 {6},      {advantage = false}, {}, {"AT_BLEEDING_I", "AT_SLOWED_I"}, true, 1},
    {"VOLLEY_NOADV_BLOCKS_ADV", {B, S}, {},           {5, 18},  {advantage = false}, {}, {"AT_BLEEDING_I", "AT_SLOWED_I"}, true, 1},
    {"VOLLEY_EMBERBANE",  {"BURNING", BN}, {},        {10},     {advantage = false}, {"AT_BURNING_I", "AT_BANE_I"}, {}, true, 1},
}

T.Add("state", {id = "ST.DROLL2.DECIDE", name = "decyzja pakietu: I, II, porazka, Odsloniecie, zestaw, Salwa (bez gry)", layer = "L2", run = function(ctx, done)
    for _, c in ipairs(DECIDE) do
        local opts = {}
        for k, v in pairs(c[5] or {}) do opts[k] = v end
        local calls = 0
        local rolls = c[4]
        opts.rng = function() calls = calls + 1 return rolls[calls] or 20 end
        local d = DR.Decide(FAMS, c[2], c[3], opts)
        local want = join(c[6]) .. " | " .. join(c[7]) .. " | rzut " .. s(c[8])
        local got = join(d.apply) .. " | " .. join(d.lost) .. " | rzut " .. s(d.rolled)
        local wantCalls = c[8] and (c[9] or 2) or 0
        ctx:Check("ST.DROLL2.DECIDE." .. c[1], c[1], want == got and calls == wantCalls, want, got, "k20 uzyte: " .. calls .. " (oczekiwane " .. wantCalls .. ")")
    end
    done()
end})

T.Add("state", {id = "ST.DROLL2.SHOW_NAME", name = "nazwa statusu wyniku", layer = "L2", run = function(ctx, done)
    local a, b, c = DR.ShowStatus({ok = true, kept = 14}), DR.ShowStatus({ok = false, kept = 4}), DR.ShowStatus({ok = true, kept = 7})
    ctx:Check("ST.DROLL2.SHOW_NAME", "OK_14, FAIL_04, OK_07", a == "AT_DROLL_OK_14" and b == "AT_DROLL_FAIL_04" and c == "AT_DROLL_OK_07",
        "AT_DROLL_OK_14,AT_DROLL_FAIL_04,AT_DROLL_OK_07", a .. "," .. b .. "," .. c)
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
T.Add("state", {id = "ST.DROLL2.ANYMINE", name = "moj debuff: lista z rejestru (12 statusow), wyjatki, pierwszy znaleziony", layer = "L3", run = function(ctx, done)
    local mine = R.myDebuffs or {}
    ctx:Check("ST.DROLL2.ANYMINE.LIST", "rejestr: 6 rodzin I/II + AT_PRONE = 12", #mine == 12, 12, #mine)
    for _, st in ipairs({"AT_BLEEDING_I", "AT_BLEEDING_II", "AT_POISONED_I", "AT_BURNING_II", "AT_BANE_I", "AT_SLOWED_II", "AT_EXPOSED", "AT_PRONE"}) do
        local ok, found = DR.AnyMine(mine, function(x) return x == st end)
        ctx:Check("ST.DROLL2.ANYMINE.HAS." .. st, st .. " liczy sie", ok and found == st, st, s(found))
    end
    for _, st in ipairs({"AT_TEMPO_ATTACKED", "AT_ACE_MARK", "AT_SPLIT_VISITED", "AT_DROLL_OK_20"}) do
        local ok = DR.AnyMine(mine, function(x) return x == st end)
        ctx:Check("ST.DROLL2.ANYMINE.NOT." .. st, st .. " nie liczy sie", not ok, "nie", s(ok))
    end
    local none = DR.AnyMine(mine, function() return false end)
    ctx:Check("ST.DROLL2.ANYMINE.NONE", "bez statusow: false", none == false, "false", s(none))
    done()
end})

-- ---------------------------------------------------------------- state: zadanie na manekinie (gra)
-- AT_DREQ_* nakladane przez Osi.ApplyStatus (czas 0, zrodlo = postac), RNG wymuszony. Rozstrzyga przy okazji:
-- F13 (StatusApplied dla czasu 0), F11 (zrodlo i czas 12 s = 2 tury), brak odswiezenia I przy porazce.
T.Add("state", {id = "ST.DROLL2.REQUEST", name = "zadanie AT_DREQ_*: sukces I, II, porazka bez zmian, Odsloniecie bez rzutu",
    layer = "L2", needsAT = true, timeout = 25000, run = function(ctx, done)
    local d
    local function req(status) U.Osi("ApplyStatus", d, status, 0.0, 1, ctx.char) end
    T.Seq(ctx, {
        function(nxt) ctx:Dummies(1, function(list, why)
            if not list then ctx:Skip("ST.DROLL2.REQUEST", "zadanie", why) return done() end
            d = list[1] ctx:CleanDummy(d) nxt() end) end,
        function(nxt)   -- czysty cel, sukces -> I ze zrodlem = postac, czas 2 tury
            DR.ForceRolls({20, 20}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                local last = DR.Last(d)
                ctx:Check("ST.DROLL2.EVENT", "StatusApplied dla zadania z czasem 0 (F13)", last ~= nil and last.why == "AT_DREQ_BLEED",
                    "decyzja AT_DREQ_BLEED", last and s(last.why) or "brak", "brak = plan B: czas 1 w danych")
                ctx:Check("ST.DROLL2.OK_I", "sukces: AT_BLEEDING_I", U.HasStatus(d, "AT_BLEEDING_I"), "jest", yn(U.HasStatus(d, "AT_BLEEDING_I")))
                local src = U.StatusSource(d, "AT_BLEEDING_I")
                if src == nil then ctx:Skip("ST.DROLL2.SOURCE", "zrodlo = postac", "zrodlo nieczytelne (VERIFY StatusManager)")
                else ctx:Check("ST.DROLL2.SOURCE", "zrodlo = postac", U.Guid(src) == U.Guid(ctx.char), U.Guid(ctx.char), U.Guid(src)) end
                ctx:Check("ST.DROLL2.SHOW", "wynik: AT_DROLL_OK_20", last ~= nil and last.show == "AT_DROLL_OK_20", "AT_DROLL_OK_20", last and s(last.show) or "-")
                local cur, full = statusLife(d, "AT_BLEEDING_I")
                if full == nil then ctx:Skip("ST.DROLL2.DURATION", "czas 2 tury", "LifeTime nieczytelne (VERIFY)")
                else
                    -- Dlugi pokaz (wybor B): 3 tury od razu
                    local turns = U.HasPassive(ctx.char, DR.LONG_SHOW_PASSIVE) and 3 or 2
                    ctx:Check("ST.DROLL2.DURATION", "czas I = " .. turns .. " tury", full == turns * 6 or full == turns, turns * 6 .. " (s) albo " .. turns .. " (tury)",
                        s(full), "biezacy " .. s(cur))
                end
                ctx.drLife = cur
                nxt()
            end)
        end,
        function(nxt)   -- cel z moim I, porazka -> I zostaje, bez II, bez odswiezenia czasu
            DR.ForceRolls({1, 6}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                local hasI, hasII = U.HasStatus(d, "AT_BLEEDING_I"), U.HasStatus(d, "AT_BLEEDING_II")
                ctx:Check("ST.DROLL2.FAIL_I_STAYS", "porazka I -> II: I zostaje, bez II", hasI and not hasII, "I, bez II",
                    ("I %s, II %s"):format(s(hasI), s(hasII)))
                local cur = statusLife(d, "AT_BLEEDING_I")
                if cur == nil or ctx.drLife == nil then ctx:Skip("ST.DROLL2.FAIL_NO_REFRESH", "bez odswiezenia czasu", "CurrentLifeTime nieczytelne (VERIFY)")
                elseif U.HasPassive(ctx.char, DR.LACERATING_III_PASSIVE) then
                    -- Lacerating III (poz. 11): po zadaniu Laceratinga moje debuffy +1 tura (6 s), takze przy porazce k20
                    ctx:Check("ST.DROLL2.FAIL_NO_REFRESH", "porazka (ranga III): czas I tylko +1 tura", math.abs(cur - (ctx.drLife + 6)) <= 1.0,
                        "~" .. s(ctx.drLife + 6), s(cur))
                else ctx:Check("ST.DROLL2.FAIL_NO_REFRESH", "porazka: czas I nie odswiezony", cur <= ctx.drLife + 0.01, "<= " .. s(ctx.drLife), s(cur)) end
                local last = DR.Last(d)
                ctx:Check("ST.DROLL2.SHOW_FAIL", "wynik: AT_DROLL_FAIL_06", last ~= nil and last.show == "AT_DROLL_FAIL_06", "AT_DROLL_FAIL_06", last and s(last.show) or "-")
                nxt()
            end)
        end,
        function(nxt)   -- sukces -> II bez I
            DR.ForceRolls({7, 1}) req("AT_DREQ_BLEED")
            ctx:Wait(STEP_MS, function()
                ctx:Check("ST.DROLL2.OK_II", "sukces: I -> II", U.HasStatus(d, "AT_BLEEDING_II") and not U.HasStatus(d, "AT_BLEEDING_I"),
                    "II bez I", ("II %s, I %s"):format(s(U.HasStatus(d, "AT_BLEEDING_II")), s(U.HasStatus(d, "AT_BLEEDING_I"))))
                -- v4: ponowne II = odswiezenie bez rzutu (k20 niezuzyte)
                DR.ForceRolls({1, 1}) req("AT_DREQ_BLEED")
                ctx:Wait(STEP_MS, function()
                    ctx:Check("ST.DROLL2.II_REFRESH_NOROLL", "ponowne II: bez rzutu, II zostaje", U.HasStatus(d, "AT_BLEEDING_II") and DR.ForcedLeft() == 2,
                        "II, 2 k20 niezuzyte", ("II %s, k20 w kolejce %d"):format(s(U.HasStatus(d, "AT_BLEEDING_II")), DR.ForcedLeft()))
                    ctx:CleanDummy(d)
                    nxt()
                end)
            end)
        end,
        function(nxt)   -- czysty cel, porazka -> nic
            DR.ForceRolls({1, 1}) req("AT_DREQ_POISON")
            ctx:Wait(STEP_MS, function()
                ctx:Check("ST.DROLL2.FAIL_CLEAN", "porazka na czystym celu: brak Toksyny", not U.HasStatus(d, "AT_POISONED_I"), "brak", yn(U.HasStatus(d, "AT_POISONED_I")))
                nxt()
            end)
        end,
        function(nxt)   -- Odsloniecie: pierwsze z rzutem, ponowne bez rzutu (wymuszona porazka nie zostaje zuzyta)
            DR.ForceRolls({20, 20}) req("AT_DREQ_EXPOSE")
            ctx:Wait(STEP_MS, function()
                ctx:Check("ST.DROLL2.EXPOSE_NEW", "Odsloniecie: pierwsze nalozenie z rzutem", U.HasStatus(d, "AT_EXPOSED") and DR.Last(d).rolled == true,
                    "jest, rzut", yn(U.HasStatus(d, "AT_EXPOSED")) .. ", rzut " .. s(DR.Last(d) and DR.Last(d).rolled))
                DR.ForceRolls({1, 1}) req("AT_DREQ_EXPOSE")
                ctx:Wait(STEP_MS, function()
                    local last = DR.Last(d)
                    ctx:Check("ST.DROLL2.EXPOSE_REAPPLY", "ponowne Odsloniecie bez rzutu", U.HasStatus(d, "AT_EXPOSED") and last and last.rolled == false and DR.ForcedLeft() == 2,
                        "jest, bez rzutu, 2 k20 niezuzyte", ("%s, rzut %s, k20 w kolejce %d"):format(yn(U.HasStatus(d, "AT_EXPOSED")), s(last and last.rolled), DR.ForcedLeft()))
                    DR.ForceRolls(nil)
                    ctx:CleanDummy(d)
                    nxt()
                end)
            end)
        end,
    }, function() DR.ForceRolls(nil) DR.SetRng(nil) done() end)
end})

-- Salwa: jeden k20 BEZ ulatwienia na cel; porazka = brak calego zestawu na tym celu.
T.Add("state", {id = "ST.DROLL2.VOLLEY", name = "Salwa: jeden k20 na cel, porazka = brak zestawu", layer = "L2", needsAT = true,
    timeout = 20000, run = function(ctx, done)
    local d1, d2
    local function req(d, status) U.Osi("ApplyStatus", d, status, 0.0, 1, ctx.char) end
    T.Seq(ctx, {
        function(nxt) ctx:Dummies(2, function(list, why)
            if not list then ctx:Skip("ST.DROLL2.VOLLEY", "Salwa", why) return done() end
            d1, d2 = list[1], list[2] ctx:CleanDummy(d1) ctx:CleanDummy(d2) nxt() end) end,
        function(nxt)   -- Krwawa mgla: d1 sukces (oba I); osobny krok, bo StatusApplied przychodzi po kilku klatkach
            ctx:Apply(d2, "AT_SLOWED_I", 3)
            DR.ForceRolls({20}) req(d1, "AT_DREQ_BLOODMIST")
            ctx:Wait(STEP_MS, nxt)
        end,
        function(nxt)   -- d2 porazka (nic); dokladnie 1 k20 na cel (kolejka 3, zostaja 2)
            DR.ForceRolls({1, 20, 20}) req(d2, "AT_DREQ_BLOODMIST")
            ctx:Wait(STEP_MS, function()
                ctx:Check("ST.DROLL2.VOLLEY.OK_SET", "sukces: Krwawa rana I + Okulawienie I", U.HasStatus(d1, "AT_BLEEDING_I") and U.HasStatus(d1, "AT_SLOWED_I"),
                    "oba", ("Krwawa %s, Okulawienie %s"):format(yn(U.HasStatus(d1, "AT_BLEEDING_I")), yn(U.HasStatus(d1, "AT_SLOWED_I"))))
                ctx:Check("ST.DROLL2.VOLLEY.FAIL_SET", "porazka: brak zestawu, Okulawienie I bez II",
                    not U.HasStatus(d2, "AT_BLEEDING_I") and U.HasStatus(d2, "AT_SLOWED_I") and not U.HasStatus(d2, "AT_SLOWED_II"),
                    "brak Krwawej, I bez II", ("Krwawa %s, I %s, II %s"):format(yn(U.HasStatus(d2, "AT_BLEEDING_I")), yn(U.HasStatus(d2, "AT_SLOWED_I")), yn(U.HasStatus(d2, "AT_SLOWED_II"))))
                ctx:Check("ST.DROLL2.VOLLEY.ONE_ROLL", "jeden k20 (bez ulatwienia) na cel", DR.ForcedLeft() == 2, "2 k20 niezuzyte", DR.ForcedLeft())
                DR.ForceRolls(nil)
                nxt()
            end)
        end,
        function(nxt)   -- Zgnilizna na cel z moim Odslonieciem, porazka: wg M.FREE_SURVIVES_FAIL
            ctx:CleanDummy(d1) ctx:Apply(d1, "AT_EXPOSED", 1)
            DR.ForceRolls({2}) req(d1, "AT_DREQ_ROT")
            ctx:Wait(STEP_MS, function()
                local last = DR.Last(d1)
                local keptExpose = last ~= nil and #last.apply == 1 and last.apply[1] == "AT_EXPOSED"
                local want = DR.FREE_SURVIVES_FAIL
                ctx:Check("ST.DROLL2.VOLLEY.ROT_FAIL", "porazka Zgnilizny: Toksyna brak, Odsloniecie " .. (want and "odswiezone" or "nieodswiezone"),
                    not U.HasStatus(d1, "AT_POISONED_I") and keptExpose == want, "Toksyna brak, odswiezenie " .. s(want),
                    ("Toksyna %s, odswiezenie %s"):format(yn(U.HasStatus(d1, "AT_POISONED_I")), s(keptExpose)))
                DR.ForceRolls({9}) req(d1, "AT_DREQ_ROT")
                ctx:Wait(STEP_MS, function()
                    ctx:Check("ST.DROLL2.VOLLEY.ROT_OK", "sukces Zgnilizny: Toksyna I + Odsloniecie", U.HasStatus(d1, "AT_POISONED_I") and U.HasStatus(d1, "AT_EXPOSED"),
                        "oba", ("Toksyna %s, Odsloniecie %s"):format(yn(U.HasStatus(d1, "AT_POISONED_I")), yn(U.HasStatus(d1, "AT_EXPOSED"))))
                    ctx:CleanDummy(d1) ctx:CleanDummy(d2)
                    nxt()
                end)
            end)
        end,
    }, function() DR.ForceRolls(nil) done() end)
end})

-- ---------------------------------------------------------------- live: Lacerating z wymuszonym rzutem
-- Uzupelnia L2.LACERATING (tam sukces wymuszony): porazka na czystym celu i porazka wzmocnienia. Lacerating bez zwrotu (koszt 1).
T.Add("live", {id = "L2.DROLL2.LACERATING", name = "Lacerating: porazka rzutu (czysty cel, I -> II), sukces II", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Lacerating"), timeout = 40000,
    run = function(ctx, done)
        local d, a
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L2.DROLL2.LACERATING", "Lacerating", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)   -- czysty cel, porazka: koszt bez zwrotu, brak debuffa, wynik FAIL
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit() a = ctx:Tricks()
                DR.ForceRolls({2, 3})
                ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L2.DROLL2.LACERATING", "rzut", why) return done() end
                    local last = DR.Last(d)
                    ctx:CheckTricks("L2.DROLL2.FAIL_CLEAN.TRICKS", "porazka: koszt 1, bez zwrotu", ctx:Tricks() == a - 1, a - 1, ctx:Tricks())
                    ctx:Check("L2.DROLL2.FAIL_CLEAN.NO_DEBUFF", "porazka: brak Krwawej rany", not U.HasStatus(d, "AT_BLEEDING_I"), "brak", yn(U.HasStatus(d, "AT_BLEEDING_I")))
                    ctx:Check("L2.DROLL2.FAIL_CLEAN.SHOW", "wynik AT_DROLL_FAIL_03", last ~= nil and last.show == "AT_DROLL_FAIL_03", "AT_DROLL_FAIL_03",
                        last and s(last.show) or "brak decyzji (zadanie nie doszlo?)")
                    nxt()
                end)
            end,
            function(nxt)   -- cel z moim I, porazka: bez zwrotu (koszt 1), I zostaje, bez II
                ctx:Apply(d, "AT_BLEEDING_I", 3) ctx:PrepTricks() a = ctx:Tricks()
                DR.ForceRolls({6, 1})
                ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function()
                    ctx:CheckTricks("L2.DROLL2.FAIL_PROMOTE.COST", "debuff sprzed strzalu, porazka: koszt 1, bez zwrotu", ctx:Tricks() == a - 1, a - 1, ctx:Tricks())
                    ctx:Check("L2.DROLL2.FAIL_PROMOTE.I_STAYS", "porazka: I zostaje, bez II", U.HasStatus(d, "AT_BLEEDING_I") and not U.HasStatus(d, "AT_BLEEDING_II"),
                        "I bez II", ("I %s, II %s"):format(s(U.HasStatus(d, "AT_BLEEDING_I")), s(U.HasStatus(d, "AT_BLEEDING_II"))))
                    nxt()
                end)
            end,
            function(nxt)   -- sukces: II
                ctx:PrepTricks()
                DR.ForceRolls({19, 4})
                ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function()
                    ctx:Check("L2.DROLL2.OK_PROMOTE", "sukces: I -> II", U.HasStatus(d, "AT_BLEEDING_II") and not U.HasStatus(d, "AT_BLEEDING_I"),
                        "II bez I", ("II %s, I %s"):format(s(U.HasStatus(d, "AT_BLEEDING_II")), s(U.HasStatus(d, "AT_BLEEDING_I"))))
                    ctx:Unforce()
                    nxt()
                end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

-- ---------------------------------------------------------------- live: prawdziwa Salwa w 2 manekiny
-- Kolejnosc celow w strefie nieznana: wymuszone 20 i 1 (jeden k20 na cel) -> kazdy cel ma zestaw dokladnie wtedy, gdy JEGO rzut byl sukcesem.
T.Add("live", {id = "L2.DROLL2.VOLLEY", name = "Salwa: rzut na kazdego przeciwnika osobno", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Volley"), timeout = 30000,
    run = function(ctx, done)
        local ds
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(2, function(l, why)
                if not l then ctx:Skip("L2.DROLL2.VOLLEY", "Salwa", why) return done() end
                ds = l nxt() end) end,
            function(nxt)
                ctx:CleanDummy(ds[1]) ctx:CleanDummy(ds[2]) ctx:PrepTricks() ctx:ForceHit()
                DR.ForceRolls({20, 1})
                local before = {DR.Last(ds[1]), DR.Last(ds[2])}
                ctx:Cast("AT_Volley_BloodMist", ds[1], CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L2.DROLL2.VOLLEY", "rzut", why) return done() end
                    local match, rolled, desc = 0, 0, {}
                    for i, d in ipairs(ds) do
                        local b, sl = U.HasStatus(d, "AT_BLEEDING_I"), U.HasStatus(d, "AT_SLOWED_I")
                        local last = DR.Last(d)
                        if last and last ~= before[i] and last.rolled and last.roll then
                            rolled = rolled + 1
                            local okr = last.roll.ok
                            if (okr and b and sl) or (not okr and not b and not sl) then match = match + 1 end
                            desc[#desc + 1] = ("%s:%s/%s"):format(okr and "sukces" or "porazka", yn(b), yn(sl))
                        end
                    end
                    if rolled < 2 then
                        ctx:Skip("L2.DROLL2.VOLLEY.PER_TARGET", "rzut na kazdy cel", ("zadanie doszlo do %d z 2 celow (strefa 3 m, trafienie?)"):format(rolled))
                    else
                        ctx:Check("L2.DROLL2.VOLLEY.PER_TARGET", "zestaw na celu = wynik JEGO rzutu (osobne rzuty)", match == 2,
                            "2 zgodne", ("%d zgodne (%s)"):format(match, table.concat(desc, ", ")))
                    end
                    ctx:Check("L2.DROLL2.VOLLEY.QUEUE", "zuzyte 2 k20 (2 cele x 1, bez ulatwienia)", DR.ForcedLeft() == 0, 0, DR.ForcedLeft(),
                        "> 0 = zadanie doszlo do mniej niz 2 celow")
                    ctx:Unforce()
                    nxt()
                end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

return true
