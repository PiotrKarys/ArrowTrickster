-- OWNS: QoL_ProgressionSync
-- !at_sync: SUCHY PRZEBIEG (decyzja autora D7): porownanie pasywek i spelli AT_ postaci z progresja dla jej poziomu klasy
-- (Core/ProgressionData.lua, generowane z Progressions.lsx). Nic nie dodaje i nic nie zdejmuje (save'ow z AT brak; bez "apply").
-- Wybory SelectPassives (rejestr: choices A/B) nie sa w ProgressionData: pasywki z list wyboru sa dozwolone, raport liczy, ile
-- wybrano wzgledem oczekiwanej liczby (A: 1 od 3, 2 od 9; B: 1 od 3, 2 od 9, 3 od 13).
-- Rangi: spell z polem rejestru "zastepuje" wypiera nizsza range (zdejmuje gra: PassivesRemoved), Lua tylko raportuje.
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local P = Ext.Require("Core/ProgressionData.lua")
local R = Ext.Require("Core/Registry.lua")

local M = {}

M.POOL_THRESHOLDS = {
    R.balance.TRICKS_POOL_THRESHOLD_1, R.balance.TRICKS_POOL_THRESHOLD_2, R.balance.TRICKS_POOL_THRESHOLD_3,
    R.balance.TRICKS_POOL_THRESHOLD_4, R.balance.TRICKS_POOL_THRESHOLD_5,
}
M.POOL_GAIN = R.balance.TRICKS_POOL_GAIN

-- Czy AT nie jest pierwsza klasa postaci (wiersz multiclass poz. 1). VERIFY: kolejnosc entity.Classes.Classes = kolejnosc brania klas.
local function isMulticlassStart(char)
    local e = U.Entity(char)
    local first = e and e.Classes and e.Classes.Classes and e.Classes.Classes[1]
    return first ~= nil and tostring(first.ClassUUID) ~= C.CLASS_UUID
end

-- Spelle z UnlockSpell w Boosts pasywek (Mistrzostwo trikow I/II/III, Uklon); AddSpells: ProgressionData row.spells.
local function unlockedBy(passives)
    local out = {}
    for p in pairs(passives) do
        local ok, st = pcall(Ext.Stats.Get, p)
        local boosts = ok and st and st.Boosts or ""
        if type(boosts) == "string" then
            for s in boosts:gmatch("UnlockSpell%(([%w_]+)") do out[s] = true end
        end
    end
    return out
end

-- Ile wyborow z listy powinno byc na poziomie `level` (czyste).
function M.ChoicesDue(choice, level)
    local n = 0
    for _, l in ipairs((choice or {}).poziomy or {}) do if level >= l then n = n + 1 end end
    return n
end

-- Oczekiwane: {passives = set, spells = set, replaced = {nizsza -> wyzsza}, poolFromLevel, level, multiclass}
function M.Expected(char, level, multi)
    level = level or U.GetClassLevel(char)
    if multi == nil then multi = isMulticlassStart(char) end
    local passives, spells, pool = {}, {}, 0
    for lvl = 1, level do
        local row = (lvl == 1 and multi and P.multiclass[1]) or P.levels[lvl]
        if row then
            for _, p in ipairs(row.passivesAdded) do passives[p] = true end
            for _, p in ipairs(row.passivesRemoved) do passives[p] = nil end
            for _, s in ipairs(row.spells) do spells[s] = true end
            pool = pool + (row.resource or 0)
        end
    end
    local replaced = {}
    local function scan(set)
        for s in pairs(set) do
            local reg = R.spells[s]
            if reg and reg.zastepuje then replaced[reg.zastepuje] = s end
        end
    end
    scan(spells)
    scan(unlockedBy(passives))
    for old in pairs(replaced) do spells[old] = nil end
    return {passives = passives, spells = spells, replaced = replaced, poolFromLevel = pool, level = level, multiclass = multi}
end

function M.PoolFromMods(char)
    local dex, cha = U.AbilityModifier(char, "Dexterity"), U.AbilityModifier(char, "Charisma")
    if dex == nil or cha == nil then return nil end
    local n = 0
    for _, t in ipairs(M.POOL_THRESHOLDS) do if dex + cha >= t then n = n + M.POOL_GAIN end end
    return n
end

function M.Diff(char)
    local exp = M.Expected(char)
    local d = {level = exp.level, multiclass = exp.multiclass, missingPassives = {}, missingSpells = {}, extraPassives = {},
               extraSpells = {}, rankReplaced = {}, choices = {}}
    local choicePassive = {}
    for key, ch in pairs(R.choices or {}) do
        local have = {}
        for _, p in ipairs(ch.pasywki or {}) do
            choicePassive[p] = true
            if U.HasPassive(char, p) then have[#have + 1] = p end
        end
        d.choices[key] = {have = have, due = M.ChoicesDue(ch, exp.level)}
        if exp.level >= 1 then
            for _, p in ipairs(have) do exp.passives[p] = true end   -- wybrane = oczekiwane (UnlockSpell Uklonu)
        end
    end
    for p in pairs(exp.passives) do
        if not U.HasPassive(char, p) then d.missingPassives[#d.missingPassives + 1] = p end
    end
    for s in pairs(exp.spells) do
        if not U.HasSpell(char, s) then d.missingSpells[#d.missingSpells + 1] = s end
    end
    local have, okP = U.ListATPassives(char)
    for p in pairs(have) do
        if not exp.passives[p] and not choicePassive[p] then d.extraPassives[#d.extraPassives + 1] = p end
    end
    local allowed = {}
    local function addWithVariants(name)
        allowed[name] = true
        local reg = R.spells[name]
        for _, v in ipairs(reg and reg.warianty or {}) do allowed[v] = true end
    end
    for s in pairs(exp.spells) do addWithVariants(s) end
    for s in pairs(unlockedBy(exp.passives)) do addWithVariants(s) end
    for name, reg in pairs(R.spells) do if reg.wewnetrzny then allowed[name] = true end end
    local spells, okS = U.ListATSpells(char)
    for s in pairs(spells) do
        if exp.replaced[s] then d.rankReplaced[#d.rankReplaced + 1] = s
        elseif not allowed[s] then d.extraSpells[#d.extraSpells + 1] = s end
    end
    d.readable = {passives = okP, spells = okS}
    local amount, max = U.GetResource(char)
    local mods = M.PoolFromMods(char)
    d.pool = {amount = amount, max = max, expected = mods and (exp.poolFromLevel + mods) or nil, fromLevel = exp.poolFromLevel, fromMods = mods}
    for _, k in ipairs({"missingPassives", "missingSpells", "extraPassives", "extraSpells", "rankReplaced"}) do table.sort(d[k]) end
    return d
end

local function report(char)
    if not U.IsArrowTrickster(char) then return end
    local d = M.Diff(char)
    local function list(t) return #t > 0 and table.concat(t, ",") or "-" end
    Log.Info(("sync: %s AT %s%s | brak pasywek: %s | brak spelli: %s | nadmiar pasywek: %s | nadmiar spelli: %s | rangi wyparte: %s"):format(
        U.Guid(char), tostring(d.level), d.multiclass and " (multiclass)" or "", list(d.missingPassives), list(d.missingSpells),
        list(d.extraPassives), list(d.extraSpells), list(d.rankReplaced)))
    for key, c in pairs(d.choices) do
        Log.Info(("sync: wybor %s: %d/%d (%s)"):format(key, #c.have, c.due, list(c.have)))
    end
    Log.Info(("sync: pula %s/%s, oczekiwana %s (poziom %d + mody %s)"):format(tostring(d.pool.amount), tostring(d.pool.max),
        tostring(d.pool.expected), d.pool.fromLevel, tostring(d.pool.fromMods)))
    return d
end
M.Report = report

-- !at_sync  suchy przebieg dla druzyny (D7: bez apply)
Events.Command("at_sync", function(arg)
    if arg == "apply" then return Log.Warn("sync: 'apply' wycofane (D7: tylko suchy przebieg)") end
    for _, p in ipairs(U.PartyMembers()) do report(p) end
end)

return M
