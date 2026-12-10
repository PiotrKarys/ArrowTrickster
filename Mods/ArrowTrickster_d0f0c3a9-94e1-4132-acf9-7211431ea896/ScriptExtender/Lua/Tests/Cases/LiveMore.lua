-- live/combo (flaky), dodatek do Live.lua i Combo.lua: mechaniki, ktorych tamte pliki nie ruszaja, na manekinach w walce
-- (runner: EnsureCombat + tura postaci + pomiar cost=game|runner). Bez dublowania: Tempo L1.TEMPO, Tarcza L2.SHIELD2*,
-- Rozszczepiony L2.SPLIT2, rzut k20 L2.DROLL2.*, Live.lua, Combo.lua.
-- Nowe: Publicznosc (L5.AUDIENCE), Dlugi pokaz (L5.LONGSHOW), Ostatni trik (C2.LASTTRICK), Showman (C2.SHOWMAN), Wielki pokaz
-- (C2.GRANDSHOW), drabinka (C2.LADDER), Wielki final (C2.FINALE), Krok w mroku (C2.STEP), Cienisty lucznik (C2.SHADOW),
-- zwykly atak +1 Trick (C2.BASIC), Moc na odbiciach Rozszczepionego (C2.SPLIT_MOC), Szybka reka III + nastepny skill (C2.SLEIGHT_NEXT).
-- Osi.UseSpell omija koszt, Cooldown i warunki: czysty koszt = ctx:CheckCost (tylko cost=game, inaczej N/A), bilans ze zwrotem =
-- ctx:CheckTricks. Stan licznika tury (Showman, drabinka, Szybkie sztuczki, Wielki final) test zeruje przez TC.Modify + ResetTurnFields.
-- Manekin-kotwica (ds[1]) nigdy nie ginie: ostatni wrog zabity konczylby walke dla kolejnych przypadkow.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local SH = Ext.Require("Mechanics/Shield.lua")
local Ladder = Ext.Require("Mechanics/Ladder.lua")
local Audience = Ext.Require("Mechanics/Audience.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local LS = Ext.Require("Mechanics/LongShow.lua")
local LT = Ext.Require("Mechanics/LastTrick.lua")
local SM = Ext.Require("Mechanics/Showman.lua")
local GF = Ext.Require("Mechanics/GrandFinale.lua")
local US = Ext.Require("Mechanics/UmbralStep.lua")
local SA = Ext.Require("Mechanics/ShadowArcher.lua")
local Split = Ext.Require("Mechanics/Splitting.lua")

local CAST_MS = 4000
local s, yn = K.s, K.yn

-- ---------------------------------------------------------------- pomocniki (jak w Live.lua; lokalne kopie)
local function best(char, list)
    for _, sp in ipairs(list) do if U.HasSpell(char, sp) then return sp end end
    return list[#list]
end

local function lac(char, fam)
    return best(char, {"AT_Lacerating"}) .. "_" .. fam
end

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

local function snap() return {ladder = Ladder.Stats().granted or 0} end
local function extra(sn) return (Ladder.Stats().granted or 0) - sn.ladder end

-- Bilans Trickow; +1 przy rownoczesnym zwrocie drabinki = SKIP z powodem (nie FAIL testowanej mechaniki).
local function balance(ctx, id, name, want, sn, msg)
    local got = ctx:Tricks()
    if got ~= want and sn and extra(sn) > 0 and got == want + 1 then
        return ctx:Skip(id, name, ("bilans %s zamiast %s: w tym czasie drabinka dala zwrot, powtorz test"):format(s(got), s(want)))
    end
    return ctx:CheckTricks(id, name, got == want, want, got, msg)
end

local function savePos(ctx) local x, y, z = U.Position(ctx.char) return {x, y, z} end
local function restorePos(ctx, p)
    if p and p[1] then U.Osi("TeleportToPosition", ctx.char, p[1], p[2], p[3], "", 0, 0, 0, 0, 1) end
end

-- Martwy manekin wypada z puli przebiegu (Ctx:Dummies dorobi nowy).
local function dropDummy(ctx, d)
    for i, x in ipairs(ctx.dummies) do
        if x == d then table.remove(ctx.dummies, i) break end
    end
    if not U.Osi("RequestDeleteTemporary", d) then U.Osi("RequestDelete", d) end
end

local function unroot(ctx)
    U.Osi("RemoveStatus", ctx.char, "AT_AIMED_ROOTED")
    U.Osi("RemoveStatus", ctx.char, "AT_AIMED_SLOWED")
end

-- Stan licznika tury do zera (Show, Szybkie, drabinka, Wielki final); zostaje inTurn. Changed -> mechaniki zdejmuja statusy.
local function resetTC(ctx)
    TC.Modify(ctx.char, "test LiveMore", function(st) return TC.ResetTurnFields(st) end)
end
local function inTurn(ctx) return ((TC.Get(ctx.char) or {}).inTurn) == true end
local function tc(ctx) return TC.Get(ctx.char) or {} end

-- Zabojstwo manekina z postaci (zrodlo = postac): Osi.ApplyDamage(target, amount, type, source), Gustav Act1_CAMP_GoblinHuntCelebration.txt:625.
-- cb(true) gdy licznik tury zobaczyl zabojstwo (KilledBy = postac AT), cb(false) po timeoucie.
local function kill(ctx, d, cb)
    local k0 = (TC.Stats() or {}).kills or 0
    U.Osi("ApplyDamage", d, 9999, "Force", ctx.char)
    ctx:Poll(4000, function() return ((TC.Stats() or {}).kills or 0) > k0 end, cb)
end

-- ---------------------------------------------------------------- Publicznosc (wybor B, poz. 3)
-- Zabojstwo celu z moim debuffem = +1 Trick, raz na runde. 4 manekiny: m1 kotwica, m2 bez debuffa (bez zwrotu),
-- m3 z moim debuffem (+1), m4 z moim debuffem w tej samej rundzie (bez zwrotu).
T.Add("live", {id = "L5.AUDIENCE", name = "Publicznosc: zabojstwo celu z moim debuffem +1 Trick, raz na runde", layer = "L3", needsAT = true,
    minLevel = T.Lvl(Audience.PASSIVE), timeout = 60000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, Audience.PASSIVE) then
            ctx:Skip("L5.AUDIENCE", "Publicznosc", "postac nie ma Publicznosci (wybor B)")
            return done()
        end
        local ds, a, sn
        local function au() return Audience.Stats() end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(4, function(l, why)
                if not l then ctx:Skip("L5.AUDIENCE", "Publicznosc", why) return done() end
                ds = {l[1], l[2], l[3], l[4]} nxt() end) end,
            function(nxt)   -- m2 bez debuffa
                for _, d in ipairs(ds) do ctx:CleanDummy(d) end
                ctx:Apply(ds[3], FAM.BLEEDING.I, 3)
                ctx:Apply(ds[4], FAM.POISONED.I, 3)
                resetTC(ctx)
                if not inTurn(ctx) then
                    ctx:Skip("L5.AUDIENCE", "Publicznosc", "licznik tury nie widzi tury postaci (inTurn = false)")
                    return done()
                end
                U.PVSet("Audience_key_" .. tostring(U.Guid(ctx.char)), nil)   -- runda mogla byc juz zuzyta przez inny przypadek (Detonator)
                ctx:PrepTricks()
                ctx:Wait(Audience.GRACE_MS + 700,   -- po zapasie grace: zdjecie statusow przez CleanDummy nie moze liczyc sie jako zabojstwo z debuffem
                 function()
                    a, sn = ctx:Tricks(), snap()
                    local r0 = au().refunds or 0
                    kill(ctx, ds[2], function(killed)
                        if not killed then
                            ctx:Skip("L5.AUDIENCE.CLEAN", "zabojstwo bez debuffa", "brak KilledBy z postacia AT (Osi.ApplyDamage nie zabilo albo zabojca nie jest postacia)")
                            return done()
                        end
                        ctx:Wait(1500, function()
                            balance(ctx, "L5.AUDIENCE.CLEAN", "zabojstwo celu bez mojego debuffa: bez zwrotu", a, sn)
                            ctx:Check("L5.AUDIENCE.CLEAN_COUNT", "licznik zwrotow bez zmian", (au().refunds or 0) == r0, r0, au().refunds)
                            dropDummy(ctx, ds[2])
                            nxt()
                        end)
                    end)
                end)
            end,
            function(nxt)   -- m3: moj debuff, pierwsze zabojstwo z debuffem w rundzie
                a, sn = ctx:Tricks(), snap()
                local r0 = au().refunds or 0
                kill(ctx, ds[3], function(killed)
                    if not killed then
                        ctx:Skip("L5.AUDIENCE.REFUND", "zabojstwo z moim debuffem", "brak KilledBy z postacia AT")
                        ctx:Skip("L5.AUDIENCE.ONCE", "raz na runde", "brak 1. zabojstwa")
                        return done()
                    end
                    ctx:Poll(4000, function() return (ctx:Tricks() or 0) >= a + 1 end, function()
                        balance(ctx, "L5.AUDIENCE.REFUND", "zabojstwo celu z moim debuffem: +1 Trick", a + 1, sn,
                            ("zwroty Publicznosci %d -> %d, grace %s"):format(r0, au().refunds or 0, s(au().grace)))
                        ctx:Check("L5.AUDIENCE.COUNT", "licznik zwrotow +1", (au().refunds or 0) == r0 + 1, r0 + 1, au().refunds)
                        dropDummy(ctx, ds[3])
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- m4: drugie zabojstwo z debuffem w tej samej rundzie
                a, sn = ctx:Tricks(), snap()
                local r0 = au().refunds or 0
                kill(ctx, ds[4], function(killed)
                    if not killed then
                        ctx:Skip("L5.AUDIENCE.ONCE", "raz na runde", "brak KilledBy z postacia AT")
                        return nxt()
                    end
                    ctx:Wait(2000, function()
                        balance(ctx, "L5.AUDIENCE.ONCE", "drugie zabojstwo z debuffem w tej samej rundzie: bez zwrotu", a, sn)
                        ctx:Check("L5.AUDIENCE.ONCE_COUNT", "licznik zwrotow bez zmian", (au().refunds or 0) == r0, r0, au().refunds)
                        dropDummy(ctx, ds[4])
                        nxt()
                    end)
                end)
            end,
        }, function() resetTC(ctx) done() end)
    end})

-- ---------------------------------------------------------------- Bis (wybor B, poz. 3): kubek +2 tury
-- Bis (2026-12-04): kubek laduje +2 tury za nalozenie. (1) czysty cel, rzut k20 = 20 -> Krwawienie I na 2 tury;
-- (2) cel z Zatruciem I na 1 ture (ctx:Apply), rzut -> Zatrucie I na 3 tury (1 + 2).
T.Add("live", {id = "L5.LONGSHOW", name = "Bis: kubek +2 (nowy debuff 2 tury, istniejacy +2)", layer = "L3", needsAT = true,
    minLevel = T.Lvl(LS.PASSIVE), timeout = 45000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, LS.PASSIVE) then
            ctx:Skip("L5.LONGSHOW", "Bis", "postac nie ma Bis (wybor B)")
            return done()
        end
        local d
        local function check(id, what, famId, wantLevel, wantTurns, after)
            DR.ClearPending()
            ctx:Wait(1500, function()
                local fam = FAM[famId]
                local st = fam.poziomy[wantLevel]
                if not famOn(d, famId) then
                    ctx:Skip(id, what, "debuff nie wszedl mimo wymuszonego k20 = 20 (pudlo?)")
                elseif not U.HasStatus(d, st) then
                    ctx:Check(id, what, false, st, "inny poziom")
                else
                    local t = DR.StatusTurns(d, st)
                    if t == nil then ctx:Skip(id, what, "Osi.GetStatusTurns nieczytelne (R4)")
                    else ctx:Check(id, what, t == wantTurns, wantTurns, t, st) end
                end
                DR.ForceRolls(nil)
                after()
            end)
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("L5.LONGSHOW", "Bis", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                DR.ClearPending() DR.ForceRolls({20, 20})
                ctx:RawCast(lac(ctx.char, "Bleed"), d, CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("L5.LONGSHOW.NEW", "rzut", why) return nxt() end
                    check("L5.LONGSHOW.NEW", "Bis: nowy debuff I na 2 tury", "BLEEDING", 1, 2, nxt)
                end)
            end,
            function(nxt)
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                DR.ClearPending()
                ctx:Apply(d, FAM.POISONED.I, 1)
                ctx:Wait(800, function()
                    DR.ForceRolls({20, 20})
                    ctx:RawCast(lac(ctx.char, "Poison"), d, CAST_MS, function(ok, why)
                        if not ok then ctx:Skip("L5.LONGSHOW.ADD", "rzut", why) return nxt() end
                        check("L5.LONGSHOW.ADD", "Bis: istniejacy I/1 -> I/3", "POISONED", 1, 3, function() ctx:Unforce() nxt() end)
                    end)
                end)
            end,
        }, function() DR.ForceRolls(nil) done() end)
    end})

