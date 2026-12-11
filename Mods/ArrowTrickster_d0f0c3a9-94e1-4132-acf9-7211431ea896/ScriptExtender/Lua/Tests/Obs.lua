-- !at_obs [opis]: pelny zrzut stanu postaci AT i moda do AT_Obs.json (folder Script Extender), TYLKO ODCZYT (2026-12-11).
-- Bezpieczny na kazdym save: bez manekinow, bez Osi.* zmieniajacych gre, bez zapisu ModVars. Przez most bez --safe.
-- Pierwsza rzecz po wczytaniu gry przez autora (tools/live_suite.py zaczyna od niej). Zawartosc (na postac AT z druzyny + gospodarz):
--   poziom klasy/postaci, klasy (multiklasa), rasa, HP/KP/cechy, wszystkie ActionResources (biezace/maks.), ruch (zasob Movement,
--   Osi.GetActionResourceValuePersonal, Obciazenie, boosty ruchu), pasywki, spelle (koszt z Ext.Stats, cooldown), statusy (tury,
--   zrodlo, pola StatusManager), boosty (typy i liczby, szczegoly ruchu/kosztow), stan modulow (Stats() mechanik, licznik tury,
--   przelaczniki), Wyparowanie (status, tury, grupa SG_Invisible, boosty Stealth), kara skilli (AT_Moc: boosty RollBonus),
--   ModVars AT_State, build, ostrzezenia spojnosci (stare wpisy, brakujace spelle/pasywki z progresji, pula, ruch).
-- Funkcje O.Movement / O.Statuses / O.Layers wolaja tez testy live (Tests/Cases/LiveEngine.lua) do surowych pomiarow.
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local B = Ext.Require("Core/BuildInfo.lua")
local Events = Ext.Require("Core/Events.lua")
local CL = Ext.Require("Tests/CombatLog.lua")
local Sync = Ext.Require("Mechanics/QoL_ProgressionSync.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")

local O = {}
O.FILE = "AT_Obs.json"
-- Zasoby vanilli: Shared ActionResourceDefinitions.lsx (ActionPoint :11, BonusActionPoint :20, ReactionActionPoint :29, Movement :37
-- w bloku wezlow od linii 5); UUID z pliku gry, tylko odczyt.
O.MOVEMENT_UUID = "d6b2369d-84f0-4ca4-a3a7-62d2d192a185"
O.REACTION_UUID = "45ff0f48-b210-4024-972f-b64a44dc6985"
O.RES_NAMES = {
    [C.VANILLA_RESOURCES.ActionPoint] = "ActionPoint",
    [C.VANILLA_RESOURCES.BonusActionPoint] = "BonusActionPoint",
    [O.REACTION_UUID] = "ReactionActionPoint",
    [O.MOVEMENT_UUID] = "Movement",
    [C.RESOURCE_UUID] = C.RESOURCE_NAME,
}
O.ENCUMBRANCE = {"ENCUMBERED_LIGHT", "ENCUMBERED_HEAVY", "ENCUMBERED_MAX"}   -- Shared Status_BOOST.txt:369, :382, :402
O.MOVE_STATUSES = {"AT_MAIMED", "ENCUMBERED_LIGHT", "ENCUMBERED_HEAVY", "ENCUMBERED_MAX"}
O.MIN_MOVE = 7.5   -- TECH: najmniejszy ruch rasy w vanilli (krasnoludy, gnomy, niziolki; docs/plan/nocne_ruch_diagnoza.md)
O.FAST_HANDS = "FastHands"   -- vanilla (Shared Passive.txt:762), progresja AT poz. 6 (Core/ProgressionData.lua)
O.LEGACY = {passive = "AT_Curtain", status = "AT_QUICK_ON", statuses = {"AT_AIMED_ROOTED", "AT_AIMED_SLOWED"}}   -- puste wpisy zgodnosci (decyzje 2026-12-11 02:40)
O.MAX_BOOST_DUMP = 40   -- TECH: limit szczegolowych boostow w zrzucie

