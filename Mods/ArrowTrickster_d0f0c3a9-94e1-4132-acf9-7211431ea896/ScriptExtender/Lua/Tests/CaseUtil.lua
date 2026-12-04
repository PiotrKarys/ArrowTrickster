-- Wspolne pomocniki przypadkow testowych (Tests/Cases/*Cases.lua): odczyt pol statow w pcall, sprawdzanie fragmentow,
-- poziomy wejscia z progresji. Bez mechanik i bez Osi. Ladowany przez Ext.Require przy ladowaniu plikow testow.
local PD = Ext.Require("Core/ProgressionData.lua")
local R = Ext.Require("Core/Registry.lua")

local K = {}

function K.s(v) return tostring(v) end
function K.yn(b) return b and "jest" or "brak" end
function K.join(t) return (t and #t > 0) and table.concat(t, ",") or "-" end

-- Pole statu w pcall. nil, false = brak wpisu; nil, true = pole nieczytelne (SE v33 oddaje funktory jako Array<...>:
-- takie pola pilnuje tools/check_mod.py). Tabele -> JSON.
function K.field(name, key)
    local st = Ext.Stats.Get(name)
    if st == nil then return nil, false end
    local ok, v = pcall(function() return st[key] end)
    if not ok then return nil, true end
    if type(v) == "table" or type(v) == "userdata" then
        local ok2, j = pcall(Ext.Json.Stringify, v)
        v = ok2 and j or tostring(v)
    end
    if type(v) == "string" and v:find("^Array<") then return nil, true end
    return v, true
end

function K.has(list, x)
    for _, v in ipairs(list or {}) do if v == x then return true end end
    return false
end

function K.empty(v)
    if v == nil then return true end
    local s = tostring(v):gsub("%s", "")
    return s == "" or s == "[]" or s == "{}" or s == "null"
end

function K.contains(v, needle) return v ~= nil and tostring(v):find(needle, 1, true) ~= nil end

-- Pole zawiera wszystkie fragmenty (parts), a zadnego z `absent`. Pole nieczytelne = SKIP (pilnuje check_mod).
function K.checkField(ctx, id, name, key, parts, absent)
    local v, ex = K.field(name, key)
    if not ex then return ctx:Check(id, name .. " istnieje", false, "istnieje", "brak") end
    if v == nil then return ctx:Skip(id, name .. "." .. key, "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)") end
    local miss = {}
    for _, p in ipairs(parts or {}) do
        if not tostring(v):find(p, 1, true) then miss[#miss + 1] = "brak " .. p end
    end
    for _, p in ipairs(absent or {}) do
        if tostring(v):find(p, 1, true) then miss[#miss + 1] = "jest " .. p end
    end
    local want = table.concat(parts or {}, " + ")
    if absent and #absent > 0 then want = want .. " bez " .. table.concat(absent, ", ") end
    return ctx:Check(id, name .. "." .. key, #miss == 0, want, #miss == 0 and "ok" or table.concat(miss, "; "))
end

-- Wpis istnieje w Ext.Stats.
function K.exists(ctx, id, name)
    return ctx:Check(id, name .. " istnieje", Ext.Stats.Get(name) ~= nil, "istnieje", Ext.Stats.Get(name) and "istnieje" or "brak")
end

-- Pasywka na poziomie (passivesAdded) / spell na poziomie (spells) w progresji.
function K.passiveAt(level, name) return K.has((PD.levels[level] or {}).passivesAdded, name) end
function K.spellAt(level, name) return K.has((PD.levels[level] or {}).spells, name) end

function K.sorted(list)
    local o = {}
    for _, v in ipairs(list or {}) do o[#o + 1] = v end
    table.sort(o)
    return table.concat(o, ",")
end

-- RNG z listy (cyklicznie)
function K.seq(list)
    local i = 0
    return function() i = i % #list + 1 return list[i] end
end

-- Model kosztu Migniecia (dane AT_STEP_USED_1 / AT_STEP_SHADOW_1; przeniesione z UmbralStep.lua, audyt E).
-- n = UmbralStep.Count(...): 0 = pierwsze uzycie (akcja dodatkowa), potem 2 Tricki bez akcji (w cieniu 1).
K.STEP_EXTRA_COST = 2
function K.StepNextCost(n, shadow)
    if (tonumber(n) or 0) < 1 then return {bap = 1, tricks = 0} end
    return {bap = 0, tricks = K.STEP_EXTRA_COST - (shadow and 1 or 0)}
end

-- Skoki Rozszczepionego (cele 2..5) z rejestru: wewnetrzne spelle AT_Split_Hop* (przeniesione z Splitting.lua, audyt E).
function K.SplitHops()
    local out = {}
    for name, sp in pairs(R.spells or {}) do
        if name:find("^AT_Split_Hop") and sp.wewnetrzny then out[#out + 1] = name end
    end
    table.sort(out)
    return out
end

-- Wariant -> zadanie (rejestr zadania_debuffow) dla skilla (AT_Lacerating / AT_Volley); przeniesione z Volley.VARIANTS (audyt E).
function K.RequestsBySkill(skill)
    local out = {}
    for name, z in pairs(R.debuffRequests or {}) do
        if z.skill == skill then out[z.wariant] = name end
    end
    return out
end

return K
