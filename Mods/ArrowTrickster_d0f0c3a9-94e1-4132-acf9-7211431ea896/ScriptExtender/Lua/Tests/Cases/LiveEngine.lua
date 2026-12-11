-- live/combo (flaky), 2026-12-11: zachowanie silnika, ktorego atrapa offline nie pokaze. Kazdy przypadek oprocz PASS/FAIL zapisuje
-- surowe pomiary (ctx:Measure -> AT_TestReport.json "measurements" + linia "measure <id> {json}" w AT_ScriptLog.txt).
-- Przypadki (L6.*):
--   L6.MOVE         ruch maks./biezacy po Gwozdziu I/II/III (decyzja autora 2026-12-11: tylko koszt 3 m biezacego ruchu, maks. bez zmian,
--                   brak AT_AIMED_ROOTED/SLOWED) i pelny ruch na starcie nastepnej tury; rasa, Obciazenie, boosty (docs/plan/nocne_ruch_diagnoza.md).
--   L6.BOW_ZERO     Uklon przy 0 Trikow (blad z gry 2026-12-11): warstwy kosztu, rzut skilla; wariant akcja dostepna / akcja zuzyta.
--   L6.ENCORE       bis Wielkiego finalu: cel niegotowy (2 DoT + Zguba) = brak bisu; cel gotowy (3 rodziny DoT) = Prestiz w ten cel.
--   L6.AIMED_KILL   Gwozdz zabija -> cooldown zdjety (tryb remove) + stan ruchu po resecie i po drugim rzucie.
--   L6.SHOCK        Porazenie: rzut w danych (AT_SHOCK_SAVE) przy premii +30/-30 do rzutow obronnych, rozbrojenie manekina z bronia,
--                   utrudnienie bez broni, zapasowy rzut Lua (ShockFallback.Roll z wymuszonym k20).
--   L6.CORROSION    Korozja I: status i kara KP z balansu.
--   L6.MAIM         Okaleczenie z Gwozdzia: status, tury z kubka (Bis), przedluzenie.
--   L6.OVATION      Owacja na stojaco: szczebel drabinki + 0 Trikow na koncu tury -> +1 Trik na starcie nastepnej (albo odmowa przy Tempie).
--   L6.CURTAIN      Podniesienie kurtyny: AT_Curtain_Active odblokowany przez Oklaski (UnlockSpell) i prawdziwy rzut (UseSpell).
--   L6.FASTHANDS    poz. 6+: FastHands i maks. akcji dodatkowych >= 2 (poza walka).
--   L6.TELE         Teleportujacy strzal: wrog przy ST 1 i 99 (Teleporting.ApplyDC), sojusznik, ladowanie. Osi.UseSpell z drugim
--                   celem (punkt docelowy = manekin-znacznik) - VERIFY; brak przeniesienia = SKIP z danymi (reczna proba P1: checklista T).
--   L6.ACE_MISS     As w rekawie z AT_TEST_MISS (status z Tests/Force.lua zamiast KP +100): pudlo -> znacznik, trafienie -> zwrot.
-- Zasady jak Live.lua: Osi.UseSpell omija koszt/cooldown/warunki (koszt: ctx:CheckCost tylko cost=game), sprzatanie w ostatnim kroku
-- T.Seq i haku cleanup runnera, jeden FAIL nie przerywa reszty (runner: timeout na przypadek).
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local O = Ext.Require("Tests/Obs.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local AR = Ext.Require("Mechanics/AimedReset.lua")
local DET = Ext.Require("Mechanics/Detonator.lua")
local GF = Ext.Require("Mechanics/GrandFinale.lua")
local SH = Ext.Require("Mechanics/Shield.lua")
local Ladder = Ext.Require("Mechanics/Ladder.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local LS = Ext.Require("Mechanics/LongShow.lua")
local Shock = Ext.Require("Mechanics/Shock.lua")
local FB = Ext.Require("Mechanics/ShockFallback.lua")
local Tele = Ext.Require("Mechanics/Teleporting.lua")

local CAST_MS = 4000
local EFFECT_MS = 15000
local s, yn = K.s, K.yn
local AIMED_RANKS = {"AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"}
-- Bron manekina (rozbrojenie): Gustav Act1_CAMP_GoblinHuntCelebration.txt:654 TemplateAddTo(WPN_HUM_Longsword_A_0_..., _Player, 1, 1).
local WEAPON_TPL = "WPN_HUM_Longsword_A_0_1865323f-b428-4791-a0a9-578841e57463"
local MISS = "AT_TEST_MISS"   -- tools/stats_src/Status_BOOST.txt (Tests/Force.lua)

-- ---------------------------------------------------------------- pomocniki
local function best(char, list)
    for i = #list, 1, -1 do if U.HasSpell(char, list[i]) then return list[i] end end
    return nil
end
local function lac(fam) return "AT_Lacerating_" .. fam end

local FAM = {}
for _, f in ipairs(R.debuffFamilies or {}) do FAM[f.id] = {id = f.id, poziomy = f.poziomy or {}, I = (f.poziomy or {})[1]} end
local function famOn(d, id)
    for _, n in ipairs((FAM[id] or {}).poziomy or {}) do if U.HasStatus(d, n) then return n end end
    return nil
end

local function savePos(g) local x, y, z = U.Position(g) return {x, y, z} end
local function restorePos(g, p)
    if p and p[1] then U.Osi("TeleportToPosition", g, p[1], p[2], p[3], "", 0, 0, 0, 0, 1) end   -- jak Live.lua restorePos
end
local function moved(p0, p1)
    if not (p0 and p0[1] and p1 and p1[1]) then return nil end
    return math.sqrt((p1[1] - p0[1]) ^ 2 + (p1[3] - p0[3]) ^ 2)
end
local function dropDummy(ctx, d)
    for i, x in ipairs(ctx.dummies) do if x == d then table.remove(ctx.dummies, i) break end end
    if not U.Osi("RequestDeleteTemporary", d) then U.Osi("RequestDelete", d) end
end
local function resetTC(ctx) TC.Modify(ctx.char, "test LiveEngine", function(st) return TC.ResetTurnFields(st) end) end
local function inTurn(ctx) return ((TC.Get(ctx.char) or {}).inTurn) == true end
local function num(v) return tonumber(v) end
local function selected(char, names)
    local out = {}
    for _, n in ipairs(names) do if U.HasStatus(char, n) then out[#out + 1] = n end end
    return out
end

-- Bilans Trikow ze zwrotem drabinki (krytyk przy wymuszonym trafieniu) jak Live.lua balance.
local function balance(ctx, id, name, want, ladder0, msg)
    local got = ctx:Tricks()
    if got ~= want and ladder0 and (Ladder.Stats().granted or 0) > ladder0 and got == want + 1 then
        return ctx:Skip(id, name, ("bilans %s zamiast %s: drabinka dala zwrot w tym czasie, powtorz"):format(s(got), s(want)))
    end
    return ctx:CheckTricks(id, name, got == want, want, got, msg)
end

-- ---------------------------------------------------------------- przechwyt startu tury (ruch zaraz po TurnStarted, H1)
-- Events.On (Core/Events.lua): TurnStarted (character), StatusRemoved (obj, status, causee, id). Tylko zapis pomiarow, bez zmian w grze.
local capture = {}   -- guid -> {atStart, at300, at1000, removed = {}}
Events.On("TurnStarted", function(char)
    local g = U.Guid(char)
    local c = g and capture[g]
    if c == nil or c.atStart ~= nil then return end
    c.atStart = O.Movement(char, false)
    Events.After(300, function() c.at300 = O.Movement(char, false) end)
    Events.After(1000, function() c.at1000 = O.Movement(char, true) end)
end)
Events.OnStatus("StatusRemoved", {"AT_MAIMED"}, function(obj, status)
    local c = capture[U.Guid(obj) or ""]
    if c == nil then return end
    local mv = O.Movement(obj, false)
    c.removed[#c.removed + 1] = {status = tostring(status), t = Ext.Utils.MonotonicTime(), cur = mv.cur, max = mv.max,
        afterTurnStartMs = c.atStart and (Ext.Utils.MonotonicTime() - (c.atStart.t or 0)) or "przed startem tury"}
end)
local function arm(ctx) local c = {removed = {}} capture[ctx.g] = c return c end
local function disarm(ctx) capture[ctx.g] = nil end

-- Sprzatanie po przerwanym przypadku (timeout): ST Teleportu, spell nadany testem, bron manekina, AT_TEST_MISS, przechwyt.
local pendingClean = {teleDC = false, teleGiven = false, items = {}, miss = false}
T.Hook("cleanup", function(char, phase)
    if phase ~= "early" then return end
    capture = {}
    if pendingClean.teleDC then pcall(Tele.ApplyDC, "reset") pendingClean.teleDC = false end
    if pendingClean.teleGiven then U.Osi("RemoveSpell", char, Tele.SPELL, 1) pendingClean.teleGiven = false end
    for _, it in ipairs(pendingClean.items) do U.Osi("RequestDelete", it) end
    pendingClean.items = {}
    if pendingClean.miss then U.Osi("RemoveStatus", char, MISS) pendingClean.miss = false end   -- tylko status nalozony testem
end)

-- ================================================================ L6.MOVE
T.Add("live", {id = "L6.MOVE", name = "Ruch: Gwozdz I/II/III kosztuje 3 m biezacego (maks. bez zmian), pelny ruch w nastepnej turze", layer = "L6",
    needsAT = true, timeout = 480000,
    run = function(ctx, done)
        local d, base
        local function nextTurnMeasure(label, cb)
            local c = arm(ctx)
            ctx:NextTurn(function(ok, why)
                if not ok then disarm(ctx) return cb(nil, why) end
                ctx:Wait(1300, function()
                    disarm(ctx)
                    local m = {label = label, atStart = c.atStart, at300 = c.at300, at1000 = c.at1000 or O.Movement(ctx.char, true),
                               removedDuringTurnStart = c.removed}
                    ctx:Measure("L6.MOVE", m)
                    cb(m)
                end)
            end)
        end
        local steps = {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L6.MOVE", "ruch", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                ctx:Measure("L6.MOVE", {label = "teraz (przed testem)", move = O.Movement(ctx.char, true)})
                nextTurnMeasure("start tury bez Gwozdzia", function(m, why)
                    if not m then ctx:Skip("L6.MOVE.BASE", "start tury bez Gwozdzia", why) return done() end
                    base = m
                    local mx = num((m.at1000 or {}).max)
                    ctx:Check("L6.MOVE.BASE", ("ruch maks. na starcie tury >= %s m (rasa %s, Obciazenie %s)"):format(s(O.MIN_MOVE),
                        s((m.at1000 or {}).race), s((m.at1000 or {}).encumbrance)), mx ~= nil and mx >= O.MIN_MOVE, ">= " .. O.MIN_MOVE,
                        ("maks. %s, biezacy %s"):format(s((m.at1000 or {}).max), s((m.at1000 or {}).cur)),
                        "FAIL = postac ma mniej niz najmniejsza rasa vanilli (H3: rasa + Obciazenie albo boost)")
                    nxt()
                end)
            end,
        }
        for _, rank in ipairs(AIMED_RANKS) do
            steps[#steps + 1] = function(nxt)
                local id = "L6.MOVE." .. rank
                if ctx.classLevel < T.Lvl(rank) then ctx:Skip(id, rank, "wymaga poz. " .. T.Lvl(rank)) return nxt() end
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                local before = O.Movement(ctx.char, false)
                ctx:RawCast(rank, d, CAST_MS, function(ok, why)
                    ctx:Unforce()
                    if not ok then ctx:Skip(id, rank, why) return nxt() end
                    local after = O.Movement(ctx.char, true)
                    ctx:Measure("L6.MOVE", {label = rank .. ": przed i po rzucie (UseSpell nie pobiera ruchu? VERIFY)", before = before, after = after,
                        legacyStatuses = selected(ctx.char, {"AT_AIMED_ROOTED", "AT_AIMED_SLOWED"})})
                    local legacy = selected(ctx.char, {"AT_AIMED_ROOTED", "AT_AIMED_SLOWED"})
                    ctx:Check(id .. ".NO_STATUS", rank .. ": brak statusow ruchu na strzelcu (decyzja 2026-12-11)", #legacy == 0, "brak",
                        #legacy == 0 and "brak" or table.concat(legacy, ","))
                    ctx:Check(id .. ".MAX", rank .. ": ruch maks. bez zmian po rzucie", num(after.max) ~= nil and num(after.max) == num(before.max),
                        s(before.max), s(after.max))
                    local cost = R.balance.COST_AIMED_MOVEMENT
                    if num(after.cur) ~= nil and num(before.cur) ~= nil and num(after.cur) == num(before.cur) then
                        ctx:Skip(id .. ".CUR", rank .. ": ruch biezacy = przed - " .. s(cost) .. " m",
                            "Osi.UseSpell omija koszt ruchu (biezacy bez zmian); sprawdz recznie w grze (checklista)")
                    else
                        ctx:Check(id .. ".CUR", rank .. (": ruch biezacy = przed - %s m"):format(s(cost)),
                            num(after.cur) ~= nil and num(before.cur) ~= nil and math.abs(num(after.cur) - (num(before.cur) - cost)) < 0.05,
                            s((num(before.cur) or 0) - cost), s(after.cur))
                    end
                    nextTurnMeasure(rank .. ": start nastepnej tury", function(m, why2)
                        if not m then ctx:Skip(id, rank, why2) return nxt() end
                        local b, a = base.at1000 or {}, m.at1000 or {}
                        local still = (m.atStart or {}).statuses or {}
                        ctx:Check(id .. ".NEXT", ("%s: ruch na starcie nastepnej tury = ruch bez Gwozdzia (pelny)"):format(rank),
                            num(a.cur) ~= nil and num(a.cur) == num(b.cur) and num(a.max) == num(b.max),
                            ("biezacy %s / maks. %s"):format(s(b.cur), s(b.max)), ("biezacy %s / maks. %s"):format(s(a.cur), s(a.max)),
                            ("przy TurnStarted statusy ruchu: %s"):format(s(next(still) and table.concat(U.SortedKeys(still), ",") or "brak")))
                        nxt()
                    end)
                end)
            end
        end
        T.Seq(ctx, steps, function() disarm(ctx) ctx:Unforce() done() end)
    end})

-- ================================================================ L6.BOW_ZERO
local function bowVariant(ctx, d, spent)
    local id = "L6.BOW_ZERO." .. (spent and "SPENT" or "ACTION")
    return function(nxt)
        U.Osi("RemoveStatus", ctx.char, Bow.STATUS)
        ctx:CleanDummy(d) ctx:ForceHit()
        local function pre(cb)
            if spent then return ctx:SpendAction(d, cb) end
            U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.ActionPoint)
            cb("akcja dostepna")
        end
        pre(function(how)
            U.SetResource(ctx.char, 0)
            SH.Rebase(ctx.char)   -- zmiana puli przez test to nie wydanie Tricka (Tarcza)
            U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
            QT.Refresh(ctx.char, "test: Uklon 0 Trikow")
            ctx:Wait(400, function()
                ctx:RawCast("AT_TakeABow", ctx.char, 2000, function(okB, whyB)
                    if not okB then ctx:Skip(id, "Uklon", whyB) return nxt() end
                    QT.Refresh(ctx.char, "test: po Uklonie")   -- jak po SkillDone Uklonu w grze (Combo.lua C.BOW_QUICK)
                    ctx:Wait(500, function()
                        local n = QT.CurrentCost(ctx.char) or 1
                        local layers = O.Layers(ctx.char)
                        local m = {variant = spent and "akcja zuzyta" or "akcja dostepna", how = how, tricks = ctx:Tricks(), ap = ctx:AP(),
                            bap = (U.GetResource(ctx.char, C.VANILLA_RESOURCES.BonusActionPoint)), layers = layers, quickCost = n,
                            armed = QT.Armed(ctx.char), variantBoosts = O.Boosts(ctx.char, "UnlockSpellVariant", 30)}
                        ctx:Measure("L6.BOW_ZERO", m)
                        local want = spent and ("AT_QUICK_BOW_" .. n) or Bow.STATUS
                        ctx:Check(id .. ".LAYER", "warstwa darmowa po Uklonie przy 0 Trikow: " .. want, U.HasStatus(ctx.char, want), want,
                            table.concat(layers, ","), how)
                        local spell = lac("Bleed")
                        local a = ctx:Tricks()
                        ctx:RawCast(spell, d, CAST_MS, function(okC, whyC, fired)
                            fired = T.Fired(fired, spell)
                            ctx:Measure("L6.BOW_ZERO", {variant = m.variant, afterCast = {tricks = ctx:Tricks(), ap = ctx:AP(), layers = O.Layers(ctx.char),
                                usingSpellOnTarget = #fired, bowLeft = U.HasStatus(ctx.char, Bow.STATUS)}})
                            ctx:Check(id .. ".CAST", "skill po Uklonie przy 0 Trikow wykonany przez silnik (Osi.UseSpell)", okC and #fired > 0,
                                ">= 1 UsingSpellOnTarget", #fired, whyC or "UseSpell omija koszt i warunki: pasek w UI sprawdz recznie")
                            ctx:CheckCost(id .. ".FREE", "koszt 0 Trikow", ctx:Tricks() == a, a, ctx:Tricks())
                            ctx:Check(id .. ".CONSUMED", "Uklon zuzyty po skillu", not U.HasStatus(ctx.char, Bow.STATUS), "brak",
                                yn(U.HasStatus(ctx.char, Bow.STATUS)))
                            nxt()
                        end)
                    end)
                end)
            end)
        end)
    end
end

T.Add("combo", {id = "L6.BOW_ZERO", name = "Uklon przy 0 Trikow: warstwy kosztu i rzut (akcja dostepna / zuzyta)", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_TakeABow"), timeout = 90000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, Bow.PASSIVE) then
            ctx:Skip("L6.BOW_ZERO", "Uklon", "postac nie ma Bis (Uklon z wyboru B)")
            return done()
        end
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L6.BOW_ZERO", "Uklon", why) return done() end
            local d = l[1]
            T.Seq(ctx, {
                bowVariant(ctx, d, false),
                bowVariant(ctx, d, true),
                function(nxt)
                    ctx:Skip("L6.BOW_ZERO.UI", "czy skill jest aktywny na pasku przy 0 Trikow po Uklonie",
                        "recznie: Osi.UseSpell omija koszt i warunki, stanu przycisku w UI nie widac z serwera (checklista: Automatyczny przebieg)")
                    nxt()
                end,
            }, function() ctx:Unforce() U.Osi("RemoveStatus", ctx.char, Bow.STATUS) done() end)
        end)
    end})

-- ================================================================ L6.ENCORE
T.Add("combo", {id = "L6.ENCORE", name = "Bis Wielkiego finalu: cel niegotowy = brak bisu, gotowy = darmowy Prestiz w ten cel", layer = "L6",
    needsAT = true, minLevel = math.max(T.Lvl(GF.SPELL), T.Lvl(DET.SPELL)), timeout = 200000,
    run = function(ctx, done)
        local anchor, A, Bt, pos
        local function prime()
            resetTC(ctx)
            TC.Modify(ctx.char, "test bis", function(st)
                st.finale = true
                st.finaleAt = 0
                st.quick = R.balance.FINALE_FREE_USES
                return st
            end)
        end
        local function trigger(cb)
            ctx:CleanDummy(anchor) ctx:PrepTricks() ctx:ForceHit()
            DR.ForceRolls({1, 1})   -- strzal w kotwice bez nowych debuffow
            local g0 = GF.Stats()
            local last0 = DET.Last()
            ctx:RawCast(lac("Bleed"), anchor, CAST_MS, function()
                DR.ForceRolls(nil)
                ctx:Poll(GF.ENCORE_DELAY_MS + EFFECT_MS, function()
                    local g1 = GF.Stats()
                    return (g1.encoreNoTarget or 0) > (g0.encoreNoTarget or 0) or DET.Last() ~= last0
                end, function()
                    ctx:Wait(800, function() cb(g0, GF.Stats(), DET.Last() ~= last0 and DET.Last() or nil) end)
                end)
            end)
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(3, function(l, why)
                if not l then ctx:Skip("L6.ENCORE", "bis", why) return done() end
                anchor, A, Bt = l[1], l[2], l[3]
                pos = savePos(ctx.char)
                nxt() end) end,
            function(nxt)   -- cel niegotowy
                for _, d in ipairs({anchor, A, Bt}) do ctx:CleanDummy(d) end
                ctx:Apply(A, FAM.BLEEDING.I, 3) ctx:Apply(A, FAM.POISONED.I, 3) ctx:Apply(A, FAM.BANE.I, 3)
                ctx:Wait(800, function()
                    if not inTurn(ctx) then ctx:Skip("L6.ENCORE", "bis", "licznik tury nie widzi tury postaci") return done() end
                    prime()
                    trigger(function(g0, g1, hit)
                        ctx:Measure("L6.ENCORE", {variant = "niegotowy", countA = DET.CountOn(A), readyA = DET.ReadyOn(A), stats0 = O.Copy(g0),
                            stats1 = O.Copy(g1), detoTarget = hit and hit.target or nil})
                        ctx:Check("L6.ENCORE.NOT_READY", "2 DoT + Zguba (niegotowy): brak bisu", (g1.encoreNoTarget or 0) == (g0.encoreNoTarget or 0) + 1
                            and (g1.encores or 0) == (g0.encores or 0) and hit == nil, "encoreNoTarget +1, bez Prestizu",
                            ("noTarget %s -> %s, encores %s -> %s, cios %s"):format(s(g0.encoreNoTarget), s(g1.encoreNoTarget), s(g0.encores),
                            s(g1.encores), s(hit and hit.target)))
                        restorePos(ctx.char, pos)
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- bis raz na finale (pamiec do konca tury): nowa tura
                ctx:NextTurn(function(ok, why)
                    if not ok then ctx:Skip("L6.ENCORE.READY", "bis w gotowy cel", why) return done() end
                    nxt()
                end)
            end,
            function(nxt)   -- cel gotowy
                ctx:Apply(Bt, FAM.BLEEDING.I, 3) ctx:Apply(Bt, FAM.POISONED.I, 3) ctx:Apply(Bt, FAM.BURNING.I, 3)
                ctx:Poll(4000, function() return DET.ReadyOn(Bt) end, function(ready)
                    if not ready then ctx:Skip("L6.ENCORE.READY", "bis w gotowy cel", "cel nie stal sie gotowy (AT_DETONABLE)") return nxt() end
                    prime()
                    trigger(function(g0, g1, hit)
                        ctx:Measure("L6.ENCORE", {variant = "gotowy", countB = DET.CountOn(Bt), stats0 = O.Copy(g0), stats1 = O.Copy(g1),
                            detoTarget = hit and hit.target or nil, detoN = hit and hit.n or nil, distAfter = U.Distance(ctx.char, Bt)})
                        ctx:Check("L6.ENCORE.READY", "cel gotowy: darmowy Prestiz w ten cel", hit ~= nil and hit.target == U.Guid(Bt)
                            and (g1.encores or 0) == (g0.encores or 0) + 1, U.Guid(Bt), s(hit and hit.target))
                        restorePos(ctx.char, pos)
                        nxt()
                    end)
                end)
            end,
        }, function() DR.ForceRolls(nil) ctx:Unforce() resetTC(ctx) restorePos(ctx.char, pos) done() end)
    end})

-- ================================================================ L6.AIMED_KILL
T.Add("live", {id = "L6.AIMED_KILL", name = "Gwozdz zabija: cooldown zdjety (remove), ruch po resecie i po drugim rzucie", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_Aimed"), timeout = 60000,
    run = function(ctx, done)
        local sp = best(ctx.char, AIMED_RANKS)
        if sp == nil then ctx:Skip("L6.AIMED_KILL", "Gwozdz", "postac nie ma Gwozdzia programu") return done() end
        if not U.HasPassive(ctx.char, AR.PASSIVE) then ctx:Skip("L6.AIMED_KILL", "Gwozdz", "brak haka " .. AR.PASSIVE) return done() end
        ctx:Dummies(3, function(l, why)
            if not l then ctx:Skip("L6.AIMED_KILL", "Gwozdz", why) return done() end
            local victim, second = l[2], l[3]
            ctx:CleanDummy(victim) ctx:CleanDummy(second) ctx:PrepTricks() ctx:ForceHit()
            U.Osi("SetHitpoints", victim, 1)
            local mv0, st0, k0 = O.Movement(ctx.char, true), AR.Stats(), (TC.Stats() or {}).kills or 0
            ctx:RawCast(sp, victim, CAST_MS, function(ok, why2)
                if not ok then ctx:Skip("L6.AIMED_KILL", "rzut", why2) ctx:Unforce() return done() end
                ctx:Wait(1000, function()
                    local st1 = AR.Stats()
                    local dead = ((TC.Stats() or {}).kills or 0) > k0 or (U.HP(victim) or 1) <= 0
                    local ty, val = U.SpellCooldown(ctx.char, sp)
                    local mv1 = O.Movement(ctx.char, true)
                    ctx:Measure("L6.AIMED_KILL", {spell = sp, dead = dead, before = mv0, afterKill = mv1, cooldown = ty and (ty .. " " .. s(val)) or "brak wpisu",
                        aimedStats0 = O.Copy(st0), aimedStats1 = O.Copy(st1), last = O.Copy(AR.Last()), mode = AR.MODE})
                    if not dead then
                        ctx:Skip("L6.AIMED_KILL", "zabojstwo", "cel przezyl (PW " .. s(U.HP(victim)) .. ")")
                    else
                        ctx:Check("L6.AIMED_KILL.HOOK", "hak zabojstwa (AT_AIMED_KILL_EV)", (st1.kills or 0) > (st0.kills or 0), "+1",
                            ("%s -> %s"):format(s(st0.kills), s(st1.kills)))
                        if (st1.resets or 0) == (st0.resets or 0) and (st1.empty or 0) > (st0.empty or 0) then
                            ctx:NA("L6.AIMED_KILL.RESET", "cooldown zdjety", "Osi.UseSpell nie zapisal cooldownu - sprawdz recznie drugi Gwozdz w turze")
                        else
                            ctx:Check("L6.AIMED_KILL.RESET", "cooldown Gwozdzia zdjety (tryb " .. s(AR.MODE) .. ")",
                                (st1.resets or 0) > (st0.resets or 0) and ty == nil, "brak wpisu, resety +1", ("%s %s, resety %s -> %s"):format(
                                s(ty), s(val), s(st0.resets), s(st1.resets)))
                        end
                        ctx:Check("L6.AIMED_KILL.MOVE_LEFT", ("ruch po resecie >= koszt Gwozdzia (%s m)"):format(s(R.balance.COST_AIMED_MOVEMENT)),
                            (num(mv1.cur) or 0) >= R.balance.COST_AIMED_MOVEMENT, ">= " .. R.balance.COST_AIMED_MOVEMENT, s(mv1.cur),
                            "UseSpell moze nie pobrac ruchu: w grze ruch po pierwszym Gwozdziu jest mniejszy o koszt (maks. bez zmian)")
                        dropDummy(ctx, victim)
                    end
                    ctx:RawCast(sp, second, CAST_MS, function()
                        ctx:Measure("L6.AIMED_KILL", {label = "drugi Gwozdz w tej turze", move = O.Movement(ctx.char, true),
                            cooldown = (function() local a, b = U.SpellCooldown(ctx.char, sp) return a and (a .. " " .. s(b)) or "brak wpisu" end)()})
                        ctx:Unforce()
                        done()
                    end)
                end)
            end)
        end)
    end})

-- ================================================================ L6.SHOCK
-- Bron: TemplateAddTo (Gustav Act1_CAMP_GoblinHuntCelebration.txt:654), GetItemByTemplateInInventory (Act1_CHA_ShadowHeartRecruitment.txt:411),
-- Equip (tamze :413). VERIFY: Equip na manekinie z ActionResourceBlock; RollBonus(SavingThrow,X) jako boost Osi (wzor: Bless w vanilli).
local function equipWeapon(d)
    U.Osi("TemplateAddTo", WEAPON_TPL, d, 1, 0)
    local ok, item = U.Osi("GetItemByTemplateInInventory", WEAPON_TPL, d)
    if not ok or item == nil then return nil, "GetItemByTemplateInInventory nie zwrocil broni" end
    pendingClean.items[#pendingClean.items + 1] = item
    if not U.Osi("Equip", d, item) then U.Osi("Equip", d, item, 1, 0, 0) end
    return item
end
local function mainWeapon(d)
    local ok, it = U.Osi("GetEquippedItem", d, "Melee Main Weapon")
    if ok and it ~= nil and it ~= "" and not tostring(it):find("^NULL_") then return tostring(it) end
    return nil
end

T.Add("live", {id = "L6.SHOCK", name = "Porazenie: rzut w danych (+30/-30), rozbrojenie, utrudnienie bez broni, zapas Lua", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_Lacerating"), timeout = 90000,
    run = function(ctx, done)
        local d
        local function roll(id, boost, cb)
            ctx:CleanDummy(d) U.Osi("RemoveStatus", d, "DISARM")
            ctx:Boost(d, boost)
            ctx:PrepTricks() ctx:ForceHit()
            DR.ForceRolls({20, 20})
            local s0, w0 = Shock.Stats(), mainWeapon(d)
            ctx:RawCast(lac("Shock"), d, CAST_MS, function(ok, why)
                DR.ForceRolls(nil) ctx:Unforce()
                ctx:Wait(1500, function()
                    local s1 = Shock.Stats()
                    local st = selected(d, {"DISARM", "AT_SHOCK_DISADV", "AT_SHOCK_FAILED", "AT_SHOCK_SAVE"})
                    local m = {id = id, boost = boost, cast = ok, why = why, shockFamily = famOn(d, "SHOCK"), shock0 = O.Copy(s0), shock1 = O.Copy(s1),
                        weaponBefore = w0, weaponAfter = mainWeapon(d), statuses = st}
                    ctx:Measure("L6.SHOCK", m)
                    U.Osi("RemoveBoosts", d, boost, 0, C.TEST_BOOST_CAUSE, ctx.char)
                    cb(m)
                end)
            end)
        end
        local function has(m, n) return K.has(m.statuses, n) end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(2, function(l, why)
                if not l then ctx:Skip("L6.SHOCK", "Porazenie", why) return done() end
                d = l[2] nxt() end) end,
            function(nxt)
                local item, why = equipWeapon(d)
                ctx:Wait(800, function()
                    ctx:Measure("L6.SHOCK", {label = "bron manekina", item = item, why = why, equipped = mainWeapon(d)})
                    nxt()
                end)
            end,
            function(nxt) roll("PASS_SAVE", "RollBonus(SavingThrow,30)", function(m)
                if not m.shockFamily then ctx:Skip("L6.SHOCK.SAVED", "zdany rzut", "Porazenie nie weszlo mimo k20 = 20 (pudlo?)") return nxt() end
                ctx:Check("L6.SHOCK.ROLLED", "nalozenie Porazenia = jeden rzut obronny (Shock.Try)", (m.shock1.rolled or 0) == (m.shock0.rolled or 0) + 1,
                    "+1", ("%s -> %s"):format(s(m.shock0.rolled), s(m.shock1.rolled)))
                ctx:Check("L6.SHOCK.SAVED", "premia +30: zdany rzut, bez efektu (D2)", not has(m, "DISARM") and not has(m, "AT_SHOCK_DISADV"),
                    "brak DISARM i AT_SHOCK_DISADV", K.join(m.statuses), "FAIL przy +30 = rzut w danych nie dziala albo boost nie dziala (VERIFY G2)")
                nxt()
            end) end,
            function(nxt) roll("FAIL_ARMED", "RollBonus(SavingThrow,-30)", function(m)
                if not m.shockFamily then ctx:Skip("L6.SHOCK.DISARM", "rozbrojenie", "Porazenie nie weszlo") return nxt() end
                if not m.weaponBefore then
                    ctx:Skip("L6.SHOCK.DISARM", "rozbrojenie", "manekin bez broni (Equip nieudany): rozbrojenie recznie, checklista G2")
                else
                    ctx:Check("L6.SHOCK.DISARM", "premia -30, manekin z bronia: DISARM (bron upuszczona)", has(m, "DISARM") or m.weaponAfter == nil,
                        "DISARM", ("%s, bron po %s"):format(K.join(m.statuses), s(m.weaponAfter)),
                        "brak = rzut ST nie dziala (G2): sprawdz !at_shock fallback on")
                end
                nxt()
            end) end,
            function(nxt) roll("FAIL_UNARMED", "RollBonus(SavingThrow,-30)", function(m)
                if not m.shockFamily then ctx:Skip("L6.SHOCK.DISADV", "bez broni", "Porazenie nie weszlo") return nxt() end
                if m.weaponBefore then
                    ctx:Skip("L6.SHOCK.DISADV", "utrudnienie bez broni", "manekin nadal ma bron w glownej rece (" .. s(m.weaponBefore) .. ")")
                else
                    ctx:Check("L6.SHOCK.DISADV", "premia -30, bez broni: AT_SHOCK_DISADV", has(m, "AT_SHOCK_DISADV"), "AT_SHOCK_DISADV", K.join(m.statuses))
                end
                nxt()
            end) end,
            function(nxt)   -- zapas Lua (bez wlaczania przelacznika): wymuszony k20 1 i 20
                ctx:CleanDummy(d)
                local r1 = FB.Roll(ctx.char, d, {d20 = 1})
                -- 2026-12-11 (R2.2): wynik Roll jest dobry (applied = true, k20 1 < ST 19), a po 1 s brak statusu u manekina. AT_SHOCK_FAILED ma czas 0
                -- (znika od razu), trwa dopiero AT_SHOCK_DISADV (1 tura, tylko bez broni w glownej rece) albo DISARM (dla manekina z bronia).
                -- Pomiar dodatkowy: statusy po 300 ms, bron w rece i kontrola, czy AT_SHOCK_DISADV nalozony wprost w ogole widac (HasStatus).
                local stEarly = nil
                ctx:Wait(300, function() stEarly = selected(d, {"DISARM", "AT_SHOCK_DISADV", "AT_SHOCK_FAILED"}) end)
                ctx:Wait(1000, function()
                    local st1 = selected(d, {"DISARM", "AT_SHOCK_DISADV", "AT_SHOCK_FAILED"})
                    local weapon1 = mainWeapon(d)
                    ctx:CleanDummy(d)
                    U.Osi("ApplyStatus", d, "AT_SHOCK_DISADV", 6.0, 1, ctx.char)   -- kontrola widocznosci statusu
                    ctx:Wait(300, function()
                    local control = selected(d, {"AT_SHOCK_DISADV"})
                    ctx:CleanDummy(d)
                    local r20 = FB.Roll(ctx.char, d, {d20 = 20})
                    ctx:Wait(1000, function()
                        local st20 = selected(d, {"DISARM", "AT_SHOCK_DISADV", "AT_SHOCK_FAILED"})
                        ctx:Measure("L6.SHOCK", {label = "zapas Lua", roll1 = O.Copy(r1), statuses1 = st1, statusesEarly = stEarly, weapon1 = weapon1,
                            controlDisadv = control, roll20 = O.Copy(r20), statuses20 = st20})
                        ctx:Check("L6.SHOCK.FALLBACK", "zapas Lua: k20 = 1 -> AT_SHOCK_FAILED -> efekt na manekinie", r1.applied and #st1 > 0, "efekt",
                            K.join(st1), ("k20 1: suma %s vs ST %s, bron %s, po 300 ms %s, kontrola DISADV %s"):format(s(r1.total), s(r1.dc), s(weapon1),
                                K.join(stEarly or {}), K.join(control)))
                        nxt()
                    end)
                    end)
                end)
            end,
        }, function()
            DR.ForceRolls(nil) ctx:Unforce()
            if d then U.Osi("RemoveStatus", d, "DISARM") ctx:CleanDummy(d) end
            for _, it in ipairs(pendingClean.items) do U.Osi("RequestDelete", it) end   -- VERIFY: RequestDelete przedmiotu (tez na ziemi)
            pendingClean.items = {}
            done()
        end)
    end})

-- ================================================================ L6.CORROSION
T.Add("live", {id = "L6.CORROSION", name = "Korozja I: status i kara KP z balansu (CORROSION_AC_PENALTY)", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_Lacerating"), timeout = 30000,
    run = function(ctx, done)
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L6.CORROSION", "Korozja", why) return done() end
            local d = l[1]
            ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
            local ac0, src = U.ArmorClass(d)
            local b0 = U.BoostCount(d, "AC")
            DR.ForceRolls({20, 20})
            ctx:RawCast(lac("Corrosion"), d, CAST_MS, function(ok, why2)
                DR.ForceRolls(nil) ctx:Unforce()
                ctx:Wait(800, function()
                    local on = famOn(d, "CORROSION")
                    local ac1 = U.ArmorClass(d)
                    local want = -R.balance.CORROSION_AC_PENALTY[1]
                    ctx:Measure("L6.CORROSION", {cast = ok, why = why2, status = on, turns = on and DR.StatusTurns(d, on) or nil, ac0 = ac0, ac1 = ac1,
                        acSource = src, acBoosts0 = b0, acBoosts1 = U.BoostCount(d, "AC")})
                    if not on then
                        ctx:Skip("L6.CORROSION", "Korozja", "status nie wszedl mimo k20 = 20 (pudlo?)")
                    elseif not (ac0 and ac1) then
                        ctx:Check("L6.CORROSION.STATUS", "Korozja na celu", true, "jest", on)
                        ctx:Skip("L6.CORROSION.AC", "kara KP", "KP nieczytelne (U.ArmorClass), boosty AC: " .. s(b0) .. " -> " .. s(U.BoostCount(d, "AC")))
                    else
                        ctx:Check("L6.CORROSION.STATUS", "Korozja na celu", true, "jest", on)
                        ctx:Check("L6.CORROSION.AC", "kara KP poziomu I", ac1 - ac0 == want, want, ac1 - ac0, ("KP %s -> %s (%s)"):format(s(ac0), s(ac1), s(src)))
                    end
                    ctx:CleanDummy(d)
                    done()
                end)
            end)
        end)
    end})

-- ================================================================ L6.MAIM
T.Add("live", {id = "L6.MAIM", name = "Okaleczenie z Gwozdzia: status, tury z kubka (Bis), przedluzenie", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_Aimed"), timeout = 40000,
    run = function(ctx, done)
        local sp = best(ctx.char, AIMED_RANKS)
        if sp == nil then ctx:Skip("L6.MAIM", "Okaleczenie", "postac nie ma Gwozdzia") return done() end
        local add = U.HasPassive(ctx.char, LS.PASSIVE) and R.balance.CUP_ADD_TURNS_BIS or R.balance.CUP_ADD_TURNS
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L6.MAIM", "Okaleczenie", why) return done() end
            local d = l[1]
            local function shot(cb)
                ctx:PrepTricks() ctx:ForceHit()
                ctx:RawCast(sp, d, CAST_MS, function(ok, why2)
                    ctx:Unforce()
                    ctx:Wait(800, function() cb(ok, why2, U.HasStatus(d, "AT_MAIMED"), DR.StatusTurns(d, "AT_MAIMED")) end)
                end)
            end
            ctx:CleanDummy(d)
            shot(function(ok, why2, on, t1)
                ctx:Measure("L6.MAIM", {shot = 1, cast = ok, why = why2, maimed = on, turns = t1, dummyMove = O.Movement(d, false)})
                if not on then ctx:Skip("L6.MAIM", "Okaleczenie", "brak AT_MAIMED po trafieniu Gwozdziem (pudlo?)") return done() end
                ctx:Check("L6.MAIM.TURNS", "nowe Okaleczenie: tury = " .. add .. (add ~= R.balance.CUP_ADD_TURNS and " (Bis)" or ""), t1 == add, add, s(t1))
                shot(function(_, _, on2, t2)
                    ctx:Measure("L6.MAIM", {shot = 2, maimed = on2, turns = t2})
                    local want = math.min(R.balance.CUP_MAX_TURNS, (t1 or 0) + add)
                    ctx:Check("L6.MAIM.EXTEND", "ponowne trafienie przedluza (maks. CUP_MAX_TURNS)", on2 and t2 == want, want, s(t2))
                    ctx:CleanDummy(d)
                    done()
                end)
            end)
        end)
    end})

-- ================================================================ L6.OVATION
T.Add("combo", {id = "L6.OVATION", name = "Owacja na stojaco: szczebel drabinki + 0 Trikow na koncu tury -> +1 Trik (albo odmowa przy Tempie)", layer = "L6",
    needsAT = true, minLevel = T.Lvl(Ladder.PASSIVE), timeout = 150000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, Ladder.PASSIVE) then ctx:Skip("L6.OVATION", "Owacja", "postac nie ma Drabinki") return done() end
        resetTC(ctx)
        if not inTurn(ctx) then ctx:Skip("L6.OVATION", "Owacja", "licznik tury nie widzi tury postaci") return done() end
        U.SetResource(ctx.char, 0, C.VANILLA_RESOURCES.ActionPoint)
        local rung, why = Ladder.Source(ctx.char, "crit")
        local step = (TC.Get(ctx.char) or {}).ladderStep
        if not rung then ctx:Skip("L6.OVATION", "Owacja", "drabinka nie dala szczebla w tej turze: " .. s(why)) return done() end
        local l0 = Ladder.Stats()
        ctx:Wait(800, function()   -- zwrot szczebla (RestoreResource w OnApplyFunctors) dochodzi chwile po ApplyStatus
            U.SetResource(ctx.char, 0)
            SH.Rebase(ctx.char)
            ctx:NextTurn(function(ok, why2)
            if not ok then ctx:Skip("L6.OVATION", "nowa tura", why2) return done() end
            ctx:Wait(1500, function()
                local l1 = Ladder.Stats()
                local paid = Tempo.PaidZero(ctx.char)
                local granted = (l1.ovation or 0) - (l0.ovation or 0)
                local refused = (l1.ovationRefused or 0) - (l0.ovationRefused or 0)
                ctx:Measure("L6.OVATION", {rung = rung, why = why, ladderStep = step, tempoPaidZero = paid, granted = granted, refused = refused,
                    tricksAtTurn = ctx:Tricks(), status = U.HasStatus(ctx.char, Ladder.OVATION_STATUS), tempo = O.Copy(Tempo.Last(ctx.char))})
                if paid then
                    ctx:Check("L6.OVATION.TEMPO", "Tempo wyplacilo premie za 0 Trikow: Owacja odmawia", granted == 0 and refused == 1, "0 / odmowa 1",
                        ("%d / %d"):format(granted, refused))
                else
                    ctx:Check("L6.OVATION.GRANT", "Owacja: +1 Trik (" .. Ladder.OVATION_STATUS .. ")", granted == 1, 1, granted,
                        ("szczebel %s (%s), Triki na starcie %s"):format(s(rung), s(why), s(ctx:Tricks())))
                end
                done()
            end)
            end)
        end)
    end})

-- ================================================================ L6.CURTAIN
T.Add("live", {id = "L6.CURTAIN", name = "Podniesienie kurtyny: odblokowane przez Oklaski, prawdziwy rzut AT_Curtain_Active", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_Curtain_Active"), timeout = 30000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, SH.CURTAIN_SOURCE) then
            ctx:Skip("L6.CURTAIN", "Kurtyna", "postac nie ma Oklaskow (wybor B)") return done()
        end
        local has = U.HasSpell(ctx.char, "AT_Curtain_Active")
        ctx:Check("L6.CURTAIN.UNLOCKED", "AT_Curtain_Active w spellbooku (UnlockSpell z AT_Audience)", has, "jest", yn(has))
        local _, _, t0 = U.HP(ctx.char)
        local c0 = SH.Stats().curtain or 0
        ctx:RawCast("AT_Curtain_Active", ctx.char, 2500, function(ok, why)
            local _, _, t1 = U.HP(ctx.char)
            local c1 = SH.Stats().curtain or 0
            local want = R.balance.CURTAIN_ACTIVE_PER_LEVEL * ctx.classLevel
            ctx:Measure("L6.CURTAIN", {cast = ok, why = why, temp0 = t0, temp1 = t1, curtain0 = c0, curtain1 = c1, last = O.Copy(SH.Last(ctx.char))})
            ctx:Check("L6.CURTAIN.EVENT", "rzut -> AT_CURTAIN_EV -> Lua (licznik Kurtyny +1)", c1 == c0 + 1, c0 + 1, c1,
                "0 = StatusApplied AT_CURTAIN_EV (czas 0) nie doszedl do Lua")
            ctx:Check("L6.CURTAIN.THP", "tymczasowe PW +" .. want, (t1 or 0) - (t0 or 0) == want, want, s((t1 or 0) - (t0 or 0)))
            done()
        end)
    end})

-- ================================================================ L6.FASTHANDS
T.AddSync("live", {id = "L6.FASTHANDS", name = "poz. 6+: FastHands, akcje dodatkowe maks. >= 2", layer = "L6", needsAT = true, minLevel = 6,
    needsCombat = false,
    check = function(ctx)
        local has = U.HasPassive(ctx.char, O.FAST_HANDS)
        local cur, max = U.GetResource(ctx.char, C.VANILLA_RESOURCES.BonusActionPoint)
        ctx:Measure("L6.FASTHANDS", {passive = has, bonusActions = cur, bonusActionsMax = max, resources = O.Resources(ctx.char)})
        ctx:Check("L6.FASTHANDS.PASSIVE", "pasywka FastHands", has, "jest", yn(has))
        return (max and max >= 2) and "PASS" or "FAIL", ">= 2", s(max), "maks. akcji dodatkowych (ActionResources)"
    end})

-- ================================================================ L6.TELE
-- VERIFY: Osi.UseSpell(caster, spell, target, target2, withoutMove) (MindWeaver story_header.div :1060): target = przenoszona postac,
-- target2 = manekin-znacznik jako punkt docelowy. Brak przeniesienia przy ST 99 = sciezka niedostepna przez Osi: SKIP z danymi.
local function castTele(ctx, target, marker)
    local ok = U.Osi("UseSpell", ctx.char, Tele.SPELL, target, marker, 0)
    if not ok then ok = U.Osi("UseSpell", ctx.char, Tele.SPELL, target) end
    return ok
end

T.Add("combo", {id = "L6.TELE", name = "Teleportujacy strzal: wrog ST 1 / 99, sojusznik, ladowanie (UseSpell z celem-znacznikiem)", layer = "L6",
    needsAT = true, timeout = 90000,
    run = function(ctx, done)
        local enemy, marker
        local function one(id, target, label, cb)
            local p0, st0 = savePos(target), Tele.Stats()
            local ok = castTele(ctx, target, marker)
            ctx:Wait(5000, function()
                local p1, st1 = savePos(target), Tele.Stats()
                local m = {label = label, cast = ok, moved = moved(p0, p1), from = p0, to = p1, markerDist = U.Distance(target, marker),
                    stats0 = O.Copy(st0), stats1 = O.Copy(st1), last = O.Copy(Tele.Last(U.Guid(target))), statuses = selected(target, {Tele.LIVE, Tele.GO, Tele.RESIST, "RESURRECTING"})}
                ctx:Measure("L6.TELE", m)
                restorePos(target, p0)
                cb(m)
            end)
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(3, function(l, why)
                if not l then ctx:Skip("L6.TELE", "Teleport", why) return done() end
                enemy, marker = l[2], l[3]
                local x, y, z = U.Position(ctx.char)
                if x then U.Osi("TeleportToPosition", marker, x - 4.0, y, z + 4.0, "", 0, 0, 0, 0, 1) end
                if not U.HasSpell(ctx.char, Tele.SPELL) then
                    U.Osi("AddSpell", ctx.char, Tele.SPELL, 0, 1)   -- jak !at_tele give (Mechanics/Teleporting.lua)
                    pendingClean.teleGiven = true
                end
                ctx:Wait(800, nxt) end) end,
            function(nxt)
                local ok, why = Tele.ApplyDC(1)
                pendingClean.teleDC = ok
                -- Odczyt zwrotny (R2.2 2026-12-11): ApplyDC oddaje NOWA tablice, a nie to, co jest w Ext.Stats; log gry pokazal AT_TELE_GO (sukces
                -- rzutu = wrog oblal) takze przy ST 1, wiec zapisu ST nie bylo widac. Mierzymy, co faktycznie siedzi w spellu po zapisie.
                local okR, stR = pcall(Ext.Stats.Get, Tele.SPELL)
                local readback = nil
                if okR and stR ~= nil then
                    local okF, v = pcall(function() return stR.OriginSpellRoll end)
                    readback = okF and O.Copy(v) or ("blad odczytu: " .. s(v))
                end
                ctx:Measure("L6.TELE", {label = "ST 1", ok = ok, roll = why, readback = readback, mode = Tele.Mode()})
                if not ok then ctx:Skip("L6.TELE.DC1", "ST 1", "zmiana ST w Ext.Stats nieudana: " .. s(why)) return nxt() end
                ctx:CleanDummy(enemy)
                one("L6.TELE.DC1", enemy, "wrog ST 1 (zawsze zdaje)", function(m)
                    if not m.cast then ctx:Skip("L6.TELE.DC1", "rzut", "Osi.UseSpell nieudane") return nxt() end
                    ctx:Check("L6.TELE.DC1", "wrog zdaje (ST 1): zostaje na miejscu", (m.moved or 0) < 0.5, "< 0,5 m", s(m.moved),
                        ("resisted %s -> %s"):format(s(m.stats0.resisted), s(m.stats1.resisted)))
                    nxt()
                end)
            end,
            function(nxt)
                local ok, why = Tele.ApplyDC(99)
                pendingClean.teleDC = pendingClean.teleDC or ok
                if not ok then ctx:Skip("L6.TELE.DC99", "ST 99", "zmiana ST nieudana: " .. s(why)) return nxt() end
                ctx:CleanDummy(enemy)
                one("L6.TELE.DC99", enemy, "wrog ST 99 (zawsze oblewa)", function(m)
                    local any = (m.stats1.landed or 0) + (m.stats1.resisted or 0) + (m.stats1.go or 0) > (m.stats0.landed or 0) + (m.stats0.resisted or 0) + (m.stats0.go or 0)
                    if (m.moved or 0) < 0.5 and not any then
                        ctx:Skip("L6.TELE.DC99", "wrog oblewa: przeniesienie",
                            "brak przeniesienia i zdarzen Teleportu: Osi.UseSpell z celem-znacznikiem nie wykonuje Teleportation (VERIFY); recznie checklista T P1")
                    else
                        ctx:Check("L6.TELE.DC99", "wrog oblewa (ST 99): przeniesiony", (m.moved or 0) >= 1.0, ">= 1 m", s(m.moved), s((m.last or {}).kind))
                    end
                    nxt()
                end)
            end,
            function(nxt)
                local ally
                for _, p in ipairs(U.PartyMembers()) do
                    local okD, dead = U.Osi("IsDead", p)
                    if U.Guid(p) ~= ctx.g and not (okD and U.Truthy(dead)) then ally = p break end
                end
                if ally == nil then ctx:Skip("L6.TELE.ALLY", "sojusznik", "brak drugiej zywej postaci w druzynie") return nxt() end
                one("L6.TELE.ALLY", ally, "sojusznik (bez rzutu)", function(m)
                    if (m.moved or 0) < 0.5 and (m.stats1.landed or 0) == (m.stats0.landed or 0) then
                        ctx:Skip("L6.TELE.ALLY", "sojusznik", "brak przeniesienia (UseSpell z celem-znacznikiem, VERIFY); recznie checklista T P1/P3")
                    else
                        ctx:Check("L6.TELE.ALLY", "sojusznik przeniesiony bez rzutu, wynik ladowania", (m.moved or 0) >= 1.0, ">= 1 m", s(m.moved), s((m.last or {}).kind))
                    end
                    nxt()
                end)
            end,
        }, function()
            if pendingClean.teleDC then pcall(Tele.ApplyDC, "reset") pendingClean.teleDC = false end
            if pendingClean.teleGiven then U.Osi("RemoveSpell", ctx.char, Tele.SPELL, 1) pendingClean.teleGiven = false end
            done()
        end)
    end})

-- ================================================================ L6.ACE_MISS
T.Add("live", {id = "L6.ACE_MISS", name = "As w rekawie z AT_TEST_MISS: pudlo -> znacznik, trafienie -> zwrot +1", layer = "L6",
    needsAT = true, minLevel = T.Lvl("AT_Lacerating"), timeout = 45000,
    run = function(ctx, done)
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L6.ACE_MISS", "As", why) return done() end
            local d = l[1]
            local marked = false
            T.Seq(ctx, {
                function(nxt)
                    ctx:CleanDummy(d) ctx:Apply(d, FAM.POISONED.I, 3) ctx:PrepTricks() ctx:Unforce()
                    U.Osi("ApplyStatus", ctx.char, MISS, -1.0, 1, ctx.char)   -- jak !at_force miss on (Tests/Force.lua:44)
                    pendingClean.miss = true
                    ctx:Wait(400, function()
                        local hp0 = U.HP(d)
                        ctx:Cast(lac("Burn"), d, CAST_MS, function()
                            U.Osi("RemoveStatus", ctx.char, MISS)
                            pendingClean.miss = false
                            local hit = (U.HP(d) or 0) < (hp0 or 0)
                            marked = U.HasStatus(d, "AT_ACE_MARK")
                            ctx:Measure("L6.ACE_MISS", {step = "pudlo", hp0 = hp0, hp1 = U.HP(d), hit = hit, mark = marked, ace = O.Copy(Ace.Stats())})
                            if hit then ctx:Skip("L6.ACE_MISS.MARK", "pudlo", "mimo AT_TEST_MISS trafienie (2 x k20 = 20?)") return nxt() end
                            ctx:Check("L6.ACE_MISS.MARK", "pudlo skillem (AT_TEST_MISS): znacznik Asa na celu", marked, "jest", yn(marked))
                            nxt()
                        end)
                    end)
                end,
                function(nxt)
                    if not marked then ctx:Skip("L6.ACE_MISS.REFUND", "zwrot", "brak znacznika") return nxt() end
                    ctx:PrepTricks() ctx:ForceHit()
                    local a, r0, lad0 = ctx:Tricks(), Ace.Stats().refunds or 0, Ladder.Stats().granted or 0
                    ctx:Cast(lac("Burn"), d, CAST_MS, function()
                        local r1 = Ace.Stats().refunds or 0
                        ctx:Measure("L6.ACE_MISS", {step = "trafienie", tricks0 = a, tricks1 = ctx:Tricks(), refunds0 = r0, refunds1 = r1, last = O.Copy(Ace.Last())})
                        balance(ctx, "L6.ACE_MISS.REFUND", "trafienie oznaczonego celu z moim debuffem: -1 +1", a, lad0,
                            ("zwroty Asa %d -> %d"):format(r0, r1))
                        ctx:Unforce()
                        nxt()
                    end)
                end,
            }, function() U.Osi("RemoveStatus", ctx.char, MISS) pendingClean.miss = false ctx:Unforce() ctx:CleanDummy(d) done() end)
        end)
    end})

return true
