-- Tarcza ze sztuczek (Mechanics/Shield.lua, OWNS: Shield) + Podniesienie kurtyny (wybor B, aktywna zdolnosc od 2026-12-10).
-- Przeniesione ze starej klasy (Tests/Cases/Shield.lua): bez wariantu "tiers", bez probe i bez AT_SHIELD_TEMPHP; limit Tarczy 3 x poziom;
-- Kurtyna: +2 x poziom tymczasowego HP poza limitem Tarczy (state: ST.SHIELD2.CURTAIN, static: S.SHIELD2.CURTAIN_DATA).
-- static: dane bez logiki Tarczy (hak zostaje), przelaczniki; state: funkcje czyste + przebieg na atrapie postaci (SH.SetEnv; bez gry,
-- bez walki) + ModVars; live (flaky): prawdziwy rzut w walce z manekinem, doplata z Lua, limit, koniec walki.
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local Events = Ext.Require("Core/Events.lua")
local SH = Ext.Require("Mechanics/Shield.lua")

local s, empty = K.s, K.empty
local CAST_MS = 4000

-- ---------------------------------------------------------------- static
T.Add("static", {id = "S.SHIELD2", name = "Tarcza: dane = UI + hak, logika w Lua", layer = "L2", run = function(ctx, done)
    local v, ex = K.field(SH.SPENT_STATUS, "OnApplyFunctors")
    if not ex then
        ctx:Check("S.SHIELD2.SPENT_STATUS", "AT_TRICK_SPENT istnieje (zapas wykrycia)", false, "istnieje", "brak wpisu")
    else
        ctx:Check("S.SHIELD2.SPENT_NO_FUNCTORS", "AT_TRICK_SPENT.OnApplyFunctors puste (Tarcza w Lua)", empty(v), "puste", s(v))
    end
    local hookCtx, hookEx = K.field("AT_TrickSpent_Track", "StatsFunctorContext")
    if not hookEx then
        ctx:Check("S.SHIELD2.HOOK", "AT_TrickSpent_Track istnieje (zapas)", false, "istnieje", "brak wpisu")
    elseif hookCtx == nil then
        ctx:Skip("S.SHIELD2.HOOK", "AT_TrickSpent_Track OnCast", "pole StatsFunctorContext niedostepne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.SHIELD2.HOOK", "AT_TrickSpent_Track: OnCast", K.contains(hookCtx, "OnCast"), "OnCast", s(hookCtx))
    end
    local _, pex = K.field(SH.PASSIVE, "DisplayName")
    ctx:Check("S.SHIELD2.PASSIVE", "AT_ShieldOfTricks istnieje", pex, "istnieje", pex and "istnieje" or "brak")
    for _, k in ipairs({"StatsFunctors", "Boosts"}) do
        local pv = K.field(SH.PASSIVE, k)
        ctx:Check("S.SHIELD2.PASSIVE_NO_LOGIC." .. k, "AT_ShieldOfTricks." .. k .. " puste", empty(pv), "puste", s(pv))
    end
    K.exists(ctx, "S.SHIELD2.MARK", SH.MARK)
    K.exists(ctx, "S.SHIELD2.CURTAIN", SH.CURTAIN_SOURCE)
    K.exists(ctx, "S.SHIELD2.CURTAIN_SPELL", "AT_Curtain_Active")
    K.exists(ctx, "S.SHIELD2.CURTAIN_EV", SH.CURTAIN_EV)
    ctx:Check("S.SHIELD2.BACKEND", "backend tylko health (wariant B usuniety w danych)", SH.BACKEND == "health", "health", s(SH.BACKEND))
    ctx:Check("S.SHIELD2.END_POLICY", "zasada konca walki", SH.END_POLICY == "shield_last" or SH.END_POLICY == "shield_first" or SH.END_POLICY == "all",
        "shield_last|shield_first|all", s(SH.END_POLICY))
    ctx:Check("S.SHIELD2.LIMITS", "limit Tarczy i PW Kurtyny zgodne z balans.json",
        SH.CAP_PER_LEVEL == R.balance.SHIELD_CAP_PER_LEVEL and SH.CURTAIN_PER_LEVEL == R.balance.CURTAIN_ACTIVE_PER_LEVEL,
        ("%s/%s"):format(s(R.balance.SHIELD_CAP_PER_LEVEL), s(R.balance.CURTAIN_ACTIVE_PER_LEVEL)),
        ("%s/%s"):format(s(SH.CAP_PER_LEVEL), s(SH.CURTAIN_PER_LEVEL)))
    ctx:Check("S.SHIELD2.EVENTS_API", "Events.OnComponent / OffComponent (Core/Events.lua)",
        type(Events.OnComponent) == "function" and type(Events.OffComponent) == "function", "funkcje", type(Events.OnComponent))
    done()
end})

