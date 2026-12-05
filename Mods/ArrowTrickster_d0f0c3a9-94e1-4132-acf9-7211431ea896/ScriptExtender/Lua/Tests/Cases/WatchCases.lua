-- state: wyrocznia kosztu !at_watch (Tests/Watch.lua) wzgledem warstw kosztu z danych (tools/stats_src/Status_BOOST.txt:
-- AT_QUICK_COST_N, AT_QUICK_SHADOW_N, AT_QUICK_BOW_N, AT_BOW_FREE, AT_IN_SHADOW, AT_STEP_USED_N, AT_STEP_SHADOW_N) i rejestru
-- (listy QUICK, QUICK_T1, QUICK_T2, TRICKS; koszt Straznika z Mechanics/Sentinel.lua). Bez gry.
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local W = Ext.Require("Tests/Watch.lua")

local s = K.s

local function exp(spell, f)
    local e = W.Expected(spell, W.CostOf(spell), f)
    return ("%d/%d/%d"):format(e.tricks, e.ap, e.bap), e.layer
end

-- {id, spell, flagi z chwili UsingSpell, oczekiwane "Tricki/akcja/bonus"}
local CASES = {
    {"BASE.LACERATING", "AT_Lacerating_Bleed", {}, "1/1/0"},
    {"BASE.VOLLEY", "AT_Volley_BloodMist", {}, "2/1/0"},
    {"BASE.DETONATOR", "AT_Detonator", {}, "3/0/0"},
    {"BASE.STEP", "AT_UmbralStep", {}, "0/0/1"},
    {"BOW.LACERATING", "AT_Lacerating_Bleed", {bow = true}, "0/0/0"},
    {"BOW.VOLLEY", "AT_Volley_BloodMist", {bow = true}, "0/0/0"},
    {"BOW.DETONATOR_A4", "AT_Detonator", {bow = true}, "3/0/0"},
    {"BOW.STEP_NEUTRAL", "AT_UmbralStep", {bow = true}, "0/0/1"},
    {"BOW.SHADOW", "AT_Volley_BloodMist", {bow = true, shadow = true}, "0/0/0"},
    {"SHADOW.T2", "AT_Volley_BloodMist", {shadow = true}, "1/1/0"},
    {"SHADOW.AIMED", "AT_Aimed", {shadow = true}, "1/1/0"},
    {"SHADOW.T1_NO_DISCOUNT", "AT_Lacerating_Bleed", {shadow = true}, "1/1/0"},
    {"SHADOW.DETONATOR", "AT_Detonator", {shadow = true}, "3/0/0"},
    {"QUICK.1", "AT_Lacerating_Bleed", {quick = true, quickCost = 1}, "2/0/0"},
    {"QUICK.2", "AT_Lacerating_Bleed", {quick = true, quickCost = 2}, "3/0/0"},
    {"QUICK.4_VOLLEY", "AT_Volley_BloodMist", {quick = true, quickCost = 4}, "6/0/0"},
    {"QUICK.8_SPLIT", "AT_Split", {quick = true, quickCost = 8}, "9/0/0"},
    {"QUICK.FINALE_0", "AT_Volley_BloodMist", {quick = true, quickCost = 0}, "2/0/0"},
    {"QUICK.SHADOW_1", "AT_Lacerating_Bleed", {quick = true, quickCost = 1, shadow = true}, "1/0/0"},
    {"QUICK.SHADOW_4", "AT_Volley_BloodMist", {quick = true, quickCost = 4, shadow = true}, "5/0/0"},
    {"QUICK.SHADOW_0_T2", "AT_Aimed", {quick = true, quickCost = 0, shadow = true}, "1/0/0"},
    {"QUICK.SHADOW_0_T1", "AT_Lacerating_Bleed", {quick = true, quickCost = 0, shadow = true}, "1/0/0"},
    {"QUICK.BOW", "AT_Volley_BloodMist", {quick = true, quickCost = 4, bow = true}, "0/0/0"},   -- Uklon wygrywa (autor 2026-12-05)
    {"QUICK.BOW_FINALE_0", "AT_Volley_BloodMist", {quick = true, quickCost = 0, bow = true}, "0/0/0"},
    {"QUICK.BOW_SHADOW", "AT_Lacerating_Bleed", {quick = true, quickCost = 2, bow = true, shadow = true}, "0/0/0"},
    {"QUICK.BOW_DETONATOR_A4", "AT_Detonator", {quick = true, quickCost = 2, bow = true}, "3/0/0"},
    {"QUICK.DETONATOR_NO_BOW", "AT_Detonator", {quick = true, quickCost = 2}, "3/0/0"},
    -- Migniecie (zad. 4, wariant b): 2. i kazde nastepne uzycie w turze za 2 Tricki bez akcji dodatkowej, w cieniu 1; Uklon bez wplywu
    {"STEP.2ND", "AT_UmbralStep", {steps = 1}, "2/0/0"},
    {"STEP.2ND_SHADOW", "AT_UmbralStep", {steps = 1, shadow = true}, "1/0/0"},
    {"STEP.2ND_BOW", "AT_UmbralStep", {steps = 1, bow = true}, "2/0/0"},
    {"STEP.2ND_QUICK", "AT_UmbralStep", {steps = 1, quick = true, quickCost = 4}, "2/0/0"},
    {"STEP.1ST_SHADOW", "AT_UmbralStep", {shadow = true}, "0/0/1"},
    {"SENTINEL.1", "AT_Interrupt_Sentinel", {sentinelUses = 0}, "2/0/0"},
    {"SENTINEL.2", "AT_Interrupt_Sentinel", {sentinelUses = 1}, "4/0/0"},
}

