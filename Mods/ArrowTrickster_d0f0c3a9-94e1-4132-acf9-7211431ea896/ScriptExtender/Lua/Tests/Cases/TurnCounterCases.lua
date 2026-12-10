-- Licznik tury (Mechanics/TurnCounter.lua, OWNS: TurnCounter): funkcje czyste. Przeniesione ze starej klasy (Tests/Cases/TurnCounter.lua),
-- bez Echa i Rozpedu; dodane: pola skills / finale / finaleAt / grand i Wielki final (0,0,0 potem 1,4,8; A2).
-- Podstawy (QUICKCOST, FINALE, SHOW) sa w Mechanics.lua; tu zachowania licznika w turze i po wczytaniu save'a.
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local s = K.s
local QC, FC, FREE = R.balance.QUICK_COSTS, R.balance.FINALE_COSTS, R.balance.FINALE_FREE_USES
local function qcost(uses) return QC[math.min(math.max(uses, 0) + 1, #QC)] end   -- doplata po `uses` uzyciach w turze
-- doplata w Wielkim finale po i uzyciach od aktywacji: FREE darmowych, potem FINALE_COSTS (ostatni prog sie powtarza)
local function fcost(i) if i < FREE then return 0 end return FC[math.min(i - FREE + 1, #FC)] end
local function fseq(n) local t = {} for i = 0, n do t[#t + 1] = fcost(i) end return table.concat(t, ",") end

-- ---------------------------------------------------------------- static
T.AddSync("static", {id = "S.TURN2.REGISTRY", name = "licznik: kazdy skill AT ma grupe Showmana albo flage, Szybka reka neutralna", layer = "SE", check = function()
    local bad = {}
    for name, sp in pairs(R.spells or {}) do
        if not (sp.debug or sp.probe or sp.wewnetrzny or sp.neutralny_show or sp.grupa_showmana) then bad[#bad + 1] = name end
        if sp.neutralny_show and sp.grupa_showmana then bad[#bad + 1] = name .. "(neutralny z grupa)" end
    end
    table.sort(bad)
    local sl = R.spells.AT_Sleight or {}
    local ok = #bad == 0 and sl.neutralny_show == true and sl.grupa_showmana == nil
    return ok and "PASS" or "FAIL", "0 bez klasyfikacji, Szybka reka neutralna", (#bad == 0 and "ok" or table.concat(bad, ","))
        .. " / Szybka reka neutralna=" .. s(sl.neutralny_show)
end})

T.AddSync("static", {id = "S.TURN2.CLASSIFY_RANKS", name = "licznik: rangi i warianty = grupa kontenera", layer = "SE", check = function()
    local cases = {
        {"AT_Lacerating_Bleed", "skill", "LACERATING"}, {"AT_Lacerating_Bane", "skill", "LACERATING"},
        {"AT_Volley_Rot", "skill", "VOLLEY"}, {"AT_Volley", "skill", "VOLLEY"},
        {"AT_Aimed_II", "skill", "AIMED"}, {"AT_Aimed_III", "skill", "AIMED"}, {"AT_Piercing_I", "skill", "PIERCING"},
        {"AT_Sleight_II", "neutral", nil}, {"AT_Sleight_III", "neutral", nil}, {"AT_UmbralStep", "neutral", nil}, {"AT_Vanish_Step", "internal", nil},
        {"AT_Sentinel_Shot", "internal", nil}, {"AT_Split_Hop5", "internal", nil}, {"AT_Detonator_Strike", "internal", nil},
    }
    local bad = {}
    for _, c in ipairs(cases) do
        local cl = TC.Classify(c[1])
        if cl.kind ~= c[2] or cl.group ~= c[3] then bad[#bad + 1] = c[1] .. "=" .. s(cl.kind) .. "/" .. s(cl.group) end
    end
    return #bad == 0 and "PASS" or "FAIL", #cases .. " zgodnych", #bad == 0 and "ok" or table.concat(bad, " ")
end})

T.AddSync("static", {id = "S.TURN2.FIELDS", name = "stan tury: skills, finale, finaleAt, grand w FIELDS", layer = "SE", check = function()
    local miss = {}
    for _, f in ipairs({"skills", "finale", "finaleAt", "grand", "freeRepeat", "useSeq"}) do
        if not K.has(TC.FIELDS, f) then miss[#miss + 1] = f end
    end
    return #miss == 0 and "PASS" or "FAIL", "komplet", #miss == 0 and "komplet" or table.concat(miss, ",")
end})

-- ---------------------------------------------------------------- state: Ensure / StartTurn / EndTurn
local C1, C2 = "combat-1", "combat-2"

T.Add("state", {id = "ST.TURN2.ENSURE", name = "licznik: leniwy reset (Ensure)", layer = "L3", run = function(ctx, done)
    local busy = {combat = C1, round = 3, inTurn = true, chain = "LACERATING,AIMED", show = 2, armed = true, quick = 2,
                  ladderSrc = "crit", ladderStep = 1, pending4 = false, tStart = 100, skills = 2, finale = true, finaleAt = 1, grand = true}
    local a, ra = TC.Ensure(busy, {combat = C1, round = 3, t = 200})
    ctx:Check("ST.TURN2.ENSURE.SAME_ROUND", "ta sama runda: bez resetu", not ra and a.show == 2 and a.quick == 2, "bez resetu", s(ra) .. " show " .. s(a.show))
    local b, rb, wb = TC.Ensure(busy, {combat = C1, round = 4, t = 200})
    ctx:Check("ST.TURN2.ENSURE.NEW_ROUND", "nowa runda: reset (takze skills, finale, grand)", rb and b.show == 0 and b.quick == 0 and b.chain == "" and not b.armed
        and b.ladderSrc == "" and b.inTurn == false and b.round == 4 and b.skills == 0 and b.finale == false and b.finaleAt == 0 and b.grand == false,
        "reset (nowa runda)", s(rb) .. " " .. s(wb) .. " show " .. s(b.show) .. " skills " .. s(b.skills))
    local c, rc, wc = TC.Ensure(busy, {combat = C2, round = 1, t = 200})
    ctx:Check("ST.TURN2.ENSURE.NEW_COMBAT", "nowa walka: reset", rc and c.combat == C2 and c.show == 0, "reset (nowa walka)", s(rc) .. " " .. s(wc))
    local d, rd = TC.Ensure(busy, {combat = C1, round = nil, t = 200})
    ctx:Check("ST.TURN2.ENSURE.UNKNOWN_ROUND", "nieznana runda (po wczytaniu): bez resetu", not rd and d.show == 2 and d.round == 3, "bez resetu", s(rd))
    local e, re = TC.Ensure({combat = C1, round = nil, inTurn = true, show = 1}, {combat = C1, round = 5, t = 1})
    ctx:Check("ST.TURN2.ENSURE.ADOPT_ROUND", "runda poznana po wczytaniu: przyjeta bez resetu", not re and e.round == 5 and e.show == 1, "runda 5, show 1", s(e.round) .. "/" .. s(e.show))
    local f, rf, wf = TC.Ensure(busy, {combat = nil, t = 1})
    ctx:Check("ST.TURN2.ENSURE.OUT_OF_COMBAT", "poza walka: reset", rf and f.combat == nil and f.show == 0 and f.inTurn == false, "reset (poza walka)", s(rf) .. " " .. s(wf))
    local _, rg = TC.Ensure({}, {combat = nil, t = 1})
    ctx:Check("ST.TURN2.ENSURE.EMPTY_OUT", "pusty stan poza walka: bez zmian", not rg, "bez resetu", s(rg))
    done()
end})

T.Add("state", {id = "ST.TURN2.START", name = "licznik: poczatek tury, duplikat, koniec tury", layer = "L3", run = function(ctx, done)
    local st = TC.StartTurn({combat = C1, round = 1}, {combat = C1, round = 1, t = 1000})
    ctx:Check("ST.TURN2.START.FIRST", "1. poczatek tury", st.inTurn == true and st.tStart == 1000, "w turze", s(st.inTurn))
    local _, w = TC.StartTurn(st, {combat = C1, round = 1, t = 1500})
    ctx:Check("ST.TURN2.START.DUP_KNOWN", "drugi TurnStarted w tej samej rundzie: duplikat", w == "dup", "dup", s(w))
    -- nowa runda po koncu poprzedniej tury: reset raz, uzycie w nowej turze liczone od zera
    local prev = {combat = C1, round = 1, inTurn = false, show = 3, chain = "A,B,C", quick = 2, skills = 3}
    local e1 = TC.StartTurn(prev, {combat = C1, round = 2, t = 5000})
    local e2 = TC.OnUse(e1, TC.Classify("AT_Piercing_I"))
    local e3, w3 = TC.StartTurn(e2, {combat = C1, round = 2, t = 5200})
    ctx:Check("ST.TURN2.START.USE_THEN_TURN", "uzycie po starcie tury, potem duplikat: stan nowej tury zostaje",
        w3 == "dup" and e3.show == 1 and e3.quick == 0 and e3.skills == 1, "dup, show 1, skills 1", s(w3) .. ", show " .. s(e3.show) .. ", skills " .. s(e3.skills))
    -- nieznana runda (wczytanie): okno czasowe
    local u = {combat = C1, round = nil, inTurn = true, tStart = 9000, show = 2}
    local _, wu = TC.StartTurn(u, {combat = C1, round = nil, t = 9000 + TC.DUP_WINDOW_MS - 1})
    ctx:Check("ST.TURN2.START.DUP_UNKNOWN_RECENT", "nieznana runda, w oknie: duplikat", wu == "dup", "dup", s(wu))
    local u2, wu2 = TC.StartTurn(u, {combat = C1, round = nil, t = 9000 + TC.DUP_WINDOW_MS + 1})
    ctx:Check("ST.TURN2.START.UNKNOWN_LATE", "nieznana runda, po oknie: nowa tura (reset)", wu2 ~= "dup" and u2.show == 0, "reset", s(wu2) .. " show " .. s(u2.show))
    local u3, wu3 = TC.StartTurn({combat = C1, inTurn = true, tStart = 50000, show = 2}, {combat = C1, round = nil, t = 10})
    ctx:Check("ST.TURN2.START.OTHER_PROCESS", "czas z innej sesji gry (tStart > teraz): nowa tura", wu3 ~= "dup" and u3.show == 0, "reset", s(wu3))
    local en = TC.EndTurn({combat = C1, round = 2, inTurn = true, show = 4, chain = "A,B,C,D", armed = true, quick = 3, ladderStep = 2, ladderSrc = "crit,kill",
                           pending4 = true, skills = 4, finale = true, finaleAt = 2, grand = true})
    ctx:Check("ST.TURN2.START.END", "koniec tury: czysty stan tury", en.inTurn == false and en.show == 0 and en.quick == 0 and not en.armed and en.ladderStep == 0
        and en.pending4 == false and en.combat == C1 and en.skills == 0 and en.finale == false and en.finaleAt == 0 and en.grand == false,
        "czysto", s(en.show) .. "/" .. s(en.quick) .. "/" .. s(en.skills))
    done()
end})

-- ---------------------------------------------------------------- state: Showman (przebieg, bez Echa)
T.Add("state", {id = "ST.TURN2.SHOWSEQ", name = "licznik: decyzja Showmana w ciagu (A1, decyzje 1-2)", layer = "L3", run = function(ctx, done)
    local function cl(n) return TC.Classify(n) end
    local st = {combat = C1, round = 1, inTurn = true, chain = "", show = 0}
    local steps = {
        {"L1_FIRST", "AT_Lacerating_Bleed", "add", 1, false},
        {"A2_ARMED", "AT_Aimed", "add", 2, true},
        {"SLEIGHT_NEUTRAL", "AT_Sleight", "none", 2, true},
        {"HOP_INTERNAL", "AT_Split_Hop", "none", 2, true},
        {"ATTACK_OTHER", "Projectile_MainHandAttack", "none", 2, true},
        {"L_VARIANT_REPEAT", "AT_Lacerating_Poison", "reset", 0, false},
        {"V_NEW_CHAIN_1", "AT_Volley_BloodMist", "add", 1, false},
        {"L_AFTER_RESET", "AT_Lacerating_Burn", "add", 2, true},
        {"T3_PIERCING", "AT_Piercing_I", "add", 3, true},
        {"S4_FINALE", "AT_Split", "add", 4, true},
        {"A5_ARMED", "AT_Aimed", "add", 5, true},
    }
    for _, c in ipairs(steps) do
        local new, res = TC.OnUse(st, cl(c[2]))
        local ok = res.action == c[3] and (tonumber(new.show) or 0) == c[4] and (new.armed == true) == c[5]
        if c[1] == "S4_FINALE" then ok = ok and res.finale == true and new.pending4 == true end
        ctx:Check("ST.TURN2.SHOWSEQ." .. c[1], c[2], ok, ("%s show %d premia %s"):format(c[3], c[4], s(c[5])),
            ("%s show %s premia %s [%s]"):format(s(res.action), s(new.show), s(new.armed), s(new.chain)))
        st = new
    end
    ctx:Check("ST.TURN2.SHOWSEQ.GRAND_FROM_5", "Wielki pokaz: znacznik od 5. innego skilla", st.grand == true, "true", s(st.grand))
    ctx:Check("ST.TURN2.SHOWSEQ.SKILLS", "licznik skilli w turze (bez neutralnych i wewnetrznych)", st.skills == 8, 8, s(st.skills))
    local out = TC.OnUse({inTurn = false, show = 0}, cl("AT_Aimed"))
    ctx:Check("ST.TURN2.SHOWSEQ.OUT_OF_TURN", "poza tura nie buduje", (out.show or 0) == 0, "show 0", s(out.show))
    local r = TC.ShowReset({inTurn = true, show = 3, chain = "A,B,C", armed = true, quick = 2, grand = true})
    ctx:Check("ST.TURN2.SHOWSEQ.ATTACK_RESET", "zwykly atak: Show 0 (takze premia i grand), Szybkie bez zmian", r.show == 0 and r.chain == "" and not r.armed
        and not r.grand and r.quick == 2, "show 0, quick 2", s(r.show) .. ", quick " .. s(r.quick))
    done()
end})

-- ---------------------------------------------------------------- state: Szybkie sztuczki (progi, Wielki final)
T.Add("state", {id = "ST.TURN2.QUICK", name = "licznik: progi doplaty (QUICK_COSTS), uzycia w turze, poza walka", layer = "L3", run = function(ctx, done)
    for _, c in ipairs({{0, qcost(0)}, {1, qcost(1)}, {2, qcost(2)}, {3, qcost(3)}, {4, qcost(4)}, {9, qcost(9)}, {-1, qcost(-1)}}) do
        local tag = s(c[1]):gsub("-", "M")
        ctx:Check("ST.TURN2.QUICK.COST_" .. tag, c[1] .. " uzyc", TC.QuickCost(c[1]) == c[2], c[2], TC.QuickCost(c[1]))
    end
    local st = {combat = C1, round = 1, inTurn = true, quick = 0}
    local seen = {}
    for _ = 1, 4 do
        local cost
        st, cost = TC.OnQuickUse(st)
        seen[#seen + 1] = cost
    end
    local wantSeq = {}
    for k = 1, 4 do wantSeq[k] = qcost(k) end
    ctx:Check("ST.TURN2.QUICK.SEQ", "4 uzycia w turze: kolejne progi", table.concat(seen, ",") == table.concat(wantSeq, ","), table.concat(wantSeq, ","), table.concat(seen, ","))
    local o, oc, ow = TC.OnQuickUse({combat = nil, quick = 0})
    ctx:Check("ST.TURN2.QUICK.OUT_OF_COMBAT", "poza walka bez liczenia (pierwszy prog)", (o.quick or 0) == 0 and oc == QC[1], "0 / " .. QC[1], s(o.quick) .. " / " .. s(oc) .. " " .. s(ow))
    ctx:Check("ST.TURN2.QUICK.NO_RUSH", "tabela bez Rozpedu (usuniety): opts nie zmienia progow", TC.QuickCost(1, {rush = true}) == qcost(1) and TC.QuickOpts ~= nil
        and TC.QUICK_COSTS_RUSH == nil, qcost(1) .. ", brak QUICK_COSTS_RUSH", s(TC.QuickCost(1, {rush = true})))
    done()
end})

T.Add("state", {id = "ST.TURN2.FINALE_QUICK", name = "licznik: Wielki final: darmowe uzycia, potem FINALE_COSTS w trakcie tury (A2)", layer = "L3", run = function(ctx, done)
    local st = {combat = C1, round = 1, inTurn = true, quick = 0, finale = true, finaleAt = 0}
    local out = {TC.Markers(st).quickCost}
    for _ = 1, 6 do
        st = TC.OnQuickUse(st)
        out[#out + 1] = TC.Markers(st).quickCost
    end
    ctx:Check("ST.TURN2.FINALE_QUICK.FROM_START", "aktywny od startu tury: prog przed kazdym uzyciem", table.concat(out, ",") == fseq(6), fseq(6), table.concat(out, ","))
    -- Final wlaczony po 2 uzyciach: FINALE_FREE_USES darmowych od aktywacji, potem FINALE_COSTS
    local mid = {combat = C1, round = 1, inTurn = true, quick = 2, finale = true, finaleAt = 2}
    local m = {TC.Markers(mid).quickCost}
    for _ = 1, 4 do
        mid = TC.OnQuickUse(mid)
        m[#m + 1] = TC.Markers(mid).quickCost
    end
    ctx:Check("ST.TURN2.FINALE_QUICK.MID_TURN", "aktywacja po 2 uzyciach: darmowe, potem FINALE_COSTS", table.concat(m, ",") == fseq(4), fseq(4), table.concat(m, ","))
    local off = {combat = C1, round = 1, inTurn = true, quick = 2, finale = false}
    ctx:Check("ST.TURN2.FINALE_QUICK.OFF", "bez finalu: po 2 uzyciach 3. prog", TC.Markers(off).quickCost == qcost(2), qcost(2), TC.Markers(off).quickCost)
    ctx:Check("ST.TURN2.FINALE_QUICK.END_TURN", "koniec tury: final zdjety, pierwszy prog", TC.Markers(TC.EndTurn(st)).quickCost == QC[1], QC[1], TC.Markers(TC.EndTurn(st)).quickCost)
    done()
end})

-- ---------------------------------------------------------------- state: drabinka
T.Add("state", {id = "ST.TURN2.LADDER", name = "licznik: szczeble drabinki", layer = "L3", run = function(ctx, done)
    local st = {combat = C1, round = 1, inTurn = true, ladderSrc = "", ladderStep = 0}
    local gate = {passive = true}
    local rungs = {}
    for _, src in ipairs({"show4", "crit", "kill"}) do
        local r
        st, r = TC.Ladder(st, src, gate)
        rungs[#rungs + 1] = s(r)
    end
    ctx:Check("ST.TURN2.LADDER.RUNGS", "3 zrodla: akcja, bonusowa, Trick", table.concat(rungs, ",") == "action,bonus,trick", "action,bonus,trick", table.concat(rungs, ","))
    local _, r2, w2 = TC.Ladder({inTurn = true, ladderSrc = "crit", ladderStep = 1}, "crit", gate)
    ctx:Check("ST.TURN2.LADDER.ONCE", "to samo zrodlo drugi raz w turze: nic", r2 == nil, "nil", s(r2) .. " " .. s(w2))
    local _, r3 = TC.Ladder({inTurn = true}, "kill", {passive = false})
    ctx:Check("ST.TURN2.LADDER.GATE_LEVEL", "bez pasywki (przed poz. 8): nic", r3 == nil, "nil", s(r3))
    local _, r4 = TC.Ladder({inTurn = false}, "kill", gate)
    ctx:Check("ST.TURN2.LADDER.GATE_TURN", "poza tura: nic", r4 == nil, "nil", s(r4))
    local _, r5 = TC.Ladder({inTurn = true}, "nope", gate)
    ctx:Check("ST.TURN2.LADDER.UNKNOWN", "nieznane zrodlo: nic", r5 == nil, "nil", s(r5))
    done()
end})

-- ---------------------------------------------------------------- state: znaczniki (wymaganie autora 2026-11-29)
-- AT_SHOW_ARMED i prog Szybkich sztuczek wracaja do stanu startowego przy kazdym resecie i na koncu tury,
-- takze po wczytaniu save'a w trakcie tury (runda nieznana do CombatRoundStarted).
T.Add("state", {id = "ST.TURN2.MARKERS", name = "licznik: znaczniki wracaja do stanu startowego", layer = "L3", run = function(ctx, done)
    local start = TC.START_MARKERS
    local function isStart(st)
        local m = TC.Markers(st)
        return m.quickCost == start.quickCost and m.armed == start.armed and m.show == start.show and m.grand == start.grand,
            ("prog %d premia %s show %d grand %s"):format(m.quickCost, s(m.armed), m.show, s(m.grand))
    end
    ctx:Check("ST.TURN2.MARKERS.START", "stan startowy: prog 1, bez premii, Show 0, bez grand",
        start.quickCost == QC[1] and start.armed == false and start.show == 0 and start.grand == false, QC[1] .. "/false/0/false",
        ("%d/%s/%d/%s"):format(start.quickCost, s(start.armed), start.show, s(start.grand)))
    local st = TC.StartTurn({combat = C1, round = 1}, {combat = C1, round = 1, t = 100})
    st = TC.OnUse(st, TC.Classify("AT_Lacerating_Bleed"))
    st = TC.OnQuickUse(st)
    st = TC.OnUse(st, TC.Classify("AT_Aimed"))
    st = TC.OnQuickUse(st)
    local m = TC.Markers(st)
    ctx:Check("ST.TURN2.MARKERS.BUSY", "w trakcie tury: prog po 2 uzyciach, premia", m.quickCost == qcost(2) and m.armed == true and m.show == 2, qcost(2) .. "/true/2",
        ("%d/%s/%d"):format(m.quickCost, s(m.armed), m.show))
    local function chk(id, name, x) local ok, a = isStart(x) ctx:Check("ST.TURN2.MARKERS." .. id, name, ok, "start", a) end
    chk("END_TURN", "koniec tury", TC.EndTurn(st))
    chk("NEW_ROUND", "leniwy reset: nowa runda", (TC.Ensure(st, {combat = C1, round = 2, t = 200})))
    chk("NEW_COMBAT", "leniwy reset: nowa walka", (TC.Ensure(st, {combat = C2, round = 1, t = 200})))
    chk("LEFT_COMBAT", "koniec walki", (TC.Ensure(st, {combat = nil, t = 200})))
    chk("NEXT_TURN", "nastepna tura (TurnStarted)", (TC.StartTurn(TC.EndTurn(st), {combat = C1, round = 2, t = 300})))
    chk("ATTACK_ARMED", "zwykly atak: premia zdjeta (prog bez zmian)", (function() local r = TC.ShowReset(st) r.quick = 0 return r end)())
    -- wczytanie save'a w trakcie tury: stan z ModVars, runda nieznana
    local loaded = TC.Copy(st)
    local afterLoad, rl = TC.Ensure(loaded, {combat = C1, round = nil, t = 999999})
    local ml = TC.Markers(afterLoad)
    ctx:Check("ST.TURN2.MARKERS.LOAD_KEEPS", "wczytanie w trakcie tury: znaczniki = zapisany stan", not rl and ml.quickCost == qcost(2) and ml.armed == true,
        qcost(2) .. "/true", ("%d/%s"):format(ml.quickCost, s(ml.armed)))
    chk("LOAD_THEN_END", "wczytanie w trakcie tury, potem koniec tury", TC.EndTurn(afterLoad))
    chk("LOAD_THEN_ROUND", "wczytanie, potem nowa runda (CombatRoundStarted)", (TC.Ensure(afterLoad, {combat = C1, round = 2, t = 1})))
    chk("LOAD_LOST_END", "wczytanie, zgubiony TurnEnded, nastepny TurnStarted w nieznanej rundzie",
        (TC.StartTurn(afterLoad, {combat = C1, round = nil, t = (afterLoad.tStart or 0) + TC.DUP_WINDOW_MS + 10})))
    chk("RESET_CMD", "reset komenda (pola tury)", TC.ResetTurnFields(st))
    done()
end})

-- ---------------------------------------------------------------- state: przerwany rzut
T.Add("state", {id = "ST.TURN2.UNDO", name = "licznik: cofniecie przerwanego rzutu (takze skills i grand)", layer = "L3", run = function(ctx, done)
    local st = TC.StartTurn({combat = C1, round = 1}, {combat = C1, round = 1, t = 100})
    st = TC.OnUse(st, TC.Classify("AT_Lacerating_Bleed"))
    st.useSeq = 1
    local snap = TC.Copy(st)
    local after = TC.OnUse(st, TC.Classify("AT_Aimed"))
    after.useSeq = 2
    local back, did = TC.Undo(after, snap, 2)
    ctx:Check("ST.TURN2.UNDO.LAST", "ostatnie uzycie przerwane: Show wraca do 1, skills do 1", did and back.show == 1 and back.chain == "LACERATING" and back.armed == false
        and back.skills == 1, "show 1 [LACERATING], skills 1", s(did) .. " show " .. s(back.show) .. " [" .. s(back.chain) .. "] skills " .. s(back.skills))
    local later = TC.OnUse(after, TC.Classify("AT_Split"))
    later.useSeq = 3
    local b2, d2, w2 = TC.Undo(later, snap, 2)
    ctx:Check("ST.TURN2.UNDO.LATER_USE", "po pozniejszym uzyciu: bez cofniecia", not d2 and b2.show == 3, "bez zmian", s(d2) .. " " .. s(w2))
    local ended = TC.EndTurn(after)
    ended.useSeq = 2
    local _, d3, w3 = TC.Undo(ended, snap, 2)
    ctx:Check("ST.TURN2.UNDO.TURN_ENDED", "tura sie skonczyla: bez cofniecia", not d3, "bez zmian", s(d3) .. " " .. s(w3))
    ctx:Check("ST.TURN2.UNDO.ABORT_MS", "ABORT_MS w granicach (1-60 s)", TC.ABORT_MS >= 1000 and TC.ABORT_MS <= 60000, "1000-60000", TC.ABORT_MS)
    done()
end})

-- Szybka reka III (P2.4 wariant a): nastepna powtorka w tej turze liczy sie jak nowy skill
T.AddSync("state", {id = "ST.TURN2.SLEIGHT_III", name = "Szybka reka III: powtorka po niej = nowy skill", layer = "L3", check = function()
    local C = "c-sleight"
    local st = TC.StartTurn({combat = C, round = 1}, {combat = C, round = 1, t = 100})
    st = TC.OnUse(st, TC.Classify("AT_Aimed"))                 -- Show 1
    st = TC.OnUse(st, TC.Classify("AT_Sleight_III"))           -- znacznik
    local flag = st.freeRepeat == true
    local st2, r2 = TC.OnUse(st, TC.Classify("AT_Aimed"))      -- powtorka -> jak nowy: Show 2, premia
    local st3, r3 = TC.OnUse(st2, TC.Classify("AT_Aimed"))     -- znacznik zuzyty -> reset
    local st4 = TC.OnUse(TC.OnUse(st, TC.Classify("AT_Piercing_I")), TC.Classify("AT_Aimed"))   -- znacznik zuzywa inny skill
    local ok = flag and r2.action == "add" and st2.show == 2 and st2.armed == true and st2.freeRepeat == false
        and r3.action == "reset" and st4.show == 0
    return ok and "PASS" or "FAIL", "flaga/add 2/reset/zuzycie",
        ("%s/%s %s/%s/%s"):format(s(flag), s(r2.action), s(st2.show), s(r3.action), s(st4.show))
end})

-- Straznik: kazde pole ustawiane przez funkcje czyste musi byc w TC.FIELDS (zapis w ModVars).
T.AddSync("state", {id = "ST.TURN2.FIELDS_PERSIST", name = "pola stanu tury zapisywane w ModVars (TC.FIELDS)", layer = "L3", check = function()
    local known = {}
    for _, f in ipairs(TC.FIELDS) do known[f] = true end
    local C = "c-fields"
    local st = TC.StartTurn({combat = C, round = 1}, {combat = C, round = 1, t = 100})
    st = TC.OnUse(st, TC.Classify("AT_Sleight_III"))
    st = TC.OnUse(st, TC.Classify("AT_Aimed"))
    st.finale, st.finaleAt = true, 1
    st = TC.OnQuickUse(st)
    local missing = {}
    for k in pairs(st) do if not known[k] then missing[#missing + 1] = k end end
    for k in pairs(TC.ResetTurnFields({})) do if not known[k] then missing[#missing + 1] = k end end
    table.sort(missing)
    return #missing == 0 and "PASS" or "FAIL", "brak pol spoza FIELDS", #missing == 0 and "-" or table.concat(missing, ",")
end})

return true