-- ---------------------------------------------------------------- pomocniki (wszystko w pcall: SE v33, nazwy pol VERIFY)
local function osi1(name, ...)
    local ok, v = U.Osi(name, ...)
    if ok then return v end
    return nil
end

-- Wartosc SE -> wartosc JSON (liczba, napis, bool); reszta tostring.
local function plain(v)
    local t = type(v)
    if v == nil or t == "number" or t == "string" or t == "boolean" then return v end
    return tostring(v)
end

-- Kopia tabeli Lua do JSON (glebokosc ograniczona, userdata -> tostring).
local function copy(v, depth)
    depth = depth or 0
    if type(v) ~= "table" then return plain(v) end
    if depth > 5 then return "..." end
    local o = {}
    for k, x in pairs(v) do o[tostring(k)] = copy(x, depth + 1) end
    return o
end
O.Copy = copy

local function field(obj, ...)
    local keys = {...}
    local ok, v = pcall(function()
        local cur = obj
        for _, k in ipairs(keys) do cur = cur[k] end
        return cur
    end)
    if ok then return v end
    return nil
end

-- Zasoby postaci: lista {name, uuid, amount, max, level}. VERIFY: entity.ActionResources.Resources[uuid] = lista {Amount, MaxAmount,
-- ResourceId (poziom slotu)} (jak Core/Util.lua resourceEntry).
function O.Resources(char)
    local out, e = {}, U.Entity(char)
    pcall(function()
        for k, list in pairs(e.ActionResources.Resources) do
            local uuid = tostring(k)
            local name = O.RES_NAMES[uuid]
            if name == nil then
                -- VERIFY: Ext.StaticData.Get(uuid, "ActionResource").Name (SE v33)
                local okS, d = pcall(Ext.StaticData.Get, uuid, "ActionResource")
                name = okS and d and plain(field(d, "Name")) or uuid
            end
            for _, r in pairs(list) do
                out[#out + 1] = {name = name, uuid = uuid, amount = plain(field(r, "Amount")), max = plain(field(r, "MaxAmount")),
                                 level = plain(field(r, "ResourceId"))}
            end
        end
    end)
    table.sort(out, function(a, b) return tostring(a.name) .. tostring(a.level) < tostring(b.name) .. tostring(b.level) end)
    return out
end

-- Boosty: liczba na typ + szczegoly (BoostInfo) dla typow pasujacych do wzorca. VERIFY: entity.BoostsContainer.Boosts = lista/mapa
-- {Type, Boosts = {encje}} (jak U.BoostCount), encja boosta: komponent BoostInfo (Type, Cause, Params) - pola z DLL v33.
function O.Boosts(char, detailPattern, limit)
    local counts, details = {}, {}
    limit = limit or O.MAX_BOOST_DUMP
    local e = U.Entity(char)
    local ok, err = pcall(function()
        for k, v in pairs(e.BoostsContainer.Boosts) do
            local isT = type(v) == "table" or type(v) == "userdata"
            local ty = (isT and field(v, "Type") ~= nil) and tostring(field(v, "Type")) or tostring(k)
            local list = (isT and field(v, "Boosts")) or v
            local n = 0
            pcall(function()
                for _, b in pairs(list) do
                    n = n + 1
                    if detailPattern and ty:find(detailPattern) and #details < limit then
                        local info = field(b, "BoostInfo")
                        details[#details + 1] = {type = ty, info = info ~= nil and U.Dump(info, 500) or "brak BoostInfo",
                            cause = plain(field(info, "Cause", "Cause")), passive = plain(field(info, "Passive")),
                            params = plain(field(info, "Params", "Params"))}
                    end
                end
            end)
            counts[ty] = (counts[ty] or 0) + n
        end
    end)
    return {counts = counts, details = details, readable = ok, error = (not ok) and tostring(err) or nil}
