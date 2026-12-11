-- state: !at_obs (Tests/Obs.lua) zbiera zrzut bez bledu i bez zmian stanu (2026-12-11). Pola encji w grze: VERIFY w Obs.lua.
local U = Ext.Require("Core/Util.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local O = Ext.Require("Tests/Obs.lua")
local Br = Ext.Require("Mechanics/Bridge.lua")
local Events = Ext.Require("Core/Events.lua")

T.AddSync("state", {id = "ST.OBS.COLLECT", name = "!at_obs: zrzut zbiera postac AT, zasoby, ruch, statusy, moduly i serializuje sie do JSON",
    layer = "L1", needsAT = true, check = function(ctx)
    local okC, doc = pcall(O.Collect, "test")
    if not okC then return "FAIL", "bez bledu", tostring(doc) end
    local c = (doc.characters or {})[1] or {}
    local okJ = pcall(Ext.Json.Stringify, doc)
    local ok = okJ and c.isAT == true and type(c.resources) == "table" and type(c.movement) == "table" and type(c.statuses) == "table"
        and type(doc.modules) == "table" and type(doc.warnings) == "table" and doc.modules.Shield ~= nil
    return ok and "PASS" or "FAIL", "postac AT, JSON ok", ("postaci %d, isAT %s, JSON %s, ostrzezen %d"):format(#(doc.characters or {}),
        tostring(c.isAT), tostring(okJ), #(doc.warnings or {}))
end})

T.AddSync("state", {id = "ST.OBS.READONLY", name = "!at_obs nie zmienia Trikow ani statusow postaci", layer = "L1", needsAT = true, check = function(ctx)
    local a0 = U.GetResource(ctx.char)
    local s0 = U.ListATStatuses(ctx.char)
    pcall(O.Collect, "test")
    local a1 = U.GetResource(ctx.char)
    local s1 = U.ListATStatuses(ctx.char)
    local same = a0 == a1
    for k in pairs(s0) do if not s1[k] then same = false end end
    for k in pairs(s1) do if not s0[k] then same = false end end
    return same and "PASS" or "FAIL", "bez zmian", ("Triki %s -> %s"):format(tostring(a0), tostring(a1))
end})

T.AddSync("state", {id = "ST.OBS.BRIDGE", name = "most: at_obs na bialej liscie, zarejestrowany, bez zabronionych argumentow", layer = "L1", check = function()
    local spec = Br.WHITELIST.at_obs
    local ok = spec ~= nil and Events.HasCommand("at_obs") and Br.Allowed({id = "x", cmd = "at_obs", args = {}}, {}, Events.HasCommand) == true
    return ok and "PASS" or "FAIL", "na liscie i zarejestrowana", ("spec %s, komenda %s"):format(tostring(spec ~= nil), tostring(Events.HasCommand("at_obs")))
end})

T.AddSync("state", {id = "ST.OBS.MOVE", name = "O.Movement: zasob Movement, rasa, Obciazenie, statusy ruchu (pola obecne)", layer = "L1", needsAT = true,
    check = function(ctx)
    local m = O.Movement(ctx.char, true)
    local ok = type(m) == "table" and m.encumbrance ~= nil and type(m.statuses) == "table" and type(m.boosts) == "table"
    return ok and "PASS" or "FAIL", "tabela z polami", ("cur %s, max %s, Obciazenie %s"):format(tostring(m.cur), tostring(m.max), tostring(m.encumbrance))
end})

T.AddSync("state", {id = "ST.L6.REGISTERED", name = "przypadki L6 (Tests/Cases/LiveEngine.lua) zarejestrowane na poziomach live/combo", layer = "L1",
    check = function()
    local want = {live = {"L6.MOVE", "L6.AIMED_KILL", "L6.SHOCK", "L6.CORROSION", "L6.MAIM", "L6.CURTAIN", "L6.FASTHANDS", "L6.ACE_MISS"},
                  combo = {"L6.BOW_ZERO", "L6.ENCORE", "L6.OVATION", "L6.TELE"}}
    local miss = {}
    for tier, ids in pairs(want) do
        local have = U.SetOf(T.CaseIds(tier))
        for _, id in ipairs(ids) do if not have[id] then miss[#miss + 1] = tier .. ":" .. id end end
    end
    table.sort(miss)
    return #miss == 0 and "PASS" or "FAIL", "12 przypadkow", #miss == 0 and "wszystkie" or table.concat(miss, ",")
end})

T.AddSync("state", {id = "ST.L7.REGISTERED", name = "przypadki L7 (Tests/Cases/LiveL7.lua) zarejestrowane na swoich poziomach", layer = "L1",
    check = function()
    local want = {static = {"L7.DOT_GROUPS", "L7.AIMED_MOVE"}, state = {"L7.PENALTY", "L7.TELE_PROG"}, live = {"L7.VANISH", "L7.BRAVADO"}}
    local miss = {}
    for tier, ids in pairs(want) do
        local have = U.SetOf(T.CaseIds(tier))
        for _, id in ipairs(ids) do if not have[id] then miss[#miss + 1] = tier .. ":" .. id end end
    end
    table.sort(miss)
    return #miss == 0 and "PASS" or "FAIL", "6 przypadkow", #miss == 0 and "wszystkie" or table.concat(miss, ",")
end})

return true