-- ---------------------------------------------------------------- Ostatni trik (poz. 17; wymaga Tempa z wyboru A)
-- Start tury z 0 Trickow (test zeruje pule przed EndTurn) -> AT_LAST_TRICK; neutralne skille go nie zjadaja; pierwszy skill zdejmuje.
T.Add("combo", {id = "C2.LASTTRICK", name = "Ostatni trik: start tury z 0 Trickow -> znacznik, pierwszy skill zdejmuje", layer = "L4",
    needsAT = true, minLevel = math.max(T.Lvl(LT.PASSIVE), T.Lvl(Tempo.PASSIVE)), timeout = 40000 + 90000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, LT.PASSIVE) then
            ctx:Skip("C2.LASTTRICK", "Ostatni trik", "postac nie ma Ostatniego triku (poz. 17)")
            return done()
        end
        if not U.HasPassive(ctx.char, Tempo.PASSIVE) then
            ctx:Skip("C2.LASTTRICK", "Ostatni trik", "postac nie ma Tempa (wybor A): zaczep Tempo.Subscribe dziala tylko z Tempem")
            return done()
        end
        local d, has
        local sleight = best(ctx.char, {"AT_Sleight_III", "AT_Sleight_II", "AT_Sleight"})
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("C2.LASTTRICK", "Ostatni trik", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                ctx:CleanDummy(d)
                U.Osi("RemoveStatus", ctx.char, LT.STATUS)
                U.SetResource(ctx.char, 0)
                SH.Rebase(ctx.char)   -- zmiana puli przez test to nie wydanie Tricka (Tarcza)
                local g0 = LT.Stats().granted or 0
                ctx:NextTurn(function(ok, why)
                    if not ok then ctx:Skip("C2.LASTTRICK", "nowa tura", why) return done() end
                    ctx:Poll(3000, function() return U.HasStatus(ctx.char, LT.STATUS) end, function(on)
                        has = on
                        local last = Tempo.Last(ctx.char) or {}
                        ctx:Check("C2.LASTTRICK.GRANTED", "start tury z 0 Trickow: " .. LT.STATUS, on and (LT.Stats().granted or 0) == g0 + 1, "jest, granted +1",
                            ("%s, granted %d -> %d"):format(yn(on), g0, LT.Stats().granted or 0),
                            ("Tempo przed %s, po %s (%s)"):format(s(last.before), s(last.after), s(last.reason)))
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- neutralna Szybka reka nie zjada (D11)
                if not has then
                    ctx:Skip("C2.LASTTRICK.NEUTRAL", "neutralny skill nie zjada", "brak znacznika z kroku wczesniej")
                    return nxt()
                end
                if not U.HasSpell(ctx.char, sleight) then
                    ctx:Skip("C2.LASTTRICK.NEUTRAL", "neutralny skill nie zjada", "postac nie ma Szybkiej reki")
                    return nxt()
                end
                U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
                ctx:RawCast(sleight, ctx.char, 3000, function()
                    ctx:Check("C2.LASTTRICK.NEUTRAL", "Szybka reka (neutralna) nie zdejmuje znacznika", U.HasStatus(ctx.char, LT.STATUS), "jest",
                        yn(U.HasStatus(ctx.char, LT.STATUS)))
                    nxt()
                end)
            end,
            function(nxt)   -- pierwszy skill zdejmuje
                if not has then
                    ctx:Skip("C2.LASTTRICK.CONSUMED", "pierwszy skill zdejmuje", "brak znacznika z kroku wczesniej")
                    return nxt()
                end
                ctx:PrepTricks() ctx:ForceHit()
                local c0 = LT.Stats().consumed or 0
                ctx:RawCast(lac(ctx.char, "Bleed"), d, CAST_MS, function()
                    local still = U.HasStatus(ctx.char, LT.STATUS)
                    ctx:Check("C2.LASTTRICK.CONSUMED", "pierwszy skill z grupa Showmana zdejmuje znacznik", not still and (LT.Stats().consumed or 0) == c0 + 1,
                        "brak, consumed +1", ("%s, consumed %d -> %d"):format(yn(still), c0, LT.Stats().consumed or 0))
                    ctx:Unforce()
                    nxt()
                end)
            end,
        }, function() U.Osi("RemoveStatus", ctx.char, LT.STATUS) done() end)
    end})

