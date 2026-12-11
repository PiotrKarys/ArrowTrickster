-- Pakiety 3-5 starej klasy (Tests/Cases/Pakiet3.lua, Pakiet4.lua, Pakiet5.lua) przeniesione na klase v4: Cienisty lucznik, Krok w mroku,
-- Strzal teleportujacy, Straznik mroku (jedna ranga), Znikajacy lucznik, Fabled Huntress, AT_PRONE, Przebijajacy strzal, Detonator
-- (3 rozne DoT-y), cele obszarowek, Dlugi pokaz, Ostatni trik, Wielki final, pula z TRICKS_PER_LEVEL i progresja 13-20.
-- Bez: rang Straznika/Detonatora, Przeplywu, Rozpedu, +1 akcji, Echa. Dane = Ext.Stats (K.field), logika = funkcje czyste.
-- Podstawowe testy state tych mechanik sa w Mechanics.lua (ST.TELE.FIRST, ST.DETO.*, ST.SENTINEL.PLAN...); tu dane i szczegoly.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local PD = Ext.Require("Core/ProgressionData.lua")
local Events = Ext.Require("Core/Events.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local STEP = Ext.Require("Mechanics/UmbralStep.lua")
local SEN = Ext.Require("Mechanics/Sentinel.lua")
local VAN = Ext.Require("Mechanics/Vanish.lua")
local DET = Ext.Require("Mechanics/Detonator.lua")
local PIE = Ext.Require("Mechanics/Piercing.lua")
local LS = Ext.Require("Mechanics/LongShow.lua")
local LT = Ext.Require("Mechanics/LastTrick.lua")
local GF = Ext.Require("Mechanics/GrandFinale.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local Audience = Ext.Require("Mechanics/Audience.lua")
local Sync = Ext.Require("Mechanics/QoL_ProgressionSync.lua")

local s, has, field, checkField = K.s, K.has, K.field, K.checkField
local contains = K.contains

-- V1 (test 2026-12-04): pole funktorow bywa nieczytelne w Ext.Stats (nil) -> SKIP jak K.checkField (pilnuje check_mod)
local function eqField(ctx, id, name, key, want)
    local v, ex = field(name, key)
    if ex and v == nil then return ctx:Skip(id, name .. "." .. key, "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)") end
    ctx:Check(id, name .. "." .. key, s(v) == want, want, s(v))
end

-- ================================================================ Evasion, Cienisty lucznik (poz. 1 i 7)
T.Add("static", {id = "S.P3N.SHADOW", name = "Evasion (poz. 1) i Cienisty lucznik (poz. 7): widzenie, znacznik AT_IN_SHADOW", layer = "P3", run = function(ctx, done)
    checkField(ctx, "S.P3N.EVASION.BOOST", "AT_Evasion", "Boosts", {"AreaDamageEvade()"})
    checkField(ctx, "S.P3N.SHADOW.VISION", "AT_ShadowArcher", "Boosts",
        {"DarkvisionRangeMin(18)", "StatusImmunity(BLINDED_DARKNESS)", "IgnoreSurfaceCover(SurfaceDarknessCloud)"})
    K.exists(ctx, "S.P3N.SHADOW.MARK", "AT_IN_SHADOW")
    ctx:Check("S.P3N.PROG7", "poz. 7: AT_ShadowArcher; Evasion na 1 (bez rang Straznika)", K.passiveAt(7, "AT_ShadowArcher") and K.passiveAt(1, "AT_Evasion")
        and not K.passiveAt(7, "AT_Evasion"), "tak", table.concat((PD.levels[7] or {}).passivesAdded or {}, ","))
    done()
end})

-- G6/G7b: w cieniu skille za 2 Tricki kosztuja 1; z Szybkimi sztuczkami doplata N-1 w osobnym statusie
T.Add("static", {id = "S.P3N.SHADOW_DISCOUNT", name = "G6/G7b: znizka w cieniu (QUICK_T2: 2 -> 1; Krok w mroku)", layer = "P3", run = function(ctx, done)
    local t2 = R.lists.QUICK_T2 or {}
    local ids = {}
    for _, n in ipairs(t2) do ids[#ids + 1] = "SpellId('" .. n .. "')" end
    ctx:Check("S.P3N.SHADOW_DISCOUNT.LIST", "QUICK_T2 niepusta i zawiera Aimed, Salwe, Piercing (koszt COST_AIMED/VOLLEY/PIERCING)", K.has(t2, "AT_Aimed") and K.has(t2, "AT_Volley") and K.has(t2, "AT_Piercing_I")
        and not K.has(t2, "AT_Lacerating_Bleed"), "tak", table.concat(t2, ","))
    checkField(ctx, "S.P3N.SHADOW_DISCOUNT.BOOST", "AT_IN_SHADOW", "Boosts",
        {"IF(HasActionResource('ActionPoint',1,0,false,false,context.Source)", "ModifyUseCosts(Replace,AT_Tricks," .. (R.balance.COST_AIMED - R.balance.SHADOW_DISCOUNT) .. ",0,AT_Tricks)", "SpellId('AT_Aimed')",
         "SpellId('AT_Aimed_II')", "SpellId('AT_Aimed_III')", "SpellId('AT_Piercing_I')"})
    checkField(ctx, "S.P3N.SHADOW_DISCOUNT.STEP_1", "AT_STEP_USED_1", "Boosts", {"IF(not HasStatus('AT_IN_SHADOW',context.Source))", "ModifyUseCosts(Add,AT_Tricks," .. R.balance.STEP_EXTRA_COST .. ",0)"})
    checkField(ctx, "S.P3N.SHADOW_DISCOUNT.STEP_1S", "AT_STEP_SHADOW_1", "Boosts", {"IF(HasStatus('AT_IN_SHADOW',context.Source))", "ModifyUseCosts(Add,AT_Tricks," .. (R.balance.STEP_EXTRA_COST - R.balance.SHADOW_DISCOUNT) .. ",0)"})
    ctx:Check("S.P3N.SHADOW_DISCOUNT.CMD", "komenda at_shadow", Events.HasCommand("at_shadow") == true, "jest", "brak")
    done()
end})

-- ================================================================ Krok w mroku / Migniecie (poz. 2, AddSpells; jeden spell bez rang od 2026-12-04)
-- Zadanie 4 PRZEBUDOWA_BEZ_RANG.md (wariant b): 1. uzycie w turze za akcje dodatkowa, kazde nastepne za STEP_EXTRA_COST Tricki bez akcji dodatkowej
-- (w cieniu o SHADOW_DISCOUNT mniej), bez limitu. Jeden prog AT_STEP_USED_1 (+ AT_STEP_SHADOW_1), bez blokady po uzyciu, statusy bez ikony na portrecie.
T.Add("static", {id = "S.P3N.STEP", name = "Migniecie (jeden spell, koszt 1. i kolejnych uzyc, bez limitu, poz. 2 AddSpells)", layer = "P3", run = function(ctx, done)
    local n = "AT_UmbralStep"
    local tr = field(n, "TargetRadius")
    ctx:Check("S.P3N.STEP.RANGE." .. n, n .. " zasieg UMBRAL_STEP_RANGE", s(tr) == tostring(R.balance.UMBRAL_STEP_RANGE), tostring(R.balance.UMBRAL_STEP_RANGE), s(tr))
    local req = field(n, "RequirementConditions")
    ctx:Check("S.P3N.STEP.REQ." .. n, n .. ": bez blokady (Gwozdz nie unieruchamia od 2026-12-11)",
        req == nil or s(req) == "" or (not contains(s(req), "AT_AIMED_ROOTED") and not contains(s(req), "STEP_USED") and not contains(s(req), "STEP_SHADOW")),
        "brak warunku", s(req))
    local uc = s(field(n, "UseCosts"))
    ctx:Check("S.P3N.STEP.COST." .. n, n .. ": akcja dodatkowa, bez ruchu (D3)",
        contains(uc, "BonusActionPoint:1") and not contains(uc, "Movement"), "BonusActionPoint:1", uc)
    local cls = TC.Classify(n)
    ctx:Check("S.P3N.STEP.NEUTRAL." .. n, n .. " neutralny dla Showmana", cls.kind == "neutral", "neutral", s(cls.kind))
    checkField(ctx, "S.P3N.STEP.USED1", "AT_STEP_USED_1", "Boosts",
        {"IF(not HasStatus('AT_IN_SHADOW',context.Source)):UnlockSpellVariant(SpellId('AT_UmbralStep'),ModifyUseCosts(Replace,BonusActionPoint,0,0,BonusActionPoint),ModifyUseCosts(Add,AT_Tricks," .. R.balance.STEP_EXTRA_COST .. ",0)"},
        {"UmbralStep_I"})
    checkField(ctx, "S.P3N.STEP.SHADOW1", "AT_STEP_SHADOW_1", "Boosts",
        {"IF(HasStatus('AT_IN_SHADOW',context.Source)):UnlockSpellVariant(SpellId('AT_UmbralStep'),ModifyUseCosts(Replace,BonusActionPoint,0,0,BonusActionPoint),ModifyUseCosts(Add,AT_Tricks," .. (R.balance.STEP_EXTRA_COST - R.balance.SHADOW_DISCOUNT) .. ",0)"})
    eqField(ctx, "S.P3N.STEP.USED1_APPLY", "AT_STEP_USED_1", "OnApplyFunctors", "ApplyStatus(SELF,AT_STEP_SHADOW_1,100,-1)")
    eqField(ctx, "S.P3N.STEP.USED1_REMOVE", "AT_STEP_USED_1", "OnRemoveFunctors", "RemoveStatus(AT_STEP_SHADOW_1)")
    for _, g in ipairs({"STEP_USED_2", "STEP_USED_3", "STEP_SHADOW_2"}) do   -- bez literalu AT_ (check_mod: literal = istniejacy stat)
        local gone = "AT_" .. g
        local _, ex = field(gone, "StatusType")
        ctx:Check("S.P3N.STEP.GONE." .. gone, gone .. " usuniety (jeden prog kosztu)", not ex, "brak", K.yn(ex))
    end
    ctx:Check("S.P3N.STEP.LUA_USED", "UmbralStep.USED = jeden prog AT_STEP_USED_1", #STEP.USED == 1 and STEP.USED[1] == "AT_STEP_USED_1",
        "AT_STEP_USED_1", table.concat(STEP.USED, ","))
    ctx:Check("S.P3N.STEP.PROG", "poz. 2: AddSpells z Krokiem w mroku", K.spellAt(2, n), "tak", "nie")
    done()
end})

-- Statusy progow kosztu bez ikony na portrecie (koszt widac na skillu; decyzja autora 2026-12-04). Wyjatek Z3 (decyzja autora 2026-12-05):
-- AT_QUICK_COST_N widoczny na portrecie ("Szybkie sztuczki: doplata N"), bez napisu nad glowa i bez wpisu w dzienniku.
T.Add("static", {id = "S.P3N.COST_HIDDEN", name = "Statusy progow kosztu: DisablePortraitIndicator (doplata tylko w podpowiedzi skilla)", layer = "P3", run = function(ctx, done)
    local names = {"AT_STEP_USED_1", "AT_STEP_SHADOW_1"}
    for _, q in ipairs({0, 1, 2, 4, 8}) do
        for _, p in ipairs({"QUICK_COST_", "QUICK_SHADOW_", "QUICK_BOW_"}) do names[#names + 1] = "AT_" .. p .. q end
    end
    for _, nm in ipairs(names) do
        checkField(ctx, "S.P3N.COST_HIDDEN." .. nm, nm, "StatusPropertyFlags", {"DisablePortraitIndicator", "DisableOverhead", "DisableCombatlog"})
    end
    done()
end})

-- Audyt C5: wczytanie save'a poza walka zdejmuje status doplaty Migniecia (w walce zostaje).
T.Add("state", {id = "ST.P3N.STEP_LOAD", name = "Migniecie: wczytanie poza walka zdejmuje AT_STEP_USED_1 (C5)", layer = "P3", run = function(ctx, done)
    local oldParty, oldIn, oldHas, oldOsi, oldAT = U.PartyMembers, U.InCombat, U.HasStatus, U.Osi, TC.IsAT
    local on = {S_Out = true, S_In = true}
    local removed = {}
    U.PartyMembers = function() return {"S_Out", "S_In", "S_Other"} end
    TC.IsAT = function(c) return c ~= "S_Other" end
    U.InCombat = function(c) return c == "S_In" end
    U.HasStatus = function(c, st) return st == "AT_STEP_USED_1" and on[c] == true end
    U.Osi = function(fn, c, st) if fn == "RemoveStatus" then removed[#removed + 1] = c .. ":" .. st end return true end
    local ok, n = pcall(STEP.ResetOutOfCombat)
    U.PartyMembers, U.InCombat, U.HasStatus, U.Osi, TC.IsAT = oldParty, oldIn, oldHas, oldOsi, oldAT
    ctx:Check("ST.P3N.STEP_LOAD.OUT", "poza walka zdjete, w walce zostaje", ok and n == 1 and table.concat(removed, ",") == "S_Out:AT_STEP_USED_1",
        "S_Out:AT_STEP_USED_1", ok and table.concat(removed, ",") or tostring(n))
    done()
end})

T.Add("state", {id = "ST.P3N.STEP", name = "Migniecie: prog kosztu i koszt kolejnych uzyc w turze (czyste)", layer = "P3", run = function(ctx, done)
    -- {id, statusy, prog, status po uzyciu, koszt nastepnego bez cienia "bap/tricks", w cieniu}
    local cases = {
        {"NONE", {}, 0, "AT_STEP_USED_1", "1/0", "1/0"},
        {"ONE", {AT_STEP_USED_1 = true}, 1, "AT_STEP_USED_1", "0/2", "0/1"},
    }
    for _, c in ipairs(cases) do
        local n = STEP.Count(c[2])
        local nx = STEP.After(n)
        local a, b = K.StepNextCost(n, false), K.StepNextCost(n, true)
        local got = s(n) .. " -> " .. s(nx) .. " " .. a.bap .. "/" .. a.tricks .. " " .. b.bap .. "/" .. b.tricks
        local want = c[3] .. " -> " .. c[4] .. " " .. c[5] .. " " .. c[6]
        ctx:Check("ST.P3N.STEP." .. c[1], c[1] .. ": prog, nastepny status, koszt (bez cienia, w cieniu)", got == want, want, got)
    end
    -- bez limitu: 10 uzyc z rzedu = ten sam prog i ten sam koszt (2 Tricki), zadnej blokady
    local have, costs = {}, {}
    for _ = 1, 10 do
        local n = STEP.Count(have)
        local c = K.StepNextCost(n, false)
        costs[#costs + 1] = c.bap .. "/" .. c.tricks
        have[STEP.After(n)] = true
    end
    local want = "1/0," .. string.rep("0/2", 9, ",")
    ctx:Check("ST.P3N.STEP.NO_LIMIT", "10 uzyc w turze: 1. akcja dodatkowa, kolejne po 2 Tricki", table.concat(costs, ",") == want, want, table.concat(costs, ","))
    done()
end})

T.Add("state", {id = "ST.P3N.BOW", name = "Uklon: skill zjada, neutralne nie (czyste)", layer = "P3", run = function(ctx, done)
    -- {spell, zjada Uklon}; Detonator (A4) i Gwozdz programu (2026-12-11) nie zjadaja Uklonu
    for _, c in ipairs({{"AT_Lacerating_Bleed", true}, {"AT_Aimed_II", false}, {"AT_Piercing_I", true}, {"AT_Detonator", false}, {"AT_Split", true},
                        {"AT_UmbralStep", false}, {"AT_Sleight", false}, {"AT_TakeABow", false}, {"AT_Split_Hop", false}, {"AT_GrandFinale", false}}) do
        local cls = TC.Classify(c[1])
        local bow = c[2]
        ctx:Check("ST.P3N.BOW.CONSUMES." .. c[1], c[1] .. " zjada Uklon", Bow.Consumes(cls) == bow, s(bow), s(Bow.Consumes(cls)))
    end
    done()
end})

-- ================================================================ Straznik mroku (poz. 10, jedna ranga)
T.Add("static", {id = "S.P3N.SENTINEL", name = "Straznik mroku (v4): postawa-przelacznik, przerwanie SENTINEL_COSTS[1] Tricki, oprawa, poz. 10", layer = "P3", run = function(ctx, done)
    for _, n in ipairs({"AT_Sentinel_Shot", "AT_Interrupt_Sentinel", SEN.STANCE, SEN.HIT, SEN.SPENT, "AT_SENTINEL_NEXT_" .. R.balance.SENTINEL_COSTS[2], "AT_SENTINEL_TXT_" .. R.balance.SENTINEL_COSTS[2], SEN.TEXT_SPENT, "AT_Sentinel"}) do
        K.exists(ctx, "S.P3N.SENTINEL.EXISTS." .. n, n)
    end
    local cost = s(field("AT_Interrupt_Sentinel", "Cost"))
    ctx:Check("S.P3N.SENTINEL.COST", "przerwanie: SENTINEL_COSTS[1] Tricki, bez reakcji (D8)", contains(cost, "AT_Tricks:" .. R.balance.SENTINEL_COSTS[1]) and not contains(cost, "Reaction"), "AT_Tricks:" .. R.balance.SENTINEL_COSTS[1], cost)
    checkField(ctx, "S.P3N.SENTINEL.ASK", "AT_Interrupt_Sentinel", "InterruptDefaultValue", {"Ask"})
    checkField(ctx, "S.P3N.SENTINEL.INVISIBLE", "AT_Interrupt_Sentinel", "InterruptFlags", {"InterruptWhileInvisible"})
    checkField(ctx, "S.P3N.SENTINEL.FAST_SHOT", "AT_Sentinel_Shot", "SpellAnimation", {",,;,,;eb054308-7fce-4b85-bf4c-7a0031fda7ac"})
    checkField(ctx, "S.P3N.SENTINEL.STANCE", SEN.STANCE, "Boosts", {"UnlockInterrupt(AT_Interrupt_Sentinel)"})
    checkField(ctx, "S.P3N.SENTINEL.ENABLE", "AT_Interrupt_Sentinel", "EnableCondition", {"AT_SENTINEL_SPENT", "AT_SENTINEL_NEXT_" .. R.balance.SENTINEL_COSTS[2], "HasActionResource('AT_Tricks'," .. R.balance.SENTINEL_COSTS[2]})
    checkField(ctx, "S.P3N.SENTINEL.ON_CAST", "AT_Interrupt_Sentinel", "InterruptContext", {"OnSpellCast"})
    -- strzal-oprawa nie jest zwyklym atakiem (Tempo, Showman)
    local basicSet = {}
    for _, b in ipairs(R.basicAttacks or {}) do basicSet[b] = true end
    ctx:Check("S.P3N.SENTINEL.NOT_BASIC", "AT_Sentinel_Shot poza lista zwyklych atakow", not basicSet[SEN.SHOT], "poza lista", s(basicSet[SEN.SHOT]))
    ctx:Check("S.P3N.SENTINEL.SHOT_INTERNAL", "AT_Sentinel_Shot = wewnetrzny (licznik tury)", TC.Classify(SEN.SHOT).kind == "internal", "internal", s(TC.Classify(SEN.SHOT).kind))
    -- pasywka-przelacznik zamiast spelli
    for _, n in ipairs(SEN.TOGGLES) do
        checkField(ctx, "S.P3N.SENTINEL.TOGGLE." .. n, n, "Properties", {"IsToggled"})
        checkField(ctx, "S.P3N.SENTINEL.TOGGLE_ON." .. n, n, "ToggleOnFunctors", {"AT_SENTINEL_STANCE"})
    end
    ctx:Check("S.P3N.SENTINEL.ONE_TOGGLE", "jedna pasywka-przelacznik (bez rang I/II/III)", #SEN.TOGGLES == 1 and SEN.TOGGLES[1] == "AT_Sentinel", "AT_Sentinel", table.concat(SEN.TOGGLES, ","))
    local re = s(field(SEN.STANCE, "RemoveEvents") or "")
    ctx:Check("S.P3N.SENTINEL.STANCE_NO_EVENT", "postawa bez OnCombatEnded (wylacza Lua przez przelacznik)", not contains(re, "OnCombatEnded"), "brak", re)
    ctx:Check("S.P3N.SENTINEL.PROG", "poz. 10: AT_Sentinel; bez Sentinela na 1, 7 i 13", K.passiveAt(10, "AT_Sentinel") and not K.passiveAt(1, "AT_Sentinel")
        and not K.passiveAt(7, "AT_Sentinel") and not K.passiveAt(13, "AT_Sentinel"), "tak", table.concat((PD.levels[10] or {}).passivesAdded or {}, ","))
    done()
end})

T.Add("state", {id = "ST.P3N.SENTINEL", name = "Straznik: koszt SENTINEL_COSTS[1], potem [2], potem wyczerpany; nie kasuje Tempa (autor 2026-12-03); strzal nie zeruje Show", layer = "P3", run = function(ctx, done)
    local function plan(before)
        local p = SEN.Plan(before)
        return table.concat({p.cost, p.extra, s(p.next), s(p.spent), s(p.nextStatus), s(p.text)}, "/")
    end
    local SC = R.balance.SENTINEL_COSTS
    local cases = {
        {"FIRST", 0, ("%d/0/%d/false/AT_SENTINEL_NEXT_%d/AT_SENTINEL_TXT_%d"):format(SC[1], SC[2], SC[2], SC[2])},
        {"SECOND", 1, ("%d/%d/nil/true/nil/AT_SENTINEL_TXT_SPENT"):format(SC[2], SC[2] - SC[1])},
    }
    for _, c in ipairs(cases) do
        local got = plan(c[2])
        ctx:Check("ST.P3N.SENTINEL.PLAN." .. c[1], c[1], got == c[3], c[3], got)
    end
    ctx:Check("ST.P3N.SENTINEL.RANK", "bez rang: brak Rank/UNLIMITED/PER_ROUND, koszty = SENTINEL_COSTS", SEN.Rank == nil and SEN.UNLIMITED == nil and SEN.PER_ROUND == nil
        and table.concat(SEN.COSTS, ",") == table.concat(SC, ","), "brak, " .. table.concat(SC, ","), table.concat(SEN.COSTS, ","))
    local f1 = SEN.Fresh({combat = "A", uses = 1}, "A")
    local f2 = SEN.Fresh({combat = "A", uses = 1}, "B")
    ctx:Check("ST.P3N.SENTINEL.FRESH", "ta sama walka zachowuje, nowa zeruje", f1.uses == 1 and f2.uses == 0, "1/0", f1.uses .. "/" .. f2.uses)
    -- strzal-oprawa w srodku ciagu Show: bez resetu i bez wzrostu (wewnetrzny)
    local st = TC.StartTurn({combat = "C", round = 1}, {combat = "C", round = 1, t = 1})
    st = TC.OnUse(st, TC.Classify("AT_Lacerating_Bleed"))
    st = TC.OnUse(st, TC.Classify("AT_Aimed"))
    local before = s(st.show) .. "/" .. s(st.chain)
    st = TC.OnUse(st, TC.Classify(SEN.SHOT))
    local after = s(st.show) .. "/" .. s(st.chain)
    ctx:Check("ST.P3N.SENTINEL.SHOT_NO_RESET", "strzal Straznika: Show bez zmian", before == after and st.show == 2, before, after)
    done()
end})

-- ================================================================ Znikajacy lucznik (poz. 14, raz na walke)
T.Add("static", {id = "S.P3N.VANISH", name = "Znikajacy lucznik (poz. 14): przerwanie, oprawa, niewidzialnosc, raz na walke", layer = "P3", run = function(ctx, done)
    for _, n in ipairs({"AT_VanishingArcher", "AT_Interrupt_Vanish", "AT_Vanish_Step", VAN.FROM, VAN.VANISHED}) do K.exists(ctx, "S.P3N.VANISH.EXISTS." .. n, n) end
    checkField(ctx, "S.P3N.VANISH.UNLOCK", "AT_VanishingArcher", "Boosts", {"UnlockInterrupt(AT_Interrupt_Vanish)"})
    checkField(ctx, "S.P3N.VANISH.COST", "AT_Interrupt_Vanish", "Cost", {"ReactionActionPoint:1", "AT_Tricks:" .. R.balance.COST_VANISH})
    checkField(ctx, "S.P3N.VANISH.ORDER", "AT_Interrupt_Vanish", "Properties", {"AT_VANISH_FROM", "UseSpell(OBSERVER_OBSERVER,AT_Vanish_Step"})
    checkField(ctx, "S.P3N.VANISH.CD", "AT_Interrupt_Vanish", "Cooldown", {"OncePerCombat"})
    checkField(ctx, "S.P3N.VANISH.FIRST_INVIS", "AT_Vanish_Step", "SpellProperties", {"ApplyStatus(AT_VANISHED"})
    checkField(ctx, "S.P3N.VANISH.FLAG", "AT_Vanish_Step", "SpellFlags", {"Invisible"})
    local re = s(field(VAN.VANISHED, "RemoveEvents"))
    ctx:Check("S.P3N.VANISH.NO_ONDAMAGE", "AT_VANISHED: w danych tylko koniec walki (atak zdejmuje Lua; test w grze 11.12)", not contains(re, "OnDamage") and not contains(re, "OnAttack") and not contains(re, "OnSpellCast") and contains(re, "OnCombatEnded"), "OnCombatEnded", re)
    ctx:Check("S.P3N.VANISH.NO_CONDITIONS", "AT_VANISHED bez RemoveConditions", s(field(VAN.VANISHED, "RemoveConditions") or "") == "", "puste", s(field(VAN.VANISHED, "RemoveConditions")))
    local B = VAN.Breaks
    ctx:Check("S.P3N.VANISH.BREAKS", "Breaks: atak i szkodliwy czar tak; Vanish_Step, Przetasowanie (bez flag) nie",
        B("AT_Lacerating_Bleed", {"IsAttack", "IsHarmful"}) and B("X", {"IsHarmful"}) and not B("AT_Vanish_Step", {"IsAttack"}) and not B("AT_Sleight_III", {}) and not B(nil, {"IsAttack"}),
        "tak/tak/nie/nie/nie", "")
    local sg = s(field(VAN.VANISHED, "StatusGroups"))
    ctx:Check("S.P3N.VANISH.SG_INVISIBLE", "AT_VANISHED w SG_Invisible (zwykla niewidzialnosc, decyzja autora 2026-12-11)", contains(sg, "SG_Invisible"), "SG_Invisible", sg)
    checkField(ctx, "S.P3N.VANISH.STEALTH", VAN.VANISHED, "Boosts", {"Invisibility()", "Skill(Stealth, " .. R.balance.VANISH_STEALTH_BONUS .. ")"})
    checkField(ctx, "S.P3N.VANISH.DURATION", "AT_Vanish_Step", "SpellProperties", {"ApplyStatus(AT_VANISHED,100," .. R.balance.VANISH_TURNS .. ")"})
    checkField(ctx, "S.P3N.VANISH.INTERRUPT_FLAG", "AT_Interrupt_Vanish", "InterruptFlags", {"InterruptWhileInvisible"})
    ctx:Check("S.P3N.VANISH.INTERNAL", "AT_Vanish_Step = wewnetrzny", TC.Classify("AT_Vanish_Step").kind == "internal", "internal", s(TC.Classify("AT_Vanish_Step").kind))
    ctx:Check("S.P3N.VANISH.PROG", "poz. 14: AT_VanishingArcher (nie 9)", K.passiveAt(14, "AT_VanishingArcher") and not K.passiveAt(9, "AT_VanishingArcher"), "tak",
        table.concat((PD.levels[14] or {}).passivesAdded or {}, ","))
    ctx:Check("S.P3N.VANISH.NO_G9", "G9 usuniete: brak Vanish.Expire / ClearMemory (W2, bez Lua)", VAN.Expire == nil and VAN.ClearMemory == nil, "brak", type(VAN.Expire) .. "/" .. type(VAN.ClearMemory))
    done()
end})

T.Add("state", {id = "ST.P3N.VANISH", name = "Znikajacy lucznik: punkt teleportu 3 m od atakujacego (czyste)", layer = "P3", run = function(ctx, done)
    local function r(v) return ("%g"):format(math.floor(v * 100 + 0.5) / 100) end
    local function d(...) local x, y, z = VAN.Dest(...) return r(x) .. "," .. r(y) .. "," .. r(z) end
    local cases = {
        {"AWAY_X", {0, 5, 0, -2, 5, 0, 3}, "3,5,0"},
        {"AWAY_Z", {1, 0, 1, 1, 7, -4, 3}, "1,0,4"},           -- wysokosc atakujacego nie zmienia y postaci
        {"SAME_SPOT", {2, 0, 2, 2, 0, 2, 3}, "5,0,2"},          -- zapas: kierunek +X
        {"SIDE_90", {0, 0, 0, -1, 0, 0, 3, math.pi / 2}, "0,0,3"},
    }
    for _, c in ipairs(cases) do
        local got = d(table.unpack(c[2]))
        ctx:Check("ST.P3N.VANISH.DEST." .. c[1], c[1], got == c[3], c[3], got)
    end
    ctx:Check("ST.P3N.VANISH.DIST", "odleglosc 3 m, 5 prob (prosto, 2 boki, 2 skosy)", VAN.DIST == 3.0 and #VAN.ANGLES == 5, "3.0 / 5", s(VAN.DIST) .. " / " .. #VAN.ANGLES)
    done()
end})

-- ================================================================ Fabled Huntress, AT_PRONE
T.Add("static", {id = "S.P4N.HUNTRESS", name = "Fabled Huntress (poz. 12, -1 do progu krytyka)", layer = "P4", run = function(ctx, done)
    checkField(ctx, "S.P4N.HUNTRESS.BOOST", "AT_FabledHuntress", "Boosts", {"ReduceCriticalAttackThreshold(1)"})
    ctx:Check("S.P4N.HUNTRESS.PROG", "poz. 12: AT_FabledHuntress", K.passiveAt(12, "AT_FabledHuntress"), "tak", table.concat((PD.levels[12] or {}).passivesAdded or {}, ","))
    done()
end})

T.Add("static", {id = "S.P4N.PRONE", name = "AT_PRONE (using PRONE) jako moj debuff, AT_DETONABLE", layer = "P4", run = function(ctx, done)
    for _, n in ipairs({"AT_PRONE", DET.MARK}) do K.exists(ctx, "S.P4N.PRONE.EXISTS." .. n, n) end
    local st = Ext.Stats.Get("AT_PRONE")
    local ok, using = pcall(function() return st and st.Using end)
    if ok and using ~= nil then
        ctx:Check("S.P4N.PRONE.USING", "AT_PRONE using PRONE", s(using) == "PRONE", "PRONE", s(using))
    else
        ctx:Skip("S.P4N.PRONE.USING", "AT_PRONE.Using", "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)")
    end
    ctx:Check("S.P4N.PRONE.MINE", "AT_PRONE na liscie moich debuffow (rejestr)", K.has(R.myDebuffs, "AT_PRONE"), "tak", "nie")
    done()
end})

-- ================================================================ Przebijajacy strzal (poz. 8, AddSpells; tylko ranga I od 2026-12-04)
T.Add("static", {id = "S.P4N.PIERCING", name = "Przebijajacy strzal: linia PIERCING_RANGE m x 2 m, rzut na Sile, COST_PIERCING Tricki, bez wariantow, tylko wrogowie", layer = "P4", run = function(ctx, done)
    for _, n in ipairs({"AT_Piercing_I"}) do
        K.exists(ctx, "S.P4N.PIERCING.EXISTS." .. n, n)
        eqField(ctx, "S.P4N.PIERCING.WIDTH." .. n, n, "Base", "2")
        eqField(ctx, "S.P4N.PIERCING.RANGE." .. n, n, "Range", tostring(R.balance.PIERCING_RANGE))
        checkField(ctx, "S.P4N.PIERCING.ROLL." .. n, n, "SpellRoll", {"not SavingThrow(Ability.Strength", "context.Source.ProficiencyBonus", "GetModifier(context.Source.Charisma)"})
        eqField(ctx, "S.P4N.PIERCING.COST." .. n, n, "UseCosts", "ActionPoint:1;AT_Tricks:" .. R.balance.COST_PIERCING)
        local cont = s(field(n, "ContainerSpells") or "")
        ctx:Check("S.P4N.PIERCING.NO_VARIANTS." .. n, n .. " bez kontenera wariantow (F3)", cont == "" or cont == "nil", "brak", cont)
        local surf = s(field(n, "SurfaceGrowInterval") or "")
        ctx:Check("S.P4N.PIERCING.NO_GROW." .. n, n .. " bez rosnacej powierzchni (opoznienie, F3)", surf == "" or surf == "nil" or surf == "0", "brak", surf)
        checkField(ctx, "S.P4N.PIERCING.TARGETS." .. n, n, "TargetConditions", {"Character()", "not Ally()"})
        ctx:Check("S.P4N.PIERCING.QUICK." .. n, n .. " w Szybkich sztuczkach i w liscie koszt 2", K.has(R.lists.QUICK, n) and K.has(R.lists.QUICK_T2, n), "jest", "brak")
        ctx:Check("S.P4N.PIERCING.SHOW." .. n, n .. " grupa Showmana PIERCING", TC.Classify(n).group == "PIERCING", "PIERCING", s(TC.Classify(n).group))
        checkField(ctx, "S.P4N.PIERCING.MOC." .. n, n, "SpellSuccess", {"AT_MOC_EV"}, {"AT_" .. "MOC_HALF_EV"})
    end
    K.exists(ctx, "S.P4N.PIERCING.REQ", PIE.REQ)
    ctx:Check("S.P4N.PIERCING.PROG", "poz. 8: AddSpells z AT_Piercing_I", K.spellAt(8, "AT_Piercing_I"), "tak", "nie")
    done()
end})

T.Add("state", {id = "ST.P4N.PIERCE_PICK", name = "F3: losowa rodzina debuffu Piercingu (czyste), kubek po k20 od 10", layer = "P4", run = function(ctx, done)
    local n = #PIE.FAMS
    local seen = {}
    for i = 0, n - 1 do seen[#seen + 1] = s(PIE.Pick((i + 0.5) / n)) end
    ctx:Check("ST.P4N.PIERCE_PICK.ALL", "kazda rodzina osiagalna (" .. n .. ")", #seen == n and n == 5, 5, table.concat(seen, ","))
    ctx:Check("ST.P4N.PIERCE_PICK.EDGE", "r = 0 / 0.999: pierwsza / ostatnia rodzina", PIE.Pick(0) == PIE.FAMS[1].id and PIE.Pick(0.999) == PIE.FAMS[n].id,
        PIE.FAMS[1].id .. "/" .. PIE.FAMS[n].id, s(PIE.Pick(0)) .. "/" .. s(PIE.Pick(0.999)))
    -- audyt B2 (2026-12-04): k20 od PIE.DC (K20_PIERCING_DC) bez ulatwienia, potem kubek: I na progu -> II(RESET), czysty cel I(add)
    local BAL = R.balance
    ctx:Check("ST.P4N.PIERCE_PICK.DC", "Przebicie: k20 od K20_PIERCING_DC", PIE.DC == BAL.K20_PIERCING_DC, BAL.K20_PIERCING_DC, s(PIE.DC))
    local function fixed(v) return function() return v end end
    local o = {dc = PIE.DC, advantage = false, add = BAL.CUP_ADD_TURNS}
    local d1 = DR.Decide(DR.FAMS, {"BLEEDING"}, {BLEEDING = {level = 1, turns = BAL.CUP_LEVEL_UP_TURNS - BAL.CUP_ADD_TURNS}}, {dc = o.dc, advantage = false, add = o.add, rng = fixed(PIE.DC)})
    local d2 = DR.Decide(DR.FAMS, {"BANE"}, {}, {dc = o.dc, advantage = false, add = o.add, rng = fixed(20)})
    local d3 = DR.Decide(DR.FAMS, {"BANE"}, {}, {dc = o.dc, advantage = false, add = o.add, rng = fixed(PIE.DC - 1)})
    ctx:Check("ST.P4N.PIERCE_PICK.CUP", "k20 = DC: I na progu -> II/CUP_RESET, k20 20: czysty -> I/add", d1.rolled and d1.apply[1] == "AT_BLEEDING_II" and d1.items[1].turns == BAL.CUP_RESET_TURNS
        and d2.apply[1] == "AT_BANE_I" and d2.items[1].turns == BAL.CUP_ADD_TURNS, "AT_BLEEDING_II/" .. BAL.CUP_RESET_TURNS .. ", AT_BANE_I/" .. BAL.CUP_ADD_TURNS,
        s(d1.apply[1]) .. "/" .. s(d1.items[1] and d1.items[1].turns) .. ", " .. s(d2.apply[1]) .. "/" .. s(d2.items[1] and d2.items[1].turns))
    ctx:Check("ST.P4N.PIERCE_PICK.FAIL9", "k20 DC-1: bez debuffu, jeden rzut (bez ulatwienia)", d3.rolled and #d3.apply == 0 and d3.roll.b == nil,
        "brak/1 kosc", s(d3.apply[1]) .. "/" .. (d3.roll and d3.roll.b == nil and "1 kosc" or "2 kosci"))
    done()
end})

-- ================================================================ Detonator (poz. 10, 3 Tricki, raz na walke, 12 m, 3 rozne DoT-y)
T.Add("static", {id = "S.P4N.DETO", name = "Detonator (v4): sztylet, cel gotowy (DoT-y), bez rzutu, poz. 10, COST_DETONATOR Tricki, raz na walke, DETONATOR_RANGE m", layer = "P4", run = function(ctx, done)
    for _, n in ipairs({"AT_Detonator", DET.STRIKE, DET.HIT, DET.DMG[1], DET.DMG[#DET.DMG], DET.REFUND, DET.MARK}) do K.exists(ctx, "S.P4N.DETO.EXISTS." .. n, n) end
    eqField(ctx, "S.P4N.DETO.COST", "AT_Detonator", "UseCosts", "AT_Tricks:" .. R.balance.COST_DETONATOR)
    eqField(ctx, "S.P4N.DETO.COOLDOWN", "AT_Detonator", "Cooldown", "OncePerTurn")
    eqField(ctx, "S.P4N.DETO.RANGE", "AT_Detonator", "TargetRadius", tostring(R.balance.DETONATOR_RANGE))
    eqField(ctx, "S.P4N.DETO.TYPE", "AT_Detonator", "SpellType", "Target")
    local roll = field("AT_Detonator", "SpellRoll")
    ctx:Check("S.P4N.DETO.NOROLL", "bez rzutu na trafienie", roll == nil or s(roll) == "" or s(roll) == "[]", "brak", s(roll))
    checkField(ctx, "S.P4N.DETO.DAGGER", "AT_Detonator", "RequirementConditions", {"IsWeaponOfProficiencyGroup('Daggers'"}, {"AT_AIMED_ROOTED"})
    checkField(ctx, "S.P4N.DETO.TARGET", "AT_Detonator", "TargetConditions", {"Character()", "HasStatus('AT_DETONABLE')"})
    checkField(ctx, "S.P4N.DETO.INVIS", "AT_Detonator", "SpellFlags", {"Invisible"})
    ctx:Check("S.P4N.DETO.NO_QUICK", "Detonator poza Szybkimi sztuczkami (koszt bez akcji)", not K.has(R.lists.QUICK, "AT_Detonator"), "poza", "na liscie")
    ctx:Check("S.P4N.DETO.SHOW", "grupa Showmana DETONATOR", TC.Classify("AT_Detonator").group == "DETONATOR", "DETONATOR", s(TC.Classify("AT_Detonator").group))
    ctx:Check("S.P4N.DETO.PROG", "poz. 10: AddSpells z AT_Detonator (nie 11)", K.spellAt(10, "AT_Detonator") and not K.spellAt(11, "AT_Detonator"), "tak",
        table.concat((PD.levels[10] or {}).spells or {}, ","))
    ctx:Check("S.P4N.DETO.STRIKE_INTERNAL", "cios AT_Detonator_Strike = wewnetrzny (Showman liczy sam Detonator)", TC.Classify(DET.STRIKE).kind == "internal", "internal", s(TC.Classify(DET.STRIKE).kind))
    local sc = s(field(DET.STRIKE, "UseCosts") or "")
    ctx:Check("S.P4N.DETO.STRIKE_FREE", "cios bez kosztu", sc == "" or sc == "nil", "brak", sc)
    -- wariant (a) 2026-12-05: teleport z Lua, w danych bez TeleportSource
    local sp = s(field("AT_Detonator", "SpellProperties") or "")
    ctx:Check("S.P4N.DETO.LUA_TP", "teleport z Lua (TeleportTo, Beside), bez Teleport w danych", type(DET.TeleportTo) == "function" and type(DET.Beside) == "function"
        and not sp:find("Teleport"), "Lua / brak w danych", sp)
    local D = DET.TP_DIST
    local bx, _, bz = DET.Beside(10, 0, 0, 0, 0, 0, D, 0)
    local sx, _, sz = DET.Beside(0, 0, 0, 0, 0, 0, D, math.pi / 2)
    ctx:Check("S.P4N.DETO.BESIDE", "punkt TP_DIST (2,0 m, decyzja 2026-12-10) od celu w strone postaci; obrot 90 st.; postac na celu -> +X",
        D == 2.0 and math.abs(bx - D) < 1e-6 and math.abs(bz) < 1e-6 and math.abs(sx) < 1e-6 and math.abs(sz - D) < 1e-6,
        "2.0,0 / 0,2.0", ("%.2f,%.2f / %.2f,%.2f"):format(bx, bz, sx, sz))
    local hx, _, hz = DET.Beside(10, 0, 0, 0, 0, 0, D, 0, "behind")
    local ox, _, oz = DET.Beside(0, 0, 0, 0, 0, 0, D, 0, "behind")
    ctx:Check("S.P4N.DETO.BEHIND", "behind: punkt TP_DIST za celem (po drugiej stronie niz postac)",
        math.abs(hx + D) < 1e-6 and math.abs(hz) < 1e-6 and math.abs(ox + D) < 1e-6 and math.abs(oz) < 1e-6,
        "-2.0,0 / -2.0,0", ("%.2f,%.2f / %.2f,%.2f"):format(hx, hz, ox, oz))
    -- facing (2026-12-10): plecy celu o obrocie r w strone (sin r, cos r); r = 90 -> +X, r = 0 -> +Z, r = -90 -> -X
    local f1x, _, f1z = DET.BehindFacing(90, 0, 0, 0, D, 0)
    local f2x, _, f2z = DET.BehindFacing(0, 5, 0, 5, D, 0)
    local f3x, _, f3z = DET.BehindFacing(-90, 0, 0, 0, D, 0)
    ctx:Check("S.P4N.DETO.FACING", "facing: za plecami celu wg obrotu Y; domyslnie TP_SIDE = facing (2026-12-10)",
        DET.TP_SIDE == "facing" and math.abs(f1x - D) < 1e-6 and math.abs(f1z) < 1e-6 and math.abs(f2x - 5) < 1e-6
        and math.abs(f2z - 5 - D) < 1e-6 and math.abs(f3x + D) < 1e-6 and math.abs(f3z) < 1e-6,
        "2,0 / 5,7 / -2,0 / facing", ("%.1f,%.1f / %.1f,%.1f / %.1f,%.1f / %s"):format(f1x, f1z, f2x, f2z, f3x, f3z, s(DET.TP_SIDE)))
    ctx:Check("S.P4N.DETO.SPOT", "punkt 0,8 m odrzucony, 2,0 m ok, 3,0 m odrzucony",
        not DET.SpotOk(0.8, 0, 0, 0) and DET.SpotOk(2.0, 0, 0, 0) and not DET.SpotOk(3.0, 0, 0, 0), "nie/tak/nie", "inaczej")
    checkField(ctx, "S.P4N.DETO.NOAOO", DET.NOAOO, "Boosts", {"IgnoreLeaveAttackRange()"})
    ctx:Check("S.P4N.DETO.MIN_DOTS", "gotowy przy 3 z 5 rodzin DoT (pakiet 2)", DET.MIN_DOTS == 3 and #DET.DOT_GROUPS == 5, "3 / 5", s(DET.MIN_DOTS) .. " / " .. #DET.DOT_GROUPS)
    ctx:Check("S.P4N.DETO.DMG_N", "statusy obrazen >= liczba grup debuffow (" .. #DET.GROUPS .. ")", #DET.DMG >= #DET.GROUPS, ">= " .. #DET.GROUPS, #DET.DMG)
    for k, n in ipairs(DET.DMG) do
        checkField(ctx, "S.P4N.DETO.DMG." .. n, n, "OnApplyFunctors", {("DealDamage(%dd10,Force"):format(2 * k)})
    end
    checkField(ctx, "S.P4N.DETO.REFUND_FUNCTOR", DET.REFUND, "OnApplyFunctors", {"RestoreResource(AT_Tricks," .. R.balance.TRICKS_DETONATOR_REFUND .. ",0)"})
    -- kosc tiku rodziny: k4 (Krwawienie, Zatrucie, Rozzarzenie), Korozja DOT_DIE_CORROSION, Porazenie DOT_DIE_SHOCK (pakiet 2)
    local function dieOf(fam)
        if fam == "CORROSION" then return R.balance.DOT_DIE_CORROSION end
        if fam == "SHOCK" then return R.balance.DOT_DIE_SHOCK end
        return 4
    end
    -- tiki DoT-ow = TickFunctors statusow (pole funktorow nieczytelne w grze; w atrapie sprawdzane)
    for st, def in pairs(DET.DOTS) do
        checkField(ctx, "S.P4N.DETO.TICKDATA." .. st, st, "TickFunctors", {("DealDamage(%dd%d,%s)"):format(def.dice, dieOf(def.fam), def.type)})
    end
    local fams = {}
    for _, def in pairs(DET.DOTS) do fams[def.fam] = def.type end
    for fam, typ in pairs(fams) do
        for n = 1, DET.TICK_MAX do
            local st = DET.TickStatus(fam, n)
            checkField(ctx, "S.P4N.DETO.TICK." .. st, st, "OnApplyFunctors", {("DealDamage(%dd%d,%s)"):format(n, dieOf(fam), typ)})
        end
    end
    done()
end})

T.Add("state", {id = "ST.P4N.DETO", name = "Detonator: liczenie moich debuffow, plan ciosu (bez limitu, 2k10), cel wskazany, tury i tiki (czyste)", layer = "P4", run = function(ctx, done)
    local cases = {
        {"NONE", {}, 0},
        {"ONE", {AT_BLEEDING_I = true}, 1},
        {"SAME_FAMILY_I_II", {AT_BLEEDING_I = true, AT_BLEEDING_II = true}, 1},
        {"SAME_FAMILY_V", {AT_BLEEDING_V = true, AT_BLEEDING_III = true}, 1},
        {"TWO_FAMILIES", {AT_BLEEDING_II = true, AT_POISONED_IV = true}, 2},
        {"LIGHT_PLUS_PRONE", {AT_BANE_II = true, AT_PRONE = true}, 2},
        {"FIVE", {AT_BLEEDING_I = true, AT_POISONED_V = true, AT_BURNING_III = true, AT_BANE_I = true, AT_PRONE = true}, 5},
        {"REMOVED", {AT_SLOWED_I = true, AT_EXPOSED = true}, 0},
        {"FOREIGN", {PRONE = true, BLEEDING = true}, 0},
    }
    for _, c in ipairs(cases) do
        local n = DET.Count(function(st) return c[2][st] == true end)
        ctx:Check("ST.P4N.DETO.COUNT." .. c[1], c[1], n == c[3], c[3], n)
    end
    local function ready(set) return DET.Ready(function(st) return set[st] == true end) end
    ctx:Check("ST.P4N.DETO.READY.3DOT", "3 rozne DoT-y (poziomy mieszane): gotowy", ready({AT_BLEEDING_II = true, AT_POISONED_I = true, AT_BURNING_V = true}), true, "nie")
    ctx:Check("ST.P4N.DETO.READY.2DOT", "2 DoT-y + przewrocenie: niegotowy", not ready({AT_BLEEDING_I = true, AT_POISONED_I = true, AT_PRONE = true}), false, "tak")
    ctx:Check("ST.P4N.DETO.READY.BANE", "pakiet 2: 2 DoT-y + Zguba: niegotowy (Zguba poza progiem)", not ready({AT_BLEEDING_I = true, AT_POISONED_I = true, AT_BANE_II = true}), false, "tak")
    ctx:Check("ST.P4N.DETO.READY.SAME_FAMILY", "ta sama rodzina I+II to jeden DoT: niegotowy", not ready({AT_BLEEDING_I = true, AT_BLEEDING_II = true, AT_POISONED_I = true}), false, "tak")
    local plans = {
        {"ONE", 1, "1/AT_DETO_D10_1/false"},
        {"THREE", 3, "3/AT_DETO_D10_3/false"},
        {"SEVEN", 7, "7/AT_DETO_D10_7/false"},
        {"OVER", 9, "9/AT_DETO_D10_7/true"},
        {"ZERO", 0, "0/nil/false"},
    }
    for _, c in ipairs(plans) do
        local p = DET.PlanHit(c[2])
        local got = table.concat({p.count, s(p.dmg), s(p.over)}, "/")
        ctx:Check("ST.P4N.DETO.PLAN." .. c[1], c[2] .. " debuffy", got == c[3], c[3], got)
    end
    -- cel wskazany (UsingSpellOnTarget): znacznik trafienia na innym celu jest pomijany
    local rec = {target = "A", t = 1000}
    for _, c in ipairs({{"SAME", "A", 2000, rec, true}, {"OTHER", "B", 2000, rec, false}, {"STALE", "B", 1000 + DET.TARGET_MS + 1, rec, true}, {"NO_RECORD", "B", 2000, nil, true}}) do
        local got = DET.IsAimed("C", c[2], c[3], c[4])
        ctx:Check("ST.P4N.DETO.AIM." .. c[1], c[1], got == c[5], s(c[5]), s(got))
    end
    -- zwrot 3 Trickow za zabojstwo w oknie
    local ok1, ok2, ok3 = DET.KillRefund({target = "x", t = 1000}, "x", 2500), DET.KillRefund({target = "x", t = 1000}, "y", 1500), DET.KillRefund({target = "x", t = 1000}, "x", 1000 + DET.KILL_MS + 1)
    ctx:Check("ST.P4N.DETO.KILL", "zabojstwo celu w oknie: zwrot; inny cel / po oknie: nie", ok1 and not ok2 and not ok3, "true,false,false", s(ok1) .. "," .. s(ok2) .. "," .. s(ok3))
    -- tury z dwoch odczytow i plan tikow
    for _, c in ipairs({{"SAME", 2, 2, 2}, {"MISMATCH_MIN", 3, 2, 2}, {"ONLY_OSI", 2, nil, 2}, {"ONLY_ENT", nil, 3, 3}, {"NONE", nil, nil, nil}, {"INFINITE", -1, nil, nil}}) do
        local t, note = DET.PickTurns(c[2], c[3])
        ctx:Check("ST.P4N.DETO.TURNS." .. c[1], ("osi %s, ent %s"):format(s(c[2]), s(c[3])), t == c[4], s(c[4]), s(t) .. " (" .. s(note) .. ")")
    end
    local plan = DET.PlanTicks({{"AT_BLEEDING_II", 2}, {"AT_POISONED_I", 3}, {"AT_BURNING_V", 4}, {"AT_BANE_II", 2}, {"AT_BURNING_I", 0}})
    local got = {}
    for _, tk in ipairs(plan) do got[#got + 1] = tk.status .. (tk.capped and "*" or "") end
    local want = "AT_DETO_TICK_BLEED_4,AT_DETO_TICK_BURN_20,AT_DETO_TICK_POISON_3"
    ctx:Check("ST.P4N.DETO.PLAN_TICKS", "II x2 -> 4k4, I x3 -> 3k4, V x4 -> 20k4, Zguba i 0 tur pominiete", table.concat(got, ",") == want, want, table.concat(got, ","))
    -- poziomy DoT: kosci = numer poziomu (III x3 = 9, IV x3 = 12), nad TICK_MAX przyciete
    local p2 = DET.PlanTicks({{"AT_BLEEDING_III", 3}, {"AT_POISONED_IV", 3}, {"AT_BURNING_V", 5}})
    local g2 = {}
    for _, tk in ipairs(p2) do g2[#g2 + 1] = tk.status .. (tk.capped and "*" or "") end
    local w2 = "AT_DETO_TICK_BLEED_9,AT_DETO_TICK_BURN_20*,AT_DETO_TICK_POISON_12"
    ctx:Check("ST.P4N.DETO.PLAN_TICKS_LEVELS", "III x3 -> 9k4, IV x3 -> 12k4, V x5 -> 20 (przyciete)", table.concat(g2, ",") == w2, w2, table.concat(g2, ","))
    ctx:Check("ST.P4N.DETO.DOTS", "25 statusow DoT (5 rodzin x 5 poziomow), numer poziomu = nazwa; kosci: poziom albo lista Korozji", (function()
        local n, okd = 0, true
        for st, def in pairs(DET.DOTS) do n = n + 1 local lv = {"_I$", "_II$", "_III$", "_IV$", "_V$"}
            local wantIdx = nil
            for i, pat in ipairs(lv) do if st:find(pat) then wantIdx = i end end
            local wantDice = st:find("CORROSION") and R.balance.DOT_DICE_CORROSION[wantIdx] or wantIdx
            if def.dice ~= wantDice then okd = false end end
        return n == 25 and okd and DET.TICK_MAX == 20
    end)(), "25, kosc = poziom (Korozja: lista), TICK_MAX 20", "?")
    done()
end})

-- ================================================================ Cele obszarowek (F2/G1): Salwa i Przebijajacy
T.Add("static", {id = "S.P4N.TARGETS", name = "F2/G1: cele Salwy (bez sojusznikow i mebli, ziemia), strefa 3 m, 2 Tricki", layer = "P4", run = function(ctx, done)
    -- kontener AT_Volley bez celu (S.BAL.CONTAINER, autor 2026-12-03)
    for _, n in ipairs({"AT_Volley_Base", "AT_Volley_BloodMist", "AT_Volley_Rot", "AT_Volley_Embers"}) do
        local tc = s(field(n, "TargetConditions"))
        ctx:Check("S.P4N.TARGETS." .. n, n .. ".TargetConditions", contains(tc, "not Ally()") and contains(tc, "not Item()") and not contains(tc, "Character()"),
            "not Ally() and not Item() (bez Character(): ziemia)", tc)
    end
    for _, n in ipairs({"AT_Volley_BloodMist", "AT_Volley_Rot", "AT_Volley_Embers"}) do
        eqField(ctx, "S.P4N.VOLLEY.COST." .. n, n, "UseCosts", "ActionPoint:1;AT_Tricks:" .. R.balance.COST_VOLLEY)
        eqField(ctx, "S.P4N.VOLLEY.RADIUS." .. n, n, "AreaRadius", tostring(R.balance.VOLLEY_AREA_RADIUS))
    end
    local sp = field("AT_Volley_Base", "SpellProperties")
    if sp == nil then   -- funktory w SE v33 nieczytelne; pilnuje check_mod
        ctx:Skip("S.P4N.TARGETS.GROUND", "Salwa: GROUND w SpellProperties", "pole funktorow nieczytelne w Ext.Stats")
    else
        ctx:Check("S.P4N.TARGETS.GROUND", "Salwa: GROUND w SpellProperties (cel na ziemi)", contains(sp, "GROUND"), "GROUND:", s(sp))
    end
    done()
end})

-- ================================================================ Dlugi pokaz, Ostatni trik, Wielki final, As, Moc, Publicznosc (nowe v4)
T.Add("static", {id = "S.P5N.LONGSHOW", name = "Bis (wybor B): pasywka, kubek DebuffRoll pyta Bis o tury", layer = "P5", run = function(ctx, done)
    K.exists(ctx, "S.P5N.LONGSHOW.EXISTS", LS.PASSIVE)
    ctx:Check("S.P5N.LONGSHOW.IN_CHOICE", "AT_LongShow w wyborze B", has((R.choices.B or {}).pasywki, LS.PASSIVE), "tak", "nie")
    ctx:Check("S.P5N.LONGSHOW.DR_HOOK", "DebuffRoll.AddFor korzysta z Bis (bez postaci = 1)", type(DR.AddFor) == "function" and DR.AddFor(nil) == 1, "1", s(DR.AddFor and DR.AddFor(nil)))
    ctx:Check("S.P5N.LONGSHOW.NO_EXTEND", "bez przedluzania po StatusApplied (dawne 3 tury)", LS.LIGHT == nil and LS.Check == nil and LS.TURNS == nil, "brak", "jest")
    done()
end})

T.Add("state", {id = "ST.P5N.LONGSHOW", name = "Bis: tury kubka za nalozenie (czyste)", layer = "P5", run = function(ctx, done)
    for _, c in ipairs({{"BIS", true, 2}, {"NO_BIS", false, 1}, {"NIL", nil, 1}}) do
        local r = LS.Plan(c[2])
        ctx:Check("ST.P5N.LONGSHOW.PLAN_" .. c[1], ("Bis %s -> +%s"):format(s(c[2]), s(c[3])), r == c[3], s(c[3]), s(r))
    end
    -- jedno nalozenie wiecej: pierwsze 2 tury, kolejne +2 (I(3) + 2 = 5 -> II na 2)
    local a, b = DR.Cup(0, nil, LS.Plan(true), 5), DR.Cup(1, 3, LS.Plan(true), 5)
    ctx:Check("ST.P5N.LONGSHOW.CUP", "Bis: nowe I/2, I(3) -> II/2", a.level == 1 and a.turns == 2 and b.level == 2 and b.turns == 2, "1/2, 2/2",
        ("%s/%s, %s/%s"):format(s(a.level), s(a.turns), s(b.level), s(b.turns)))
    done()
end})

T.Add("static", {id = "S.P5N.LASTTRICK", name = "Ostatni trik (poz. 17): pasywka, status z lista ACE", layer = "P5", run = function(ctx, done)
    K.exists(ctx, "S.P5N.LASTTRICK.EXISTS", LT.PASSIVE)
    ctx:Check("S.P5N.LASTTRICK.PROG", "poz. 17: AT_LastTrick", K.passiveAt(17, LT.PASSIVE), "tak", table.concat((PD.levels[17] or {}).passivesAdded or {}, ","))
    checkField(ctx, "S.P5N.LASTTRICK.BOOST", LT.STATUS, "Boosts", {"SpellId('AT_Lacerating')", "SpellId('AT_Aimed')", "):Advantage(AttackRoll)"})
    done()
end})

T.Add("state", {id = "ST.P5N.LASTTRICK", name = "Ostatni trik: przyznanie i zuzycie (czyste)", layer = "P5", run = function(ctx, done)
    for _, c in ipairs({{"ZERO", true, 0, true}, {"ONE", true, 1, false}, {"NO_PASSIVE", false, 0, false}, {"UNREAD", true, nil, false}}) do
        local r = LT.Grant(c[2], c[3])
        ctx:Check("ST.P5N.LASTTRICK.GRANT_" .. c[1], ("pasywka %s, przed Tempo %s"):format(s(c[2]), s(c[3])), r == c[4], s(c[4]), s(r))
    end
    for _, c in ipairs({{"AT_Lacerating_Bleed", true}, {"AT_Detonator", true}, {"AT_Split", true}, {"AT_UmbralStep", false},
                        {"AT_Sleight", false}, {"AT_Split_Hop", false}, {"Projectile_MainHandAttack", false}}) do
        local r = LT.Consumes(TC.Classify(c[1]))
        ctx:Check("ST.P5N.LASTTRICK.CONSUMES." .. c[1], c[1] .. " zjada ulatwienie", r == c[2], s(c[2]), s(r))
    end
    done()
end})

T.Add("static", {id = "S.P5N.FINALE", name = "Wielki final (poz. 20): spell, status, prog 0, pola stanu", layer = "P5", run = function(ctx, done)
    ctx:Check("S.P5N.FINALE.PROG", "poz. 20: AT_GrandFinale z AddSpells", K.spellAt(20, "AT_GrandFinale"), "tak", table.concat((PD.levels[20] or {}).spells or {}, ","))
    checkField(ctx, "S.P5N.FINALE.COST", "AT_GrandFinale", "UseCosts", {"BonusActionPoint:1"})
    checkField(ctx, "S.P5N.FINALE.CD", "AT_GrandFinale", "Cooldown", {"OncePerCombat"})
    local reg = R.spells.AT_GrandFinale
    ctx:Check("S.P5N.FINALE.NEUTRAL", "rejestr: neutralny dla Showmana (D12)", reg ~= nil and reg.neutralny_show == true and not reg.grupa_showmana, "tak", s(reg and reg.neutralny_show))
    ctx:Check("S.P5N.FINALE.CLASSIFY", "licznik: kind neutral", TC.Classify(GF.SPELL).kind == "neutral", "neutral", TC.Classify(GF.SPELL).kind)
    for _, n in ipairs({GF.STATUS, "AT_QUICK_COST_0", "AT_QUICK_SHADOW_0"}) do K.exists(ctx, "S.P5N.FINALE.EXISTS." .. n, n) end
    ctx:Check("S.P5N.FINALE.STATUS0", "QuickTricks: prog 0 -> AT_QUICK_COST_0", QT.StatusFor(0) == "AT_QUICK_COST_0", "AT_QUICK_COST_0", QT.StatusFor(0))
    ctx:Check("S.P5N.FINALE.FIELD", "pola finale / finaleAt w stanie tury (Save/Load)", has(TC.FIELDS, "finale") and has(TC.FIELDS, "finaleAt"), "tak", "nie")
    done()
end})

-- Moc (D8), As w rekawie, Publicznosc: dane i decyzje (podstawowe Decide sa w Mechanics.lua)
T.Add("static", {id = "S.P5N.POWER", name = "Moc / As w rekawie / Publicznosc: dane zdarzen, statusow obrazen i zwrotu", layer = "P5", run = function(ctx, done)
    for ev in pairs(Power.EV) do K.exists(ctx, "S.P5N.POWER.EV." .. ev, ev) end
    for _, n in pairs(Power.DMG) do K.exists(ctx, "S.P5N.POWER.DMG." .. n, n) end
    checkField(ctx, "S.P5N.POWER.FULL", Power.DMG.full, "OnApplyFunctors", {"DealDamage(LevelMapValue(AT_Moc),Force"})
    checkField(ctx, "S.P5N.POWER.HALF", Power.DMG.half, "OnApplyFunctors", {"LevelMapValue(AT_MocHalf)"})
    ctx:Check("S.P5N.POWER.PASSIVE", "Moc: pasywka AT_Moc na poz. 1", Power.PASSIVE == "AT_Moc" and K.passiveAt(1, "AT_Moc"), "tak", "nie")
    K.exists(ctx, "S.P5N.ACE.REFUND", Ace.REFUND)
    K.exists(ctx, "S.P5N.ACE.EV", Ace.EV)
    checkField(ctx, "S.P5N.ACE.REFUND_FUNCTOR", Ace.REFUND, "OnApplyFunctors",
        {"RestoreResource(AT_Tricks," .. R.balance.TRICKS_ACE_REFUND .. ",0)"})
    K.exists(ctx, "S.P5N.AUDIENCE.REFUND", Audience.REFUND)
    checkField(ctx, "S.P5N.AUDIENCE.REFUND_FUNCTOR", Audience.REFUND, "OnApplyFunctors",
        {"RestoreResource(AT_Tricks," .. R.balance.TRICKS_AUDIENCE_REFUND .. ",0)"})
    ctx:Check("S.P5N.AUDIENCE.IN_CHOICE", "Publicznosc w wyborze B", has((R.choices.B or {}).pasywki, Audience.PASSIVE), "tak", "nie")
    ctx:Check("S.P5N.AUDIENCE.MINE", "Publicznosc: lista moich debuffow = rejestr (29)", (function() local n = 0 for _ in pairs(Audience.MINE) do n = n + 1 end return n end)() == 29, 29, "?")
    done()
end})

T.Add("state", {id = "ST.P5N.POWER", name = "Moc: pelna / polowa / brak (wszystkie warunki) i mocy w liscie (czyste)", layer = "P5", run = function(ctx, done)
    for _, c in ipairs({
        {"FULL", "full", true, true, "AT_MOC_DMG"}, {"HALF", "half", true, true, "AT_MOC_HALF_DMG"},
        {"NO_PASSIVE", "full", false, true, "nil"}, {"NO_MINE", "half", true, false, "nil"}, {"UNKNOWN_KIND", "quarter", true, true, "nil"},
    }) do
        local r = Power.Decide(c[2], c[3], c[4])
        ctx:Check("ST.P5N.POWER." .. c[1], ("%s, pasywka %s, moj debuff %s"):format(c[2], s(c[3]), s(c[4])), s(r) == c[5], c[5], s(r))
    end
    for _, c in ipairs({{"BOTH", true, true, true}, {"NO_PASSIVE", false, true, false}, {"NO_MINE", true, false, false}}) do
        local r = Ace.Decide(c[2], c[3])
        ctx:Check("ST.P5N.ACE." .. c[1], "As w rekawie: " .. c[1], r == c[4], s(c[4]), s(r))
    end
    -- Publicznosc: {passive, mine, enemy, lastKey, key, oczekiwane}
    for _, c in ipairs({
        {"OK", true, true, true, nil, "c#1", true}, {"UNKNOWN_ENEMY", true, true, nil, nil, "c#1", true}, {"NOT_ENEMY", true, true, false, nil, "c#1", false},
        {"SAME_ROUND", true, true, true, "c#1", "c#1", false}, {"NEXT_ROUND", true, true, true, "c#1", "c#2", true}, {"NO_PASSIVE", false, true, true, nil, "c#1", false},
        {"NO_MINE", true, false, true, nil, "c#1", false},
    }) do
        local r = Audience.Decide(c[2], c[3], c[4], c[5], c[6])
        ctx:Check("ST.P5N.AUDIENCE." .. c[1], "Publicznosc: " .. c[1], r == c[7], s(c[7]), s(r))
    end
    ctx:Check("ST.P5N.AUDIENCE.ROUNDKEY", "klucz rundy: brak walki = nil, runda nieznana = ?", Audience.RoundKey({}) == nil and Audience.RoundKey({combat = "c"}) == "c#?", "nil, c#?",
        s(Audience.RoundKey({})) .. ", " .. s(Audience.RoundKey({combat = "c"})))
    done()
end})

-- ================================================================ Pula +3 na poziomach 1/4/8/12/16, progresja 13-20, bieglosci
T.Add("static", {id = "S.P5N.POOL", name = "pula z poziomu 1/4/8/12/16, multiclass 3", layer = "P5", run = function(ctx, done)
    local sum, got = 0, {}
    for l = 1, 20 do
        local r = (PD.levels[l] or {}).resource or 0
        sum = sum + r
        if r > 0 then got[#got + 1] = ("%d:%d"):format(l, sum) end
    end
    local g = R.balance.TRICKS_PER_LEVEL   -- tools/balans.json (2026-12-06)
    local want = ("1:%d,4:%d,8:%d,12:%d,16:%d"):format(g, 2 * g, 3 * g, 4 * g, 5 * g)
    ctx:Check("S.P5N.POOL.LEVELS", "przyrosty puli (poziom:suma)", table.concat(got, ",") == want, want, table.concat(got, ","))
    ctx:Check("S.P5N.POOL.MULTICLASS", "multiclass poz. 1: pula = TRICKS_PER_LEVEL", ((PD.multiclass or {})[1] or {}).resource == g, g, s(((PD.multiclass or {})[1] or {}).resource))
    done()
end})

-- Oczekiwane wiersze poz. 13-20 (progresja v4). Poz. 13: tylko wybor B; 14 Znikajacy lucznik; 16 feat; 17 Ostatni trik + pula; 18 Wielki pokaz; 20 Wielki final.
local EXPECT = {
    [13] = {add = "", rem = "", spells = "", res = 0},
    [14] = {add = "AT_VanishingArcher", rem = "", spells = "", res = 0},
    [15] = {add = "", rem = "", spells = "", res = 0},
    [16] = {add = "", rem = "", spells = "", res = R.balance.TRICKS_PER_LEVEL},
    [17] = {add = "AT_LastTrick", rem = "", spells = "", res = 0},
    [18] = {add = "AT_GrandShow", rem = "", spells = "", res = 0},
    [19] = {add = "", rem = "", spells = "", res = 0},
    [20] = {add = "", rem = "", spells = "AT_GrandFinale", res = 0},
}

T.Add("static", {id = "S.P5N.PROG", name = "progresja 13-20 (v4), featy 4/8/12/16, awans do 20", layer = "P5", run = function(ctx, done)
    for l = 13, 20 do
        local row, e = PD.levels[l] or {}, EXPECT[l]
        local got = ("+[%s] -[%s] spelle [%s] pula %d"):format(K.sorted(row.passivesAdded), K.sorted(row.passivesRemoved), K.sorted(row.spells), row.resource or 0)
        local want = ("+[%s] -[%s] spelle [%s] pula %d"):format(e.add, e.rem, e.spells, e.res)
        ctx:Check("S.P5N.PROG." .. l, "poz. " .. l, got == want, want, got)
    end
    local feats = {}
    for l = 1, 20 do if (PD.levels[l] or {}).feat then feats[#feats + 1] = tostring(l) end end
    ctx:Check("S.P5N.PROG.FEATS", "featy (D6)", table.concat(feats, ",") == "4,8,12,16", "4,8,12,16", table.concat(feats, ","))
    -- awans 1 -> 20: oczekiwany zestaw (QoL_ProgressionSync.Expected na sztucznej postaci bez encji)
    local exp = Sync.Expected(nil, 20, false)
    local miss = {}
    for _, p in ipairs({"AT_VanishingArcher", "AT_LastTrick", "AT_GrandShow", "AT_Sentinel", "AT_Mastery_III", "AT_FabledHuntress", "AT_Ladder", "AT_ShadowArcher", "AT_QuickTricks"}) do
        if not exp.passives[p] then miss[#miss + 1] = p end
    end
    for _, p in ipairs({"AT_Mastery_I", "AT_Mastery_II"}) do
        if exp.passives[p] then miss[#miss + 1] = "nadmiar " .. p end
    end
    for _, sp in ipairs({"AT_GrandFinale", "AT_Detonator", "AT_Lacerating", "AT_Volley", "AT_UmbralStep", "AT_Split", "AT_Piercing_I"}) do
        if not exp.spells[sp] then miss[#miss + 1] = sp end
    end
    ctx:Check("S.P5N.PROG.LEVEL20", "awans do 20: komplet, bez rang zastapionych", #miss == 0, "komplet", #miss == 0 and "komplet" or table.concat(miss, ","))
    local poolAt20 = 5 * R.balance.TRICKS_PER_LEVEL
    ctx:Check("S.P5N.PROG.POOL20", "pula z poziomu na 20: piec przyrostow", exp.poolFromLevel == poolAt20, poolAt20, s(exp.poolFromLevel))
    done()
end})

T.Add("static", {id = "S.P5N.AUDIT", name = "audyt: bieglosci, pula z modow, krotki odpoczynek, Evasion", layer = "P5", run = function(ctx, done)
    local function boosts(l, multi) return ((multi and PD.multiclass or PD.levels)[l] or {}).boosts or "" end
    local miss = {}
    for _, b in ipairs({"ProficiencyBonus(SavingThrow,Dexterity)", "ProficiencyBonus(SavingThrow,Charisma)", "Proficiency(LightArmor)",
                        "Proficiency(Shortbows)", "Proficiency(Longbows)", "Proficiency(LightCrossbows)", "Proficiency(HandCrossbows)",
                        "Proficiency(HeavyCrossbows)", "Proficiency(Daggers)"}) do
        if not contains(boosts(1), b) then miss[#miss + 1] = b end
    end
    ctx:Check("S.P5N.AUDIT.PROF_L1", "poz. 1: bieglosci (luki, kusze, sztylety, rzuty Zr + Cha)", #miss == 0, "komplet", #miss == 0 and "komplet" or table.concat(miss, ","))
    local medium = false   -- A10 (decyzja autora 2026-12-02): tylko lekki pancerz, jak lotr
    for l = 1, 20 do if contains(boosts(l), "Proficiency(MediumArmor)") then medium = true end end
    ctx:Check("S.P5N.AUDIT.NO_MEDIUM", "bez sredniego pancerza na zadnym poziomie (A10)", not medium and not contains(boosts(1, true), "Proficiency(MediumArmor)"),
        "brak", medium and "jest" or "brak")
    local mc = boosts(1, true)
    local mcOk = contains(mc, "Proficiency(LightArmor)") and contains(mc, "Proficiency(Longbows)") and contains(mc, "Proficiency(LightCrossbows)")
        and not contains(mc, "ProficiencyBonus(SavingThrow")
    ctx:Check("S.P5N.AUDIT.PROF_MULTI", "multiclass: lekki pancerz, luki i kusze, bez rzutow obronnych", mcOk and true or false, "tak", mc)
    for i = 1, 5 do
        local threshold = R.balance["TRICKS_POOL_THRESHOLD_" .. i]
        checkField(ctx, "S.P5N.AUDIT.POOL_MODS." .. i, "AT_TricksPool", "Boosts",
            {">= " .. threshold .. ")):ActionResource(AT_Tricks," .. R.balance.TRICKS_POOL_GAIN .. ",0)"})
    end
    ctx:Check("S.P5N.AUDIT.POOL_MODS_L1", "AT_TricksPool na poz. 1", K.passiveAt(1, "AT_TricksPool"), "tak", "nie")
    checkField(ctx, "S.P5N.AUDIT.SHORT_REST", "AT_TricksShortRest", "StatsFunctorContext", {"OnShortRest"})
    checkField(ctx, "S.P5N.AUDIT.SHORT_REST_VALUE", "AT_TricksShortRest", "StatsFunctors",
        {"RestoreResource(AT_Tricks, " .. R.balance.TRICKS_SHORT_REST_PERCENT .. "%, 0)"})
    ctx:Check("S.P5N.AUDIT.SHORT_REST_L1", "AT_TricksShortRest na poz. 1", K.passiveAt(1, "AT_TricksShortRest"), "tak", "nie")
    checkField(ctx, "S.P5N.AUDIT.SHIELD_VALUE", "AT_ShieldOfTricks", "DescriptionParams", {
        "max(" .. R.balance.SHIELD_MIN_THP_PER_TRICK .. ",DexterityModifier+CharismaModifier)",
        "ClassLevel(AT_ArrowTrickster)*" .. R.balance.SHIELD_CAP_PER_LEVEL,
    })
    checkField(ctx, "S.P5N.AUDIT.CURTAIN_VALUE", "AT_Curtain_Active", "DescriptionParams",
        {"ClassLevel(AT_ArrowTrickster)*" .. R.balance.CURTAIN_ACTIVE_PER_LEVEL})
    done()
end})

-- ================================================================ P6 (2026-12-08): pamiec i log po walce
-- 05 §2 poz. 9 (poz. 8 Vanish.untilEndOf usunieto: W2 2026-12-11): Sentinel nadwyzka kosztu (brak Trickow = pobrane mniej + WARN).

T.Add("state", {id = "ST.P6.SENTINEL", name = "Straznik: nadwyzka kosztu bez Trickow (P6, 05 §2 poz. 9)", layer = "L2", run = function(ctx, done)
    -- {nazwa, amount (Tricki), extra (nadwyzka), paid (pobrane), short (zabraklo)}
    for _, c in ipairs({
        {"FULL", 10, 2, 2, 0}, {"EXACT", 2, 2, 2, 0}, {"SHORT", 1, 4, 1, 3},
        {"ZERO", 0, 4, 0, 4}, {"NO_EXTRA", 10, 0, 0, 0}, {"NEG_EXTRA", 5, -1, 0, 0},
    }) do
        local paid, short = SEN.PayExtra(c[2], c[3])
        ctx:Check("ST.P6.SENTINEL." .. c[1], ("Tricki %d, nadwyzka %d -> pobrane %d, brak %d"):format(c[2], c[3], c[4], c[5]),
            paid == c[4] and short == c[5], ("%d/%d"):format(c[4], c[5]), ("%s/%s"):format(s(paid), s(short)))
    end
    local paid, short = SEN.PayExtra(nil, 4)
    ctx:Check("ST.P6.SENTINEL.NO_READ", "brak odczytu zasobu: nic nie pobieramy i bez logu", paid == nil and short == nil,
        "nil/nil", s(paid) .. "/" .. s(short))
    ctx:Check("ST.P6.SENTINEL.PLAN", "Plan: 2. przechwycenie ma nadwyzke 2 (4 - koszt 2 z danych)", SEN.Plan(1).extra == 2, 2, s(SEN.Plan(1).extra))
    done()
end})

return true
