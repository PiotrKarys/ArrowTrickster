-- Splitting (Mechanics/Splitting.lua, OWNS: SplitCarry, SplitSurcharge, SplitHopDamage; wariant A). Przeniesione ze starej klasy
-- (Tests/Cases/Splitting.lua) wg v4: hak AT_Split_Track (dawniej AT_Split_Carry1), bez AT_Split_I / Carry2 / AT_SPLIT_MOC_HALF
-- (Moc skoku idzie przez Power.lua), HopStatuses(crit) zwraca tylko status obrazen, M.MOC_MODE = "power".
-- static: dane (tylko pola tekstowe - SpellSuccess/StatsFunctors SE zwraca jako funktory, progi sprawdza check_mod);
-- state: funkcje czyste i reduktor lancucha z atrapa (bez gry); live (flaky): Osi.UseSpell w 3 wrogie manekiny (2,5 m odstepu).
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local S = Ext.Require("Mechanics/Splitting.lua")

local s, has, empty = K.s, K.contains, K.empty
local field = K.field

-- balans (tools/balans.json): doplaty za kolejne cele i promien skoku; sumy liczone niezaleznie od modulu
local HC = R.balance.SPLIT_HOP_COSTS
local NT = #HC
local HR = R.balance.SPLIT_HOP_RADIUS
local function cumv(n) local x = 0 for i = 1, math.min(tonumber(n) or 0, NT) do x = x + HC[i] end return x end
local CUMS = {}
for i = 1, NT do CUMS[i] = cumv(i) end

-- SE v33 zwraca pola funktorow jako Array<stats::FunctorGroup> (K.field -> nil): wtedy N/A, pilnuje check_mod.
local function fcheck(ctx, id, name, v, cond, expected, actual)
    if v == nil then return ctx:NA(id, name, "pole funktorow nieczytelne w SE (sprawdza check_mod)") end
    return ctx:Check(id, name, cond, expected, actual)
end

local function spellIds(v)
    local out = {}
    for id in tostring(v or ""):gmatch("SpellId%('([%w_]+)'%)") do out[id] = true end
    return out
end

local function setEq(a, b)
    for k in pairs(a) do if not b[k] then return false end end
    for k in pairs(b) do if not a[k] then return false end end
    return true
end

