-- Szybkie sztuczki 1/2/4/8 (Mechanics/QuickTricks.lua), Showman + Wielki pokaz (Mechanics/Showman.lua), drabinka zwrotow
-- (Mechanics/Ladder.lua, od poz. 8). Przeniesione ze starej klasy (QuickTricks.lua, Showman.lua, Ladder.lua) wg v4: listy z makr
-- ({{SPELLID_OR:ACE}} zamiast list SHOW_ARMED / LADDER), bez Echa, Szybkie sztuczki od poz. 4, Wielki final = prog 0.
-- static: dane stalej pasywki (bez przelacznika od 2026-12-10), progow, premii, wskaznika i hakow; state: funkcje czyste (wybor statusu,
-- plan operacji, rozliczenie AT_QUICK_EV, Show, drabinka).
local R = Ext.Require("Core/Registry.lua")
local U = Ext.Require("Core/Util.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local SH = Ext.Require("Mechanics/Showman.lua")
local LD = Ext.Require("Mechanics/Ladder.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local QC = R.balance.QUICK_COSTS   -- doplaty Szybkich sztuczek za kolejne uzycia w turze (balans.json)
local function qs(k) return "AT_QUICK_COST_" .. QC[k] end

local s, has = K.s, K.contains

-- Brakujace wpisy listy w polu (SpellId('X') or ...): zwraca liste brakow.
local function missingIds(text, list)
    local miss = {}
    for _, id in ipairs(list or {}) do
        if not has(text, "SpellId('" .. id .. "')") then miss[#miss + 1] = id end
    end
    return miss
end

local function extraIds(text, list)
    local want, extra = U.SetOf(list or {}), {}
    for id in tostring(text or ""):gmatch("SpellId%('([%w_]+)'%)") do if not want[id] then extra[#extra + 1] = id end end
    return extra
end

-- ================================================================ Szybkie sztuczki
T.Add("static", {id = "S.QUICK2", name = "Szybkie sztuczki: stala pasywka i progi (0 + QUICK_COSTS) w danych", layer = "L3", run = function(ctx, done)
    K.exists(ctx, "S.QUICK2.STATUS." .. QT.EV, QT.EV)
    for cost, n in pairs(QT.COST_STATUS) do
        local v, exists = K.field(n, "Boosts")
        if cost == 0 then
            -- prog 0 (Wielki final): osobny test S.QUICK2.COST0
        elseif not exists then
            ctx:Check("S.QUICK2.COST." .. n, n .. " istnieje", false, "istnieje", "brak")
        elseif v == nil then
            ctx:Skip("S.QUICK2.COST." .. n, n .. ".Boosts", "pole Boosts nieczytelne w Ext.Stats (VERIFY)")
        else
            v = tostring(v)
            local ok = has(v, "ModifyUseCosts(Add,AT_Tricks," .. cost .. ",0)")
                and has(v, "IF(not HasActionResource('ActionPoint',1,0,false,false,context.Source) and not HasStatus('AT_IN_SHADOW',context.Source)")   -- G7b
                and has(v, "ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)")
            ctx:Check("S.QUICK2.COST." .. n, n .. ": +" .. cost .. " Trickow, akcja 0, tylko po zuzyciu akcji, poza cieniem", ok, "zgodne", ok and "zgodne" or v:sub(1, 200))
        end
    end
    -- prog 0 (Wielki final): bez doplaty, tylko akcja 0
    local v0 = K.field(QT.COST_STATUS_FINALE, "Boosts")
    if v0 == nil then
        ctx:Skip("S.QUICK2.COST0", QT.COST_STATUS_FINALE .. ".Boosts", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.QUICK2.COST0", "prog 0 (Wielki final): akcja 0, bez doplaty Trickow", has(v0, "ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)")
            and not has(v0, "ModifyUseCosts(Add,AT_Tricks"), "akcja 0, bez Add", s(v0):sub(1, 200))
        -- wariant B (autor 2026-12-11): prog 0 bez warunku akcji (darmowe uzycia takze przy wolnej akcji)
        ctx:Check("S.QUICK2.COST0.NO_ACTION_COND", "prog 0: bez warunku akcji (Wielki final przy wolnej akcji)", not has(v0, "HasActionResource"), "bez HasActionResource", s(v0):sub(1, 160))
    end
    local v0s = K.field("AT_QUICK_SHADOW_0", "Boosts")
    if v0s == nil then
        ctx:Skip("S.QUICK2.COST0.SHADOW_NO_ACTION", "AT_QUICK_SHADOW_0.Boosts", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.QUICK2.COST0.SHADOW_NO_ACTION", "cien w progu 0: bez warunku akcji, akcja 0", not has(v0s, "HasActionResource") and has(v0s, "ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)"), "bez HasActionResource", s(v0s):sub(1, 160))
    end
    local vis = K.field("AT_IN_SHADOW", "Boosts")
    if vis == nil then
        ctx:Skip("S.QUICK2.COST0.SHADOW_EXCLUDED", "AT_IN_SHADOW.Boosts", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.QUICK2.COST0.SHADOW_EXCLUDED", "AT_IN_SHADOW ustepuje progowi 0 (bez dwoch wariantow tego samego skilla)", has(vis, "not HasStatus('AT_QUICK_COST_0',context.Source)"), "jest", s(vis):sub(1, 160))
    end
    -- cien (G7b): w cieniu z Szybkimi sztuczkami doplata N-1 w osobnym statusie AT_QUICK_SHADOW_<N>
    for cost, st in pairs(QT.COST_STATUS) do
        local sh = "AT_" .. "QUICK_SHADOW_" .. cost
        K.checkField(ctx, "S.QUICK2.SHADOW_LINK." .. cost, st, "OnApplyFunctors", {sh})
        local v = K.field(sh, "Boosts")
        if v ~= nil then
            local ok = has(v, "HasStatus('AT_IN_SHADOW',context.Source)") and has(v, "ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)")
            if cost - R.balance.SHADOW_DISCOUNT >= 1 then ok = ok and has(v, "ModifyUseCosts(Add,AT_Tricks," .. (cost - R.balance.SHADOW_DISCOUNT) .. ",0)") else ok = ok and not has(v, "ModifyUseCosts(Add,AT_Tricks") end
            ctx:Check("S.QUICK2.SHADOW." .. sh, sh .. ": doplata " .. math.max(0, cost - R.balance.SHADOW_DISCOUNT) .. " w cieniu", ok, "zgodne", s(v):sub(1, 200))
        else
            ctx:Skip("S.QUICK2.SHADOW." .. sh, sh .. ".Boosts", "pole nieczytelne w Ext.Stats (VERIFY)")
        end
    end
    -- stala pasywka (bez przelacznika, decyzja autora 2026-12-10)
    local b, exB = K.field("AT_QuickTricks", "Boosts")
    if not exB then
        ctx:Check("S.QUICK2.TOGGLE", "AT_QuickTricks istnieje", false, "istnieje", "brak")
    else
        ctx:Check("S.QUICK2.TOGGLE.NO_VARIANT", "AT_QuickTricks bez UnlockSpellVariant (warianty w progach)", K.empty(b) or not has(b, "UnlockSpellVariant"), "puste", s(b))
        -- blokada tylko przez koszt skilla z doplata (decyzja autora 2026-12-05), bez EnabledConditions
        local ec, ctxE = K.field("AT_QuickTricks", "EnabledConditions"), K.field("AT_QuickTricks", "EnabledContext")
        ctx:Check("S.QUICK2.TOGGLE.ALWAYS", "pasywka bez EnabledConditions", K.empty(ec) and K.empty(ctxE), "puste", s(ec))
        K.checkField(ctx, "S.QUICK2.TOGGLE.HOOK", "AT_QuickTricks", "StatsFunctors", {"ApplyStatus(SELF,AT_QUICK_EV,100,0)"})
        -- Zawsze aktywne, bez przelacznika na pasku (decyzja autora 2026-12-10)
        local props, tOn = s(K.field("AT_QuickTricks", "Properties")), K.field("AT_QuickTricks", "ToggleOnFunctors")
        ctx:Check("S.QUICK2.ALWAYS.NO_TOGGLE", "AT_QuickTricks bez IsToggled i ToggleOnFunctors", not has(props, "IsToggled") and K.empty(tOn), "brak", props)
    end
    -- lista z rejestru: skille za akcje (bez Detonatora i Splittingu-skokow)
    local q = U.SetOf(R.lists.QUICK)
    ctx:Check("S.QUICK2.LIST", "QUICK: Lacerating, Salwa, Aimed, Split, Piercing tak; Detonator, skoki, Szybka reka nie",
        q.AT_Lacerating_Bleed and q.AT_Volley and q.AT_Aimed and q.AT_Split and q.AT_Piercing_I and not q.AT_Detonator and not q.AT_Split_Hop and not q.AT_Sleight,
        "tak", "nie")
    -- progi w Lua = tabela licznika
    local bad = {}
    for _, c in ipairs(TC.QUICK_COSTS) do if not QT.COST_STATUS[c] then bad[#bad + 1] = c end end
    ctx:Check("S.QUICK2.COSTS_MATCH", "TurnCounter.QUICK_COSTS = statusy progu", #bad == 0, table.concat(QC, ","), #bad == 0 and "ok" or table.concat(bad, ","))
    ctx:Check("S.QUICK2.MODES", "tryby domyslne", QT.GATES[QT.GATE] and QT.SWAPS[QT.SWAP], "gate/swap znane", QT.GATE .. "/" .. QT.SWAP)
    -- bez przelacznika IF(HasActionResource) w progu liczy sie przy nalozeniu (T1.1): domyslnie odswiezanie po zmianie akcji
    ctx:Check("S.QUICK2.REFRESH", "GATE refresh domyslnie + QuickTricks.Refresh", QT.GATE == "refresh" and type(QT.Refresh) == "function",
        "refresh + funkcja", QT.GATE .. " / " .. type(QT.Refresh))
    local sh = false
    for _, n in ipairs(QT.REFRESH_ALSO or {}) do if n == "AT_IN_SHADOW" then sh = true end end
    ctx:Check("S.QUICK2.REFRESH_SHADOW", "odswiezanie obejmuje AT_IN_SHADOW (IF(HasActionResource) w Boosts)", sh, "jest", K.yn(sh))
    ctx:Check("S.QUICK2.NO_RUSH", "bez Rozpedu (usuniety): brak kary i pasywki", QT.PEN == nil and QT.PenaltyFor == nil, "brak", "jest")
    done()
end})

T.Add("state", {id = "ST.QUICK2", name = "Szybkie sztuczki: wybor progu, plan i prog w trakcie rzutu (czyste)", layer = "L3", run = function(ctx, done)
    local sfc = {{0, "AT_QUICK_COST_0"}}
    for k = 1, #QC do sfc[#sfc + 1] = {QC[k], qs(k)} end
    sfc[#sfc + 1] = {QC[#QC] * 2, qs(#QC)}   -- ponad ostatni prog: nasycenie
    for _, c in ipairs(sfc) do
        ctx:Check("ST.QUICK2.STATUS_FOR_" .. c[1], "prog " .. c[1], QT.StatusFor(c[1]) == c[2], c[2], QT.StatusFor(c[1]))
    end
    local function plan(have, want, gate)
        local out = {}
        for _, op in ipairs(QT.Plan(have, want, gate)) do out[#out + 1] = op[1] .. ":" .. op[2]:gsub("^.*_", "") end
        return table.concat(out, " ")
    end
    local cases = {
        {"EMPTY_APPLY", {}, qs(1), nil, "apply:" .. QC[1]},
        {"SAME_NOOP", {[qs(1)] = true}, qs(1), nil, ""},
        {"SWAP", {[qs(1)] = true}, qs(2), nil, "remove:" .. QC[1] .. " apply:" .. QC[2]},
        {"CLEAN_EXTRA", {[qs(2)] = true, [qs(#QC)] = true}, qs(#QC), nil, "remove:" .. QC[2]},
        {"NO_PASSIVE", {[qs(3)] = true}, nil, nil, "remove:" .. QC[3]},
        {"REFRESH", {[qs(2)] = true}, qs(2), "refresh", "apply:" .. QC[2]},
        {"READD", {[qs(2)] = true}, qs(2), "readd", "remove:" .. QC[2] .. " apply:" .. QC[2]},
        {"DATA_NOOP", {[qs(2)] = true}, qs(2), "data", ""},
        {"FINALE_SWAP", {[qs(3)] = true}, "AT_QUICK_COST_0", nil, "remove:" .. QC[3] .. " apply:0"},
    }
    for _, c in ipairs(cases) do
        local got = plan(c[2], c[3], c[4])
        ctx:Check("ST.QUICK2.PLAN." .. c[1], c[1], got == c[5], c[5] == "" and "(nic)" or c[5], got == "" and "(nic)" or got)
    end
    -- prog w trakcie rzutu: defer pokazuje zaplacony, now od razu nowy
    local st = {combat = "C", inTurn = true, quick = 1}
    ctx:Check("ST.QUICK2.SHOWN.DEFER", "w trakcie rzutu (defer): stary prog", QT.ShownCost(st, {cost = QC[1]}, "defer") == QC[1], QC[1], QT.ShownCost(st, {cost = QC[1]}, "defer"))
    ctx:Check("ST.QUICK2.SHOWN.NOW", "w trakcie rzutu (now): nowy prog", QT.ShownCost(st, {cost = QC[1]}, "now") == QC[2], QC[2], QT.ShownCost(st, {cost = QC[1]}, "now"))
    ctx:Check("ST.QUICK2.SHOWN.IDLE", "po rzucie: prog z licznika", QT.ShownCost(st, nil, "defer") == QC[2], QC[2], QT.ShownCost(st, nil, "defer"))
    local fin = {combat = "C", inTurn = true, quick = 1, finale = true, finaleAt = 0}
    ctx:Check("ST.QUICK2.SHOWN.FINALE", "Wielki final: po 1 uzyciu prog 0", QT.ShownCost(fin, nil, "defer") == 0, 0, QT.ShownCost(fin, nil, "defer"))
    -- reset i koniec tury: prog startowy (wymaganie autora; licznik: ST.TURN2.MARKERS)
    local ended = QT.ShownCost(TC.EndTurn({combat = "C", inTurn = true, quick = 3}), nil, "defer")
    ctx:Check("ST.QUICK2.SHOWN.END_TURN", "koniec tury: pierwszy prog", ended == QC[1], QC[1], ended)
    -- rozliczenie AT_QUICK_EV bez przelacznika (2026-12-10): znacznik przy kazdym rzucie z listy QUICK; liczy sie tylko przy progu
    -- nalozonym przy akcji 0 (armed), 1. uzycie za akcje bez liczenia; Uklon wygrywa tylko w trybie Szybkich sztuczek
    for _, c in ipairs({{"ACTION", false, false, "action"}, {"ACTION_BOW", false, true, "action"}, {"ARMED", true, false, "count"},
                        {"ARMED_BOW", true, true, "bow"}, {"UNKNOWN", nil, false, "count"}}) do
        local got = QT.UseKind(c[2], c[3])
        ctx:Check("ST.QUICK2.USE_KIND." .. c[1], ("akcja zuzyta %s, Uklon %s"):format(s(c[2]), s(c[3])), got == c[4], c[4], got)
    end
    -- Wielki final przy wolnej akcji (wariant B, autor 2026-12-11): prog 0 uzbrojony niezaleznie od akcji, progi 1/2/4/8 tylko przy akcji zuzytej
    local c0 = QT.COST_STATUS_FINALE
    for _, c in ipairs({{"0_FREE", c0, false, true}, {"0_SPENT", c0, true, true}, {"0_UNREADABLE", c0, nil, true},
                        {"1_FREE", qs(1), false, false}, {"1_SPENT", qs(1), true, true}, {"1_UNREADABLE", qs(1), nil, nil}}) do
        local got = QT.ArmedFor(c[2], c[3])
        ctx:Check("ST.QUICK2.ARMED_FOR." .. c[1], ("prog %s, akcja zuzyta %s"):format(c[2], s(c[3])), got == c[4], s(c[4]), s(got))
    end
    ctx:Check("ST.QUICK2.FINALE_FREE.KIND_FREE", "3 darmowe uzycia przy wolnej akcji: liczone (count)", QT.UseKind(QT.ArmedFor(c0, false), false) == "count", "count", QT.UseKind(QT.ArmedFor(c0, false), false))
    ctx:Check("ST.QUICK2.FINALE_FREE.KIND_4TH", "4. uzycie przy wolnej akcji (prog 1): zwykla akcja, bez liczenia", QT.UseKind(QT.ArmedFor(qs(1), false), false) == "action", "action", QT.UseKind(QT.ArmedFor(qs(1), false), false))
    ctx:Check("ST.QUICK2.FINALE_FREE.KIND_BOW", "Uklon wygrywa z darmowym uzyciem finalu (bow, bez liczenia)", QT.UseKind(QT.ArmedFor(c0, false), true) == "bow", "bow", QT.UseKind(QT.ArmedFor(c0, false), true))
    -- odswiezenie AT_IN_SHADOW przy zmianie progu 0 (T1.1)
    for _, c in ipairs({{"APPLY0", {{"remove", qs(1)}, {"apply", c0}}, true}, {"REMOVE0", {{"remove", c0}, {"apply", qs(1)}}, true},
                        {"REFRESH0", {{"apply", c0}}, true}, {"OTHER", {{"remove", qs(1)}, {"apply", qs(2)}}, false}, {"EMPTY", {}, false}}) do
        local got = QT.TouchesFinale(c[2])
        ctx:Check("ST.QUICK2.FINALE_FREE.TOUCH_" .. c[1], "zmiana progu 0 wymaga odswiezenia AT_IN_SHADOW: " .. c[1], got == c[3], s(c[3]), s(got))
    end
    -- prog po kolejnych uzyciach finalu (akcja wolna): 0, 0, 0, potem FINALE_COSTS[1]
    local seq = {}
    for u = 0, TC.FINALE_FREE do seq[#seq + 1] = QT.ShownCost({combat = "C", inTurn = true, quick = u, finale = true, finaleAt = 0}, nil, "defer") end
    local want = {}
    for u = 0, TC.FINALE_FREE - 1 do want[#want + 1] = 0 end
    want[#want + 1] = TC.FINALE_COSTS[1]
    ctx:Check("ST.QUICK2.FINALE_FREE.SEQ", "prog po uzyciach 0..FINALE_FREE_USES: 0 x N, potem FINALE_COSTS[1]", table.concat(seq, ",") == table.concat(want, ","), table.concat(want, ","), table.concat(seq, ","))
    done()
end})

-- ================================================================ Showman i Wielki pokaz
T.Add("static", {id = "S.SHOW2", name = "Showman: pasywka, premia (lista ACE), wskaznik, aura, Wielki pokaz", layer = "L3", run = function(ctx, done)
    for _, n in ipairs({SH.PASSIVE, SH.ARMED, SH.FINALE, "AT_SHOW_ALLY", SH.GRAND_PASSIVE, SH.GRAND, SH.LEVELS[1], SH.LEVELS[2], SH.LEVELS[3], SH.LEVELS[4]}) do
        K.exists(ctx, "S.SHOW2.EXISTS." .. n, n)
    end
    local b = K.field(SH.ARMED, "Boosts")
    if b == nil then
        ctx:Skip("S.SHOW2.ARMED.LIST", "AT_SHOW_ARMED.Boosts", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        local miss, extra = missingIds(b, R.lists.ACE), extraIds(b, R.lists.ACE)
        ctx:Check("S.SHOW2.ARMED.LIST", "premia: lista = ACE z rejestru (" .. #(R.lists.ACE or {}) .. ")", #miss + #extra == 0 and #(R.lists.ACE or {}) > 0,
            "zgodna", "brak [" .. table.concat(miss, ",") .. "] nadmiar [" .. table.concat(extra, ",") .. "]")
        ctx:Check("S.SHOW2.ARMED.CHA", "premia: RollBonus(Attack,CharismaModifier)", has(b, "RollBonus(Attack,CharismaModifier)"), "jest", s(b):sub(-60))
    end
    local g = K.field(SH.GRAND, "Boosts")
    if g == nil then
        ctx:Skip("S.SHOW2.GRAND.LIST", "AT_SHOW_GRAND.Boosts", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        local miss, extra = missingIds(g, R.lists.DMG), extraIds(g, R.lists.DMG)
        ctx:Check("S.SHOW2.GRAND.LIST", "Wielki pokaz: lista = DMG z rejestru (" .. #(R.lists.DMG or {}) .. ")", #miss + #extra == 0 and #(R.lists.DMG or {}) > 0,
            "zgodna", "brak [" .. table.concat(miss, ",") .. "] nadmiar [" .. table.concat(extra, ",") .. "]")
        ctx:Check("S.SHOW2.GRAND.CHA", "Wielki pokaz: DamageBonus(CharismaModifier,Force)", has(g, "DamageBonus(CharismaModifier,Force)"), "jest", s(g):sub(-60))
    end
    local aura = K.field(SH.FINALE, "AuraStatuses")
    if aura == nil then
        ctx:Skip("S.SHOW2.FINALE.AURA", "aura 6 m", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.SHOW2.FINALE.AURA", "aura: sojusznicy bez strzelca", has(aura, "AT_SHOW_ALLY"), "AT_SHOW_ALLY", s(aura))
    end
    ctx:Check("S.SHOW2.LEVELS", "statusy wskaznika = SHOW_FINALE_AT", #SH.LEVELS == R.balance.SHOW_FINALE_AT and TC.SHOW_FINALE == R.balance.SHOW_FINALE_AT, R.balance.SHOW_FINALE_AT, #SH.LEVELS)
    for i = 2, 4 do
        local n = SH.TEXTS[i]
        ctx:Check("S.SHOW2.TEXT." .. i, "napis Show " .. i .. " (" .. s(n) .. ") istnieje", n ~= nil and Ext.Stats.Get(n) ~= nil, "istnieje", n and Ext.Stats.Get(n) and "istnieje" or "brak")
    end
    ctx:Check("S.SHOW2.GRAND_FIELD", "pole grand w stanie tury (Save/Load)", K.has(TC.FIELDS, "grand"), "tak", "nie")
    done()
end})

T.Add("state", {id = "ST.SHOW2", name = "Showman: statusy dla stanu licznika, plan, napisy, Wielki pokaz (czyste)", layer = "L3", run = function(ctx, done)
    local function w(st, passive, grand)
        local x = SH.Want(st, passive, grand)
        return s(x.armed) .. "/" .. s(x.level)
    end
    local cases = {
        {"NO_PASSIVE", {inTurn = true, show = 2, armed = true}, false, "false/nil"},
        {"OUT_OF_TURN", {inTurn = false, show = 2, armed = true}, true, "false/nil"},
        {"START", {inTurn = true, show = 0, armed = false}, true, "false/nil"},
        {"FIRST", {inTurn = true, show = 1, armed = false}, true, "false/AT_SHOW_1"},
        {"SECOND", {inTurn = true, show = 2, armed = true}, true, "true/AT_SHOW_2"},
        {"FIFTH", {inTurn = true, show = 5, armed = true}, true, "true/AT_SHOW_4"},
    }
    for _, c in ipairs(cases) do
        local got = w(c[2], c[3])
        ctx:Check("ST.SHOW2.WANT." .. c[1], c[1], got == c[4], c[4], got)
    end
    local function plan(have, want)
        local out = {}
        for _, op in ipairs(SH.Plan(have, want)) do out[#out + 1] = op[1] .. ":" .. op[2]:gsub("^.*_", "") end
        return table.concat(out, " ")
    end
    local pc = {
        {"ARM", {[SH.LEVELS[1]] = true}, {armed = true, level = SH.LEVELS[2]}, "remove:1 apply:2 apply:ARMED"},
        {"RESET", {[SH.LEVELS[3]] = true, [SH.ARMED] = true}, {armed = false}, "remove:3 remove:ARMED"},
        {"KEEP", {[SH.LEVELS[4]] = true, [SH.ARMED] = true}, {armed = true, level = SH.LEVELS[4]}, ""},
    }
    for _, c in ipairs(pc) do
        local got = plan(c[2], c[3])
        ctx:Check("ST.SHOW2.PLAN." .. c[1], c[1], got == c[4], c[4] == "" and "(nic)" or c[4], got == "" and "(nic)" or got)
    end
    -- przebieg tury z licznikiem: premia od 2. skilla, powtorka zdejmuje, koniec tury = stan startowy
    local st = TC.StartTurn({combat = "C", round = 1}, {combat = "C", round = 1, t = 1})
    local seq = {}
    for _, sp in ipairs({"AT_Lacerating_Bleed", "AT_Aimed", "AT_Lacerating_Poison", "AT_Piercing_I"}) do
        st = TC.OnUse(st, TC.Classify(sp))
        seq[#seq + 1] = w(st, true)
    end
    seq[#seq + 1] = w(TC.EndTurn(st), true)
    local want = "false/AT_SHOW_1,true/AT_SHOW_2,false/nil,false/AT_SHOW_1,false/nil"
    ctx:Check("ST.SHOW2.SEQ", "L, A, L (powtorka), T, koniec tury", table.concat(seq, ",") == want, want, table.concat(seq, ","))
    -- napis nad glowa tylko przy wzroscie wskaznika do 2/3/4
    local L = SH.LEVELS
    local oc = {
        {"FIRST", {}, {level = L[1]}, "nil"},
        {"SECOND", {[L[1]] = true}, {level = L[2]}, "AT_SHOW_TXT_2"},
        {"THIRD", {[L[2]] = true}, {level = L[3]}, "AT_SHOW_TXT_3"},
        {"FOURTH", {[L[3]] = true}, {level = L[4]}, "AT_SHOW_TXT_4"},
        {"FIFTH", {[L[4]] = true}, {level = L[4]}, "nil"},
        {"RESET_TO_1", {[L[3]] = true}, {level = L[1]}, "nil"},
        {"NEW_CHAIN_2", {}, {level = L[2]}, "AT_SHOW_TXT_2"},
        {"NONE", {[L[2]] = true}, {}, "nil"},
    }
    for _, c in ipairs(oc) do
        local got = s(SH.Overhead(c[2], c[3]))
        ctx:Check("ST.SHOW2.OVERHEAD." .. c[1], "napis " .. c[1], got == c[4], c[4], got)
    end
    -- Wielki pokaz (D6): od 5. innego skilla ciagu
    local gs = {combat = "C", inTurn = true}
    local gseq = {}
    for _, grp in ipairs({"A", "B", "C", "D", "E", "F"}) do
        gs = TC.OnUse(gs, {kind = "skill", group = grp, root = grp})
        gseq[#gseq + 1] = (gs.grand and "G" or "-")
    end
    ctx:Check("ST.SHOW2.GRAND.SEQ", "skille 1..6: premia od 5.", table.concat(gseq) == "----GG", "----GG", table.concat(gseq))
    local gw = SH.Want(gs, true, true)
    ctx:Check("ST.SHOW2.GRAND.WANT", "Want: status przy pasywce", gw.grand == true, "true", s(gw.grand))
    ctx:Check("ST.SHOW2.GRAND.NO_PASSIVE", "Want: bez pasywki brak", SH.Want(gs, true, false).grand == false, "false", s(SH.Want(gs, true, false).grand))
    local applied = false
    for _, o in ipairs(SH.Plan({}, gw)) do if o[1] == "apply" and o[2] == SH.GRAND then applied = true end end
    ctx:Check("ST.SHOW2.GRAND.PLAN", "Plan naklada AT_SHOW_GRAND", applied, "tak", s(applied))
    local rep = TC.OnUse(gs, {kind = "skill", group = "A", root = "A"})
    ctx:Check("ST.SHOW2.GRAND.REPEAT", "powtorka: reset Show i premii", rep.grand == false and (rep.show or 0) == 0, "grand false, Show 0",
        ("grand %s, Show %s"):format(s(rep.grand), s(rep.show)))
    ctx:Check("ST.SHOW2.GRAND.END_TURN", "koniec tury: bez premii", TC.EndTurn(gs).grand == false, "false", s(TC.EndTurn(gs).grand))
    ctx:Check("ST.SHOW2.GRAND.ATTACK", "zwykly atak: bez premii", TC.ShowReset(gs).grand == false, "false", s(TC.ShowReset(gs).grand))
    -- Wielki final: powtorka bez zmian Show
    local f = {combat = "C", inTurn = true, finale = true}
    f = TC.OnUse(f, {kind = "skill", group = "A", root = "A"})
    f = TC.OnUse(f, {kind = "skill", group = "B", root = "B"})
    local r, res = TC.OnUse(f, {kind = "skill", group = "A", root = "A"})
    ctx:Check("ST.SHOW2.FINALE.REPEAT", "w finale powtorka: Show bez zmian (2), bez resetu", r.show == 2 and res.action == "none", "Show 2, none",
        ("Show %s, %s"):format(s(r.show), s(res.action)))
    local r2 = TC.OnUse(r, {kind = "skill", group = "C", root = "C"})
    ctx:Check("ST.SHOW2.FINALE.NEW_AFTER", "nowy skill po powtorce: Show 3", r2.show == 3, 3, r2.show)
    local nf = TC.OnUse({combat = "C", inTurn = true, chain = "A", show = 1}, {kind = "skill", group = "A", root = "A"})
    ctx:Check("ST.SHOW2.FINALE.NO_FINALE_RESET", "bez finalu powtorka zeruje", (nf.show or 0) == 0, 0, nf.show)
    done()
end})

-- ================================================================ Drabinka zwrotow
T.Add("static", {id = "S.LADDER2", name = "drabinka (poz. 8): pasywka, hak krytyka (lista ACE), statusy zwrotu", layer = "L3", run = function(ctx, done)
    for _, n in ipairs({LD.PASSIVE, "AT_Ladder_Track", LD.EV_CRIT, LD.RUNG_STATUS.action, LD.RUNG_STATUS.bonus, LD.RUNG_STATUS.trick, LD.OVATION_STATUS}) do
        K.exists(ctx, "S.LADDER2.EXISTS." .. n, n)
    end
    local c = K.field("AT_Ladder_Track", "Conditions")
    if c == nil then
        ctx:Skip("S.LADDER2.TRACK.LIST", "AT_Ladder_Track.Conditions", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        local miss, extra = missingIds(c, R.lists.ACE), extraIds(c, R.lists.ACE)
        ctx:Check("S.LADDER2.TRACK.LIST", "hak: lista = ACE z rejestru, bez skokow", #miss + #extra == 0 and #(R.lists.ACE or {}) > 0, "zgodna",
            "brak [" .. table.concat(miss, ",") .. "] nadmiar [" .. table.concat(extra, ",") .. "]")
    end
    K.checkField(ctx, "S.LADDER2.TRACK.CONTEXT", "AT_Ladder_Track", "StatsFunctorContext", {"OnAttack"})
    local ace = U.SetOf(R.lists.ACE)
    ctx:Check("S.LADDER2.NO_HOPS", "krytyk skoku nie liczy sie (ACE bez skokow, ACE_ALL ze skokami)", not ace.AT_Split_Hop and ace.AT_Split == true and U.SetOf(R.lists.ACE_ALL).AT_Split_Hop == true,
        "AT_Split tak, skok tylko w ACE_ALL", s(ace.AT_Split) .. "/" .. s(ace.AT_Split_Hop))
    local rungs = {ovation = LD.OVATION_STATUS}   -- Owacja ma wlasny status (zwrot jak szczebel "trick")
    for rung, n in pairs(LD.RUNG_STATUS) do rungs[rung] = n end
    for rung, n in pairs(rungs) do
        local f = K.field(n, "OnApplyFunctors")
        if f == nil then
            ctx:Skip("S.LADDER2.RUNG." .. rung, n .. ".OnApplyFunctors", "pole funktorow nieczytelne w SE v33 (pilnuje check_mod)")
        else
            ctx:Check("S.LADDER2.RUNG." .. rung, n .. ": RestoreResource", has(f, "RestoreResource"), "RestoreResource", s(f))
        end
    end
    ctx:Check("S.LADDER2.LEVEL", "drabinka od poz. 8 (progresja)", K.passiveAt(8, LD.PASSIVE) and K.passiveAt(8, "AT_Ladder_Track"), "tak", "nie")
    done()
end})

T.Add("state", {id = "ST.LADDER2", name = "drabinka: przebieg tury (czyste)", layer = "L3", run = function(ctx, done)
    local gate = {passive = true}
    -- tura: 4 rozne skille (pending4), krytyk, zabojstwo
    local st = TC.StartTurn({combat = "C", round = 1}, {combat = "C", round = 1, t = 1})
    for _, sp in ipairs({"AT_Lacerating_Bleed", "AT_Aimed", "AT_Piercing_I", "AT_Split"}) do st = TC.OnUse(st, TC.Classify(sp)) end
    ctx:Check("ST.LADDER2.PENDING4", "4. skill: czeka na CastedSpell", st.pending4 == true, "true", s(st.pending4))
    local out = {}
    local r
    st, r = TC.Ladder(st, "show4", gate) st.pending4 = false out[#out + 1] = s(r)
    st, r = TC.Ladder(st, "crit", gate) out[#out + 1] = s(r)
    st, r = TC.Ladder(st, "crit", gate) out[#out + 1] = s(r)
    st, r = TC.Ladder(st, "kill", gate) out[#out + 1] = s(r)
    ctx:Check("ST.LADDER2.TURN", "show4, crit, crit (drugi raz), kill", table.concat(out, ",") == "action,bonus,nil,trick", "action,bonus,nil,trick", table.concat(out, ","))
    local nx = TC.StartTurn(TC.EndTurn(st), {combat = "C", round = 2, t = 9})
    local _, r2 = TC.Ladder(nx, "crit", gate)
    ctx:Check("ST.LADDER2.NEXT_TURN", "nowa tura: od akcji", r2 == "action", "action", s(r2))
    local _, r4 = TC.Ladder(TC.EndTurn(nx), "kill", gate)
    ctx:Check("ST.LADDER2.OFF_TURN", "zabojstwo poza tura (np. krwawienie w turze wroga): nic", r4 == nil, "nil", s(r4))
    -- decyzja autora (krok 14): po koncu tury kazde zrodlo bez zwrotu, powod "poza tura"
    local inTurn = {combat = "C", round = 2, inTurn = true}
    local after = TC.EndTurn(inTurn)
    for _, src in ipairs({"crit", "kill", "show4"}) do
        local _, rung, why = TC.Ladder(after, src, gate)
        ctx:Check("ST.LADDER2.OFF_TURN." .. src, src .. " po koncu tury: bez zwrotu", rung == nil and why == "poza tura", "nil (poza tura)", s(rung) .. " (" .. s(why) .. ")")
    end
    local _, rung = TC.Ladder(inTurn, "kill", gate)
    ctx:Check("ST.LADDER2.IN_TURN", "kontrola: w turze zabojstwo = akcja", rung == "action", "action", s(rung))
    done()
end})

-- P6 (2026-12-08, 05 §2 poz. 10): wpis "w trakcie rzutu" (SWAP "defer") nie przechodzi do nastepnej walki.
T.Add("state", {id = "ST.P6.QUICK", name = "Szybkie sztuczki: pamiec inFlight czyszczona po walce (P6, 05 §2 poz. 10)", layer = "L3", run = function(ctx, done)
    QT.ClearFlights("test")
    QT.NoteFlight("g1", QC[2], 100)
    QT.NoteFlight("g2", QC[3], 100)
    local f1, f2 = QT.InFlight("g1"), QT.InFlight("g2")
    ctx:Check("ST.P6.QUICK.SET", "wpisy zapisane (prog zaplacony w rzucie)", f1 ~= nil and f2 ~= nil and f1.cost == QC[2] and f2.cost == QC[3],
        QC[2] .. "/" .. QC[3], s(f1 and f1.cost) .. "/" .. s(f2 and f2.cost))
    local one = QT.ClearFlights("LeftCombat", "g1")
    ctx:Check("ST.P6.QUICK.LEFT", "LeftCombat czysci tylko te postac", one == 1 and QT.InFlight("g1") == nil and QT.InFlight("g2") ~= nil,
        "1, g1 nil, g2 zostaje", ("%d, %s, %s"):format(one, s(QT.InFlight("g1")), s(QT.InFlight("g2") ~= nil)))
    local all = QT.ClearFlights("CombatEnded")
    ctx:Check("ST.P6.QUICK.END", "CombatEnded czysci wszystkich", all == 1 and QT.InFlight("g2") == nil, "1, g2 nil",
        ("%d, %s"):format(all, s(QT.InFlight("g2"))))
    local zero = QT.ClearFlights("test")
    ctx:Check("ST.P6.QUICK.IDLE", "drugie czyszczenie nic nie robi (idempotentne)", zero == 0, 0, zero)
    -- czyszczenie nie rusza logiki progu: pokazany koszt dalej liczy sie z licznika tury, nie z pamieci wpisu
    local st = {combat = "C", inTurn = true, quick = 2}
    ctx:Check("ST.P6.QUICK.LOGIC", "prog z licznika tury bez zmian (2 uzycia -> 3. prog)", QT.ShownCost(st, nil, "defer") == QC[3], QC[3], QT.ShownCost(st, nil, "defer"))
    done()
end})

-- Owacja na stojaco (wariant C, 2026-12-10): tura konczy sie z 0 Trikow i padl >= 1 szczebel -> +1 Trick na poczatku NASTEPNEJ tury,
-- ale nie gdy Tempo wyplacilo premie za 0 Trikow. Czyste funkcje: TC.EndTurn (zapis konca tury), LD.Ovation (decyzja), Tempo.IsZeroPayout.
T.Add("state", {id = "ST.LADDER2.OVATION", name = "Owacja na stojaco: 0 Trikow + szczebel + bez premii Tempa = +1; bez kumulacji", layer = "L3", run = function(ctx, done)
    local I = "ST.LADDER2.OVATION."
    local gate = {passive = true}
    -- tura ze szczeblem (kill -> akcja) konczy sie z 0 Trikow
    local st = TC.StartTurn({combat = "C", round = 1}, {combat = "C", round = 1, t = 1})
    st = TC.Ladder(st, "kill", gate)
    local e0 = TC.EndTurn(st, 0)
    ctx:Check(I .. "END_SAVED", "koniec tury z 0 Trikow i szczeblem: zapis endLadder=true, endTricks=0", e0.endLadder == true and e0.endTricks == 0, "true, 0", s(e0.endLadder) .. ", " .. s(e0.endTricks))
    local g1, w1 = LD.Ovation(e0, true, false)
    ctx:Check(I .. "GRANT", "0 Trikow + szczebel + bez Tempa: +1 Trick", g1 == true, "true", s(g1) .. " (" .. s(w1) .. ")")
    local g2, w2 = LD.Ovation(e0, true, true)
    ctx:Check(I .. "TEMPO_PAID", "Tempo wyplacilo premie za 0: bez owacji", g2 == false and w2 == "Tempo wyplacilo premie za 0", "false", s(g2) .. " (" .. s(w2) .. ")")
    local g3 = LD.Ovation(e0, false, false)
    ctx:Check(I .. "NO_PASSIVE", "bez pasywki AT_Ladder: bez owacji", g3 == false, "false", s(g3))
    -- bez szczebla
    local plain = TC.StartTurn({combat = "C", round = 1}, {combat = "C", round = 1, t = 1})
    local e1 = TC.EndTurn(plain, 0)
    local g4, w4 = LD.Ovation(e1, true, false)
    ctx:Check(I .. "NO_RUNG", "0 Trikow bez szczebla: bez owacji", e1.endLadder == false and g4 == false and w4 == "bez szczebla", "false (bez szczebla)", s(g4) .. " (" .. s(w4) .. ")")
    -- Triki na koncu tury
    local e2 = TC.EndTurn(st, 2)
    local g5, w5 = LD.Ovation(e2, true, false)
    ctx:Check(I .. "TRICKS_LEFT", "szczebel, ale 2 Triki na koncu: bez owacji", g5 == false and w5 == "Triki na koncu tury", "false", s(g5) .. " (" .. s(w5) .. ")")
    -- brak zapisu (LeftCombat, wczytanie save'a)
    local gN, wN = LD.Ovation(TC.EndTurn(st), true, false)
    ctx:Check(I .. "NO_SAVE", "EndTurn bez tricksEnd czysci zapis: bez owacji", gN == false and TC.EndTurn(st).endLadder == nil and wN == "brak zapisu konca tury", "false", s(gN) .. " (" .. s(wN) .. ")")
    -- bez kumulacji: dwa konce tur z rzedu (bez rozpatrzenia) to nadal jedna flaga = jedna owacja
    local again = TC.EndTurn(TC.StartTurn(TC.Ladder(TC.StartTurn(e0, {combat = "C", round = 2, t = 5}), "crit", gate), {combat = "C", round = 2, t = 5}), 0)
    ctx:Check(I .. "NO_STACK", "zapis to flaga, nie licznik: max 1", again.endLadder == true and again.endTricks == 0 and type(again.endLadder) == "boolean", "true (boolean)", s(again.endLadder))
    -- waznosc: zapis przezywa nowa runde i start tury, ale nie nowa walke / wyjscie z walki
    local nextTurn = TC.StartTurn(e0, {combat = "C", round = 2, t = 9})
    ctx:Check(I .. "KEEP_NEXT_TURN", "start nastepnej tury (nowa runda) nie kasuje zapisu", nextTurn.endLadder == true and nextTurn.endTricks == 0, "true, 0", s(nextTurn.endLadder) .. ", " .. s(nextTurn.endTricks))
    local newCombat = TC.Ensure(e0, {combat = "C2", round = 1, t = 1})
    ctx:Check(I .. "CLEAR_NEW_COMBAT", "nowa walka czysci zapis", newCombat.endLadder == nil and newCombat.endTricks == nil, "nil, nil", s(newCombat.endLadder) .. ", " .. s(newCombat.endTricks))
    local outCombat = TC.Ensure(e0, {combat = nil, t = 1})
    ctx:Check(I .. "CLEAR_OUT", "poza walka czysci zapis", outCombat.endLadder == nil and outCombat.endTricks == nil, "nil, nil", s(outCombat.endLadder) .. ", " .. s(outCombat.endTricks))
    local persisted = {}
    for _, f in ipairs(TC.FIELDS) do persisted[f] = true end
    ctx:Check(I .. "FIELDS", "pola zapisu w TC.FIELDS (przetrwaja Save/Load)", persisted.endLadder == true and persisted.endTricks == true, "tak", s(persisted.endLadder) .. ", " .. s(persisted.endTricks))
    -- Tempo: kiedy "wyplacilo premie za 0" (zrodlo prawdy: Tempo.Gain)
    local function paid(tricksEnd, attacked, first)
        local gain, reason = Tempo.Gain(tricksEnd, attacked, first, 10)
        return Tempo.IsZeroPayout(reason, gain)
    end
    ctx:Check(I .. "TEMPO.ZERO", "Tempo: poprzednia tura z 0 Trikow bez ataku = wyplata za 0", paid(0, false, false) == (R.balance.TRICKS_TEMPO_EMPTY > 0), s(R.balance.TRICKS_TEMPO_EMPTY > 0), s(paid(0, false, false)))
    ctx:Check(I .. "TEMPO.ATTACK", "Tempo zablokowane atakiem (reason attack): nie wyplacilo -> owacja dozwolona", paid(0, true, false) == false, "false", s(paid(0, true, false)))
    ctx:Check(I .. "TEMPO.SOME", "Tempo po turze z Trikami: to nie premia za 0", paid(1, false, false) == false, "false", s(paid(1, false, false)))
    ctx:Check(I .. "TEMPO.FIRST", "Tempo pierwszej tury: to nie premia za 0", paid(0, false, true) == false, "false", s(paid(0, false, true)))
    ctx:Check(I .. "TEMPO.GAIN0", "premia za 0 rowna 0 (balans): nic nie wyplacone", Tempo.IsZeroPayout("zero", 0) == false, "false", s(Tempo.IsZeroPayout("zero", 0)))
    ctx:Check(I .. "REFUND", "zwrot = TRICKS_LADDER_REFUND (szczebel: AT_LADDER_TRICK, Owacja: wlasny AT_OVATION_TRICK)", LD.REFUND == R.balance.TRICKS_LADDER_REFUND and LD.RUNG_STATUS.trick == "AT_LADDER_TRICK" and LD.OVATION_STATUS == "AT_OVATION_TRICK", s(R.balance.TRICKS_LADDER_REFUND), s(LD.REFUND))
    done()
end})

return true
