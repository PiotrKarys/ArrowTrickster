-- Dane balansu BV2 przeniesione ze starej klasy (Tests/Cases/BalansV2.lua) i dopasowane do v4: Lacerating bez zwrotu (zdarzenie Mocy
-- AT_MOC_EV), Splitting 1 Trick, Szybkie sztuczki od poz. 4, Piercing 1k6 + Zr, zwykly atak +1 Trick (AT_WeaponTrick), panel awansu
-- (AT_Unlock_L2 / AT_Unlock_L5, Mistrzostwo II/III, ukryte AT_Ranks_II/III). Pominiete: Tempo w rangach, Echo, Rozped, +1 akcji, rangi
-- Detonatora i Straznika, Sentinel III (usuniete w v4). static: dane; state: funkcje czyste.
local PD = Ext.Require("Core/ProgressionData.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local s, has, checkField = K.s, K.has, K.checkField

local LAC_VARIANTS = {"Bleed", "Poison", "Burn", "Bane", "Slow", "Expose"}

-- B4: Lacerating I-III bez zwrotu Tricka (Moc zostaje jako zdarzenie AT_MOC_EV, logika w Power.lua)
T.Add("static", {id = "S.BAL.B4", name = "B4: Lacerating I-III bez zwrotu Tricka (zdarzenie Mocy zostaje)", layer = "BV2", run = function(ctx, done)
    for _, base in ipairs({"AT_Lacerating", "AT_Lacerating_II", "AT_Lacerating_III"}) do
        for _, v in ipairs(LAC_VARIANTS) do
            local n = base .. "_" .. v
            checkField(ctx, "S.BAL.B4." .. n, n, "SpellSuccess", {"AT_MOC_EV"}, {"RestoreResource"})
        end
        checkField(ctx, "S.BAL.B4.COST." .. base, base, "UseCosts", {"ActionPoint:1", "AT_Tricks:1"})
    end
    done()
end})

-- B9: Splitting koszt startowy 1 Trick
T.Add("static", {id = "S.BAL.B9", name = "B9: Splitting koszt startowy 1 Trick (cien: prog 1 bez doplaty)", layer = "BV2", run = function(ctx, done)
    checkField(ctx, "S.BAL.B9.COST", "AT_Split", "UseCosts", {"ActionPoint:1", "AT_Tricks:1"})
    checkField(ctx, "S.BAL.B9.DUAL", "AT_Split", "DualWieldingUseCosts", {"ActionPoint:1", "AT_Tricks:1"})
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

-- B11/B16: Szybkie sztuczki i Szybka reka na poz. 4 (nie 3)
T.Add("static", {id = "S.BAL.B11", name = "B11/B16: Szybkie sztuczki i Szybka reka na poz. 4 (nie 3), Szybka reka I zdejmowana na 6", layer = "BV2", run = function(ctx, done)
    ctx:Check("S.BAL.B11.NOT_3", "poz. 3: bez AT_QuickTricks i AT_Sleight_I", not K.passiveAt(3, "AT_QuickTricks") and not K.passiveAt(3, "AT_Sleight_I"), "brak",
        table.concat((PD.levels[3] or {}).passivesAdded or {}, ","))
    ctx:Check("S.BAL.B11.AT_4", "poz. 4: AT_QuickTricks i AT_Sleight_I", K.passiveAt(4, "AT_QuickTricks") and K.passiveAt(4, "AT_Sleight_I"), "jest",
        table.concat((PD.levels[4] or {}).passivesAdded or {}, ","))
    ctx:Check("S.BAL.B11.RANK6", "poz. 6 zdejmuje AT_Sleight_I (ranga II przez AT_Ranks_II)", has((PD.levels[6] or {}).passivesRemoved, "AT_Sleight_I"), "jest",
        table.concat((PD.levels[6] or {}).passivesRemoved or {}, ","))
    done()
end})

-- B12: Przebijajacy strzal: 1k6 + Zr + bonus poziomu (v4), rangi I (poz. 8) i II (poz. 11)
T.Add("static", {id = "S.BAL.B12", name = "B12: Przebijajacy strzal 1k6 + Zr + AT_SkillBonus (sukces, porazka, tooltip)", layer = "BV2", run = function(ctx, done)
    local dmg = "DealDamage(1d6+DexterityModifier+LevelMapValue(AT_SkillBonus),Piercing)"
    for _, n in ipairs({"AT_Piercing_I", "AT_Piercing_II"}) do
        checkField(ctx, "S.BAL.B12.DMG." .. n, n, "SpellSuccess", {dmg, "AT_PRONE"})
    end
    checkField(ctx, "S.BAL.B12.FAIL", "AT_Piercing_Base", "SpellFail", {dmg, "AT_MOC_EV"}, {"AT_PRONE"})
    checkField(ctx, "S.BAL.B12.TIP", "AT_Piercing_Base", "TooltipDamageList", {dmg})
    checkField(ctx, "S.BAL.B12.II_PINNED", "AT_Piercing_II", "SpellSuccess", {"AT_PIERCE_PINNED"})
    checkField(ctx, "S.BAL.B12.I_NO_PINNED", "AT_Piercing_I", "SpellSuccess", {"AT_PIERCE_REQ"}, {"AT_PIERCE_PINNED"})
    done()
end})

-- A6 (decyzja autora 2026-12-02): Salwa 1k6 + AT_SkillBonus bez Zr (wszystkie rangi i warianty, tooltip)
T.Add("static", {id = "S.BAL.A6", name = "A6: Salwa 1k6 + AT_SkillBonus, bez Zrecznosci (sukces, tooltip)", layer = "BV2", run = function(ctx, done)
    local dmg = "DealDamage(1d6+LevelMapValue(AT_SkillBonus),Piercing)"
    for _, n in ipairs({"AT_Volley_BloodMist", "AT_Volley_Rot", "AT_Volley_II_BloodMist", "AT_Volley_II_Rot", "AT_Volley_III_BloodMist",
                        "AT_Volley_III_Rot", "AT_Volley_III_EmbersBane"}) do
        checkField(ctx, "S.BAL.A6.DMG." .. n, n, "SpellSuccess", {dmg}, {"DexterityModifier"})
    end
    for _, n in ipairs({"AT_Volley_Base", "AT_Volley"}) do
        checkField(ctx, "S.BAL.A6.TIP." .. n, n, "TooltipDamageList", {"DealDamage(1d6+LevelMapValue(AT_SkillBonus), Piercing)"}, {"DexterityModifier"})
    end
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

-- B18: Salwa bez ulatwienia (jeden k20), Lacerating z ulatwieniem
T.Add("state", {id = "ST.BAL.B18", name = "B18: Salwa: jeden k20 bez ulatwienia (czyste)", layer = "BV2", run = function(ctx, done)
    for _, r in ipairs({"AT_DREQ_BLOODMIST", "AT_DREQ_ROT", "AT_DREQ_EMBERBANE"}) do
        ctx:Check("ST.BAL.B18.SET." .. r, r .. " bez ulatwienia", DR.NO_ADVANTAGE[r] == true, "true", s(DR.NO_ADVANTAGE[r]))
    end
    ctx:Check("ST.BAL.B18.LACERATING", "Lacerating z ulatwieniem", DR.NO_ADVANTAGE.AT_DREQ_BLEED == nil, "nil", s(DR.NO_ADVANTAGE.AT_DREQ_BLEED))
    -- rng: 5, potem 18; bez ulatwienia porazka (5), z ulatwieniem sukces (18)
    local function seq() local q = {5, 18} return function() return table.remove(q, 1) end end
    local fams = {BLEEDING = {id = "BLEEDING", I = "AT_BLEEDING_I", II = "AT_BLEEDING_II"}}
    local d1 = DR.Decide(fams, {"BLEEDING"}, {}, {rng = seq(), advantage = false})
    ctx:Check("ST.BAL.B18.NO_ADV", "bez ulatwienia: 1 kosc, 5 < 7 = porazka", d1.roll.b == nil and d1.roll.ok == false, "b nil, porazka", ("b %s, %s"):format(s(d1.roll.b), s(d1.roll.ok)))
    local d2 = DR.Decide(fams, {"BLEEDING"}, {}, {rng = seq()})
    ctx:Check("ST.BAL.B18.ADV", "domyslnie z ulatwieniem: 5/18 -> sukces", d2.roll.b == 18 and d2.roll.ok == true, "18, sukces", ("%s, %s"):format(s(d2.roll.b), s(d2.roll.ok)))
    done()
end})

-- Panel awansu (wzorzec Nightbringer): jedna ramka "Akcje" na poziom, rangi 6/11 jako widoczna pasywka z opisem zmian, UnlockSpell w ukrytych AT_Ranks_II/III.
-- Autor 2026-12-03 (korekta): nowe skille widac przy awansie przez pasywki AT_Info_* (bez Boosts), zdejmowane na nastepnym poziomie;
-- Mistrzostwo II widoczne 6-10 (zdejmowane na 11), Mistrzostwo III od 11 do konca.
-- Poz. 1-2 (proba 2026-12-03): Rozdanie, Salwa, Krok opisane przez Tag + ProgressionDescription, bez AT_Info_*.
local INFO = {AT_Info_Sleight = 4, AT_Info_Aimed = 5, AT_Info_Split = 5, AT_Info_Piercing = 8}
T.Add("static", {id = "S.BAL.PANEL", name = "panel awansu: nosniki rang ukryte, Info_* i Mistrzostwo II/III widoczne (autor 2026-12-03)", layer = "BV2", run = function(ctx, done)
    checkField(ctx, "S.BAL.PANEL.L2", "AT_Unlock_L2", "Boosts", {"UnlockSpell(AT_Volley)", "UnlockSpell(AT_UmbralStep)"})
    checkField(ctx, "S.BAL.PANEL.L5", "AT_Unlock_L5", "Boosts", {"UnlockSpell(AT_Aimed)", "UnlockSpell(AT_Split)"})
    checkField(ctx, "S.BAL.PANEL.SLEIGHT", "AT_Sleight_I", "Boosts", {"UnlockSpell(AT_Sleight)"})
    checkField(ctx, "S.BAL.PANEL.LAC", "AT_Lacerating_I", "Boosts", {"UnlockSpell(AT_Lacerating)"})
    -- Nosniki rang ukryte w karcie postaci (decyzja autora 2026-12-03): AT_Ranks_II/III oraz AT_Lacerating_I, AT_Unlock_L2,
    -- AT_Sleight_I, AT_Unlock_L5, AT_PiercingRank_I. Widoczne zostaja opisy rang Mistrzostwo II/III.
    for _, n in ipairs({"AT_Ranks_II", "AT_Ranks_III", "AT_Lacerating_I", "AT_Unlock_L2", "AT_Sleight_I", "AT_Unlock_L5", "AT_PiercingRank_I"}) do
        checkField(ctx, "S.BAL.PANEL.HIDDEN." .. n, n, "Properties", {"IsHidden"}, {"Highlighted"})
    end
    for _, n in ipairs({"AT_Mastery_II", "AT_Mastery_III"}) do
        checkField(ctx, "S.BAL.PANEL.VISIBLE." .. n, n, "Properties", {"Highlighted"}, {"IsHidden"})
        ctx:Check("S.BAL.PANEL.NOBOOST." .. n, n .. ": bez Boosts (tylko opis)", K.empty((K.field(n, "Boosts"))), "puste", s((K.field(n, "Boosts"))))
    end
    -- kiedy widoczne: poziom dodania i zdjecia w progresji (bez multiclass)
    local function where(name)
        local add, rem = nil, nil
        for l = 1, 20 do
            local row = PD.levels[l] or {}
            if add == nil and has(row.passivesAdded or {}, name) then add = l end
            if rem == nil and has(row.passivesRemoved or {}, name) then rem = l end
        end
        return add, rem
    end
    for n, lvl in pairs(INFO) do
        checkField(ctx, "S.BAL.PANEL.VISIBLE." .. n, n, "Properties", {"Highlighted"}, {"IsHidden"})
        ctx:Check("S.BAL.PANEL.NOBOOST." .. n, n .. ": bez Boosts (tylko opis)", K.empty((K.field(n, "Boosts"))), "puste", s((K.field(n, "Boosts"))))
        local a, r = where(n)
        ctx:Check("S.BAL.PANEL.WHEN." .. n, n .. ": dodana na skillu, zdjeta na nastepnym", a == lvl and r == lvl + 1,
            ("+%d -%d"):format(lvl, lvl + 1), ("+%s -%s"):format(s(a), s(r)))
    end
    local m2a, m2r = where("AT_Mastery_II")
    ctx:Check("S.BAL.PANEL.WHEN.AT_Mastery_II", "Mistrzostwo II: 6-10", m2a == 6 and m2r == 11, "+6 -11", ("+%s -%s"):format(s(m2a), s(m2r)))
    local m3a, m3r = where("AT_Mastery_III")
    ctx:Check("S.BAL.PANEL.WHEN.AT_Mastery_III", "Mistrzostwo III: od 11 do konca", m3a == 11 and m3r == nil, "+11 -nil", ("+%s -%s"):format(s(m3a), s(m3r)))
    local multi = (PD.multiclass or {})[1] or {}
    ctx:Check("S.BAL.PANEL.MULTI.TAG", "multiclass poz. 1 ma Tag(AT_SKILL_LACERATING)", K.contains(multi.boosts or "", "Tag(AT_SKILL_LACERATING)"), "true", s(multi.boosts))
    for l, tags in pairs({[1] = {"AT_SKILL_LACERATING"}, [2] = {"AT_SKILL_VOLLEY", "AT_SKILL_UMBRALSTEP"}}) do
        for _, tg in ipairs(tags) do
            local b = (PD.levels[l] or {}).boosts or ""
            ctx:Check("S.BAL.PANEL.TAG." .. tg, "poz. " .. l .. ": Boosts ma Tag(" .. tg .. ")", K.contains(b, "Tag(" .. tg .. ")"), "true", s(b))
        end
    end
    checkField(ctx, "S.BAL.PANEL.RANK2", "AT_Ranks_II", "Boosts", {"UnlockSpell(AT_Lacerating_II)", "UnlockSpell(AT_Volley_II)", "UnlockSpell(AT_Aimed_II)", "UnlockSpell(AT_Sleight_II)"})
    checkField(ctx, "S.BAL.PANEL.RANK3", "AT_Ranks_III", "Boosts", {"UnlockSpell(AT_Lacerating_III)", "UnlockSpell(AT_Volley_III)", "UnlockSpell(AT_Aimed_III)", "UnlockSpell(AT_Sleight_III)"})
    done()
end})

-- Kontenery bez ataku (autor 2026-12-03): klik przed wyborem wariantu nie strzela samym kontenerem (rangi II/III dziedzicza).
T.Add("static", {id = "S.BAL.CONTAINER", name = "kontenery Rozdania i Salwy bez ataku (cel niemozliwy, bez funktorow)", layer = "BV2", run = function(ctx, done)
    for _, n in ipairs({"AT_Lacerating", "AT_Lacerating_II", "AT_Lacerating_III", "AT_Volley", "AT_Volley_II", "AT_Volley_III"}) do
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
    ctx:Check("S.BAL.BIS.CHOICE_B", "wybor B: 3 pasywki", b == "AT_Curtain,AT_Audience,AT_LongShow", "AT_Curtain,AT_Audience,AT_LongShow", b)
    done()
end})

return true