-- Podniesienie kurtyny (2026-12-10): dane spella i pasywki (nosnik UnlockSpell), koszt tylko w Trikach, raz na walke, bez haka logiki.
T.Add("static", {id = "S.SHIELD2.CURTAIN_DATA", name = "Kurtyna: AT_Curtain_Active (koszt Trikow, bez akcji, raz na walke) + UnlockSpell w pasywce", layer = "L2", run = function(ctx, done)
    local sp = "AT_Curtain_Active"
    local cost = K.field(sp, "UseCosts")
    if cost ~= nil then
        ctx:Check("S.SHIELD2.CURTAIN_DATA.COST", "UseCosts: AT_Tricks:COST_CURTAIN, bez ActionPoint",
            K.contains(cost, "AT_Tricks:" .. R.balance.COST_CURTAIN) and not K.contains(cost, "ActionPoint"),
            "AT_Tricks:" .. R.balance.COST_CURTAIN, s(cost))
    else
        ctx:Skip("S.SHIELD2.CURTAIN_DATA.COST", "UseCosts", "pole niedostepne w Ext.Stats (VERIFY)")
    end
    local cd = K.field(sp, "Cooldown")
    if cd ~= nil then ctx:Check("S.SHIELD2.CURTAIN_DATA.COOLDOWN", "Cooldown OncePerCombat", cd == "OncePerCombat", "OncePerCombat", s(cd))
    else ctx:Skip("S.SHIELD2.CURTAIN_DATA.COOLDOWN", "Cooldown", "pole niedostepne w Ext.Stats (VERIFY)") end
    local props = K.field(sp, "SpellProperties")
    if props ~= nil then ctx:Check("S.SHIELD2.CURTAIN_DATA.EV", "SpellProperties naklada AT_CURTAIN_EV", K.contains(props, SH.CURTAIN_EV), SH.CURTAIN_EV, s(props))
    else ctx:Skip("S.SHIELD2.CURTAIN_DATA.EV", "SpellProperties", "pole niedostepne w Ext.Stats (VERIFY)") end
    local boosts = K.field(SH.CURTAIN_SOURCE, "Boosts")
    if boosts ~= nil then ctx:Check("S.SHIELD2.CURTAIN_DATA.UNLOCK", "AT_Audience: UnlockSpell(AT_Curtain_Active)", K.contains(boosts, "UnlockSpell(AT_Curtain_Active)"), "UnlockSpell(AT_Curtain_Active)", s(boosts))
    else ctx:Skip("S.SHIELD2.CURTAIN_DATA.UNLOCK", "Boosts", "pole niedostepne w Ext.Stats (VERIFY)") end
    local reg = R.spells[sp]
    ctx:Check("S.SHIELD2.CURTAIN_DATA.REG", "rejestr: poziom 3, raz na walke, bez akcji (poza lista QUICK)",
        reg ~= nil and reg.raz_na_walke == true and reg.kosztuje_akcje ~= true and tonumber(reg.koszt_trikow) == R.balance.COST_CURTAIN and not K.has(R.lists.QUICK, sp),
        "poziom 3, raz na walke, koszt " .. s(R.balance.COST_CURTAIN), reg and ("raz_na_walke " .. s(reg.raz_na_walke) .. ", koszt " .. s(reg.koszt_trikow)) or "brak wpisu")
    done()
end})

-- ---------------------------------------------------------------- state: funkcje czyste
T.Add("state", {id = "ST.SHIELD2.PURE", name = "Tarcza: PerTrick, Cap (takze Kurtyna), DetectSpent", layer = "L2", run = function(ctx, done)
    for _, c in ipairs({{"3_2", 3, 2}, {"0_0", 0, 0}, {"NEG", -1, 0}, {"NEG2", -1, -1}, {"NIL", nil, nil}, {"5_4", 5, 4}}) do
        local v = SH.PerTrick(c[2], c[3])
        local expected = math.max(SH.PER_TRICK_MIN, (tonumber(c[2]) or 0) + (tonumber(c[3]) or 0))
        ctx:Check("ST.SHIELD2.PER." .. c[1], ("Zr %s + Cha %s, min %s"):format(s(c[2]), s(c[3]), s(SH.PER_TRICK_MIN)),
            v == expected, expected, v)
    end
    for _, level in ipairs({2, 12, 20, 0}) do
        local expected = level * SH.CAP_PER_LEVEL
        local curtainExpected = level * SH.CURTAIN_PER_LEVEL
        ctx:Check("ST.SHIELD2.CAP." .. level, "limit " .. SH.CAP_PER_LEVEL .. " x poziom " .. level,
            SH.Cap(level) == expected, expected, SH.Cap(level))
        ctx:Check("ST.SHIELD2.CAP_NO_CURTAIN." .. level, "limit Tarczy nie zalezy od Kurtyny (drugi argument ignorowany)",
            SH.Cap(level, true) == expected, expected, SH.Cap(level, true))
        ctx:Check("ST.SHIELD2.CURTAIN_AMOUNT." .. level, "PW Kurtyny " .. SH.CURTAIN_PER_LEVEL .. " x poziom " .. level,
            SH.CurtainAmount(level) == curtainExpected, curtainExpected, SH.CurtainAmount(level))
    end
    -- {id, prevAmount, prevMax, amount, max, wydane}
    for _, c in ipairs({
        {"ONE", 5, 6, 4, 6, 1}, {"TWO", 5, 6, 3, 6, 2}, {"RISE", 3, 6, 4, 6, 0}, {"SAME", 4, 6, 4, 6, 0},
        {"MAX_DROP", 6, 6, 4, 4, 0}, {"MAX_DROP_AND_SPEND", 6, 6, 3, 5, 2}, {"NIL_PREV", nil, nil, 3, 6, 0},
    }) do
        local v = SH.DetectSpent(c[2], c[3], c[4], c[5])
        ctx:Check("ST.SHIELD2.DETECT." .. c[1], ("%s/%s -> %s/%s"):format(s(c[2]), s(c[3]), s(c[4]), s(c[5])), v == c[6], c[6], v)
    end
    done()
end})

