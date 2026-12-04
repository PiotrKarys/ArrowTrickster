-- static/state: rdzen (P0). SE, rejestr, generowane pliki, stan w ModVars, manekin. Bez klasy i bez mechanik.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local P = Ext.Require("Core/ProgressionData.lua")
local B = Ext.Require("Core/BuildInfo.lua")
local Log = Ext.Require("Core/Log.lua")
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

-- Audyt D3: rozdzielacz StatusApplied/StatusRemoved (Core/Events.lua). Status vanilli nie trafia do mechanik (najwyzej do
-- diagnostyki Events.On, np. Tests/CombatLog.lua), status AT do swoich mechanik i do sluchaczy prefiksu AT_.
T.AddSync("static", {id = "S.CORE.STATUS_ROUTER", name = "rozdzielacz statusow: vanilla bez mechanik, AT_ do swoich", layer = "SE", check = function()
    local E = Events
    local van = E.StatusHandlers("StatusApplied", "BURNING")
    local pre = E.StatusHandlers("StatusApplied", "AT_" .. "ZZ_UNKNOWN")
    local hit = E.StatusHandlers("StatusApplied", "AT_DETO_HIT")
    local vreq = E.StatusHandlers("StatusApplied", "AT_VREQ_BLEED_BURN")
    local rem = E.StatusHandlers("StatusRemoved", "AT_BLEEDING_II")
    local ok = van <= 1 and hit > pre and vreq > pre and rem >= 3
    return ok and "PASS" or "FAIL", "vanilla <= 1, AT_DETO_HIT/AT_VREQ > prefiks, zdjecie DoT >= 3 (DebuffRoll, Audience, Detonator)",
        ("vanilla %d, prefiks %d, DETO_HIT %d, VREQ %d, zdjecie %d"):format(van, pre, hit, vreq, rem)
end})

-- Audyt D5: wydanie bez diagnostyki. Pak deweloperski: release = false i Log wlaczony; Log.SetEnabled(false) wycisza
-- Info/Warn/File (zero wpisow w buforze), po tescie stan przywrocony. build.ps1 -Release ustawia release = true w paku.
T.AddSync("static", {id = "S.CORE.RELEASE_GATE", name = "diagnostyka odlaczalna (release, Log.Enabled)", layer = "SE", check = function()
    local was = Log.Enabled()
    local n0 = Log.Mark()
    Log.SetEnabled(false)
    local off = Log.Enabled() == false
    Log.Info("[AT] test bramki D5 (nie powinno sie zapisac)")
    local n1 = Log.Mark()
    Log.SetEnabled(was)
    local ok = B.release == false and was == true and off and Log.Enabled() == was and n0 == n1
    return ok and "PASS" or "FAIL", "release = false, Log wlaczony, wylaczony nie pisze",
        ("release %s, Log %s, po wylaczeniu %s, wpisy %s -> %s"):format(tostring(B.release), tostring(was), tostring(off), tostring(n0), tostring(n1))
end})

T.Add("state", {id = "ST.DUMMY.SPAWN", name = "manekin powstaje", layer = "SE", run = function(ctx, done)
    ctx:Dummies(1, function(list, why)
        -- atrapa offline nie tworzy manekinow (Osi.CreateAt bez modelu): SKIP zamiast znanego FAIL (audyt D8)
        local offline = Ext.Utils.IsOfflineMock ~= nil and Ext.Utils.IsOfflineMock()
        if list == nil and offline then
            ctx:Skip("ST.DUMMY.SPAWN", "manekin powstaje", "atrapa offline: brak Osi.CreateAt")
            return done()
        end
        ctx:Check("ST.DUMMY.SPAWN", "manekin powstaje", list ~= nil, "1 manekin", list and list[1] or "brak", why)
        if list then
            local _, maxHp = U.HP(list[1])
            ctx:Check("ST.DUMMY.HP", "manekin ma wysokie HP", maxHp ~= nil and maxHp >= 100, ">= 100", tostring(maxHp), "IncreaseMaxHP(500) (VERIFY)")
        end
        done()
    end)
end})

return true
