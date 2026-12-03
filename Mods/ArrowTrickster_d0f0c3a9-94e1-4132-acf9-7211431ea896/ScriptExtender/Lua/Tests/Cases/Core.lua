-- static/state: rdzen (P0). SE, rejestr, generowane pliki, stan w ModVars, manekin. Bez klasy i bez mechanik.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local P = Ext.Require("Core/ProgressionData.lua")
local B = Ext.Require("Core/BuildInfo.lua")
local Events = Ext.Require("Core/Events.lua")
local T = Ext.Require("Tests/TestRunner.lua")

T.AddSync("static", {id = "S.SE.VERSION", name = "wersja BG3SE", layer = "SE", check = function()
    local ok, v = pcall(Ext.Utils.Version)
    if not ok then return "SKIP", ">= 33", "?", "Ext.Utils.Version niedostepne (VERIFY)" end
    return (v >= 33) and "PASS" or "FAIL", ">= 33 (Config.json RequiredVersion)", v
end})

T.AddSync("static", {id = "S.CORE.BUILDINFO", name = "BuildInfo wygenerowany", layer = "SE", check = function()
    local ok = type(B.build) == "string" and #B.build > 0 and type(B.seRequiredVersion) == "number"
    return ok and "PASS" or "FAIL", "build + seRequiredVersion", tostring(B.build) .. " / " .. tostring(B.seRequiredVersion)
end})

T.AddSync("static", {id = "S.CORE.REGISTRY_SCHEMA", name = "rejestr v2 (schemat)", layer = "SE", check = function()
    local ok = R.schema == 2 and type(R.spells) == "table" and type(R.passives) == "table" and type(R.lists) == "table"
    return ok and "PASS" or "FAIL", "schema 2, spells/passives/lists", "schema " .. tostring(R.schema)
end})

T.AddSync("static", {id = "S.CORE.PROGRESSIONDATA", name = "ProgressionData wygenerowany", layer = "SE", check = function()
    local ok = type(P.levels) == "table" and type(P.multiclass) == "table"
    return ok and "PASS" or "FAIL", "levels + multiclass", ok and "ok" or "brak tabel"
end})

T.AddSync("static", {id = "S.CORE.EVENTS", name = "zdarzenia Osiris w tabeli Events", layer = "SE", check = function()
    local miss = {}
    for _, n in ipairs({"LevelGameplayStarted", "TurnStarted", "TurnEnded", "UsingSpellOnTarget", "CombatRoundStarted"}) do
        if not Events.Known(n) then miss[#miss + 1] = n end
    end
    return #miss == 0 and "PASS" or "FAIL", "znane", #miss == 0 and "ok" or table.concat(miss, ",")
end})

-- Kazda nazwa z rejestru istnieje w Ext.Stats (spelle z wariantami, pasywki, statusy, spelle probne)
T.Add("static", {id = "S.REG.EXISTS", name = "nazwy z rejestru istnieja w Ext.Stats", layer = "DATA", run = function(ctx, done)
    local n = 0
    local function chk(kind, name)
        n = n + 1
        ctx:Check("S.REG.EXISTS." .. name, kind .. " " .. name, Ext.Stats.Get(name) ~= nil, "istnieje", Ext.Stats.Get(name) and "istnieje" or "brak")
    end
    for name, s in pairs(R.spells) do
        chk("spell", name)
        for _, v in ipairs(s.warianty or {}) do chk("wariant", v) end
    end
    for name in pairs(R.passives) do chk("pasywka", name) end
    for name in pairs(R.statuses or {}) do chk("status", name) end
    for _, name in ipairs((R.probe or {}).spells or {}) do chk("proba", name) end
    if n == 0 then ctx:Skip("S.REG.EXISTS", "rejestr pusty", "P0: brak wpisow") end
    done()
end})

T.Add("state", {id = "ST.CORE.MODVARS", name = "stan w ModVars AT_State: zapis i odczyt", layer = "SE", run = function(ctx, done)
    local key = "Test_P0"   -- PVGet/PVSet dodaja prefiks C.PV_PREFIX sami
    local before = U.PVGet(key)
    U.PVSet(key, 42)
    local got = U.PVGet(key)
    U.PVSet(key, before)
    ctx:Check("ST.CORE.MODVARS", "PVSet/PVGet", got == 42, 42, tostring(got))
    done()
end})

T.Add("state", {id = "ST.DUMMY.SPAWN", name = "manekin powstaje", layer = "SE", run = function(ctx, done)
    ctx:Dummies(1, function(list, why)
        ctx:Check("ST.DUMMY.SPAWN", "manekin powstaje", list ~= nil, "1 manekin", list and list[1] or "brak", why)
        if list then
            local _, maxHp = U.HP(list[1])
            ctx:Check("ST.DUMMY.HP", "manekin ma wysokie HP", maxHp ~= nil and maxHp >= 100, ">= 100", tostring(maxHp), "IncreaseMaxHP(500) (VERIFY)")
        end
        done()
    end)
end})

return true
