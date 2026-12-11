-- Atrapa BG3SE dla testow offline (tools/offline/run_tests.py). Swiat gry = tabela WORLD, zegar = CLOCK.
-- Nie jest czescia moda (nie trafia do paka). Odwzorowuje tylko API uzywane przez Lua moda.
CLOCK = 0
TIMERS = {}
LISTENERS = {}
COMMANDS = {}
OSI_CALLS = {}
LOGS = {}
MODVARS = {}
WORLD = {host = nil, chars = {}}
OSI_UNKNOWN = {}   -- audyt D8: Osi.X bez modelu i spoza listy OSI_NOOP (runner: FAIL atrapy)
LOCA = {}
SUBS = {}          -- audyt D8: Ext.Entity.Subscribe (FIRE_SUB wywoluje callbacki)
local REQ_CACHE = {}

local function lookupStat(name)
    local s = PY_STAT(name)
    if s == nil then return nil end
    return setmetatable({}, {__index = function(_, k)
        local v = s[k]
        if v == nil then return "" end
        return v
    end})
end

local function jsonEncode(v, seen)
    seen = seen or {}
    local t = type(v)
    if t == "nil" then return "null" end
    if t == "boolean" then return v and "true" or "false" end
    if t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return "null" end
        if math.type(v) == "integer" then return tostring(v) end
        return string.format("%.14g", v)
    end
    if t == "string" then return PY_JSON_STR(v) end
    if t ~= "table" then return PY_JSON_STR(tostring(v)) end
    if seen[v] then return "null" end
    seen[v] = true
    local n = #v
    local isArr = n > 0
    if isArr then
        for k in pairs(v) do if type(k) ~= "number" then isArr = false break end end
    end
    local parts = {}
    if isArr then
        for i = 1, n do parts[#parts + 1] = jsonEncode(v[i], seen) end
        seen[v] = nil
        return "[" .. table.concat(parts, ",") .. "]"
    end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local byStr = {}
    for k, x in pairs(v) do byStr[tostring(k)] = x end
    for _, k in ipairs(keys) do parts[#parts + 1] = PY_JSON_STR(k) .. ":" .. jsonEncode(byStr[k], seen) end
    seen[v] = nil
    return "{" .. table.concat(parts, ",") .. "}"
end

local function char(g)
    if g == nil then return nil end
    g = tostring(g)
    g = g:match("(%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x)$") or g
    return WORLD.chars[g]
end
W_CHAR = char

function W_ADD(g, opts)
    opts = opts or {}
    local c = {g = g, level = opts.level or 0, passives = {}, spells = {}, statuses = {}, res = {}, combat = opts.combat,
               abilities = opts.abilities or {10, 10, 16, 12, 10, 10, 16}, pos = opts.pos or {0, 0, 0}, enemy = opts.enemy,
               dead = false, hp = 50}
    for _, p in ipairs(opts.passives or {}) do c.passives[p] = true end
    WORLD.chars[g] = c
    return c
end

local function entity(g)
    local c = char(g)
    if c == nil then return nil end
    local statuses = {}
    for n, s in pairs(c.statuses) do statuses[#statuses + 1] = {StatusId = n, CauseGUID = s.src} end
    local names = {}
    for n in pairs(c.statuses) do names[#names + 1] = n end
    local spells = {}
    for sp in pairs(c.spells) do spells[#spells + 1] = {Id = {Prototype = sp}} end
    local passives = {}
    for p in pairs(c.passives) do passives[#passives + 1] = {Passive = {PassiveId = p}} end
    return {
        Classes = {Classes = c.level > 0 and {{ClassUUID = PY_CLASS_UUID, Level = c.level}} or {}},
        ActionResources = {Resources = c.res},
        Stats = {Abilities = c.abilities},
        Health = {Hp = c.hp, MaxHp = 50, TemporaryHp = 0},
        PassiveContainer = {Passives = passives},
        SpellBook = {Spells = spells},
        StatusContainer = {Statuses = names},
        ServerCharacter = {StatusManager = {Statuses = statuses}},
        Uuid = {EntityUuid = c.g},
        Replicate = function() end,
    }
end

local function osiCall(name, ...)
    OSI_CALLS[#OSI_CALLS + 1] = {name = name, args = {...}, t = CLOCK}
end

local OSI = {}
function OSI.GetHostCharacter() return WORLD.host end
function OSI.HasPassive(g, p) local c = char(g) return (c and c.passives[p]) and 1 or 0 end
function OSI.HasSpell(g, s) local c = char(g) return (c and c.spells[s]) and 1 or 0 end
function OSI.HasActiveStatus(g, s) local c = char(g) return (c and c.statuses[s]) and 1 or 0 end
function OSI.IsInCombat(g) local c = char(g) return (c and c.combat) and 1 or 0 end
function OSI.CombatGetGuidFor(g) local c = char(g) return c and c.combat or nil end
function OSI.IsDead(g) local c = char(g) return (c and c.dead) and 1 or 0 end
function OSI.IsEnemy(a, b) local c = char(b) return (c and c.enemy) and 1 or 0 end
function OSI.GetPosition(g) local c = char(g) if c then return c.pos[1], c.pos[2], c.pos[3] end return nil end
function OSI.GetDistanceTo(a, b)
    local x, y = char(a), char(b)
    if not (x and y) then return nil end
    return math.sqrt((x.pos[1] - y.pos[1]) ^ 2 + (x.pos[2] - y.pos[2]) ^ 2 + (x.pos[3] - y.pos[3]) ^ 2)
end
function OSI.GetStatusTurns(g, s)
    local c = char(g)
    local st = c and c.statuses[s]
    if not st then return nil end
    return st.turns
end
function OSI.ApplyStatus(g, s, dur, force, src)
    osiCall("ApplyStatus", g, s, dur, force, src)
    local c = char(g)
    if c == nil then return end
    local turns = (dur == nil or dur < 0) and -1 or math.floor((dur or 0) / 6 + 0.5)
    c.statuses[s] = {turns = turns, src = src and tostring(src) or nil, dur = dur}
    if WORLD.dispatchStatus then DISPATCH("StatusApplied", g, s, src, 0) end
end
function OSI.RemoveStatus(g, s)
    osiCall("RemoveStatus", g, s)
    local c = char(g)
    if c and c.statuses[s] then
        c.statuses[s] = nil
        if WORLD.dispatchStatus then DISPATCH("StatusRemoved", g, s, nil, 0) end
    end
end
OSI.DB_Players = {Get = function() return {{WORLD.host}} end}

-- Audyt D8: funkcje Osiris swiadomie bez modelu (polecenia bez wyniku albo zapytania, dla ktorych nil = "brak").
-- Kazda inna nieznana nazwa = blad atrapy (wpis "E" w LOGS i OSI_UNKNOWN), zeby test nie byl falszywie zielony.
OSI_NOOP = {}
for _, n in ipairs({"UseSpell", "UseSpellAtPosition", "TogglePassive", "ApplyDamage", "AddBoosts", "RemoveBoosts",
    "RequestDelete", "RequestDeleteTemporary", "SetRelationTemporaryHostile", "TeleportToPosition", "EnterCombat", "EndTurn",
    "SetHitpointsPercentage", "AddSpell", "RemoveSpell", "AddPassive", "Equip", "CreateAt", "GetEquippedItem",
    "GetItemByTemplateInInventory", "ResolveTranslatedString", "GetDisplayName", "IsInDialog", "SpeakerIsInDialog",
    "FindValidPosition", "GetRotation", "SteerTo", "IsInDangerousSurfaceFor", "EnterChasmProcessed", "PlayEffectAtPosition",
    "GetLevel", "GetRace", "GetActionResourceValuePersonal", "GetTemplate", "TemplateAddTo", "SetHitpoints", "HasActiveStatusWithGroup"}) do OSI_NOOP[n] = true end

Osi = setmetatable({}, {__index = function(_, name)
    if OSI[name] then return OSI[name] end
    if not OSI_NOOP[name] and not OSI_UNKNOWN[name] then
        OSI_UNKNOWN[name] = true
        LOGS[#LOGS + 1] = "E atrapa: Osi." .. tostring(name) .. " bez modelu (dodaj do OSI albo OSI_NOOP w prelude.lua)"
    end
    return function(...) osiCall(name, ...) return nil end
end})

-- Audyt D8: ModVars jak w SE: odczyt zwraca kopie (zmiana zagniezdzonej tabeli bez ponownego przypisania nie zostaje).
local function deepcopy(v)
    if type(v) ~= "table" then return v end
    local o = {}
    for k, x in pairs(v) do o[k] = deepcopy(x) end
    return o
end
local MODVARS_PROXY = setmetatable({}, {
    __index = function(_, k) return deepcopy(MODVARS[k]) end,
    __newindex = function(_, k, v) MODVARS[k] = deepcopy(v) end,
})

-- Audyt D8: wyzwalacz subskrypcji komponentu (testy): FIRE_SUB("ActionResources", guid) wola callbacki z encja.
function FIRE_SUB(component, g)
    local n = 0
    for _, s in pairs(SUBS) do
        if s.component == component and (s.entity == nil or s.entity == g) then
            s.fn(entity(g), component)
            n = n + 1
        end
    end
    return n
end

function DISPATCH(name, ...)
    for _, fn in ipairs(LISTENERS[name] or {}) do fn(...) end
end

Mods = {ArrowTrickster = {}}

Ext = {
    Require = function(path)
        if REQ_CACHE[path] ~= nil then return REQ_CACHE[path] end
        local src = PY_READ(path)
        if src == nil then error("Ext.Require: brak pliku " .. path) end
        local fn, err = load(src, "@" .. path)
        if not fn then error(err) end
        local v = fn()
        if v == nil then v = true end
        REQ_CACHE[path] = v
        return v
    end,
    Stats = {Get = lookupStat},
    StaticData = {Get = function() error("StaticData w atrapie niedostepne") end},
    Json = {Stringify = function(v) return jsonEncode(v) end, Parse = function(s) return PY_JSON_PARSE(s) end},
    Timer = {WaitFor = function(ms, fn)
        TIMERS[#TIMERS + 1] = {t = CLOCK + (tonumber(ms) or 0), fn = fn, seq = #TIMERS + 1}
        return #TIMERS
    end},
    Utils = {
        MonotonicTime = function() return CLOCK end,
        Version = function() return 33 end,
        IsOfflineMock = function() return true end,   -- tylko atrapa (testy: SKIP tego, czego offline nie ma)
        Print = function(...) LOGS[#LOGS + 1] = table.concat({...}, " ") end,
        PrintWarning = function(...) LOGS[#LOGS + 1] = "W " .. table.concat({...}, " ") end,
        PrintError = function(...) LOGS[#LOGS + 1] = "E " .. table.concat({...}, " ") end,
    },
    IO = {SaveFile = function(n, c) PY_SAVE(n, c) return true end, LoadFile = function(n) return PY_LOAD(n) end},
    Math = {Random = function(a, b) return math.random(a, b) end},
    -- 2026-12-10 (TurnSummary): podmiana tekstu uchwytu; LOCA[uchwyt] = tekst po UpdateTranslatedString
    Loca = {
        GetTranslatedString = function(h, fallback) return LOCA[h] or fallback or h end,
        UpdateTranslatedString = function(h, v) LOCA[h] = v return true end,
    },
    Entity = {
        Get = function(g) return entity(g) end,
        Subscribe = function(component, fn, ent)
            local id = #SUBS + 1
            local g = ent ~= nil and (type(ent) == "table" and ent.Uuid and ent.Uuid.EntityUuid or tostring(ent)) or nil
            SUBS[id] = {component = component, fn = fn, entity = g}
            return id
        end,
        Unsubscribe = function(id) SUBS[id] = nil return true end,
        GetAllEntitiesWithComponent = function()
            local out = {}
            for g in pairs(WORLD.chars) do out[#out + 1] = {Uuid = {EntityUuid = g}} end
            return out
        end,
    },
    Vars = {RegisterModVariable = function() end, GetModVariables = function() return MODVARS_PROXY end},
    Osiris = {RegisterListener = function(name, arity, when, fn)
        LISTENERS[name] = LISTENERS[name] or {}
        table.insert(LISTENERS[name], fn)
    end},
    RegisterConsoleCommand = function(name, fn) COMMANDS[name] = fn end,
    Events = {SessionLoaded = {Subscribe = function() end}},
    DumpExport = function() return "" end,
}

-- Uruchom timery do wyczerpania (zegar skacze do najblizszego). Limit iteracji = ochrona przed petla.
function PUMP(limit)
    limit = limit or 200000
    local n = 0
    while #TIMERS > 0 and n < limit do
        table.sort(TIMERS, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.seq < b.seq end)
        local tm = table.remove(TIMERS, 1)
        if tm.t > CLOCK then CLOCK = tm.t end
        local ok, err = pcall(tm.fn)
        if not ok then LOGS[#LOGS + 1] = "E timer: " .. tostring(err) end
        n = n + 1
    end
    return n
end