T.Add("state", {id = "ST.SHIELD2.PLAN", name = "Tarcza: suma, limit nadanego, inne zrodla, koniec walki", layer = "L2", run = function(ctx, done)
    local function now(temp, maxTemp, policy)
        return {temp = temp, maxTemp = maxTemp, per = 5, cap = 6, backend = "health", policy = policy or "shield_last"}
    end
    local p1 = SH.Plan({}, 1, now(0, 0))
    ctx:Check("ST.SHIELD2.PLAN.FIRST", "1 Trick: 0 -> 5", p1.reason == "applied" and p1.newTemp == 5 and p1.newMax == 5 and p1.st.granted == 5,
        "5/5, nadane 5", ("%s/%s, nadane %s"):format(s(p1.newTemp), s(p1.newMax), s(p1.st.granted)))
    local p2 = SH.Plan(p1.st, 1, now(5, 5))
    ctx:Check("ST.SHIELD2.PLAN.CAP_PARTIAL", "2. Trick: tylko do limitu (+1)", p2.add == 1 and p2.newTemp == 6, "+1 -> 6", ("+%s -> %s"):format(s(p2.add), s(p2.newTemp)))
    local p3 = SH.Plan(p2.st, 1, now(6, 6))
    ctx:Check("ST.SHIELD2.PLAN.CAPPED", "3. Trick: limit", p3.reason == "capped" and p3.newTemp == 6, "capped, 6", p3.reason .. ", " .. s(p3.newTemp))
    local p4 = SH.Plan({granted = 6, mine = 0, lastTemp = 0}, 2, now(0, 6))
    ctx:Check("ST.SHIELD2.PLAN.CAP_IS_GRANTED", "limit = suma nadana (Q-B1): po zbiciu do 0 bez doladowania", p4.reason == "capped", "capped", p4.reason)
    local p5 = SH.Plan({}, 1, now(15, 15))
    ctx:Check("ST.SHIELD2.PLAN.STACKS_OTHER", "inne zrodlo 15 + Tarcza 5 = 20 (health, Q-B3)", p5.newTemp == 20 and p5.newMax == 20 and p5.st.maxAdd == 5,
        "20/20, maxAdd 5", ("%s/%s, maxAdd %s"):format(s(p5.newTemp), s(p5.newMax), s(p5.st.maxAdd)))
    -- obrazenia 20 -> 12 po p5 (Tarcza 5, inne 15), koniec walki wg zasady
    local e1 = SH.EndPlan(p5.st, {temp = 12, maxTemp = 20, policy = "shield_last"})
    local e2 = SH.EndPlan(p5.st, {temp = 12, maxTemp = 20, policy = "shield_first"})
    local e3 = SH.EndPlan(p5.st, {temp = 12, maxTemp = 20, policy = "all"})
    ctx:Check("ST.SHIELD2.END.SHIELD_LAST", "po 8 obrazen: zdjete 5 (Tarcza na koncu)", e1.removed == 5 and e1.newTemp == 7 and e1.newMax == 15,
        "-5 -> 7 (max 15)", ("-%s -> %s (max %s)"):format(s(e1.removed), s(e1.newTemp), s(e1.newMax)))
    ctx:Check("ST.SHIELD2.END.SHIELD_FIRST", "po 8 obrazen: zdjete 0 (Tarcza pierwsza)", e2.removed == 0 and e2.newTemp == 12, "-0 -> 12",
        ("-%s -> %s"):format(s(e2.removed), s(e2.newTemp)))
    ctx:Check("ST.SHIELD2.END.ALL", "zasada all: cale temp HP", e3.removed == 12 and e3.newTemp == 0, "-12 -> 0", ("-%s -> %s"):format(s(e3.removed), s(e3.newTemp)))
    local e4 = SH.EndPlan(p5.st, {temp = 3, maxTemp = 20, policy = "shield_last"})
    ctx:Check("ST.SHIELD2.END.DEEP_DAMAGE", "po 17 obrazen: zostalo 3 z Tarczy -> 0", e4.removed == 3 and e4.newTemp == 0, "-3 -> 0",
        ("-%s -> %s"):format(s(e4.removed), s(e4.newTemp)))
    local e5 = SH.EndPlan(p5.st, {temp = 20, maxTemp = 20, policy = "shield_last"})
    ctx:Check("ST.SHIELD2.END.NO_DAMAGE", "bez obrazen: 20 -> 15 (inne zrodlo zostaje)", e5.newTemp == 15 and e5.newMax == 15, "15/15",
        ("%s/%s"):format(s(e5.newTemp), s(e5.newMax)))
    -- Reconcile: obrazenia najpierw z innych zrodel (shield_last) albo z Tarczy (shield_first)
    ctx:Check("ST.SHIELD2.RECONCILE", "Reconcile: strata 8 z puli 20 (Tarcza 5)", SH.Reconcile(5, 20, 12, "shield_last") == 5 and SH.Reconcile(5, 20, 12, "shield_first") == 0
        and SH.Reconcile(5, 20, 2, "shield_last") == 2, "5/0/2",
        ("%s/%s/%s"):format(s(SH.Reconcile(5, 20, 12, "shield_last")), s(SH.Reconcile(5, 20, 12, "shield_first")), s(SH.Reconcile(5, 20, 2, "shield_last"))))
    done()
end})

