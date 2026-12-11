-- live (flaky): kluczowe mechaniki v1.0 przez prawdziwy rzut (Osi.UseSpell) we wrogiego manekina, w walce
-- (runner: EnsureCombat + tura postaci + pomiar cost=game|runner). Przeniesione ze starej klasy (Tests/Cases/Live.lua,
-- Live_P34.lua) i dopisane dla v1.0: koszt Rozdzierajacej, Moc dopiero na 2. strzale, As w rekawie (w Atucie od poz. 1),
-- Salwa (koszt, Moc), Szybkie sztuczki 1/2/4, Uklon, znacznik 1. skilla (Strzal teleportujacy), Kurtyna,
-- Detonator (3 rozne DoT-y, cios, zabojstwo +3). Tempo: L1.TEMPO (TempoCases.lua), Tarcza: L2.SHIELD2 (ShieldCases.lua),
-- Rozszczepiony: L2.SPLIT2 (SplittingCases.lua), rzut k20: L2.DROLL2.* (DebuffRollCases.lua).
-- Osi.UseSpell omija koszt, Cooldown i warunki (raport 21:59 starej klasy): czysty koszt = ctx:CheckCost (tylko cost=game,
-- inaczej N/A), bilans ze zwrotem = ctx:CheckTricks (obie sciezki). Prawdziwa sciezka gracza: !at_watch (Tests/Watch.lua).
-- Kazdy przypadek sprzata po sobie (wymuszone rzuty k20, pozycja postaci); runner zdejmuje nowe statusy postaci i manekiny.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local DET = Ext.Require("Mechanics/Detonator.lua")
local SEN = Ext.Require("Mechanics/Sentinel.lua")
local PIE = Ext.Require("Mechanics/Piercing.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local SH = Ext.Require("Mechanics/Shield.lua")
local Ladder = Ext.Require("Mechanics/Ladder.lua")
local Audience = Ext.Require("Mechanics/Audience.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")

local CAST_MS = 4000
-- Strefa i teleport + cios koncza sie pozniej niz 4 s (pomiar w grze starej klasy 2026-11-30: CastedSpell Przebijajacego > 5 s).
local EFFECT_MS = 15000
local s, yn = K.s, K.yn
local function now() return Ext.Utils.MonotonicTime() end
local function hp(d) return (U.HP(d)) end

-- ---------------------------------------------------------------- pomocniki
-- Najwyzsza ranga, ktora postac ma (osobny spell na range, D5); list od najwyzszej.
local function best(char, list)
    for _, sp in ipairs(list) do if U.HasSpell(char, sp) then return sp end end
    return list[#list]
end

-- Wariant Rozdania (Bleed, Poison, Burn, Bane).
local function lac(char, fam)
    return best(char, {"AT_Lacerating"}) .. "_" .. fam
end

-- Rodzina lekkiego debuffu z rejestru (id: BLEEDING, POISONED, BURNING, BANE) i czy jest na celu (dowolny poziom).
-- Od 2026-12-04 rodzina ma poziomy (DoT I-V, Zguba I-II); I/II to skroty do poziomow 1 i 2 (Apply w testach).
local FAM = {}
for _, f in ipairs(R.debuffFamilies or {}) do
    local lv = f.poziomy or {}
    FAM[f.id] = {id = f.id, poziomy = lv, I = lv[1], II = lv[2]}
end
local function famOn(d, id)
    local f = FAM[id]
    if f == nil then return false end
    for _, n in ipairs(f.poziomy) do if U.HasStatus(d, n) then return true end end
    return false
end

-- Zwroty z innych zrodel w czasie rzutu: drabinka (krytyk przy wymuszonym trafieniu, zabojstwo). Migawka przed rzutem.
local function snap() return {ladder = Ladder.Stats().granted or 0} end
local function extra(sn) return (Ladder.Stats().granted or 0) - sn.ladder end

-- Bilans Trickow; +1 przy rownoczesnym zwrocie drabinki = SKIP z powodem (nie FAIL testowanej mechaniki).
local function balance(ctx, id, name, want, sn, msg)
    local got = ctx:Tricks()
    if got ~= want and sn and extra(sn) > 0 and got == want + 1 then
        return ctx:Skip(id, name, ("bilans %s zamiast %s: w tym czasie drabinka dala zwrot (krytyk?), powtorz test"):format(s(got), s(want)))
    end
    return ctx:CheckTricks(id, name, got == want, want, got, msg)
end

-- Pozycja postaci przed testem i powrot po (teleport Detonatora / Znikajacego lucznika przesuwa postac).
-- Osi.TeleportToPosition(obj, x, y, z, event, ...): Gustav Act1b_CRE_Brewery.txt:199 (Mechanics/Vanish.lua).
local function savePos(ctx) local x, y, z = U.Position(ctx.char) return {x, y, z} end
local function restorePos(ctx, p)
    if p and p[1] then U.Osi("TeleportToPosition", ctx.char, p[1], p[2], p[3], "", 0, 0, 0, 0, 1) end
end

-- Martwy manekin wypada z puli przebiegu (Ctx:Dummies dorobi nowy); Osi.RequestDeleteTemporary jak w sprzataniu runnera.
local function dropDummy(ctx, d)
    for i, x in ipairs(ctx.dummies) do
        if x == d then table.remove(ctx.dummies, i) break end
    end
    if not U.Osi("RequestDeleteTemporary", d) then U.Osi("RequestDelete", d) end
end

-- ---------------------------------------------------------------- Rozdzierajaca strzala + Moc + As w rekawie (poz. 1)
-- 1) czysty cel: koszt 1, bez zwrotu, debuff, bez Mocy; 2) ten sam cel (moj debuff): Moc AT_MOC_DMG na 2. strzale;
-- 3) pudlo w cel z moim debuffem: znacznik Asa; 4) trafienie: -1 +1 (As w rekawie).
T.Add("live", {id = "L2.LACERATING", name = "Rozdzierajaca: koszt 1, Moc dopiero na 2. strzale, As w rekawie", layer = "L2",
    needsAT = true, minLevel = T.Lvl("AT_Lacerating"), timeout = 60000,
    run = function(ctx, done)
        local d, a, missOk
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L2.LACERATING", "Rozdzierajaca", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)   -- 1. czysty cel
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                DR.ForceRolls({20, 20})   -- rzut k20 wymuszony: sukces (porazki: L2.DROLL2.LACERATING)
                local p0, sn = Power.Stats(), snap()
                a = ctx:Tricks()
                ctx:Cast(lac(ctx.char, "Bleed"), d, CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L2.LACERATING", "rzut", why) return done() end
                    ctx:CheckCost("L2.LACERATING.COST", "koszt 1 Trick", ctx:Tricks() == a - 1, a - 1, ctx:Tricks())
                    balance(ctx, "L2.LACERATING.NO_REFUND_CLEAN", "czysty cel: bilans -1 (bez zwrotu)", a - 1, sn)
                    ctx:Check("L2.LACERATING.DEBUFF", "Krwawa rana na celu", famOn(d, "BLEEDING"), "jest", yn(famOn(d, "BLEEDING")))
                    local p1, last = Power.Stats(), Power.Last() or {}
                    local dFull = (p1.full or 0) - (p0.full or 0)
                    ctx:Check("L2.MOC.FIRST_SHOT", "1. strzal w czysty cel: bez Mocy (debuff z tego strzalu wchodzi po zdarzeniu Mocy)",
                        dFull == 0 and last.applied == false, "bez Mocy", ("Moc +%d, ostatnio: %s"):format(dFull, s(last.reason or last.status)))
                    nxt()
                end)
            end,
            function(nxt)   -- 2. ten sam cel: ma moja Krwawa rane
                ctx:PrepTricks() ctx:ForceHit()
                DR.ForceRolls({20, 20})
                local p0, sn = Power.Stats(), snap()
                a = ctx:Tricks()
                ctx:Cast(lac(ctx.char, "Poison"), d, CAST_MS, function()
                    local p1, last = Power.Stats(), Power.Last() or {}
                    local dFull = (p1.full or 0) - (p0.full or 0)
                    ctx:Check("L2.MOC.SECOND_SHOT", "2. strzal (cel z moim debuffem): Moc " .. Power.DMG.full,
                        dFull == 1 and last.applied == true and last.status == Power.DMG.full, "+1, " .. Power.DMG.full,
                        ("+%d, ostatnio %s (cel mial %s)"):format(dFull, s(last.status), s(last.because)))
                    balance(ctx, "L2.LACERATING.NO_REFUND_DEBUFFED", "cel z moim debuffem: bilans -1 (Rozdzierajaca bez zwrotu)", a - 1, sn)
                    ctx:Check("L2.LACERATING.DEBUFF_2", "Zatrucie na celu (kubek)", famOn(d, "POISONED"), "jest",
                        yn(famOn(d, "POISONED")))
                    nxt()
                end)
            end,
            function(nxt)   -- 3. pudlo w cel z moim debuffem
                ctx:CleanDummy(d) ctx:Apply(d, FAM.POISONED.I, 3) ctx:PrepTricks()
                local ids = {"L2.ACE.MISS_BALANCE", "L2.ACE.MISS_NO_DEBUFF", "L2.ACE.MARK_ON_MISS"}
                ctx:ForceMiss(d, function(okMiss, info)
                    if not okMiss then
                        for _, id in ipairs(ids) do ctx:Skip(id, "pudlo", "wymuszone pudlo niepotwierdzone: " .. info) end
                        return nxt()
                    end
                    a = ctx:Tricks()
                    local hp0, sn = hp(d), snap()
                    ctx:Cast(lac(ctx.char, "Burn"), d, CAST_MS, function()
                        local hit = (hp(d) or 0) < (hp0 or 0) or famOn(d, "BURNING")
                        if hit then
                            for _, id in ipairs(ids) do ctx:Skip(id, "pudlo", "mimo " .. info .. " strzal trafil (naturalna 20?)") end
                            return nxt()
                        end
                        missOk = true
                        balance(ctx, ids[1], "pudlo: bilans -1, bez zwrotu", a - 1, sn, info)
                        ctx:Check(ids[2], "pudlo: bez Rozzarzenia", not famOn(d, "BURNING"), "brak", yn(famOn(d, "BURNING")))
                        ctx:Check(ids[3], "pudlo skillem: znacznik Asa na celu", U.HasStatus(d, "AT_ACE_MARK"), "jest", yn(U.HasStatus(d, "AT_ACE_MARK")))
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- 4. trafienie oznaczonego celu z moim debuffem: -1 +1
                if not missOk then
                    ctx:Skip("L2.ACE.REFUND", "As: zwrot", "brak potwierdzonego pudla w kroku wczesniej")
                    ctx:Skip("L2.ACE.MARK_REMOVED", "As: zdjecie znacznika", "brak potwierdzonego pudla w kroku wczesniej")
                    return nxt()
                end
                ctx:PrepTricks() ctx:ForceHit()   -- ForceHit zdejmuje KP +100 z manekina (Unforce)
                local r0, sn = Ace.Stats().refunds or 0, snap()
                a = ctx:Tricks()
                ctx:Cast(lac(ctx.char, "Burn"), d, CAST_MS, function()
                    local r1 = Ace.Stats().refunds or 0
                    balance(ctx, "L2.ACE.REFUND", "trafienie oznaczonego celu z moim debuffem: -1 +1 (As w rekawie)", a, sn,
                        ("zwroty Asa %d -> %d, ostatnio %s"):format(r0, r1, s((Ace.Last() or {}).why)))
                    ctx:Check("L2.ACE.MARK_REMOVED", "znacznik znika po trafieniu", not U.HasStatus(d, "AT_ACE_MARK"), "brak",
                        yn(U.HasStatus(d, "AT_ACE_MARK")))
                    ctx:Unforce()
                    nxt()
                end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

-- ---------------------------------------------------------------- Salwa sztuczek (poz. 2): koszt 2, Moc na kazdym celu z moim debuffem
-- 3 manekiny co 2,5 m, cel = srodkowy (strefa 3 m). Zguba (moj debuff bez obrazen) na 1. i 2., trzeci czysty.
-- Rzut k20 wymuszony na porazke (3 cele x do 3 strzal = 9 k20): bez nowych debuffow (Moc liczy stan sprzed strzalu;
-- strzaly i rzuty sprawdza L2.VOLLEY3 w Tests/Cases/VolleyCases.lua).
T.Add("live", {id = "L2.VOLLEY", name = "Salwa: koszt 2, pelna Moc na celach z moim debuffem", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Volley"), timeout = 40000,
    run = function(ctx, done)
        local ds
        local sp = best(ctx.char, {"AT_Volley"}) .. "_BloodMist"
        local kind = ((T.Spell(sp) or {}).moc == "polowa") and "half" or "full"
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(3, function(l, why)
                if not l then ctx:Skip("L2.VOLLEY", "Salwa", why) return done() end
                ds = l nxt() end) end,
            function(nxt)
                for _, d in ipairs(ds) do ctx:CleanDummy(d) end
                ctx:Apply(ds[1], FAM.BANE.I, 3)
                ctx:Apply(ds[2], FAM.BANE.I, 3)
                ctx:PrepTricks() ctx:ForceHit()
                DR.ForceRolls({1, 1, 1, 1, 1, 1, 1, 1, 1})
                local a, p0, sn = ctx:Tricks(), Power.Stats(), snap()
                local hpv = {}
                for i, d in ipairs(ds) do hpv[i] = hp(d) end
                ctx:Cast(sp, ds[2], CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L2.VOLLEY", "rzut", why) return done() end
                    ctx:Wait(1000, function()
                        local p1 = Power.Stats()
                        local dk, dc = (p1[kind] or 0) - (p0[kind] or 0), (p1.clean or 0) - (p0.clean or 0)
                        ctx:CheckCost("L2.VOLLEY.COST", "koszt 2 Tricki (" .. sp .. ")", ctx:Tricks() == a - 2, a - 2, ctx:Tricks())
                        balance(ctx, "L2.VOLLEY.NO_REFUND", "bilans -2 (Salwa bez zwrotu)", a - 2, sn)
                        -- V5 (test 2026-12-04): strefa Deszczu nie zawsze obejmuje wszystkie manekiny; oczekiwania z faktycznie trafionych
                        local wantK, wantC = 0, 0
                        for i, d in ipairs(ds) do
                            local h = hp(d)
                            if h and hpv[i] and h < hpv[i] then
                                if i <= 2 then wantK = wantK + 1 else wantC = wantC + 1 end
                            end
                        end
                        ctx:Check("L2.VOLLEY.MOC", ("Moc (%s) na trafionych celach z moim debuffem (%d), czyste bez Mocy (%d)"):format(kind, wantK, wantC),
                            wantK >= 1 and dk == wantK and dc >= wantC, ("%s +%d, bez Mocy +%d"):format(kind, wantK, wantC),
                            ("%s +%d, bez Mocy +%d"):format(kind, dk, dc), "trafione liczone po spadku PW manekina")
                        ctx:Unforce()
                        nxt()
                    end)
                end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

-- ---------------------------------------------------------------- Szybkie sztuczki (poz. 4): doplata 1, 2, 4 w jednej turze
-- Bez przelacznika (2026-12-10): przed 1. uzyciem zuzyta akcja (zwykly atak, ctx:SpendAction), potem kazde uzycie: rzut z doplata,
-- licznik tury +1 (AT_QUICK_EV), nowy prog po rzucie (QT.SWAP defer). Akcja zostaje 0 przez cala serie.
-- Swieza tura (licznik 0), gdy wczesniejszy przypadek uzyl Szybkich sztuczek w tej turze.
T.Add("live", {id = "L2.QUICK", name = "Szybkie sztuczki: progi 1, 2, 4 w jednej turze po zuzyciu akcji, bez akcji, licznik", layer = "L2", needsAT = true,
    minLevel = T.Lvl(QT.PASSIVE), timeout = 60000 + 90000,
    run = function(ctx, done)
        local d, max
        local WANT = {1, 2, 4}
        local function uses() return (TC.Get(ctx.char) or {}).quick or 0 end
        local function step(i)
            return function(nxt)
                local want, id = WANT[i], "L2.QUICK." .. i
                ctx:CleanDummy(d) ctx:ForceHit()
                ctx:SpendAction(d, function(how)
                    U.SetResource(ctx.char, max)
                    local cur, st = QT.CurrentCost(ctx.char), U.HasStatus(ctx.char, QT.StatusFor(want))
                    ctx:Check(id .. ".THRESHOLD", ("%d. uzycie: prog %d"):format(i, want), cur == want and st, ("%d + %s"):format(want, QT.StatusFor(want)),
                        ("%s, status %s"):format(s(cur), yn(st)))
                    local a, ap, u0 = ctx:Tricks(), ctx:AP(), uses()
                    ctx:Check(id .. ".ACTION_SPENT", "akcja zuzyta przed rzutem", ap == 0, 0, s(ap), how)
                    ctx:RawCast(lac(ctx.char, "Bleed"), d, CAST_MS, function()
                        local ap1 = ctx:AP()
                        ctx:CheckAction(id .. ".NO_ACTION", "bez kosztu akcji", ap1 == ap, ap, ap1)
                        if max < 1 + want then
                            ctx:Skip(id .. ".TRICKS", "koszt 1 + " .. want, ("pula %d < %d"):format(max, 1 + want))
                        else
                            ctx:CheckCost(id .. ".TRICKS", ("koszt 1 + doplata %d"):format(want), ctx:Tricks() == a - 1 - want, a - 1 - want, ctx:Tricks())
                        end
                        local u1 = uses()
                        ctx:Check(id .. ".COUNTED", "licznik uzyc +1 (AT_QUICK_EV)", u1 == u0 + 1, u0 + 1, u1)
                        -- nowy prog dopiero po zakonczeniu rzutu (SWAP defer: CastedSpell / DEFER_MS)
                        local nextWant = WANT[i + 1] or 8
                        ctx:Poll((QT.DEFER_MS or 4000) + 1000, function() return QT.CurrentCost(ctx.char) == nextWant end, function()
                            nxt()
                        end)
                    end)
                end)
            end
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L2.QUICK", "Szybkie sztuczki", why) return done() end
                d = l[1]
                local _, m = U.GetResource(ctx.char)
                max = m or 0
                nxt() end) end,
            function(nxt)
                if uses() == 0 then return nxt() end
                ctx:NextTurn(function(ok, why)
                    if not ok then ctx:Skip("L2.QUICK", "swieza tura", why) return done() end
                    nxt()
                end)
            end,
            step(1), step(2), step(3),
            function(nxt)
                local cur = QT.CurrentCost(ctx.char)
                ctx:Check("L2.QUICK.NEXT_8", "po 3 uzyciach: ostatni prog QUICK_COSTS", cur == R.balance.QUICK_COSTS[math.min(4, #R.balance.QUICK_COSTS)], R.balance.QUICK_COSTS[math.min(4, #R.balance.QUICK_COSTS)], s(cur))
                ctx:Unforce()
                nxt()
            end,
        }, done)
    end})

-- ---------------------------------------------------------------- Uklon (wybor B, poz. 3): nastepny skill bez Trickow
T.Add("live", {id = "L3.BOW", name = "Uklon: AT_BOW_FREE, pierwszy skill bez Trickow, znacznik znika po skillu", layer = "L3", needsAT = true,
    minLevel = T.Lvl("AT_TakeABow"), timeout = 30000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, "AT_LongShow") then   -- Bis daje Uklon (autor 2026-12-03)
            ctx:Skip("L3.BOW", "Uklon", "postac nie ma Uklonu (wybor B)")
            return done()
        end
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L3.BOW", "Uklon", why) return done() end
            local d = l[1]
            U.Osi("RemoveStatus", ctx.char, Bow.STATUS)
            U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
            ctx:RawCast("AT_TakeABow", ctx.char, 2500, function()
                local on = U.HasStatus(ctx.char, Bow.STATUS)
                ctx:Check("L3.BOW.STATUS", "Uklon naklada AT_BOW_FREE", on, "jest", yn(on))
                if not on then return done() end
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                local a, used0 = ctx:Tricks(), Bow.Stats().used or 0
                ctx:RawCast(lac(ctx.char, "Bleed"), d, CAST_MS, function()
                    ctx:CheckCost("L3.BOW.FREE", "skill po Uklonie: 0 Trickow", ctx:Tricks() == a, a, ctx:Tricks())
                    local still, used1 = U.HasStatus(ctx.char, Bow.STATUS), Bow.Stats().used or 0
                    ctx:Check("L3.BOW.CONSUMED", "znacznik znika po pierwszym skillu", not still and used1 == used0 + 1, "brak, uzycia +1",
                        ("%s, uzycia %d -> %d"):format(yn(still), used0, used1))
                    ctx:Unforce()
                    done()
                end)
            end)
        end)
    end})

-- ---------------------------------------------------------------- Kurtyna (wybor B, poz. 3): aktywna zdolnosc, PW poza limitem Tarczy
-- VERIFY w grze: AT_Curtain_Active (rzut z paska) -> AT_CURTAIN_EV dochodzi do Lua -> temp HP +2 x poziom, koszt 2 Triki, bez akcji.
-- Test live wola SH.OnCurtain wprost (komenda !at_shield curtain); prawdziwy rzut spella sprawdza autor w grze.
T.Add("live", {id = "L3.CURTAIN", name = "Kurtyna: PW = CURTAIN_ACTIVE_PER_LEVEL x poziom, poza limitem Tarczy", layer = "L3",
    needsAT = true, minLevel = T.Lvl(SH.CURTAIN_SOURCE), timeout = 10000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, SH.CURTAIN_SOURCE) then
            ctx:Skip("L3.CURTAIN", "Kurtyna", "postac nie ma Oklaskow (wybor B; odblokowuja Kurtyne)")
            return done()
        end
        local g = U.Guid(ctx.char)
        local before = SH.Load(g).granted or 0
        local _, _, t0 = U.HP(ctx.char)
        local r = SH.OnCurtain(ctx.char, "test")
        local _, _, t1 = U.HP(ctx.char)
        local want = R.balance.CURTAIN_ACTIVE_PER_LEVEL * ctx.classLevel
        ctx:Check("L3.CURTAIN.GRANT", "OnCurtain: +PW x poziom (walka)", r == "applied" and (t1 or 0) - (t0 or 0) == want, want, s((t1 or 0) - (t0 or 0)) .. " " .. s(r))
        ctx:Check("L3.CURTAIN.NO_LIMIT", "Kurtyna nie rusza licznika Tarczy (granted)", (SH.Load(g).granted or 0) == before, before, s(SH.Load(g).granted))
        SH.EndCombat(ctx.char, "test kurtyna")
        done()
    end})

-- ---------------------------------------------------------------- Wymierzony strzal (poz. 5): koszt 2, bez statusow ruchu, raz na ture
T.Add("live", {id = "L2.AIMED", name = "Wymierzony: koszt 2, bez statusow ruchu na strzelcu", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Aimed"), timeout = 30000,
    run = function(ctx, done)
        local sp = best(ctx.char, {"AT_Aimed_III", "AT_Aimed_II", "AT_Aimed"})
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("L2.AIMED", "Wymierzony", why) return done() end
            local d = l[1]
            ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
            local a, sn = ctx:Tricks(), snap()
            ctx:Cast(sp, d, CAST_MS, function(_, _, fired)
                fired = T.Fired(fired, sp)
                local legacy = U.HasStatus(ctx.char, "AT_AIMED_ROOTED") or U.HasStatus(ctx.char, "AT_AIMED_SLOWED")
                ctx:Check("L2.AIMED.CASTABLE", "rzucalny (" .. sp .. ")", #fired > 0 or ctx:Tricks() == a - 2, "rzut", ("zdarzenia %d, Tricki %s"):format(#fired, s(ctx:Tricks())))
                ctx:CheckCost("L2.AIMED.COST", "koszt 2", ctx:Tricks() == a - 2, a - 2, ctx:Tricks())
                balance(ctx, "L2.AIMED.NO_REFUND", "bilans -2 (czysty cel)", a - 2, sn)
                ctx:Check("L2.AIMED.NO_SELF_STATUS", "bez statusow ruchu na sobie (" .. sp .. "; decyzja 2026-12-11)", not legacy, "brak", yn(legacy))
                ctx:Skip("L2.AIMED.ONCE_PER_TURN", "drugi raz w turze zablokowany",
                    "Osi.UseSpell omija Cooldown; dane: S.COOLDOWN.*; prawdziwa sciezka: !at_watch (cooldown OK / ZLA BLOKADA)")
                ctx:Unforce()
                done()
            end)
        end)
    end})

-- ---------------------------------------------------------------- Szybka reka (poz. 4): zwrot max(1, mod Cha)
T.Add("live", {id = "L2.SLEIGHT", name = "Szybka reka: zwrot max(1, mod Cha)", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_Sleight"), timeout = 15000,
    run = function(ctx, done)
        local sp = best(ctx.char, {"AT_Sleight_III", "AT_Sleight_II", "AT_Sleight"})
        local cha = U.AbilityModifier(ctx.char, "Charisma")
        U.SetResource(ctx.char, 0)
        SH.Rebase(ctx.char)   -- zmiana puli przez test to nie wydanie Tricka (Tarcza)
        U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
        ctx:RawCast(sp, ctx.char, 3000, function()
            local _, max = U.GetResource(ctx.char)
            local want = cha and math.min(max or 99, math.max(1, cha)) or nil
            ctx:Check("L2.SLEIGHT.RESTORE", "zwrot max(1, mod Cha) (" .. sp .. ")", want ~= nil and ctx:Tricks() == want, s(want), s(ctx:Tricks()))
            ctx:Skip("L2.SLEIGHT.ONCE", "drugi raz w walce zablokowany", "Osi.UseSpell omija Cooldown; prawdziwa sciezka: !at_watch")
            done()
        end)
    end})

-- ---------------------------------------------------------------- Detonator (poz. 10)
-- Gotowy przy 3 roznych moich DoT-ach (Niedola nie liczy sie do progu); cios: 2k10 za kazdy moj debuff (bez limitu) + Moc + tiki
-- DoT-ow, czyszczenie, teleport do celu; zabojstwo ciosem w DET.KILL_MS: +3 Tricki (Osi.ApplyDamage ze zrodlem = postac).
T.Add("live", {id = "L4.DETO", name = "Detonator: 3 rozne DoT-y, cios, Moc, tiki, czyszczenie, teleport, zabojstwo +3", layer = "P4",
    needsAT = true, minLevel = T.Lvl(DET.SPELL), timeout = 70000,
    run = function(ctx, done)
        local d, probe, pos, hp0, dist0
        local function primed() return U.HasStatus(d, DET.MARK) end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(4, function(list, why)
                if not list then ctx:Skip("L4.DETO", "Detonator", why) return done() end
                probe, d = list[1], list[4] nxt() end) end,   -- bliski manekin do testu ciosu; najdalszy do teleportu
            function(nxt)
                ctx:CleanDummy(probe)
                U.Osi("SetHitpointsPercentage", probe, 100.0)
                -- Blad testu (raporty 2026-12-11 R2.2: "spadek PW: -258 / -240" = PW WZROSLY): SetHitpointsPercentage zapisuje sie w encji
                -- z opoznieniem, a PW czytano od razu, wiec "przed" bylo stare (niskie) i dopiero potem PW skoczyly do 100%. Czekamy na zapis.
                ctx:Poll(3000, function() local h, m = U.HP(probe) return h ~= nil and m ~= nil and h >= m end, function()
                local hpBefore = hp(probe)
                local lastBefore = DET.Last()
                if hpBefore == nil then
                    ctx:Skip("L4.DETO.WEAPON", "cios Detonatora: obrazenia sztyletu", "nie udalo sie odczytac PW przed ciosem")
                    return nxt()
                end
                ctx:RawCast(DET.STRIKE, probe, 100, function(ok, why)
                    if not ok then
                        ctx:Skip("L4.DETO.WEAPON", "cios Detonatora: obrazenia sztyletu", why)
                        return nxt()
                    end
                    ctx:Poll(EFFECT_MS, function() return DET.Last() ~= lastBefore end, function(hitSeen)
                        local hpAfter = hp(probe)
                        local delta = hpAfter and (hpBefore - hpAfter) or nil
                        ctx:Check("L4.DETO.WEAPON", "czysty cios zadaje obrazenia broni melee",
                            hitSeen and delta ~= nil and delta > 0, "cios potwierdzony, spadek PW > 0",
                            ("cios %s, spadek PW: %s"):format(yn(hitSeen), s(delta)))
                        nxt()
                    end)
                end)
                end)
            end,
            function(nxt)
                ctx:CleanDummy(d)
                ctx:Apply(d, FAM.BLEEDING.I, 3)
                ctx:Apply(d, FAM.POISONED.I, 3)
                ctx:Wait(800, function()
                    ctx:Check("L4.DETO.TWO_DOTS", "2 DoT-y: bez Gotowy do detonacji", not primed(), "brak", yn(primed()))
                    ctx:Apply(d, FAM.BANE.I, 3)
                    ctx:Wait(800, function()
                        -- Pakiet 2 (decyzja autora 2026-12-11): do gotowosci licza sie tylko rodziny DoT (3 z 5); Zguba i Okaleczenie nie
                        -- (Mechanics/Detonator.lua:91 READY_FAMILIES). Wczesniej Z4 (2026-12-05) wlaczala Zgube.
                        ctx:Check("L4.DETO.BANE_COUNTS", "2 DoT + Zguba: bez gotowosci (pakiet 2)", not primed(), "brak", yn(primed()))
                        ctx:Apply(d, FAM.BURNING.I, 3)
                        ctx:Poll(3000, primed, function(ok)
                            ctx:Check("L4.DETO.PRIMED", "3 rozne DoT-y: Gotowy do detonacji", ok, "jest", yn(ok))
                            nxt()
                        end)
                    end)
                end)
            end,
            function(nxt)
                pos = savePos(ctx)
                hp0, dist0 = hp(d), U.Distance(ctx.char, d)
                local last0 = DET.Last()
                local t0 = now()
                ctx:RawCast(DET.SPELL, d, 500, function()
                    ctx:Poll(EFFECT_MS, function() return DET.Last() ~= last0 end, function(seen)
                        ctx:Diag("L4.DETO: cios %s po %d ms", seen and "jest" or "BRAK", now() - t0)
                        if not seen then
                            ctx:Check("L4.DETO.HIT", "cios po teleporcie (AT_DETO_HIT albo zapas z Lua)", false, "cios", "brak w " .. EFFECT_MS .. " ms")
                            restorePos(ctx, pos)
                            return nxt()
                        end
                        ctx:Wait(300, function()
                            local hp1, dist1 = hp(d), U.Distance(ctx.char, d)
                            ctx:Check("L4.DETO.DAMAGE", "cios zadal obrazenia (bez rzutu)", hp0 and hp1 and hp1 < hp0, "spadek HP", s(hp0) .. " -> " .. s(hp1))
                            ctx:Check("L4.DETO.UNPRIMED", "znacznik gotowosci zdjety", not primed(), "brak", yn(primed()))
                            ctx:Check("L4.DETO.LANDED", "teleport: postac przy celu", dist1 and dist1 < 3.0, "< 3 m",
                                ("%.1f m (przed: %.1f m)"):format(dist1 or -1, dist0 or -1))
                            local last = DET.Last() or {}
                            local plan = last.plan or {}
                            ctx:Check("L4.DETO.PLAN", "4 moje debuffy (3 DoT-y + Niedola), bez limitu -> " .. DET.DMG[4],
                                last.n == 4 and plan.dmg == DET.DMG[4], "4 / " .. DET.DMG[4], s(last.n) .. " / " .. s(plan.dmg))
                            ctx:Check("L4.DETO.MOC", "Moc z ciosu (przed czyszczeniem)", plan.moc == true, "true", s(plan.moc))
                            ctx:Check("L4.DETO.TICKS", "pozostale tiki 3 DoT-ow od razu", #(last.ticks or {}) == 3, 3, #(last.ticks or {}),
                                table.concat(last.tickDiag or {}, "; "))
                            ctx:Check("L4.DETO.CLEARED", "zdjete wszystkie moje debuffy", K.sorted(last.removed) == K.sorted({FAM.BANE.I, FAM.BLEEDING.I,
                                FAM.BURNING.I, FAM.POISONED.I}), "4 debuffy", K.sorted(last.removed))
                            -- zabojstwo ciosem: +3 (Publicznosc moze dodac +1: cel mial moj debuff do Audience.GRACE_MS przed smiercia)
                            local _, max = U.GetResource(ctx.char)
                            U.SetResource(ctx.char, math.max(0, (max or 10) - 4))
                            SH.Rebase(ctx.char)   -- zmiana puli przez test to nie wydanie Tricka (Tarcza)
                            local a, sn = ctx:Tricks(), snap()
                            local k0 = (TC.Stats() or {}).kills or 0
                            local au0 = Audience.Stats().refunds or 0
                            -- Osi.ApplyDamage(target, amount, type, source): Gustav Act1_CAMP_GoblinHuntCelebration.txt:625
                            U.Osi("ApplyDamage", d, 9999, "Force", ctx.char)
                            ctx:Poll(4000, function() return (ctx:Tricks() or 0) >= a + R.balance.TRICKS_DETONATOR_REFUND end, function()
                                local killed = ((TC.Stats() or {}).kills or 0) > k0
                                local au = (Audience.Stats().refunds or 0) - au0
                                if not killed then
                                    ctx:Skip("L4.DETO.KILL_REFUND", "zabojstwo ciosem: zwrot z balansu",
                                        "brak KilledBy z postacia AT (manekin nie zginal od Osi.ApplyDamage albo zabojca nie jest postacia)")
                                else
                                    balance(ctx, "L4.DETO.KILL_REFUND", ("zabojstwo w %d ms po ciosie: +%d Tricki"):format(DET.KILL_MS, R.balance.TRICKS_DETONATOR_REFUND), a + R.balance.TRICKS_DETONATOR_REFUND + au, sn,
                                        au > 0 and ("w tym Publicznosc +" .. au) or nil)
                                end
                                if killed then dropDummy(ctx, d) end
                                restorePos(ctx, pos)
                                nxt()
                            end)
                        end)
                    end)
                end)
            end,
        }, done)
    end})

-- ---------------------------------------------------------------- Przebijajacy strzal (poz. 8)
-- Obrazenia na kazdym celu w linii (bez rzutu ataku); przy nieudanym rzucie na Sile komplet: losowy lekki debuff (Lua) +
-- powalenie (tylko ranga I od 2026-12-04, bez Przygwozdzenia); przy udanym nic.
T.Add("live", {id = "L4.PIERCE", name = "Przebijajacy strzal: obrazenia w linii, efekty tylko przy nieudanym rzucie (komplet)", layer = "P4",
    needsAT = true, minLevel = T.Lvl("AT_Piercing_I"), timeout = 40000,
    run = function(ctx, done)
        local sp = "AT_Piercing_I"
        local l, hp0 = nil, {}
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(3, function(list, why)
                if not list then ctx:Skip("L4.PIERCE", "Przebijajacy strzal", why) return done() end
                l = list nxt() end) end,
            function(nxt)
                for i, d in ipairs(l) do ctx:CleanDummy(d) hp0[i] = hp(d) end
                local t0 = now()
                local function anyHit()
                    for i, d in ipairs(l) do if (hp(d) or hp0[i]) < hp0[i] then return true end end
                    return false
                end
                DR.ForceRolls({20, 20, 20, 20, 20, 20})   -- audyt B2: k20 debuffu wymuszony (sukces), zeby "komplet" byl jednoznaczny
                ctx:RawCast(sp, l[2], 500, function() ctx:Poll(EFFECT_MS, anyHit, function(seen)
                    ctx:Diag("L4.PIERCE: pierwsze obrazenia %s po %d ms", seen and "sa" or "BRAK", now() - t0)
                    ctx:Wait(1500, function()
                        local hit, failed, partial = 0, 0, {}
                        for i, d in ipairs(l) do
                            local h = hp(d)
                            if h and hp0[i] and h < hp0[i] then hit = hit + 1 end
                            local light = false
                            for _, f in ipairs(PIE.FAMS) do if famOn(d, f.id) then light = true end end
                            local prone = U.HasStatus(d, "AT_PRONE")
                            local full = light and prone
                            local none = not light and not prone
                            if full then failed = failed + 1 elseif not none then
                                partial[#partial + 1] = ("m%d: lekki debuff %s, powalenie %s"):format(i, yn(light), yn(prone))
                            end
                        end
                        -- V5 (test 2026-12-04): manekiny nie zawsze stoja w linii; oczekiwane = te w strefie Square
                        -- (Base 2 = szerokosc 2 m, Range 20, FrontOffset 1: Spell_Zone.txt AT_Piercing_Base) + zapas 0.5 m na obrys
                        local want, inside = 0, {}
                        -- strefa Base 2 = +-1,0 m od osi (gra 2026-12-05: manekin 1,03 m w bok bez obrazen)
                        -- Blad testu (raporty 2026-12-11 R2.2, oba przebiegi): "f(...) and false or nil" w Lua daje nil, wiec manekin POZA strefa
                        -- (m3 1,18 m w bok) wpadal w "brak pozycji" (want = wszystkie); do tego m2 mial PW 0 (martwy manekin z cache przebiegu,
                        -- nie moze dostac obrazen). Zmierzone ostroznie: wynik false zostaje false, a manekin z PW <= 0 przed strzalem nie liczy sie.
                        for i, d in ipairs(l) do
                            if U.InZoneLine then inside[i] = U.InZoneLine(ctx.char, l[2], d, 1.0, 1, 21) end
                        end
                        local function alive(i) return hp0[i] ~= nil and hp0[i] > 0 end
                        for i, d in ipairs(l) do
                            if inside[i] == nil then want = 0 for j = 1, #l do if alive(j) then want = want + 1 end end break end   -- brak pozycji: stare zalozenie
                            if inside[i] and alive(i) then want = want + 1 end
                        end
                        local hitIn = 0
                        for i, d in ipairs(l) do
                            local h = hp(d)
                            if (inside[i] ~= false) and alive(i) and h and hp0[i] and h < hp0[i] then hitIn = hitIn + 1 end
                            -- diagnostyka strefy (2026-12-05: 2 z 4 w strefie trafione): odleglosc wzdluz linii i w bok od osi
                            local ax, _, az = U.Position(ctx.char)
                            local bx, _, bz = U.Position(l[2])
                            local dx, _, dz = U.Position(d)
                            if ax and bx and dx then
                                local ux, uz = bx - ax, bz - az
                                local len = math.max(0.01, math.sqrt(ux * ux + uz * uz))
                                ux, uz = ux / len, uz / len
                                local px, pz = dx - ax, dz - az
                                ctx:Diag("L4.PIERCE: m%d wzdluz %.2f m, w bok %.2f m, w strefie %s, PW %s -> %s", i, px * ux + pz * uz,
                                    math.abs(px * uz - pz * ux), yn(inside[i]), s(hp0[i]), s(h))
                            end
                        end
                        ctx:Check("L4.PIERCE.HIT_ALL", ("obrazenia na kazdym manekinie w strefie linii (%d z %d w linii)"):format(want, #l),
                            hitIn == want and want >= 1, want, hitIn)
                        ctx:Check("L4.PIERCE.ALL_OR_NOTHING", "efekty w komplecie albo wcale (rzut na Sile)", #partial == 0, "komplet/brak",
                            #partial == 0 and ("nieudany rzut: " .. failed .. "/" .. #l) or table.concat(partial, "; "))
                        if failed == 0 then
                            ctx:Skip("L4.PIERCE.EFFECTS_SEEN", "efekty przy nieudanym rzucie", "wszystkie manekiny zdaly rzut na Sile (losowe); powtorz test")
                        else
                            ctx:Check("L4.PIERCE.EFFECTS_SEEN", "efekty przy nieudanym rzucie", true, ">= 1", failed)
                        end
                        nxt()
                    end)
                end) end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

-- ---------------------------------------------------------------- Straznik mroku (poz. 10, jedna ranga): logika Lua po przechwyceniu
-- Prawdziwe przechwycenie ataku (okienko reakcji) sprawdza autor. Tu: znacznik AT_SENTINEL_HIT na atakujacym ze zrodlem = postac
-- (to, co naklada przerwanie) -> nadwyzka z Lua (koszt 2, potem 4), wyczerpanie po 2, debuff atakujacego zdjety, Tempo skasowane.
T.Add("live", {id = "L4.SENTINEL", name = "Straznik mroku: koszt 2 -> 4 (nadwyzka z Lua), wyczerpanie, debuff atakujacego, Tempo", layer = "P3",
    needsAT = true, minLevel = T.Lvl("AT_Sentinel"), timeout = 40000,
    run = function(ctx, done)
        local d
        local steps = #SEN.COSTS
        local deltas, want = {}, {}
        for i = 0, steps - 1 do want[#want + 1] = ("%d"):format(SEN.Plan(i).extra) end
        local function intercept(i, k)
            if i > steps then return k() end
            U.SetResource(ctx.char, 40)
            local before = ctx:Tricks()
            ctx:Apply(d, SEN.HIT, 0)
            ctx:Wait(700, function()
                deltas[#deltas + 1] = ("%d"):format(math.floor((before or 0) - (ctx:Tricks() or 0) + 0.5))
                intercept(i + 1, k)
            end)
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(list, why)
                if not list then ctx:Skip("L4.SENTINEL", "Straznik mroku", why) return done() end
                d = list[1] nxt() end) end,
            function(nxt)
                SEN.Reset(ctx.char, "test")
                ctx:CleanDummy(d)
                local g = U.Guid(ctx.char)
                local tempo0 = (Tempo.Load(g) or {}).cancel
                ctx:Apply(d, FAM.BURNING.I, 2)
                ctx:Wait(500, function()
                    intercept(1, function()
                        ctx:Check("L4.SENTINEL.EXTRA", "nadwyzka z Lua po kolejnych przechwyceniach (koszt w danych 2)",
                            table.concat(deltas, ",") == table.concat(want, ","), table.concat(want, ","), table.concat(deltas, ","))
                        ctx:Check("L4.SENTINEL.DEBUFF_REMOVED", "moj debuff zdjety z atakujacego", not famOn(d, "BURNING"), "brak", yn(famOn(d, "BURNING")))
                        local spent = U.HasStatus(ctx.char, SEN.SPENT)
                        ctx:Check("L4.SENTINEL.SPENT", "wyczerpany po " .. steps .. " przechwyceniach", spent, "jest", yn(spent))
                        local cancel = (Tempo.Load(g) or {}).cancel == true
                        ctx:Check("L4.SENTINEL.TEMPO", "Tempo NIE skasowane (autor 2026-12-03)", cancel == (tempo0 == true), s(tempo0 == true), s(cancel))
                        SEN.Reset(ctx.char, "po tescie")
                        U.Osi("RemoveStatus", ctx.char, SEN.SPENT)
                        if not tempo0 then
                            local st = Tempo.Load(g) or {}
                            st.cancel = nil
                            Tempo.Save(g, st)
                        end
                        nxt()
                    end)
                end)
            end,
        }, done)
    end})

-- ---------------------------------------------------------------- Znikajacy lucznik (poz. 14): symulacja reakcji
T.Add("live", {id = "L4.VANISH", name = "Znikajacy lucznik: niewidzialnosc, teleport 3 m od atakujacego, strzal zdejmuje", layer = "P3",
    needsAT = true, minLevel = T.Lvl("AT_VanishingArcher"), timeout = 30000,
    run = function(ctx, done)
        local d, pos, dA0
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(list, why)
                if not list then ctx:Skip("L4.VANISH", "Znikajacy lucznik", why) return done() end
                d = list[1] nxt() end) end,
            function(nxt)
                pos = savePos(ctx)
                dA0 = U.Distance(ctx.char, d)
                ctx:Apply(d, "AT_VANISH_FROM", 0)                                     -- to, co naklada przerwanie (zrodlo = obronca)
                U.Osi("ApplyStatus", ctx.char, "AT_VANISHED", R.balance.VANISH_TURNS * 6.0, 1, ctx.char)     -- to, co naklada AT_Vanish_Step
                ctx:Wait(1500, function()
                    local inv = U.HasStatus(ctx.char, "AT_VANISHED")
                    ctx:Check("L4.VANISH.INVISIBLE", "niewidzialnosc", inv, "jest", yn(inv))
                    local x, _, z = U.Position(ctx.char)
                    local moved = (pos[1] and x) and math.sqrt((x - pos[1]) ^ 2 + (z - pos[3]) ^ 2) or -1
                    local dA1 = U.Distance(ctx.char, d)
                    ctx:Check("L4.VANISH.MOVED", "przesuniecie ok. 3 m", moved >= 2.0 and moved <= 4.5, "2-4,5 m", ("%.1f m"):format(moved))
                    ctx:Check("L4.VANISH.AWAY", "dalej od atakujacego", dA1 and dA0 and dA1 > dA0, ("> %.1f m"):format(dA0 or -1), ("%.1f m"):format(dA1 or -1))
                    nxt()
                end)
            end,
            function(nxt)
                ctx:ForceHit()
                ctx:RawCast(lac(ctx.char, "Bleed"), d, CAST_MS, function()
                    local inv = U.HasStatus(ctx.char, "AT_VANISHED")
                    ctx:Check("L4.VANISH.SHOT_REMOVES", "strzal zdejmuje niewidzialnosc", not inv, "brak", yn(inv))
                    ctx:Unforce()
                    restorePos(ctx, pos)
                    nxt()
                end)
            end,
        }, done)
    end})

-- ---------------------------------------------------------------- As w rekawie przy strzale zabijajacym (VERIFY 2026-12-05)
-- Pudlo w cel z moim debuffem (znacznik Asa), potem trafienie, ktore zabija (PW 1): czy As zwraca +1, mimo ze smierc czysci statusy.
-- Tylko pomiar (zwrot Asa i bilans w logu); bez poprawki do decyzji autora.
T.Add("live", {id = "L2.ACE.KILL", name = "As w rekawie: trafienie zabijajace oznaczony cel z moim debuffem (pomiar)", layer = "L2",
    needsAT = true, minLevel = T.Lvl("AT_Lacerating"), timeout = 60000,
    run = function(ctx, done)
        local d, a
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L2.ACE.KILL", "As zabija", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                ctx:CleanDummy(d) ctx:Apply(d, FAM.POISONED.I, 3) ctx:PrepTricks()
                ctx:ForceMiss(d, function(okMiss, info)
                    if not okMiss then
                        ctx:Skip("L2.ACE.KILL", "As zabija", "wymuszone pudlo niepotwierdzone: " .. info)
                        return done()
                    end
                    ctx:Cast(lac(ctx.char, "Burn"), d, CAST_MS, function()
                        if not U.HasStatus(d, "AT_ACE_MARK") then
                            ctx:Skip("L2.ACE.KILL", "As zabija", "brak znacznika Asa po pudle (naturalna 20?)")
                            return done()
                        end
                        nxt()
                    end)
                end)
            end,
            function(nxt)
                ctx:PrepTricks() ctx:ForceHit()
                U.Osi("SetHitpoints", d, 1)
                local r0, k0, sn = Ace.Stats().refunds or 0, (TC.Stats() or {}).kills or 0, snap()
                a = ctx:Tricks()
                ctx:Cast(lac(ctx.char, "Burn"), d, CAST_MS, function()
                    ctx:Wait(1500, function()
                        local dead = ((TC.Stats() or {}).kills or 0) > k0 or (hp(d) or 1) <= 0
                        if not dead then
                            ctx:Skip("L2.ACE.KILL", "As zabija", "cel przezyl strzal (PW " .. s(hp(d)) .. ")")
                        else
                            local r1 = Ace.Stats().refunds or 0
                            balance(ctx, "L2.ACE.KILL", "trafienie zabijajace oznaczony cel z debuffem: -1 +1 (As w rekawie)", a, sn,
                                ("zwroty Asa %d -> %d, ostatnio %s"):format(r0, r1, s((Ace.Last() or {}).why)))
                        end
                        ctx:Unforce()
                        nxt()
                    end)
                end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

return true
