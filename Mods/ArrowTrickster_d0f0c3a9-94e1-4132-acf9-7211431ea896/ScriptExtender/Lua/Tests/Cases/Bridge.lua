-- static: most plikowy (build 0). Czyste funkcje (Parse, Allowed, TrimDone) i biala lista; bez plikow i bez gry.
local Events = Ext.Require("Core/Events.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local B = Ext.Require("Mechanics/Bridge.lua")

T.AddSync("static", {id = "S.BRIDGE.WHITELIST_REGISTERED", name = "most: kazda komenda z bialej listy istnieje", layer = "SE", check = function()
    local miss = {}
    for name in pairs(B.WHITELIST) do
        if not Events.HasCommand(name) then miss[#miss + 1] = name end
    end
    table.sort(miss)
    return #miss == 0 and "PASS" or "FAIL", "wszystkie zarejestrowane", #miss == 0 and "ok" or ("brak: " .. table.concat(miss, ","))
end})

T.AddSync("static", {id = "S.BRIDGE.NO_SYNC_APPLY", name = "most: at_sync apply zablokowane", layer = "SE", check = function()
    local ok, why = B.Allowed({id = "t1", cmd = "at_sync", args = {"apply"}}, {}, Events.HasCommand)
    if B.WHITELIST.at_sync == nil then   -- P0: at_sync jeszcze nie istnieje (wraca w P1 jako suchy przebieg, D7)
        return (not ok) and "PASS" or "FAIL", "apply odrzucone (at_sync poza lista)", tostring(ok) .. " " .. tostring(why)
    end
    local ok2 = B.Allowed({id = "t2", cmd = "at_sync", args = {}}, {}, Events.HasCommand)
    return (not ok and ok2) and "PASS" or "FAIL", "apply odrzucone, dry-run dozwolony", tostring(ok) .. "/" .. tostring(ok2) .. " " .. tostring(why)
end})

T.AddSync("static", {id = "S.BRIDGE.BRIDGE_ONLY_STATUS", name = "most: at_bridge tylko status", layer = "SE", check = function()
    local on = B.Allowed({id = "t3", cmd = "at_bridge", args = {"on"}}, {}, Events.HasCommand)
    local off = B.Allowed({id = "t4", cmd = "at_bridge", args = {"off"}}, {}, Events.HasCommand)
    local stt = B.Allowed({id = "t5", cmd = "at_bridge", args = {"status"}}, {}, Events.HasCommand)
    return (not on and not off and stt) and "PASS" or "FAIL", "on/off odrzucone, status dozwolony",
        ("on=%s off=%s status=%s"):format(tostring(on), tostring(off), tostring(stt))
end})

T.AddSync("static", {id = "S.BRIDGE.UNKNOWN_AND_DUP", name = "most: nieznana komenda i powtorka id", layer = "SE", check = function()
    local u, whyU = B.Allowed({id = "t6", cmd = "at_nope", args = {}}, {}, Events.HasCommand)
    local d, whyD = B.Allowed({id = "t7", cmd = "at_test", args = {}}, {t7 = true}, Events.HasCommand)
    return (not u and not d and whyD == "powtorka id") and "PASS" or "FAIL", "obie odrzucone",
        tostring(whyU) .. " | " .. tostring(whyD)
end})

T.AddSync("static", {id = "S.BRIDGE.PARSE", name = "most: parsowanie pliku komend", layer = "SE", check = function()
    local good = B.Parse('{"id":"a-1","cmd":"at_test","args":["static"]}')
    local badJ = B.Parse("{nie json")
    local badA = B.Parse('{"id":"a-2","cmd":"at_test","args":["x; rm"]}')
    local badC = B.Parse('{"id":"a-3","cmd":"print(1)"}')
    local ok = good ~= nil and good.cmd == "at_test" and good.args[1] == "static" and badJ == nil and badA == nil and badC == nil
    return ok and "PASS" or "FAIL", "1 poprawna, 3 odrzucone", ("good=%s badJ=%s badA=%s badC=%s"):format(
        tostring(good ~= nil), tostring(badJ), tostring(badA), tostring(badC))
end})

T.AddSync("static", {id = "S.BRIDGE.DONE_TRIM", name = "most: AT_CmdDone przycinany do 500", layer = "SE", check = function()
    local list = {}
    for i = 1, 520 do list[i] = "id" .. i end
    local t = B.TrimDone(list, B.DONE_MAX)
    local ok = #t == 500 and t[1] == "id21" and t[500] == "id520"
    return ok and "PASS" or "FAIL", "500 (id21..id520)", #t .. " (" .. tostring(t[1]) .. ".." .. tostring(t[#t]) .. ")"
end})

return true