-- ---------------------------------------------------------------- state: atrapa postaci (bez gry i bez walki)
local FAKE = "00000000-0000-0000-0000-00000005a1e1"

local function fakeWorld()
    local w = {combat = false, combatId = "C1", passive = true, curtain = false, level = 4, dex = 3, cha = 2, temp = 0, maxTemp = 0,
               amount = 6, max = 6, store = {}, writes = 0}
    local env = {}
    function env.inCombat() return w.combat end
    function env.hasPassive() return w.passive end
    function env.curtain() return w.curtain end
    function env.level() return w.level end
    function env.mods() return w.dex, w.cha end
    function env.resource() return w.amount, w.max end
    function env.temp() return w.temp, w.maxTemp end
    function env.writeTemp(_, t, m) w.temp = t if m ~= nil then w.maxTemp = m end w.writes = w.writes + 1 return true end
    function env.combat() return w.combat and w.combatId or nil end
    function env.get(_, f) return w.store[f] end
    function env.set(_, f, v) w.store[f] = v end
    return w, env
end

T.Add("state", {id = "ST.SHIELD2.SEQ", name = "Tarcza: przebieg na atrapie (wykrycie, walka, limit, koniec)", layer = "L2", run = function(ctx, done)
    local saved = {SH.BACKEND, SH.END_POLICY}
    local per = SH.PerTrick(3, 2)
    local cap = SH.Cap(4)
    local ok, err = pcall(function()
        SH.BACKEND, SH.END_POLICY = "health", "shield_last"
        local w, env = fakeWorld()
        SH.SetEnv(env)
        SH.Rebase(FAKE)
        local function spend(n, src) w.amount = w.amount - n return SH.Observe(FAKE, src or "resource") end
        -- poza walka: wykryte, ale bez Tarczy (Q-B5)
        local n0 = spend(1)
        ctx:Check("ST.SHIELD2.SEQ.OUT_OF_COMBAT", "poza walka: brak Tarczy", n0 == 1 and w.temp == 0, "wykryte 1, temp 0", ("wykryte %d, temp %d"):format(n0, w.temp))
        w.combat = true
        spend(1)
        local one = math.min(per, cap)
        ctx:Check("ST.SHIELD2.SEQ.ONE", "w walce 1 Trick: zwrot wedlug balansu", w.temp == one, one, w.temp)
        local dup = SH.Observe(FAKE, "status")   -- zapas AT_TRICK_SPENT po tym samym spadku
        ctx:Check("ST.SHIELD2.SEQ.NO_DOUBLE", "ten sam spadek przez AT_TRICK_SPENT: bez drugiego nadania", dup == 0 and w.temp == one,
            "0, temp " .. s(one),
            ("%d, temp %d"):format(dup, w.temp))
        spend(2)   -- Szybkie sztuczki: koszt 1 + doplata 1 w jednym spadku
        local three = math.min(3 * per, cap)
        ctx:Check("ST.SHIELD2.SEQ.QUICK", "3 wydane Tricki: limit wedlug balansu", w.temp == three, three, w.temp)
        spend(1)
        ctx:Check("ST.SHIELD2.SEQ.CAPPED", "po limicie: bez zmian",
            w.temp == three and (SH.Last(FAKE) or {}).reason == "capped", s(three) .. ", capped",
            ("%d, %s"):format(w.temp, s((SH.Last(FAKE) or {}).reason)))
        w.temp = 4   -- obrazenia
        w.amount = 4 SH.Rebase(FAKE)
        spend(1)
        ctx:Check("ST.SHIELD2.SEQ.NO_RECHARGE", "limit = suma nadana: po obrazeniach bez doladowania", w.temp == 4, 4, w.temp)
        w.amount, w.max = 6, 6 SH.Rebase(FAKE)
        w.amount, w.max = 5, 5
        local nMax = SH.Observe(FAKE, "resource")
        ctx:Check("ST.SHIELD2.SEQ.MAX_DROP", "spadek maksimum puli (przedmiot): nie jest wydaniem", nMax == 0 and w.temp == 4, "0, temp 4", ("%d, temp %d"):format(nMax, w.temp))
        local r1 = SH.EndCombat(FAKE, "test")
        ctx:Check("ST.SHIELD2.SEQ.END", "koniec walki: zdjete 4 (cala reszta to Tarcza)", r1 == "removed" and w.temp == 0 and SH.Load(FAKE).granted == nil,
            "removed, 0, stan pusty", ("%s, %d, %s"):format(s(r1), w.temp, s(SH.Load(FAKE).granted)))
        ctx:Check("ST.SHIELD2.SEQ.END_IDEMPOTENT", "drugi koniec walki: nic", SH.EndCombat(FAKE, "test") == "none", "none", "?")
        -- inne zrodlo (np. False Life 7), potem Tarcza i koniec walki
        w.temp, w.maxTemp = 7, 7
        spend(1)
        local otherStack = 7 + one
        ctx:Check("ST.SHIELD2.SEQ.OTHER_STACK", "inne 7 + Tarcza: suma prawidlowa",
            w.temp == otherStack and w.maxTemp == otherStack, s(otherStack) .. "/" .. s(otherStack),
            ("%d/%d"):format(w.temp, w.maxTemp))
        SH.EndCombat(FAKE, "test")
        ctx:Check("ST.SHIELD2.SEQ.OTHER_KEPT", "po walce zostaje inne 7 (max 7)", w.temp == 7 and w.maxTemp == 7, "7/7", ("%d/%d"):format(w.temp, w.maxTemp))
        -- nowa walka bez LeftCombat poprzedniej: sprzatanie i limit od zera
        w.temp, w.maxTemp = 0, 0
        spend(1)
        w.combatId = "C2"
        spend(1)
        local st = SH.Load(FAKE)
        ctx:Check("ST.SHIELD2.SEQ.NEW_COMBAT", "nowa walka: poprzednia Tarcza zdjeta, nadane od zera",
            w.temp == one and st.granted == one and st.combat == "C2",
            "temp " .. s(one) .. ", nadane " .. s(one) .. ", C2",
            ("temp %d, nadane %s, %s"):format(w.temp, s(st.granted), s(st.combat)))
        SH.EndCombat(FAKE, "test")
        -- Rebase: zmiana puli, ktora nie jest wydaniem (np. PrepTricks w testach)
        w.amount = w.amount - 2 SH.Rebase(FAKE)
        ctx:Check("ST.SHIELD2.SEQ.REBASE", "Rebase: obnizenie puli bez Tarczy", SH.Observe(FAKE, "resource") == 0 and w.temp == 0, "0, temp 0", s(w.temp))
        -- minimum 1 za Trick, bez pasywki nic
        w.dex, w.cha = -1, 0
        spend(1)
        ctx:Check("ST.SHIELD2.SEQ.MIN_ONE", "Zr + Cha <= 0: minimum z balans.json",
            w.temp == SH.PER_TRICK_MIN, SH.PER_TRICK_MIN, w.temp)
        SH.EndCombat(FAKE, "test")
        w.passive = false
        spend(1)
        ctx:Check("ST.SHIELD2.SEQ.NO_PASSIVE", "bez AT_ShieldOfTricks: nic", w.temp == 0, 0, w.temp)
        w.passive = true
        w.dex, w.cha = 3, 2
    end)
    SH.ResetEnv()
    SH.BACKEND, SH.END_POLICY = saved[1], saved[2]
    if not ok then ctx:Check("ST.SHIELD2.SEQ.LUA", "blad Lua w przebiegu", false, "brak bledu", s(err)) end
    done()
end})