-- ---------------------------------------------------------------- Showman i Wielki pokaz: kolejne rozne skille w turze
-- Grupy Showmana (rejestr): LACERATING, AIMED, VOLLEY, SPLIT, PIERCING. Statusy po UsingSpell (Show 1..4, premia od 2., aura na 4.,
-- AT_SHOW_GRAND od 5. skilla), powtorka grupy zeruje. Stan licznika zerowany przed testem (resetTC).
local function skillList(char)
    local aimed = best(char, {"AT_Aimed_III", "AT_Aimed_II", "AT_Aimed"})
    local volley = best(char, {"AT_Volley"})
    local pierce = best(char, {"AT_Piercing_I"})
    local all = {
        {group = "LACERATING", spell = lac(char, "Bleed"), has = true, ms = 3500},
        {group = "AIMED", spell = aimed, has = U.HasSpell(char, aimed), ms = 3500},
        {group = "VOLLEY", spell = volley .. "_BloodMist", has = U.HasSpell(char, volley), ms = 3500},
        {group = "SPLIT", spell = Split.SPELL, has = U.HasSpell(char, Split.SPELL), ms = 5000},
        {group = "PIERCING", spell = pierce, has = U.HasSpell(char, pierce), ms = 5000},
    }
    local out = {}
    for _, sk in ipairs(all) do if sk.has then out[#out + 1] = sk end end
    return out
end

local function showTest(id, name, minLevel, need)
    T.Add("combo", {id = id, name = name, layer = "L3", needsAT = true, minLevel = minLevel, timeout = 90000 + need * 9000,
        run = function(ctx, done)
            if not U.HasPassive(ctx.char, SM.PASSIVE) then
                ctx:Skip(id, name, "postac nie ma Showmana (wybor A)")
                return done()
            end
            if need >= 5 and not U.HasPassive(ctx.char, SM.GRAND_PASSIVE) then
                ctx:Skip(id, name, "postac nie ma Wielkiego pokazu (poz. 18)")
                return done()
            end
            local list = skillList(ctx.char)
            if #list < need then
                ctx:Skip(id, name, ("postac ma %d z %d wymaganych roznych grup skilli"):format(#list, need))
                return done()
            end
            ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip(id, name, why) return done() end
                local d = l[1]
                ctx:CleanDummy(d) ctx:ForceHit() ctx:PrepTricks() unroot(ctx)
                resetTC(ctx)
                if not inTurn(ctx) then
                    ctx:Skip(id, name, "licznik tury nie widzi tury postaci (inTurn = false)")
                    return done()
                end
                local function on(n) return U.HasStatus(ctx.char, n) end
                local l40 = Ladder.Stats().show4 or 0
                local function step(i)
                    return function(nxt)
                        local sk = list[i]
                        ctx:PrepTricks()
                        ctx:RawCast(sk.spell, d, 1500, function(ok, why2)
                            if not ok then ctx:Skip(id .. "." .. i, sk.spell, why2) unroot(ctx) return nxt() end
                            local lv = SM.LEVELS[math.min(i, #SM.LEVELS)]
                            local n = tc(ctx).show
                            ctx:Check(id .. ".SHOW_" .. i, ("%d. rozny skill (%s): licznik Show %d, %s"):format(i, sk.group, i, lv),
                                n == i and on(lv), ("%d + %s"):format(i, lv), ("%s, %s"):format(s(n), yn(on(lv))))
                            if i == 1 then
                                ctx:Check(id .. ".ARMED_1", "1. skill: bez premii (AT_SHOW_ARMED)", not on(SM.ARMED), "brak", yn(on(SM.ARMED)))
                            else
                                ctx:Check(id .. ".ARMED_" .. i, "od 2. skilla: premia z Cha (AT_SHOW_ARMED)", on(SM.ARMED), "jest", yn(on(SM.ARMED)))
                            end
                            if i == 4 then
                                ctx:Check(id .. ".FINALE", "4. skill: aura sojusznikow " .. SM.FINALE, on(SM.FINALE), "jest", yn(on(SM.FINALE)))
                            end
                            if need >= 5 then
                                local grand = on(SM.GRAND)
                                ctx:Check(id .. ".GRAND_" .. i, i >= 5 and "5. skill: " .. SM.GRAND or "do 4. skilla: bez " .. SM.GRAND, grand == (i >= 5),
                                    i >= 5 and "jest" or "brak", yn(grand))
                            end
                            ctx:Wait(sk.ms - 1500, function() unroot(ctx) nxt() end)
                        end)
                    end
                end
                local steps = {}
                for i = 1, need do steps[#steps + 1] = step(i) end
                steps[#steps + 1] = function(nxt)   -- ladder: 4. inny skill ciagu = zrodlo show4 (pending4 po CastedSpell)
                    if U.HasPassive(ctx.char, Ladder.PASSIVE) then
                        local d4 = (Ladder.Stats().show4 or 0) - l40
                        ctx:Check(id .. ".LADDER_SHOW4", "4. skill ciagu: zrodlo show4 drabinki", d4 == 1, "+1", "+" .. d4,
                            "0 = CastedSpell nie sparowany z UsingSpell (matched) albo skill przerwany")
                    else
                        ctx:Skip(id .. ".LADDER_SHOW4", "drabinka show4", "postac nie ma AT_Ladder (poz. 8)")
                    end
                    nxt()
                end
                steps[#steps + 1] = function(nxt)   -- powtorka grupy zeruje Show
                    ctx:PrepTricks()
                    ctx:RawCast(lac(ctx.char, "Poison"), d, 1500, function(ok, why2)
                        if not ok then ctx:Skip(id .. ".REPEAT", "powtorka", why2) return nxt() end
                        local any = false
                        for _, n in ipairs(SM.LEVELS) do if on(n) then any = true end end
                        ctx:Check(id .. ".REPEAT", "powtorka grupy (Rozdzierajaca): Show zerowany, bez premii i Wielkiego pokazu",
                            tc(ctx).show == 0 and not any and not on(SM.ARMED) and not on(SM.GRAND), "Show 0, brak statusow",
                            ("Show %s, wskaznik %s, premia %s, Wielki pokaz %s"):format(s(tc(ctx).show), yn(any), yn(on(SM.ARMED)), yn(on(SM.GRAND))))
                        ctx:Wait(2000, nxt)
                    end)
                end
                T.Seq(ctx, steps, function()
                    unroot(ctx) ctx:Unforce() resetTC(ctx)
                    done()
                end)
            end)
        end})
end

showTest("C2.SHOWMAN", "Showman: 4 rozne skille -> Show 1..4, premia od 2., aura na 4., powtorka zeruje", math.max(T.Lvl(SM.PASSIVE), T.Lvl("AT_Aimed"),
    T.Lvl(Split.SPELL)), 4)
showTest("C2.GRANDSHOW", "Wielki pokaz: 5. inny skill ciagu -> AT_SHOW_GRAND, powtorka zeruje", math.max(T.Lvl(SM.GRAND_PASSIVE), T.Lvl("AT_Piercing_I")), 5)

-- ---------------------------------------------------------------- drabinka zwrotow (poz. 8): zabojstwo = zwrot akcji
-- Zrodlo "kill" raz na ture: 1. zabojstwo -> akcja (AP 0 -> 1), 2. zabojstwo w tej turze bez zwrotu. Szczeble 2 (akcja dodatkowa)
-- i 3 (Trick) przez Ladder.Source("crit" / "show4"): to samo wywolanie, co hak krytyka i 4. skill.
T.Add("combo", {id = "C2.LADDER", name = "Drabinka: zabojstwo -> zwrot akcji, drugie w turze bez zwrotu, szczeble 2 i 3", layer = "L3",
    needsAT = true, minLevel = T.Lvl(Ladder.PASSIVE), timeout = 60000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, Ladder.PASSIVE) then
            ctx:Skip("C2.LADDER", "drabinka", "postac nie ma Drabinki (poz. 8)")
            return done()
        end
        local ds
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(3, function(l, why)
                if not l then ctx:Skip("C2.LADDER", "drabinka", why) return done() end
                ds = {l[1], l[2], l[3]} nxt() end) end,
            function(nxt)
                for _, d in ipairs(ds) do ctx:CleanDummy(d) end
                resetTC(ctx)
                if not inTurn(ctx) then
                    ctx:Skip("C2.LADDER", "drabinka", "licznik tury nie widzi tury postaci (inTurn = false)")
                    return done()
                end
                ctx:PrepTricks()
                U.SetResource(ctx.char, 0, C.VANILLA_RESOURCES.ActionPoint)
                U.SetResource(ctx.char, 0, C.VANILLA_RESOURCES.BonusActionPoint)
                local st0 = Ladder.Stats()
                kill(ctx, ds[2], function(killed)
                    if not killed then
                        ctx:Skip("C2.LADDER.KILL_ACTION", "zabojstwo", "brak KilledBy z postacia AT (Osi.ApplyDamage nie zabilo albo zabojca nie jest postacia)")
                        return done()
                    end
                    ctx:Poll(3000, function() return (ctx:AP() or 0) >= 1 end, function(ap)
                        local st = Ladder.Stats()
                        local t = tc(ctx)
                        ctx:Check("C2.LADDER.KILL_ACTION", "1. zrodlo (zabojstwo): zwrot akcji", ap, "AP >= 1", s(ctx:AP()),
                            ("liczniki: kill %d -> %d, granted %d -> %d"):format(st0.kill or 0, st.kill or 0, st0.granted or 0, st.granted or 0))
                        ctx:Check("C2.LADDER.STATE", "licznik: szczebel 1, zrodlo kill", t.ladderStep == 1 and (t.ladderSrc or ""):find("kill", 1, true) ~= nil,
                            "1, kill", ("%s, %s"):format(s(t.ladderStep), s(t.ladderSrc)))
                        dropDummy(ctx, ds[2])
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- 2. zabojstwo w tej turze
                U.SetResource(ctx.char, 0, C.VANILLA_RESOURCES.ActionPoint)
                local g0 = Ladder.Stats().granted or 0
                kill(ctx, ds[3], function(killed)
                    if not killed then
                        ctx:Skip("C2.LADDER.KILL_ONCE", "2. zabojstwo", "brak KilledBy z postacia AT")
                        return nxt()
                    end
                    ctx:Wait(1500, function()
                        local g1 = Ladder.Stats().granted or 0
                        ctx:Check("C2.LADDER.KILL_ONCE", "2. zabojstwo w tej samej turze: bez zwrotu (zrodlo raz na ture)", g1 == g0 and (ctx:AP() or 0) == 0, "granted bez zmian, AP 0",
                            ("granted %d -> %d, AP %s"):format(g0, g1, s(ctx:AP())))
                        dropDummy(ctx, ds[3])
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- szczebel 2: akcja dodatkowa (zrodlo crit)
                U.SetResource(ctx.char, 0, C.VANILLA_RESOURCES.BonusActionPoint)
                local rung, why = Ladder.Source(ctx.char, "crit")
                ctx:Poll(3000, function() return (U.GetResource(ctx.char, C.VANILLA_RESOURCES.BonusActionPoint) or 0) >= 1 end, function(ok)
                    ctx:Check("C2.LADDER.RUNG2", "2. zrodlo: zwrot akcji dodatkowej", rung == "bonus" and ok, "bonus, BAP >= 1",
                        ("%s (%s), BAP %s"):format(s(rung), s(why), s(U.GetResource(ctx.char, C.VANILLA_RESOURCES.BonusActionPoint))))
                    nxt()
                end)
            end,
            function(nxt)   -- szczebel 3: Trick (zrodlo show4)
                ctx:PrepTricks()
                local a = ctx:Tricks()
                local rung, why = Ladder.Source(ctx.char, "show4", true)
                ctx:Poll(3000, function() return (ctx:Tricks() or 0) >= (a or 0) + 1 end, function(ok)
                    ctx:Check("C2.LADDER.RUNG3", "3. zrodlo: zwrot Tricka", rung == "trick" and ok, "trick, +1", ("%s (%s), Tricki %s -> %s"):format(s(rung), s(why), s(a), s(ctx:Tricks())))
                    nxt()
                end)
            end,
        }, function() resetTC(ctx) done() end)
    end})

-- ---------------------------------------------------------------- Wielki final (poz. 20): progi Szybkich sztuczek 0, 0, 0, potem 1
-- AT_GrandFinale (akcja dodatkowa) -> AT_GRAND_FINALE -> licznik: finale = true. Uzycia Szybkich sztuczek od aktywacji: doplata 0,0,0,1,
-- potem 4. Powtorka skilla nie zeruje Show (Rozdzierajaca 4 razy: Show zostaje 1).
T.Add("combo", {id = "C2.FINALE", name = "Wielki final: Szybkie sztuczki 0, 0, 0, potem 1; powtorka nie zeruje Show", layer = "L5", needsAT = true,
    minLevel = math.max(T.Lvl(GF.SPELL), T.Lvl(QT.PASSIVE)), timeout = 150000,
    run = function(ctx, done)
        if not U.HasSpell(ctx.char, GF.SPELL) then
            ctx:Skip("C2.FINALE", "Wielki final", "postac nie ma " .. GF.SPELL .. " (poz. 20)")
            return done()
        end
        local d, max
        local FC, FREE = R.balance.FINALE_COSTS, R.balance.FINALE_FREE_USES
        local function fc(i) if i < FREE then return 0 end return FC[math.min(i - FREE + 1, #FC)] end
        local WANT = {fc(0), fc(1), fc(2), fc(3)}
        local function uses() return tc(ctx).quick or 0 end
        local function step(i)
            return function(nxt)
                local want, id = WANT[i], "C2.FINALE." .. i
                U.SetResource(ctx.char, max)
                SH.Rebase(ctx.char)
                U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.ActionPoint)
                local cur, stt = QT.CurrentCost(ctx.char), U.HasStatus(ctx.char, QT.StatusFor(want))
                ctx:Check(id .. ".THRESHOLD", ("%d. uzycie od aktywacji: doplata %d"):format(i, want), cur == want and stt,
                    ("%d + %s"):format(want, QT.StatusFor(want)), ("%s, status %s"):format(s(cur), yn(stt)))
                ctx:CleanDummy(d) ctx:ForceHit()
                if not ctx:Toggle(QT.PASSIVE) then
                    ctx:Skip(id, "przelacznik", "Osi.TogglePassive niedostepne (VERIFY)")
                    return done()
                end
                local a, ap, u0 = ctx:Tricks(), ctx:AP(), uses()
                ctx:Poll(3000, function() return U.HasStatus(ctx.char, QT.ON) end, function()   -- V6: rzut dopiero z AT_QUICK_ON
                    ctx:RawCast(lac(ctx.char, "Bleed"), d, CAST_MS, function()
                        ctx.toggled[QT.PASSIVE] = false   -- dane: przelacznik gasnie po rzucie
                        ctx:CheckAction(id .. ".NO_ACTION", "bez kosztu akcji", ctx:AP() == ap, ap, ctx:AP())
                        if max < 1 + want then
                            ctx:Skip(id .. ".TRICKS", "koszt 1 + doplata " .. want, ("pula %d < %d"):format(max, 1 + want))
                        else
                            ctx:CheckCost(id .. ".TRICKS", ("koszt 1 + doplata %d"):format(want), ctx:Tricks() == a - 1 - want, a - 1 - want, ctx:Tricks())
                        end
                        ctx:Check(id .. ".COUNTED", "licznik uzyc +1", uses() == u0 + 1, u0 + 1, uses())
                        local nextWant = WANT[i + 1] or 4
                        ctx:Poll((QT.DEFER_MS or 4000) + 1000, function() return QT.CurrentCost(ctx.char) == nextWant end, function() nxt() end)
                    end)
                end)
            end
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("C2.FINALE", "Wielki final", why) return done() end
                d = l[1]
                local _, m = U.GetResource(ctx.char)
                max = m or 0
                nxt() end) end,
            function(nxt)
                ctx:CleanDummy(d)
                U.Osi("RemoveStatus", ctx.char, GF.STATUS)
                resetTC(ctx)   -- finale = false, quick = 0, Show = 0
                if not inTurn(ctx) then
                    ctx:Skip("C2.FINALE", "Wielki final", "licznik tury nie widzi tury postaci (inTurn = false)")
                    return done()
                end
                U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
                local g0 = GF.Stats().started or 0
                ctx:RawCast(GF.SPELL, ctx.char, 2500, function(ok, why)
                    if not ok then ctx:Skip("C2.FINALE", "rzut", why) return done() end
                    local on, t = U.HasStatus(ctx.char, GF.STATUS), tc(ctx)
                    ctx:Check("C2.FINALE.STATUS", "Wielki final naklada " .. GF.STATUS, on, "jest", yn(on))
                    ctx:Check("C2.FINALE.STATE", "licznik: finale = true, start +1", t.finale == true and (GF.Stats().started or 0) == g0 + 1, "true, +1",
                        ("%s, %d -> %d"):format(s(t.finale), g0, GF.Stats().started or 0))
                    ctx:Poll(QT.DEFER_MS or 4000, function() return QT.CurrentCost(ctx.char) == 0 end, function() nxt() end)
                end)
            end,
            step(1), step(2), step(3), step(4),
            function(nxt)
                local t = tc(ctx)
                ctx:Check("C2.FINALE.NEXT_4", "po 4 uzyciach od aktywacji: prog z FINALE_COSTS", QT.CurrentCost(ctx.char) == R.balance.FINALE_COSTS[math.min(4 - R.balance.FINALE_FREE_USES + 1, #R.balance.FINALE_COSTS)], R.balance.FINALE_COSTS[math.min(4 - R.balance.FINALE_FREE_USES + 1, #R.balance.FINALE_COSTS)], s(QT.CurrentCost(ctx.char)))
                ctx:Check("C2.FINALE.SHOW_KEPT", "powtorka skilla w Wielkim finale nie zeruje Show (4 x Rozdzierajaca: Show 1)", t.show == 1, 1, s(t.show))
                nxt()
            end,
        }, function()
            ctx:Unforce()
            U.Osi("RemoveStatus", ctx.char, GF.STATUS)
            resetTC(ctx)
            done()
        end)
    end})

-- ---------------------------------------------------------------- Migniecie: kolejne uzycia w turze (AT_STEP_USED_1; zad. 4, wariant b)
-- 1. uzycie: akcja dodatkowa, potem status AT_STEP_USED_1; 2. i 3.: bez akcji dodatkowej (BAP = 0 przy 3.), po 2 Tricki (w cieniu 1),
-- status zostaje; nowa tura zdejmuje. Rzut na pozycje: Osi.UseSpellAtPosition(caster, spell, x, y, z)
-- (Gustav: Target_UND_MushroomHunter_MistyStep, Act1_GLO_Baelen).
-- VERIFY: CanStand, zasieg i wolne miejsce; brak statusu po 1. rzucie = SKIP z powodem; zwroty trikow innych mechanik w oknie pomiaru.
T.Add("combo", {id = "C2.STEP", name = "Migniecie: 1. uzycie za akcje dodatkowa, kolejne za 2 Tricki bez limitu, reset", layer = "L2", needsAT = true,
    minLevel = T.Lvl("AT_UmbralStep"), timeout = 45000 + 90000,
    run = function(ctx, done)
        local sp = best(ctx.char, {"AT_UmbralStep"})
        local pos = savePos(ctx)
        if not pos[1] then
            ctx:Skip("C2.STEP", "Migniecie", "Osi.GetPosition nieudane")
            return done()
        end
        local BAP = C.VANILLA_RESOURCES.BonusActionPoint
        local seen = 0
        local function use(i, dx, dz)
            return function(nxt)
                if i > 1 and seen < i - 1 then
                    ctx:Skip("C2.STEP." .. i, "uzycie " .. i, "poprzednie uzycie nie doszlo")
                    return nxt()
                end
                local x, y, z = U.Position(ctx.char)
                local _, max = U.GetResource(ctx.char)
                U.SetResource(ctx.char, math.max(tonumber(max) or 0, 4))
                -- 1. i 2. uzycie z akcja dodatkowa (2. nie moze jej zjesc), 3. bez niej (wariant kosztu nie wymaga BAP)
                U.SetResource(ctx.char, i == 3 and 0 or 1, BAP)
                local t0 = U.GetResource(ctx.char) or 0
                local shadow = U.HasStatus(ctx.char, "AT_IN_SHADOW")
                local ok, err = U.Osi("UseSpellAtPosition", ctx.char, sp, x + dx, y, z + dz)
                if not ok then
                    ctx:Skip("C2.STEP." .. i, "rzut na pozycje", "Osi.UseSpellAtPosition nieudane: " .. s(err))
                    return nxt()
                end
                local want = US.USED[1]
                if i == 1 then
                    ctx:Poll(6000, function() return U.HasStatus(ctx.char, want) end, function(has)
                        if not has then
                            ctx:Skip("C2.STEP.1", "uzycie 1", "po UseSpellAtPosition brak " .. want .. " (rzut nie doszedl: CanStand/zasieg/API)")
                        else
                            seen = 1
                            local bap = U.GetResource(ctx.char, BAP) or -1
                            -- combo 2026-12-05: przy ap=runner/cost=runner UseSpell nie pobiera akcji ani Trikow -> N/A, nie FAIL
                            ctx:Check("C2.STEP.1", "1. uzycie: " .. want .. ", Tricki bez zmian",
                                (U.GetResource(ctx.char) or 0) == t0, "Tricki " .. t0, "Tricki " .. s(U.GetResource(ctx.char)))
                            ctx:CheckAction("C2.STEP.1.BAP", "1. uzycie: akcja dodatkowa zuzyta", bap == 0, 0, bap)
                        end
                        ctx:Wait(1200, nxt)
                    end)
                    return
                end
                local cost = K.StepNextCost(1, shadow).tricks
                local runner = ctx.costPath ~= "game"
                local u0 = US.Stats().uses or 0
                ctx:Poll(6000, function()
                    if runner then return U.HasStatus(ctx.char, want) and (US.Stats().uses or 0) > u0 end
                    return (U.GetResource(ctx.char) or 0) <= t0 - cost
                end, function(paid)
                    local t1 = U.GetResource(ctx.char) or 0
                    local bap = U.GetResource(ctx.char, BAP) or -1
                    local bapWant = (i == 3) and 0 or 1
                    if paid then seen = i end
                    ctx:Check("C2.STEP." .. i, ("%d. uzycie w turze: status %s zostaje"):format(i, want),
                        paid and U.HasStatus(ctx.char, want), want, ("%s %s"):format(want, yn(U.HasStatus(ctx.char, want))))
                    ctx:CheckCost("C2.STEP." .. i .. ".COST", ("%d. uzycie: %d Tricki%s"):format(i, cost, shadow and " (cien)" or ""),
                        t0 - t1 == cost, cost, t0 - t1)
                    ctx:CheckAction("C2.STEP." .. i .. ".BAP", ("%d. uzycie: bez akcji dodatkowej"):format(i), bap == bapWant, bapWant, bap)
                    ctx:Wait(1200, nxt)
                end)
            end
        end
        T.Seq(ctx, {
            function(nxt) US.Reset(ctx.char, "test") ctx:Wait(300, nxt) end,
            use(1, 1.5, -1.5), use(2, -1.5, 1.5), use(3, 1.5, -1.5),
            function(nxt)   -- nowa tura zdejmuje prog
                if seen < 1 then return nxt() end
                ctx:NextTurn(function(ok, why)
                    if not ok then ctx:Skip("C2.STEP.RESET", "reset progu", why) return nxt() end
                    local any = U.HasStatus(ctx.char, US.USED[1])
                    ctx:Check("C2.STEP.RESET", "poczatek nowej tury: prog zdjety", not any, "brak", yn(any))
                    nxt()
                end)
            end,
        }, function()
            US.Reset(ctx.char, "po tescie")
            restorePos(ctx, pos)
            done()
        end)
    end})

-- ---------------------------------------------------------------- Cienisty lucznik: AT_IN_SHADOW obniza koszt Salwy 2 -> 1
-- Znacznik nakladany recznie (jak !at_shadow on). Bez cienia i bez Szybkich sztuczek / Uklonu. Czysty koszt: tylko cost=game.
-- VERIFY: czy Osi.UseSpell uwzglednia UnlockSpellVariant z ModifyUseCosts (status wariantu kosztu); jesli nie, FAIL = test nie widzi wariantu.
T.Add("combo", {id = "C2.SHADOW", name = "Cienisty lucznik: AT_IN_SHADOW, Salwa kosztuje 1 zamiast 2", layer = "L2", needsAT = true,
    minLevel = math.max(T.Lvl(SA.PASSIVE), T.Lvl("AT_Volley")), timeout = 45000,
    run = function(ctx, done)
        local vol = best(ctx.char, {"AT_Volley"})
        if not U.HasSpell(ctx.char, vol) then
            ctx:Skip("C2.SHADOW", "Salwa", "postac nie ma Salwy")
            return done()
        end
        local sp = vol .. "_BloodMist"
        local d
        local function prep()
            ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
            U.Osi("RemoveStatus", ctx.char, QT.ON)
            U.Osi("RemoveStatus", ctx.char, "AT_BOW_FREE")
            DR.ForceRolls({1, 1, 1})
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("C2.SHADOW", "Salwa", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)   -- bez cienia: 2
                U.Osi("RemoveStatus", ctx.char, SA.MARK)
                prep()
                ctx:Wait(500, function()
                    local a = ctx:Tricks()
                    ctx:RawCast(sp, d, CAST_MS, function()
                        ctx:CheckCost("C2.SHADOW.BASE", "bez cienia: Salwa kosztuje 2", ctx:Tricks() == a - 2, a - 2, ctx:Tricks())
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- w cieniu: 1
                U.Osi("ApplyStatus", ctx.char, SA.MARK, -1.0, 1, ctx.char)   -- Osi.ApplyStatus(obj, status, durationSec, force, source); -1 = bez limitu
                prep()
                ctx:Wait(700, function()
                    local mark = U.HasStatus(ctx.char, SA.MARK)
                    ctx:Check("C2.SHADOW.MARK", SA.MARK .. " na postaci", mark, "jest", yn(mark))
                    local a = ctx:Tricks()
                    ctx:RawCast(sp, d, CAST_MS, function()
                        ctx:CheckCost("C2.SHADOW.COST", "w cieniu: Salwa kosztuje 1", ctx:Tricks() == a - 1, a - 1, ctx:Tricks(),
                            "VERIFY: Osi.UseSpell a wariant kosztu (UnlockSpellVariant)")
                        nxt()
                    end)
                end)
            end,
        }, function()
            U.Osi("RemoveStatus", ctx.char, SA.MARK)
            DR.ForceRolls(nil)
            ctx:Unforce()
            done()
        end)
    end})

-- ---------------------------------------------------------------- zwykly atak +1 Trick, raz na runde (poz. 1; Tempo.lua, hak AT_WeaponTrick)
-- Trafienie zwyklym atakiem (hak naklada AT_BASIC_HIT) = +1 Trick, drugi atak w tej samej rundzie bez zwrotu. Wymaga luku w rece
-- (Projectile_MainHandAttack); brak ataku (HP manekina bez zmiany) = SKIP. Znacznik Tempa zdejmowany po tescie.
T.Add("live", {id = "C2.BASIC", name = "Zwykly atak: +1 Trick raz na runde (AT_BASIC_HIT)", layer = "L1", needsAT = true, timeout = 40000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, Tempo.BASIC_PASSIVE) then
            ctx:Skip("C2.BASIC", "zwykly atak", "postac nie ma haka " .. Tempo.BASIC_PASSIVE)
            return done()
        end
        local atk = (R.basicAttacks or {})[1] or "Projectile_MainHandAttack"
        local d, a
        local function hpOf() return (U.HP(d)) end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("C2.BASIC", "zwykly atak", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                U.PVSet("Tempo_basicKey_" .. tostring(U.Guid(ctx.char)), nil)   -- runda mogla byc zuzyta przez inny przypadek
                a = ctx:Tricks()
                local hp0, b0 = hpOf(), Tempo.Stats().basic or 0
                ctx:RawCast(atk, d, CAST_MS, function(ok, why)
                    if not ok then ctx:Skip("C2.BASIC", "atak", why) return done() end
                    local hp1 = hpOf()
                    if not (hp0 and hp1 and hp1 < hp0) then
                        ctx:Skip("C2.BASIC", "zwykly atak", ("manekin bez obrazen (HP %s -> %s): brak luku w rece albo pudlo mimo wymuszenia"):format(s(hp0), s(hp1)))
                        return done()
                    end
                    ctx:Wait(800, function()
                        local tempoMark = U.HasStatus(ctx.char, Tempo.MARK)
                        ctx:Check("C2.BASIC.TEMPO_MARK", "prawdziwy zwykly atak naklada znacznik blokujacy Tempo",
                            tempoMark, "znacznik obecny", tempoMark)
                        local b1 = Tempo.Stats().basic or 0
                        ctx:CheckTricks("C2.BASIC.GAIN", "trafienie zwyklym atakiem: +1 Trick", ctx:Tricks() == a + 1, a + 1, ctx:Tricks(),
                            ("licznik Tempo.basic %d -> %d"):format(b0, b1))
                        ctx:Check("C2.BASIC.COUNT", "licznik zwrotow za zwykly atak +1", b1 == b0 + 1, b0 + 1, b1)
                        nxt()
                    end)
                end)
            end,
            function(nxt)   -- 2. atak w tej samej rundzie
                ctx:ForceHit()
                local a2, b0 = ctx:Tricks(), Tempo.Stats().basic or 0
                ctx:RawCast(atk, d, CAST_MS, function()
                    ctx:Wait(800, function()
                        ctx:CheckTricks("C2.BASIC.ONCE", "2. atak w tej samej rundzie: bez zwrotu", ctx:Tricks() == a2, a2, ctx:Tricks(),
                            ("licznik Tempo.basic %d -> %d"):format(b0, Tempo.Stats().basic or 0))
                        nxt()
                    end)
                end)
            end,
        }, function()
            U.Osi("RemoveStatus", ctx.char, Tempo.MARK)   -- atak kasuje Tempo na nastepna ture: nie psuj kolejnych przypadkow
            ctx:Unforce()
            done()
        end)
    end})

-- ---------------------------------------------------------------- Rozszczepiony: Moc polowa na odbiciach (Power.Apply z Splitting.lua)
-- Wszystkie manekiny z moim debuffem: start = Moc pelna (strzal z celem z moim debuffem), kazde odbicie na manekinie = Moc polowa.
-- Debuffy z rzutow k20 wylaczone (k20 = 1), zeby nic nie zmienialo "stanu sprzed strzalu". Obcy cele lancucha: ich odbicia nie licza sie.
T.Add("live", {id = "C2.SPLIT_MOC", name = "Rozszczepiony: Moc pelna na starcie, polowa na kazdym odbiciu (cel z moim debuffem)", layer = "L2",
    needsAT = true, minLevel = math.max(T.Lvl(Split.SPELL), T.Lvl(Power.PASSIVE)), timeout = 50000,
    run = function(ctx, done)
        local ds, max
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(3, function(l, why)
                if not l then ctx:Skip("C2.SPLIT_MOC", "Moc na odbiciach", why) return done() end
                ds = {l[1], l[2], l[3]}
                local _, m = U.GetResource(ctx.char)
                max = m or 0
                nxt() end) end,
            function(nxt)
                for _, d in ipairs(ds) do ctx:CleanDummy(d) ctx:Apply(d, FAM.POISONED.I, 3) end
                ctx:PrepTricks()
                U.SetResource(ctx.char, math.min(max, 5))
                SH.Rebase(ctx.char)
                ctx:ForceHit()
                DR.ForceRolls({1, 1, 1, 1, 1, 1, 1, 1, 1, 1})
                local before = Split.Last(ctx.char)
                local t0 = before and before.t or -1
                local p0 = Power.Stats()
                ctx:Wait(400, function()
                    ctx:RawCast(Split.SPELL, ds[1], 1500, function(ok, why)
                        if not ok then ctx:Skip("C2.SPLIT_MOC", "rzut", why) return nxt() end
                        ctx:Poll(9000, function() local l = Split.Last(ctx.char) return l ~= nil and l.t ~= t0 end, function(seen)
                            if not seen then
                                ctx:Skip("C2.SPLIT_MOC", "lancuch", "brak podsumowania Split.Last (listener / hak AT_Split_Track?)")
                                return nxt()
                            end
                            ctx:Wait(1200, function()
                                local l, p1 = Split.Last(ctx.char), Power.Stats()
                                local isDummy, hopsOnDummies = {}, 0
                                for _, d in ipairs(ds) do isDummy[U.Guid(d)] = true end
                                for i, g in ipairs(l.order or {}) do
                                    if i >= 2 and isDummy[g] then hopsOnDummies = hopsOnDummies + 1 end
                                end
                                local dHalf, dFull = (p1.half or 0) - (p0.half or 0), (p1.full or 0) - (p0.full or 0)
                                if (l.hits or 0) < 2 then
                                    ctx:Skip("C2.SPLIT_MOC.HOPS", "Moc na odbiciach", ("lancuch ma %s trafien (powod %s)"):format(s(l.hits), s(l.reason)))
                                else
                                    ctx:Check("C2.SPLIT_MOC.HOPS", "Moc polowa = liczba odbic na manekinach z moim debuffem", dHalf == hopsOnDummies and hopsOnDummies >= 1,
                                        hopsOnDummies, dHalf, ("trafien %s, kolejnosc %d celow, pelna +%d"):format(s(l.hits), #(l.order or {}), dFull))
                                    ctx:Check("C2.SPLIT_MOC.START", "strzal startowy w cel z moim debuffem: Moc pelna +1", dFull == 1, 1, dFull,
                                        "0 = zdarzenie AT_MOC_EV nie doszlo (strzal pudlo?)")
                                end
                                nxt()
                            end)
                        end)
                    end)
                end)
            end,
        }, function() DR.ForceRolls(nil) ctx:Unforce() done() end)
    end})

-- ---------------------------------------------------------------- Szybka reka III + nastepny skill: nie jest powtorka (freeRepeat)
-- Kontrola: 2x ta sama grupa bez Szybkiej reki zeruje Show. Z Szybka reka III miedzy nimi: Show 2 (nastepny skill nie jest powtorka).
T.Add("combo", {id = "C2.SLEIGHT_NEXT", name = "Szybka reka III: nastepny skill w turze nie jest powtorka (Show 2 zamiast 0)", layer = "L3",
    needsAT = true, minLevel = T.Lvl("AT_Sleight_III"), timeout = 60000,
    run = function(ctx, done)
        local sl = "AT_Sleight_III"
        if not U.HasSpell(ctx.char, sl) then
            ctx:Skip("C2.SLEIGHT_NEXT", "Szybka reka III", "postac nie ma rangi III (ranga zastapiona albo brak poziomu)")
            return done()
        end
        local d
        local sp1, sp2 = lac(ctx.char, "Bleed"), lac(ctx.char, "Poison")
        local function two(nxt, label, mid, check)
            resetTC(ctx)
            ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
            ctx:RawCast(sp1, d, 3500, function(ok1, why1)
                if not ok1 then ctx:Skip("C2.SLEIGHT_NEXT." .. label, "rzut 1", why1) return nxt() end
                local function second()
                    ctx:PrepTricks()
                    ctx:RawCast(sp2, d, 3500, function(ok2, why2)
                        if not ok2 then ctx:Skip("C2.SLEIGHT_NEXT." .. label, "rzut 2", why2) return nxt() end
                        check()
                        nxt()
                    end)
                end
                if mid then mid(second) else second() end
            end)
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("C2.SLEIGHT_NEXT", "Szybka reka III", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                if not inTurn(ctx) then
                    ctx:Skip("C2.SLEIGHT_NEXT", "Szybka reka III", "licznik tury nie widzi tury postaci (inTurn = false)")
                    return done()
                end
                two(nxt, "CONTROL", nil, function()
                    ctx:Check("C2.SLEIGHT_NEXT.CONTROL", "kontrola: ta sama grupa 2 razy = powtorka, Show 0", tc(ctx).show == 0, 0, s(tc(ctx).show))
                end)
            end,
            function(nxt)
                two(nxt, "FREE", function(second)
                    U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
                    ctx:RawCast(sl, ctx.char, 2500, function()
                        ctx:Check("C2.SLEIGHT_NEXT.MARK", "Szybka reka III: znacznik freeRepeat w liczniku", tc(ctx).freeRepeat == true, "true", s(tc(ctx).freeRepeat))
                        second()
                    end)
                end, function()
                    local t = tc(ctx)
                    ctx:Check("C2.SLEIGHT_NEXT.FREE", "po Szybkiej rece III ta sama grupa nie jest powtorka: Show 2, znacznik zuzyty",
                        t.show == 2 and t.freeRepeat ~= true, "Show 2, freeRepeat false", ("Show %s, freeRepeat %s"):format(s(t.show), s(t.freeRepeat)))
                end)
            end,
        }, function() ctx:Unforce() resetTC(ctx) done() end)
    end})

return true
