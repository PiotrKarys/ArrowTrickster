-- Dane balansu BV2 przeniesione ze starej klasy (Tests/Cases/BalansV2.lua): Lacerating bez zwrotu (zdarzenie Mocy
-- AT_MOC_EV), Splitting 1 Trick, Szybkie sztuczki od poz. 4, Piercing z broni + AT_SkillBonus, zwykly atak +1 Trick (AT_WeaponTrick), panel awansu
-- (przebudowa bez rang 2026-12-04: AddSpells na 1/2/5/8, Mistrzostwo trikow I/II/III na 5/7/11). Pominiete: Tempo w rangach, Echo, Rozped, +1 akcji, rangi
-- Detonatora i Straznika, Sentinel III (usuniete w v4). static: dane; state: funkcje czyste.
local PD = Ext.Require("Core/ProgressionData.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Volley = Ext.Require("Mechanics/Volley.lua")

local s, has, checkField = K.s, K.has, K.checkField

local LAC_VARIANTS = {"Bleed", "Poison", "Burn", "Bane"}   -- zad. 2 (2026-12-04): bez Spowolnienia i Odsloniecia

-- B4: Lacerating bez zwrotu Tricka (Moc zostaje jako zdarzenie AT_MOC_EV, logika w Power.lua); bez rang od 2026-12-04
T.Add("static", {id = "S.BAL.B4", name = "B4: Lacerating bez zwrotu Tricka (zdarzenie Mocy zostaje)", layer = "BV2", run = function(ctx, done)
    for _, base in ipairs({"AT_Lacerating"}) do
        for _, v in ipairs(LAC_VARIANTS) do
            local n = base .. "_" .. v
            checkField(ctx, "S.BAL.B4." .. n, n, "SpellSuccess", {"AT_MOC_EV"}, {"RestoreResource"})
        end
        checkField(ctx, "S.BAL.B4.COST." .. base, base, "UseCosts", {"ActionPoint:1", "AT_Tricks:" .. R.balance.COST_LACERATING})
    end
    done()
end})

T.Add("static", {id = "S.BAL.LACERATING", name = "Rozdanie: bron + premia, makro we wszystkich wariantach i tooltipie", layer = "BV2", run = function(ctx, done)
    local dmg = "DealDamage(" .. R.balance.DMG_LACERATING .. ")"
    for _, n in ipairs({"AT_Lacerating_Base", "AT_Lacerating_Bleed", "AT_Lacerating_Poison", "AT_Lacerating_Burn", "AT_Lacerating_Bane"}) do
        checkField(ctx, "S.BAL.LACERATING.DMG." .. n, n, "SpellSuccess", {dmg}, {"DexterityModifier"})
    end
    for _, n in ipairs({"AT_Lacerating_Base", "AT_Lacerating"}) do
        checkField(ctx, "S.BAL.LACERATING.TIP." .. n, n, "TooltipDamageList", {dmg})
    end
    done()
end})

-- B9: Splitting koszt startowy 1 Trick
T.Add("static", {id = "S.BAL.B9", name = "B9: Splitting koszt startowy = balans COST_SPLIT (cien: prog 1 bez doplaty)", layer = "BV2", run = function(ctx, done)
    checkField(ctx, "S.BAL.B9.COST", "AT_Split", "UseCosts", {"ActionPoint:1", "AT_Tricks:" .. R.balance.COST_SPLIT})
    checkField(ctx, "S.BAL.B9.DUAL", "AT_Split", "DualWieldingUseCosts", {"ActionPoint:1", "AT_Tricks:" .. R.balance.COST_SPLIT})
    local v = K.field("AT_QUICK_SHADOW_1", "Boosts")
    if v ~= nil then
        local n = 0
        for _ in tostring(v):gmatch("SpellId%('AT_Split'%)") do n = n + 1 end
        ctx:Check("S.BAL.B9.SHADOW_1", "AT_QUICK_SHADOW_1: Split raz, bez ModifyUseCosts(Add", n == 1 and not tostring(v):find("ModifyUseCosts(Add", 1, true),
            "1x, bez Add", ("%dx, Add %s"):format(n, s(tostring(v):find("ModifyUseCosts(Add", 1, true) ~= nil)))
    else
        ctx:Skip("S.BAL.B9.SHADOW_1", "AT_QUICK_SHADOW_1.Boosts", "pole nieczytelne")
    end
    done()
end})

-- B11/B16: Szybkie sztuczki na poz. 4 (nie 3); Przetasowanie od poz. 5 przez Mistrzostwo trikow I (przebudowa bez rang 2026-12-04)
T.Add("static", {id = "S.BAL.B11", name = "B11/B16: Szybkie sztuczki na poz. 4, Przetasowanie na 5 (Mistrzostwo trikow I)", layer = "BV2", run = function(ctx, done)
    ctx:Check("S.BAL.B11.NOT_3", "poz. 3: bez AT_QuickTricks", not K.passiveAt(3, "AT_QuickTricks"), "brak",
        table.concat((PD.levels[3] or {}).passivesAdded or {}, ","))
    ctx:Check("S.BAL.B11.AT_4", "poz. 4: AT_QuickTricks, bez Mistrzostwa", K.passiveAt(4, "AT_QuickTricks") and not K.passiveAt(4, "AT_Mastery_I"), "jest",
        table.concat((PD.levels[4] or {}).passivesAdded or {}, ","))
    ctx:Check("S.BAL.B11.SLEIGHT5", "poz. 5: AT_Mastery_I (Przetasowanie)", K.passiveAt(5, "AT_Mastery_I"), "jest",
        table.concat((PD.levels[5] or {}).passivesAdded or {}, ","))
    checkField(ctx, "S.BAL.B11.UNLOCK", "AT_Mastery_I", "Boosts", {"UnlockSpell(AT_Sleight)"})
    done()
end})

-- B12: Przebijajacy strzal: formula DMG_PIERCING z tools/balans.json (2026-12-06), tylko ranga I (poz. 8, AddSpells)
T.Add("static", {id = "S.BAL.B12", name = "B12: Przebijajacy strzal = balans DMG_PIERCING (sukces, porazka, tooltip)", layer = "BV2", run = function(ctx, done)
    local dmg = "DealDamage(" .. R.balance.DMG_PIERCING .. ")"
    for _, n in ipairs({"AT_Piercing_I"}) do
        checkField(ctx, "S.BAL.B12.DMG." .. n, n, "SpellSuccess", {dmg, "AT_PRONE"})
    end
    checkField(ctx, "S.BAL.B12.FAIL", "AT_Piercing_Base", "SpellFail", {dmg, "AT_MOC_EV"}, {"AT_PRONE"})
    checkField(ctx, "S.BAL.B12.TIP", "AT_Piercing_Base", "TooltipDamageList", {dmg})
    checkField(ctx, "S.BAL.B12.I_REQ", "AT_Piercing_I", "SpellSuccess", {"AT_PIERCE_REQ"})
    done()
end})

-- Salwa: pierwszy strzal bierze obrazenia broni, statusy kolejnych strzalow uzywaja stalej kosci.
T.Add("static", {id = "S.BAL.A6", name = "Salwa: pierwszy strzal z broni, kolejne z makra stalej kosci", layer = "BV2", run = function(ctx, done)
    local first = "DealDamage(" .. R.balance.DMG_VOLLEY_FIRST .. ")"
    local followup = "DealDamage(" .. R.balance.DMG_VOLLEY_FOLLOWUP .. ")"
    for _, n in ipairs({"AT_Volley_BloodMist", "AT_Volley_Rot", "AT_Volley_Embers"}) do
        -- pelny Atut (przebudowa bez rang 2026-12-04): AT_MOC_EV, bez AT_MOC_HALF_EV
        checkField(ctx, "S.BAL.A6.DMG." .. n, n, "SpellSuccess", {first, "ApplyStatus(AT_MOC_EV,100,0)"}, {"AT_" .. "MOC_HALF_EV", "AT_SkillBonus"})
        -- opis bez liczb obrazen (decyzja autora 2026-12-11): obrazenia pokazuje tylko naglowek (TooltipDamageList)
        ctx:Check("S.BAL.A6.DESC." .. n, n .. ": opis bez DescriptionParams z obrazeniami", K.empty((K.field(n, "DescriptionParams"))), "brak", s(K.field(n, "DescriptionParams")))
    end
    for _, n in ipairs({"AT_Volley_Base", "AT_Volley"}) do
        checkField(ctx, "S.BAL.A6.TIP." .. n, n, "TooltipDamageList", {first, followup}, {"AT_SkillBonus"})
    end
    checkField(ctx, "S.BAL.A6.STATUS", "AT_VOLLEY_SHOT_2", "OnApplyFunctors", {followup})
    checkField(ctx, "S.BAL.A6.STATUS_CRIT", "AT_VOLLEY_SHOT_CRIT", "OnApplyFunctors",
        {"DealDamage(" .. R.balance.DMG_VOLLEY_FOLLOWUP_CRIT .. ")"})
    done()
end})

T.Add("static", {id = "S.BAL.AIMED", name = "Gwozdz programu: bron bez drugiego DEX, tooltip zgodny", layer = "BV2", run = function(ctx, done)
    for rank, key in ipairs({"DMG_AIMED_I", "DMG_AIMED_II", "DMG_AIMED_III"}) do
        local n = ({"AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"})[rank]
        local dmg = "DealDamage(" .. R.balance[key] .. ")"
        checkField(ctx, "S.BAL.AIMED.DMG." .. n, n, "SpellSuccess", {dmg}, {"DexterityModifier"})
        ctx:Check("S.BAL.AIMED.DESC." .. n, n .. ": opis bez DescriptionParams z obrazeniami (2026-12-11)", K.empty((K.field(n, "DescriptionParams"))), "brak", s(K.field(n, "DescriptionParams")))
        checkField(ctx, "S.BAL.AIMED.TIP." .. n, n, "TooltipDamageList", {dmg}, {"DexterityModifier"})
    end
    done()
end})

T.Add("static", {id = "S.BAL.DETONATOR_DAGGER", name = "Detonator: dodatkowe obrazenia zalozonym sztyletem", layer = "BV2", run = function(ctx, done)
    local dagger = "DealDamage(" .. R.balance.DMG_DETONATOR_DAGGER .. ")"
    checkField(ctx, "S.BAL.DETONATOR_DAGGER.HIT", "AT_Detonator_Strike", "SpellProperties", {dagger, "ApplyStatus(AT_DETO_HIT,100,0)"})
    checkField(ctx, "S.BAL.DETONATOR_DAGGER.TooltipDamageList", "AT_Detonator", "TooltipDamageList", {"DealDamage(2d10,Force)", dagger})
    ctx:Check("S.BAL.DETONATOR_DAGGER.DescriptionParams", "AT_Detonator: opis bez DescriptionParams z obrazeniami (2026-12-11)", K.empty((K.field("AT_Detonator", "DescriptionParams"))), "brak", s(K.field("AT_Detonator", "DescriptionParams")))
    done()
end})

-- B17: zwykly atak +1 Trick: hak AT_WeaponTrick (ukryty) na poz. 1
T.Add("static", {id = "S.BAL.B17", name = "B17: zwykly atak +1 Trick: AT_WeaponTrick na 1 (ukryty), hak OnAttack bez zwrotu w danych", layer = "BV2", run = function(ctx, done)
    ctx:Check("S.BAL.B17.L1", "poz. 1: " .. Tempo.BASIC_PASSIVE, K.passiveAt(1, Tempo.BASIC_PASSIVE), "jest", "brak")
    checkField(ctx, "S.BAL.B17.UI", Tempo.BASIC_PASSIVE, "Properties", {"IsHidden"}, {"Highlighted"})
    checkField(ctx, "S.BAL.B17.HOOK", Tempo.BASIC_PASSIVE, "StatsFunctors", {"ApplyStatus(SELF,AT_TEMPO_ATTACKED,100,-1)",
        "IF(not (IsMiss() or IsCriticalMiss())):ApplyStatus(SELF,AT_BASIC_HIT,100,0)"}, {"RestoreResource"})
    checkField(ctx, "S.BAL.B17.MARK", Tempo.BASIC_HIT, "StatusPropertyFlags", {"DisableCombatlog"})
    done()
end})

T.Add("state", {id = "ST.BAL.B17", name = "B17: zwrot za zwykly atak w walce, raz na runde (czyste)", layer = "BV2", run = function(ctx, done)
    for _, c in ipairs({{"FIRST", true, nil, "C#1", true}, {"SAME_ROUND", true, "C#1", "C#1", false}, {"NEXT_ROUND", true, "C#1", "C#2", true},
                        {"OUT_OF_COMBAT", false, nil, nil, false}, {"NO_KEY", true, nil, nil, false}}) do
        local r = Tempo.BasicRefund(c[2], c[3], c[4])
        ctx:Check("ST.BAL.B17." .. c[1], ("walka %s, ostatni %s, teraz %s"):format(s(c[2]), s(c[3]), s(c[4])), r == c[5], s(c[5]), s(r))
    end
    ctx:Check("ST.BAL.B17.CLAMP", "nie ponad maksimum puli", Tempo.Clamp(4, Tempo.BASIC_GAIN, 4) == 4 and Tempo.Clamp(3, Tempo.BASIC_GAIN, 4) == 4, "4/4", "")
    done()
end})

-- B18: Salwa bez ulatwienia (k20 na strzale, od 10: zad. 3, 2026-12-04), Lacerating z ulatwieniem
T.Add("state", {id = "ST.BAL.B18", name = "B18: Salwa: k20 bez ulatwienia (czyste)", layer = "BV2", run = function(ctx, done)
    ctx:Check("ST.BAL.B18.VOLLEY_DC", "Salwa: prog DC = balans K20_VOLLEY_DC (Volley.DC)", Volley.DC == R.balance.K20_VOLLEY_DC, s(R.balance.K20_VOLLEY_DC), s(Volley.DC))
    ctx:Check("ST.BAL.B18.NO_PACKS", "Salwa bez pakietow DebuffRoll (AT_VREQ_* w Volley.lua)", DR.PACKS.AT_DREQ_BLOODMIST == nil
        and DR.PACKS.AT_DREQ_ROT == nil and DR.NO_ADVANTAGE == nil, "brak", "jest")
    -- rng: 5, potem 18; bez ulatwienia porazka (5), z ulatwieniem sukces (18)
    local function seq() local q = {5, 18} return function() return table.remove(q, 1) end end
    local fams = {BLEEDING = {id = "BLEEDING", poziomy = {"AT_BLEEDING_I", "AT_BLEEDING_II"}}}
    local d1 = DR.Decide(fams, {"BLEEDING"}, {}, {rng = seq(), advantage = false})
    ctx:Check("ST.BAL.B18.NO_ADV", "bez ulatwienia: 1 kosc, 5 < 7 = porazka", d1.roll.b == nil and d1.roll.ok == false, "b nil, porazka", ("b %s, %s"):format(s(d1.roll.b), s(d1.roll.ok)))
    local d2 = DR.Decide(fams, {"BLEEDING"}, {}, {rng = seq()})
    ctx:Check("ST.BAL.B18.ADV", "domyslnie z ulatwieniem: 5/18 -> sukces", d2.roll.b == 18 and d2.roll.ok == true, "18, sukces", ("%s, %s"):format(s(d2.roll.b), s(d2.roll.ok)))
    done()
end})

-- Panel awansu (przebudowa bez rang, autor 2026-12-04, docs/PRZEBUDOWA_BEZ_RANG.md zad. 1): skille przez AddSpells (jedna lista na
-- poziom: 1 oba wezly, 2, 4, 8, 10, 20; Rozszczepiony na 4 od 2026-12-04), bez nosnikow rang, pasywek AT_Info_* i Tagow AT_SKILL_*. Rangi tylko Gwozdzia i Przetasowania przez
-- widoczne Mistrzostwo trikow I/II/III (5/7/11; II zdejmuje I, III zdejmuje II).
local ADDSPELLS = {[1] = {"AT_Lacerating"}, [2] = {"AT_Volley", "AT_UmbralStep"}, [4] = {"AT_Split"}, [8] = {"AT_Piercing_I"}, [9] = {"AT_Teleporting"},
    [10] = {"AT_Detonator"}, [20] = {"AT_GrandFinale"}}
local MASTERY = {
    {name = "AT_Mastery_I", add = 5, rem = 7, unlock = {"UnlockSpell(AT_Aimed)", "UnlockSpell(AT_Sleight)"}},
    {name = "AT_Mastery_II", add = 7, rem = 11, unlock = {"UnlockSpell(AT_Aimed_II)", "UnlockSpell(AT_Sleight_II)"}},
    {name = "AT_Mastery_III", add = 11, rem = nil, unlock = {"UnlockSpell(AT_Aimed_III)", "UnlockSpell(AT_Sleight_III)"}},
}
T.Add("static", {id = "S.BAL.PANEL", name = "panel awansu: AddSpells na 1/2/5/8, Mistrzostwo trikow I/II/III na 5/7/11 (2026-12-04)", layer = "BV2", run = function(ctx, done)
    local function where(name)
        local add, rem = nil, nil
        for l = 1, 20 do
            local row = PD.levels[l] or {}
            if add == nil and has(row.passivesAdded or {}, name) then add = l end
            if rem == nil and has(row.passivesRemoved or {}, name) then rem = l end
        end
        return add, rem
    end
    -- AddSpells: dokladnie te spelle na tych poziomach, nigdzie indziej
    for l = 1, 20 do
        local got = table.concat((PD.levels[l] or {}).spells or {}, ",")
        local want = table.concat(ADDSPELLS[l] or {}, ",")
        ctx:Check("S.BAL.PANEL.ADDSPELLS." .. l, "poz. " .. l .. ": AddSpells", got == want, want == "" and "-" or want, got == "" and "-" or got)
    end
    local multi = (PD.multiclass or {})[1] or {}
    local mgot = table.concat(multi.spells or {}, ",")
    ctx:Check("S.BAL.PANEL.MULTI.ADDSPELLS", "multiclass poz. 1: AddSpells Rozdania", mgot == "AT_Lacerating", "AT_Lacerating", mgot)
    for l = 1, 20 do
        local row = PD.levels[l] or {}
        local b = (row.boosts or "") .. (l == 1 and (multi.boosts or "") or "")
        ctx:Check("S.BAL.PANEL.NOTAG." .. l, "poz. " .. l .. ": bez Tag(AT_SKILL_*)", not K.contains(b, "Tag(AT_SKILL_"), "brak", s(b))
    end
    -- Mistrzostwo trikow: widoczne, UnlockSpell rang, poziomy dodania i zdjecia
    for _, m in ipairs(MASTERY) do
        checkField(ctx, "S.BAL.PANEL.VISIBLE." .. m.name, m.name, "Properties", {"Highlighted"}, {"IsHidden"})
        checkField(ctx, "S.BAL.PANEL.UNLOCK." .. m.name, m.name, "Boosts", m.unlock)
        local a, r = where(m.name)
        ctx:Check("S.BAL.PANEL.WHEN." .. m.name, m.name .. (": +%s -%s"):format(s(m.add), s(m.rem)), a == m.add and r == m.rem,
            ("+%s -%s"):format(s(m.add), s(m.rem)), ("+%s -%s"):format(s(a), s(r)))
    end
    -- poz. 6 bez wpisu rang
    local r6 = PD.levels[6] or {}
    -- decyzja autora 2026-12-11: poz. 6 = tylko vanillowa FastHands (druga akcja dodatkowa), bez rang i spelli
    ctx:Check("S.BAL.PANEL.L6", "poz. 6: tylko FastHands (vanilla), bez zdjec i spelli", table.concat(r6.passivesAdded or {}, ",") == "FastHands" and #(r6.passivesRemoved or {}) == 0 and #(r6.spells or {}) == 0,
        "FastHands//", table.concat(r6.passivesAdded or {}, ",") .. "/" .. table.concat(r6.passivesRemoved or {}, ","))
    -- usuniete nosniki i spelle rang (nazwy skladane: check_mod nie zna ich w Stats)
    for _, n in ipairs({"Lacerating_I", "Unlock_L2", "Sleight_I", "Unlock_L5", "PiercingRank_I", "Ranks_II", "Ranks_III", "Info_Sleight",
                        "Info_Aimed", "Info_Split", "Info_Piercing", "Lacerating_II", "Lacerating_III", "Volley_II", "Volley_III",
                        "UmbralStep_II", "UmbralStep_III", "Piercing_II", "Volley_III_EmbersBane"}) do
        local full = "AT_" .. n
        ctx:Check("S.BAL.PANEL.GONE." .. n, "brak " .. full, Ext.Stats.Get(full) == nil, "brak", Ext.Stats.Get(full) and "jest" or "brak")
    end
    done()
end})

-- Kontenery bez ataku (autor 2026-12-03): klik przed wyborem wariantu nie strzela samym kontenerem.
T.Add("static", {id = "S.BAL.CONTAINER", name = "kontenery Rozdania i Salwy bez ataku (cel niemozliwy, bez funktorow)", layer = "BV2", run = function(ctx, done)
    for _, n in ipairs({"AT_Lacerating", "AT_Volley"}) do
        checkField(ctx, "S.BAL.CONTAINER.TARGET." .. n, n, "TargetConditions", {"Self() and not Self()"})
        local props = K.field(n, "SpellProperties")
        ctx:Check("S.BAL.CONTAINER.NOATTACK." .. n, n .. ": bez ExecuteWeaponFunctors", not K.contains(props, "ExecuteWeaponFunctors"), "brak", s(props))
        checkField(ctx, "S.BAL.CONTAINER.LINKED." .. n, n, "SpellFlags", {"IsLinkedSpellContainer"})
    end
    done()
end})

-- Bis = Dlugi pokaz + Uklon (autor 2026-12-03): jedna pasywka wyboru B daje lekkie debuffy 3 tury i akcje Uklon.
T.Add("static", {id = "S.BAL.BIS", name = "Bis: pasywka z Uklonem, wybor B bez osobnego Uklonu", layer = "BV2", run = function(ctx, done)
    checkField(ctx, "S.BAL.BIS.UNLOCK", "AT_LongShow", "Boosts", {"UnlockSpell(AT_TakeABow)"})
    checkField(ctx, "S.BAL.BIS.VISIBLE", "AT_LongShow", "Properties", {"Highlighted"}, {"IsHidden"})
    local old = "AT_" .. "Bow"   -- usunieta pasywka (nazwa skladana: check_mod nie zna jej w Stats)
    ctx:Check("S.BAL.BIS.NO_BOW", "brak pasywki " .. old, Ext.Stats.Get(old) == nil, "brak", Ext.Stats.Get(old) and "jest" or "brak")
    local b = table.concat((R.choices.B or {}).pasywki or {}, ",")
    ctx:Check("S.BAL.BIS.CHOICE_B", "wybor B: 2 pasywki (Oklaski, Bis)", b == "AT_Audience,AT_LongShow", "AT_Audience,AT_LongShow", b)
    local pl = table.concat((R.choices.B or {}).poziomy or {}, ",")
    ctx:Check("S.BAL.BIS.CHOICE_B_LEVELS", "wybor B: poziomy 3 i 9 (bez 13)", pl == "3,9", "3,9", pl)
    local oldCurtain = "AT_" .. "Curtain"   -- usunieta pasywka (decyzja 2026-12-11; nazwa skladana jak wyzej)
    -- Od 2026-12-11 wieczorem: pusty, ukryty wpis zgodnosci ze starymi save'ami (save z ta pasywka wysypywal gre); bez Boosts.
    local oc = Ext.Stats.Get(oldCurtain)
    -- w grze Properties to tablica flag (np. {"IsHidden"}), offline tekst: splaszczamy oba
    local function flat(v)
        if type(v) ~= "table" and type(v) ~= "userdata" then return tostring(v or "") end
        -- tablica flag ({"IsHidden"}) albo zbior ({IsHidden = true}): bierzemy wartosci z kluczy liczbowych i nazwy z pozostalych
        local t, ok = {}, pcall(function()
            for k, x in pairs(v) do t[#t + 1] = type(k) == "number" and tostring(x) or tostring(k) end
        end)
        return ok and table.concat(t, ";") or tostring(v)
    end
    local stub = oc == nil or ((oc.Boosts == nil or flat(oc.Boosts) == "") and flat(oc.Properties):find("IsHidden") ~= nil)
    ctx:Check("S.BAL.BIS.NO_CURTAIN_PASSIVE", "stara pasywka " .. oldCurtain .. " tylko jako pusty ukryty wpis", stub, "pusty/ukryty", oc and ("Boosts=" .. flat(oc.Boosts) .. " Properties=" .. flat(oc.Properties)) or "brak")
    done()
end})

-- Twarda kara do trafienia skilli (decyzja autora 2026-12-11): pasywka AT_Moc (od poz. 1), IF(SpellId(...)) per rzut, wartosc z balansu
T.Add("static", {id = "S.BAL.SKILL_PENALTY", name = "Kara SKILL_ATTACK_PENALTY: wszystkie skille z rzutem na trafienie w AT_Moc", layer = "BV2", run = function(ctx, done)
    local I = "S.BAL.SKILL_PENALTY."
    local val = R.balance.SKILL_ATTACK_PENALTY
    ctx:Check(I .. "VALUE", "SKILL_ATTACK_PENALTY w balansie (liczba <= 0)", type(val) == "number" and val <= 0, "liczba <= 0", s(val))
    ctx:Check(I .. "LEVEL1", "AT_Moc od poz. 1", K.passiveAt(1, "AT_Moc"), "jest", table.concat((PD.levels[1] or {}).passivesAdded or {}, ","))
    local boosts = s(K.field("AT_Moc", "Boosts"))
    ctx:Check(I .. "BONUS", "AT_Moc: RollBonus(RangedWeaponAttack," .. s(val) .. ")", boosts:find("RollBonus(RangedWeaponAttack," .. s(val) .. ")", 1, true) ~= nil, "jest", boosts)
    local inList = {}
    for _, n in ipairs((R.lists or {}).ACE_ALL or {}) do inList[n] = true end
    for name, sp in pairs(R.spells) do
        if sp.ma_rzut_na_trafienie then
            ctx:Check(I .. "LIST." .. name, name .. " na liscie kary (ACE_ALL)", inList[name] == true, "jest", inList[name] and "jest" or "brak")
            ctx:Check(I .. "BOOST." .. name, name .. " w warunku Boostu AT_Moc", boosts:find("SpellId('" .. name .. "')", 1, true) ~= nil, "jest", "brak")
        end
    end
    done()
end})

return true