-- Podniesienie kurtyny (aktywna zdolnosc, 2026-12-10): +CURTAIN_ACTIVE_PER_LEVEL x poziom PW poza limitem Tarczy i poza licznikiem `granted`.
T.Add("state", {id = "ST.SHIELD2.CURTAIN", name = "Kurtyna: PW poza limitem Tarczy, limit nie odnawia sie po zbiciu, Triki dobijaja limit, sprzatanie po walce", layer = "L2", run = function(ctx, done)
    local per = SH.PerTrick(3, 2)           -- atrapa: Zr 3 + Cha 2
    local level = 4                         -- atrapa: poziom klasy 4
    local cap = SH.Cap(level)
    local curtain = SH.CurtainAmount(level)
    local ok, err = pcall(function()
        local w, env = fakeWorld()
        SH.SetEnv(env)
        SH.Rebase(FAKE)
        SH.EndCombat(FAKE, "test start")
        w.combat, w.curtain = true, true
        w.amount, w.max = 6, 6 SH.Rebase(FAKE)
        local function spend(n) w.amount = w.amount - n return SH.Observe(FAKE, "resource") end
        -- (0) czysta funkcja: PW Kurtyny w `mine`, nie w `granted`
        local pc = SH.PlanCurtain({granted = 3, mine = 3, lastTemp = 3, maxAdd = 3}, {temp = 3, maxTemp = 3, add = curtain, policy = "shield_last"})
        ctx:Check("ST.SHIELD2.CURTAIN.PLAN", "PlanCurtain: +PW, granted bez zmian, curtainThp i mine rosna",
            pc.reason == "applied" and pc.newTemp == 3 + curtain and pc.st.granted == 3 and pc.st.curtainThp == curtain and pc.st.mine == 3 + curtain,
            ("temp %d, granted 3, Kurtyna %d, mine %d"):format(3 + curtain, curtain, 3 + curtain),
            ("temp %s, granted %s, Kurtyna %s, mine %s"):format(s(pc.newTemp), s(pc.st.granted), s(pc.st.curtainThp), s(pc.st.mine)))
        -- Kurtyna: rzut -> status-zdarzenie -> OnCurtain
        local r1 = SH.OnCurtain(FAKE, "test")
        local st1 = SH.Load(FAKE)
        ctx:Check("ST.SHIELD2.CURTAIN.GRANT", "Kurtyna: +CURTAIN_ACTIVE_PER_LEVEL x poziom, granted 0 (poza limitem)",
            r1 == "applied" and w.temp == curtain and (tonumber(st1.granted) or 0) == 0 and st1.curtainThp == curtain,
            "applied, " .. s(curtain) .. ", granted 0", ("%s, %d, granted %s, Kurtyna %s"):format(s(r1), w.temp, s(st1.granted), s(st1.curtainThp)))
        -- (2) Kurtyna nie zuzywa limitu Tarczy: Tarcza dostaje pelny limit mimo PW Kurtyny w puli
        local want2 = math.min(per, cap)
        spend(1)
        ctx:Check("ST.SHIELD2.CURTAIN.NO_LIMIT_USE", "po Kurtynie 1. Trick daje pelne PW Tarczy (limit niezuzyty)",
            w.temp == curtain + want2 and SH.Load(FAKE).granted == want2, ("%d, nadane %d"):format(curtain + want2, want2),
            ("%d, nadane %s"):format(w.temp, s(SH.Load(FAKE).granted)))
        -- (3) Triki dobijaja reszte limitu po Kurtynie: kolejne Triki az do limitu Tarczy, dalej capped; PW Kurtyny sie dodaja
        spend(1) spend(1) spend(1)
        local st3 = SH.Load(FAKE)
        ctx:Check("ST.SHIELD2.CURTAIN.TRICKS_FILL", "kolejne Triki dobijaja Tarcze do limitu 3 x poziom (Kurtyna poza nim)",
            st3.granted == math.min(4 * per, cap) and w.temp == curtain + st3.granted, ("nadane %d, temp %d"):format(math.min(4 * per, cap), curtain + math.min(4 * per, cap)),
            ("nadane %s, temp %d"):format(s(st3.granted), w.temp))
        local before = w.temp
        w.amount = 6 SH.Rebase(FAKE)
        spend(1)
        ctx:Check("ST.SHIELD2.CURTAIN.CAPPED", "po limicie Tarczy Trick nie daje PW (Kurtyna limitu nie podnosi)", w.temp == before and (SH.Last(FAKE) or {}).reason == "capped",
            "bez zmian, capped", ("%d (przed %d), %s"):format(w.temp, before, s((SH.Last(FAKE) or {}).reason)))
        -- (1) limit Tarczy nie odnawia sie po zbiciu PW (takze Kurtyna zbita): temp 0 po obrazeniach, granted trzyma
        local grantedFull = SH.Load(FAKE).granted
        w.temp = 0
        w.amount = 6 SH.Rebase(FAKE)
        spend(1)
        ctx:Check("ST.SHIELD2.CURTAIN.NO_RECHARGE", "PW zbite do 0: limit Tarczy sie nie odnawia (granted trzyma, bez nadania)",
            w.temp == 0 and SH.Load(FAKE).granted == grantedFull, "temp 0, nadane " .. s(grantedFull), ("temp %d, nadane %s"):format(w.temp, s(SH.Load(FAKE).granted)))
        -- (4) sprzatanie po walce zdejmuje PW Kurtyny (i Tarcze), inne zrodlo zostaje
        w.temp, w.maxTemp = 0, 0
        SH.EndCombat(FAKE, "test")
        w.amount = 6 SH.Rebase(FAKE)
        w.temp, w.maxTemp = 5, 5            -- inne zrodlo (np. False Life)
        local rr = SH.OnCurtain(FAKE, "test 2")
        ctx:Check("ST.SHIELD2.CURTAIN.STACK_OTHER", "Kurtyna dodaje sie do innych PW", rr == "applied" and w.temp == 5 + curtain and w.maxTemp == 5 + curtain,
            ("%d/%d"):format(5 + curtain, 5 + curtain), ("%d/%d"):format(w.temp, w.maxTemp))
        local re = SH.EndCombat(FAKE, "test")
        ctx:Check("ST.SHIELD2.CURTAIN.END_CLEARS", "koniec walki: zdjete PW Kurtyny, zostaje inne zrodlo, stan pusty",
            re == "removed" and w.temp == 5 and w.maxTemp == 5 and SH.Load(FAKE).curtainThp == nil and SH.Load(FAKE).granted == nil,
            "removed, 5/5, stan pusty", ("%s, %d/%d, Kurtyna %s"):format(s(re), w.temp, w.maxTemp, s(SH.Load(FAKE).curtainThp)))
        -- sama Kurtyna bez Tarczy w stanie tez jest sprzatana (hasState uwzglednia curtainThp)
        w.temp, w.maxTemp = 0, 0
        SH.OnCurtain(FAKE, "test 3")
        w.combat = true
        local re2 = SH.EndCombat(FAKE, "test")
        ctx:Check("ST.SHIELD2.CURTAIN.END_ONLY_CURTAIN", "sama Kurtyna (bez wydanych Trickow): koniec walki zdejmuje jej PW", re2 == "removed" and w.temp == 0 and w.maxTemp == 0,
            "removed, 0/0", ("%s, %d/%d"):format(s(re2), w.temp, w.maxTemp))
        -- warunki: pasywka Kurtyny, walka
        w.curtain = false
        local r3 = SH.OnCurtain(FAKE, "test")
        ctx:Check("ST.SHIELD2.CURTAIN.NEEDS_PASSIVE", "bez pasywki Kurtyny: nic", r3 == "noPassive" and w.temp == 0, "noPassive, 0", ("%s, %d"):format(s(r3), w.temp))
        w.curtain, w.combat = true, false
        local r4 = SH.OnCurtain(FAKE, "test")
        ctx:Check("ST.SHIELD2.CURTAIN.NEEDS_COMBAT", "poza walka: nic", r4 == "outOfCombat" and w.temp == 0, "outOfCombat, 0", ("%s, %d"):format(s(r4), w.temp))
        -- nowa walka bez zamkniecia poprzedniej: PW Kurtyny starej walki zdjete przed nowa Kurtyna
        w.combat, w.combatId = true, "C1"
        w.temp, w.maxTemp = 0, 0
        SH.OnCurtain(FAKE, "walka 1")
        w.combatId = "C2"
        SH.OnCurtain(FAKE, "walka 2")
        ctx:Check("ST.SHIELD2.CURTAIN.NEW_COMBAT", "nowa walka bez LeftCombat: stara Kurtyna zdjeta, nowa nadana (nie podwojna)", w.temp == curtain, tostring(curtain), tostring(w.temp))
        SH.EndCombat(FAKE, "test")
    end)
    SH.ResetEnv()
    if not ok then ctx:Check("ST.SHIELD2.CURTAIN.LUA", "blad Lua w przebiegu", false, "brak bledu", s(err)) end
    done()
end})

