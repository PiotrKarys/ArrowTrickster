-- Teleportujacy strzal (Mechanics/Teleporting.lua, OWNS: Teleporting; pakiet C, decyzje autora 2026-12-10).
-- static: dane spella (typ, koszt, raz na walke, zasieg i ST z balansu, flagi Abort*, SpellAutoResolveOnAlly, rozmiar, brak obrazen),
-- rejestr (nieprzyznany, bez wariantow, listy Szybkich sztuczek / Uklonu), progresja (spell NIE jest nadawany), statusy techniczne, nowe MEI.
-- state: funkcje czyste (Accept, okna, Derive/LooksOriginal przelacznika sposobow, WithDC) i przebieg zdarzen na atrapie IO
-- (ladowanie, cofniecie w sposobie C, punkt w sposobie B, siatka przepasci, obce spelle ignorowane); zero zapisu do Ext.Stats i Osiris.
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local PD = Ext.Require("Core/ProgressionData.lua")
local Events = Ext.Require("Core/Events.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TL = Ext.Require("Mechanics/Teleporting.lua")
local Bridge = Ext.Require("Mechanics/Bridge.lua")

local s = K.s
local SP = "AT_Teleporting"

-- ---------------------------------------------------------------- static
T.Add("static", {id = "S.TELE.DATA", name = "Teleportujacy strzal: dane (typ, koszt, raz na walke, zasieg, ST, flagi Abort*, U6, rozmiar, bez obrazen)", layer = "DATA", run = function(ctx, done)
    local I = "S.TELE.DATA."
    K.exists(ctx, I .. "EXISTS", SP)
    local function eq(id, key, want)
        local v, ex = K.field(SP, key)
        if not ex then return ctx:Check(id, SP .. "." .. key, false, want, "brak wpisu") end
        if v == nil then return ctx:Skip(id, SP .. "." .. key, "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)") end
        return ctx:Check(id, SP .. "." .. key .. " = " .. want, tostring(v) == want, want, s(v))
    end
    eq(I .. "TYPE", "SpellType", "Teleportation")
    eq(I .. "COOLDOWN", "Cooldown", "OncePerCombat")
    eq(I .. "AREA", "AreaRadius", tostring(R.balance.TELE_AREA))
    eq(I .. "RANGE", "TargetRadius", "RangedMainWeaponRange")
    eq(I .. "SELF", "TeleportSelf", "No")
    eq(I .. "COST", "UseCosts", "ActionPoint:1;AT_Tricks:" .. R.balance.COST_TELEPORTING)
    local icon = K.field(SP, "Icon")
    ctx:Check(I .. "ICON", "ikona Teleporting z atlasu AT_Icon", tostring(icon):match("^AT_Icon_(.+)$") == "Teleporting", "AT_Icon + Teleporting", s(icon))
    K.checkField(ctx, I .. "ROLL", SP, "OriginSpellRoll",
        {"SpellAutoResolveOnAlly(Ability.Charisma," .. R.balance.TELE_SAVE_DC_BASE .. "+context.Source.ProficiencyBonus+GetModifier(context.Source.Charisma),true)"})
    local roll = K.field(SP, "OriginSpellRoll")
    if roll ~= nil then
        ctx:Check(I .. "U6", "OriginSpellRoll bez golego SavingThrow( (sojusznik bez okna rzutu)", not tostring(roll):find("[^%w]SavingThrow%(") and not tostring(roll):find("^SavingThrow%("), "brak", s(roll))
    end
    K.checkField(ctx, I .. "FLAGS", SP, "SpellFlags", {"AbortOnSpellRollFail", "AbortOnSecondarySpellRollFail", "CannotTargetItems", "HasHighGroundRangeExtension"})
    local itp = K.field(SP, "IgnoreTeleport")
    ctx:Check(I .. "NO_B", "IgnoreTeleport nie jest ustawione w danych (sposob B tylko z Lua)", itp == nil or tostring(itp) == "No" or tostring(itp) == "", "brak / No", s(itp))
    K.checkField(ctx, I .. "ORIGIN_COND", SP, "OriginTargetConditions",
        {"TargetSizeEqualOrSmaller(Size.Medium)", "(Enemy() or Ally())", "Tagged('PLAYABLE')", "not Tagged('BLOCK_RESURRECTION')", "not Self()", "Character()"})
    K.checkField(ctx, I .. "POINT_COND", SP, "TargetConditions", {"CanStand('')", "not Character()", "not Surface('SurfaceChasm')"})
    K.checkField(ctx, I .. "RESURRECT", SP, "OriginSpellProperties",
        {"ApplyStatus(AT_TELE_LIVE", "RegainHitPoints(1)", "Resurrect(100,1)", "ApplyStatus(RESURRECTING,100,1)", "IF(not HasStatus('AT_TELE_LIVE'))"})
    K.checkField(ctx, I .. "MARKERS", SP, "OriginSpellFail", {"ApplyStatus(AT_TELE_RESIST"})
    for _, k in ipairs({"SpellProperties", "SpellSuccess", "SpellFail", "OriginSpellProperties", "OriginSpellSuccess", "OriginSpellFail"}) do
        local v = K.field(SP, k)
        if v ~= nil then
            ctx:Check(I .. "NO_DAMAGE." .. k, k .. " bez obrazen i leczenia", not tostring(v):find("DealDamage") and not tostring(v):find("HealAmount"), "brak", s(v))
        end
    end
    for _, key in ipairs({"DisplayName", "Description"}) do
        local v = K.field(SP, key)
        if v ~= nil then ctx:Check(I .. "LOCA." .. key, key .. " z uchwytem loca (wersja ;N opcjonalna: gra zwraca sam uchwyt)", tostring(v):match("^h[%x]+g[%x]+g[%x]+g[%x]+g[%x]+;?%d*$") ~= nil, "uchwyt", s(v)) end
    end
    for _, fx in ipairs({"PrepareEffect", "CastEffect", "PositionEffect", "DisappearEffect"}) do
        local v = K.field(SP, fx)
        if v ~= nil then
            local old = {["2908cce7-75fc-4974-a288-0838dd77b435"] = true, ["51159429-494a-43d7-ba48-89dbe6aa5f93"] = true,
                ["85f0abae-ef16-4d90-bd70-54db7c3d65a5"] = true, ["ab17058d-c01c-45d2-881a-a8f0618b8bfc"] = true}
            ctx:Check(I .. "FX." .. fx, fx .. ": nowe MEI (nie AT_Mark_*/AT_Door_*)", tostring(v):match("^%x+%-%x+%-%x+%-%x+%-%x+$") ~= nil and not old[tostring(v)], "nowy UUID", s(v))
        end
    end
    for _, st in ipairs({TL.LIVE, TL.RESIST, TL.GO}) do
        K.exists(ctx, I .. "STATUS." .. st, st)
        for _, k in ipairs({"Boosts", "OnApplyFunctors", "OnRemoveFunctors", "TickFunctors"}) do
            local v = K.field(st, k)
            if v ~= nil then ctx:Check(I .. "STATUS_NO_LOGIC." .. st .. "." .. k, st .. "." .. k .. " puste (znacznik)", K.empty(v), "puste", s(v)) end
        end
        K.checkField(ctx, I .. "STATUS_FLAGS." .. st, st, "StatusPropertyFlags", {"DisableCombatlog", "DisableOverhead", "DisablePortraitIndicator", "IgnoreResting"})
    end
    -- napisy wyniku w dzienniku walki (M.Say): statusy z nazwa, widoczne w dzienniku (bez DisableCombatlog), bez logiki
    for key, st in pairs(TL.TXT) do
        K.exists(ctx, I .. "TXT." .. key, st)
        local dn = K.field(st, "DisplayName")
        if dn ~= nil then ctx:Check(I .. "TXT_NAME." .. key, st .. ".DisplayName z uchwytem loca", tostring(dn):match("^h[%x]+g[%x]+g[%x]+g[%x]+g[%x]+;?%d*$") ~= nil, "uchwyt", s(dn)) end
        local fl = K.field(st, "StatusPropertyFlags")
        if fl ~= nil then ctx:Check(I .. "TXT_LOG." .. key, st .. " widoczny w dzienniku walki (bez DisableCombatlog)", not tostring(fl):find("DisableCombatlog"), "bez DisableCombatlog", s(fl)) end
        for _, k in ipairs({"Boosts", "OnApplyFunctors", "OnRemoveFunctors", "TickFunctors"}) do
            local v = K.field(st, k)
            if v ~= nil then ctx:Check(I .. "TXT_NO_LOGIC." .. st .. "." .. k, st .. "." .. k .. " puste", K.empty(v), "puste", s(v)) end
        end
    end
    done()
end})

T.AddSync("static", {id = "S.TELE.REG", name = "Teleportujacy strzal: rejestr (jeden spell, przyznany, akcja + Triki, raz na walke, Showman TELEPORT, listy)", layer = "L2", check = function()
    local sp = R.spells[SP]
    local bad = {}
    if sp == nil then return "FAIL", "AT_Teleporting w rejestrze", "brak" end
    if #(sp.warianty or {}) ~= 0 then bad[#bad + 1] = "ma warianty" end
    if sp.nieprzyznany then bad[#bad + 1] = "oznaczony nieprzyznany (od R3 nadawany na poz. 9)" end
    if sp.raz_na_walke ~= true or sp.raz_na_ture then bad[#bad + 1] = "raz na walke" end
    if sp.kosztuje_akcje ~= true then bad[#bad + 1] = "kosztuje_akcje" end
    if tonumber(sp.koszt_trikow) ~= R.balance.COST_TELEPORTING then bad[#bad + 1] = "koszt_trikow " .. s(sp.koszt_trikow) end
    if sp.grupa_showmana ~= "TELEPORT" then bad[#bad + 1] = "grupa Showmana " .. s(sp.grupa_showmana) end
    if sp.zadaje_obrazenia or sp.ma_rzut_na_trafienie then bad[#bad + 1] = "obrazenia / rzut na trafienie" end
    for _, l in ipairs({"QUICK", "QUICK_T" .. R.balance.COST_TELEPORTING, "TRICKS", "ONCE"}) do
        if l ~= "ONCE" and not K.has(R.lists[l], SP) then bad[#bad + 1] = "brak na liscie " .. l end
    end
    if K.has(R.lists.DMG, SP) then bad[#bad + 1] = "na liscie DMG" end
    if K.has(R.lists.ACE, SP) then bad[#bad + 1] = "na liscie ACE" end
    return #bad == 0 and "PASS" or "FAIL", "jeden spell, przyznany, akcja + " .. R.balance.COST_TELEPORTING .. " Triki, raz na walke, TELEPORT", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("static", {id = "S.TELE.GRANTED", name = "Teleportujacy strzal: progresja nadaje go na poziomie z rejestru (poz. 9, rekomendacja nocna R3)", layer = "L2", check = function()
    local where, want = {}, "poz. " .. s((R.spells[SP] or {}).poziom)
    for lv, row in pairs(PD.levels) do
        if K.has(row.spells, SP) or K.has(row.passivesAdded, SP) then where[#where + 1] = "poz. " .. lv end
    end
    for i, row in ipairs(PD.multiclass or {}) do
        if K.has(row.spells, SP) then where[#where + 1] = "multiclass " .. i end
    end
    return #where == 1 and where[1] == want and "PASS" or "FAIL", want, table.concat(where, ",")
end})

T.AddSync("static", {id = "S.TELE.MODULE", name = "Teleportujacy strzal: stale modulu z balansu, zdarzenia Osiris i komenda mostu", layer = "L2", check = function()
    local bad = {}
    if TL.AREA ~= R.balance.TELE_AREA + 0.0 then bad[#bad + 1] = "AREA " .. s(TL.AREA) end
    if TL.DC_BASE ~= R.balance.TELE_SAVE_DC_BASE then bad[#bad + 1] = "DC_BASE " .. s(TL.DC_BASE) end
    for _, e in ipairs({"Teleported", "EnteredChasm", "Resurrected", "UsingSpellAtPosition"}) do
        if not Events.Known(e) then bad[#bad + 1] = "zdarzenie " .. e .. " spoza tabeli OSIRIS" end
    end
    if not Events.HasCommand("at_tele") then bad[#bad + 1] = "brak komendy at_tele" end
    if not (Bridge and Bridge.WHITELIST and Bridge.WHITELIST.at_tele) then bad[#bad + 1] = "at_tele poza biala lista mostu" end
    return #bad == 0 and "PASS" or "FAIL", "stale z balansu, zdarzenia, at_tele", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

-- ---------------------------------------------------------------- state
local function spy()
    local io, calls = {}, {}
    local function rec(name, ret)
        io[name] = function(...) calls[#calls + 1] = {name, ...} if type(ret) == "function" then return ret(...) end return ret end
    end
    return io, calls, rec
end

local function called(calls, name)
    local n = 0
    for _, c in ipairs(calls) do if c[1] == name then n = n + 1 end end
    return n
end

-- pola spella z danych (sposob A) jako baza przelacznika
local function dataBase()
    local st = Ext.Stats.Get(SP)
    if st == nil then return nil end
    local ok, b = pcall(function()
        return {SpellFlags = TL.FlagList(st.SpellFlags), IgnoreTeleport = st.IgnoreTeleport,
            OriginTargetConditions = st.OriginTargetConditions, OriginSpellRoll = st.OriginSpellRoll}
    end)
    return ok and b or nil
end

T.AddSync("state", {id = "ST.TELE.PURE", name = "Teleportujacy strzal: Accept (dy), okna czasowe, IsOurs", layer = "L2", check = function()
    local bad = {}
    local dy = TL.DY_MAX
    if not TL.Accept(5.0, 5.0) or not TL.Accept(5.0 + dy, 5.0) or not TL.Accept(5.0 - dy, 5.0) then bad[#bad + 1] = "Accept: brzeg dy" end
    if TL.Accept(5.0 + dy + 0.01, 5.0) or TL.Accept(5.0 - dy - 0.01, 5.0) then bad[#bad + 1] = "Accept: ponad dy" end
    if TL.Accept(nil, 5.0) or TL.Accept(5.0, nil) or TL.Accept("a", 1) then bad[#bad + 1] = "Accept: nie-liczby" end
    if not TL.ChasmWindow(1000, 1000 + TL.CHASM_MS) or TL.ChasmWindow(1000, 1000 + TL.CHASM_MS + 1) or TL.ChasmWindow(nil, 5) then bad[#bad + 1] = "ChasmWindow" end
    if not TL.InWindow(10, TL.UNDO_MS, 10 + TL.UNDO_MS) or TL.InWindow(10, TL.UNDO_MS, 11 + TL.UNDO_MS) then bad[#bad + 1] = "InWindow" end
    if not TL.IsOurs(SP) or TL.IsOurs("AT_Aimed") or TL.IsOurs(nil) or TL.IsOurs("Teleportation_Resurrection") then bad[#bad + 1] = "IsOurs" end
    return #bad == 0 and "PASS" or "FAIL", "Accept, okna, IsOurs", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("state", {id = "ST.TELE.MODES", name = "Teleportujacy strzal: przelacznik sposobow A/B/C/off (Derive, LooksOriginal, WithDC)", layer = "L2", check = function()
    local base = dataBase()
    if base == nil then return "SKIP", "pola spella z Ext.Stats", "pola nieczytelne (VERIFY; pilnuje check_mod)" end
    local bad = {}
    local function has(list, f) return K.has(list, f) end
    if not TL.LooksOriginal(base) then bad[#bad + 1] = "baza z danych nie wyglada na oryginalna" end
    local a = TL.Derive("a", base)
    local b = TL.Derive("b", base)
    local c = TL.Derive("c", base)
    local off = TL.Derive("off", base)
    if a == nil or b == nil or c == nil or off == nil then return "FAIL", "4 sposoby", "Derive zwrocilo nil" end
    if not (has(a.SpellFlags, "AbortOnSpellRollFail") and has(a.SpellFlags, "AbortOnSecondarySpellRollFail") and a.IgnoreTeleport == "No") then bad[#bad + 1] = "A: flagi Abort*, IgnoreTeleport No" end
    if has(b.SpellFlags, "AbortOnSpellRollFail") or has(b.SpellFlags, "AbortOnSecondarySpellRollFail") or b.IgnoreTeleport ~= "Yes" then bad[#bad + 1] = "B: bez flag Abort*, IgnoreTeleport Yes" end
    if has(c.SpellFlags, "AbortOnSpellRollFail") or has(c.SpellFlags, "AbortOnSecondarySpellRollFail") or c.IgnoreTeleport ~= "No" then bad[#bad + 1] = "C: bez flag Abort*, IgnoreTeleport No" end
    if not (off.OriginTargetConditions:find("Ally()", 1, true) and not off.OriginTargetConditions:find("Enemy()", 1, true)) then bad[#bad + 1] = "off: bez Enemy() w warunkach celu" end
    -- Odtworzenie bazy po wczytaniu bez restartu gry (przeglad kodu 2026-12-11): z B, C i off wraca baza A.
    for _, m in ipairs({"b", "c", "off"}) do
        local d = TL.Derive(m, base)
        local rb, okb = TL.RebuildBase(d)
        if not okb or rb.OriginTargetConditions ~= base.OriginTargetConditions or rb.IgnoreTeleport ~= "No" then bad[#bad + 1] = "RebuildBase z " .. m .. " nie daje bazy A" end
    end
    for name, d in pairs({a = a, b = b, c = c}) do
        if d.OriginTargetConditions ~= base.OriginTargetConditions then bad[#bad + 1] = name .. ": warunki celu zmienione" end
        if not (has(d.SpellFlags, "CannotTargetItems") and has(d.SpellFlags, "Stealth")) then bad[#bad + 1] = name .. ": zgubione inne flagi" end
    end
    -- powrot do A po B (flagi i warunki z bazy zmodyfikowanej)
    local back = TL.Derive("a", {SpellFlags = b.SpellFlags, IgnoreTeleport = b.IgnoreTeleport, OriginTargetConditions = base.OriginTargetConditions})
    if not (has(back.SpellFlags, "AbortOnSpellRollFail") and has(back.SpellFlags, "AbortOnSecondarySpellRollFail") and back.IgnoreTeleport == "No") then bad[#bad + 1] = "B -> A: flagi nie wrocily" end
    if TL.LooksOriginal({SpellFlags = b.SpellFlags, IgnoreTeleport = "Yes", OriginTargetConditions = base.OriginTargetConditions}) then bad[#bad + 1] = "LooksOriginal przepuscil sposob B" end
    if TL.LooksOriginal({SpellFlags = base.SpellFlags, IgnoreTeleport = "No", OriginTargetConditions = off.OriginTargetConditions}) then bad[#bad + 1] = "LooksOriginal przepuscil off" end
    if TL.Derive("x", base) ~= nil or TL.Derive("a", nil) ~= nil then bad[#bad + 1] = "Derive: zly tryb / brak bazy" end
    local w1 = TL.WithDC(base.OriginSpellRoll, 1)
    local w99 = TL.WithDC(base.OriginSpellRoll, 99)
    -- w grze roll bywa tablica ({Default = "..."}), offline napisem: splaszczamy wynik do napisu
    local function flatRoll(v)
        if type(v) == "string" then return v end
        if type(v) ~= "table" then return nil end
        local t = {}
        for _, x in pairs(v) do if type(x) == "string" then t[#t + 1] = x end end
        return table.concat(t, " | ")
    end
    local f1, f99 = flatRoll(w1), flatRoll(w99)
    if not (f1 and f1:find("Ability.Charisma,1,true)", 1, true) and f99 and f99:find("Ability.Charisma,99,true)", 1, true)) then
        bad[#bad + 1] = "WithDC: ST 1 / 99 (roll " .. type(base.OriginSpellRoll) .. ": " .. tostring(flatRoll(base.OriginSpellRoll)) .. ")" end
    local wt = flatRoll(TL.WithDC({Default = "SavingThrow(Ability.Charisma,8,true)"}, 3))
    if not (wt and wt:find("Ability.Charisma,3,true)", 1, true)) then bad[#bad + 1] = "WithDC: roll jako tablica" end
    if TL.WithDC("SavingThrow(Ability.Strength,8)", 5) ~= nil or TL.WithDC(base.OriginSpellRoll, "x") ~= nil or TL.WithDC(nil, 5) ~= nil then bad[#bad + 1] = "WithDC: zly roll / ST" end
    local okm = TL.ApplyMode("zly")
    if okm ~= false then bad[#bad + 1] = "ApplyMode(zly) powinno odmowic" end
    return #bad == 0 and "PASS" or "FAIL", "A/B/C/off z bazy danych", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("state", {id = "ST.TELE.LAND", name = "Teleportujacy strzal: bezpieczne ladowanie (Land: ok / moved / nospot) i obce spelle ignorowane", layer = "L2", check = function()
    local bad = {}
    local dy = TL.DY_MAX
    local function run(danger, vx, vy)
        local io, calls, rec = spy()
        rec("dangerous", danger)
        rec("find", function() return vx, vy, vx and 7 or nil end)
        rec("teleport")
        local res, x, y, z = TL.Land("tele-test-1", 1.0, 5.0, 2.0, io)
        return res, calls, x, y, z
    end
    local res, calls = run(false, 1.1, 5.0)
    if res ~= "ok" or called(calls, "find") ~= 0 or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "bezpieczny grunt: bez ruchu" end
    res, calls = run(nil, 1.1, 5.0)
    if res ~= "ok" or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "brak odpowiedzi Osiris: bez ruchu" end
    local x, y, z
    res, calls, x, y, z = run(true, 1.5, 5.0 + dy)
    if res ~= "moved" or called(calls, "teleport") ~= 1 or x ~= 1.5 or y ~= 5.0 + dy or z ~= 7 then bad[#bad + 1] = "niebezpieczny grunt, dy w limicie: przesuniecie" end
    res, calls = run(true, 1.5, 5.0 + dy + 0.5)
    if res ~= "nospot" or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "dy ponad limit: zostaje (nospot)" end
    res, calls = run(true, nil, nil)
    if res ~= "nospot" or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "brak pozycji z FindValidPosition: zostaje (nospot)" end
    -- obcy spell (Teleported innego czaru) nie rusza celu
    local io, c2, rec = spy()
    rec("dangerous", true)
    rec("find", function() return 1, 5, 1 end)
    rec("teleport")
    rec("remove")
    local before = TL.Stats().foreign
    local r = TL.OnTeleported("tele-test-2", "tele-test-2", 0, 0, 0, 1, 5, 1, "Teleportation_Resurrection", io)
    if r ~= "foreign" or #c2 ~= 0 or TL.Stats().foreign ~= before + 1 then bad[#bad + 1] = "obcy spell: ignorowany bez wywolan IO" end
    return #bad == 0 and "PASS" or "FAIL", "ok / moved / nospot / obcy", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("state", {id = "ST.TELE.FLOW", name = "Teleportujacy strzal: zdarzenia (przeniesienie, sposob C: cofniecie obu kolejnosci, sposob B: punkt, przepasc)", layer = "L2", check = function()
    local bad = {}
    local old = TL.SetModeRaw("a")
    local function fresh()
        local io, calls, rec = spy()
        rec("dangerous", false)
        rec("find", function() return 1, 5, 1 end)
        rec("teleport")
        rec("remove")
        rec("chasm")
        rec("dist", 4.0)
        rec("fx")
        return io, calls, rec
    end
    -- A: Teleported naszego spella bez niebezpiecznego gruntu: "ok", bez ruchu
    local io, calls = fresh()
    local r = TL.OnTeleported("tele-t3", "tele-c3", 0, 1, 0, 3, 5, 3, SP, io)
    if r ~= "ok" or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "A: zwykle przeniesienie bez ruchu Lua" end
    -- siatka przepasci: cel przeniesiony przed chwila wpada do przepasci -> EnterChasmProcessed + powrot
    io, calls = fresh()
    if not TL.OnChasm("tele-t3", 9, 9, 9, io) or called(calls, "chasm") ~= 1 or called(calls, "teleport") ~= 1 then bad[#bad + 1] = "przepasc: powrot po naszym przeniesieniu" end
    io, calls = fresh()
    if TL.OnChasm("tele-obcy", 9, 9, 9, io) or #calls ~= 0 then bad[#bad + 1] = "przepasc: obcy cel bez reakcji" end
    -- A: RESIST nie cofa, tylko notuje
    io, calls = fresh()
    if TL.OnResist("tele-t4", io) ~= "noted" or called(calls, "teleport") ~= 0 or called(calls, "remove") < 1 then bad[#bad + 1] = "A: RESIST tylko notuje i zdejmuje znacznik" end
    -- C: Teleported, potem RESIST -> cofniecie
    TL.SetModeRaw("c")
    io, calls = fresh()
    local rc5 = TL.OnTeleported("tele-t5", "tele-c5", 10, 2, 20, 12, 2, 22, SP, io)
    if rc5 == "undo" or rc5 == "foreign" or rc5 == "wait" then bad[#bad + 1] = "C: Teleported przed RESIST laduje normalnie (bezpieczne ladowanie), jest " .. tostring(rc5) end
    if TL.OnResist("tele-t5", io) ~= "undo" then bad[#bad + 1] = "C: RESIST po Teleported cofa" end
    local tp
    for _, c in ipairs(calls) do if c[1] == "teleport" then tp = c end end
    if not (tp and tp[3] == 10 and tp[4] == 2 and tp[5] == 20) then bad[#bad + 1] = "C: cofniecie na stare wspolrzedne (10, 2, 20)" end
    -- C: RESIST, potem Teleported -> cofniecie
    io, calls = fresh()
    TL.OnResist("tele-t6", io)
    if TL.OnTeleported("tele-t6", "tele-c6", 1, 2, 3, 4, 5, 6, SP, io) ~= "undo" then bad[#bad + 1] = "C: Teleported po RESIST cofa" end
    -- C: sam Teleported (rzut nieudany dla wroga = brak RESIST) nie cofa
    io, calls = fresh()
    TL.OnTeleported("tele-t7", "tele-c7", 1, 2, 3, 4, 5, 6, SP, io)
    if called(calls, "teleport") ~= 0 then bad[#bad + 1] = "C: bez RESIST nie cofa" end
    -- B: AT_TELE_GO bez punktu -> nic; z punktem -> przeniesienie; w A -> tylko zdjecie znacznika
    TL.SetModeRaw("a")
    io, calls = fresh()
    local ok = TL.Go("tele-t8", "tele-caster", io)
    if ok ~= false or called(calls, "teleport") ~= 0 or called(calls, "remove") ~= 1 then bad[#bad + 1] = "A: GO tylko zdejmuje znacznik" end
    TL.SetModeRaw("b")
    io, calls = fresh()
    ok = TL.Go("tele-t9", "tele-caster", io)
    if ok ~= false or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "B: GO bez punktu nic nie robi" end
    TL.NotePoint("tele-caster", 8, 5, 8)
    io, calls = fresh()
    ok = TL.Go("tele-t9", "tele-caster", io)
    if ok ~= true or called(calls, "teleport") ~= 1 then bad[#bad + 1] = "B: GO z punktem przenosi" end
    TL.NotePoint("tele-caster", 8, 5, 8, -TL.POINT_MS * 5)
    io, calls = fresh()
    ok = TL.Go("tele-t9", "tele-caster", io)
    if ok ~= false or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "B: stary punkt (poza oknem) ignorowany" end
    TL.NotePoint("tele-caster", 8, 5, 8)
    io, calls = fresh()
    io.find = function() return 8, 9.5, 8 end
    ok = TL.Go("tele-t9", "tele-caster", io)
    if ok ~= false or called(calls, "teleport") ~= 0 then bad[#bad + 1] = "B: dy ponad limit - zostaje" end
    TL.SetModeRaw(old)
    return #bad == 0 and "PASS" or "FAIL", "A / B / C", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

-- Wynik dla kazdego celu trafia do dziennika walki (M.Say -> io.say): przeniesiony / bezpieczne miejsce / brak miejsca / odparl / cofniety / przepasc.
T.AddSync("state", {id = "ST.TELE.LOG", name = "Teleportujacy strzal: kazda galaz wyniku zapisuje wpis w dzienniku walki (statusy AT_TELE_TXT_*), takze zapas ze statusow", layer = "L2", check = function()
    local bad = {}
    local old = TL.SetModeRaw("a")
    local function fresh(danger, vx, vy)
        local io, calls, rec = spy()
        rec("dangerous", danger)
        rec("find", function() if vx == nil then return nil end return vx, vy, 7 end)
        rec("teleport")
        rec("remove")
        rec("chasm")
        rec("dist", 4.0)
        rec("fx")
        rec("pos", function() return 3, 5, 3 end)
        rec("say")
        return io, calls
    end
    local function said(calls)
        local out = {}
        for _, c in ipairs(calls) do if c[1] == "say" then out[#out + 1] = c[3] end end
        return out
    end
    local function expect(label, calls, want)
        local got = said(calls)
        if #got ~= 1 or got[1] ~= want then bad[#bad + 1] = label .. ": wpis " .. table.concat(got, ",") .. " (oczekiwano " .. want .. ")" end
    end
    local io, calls = fresh(false)
    TL.OnTeleported("tele-l1", "tele-l1", 0, 1, 0, 3, 5, 3, SP, io)
    expect("przeniesiony", calls, TL.TXT.moved)
    io, calls = fresh(true, 1.5, 5.0)
    TL.OnTeleported("tele-l2", "tele-l2", 0, 1, 0, 3, 5, 3, SP, io)
    expect("bezpieczne miejsce", calls, TL.TXT.safe)
    io, calls = fresh(true, nil)
    TL.OnTeleported("tele-l3", "tele-l3", 0, 1, 0, 3, 5, 3, SP, io)
    expect("brak miejsca", calls, TL.TXT.nospot)
    io, calls = fresh(false)
    TL.OnResist("tele-l4", io)
    expect("odparl", calls, TL.TXT.resist)
    io, calls = fresh(false)
    TL.OnTeleported("tele-l5", "tele-l5", 0, 1, 0, 3, 5, 3, SP, io)
    io, calls = fresh(false)
    if not TL.OnChasm("tele-l5", 9, 9, 9, io) then bad[#bad + 1] = "przepasc: brak reakcji" end
    expect("przepasc", calls, TL.TXT.chasm)
    io, calls = fresh(false)
    TL.OnTeleported("tele-l6", "tele-l6", 0, 1, 0, 3, 5, 3, "Teleportation_Resurrection", io)
    if #said(calls) ~= 0 then bad[#bad + 1] = "obcy spell: bez wpisu" end
    -- sposob C: oba kolejnosci konczy wpis "cofniety" (przy RESIST po Teleported tylko on)
    TL.SetModeRaw("c")
    io, calls = fresh(false)
    TL.OnTeleported("tele-l8", "tele-l8", 1, 2, 3, 4, 5, 6, SP, io)
    local c8
    io, c8 = fresh(false)
    TL.OnResist("tele-l8", io)
    expect("C: RESIST po Teleported", c8, TL.TXT.undone)
    io, calls = fresh(false)
    TL.OnResist("tele-l9", io)
    local io2, c9 = fresh(false)
    TL.OnTeleported("tele-l9", "tele-l9", 1, 2, 3, 4, 5, 6, SP, io2)
    expect("C: Teleported po RESIST", c9, TL.TXT.undone)
    -- sposob B: Go
    TL.SetModeRaw("b")
    TL.NotePoint("tele-lcaster", 8, 5, 8)
    io, calls = fresh(false, 8, 5)
    TL.Go("tele-l10", "tele-lcaster", io)
    expect("B: przeniesiony", calls, TL.TXT.moved)
    TL.NotePoint("tele-lcaster", 8, 5, 8)
    io, calls = fresh(false, nil)
    TL.Go("tele-l11", "tele-lcaster", io)
    expect("B: brak miejsca", calls, TL.TXT.nospot)
    -- zapas (zdarzenie Teleported z gry nie dotarlo): wynik ze statusow i obecnej pozycji
    TL.SetModeRaw("a")
    io, calls = fresh(false)
    local before = TL.Stats()
    TL.Fallback("tele-l12", -1, io)   -- zly token / brak znacznika: nic
    if #said(calls) ~= 0 then bad[#bad + 1] = "zapas: zly token nie wpisuje" end
    local tok = TL.NoteLive("tele-l12")
    TL.Fallback("tele-l12", tok, io)
    expect("zapas ze statusow", calls, TL.TXT.moved)
    local after = TL.Stats()
    if after.landed ~= before.landed + 1 or after.viaStatus ~= before.viaStatus + 1 then bad[#bad + 1] = "zapas: liczniki landed / viaStatus" end
    io, calls = fresh(false)
    TL.Fallback("tele-l12", tok, io)   -- drugi raz: juz zuzyty
    if #said(calls) ~= 0 then bad[#bad + 1] = "zapas: drugi raz bez wpisu" end
    -- Teleported po AT_TELE_LIVE zuzywa znacznik (zapas nie dubluje), nawet gdy spell w zdarzeniu jest inny (VERIFY P1)
    local tok2 = TL.NoteLive("tele-l13")
    io, calls = fresh(false)
    local r13 = TL.OnTeleported("tele-l13", "tele-l13", 0, 1, 0, 3, 5, 3, "", io)
    if r13 ~= "ok" then bad[#bad + 1] = "Teleported bez nazwy spella po AT_TELE_LIVE traktowany jak nasz, jest " .. tostring(r13) end
    local io3, c13 = fresh(false)
    TL.Fallback("tele-l13", tok2, io3)
    if #said(c13) ~= 0 then bad[#bad + 1] = "zapas po Teleported: bez dubla" end
    -- RESIST po AT_TELE_LIVE tez zuzywa znacznik
    local tok3 = TL.NoteLive("tele-l14")
    io, calls = fresh(false)
    TL.OnResist("tele-l14", io)
    io, calls = fresh(false)
    TL.Fallback("tele-l14", tok3, io)
    if #said(calls) ~= 0 then bad[#bad + 1] = "zapas po RESIST: bez wpisu o przeniesieniu" end
    -- sposob B nie uzywa zapasu
    TL.SetModeRaw("b")
    if TL.NoteLive("tele-l15") ~= nil then bad[#bad + 1] = "sposob B: bez zapasu" end
    TL.SetModeRaw(old)
    return #bad == 0 and "PASS" or "FAIL", "wpis w dzienniku walki w kazdej galezi wyniku", #bad == 0 and "ok" or table.concat(bad, " | ")
end})