T.Add("state", {id = "ST.WATCH", name = "!at_watch: oczekiwany koszt wg warstw z danych", layer = "L1", run = function(ctx, done)
    for _, c in ipairs(CASES) do
        local got, layer = exp(c[2], c[3])
        ctx:Check("ST.WATCH." .. c[1], c[2] .. " (" .. tostring(layer) .. ")", got == c[4], c[4], got)
    end
    local cd = {AT_Aimed = "OncePerTurn", AT_Detonator = "OncePerCombat",
        AT_Interrupt_Vanish = "OncePerCombat", AT_Lacerating_Bleed = "brak"}
    for spell, want in pairs(cd) do
        local got = W.CooldownOf(spell) or "brak"
        ctx:Check("ST.WATCH.COOLDOWN." .. spell, spell .. ": blokada z rejestru", got == want, want, s(got))
    end
    local p1, p2 = W.ParseCost("BonusActionPoint:1"), W.ParseCost("ReactionActionPoint:1;AT_Tricks:1")
    ctx:Check("ST.WATCH.PARSE", "ActionPoint nie trafia w srodek BonusActionPoint / ReactionActionPoint",
        p1.ap == 0 and p1.bap == 1 and p2.ap == 0 and p2.tricks == 1, "0/1, 0/1", ("%d/%d, %d/%d"):format(p1.ap, p1.bap, p2.ap, p2.tricks))
    local known = W.CostOf("AT_Lacerating_Bleed")
    ctx:Check("ST.WATCH.VARIANT", "wariant bierze koszt kontenera z rejestru", known.known and known.tricks == 1, "znany, 1", s(known.known) .. ", " .. s(known.tricks))
    done()
end})

-- W6 (test 2026-12-04, watch #136/#140): zwrot Asa w tym samym rzucie nie jest bledem kosztu
T.Add("state", {id = "ST.WATCH.REFUND", name = "!at_watch: zwroty z tego samego rzutu", layer = "L1", run = function(ctx, done)
    local c = "caster-1"
    local st = {{target = c, status = "AT_ACE_REFUND"}, {target = "other", status = "AT_ACE_REFUND"},
        {target = c, status = "AT_DETO_REFUND"}, {target = c, status = "BURNING"}}
    local n = W.SameCastRefund(st, c)
    ctx:Check("ST.WATCH.REFUND.SUM", "As 1 + Detonator 3, tylko na strzelcu", n == 4, 4, n)
    ctx:Check("ST.WATCH.REFUND.EMPTY", "brak statusow = 0", W.SameCastRefund(nil, c) == 0, 0, W.SameCastRefund(nil, c))
    done()
end})

return true