-- Zapis/odczyt stanu w ModVars (prawdziwe U.PVGet/PVSet, sztuczny uuid, sprzatany)
T.Add("state", {id = "ST.SHIELD2.PV", name = "Tarcza: stan walki w ModVars AT_State", layer = "SE", run = function(ctx, done)
    SH.ResetEnv()
    SH.Save(FAKE, {granted = 7, mine = 5, lastTemp = 9, maxAdd = 5, combat = "X", curtainThp = 6})
    local st = SH.Load(FAKE)
    ctx:Check("ST.SHIELD2.PV.ROUNDTRIP", "Save -> Load", st.granted == 7 and st.mine == 5 and st.lastTemp == 9 and st.maxAdd == 5 and st.combat == "X" and st.curtainThp == 6,
        "7/5/9/5/X/6", ("%s/%s/%s/%s/%s/%s"):format(s(st.granted), s(st.mine), s(st.lastTemp), s(st.maxAdd), s(st.combat), s(st.curtainThp)))
    SH.Clear(FAKE)
    local c = SH.Load(FAKE)
    ctx:Check("ST.SHIELD2.PV.CLEAR", "Clear usuwa klucze", c.granted == nil and c.combat == nil and c.curtainThp == nil, "nil", s(c.granted))
    done()
end})