local function keys(t)
    local out = {}
    for k in pairs(t) do out[#out + 1] = tostring(k) end
    table.sort(out)
    return table.concat(out, ",")
end

-- prefiks osobno: fragmenty szukane w tekscie danych nie sa nazwami wpisow
local PFX = "AT_"
local HOP_SPELLS = K.SplitHops()   -- rejestr (audyt E: stala usunieta z Splitting.lua)
local ALL = {S.SPELL, table.unpack(HOP_SPELLS)}

-- ---------------------------------------------------------------- static
T.Add("static", {id = "S.SPLIT2", name = "Splitting: dane = lot lancucha + hak, logika (obrazenia, Moc, debuffy) w Lua", layer = "L2", run = function(ctx, done)
    for _, n in ipairs({"AT_Split", "AT_Split_Base", "AT_Split_Hop", "AT_Split_Hop3", "AT_Split_Hop4", "AT_Split_Hop5",
            "AT_SPLIT_VISITED", "AT_SPLIT_STOP", "AT_SPLIT_EV_HIT", "AT_SPLIT_EV_MISS", "AT_SPLIT_EV_CRIT",
            "AT_SPLIT_DMG", "AT_SPLIT_DMG_CRIT", "AT_Split_Track"}) do
        K.exists(ctx, "S.SPLIT2.EXISTS." .. n, n)
    end
    -- koszt startowy: akcja + 1 Trick (doplaty skokow pobiera Lua)
    local uc = field("AT_Split", "UseCosts")
    ctx:Check("S.SPLIT2.COST", "AT_Split: UseCosts akcja + COST_SPLIT Trick", uc ~= nil and has(uc, "AT_Tricks:" .. R.balance.COST_SPLIT) and has(uc, "ActionPoint:1"), "ActionPoint:1;AT_Tricks:" .. R.balance.COST_SPLIT, s(uc))
    -- strzal startowy: obrazenia + zdarzenie Mocy w danych, Okulawienie przez Lua (k20)
    local ss = field("AT_Split", "SpellSuccess")
    fcheck(ctx, "S.SPLIT2.START_NO_SLOW", "AT_Split.SpellSuccess bez Okulawienia (Lua, k20)", ss, ss ~= nil and not has(ss, "ApplyStatus(" .. PFX .. "SLOWED"),
        "bez AT_SLOWED", s(ss))
    fcheck(ctx, "S.SPLIT2.START_MOC_EV", "AT_Split.SpellSuccess: zdarzenie Mocy (Power.lua)", ss, has(ss, "AT_MOC_EV"), "AT_MOC_EV", s(ss))
    for i, h in ipairs(HOP_SPELLS) do
        local cost = field(h, "UseCosts")
        ctx:Check("S.SPLIT2.HOP_COST." .. h, h .. ": UseCosts puste (pocisk nie placi)", empty(cost), "puste", s(cost))
        local r = field(h, "TargetRadius")
        ctx:Check("S.SPLIT2.HOP_RADIUS." .. h, h .. ": TargetRadius = " .. S.HOP_RADIUS, tonumber(r) == S.HOP_RADIUS, S.HOP_RADIUS, s(r))
        local tc = field(h, "TargetConditions")
        ctx:Check("S.SPLIT2.HOP_NOREPEAT." .. h, h .. ": TargetConditions wyklucza AT_SPLIT_VISITED",
            has(tc, "AT_SPLIT_VISITED"), "not HasStatus('AT_SPLIT_VISITED')", s(tc))
        -- wariant A: skok w danych bez obrazen i efektow (SpellSuccess = tylko spawn)
        local succ = field(h, "SpellSuccess")
        fcheck(ctx, "S.SPLIT2.HOP_NODMG." .. h, h .. ": SpellSuccess bez obrazen, Mocy i debuffow (wariant A)", succ,
            succ ~= nil and not has(succ, "DealDamage") and not has(succ, "ExecuteWeaponFunctors") and not has(succ, PFX .. "BLEEDING")
            and not has(succ, PFX .. "SLOWED") and not has(succ, PFX .. "MOC"), "tylko spawn", s(succ))
        local last = (i == #HOP_SPELLS)
        local gateOk = (not last) and has(succ, "SpawnExtraProjectiles") and has(succ, "AT_SPLIT_STOP")
        if last then gateOk = not has(succ, "SpawnExtraProjectiles") end
        fcheck(ctx, "S.SPLIT2.HOP_STOPGATE." .. h, h .. (last and ": ostatni bez spawnu" or ": spawn za bramka AT_SPLIT_STOP"),
            succ, gateOk, last and "bez spawnu" or "AT_SPLIT_STOP", s(succ))
        local fl = field(h, "SpellFlags")
        if fl == nil then
            ctx:Skip("S.SPLIT2.HOP_FLAGS." .. h, h .. ": bez IsAttack", "SpellFlags niedostepne w Ext.Stats (VERIFY)")
        else
            ctx:Check("S.SPLIT2.HOP_FLAGS." .. h, h .. ": bez IsAttack (jak vanilla Ricochet)", not has(fl, "IsAttack"), "bez IsAttack", s(fl))
        end
        local ex = field(h, "ExtraProjectileTargetConditions")
        ctx:Check("S.SPLIT2.HOP_EXTRA." .. h, h .. (last and ": ostatni bez spawnu" or ": ExtraProjectileTargetConditions Enemy()"),
            last == empty(ex), last and "puste" or "Enemy();", s(ex))
    end
    -- hak zdarzen: AT_Split_Track (OnAttack, wszystkie pociski lancucha); HIT i CRIT rozlaczne, STOP na strzelcu przy pudle
    local hc = field("AT_Split_Track", "StatsFunctorContext")
    ctx:Check("S.SPLIT2.HOOK.CONTEXT", "AT_Split_Track: OnAttack", has(hc, "OnAttack"), "OnAttack", s(hc))
    local cond = field("AT_Split_Track", "Conditions")
    ctx:Check("S.SPLIT2.HOOK.SPELLS", "AT_Split_Track: SpellId = starter + skoki", setEq(spellIds(cond), U.SetOf(ALL)),
        keys(U.SetOf(ALL)), keys(spellIds(cond)))
    local hf = field("AT_Split_Track", "StatsFunctors")
    fcheck(ctx, "S.SPLIT2.HOOK.EVENTS", "AT_Split_Track: znaczniki HIT / MISS / CRIT + STOP przy pudle", hf,
        has(hf, "AT_SPLIT_EV_HIT") and has(hf, "AT_SPLIT_EV_MISS") and has(hf, "AT_SPLIT_EV_CRIT") and has(hf, "AT_SPLIT_STOP"),
        "4 znaczniki", s(hf))
    -- statusy obrazen skoku (nakladane z Lua, zrodlo = strzelec)
    local d1 = field("AT_SPLIT_DMG", "OnApplyFunctors")
    fcheck(ctx, "S.SPLIT2.DMG.FUNCTOR", "AT_SPLIT_DMG: stala kosc z balansu, bez MainRangedWeapon", d1,
        has(d1, "DealDamage(" .. R.balance.DMG_SPLIT_HOP .. ")"), "DealDamage(" .. R.balance.DMG_SPLIT_HOP .. ")", s(d1))
    local d2 = field("AT_SPLIT_DMG_CRIT", "OnApplyFunctors")
    fcheck(ctx, "S.SPLIT2.DMG.CRIT_FUNCTOR", "AT_SPLIT_DMG_CRIT: obrazenia + dodatkowa kosc (krytyk skoku)", d2,
        has(d2, "DealDamage(" .. R.balance.DMG_SPLIT_HOP .. ")") and has(d2, "DealDamage(" .. R.balance.DMG_SPLIT_CRIT_EXTRA .. ",Piercing)"),
        "DealDamage(DMG_SPLIT_HOP)+DealDamage(DMG_SPLIT_CRIT_EXTRA)", s(d2))
    -- flagi: znaczniki ukryte (zasada na stale), statusy obrazen bez napisow
    for _, n in ipairs({"AT_SPLIT_VISITED", "AT_SPLIT_STOP", "AT_SPLIT_EV_HIT", "AT_SPLIT_EV_MISS", "AT_SPLIT_EV_CRIT"}) do
        local fl = field(n, "StatusPropertyFlags")
        ctx:Check("S.SPLIT2.FLAGS." .. n, n .. ": flagi ukrywajace (Overhead, Combatlog, Portrait, Resting)",
            has(fl, "DisableOverhead") and has(fl, "DisableCombatlog") and has(fl, "DisablePortraitIndicator") and has(fl, "IgnoreResting"),
            "DisableOverhead;DisableCombatlog;DisablePortraitIndicator;IgnoreResting", s(fl))
    end
    for _, n in ipairs({"AT_SPLIT_DMG", "AT_SPLIT_DMG_CRIT"}) do
        local fl = field(n, "StatusPropertyFlags")
        ctx:Check("S.SPLIT2.FLAGS." .. n, n .. ": DisableOverhead i DisableCombatlog", has(fl, "DisableOverhead") and has(fl, "DisableCombatlog"),
            "DisableOverhead;DisableCombatlog", s(fl))
    end
    -- listy z rejestru: As w rekawie widzi skoki (ACE_ALL), Szybkie sztuczki tylko starter
    local aceAll = U.SetOf(R.lists.ACE_ALL)
    for _, n in ipairs(ALL) do
        ctx:Check("S.SPLIT2.ACE." .. n, n .. " na liscie ACE_ALL (rejestr)", aceAll[n] == true, "jest", aceAll[n] and "jest" or "brak")
    end
    local quick = U.SetOf(R.lists.QUICK)
    ctx:Check("S.SPLIT2.QUICK", "Szybkie sztuczki: starter tak, skoki nie", quick["AT_Split"] == true and not quick["AT_Split_Hop"]
        and not quick["AT_Split_Hop3"], "AT_Split", keys(quick))
    local fams = 0
    for _, f in ipairs(R.debuffFamilies or {}) do if f.split_priorytet then fams = fams + 1 end end
    ctx:Check("S.SPLIT2.CARRY_FAMILIES", "rodziny do przeniesienia (split_priorytet)", fams == 6, 6, fams)   -- pakiet 2: + Korozja (5), Porazenie (6); Okaleczenie bez priorytetu
    ctx:Check("S.SPLIT2.MODES", "obrazenia skoku: status, Moc: Power.lua", S.DMG_MODE == "status" and S.MOC_MODE == "power", "status/power", s(S.DMG_MODE) .. "/" .. s(S.MOC_MODE))
    local dr = S.GetDebuffRoll()
    ctx:Check("S.SPLIT2.DEBUFFROLL", "DebuffRoll.RollAndApply dostepne (kontrakt)", dr ~= nil and type(dr.RollAndApply) == "function",
        "funkcja", dr and type(dr.RollAndApply) or "brak modulu")
    done()
end})

-- Balans (2026-12-10): M.COSTS i M.HOP_RADIUS pochodza z tools/balans.json (R.balance.SPLIT_HOP_COSTS / SPLIT_HOP_RADIUS),
-- w Lua nie ma literalow; test pilnuje zgodnosci modulu z balansem, nie konkretnych liczb.
T.Add("static", {id = "S.SPLIT2.REG", name = "Splitting: doplaty i promien z balans.json", layer = "L2", run = function(ctx, done)
    local bal = R.balance
    ctx:Check("S.SPLIT2.REG.SECTION", "balans: SPLIT_HOP_COSTS i SPLIT_HOP_RADIUS w Core/Registry.lua",
        type(bal.SPLIT_HOP_COSTS) == "table" and type(bal.SPLIT_HOP_RADIUS) == "number", "tabela/liczba",
        s(type(bal.SPLIT_HOP_COSTS)) .. "/" .. s(type(bal.SPLIT_HOP_RADIUS)))
    local costs = bal.SPLIT_HOP_COSTS or {}
    local same = #costs == #S.COSTS
    for i = 1, math.max(#costs, #S.COSTS) do
        if tonumber(costs[i]) ~= tonumber(S.COSTS[i]) then same = false end
    end
    ctx:Check("S.SPLIT2.REG.COSTS", "M.COSTS = balans.json SPLIT_HOP_COSTS", same,
        table.concat(costs, ","), table.concat(S.COSTS, ","))
    ctx:Check("S.SPLIT2.REG.COSTS_LOCK", "doplaty skokow = balans (tekstowo)",
        table.concat(S.COSTS, ",") == table.concat(costs, ","), table.concat(costs, ","), table.concat(S.COSTS, ","))
    ctx:Check("S.SPLIT2.REG.RADIUS", "M.HOP_RADIUS = balans.json SPLIT_HOP_RADIUS",
        tonumber(bal.SPLIT_HOP_RADIUS) == S.HOP_RADIUS, s(bal.SPLIT_HOP_RADIUS), s(S.HOP_RADIUS))
    ctx:Check("S.SPLIT2.REG.RADIUS_LOCK", "promien skoku = balans (SPLIT_HOP_RADIUS)", S.HOP_RADIUS == bal.SPLIT_HOP_RADIUS,
        s(bal.SPLIT_HOP_RADIUS), s(S.HOP_RADIUS))
    ctx:Check("S.SPLIT2.REG.MAX", "MAX_TARGETS = liczba doplat", S.MAX_TARGETS == #S.COSTS, s(#S.COSTS), s(S.MAX_TARGETS))
    done()
end})

-- ---------------------------------------------------------------- state: funkcje czyste
T.Add("state", {id = "ST.SPLIT2.COST", name = "Splitting: doplaty i progi (sumy z SPLIT_HOP_COSTS)", layer = "L2", run = function(ctx, done)
    local want = CUMS
    for n = 1, NT do
        ctx:Check("ST.SPLIT2.COST.CUM_" .. n, "suma doplat do celu " .. n, S.CumCost(n) == want[n], want[n], S.CumCost(n))
    end
    local g = S.Gates()
    local gotG, wantG, gok = {}, {}, #g == NT - 1
    for i = 2, NT do
        wantG[#wantG + 1] = CUMS[i]
        gotG[#gotG + 1] = s(g[i - 1] and g[i - 1].need)
        if not (g[i - 1] and g[i - 1].need == CUMS[i]) then gok = false end
    end
    ctx:Check("ST.SPLIT2.COST.GATES", "progi w danych (cele 2..MAX = sumy doplat)", gok, table.concat(wantG, "/"), table.concat(gotG, "/"))
    -- {n trafionych, Tricki (bez niepobranych doplat), dalej?, powod}
    for _, c in ipairs({
        {1, CUMS[2] - 1, false, "no_tricks"}, {1, CUMS[2], true}, {2, CUMS[2], false, "no_tricks"}, {2, CUMS[3] - 1, false, "no_tricks"}, {2, CUMS[3], true},
        {3, CUMS[4] - 1, false, "no_tricks"}, {3, CUMS[4], true}, {4, CUMS[NT], true}, {4, 0, false, "no_tricks"}, {NT, CUMS[NT] + 4, false, "max"},
    }) do
        local ok, why = S.CanContinue(c[1], c[2])
        ctx:Check(("ST.SPLIT2.COST.CONT_%d_%d"):format(c[1], c[2]), ("po %d celach, Tricki %d"):format(c[1], c[2]),
            ok == c[3] and (c[4] == nil or why == c[4]), s(c[3]) .. " " .. s(c[4] or ""), s(ok) .. " " .. s(why or ""))
    end
    local mt = {}
    for _, p in ipairs({0, CUMS[2], CUMS[3] - 1, CUMS[3], CUMS[4] - 1, CUMS[NT], CUMS[NT] + 6}) do   -- model: najwiecej celow k, ktorych suma doplat miesci sie w puli (min. 1)
        local k = 1
        for i = 1, NT do if CUMS[i] <= p then k = i end end
        mt[#mt + 1] = {p, k}
    end
    for _, c in ipairs(mt) do
        ctx:Check("ST.SPLIT2.COST.MAX_" .. c[1], ("Tricki %d: maks. celow przy samych trafieniach"):format(c[1]),
            S.MaxTargetsFor(c[1]) == c[2], c[2], S.MaxTargetsFor(c[1]))
    end
    done()
end})

-- Diagnostyka zatrzymania lancucha (cel skoku wybiera silnik - nie ma reguly "najblizszy", sa tylko liczby do analizy).
T.Add("state", {id = "ST.SPLIT2.REMAIN", name = "Splitting: nietrafieni wrogowie w zasiegu ostatniego celu (diagnostyka)", layer = "L2", run = function(ctx, done)
    local k = HR / 9   -- uklad liczony z promienia skoku (skalowany: 9 m = bazowy uklad testu)
    local cands = {
        {g = "a", x = 0, y = 0, z = 0, enemy = true},
        {g = "b", x = 4 * k, y = 0, z = 0, enemy = true},
        {g = "c", x = 0, y = 0, z = 3 * k, enemy = true},
        {g = "d", x = 8.9 * k, y = 0, z = 0, enemy = true},
        {g = "e", x = 9.5 * k, y = 0, z = 0, enemy = true},
        {g = "f", x = 1, y = 0, z = 0, enemy = false},
        {g = "h", x = 1, y = 0, z = 1, enemy = true, dead = true},
    }
    local P = {0, 0, 0}
    local function names(l) local o = {} for _, c in ipairs(l) do o[#o + 1] = c.g end return table.concat(o, ",") end
    local left, vin = S.Remaining(P, cands, {a = true})
    ctx:Check("ST.SPLIT2.REMAIN.SORTED", "wrogowie zywi, nietrafieni, w promieniu skoku, od najblizszego (sam punkt odniesienia pominiety)",
        names(left) == "c,b,d" and vin == 0, "c,b,d / trafionych 0", names(left) .. " / " .. vin)
    left, vin = S.Remaining(P, cands, {a = true, c = true, b = true})
    ctx:Check("ST.SPLIT2.REMAIN.VISITED", "trafieni liczeni osobno (hipoteza: silnik losuje takze trafionych)",
        names(left) == "d" and vin == 2, "d / 2", names(left) .. " / " .. vin)
    left = S.Remaining({4 * k, 0, 0}, cands, {a = true, b = true, c = true, d = true})
    ctx:Check("ST.SPLIT2.REMAIN.FROM_PREV", "zasieg od ostatniego celu (e poza promieniem od a, ale w promieniu od b)", names(left) == "e", "e", names(left))
    left = S.Remaining(P, cands, {a = true, b = true, c = true, d = true})
    ctx:Check("ST.SPLIT2.REMAIN.RADIUS_OUT", "poza promieniem skoku, sojusznik i trup pominiete", #left == 0, 0, #left)
    left = S.Remaining(nil, cands, {})
    ctx:Check("ST.SPLIT2.REMAIN.NOPOS", "brak pozycji = pusto", #left == 0, 0, #left)
    done()
end})

T.Add("state", {id = "ST.SPLIT2.CARRY", name = "Splitting: debuff przenoszony z 1. celu (priorytet)", layer = "L2", run = function(ctx, done)
    local function carry(list)
        local set = U.SetOf(list)
        return S.CarryFamily(R.debuffFamilies, function(n) return set[n] == true end)
    end
    for _, c in ipairs({
        {"BLEED_FIRST", {"AT_POISONED_I", "AT_BLEEDING_II", "AT_BANE_I"}, "BLEEDING"},
        {"BLEED_V", {"AT_POISONED_III", "AT_BLEEDING_V"}, "BLEEDING"},
        {"POISON_OVER_BANE", {"AT_BANE_II", "AT_POISONED_IV"}, "POISONED"},
        {"BURN_OVER_BANE", {"AT_BANE_II", "AT_BURNING_I"}, "BURNING"},
        {"BANE", {"AT_BANE_I", "AT_PRONE"}, "BANE"},
        {"REMOVED_NOT_CARRIED", {"AT_" .. "SLOWED_I", "AT_" .. "EXPOSED"}, nil},
        {"CLEAN", {}, nil},
    }) do
        local got = carry(c[2])
        ctx:Check("ST.SPLIT2.CARRY." .. c[1], table.concat(c[2], "+"), got == c[3], s(c[3]), s(got))
    end
    -- zad. 2 (2026-12-04): bez bazowego Okulawienia; cel 1 i skok bez przeniesienia = pusty pakiet (bez rzutu)
    local p1, p2, p3 = S.PackFor(1, "BLEEDING"), S.PackFor(2, "BLEEDING"), S.PackFor(3, nil)
    ctx:Check("ST.SPLIT2.CARRY.PACK", "pakiety rzutu: cel 1 / skok z przeniesieniem / skok bez",
        table.concat(p1, "+") == "" and table.concat(p2, "+") == "BLEEDING" and table.concat(p3, "+") == "",
        "- | BLEEDING | -", table.concat(p1, "+") .. " | " .. table.concat(p2, "+") .. " | " .. table.concat(p3, "+"))
    done()
end})

-- Obrazenia skoku: ktore statusy Lua naklada (Moc polowa idzie osobno przez Power.Apply). Czyste, bez gry.
T.Add("state", {id = "ST.SPLIT2.HOPDMG", name = "Splitting: obrazenia skoku (status, krytyk, wylaczenie), moj debuff", layer = "L2", run = function(ctx, done)
    local saveD = S.DMG_MODE
    local function st(crit) return table.concat(S.HopStatuses(crit), "+") end
    S.DMG_MODE = "status"
    ctx:Check("ST.SPLIT2.HOPDMG.HIT", "trafienie: obrazenia", st(false) == "AT_SPLIT_DMG", "AT_SPLIT_DMG", st(false))
    ctx:Check("ST.SPLIT2.HOPDMG.CRIT", "krytyk: wariant krytyczny", st(true) == "AT_SPLIT_DMG_CRIT", "AT_SPLIT_DMG_CRIT", st(true))
    S.DMG_MODE = "off"
    ctx:Check("ST.SPLIT2.HOPDMG.OFF", "DMG_MODE off (opcja B, hak w danych): nic z Lua", st(false) == "" and st(true) == "", "", st(true))
    S.DMG_MODE = saveD
    local fams = R.debuffFamilies
    local function any(list) local set = U.SetOf(list) return S.HasAnyOfMine(fams, function(n) return set[n] == true end) end
    ctx:Check("ST.SPLIT2.HOPDMG.MINE_YES", "moj debuff II (Toksyna) liczy sie", any({"AT_POISONED_II"}), true, any({"AT_POISONED_II"}))
    ctx:Check("ST.SPLIT2.HOPDMG.MINE_V", "poziom V tez", any({"AT_BURNING_V"}), true, any({"AT_BURNING_V"}))
    ctx:Check("ST.SPLIT2.HOPDMG.MINE_REMOVED", "usuniete Odsloniecie nie", not any({"AT_" .. "EXPOSED"}), false, any({"AT_" .. "EXPOSED"}))
    ctx:Check("ST.SPLIT2.HOPDMG.MINE_NO", "bez mojego debuffa: brak Mocy", not any({}) and not any({"DEBUFF_CUDZY"}), false, any({}))
    done()
end})

-- P4 (2026-12-08): cel zabity w trakcie lancucha (np. po pierwszym tiku) - skok bez obrazen i bez Mocy (takze przy
-- krytyku). Plan jest czysty, wiec decyzje sprawdzamy bez gry; wykonanie (ApplyStatus/Power.Apply) w hopDamage.
T.Add("state", {id = "ST.SPLIT2.DEADHOP", name = "Splitting: martwy cel przed obrazeniami skoku (P4)", layer = "L2", run = function(ctx, done)
    local function plan(dead, crit)
        local p = S.HopDamagePlan(dead, crit)
        return table.concat(p.statuses, "+"), p.dead
    end
    local list, dead = plan(false, false)
    ctx:Check("ST.SPLIT2.DEADHOP.ALIVE", "zywy cel: status obrazen skoku", list == "AT_SPLIT_DMG" and dead == false,
        "AT_SPLIT_DMG, false", list .. ", " .. s(dead))
    list, dead = plan(false, true)
    ctx:Check("ST.SPLIT2.DEADHOP.ALIVE_CRIT", "zywy cel, krytyk: status krytyczny", list == "AT_SPLIT_DMG_CRIT" and dead == false,
        "AT_SPLIT_DMG_CRIT, false", list .. ", " .. s(dead))
    list, dead = plan(true, false)
    ctx:Check("ST.SPLIT2.DEADHOP.DEAD", "martwy cel: zero statusow (brak obrazen i brak Mocy)", list == "" and dead == true,
        ", true", list .. ", " .. s(dead))
    list, dead = plan(true, true)
    ctx:Check("ST.SPLIT2.DEADHOP.DEAD_CRIT", "martwy cel + krytyk: nadal zero statusow", list == "" and dead == true,
        ", true", list .. ", " .. s(dead))
    done()
end})

-- Reduktor lancucha na atrapie (sekwencje zdarzen jak w AT_ProbeLog: HIT albo CRIT, MISS; krytyk = tylko CRIT).
local function sim(events, opts)
    opts = opts or {}
    local carryCalls = 0
    local env = {carryOf = function() carryCalls = carryCalls + 1 return opts.carry end}
    local ch = S.NewChain("P", opts.target1 == nil and "t1" or opts.target1 or nil, 0, 1)
    if opts.target1 == false then ch.target1 = nil end
    -- jak run/finalize w Mechanics/Splitting.lua: akcja "close" zamyka od razu, dalsze zdarzenia = "stray"
    local rolls, ladder, latecrit, stray, anomaly = {}, 0, 0, 0, 0
    for i, e in ipairs(events) do
        for _, a in ipairs(S.OnEvent(ch, e[1], e[2], i * 10, env)) do
            if a.op == "hit" then
                rolls[#rolls + 1] = a.index .. ":" .. tostring(a.target) .. "=" .. table.concat(a.ids, "+") .. (a.crit and "!" or "")
            elseif a.op == "ladder" then ladder = ladder + 1
            elseif a.op == "latecrit" then latecrit = latecrit + 1
            elseif a.op == "stray" then stray = stray + 1
            elseif a.op == "anomaly" then anomaly = anomaly + 1
            elseif a.op == "close" and not ch.closed then S.Finish(ch, a.reason, env) end
        end
    end
    if not ch.closed then
        S.Finish(ch, nil, env)
        ch.reason = S.StopReason(ch, opts.tricks or 0, opts.remaining)
    end
    return {ch = ch, rolls = table.concat(rolls, " "), ladder = ladder, latecrit = latecrit, stray = stray, anomaly = anomaly, carryCalls = carryCalls}
end

T.Add("state", {id = "ST.SPLIT2.CHAIN", name = "Splitting: lancuch (reduktor, atrapa zdarzen)", layer = "L2", run = function(ctx, done)
    local function chk(id, name, r, want)
        local got = ("hits=%d due=%d reason=%s rolls=[%s] ladder=%d latecrit=%d stray=%d anomaly=%d"):format(r.ch.hits, r.ch.due,
            s(r.ch.reason), r.rolls, r.ladder, r.latecrit, r.stray, r.anomaly)
        ctx:Check("ST.SPLIT2.CHAIN." .. id, name, got == want, want, got)
    end
    local function hitsN(n) local e = {} for i = 1, n do e[i] = {"hit", "t" .. i} end return e end
    local function rollsN(n, carry) local o = {} for i = 1, n do o[i] = i .. ":t" .. i .. "=" .. ((i >= 2 and carry) or "") end return table.concat(o, " ") end
    chk("FULL5", NT .. " trafien (Tricki = suma doplat): doplata = suma, koniec max, przeniesienie raz",
        sim(hitsN(NT), {carry = "BLEEDING", tricks = CUMS[NT]}),
        ("hits=%d due=%d reason=max rolls=[%s] ladder=0 latecrit=0 stray=0 anomaly=0"):format(NT, CUMS[NT], rollsN(NT, "BLEEDING")))
    chk("AFTER_MAX", "zdarzenie po ostatnim celu (pocisk w locie): ignorowane",
        sim(hitsN(NT + 1), {tricks = CUMS[NT]}),
        ("hits=%d due=%d reason=max rolls=[%s] ladder=0 latecrit=0 stray=1 anomaly=0"):format(NT, CUMS[NT], rollsN(NT, "")))
    local r = sim({{"hit", "t1"}, {"hit", "t2"}, {"hit", "t3"}}, {carry = "POISONED"})
    ctx:Check("ST.SPLIT2.CHAIN.CARRY_ONCE", "odczyt debuffow 1. celu raz na lancuch", r.carryCalls == 1, 1, r.carryCalls)
    chk("HOP_MISS", "pudlo skoku: stop, bez doplaty za pudlo, bez rzutu i obrazen",
        sim({{"hit", "t1"}, {"hit", "t2"}, {"miss", "t3"}}, {tricks = CUMS[NT]}),
        "hits=2 due=" .. CUMS[2] .. " reason=miss rolls=[1:t1= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("STRAY_AFTER_MISS", "pocisk w locie po pudle (spawn z danych o skok za pozno): trafienie ignorowane",
        sim({{"hit", "t1"}, {"miss", "t2"}, {"hit", "t3"}}, {tricks = CUMS[NT]}),
        "hits=1 due=0 reason=miss rolls=[1:t1=] ladder=0 latecrit=0 stray=1 anomaly=0")
    chk("FIRST_MISS", "pudlo 1. celu: bez skokow",
        sim({{"miss", "t1"}}, {tricks = CUMS[NT]}),
        "hits=0 due=0 reason=first_miss rolls=[] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("FIRST_CRIT", "krytyk 1. celu (samo CRIT) = szczebel drabinki (raz) + trafienie",
        sim({{"crit", "t1"}, {"hit", "t2"}}, {tricks = CUMS[2]}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t1=! 2:t2=] ladder=1 latecrit=0 stray=0 anomaly=0")
    chk("FIRST_CRIT_LEGACY", "krytyk 1. celu po HIT (stare dane): drabinka raz, trafienie raz",
        sim({{"hit", "t1"}, {"crit", "t1"}, {"hit", "t2"}}, {tricks = CUMS[2]}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t1= 2:t2=] ladder=1 latecrit=0 stray=0 anomaly=0")
    chk("HOP_CRIT", "krytyk skoku (samo CRIT): trafienie z flaga krytyku, bez drabinki (P2: krytyki skokow zostaja)",
        sim({{"hit", "t1"}, {"crit", "t2"}}, {tricks = CUMS[2]}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t1= 2:t2=!] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("HOP_CRIT_LEGACY", "krytyk skoku po HIT: obrazenia juz poszly bez krytyka (latecrit, dane maja rozlaczac)",
        sim({{"hit", "t1"}, {"hit", "t2"}, {"crit", "t2"}}, {tricks = CUMS[2]}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t1= 2:t2=] ladder=0 latecrit=1 stray=0 anomaly=0")
    chk("NO_TRICKS_0", "za malo Trickow na 2. cel: tylko 1. cel",
        sim({{"hit", "t1"}}, {tricks = CUMS[2] - 1}),
        "hits=1 due=0 reason=no_tricks rolls=[1:t1=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("NO_TARGET", "stac na skok, brak wroga w zasiegu",
        sim({{"hit", "t1"}, {"hit", "t2"}}, {tricks = CUMS[3], remaining = 0}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_target rolls=[1:t1= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("ENGINE", "stac i byl wrog w zasiegu, a silnik nie skoczyl: 'engine' (diagnostyka zatrzymania)",
        sim({{"hit", "t1"}, {"hit", "t2"}}, {tricks = CUMS[3], remaining = 2}),
        "hits=2 due=" .. CUMS[2] .. " reason=engine rolls=[1:t1= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("UNKNOWN", "stac, brak diagnostyki (API niedostepne): 'stopped'",
        sim({{"hit", "t1"}, {"hit", "t2"}}, {tricks = CUMS[3]}),
        "hits=2 due=" .. CUMS[2] .. " reason=stopped rolls=[1:t1= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("DUPLICATE", "powtorzone zdarzenie tego samego celu: bez skutku",
        sim({{"hit", "t1"}, {"hit", "t1"}, {"hit", "t2"}, {"hit", "t2"}}, {tricks = CUMS[3] - 1}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t1= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("FIRST_EVENT_LOST", "brak zdarzenia 1. celu (pierwsze na t2): 1. cel wywnioskowany",
        sim({{"hit", "t2"}}, {tricks = CUMS[2]}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t1= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    chk("NO_TARGET1", "bez UsingSpellOnTarget: 1. cel = pierwsze zdarzenie",
        sim({{"hit", "t9"}, {"hit", "t2"}}, {tricks = CUMS[2], target1 = false}),
        "hits=2 due=" .. CUMS[2] .. " reason=no_tricks rolls=[1:t9= 2:t2=] ladder=0 latecrit=0 stray=0 anomaly=0")
    done()
end})

-- audyt B6 (decyzja autora 2026-12-04): przeniesienie debuffu na skok = k20 od K20_SPLIT_CARRY_DC bez ulatwienia (jak Salwa i Przebicie).
T.Add("state", {id = "ST.SPLIT2.CARRY_DC", name = "Splitting: przeniesienie debuffu k20 od K20_SPLIT_CARRY_DC bez ulatwienia (B6)", layer = "L2", run = function(ctx, done)
    local real = S.GetDebuffRoll()
    local seen = nil
    S.SetDebuffRoll({VERSION = "spy", RollAndApply = function(caster, target, ids, opts)
        seen = {caster = caster, target = target, ids = ids, opts = opts}
        return {rolled = true, roll = {ok = true}, apply = {}}
    end})
    local ok, res = pcall(S.RollDebuffs, {caster = "c1"}, {index = 2, target = "t2", ids = {"BLEEDING"}})
    S.SetDebuffRoll(real)
    ctx:Check("ST.SPLIT2.CARRY_DC.CALL", "RollAndApply wolane dla skoku", ok and seen ~= nil, "wywolanie", ok and s(seen ~= nil) or s(res))
    local o = seen and seen.opts or {}
    ctx:Check("ST.SPLIT2.CARRY_DC.DC", "prog k20 = Splitting.CARRY_DC = balans K20_SPLIT_CARRY_DC", o.dc == R.balance.K20_SPLIT_CARRY_DC and S.CARRY_DC == R.balance.K20_SPLIT_CARRY_DC, R.balance.K20_SPLIT_CARRY_DC, s(o.dc))
    ctx:Check("ST.SPLIT2.CARRY_DC.ADV", "bez ulatwienia (advantage = false)", o.advantage == false, "false", s(o.advantage))
    ctx:Check("ST.SPLIT2.CARRY_DC.WHY", "napis logu split#2", o.why == "split#2", "split#2", s(o.why))
    local okE, resE = pcall(S.RollDebuffs, {caster = "c1"}, {index = 3, target = "t3", ids = {}})
    ctx:Check("ST.SPLIT2.CARRY_DC.EMPTY", "brak debuffu do przeniesienia = bez rzutu", okE and resE.skipped == "empty", "empty", okE and s(resE.skipped) or s(resE))
    done()
end})

-- ---------------------------------------------------------------- live (flaky): Osi.UseSpell, prawdziwe skoki silnika
-- UseSpell: starter prawdopodobnie bez rzutu i bez kosztu (raport 22:44); skoki rzucaja normalnie. Doplaty pobiera Lua niezaleznie
-- od sciezki kosztu, wiec Tricki po rzucie sa sprawdzalne.
T.Add("live", {id = "L2.SPLIT2", name = "Splitting: lancuch, obrazenia skokow, doplaty, blokada, przeniesienie, pudlo skoku", layer = "L2", needsAT = true,
    minLevel = T.Lvl(S.SPELL), timeout = 90000,
    run = function(ctx, done)
        local ds
        local DR = S.GetDebuffRoll()
        -- tricks: liczba albo funkcja (pula znana dopiero po EnsureCombat)
        local function cast(tricks, prep, check)
            return function(nxt)
                for _, d in ipairs(ds) do ctx:CleanDummy(d) end
                ctx:PrepTricks()
                -- U11 (2026-12-03): przy cost=runner Ctx:Cast odejmuje koszt bazowy przed rzutem; "tricks" = pula na doplaty po nim
                local base = ctx.costPath == "runner" and T.SpellTricks(S.SPELL) or 0
                U.SetResource(ctx.char, (type(tricks) == "function" and tricks() or tricks) + base)
                ctx:ForceHit()
                if prep then prep() end
                if DR and DR.ForceRolls then DR.ForceRolls({20, 20, 20, 20, 20, 20, 20, 20, 20, 20}) end
                local before = S.Last(ctx.char)
                local t0 = before and before.t or -1
                ctx:Wait(300, function() ctx:Cast(S.SPELL, ds[1], 1500, function(ok, why)
                    if not ok then ctx:Skip("L2.SPLIT2", "rzut", s(why)) return nxt() end
                    ctx:Poll(9000, function() local l = S.Last(ctx.char) return l ~= nil and l.t ~= t0 end, function(seen)
                        if DR and DR.ForceRolls then DR.ForceRolls(nil) end
                        ctx:Unforce()
                        if not seen then ctx:Skip("L2.SPLIT2", "lancuch", "brak podsumowania M.Last (listener / hak AT_Split_Track?)") return nxt() end
                        -- obrazenia skokow przychodza z Lua chwile po zdarzeniu: krotki odstep przed odczytem HP
                        ctx:Wait(400, function() check(S.Last(ctx.char)) nxt() end)
                    end)
                end) end)
            end
        end
        local function idx(g) for i, d in ipairs(ds) do if U.Guid(d) == g then return i end end return "?" end
        local function orderTxt(l)
            local out = {}
            for i, g in ipairs(l.order or {}) do out[#out + 1] = "m" .. idx(g) .. ":" .. s(l.outcomes[i]) end
            return table.concat(out, ",")
        end
        local function hpTxt(g)
            local hp, mx = U.HP(g)
            return ("%s/%s"):format(s(hp), s(mx))
        end
        local _, max
        T.Seq(ctx, {
            function(nxt) ctx:EnsureCombat(function(ok, why)
                if not ok then ctx:Skip("L2.SPLIT2", "Splitting w walce", why) return done() end
                _, max = U.GetResource(ctx.char)
                ctx:Dummies(3, function(l, w)
                    if not l then ctx:Skip("L2.SPLIT2", "manekiny", w) return done() end
                    ds = l
                    ctx:Diag("Splitting, uklad: %s", (ctx:DummyLayout(ds)))
                    nxt()
                end)
            end) end,
            -- pelna pula (do 5): 3 manekiny = 3 cele, doplata 1 + 2, przeniesiona Krwawa rana (priorytet nad Toksyna)
            cast(function() return math.min(max or 0, NT) end, function()
                ctx:Apply(ds[1], "AT_BLEEDING_I", 3) ctx:Apply(ds[1], "AT_POISONED_I", 3)
            end, function(l)
                local t = math.min(max or 0, NT)
                local maxT = S.MaxTargetsFor(t)
                local wantHits = math.min(3, maxT)
                -- silnik sam wybiera kolejny cel (dowolny wrog w 9 m): moga trafic sie obce postacie z otoczenia testu
                local isDummy, foreign, uniq, seen = {}, {}, true, {}
                for _, d in ipairs(ds) do isDummy[U.Guid(d)] = true end
                for _, g in ipairs(l.order or {}) do
                    if seen[g] then uniq = false end
                    seen[g] = true
                    if not isDummy[g] then foreign[#foreign + 1] = s(g) end
                end
                ctx:Check("L2.SPLIT2.HITS", ("Tricki %d: trafione cele (min %d, max %d, unikalne)"):format(t, wantHits, maxT),
                    uniq and l.hits >= wantHits and l.hits <= maxT, ("%d..%d, unikalne"):format(wantHits, maxT), ("%s, unikalne %s"):format(s(l.hits), s(uniq)),
                    ("obcych celow: %d; %s, powod %s"):format(#foreign, orderTxt(l), s(l.reason)))
                if maxT >= 3 then
                    local got = 0
                    for _, d in ipairs(ds) do if seen[U.Guid(d)] then got = got + 1 end end
                    ctx:Check("L2.SPLIT2.HITS_DUMMIES", "wszystkie 3 manekiny trafione", got == 3, "3 manekiny", got, orderTxt(l))
                end
                if #foreign > 0 then ctx:Diag("L2.SPLIT2.HITS_FOREIGN obce cele w lancuchu (%d): %s", #foreign, table.concat(foreign, ", ")) end
                ctx:Check("L2.SPLIT2.CHARGE", "doplata = suma za trafione skoki", l.charged == S.CumCost(l.hits) and ctx:Tricks() == t - S.CumCost(l.hits),
                    ("%d, Tricki %d"):format(S.CumCost(l.hits), t - S.CumCost(l.hits)), ("%s, Tricki %s"):format(s(l.charged), s(ctx:Tricks())))
                ctx:Check("L2.SPLIT2.CARRY_PICK", "przenoszona rodzina: Krwawa rana", l.carry == "BLEEDING", "BLEEDING", s(l.carry))
                for i = 2, l.hits do
                    local g = l.order[i]
                    if not isDummy[g] then
                        ctx:Diag("L2.SPLIT2.CARRY.%d pominiety: obcy cel %s", i, s(g))
                    else
                        local bleed = U.HasStatus(g, "AT_BLEEDING_I") or U.HasStatus(g, "AT_BLEEDING_II")
                        local poison = U.HasStatus(g, "AT_POISONED_I") or U.HasStatus(g, "AT_POISONED_II")
                        if DR and DR.ForceRolls then
                            ctx:Check("L2.SPLIT2.CARRY." .. i, ("cel %d (m%s): Krwawienie, bez Zatrucia"):format(i, idx(g)),
                                bleed and not poison, "Krwawienie, bez Zatrucia", ("Krwawienie %s, Zatrucie %s"):format(s(bleed), s(poison)))
                        else
                            ctx:Check("L2.SPLIT2.CARRY." .. i, ("cel %d: bez Toksyny (rzut k20 losowy)"):format(i), not poison, "bez Toksyny", s(poison))
                        end
                    end
                end
                -- wariant A: obrazenia skokow robi Lua (status AT_SPLIT_DMG) + Moc polowa (Power.lua): kazdy trafiony skok ma uszczuplone HP
                for i = 2, l.hits do
                    local g = l.order[i]
                    if isDummy[g] then
                        local hp, mx = U.HP(g)
                        ctx:Check("L2.SPLIT2.HOP_DMG." .. i, ("cel %d (m%s): obrazenia skoku (HP < max)"):format(i, idx(g)),
                            hp ~= nil and mx ~= nil and hp < mx, "HP < max", hpTxt(g),
                            ("statusy: %s"):format(Ext.Json.Stringify((l.rolls[i] and l.rolls[i].damage) or {})))
                    else
                        ctx:Diag("L2.SPLIT2.HOP_DMG.%d pominiety: obcy cel %s", i, s(g))
                    end
                end
                local visited = 0
                for _, d in ipairs(ds) do if U.HasStatus(d, "AT_SPLIT_VISITED") then visited = visited + 1 end end
                ctx:Check("L2.SPLIT2.CLEANUP", "AT_SPLIT_VISITED zdjety po lancuchu", visited == 0, 0, visited)
                ctx:Check("L2.SPLIT2.CLEANUP_STOP", "AT_SPLIT_STOP zdjety ze strzelca", not U.HasStatus(ctx.char, S.STOP), "brak", s(U.HasStatus(ctx.char, S.STOP)))
            end),
            -- blokada: Tricki = suma na 2 cele (prog 3. celu wyzej), doplata = suma, zostaje 0
            cast(CUMS[2], nil, function(l)
                ctx:Check("L2.SPLIT2.GATE_1", "Tricki = prog 2. celu: 2 cele, doplata = suma", l.hits == 2 and l.charged == CUMS[2] and ctx:Tricks() == 0,
                    "2 cele, " .. CUMS[2] .. ", Tricki 0", ("%d cele, %s, Tricki %s"):format(l.hits, s(l.charged), s(ctx:Tricks())), orderTxt(l))
            end),
            cast(CUMS[2] - 1, nil, function(l)
                ctx:Check("L2.SPLIT2.GATE_0", "Tricki ponizej progu 2. celu: tylko 1. cel, bez doplaty", l.hits == 1 and l.charged == 0 and ctx:Tricks() == 0,
                    "1 cel, 0", ("%d cele, %s, Tricki %s"):format(l.hits, s(l.charged), s(ctx:Tricks())), orderTxt(l))
            end),
            -- pudlo skoku: KP +100 na m2 i m3 (ktorykolwiek silnik wybierze), Ace: znacznik na chybionym celu, brak obrazen
            cast(function() return math.min(max or 0, NT) end, function()
                ctx:Boost(ds[2], "AC(100)") ctx:Boost(ds[3], "AC(100)")
                ctx.splitHpBefore = {}
                for _, d in ipairs(ds) do ctx.splitHpBefore[U.Guid(d)] = U.HP(d) end
            end, function(l)
                if l.reason ~= "miss" then
                    ctx:Skip("L2.SPLIT2.MISS", "pudlo skoku", ("brak pudla skoku (UseSpell pomija rzut skokow?): %s, powod %s"):format(orderTxt(l), s(l.reason)))
                    return
                end
                local g = l.order[#l.order]
                ctx:Check("L2.SPLIT2.MISS", "pudlo skoku: stop, bez doplaty", l.hits == 1 and l.charged == 0, "1 cel, 0", ("%d, %s"):format(l.hits, s(l.charged)), orderTxt(l))
                ctx:Check("L2.SPLIT2.MISS_NODMG", "pudlo skoku: brak obrazen z Lua i z danych (wariant A)", (function()
                    local hp = U.HP(g)
                    local b4 = ctx.splitHpBefore and ctx.splitHpBefore[U.Guid(g)]
                    return hp ~= nil and b4 ~= nil and hp >= b4
                end)(), "HP = sprzed strzalu (" .. s(ctx.splitHpBefore and ctx.splitHpBefore[U.Guid(g)]) .. ")", hpTxt(g))
                ctx:Check("L2.SPLIT2.MISS_ACE", "As w rekawie: znacznik na chybionym celu skoku", U.HasStatus(g, "AT_ACE_MARK"), "AT_ACE_MARK", s(U.HasStatus(g, "AT_ACE_MARK")))
            end),
            function(nxt)
                local st = S.Stats()
                ctx:Check("L2.SPLIT2.NO_LATECRIT", "dane rozlaczaja HIT i CRIT (brak krytykow po HIT)", st.lateCrit == 0, 0, st.lateCrit, "liczniki: " .. Ext.Json.Stringify(st))
                ctx:Check("L2.SPLIT2.DMG_APPLIED", "statusy obrazen skokow nalozone bez bledu", st.dmgFailed == 0 and st.dmgApplied >= st.hops, "dmgFailed 0, dmgApplied >= hops",
                    ("dmgFailed %d, dmgApplied %d, hops %d"):format(st.dmgFailed, st.dmgApplied, st.hops))
                ctx:Check("L2.SPLIT2.NO_DEBT", "doplaty bez niedoboru", st.debt == 0, 0, st.debt)
                ctx:Check("L2.SPLIT2.NO_ANOMALY", "bez anomalii reduktora", st.anomaly == 0, 0, st.anomaly)
                nxt()
            end,
        }, done)
    end})

return true
