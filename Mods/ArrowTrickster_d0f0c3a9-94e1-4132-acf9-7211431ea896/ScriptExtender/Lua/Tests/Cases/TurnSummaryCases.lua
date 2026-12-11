-- Podsumowanie tury (Mechanics/TurnSummary.lua, decyzja autora 2026-12-10): funkcje czyste (state) i dane statusu (static).
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TS = Ext.Require("Mechanics/TurnSummary.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local s = K.s

T.AddSync("state", {id = "ST.SUMMARY.ACCOUNT", name = "Podsumowanie: spadek = wydane, wzrost = odzyskane, przyciecie maksimum to nie wydatek", layer = "L3", check = function()
    local a = TS.NewAcc(10, 12)
    TS.Account(a, 7, 12)    -- wydane 3
    TS.Account(a, 9, 12)    -- odzyskane 2
    TS.Account(a, 9, 12)    -- bez zmian
    TS.Account(a, 8, 11)    -- maksimum -1, zasob -1: nie wydatek
    TS.Account(a, 4, 11)    -- wydane 4
    TS.Account(a, nil, nil) -- brak odczytu: bez zmian
    local ok = a.spent == 7 and a.gained == 2 and a.amount == 4
    return ok and "PASS" or "FAIL", "wydane 7, odzyskane 2, zasob 4", "wydane " .. s(a.spent) .. ", odzyskane " .. s(a.gained) .. ", zasob " .. s(a.amount)
end})

T.AddSync("state", {id = "ST.SUMMARY.RHYTHM", name = "Podsumowanie: Rytm na koniec tury i najdluzszy ciag", layer = "L3", check = function()
    local a = TS.NewAcc(5)
    for _, v in ipairs({1, 2, 3, 0, 1}) do TS.Rhythm(a, v) end
    local ok = a.show == 1 and a.best == 3
    return ok and "PASS" or "FAIL", "Rytm 1, najdluzszy 3", "Rytm " .. s(a.show) .. ", najdluzszy " .. s(a.best)
end})

T.AddSync("state", {id = "ST.SUMMARY.TEMPO", name = "Podsumowanie: prognoza Tempa = Tempo.Gain (nie 1. tura), bez pasywki brak", layer = "L3", check = function()
    local zero, some, atk, none = TS.Prognosis(true, 0, false), TS.Prognosis(true, 3, false), TS.Prognosis(true, 0, true), TS.Prognosis(false, 0, false)
    local ok = zero == Tempo.GAIN.zero and some == Tempo.GAIN.some and atk == 0 and none == nil
    return ok and "PASS" or "FAIL", "pusto " .. s(Tempo.GAIN.zero) .. ", reszta " .. s(Tempo.GAIN.some) .. ", atak 0, bez pasywki nil",
        s(zero) .. ", " .. s(some) .. ", " .. s(atk) .. ", " .. s(none)
end})

T.AddSync("state", {id = "ST.SUMMARY.FORMAT", name = "Podsumowanie: szablon [1]..[5], brak Tempa = '-'", layer = "L3", check = function()
    local a = {spent = 7, gained = 2, show = 1, best = 3}
    local t1 = TS.Format("S[1] G[2] R[3] B[4] T[5]", a, 2)
    local t2 = TS.Format("T[5] [9]", a, nil)
    local t3 = TS.Format(nil, a, 0)
    local ok = t1 == "S7 G2 R1 B3 T2" and t2 == "T- ?" and t3:find("+0", 1, true) ~= nil
    return ok and "PASS" or "FAIL", "S7 G2 R1 B3 T2 | T- ? | zapas z +0", t1 .. " | " .. t2 .. " | " .. t3
end})

T.AddSync("static", {id = "S.SUMMARY.STATUS", name = "Podsumowanie: status AT_TURN_SUMMARY widoczny w dzienniku (bez DisableCombatlog)", layer = "L1", check = function()
    local flags = K.field(TS.STATUS, "StatusPropertyFlags")
    local name = K.field(TS.STATUS, "DisplayName")
    flags = type(flags) == "string" and flags or s(flags)
    local ok = name ~= nil and not flags:find("DisableCombatlog", 1, true) and not flags:find("DisableOverhead", 1, true)
    return ok and "PASS" or "FAIL", "jest, bez DisableCombatlog/DisableOverhead", K.yn(name ~= nil) .. ", flagi " .. flags
end})

-- Wielki final: bis (darmowy Prestiz po ostatnim darmowym uzyciu; decyzja autora 2026-12-10)
local GF = Ext.Require("Mechanics/GrandFinale.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

T.AddSync("state", {id = "ST.FINALE.ENCORE_DUE", name = "Wielki final: bis po ostatnim darmowym uzyciu, raz, tylko w finale", layer = "L3", check = function()
    local F = TC.FINALE_FREE
    local before = GF.EncoreDue({finale = true, quick = F - 1, finaleAt = 0}, false)
    local at = GF.EncoreDue({finale = true, quick = F, finaleAt = 0}, false)
    local shifted = GF.EncoreDue({finale = true, quick = F + 1, finaleAt = 2}, false)   -- uzycia sprzed finalu sie nie licza
    local done = GF.EncoreDue({finale = true, quick = F + 2, finaleAt = 0}, true)
    local nofin = GF.EncoreDue({finale = false, quick = 9, finaleAt = 0}, false)
    local ok = not before and at and not shifted and not done and not nofin
    return ok and "PASS" or "FAIL", "false,true,false,false,false", s(before) .. "," .. s(at) .. "," .. s(shifted) .. "," .. s(done) .. "," .. s(nofin)
end})

T.AddSync("state", {id = "ST.FINALE.ENCORE_PICK", name = "Wielki final: cel bisu tylko gotowy do detonacji; najwiecej efektow, remis blizszy; brak gotowego = brak", layer = "L3", check = function()
    local p1 = Deto.PickEncore({{g = "a", n = 2, d = 5, ready = true}, {g = "b", n = 4, d = 9, ready = true}, {g = "c", n = 4, d = 3, ready = true}})
    local p2 = Deto.PickEncore({{g = "a", n = 1, d = 1, ready = false}})
    local p3 = Deto.PickEncore({})
    local p4 = Deto.PickEncore({{g = "x", n = 2, d = 1, ready = false}, {g = "y", n = 3, d = 8, ready = true}})   -- blizszy ma 2 rodziny: pominiety
    local p5 = Deto.PickEncore({{g = "z", n = 5, d = 1}})   -- brak pola ready = nie gotowy
    local ok = p1 and p1.g == "c" and p2 == nil and p3 == nil and p4 and p4.g == "y" and p5 == nil
    return ok and "PASS" or "FAIL", "c, nil, nil, y, nil", s(p1 and p1.g) .. ", " .. s(p2) .. ", " .. s(p3) .. ", " .. s(p4 and p4.g) .. ", " .. s(p5)
end})
