-- static: klasa 1-20 (2026-12-02) - dane w Ext.Stats / StaticData zgodne z rejestrem i progresja v4. Bez manekina, bez zmian stanu.
-- Pola funktorow (SpellSuccess itd.) bywaja nieczytelne w SE: tych pilnuje tools/check_mod.py (np. zdarzenia Mocy, koszty).
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local P = Ext.Require("Core/ProgressionData.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local Sync = Ext.Require("Mechanics/QoL_ProgressionSync.lua")   -- przy ladowaniu (Ext.Require w trakcie gry = blad SE)

local function s(v) return tostring(v) end

-- Pole statu w pcall (nieistniejace pole rzuca blad). Tabele -> JSON.
local function field(name, key)
    local st = Ext.Stats.Get(name)
    if st == nil then return nil, false end
    local ok, v = pcall(function() return st[key] end)
    if not ok then return nil, true end
    if type(v) == "table" then v = Ext.Json.Stringify(v) end
    return v, true
end

-- Spelle odblokowane przez pasywke (UnlockSpell w Boosts).
local function unlocks(passive)
    local out = {}
    local b = field(passive, "Boosts")
    for sp in tostring(b or ""):gmatch("UnlockSpell%(([%w_]+)") do out[#out + 1] = sp end
    return out
end

-- Pierwszy poziom, na ktorym spell/pasywka trafia na postac (progresja jednoklasowa): PassivesAdded, AddSpells, UnlockSpell.
local function firstLevels()
    local lv = {}
    for l = 1, 20 do
        local row = P.levels[l]
        if row then
            for _, p in ipairs(row.passivesAdded) do
                if lv[p] == nil then lv[p] = l end
                for _, sp in ipairs(unlocks(p)) do if lv[sp] == nil then lv[sp] = l end end
            end
            for _, sp in ipairs(row.spells) do if lv[sp] == nil then lv[sp] = l end end
        end
    end
    return lv
end

-- decyzja autora 2026-12-11: akcja dodatkowa 1:1 jak u Zlodzieja (vanillowa pasywka FastHands, poz. 6); stat gry, nie moda (offline brak w Ext.Stats)
local VANILLA_PASSIVES = {FastHands = true}
T.Add("static", {id = "S.PROG.EXISTS", name = "nazwy z progresji istnieja w Ext.Stats", layer = "DATA", run = function(ctx, done)
    local seen = {}
    for lvl, row in pairs(P.levels) do
        for _, list in ipairs({row.passivesAdded, row.passivesRemoved, row.spells}) do
            for _, n in ipairs(list) do
                if not seen[n] and not VANILLA_PASSIVES[n] then
                    seen[n] = true
                    ctx:Check("S.PROG.EXISTS." .. n, n .. " (poz. " .. lvl .. ")", Ext.Stats.Get(n) ~= nil, "istnieje", Ext.Stats.Get(n) and "istnieje" or "brak")
                end
            end
        end
    end
    done()
end})

T.AddSync("static", {id = "S.CLASS.TABLE", name = "progresja: 20 poziomow + wiersz multiclass, klasa i tabela z Constants", layer = "DATA", check = function()
    local n = 0
    for l = 1, 20 do if P.levels[l] then n = n + 1 end end
    local ok = n == 20 and P.multiclass[1] ~= nil and P.classUUID == C.CLASS_UUID and P.tableUUID == C.PROGRESSION_TABLE_UUID
    return ok and "PASS" or "FAIL", "20 + multiclass, UUID z Constants", ("%d / multi %s / klasa %s"):format(n, s(P.multiclass[1] ~= nil), s(P.classUUID))
end})

T.AddSync("static", {id = "S.CLASS.FEATS", name = "featy na 4/8/12/16 (D6)", layer = "DATA", check = function()
    local got = {}
    for l = 1, 20 do if P.levels[l] and P.levels[l].feat then got[#got + 1] = l end end
    local str = table.concat(got, ",")
    return str == "4,8,12,16" and "PASS" or "FAIL", "4,8,12,16", str
end})

-- Przyrost puli = TRICKS_PER_LEVEL z tools/balans.json, poziomy 1/4/8/12/16 + multiclass 1.
T.AddSync("static", {id = "S.CLASS.POOL", name = "pula trikow +g na 1/4/8/12/16, g = balans TRICKS_PER_LEVEL", layer = "DATA", check = function()
    local g = R.balance.TRICKS_PER_LEVEL
    local at, sum = {}, 0
    for l = 1, 20 do
        sum = sum + ((P.levels[l] or {}).resource or 0)
        at[l] = sum
    end
    local ok = at[1] == g and at[3] == g and at[4] == 2 * g and at[7] == 2 * g and at[8] == 3 * g
        and at[11] == 3 * g and at[12] == 4 * g and at[15] == 4 * g and at[16] == 5 * g and at[20] == 5 * g
        and (P.multiclass[1] or {}).resource == g
    return ok and "PASS" or "FAIL", ("1:%d 4:%d 8:%d 12:%d 16:%d, multi %d"):format(g, 2 * g, 3 * g, 4 * g, 5 * g, g),
        ("1:%s 4:%s 8:%s 12:%s 16:%s 20:%s"):format(s(at[1]), s(at[4]), s(at[8]), s(at[12]), s(at[16]), s(at[20]))
end})

-- Poziom wejscia spelli i pasywek z rejestru = progresja (wybory A/B: osobny test).
T.Add("static", {id = "S.CLASS.LEVELS", name = "poziom wejscia: rejestr = progresja v4", layer = "DATA", run = function(ctx, done)
    local lv = firstLevels()
    for name, sp in pairs(R.spells) do
        if not sp.wewnetrzny and not sp.wybor and not sp.nieprzyznany and sp.poziom then
            ctx:Check("S.CLASS.LEVELS." .. name, "spell " .. name, lv[name] == sp.poziom, s(sp.poziom), s(lv[name]))
        end
    end
    for name, p in pairs(R.passives) do
        if not p.wybor and p.poziom then
            ctx:Check("S.CLASS.LEVELS." .. name, "pasywka " .. name, lv[name] == p.poziom, s(p.poziom), s(lv[name]))
        end
    end
    done()
end})

T.AddSync("static", {id = "S.CLASS.CHOICES", name = "wybory A (3, 9) i B (3, 9, 13): SelectPassives w progresji", layer = "DATA", check = function()
    local bad = {}
    for key, ch in pairs(R.choices or {}) do
        local want = {}
        for _, l in ipairs(ch.poziomy) do want[l] = true end
        for l = 1, 20 do
            local has = tostring((P.levels[l] or {}).selectors or ""):find("," .. ch.selector .. ")", 1, true) ~= nil
            if has ~= (want[l] == true) then bad[#bad + 1] = key .. "@" .. l end
        end
        for _, p in ipairs(ch.pasywki) do
            if Ext.Stats.Get(p) == nil then bad[#bad + 1] = p .. "(brak)" end
        end
    end
    return #bad == 0 and "PASS" or "FAIL", "A: 3,9; B: 3,9,13", #bad == 0 and "ok" or table.concat(bad, " ")
end})

-- Przebudowa bez rang (2026-12-04): rangi tylko przez Mistrzostwo trikow; II zdejmuje I na 7, III zdejmuje II na 11.
T.AddSync("static", {id = "S.CLASS.RANKS", name = "rangi: Mistrzostwo I zdejmowane na 7, II na 11 (PassivesRemoved)", layer = "DATA", check = function()
    local r6 = table.concat(P.levels[6].passivesRemoved, ",")
    local r7 = table.concat(P.levels[7].passivesRemoved, ",")
    local r11 = table.concat(P.levels[11].passivesRemoved, ",")
    local ok = r6 == "" and r7 == "AT_Mastery_I" and r11 == "AT_Mastery_II"
    return ok and "PASS" or "FAIL", "6: -, 7: AT_Mastery_I, 11: AT_Mastery_II", "6: " .. r6 .. " | 7: " .. r7 .. " | 11: " .. r11
end})

-- Koszt w danych = rejestr (decyzja 1: koszt widoczny i blokada w danych).
T.Add("static", {id = "S.CLASS.COSTS", name = "UseCosts w danych = rejestr", layer = "DATA", run = function(ctx, done)
    for name, sp in pairs(R.spells) do
        if not sp.wewnetrzny then
            local v, ok = field(name, "UseCosts")
            if ok and v ~= nil then
                ctx:Check("S.CLASS.COSTS." .. name, "koszt " .. name, U.NormCosts(v) == U.NormCosts(sp.koszt), s(sp.koszt), s(v))
            else
                ctx:NA("S.CLASS.COSTS." .. name, "koszt " .. name, "UseCosts nieczytelne")
            end
        end
    end
    done()
end})

T.Add("static", {id = "S.CLASS.COOLDOWN", name = "Cooldown: raz na ture / raz na walke = rejestr", layer = "DATA", run = function(ctx, done)
    for name, sp in pairs(R.spells) do
        local want = sp.raz_na_ture and "OncePerTurn" or (sp.raz_na_walke and "OncePerCombat") or nil
        if want then
            local v, ok = field(name, "Cooldown")
            if ok and v ~= nil then
                ctx:Check("S.CLASS.COOLDOWN." .. name, "cooldown " .. name, tostring(v):find(want, 1, true) ~= nil, want, s(v))
            else
                ctx:NA("S.CLASS.COOLDOWN." .. name, "cooldown " .. name, "Cooldown nieczytelne")
            end
        end
    end
    done()
end})

-- R5 (wariant C): kontenery bez IsAttack. U5 (2026-12-03): bez IsLinkedSpellContainer, bo ten przycisk ponawia ostatni wariant
-- (wzorzec kontenera zawsze otwierajacego liste: GustavDev Spell_Target.txt Target_MAG_SpiritualWeapon, Shout_MAG_Shapeshift).
T.Add("static", {id = "S.CLASS.CONTAINERS", name = "kontenery: IsLinkedSpellContainer bez IsAttack (R5; U5: bez flagi kontener sie rozpada)", layer = "DATA", run = function(ctx, done)
    for name, sp in pairs(R.spells) do
        if #(sp.warianty or {}) > 0 then
            local v, ok = field(name, "SpellFlags")
            if ok and v ~= nil then
                local f = tostring(v)
                ctx:Check("S.CLASS.CONTAINERS." .. name, "kontener " .. name, f:find("IsLinkedSpellContainer", 1, true) ~= nil and f:find("IsAttack", 1, true) == nil,
                    "IsLinkedSpellContainer, bez IsAttack", f)
            else
                ctx:NA("S.CLASS.CONTAINERS." .. name, "kontener " .. name, "SpellFlags nieczytelne")
            end
        end
    end
    done()
end})

T.AddSync("static", {id = "S.CLASS.EQUIPMENT", name = "klasa: ekwipunek i tag lotra (ClassDescriptions)", layer = "DATA", check = function()
    -- VERIFY: Ext.StaticData.Get(uuid, "ClassDescription") -> pola ClassEquipment, Tags
    local ok, def = pcall(Ext.StaticData.Get, C.CLASS_UUID, "ClassDescription")
    if not ok or def == nil then return "SKIP", "EQP_CC_AT_ArrowTrickster", "?", "StaticData niedostepne (atrapa / VERIFY)" end
    local okE, eq = pcall(function() return def.ClassEquipment end)
    return (okE and tostring(eq) == "EQP_CC_AT_ArrowTrickster") and "PASS" or "FAIL", "EQP_CC_AT_ArrowTrickster", s(eq)
end})

T.AddSync("static", {id = "S.CLASS.RESOURCE", name = "zasob AT_Tricks (UUID z Constants)", layer = "DATA", check = function()
    -- VERIFY: Ext.StaticData.Get(uuid, "ActionResource") -> definicja z polem Name
    local ok, def = pcall(Ext.StaticData.Get, C.RESOURCE_UUID, "ActionResource")
    if not ok or def == nil then return "SKIP", "AT_Tricks", "?", "StaticData niedostepne (atrapa / VERIFY)" end
    local okN, name = pcall(function() return def.Name end)
    return (okN and tostring(name) == C.RESOURCE_NAME) and "PASS" or "FAIL", C.RESOURCE_NAME, s(name)
end})

-- Gospodarz: pasywki i spelle z progresji na jego poziomie (suchy przebieg !at_sync).
T.Add("static", {id = "S.CLASS.HOST_SYNC", name = "gospodarz: pasywki/spelle zgodne z progresja (at_sync)", layer = "DATA", needsAT = true, run = function(ctx, done)
    local d = Sync.Diff(ctx.char)
    ctx:Check("S.CLASS.HOST_SYNC.MISSING", "brak pasywek/spelli (poz. " .. s(d.level) .. ")", #d.missingPassives == 0 and #d.missingSpells == 0,
        "0", table.concat(d.missingPassives, ",") .. " | " .. table.concat(d.missingSpells, ","))
    ctx:Check("S.CLASS.HOST_SYNC.EXTRA", "nadmiar pasywek/spelli", #d.extraPassives == 0 and #d.extraSpells == 0,
        "0", table.concat(d.extraPassives, ",") .. " | " .. table.concat(d.extraSpells, ","))
    done()
end})

return true