end

-- Ruch: zasob Movement (biezacy/maks., metry), odczyt Osiris, rasa, Obciazenie, statusy ruchu, boosty ruchu.
-- VERIFY: Osi.GetActionResourceValuePersonal(char, "Movement", 0) -> REAL (MindWeaver story_header.div :292).
-- VERIFY: Osi.GetRace(char, 0) -> STRING (story_header.div :270); entity.Race.Race (UUID rasy).
function O.Movement(char, withBoosts)
    local cur, max = U.GetResource(char, O.MOVEMENT_UUID)
    local st = {}
    for _, n in ipairs(O.MOVE_STATUSES) do
        if U.HasStatus(char, n) then st[n] = osi1("GetStatusTurns", char, n) or true end
    end
    local m = {cur = plain(cur), max = plain(max), osi = plain(osi1("GetActionResourceValuePersonal", char, "Movement", 0)),
               race = plain(osi1("GetRace", char, 0)), raceUuid = plain(field(U.Entity(char), "Race", "Race")), statuses = st,
               t = Ext.Utils.MonotonicTime(), myTurn = U.IsMyTurn(char), inCombat = U.InCombat(char)}
    local enc = {}
    for _, n in ipairs(O.ENCUMBRANCE) do if U.HasStatus(char, n) then enc[#enc + 1] = n end end
    m.encumbrance = #enc > 0 and table.concat(enc, ",") or "brak"
    if withBoosts ~= false then
        local b = O.Boosts(char, "ActionResource", 20)
        local moveB = {}
        for _, d in ipairs(b.details) do
            if tostring(d.info):find("Movement", 1, true) or tostring(d.params):find("Movement", 1, true)
                or tostring(d.info):find(O.MOVEMENT_UUID, 1, true) then moveB[#moveB + 1] = d end
        end
        m.boosts = moveB
        m.boostTypes = {}
        for ty, n in pairs(b.counts) do if ty:find("ActionResource") or ty:find("Movement") then m.boostTypes[ty] = n end end
    end
    return m
end

-- Wyparowanie (W2): status AT_VANISHED, tury (Osi.GetStatusTurns), grupa SG_Invisible (VERIFY: Osi.HasActiveStatusWithGroup(obj, grupa) -> 1/0,
-- nazwa zdarzenia z BG3 Osiris; blad = nil), boosty Skill z encji (stealthBoosts = ile z nich wspomina Stealth; VERIFY: format BoostInfo)
-- i surowa tablica Stats.Skills (VERIFY: indeks = enum umiejetnosci). Tylko odczyt; uzywa tez L7.VANISH (Tests/Cases/LiveL7.lua).
O.VANISHED = "AT_VANISHED"
function O.Vanish(char)
    local has = U.HasStatus(char, O.VANISHED)
    local okG, g = U.Osi("HasActiveStatusWithGroup", char, "SG_Invisible")
    local b = O.Boosts(char, "Skill", 30)
    local n, det = 0, {}
    for _, d in ipairs(b.details) do
        if tostring(d.info):find("Stealth", 1, true) or tostring(d.params or ""):find("Stealth", 1, true) then
            n = n + 1
            det[#det + 1] = d
        end
    end
    local skills = nil
    pcall(function()
        local arr = U.Entity(char).Stats.Skills
        skills = {}
        for i = 1, 20 do local v = arr[i] if v ~= nil then skills[tostring(i)] = plain(v) end end
    end)
    return {has = has, turns = has and osi1("GetStatusTurns", char, O.VANISHED) or nil, group = okG and U.Truthy(g) or nil,
            stealthBoosts = n, stealthDetails = det, boostsReadable = b.readable, skills = skills}
end

-- Kara skilli (AT_Moc: RollBonus(RangedWeaponAttack, SKILL_ATTACK_PENALTY)): pasywka na postaci i boosty RollBonus z encji
-- (fromMoc = wpisy, ktorych BoostInfo wspomina AT_Moc). VERIFY: nazwa typu boostu warunkowego; brak wpisu przy pasywce to nie blad.
function O.SkillPenalty(char)
    local b = O.Boosts(char, "Roll", 40)
    local mine = {}
    for _, d in ipairs(b.details) do
        if tostring(d.info):find("AT_Moc", 1, true) or tostring(d.passive or ""):find("AT_Moc", 1, true) then mine[#mine + 1] = d end
    end
    return {passive = U.HasPassive(char, "AT_Moc"), expected = R.balance.SKILL_ATTACK_PENALTY, rollDetails = #b.details, fromMoc = mine,
            readable = b.readable}
end

-- Warstwy kosztu (Szybkie sztuczki, Uklon, cien): jak !at_bow (Mechanics/Bow.lua:47). Zwraca lista nazw statusow.
function O.Layers(char)
    local have = {}
    for _, n in ipairs(QT.ALL or {}) do
        local num = tostring(n):match("(%d+)$")
        for _, name in ipairs({n, num and ("AT_QUICK_SHADOW_" .. num), num and ("AT_QUICK_BOW_" .. num)}) do
            if name and U.HasStatus(char, name) then have[#have + 1] = name end
        end
    end
    for _, n in ipairs({"AT_BOW_FREE", "AT_IN_SHADOW", "AT_STEP_USED_1", "AT_STEP_SHADOW_1"}) do
        if U.HasStatus(char, n) then have[#have + 1] = n end
    end
    table.sort(have)
    return have
end

-- Statusy (wszystkie, nie tylko AT_): nazwa, tury (Osi.GetStatusTurns), zrodlo, pola StatusManager (VERIFY: LifeTime, CurrentLifeTime).
function O.Statuses(char)
    local out, seen = {}, {}
    local e = U.Entity(char)
    pcall(function()
        for _, s in pairs(e.ServerCharacter.StatusManager.Statuses) do
            local id = plain(field(s, "StatusId"))
            if id then
                seen[id] = true
                out[#out + 1] = {id = id, turns = plain(osi1("GetStatusTurns", char, id)), source = U.StatusSource(char, id),
                    lifeTime = plain(field(s, "LifeTime")), currentLifeTime = plain(field(s, "CurrentLifeTime")),
                    turnTimer = plain(field(s, "TurnTimer"))}
            end
        end
    end)
    pcall(function()
        for _, name in pairs(e.StatusContainer.Statuses) do
            name = plain(name)
            if name and not seen[name] then
                seen[name] = true
                out[#out + 1] = {id = name, turns = plain(osi1("GetStatusTurns", char, name)), source = U.StatusSource(char, name)}
            end
        end
    end)
    table.sort(out, function(a, b) return tostring(a.id) < tostring(b.id) end)
    return out
end

local function passives(char)
    local out, e = {}, U.Entity(char)
    pcall(function()
        for _, p in pairs(e.PassiveContainer.Passives) do
            local id = field(p, "Passive", "PassiveId")
            if id then out[#out + 1] = tostring(id) end
        end
    end)
    table.sort(out)
    return out
end

-- Spelle: AT_ i zwykle ataki z kosztem (Ext.Stats UseCosts), cooldownem w danych i stanem cooldownu; reszta tylko nazwy.
-- Pasek: VERIFY entity.HotbarContainer (nazwa komponentu SE v33 niepotwierdzona) - zrzut skrocony albo "brak".
local BASIC = U.SetOf(R.basicAttacks or {})
local function spells(char)
    local mine, other, e = {}, {}, U.Entity(char)
    pcall(function()
        for _, s in pairs(e.SpellBook.Spells) do
            local id = field(s, "Id", "Prototype")
            if id then
                id = tostring(id)
                if U.IsATName(id) or BASIC[id] then
                    local st = Ext.Stats.Get(id)
                    local ty, val = U.SpellCooldown(char, id)
                    mine[#mine + 1] = {id = id, useCosts = st and plain(field(st, "UseCosts")) or nil,
                        cooldown = st and plain(field(st, "Cooldown")) or nil, cooldownNow = ty and (ty .. " " .. tostring(val)) or nil,
                        registryTricks = U.TricksCost(id)}
                else
                    other[#other + 1] = id
                end
            end
        end
    end)
    table.sort(mine, function(a, b) return a.id < b.id end)
    table.sort(other)
    local hot = field(e, "HotbarContainer")
    return mine, other, hot ~= nil and U.Dump(hot, 1500) or "brak (VERIFY: komponent HotbarContainer)"
end

local function classes(char)
    local out, e = {}, U.Entity(char)
    pcall(function()
        for _, c in pairs(e.Classes.Classes) do
            local uuid = tostring(field(c, "ClassUUID"))
            -- VERIFY: Ext.StaticData.Get(uuid, "ClassDescription").Name
            local okS, d = pcall(Ext.StaticData.Get, uuid, "ClassDescription")
            out[#out + 1] = {uuid = uuid, name = uuid == C.CLASS_UUID and C.CLASS_NAME or (okS and d and plain(field(d, "Name")) or nil),
                             sub = plain(field(c, "SubClassUUID")), level = plain(field(c, "Level"))}
        end
    end)
    return out
end

local function weapon(char, slot)
    local item = osi1("GetEquippedItem", char, slot)
    if item == nil or item == "" or tostring(item):find("^NULL_") then return nil end
    return {item = tostring(item), template = plain(osi1("GetTemplate", item))}
end

-- Stan modulow moda: Stats() mechanik (w pcall; modul bez Stats = pominiety) i przelaczniki.
local MODULES = {"Tempo", "DebuffRoll", "ShockFallback", "Shock", "TurnCounter", "Power", "Ace", "AimedReset", "Splitting", "Shield",
    "QuickTricks", "Showman", "Ladder", "UmbralStep", "Bow", "Audience", "Sentinel", "Vanish", "Teleporting", "Detonator", "Piercing",
    "Maimed", "Volley", "LongShow", "LastTrick", "GrandFinale", "TurnSummary"}
-- Ext.Require dziala tylko przy ladowaniu pliku (pulapka silnika, docs/zasady/00): w czasie dzialania gry pcall(Ext.Require) zwraca blad,
-- wiec doc.modules mial tylko _switches i ST.OBS.COLLECT (modules.Shield) padal w grze (blad Obs, nie moda; raporty 2026-12-11 R2.2).
-- Moduly laduje sie wiec raz, tutaj, przy wczytaniu pliku.
local LOADED = {}
for _, name in ipairs(MODULES) do
    local ok, m = pcall(Ext.Require, "Mechanics/" .. name .. ".lua")
    if ok and type(m) == "table" then LOADED[name] = m end
end
do
    local ok, m = pcall(Ext.Require, "Mechanics/Bridge.lua")
    if ok and type(m) == "table" then LOADED.Bridge = m end
end
local function modules()
    local out = {}
    for _, name in ipairs(MODULES) do
        local m = LOADED[name]
        if type(m) == "table" and type(m.Stats) == "function" then
            local ok2, st = pcall(m.Stats)
            out[name] = ok2 and copy(st) or ("blad Stats: " .. tostring(st))
        end
    end
    local function get(path, key)
        local m = LOADED[(path:match("Mechanics/(%w+)%.lua"))]
        if type(m) == "table" then
            local v = m[key]
            if type(v) == "function" then local ok2, r = pcall(v) return ok2 and plain(r) or nil end
            return plain(v)
        end
        return nil
    end
    out._switches = {
        aimedMode = get("Mechanics/AimedReset.lua", "MODE"), teleMode = get("Mechanics/Teleporting.lua", "Mode"),
        shockFallback = get("Mechanics/ShockFallback.lua", "Enabled"), quickGate = QT.GATE, quickSwap = QT.SWAP,
        detoTpSide = get("Mechanics/Detonator.lua", "TP_SIDE"), detoTrace = get("Mechanics/Detonator.lua", "TRACE"),
        logEnabled = Log.Enabled(),
    }
    local Br = LOADED.Bridge
    if type(Br) == "table" and Br.Status then out._bridge = copy(Br.Status()) end
    return out
end

local function modVars()
    -- calosc w pcall: w grze ta funkcja zglaszala "attempt to call a nil value" (test 11.12, Faza 0.2)
    local ok, r = pcall(function()
        local get = Ext.Vars and Ext.Vars.GetModVariables
        if type(get) ~= "function" then return "brak Ext.Vars.GetModVariables" end
        local vars = get(C.MOD_UUID)
        if type(vars) ~= "table" and type(vars) ~= "userdata" then return "nieczytelne" end
        return copy(vars.AT_State)
    end)
    return ok and r or ("blad modVars: " .. tostring(r))
end

-- ---------------------------------------------------------------- ostrzezenia spojnosci
local function warnings(char, d, info)
    local w = {}
    local function add(s) w[#w + 1] = s end
    if U.HasPassive(char, O.LEGACY.passive) then add("stara pasywka " .. O.LEGACY.passive .. " na postaci (powinna zniknac po wczytaniu)") end
    if U.HasStatus(char, O.LEGACY.status) then add("stary status " .. O.LEGACY.status .. " na postaci (powinien zniknac po wczytaniu)") end
    for _, st in ipairs(O.LEGACY.statuses) do
        if U.HasStatus(char, st) then add("stary status " .. st .. " na postaci (powinien zniknac po wczytaniu)") end
    end
    if d then
        if #d.missingPassives > 0 then add("brak pasywek z progresji: " .. table.concat(d.missingPassives, ",")) end
        if #d.missingSpells > 0 then add("brak spelli z progresji: " .. table.concat(d.missingSpells, ",")) end
        if #d.extraPassives > 0 then add("pasywki AT spoza progresji: " .. table.concat(d.extraPassives, ",")) end
        if #d.extraSpells > 0 then add("spelle AT spoza progresji: " .. table.concat(d.extraSpells, ",")) end
        for key, c in pairs(d.choices or {}) do
            if #c.have ~= c.due then add(("wybor %s: %d z %d (%s)"):format(key, #c.have, c.due, table.concat(c.have, ","))) end
        end
        if d.pool and d.pool.expected and d.pool.max and d.pool.max ~= d.pool.expected then
            add(("pula Trikow maks. %s, oczekiwana %s (poziom %s + mody %s)"):format(tostring(d.pool.max), tostring(d.pool.expected),
                tostring(d.pool.fromLevel), tostring(d.pool.fromMods)))
        end
        if d.readable and (d.readable.passives == false or d.readable.spells == false) then add("pasywki/spelle nieczytelne z encji (VERIFY)") end
    end
    if info.classLevel >= 6 then
        if not U.HasPassive(char, O.FAST_HANDS) then add("poz. AT >= 6 bez FastHands (druga akcja dodatkowa)") end
        local _, bapMax = U.GetResource(char, C.VANILLA_RESOURCES.BonusActionPoint)
        if bapMax and bapMax < 2 then add(("poz. AT >= 6: akcje dodatkowe maks. %s (oczekiwane >= 2)"):format(tostring(bapMax))) end
    end
    local mv = info.movement
    if mv and tonumber(mv.max) and tonumber(mv.max) < O.MIN_MOVE then
        add(("ruch maks. %s m < %s m (rasa %s, Obciazenie %s, statusy ruchu %s)"):format(tostring(mv.max), tostring(O.MIN_MOVE),
            tostring(mv.race), tostring(mv.encumbrance), tostring(next(mv.statuses or {}) ~= nil)))
    end
    if mv and mv.encumbrance ~= "brak" then add("Obciazenie: " .. mv.encumbrance .. " (zuzycie ruchu x1,5 albo wiecej)") end
    if U.HasStatus(char, "AT_TEST_MISS") then add("status testowy AT_TEST_MISS na postaci (!at_force miss off)") end
    if info.classLevel >= 9 and not U.HasSpell(char, "AT_Teleporting") then
        add("poz. AT >= 9 bez AT_Teleporting w spellbooku (progresja AddSpells poz. 9; sync progresji / awans / respec)")
    end
    local vn = info.vanish
    if vn and vn.has and not U.InCombat(char) then add("AT_VANISHED poza walka (OnCombatEnded powinno go zdjac)") end
    if vn and vn.has and tonumber(vn.turns) and tonumber(vn.turns) > R.balance.VANISH_TURNS then
        add(("AT_VANISHED %s tur > VANISH_TURNS %s"):format(tostring(vn.turns), tostring(R.balance.VANISH_TURNS)))
    end
    local sp = info.skillPenalty
    if sp and not sp.passive then add("brak pasywki AT_Moc (twarda kara -1 skilli z rzutem nie dziala)") end
    if sp and sp.passive and sp.readable and #sp.fromMoc > 0 then
        local neg = false
        for _, d in ipairs(sp.fromMoc) do
            if tostring(d.info):find(tostring(sp.expected), 1, true) or tostring(d.params or ""):find(tostring(sp.expected), 1, true) then neg = true end
        end
        if not neg then add("boost RollBonus od AT_Moc bez wartosci " .. tostring(sp.expected) .. " w BoostInfo (VERIFY format)") end
    end
    if not U.InCombat(char) then
        for _, n in ipairs({"AT_BOW_FREE", "AT_GRAND_FINALE"}) do
            if U.HasStatus(char, n) then add(n .. " poza walka") end
        end
    end
    local sw = info.switches or {}
    if sw.aimedMode and sw.aimedMode ~= "remove" then add("Gwozdz: tryb resetu " .. tostring(sw.aimedMode) .. " (domyslnie remove)") end
    if sw.teleMode and sw.teleMode ~= "a" then add("Teleportujacy strzal: sposob " .. tostring(sw.teleMode) .. " (domyslnie a)") end
    if sw.shockFallback == true then add("Porazenie: zapasowy rzut Lua WLACZONY (!at_shock fallback off)") end
    return w
end

-- ---------------------------------------------------------------- zbieranie
function O.Character(char)
    local e = U.Entity(char)
    local hp, maxHp, tmp = U.HP(char)
    local tr, trMax = U.GetResource(char)
    local abil = {}
    pcall(function()
        local names = {"None", "Str", "Dex", "Con", "Int", "Wis", "Cha"}
        for i, n in ipairs(names) do abil[n] = plain(e.Stats.Abilities[i]) end
    end)
    local mine, other, hot = spells(char)
    local info = {
        guid = U.Guid(char), name = CL.Name(char), isAT = U.IsArrowTrickster(char), classLevel = U.GetClassLevel(char),
        characterLevel = U.CharacterLevel(char), osiLevel = plain(osi1("GetLevel", char)), classes = classes(char),
        hp = {hp = plain(hp), max = plain(maxHp), temp = plain(tmp)}, ac = plain((U.ArmorClass(char))), abilities = abil,
        tricks = {amount = plain(tr), max = plain(trMax)}, resources = O.Resources(char), movement = O.Movement(char, true),
        inCombat = U.InCombat(char), myTurn = U.IsMyTurn(char), turnState = copy(TC.Get(char)),
        passives = passives(char), spellsAT = mine, spellsOther = other, hotbar = hot, statuses = O.Statuses(char),
        vanish = O.Vanish(char), skillPenalty = O.SkillPenalty(char),
        layers = O.Layers(char), boosts = O.Boosts(char, "ActionResource|UnlockSpellVariant", O.MAX_BOOST_DUMP),
        weapons = {melee = weapon(char, "Melee Main Weapon"), offhand = weapon(char, "Melee Offhand Weapon"), ranged = weapon(char, C.SLOT_RANGED)},
        quick = {currentCost = plain(QT.CurrentCost(char)), armed = plain(QT.Armed(char))},
    }
    local d = nil
    if info.isAT then
        local ok, r = pcall(Sync.Diff, char)
        if ok then d = r info.sync = copy(r) else info.sync = "blad: " .. tostring(r) end
    end
    return info, d
end

local function seVersion()
    local ok, v = pcall(Ext.Utils.Version)
    return ok and v or "?"
end

function O.Collect(why)
    local chars, seen = {}, {}
    local list = {}
    local h = U.Host()
    if h then list[#list + 1] = h end
    for _, p in ipairs(U.PartyMembers()) do list[#list + 1] = p end
    local mods = modules()
    local allWarn = {}
    for _, p in ipairs(list) do
        local g = U.Guid(p)
        if g and not seen[g] and (U.IsArrowTrickster(p) or p == h) then
            seen[g] = true
            local ok, info, d = pcall(O.Character, p)
            if ok then
                info.switches = mods._switches
                info.warnings = info.isAT and warnings(p, d, info) or {"gospodarz nie jest Arrow Trickster"}
                info.switches = nil
                for _, s in ipairs(info.warnings) do allWarn[#allWarn + 1] = tostring(info.name) .. ": " .. s end
                chars[#chars + 1] = info
            else
                chars[#chars + 1] = {guid = g, error = tostring(info)}
                allWarn[#allWarn + 1] = tostring(g) .. ": blad zrzutu " .. tostring(info)
            end
        end
    end
    return {file = O.FILE, why = why, build = B.build, buildInfo = copy(B), seVersion = seVersion(), t = Ext.Utils.MonotonicTime(),
            host = h and U.Guid(h) or nil, characters = chars, modules = mods, modVars = modVars(), warnings = allWarn,
            balanceKeys = (function() local n = 0 for _ in pairs(R.balance or {}) do n = n + 1 end return n end)()}
end

function O.Write(why)
    local doc = O.Collect(why)
    local okJ, s = pcall(Ext.Json.Stringify, doc)
    if not okJ then
        Log.Error("obs: JSON nieudany:", s)
        return nil, doc
    end
    local ok, err = pcall(Ext.IO.SaveFile, O.FILE, s)
    for _, c in ipairs(doc.characters) do
        local mv = c.movement or {}
        Log.Info(("obs: %s AT %s (postac %s), HP %s/%s, Triki %s/%s, ruch %s/%s m (rasa %s, Obciazenie %s), ostrzezen %d"):format(
            tostring(c.name), tostring(c.classLevel), tostring(c.characterLevel), tostring((c.hp or {}).hp), tostring((c.hp or {}).max),
            tostring((c.tricks or {}).amount), tostring((c.tricks or {}).max), tostring(mv.cur), tostring(mv.max), tostring(mv.race),
            tostring(mv.encumbrance), #(c.warnings or {})))
        for _, w in ipairs(c.warnings or {}) do Log.Warn("obs: ostrzezenie:", w) end
    end
    Log.Info(("OBS zapisany: %d postaci, ostrzezen %d, plik %s%s"):format(#doc.characters, #doc.warnings, O.FILE,
        ok and "" or (" (ZAPIS NIEUDANY: " .. tostring(err) .. ")")))
    Log.Flush()
    return ok, doc
end

Events.Command("at_obs", function(...)
    local why = table.concat({...}, " ")
    local ok, err = xpcall(O.Write, debug.traceback, why ~= "" and why or "recznie")
    if not ok then
        Log.Error("obs: blad zrzutu:", tostring(err))
        Log.Flush()
        error(err, 0)
    end
end)

return O
