-- Tempo (Mechanics/Tempo.lua, OWNS: Tempo), v4: +3 przy 0 Trickow, +2 przy 1+, 1. tura +1, zwykly atak 0.
-- Przeniesione ze starej klasy (Tests/Cases/Tempo.lua), bez rang Tempo i Przeplywu. Podstawowe ST.TEMPO.* sa w Mechanics.lua.
-- static: dane bez logiki; state: funkcje czyste i sekwencja tur (bez gry); live (flaky): prawdziwe tury w walce z manekinem.
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")

local s, empty = K.s, K.empty
local B = R.balance

-- ---------------------------------------------------------------- static
T.Add("static", {id = "S.TEMPO2", name = "Tempo: dane = UI + hak AT_WeaponTrick, logika w Lua", layer = "L1", run = function(ctx, done)
    local _, exists = K.field(Tempo.PASSIVE, "DisplayName")
    ctx:Check("S.TEMPO2.PASSIVE", "AT_Tempo istnieje", exists, "istnieje", exists and "istnieje" or "brak")
    local props = K.field(Tempo.PASSIVE, "Properties")
    if props == nil then
        ctx:Skip("S.TEMPO2.HIGHLIGHTED", "Tempo widoczne w karcie", "pole Properties niedostepne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.TEMPO2.HIGHLIGHTED", "AT_Tempo Highlighted (wybor A)", K.contains(props, "Highlighted"), "Highlighted", s(props))
    end
    for _, e in ipairs({{Tempo.PASSIVE, "StatsFunctors"}, {Tempo.PASSIVE, "Conditions"}}) do
        local v, ex = K.field(e[1], e[2])
        ctx:Check(("S.TEMPO2.NO_LOGIC.%s.%s"):format(e[1], e[2]), e[1] .. "." .. e[2] .. " puste (logika w Mechanics/Tempo.lua)", ex and empty(v), "puste", s(v))
    end
    local ctxv = K.field(Tempo.BASIC_PASSIVE, "StatsFunctorContext")
    if ctxv == nil then
        ctx:Skip("S.TEMPO2.HOOK.CONTEXT", "AT_WeaponTrick OnAttack", "pole StatsFunctorContext niedostepne w Ext.Stats (VERIFY)")
    else
        ctx:Check("S.TEMPO2.HOOK.CONTEXT", "AT_WeaponTrick: OnAttack", K.contains(ctxv, "OnAttack"), "OnAttack", s(ctxv))
    end
    K.checkField(ctx, "S.TEMPO2.HOOK.CONDITIONS", Tempo.BASIC_PASSIVE, "Conditions", {"Projectile_MainHandAttack", "Target_MainHandAttack"})
    K.exists(ctx, "S.TEMPO2.MARK", Tempo.MARK)
    K.exists(ctx, "S.TEMPO2.BASIC_HIT", Tempo.BASIC_HIT)
    ctx:Check("S.TEMPO2.BASIC_LIST", "rejestr: lista zwyklych atakow niepusta", #(R.basicAttacks or {}) >= 2, ">= 2", #(R.basicAttacks or {}))
    ctx:Check("S.TEMPO2.DETECT", "zrodlo wykrycia ataku: aktywny znacznik statusu", Tempo.DETECT == "status", "status", s(Tempo.DETECT))
    ctx:Check("S.TEMPO2.TABLE", "tabela Tempo pochodzi z balans.json",
        Tempo.FIRST_TURN_GAIN == B.TRICKS_TEMPO_FIRST_TURN and Tempo.GAIN.zero == B.TRICKS_TEMPO_EMPTY
            and Tempo.GAIN.some == B.TRICKS_TEMPO_NONEMPTY,
        ("%s/%s/%s"):format(s(B.TRICKS_TEMPO_FIRST_TURN), s(B.TRICKS_TEMPO_EMPTY), s(B.TRICKS_TEMPO_NONEMPTY)),
        ("%s/%s/%s"):format(s(Tempo.FIRST_TURN_GAIN), s(Tempo.GAIN.zero), s(Tempo.GAIN.some)))
    ctx:Check("S.TEMPO2.NO_REMOVED", "bez Przeplywu i rang Tempo (usuniete)", Tempo.FLOW_PASSIVE == nil and Tempo.FLOW_ENABLED == nil
        and Tempo.RANK1_PASSIVE == nil and Tempo.RANK2_PASSIVE == nil, "brak pol", "sa")
    done()
end})

-- ---------------------------------------------------------------- state: funkcje czyste
-- {id, tricksAtEnd, attacked, firstTurn, level, opts, oczekiwany zwrot}
local GAIN_CASES = {
    {"ZERO",              0, false, false, 1,  nil, B.TRICKS_TEMPO_EMPTY},
    {"ONE",               1, false, false, 1,  nil, B.TRICKS_TEMPO_NONEMPTY},
    {"MANY",              5, false, false, 8,  nil, B.TRICKS_TEMPO_NONEMPTY},
    {"NEGATIVE_AS_ZERO", -1, false, false, 1,  nil, B.TRICKS_TEMPO_EMPTY},
    {"NIL_AS_ZERO",     nil, false, false, 1,  nil, B.TRICKS_TEMPO_EMPTY},
    {"ATTACK_ZERO",       0, true,  false, 1,  nil, 0},
    {"ATTACK_MANY",       3, true,  false, 1,  nil, 0},
    {"FIRST",             0, false, true,  1,  nil, B.TRICKS_TEMPO_FIRST_TURN},
    {"FIRST_MANY",        6, false, true,  1,  nil, B.TRICKS_TEMPO_FIRST_TURN},
    {"FIRST_IGNORES_ATTACK", 0, true, true, 1, nil, B.TRICKS_TEMPO_FIRST_TURN},
    {"STALE_CANCEL",      0, false, false, 1,  {cancelled = true}, B.TRICKS_TEMPO_EMPTY},
    {"HIGH_LEVEL_SAME",   0, false, false, 20, nil, B.TRICKS_TEMPO_EMPTY},
}

T.Add("state", {id = "ST.TEMPO2.GAIN", name = "Tempo: zwrot (funkcja czysta, v4)", layer = "L1", run = function(ctx, done)
    for _, c in ipairs(GAIN_CASES) do
        local g, why = Tempo.Gain(c[2], c[3], c[4], c[5], c[6])
        ctx:Check("ST.TEMPO2.GAIN." .. c[1], ("koniec %s, atak %s, 1. tura %s, poz. %d"):format(s(c[2]), s(c[3]), s(c[4]), c[5]),
            g == c[7], c[7], s(g) .. " (" .. s(why) .. ")")
    end
    done()
end})

T.Add("state", {id = "ST.TEMPO2.CLAMP", name = "Tempo: nie ponad maksimum", layer = "L1", run = function(ctx, done)
    for _, c in ipairs({
        {"BELOW", 0, 2, 6, 2}, {"TO_MAX", 5, 2, 6, 6}, {"EQ_MAX", 6, 1, 6, 6}, {"OVER_MAX_STAYS", 7, 1, 6, 7},
        {"NO_MAX", 3, 2, nil, 5}, {"ZERO_GAIN", 4, 0, 6, 4}, {"THREE_TO_MAX", 4, 3, 6, 6},
    }) do
        local v = Tempo.Clamp(c[2], c[3], c[4])
        ctx:Check("ST.TEMPO2.CLAMP." .. c[1], ("%d + %d, max %s"):format(c[2], c[3], s(c[4])), v == c[5], c[5], v)
    end
    done()
end})

-- Przebieg kilku tur na sztucznym stanie (Evaluate + zapis konca tury jak w listenerze TurnEnded).
T.Add("state", {id = "ST.TEMPO2.SEQ", name = "Tempo: sekwencja tur (Evaluate, bez gry)", layer = "L1", run = function(ctx, done)
    local saved = Tempo.DETECT
    Tempo.DETECT = "status"
    local max = 6
    local st = {combat = "C", first = true}
    local function turn(id, amount, atk, rk, want, wantAmount)
        local r = Tempo.Evaluate(st, {amount = amount, max = max, level = 5, roundKey = rk, atkStatus = atk})
        ctx:Check("ST.TEMPO2.SEQ." .. id, id, (not r.skip) and r.gain == want and r.newAmount == wantAmount,
            ("+%d -> %d"):format(want, wantAmount), r.skip and "skip" or ("+%d -> %d (%s, koniec z %s)"):format(r.gain, r.newAmount, r.reason, r.tricksSrc))
        st = r.st
        return r
    end
    local function endTurn(amount) st.tricksEnd, st.inTurn = amount, false end
    turn("T1_FIRST", 3, false, "C#1", B.TRICKS_TEMPO_FIRST_TURN,
        Tempo.Clamp(3, B.TRICKS_TEMPO_FIRST_TURN, max))
    endTurn(0)
    turn("T2_AFTER_ZERO", 0, false, "C#2", B.TRICKS_TEMPO_EMPTY, Tempo.Clamp(0, B.TRICKS_TEMPO_EMPTY, max))
    endTurn(1)
    turn("T3_AFTER_ONE", 1, false, "C#3", B.TRICKS_TEMPO_NONEMPTY, Tempo.Clamp(1, B.TRICKS_TEMPO_NONEMPTY, max))
    endTurn(2)
    turn("T4_ATTACKED", 2, true, "C#4", 0, 2)
    endTurn(0)
    turn("T5_AFTER_ATTACK", 0, false, "C#5", B.TRICKS_TEMPO_EMPTY, Tempo.Clamp(0, B.TRICKS_TEMPO_EMPTY, max))
    endTurn(6)
    turn("T6_AT_MAX", 6, false, "C#6", B.TRICKS_TEMPO_NONEMPTY, 6)
    -- duplikat TurnStarted w tej samej rundzie (E11)
    local dup = Tempo.Evaluate(st, {amount = 6, max = max, level = 5, roundKey = "C#6", atkStatus = false})
    ctx:Check("ST.TEMPO2.SEQ.DUP_SAME_ROUND", "drugi TurnStarted bez TurnEnded: pominiety", dup.skip == true, "skip", dup.skip and "skip" or ("+" .. s(dup.gain)))
    -- brak TurnEnded, ale nowa runda: zwrot (Tricki biezace)
    st.tricksEnd = nil
    local r = Tempo.Evaluate(st, {amount = 0, max = max, level = 5, roundKey = "C#7", atkStatus = false})
    ctx:Check("ST.TEMPO2.SEQ.MISSED_END_NEW_ROUND", "brak TurnEnded, nowa runda: Tempo z biezacych 0",
        (not r.skip) and r.gain == B.TRICKS_TEMPO_EMPTY and r.tricksSrc == "now",
        ("+%d (now)"):format(B.TRICKS_TEMPO_EMPTY), r.skip and "skip" or ("+%d (%s)"):format(r.gain, r.tricksSrc))
    st = r.st
    -- Straznik mroku nie kasuje Tempa (autor 2026-12-03): kolejne tury normalnie
    endTurn(0)
    turn("T8_AFTER_ZERO", 0, false, "C#8", B.TRICKS_TEMPO_EMPTY, Tempo.Clamp(0, B.TRICKS_TEMPO_EMPTY, max))
    endTurn(0)
    turn("T9_NEXT", 0, false, "C#9", B.TRICKS_TEMPO_EMPTY, Tempo.Clamp(0, B.TRICKS_TEMPO_EMPTY, max))
    -- DETECT = osiris: decyduje flaga z Lua, status ignorowany
    Tempo.DETECT = "osiris"
    endTurn(1)
    st.atkOsi = true
    turn("T10_OSIRIS_ATTACK", 1, false, "C#10", 0, 1)
    endTurn(1)
    turn("T11_OSIRIS_STATUS_IGNORED", 1, true, "C#11", B.TRICKS_TEMPO_NONEMPTY,
        Tempo.Clamp(1, B.TRICKS_TEMPO_NONEMPTY, max))
    Tempo.DETECT = saved
    ctx:Check("ST.TEMPO2.SEQ.STATE_RESET", "po turze: first/atkOsi wyzerowane", st.first == false and st.atkOsi == false,
        "false/false", ("%s/%s"):format(s(st.first), s(st.atkOsi)))
    done()
end})

-- Zapis/odczyt stanu w ModVars (sztuczny uuid, sprzatany)
T.Add("state", {id = "ST.TEMPO2.PV", name = "Tempo: stan w ModVars AT_State", layer = "SE", run = function(ctx, done)
    local g = "00000000-0000-0000-0000-0000000a7e57"
    Tempo.Save(g, {combat = "X", first = true, tricksEnd = 0, cancel = false, inTurn = true, lastKey = "X#3"})
    local st = Tempo.Load(g)
    ctx:Check("ST.TEMPO2.PV.ROUNDTRIP", "Save -> Load", st.combat == "X" and st.first == true and st.tricksEnd == 0 and st.inTurn == true and st.lastKey == "X#3",
        "X/true/0/true/X#3", ("%s/%s/%s/%s/%s"):format(s(st.combat), s(st.first), s(st.tricksEnd), s(st.inTurn), s(st.lastKey)))
    Tempo.Clear(g)
    local c = Tempo.Load(g)
    ctx:Check("ST.TEMPO2.PV.CLEAR", "Clear usuwa klucze", c.combat == nil and c.first == nil and c.lastKey == nil, "nil", s(c.combat))
    done()
end})

-- Zwykly atak (B17): zwrot raz na runde, tylko w walce, nie ponad maksimum.
T.AddSync("state", {id = "ST.TEMPO2.BASIC_CLAMP", name = "zwykly atak: +1 Trick, nie ponad maksimum", layer = "L1", check = function()
    local a, b = Tempo.Clamp(4, Tempo.BASIC_GAIN, 4), Tempo.Clamp(3, Tempo.BASIC_GAIN, 4)
    local first = Tempo.BasicRefund(true, nil, "C#1")
    local nextRound = Tempo.BasicRefund(true, "C#1", "C#2")
    local noKey = Tempo.BasicRefund(true, nil, nil)
    local wantB = Tempo.Clamp(3, B.TRICKS_BASIC_ATTACK_GAIN, 4)
    local ok = a == 4 and b == wantB and first and nextRound and not noKey
    return ok and "PASS" or "FAIL", ("4,%s,true,true,false"):format(s(wantB)),
        ("%s,%s,%s,%s,%s"):format(s(a), s(b), s(first), s(nextRound), s(noKey))
end})

-- ---------------------------------------------------------------- live (flaky): prawdziwe tury
-- Wynik z M.Last(postac) po TurnStarted. Tricki przed EndTurn ustawia test; zapis konca tury robi listener TurnEnded.
T.Add("live", {id = "L1.TEMPO", name = "Tempo: 1. tura, +3 po 0, +2 po 1+, zwykly atak, Straznik-hak, maksimum", layer = "L1",
    needsAT = true, minLevel = T.Lvl(Tempo.PASSIVE), timeout = 540000,
    run = function(ctx, done)
        if not U.HasPassive(ctx.char, Tempo.PASSIVE) then
            ctx:Skip("L1.TEMPO", "Tempo w walce", "postac nie ma pasywki Tempo (wybor A: Tempo albo Showman)")
            return done()
        end
        local max
        local function lastOr() return Tempo.Last(ctx.char) or {} end
        -- jedna tura: przygotowanie(), EndTurn, nastepna tura, sprawdzenie(rekord)
        local function step(id, name, prep, check)
            return function(nxt)
                prep()
                local t0 = lastOr().t
                ctx:NextTurn(function(ok, why)
                    if not ok then ctx:Skip(id, name, why) return done() end
                    -- przeglad 2026-12-05: wynik Tempo bywa chwile po powrocie NextTurn; bez czekania krok go pomijal,
                    -- a nastepny krok czytal ten spozniony wynik (AFTER_ONE: +3 z tury "po 0")
                    ctx:Poll(4000, function() local t = lastOr().t return t ~= nil and t ~= t0 end, function(fresh)
                        if not fresh then
                            ctx:Skip(id, name, "brak nowego wyniku Tempo po TurnStarted w 4 s (listener nie odpalil?)")
                            return nxt()
                        end
                        check(lastOr())
                        nxt()
                    end)
                end)
            end
        end
        T.Seq(ctx, {
            function(nxt)
                ctx:EnsureCombat(function(ok, why)
                    if not ok then ctx:Skip("L1.TEMPO", "Tempo w walce", why) return done() end
                    local _, m = U.GetResource(ctx.char)
                    max = m
                    if max == nil or max < 4 then ctx:Skip("L1.TEMPO", "Tempo w walce", "pula < 4 (" .. s(max) .. ")") return done() end
                    local l = lastOr()
                    if l.first then
                        ctx:Check("L1.TEMPO.FIRST", "1. tura walki: zwrot z balans.json",
                            l.gain == B.TRICKS_TEMPO_FIRST_TURN, "+" .. s(B.TRICKS_TEMPO_FIRST_TURN),
                            ("+%s (%s)"):format(s(l.gain), s(l.reason)))
                    else
                        ctx:Skip("L1.TEMPO.FIRST", "1. tura walki", "walka trwala przed testem albo brak wyniku 1. tury")
                    end
                    nxt()
                end)
            end,
            step("L1.TEMPO.AFTER_ZERO", "po turze z 0: zwrot z balans.json", function()
                U.Osi("RemoveStatus", ctx.char, Tempo.MARK)
                U.SetResource(ctx.char, 0)
            end, function(l)
                local want = Tempo.Clamp(0, B.TRICKS_TEMPO_EMPTY, max)
                ctx:Check("L1.TEMPO.AFTER_ZERO", "po turze z 0: zwrot z balans.json",
                    l.gain == B.TRICKS_TEMPO_EMPTY and l.after == want and l.tricksSrc == "end",
                    ("+%s, 0 -> %s, koniec z TurnEnded"):format(s(B.TRICKS_TEMPO_EMPTY), s(want)),
                    ("+%s, %s -> %s, %s, %s"):format(s(l.gain), s(l.before), s(l.after), s(l.reason), s(l.tricksSrc)))
            end),
            step("L1.TEMPO.AFTER_ONE", "po turze z 1: zwrot z balans.json", function()
                U.SetResource(ctx.char, 1)
            end, function(l)
                local want = Tempo.Clamp(1, B.TRICKS_TEMPO_NONEMPTY, max)
                ctx:Check("L1.TEMPO.AFTER_ONE", "po turze z 1: zwrot z balans.json",
                    l.gain == B.TRICKS_TEMPO_NONEMPTY and l.after == want,
                    ("+%s, po zwrocie %s"):format(s(B.TRICKS_TEMPO_NONEMPTY), s(want)),
                    ("+%s, %s -> %s (%s)"):format(s(l.gain), s(l.before), s(l.after), s(l.reason)))
            end),
            -- Tempo.Last(char) (zapis w Tempo.lua, ok. l.256) ma pole atkStatus, nie attacked (attacked jest tylko w wyniku Evaluate);
            -- test czytal attacked=nil (raporty 2026-12-11 R2.2) = blad testu, liczby Tempa byly dobre.
            -- znacznik nakladany recznie (symulacja haka AT_WeaponTrick); prawdziwy strzal: scenariusz autora w grze
            step("L1.TEMPO.ATTACK", "zwykly atak (znacznik): 0", function()
                U.SetResource(ctx.char, 0)
                U.Osi("ApplyStatus", ctx.char, Tempo.MARK, -1.0, 1, ctx.char)
            end, function(l)
                local mark = U.HasStatus(ctx.char, Tempo.MARK)
                ctx:Check("L1.TEMPO.ATTACK", "znacznik blokuje zwrot i zostaje zdjety", l.gain == 0 and l.reason == "attack"
                    and l.atkStatus == true and not mark,
                    "+0 (attack), atkStatus=true, znacznik brak",
                    ("+%s (%s), atkStatus=%s, znacznik %s"):format(s(l.gain), s(l.reason), s(l.atkStatus), s(mark)))
            end),
            step("L1.TEMPO.AFTER_ATTACK", "po ataku Tempo wraca w kolejnej turze", function()
                U.SetResource(ctx.char, 0)
            end, function(l)
                local want = Tempo.Clamp(0, B.TRICKS_TEMPO_EMPTY, max)
                ctx:Check("L1.TEMPO.AFTER_ATTACK", "po zablokowanej turze Tempo wraca do normalnego odzysku",
                    l.gain == B.TRICKS_TEMPO_EMPTY and l.reason == "zero" and l.after == want and l.atkStatus == false,
                    ("+%s, 0 -> %s, zero, atkStatus=false"):format(s(B.TRICKS_TEMPO_EMPTY), s(want)),
                    ("+%s, %s -> %s, %s, atkStatus=%s"):format(s(l.gain), s(l.before), s(l.after), s(l.reason), s(l.atkStatus)))
            end),
            step("L1.TEMPO.MAX", "pelna pula: bez przekroczenia", function()
                U.SetResource(ctx.char, max)
            end, function(l)
                local now = ctx:Tricks()
                ctx:Check("L1.TEMPO.MAX", "pelna pula: Tricki = max", l.after == max and now ~= nil and now <= max, max,
                    ("po %s, teraz %s (+%s)"):format(s(l.after), s(now), s(l.gain)))
            end),
            function(nxt)
                local st = Tempo.Stats()
                ctx:Check("L1.TEMPO.NO_DUP", "brak duplikatow TurnStarted (E11)", st.dup == 0, 0, st.dup, "liczniki: " .. Ext.Json.Stringify(st))
                nxt()
            end,
        }, done)
    end})


-- Z2 (plan naprawczy 2026-12-05): widoczne Tempo - status "Tempo +N" wg faktycznie zwroconych Trickow
T.AddSync("static", {id = "S.TEMPO.TXT", name = "Tempo +N: status wg zwrotu (0-3, przyciete), wpisy w danych", layer = "L2", check = function()
    local got = table.concat({Tempo.TextFor(0), Tempo.TextFor(2), Tempo.TextFor(3), Tempo.TextFor(5), Tempo.TextFor(-1)}, ",")
    local want = "AT_TEMPO_TXT_0,AT_TEMPO_TXT_2,AT_TEMPO_TXT_3,AT_TEMPO_TXT_3,AT_TEMPO_TXT_0"
    local missing = {}
    for n = 0, 3 do if Ext.Stats.Get(Tempo.TEXTS[n]) == nil then missing[#missing + 1] = n end end
    return (got == want and #missing == 0) and "PASS" or "FAIL", want .. ", wpisy 0-3", got .. ", brak " .. table.concat(missing, "/")
end})

return true
