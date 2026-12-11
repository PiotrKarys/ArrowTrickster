-- state: funkcje czyste mechanik klasy 1-20 (bez gry: atrapa offline i at_test state). Haki runnera (T.Hook) i pomiar kosztu
-- (T.SetCostProbe) mechanik zyja tutaj, wiec Tests/TestRunner.lua nie zalezy od Mechanics/* (P0).
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local U = Ext.Require("Core/Util.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local Split = Ext.Require("Mechanics/Splitting.lua")
local Shield = Ext.Require("Mechanics/Shield.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local Showman = Ext.Require("Mechanics/Showman.lua")
local Sentinel = Ext.Require("Mechanics/Sentinel.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local Audience = Ext.Require("Mechanics/Audience.lua")
local LastTrick = Ext.Require("Mechanics/LastTrick.lua")
local LongShow = Ext.Require("Mechanics/LongShow.lua")
local Sync = Ext.Require("Mechanics/QoL_ProgressionSync.lua")
local Volley = Ext.Require("Mechanics/Volley.lua")

local function s(v) return tostring(v) end

-- ---------------------------------------------------------------- haki runnera
T.Hook("startCase", function() DR.NO_STAGGER = true end)                       -- statusy rzutu od razu (testy sprawdzaja bez czekania)
T.Hook("prepTricks", function(char) Shield.Rebase(char) end)                     -- zmiana puli przez runner to nie wydanie Tricka
-- Szybkie sztuczki bez przelacznika (2026-12-10): IF(HasActionResource) w progu liczy sie przy nalozeniu - po zmianie akcji przez
-- runner (PrepTricks: akcja 1, SpendAction: akcja 0) prog nakladany ponownie (QuickTricks.Refresh).
T.Hook("prepTricks", function(char) QT.Refresh(char, "test: akcja 1") end)
T.Hook("actionSpent", function(char) QT.Refresh(char, "test: akcja zuzyta") end)
T.Hook("cleanup", function(char, phase)
    -- audyt E: wymuszenia Salwy tez (przerwany test nie zostawia trafien/rzutow na nastepny skill w grze)
    if phase == "early" then DR.ForceRolls(nil) DR.SetRng(nil) DR.NO_STAGGER = false Volley.Force(nil) Volley.SetRng(nil) Volley.ForceHits(nil) end
    if phase == "late" then QT.Refresh(char, "po testach") end
end)
-- Pomiar kosztu UseSpell (live/combo): Rozdzierajaca strzala z krwawieniem, wymuszony sukces k20 (status potwierdza rzut).
T.SetCostProbe({spell = "AT_Lacerating_Bleed", status = "AT_BLEEDING_I",
                before = function() DR.ForceRolls({20, 20}) end, after = function() DR.ForceRolls(nil) end})

-- ---------------------------------------------------------------- static: rejestr <-> Lua
T.AddSync("static", {id = "S.MECH.EVENTS", name = "zdarzenia Osiris mechanik w Core/Events.lua", layer = "SE", check = function()
    local miss = {}
    for _, n in ipairs({"TurnStarted", "TurnEnded", "CombatRoundStarted", "UsingSpell", "CastedSpell", "UsingSpellOnTarget",
                        "StatusApplied", "StatusRemoved", "KilledBy", "EnteredCombat", "LeftCombat"}) do
        if not Events.Known(n) then miss[#miss + 1] = n end
    end
    return #miss == 0 and "PASS" or "FAIL", "wszystkie", #miss == 0 and "ok" or table.concat(miss, ",")
end})

T.AddSync("static", {id = "S.MECH.CLASSIFY", name = "licznik tury: klasyfikacja spelli z rejestru", layer = "SE", check = function()
    local cases = {
        {"AT_Lacerating_Bleed", "skill", "LACERATING"}, {"AT_Lacerating", "skill", "LACERATING"}, {"AT_Volley_Rot", "skill", "VOLLEY"},
        {"AT_Aimed_III", "skill", "AIMED"}, {"AT_Split", "skill", "SPLIT"}, {"AT_Piercing_I", "skill", "PIERCING"},
        {"AT_Detonator", "skill", "DETONATOR"},
        {"AT_Sleight", "neutral", nil}, {"AT_UmbralStep", "neutral", nil}, {"AT_TakeABow", "neutral", nil}, {"AT_GrandFinale", "neutral", nil},
        {"AT_Split_Hop3", "internal", nil}, {"AT_Detonator_Strike", "internal", nil}, {"Projectile_MainHandAttack", "other", nil},
    }
    local bad = {}
    for _, c in ipairs(cases) do
        local cl = TC.Classify(c[1])
        if cl.kind ~= c[2] or cl.group ~= c[3] then bad[#bad + 1] = c[1] .. "=" .. s(cl.kind) .. "/" .. s(cl.group) end
    end
    return #bad == 0 and "PASS" or "FAIL", #cases .. " zgodnych", #bad == 0 and "ok" or table.concat(bad, " ")
end})

T.AddSync("static", {id = "S.MECH.MYDEBUFFS", name = "moje debuffy z rejestru (29: 5 DoT x I-V + Zguba I/II + Okaleczenie + przewrocenie; pakiet 2)", layer = "SE", check = function()
    local n = #(R.myDebuffs or {})
    local dots = #(Deto.DOT_GROUPS or {})
    return (n == 29 and dots == 5) and "PASS" or "FAIL", "29 / 5 rodzin DoT", ("%d / %d"):format(n, dots)
end})

-- ---------------------------------------------------------------- state: licznik tury, Szybkie sztuczki, Wielki final
T.AddSync("state", {id = "ST.TURN.QUICKCOST", name = "Szybkie sztuczki: doplaty z QUICK_COSTS (ostatni prog sie powtarza)", layer = "L3", check = function()
    local QC = R.balance.QUICK_COSTS
    local got, want = {}, {}
    for u = 0, 5 do got[#got + 1] = TC.QuickCost(u) want[#want + 1] = QC[math.min(u + 1, #QC)] end
    local str, w = table.concat(got, ","), table.concat(want, ",")
    return str == w and "PASS" or "FAIL", w, str
end})

T.AddSync("state", {id = "ST.TURN.FINALE", name = "Wielki final: od aktywacji FINALE_FREE_USES darmowych, potem FINALE_COSTS (A2)", layer = "L3", check = function()
    local FC, FREE = R.balance.FINALE_COSTS, R.balance.FINALE_FREE_USES
    local function fc(i) if i < FREE then return 0 end return FC[math.min(i - FREE + 1, #FC)] end
    local wa, wb = {}, {}
    for i = 0, 7 do wa[#wa + 1] = fc(i) end
    for i = 0, 5 do wb[#wb + 1] = fc(i) end   -- od 2 uzyc przed aktywacja: te same progi liczone od aktywacji
    local a, b = {}, {}
    for u = 0, 7 do a[#a + 1] = TC.QuickCost(u, {finale = true, finaleAt = 0}) end
    for u = 2, 7 do b[#b + 1] = TC.QuickCost(u, {finale = true, finaleAt = 2}) end
    local sa, sb = table.concat(a, ","), table.concat(b, ",")
    local swa, swb = table.concat(wa, ","), table.concat(wb, ",")
    return (sa == swa and sb == swb) and "PASS" or "FAIL", swa .. " | od 2: " .. swb, sa .. " | " .. sb
end})

T.AddSync("state", {id = "ST.TURN.SHOW", name = "licznik: Show, powtorka, liczba skilli w turze", layer = "L3", check = function()
    local st = TC.ResetTurnFields({inTurn = true})
    st.inTurn = true
    local lac, aim = TC.Classify("AT_Lacerating_Bleed"), TC.Classify("AT_Aimed")
    local st1, r1 = TC.OnUse(st, lac)
    local st2, r2 = TC.OnUse(st1, aim)
    local st3, r3 = TC.OnUse(st2, TC.Classify("AT_Lacerating_Poison"))
    local ok = r1.action == "add" and r2.action == "add" and r2.armed == true and r3.action == "reset" and st3.show == 0
        and st3.skills == 3 and st1.skills == 1
    return ok and "PASS" or "FAIL", "add, add (premia), reset; skills 3", ("%s %s %s show %s skills %s"):format(r1.action, r2.action, r3.action, s(st3.show), s(st3.skills))
end})

T.AddSync("state", {id = "ST.TURN.FINALE_REPEAT", name = "Wielki final: powtorka nie zeruje Show", layer = "L3", check = function()
    local st = TC.ResetTurnFields({})
    st.inTurn, st.finale = true, true
    local st1 = TC.OnUse(st, TC.Classify("AT_Split"))
    local st2, r2 = TC.OnUse(st1, TC.Classify("AT_Split"))
    return (r2.action == "none" and st2.show == 1) and "PASS" or "FAIL", "none, Show 1", s(r2.action) .. ", Show " .. s(st2.show)
end})

-- ---------------------------------------------------------------- state: Tempo (v4) i R6
T.AddSync("state", {id = "ST.TEMPO.GAIN", name = "Tempo: +3 / +2, 1. tura +1, atak 0", layer = "L3", check = function()
    local a = Tempo.Gain(0, false, false, 5)
    local b = Tempo.Gain(2, false, false, 5)
    local c = Tempo.Gain(0, true, true, 5)
    local d = Tempo.Gain(0, true, false, 5)
    local str = table.concat({a, b, c, d}, ",")
    return str == "3,2,1,0" and "PASS" or "FAIL", "3,2,1,0", str
end})

T.AddSync("state", {id = "ST.TEMPO.R6", name = "Tempo R6: EnteredCombat po TurnStarted nie zeruje stanu", layer = "L3", check = function()
    local keep = Tempo.R6Keep({combat = "c1", inTurn = true, lastKey = "c1#1"}, "c1")
    local fresh = Tempo.R6Keep({combat = "c0", inTurn = false}, "c1")
    local empty = Tempo.R6Keep({}, "c1")
    return (keep and not fresh and not empty) and "PASS" or "FAIL", "true,false,false", s(keep) .. "," .. s(fresh) .. "," .. s(empty)
end})

T.AddSync("state", {id = "ST.TEMPO.BASIC", name = "zwykly atak: +1 raz na runde, tylko w walce", layer = "L3", check = function()
    local a = Tempo.BasicRefund(true, nil, "c#1")
    local b = Tempo.BasicRefund(true, "c#1", "c#1")
    local c = Tempo.BasicRefund(false, nil, nil)
    return (a and not b and not c) and "PASS" or "FAIL", "true,false,false", s(a) .. "," .. s(b) .. "," .. s(c)
end})

-- ---------------------------------------------------------------- state: rzut k20, Moc, As w rekawie
T.AddSync("state", {id = "ST.DROLL.DECIDE", name = "rzut k20 + kubek: I z 4 turami -> II, porazka Salwy bez zmian", layer = "L3", check = function()
    local fams = DR.FAMS
    local seq = {15, 3}
    local function rng() return table.remove(seq, 1) end
    local d1 = DR.Decide(fams, {"BLEEDING"}, {BLEEDING = {level = 1, turns = 4}}, {rng = rng, add = 1})
    local d2 = DR.Decide(fams, {"POISONED"}, {}, {rng = function() return 2 end, advantage = false})
    local ok = d1.rolled and d1.apply[1] == "AT_BLEEDING_II" and d1.items[1].turns == 2 and #d2.apply == 0 and #d2.lost == 1 and d2.roll.b == nil
    return ok and "PASS" or "FAIL", "I(4)->II(2) po sukcesie; Salwa bez ulatwienia traci debuff", s(d1.apply[1]) .. " / lost " .. s(#d2.lost)
end})

T.AddSync("state", {id = "ST.MOC.DECIDE", name = "Moc: pelna/polowa tylko z pasywka i moim debuffem", layer = "L3", check = function()
    local a = Power.Decide("full", true, true)
    local b = Power.Decide("half", true, true)
    local c = Power.Decide("full", false, true)
    local d = Power.Decide("full", true, false)
    local ok = a == "AT_MOC_DMG" and b == "AT_MOC_HALF_DMG" and c == nil and d == nil
    return ok and "PASS" or "FAIL", "AT_MOC_DMG, AT_MOC_HALF_DMG, nil, nil", s(a) .. ", " .. s(b) .. ", " .. s(c) .. ", " .. s(d)
end})

T.AddSync("state", {id = "ST.MOC.ANYMINE", name = "moj debuff: lista z rejestru, wyjatki", layer = "L3", check = function()
    local has = {AT_PRONE = true}
    local a = DR.AnyMine(R.myDebuffs, function(x) return has[x] == true end)
    local b = DR.AnyMine(R.myDebuffs, function(x) return x == "AT_TEMPO_ATTACKED" end)
    return (a and not b) and "PASS" or "FAIL", "przewrocenie liczy sie, inne statusy nie", s(a) .. "," .. s(b)
end})

T.AddSync("state", {id = "ST.ACE.DECIDE", name = "As w rekawie: zwrot przy moim debuffie", layer = "L3", check = function()
    local a = Ace.Decide(true, true)
    local b = Ace.Decide(true, false)
    local c = Ace.Decide(false, true)
    return (a and not b and not c) and "PASS" or "FAIL", "true,false,false", s(a) .. "," .. s(b) .. "," .. s(c)
end})

-- As w rekawie (decyzja autora 2026-12-10): atak okazyjny / reakcja nie zuzywa znaku AT_ACE_MARK. Hak AT_Ace (OnAttack) z warunkiem
-- not IsReactionAttack() (CommonConditions.khn:1160; SharedDev Passive.txt:1452), zdjecie znaku nadal w StatsFunctors.
T.Add("static", {id = "S.ACE.NO_REACTION", name = "As w rekawie: atak z reakcji (okazyjny) nie zdejmuje znaku", layer = "L3", run = function(ctx, done)
    K.checkField(ctx, "S.ACE.NO_REACTION.COND", "AT_Ace", "Conditions",
        {"not IsReactionAttack()", "HasStatus('AT_ACE_MARK',context.Target,context.Source)", "IsAttack()"})
    K.checkField(ctx, "S.ACE.NO_REACTION.REMOVE", "AT_Ace", "StatsFunctors", {"RemoveStatus(AT_ACE_MARK)", "ApplyStatus(AT_ACE_EV,100,0)"})
    -- skille z listy ACE_ALL nie sa reakcjami (przechwycenia klasy poza lista): warunek nie odcina zwrotu Asa
    local ace = U.SetOf(R.lists.ACE_ALL)
    local bad = {}
    for name in pairs(R.interrupts or {}) do if ace[name] then bad[#bad + 1] = name end end
    ctx:Check("S.ACE.NO_REACTION.LIST", "przechwycenia klasy poza ACE_ALL", #bad == 0, "brak", #bad == 0 and "brak" or table.concat(bad, ","))
    done()
end})

-- ---------------------------------------------------------------- state: Rozszczepiony, Tarcza + Kurtyna, Straznik
T.AddSync("state", {id = "ST.SPLIT.COSTS", name = "Rozszczepiony: sumy doplat z SPLIT_HOP_COSTS, obrazenia skoku bez Mocy w statusie", layer = "L3", check = function()
    local cum, wcum, acc = {}, {}, 0
    for n = 1, #R.balance.SPLIT_HOP_COSTS do
        cum[#cum + 1] = Split.CumCost(n)
        acc = acc + R.balance.SPLIT_HOP_COSTS[n]
        wcum[#wcum + 1] = acc
    end
    local hs = Split.HopStatuses(false)
    local hc = Split.HopStatuses(true)
    local ok = table.concat(cum, ",") == table.concat(wcum, ",") and #hs == 1 and hs[1] == "AT_SPLIT_DMG" and hc[1] == "AT_SPLIT_DMG_CRIT"
    return ok and "PASS" or "FAIL", table.concat(wcum, ",") .. " / AT_SPLIT_DMG", table.concat(cum, ",") .. " / " .. s(hs[1]) .. " " .. s(hc[1])
end})

T.AddSync("state", {id = "ST.SHIELD.CAP", name = "Tarcza: limit i PW Kurtyny z balansu (x poziom); min. THP za Trick z balansu", layer = "L3", check = function()
    local B = R.balance
    local a, b, c = Shield.Cap(10), Shield.CurtainAmount(10), Shield.PerTrick(-1, 0)
    local wa, wb, wc = 10 * B.SHIELD_CAP_PER_LEVEL, 10 * B.CURTAIN_ACTIVE_PER_LEVEL, B.SHIELD_MIN_THP_PER_TRICK
    return (a == wa and b == wb and c == wc) and "PASS" or "FAIL", ("%s, %s, %s"):format(wa, wb, wc), ("%s, %s, %s"):format(s(a), s(b), s(c))
end})

T.AddSync("state", {id = "ST.SHIELD.PLAN", name = "Tarcza: nadanie i limit (Plan)", layer = "L3", check = function()
    local r1 = Shield.Plan({}, 2, {temp = 0, maxTemp = 0, per = 4, cap = 12, backend = "health"})
    local r2 = Shield.Plan(r1.st, 2, {temp = r1.newTemp, maxTemp = r1.newMax, per = 4, cap = 12, backend = "health"})
    local ok = r1.add == 8 and r2.add == 4 and r2.st.granted == 12
    return ok and "PASS" or "FAIL", "+8, +4 (limit 12)", ("+%s, +%s, nadane %s"):format(s(r1.add), s(r2.add), s(r2.st.granted))
end})

T.AddSync("state", {id = "ST.SENTINEL.PLAN", name = "Straznik mroku (jedna ranga): SENTINEL_COSTS[1], potem [2], potem wyczerpany; bez Tempa", layer = "L3", check = function()
    local SC = R.balance.SENTINEL_COSTS
    local p1 = Sentinel.Plan(0)
    local p2 = Sentinel.Plan(1)
    local ok = p1.cost == SC[1] and p1.extra == 0 and p1.next == SC[2] and p1.nextStatus == "AT_SENTINEL_NEXT_" .. SC[2] and p2.cost == SC[2] and p2.extra == SC[2] - SC[1]
        and p2.spent == true and p1.cancelTempo == nil
    return ok and "PASS" or "FAIL", SC[1] .. " -> " .. SC[2] .. " -> wyczerpany", ("%s/%s -> %s/%s spent %s"):format(s(p1.cost), s(p1.next), s(p2.cost), s(p2.extra), s(p2.spent))
end})

-- ---------------------------------------------------------------- state: Detonator
T.AddSync("state", {id = "ST.DETO.READY", name = "Detonator: 3 rozne rodziny DoT (pakiet 2: 3 z 5, Zguba i Okaleczenie sie nie licza), przewrocenie sie nie liczy", layer = "L3", check = function()
    local function has(list)
        local set = {}
        for _, x in ipairs(list) do set[x] = true end
        return function(st) return set[st] == true end
    end
    local a = Deto.Ready(has({"AT_BLEEDING_I", "AT_POISONED_IV", "AT_BURNING_V"}))
    local b = Deto.Ready(has({"AT_BLEEDING_I", "AT_POISONED_I", "AT_PRONE"}))
    local c = Deto.Ready(has({"AT_BLEEDING_I", "AT_BLEEDING_II", "AT_POISONED_I"}))
    return (a and not b and not c) and "PASS" or "FAIL", "true,false,false", s(a) .. "," .. s(b) .. "," .. s(c)
end})

T.AddSync("state", {id = "ST.DETO.PLAN", name = "Detonator: 2k10 za debuff bez limitu, zwrot za zabojstwo w oknie", layer = "L3", check = function()
    local p4, p9 = Deto.PlanHit(4), Deto.PlanHit(9)
    local k1 = Deto.KillRefund({target = "x", t = 1000}, "x", 2500)
    local k2 = Deto.KillRefund({target = "x", t = 1000}, "y", 1500)
    local k3 = Deto.KillRefund({target = "x", t = 1000}, "x", 1000 + Deto.KILL_MS + 1)
    local ok = p4.dmg == "AT_DETO_D10_4" and p9.over == true and k1 and not k2 and not k3
    return ok and "PASS" or "FAIL", "D10_4, ponad 7 = over, zwrot tylko cel w oknie", s(p4.dmg) .. " " .. s(p9.over) .. " " .. s(k1) .. s(k2) .. s(k3)
end})

T.AddSync("state", {id = "ST.DETO.REFUND_ROUND", name = "Prestiz: zwrot za zabojstwo raz na runde (decyzja autora 2026-12-10)", layer = "L3", check = function()
    local first = Deto.RefundRoundOk(nil, "c#1")
    local same = Deto.RefundRoundOk("c#1", "c#1")
    local next = Deto.RefundRoundOk("c#1", "c#2")
    local out = Deto.RefundRoundOk("c#1", nil)
    local ok = first and not same and next and out
    return ok and "PASS" or "FAIL", "1. runda tak, ta sama runda nie, kolejna tak, poza walka tak",
        s(first) .. "," .. s(same) .. "," .. s(next) .. "," .. s(out)
end})

-- ---------------------------------------------------------------- state: poz. 3 (wybory, Uklon, Publicznosc)
T.AddSync("state", {id = "ST.BOW.CONSUMES", name = "Uklon: zjada skill, nie neutralny", layer = "L3", check = function()
    local a = Bow.Consumes(TC.Classify("AT_Lacerating_Bleed"))
    local b = Bow.Consumes(TC.Classify("AT_UmbralStep"))
    local c = Bow.Consumes(TC.Classify("AT_TakeABow"))
    local d = Bow.Consumes(TC.Classify("AT_Detonator"))   -- A4: Detonator nie zuzywa Uklonu
    return (a and not b and not c and not d) and "PASS" or "FAIL", "true,false,false,false", s(a) .. "," .. s(b) .. "," .. s(c) .. "," .. s(d)
end})

T.AddSync("state", {id = "ST.AUDIENCE.DECIDE", name = "Publicznosc: zwrot za zabojstwo celu z moim debuffem, raz na runde", layer = "L3", check = function()
    local a = Audience.Decide(true, true, true, nil, "c#1")
    local b = Audience.Decide(true, true, true, "c#1", "c#1")
    local c = Audience.Decide(true, false, true, nil, "c#1")
    local d = Audience.Decide(true, true, false, nil, "c#1")
    local key = Audience.RoundKey({combat = "c", round = 2})
    return (a and not b and not c and not d and key == "c#2") and "PASS" or "FAIL", "true,false,false,false / c#2",
        s(a) .. s(b) .. s(c) .. s(d) .. " / " .. s(key)
end})

T.AddSync("state", {id = "ST.CHOICES.DUE", name = "wybory: A 1/2 (3, 9), B 1/2 (3, 9; bez wyboru na 13, 2026-12-11)", layer = "L3", check = function()
    local A, B = (R.choices or {}).A, (R.choices or {}).B
    local got = {Sync.ChoicesDue(A, 2), Sync.ChoicesDue(A, 3), Sync.ChoicesDue(A, 9), Sync.ChoicesDue(B, 12), Sync.ChoicesDue(B, 13)}
    local str = table.concat(got, ",")
    return str == "0,1,2,2,2" and "PASS" or "FAIL", "0,1,2,2,2", str
end})

-- Przebudowa bez rang (2026-12-04): skille z AddSpells (1/2/5/8), Mistrzostwo trikow I 5-6, II 7-10, III od 11.
T.AddSync("state", {id = "ST.SYNC.EXPECTED", name = "progresja: oczekiwane pasywki i spelle na 1 / 6 / 7 / 20 (Mistrzostwo)", layer = "L3", check = function()
    local e1 = Sync.Expected(nil, 1, false)
    local e6 = Sync.Expected(nil, 6, false)
    local e7 = Sync.Expected(nil, 7, false)
    local e20 = Sync.Expected(nil, 20, false)
    local pool = 5 * R.balance.TRICKS_PER_LEVEL
    local ok = e1.spells.AT_Lacerating and e1.passives.AT_Moc and e1.passives.AT_Evasion and not e1.passives.AT_Mastery_I
        and e6.passives.AT_Mastery_I and e6.spells.AT_Volley and e6.spells.AT_UmbralStep and e6.spells.AT_Split
        and e7.passives.AT_Mastery_II and not e7.passives.AT_Mastery_I
        and not e20.passives.AT_Mastery_II and e20.passives.AT_Mastery_III and e20.passives.AT_GrandShow and e20.spells.AT_Piercing_I
        and e20.spells.AT_GrandFinale and e20.spells.AT_Detonator and e20.poolFromLevel == pool
    return ok and "PASS" or "FAIL", "Mistrzostwo I 5-6, II 7-10, III od 11; AddSpells 1/2/5/8; pula " .. s(pool),
        "pula " .. s(e20.poolFromLevel)
end})

-- ---------------------------------------------------------------- state: Showman, Ostatni trik, Dlugi pokaz
T.AddSync("state", {id = "ST.SHOW.WANT", name = "Showman: statusy tylko z pasywka i w turze; Wielki pokaz", layer = "L3", check = function()
    local st = {inTurn = true, show = 5, armed = true, grand = true}
    local w1 = Showman.Want(st, true, true)
    local w2 = Showman.Want(st, false, true)
    local ok = w1.armed and w1.level == "AT_SHOW_4" and w1.grand and not w2.armed and w2.level == nil
    return ok and "PASS" or "FAIL", "z pasywka: SHOW_4 + premia + grand; bez: nic", s(w1.level) .. " / " .. s(w2.level)
end})

T.AddSync("state", {id = "ST.LASTTRICK.GRANT", name = "Ostatni trik: start tury z 0 Trickow", layer = "L3", check = function()
    local a, b, c = LastTrick.Grant(true, 0), LastTrick.Grant(true, 1), LastTrick.Grant(false, 0)
    return (a and not b and not c) and "PASS" or "FAIL", "true,false,false", s(a) .. "," .. s(b) .. "," .. s(c)
end})

T.AddSync("state", {id = "ST.LONGSHOW.PLAN", name = "Bis: +2 tury kubka za nalozenie, bez Bis +1", layer = "L3", check = function()
    local a, b, c = LongShow.Plan(true), LongShow.Plan(false), LongShow.Plan(nil)
    return (a == 2 and b == 1 and c == 1) and "PASS" or "FAIL", "2, 1, 1", s(a) .. ", " .. s(b) .. ", " .. s(c)
end})

return true