-- ---------------------------------------------------------------- live (flaky)
local function tempHp(char) local _, _, t = U.HP(char) return t end
local function capFor(char) return SH.Cap(U.GetClassLevel(char)) end

-- Poza walka: wydanie wykryte (subskrypcja dziala tez poza walka), Tarczy brak.
T.Add("live", {id = "L2.SHIELD2.OUT", name = "Tarcza: poza walka brak Tarczy", layer = "L2", needsAT = true,
    minLevel = T.Lvl(SH.PASSIVE), needsCombat = false, timeout = 10000, run = function(ctx, done)
    SH.Track(ctx.char)
    ctx:PrepTricks() SH.Rebase(ctx.char)
    local a, t0, s0 = ctx:Tricks(), tempHp(ctx.char), SH.Stats()
    U.SetResource(ctx.char, a - 1)
    ctx:Wait(1500, function()
        local s1 = SH.Stats()
        ctx:Check("L2.SHIELD2.OUT.NO_SHIELD", "poza walka: temp HP bez zmian", tempHp(ctx.char) == t0, s(t0), s(tempHp(ctx.char)))
        ctx:Check("L2.SHIELD2.OUT.DETECTED", "spadek z U.SetResource widoczny (subskrypcja)", s1.outOfCombat - s0.outOfCombat == 1, 1, s1.outOfCombat - s0.outOfCombat,
            "0 = Ext.Entity.Subscribe nie widzi zapisu z Lua (VERIFY), subskrypcja " .. s(SH.IsTracked(ctx.char)))
        done()
    end)
end})

