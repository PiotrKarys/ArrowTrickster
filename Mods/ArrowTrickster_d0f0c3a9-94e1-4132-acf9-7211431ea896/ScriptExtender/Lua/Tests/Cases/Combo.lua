-- combo (flaky): interakcje mechanik v1.0 w walce z wrogim manekinem (runner: EnsureCombat).
-- Przeniesione ze starej klasy (Tests/Cases/Combo.lua): As w rekawie + Wymierzony (ta sama tura i miedzy turami),
-- Szybkie sztuczki x kazdy skill z listy QUICK. Nowe w v1.0: Uklon + Szybkie sztuczki (warstwa AT_QUICK_BOW_N).
-- Echo usuniete w v1.0 (bez przypadkow Echa); Szybka reka: L2.SLEIGHT (Live.lua).
-- Osi.UseSpell omija koszt i Cooldown: koszt = ctx:CheckCost (tylko cost=game), bilans ze zwrotem = ctx:CheckTricks.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")

local CAST_MS = 4000
local s, yn = K.s, K.yn

local function best(char, list)
    for _, sp in ipairs(list) do if U.HasSpell(char, sp) then return sp end end
    return list[#list]
end

local function quickUses(ctx) return (TC.Get(ctx.char) or {}).quick or 0 end

-- ---------------------------------------------------------------- As w rekawie + Wymierzony (poz. 5)
-- Pudlo Wymierzonym w cel z moim debuffem -> znacznik Asa (2 tury, liczone turami strzelca); trafienie -> -2 +1.
-- Dwa warianty: ta sama tura (UseSpell omija raz na ture) i miedzy turami (znacznik musi dotrwac; EndTurn).
local lvAceAimed = math.max(T.Lvl("AT_Aimed"), T.Lvl("AT_Ace"))

local function aceAimed(id, nextTurn)
    T.Add("combo", {id = id, name = "As w rekawie + Wymierzony (" .. (nextTurn and "miedzy turami" or "ta sama tura") .. ")", layer = "L2",
        needsAT = true, minLevel = lvAceAimed, timeout = 35000 + (nextTurn and 2 or 1) * 90000,
        run = function(ctx, done)
            local d, a, marked
            local sp = best(ctx.char, {"AT_Aimed_III", "AT_Aimed_II", "AT_Aimed"})
            T.Seq(ctx, {
                function(nxt) ctx:Dummies(1, function(l, why)
                    if not l then ctx:Skip(id, "As + Wymierzony", why) return done() end
                    d = l[1] nxt() end) end,
                function(nxt)
                    ctx:CleanDummy(d) ctx:Apply(d, "AT_BANE_I", 4) ctx:PrepTricks()
                    ctx:ForceMiss(d, function(okMiss, info)
                        if not okMiss then
                            ctx:Skip(id .. ".MARK", "pudlo Wymierzonym", "wymuszone pudlo niepotwierdzone: " .. info)
                            return nxt()
                        end
                        local hp0 = U.HP(d)
                        ctx:Cast(sp, d, CAST_MS, function()
                            if (U.HP(d) or 0) < (hp0 or 0) then
                                ctx:Skip(id .. ".MARK", "pudlo Wymierzonym", "mimo " .. info .. " strzal trafil (naturalna 20?)")
                                return nxt()
                            end
                            marked = ctx:Check(id .. ".MARK", "pudlo Wymierzonym: znacznik Asa na celu", U.HasStatus(d, "AT_ACE_MARK"), "jest",
                                yn(U.HasStatus(d, "AT_ACE_MARK")), info)
                            nxt()
                        end)
                    end)
                end,
                function(nxt)
                    if not marked then ctx:Skip(id .. ".REFUND", "zwrot Asa", "brak znacznika z kroku wczesniej") return nxt() end
                    local function hit()
                        local still = U.HasStatus(d, "AT_ACE_MARK")
                        ctx:PrepTricks() ctx:ForceHit()
                        a = ctx:Tricks()
                        local r0 = Ace.Stats().refunds or 0
                        ctx:Cast(sp, d, CAST_MS, function()
                            ctx:CheckTricks(id .. ".REFUND", "trafienie oznaczonego celu z moim debuffem: -2 +1 (As)", ctx:Tricks() == a - 1, a - 1,
                                ctx:Tricks(), ("znacznik przed trafieniem: %s, zwroty Asa %d -> %d"):format(yn(still), r0, Ace.Stats().refunds or 0))
                            ctx:Unforce()
                            nxt()
                        end)
                    end
                    if not nextTurn then return hit() end
                    ctx:NextTurn(function(ok, why)   -- Wymierzony: raz na ture (dane)
                        if not ok then ctx:Skip(id .. ".REFUND", "zwrot Asa", why) return nxt() end
                        local kept = U.HasStatus(d, "AT_ACE_MARK")
                        ctx:Check(id .. ".MARK_KEPT", "znacznik Asa dotrwal do nastepnej tury strzelca", kept, "jest", yn(kept))
                        hit()
                    end)
                end,
            }, done)
        end})
end

aceAimed("C.ACE_AIMED_SAME", false)
aceAimed("C.ACE_AIMED_TURN", true)

-- ---------------------------------------------------------------- Szybkie sztuczki x kazdy skill z listy QUICK (poz. 4)
-- Bez kontenerow (kontenera sie nie rzuca) i bez Strzalu teleportujacego (cel + punkt docelowy: Osi.UseSpell bierze jeden cel).
-- Spelle, ktorych postac nie ma (ranga zastapiona, wybor), = SKIP. Prog > 2 (pula) -> swieza tura.
local function containerOf(name)
    if R.spells[name] then return name end
    for cname, sp in pairs(R.spells) do
        for _, v in ipairs(sp.warianty or {}) do if v == name then return cname end end
    end
    return nil
end

-- AT_Teleporting (Teleportation: cel = przenoszona postac + punkt docelowy) nie rzuca sie Osi.UseSpell z jednym celem: CastedSpell nie
-- przychodzi, wiec ".COUNTED" padal (1 zamiast 2; raporty 2026-12-11 R2.2, blad testu). Szybkie sztuczki x Teleport: L6.TELE (UseSpell z celem i znacznikiem)
-- i !at_watch w grze.
local QUICK_SKIP = {AT_Teleporting = true}
for _, name in ipairs((R.lists or {}).QUICK or {}) do
    local reg = R.spells[name]
    if not (reg and #(reg.warianty or {}) > 0) and not QUICK_SKIP[name] then
        local cost = T.SpellTricks(name)
        local cname = containerOf(name)
        local id = "C.QUICK_X." .. name
        T.Add("combo", {id = id, name = "Szybkie sztuczki x " .. name, layer = "L2", needsAT = true,
            minLevel = math.max(T.Lvl(QT.PASSIVE), T.Lvl(name)), timeout = 20000 + 90000,
            run = function(ctx, done)
                if not (U.HasSpell(ctx.char, name) or (cname and U.HasSpell(ctx.char, cname))) then
                    ctx:Skip(id, name, "postac nie ma tego spella (ranga zastapiona albo wybor)")
                    return done()
                end
                ctx:Dummies(1, function(l, why)
                    if not l then ctx:Skip(id, name, why) return done() end
                    local d = l[1]
                    local function go()
                        ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                        -- bez przelacznika (2026-12-10): najpierw zuzyta akcja (zwykly atak), potem rzut z doplata
                        ctx:SpendAction(d, function(how)
                            local _, max = U.GetResource(ctx.char)
                            if max then U.SetResource(ctx.char, max) end
                            local a, ap, u0 = ctx:Tricks(), ctx:AP(), quickUses(ctx)
                            local surcharge = QT.CurrentCost(ctx.char) or 1
                            local th = QT.StatusFor(surcharge)
                            ctx:Check(id .. ".ARMED", name .. ": akcja zuzyta, prog " .. th, ap == 0 and U.HasStatus(ctx.char, th), "akcja 0 + " .. th,
                                ("akcja %s, prog %s"):format(s(ap), yn(U.HasStatus(ctx.char, th))), how)
                            ctx:RawCast(name, d, CAST_MS, function()
                                local ap1 = ctx:AP()
                                local refund = (ctx:Tricks() or 0) - (a - cost - surcharge)
                                ctx:CheckAction(id .. ".NO_ACTION", name .. ": bez kosztu akcji", ap1 == ap, ap, ap1)
                                ctx:CheckCost(id .. ".TRICKS", ("%s: koszt %d + doplata %d"):format(name, cost, surcharge), refund >= 0 and refund <= 1,
                                    a - cost - surcharge, ctx:Tricks(), "dopuszczalny zwrot +1 (drabinka, Showman, debuff sprzed strzalu)")
                                -- licznik Szybkich liczy z opoznieniem (defer, ~1,2 s po rzucie w grze 2026-12-05): czekaj do 3 s
                                ctx:Poll(3000, function() return quickUses(ctx) >= u0 + 1 end, function()
                                    local u1 = quickUses(ctx)
                                    ctx:Check(id .. ".COUNTED", name .. ": licznik uzyc +1", u1 == u0 + 1, u0 + 1, u1)
                                    ctx:Unforce()
                                    done()
                                end)
                            end)
                        end)
                    end
                    if (QT.CurrentCost(ctx.char) or 1) > 2 then
                        ctx:NextTurn(function(ok, why2)
                            if not ok then ctx:Skip(id, name, why2) return done() end
                            go()
                        end)
                    else go() end
                end)
            end})
    end
end

-- ---------------------------------------------------------------- Uklon + Szybkie sztuczki (wybor B + poz. 4)
-- Prog AT_QUICK_COST_N naklada AT_QUICK_BOW_N: przy Uklonie i zuzytej akcji (Szybkie sztuczki aktywne) skill kosztuje 0 Trickow
-- (Uklon wygrywa, Z1 2026-12-05) i bez akcji; Uklon zuzyty po skillu. AT_BOW_FREE nakladany jak przez AT_TakeABow (1 tura).
T.Add("combo", {id = "C.BOW_QUICK", name = "Uklon + Szybkie sztuczki: Uklon wygrywa, 0 Trickow, bez akcji, bez doplaty (AT_QUICK_BOW_N)", layer = "L3",
    needsAT = true, minLevel = math.max(T.Lvl("AT_TakeABow"), T.Lvl(QT.PASSIVE)), timeout = 30000 + 90000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, "AT_LongShow") then   -- Bis daje Uklon (autor 2026-12-03)
            ctx:Skip("C.BOW_QUICK", "Uklon + Szybkie", "postac nie ma Uklonu (wybor B)")
            return done()
        end
        ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("C.BOW_QUICK", "Uklon + Szybkie", why) return done() end
            local d = l[1]
            local function go()
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                -- bez przelacznika (2026-12-10): najpierw zuzyta akcja, potem Uklon (AT_BOW_FREE z akcja 0: jego wariant wylaczony,
                -- dziala warstwa AT_QUICK_BOW_N), odswiezenie progu jak po rzucie Uklonu w grze (SkillDone -> QuickTricks.Refresh)
                ctx:SpendAction(d, function(how)
                    U.Osi("ApplyStatus", ctx.char, Bow.STATUS, 6.0, 1, ctx.char)
                    ctx:Wait(300, function()
                        QT.Refresh(ctx.char, "test: Uklon po akcji")
                        ctx:Wait(300, function()
                            local n = QT.CurrentCost(ctx.char) or 1
                            local layer = "AT_" .. "QUICK_BOW_" .. n
                            local q = U.HasStatus(ctx.char, layer)
                            ctx:Check("C.BOW_QUICK.LAYER", "prog Szybkich sztuczek trzyma warstwe " .. layer, q, "jest", yn(q), how)
                            local a, ap, used0, skip0 = ctx:Tricks(), ctx:AP(), Bow.Stats().used or 0, QT.Stats().bowSkip or 0
                            local spell = best(ctx.char, {"AT_Lacerating"}) .. "_Bleed"
                            ctx:RawCast(spell, d, CAST_MS, function()
                                local ap1 = ctx:AP()
                                -- Uklon wygrywa z Szybkimi sztuczkami (autor 2026-12-05): 0 Trickow, bez doplaty, licznik bez zmian
                                ctx:CheckCost("C.BOW_QUICK.SURCHARGE", "koszt 0 (Uklon wygrywa, doplata " .. n .. " nie pobrana)", ctx:Tricks() == a, a, ctx:Tricks())
                                local skip1 = QT.Stats().bowSkip or 0
                                ctx:Check("C.BOW_QUICK.NO_COUNT", "licznik Szybkich pominiety przy Uklonie", skip1 == skip0 + 1, skip0 + 1, skip1)
                                ctx:CheckAction("C.BOW_QUICK.NO_ACTION", "bez kosztu akcji", ap1 == ap, ap, ap1)
                                local still, used1 = U.HasStatus(ctx.char, Bow.STATUS), Bow.Stats().used or 0
                                ctx:Check("C.BOW_QUICK.CONSUMED", "Uklon zuzyty po skillu", not still and used1 == used0 + 1, "brak, uzycia +1",
                                    ("%s, uzycia %d -> %d"):format(yn(still), used0, used1))
                                ctx:Unforce()
                                done()
                            end)
                        end)
                    end)
                end)
            end
            if (QT.CurrentCost(ctx.char) or 1) > 2 then
                ctx:NextTurn(function(ok, why2)
                    if not ok then ctx:Skip("C.BOW_QUICK", "swieza tura", why2) return done() end
                    go()
                end)
            else go() end
        end)
    end})

return true