T.Add("live", {id = "L2.SHIELD2", name = "Tarcza: wydanie -> temp HP, doplata z Lua, limit, koniec walki", layer = "L2",
    needsAT = true, minLevel = T.Lvl(SH.PASSIVE), timeout = 60000, run = function(ctx, done)
    local d, t0, per, cap, g
    T.Seq(ctx, {
        function(nxt) ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L2.SHIELD2", "Tarcza", why) return done() end
            d = l[1] nxt() end) end,
        function(nxt)   -- 1 Trick (Lacerating w czysty cel)
            g = U.Guid(ctx.char)
            SH.EndCombat(ctx.char, "test start")   -- czysty stan walki: nadane 0 (takze po PW Kurtyny)
            local tracked = SH.Track(ctx.char) or SH.IsTracked(ctx.char)
            ctx:Check("L2.SHIELD2.SUB", "subskrypcja ActionResources", tracked, "true", s(tracked), "false = tylko zapas AT_TRICK_SPENT")
            per = SH.PerTrick(U.AbilityModifier(ctx.char, "Dexterity"), U.AbilityModifier(ctx.char, "Charisma"))
            cap = capFor(ctx.char)
            ctx:CleanDummy(d) ctx:PrepTricks() SH.Rebase(ctx.char) ctx:ForceHit()
            t0 = tempHp(ctx.char)
            local s0 = SH.Stats()
            ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function(ok, why)
                if not ok then ctx:Skip("L2.SHIELD2", "rzut", why) return done() end
                local t1, s1, l = tempHp(ctx.char), SH.Stats(), SH.Last(ctx.char) or {}
                -- V7 (test 2026-12-04: +7 oczekiwane, jest 6): temp HP moze zmienic inne zrodlo miedzy odczytem testu a Tarcza,
                -- wiec sprawdzamy nadanie Tarczy (l.add) i to, ze gra trzyma zapisane l.after; roznica t0/l.before idzie do diagnostyki
                local want = math.min(per, cap)
                local add, held = tonumber(l.add), (l.after ~= nil and t1 == l.after)
                ctx:Check("L2.SHIELD2.ONE", "1 Trick: Tarcza nadaje max(1, Zr + Cha), gra trzyma zapis", add == want and held, want .. ", trzyma",
                    s(add) .. ", " .. (held and "trzyma" or ("temp HP " .. s(t1) .. " zamiast " .. s(l.after))),
                    ("per %d (Tarcza %s), limit %d, temp HP test %s / Tarcza przed %s, zrodlo %s, cost=%s, backend %s"):format(
                        per, s(l.per), cap, s(t0), s(l.before), s(l.why), s(ctx.costPath), SH.BACKEND))
                ctx:Check("L2.SHIELD2.NO_DOUBLE", "jedno nadanie na rzut (subskrypcja + AT_TRICK_SPENT)", s1.applied - s0.applied == 1, 1, s1.applied - s0.applied,
                    ("resource +%d, status +%d, AT_TRICK_SPENT +%d"):format(s1.resource - s0.resource, s1.status - s0.status, s1.spentStatus - s0.spentStatus))
                nxt()
            end)
        end,
        function(nxt)   -- 2. Trick: koszt przy rzucie, suma do limitu
            ctx:PrepTricks() SH.Rebase(ctx.char)
            local t1, granted = tempHp(ctx.char), SH.Load(g).granted or 0
            ctx:Cast("AT_Lacerating_Bleed", d, CAST_MS, function()
                local t2 = tempHp(ctx.char)
                local want = (t1 or 0) + math.max(0, math.min(per, cap - granted))
                ctx:Check("L2.SHIELD2.SUM", "2. Trick: suma do limitu", t2 == want, want, t2,
                    "bez przyrostu = koszt i zwrot (Ace) w jednej klatce (netto 0)")
                nxt()
            end)
        end,
        function(nxt)   -- doplata pobrana w Lua (sciezka Splittinga): U.SetResource; limit
            local st = SH.Load(g)
            st.granted = math.max(0, cap - 1)
            SH.Save(g, st)
            ctx:PrepTricks() SH.Rebase(ctx.char)
            local a, t1 = ctx:Tricks(), tempHp(ctx.char)
            U.SetResource(ctx.char, a - 1)
            ctx:Wait(1500, function()
                local t2 = tempHp(ctx.char)
                local want = (t1 or 0) + math.min(per, 1)
                ctx:Check("L2.SHIELD2.LUA_SPEND", "U.SetResource -1 w walce: + reszta limitu (1)", t2 == want, want, t2,
                    "bez przyrostu = subskrypcja nie widzi zapisu z Lua (doplaty Splittinga)")
                U.SetResource(ctx.char, a - 2)
                ctx:Wait(1500, function()
                    ctx:Check("L2.SHIELD2.CAPPED", "po limicie: bez przyrostu", tempHp(ctx.char) == t2, s(t2), s(tempHp(ctx.char)))
                    nxt()
                end)
            end)
        end,
        function(nxt)   -- koniec walki (wywolanie bezposrednie; LeftCombat sprawdza scenariusz autora)
            SH.EndCombat(ctx.char, "test")
            ctx:Wait(300, function()
                local want = SH.END_POLICY == "all" and 0 or (t0 or 0)
                ctx:Check("L2.SHIELD2.END", "koniec walki: temp HP jak przed testem", tempHp(ctx.char) == want, s(want), s(tempHp(ctx.char)),
                    "END_POLICY " .. SH.END_POLICY)
                ctx:Check("L2.SHIELD2.END_STATE", "stan walki wyzerowany", SH.Load(g).granted == nil, "nil", s(SH.Load(g).granted))
                nxt()
            end)
        end,
    }, done)
end})

return true
