-- Dodatkowe testy bez gry (tier state i static): przypadki brzegowe funkcji czystych mechanik (nil, 0, max, przepelnienie, kolejnosc
-- warstw) i spojnosc danych z rejestrem. Zgodne z decyzjami (decyzje_i_zmiany.md, docs/AUDYT_DO_ZROBIENIA.md pkt 2: A1-A15).
-- Nie dubluje Mechanics.lua / *Cases.lua: tam sa scenariusze glowne, tu granice i niezmienniki (wlasnosci).
local C = Ext.Require("Core/Constants.lua")
local R = Ext.Require("Core/Registry.lua")
local PD = Ext.Require("Core/ProgressionData.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local U = Ext.Require("Core/Util.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local Split = Ext.Require("Mechanics/Splitting.lua")
local Shield = Ext.Require("Mechanics/Shield.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local Showman = Ext.Require("Mechanics/Showman.lua")
local Sentinel = Ext.Require("Mechanics/Sentinel.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local Audience = Ext.Require("Mechanics/Audience.lua")
local LastTrick = Ext.Require("Mechanics/LastTrick.lua")
local LongShow = Ext.Require("Mechanics/LongShow.lua")
local Piercing = Ext.Require("Mechanics/Piercing.lua")
local Vanish = Ext.Require("Mechanics/Vanish.lua")
local Step = Ext.Require("Mechanics/UmbralStep.lua")
local Events = Ext.Require("Core/Events.lua")
local Volley = Ext.Require("Mechanics/Volley.lua")

local s = K.s
local B = R.balance

-- rowne (tostring) + komunikat
local function eq(ctx, id, name, got, want)
    return ctx:Check(id, name, s(got) == s(want), s(want), s(got))
end

local function sortedKeys(set)
    local o = {}
    for k in pairs(set) do o[#o + 1] = k end
    table.sort(o)
    return o
end

-- spell rejestru + jego warianty (nazwy)
local function allSpellNames()
    local out = {}
    for name, sp in pairs(R.spells) do
        out[#out + 1] = name
        for _, v in ipairs(sp.warianty or {}) do out[#out + 1] = v end
    end
    table.sort(out)
    return out
end

-- ================================================================ Publicznosc (A5), Dlugi pokaz, Ostatni trik
T.Add("state", {id = "ST.EXTRA.AUDIENCE", name = "Publicznosc: kolejnosc powodow, nil, klucz rundy (brzegi)", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.AUDIENCE."
    -- nieznany wrog (nil) = przyjmij; brak klucza rundy (poza walka) = bez limitu
    eq(ctx, I .. "ENEMY_NIL", "enemy nil: zwrot (nieznane = przyjmij)", Audience.Decide(true, true, nil, nil, "c#1"), true)
    eq(ctx, I .. "KEY_NIL", "key nil: bez limitu rundy", Audience.Decide(true, true, true, "c#1", nil), true)
    eq(ctx, I .. "BOTH_NIL", "lastKey i key nil", Audience.Decide(true, true, true, nil, nil), true)
    -- zapas 2 (2026-12-05): debuff nalozony i niezdjety = byl na ofierze w chwili smierci
    eq(ctx, I .. "HELD.NO_SEEN", "bez nalozenia: nie", Audience.HeldAtDeath(nil, nil), false)
    eq(ctx, I .. "HELD.NO_REMOVE", "nalozony, bez zdjecia: tak", Audience.HeldAtDeath(100, nil), true)
    eq(ctx, I .. "HELD.REMOVED_AFTER", "zdjety po nalozeniu: nie", Audience.HeldAtDeath(100, 1000), false)
    eq(ctx, I .. "HELD.REFRESH", "zdjecie 8 ms po nalozeniu (odswiezenie): nadal tak", Audience.HeldAtDeath(100, 108), true)
    eq(ctx, I .. "HELD.REAPPLIED", "zdjety, potem nalozony znowu: tak", Audience.HeldAtDeath(300, 200), true)
    -- ostra regula pasywki i debuffa (tylko prawdziwe true)
    eq(ctx, I .. "PASSIVE_NIL", "passive nil: brak zwrotu", Audience.Decide(nil, true, true, nil, "c#1"), false)
    eq(ctx, I .. "PASSIVE_STR", "passive \"true\" (napis): brak zwrotu", Audience.Decide("true", true, true, nil, "c#1"), false)
    eq(ctx, I .. "MINE_NIL", "mine nil: brak zwrotu", Audience.Decide(true, nil, true, nil, "c#1"), false)
    eq(ctx, I .. "MINE_NUM", "mine 1 (liczba): brak zwrotu", Audience.Decide(true, 1, true, nil, "c#1"), false)
    -- kolejnosc powodow: pasywka > wrog > moj debuff > ta sama runda
    local _, r1 = Audience.Decide(false, false, false, "c#1", "c#1")
    local _, r2 = Audience.Decide(true, false, false, "c#1", "c#1")
    local _, r3 = Audience.Decide(true, false, true, "c#1", "c#1")
    local _, r4 = Audience.Decide(true, true, true, "c#1", "c#1")
    local _, r5 = Audience.Decide(true, true, true, nil, "c#1")
    eq(ctx, I .. "WHY.1", "powod 1: brak pasywki", r1, "brak pasywki")
    eq(ctx, I .. "WHY.2", "powod 2: nie wrog", r2, "nie wrog")
    eq(ctx, I .. "WHY.3", "powod 3: ofiara bez mojego debuffa", r3, "ofiara bez mojego debuffa")
    eq(ctx, I .. "WHY.4", "powod 4: juz w tej rundzie", r4, "juz w tej rundzie")
    eq(ctx, I .. "WHY.5", "powod 5: ok", r5, "ok")
    -- nowa runda i nowa walka odblokowuja zwrot
    eq(ctx, I .. "NEXT_ROUND", "kolejna runda tej samej walki", Audience.Decide(true, true, true, "c#1", "c#2"), true)
    eq(ctx, I .. "NEXT_COMBAT", "ta sama liczba rundy w innej walce", Audience.Decide(true, true, true, "c#1", "d#1"), true)
    -- RoundKey
    eq(ctx, I .. "RK.NIL", "RoundKey(nil)", Audience.RoundKey(nil), nil)
    eq(ctx, I .. "RK.NOCOMBAT", "RoundKey bez walki", Audience.RoundKey({round = 3}), nil)
    eq(ctx, I .. "RK.NOROUND", "RoundKey z nieznana runda", Audience.RoundKey({combat = "c"}), "c#?")
    eq(ctx, I .. "RK.ZERO", "RoundKey runda 0", Audience.RoundKey({combat = "c", round = 0}), "c#0")
    eq(ctx, I .. "RK.NUM", "RoundKey z numerycznym GUID walki", Audience.RoundKey({combat = 5, round = 3}), "5#3")
    ctx:Check(I .. "RK.DIFF", "rozne rundy = rozne klucze",
        Audience.RoundKey({combat = "c", round = 1}) ~= Audience.RoundKey({combat = "c", round = 2}), "rozne", "rowne")
    -- dane: "moj debuff" Publicznosci = rejestr (12), okno zapasowe dodatnie, wybor B
    eq(ctx, I .. "MINE.COUNT", "zbior MINE = rejestr moj_debuff", #sortedKeys(Audience.MINE), #R.myDebuffs)
    ctx:Check(I .. "MINE.PRONE", "przewrocenie jest moim debuffem", Audience.MINE["AT_PRONE"] == true, "tak", s(Audience.MINE["AT_PRONE"]))
    ctx:Check(I .. "GRACE", "okno zapasowe zdjecia debuffa > 0 i <= 5 s", Audience.GRACE_MS > 0 and Audience.GRACE_MS <= 5000, "0 < ms <= 5000", s(Audience.GRACE_MS))
    eq(ctx, I .. "CHOICE", "Publicznosc to wybor B", (R.passives[Audience.PASSIVE] or {}).wybor, "B")
    done()
end})

T.Add("state", {id = "ST.EXTRA.LONGSHOW", name = "Bis: tury kubka (brzegi), jedno nalozenie wiecej w kubku", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.LONGSHOW."
    for _, c in ipairs({{true, 2}, {false, 1}, {"tak", 1}, {1, 1}}) do
        eq(ctx, I .. "PLAN." .. s(c[1]), "Plan(" .. s(c[1]) .. ")", LongShow.Plan(c[1]), c[2])
    end
    eq(ctx, I .. "PLAN.NIL", "Plan(nil) = bez Bis", LongShow.Plan(nil), 1)
    eq(ctx, I .. "ADD.NIL", "Add(nil) = bez Bis", LongShow.Add(nil), 1)
    eq(ctx, I .. "DR.ADD", "DebuffRoll.ADD = LongShow.ADD", DR.ADD, LongShow.ADD)
    eq(ctx, I .. "PASSIVE", "pasywka Bis", LongShow.PASSIVE, "AT_LongShow")
    eq(ctx, I .. "CHOICE", "Bis to wybor B", (R.passives[LongShow.PASSIVE] or {}).wybor, "B")
    -- jedno nalozenie z Bis = dwa bez Bis (dopoki nie ma skoku poziomu): I(1) +2 = I(3) = I(1) +1 +1
    local bad = {}
    for lv = 1, 5 do for t = 0, 3 do
        local one = DR.Cup(lv, t, LongShow.Plan(true), 5)
        local two = DR.Cup(lv, t, 1, 5)
        two = DR.Cup(two.level, two.turns, 1, 5)
        if one.kind ~= "up" and two.kind ~= "up" and (one.level ~= two.level or one.turns ~= two.turns) then bad[#bad + 1] = lv .. "/" .. t end
    end end
    ctx:Check(I .. "TWICE", "Bis +2 = dwa nalozenia bez skoku poziomu", #bad == 0, "brak", table.concat(bad, ","))
    done()
end})

T.Add("state", {id = "ST.EXTRA.LASTTRICK", name = "Ostatni trik / 1. skill / Ukon: kto zjada skill (D11), brzegi", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.LASTTRICK."
    -- Grant: tylko prawdziwe true i Tricki <= 0 liczba
    local g = {
        {"ZERO", true, 0, true}, {"ZERO_F", true, 0.0, true}, {"ZERO_STR", true, "0", true}, {"NEG", true, -1, true},
        {"ONE", true, 1, false}, {"HALF", true, 0.5, false}, {"NIL", true, nil, false}, {"TEXT", true, "x", false},
        {"NOPASS", false, 0, false}, {"PASS_NIL", nil, 0, false}, {"PASS_STR", "true", 0, false}, {"PASS_NUM", 1, 0, false},
    }
    for _, c in ipairs(g) do eq(ctx, I .. "GRANT." .. c[1], "Grant(" .. s(c[2]) .. ", " .. s(c[3]) .. ")", LastTrick.Grant(c[2], c[3]), c[4]) end
    -- decyzja autora 2026-12-05: liczy sie koniec poprzedniej tury (Trick z tury wroga nie odbiera ulatwienia); bez zapisu: start
    eq(ctx, I .. "TRICKS_FOR.END", "koniec 0, start 1 (atak okazyjny w turze wroga) -> 0", LastTrick.TricksFor({tricksEnd = 0, before = 1}), 0)
    eq(ctx, I .. "TRICKS_FOR.END_SOME", "koniec 2, start 2 -> 2", LastTrick.TricksFor({tricksEnd = 2, before = 2}), 2)
    eq(ctx, I .. "TRICKS_FOR.NO_END", "bez zapisu konca -> start", LastTrick.TricksFor({before = 0}), 0)
    eq(ctx, I .. "GRANT.OFFTURN", "Grant po turze wroga z +1", LastTrick.Grant(true, LastTrick.TricksFor({tricksEnd = 0, before = 1})), true)
    -- Tempo: atak blokuje odzysk tylko we wlasnej turze
    eq(ctx, I .. "TEMPO_COUNTS.IN_TURN", "atak we wlasnej turze blokuje", Tempo.CountsAttack(true), true)
    eq(ctx, I .. "TEMPO_COUNTS.OFF_TURN", "atak poza tura (okazyjny) nie blokuje", Tempo.CountsAttack(false), false)
    eq(ctx, I .. "TEMPO_COUNTS.NIL", "stan nieznany: nie blokuje", Tempo.CountsAttack(nil), false)
    -- Consumes: tylko kind=skill z grupa
    local cc = {
        {"NIL", nil, false}, {"EMPTY", {}, false}, {"NOGROUP", {kind = "skill"}, false},
        {"NEUTRAL", {kind = "neutral", group = "X"}, false}, {"INTERNAL", {kind = "internal", group = "X"}, false},
        {"OTHER", {kind = "other", group = "X"}, false}, {"SKILL", {kind = "skill", group = "X"}, true},
    }
    for _, c in ipairs(cc) do
        eq(ctx, I .. "CONSUMES." .. c[1], "Consumes(" .. c[1] .. ")", LastTrick.Consumes(c[2]), c[3])
    end
    -- D11: neutralne (Krok, Szybka reka, Ukon, Wielki final) i wewnetrzne nie zjadaja; skille z grupa tak
    for _, n in ipairs({"AT_UmbralStep", "AT_Sleight", "AT_Sleight_II", "AT_Sleight_III", "AT_TakeABow", "AT_GrandFinale",
        "AT_Split_Hop", "AT_Split_Hop5", "AT_Detonator_Strike", "AT_Sentinel_Shot", "AT_Vanish_Step"}) do
        eq(ctx, I .. "NEUTRAL." .. n, n .. " nie zjada ulatwienia ani 1. skilla", LastTrick.Consumes(TC.Classify(n)), false)
    end
    for _, n in ipairs({"AT_Lacerating", "AT_Lacerating_Bleed", "AT_Lacerating_Burn", "AT_Volley", "AT_Volley_Rot", "AT_Aimed", "AT_Aimed_III",
        "AT_Split", "AT_Piercing_I", "AT_Detonator"}) do
        eq(ctx, I .. "SKILL." .. n, n .. " zjada ulatwienie i 1. skill", LastTrick.Consumes(TC.Classify(n)), true)
    end
    -- przekroj calego rejestru: LastTrick = (skill z grupa Showmana), bez wyjatkow
    local diff = {}
    for _, n in ipairs(allSpellNames()) do
        local cls = TC.Classify(n)
        local a = LastTrick.Consumes(cls)
        local sp = R.spells[n] or T.Spell(n)
        local want = sp ~= nil and sp.grupa_showmana ~= nil and not sp.neutralny_show and not sp.wewnetrzny
        if a ~= want then diff[#diff + 1] = n end
    end
    ctx:Check(I .. "REGISTRY", "kazdy spell rejestru: zjada <=> skill z grupa Showmana (nie neutralny/wewnetrzny)", #diff == 0, "brak", table.concat(diff, ","))
    -- nieznany spell (np. zwykly atak) nie zjada
    eq(ctx, I .. "BASIC", "zwykly atak nie zjada ulatwienia", LastTrick.Consumes(TC.Classify("Projectile_MainHandAttack")), false)
    eq(ctx, I .. "UNKNOWN", "spell spoza rejestru", LastTrick.Consumes(TC.Classify("Target_Zzz")), false)
    eq(ctx, I .. "NILSPELL", "Classify(nil) nie rzuca bledu", TC.Classify(nil).kind, "other")
    done()
end})

-- ================================================================ Ukon (A4): spojnosc listy TRICKS z flagami i Bow.Consumes
T.Add("state", {id = "ST.EXTRA.BOW", name = "Ukon (A4): zjada skill z lista TRICKS, Detonator i neutralne nie", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.BOW."
    eq(ctx, I .. "NIL", "Consumes(nil)", Bow.Consumes(nil), false)
    eq(ctx, I .. "NOGROUP", "kind skill bez grupy", Bow.Consumes({kind = "skill", root = "AT_Lacerating"}), false)
    eq(ctx, I .. "NEUTRAL", "neutralny", Bow.Consumes({kind = "neutral", group = "X", root = "AT_Lacerating"}), false)
    eq(ctx, I .. "NOROOT", "skill z grupa bez rootu na liscie", Bow.Consumes({kind = "skill", group = "X", root = "AT_" .. "Nope"}), false)
    eq(ctx, I .. "DETO", "A4: Detonator nie zuzywa Ukonu", Bow.Consumes(TC.Classify("AT_Detonator")), false)
    for _, n in ipairs({"AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"}) do   -- decyzja autora 2026-12-11: Gwozdz programu poza Uklonem
        eq(ctx, I .. "AIMED." .. n, "Gwozdz programu (" .. n .. ") nie zuzywa Uklonu", Bow.Consumes(TC.Classify(n)), false)
    end
    eq(ctx, I .. "VARIANT", "wariant Rozdzierajacej zuzywa", Bow.Consumes(TC.Classify("AT_Lacerating_Burn")), true)
    eq(ctx, I .. "SPLITHOP", "skok Rozszczepionego (wewnetrzny) nie zuzywa", Bow.Consumes(TC.Classify("AT_Split_Hop3")), false)
    -- kazdy spell rejestru: zuzywa <=> skill z kosztem 1-3 Trickow, bez bez_uklonu
    local diff = {}
    for _, n in ipairs(allSpellNames()) do
        local sp = R.spells[n] or T.Spell(n)
        local cls = TC.Classify(n)
        local tr = tonumber(sp.koszt_trikow) or 0
        local want = cls.kind == "skill" and cls.group ~= nil and tr >= 1 and tr <= 3 and not sp.bez_uklonu
        if Bow.Consumes(cls) ~= (want == true) then diff[#diff + 1] = n end
    end
    ctx:Check(I .. "REGISTRY", "zuzycie Ukonu = flagi rejestru (koszt 1-3, bez bez_uklonu)", #diff == 0, "brak", table.concat(diff, ","))
    -- Ukon nie obejmuje spelli bez kosztu w Trikach (zaden skill z kosztem 0 nie moze byc na liscie TRICKS)
    local zero = {}
    for _, n in ipairs((R.lists or {}).TRICKS or {}) do
        local sp = R.spells[n] or T.Spell(n)
        if (tonumber(sp.koszt_trikow) or 0) == 0 then zero[#zero + 1] = n end
    end
    ctx:Check(I .. "TRICKS0", "lista TRICKS bez skilli za 0 Trickow", #zero == 0, "brak", table.concat(zero, ","))
    local inList = K.has(R.lists.TRICKS, "AT_Detonator")
    ctx:Check(I .. "TRICKS_DETO", "Detonator poza lista TRICKS (A4)", not inList, "poza", inList and "jest" or "poza")
    done()
end})

-- ================================================================ Showman: Want / Overhead / Plan
T.Add("state", {id = "ST.EXTRA.SHOWMAN", name = "Showman: Want/Overhead/Plan (brzegi, zbieznosc planu)", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.SHOWMAN."
    local none = Showman.Want(nil, true, true)
    ctx:Check(I .. "WANT.NIL", "Want(nil): nic", not none.armed and none.level == nil and not none.grand, "pusty", s(none.level))
    local out = Showman.Want({inTurn = false, show = 4, armed = true, grand = true}, true, true)
    ctx:Check(I .. "WANT.OUTTURN", "poza tura: nic (reset po koncu tury)", not out.armed and out.level == nil and not out.grand, "pusty", s(out.level))
    local lv = {{0, nil}, {1, "AT_SHOW_1"}, {2, "AT_SHOW_2"}, {3, "AT_SHOW_3"}, {4, "AT_SHOW_4"}, {5, "AT_SHOW_4"}, {99, "AT_SHOW_4"},
        {-1, nil}, {"3", "AT_SHOW_3"}, {"x", nil}}
    for _, c in ipairs(lv) do
        eq(ctx, I .. "LEVEL." .. s(c[1]), "show = " .. s(c[1]), Showman.Want({inTurn = true, show = c[1]}, true, false).level, c[2])
    end
    eq(ctx, I .. "LEVEL.NILSHOW", "show nil", Showman.Want({inTurn = true}, true, false).level, nil)
    -- bez pasywki Showman nic (takze Wielki pokaz: wymaga Showmana)
    local np = Showman.Want({inTurn = true, show = 5, armed = true, grand = true}, false, true)
    ctx:Check(I .. "WANT.NOPASSIVE", "bez Showmana: brak premii, wskaznika i Wielkiego pokazu", not np.armed and np.level == nil and not np.grand, "pusty", s(np.level))
    local np2 = Showman.Want({inTurn = true, show = 5, armed = true, grand = true}, nil, true)
    ctx:Check(I .. "WANT.PASSIVE_NIL", "passive nil = brak", not np2.armed and np2.level == nil, "pusty", s(np2.level))
    -- armed i grand wymagaja prawdziwego true w stanie; grand dodatkowo pasywki Wielki pokaz
    eq(ctx, I .. "ARMED.STR", "st.armed napis != true", Showman.Want({inTurn = true, show = 2, armed = "yes"}, true, false).armed, false)
    eq(ctx, I .. "ARMED.TRUE", "st.armed true", Showman.Want({inTurn = true, show = 2, armed = true}, true, false).armed, true)
    eq(ctx, I .. "GRAND.NOPASS", "grand w stanie bez pasywki Wielki pokaz", Showman.Want({inTurn = true, show = 5, grand = true}, true, false).grand, false)
    eq(ctx, I .. "GRAND.STR", "pasywka Wielki pokaz jako napis", Showman.Want({inTurn = true, show = 5, grand = true}, true, "true").grand, false)
    eq(ctx, I .. "GRAND.NOSTATE", "pasywka bez grand w stanie", Showman.Want({inTurn = true, show = 5, grand = false}, true, true).grand, false)
    eq(ctx, I .. "GRAND.OK", "pasywka + grand w stanie", Showman.Want({inTurn = true, show = 5, grand = true}, true, true).grand, true)
    -- Overhead: napis tylko przy wzroscie wskaznika do 2/3/4
    local H = function(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
    local ov = {
        {"UP2", H(), "AT_SHOW_2", "AT_SHOW_TXT_2"}, {"UP3", H("AT_SHOW_2"), "AT_SHOW_3", "AT_SHOW_TXT_3"}, {"UP4", H("AT_SHOW_3"), "AT_SHOW_4", "AT_SHOW_TXT_4"},
        {"SKIP", H("AT_SHOW_1"), "AT_SHOW_3", "AT_SHOW_TXT_3"}, {"FIRST", H(), "AT_SHOW_1", nil}, {"SAME", H("AT_SHOW_3"), "AT_SHOW_3", nil},
        {"DOWN", H("AT_SHOW_4"), "AT_SHOW_2", nil}, {"CAP5", H("AT_SHOW_4"), "AT_SHOW_4", nil},
    }
    for _, c in ipairs(ov) do
        eq(ctx, I .. "TXT." .. c[1], "Overhead " .. c[1], Showman.Overhead(c[2], {level = c[3]}), c[4])
    end
    eq(ctx, I .. "TXT.NOWANT", "Overhead(want nil)", Showman.Overhead({}, nil), nil)
    eq(ctx, I .. "TXT.NOLEVEL", "Overhead(bez level)", Showman.Overhead({}, {armed = true}), nil)
    -- Plan: dopasowanie do Want jest idempotentne (drugi przebieg = pusty plan), dla kazdego stanu licznika
    local bad = {}
    local function apply(have, ops)
        local h = {}
        for k, v in pairs(have) do h[k] = v end
        for _, op in ipairs(ops) do h[op[2]] = op[1] == "apply" or nil end
        return h
    end
    for show = 0, 6 do
        for _, armed in ipairs({false, true}) do
            for _, grand in ipairs({false, true}) do
                for _, inTurn in ipairs({false, true}) do
                    local want = Showman.Want({inTurn = inTurn, show = show, armed = armed, grand = grand}, true, true)
                    -- start: wszystkie mozliwe statusy naraz (najgorszy balagan) i stan pusty
                    local mess = {AT_SHOW_ARMED = true, AT_SHOW_GRAND = true}
                    for _, n in ipairs(Showman.LEVELS) do mess[n] = true end
                    for _, start in ipairs({{}, mess}) do
                        local h1 = apply(start, Showman.Plan(start, want))
                        local again = Showman.Plan(h1, want)
                        local cnt = 0
                        for k in pairs(h1) do if k:find("^AT_SHOW_[1-4]$") then cnt = cnt + 1 end end
                        if #again ~= 0 or cnt > 1 then bad[#bad + 1] = ("%d/%s/%s/%s"):format(show, s(armed), s(grand), s(inTurn)) end
                    end
                end
            end
        end
    end
    ctx:Check(I .. "PLAN.IDEMPOTENT", "Plan: po zastosowaniu drugi plan pusty, najwyzej jeden wskaznik", #bad == 0, "brak", table.concat(bad, " "))
    eq(ctx, I .. "PLAN.EMPTY", "Plan(stan zgodny) = pusty",
        #Showman.Plan({AT_SHOW_2 = true, AT_SHOW_ARMED = true}, {level = "AT_SHOW_2", armed = true, grand = false}), 0)
    local ops = Showman.Plan({AT_SHOW_1 = true}, {level = "AT_SHOW_2", armed = true, grand = false})
    eq(ctx, I .. "PLAN.SWAP", "wskaznik 1 -> 2: zdejmij 1, naloz 2, naloz premie",
        ops[1][1] .. ops[1][2] .. "," .. ops[2][1] .. ops[2][2] .. "," .. ops[3][1] .. ops[3][2],
        "removeAT_SHOW_1,applyAT_SHOW_2,applyAT_SHOW_ARMED")
    -- stale: 4 poziomy wskaznika, tekst tylko dla 2..4
    eq(ctx, I .. "LEVELS", "cztery poziomy wskaznika", #Showman.LEVELS, 4)
    ctx:Check(I .. "TEXTS", "napisy tylko dla Show 2/3/4", Showman.TEXTS[1] == nil and Showman.TEXTS[2] ~= nil and Showman.TEXTS[3] ~= nil and Showman.TEXTS[4] ~= nil,
        "nil,t,t,t", s(Showman.TEXTS[1]) .. "," .. s(Showman.TEXTS[2]))
    eq(ctx, I .. "FINALE", "prog finalu licznika = balans SHOW_FINALE_AT = liczba poziomow wskaznika", TC.SHOW_FINALE .. "/" .. B.SHOW_FINALE_AT,
        B.SHOW_FINALE_AT .. "/" .. #Showman.LEVELS)
    done()
end})

-- ================================================================ Przebijajacy strzal, Znikajacy lucznik, Krok w mroku
T.Add("state", {id = "ST.EXTRA.PIERCING", name = "Przebijajacy: losowanie rodziny (granice r, rownomiernosc), kubek po k20", layer = "P4", run = function(ctx, done)
    local I = "ST.EXTRA.PIERCING."
    local fams = Piercing.FAMS
    local n = #fams
    local nDot = 0
    for _, f in ipairs(R.debuffFamilies) do if f.dot then nDot = nDot + 1 end end
    eq(ctx, I .. "N", "rodzin do losowania = rodziny DoT z rejestru (9A: bez Zguby i Okaleczenia)", n, nDot)
    eq(ctx, I .. "N4", "5 rodzin (Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie)", n, 5)
    local function pick(r) return Piercing.Pick(r) end
    eq(ctx, I .. "R0", "r = 0: pierwsza rodzina", pick(0), fams[1].id)
    eq(ctx, I .. "R_LAST", "r = 0.999999: ostatnia rodzina", pick(0.999999), fams[n].id)
    eq(ctx, I .. "R1", "r = 1 (poza zakresem): nie wychodzi poza liste", pick(1), fams[n].id)
    eq(ctx, I .. "R_NIL", "r nil = jak 0", pick(nil), fams[1].id)
    eq(ctx, I .. "R_STR", "r jako napis \"0\"", pick("0"), fams[1].id)
    eq(ctx, I .. "R_MID", "r = 0.5: srodkowa rodzina", pick(0.5), fams[math.floor(0.5 * n) + 1].id)
    -- rownomiernosc: 400 rownych probek = po 100 na rodzine
    local cnt = {}
    for i = 0, 399 do
        local id = pick((i + 0.5) / 400)
        cnt[id] = (cnt[id] or 0) + 1
    end
    local uneven = {}
    local share = 400 / n   -- 5 rodzin = po 80
    for _, f in ipairs(fams) do if cnt[f.id] ~= share then uneven[#uneven + 1] = f.id .. "=" .. s(cnt[f.id]) end end
    ctx:Check(I .. "UNIFORM", "400 probek: po 400/n na rodzine", #uneven == 0, "80 kazda", table.concat(uneven, ","))
    -- audyt B2: k20 od Piercing.DC (K20_PIERCING_DC) bez ulatwienia; sukces: czysty -> I/A, I na progu -> II/RESET, zawsze status rodziny z listy moich
    local bad = {}
    local PDC = B.K20_PIERCING_DC
    local PA, PUP, PRS = B.CUP_ADD_TURNS, B.CUP_LEVEL_UP_TURNS, B.CUP_RESET_TURNS
    local function hi() return PDC end
    local function lo() return PDC - 1 end
    for _, f in ipairs(fams) do
        local d1 = DR.Decide(DR.FAMS, {f.id}, {}, {dc = Piercing.DC, advantage = false, add = PA, rng = hi})
        local d2 = DR.Decide(DR.FAMS, {f.id}, {[f.id] = {level = 1, turns = PUP - PA}}, {dc = Piercing.DC, advantage = false, add = PA, rng = hi})
        local d0 = DR.Decide(DR.FAMS, {f.id}, {}, {dc = Piercing.DC, advantage = false, add = PA, rng = lo})
        if not d1.rolled or d1.apply[1] ~= f.poziomy[1] or d1.items[1].turns ~= PA then bad[#bad + 1] = f.id .. "/czysty" end
        if #d0.apply ~= 0 then bad[#bad + 1] = f.id .. "/k20=DC-1" end
        if d2.apply[1] ~= f.poziomy[2] or d2.items[1].turns ~= PRS then bad[#bad + 1] = f.id .. "/skok" end
        if not K.has(R.myDebuffs, d1.apply[1]) then bad[#bad + 1] = f.id .. "/nie-moj" end
    end
    ctx:Check(I .. "CUP", "k20 = DC: czysty -> I/A, I na progu -> II/RESET; k20 DC-1: nic", #bad == 0, "brak", table.concat(bad, ","))
    done()
end})

T.Add("state", {id = "ST.EXTRA.VANISH", name = "Znikajacy lucznik: punkt teleportu (geometria, brzegi, kolejnosc prob)", layer = "P3", run = function(ctx, done)
    local I = "ST.EXTRA.VANISH."
    local function r2(x) return ("%g"):format(math.floor(x * 100 + 0.5) / 100) end
    local function dest(...) local x, y, z = Vanish.Dest(...) return {r2(x), r2(y), r2(z)} end
    local function str(t) return t[1] .. "," .. t[2] .. "," .. t[3] end
    eq(ctx, I .. "AXIS", "atakujacy 3 m na -X: cel 3 m dalej", str(dest(10, 2, 5, 7, 2, 5, 3)), "13,2,5")
    eq(ctx, I .. "SAME", "atakujacy w tym samym miejscu: +X", str(dest(10, 2, 5, 10, 2, 5, 3)), "13,2,5")
    eq(ctx, I .. "TINY", "atakujacy < 1 cm: +X", str(dest(10, 2, 5, 10.005, 2, 5, 3)), "13,2,5")
    eq(ctx, I .. "DIAG", "przekatna 3-4-5", str(dest(3, 1, 4, 0, 0, 0, 3)), "4.8,1,6.4")
    eq(ctx, I .. "Z", "atakujacy na -Z", str(dest(0, 0, 10, 0, 0, 6, 3)), "0,0,13")
    eq(ctx, I .. "DIST0", "dist 0 = pozycja postaci", str(dest(4, 1, 2, 1, 1, 1, 0)), "4,1,2")
    eq(ctx, I .. "NEG", "dist ujemny = w strone atakujacego", str(dest(10, 0, 0, 7, 0, 0, -3)), "7,0,0")
    eq(ctx, I .. "ANGLE0", "angle 0 = bez obrotu", str(dest(10, 0, 0, 7, 0, 0, 3, 0)), "13,0,0")
    eq(ctx, I .. "ANGLE_NIL", "angle nil = bez obrotu", str(dest(10, 0, 0, 7, 0, 0, 3, nil)), "13,0,0")
    eq(ctx, I .. "ANGLE90", "obrot +90 st. = w bok", str(dest(10, 0, 0, 7, 0, 0, 3, math.pi / 2)), "10,0,3")
    eq(ctx, I .. "ANGLE-90", "obrot -90 st. = w drugi bok", str(dest(10, 0, 0, 7, 0, 0, 3, -math.pi / 2)), "10,0,-3")
    eq(ctx, I .. "ANGLE360", "obrot 360 st. = bez obrotu", str(dest(10, 0, 0, 7, 0, 0, 3, 2 * math.pi)), "13,0,0")
    -- wlasnosci na siatce pozycji: dystans poziomy = dist, wysokosc bez zmian, dalej od atakujacego o dist (angle 0)
    local bad = {}
    local pts = {{-20, 3, 7}, {0, 0, 0}, {1.5, -2, 9}, {100, 10, -50}, {-7.25, 0.5, 3.1}}
    for _, c in ipairs(pts) do
        for _, a in ipairs({{0, 0, 0}, {5, 1, 5}, {-3, 0, 8}, {c[1] + 0.5, c[2], c[3] - 0.7}}) do
            for _, ang in ipairs(Vanish.ANGLES) do
                local x, y, z = Vanish.Dest(c[1], c[2], c[3], a[1], a[2], a[3], Vanish.DIST, ang)
                local d = math.sqrt((x - c[1]) ^ 2 + (z - c[3]) ^ 2)
                if math.abs(d - Vanish.DIST) > 1e-6 or y ~= c[2] then bad[#bad + 1] = ("%s/%s/%s"):format(s(c[1]), s(a[1]), s(ang)) end
            end
            local x, _, z = Vanish.Dest(c[1], c[2], c[3], a[1], a[2], a[3], Vanish.DIST, 0)
            local before = math.sqrt((c[1] - a[1]) ^ 2 + (c[3] - a[3]) ^ 2)
            local after = math.sqrt((x - a[1]) ^ 2 + (z - a[3]) ^ 2)
            if before >= 0.01 and math.abs(after - before - Vanish.DIST) > 1e-6 then bad[#bad + 1] = "dalej/" .. s(c[1]) .. "/" .. s(a[1]) end
        end
    end
    ctx:Check(I .. "PROPS", "dystans 3 m w poziomie, wysokosc bez zmian, 3 m dalej od atakujacego", #bad == 0, "brak", table.concat(bad, " "))
    -- stale
    eq(ctx, I .. "DIST", "odleglosc od atakujacego = balans VANISH_TELEPORT_DIST", Vanish.DIST, B.VANISH_TELEPORT_DIST + 0.0)
    eq(ctx, I .. "ANGLES.N", "5 prob", #Vanish.ANGLES, 5)
    eq(ctx, I .. "ANGLES.FIRST", "pierwsza proba wprost od atakujacego", Vanish.ANGLES[1], 0)
    local within, uniq, seen = true, true, {}
    for _, a in ipairs(Vanish.ANGLES) do
        if math.abs(a) > math.pi / 2 + 1e-9 then within = false end
        if seen[a] then uniq = false end
        seen[a] = true
    end
    ctx:Check(I .. "ANGLES.RANGE", "proby w przod i w bok (|kat| <= 90 st.), bez powtorek", within and uniq, "tak", s(within) .. "/" .. s(uniq))
    ctx:Check(I .. "SEARCH", "promien FindValidPosition < odleglosc teleportu", Vanish.SEARCH > 0 and Vanish.SEARCH < Vanish.DIST and Vanish.DIST == B.VANISH_TELEPORT_DIST, "0 < r < " .. B.VANISH_TELEPORT_DIST, s(Vanish.SEARCH))
    done()
end})

T.Add("state", {id = "ST.EXTRA.STEP", name = "Migniecie: jeden prog kosztu, bez limitu, koszt kolejnych uzyc (zad. 4)", layer = "P3", run = function(ctx, done)
    local I = "ST.EXTRA.STEP."
    local U1 = Step.USED[1]
    eq(ctx, I .. "N", "jeden prog statusu (AT_STEP_USED_1)", #Step.USED, 1)
    eq(ctx, I .. "C0", "Count({}) = 0", Step.Count({}), 0)
    eq(ctx, I .. "C1", "Count({_1}) = 1", Step.Count({[U1] = true}), 1)
    eq(ctx, I .. "CFALSE", "Count({_1 = false}) = 0 (false to brak)", Step.Count({[U1] = false}), 0)
    eq(ctx, I .. "COLD", "Count ignoruje usuniete progi _2/_3", Step.Count({AT_STEP_USED_2 = true, AT_STEP_USED_3 = true}), 0)
    eq(ctx, I .. "CFOREIGN", "Count ignoruje obce statusy", Step.Count({AT_TEMPO_ATTACKED = true, AT_BOW_FREE = true}), 0)
    -- After: zawsze jeden prog
    eq(ctx, I .. "A_NIL", "After(nil) = prog", Step.After(nil), U1)
    eq(ctx, I .. "A0", "After(0)", Step.After(0), U1)
    eq(ctx, I .. "A1", "After(1) = ten sam prog", Step.After(1), U1)
    eq(ctx, I .. "A99", "After(99) = ten sam prog", Step.After(99), U1)
    eq(ctx, I .. "A_STR", "After(\"1\") (napis liczbowy)", Step.After("1"), U1)
    -- koszt: 1. uzycie akcja dodatkowa, kolejne 2 Tricki (cien 1), bez akcji dodatkowej
    local function c(n, sh) local x = K.StepNextCost(n, sh) return x.bap .. "/" .. x.tricks end
    eq(ctx, I .. "COST0", "1. uzycie: akcja dodatkowa, 0 Trickow", c(0, false), "1/0")
    eq(ctx, I .. "COST0S", "1. uzycie w cieniu: bez zmian", c(0, true), "1/0")
    eq(ctx, I .. "COST1", "kolejne: 0 akcji dodatkowej, STEP_EXTRA_COST Tricki", c(1, false), "0/" .. B.STEP_EXTRA_COST)
    eq(ctx, I .. "COST1S", "kolejne w cieniu: znizka SHADOW_DISCOUNT", c(1, true), "0/" .. (B.STEP_EXTRA_COST - B.SHADOW_DISCOUNT))
    eq(ctx, I .. "EXTRA", "K.STEP_EXTRA_COST = balans (jak ModifyUseCosts(Add,AT_Tricks,N,0) w danych)", K.STEP_EXTRA_COST, B.STEP_EXTRA_COST)
    eq(ctx, I .. "NO_PROD_COST", "UmbralStep bez NextCost/EXTRA_COST (koszt tylko w danych, audyt E)", s(Step.NextCost) .. "/" .. s(Step.EXTRA_COST), "nil/nil")
    -- sekwencja 6 uzyc: prog 1 od 1. uzycia, bez nasycenia i blokady
    local have, got = {}, {}
    for use = 1, 6 do
        local n = Step.Count(have)
        have = {[Step.After(n)] = true}
        got[#got + 1] = Step.Count(have)
    end
    eq(ctx, I .. "SEQ", "6 uzyc: prog 1,1,1,1,1,1", table.concat(got, ","), "1,1,1,1,1,1")
    -- spelle licznika = jeden spell bez rang (2026-12-04), neutralny dla Showmana
    local names = sortedKeys(Step.SPELLS)
    eq(ctx, I .. "SPELLS", "licznik obejmuje jeden spell", table.concat(names, ","), "AT_UmbralStep")
    local notNeutral = {}
    for _, n in ipairs(names) do
        if not (R.spells[n] and R.spells[n].neutralny_show) then notNeutral[#notNeutral + 1] = n end
    end
    ctx:Check(I .. "NEUTRAL", "Migniecie jest neutralne dla Showmana (D11)", #notNeutral == 0, "brak", table.concat(notNeutral, ","))
    done()
end})

-- ================================================================ Moc, As w rekawie (D8, A8)
T.Add("state", {id = "ST.EXTRA.POWER", name = "Moc / As: kolejnosc powodow, ostre true, mapa zdarzen", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.POWER."
    local d, why = Power.Decide(nil, true, true)
    eq(ctx, I .. "KIND_NIL", "rodzaj nil: nic", d, nil)
    eq(ctx, I .. "KIND_NIL.WHY", "rodzaj nil: powod", why, "nieznany rodzaj")
    eq(ctx, I .. "KIND_BAD", "rodzaj \"quarter\": nic", Power.Decide("quarter", true, true), nil)
    eq(ctx, I .. "KIND_FIRST", "powod rodzaju przed pasywka", select(2, Power.Decide("zzz", false, false)), "nieznany rodzaj")
    eq(ctx, I .. "PASS_FIRST", "powod pasywki przed debuffem", select(2, Power.Decide("full", false, false)), "brak pasywki")
    eq(ctx, I .. "MINE", "powod: cel bez debuffa", select(2, Power.Decide("half", true, false)), "cel bez mojego debuffa")
    eq(ctx, I .. "OK", "powod: ok", select(2, Power.Decide("half", true, true)), "ok")
    eq(ctx, I .. "PASS_NIL", "passive nil", Power.Decide("full", nil, true), nil)
    eq(ctx, I .. "PASS_STR", "passive \"true\" (napis)", Power.Decide("full", "true", true), nil)
    eq(ctx, I .. "MINE_NIL", "mine nil", Power.Decide("full", true, nil), nil)
    eq(ctx, I .. "MINE_NUM", "mine 1 (liczba)", Power.Decide("full", true, 1), nil)
    -- mapa zdarzen z danych: jedno zdarzenie (pelna; polowa tylko z Lua, odbicia Rozszczepionego), dwa osobne statusy obrazen
    eq(ctx, I .. "EV.FULL", "AT_MOC_EV = pelna", Power.EV[Power.EV_FULL or "AT_MOC_EV"], "full")
    eq(ctx, I .. "EV.HALF", "AT_MOC_HALF_EV usuniete (audyt E)", Power.EV["AT_" .. "MOC_HALF_EV"], nil)
    eq(ctx, I .. "EV.N", "dokladnie 1 zdarzenie Mocy", #sortedKeys(Power.EV), 1)
    eq(ctx, I .. "DMG.N", "dokladnie 2 statusy obrazen Mocy", #sortedKeys(Power.DMG), 2)
    ctx:Check(I .. "DMG.DISTINCT", "pelna i polowa to rozne statusy", Power.DMG.full ~= Power.DMG.half, "rozne", s(Power.DMG.full))
    eq(ctx, I .. "SEC", "status obrazen bez czasu (tylko OnApplyFunctors)", Power.STATUS_SEC, 0.0)
    -- jedna pasywka dla Mocy i Asa (Atut sztukmistrza)
    eq(ctx, I .. "PASSIVE", "Moc i As: ta sama pasywka AT_Moc", Power.PASSIVE, Ace.PASSIVE)
    ctx:Check(I .. "PASSIVE.REG", "AT_Moc w rejestrze od poz. 1", (R.passives[Power.PASSIVE] or {}).poziom == 1, "1", s((R.passives[Power.PASSIVE] or {}).poziom))
    -- As: kolejnosc powodow i ostre true
    local a1, w1 = Ace.Decide(nil, true)
    local a2, w2 = Ace.Decide(false, false)
    local a3, w3 = Ace.Decide(true, nil)
    local a4, w4 = Ace.Decide(true, true)
    eq(ctx, I .. "ACE.PASS_NIL", "As: passive nil", a1, false)
    eq(ctx, I .. "ACE.W1", "As: powod pasywki", w1, "brak pasywki")
    eq(ctx, I .. "ACE.W2", "As: pasywka przed debuffem", w2, "brak pasywki")
    eq(ctx, I .. "ACE.MINE_NIL", "As: mine nil", a3, false)
    eq(ctx, I .. "ACE.W3", "As: powod debuffa", w3, "cel bez mojego debuffa")
    eq(ctx, I .. "ACE.OK", "As: ok", w4, "ok")
    eq(ctx, I .. "ACE.TRUE", "As: pasywka + debuff", a4, true)
    -- As na celu zabitym tym trafieniem (T9, 2026-12-10): pamiec ostatnio widzianego debuffa
    eq(ctx, I .. "ACE.SEEN_OK", "As: debuff widziany 500 ms temu", DR.RecentPick({st = "AT_BLEEDING_III", t = 1000}, 1500, Ace.DEAD_MEMORY_MS), "AT_BLEEDING_III")
    eq(ctx, I .. "ACE.SEEN_OLD", "As: debuff sprzed 5 s nie liczy sie", DR.RecentPick({st = "AT_BLEEDING_III", t = 1000}, 6000, Ace.DEAD_MEMORY_MS), nil)
    eq(ctx, I .. "ACE.SEEN_NONE", "As: brak wpisu", DR.RecentPick(nil, 1500, Ace.DEAD_MEMORY_MS), nil)
    eq(ctx, I .. "ACE.STR", "As: passive \"true\" (napis)", Ace.Decide("true", true), false)
    eq(ctx, I .. "ACE.REFUND0", "zwrot Asa bez czasu", Ace.REFUND_SEC, 0.0)
    done()
end})

-- ================================================================ Tempo (v4): brzegi Gain / Clamp / Evaluate
T.Add("state", {id = "ST.EXTRA.TEMPO", name = "Tempo: kolejnosc regul, Clamp, Evaluate, tryb wykrywania ataku (brzegi)", layer = "L1", run = function(ctx, done)
    local I = "ST.EXTRA.TEMPO."
    local function g(...) local gain, why = Tempo.Gain(...) return s(gain) .. "/" .. s(why) end
    -- kolejnosc: pierwsza tura > zwykly atak > tabela (Straznik mroku nie kasuje Tempa, autor 2026-12-03)
    eq(ctx, I .. "G.NO_CANCEL_API", "brak Tempo.CancelNext (Straznik bez wplywu na Tempo)", s(Tempo.CancelNext), "nil")
    eq(ctx, I .. "G.STALE_OPTS", "stary argument {cancelled = true} ignorowany", g(0, false, false, 5, {cancelled = true}), B.TRICKS_TEMPO_EMPTY .. "/zero")
    eq(ctx, I .. "G.FIRST", "pierwsza tura: wartosc z balans.json mimo ataku", g(0, true, true, 5), B.TRICKS_TEMPO_FIRST_TURN .. "/first")
    eq(ctx, I .. "G.FIRST2", "pierwsza tura: wartosc z balans.json mimo 0 Trickow", g(0, false, true, 5), B.TRICKS_TEMPO_FIRST_TURN .. "/first")
    eq(ctx, I .. "G.ATTACK", "atak w poprzedniej turze: 0", g(0, true, false, 5), "0/attack")
    eq(ctx, I .. "G.ZERO", "0 Trickow na koncu tury: zwrot z balans.json", g(0, false, false, 5), B.TRICKS_TEMPO_EMPTY .. "/zero")
    eq(ctx, I .. "G.SOME1", "1 Trick na koncu tury: zwrot z balans.json", g(1, false, false, 5), B.TRICKS_TEMPO_NONEMPTY .. "/some")
    eq(ctx, I .. "G.SOME8", "8 Trickow na koncu tury: zwrot z balans.json", g(8, false, false, 5), B.TRICKS_TEMPO_NONEMPTY .. "/some")
    eq(ctx, I .. "G.NIL", "Tricki nil = 0: zwrot z balans.json", g(nil, false, false, nil), B.TRICKS_TEMPO_EMPTY .. "/zero")
    eq(ctx, I .. "G.NEG", "Tricki ujemne = 0: zwrot z balans.json", g(-2, false, false, 5), B.TRICKS_TEMPO_EMPTY .. "/zero")
    eq(ctx, I .. "G.STR", "Tricki jako napis \"2\"", g("2", false, false, 5), B.TRICKS_TEMPO_NONEMPTY .. "/some")
    eq(ctx, I .. "G.TEXT", "Tricki jako napis \"x\" = 0", g("x", false, false, 5), B.TRICKS_TEMPO_EMPTY .. "/zero")
    -- poziom nie wplywa na wynik (v4: bez rang Tempa)
    local same = true
    for lv = 1, 20 do
        if g(0, false, false, lv) ~= B.TRICKS_TEMPO_EMPTY .. "/zero"
            or g(2, false, false, lv) ~= B.TRICKS_TEMPO_NONEMPTY .. "/some" then same = false end
    end
    ctx:Check(I .. "G.LEVEL", "wynik niezalezny od poziomu 1-20", same, "tak", s(same))
    -- Clamp
    local cl = {
        {"UNDER", 7, 3, 8, 8}, {"EXACT", 5, 3, 8, 8}, {"ATMAX", 8, 3, 8, 8}, {"ABOVE", 9, 3, 8, 9}, {"AMOUNT_NIL", nil, 3, 8, 3},
        {"GAIN_NEG", 2, -5, 8, 2}, {"GAIN_NIL", 2, nil, 8, 2}, {"MAX_NIL", 2, 3, nil, 5}, {"MAX0", 0, 3, 0, 0}, {"GAIN0", 4, 0, 8, 4},
        {"STR", "6", "3", 8, 8}, {"SMALL", 0, 1, 8, 1},
    }
    for _, c in ipairs(cl) do eq(ctx, I .. "CLAMP." .. c[1], "Clamp(" .. s(c[2]) .. ", " .. s(c[3]) .. ", " .. s(c[4]) .. ")", Tempo.Clamp(c[2], c[3], c[4]), c[5]) end
    -- nigdy ponad maksimum i nigdy ponizej stanu (gain >= 0), pelna siatka
    local viol = {}
    for amount = 0, 10 do
        for gain = 0, 3 do
            for max = 2, 8, 2 do
                local v = Tempo.Clamp(amount, gain, max)
                if v < amount or (amount <= max and v > max) or v > amount + gain then viol[#viol + 1] = ("%d+%d/%d=%d"):format(amount, gain, max, v) end
            end
        end
    end
    ctx:Check(I .. "CLAMP.GRID", "siatka 0..10 x 0..3 x max: nie ponizej stanu, nie ponad max, nie ponad stan+zwrot", #viol == 0, "brak", table.concat(viol, " "))
    -- BasicRefund: tylko prawdziwe true i znany klucz rundy
    eq(ctx, I .. "B.OK", "BasicRefund(walka, brak, c#1)", Tempo.BasicRefund(true, nil, "c#1"), true)
    eq(ctx, I .. "B.SAME", "ta sama runda", Tempo.BasicRefund(true, "c#1", "c#1"), false)
    eq(ctx, I .. "B.NEXT", "kolejna runda", Tempo.BasicRefund(true, "c#1", "c#2"), true)
    eq(ctx, I .. "B.NOCOMBAT", "poza walka", Tempo.BasicRefund(false, nil, "c#1"), false)
    eq(ctx, I .. "B.COMBAT_STR", "inCombat napis \"true\"", Tempo.BasicRefund("true", nil, "c#1"), false)
    eq(ctx, I .. "B.COMBAT_NIL", "inCombat nil", Tempo.BasicRefund(nil, nil, "c#1"), false)
    eq(ctx, I .. "B.KEY_NIL", "klucz rundy nil", Tempo.BasicRefund(true, nil, nil), false)
    -- Evaluate
    local now = {amount = 2, max = 8, level = 5, roundKey = "c#2", atkStatus = false}
    local e1 = Tempo.Evaluate({inTurn = false, lastKey = "c#1", tricksEnd = 0}, now)
    eq(ctx, I .. "E.NORMAL", "0 Trickow na koncu: zwrot z balans.json", s(e1.gain) .. "/" .. s(e1.newAmount) .. "/" .. s(e1.tricksSrc),
        B.TRICKS_TEMPO_EMPTY .. "/" .. Tempo.Clamp(2, B.TRICKS_TEMPO_EMPTY, 8) .. "/end")
    local e2 = Tempo.Evaluate({}, now)
    eq(ctx, I .. "E.NOST", "stan pusty: tricksEnd z biezacego zasobu (2 -> some)", s(e2.gain) .. "/" .. s(e2.tricksSrc),
        B.TRICKS_TEMPO_NONEMPTY .. "/now")
    local e3 = Tempo.Evaluate(nil, now)
    eq(ctx, I .. "E.NIL", "st nil nie rzuca bledu", s(e3.skip) .. "/" .. s(e3.gain), "false/" .. B.TRICKS_TEMPO_NONEMPTY)
    local e4 = Tempo.Evaluate({inTurn = true, lastKey = "c#2", tricksEnd = 0}, now)
    ctx:Check(I .. "E.DUP", "duplikat TurnStarted (ta sama runda w trakcie tury): pominiety, stan bez zmian", e4.skip == true and e4.reason == "dup" and e4.gain == nil,
        "skip/dup/bez zwrotu", s(e4.skip) .. "/" .. s(e4.reason) .. "/" .. s(e4.gain))
    local e5 = Tempo.Evaluate({inTurn = true, lastKey = "c#1", tricksEnd = 0}, now)
    eq(ctx, I .. "E.NEXTROUND", "inTurn z poprzedniej rundy (brak TurnEnded): liczony", e5.skip, false)
    local e6 = Tempo.Evaluate({inTurn = false, lastKey = "c#2", tricksEnd = 0}, now)
    eq(ctx, I .. "E.AFTER_END", "po TurnEnded ta sama runda: liczony", e6.skip, false)
    -- nowy stan: znaczniki zuzyte, klucz zapisany, reszta zachowana
    local keep = Tempo.Evaluate({combat = "c", first = true, atkOsi = true, tricksEnd = 4, inTurn = false}, now).st
    ctx:Check(I .. "E.STATE", "znaczniki first/atkOsi/tricksEnd zuzyte, inTurn, lastKey, combat zachowane",
        keep.first == false and keep.atkOsi == false and keep.tricksEnd == nil and keep.inTurn == true and keep.lastKey == "c#2" and keep.combat == "c",
        "tak", ("%s/%s/%s/%s/%s/%s"):format(s(keep.first), s(keep.atkOsi), s(keep.tricksEnd), s(keep.inTurn), s(keep.lastKey), s(keep.combat)))
    local orig = {combat = "c", first = true}
    Tempo.Evaluate(orig, now)
    ctx:Check(I .. "E.NOMUTATE", "Evaluate nie zmienia wejsciowego stanu", orig.first == true and orig.inTurn == nil, "bez zmian", s(orig.first) .. "/" .. s(orig.inTurn))
    -- pierwsza tura w Evaluate
    local ef = Tempo.Evaluate({first = true, tricksEnd = 0}, now)
    eq(ctx, I .. "E.FIRST", "first w stanie: zwrot z balans.json", s(ef.gain) .. "/" .. s(ef.newAmount),
        B.TRICKS_TEMPO_FIRST_TURN .. "/" .. Tempo.Clamp(2, B.TRICKS_TEMPO_FIRST_TURN, 8))
    -- przepelnienie: pula pelna -> brak zmiany
    local ef2 = Tempo.Evaluate({tricksEnd = 0}, {amount = 8, max = 8, level = 5, roundKey = "c#3", atkStatus = false})
    eq(ctx, I .. "E.FULL", "pula pelna: zwrot +3 nie przekracza maksimum", ef2.newAmount, 8)
    local ef3 = Tempo.Evaluate({tricksEnd = 0}, {amount = 6, max = 8, level = 5, roundKey = "c#3", atkStatus = false})
    eq(ctx, I .. "E.PARTIAL", "6/8 + zwrot z balans.json", ef3.newAmount, Tempo.Clamp(6, B.TRICKS_TEMPO_EMPTY, 8))
    -- tryb wykrywania ataku: status (domyslnie) vs osiris
    eq(ctx, I .. "DETECT.DEFAULT", "domyslnie wykrywanie przez status znacznika", Tempo.DETECT, "status")
    local atk = Tempo.Evaluate({tricksEnd = 0, atkOsi = true}, {amount = 2, max = 8, roundKey = "c#9", atkStatus = false})
    eq(ctx, I .. "DETECT.STATUS_IGNORES_OSI", "tryb status: atkOsi ignorowany", atk.attacked, false)
    local atk2 = Tempo.Evaluate({tricksEnd = 0}, {amount = 2, max = 8, roundKey = "c#9", atkStatus = true})
    eq(ctx, I .. "DETECT.STATUS", "tryb status: znacznik = atak, zwrot 0", s(atk2.attacked) .. "/" .. s(atk2.gain), "true/0")
    local old = Tempo.DETECT
    Tempo.DETECT = "osiris"
    local ok, res = pcall(function()
        local a = Tempo.Evaluate({tricksEnd = 0, atkOsi = true}, {amount = 2, max = 8, roundKey = "c#9", atkStatus = false})
        local b = Tempo.Evaluate({tricksEnd = 0, atkOsi = false}, {amount = 2, max = 8, roundKey = "c#9", atkStatus = true})
        return s(a.attacked) .. "/" .. s(a.gain) .. "," .. s(b.attacked) .. "/" .. s(b.gain)
    end)
    Tempo.DETECT = old
    eq(ctx, I .. "DETECT.OSIRIS", "tryb osiris: liczy sie atkOsi, nie status", ok and res or ("blad: " .. s(res)),
        "true/0,false/" .. B.TRICKS_TEMPO_EMPTY)
    eq(ctx, I .. "DETECT.RESTORED", "tryb przywrocony", Tempo.DETECT, old)
    -- tabela zwrotow = decyzja v4
    eq(ctx, I .. "TABLE", "tabela Tempo", s(Tempo.FIRST_TURN_GAIN) .. "/" .. s(Tempo.GAIN.zero) .. "/" .. s(Tempo.GAIN.some),
        s(R.balance.TRICKS_TEMPO_FIRST_TURN) .. "/" .. s(R.balance.TRICKS_TEMPO_EMPTY) .. "/" .. s(R.balance.TRICKS_TEMPO_NONEMPTY))
    eq(ctx, I .. "BASIC", "zwykly atak: zwrot z balans.json", Tempo.BASIC_GAIN, R.balance.TRICKS_BASIC_ATTACK_GAIN)
    done()
end})

-- ================================================================ Straznik mroku (A1)
T.Add("state", {id = "ST.EXTRA.SENTINEL", name = "Straznik mroku (A1): Plan dla dowolnej liczby uzyc, Fresh, spojnosc z danymi", layer = "P3", run = function(ctx, done)
    local I = "ST.EXTRA.SENTINEL."
    local SC = B.SENTINEL_COSTS   -- {1. przechwycenie, 2. przechwycenie}
    local function pl(uses)
        local p = Sentinel.Plan(uses)
        return ("%s/%s/%s/%s/%s"):format(s(p.cost), s(p.extra), s(p.uses), s(p.next), s(p.spent))
    end
    eq(ctx, I .. "U0", "1. przechwycenie: koszt SC[1], bez nadwyzki, nastepne SC[2]", pl(0), ("%d/0/1/%d/false"):format(SC[1], SC[2]))
    eq(ctx, I .. "U1", "2. przechwycenie: koszt SC[2], nadwyzka SC[2]-SC[1], wyczerpany", pl(1), ("%d/%d/2/nil/true"):format(SC[2], SC[2] - SC[1]))
    eq(ctx, I .. "U_NIL", "usesBefore nil = 0", pl(nil), ("%d/0/1/%d/false"):format(SC[1], SC[2]))
    eq(ctx, I .. "U_STR", "usesBefore \"1\" (napis)", pl("1"), ("%d/%d/2/nil/true"):format(SC[2], SC[2] - SC[1]))
    eq(ctx, I .. "U_TEXT", "usesBefore \"x\" = 0", pl("x"), ("%d/0/1/%d/false"):format(SC[1], SC[2]))
    -- wlasnosci dla 0..6 uzyc: koszt nie maleje, nie przekracza SC[2], po 1. uzyciu wyczerpany, bez pola cancelTempo
    local prev, bad = 0, {}
    for u = 0, 6 do
        local p = Sentinel.Plan(u)
        if p.cost < prev or p.cost > SC[2] or p.cancelTempo ~= nil or (u >= 1) ~= p.spent or p.extra ~= math.max(0, p.cost - SC[1]) then bad[#bad + 1] = u end
        prev = p.cost
    end
    ctx:Check(I .. "PROPS", "0..6 uzyc: koszt rosnacy do SC[2], wyczerpany od 2., Tempo kasowane zawsze", #bad == 0, "brak", table.concat(bad, ","))
    local p1, p2 = Sentinel.Plan(0), Sentinel.Plan(1)
    eq(ctx, I .. "STATUS.NEXT", "po 1. uzyciu status progu SC[2]", p1.nextStatus, "AT_SENTINEL_NEXT_" .. SC[2])
    eq(ctx, I .. "STATUS.NONE", "po 2. uzyciu brak statusu progu", p2.nextStatus, nil)
    eq(ctx, I .. "TEXT1", "po 1. uzyciu napis progu SC[2]", p1.text, "AT_SENTINEL_TXT_" .. SC[2])
    eq(ctx, I .. "TEXT2", "po 2. uzyciu napis wyczerpania", p2.text, Sentinel.TEXT_SPENT)
    -- spojnosc z danymi: koszt bazowy = UseCosts przerwania z rejestru, pierwszy prog = koszt danych
    local it = (R.interrupts or {}).AT_Interrupt_Sentinel
    eq(ctx, I .. "DATA_COST", "DATA_COST = koszt przerwania w rejestrze", Sentinel.DATA_COST, T.TrickCost(it and it.koszt))
    eq(ctx, I .. "FIRST_IS_DATA", "1. prog tabeli = koszt z danych (bez nadwyzki)", Sentinel.COSTS[1], Sentinel.DATA_COST)
    eq(ctx, I .. "TWO", "liczba przechwyceni = SENTINEL_COSTS z balansu (A1)", #Sentinel.COSTS, #SC)
    eq(ctx, I .. "NO_RANK_CODE", "bez kodu rang (audyt E): Rank, UNLIMITED, PER_ROUND, NewRound", s(Sentinel.Rank) .. s(Sentinel.UNLIMITED) .. s(Sentinel.PER_ROUND) .. s(Sentinel.NewRound), "nilnilnilnil")
    -- kazdy prog ponad koszt danych ma status i napis
    local miss = {}
    for _, c in ipairs(Sentinel.COSTS) do
        if c > Sentinel.DATA_COST and (Sentinel.NEXT[c] == nil or Sentinel.TEXT[c] == nil) then miss[#miss + 1] = c end
    end
    ctx:Check(I .. "NEXT_DEFINED", "prog ponad koszt danych ma status i napis", #miss == 0, "brak", table.concat(miss, ","))
    -- Fresh
    local f = Sentinel.Fresh(nil, "c1")
    eq(ctx, I .. "F.NIL", "brak zapisu: od zera", ("%s/%s"):format(s(f.combat), s(f.uses)), "c1/0")
    local f2 = Sentinel.Fresh("junk", "c1")
    eq(ctx, I .. "F.JUNK", "zapis nie-tabela: od zera", s(f2.uses), "0")
    local f3 = Sentinel.Fresh({combat = "c1", uses = 2}, "c1")
    eq(ctx, I .. "F.KEEP", "ta sama walka: zachowane", ("%s/%s"):format(s(f3.combat), s(f3.uses)), "c1/2")
    local f4 = Sentinel.Fresh({combat = "c1", uses = 2}, "c2")
    eq(ctx, I .. "F.NEWCOMBAT", "inna walka: od zera", ("%s/%s"):format(s(f4.combat), s(f4.uses)), "c2/0")
    local f5 = Sentinel.Fresh({combat = "c1", uses = "2"}, "c1")
    local f5x = Sentinel.Fresh({combat = "c1", uses = "x"}, "c1")
    eq(ctx, I .. "F.STR", "uses napis liczbowy -> liczba, napis nieliczbowy -> 0", ("%s/%s"):format(s(f5.uses), s(f5x.uses)), "2/0")
    local saved = {combat = "c1", uses = 1}
    local f6 = Sentinel.Fresh(saved, "c1")
    f6.uses = 99
    eq(ctx, I .. "F.COPY", "Fresh zwraca kopie (zapis nietkniety)", saved.uses, 1)
    done()
end})

-- Audyt B5 (decyzja autora 2026-12-04): Straznik zdejmuje kazdy debuff AT z rejestru, bez pytania o zrodlo.
T.Add("state", {id = "ST.EXTRA.SENTINEL.NO_SOURCE", name = "Straznik: zdjecie moich debuffow bez sprawdzania zrodla (B5)", layer = "P3", run = function(ctx, done)
    local I = "ST.EXTRA.SENTINEL.NO_SOURCE."
    local oldSrc, oldHas, oldOsi = U.StatusSource, U.HasStatus, U.Osi
    local asked, removed = 0, {}
    local on = {AT_BLEEDING_II = true, AT_PRONE = true, BURNING = true}
    U.StatusSource = function() asked = asked + 1 return "00000000-obcy" end
    U.HasStatus = function(_, st) return on[st] == true end
    U.Osi = function(fn, _, st) if fn == "RemoveStatus" then removed[#removed + 1] = st end return true end
    local ok, out = pcall(Sentinel.RemoveMine, "S_Attacker", "S_Observer")
    U.StatusSource, U.HasStatus, U.Osi = oldSrc, oldHas, oldOsi
    table.sort(removed)
    local want = {}
    for st in pairs(on) do if K.has(R.myDebuffs, st) then want[#want + 1] = st end end
    table.sort(want)
    ctx:Check(I .. "RUN", "RemoveMine bez bledu", ok, "ok", ok and "ok" or tostring(out))
    eq(ctx, I .. "REMOVED", "zdjete: statusy AT z rejestru (bez vanilli BURNING)", table.concat(removed, ","), table.concat(want, ","))
    eq(ctx, I .. "NOT_ASKED", "U.StatusSource nie wolany", asked, 0)
    done()
end})

-- Audyt E (decyzja autora 2026-12-04): sprzatanie strukturalne - plaskie ModVars Straznika, Tarcza bez "tiers", stale z rejestru.
T.Add("state", {id = "ST.EXTRA.AUDIT_E", name = "Audyt E: Straznik w ModVars plasko, Tarcza bez tiers, PACKS/PAIRS z rejestru, !at_piercing", layer = "P3", run = function(ctx, done)
    local I = "ST.EXTRA.AUDIT_E."
    local G = "00000000-0000-0000-0000-00000000e5e5"
    Sentinel.Save(G, {combat = "C9", uses = 1})
    local st = Sentinel.Load(G)
    eq(ctx, I .. "SEN.ROUNDTRIP", "Save/Load: combat i uses", s(st and st.combat) .. "/" .. s(st and st.uses), "C9/1")
    eq(ctx, I .. "SEN.FLAT", "klucze plaskie AT_Sentinel_<pole>_<uuid>", s(U.PVGet("Sentinel_uses_" .. G, nil)) .. "/" .. s(U.PVGet("Sentinel_combat_" .. G, nil)), "1/C9")
    eq(ctx, I .. "SEN.NO_NESTED", "brak starej tabeli AT_Sentinel_<uuid>", U.PVGet("Sentinel_" .. G, nil), nil)
    Sentinel.Save(G, nil)
    eq(ctx, I .. "SEN.CLEAR", "Save(g, nil) czysci (Load = nil)", Sentinel.Load(G), nil)
    eq(ctx, I .. "SEN.FRESH", "Fresh(nil) = nowa walka", Sentinel.Fresh(Sentinel.Load(G), "C1").uses, 0)
    eq(ctx, I .. "SHIELD.NO_TIERS", "Tarcza bez TIER_MAX/TIERS_END_WRITE", s(Shield.TIER_MAX) .. "/" .. s(Shield.TIERS_END_WRITE), "nil/nil")
    eq(ctx, I .. "SHIELD.BACKEND", "backend health", Shield.BACKEND, "health")
    local function keys(t) local o = {} for k in pairs(t or {}) do o[#o + 1] = k end table.sort(o) return table.concat(o, ",") end
    local wantPacks, wantPairs = {}, {}
    for n, z in pairs(R.debuffRequests or {}) do
        if z.skill == "AT_Lacerating" then wantPacks[n] = true elseif z.skill == "AT_Volley" then wantPairs[n] = true end
    end
    eq(ctx, I .. "PACKS", "DR.PACKS = zadania AT_Lacerating z rejestru", keys(DR.PACKS), keys(wantPacks))
    eq(ctx, I .. "PAIRS", "Volley.PAIRS = zadania AT_Volley z rejestru", keys(Volley.PAIRS), keys(wantPairs))
    local nPairs = 0
    for _ in pairs(Volley.PAIRS) do nPairs = nPairs + 1 end
    eq(ctx, I .. "PAIRS.N", "4 zadania Salwy (3 pary + samo Porazenie)", nPairs, 4)
    eq(ctx, I .. "NO_TEST_CONSTS", "bez stalych tylko dla testow w mechanikach", s(Volley.VARIANTS) .. "/" .. s(Split.HOP_SPELLS) .. "/" .. s(DR.LACERATING), "nil/nil/nil")
    eq(ctx, I .. "HOPS", "skoki z rejestru (K.SplitHops)", table.concat(K.SplitHops(), ","), "AT_Split_Hop,AT_Split_Hop3,AT_Split_Hop4,AT_Split_Hop5")
    eq(ctx, I .. "CMD.PIERCING", "komenda !at_piercing zarejestrowana", Events.HasCommand("at_piercing"), true)
    done()
end})

-- Audyt C1 (decyzja autora 2026-12-04): przewrocenie Przebicia z tego samego strzalu nie daje Mocy (StatusApplied < FRESH_MS albo brak zapisu).
T.Add("state", {id = "ST.EXTRA.MOC.FRESH_PRONE", name = "Moc: swieze AT_PRONE (ten sam strzal Przebicia) nie liczy sie (C1)", layer = "P1", run = function(ctx, done)
    local I = "ST.EXTRA.MOC.FRESH_PRONE."
    local oldHas, oldPass, oldOsi = U.HasStatus, U.HasPassive, U.Osi
    local on, applied = {}, {}
    U.HasStatus = function(_, st) return on[st] == true end
    U.HasPassive = function() return true end
    U.Osi = function(fn, _, st) if fn == "ApplyStatus" then applied[#applied + 1] = st end return true end
    local T0 = Ext.Utils.MonotonicTime()
    local res = {}
    local ok, err = pcall(function()
        Power.ClearMemory()
        on = {AT_PRONE = true}
        res.noRecord = Power.Apply("S_Caster", "S_Target", "full", "c1-test") or "nil"
        Power.NoteApplied("S_Target", "AT_PRONE", T0)
        res.fresh = Power.Apply("S_Caster", "S_Target", "full", "c1-test") or "nil"
        Power.NoteApplied("S_Target", "AT_PRONE", T0 - Power.FRESH_MS - 100)
        res.old = Power.Apply("S_Caster", "S_Target", "full", "c1-test") or "nil"
        Power.NoteApplied("S_Target", "AT_PRONE", T0)
        on = {AT_PRONE = true, AT_BLEEDING_I = true}
        res.withBleed = Power.Apply("S_Caster", "S_Target", "full", "c1-test") or "nil"
        Power.NoteRemoved("S_Target", "AT_PRONE")
        on = {AT_PRONE = true}
        res.removed = Power.Apply("S_Caster", "S_Target", "full", "c1-test") or "nil"
        Power.ClearMemory()
    end)
    U.HasStatus, U.HasPassive, U.Osi = oldHas, oldPass, oldOsi
    ctx:Check(I .. "RUN", "bez bledu", ok, "ok", ok and "ok" or tostring(err))
    eq(ctx, I .. "SET", "M.FRESH = {AT_PRONE}, 500 ms", s(Power.FRESH and Power.FRESH.AT_PRONE) .. "/" .. s(Power.FRESH_MS), "true/500")
    eq(ctx, I .. "NO_RECORD", "AT_PRONE bez zapisu StatusApplied (zdarzenia po funktorach): bez Mocy", res.noRecord, "nil")
    eq(ctx, I .. "FRESH", "AT_PRONE nalozone przed chwila: bez Mocy", res.fresh, "nil")
    eq(ctx, I .. "OLD", "AT_PRONE sprzed > FRESH_MS (wczesniejszy strzal): Moc", res.old, Power.DMG.full)
    eq(ctx, I .. "OTHER_MINE", "swieze AT_PRONE + inny moj debuff: Moc", res.withBleed, Power.DMG.full)
    eq(ctx, I .. "REMOVED", "zapis czyszczony przy StatusRemoved: znow swieze", res.removed, "nil")
    local x = Power.FreshExcept({AT_PRONE = 1000}, 1000 + Power.FRESH_MS)
    eq(ctx, I .. "EDGE", "dokladnie FRESH_MS: juz nie swieze", x, nil)
    done()
end})

-- Audyt C3 (decyzja autora 2026-12-04): zabojstwo ciosem Detonatora liczy sie do Publicznosci (+3 Detonatora i +1 Publicznosci).
-- Detonator zdejmuje debuffy bez sprawcy, wiec sam zglasza zdjecie (Audience.NoteRemoved) przed smiercia celu.
T.Add("state", {id = "ST.EXTRA.AUDIENCE.DETO_KILL", name = "Publicznosc: zabojstwo ciosem Detonatora daje +1 (C3)", layer = "P4", run = function(ctx, done)
    local I = "ST.EXTRA.AUDIENCE.DETO_KILL."
    local saved = {HasStatus = U.HasStatus, HasPassive = U.HasPassive, Osi = U.Osi, IsEnemy = U.IsEnemy, PVGet = U.PVGet, PVSet = U.PVSet}
    local oldTCGet, oldNote = TC.Get, Audience.NoteRemoved
    local on, applied, removedSt, noted = {AT_PRONE = true, AT_BANE_I = true}, {}, {}, 0
    U.HasStatus = function(_, st) return on[st] == true end
    U.HasPassive = function() return true end
    U.IsEnemy = function() return true end
    U.PVGet = function() return nil end
    U.PVSet = function() end
    U.Osi = function(fn, _, st)
        if fn == "ApplyStatus" then applied[#applied + 1] = st
        elseif fn == "RemoveStatus" then removedSt[#removedSt + 1] = st on[st] = nil end
        return true
    end
    TC.Get = function() return nil end
    local res = {}
    local ok, err = pcall(function()
        Audience.ClearMemory()
        Audience.NoteRemoved = function(v, c) noted = noted + 1 return oldNote(v, c) end
        Deto.OnHit("S_Victim", "S_Caster")
        Audience.NoteRemoved = oldNote
        res.left = (on.AT_PRONE or on.AT_BANE_I) and "zostaly" or "zdjete"
        res.kill = Audience.OnKill("S_Caster", "S_Victim", {combat = "c1", round = 1})
        Audience.ClearMemory()
        res.noNote = Audience.OnKill("S_Caster", "S_Victim", {combat = "c1", round = 2})
    end)
    Audience.NoteRemoved = oldNote
    for k, v in pairs(saved) do U[k] = v end
    TC.Get = oldTCGet
    Audience.ClearMemory()
    ctx:Check(I .. "RUN", "bez bledu", ok, "ok", ok and "ok" or tostring(err))
    eq(ctx, I .. "NOTED", "Detonator zglosil zdjecie Publicznosci raz", noted, 1)
    eq(ctx, I .. "CLEARED", "moje debuffy zdjete z ofiary przed smiercia", res.left, "zdjete")
    eq(ctx, I .. "REFUND", "zabojstwo po ciosie: zwrot Publicznosci", res.kill, true)
    ctx:Check(I .. "REFUND_STATUS", "nalozony AT_AUDIENCE_REFUND", K.has(applied, Audience.REFUND), Audience.REFUND, table.concat(applied, ","))
    eq(ctx, I .. "NO_NOTE", "bez zgloszenia (czysta ofiara): bez zwrotu", res.noNote, false)
    done()
end})

-- ================================================================ Detonator (A11, R12): brzegi
T.Add("state", {id = "ST.EXTRA.DETO", name = "Detonator: liczenie grup, gotowosc, plan ciosu i tikow, okno zabojstwa (brzegi)", layer = "P4", run = function(ctx, done)
    local I = "ST.EXTRA.DETO."
    local function hasSet(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return function(x) return t[x] == true end end
    local nGroups = #Deto.GROUPS
    local nOut = 0
    for _, f in ipairs(R.debuffFamilies) do if f.poza_prestizem then nOut = nOut + 1 end end
    eq(ctx, I .. "GROUPS", "grup = rodziny bez Okaleczenia (poza_prestizem) + przewrocenie = 7", nGroups, #R.debuffFamilies - nOut + 1)
    eq(ctx, I .. "GROUPS7", "5 DoT + Zguba + przewrocenie", nGroups, 7)
    eq(ctx, I .. "DOTGROUPS", "rodzin DoT = 5 (Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie)", #Deto.DOT_GROUPS, 5)
    eq(ctx, I .. "MINE.N", "zbior MINE = moje debuffy z rejestru bez Okaleczenia (poza_prestizem)", #sortedKeys(Deto.MINE), #R.myDebuffs - 1)
    eq(ctx, I .. "MINE.NO_MAIMED", "Okaleczenie poza MINE (Prestiz go nie zdejmuje, D4)", Deto.MINE.AT_MAIMED, nil)
    eq(ctx, I .. "MIN_DOTS", "wymagane 3 rozne DoT-y (R12)", Deto.MIN_DOTS, 3)
    eq(ctx, I .. "COUNT.NONE", "Count: pusty cel", Deto.Count(hasSet()), 0)
    eq(ctx, I .. "COUNT.ALL", "Count: wszystko naraz = liczba grup (poziomy jednej rodziny = 1)", Deto.Count(function() return true end), nGroups)
    eq(ctx, I .. "COUNT.I_II", "Count: I i II tej samej rodziny = 1", Deto.Count(hasSet("AT_BLEEDING_I", "AT_BLEEDING_II")), 1)
    eq(ctx, I .. "COUNT.PRONE", "Count: przewrocenie liczy sie jako 1", Deto.Count(hasSet("AT_PRONE")), 1)
    eq(ctx, I .. "COUNT.FOREIGN", "Count: obcy status nie liczy sie", Deto.Count(hasSet("AT_TEMPO_ATTACKED", "SLOWED")), 0)
    eq(ctx, I .. "COUNT.LEVELS", "Count: I..V jednej rodziny = 1", Deto.Count(hasSet("AT_BURNING_I", "AT_BURNING_III", "AT_BURNING_V")), 1)
    eq(ctx, I .. "COUNT.REMOVED", "Count: usuniete Spowolnienie/Odsloniecie nie licza sie", Deto.Count(hasSet("AT_" .. "EXPOSED", "AT_" .. "SLOWED_I")), 0)
    eq(ctx, I .. "COUNT.DOT_ONLY", "Count(DOT_GROUPS): tylko DoT-y", Deto.Count(hasSet("AT_BLEEDING_IV", "AT_PRONE", "AT_BANE_II"), Deto.DOT_GROUPS), 1)
    eq(ctx, I .. "COUNT.EMPTYGROUPS", "Count(pusta lista grup)", Deto.Count(function() return true end, {}), 0)
    -- gotowosc: 3 rozne DoT-y; I/II dowolnie; reszta debuffow nie pomaga
    eq(ctx, I .. "READY.2DOT", "2 DoT-y + przewrocenie: nie gotowy", Deto.Ready(hasSet("AT_BLEEDING_II", "AT_POISONED_V", "AT_PRONE")), false)
    eq(ctx, I .. "READY.BANE", "pakiet 2: 2 DoT-y + Zguba: NIE gotowy (Zguba poza progiem)", Deto.Ready(hasSet("AT_BLEEDING_II", "AT_POISONED_V", "AT_BANE_I")), false)
    eq(ctx, I .. "READY.MAIMED", "2 DoT-y + Okaleczenie: nie gotowy", Deto.Ready(hasSet("AT_BLEEDING_II", "AT_POISONED_V", "AT_MAIMED")), false)
    eq(ctx, I .. "READY.NEWFAM", "Krwawienie + Korozja + Porazenie: gotowy", Deto.Ready(hasSet("AT_BLEEDING_I", "AT_CORROSION_III", "AT_SHOCK_V")), true)
    eq(ctx, I .. "READY.BANE_DUP", "Zguba I+II + 1 DoT: nie gotowy", Deto.Ready(hasSet("AT_BANE_I", "AT_BANE_II", "AT_BURNING_I")), false)
    eq(ctx, I .. "READYGROUPS", "pakiet 2: grupy gotowosci = 5 DoT (bez Zguby)", #Deto.READY_GROUPS, 5)
    eq(ctx, I .. "READY.3DOT_I", "3 DoT-y poziomu I: gotowy", Deto.Ready(hasSet("AT_BLEEDING_I", "AT_POISONED_I", "AT_BURNING_I")), true)
    eq(ctx, I .. "READY.3DOT_II", "3 DoT-y poziomu II: gotowy", Deto.Ready(hasSet("AT_BLEEDING_II", "AT_POISONED_II", "AT_BURNING_II")), true)
    eq(ctx, I .. "READY.MIX", "mieszane I/II: gotowy", Deto.Ready(hasSet("AT_BLEEDING_II", "AT_POISONED_I", "AT_BURNING_II")), true)
    eq(ctx, I .. "READY.DUP", "dwie rangi jednej rodziny to 1 DoT", Deto.Ready(hasSet("AT_BLEEDING_I", "AT_BLEEDING_II", "AT_POISONED_I")), false)
    eq(ctx, I .. "READY.EMPTY", "pusty cel: nie gotowy", Deto.Ready(hasSet()), false)
    -- gotowosc z kazdej kombinacji poziomow trzech rodzin DoT (5 x 5 x 5)
    local bad = {}
    for a = 1, 5 do for b = 1, 5 do for c = 1, 5 do
        local g = Deto.DOT_GROUPS
        local picks = {g[1][a], g[2][b], g[3][c]}
        if not Deto.Ready(hasSet(table.unpack(picks))) then bad[#bad + 1] = table.concat(picks, "+") end
    end end end
    ctx:Check(I .. "READY.GRID", "125 kombinacji poziomow trzech rodzin DoT: zawsze gotowy", #bad == 0, "brak", table.concat(bad, " | "))
    -- plan ciosu: bez limitu (BV2 B6), brzegi
    eq(ctx, I .. "HIT.NOLIMIT", "limit ciosu wylaczony", Deto.LIMIT, nil)
    local h0, hneg, hnil, hstr, h1, h7, h8, h50 = Deto.PlanHit(0), Deto.PlanHit(-3), Deto.PlanHit(nil), Deto.PlanHit("4"), Deto.PlanHit(1), Deto.PlanHit(#Deto.DMG), Deto.PlanHit(#Deto.DMG + 1), Deto.PlanHit(50)
    eq(ctx, I .. "HIT.0", "0 debuffow: bez obrazen", s(h0.count) .. "/" .. s(h0.dmg) .. "/" .. s(h0.over), "0/nil/false")
    eq(ctx, I .. "HIT.NEG", "ujemna liczba = 0", s(hneg.count) .. "/" .. s(hneg.dmg), "0/nil")
    eq(ctx, I .. "HIT.NIL", "nil = 0", s(hnil.count) .. "/" .. s(hnil.dmg), "0/nil")
    eq(ctx, I .. "HIT.STR", "napis \"4\" = 4", s(hstr.count) .. "/" .. s(hstr.dmg), "4/AT_DETO_D10_4")
    eq(ctx, I .. "HIT.1", "1 debuff = 2k10 (status _1)", h1.dmg, "AT_DETO_D10_1")
    eq(ctx, I .. "HIT.MAXOK", "maksimum statusow: bez 'over'", s(h7.dmg) .. "/" .. s(h7.over), "AT_DETO_D10_7/false")
    eq(ctx, I .. "HIT.OVER", "maksimum + 1: ostatni status i znacznik over", s(h8.dmg) .. "/" .. s(h8.over) .. "/" .. s(h8.count), "AT_DETO_D10_7/true/8")
    eq(ctx, I .. "HIT.50", "50 debuffow: nadal ostatni status, count bez limitu", s(h50.dmg) .. "/" .. s(h50.count), "AT_DETO_D10_7/50")
    ctx:Check(I .. "HIT.COVERS", "statusow obrazen >= liczba grup (over niemozliwe z obecnych debuffow)", #Deto.DMG >= nGroups, ">= " .. nGroups, s(#Deto.DMG))
    local mono = true
    for n = 1, #Deto.DMG do if Deto.PlanHit(n).dmg ~= "AT_" .. "DETO_D10_" .. n then mono = false end end
    ctx:Check(I .. "HIT.NAMES", "status obrazen _k dla k debuffow (1..7)", mono, "tak", s(mono))
    -- okno zwrotu za zabojstwo (3 Tricki)
    local rec = {target = "x", t = 1000}
    eq(ctx, I .. "KILL.EDGE", "zabojstwo dokladnie na koncu okna: zwrot", Deto.KillRefund(rec, "x", 1000 + Deto.KILL_MS), true)
    eq(ctx, I .. "KILL.LATE", "1 ms po oknie: brak", Deto.KillRefund(rec, "x", 1000 + Deto.KILL_MS + 1), false)
    eq(ctx, I .. "KILL.SAME", "w tej samej chwili", Deto.KillRefund(rec, "x", 1000), true)
    eq(ctx, I .. "KILL.OTHER", "inny cel w oknie: brak", Deto.KillRefund(rec, "y", 1500), false)
    eq(ctx, I .. "KILL.NOREC", "brak ciosu (rec nil): brak", Deto.KillRefund(nil, "x", 1500), false)
    eq(ctx, I .. "KILL.WINDOW", "okno zabojstwa = 3 s", Deto.KILL_MS, 3000)
    -- odczyt tur (dwie drogi) i plan tikow
    local pt = {
        {"BOTH_NIL", nil, nil, nil, "brak odczytu"}, {"BOTH_NEG", -1, -1, nil, "brak odczytu"}, {"ONLY_ENT", nil, 3, 3, "tylko Ext.Entity"},
        {"ONLY_OSI", 2, nil, 2, "tylko Osiris"}, {"OSI_NEG", -1, 4, 4, "tylko Ext.Entity"}, {"ENT_NEG", 4, -1, 4, "tylko Osiris"},
        {"SAME0", 0, 0, 0, "zgodne"}, {"SAME", 2, 2, 2, "zgodne"}, {"DIFF_LOW_OSI", 2, 3, 2, "rozbieznosc"}, {"DIFF_LOW_ENT", 3, 2, 2, "rozbieznosc"},
        {"ZERO_VS", 0, 4, 0, "rozbieznosc"}, {"STR", "2", "2", 2, "zgodne"},
    }
    for _, c in ipairs(pt) do
        local t, note = Deto.PickTurns(c[2], c[3])
        ctx:Check(I .. "TURNS." .. c[1], "PickTurns(" .. s(c[2]) .. ", " .. s(c[3]) .. ")", t == c[4] and tostring(note):find(c[5], 1, true) ~= nil,
            s(c[4]) .. " / " .. c[5], s(t) .. " / " .. s(note))
    end
    eq(ctx, I .. "TICKS.NIL", "PlanTicks(nil) = pusty", #Deto.PlanTicks(nil), 0)
    eq(ctx, I .. "TICKS.EMPTY", "PlanTicks({}) = pusty", #Deto.PlanTicks({}), 0)
    eq(ctx, I .. "TICKS.ZERO", "0 tur: pominiety", #Deto.PlanTicks({{"AT_BLEEDING_I", 0}}), 0)
    eq(ctx, I .. "TICKS.NEG", "ujemne tury: pominiete", #Deto.PlanTicks({{"AT_POISONED_I", -2}}), 0)
    eq(ctx, I .. "TICKS.FOREIGN", "status spoza DoT: pominiety", #Deto.PlanTicks({{"AT_BANE_II", 3}, {"AT_PRONE", 2}, {"AT_" .. "EXPOSED", 2}}), 0)
    local t1 = Deto.PlanTicks({{"AT_BLEEDING_V", 4}})[1]
    eq(ctx, I .. "TICKS.EDGE20", "V x 4 tury = 20 kosci, bez przyciecia", s(t1.status) .. "/" .. s(t1.dice) .. "/" .. s(t1.capped), "AT_DETO_TICK_BLEED_20/20/false")
    local t2 = Deto.PlanTicks({{"AT_BLEEDING_V", 5}})[1]
    eq(ctx, I .. "TICKS.CAP_V", "V x 5 tur = przyciete do 20", s(t2.status) .. "/" .. s(t2.capped), "AT_DETO_TICK_BLEED_20/true")
    local t3 = Deto.PlanTicks({{"AT_BURNING_IV", 3}})[1]
    eq(ctx, I .. "TICKS.IV", "IV x 3 tury = 12 kosci", s(t3.status) .. "/" .. s(t3.capped), "AT_DETO_TICK_BURN_12/false")
    local t4 = Deto.PlanTicks({{"AT_POISONED_III", 2}})[1]
    eq(ctx, I .. "TICKS.III", "III x 2 tury = 6 kosci", s(t4.dice) .. "/" .. s(t4.capped) .. "/" .. s(t4.turns), "6/false/2")
    local t5 = Deto.PlanTicks({{"AT_POISONED_II", "3"}})[1]
    eq(ctx, I .. "TICKS.STR", "tury jako napis \"3\"", s(t5.status), "AT_DETO_TICK_POISON_6")
    -- sortowanie i rozne rodziny
    local plan = Deto.PlanTicks({{"AT_POISONED_I", 1}, {"AT_BLEEDING_I", 2}, {"AT_BURNING_I", 3}})
    local names = {}
    for _, p in ipairs(plan) do names[#names + 1] = p.status end
    eq(ctx, I .. "TICKS.SORT", "wynik posortowany po statusie", table.concat(names, ","), "AT_DETO_TICK_BLEED_2,AT_DETO_TICK_BURN_3,AT_DETO_TICK_POISON_1")
    -- TICK_OFFSET: zmiana przesuwa liczbe tur (przywracana)
    local oldOff = Deto.TICK_OFFSET
    Deto.TICK_OFFSET = 1
    local okOff, resOff = pcall(function() return Deto.PlanTicks({{"AT_BLEEDING_I", 0}, {"AT_BURNING_I", 1}}) end)
    Deto.TICK_OFFSET = oldOff
    eq(ctx, I .. "TICKS.OFFSET", "TICK_OFFSET = 1: 0 tur -> 1 kosc (BLEED_1), 1 tura -> 2 kosci (BURN_2)", okOff and (#resOff .. ":" .. resOff[1].dice .. "," .. resOff[2].dice) or "blad", "2:1,2")
    eq(ctx, I .. "TICKS.OFFSET_RESTORED", "TICK_OFFSET przywrocony", Deto.TICK_OFFSET, oldOff)
    -- tabela DoT = rejestr (kosci i typ obrazen)
    local bad = {}
    for _, f in ipairs(R.debuffFamilies) do
        local fam0 = nil
        for i, st in ipairs(f.poziomy or {}) do
            local a = Deto.DOTS[st]
            if f.dot then
                local wantDice = (f.id == "CORROSION") and R.balance.DOT_DICE_CORROSION[i] or i   -- Korozja: lista DOT_DICE_CORROSION (5A)
                if a == nil or a.dice ~= wantDice or a.type ~= f.dot.typ or (fam0 and a.fam ~= fam0) then bad[#bad + 1] = st end
                fam0 = a and a.fam
            elseif a ~= nil then bad[#bad + 1] = st .. "(nie-DoT)" end
        end
    end
    ctx:Check(I .. "DOTS.REGISTRY", "tabela DOTS = rodziny DoT z rejestru (kosc = poziom, typ)", #bad == 0, "brak", table.concat(bad, ","))
    eq(ctx, I .. "DOTS.N", "25 statusow DoT (5 rodzin x I-V; pakiet 2)", #sortedKeys(Deto.DOTS), 25)
    eq(ctx, I .. "TICK_MAX", "TICK_MAX = V x 4 tury", Deto.TICK_MAX, 20)
    eq(ctx, I .. "TICKSTATUS", "TickStatus(BURN, 3)", Deto.TickStatus("BURN", 3), "AT_DETO_TICK_BURN_3")
    done()
end})

-- ================================================================ Rozszczepiony: doplaty, bramki, przeniesienie debuffa
T.Add("state", {id = "ST.EXTRA.SPLIT", name = "Rozszczepiony: doplaty z balansu, progi, nasycenie, przeniesienie debuffa (brzegi)", layer = "L2", run = function(ctx, done)
    local I = "ST.EXTRA.SPLIT."
    local HC = B.SPLIT_HOP_COSTS
    local NT = #HC   -- liczba celow = liczba doplat
    local function cumv(n) local x = 0 for i = 1, math.min(tonumber(n) or 0, NT) do x = x + HC[i] end return x end
    eq(ctx, I .. "COSTS", "doplaty za kolejne cele = balans SPLIT_HOP_COSTS", table.concat(Split.COSTS, ","), table.concat(HC, ","))
    eq(ctx, I .. "MAX", "maksimum celow = liczba doplat z balansu", Split.MAX_TARGETS, NT)
    local hc = {{nil, 0}, {-1, 0}, {0, 0}, {NT + 1, 0}, {100, 0}}
    for i = 1, NT do hc[#hc + 1] = {i, HC[i]} end
    for _, c in ipairs(hc) do eq(ctx, I .. "HOP." .. s(c[1]), "HopCost(" .. s(c[1]) .. ")", Split.HopCost(c[1]), c[2]) end
    local cum = {{nil, 0}, {-3, 0}, {0, 0}, {NT + 1, cumv(NT)}, {100, cumv(NT)}}
    for i = 1, NT do cum[#cum + 1] = {i, cumv(i)} end
    for _, c in ipairs(cum) do eq(ctx, I .. "CUM." .. s(c[1]), "CumCost(" .. s(c[1]) .. ")", Split.CumCost(c[1]), c[2]) end
    local sum = 0
    for _, c in ipairs(Split.COSTS) do sum = sum + c end
    eq(ctx, I .. "SUM", "suma doplat = CumCost(MAX)", Split.CumCost(NT), sum)
    -- bramki w danych: 4 progi, rosnace (nie malejace), pierwszy = doplata za cel 2
    local gts = Split.Gates()
    local mono, tgt, wantG = true, {}, {}
    for i, g in ipairs(gts) do
        tgt[#tgt + 1] = g.target .. ":" .. g.need
        if i > 1 and g.need < gts[i - 1].need then mono = false end
    end
    for t = 2, NT do wantG[#wantG + 1] = t .. ":" .. cumv(t) end
    eq(ctx, I .. "GATES", "progi dla celow 2..MAX = sumy doplat", table.concat(tgt, ","), table.concat(wantG, ","))
    ctx:Check(I .. "GATES.MONO", "progi nie malejace", mono, "tak", s(mono))
    -- CanContinue
    local cc = {{NT, 99, false}, {NT + 1, 99, false}, {0, cumv(1) + 1, true}}
    for n = 1, NT - 1 do
        cc[#cc + 1] = {n, cumv(n + 1), true}
        if cumv(n + 1) > 0 then cc[#cc + 1] = {n, cumv(n + 1) - 1, false} end
    end
    if cumv(2) > 0 then cc[#cc + 1] = {1, nil, false} end
    cc[#cc + 1] = {1, tostring(cumv(2)), true}
    for _, c in ipairs(cc) do
        local ok, why = Split.CanContinue(c[1], c[2])
        eq(ctx, I .. ("CAN.%s.%s"):format(s(c[1]), s(c[2])), ("CanContinue(%s, %s)"):format(s(c[1]), s(c[2])), ok, c[3])
    end
    eq(ctx, I .. "WHY.MAX", "MAX celow: powod max", select(2, Split.CanContinue(NT, 50)), "max")
    eq(ctx, I .. "WHY.TRICKS", "brak Trickow: powod no_tricks", select(2, Split.CanContinue(1, cumv(2) - 1)), "no_tricks")
    eq(ctx, I .. "WHY.OK", "ok: brak powodu", select(2, Split.CanContinue(1, cumv(NT))), nil)
    -- MaxTargetsFor: nie maleje z pula, w [1, 5]
    local prev, bad = 1, {}
    for t = 0, cumv(NT) + 7 do
        local m = Split.MaxTargetsFor(t)
        if m < prev or m < 1 or m > NT then bad[#bad + 1] = t end
        prev = m
    end
    ctx:Check(I .. "MAXFOR.MONO", "MaxTargetsFor(0..suma+7): nie maleje, w [1,MAX]", #bad == 0, "brak", table.concat(bad, ","))
    eq(ctx, I .. "MAXFOR.NIL", "MaxTargetsFor(nil) = 1", Split.MaxTargetsFor(nil), 1)
    eq(ctx, I .. "MAXFOR.NEG", "MaxTargetsFor(-5) = 1", Split.MaxTargetsFor(-5), 1)
    eq(ctx, I .. "MAXFOR.POOL", "pula = suma doplat: MAX celow", Split.MaxTargetsFor(cumv(NT)), NT)
    eq(ctx, I .. "MAXFOR.POOL2", "pula tuz pod progiem 3. celu = 2 cele", Split.MaxTargetsFor(cumv(3) - 1), 2)
    -- przeniesienie debuffa z 1. celu: priorytet BLEEDING > POISONED > BURNING > BANE > EXPOSED, Okulawienie nigdy
    local function carry(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return Split.CarryFamily(R.debuffFamilies, function(x) return t[x] == true end) end
    eq(ctx, I .. "CARRY.NONE", "cel bez debuffow", carry(), nil)
    eq(ctx, I .. "CARRY.REMOVED", "usuniete Spowolnienie/Odsloniecie nie sa przenoszone", carry("AT_" .. "SLOWED_I", "AT_" .. "EXPOSED"), nil)
    eq(ctx, I .. "CARRY.PRONE", "przewrocenie nie jest przenoszone", carry("AT_PRONE"), nil)
    eq(ctx, I .. "CARRY.II_ONLY", "tylko II tej rodziny", carry("AT_POISONED_II"), "POISONED")
    eq(ctx, I .. "CARRY.V_ONLY", "tylko V tej rodziny", carry("AT_BURNING_V"), "BURNING")
    eq(ctx, I .. "CARRY.PRIO12", "Krwawienie > Zatrucie", carry("AT_POISONED_I", "AT_BLEEDING_II"), "BLEEDING")
    eq(ctx, I .. "CARRY.PRIO23", "Zatrucie > Rozzarzenie", carry("AT_BURNING_I", "AT_POISONED_III"), "POISONED")
    eq(ctx, I .. "CARRY.PRIO_ALL", "wszystko naraz: Krwawienie", carry("AT_BANE_I", "AT_BURNING_I", "AT_POISONED_I", "AT_BLEEDING_IV"), "BLEEDING")
    eq(ctx, I .. "CARRY.BANE", "Zguba jest przenoszona (najnizszy priorytet)", carry("AT_BANE_II", "AT_PRONE"), "BANE")
    eq(ctx, I .. "CARRY.NILFAMS", "fams nil", Split.CarryFamily(nil, function() return true end), nil)
    -- pakiet rzutu
    eq(ctx, I .. "PACK.1", "cel 1: bez debuffu (zad. 2: bez Okulawienia)", table.concat(Split.PackFor(1, "BLEEDING"), ","), "")
    eq(ctx, I .. "PACK.0", "indeks 0: bez debuffu", table.concat(Split.PackFor(0, "BLEEDING"), ","), "")
    eq(ctx, I .. "PACK.2", "skok: przeniesiony debuff", table.concat(Split.PackFor(2, "BLEEDING"), ","), "BLEEDING")
    eq(ctx, I .. "PACK.2NIL", "skok bez przenoszenia: pusty", table.concat(Split.PackFor(2, nil), ","), "")
    eq(ctx, I .. "PACK.5", "5. cel", table.concat(Split.PackFor(5, "POISONED"), ","), "POISONED")
    ctx:Check(I .. "PACK.NO_SLOW", "Okulawienie usuniete z Rozszczepionego", Split.SLOW == nil, "nil", s(Split.SLOW))
    -- statusy obrazen skoku; tryb off
    eq(ctx, I .. "HOPDMG.HIT", "skok bez krytyka", table.concat(Split.HopStatuses(false), ","), "AT_SPLIT_DMG")
    eq(ctx, I .. "HOPDMG.CRIT", "skok z krytykiem", table.concat(Split.HopStatuses(true), ","), "AT_SPLIT_DMG_CRIT")
    eq(ctx, I .. "HOPDMG.NIL", "crit nil = bez krytyka", table.concat(Split.HopStatuses(nil), ","), "AT_SPLIT_DMG")
    local oldMode = Split.DMG_MODE
    Split.DMG_MODE = "off"
    local okOff, off = pcall(function() return #Split.HopStatuses(true) + #Split.HopStatuses(false) end)
    Split.DMG_MODE = oldMode
    eq(ctx, I .. "HOPDMG.OFF", "tryb off: brak statusow", okOff and off or "blad", 0)
    eq(ctx, I .. "HOPDMG.RESTORED", "tryb przywrocony", Split.DMG_MODE, oldMode)
    -- skoki: kazdy skok na cele 2..5 = osobny spell, razem z HOP_SPELLS w rejestrze jako wewnetrzne
    eq(ctx, I .. "HOPS.N", "skokow na cele 2..5 = 4", #K.SplitHops(), Split.MAX_TARGETS - 1)
    local notInternal = {}
    for _, h in ipairs(K.SplitHops()) do
        if not (R.spells[h] and R.spells[h].wewnetrzny) then notInternal[#notInternal + 1] = h end
    end
    ctx:Check(I .. "HOPS.INTERNAL", "skoki sa spellami wewnetrznymi (nie budujacymi Show)", #notInternal == 0, "brak", table.concat(notInternal, ","))
    eq(ctx, I .. "HOPS.CLASS", "skok klasyfikowany jako wewnetrzny", TC.Classify("AT_Split_Hop4").kind, "internal")
    -- debuffy Okulawienia w Remaining: wlasnosci (granica promienia)
    local P = {0, 0, 0}
    local left = Split.Remaining(P, {{g = "in", x = B.SPLIT_HOP_RADIUS, y = 0, z = 0, enemy = true}, {g = "out", x = B.SPLIT_HOP_RADIUS + 0.01, y = 0, z = 0, enemy = true}}, {}, Split.HOP_RADIUS)
    eq(ctx, I .. "REM.RADIUS", "wrog na granicy promienia (HOP_RADIUS): jest, +0.01 m: brak", #left .. ":" .. (left[1] and left[1].g or "-"), "1:in")
    local left2 = Split.Remaining(P, {{g = "self", x = 0, y = 0, z = 0, enemy = true}, {g = "dead", x = 1, y = 0, z = 0, enemy = true, dead = true},
        {g = "ally", x = 1, y = 0, z = 0, enemy = false}, {g = "nopos", enemy = true}}, {})
    eq(ctx, I .. "REM.FILTER", "pomija: sam cel, martwych, sojusznikow, bez pozycji", #left2, 0)
    local left3 = Split.Remaining(P, nil, nil)
    eq(ctx, I .. "REM.NILS", "cands nil / visited nil", #left3, 0)
    done()
end})

-- ================================================================ Tarcza ze sztuczek: brzegi i niezmienniki
T.Add("state", {id = "ST.EXTRA.SHIELD", name = "Tarcza: PerTrick/Cap/DetectSpent/Reconcile/Plan/EndPlan (brzegi) i niezmienniki limitu", layer = "L2", run = function(ctx, done)
    local I = "ST.EXTRA.SHIELD."
    local pt = {{nil, nil}, {0, 0}, {-3, 1}, {3, 2}, {"2", "1"}, {1, 0}, {-1, 2}, {5, -2}}
    for _, c in ipairs(pt) do
        local expected = math.max(Shield.PER_TRICK_MIN, (tonumber(c[1]) or 0) + (tonumber(c[2]) or 0))
        eq(ctx, I .. ("PER.%s.%s"):format(s(c[1]), s(c[2])), ("PerTrick(%s, %s)"):format(s(c[1]), s(c[2])), Shield.PerTrick(c[1], c[2]), expected)
    end
    for _, c in ipairs({{nil}, {-1}, {0}, {1}, {20}, {"10"}}) do
        local level = math.max(0, tonumber(c[1]) or 0)
        eq(ctx, I .. ("CAP.%s"):format(s(c[1])), ("Cap(%s)"):format(s(c[1])), Shield.Cap(c[1]), level * B.SHIELD_CAP_PER_LEVEL)
        eq(ctx, I .. ("CURTAIN_AMOUNT.%s"):format(s(c[1])), ("CurtainAmount(%s)"):format(s(c[1])), Shield.CurtainAmount(c[1]), level * B.CURTAIN_ACTIVE_PER_LEVEL)
    end
    eq(ctx, I .. "CAP.RATIO", "limit Tarczy i PW Kurtyny z balans.json", Shield.CAP_PER_LEVEL .. "/" .. Shield.CURTAIN_PER_LEVEL,
        R.balance.SHIELD_CAP_PER_LEVEL .. "/" .. R.balance.CURTAIN_ACTIVE_PER_LEVEL)
    -- DetectSpent
    local ds = {
        {"NIL_PREV", nil, 8, 5, 8, 0}, {"NIL_NOW", 5, 8, nil, 8, 0}, {"SAME", 5, 8, 5, 8, 0}, {"GAIN", 5, 8, 6, 8, 0}, {"SPEND", 5, 8, 3, 8, 2},
        {"ZERO", 8, 8, 0, 8, 8}, {"MAX_DROP", 8, 8, 5, 6, 1}, {"MAX_DROP_ALL", 8, 8, 5, 3, 0}, {"NO_MAX", 5, nil, 3, nil, 2},
        {"MAX_UP", 4, 6, 3, 8, 1}, {"FRACTION", 5, 8, 3.4, 8, 2},
    }
    for _, c in ipairs(ds) do eq(ctx, I .. "SPENT." .. c[1], c[1] .. ": DetectSpent", Shield.DetectSpent(c[2], c[3], c[4], c[5]), c[6]) end
    -- Reconcile (polityki), brzegi
    local rc = {
        {"NIL", nil, nil, 5, nil, 0}, {"CLAMP", 5, nil, 3, nil, 3}, {"INCREASE", 5, 10, 12, "shield_last", 5}, {"ALL_ABSORBED_LAST", 5, 10, 0, "shield_last", 0},
        {"OTHER_FIRST", 3, 10, 8, "shield_last", 3}, {"SHIELD_FIRST", 3, 10, 8, "shield_first", 1}, {"SHIELD_FIRST_OVER", 5, 10, 0, "shield_first", 0},
        {"POLICY_ALL", 3, 10, 8, "all", 3}, {"NEG_CUR", 5, 10, -4, "shield_last", 0}, {"NEG_MINE", -2, 10, 10, "shield_last", 0},
        {"NO_LAST", 4, nil, 4, "shield_last", 4},
    }
    for _, c in ipairs(rc) do eq(ctx, I .. "REC." .. c[1], c[1] .. ": Reconcile", Shield.Reconcile(c[2], c[3], c[4], c[5]), c[6]) end
    -- Plan
    local base = {temp = 0, maxTemp = 0, per = 4, cap = 12, backend = "health"}
    local function mk(over) local t = {} for k, v in pairs(base) do t[k] = v end for k, v in pairs(over or {}) do t[k] = v end return t end
    local p0 = Shield.Plan({}, 0, mk())
    eq(ctx, I .. "PLAN.0", "wydano 0: bez zmian", p0.reason .. "/" .. p0.add, "none/0")
    eq(ctx, I .. "PLAN.NEG", "wydano ujemnie: bez zmian", Shield.Plan({}, -4, mk()).reason, "none")
    eq(ctx, I .. "PLAN.NIL", "wydano nil: bez zmian", Shield.Plan({}, nil, mk()).reason, "none")
    eq(ctx, I .. "PLAN.STNIL", "stan nil: dziala", Shield.Plan(nil, 1, mk()).add, 4)
    local p1 = Shield.Plan({}, 1, mk())
    eq(ctx, I .. "PLAN.1", "1 Trick: +4, pula i max rosna", s(p1.add) .. "/" .. s(p1.newTemp) .. "/" .. s(p1.newMax), "4/4/4")
    local p3 = Shield.Plan({}, 5, mk())
    eq(ctx, I .. "PLAN.CAPPED_PARTIAL", "5 Trickow za 4 przy limicie 12: tylko 12", s(p3.add) .. "/" .. s(p3.st.granted) .. "/" .. s(p3.reason), "12/12/applied")
    local full = Shield.Plan({granted = 12, mine = 12, lastTemp = 12, maxAdd = 12}, 1, mk({temp = 12, maxTemp = 12}))
    eq(ctx, I .. "PLAN.FULL", "limit wyczerpany: capped, bez dodania", full.reason .. "/" .. full.add .. "/" .. full.newTemp, "capped/0/12")
    local over = Shield.Plan({granted = 20, mine = 0, lastTemp = 0, maxAdd = 0}, 1, mk())
    eq(ctx, I .. "PLAN.OVERGRANT", "nadane ponad limit (limit spadl): capped", over.reason .. "/" .. over.add, "capped/0")
    eq(ctx, I .. "PLAN.CAP_NIL", "brak limitu (cap nil) = 0 miejsca", Shield.Plan({}, 1, mk({cap = false})).reason, "capped")
    -- obrazenia nie zwalniaja limitu: granted tylko rosnie
    local a = Shield.Plan({}, 3, mk())                                  -- +12
    local b = Shield.Plan(a.st, 1, mk({temp = 0, maxTemp = a.newMax}))   -- cala Tarcza zniszczona; nadal limit
    eq(ctx, I .. "PLAN.DAMAGE_KEEPS_CAP", "po zniszczeniu Tarczy limit nie wraca", b.reason .. "/" .. b.add .. "/" .. b.st.granted, "capped/0/12")
    -- cudze temp HP: Tarcza dokladaja sie, nie zastepuje
    local c = Shield.Plan({}, 1, mk({temp = 10, maxTemp = 10}))
    eq(ctx, I .. "PLAN.FOREIGN", "cudze 10 temp HP + 4: pula 14, w Tarczy 4", s(c.newTemp) .. "/" .. s(c.st.mine) .. "/" .. s(c.newMax), "14/4/14")
    -- koniec walki
    local e1 = Shield.EndPlan(nil, {temp = 7, maxTemp = 7})
    eq(ctx, I .. "END.NILST", "EndPlan(st nil): nic nie usuwa", e1.removed .. "/" .. e1.newTemp, "0/7")
    local e2 = Shield.EndPlan({mine = 4, lastTemp = 14, maxAdd = 4}, {temp = 14, maxTemp = 14, policy = "shield_last"})
    eq(ctx, I .. "END.LAST", "zdejmuje tylko Tarcze: 14 -> 10, max 10", e2.removed .. "/" .. e2.newTemp .. "/" .. e2.newMax, "4/10/10")
    local e3 = Shield.EndPlan({mine = 4, lastTemp = 14, maxAdd = 4}, {temp = 14, maxTemp = 14, policy = "all"})
    eq(ctx, I .. "END.ALL", "polityka all: zdejmuje cala pule", e3.removed .. "/" .. e3.newTemp .. "/" .. e3.newMax, "14/0/10")
    local e4 = Shield.EndPlan({mine = 9, lastTemp = 9, maxAdd = 9}, {temp = 3, maxTemp = 9, policy = "shield_last"})
    ctx:Check(I .. "END.OVER", "Tarcza wiekszej niz pula (obrazenia): zdejmowane <= pula", e4.removed <= 3 and e4.newTemp >= 0 and e4.newMax >= e4.newTemp,
        "removed<=3, newTemp>=0, max>=temp", s(e4.removed) .. "/" .. s(e4.newTemp) .. "/" .. s(e4.newMax))
    eq(ctx, I .. "END.POLICY", "polityka wdrozona = shield_last", Shield.END_POLICY, "shield_last")
    -- niezmienniki dla sekwencji: wydatki i obrazenia z generatora liczb pseudolosowych (deterministyczny LCG)
    local seed = 12345
    local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648 return seed % n end
    local viol = {}
    for run = 1, 20 do
        local st, temp, maxTemp = {}, rnd(6), 0
        local cap, per = Shield.Cap(1 + rnd(5), run % 2 == 0), 1 + rnd(7)
        maxTemp = temp
        local prevGranted = 0
        for step = 1, 25 do
            if rnd(3) == 0 then temp = math.max(0, temp - rnd(9)) end      -- obrazenia
            if rnd(7) == 0 then temp = temp + rnd(5) maxTemp = math.max(maxTemp, temp) end   -- cudze temp HP (podnosza tez max)
            local res = Shield.Plan(st, rnd(4), {temp = temp, maxTemp = maxTemp, per = per, cap = cap, backend = "health"})
            st, temp, maxTemp = res.st, res.newTemp, res.newMax
            if st.granted > cap or st.granted < prevGranted or temp < 0 or st.mine > temp or st.mine < 0 or maxTemp < temp then
                viol[#viol + 1] = ("run%d/step%d granted=%s cap=%s mine=%s temp=%s"):format(run, step, s(st.granted), s(cap), s(st.mine), s(temp))
                break
            end
            prevGranted = st.granted
        end
        local e = Shield.EndPlan(st, {temp = temp, maxTemp = maxTemp, policy = "shield_last"})
        if e.newTemp < 0 or e.removed < 0 or e.removed > temp or e.newMax < e.newTemp then viol[#viol + 1] = "end" .. run end
    end
    ctx:Check(I .. "INVARIANTS", "20 sekwencji x 25 krokow: nadane <= limit, nie maleje, Tarcza <= pula, pula >= 0", #viol == 0, "brak", table.concat(viol, " | "))
    done()
end})

-- ================================================================ Rzut k20 lekkich debuffow (brzegi, zuzycie RNG, pakiety)
T.Add("state", {id = "ST.EXTRA.DROLL", name = "Rzut k20: granice DC, zuzycie RNG, rodzaje elementow, pakiety i stale", layer = "L2", run = function(ctx, done)
    local I = "ST.EXTRA.DROLL."
    local calls
    local function counter(v) calls = 0 return function() calls = calls + 1 return v end end
    -- stale z balans.json (K20_DEBUFF_DC, CUP_*); kosc k20
    local DC, VDC = B.K20_DEBUFF_DC, B.K20_VOLLEY_DC
    local A, AB, UP, RS, MX = B.CUP_ADD_TURNS, B.CUP_ADD_TURNS_BIS, B.CUP_LEVEL_UP_TURNS, B.CUP_RESET_TURNS, B.CUP_MAX_TURNS
    eq(ctx, I .. "DC", "sukces od K20_DEBUFF_DC", DR.DC, DC)
    eq(ctx, I .. "DIE", "kosc k20", DR.DIE, 20)
    eq(ctx, I .. "CUP", "kubek: ADD/UP/RESET/MAX", DR.ADD .. "/" .. DR.CUP_UP .. "/" .. DR.CUP_RESET .. "/" .. DR.CUP_MAX, A .. "/" .. UP .. "/" .. RS .. "/" .. MX)
    -- Roll: liczba wywolan RNG i granice
    local r1 = DR.Roll({rng = counter(10)})
    eq(ctx, I .. "ROLL.ADV_CALLS", "z ulatwieniem: 2 wywolania RNG", calls, 2)
    eq(ctx, I .. "ROLL.ADV_B", "z ulatwieniem: oba k20 zapisane", s(r1.a) .. "/" .. s(r1.b) .. "/" .. s(r1.kept), "10/10/10")
    local r2 = DR.Roll({rng = counter(10), advantage = false})
    eq(ctx, I .. "ROLL.NOADV_CALLS", "bez ulatwienia: 1 wywolanie RNG", calls, 1)
    eq(ctx, I .. "ROLL.NOADV_B", "bez ulatwienia: brak drugiego k20", s(r2.b) .. "/" .. s(r2.kept), "nil/10")
    local r3 = DR.Roll({rng = function(lo, hi) return hi end, dc = 1})
    eq(ctx, I .. "ROLL.RANGE", "RNG dostaje zakres 1..20", s(r3.a), 20)
    local lo
    DR.Roll({rng = function(a, b) lo = a .. "-" .. b return 1 end})
    eq(ctx, I .. "ROLL.ARGS", "argumenty RNG", lo, "1-20")
    eq(ctx, I .. "ROLL.DC1", "dc 1: zawsze sukces", DR.Roll({rng = counter(1), dc = 1}).ok, true)
    eq(ctx, I .. "ROLL.DC21", "dc 21: nigdy sukces (nawet 20)", DR.Roll({rng = counter(20), dc = 21}).ok, false)
    eq(ctx, I .. "ROLL.DC_EDGE", "kept == dc: sukces", DR.Roll({rng = counter(DC), advantage = false}).ok, true)
    eq(ctx, I .. "ROLL.DC_BELOW", "kept == dc - 1: porazka", DR.Roll({rng = counter(DC - 1), advantage = false}).ok, false)
    local seq = {3, 18}
    local i = 0
    local r4 = DR.Roll({rng = function() i = i + 1 return seq[i] end})
    eq(ctx, I .. "ROLL.KEEP_MAX", "ulatwienie bierze wyzszy (3, 18 -> 18)", r4.kept, 18)
    seq, i = {18, 3}, 0
    local r5 = DR.Roll({rng = function() i = i + 1 return seq[i] end})
    eq(ctx, I .. "ROLL.KEEP_MAX2", "ulatwienie bierze wyzszy (18, 3 -> 18)", r5.kept, 18)
    eq(ctx, I .. "ROLL.NIL_OPTS", "Roll() bez opcji (wymuszone k20)", (function()
        DR.ForceRolls({20, 1})
        local r = DR.Roll()
        local left = DR.ForcedLeft()
        DR.ForceRolls(nil)
        return s(r.kept) .. "/" .. s(left)
    end)(), "20/0")
    -- wymuszone k20: przycinanie i kolejnosc (kolejka do zdjecia)
    DR.ForceRolls({0, 99, 7.9})
    eq(ctx, I .. "FORCE.LEFT", "ForceRolls: 3 w kolejce", DR.ForcedLeft(), 3)
    local fa, fb, fc = DR.Roll({advantage = false}).a, DR.Roll({advantage = false}).a, DR.Roll({advantage = false}).a
    DR.ForceRolls(nil)
    eq(ctx, I .. "FORCE.CLAMP", "ForceRolls przycina do 1..20 i obcina ulamki (0, 99, 7.9 -> 1, 20, 7)", fa .. "," .. fb .. "," .. fc, "1,20,7")
    eq(ctx, I .. "FORCE.CLEARED", "ForceRolls(nil) czysci kolejke", DR.ForcedLeft(), 0)
    -- ShowStatus / Describe
    local ss = {{true, DC, "nil"}, {true, 20, "nil"}, {false, 1, "AT_DROLL_FAIL"}, {false, DC - 1, "AT_DROLL_FAIL"}, {true, VDC, "nil"}}
    for _, c in ipairs(ss) do eq(ctx, I .. "SHOW." .. tostring(c[1]) .. c[2], "ShowStatus(" .. s(c[1]) .. ", " .. c[2] .. ")", s(DR.ShowStatus({ok = c[1], kept = c[2]})), c[3]) end
    eq(ctx, I .. "DESC.NIL", "Describe(nil)", DR.Describe(nil), "bez rzutu")
    eq(ctx, I .. "DESC.ADV", "Describe z ulatwieniem", DR.Describe({a = 3, b = 18, kept = 18, dc = DC, ok = true}), "2 x k20: 3 / 18 -> 18 vs " .. DC .. ": sukces")
    eq(ctx, I .. "DESC.ONE", "Describe bez ulatwienia", DR.Describe({a = 5, kept = 5, dc = DC, ok = false}), "k20: 5 vs " .. DC .. ": porazka")
    -- Decide (kubek): zuzycie RNG i rodzaje
    local F = DR.FAMS
    local function dec(ids, has, opts) return DR.Decide(F, ids, has, opts) end
    local function kinds(res) local k = {} for _, it in ipairs(res.items) do k[#k + 1] = it.id .. ":" .. it.kind .. ":" .. it.level .. "/" .. it.turns end return table.concat(k, ",") end
    local d0 = dec({}, {}, {rng = counter(20)})
    eq(ctx, I .. "D.EMPTY", "pusta lista: bez rzutu i bez RNG", s(d0.rolled) .. "/" .. calls .. "/" .. #d0.apply, "false/0/0")
    local d1 = dec({"NOPE"}, {}, {rng = counter(20)})
    eq(ctx, I .. "D.UNKNOWN", "nieznana rodzina: pominieta, bez RNG", s(d1.rolled) .. "/" .. calls .. "/" .. #d1.items, "false/0/0")
    local d2 = dec({"BLEEDING"}, {}, {rng = counter(20)})
    eq(ctx, I .. "D.ONE", "1 rodzina: 1 rzut (2 wywolania RNG)", s(d2.rolled) .. "/" .. calls, "true/2")
    local d3 = dec({"BLEEDING", "POISONED"}, {}, {rng = counter(20)})
    eq(ctx, I .. "D.PACK", "2 rodziny naraz: nadal 1 rzut", s(d3.rolled) .. "/" .. calls .. "/" .. #d3.apply, "true/2/2")
    local d4 = dec({"BLEEDING"}, {}, {rng = counter(20), advantage = false})
    eq(ctx, I .. "D.NOADV", "bez ulatwienia: 1 wywolanie RNG", s(d4.rolled) .. "/" .. calls, "true/1")
    local d5 = dec({"BLEEDING"}, {}, {rng = counter(1), noRoll = true})
    eq(ctx, I .. "D.NOROLL", "noRoll: bez rzutu, bez RNG, wchodzi", s(d5.rolled) .. "/" .. calls .. "/" .. table.concat(d5.apply, ","), "false/0/AT_BLEEDING_I")
    eq(ctx, I .. "D.NOROLL_NIL", "rzut nil przy noRoll", s(d5.roll), "nil")
    local d6 = dec({"BLEEDING"}, {}, {rng = counter(VDC - 1), advantage = false, dc = VDC})
    eq(ctx, I .. "D.DC10", "dc K20_VOLLEY_DC (strzala Salwy): DC-1 = porazka", s(d6.roll.ok) .. "/" .. #d6.lost, "false/1")
    -- rodzaje elementow (kubek)
    eq(ctx, I .. "K.NEW", "czysty cel: I na CUP_ADD_TURNS tur", kinds(dec({"POISONED"}, {}, {rng = counter(20)})), "POISONED:new:1/" .. A)
    eq(ctx, I .. "K.NEW_BIS", "czysty cel z Bis (add = CUP_ADD_TURNS_BIS): I na tyle tur", kinds(dec({"POISONED"}, {}, {rng = counter(20), add = AB})), "POISONED:new:1/" .. AB)
    eq(ctx, I .. "K.ADD", "I/1 -> I/(1+add)", kinds(dec({"POISONED"}, {POISONED = {level = 1, turns = 1}}, {rng = counter(20)})), "POISONED:add:1/" .. (1 + A))
    eq(ctx, I .. "K.UP", "I na progu skoku -> II/CUP_RESET_TURNS", kinds(dec({"POISONED"}, {POISONED = {level = 1, turns = UP - A}}, {rng = counter(20)})), "POISONED:up:2/" .. RS)
    eq(ctx, I .. "K.UP_BIS", "I przed progiem + Bis -> II/CUP_RESET_TURNS", kinds(dec({"POISONED"}, {POISONED = {level = 1, turns = UP - AB}}, {rng = counter(20), add = AB})), "POISONED:up:2/" .. RS)
    eq(ctx, I .. "K.CAP", "V/MAX -> V/MAX", kinds(dec({"POISONED"}, {POISONED = {level = 5, turns = MX}}, {rng = counter(20)})), "POISONED:cap:5/" .. MX)
    eq(ctx, I .. "K.BANE_CAP", "Zguba II/MAX -> II/MAX (maks.)", kinds(dec({"BANE"}, {BANE = {level = 2, turns = MX}}, {rng = counter(20)})), "BANE:cap:2/" .. MX)
    -- statusy wynikowe
    local ap = dec({"BLEEDING", "POISONED", "BANE"}, {BLEEDING = {level = 2, turns = UP - A}, BANE = {level = 1, turns = 1}}, {rng = counter(20)})
    eq(ctx, I .. "APPLY", "statusy wyniku: Krwawienie II->III, Zatrucie I, Zguba I", table.concat(ap.apply, ","), "AT_BLEEDING_III,AT_POISONED_I,AT_BANE_I")
    local lost = dec({"BLEEDING", "BURNING"}, {}, {rng = counter(1)})
    eq(ctx, I .. "LOST", "porazka: nic nie wchodzi, oba w lost", #lost.apply .. "/" .. table.concat(lost.lost, ","), "0/AT_BLEEDING_I,AT_BURNING_I")
    eq(ctx, I .. "NO_FREE", "brak dawnych FREE_REFRESH / FREE_SURVIVES_FAIL / II_REFRESH_ROLLS",
        s(DR.FREE_REFRESH) .. "/" .. s(DR.FREE_SURVIVES_FAIL) .. "/" .. s(DR.II_REFRESH_ROLLS), "nil/nil/nil")
    -- has bez wpisu rodziny / puste pola
    local hn = dec({"BLEEDING"}, {BLEEDING = {}}, {rng = counter(20)})
    eq(ctx, I .. "HAS_EMPTY", "has[rodzina] = {} jak brak", kinds(hn), "BLEEDING:new:1/" .. A)
    -- pakiety
    local nPack, bad = 0, {}
    for key, ids in pairs(DR.PACKS) do
        nPack = nPack + 1
        for _, id in ipairs(ids) do if F[id] == nil then bad[#bad + 1] = key .. "/" .. id end end
        if (R.debuffRequests[key] or {}).skill ~= "AT_Lacerating" then bad[#bad + 1] = key .. "(nie Rozdanie)" end
        if #ids ~= 1 then bad[#bad + 1] = key .. "(1 rodzina)" end
    end
    ctx:Check(I .. "PACKS", "kazde zadanie: 1 znana rodzina, Rozdanie (Salwa: Volley.lua, zad. 3)", #bad == 0, "brak", table.concat(bad, ","))
    eq(ctx, I .. "PACKS.N", "6 zadan (Rozdanie: 5 DoT + Zguba; Okaleczenie bez zadania Rozdania)", nPack, 6)
    local covered = {}
    for _, ids in pairs(DR.PACKS) do for _, id in ipairs(ids) do covered[id] = true end end
    local unc = {}
    for id, f in pairs(F) do if not covered[id] and not f.poza_prestizem then unc[#unc + 1] = id end end   -- Okaleczenie: AT_MAIM_REQ (Maimed.lua), nie Rozdanie
    ctx:Check(I .. "PACKS.COVER", "kazda rodzina jest w jakims pakiecie", #unc == 0, "brak", table.concat(unc, ","))
    -- AnyMine
    local a, st = DR.AnyMine(nil, function() return true end)
    eq(ctx, I .. "ANY.NIL", "AnyMine(nil) = false", s(a) .. "/" .. s(st), "false/nil")
    local a2, st2 = DR.AnyMine({"X", "Y", "Z"}, function(x) return x == "Y" or x == "Z" end)
    eq(ctx, I .. "ANY.FIRST", "AnyMine zwraca pierwszy znaleziony", s(a2) .. "/" .. s(st2), "true/Y")
    eq(ctx, I .. "ANY.NONE", "AnyMine bez trafienia", s((DR.AnyMine({"X"}, function() return false end))), "false")
    -- Rozdanie bez rang (2026-12-04): brak promocji II i przedluzenia III
    eq(ctx, I .. "LAC.NO_RANKS", "brak LACERATING_II_PASSIVES / LACERATING_III_PASSIVE / ExtendMine",
        s(DR.LACERATING_II_PASSIVES) .. "/" .. s(DR.LACERATING_III_PASSIVE) .. "/" .. s(DR.ExtendMine), "nil/nil/nil")
    done()
end})

-- ================================================================ Szybkie sztuczki: Plan i status progu
T.Add("state", {id = "ST.EXTRA.QUICK", name = "Szybkie sztuczki: Plan zostawia jeden prog (wszystkie kombinacje), StatusFor, spojnosc z licznikiem", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.QUICK."
    local QC = B.QUICK_COSTS
    local qname = function(k) return "AT_QUICK_COST_" .. QC[k] end
    -- zbior mozliwych doplat: 0 (Wielki final) + QUICK_COSTS + FINALE_COSTS (z balansu)
    local allSet, allList = {[0] = true}, {0}
    for _, list in ipairs({QC, B.FINALE_COSTS}) do
        for _, v in ipairs(list) do if not allSet[v] then allSet[v] = true allList[#allList + 1] = v end end
    end
    table.sort(allList)
    -- spojnosc: kazda doplata, jaka licznik moze zwrocic, ma status progu o tej wartosci
    local costs = {}
    for uses = 0, 30 do
        costs[TC.QuickCost(uses)] = true
        costs[TC.QuickCost(uses, {finale = true, finaleAt = 0})] = true
        costs[TC.QuickCost(uses, {finale = true, finaleAt = 5})] = true
    end
    local bad, names = {}, {}
    for cost in pairs(costs) do
        local want = "AT_" .. "QUICK_COST_" .. cost
        names[#names + 1] = cost
        if QT.StatusFor(cost) ~= want or not K.has(QT.ALL, want) then bad[#bad + 1] = cost end
    end
    table.sort(names)
    ctx:Check(I .. "COST_STATUS", "kazda mozliwa doplata (zbior z balansu) ma wlasny status progu na liscie ALL", #bad == 0, "brak", table.concat(bad, ","))
    eq(ctx, I .. "ALL.N", "progow = zbior doplat z balansu (0, QUICK_COSTS, FINALE_COSTS)", #QT.ALL, #allList)
    eq(ctx, I .. "COSTS_SET", "licznik zwraca tylko zbior doplat z balansu", table.concat(names, ","), table.concat(allList, ","))
    -- Plan: dla kazdego podzbioru statusow x celu x trybu po zastosowaniu zostaje dokladnie jeden prog (albo zero przy want nil)
    local viol = {}
    local gates = {"none", "data", "refresh", "readd"}
    for mask = 0, (1 << #QT.ALL) - 1 do
        local have = {}
        for i, n in ipairs(QT.ALL) do if (mask >> (i - 1)) % 2 == 1 then have[n] = true end end
        local wants = {false}
        for _, n in ipairs(QT.ALL) do wants[#wants + 1] = n end
        for _, want in ipairs(wants) do
            for _, gate in ipairs(gates) do
                local ops = QT.Plan(have, want or nil, gate ~= "none" and gate or nil)
                local h = {}
                for k in pairs(have) do h[k] = true end
                for _, op in ipairs(ops) do
                    if op[1] == "remove" then h[op[2]] = nil else h[op[2]] = true end
                end
                local n, only = 0, nil
                for k in pairs(h) do n = n + 1 only = k end
                local okRes = (want and (n == 1 and only == want)) or (not want and n == 0)
                if not okRes then viol[#viol + 1] = ("%d/%s/%s"):format(mask, s(want), gate) end
            end
        end
    end
    ctx:Check(I .. "PLAN.GRID", "wszystkie stany x (progi + brak) x 4 tryby: wynik = dokladnie wybrany prog", #viol == 0, "brak", table.concat(viol, " "))
    -- Plan: brak zbednych operacji
    eq(ctx, I .. "PLAN.NOOP", "ten sam prog, bez trybu: pusty plan", #QT.Plan({[qname(2)] = true}, qname(2), nil), 0)
    eq(ctx, I .. "PLAN.NOOP_DATA", "ten sam prog, tryb data: pusty plan", #QT.Plan({[qname(2)] = true}, qname(2), "data"), 0)
    eq(ctx, I .. "PLAN.REFRESH", "ten sam prog, refresh: naloz ponownie", #QT.Plan({[qname(2)] = true}, qname(2), "refresh"), 1)
    eq(ctx, I .. "PLAN.READD", "ten sam prog, readd: zdejmij + naloz", #QT.Plan({[qname(2)] = true}, qname(2), "readd"), 2)
    eq(ctx, I .. "PLAN.CLEAR_EMPTY", "nic nie ma, want nil: pusty plan", #QT.Plan({}, nil, "refresh"), 0)
    local mix = QT.Plan({[qname(1)] = true, [qname(3)] = true}, nil, nil)
    eq(ctx, I .. "PLAN.CLEAR_ALL", "want nil zdejmuje wszystkie progi", #mix .. "/" .. mix[1][1], "2/remove")
    local sw = QT.Plan({[qname(1)] = true}, qname(3), nil)
    eq(ctx, I .. "PLAN.SWAP_ORDER", "zmiana progu: najpierw zdejmij stary, potem naloz nowy", sw[1][1] .. sw[1][2] .. "|" .. sw[2][1] .. sw[2][2], "remove" .. qname(1) .. "|apply" .. qname(3))
    -- StatusFor poza tabela: nasycenie do ostatniego progu QUICK_COSTS
    eq(ctx, I .. "SF.NIL", "StatusFor(nil) = ostatni prog", QT.StatusFor(nil), qname(#QC))
    eq(ctx, I .. "SF.STR", "StatusFor(napis z progiem 2.)", QT.StatusFor(tostring(QC[2])), qname(2))
    eq(ctx, I .. "SF.100", "StatusFor(100) = ostatni prog", QT.StatusFor(100), qname(#QC))
    eq(ctx, I .. "SF.FINALE", "StatusFor(0) = AT_QUICK_COST_0 (Wielki final)", QT.StatusFor(0), QT.COST_STATUS_FINALE)
    -- ShownCost: w trakcie rzutu zostaje zaplacony prog (defer), tryb now bierze nowy; poza walka z licznika
    local st = {combat = "c", inTurn = true, quick = 2}
    eq(ctx, I .. "SHOWN.DEFER", "w trakcie rzutu (defer) = zaplacony prog", QT.ShownCost(st, {cost = QC[2]}, "defer"), QC[2])
    eq(ctx, I .. "SHOWN.NOW", "tryb now = prog z licznika (2 uzycia -> 3. prog)", QT.ShownCost(st, {cost = QC[2]}, "now"), QC[3])
    eq(ctx, I .. "SHOWN.IDLE", "bez rzutu = prog z licznika", QT.ShownCost(st, nil, "defer"), QC[3])
    eq(ctx, I .. "SHOWN.NOSTATE", "stan nil = pierwszy prog", QT.ShownCost(nil, nil, "defer"), QC[1])
    eq(ctx, I .. "DEFAULTS", "domyslnie: bramka refresh, zamiana defer", QT.GATE .. "/" .. QT.SWAP, "refresh/defer")
    done()
end})

-- ================================================================ Licznik tury: Ensure / StartTurn / OnUse / Markers (brzegi)
T.Add("state", {id = "ST.EXTRA.TURN", name = "Licznik tury: Ensure, StartTurn (okno duplikatu), EndTurn, Classify, List (brzegi)", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.TURN."
    -- List
    eq(ctx, I .. "LIST.NIL", "List(nil)", #TC.List(nil), 0)
    eq(ctx, I .. "LIST.EMPTY", "List(\"\")", #TC.List(""), 0)
    eq(ctx, I .. "LIST.ONE", "List(\"A\")", table.concat(TC.List("A"), "|"), "A")
    eq(ctx, I .. "LIST.MANY", "List(\"A,B,C\")", table.concat(TC.List("A,B,C"), "|"), "A|B|C")
    eq(ctx, I .. "LIST.GAPS", "List(\",A,,B,\") pomija puste", table.concat(TC.List(",A,,B,"), "|"), "A|B")
    -- ResetTurnFields: wszystkie pola tury do stanu startowego, reszta zachowana, wejscie nietkniete
    local dirty = {chain = "A,B", show = 4, armed = true, quick = 3, ladderSrc = "crit", ladderStep = 2, pending4 = true, freeRepeat = true,
        finale = true, finaleAt = 2, skills = 5, grand = true, combat = "c", round = 3, inTurn = true, tStart = 100, useSeq = 7}
    local rs = TC.ResetTurnFields(dirty)
    local want = {chain = "", show = 0, armed = false, quick = 0, ladderSrc = "", ladderStep = 0, pending4 = false, freeRepeat = false,
        finale = false, finaleAt = 0, skills = 0, grand = false}
    local bad = {}
    for k, v in pairs(want) do if rs[k] ~= v then bad[#bad + 1] = k .. "=" .. s(rs[k]) end end
    ctx:Check(I .. "RESET.FIELDS", "12 pol tury wraca do stanu startowego", #bad == 0, "brak", table.concat(bad, ","))
    ctx:Check(I .. "RESET.KEEP", "combat/round/inTurn/tStart/useSeq zachowane", rs.combat == "c" and rs.round == 3 and rs.inTurn == true and rs.tStart == 100 and rs.useSeq == 7, "tak",
        s(rs.combat) .. "/" .. s(rs.round) .. "/" .. s(rs.inTurn))
    ctx:Check(I .. "RESET.NOMUTATE", "wejscie nietkniete", dirty.show == 4 and dirty.finale == true and dirty.chain == "A,B", "tak", s(dirty.show))
    local rs0 = TC.ResetTurnFields(nil)
    eq(ctx, I .. "RESET.NIL", "ResetTurnFields(nil) = stan startowy", rs0.show .. "/" .. s(rs0.armed) .. "/" .. rs0.chain, "0/false/")
    -- Ensure
    local clean = {}
    local e1, r1, w1 = TC.Ensure(clean, {combat = nil})
    ctx:Check(I .. "ENS.OUT_CLEAN", "poza walka, stan czysty: bez zmian", e1 == clean and r1 == false and w1 == nil, "ten sam stan", s(r1) .. "/" .. s(w1))
    local e2, r2, w2 = TC.Ensure({show = 2}, {combat = nil})
    eq(ctx, I .. "ENS.OUT_DIRTY", "poza walka z Show > 0: reset", s(r2) .. "/" .. s(w2) .. "/" .. s(e2.show) .. "/" .. s(e2.inTurn), "true/poza walka/0/false")
    local e3, r3, w3 = TC.Ensure({combat = "a", round = 2, show = 3, inTurn = true}, {combat = "b", round = 1})
    eq(ctx, I .. "ENS.NEWCOMBAT", "nowa walka: reset, runda z now", s(r3) .. "/" .. s(w3) .. "/" .. s(e3.show) .. "/" .. s(e3.round) .. "/" .. s(e3.combat), "true/nowa walka/0/1/b")
    local e4, r4, w4 = TC.Ensure({combat = "a", round = 2, show = 3}, {combat = "a", round = 3})
    eq(ctx, I .. "ENS.NEWROUND", "nowa runda: reset Show", s(r4) .. "/" .. s(w4) .. "/" .. s(e4.show) .. "/" .. s(e4.round), "true/nowa runda/0/3")
    local e5, r5, w5 = TC.Ensure({combat = "a", show = 3}, {combat = "a", round = 2})
    eq(ctx, I .. "ENS.ROUND_KNOWN", "runda dotad nieznana: zapisz, Show zostaje (bez resetu)", s(r5) .. "/" .. s(w5) .. "/" .. s(e5.show) .. "/" .. s(e5.round), "false/runda znana/3/2")
    local e6, r6 = TC.Ensure({combat = "a", round = 2, show = 3}, {combat = "a", round = nil})
    eq(ctx, I .. "ENS.ROUND_UNKNOWN", "runda teraz nieznana: bez resetu", s(r6) .. "/" .. s(e6.show), "false/3")
    local same = {combat = "a", round = 2, show = 3}
    local e7, r7, w7 = TC.Ensure(same, {combat = "a", round = 2})
    ctx:Check(I .. "ENS.SAME", "ta sama walka i runda: ten sam stan, bez powodu", e7 == same and r7 == false and w7 == nil, "bez zmian", s(r7))
    local e8, r8 = TC.Ensure(nil, {combat = "a", round = 1})
    eq(ctx, I .. "ENS.NILST", "Ensure(nil) w walce: stan startowy", s(r8) .. "/" .. s(e8.combat), "true/a")
    -- StartTurn: duplikaty
    local now1 = {combat = "c", round = 2, t = 1000}
    local _, w = TC.StartTurn({combat = "c", round = 2, inTurn = true, tStart = 900}, now1)
    eq(ctx, I .. "ST.DUP_KNOWN", "ta sama znana runda w trakcie tury: dup", w, "dup")
    local s2, w2b = TC.StartTurn({combat = "c", round = 1, inTurn = true, tStart = 900, show = 2}, now1)
    eq(ctx, I .. "ST.NEWROUND", "inTurn z poprzedniej rundy: nowa tura, Show zerowany", w2b .. "/" .. s2.show .. "/" .. s(s2.inTurn) .. "/" .. s2.tStart, "nowa runda/0/true/1000")
    local U0 = {combat = "c", round = nil, inTurn = true, tStart = 1000}
    eq(ctx, I .. "ST.UNK_WINDOW", "nieznana runda, 3000 ms po starcie: dup (granica wlacznie)", select(2, TC.StartTurn(U0, {combat = "c", t = 1000 + TC.DUP_WINDOW_MS})), "dup")
    eq(ctx, I .. "ST.UNK_OUT", "nieznana runda, 3001 ms po starcie: nowa tura", select(2, TC.StartTurn(U0, {combat = "c", t = 1000 + TC.DUP_WINDOW_MS + 1})), "start")
    eq(ctx, I .. "ST.UNK_BACK", "zegar cofniety (t < tStart): nie dup", select(2, TC.StartTurn(U0, {combat = "c", t = 500})), "start")
    eq(ctx, I .. "ST.UNK_NOT", "nieznana runda, tStart nil: nie dup", select(2, TC.StartTurn({combat = "c", inTurn = true}, {combat = "c", t = 1000})), "start")
    local s3, w3b = TC.StartTurn({}, {combat = "c", round = 1, t = 10})
    eq(ctx, I .. "ST.FRESH", "pierwszy start w walce", w3b .. "/" .. s(s3.inTurn) .. "/" .. s(s3.round) .. "/" .. s(s3.combat), "nowa walka/true/1/c")
    local s4, w4b = TC.StartTurn({combat = "c", round = 1, inTurn = false, show = 3}, {combat = "c", round = 1, t = 10})
    eq(ctx, I .. "ST.AFTER_END", "po TurnEnded ta sama runda: nowy start, pola tury wyzerowane", w4b .. "/" .. s4.show .. "/" .. s(s4.inTurn), "start/0/true")
    -- EndTurn
    local en = TC.EndTurn({combat = "c", round = 2, inTurn = true, show = 4, quick = 3, finale = true})
    eq(ctx, I .. "END", "EndTurn: inTurn false, pola zerowe, walka i runda zachowane", s(en.inTurn) .. "/" .. en.show .. "/" .. en.quick .. "/" .. s(en.finale) .. "/" .. en.combat .. "/" .. en.round, "false/0/0/false/c/2")
    eq(ctx, I .. "END.NIL", "EndTurn(nil)", s(TC.EndTurn(nil).inTurn), "false")
    -- Classify
    eq(ctx, I .. "CLS.NIL", "Classify(nil)", TC.Classify(nil).kind, "other")
    eq(ctx, I .. "CLS.NUM", "Classify(liczba)", TC.Classify(5).kind, "other")
    eq(ctx, I .. "CLS.ROOT", "spoza rejestru: root = nazwa", TC.Classify("Target_Zzz").root, "Target_Zzz")
    eq(ctx, I .. "CLS.BASIC", "zwykly atak: other", TC.Classify("Projectile_MainHandAttack").kind, "other")
    eq(ctx, I .. "CLS.FREENEXT", "Szybka reka III: nastepny_nie_powtorka", s(TC.Classify("AT_Sleight_III").freeNext) .. "/" .. s(TC.Classify("AT_Sleight").freeNext), "true/false")
    done()
end})

T.Add("state", {id = "ST.EXTRA.SHOWSEQ", name = "Licznik tury OnUse: ciag 6 grup, powtorka, neutralne, Wielki final, Szybka reka III (brzegi)", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.SHOWSEQ."
    local function sk(g) return {kind = "skill", group = g, root = "root_" .. g} end
    local st = TC.StartTurn({}, {combat = "c", round = 1, t = 0})
    local show, armed, grand, fin = {}, {}, {}, {}
    local res
    for _, g in ipairs({"A", "B", "C", "D", "E", "F"}) do
        st, res = TC.OnUse(st, sk(g))
        show[#show + 1], armed[#armed + 1], grand[#grand + 1], fin[#fin + 1] = st.show, tostring(st.armed), tostring(st.grand), tostring(res.finale == true)
    end
    eq(ctx, I .. "SHOW", "Show po 6 roznych skillach", table.concat(show, ","), "1,2,3,4,5,6")
    eq(ctx, I .. "ARMED", "premia od 2. innego skilla", table.concat(armed, ","), "false,true,true,true,true,true")
    eq(ctx, I .. "GRAND", "Wielki pokaz od 5. innego skilla", table.concat(grand, ","), "false,false,false,false,true,true")
    eq(ctx, I .. "FINALE", "aura (finale) tylko na 4. skillu", table.concat(fin, ","), "false,false,false,true,false,false")
    eq(ctx, I .. "SKILLS", "licznik skilli w turze = 6", st.skills, 6)
    eq(ctx, I .. "CHAIN", "ciag: 6 grup w kolejnosci", st.chain, "A,B,C,D,E,F")
    ctx:Check(I .. "PENDING4", "pending4 ustawione przy 4. skillu i nie zdjete przez OnUse", st.pending4 == true, "true", s(st.pending4))
    -- powtorka grupy: reset Show, kolejny skill zaczyna od 1
    local a = TC.StartTurn({}, {combat = "c", round = 1, t = 0})
    a = TC.OnUse(a, sk("A")) a = TC.OnUse(a, sk("B"))
    local ar, rr = TC.OnUse(a, sk("A"))
    eq(ctx, I .. "REPEAT", "powtorka grupy: reset", rr.action .. "/" .. ar.show .. "/" .. ar.chain .. "/" .. s(ar.armed), "reset/0//false")
    eq(ctx, I .. "REPEAT.SKILLS", "powtorka liczy sie do skilli tury", ar.skills, 3)
    local ar2 = TC.OnUse(ar, sk("C"))
    eq(ctx, I .. "AFTER_REPEAT", "skill po powtorce: Show 1, bez premii", ar2.show .. "/" .. s(ar2.armed), "1/false")
    -- Wielki final (D9): powtorka nie zeruje i nie podnosi
    local f = TC.StartTurn({}, {combat = "c", round = 1, t = 0})
    f = TC.OnUse(f, sk("A")) f = TC.OnUse(f, sk("B"))
    f.finale = true
    local fr, fres = TC.OnUse(f, sk("A"))
    eq(ctx, I .. "FINALE.REPEAT", "Wielki final: powtorka nie zeruje Show", fres.action .. "/" .. fr.show .. "/" .. fr.chain, "none/2/A,B")
    eq(ctx, I .. "FINALE.REPEAT_SKILLS", "Wielki final: powtorka liczy sie do skilli", fr.skills, 3)
    local fr2 = TC.OnUse(fr, sk("C"))
    eq(ctx, I .. "FINALE.NEW", "Wielki final: nowy skill podnosi Show", fr2.show, 3)
    -- neutralne / wewnetrzne / bez grupy / poza tura: stan bez zmian (to samo odwolanie), brak liczenia skilli
    local base = TC.OnUse(TC.StartTurn({}, {combat = "c", round = 1, t = 0}), sk("A"))
    for _, c in ipairs({{"NEUTRAL", {kind = "neutral", group = "X"}}, {"INTERNAL", {kind = "internal", group = "X"}}, {"OTHER", {kind = "other"}},
        {"NOGROUP", {kind = "skill"}}}) do
        local o, r = TC.OnUse(base, c[2])
        ctx:Check(I .. "IGNORED." .. c[1], c[1] .. ": bez zmiany stanu", o == base and r.action == "none" and o.show == 1 and o.skills == 1, "none, Show 1, skille 1",
            r.action .. "/" .. s(o.show) .. "/" .. s(o.skills))
    end
    local outTurn = {combat = "c", inTurn = false, show = 2}
    local ot, otr = TC.OnUse(outTurn, sk("B"))
    ctx:Check(I .. "OUT_TURN", "poza tura: bez zmian", ot == outTurn and otr.action == "none" and otr.why == "poza tura", "none/poza tura", otr.action .. "/" .. s(otr.why))
    local _, nilr = TC.OnUse(nil, sk("B"))
    eq(ctx, I .. "NIL_ST", "OnUse(nil) nie rzuca bledu", nilr.action, "none")
    -- Szybka reka III: nastepny skill nie jest powtorka
    local h = TC.StartTurn({}, {combat = "c", round = 1, t = 0})
    h = TC.OnUse(h, sk("A"))
    local hn, hr = TC.OnUse(h, {kind = "neutral", freeNext = true})
    eq(ctx, I .. "FREE.MARK", "Szybka reka III: znacznik, akcja none", hr.action .. "/" .. s(hn.freeRepeat) .. "/" .. hn.show, "none/true/1")
    local h2, hr2 = TC.OnUse(hn, sk("A"))
    eq(ctx, I .. "FREE.USE", "ta sama grupa po znaczniku: nowy skill, nie powtorka", hr2.action .. "/" .. h2.show .. "/" .. h2.chain .. "/" .. s(h2.armed) .. "/" .. s(h2.freeRepeat), "add/2/A/true/false")
    local h3, hr3 = TC.OnUse(h2, sk("A"))
    eq(ctx, I .. "FREE.ONCE", "znacznik zuzyty: kolejne A to juz powtorka", hr3.action .. "/" .. h3.show, "reset/0")
    local h4 = TC.OnUse(hn, sk("B"))
    eq(ctx, I .. "FREE.OTHER", "znacznik zuzywa tez inny skill", s(h4.freeRepeat) .. "/" .. h4.show, "false/2")
    -- wejsciowy stan nie jest modyfikowany
    local orig = TC.StartTurn({}, {combat = "c", round = 1, t = 0})
    TC.OnUse(orig, sk("A"))
    eq(ctx, I .. "NOMUTATE", "OnUse nie zmienia stanu wejsciowego", orig.show .. "/" .. orig.chain .. "/" .. s(orig.skills), "0//0")
    -- ShowReset
    local sr = TC.ShowReset({chain = "A,B", show = 3, armed = true, grand = true, quick = 2, ladderStep = 1})
    eq(ctx, I .. "SHOWRESET", "ShowReset: Show/premia zerowe, Szybkie sztuczki i drabinka bez zmian", sr.show .. "/" .. s(sr.armed) .. "/" .. s(sr.grand) .. "/" .. sr.quick .. "/" .. sr.ladderStep, "0/false/false/2/1")
    done()
end})

T.Add("state", {id = "ST.EXTRA.QUICKCOST", name = "Licznik tury: doplata Szybkich sztuczek (brzegi), OnQuickUse, Markers, Drabinka (kolejnosc szczebli)", layer = "L3", run = function(ctx, done)
    local I = "ST.EXTRA.QUICKCOST."
    local bc = {{nil, 1}, {-5, 1}, {0, 1}, {1, 2}, {1.9, 2}, {2, 4}, {3, 8}, {4, 8}, {99, 8}, {"2", 4}, {"x", 1}}
    for _, c in ipairs(bc) do eq(ctx, I .. "BASE." .. s(c[1]), "QuickCost(" .. s(c[1]) .. ")", TC.QuickCost(c[1]), c[2]) end
    local fin = function(uses, at) return TC.QuickCost(uses, {finale = true, finaleAt = at}) end
    local seq = {}
    for u = 2, 9 do seq[#seq + 1] = fin(u, 2) end
    eq(ctx, I .. "FIN.SEQ", "Wielki final po 2 uzyciach przed aktywacja: 0,0,0,1,4,8,8,8", table.concat(seq, ","), "0,0,0,1,4,8,8,8")
    eq(ctx, I .. "FIN.BEFORE", "uzycia przed aktywacja (u < finaleAt): 0", fin(1, 3), 0)
    eq(ctx, I .. "FIN.AT_NIL", "finaleAt nil = 0", TC.QuickCost(0, {finale = true}), 0)
    eq(ctx, I .. "FIN.OFF", "finale = false: tabela podstawowa", TC.QuickCost(2, {finale = false, finaleAt = 2}), 4)
    eq(ctx, I .. "FIN.EMPTYOPTS", "opts = {}: tabela podstawowa", TC.QuickCost(2, {}), 4)
    eq(ctx, I .. "FIN.FRAC", "finaleAt ulamkowe jest obcinane w dol (5 - 2 = 3 darmowe zuzyte -> doplata 1)", TC.QuickCost(5, {finale = true, finaleAt = 2.9}), 1)
    eq(ctx, I .. "FIN.HUGE", "bardzo wiele uzyc: nasycenie 8", fin(1000, 0), 8)
    eq(ctx, I .. "FIN.TABLE", "tabela finalu: 3 darmowe, potem 1/4/8 (A2)", TC.FINALE_FREE .. "/" .. table.concat(TC.FINALE_COSTS, ","), "3/1,4,8")
    -- nigdy nie maleje w obrebie jednego trybu
    local mono = true
    for u = 1, 20 do if TC.QuickCost(u) < TC.QuickCost(u - 1) or fin(u, 0) < fin(u - 1, 0) then mono = false end end
    ctx:Check(I .. "MONO", "doplata nie maleje wraz z liczba uzyc (oba tryby)", mono, "tak", s(mono))
    -- OnQuickUse
    local o1, c1, w1 = TC.OnQuickUse({combat = nil, quick = 0}, nil)
    eq(ctx, I .. "USE.OUT", "poza walka: bez liczenia, doplata 1", s(o1.quick) .. "/" .. c1 .. "/" .. w1, "0/1/poza walka")
    local o2, c2, w2 = TC.OnQuickUse({combat = "c", quick = 0}, nil)
    eq(ctx, I .. "USE.FIRST", "1. uzycie w walce: licznik 1, doplata 2 (nastepne)", o2.quick .. "/" .. c2 .. "/" .. w2, "1/2/ok")
    local orig = {combat = "c", quick = 2}
    local o3, c3 = TC.OnQuickUse(orig, nil)
    eq(ctx, I .. "USE.THIRD", "3. uzycie: doplata 8, wejscie nietkniete", o3.quick .. "/" .. c3 .. "/" .. orig.quick, "3/8/2")
    local o4, c4 = TC.OnQuickUse({combat = "c", quick = 0, finale = true, finaleAt = 0}, nil)
    eq(ctx, I .. "USE.FINALE", "w Wielkim finale 1. uzycie: nastepne za 0", o4.quick .. "/" .. c4, "1/0")
    local o5, c5 = TC.OnQuickUse({combat = "c"}, nil)
    eq(ctx, I .. "USE.NOQUICK", "quick nil traktowane jak 0", o5.quick .. "/" .. c5, "1/2")
    -- Markers
    local m0 = TC.Markers(nil)
    eq(ctx, I .. "MARK.NIL", "Markers(nil) = stan startowy", s(m0.quickCost) .. "/" .. s(m0.armed) .. "/" .. s(m0.grand) .. "/" .. s(m0.show), "1/false/false/0")
    eq(ctx, I .. "MARK.START", "START_MARKERS", s(TC.START_MARKERS.quickCost) .. "/" .. s(TC.START_MARKERS.show), "1/0")
    local m1 = TC.Markers({show = 9, quick = 5, armed = true, grand = true})
    eq(ctx, I .. "MARK.CAP", "wskaznik Show przyciety do 4, doplata 8", s(m1.show) .. "/" .. s(m1.quickCost) .. "/" .. s(m1.armed) .. "/" .. s(m1.grand), "4/8/true/true")
    local m2 = TC.Markers({armed = "yes", grand = 1})
    eq(ctx, I .. "MARK.STRICT", "armed/grand tylko prawdziwe true", s(m2.armed) .. "/" .. s(m2.grand), "false/false")
    local m3 = TC.Markers({quick = 1, finale = true, finaleAt = 0})
    eq(ctx, I .. "MARK.FINALE", "Markers uwzglednia Wielki final (1 uzycie -> 0)", m3.quickCost, 0)
    -- Drabinka: 1. akcja, 2. bonusowa, 3. Trick; kolejnosc zrodel nie ma znaczenia; raz na zrodlo
    local gate = {passive = true}
    for _, order in ipairs({{"crit", "kill", "show4"}, {"show4", "crit", "kill"}, {"kill", "show4", "crit"}}) do
        local st = {inTurn = true}
        local got = {}
        for _, src in ipairs(order) do
            local r
            st, r = TC.Ladder(st, src, gate)
            got[#got + 1] = s(r)
        end
        eq(ctx, I .. "LADDER." .. table.concat(order, "-"), "kolejnosc zrodel " .. table.concat(order, ", "), table.concat(got, ","), "action,bonus,trick")
    end
    local ls = {inTurn = true}
    ls = TC.Ladder(ls, "crit", gate)
    local again, ar, aw = TC.Ladder(ls, "crit", gate)
    ctx:Check(I .. "LADDER.ONCE", "to samo zrodlo drugi raz: bez szczebla, stan bez zmian", ar == nil and aw == "zrodlo juz uzyte w turze" and again.ladderStep == 1, "nil / juz uzyte",
        s(ar) .. " / " .. s(aw))
    local _, nr, nw = TC.Ladder({inTurn = true}, "crit", nil)
    eq(ctx, I .. "LADDER.NOGATE", "gate nil: brak pasywki", s(nr) .. "/" .. s(nw), "nil/brak pasywki (poz. 4)")
    local ne = TC.Ladder({inTurn = true}, "bogus", gate)
    eq(ctx, I .. "LADDER.UNKNOWN", "nieznane zrodlo nie zuzywa szczebla", s(ne.ladderStep), "nil")
    eq(ctx, I .. "LADDER.SOURCES", "3 zrodla: krytyk, zabojstwo, 4. skill", table.concat(sortedKeys(TC.LADDER_SOURCES), ","), "crit,kill,show4")
    eq(ctx, I .. "LADDER.RUNGS", "3 szczeble: akcja, dodatkowa, Trick", table.concat(TC.LADDER_RUNGS, ","), "action,bonus,trick")
    eq(ctx, I .. "LADDER.NEXTTURN", "nowa tura zeruje drabinke", s(TC.ResetTurnFields({ladderStep = 3, ladderSrc = "crit,kill,show4"}).ladderStep), "0")
    done()
end})

-- ================================================================ STATIC: spojnosc rejestru (flagi, rangi, grupy, listy)
local function chainRoot(name)
    local seen, cur = {}, name
    while R.spells[cur] and R.spells[cur].zastepuje and not seen[cur] do
        seen[cur] = true
        cur = R.spells[cur].zastepuje
    end
    return cur
end

local function hasAP(koszt) return (";" .. s(koszt)):find(";ActionPoint:", 1, true) ~= nil end

T.AddSync("static", {id = "S.EXTRA.REG.FLAGS", name = "rejestr: flagi spelli zgodne z kosztem i decyzjami (D11, A4, A7, A8)", layer = "DATA", check = function()
    local bad = {}
    local function fail(n, why) bad[#bad + 1] = n .. ": " .. why end
    for name, sp in pairs(R.spells) do
        if name:sub(1, 3) ~= "AT_" then fail(name, "brak prefiksu AT_") end
        if name:find("[^%w_]") then fail(name, "znaki spoza ASCII/_ w nazwie") end
        if (tonumber(sp.koszt_trikow) or 0) ~= T.TrickCost(sp.koszt) then fail(name, "koszt_trikow != AT_Tricks z kosztu") end
        if (sp.kosztuje_akcje == true) ~= hasAP(sp.koszt) then fail(name, "kosztuje_akcje != ActionPoint w koszcie") end
        if sp.neutralny_show then
            if sp.grupa_showmana then fail(name, "neutralny z grupa Showmana") end
            -- wyjatek: Podniesienie kurtyny (decyzja autora 2026-12-10): neutralne dla Showmana, ale platne w Trikach (bez akcji)
            if (tonumber(sp.koszt_trikow) or 0) ~= 0 and name ~= "AT_Curtain_Active" then fail(name, "neutralny kosztuje Tricki (D11)") end
        end
        if sp.grupa_showmana then
            if (tonumber(sp.koszt_trikow) or 0) < 1 then fail(name, "skill z grupa bez kosztu w Trikach") end
            if sp.wewnetrzny then fail(name, "wewnetrzny z grupa Showmana") end
            if sp.neutralny_show then fail(name, "skill i neutralny naraz") end
        end
        if sp.wewnetrzny then
            if sp.grupa_showmana or (tonumber(sp.koszt_trikow) or 0) ~= 0 then fail(name, "wewnetrzny z grupa albo kosztem w Trikach") end
        end
        if sp.moc ~= nil and sp.moc ~= "pelna" and sp.moc ~= "polowa" then fail(name, "moc = " .. s(sp.moc)) end
        if sp.moc ~= nil and not sp.zadaje_obrazenia then fail(name, "moc bez obrazen") end
        if sp.moc == "polowa" then fail(name, "polowa Mocy w rejestrze (od 2026-12-04 Salwa ma pelny Atut; polowa tylko Rozszczepiony w Lua)") end
        if sp.ma_rzut_na_trafienie and not sp.grupa_showmana and not sp.wewnetrzny then fail(name, "rzut na trafienie bez grupy Showmana") end
        if sp.raz_na_ture and sp.raz_na_walke then fail(name, "raz na ture i raz na walke naraz") end
        if sp.zastepuje and not R.spells[sp.zastepuje] then fail(name, "zastepuje nieistniejacy " .. s(sp.zastepuje)) end
        if (sp.ranga ~= nil) ~= (sp.zastepuje ~= nil) and not (sp.ranga == 1) then fail(name, "ranga i zastepuje niespojne") end
    end
    -- decyzje autora jako zbiory
    local function setOf(pred)
        local o = {}
        for n, sp in pairs(R.spells) do if pred(sp, n) then o[#o + 1] = n end end
        table.sort(o)
        return table.concat(o, ",")
    end
    local aimed = setOf(function(sp) return sp.raz_na_ture end)
    if aimed ~= "AT_Aimed,AT_Aimed_II,AT_Aimed_III,AT_Detonator,AT_Sleight,AT_Sleight_II,AT_Sleight_III" then
        fail("raz_na_ture", "Wymierzony, Szybka reka (3 rangi) i Prestiz (2026-12-10), jest: " .. aimed)
    end
    local once = setOf(function(sp) return sp.raz_na_walke end)
    if once ~= "AT_Curtain_Active,AT_GrandFinale,AT_TakeABow,AT_Teleporting" then
        fail("raz_na_walke", "Podniesienie kurtyny, Wielki final, Ukon, Teleportujacy strzal (pakiet C, 2026-12-10); jest: " .. once)
    end
    local nobow = setOf(function(sp) return sp.bez_uklonu end)
    if nobow ~= "AT_Aimed,AT_Aimed_II,AT_Aimed_III,AT_Detonator" then fail("bez_uklonu", "Prestiz (A4) i Gwozdz programu I-III (2026-12-11), jest: " .. nobow) end
    local half = setOf(function(sp) return sp.moc == "polowa" end)
    if half ~= "" then fail("moc polowa", "zaden spell rejestru (Salwa pelna od 2026-12-04), jest: " .. half) end
    local noPower = setOf(function(sp) return sp.moc == nil and sp.grupa_showmana ~= nil end)
    if noPower ~= "AT_Detonator,AT_Teleporting" then fail("skille bez Mocy w danych", "Detonator (Moc z Lua) i Teleportujacy strzal (bez obrazen), jest: " .. noPower) end
    return #bad == 0 and "PASS" or "FAIL", "flagi spojne z kosztem i decyzjami", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("static", {id = "S.EXTRA.REG.RANKS", name = "rejestr: rangi Gwozdzia i Przetasowania (zastepuje, poziomy 7/11, ta sama grupa i koszt) i warianty", layer = "DATA", check = function()
    local bad = {}
    local function fail(n, why) bad[#bad + 1] = n .. ": " .. why end
    -- Przebudowa bez rang (2026-12-04): rangi tylko AT_Aimed i AT_Sleight, II na 7 (Mistrzostwo trikow II), III na 11
    local ranked = {}
    for name, sp in pairs(R.spells) do
        if sp.zastepuje then
            local prev = R.spells[sp.zastepuje]
            if prev then
                if (sp.ranga or 1) ~= (prev.ranga or 1) + 1 then fail(name, "ranga nie jest o 1 wyzsza od " .. sp.zastepuje) end
                if sp.grupa_showmana ~= prev.grupa_showmana then fail(name, "inna grupa Showmana niz " .. sp.zastepuje) end
                if s(sp.koszt) ~= s(prev.koszt) then fail(name, "inny koszt niz " .. sp.zastepuje) end
                if (sp.poziom or 0) <= (prev.poziom or 0) then fail(name, "poziom nie wyzszy niz " .. sp.zastepuje) end
                if s(sp.raz_na_ture) ~= s(prev.raz_na_ture) or s(sp.raz_na_walke) ~= s(prev.raz_na_walke) then fail(name, "inna blokada niz " .. sp.zastepuje) end
                if s(sp.moc) ~= s(prev.moc) then fail(name, "inna Moc niz " .. sp.zastepuje) end
                if sp.ranga == 2 and sp.poziom ~= 7 then fail(name, "ranga II na poz. " .. s(sp.poziom)) end
                if sp.ranga == 3 and sp.poziom ~= 11 then fail(name, "ranga III na poz. " .. s(sp.poziom)) end
            end
            ranked[#ranked + 1] = name
        end
    end
    table.sort(ranked)
    if table.concat(ranked, ",") ~= "AT_Aimed_II,AT_Aimed_III,AT_Sleight_II,AT_Sleight_III" then fail("rangi", "tylko Gwozdz i Przetasowanie, jest: " .. table.concat(ranked, ",")) end
    if R.spells.AT_Volley.moc ~= "pelna" then fail("AT_Volley", "Salwa: pelny Atut (2026-12-04)") end
    -- kazdy wariant nalezy do jednego kontenera, nie jest wlasnym wpisem, ma sensowna nazwe
    local owner = {}
    for name, sp in pairs(R.spells) do
        for _, v in ipairs(sp.warianty or {}) do
            if owner[v] then fail(v, "wariant w dwoch kontenerach: " .. owner[v] .. ", " .. name) end
            owner[v] = name
            if R.spells[v] then fail(v, "wariant jest tez osobnym wpisem") end
            if v:sub(1, 3) ~= "AT_" then fail(v, "brak prefiksu AT_") end
        end
    end
    -- warianty tego samego rodzaju we wszystkich rangach (szesc/dwa)
    local function n(name) return #(R.spells[name].warianty or {}) end
    if n("AT_Lacerating") ~= 6 then fail("Rozdanie", "6 wariantow (Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie, Zguba; pakiet 2)") end
    if n("AT_Volley") ~= 4 then fail("Salwa", "4 warianty = 3 pary DoT-ow + Porazenie (pakiet 2)") end
    return #bad == 0 and "PASS" or "FAIL", "rangi spojne", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("static", {id = "S.EXTRA.REG.GROUPS", name = "rejestr: grupy Showmana (jedna grupa na lancuch rang, rozne lancuchy = rozne grupy)", layer = "DATA", check = function()
    local byGroup, bad = {}, {}
    for name, sp in pairs(R.spells) do
        if sp.grupa_showmana then
            local root = chainRoot(name)
            byGroup[sp.grupa_showmana] = byGroup[sp.grupa_showmana] or {}
            byGroup[sp.grupa_showmana][root] = true
        end
    end
    local groups = {}
    for g, roots in pairs(byGroup) do
        groups[#groups + 1] = g
        local n = 0
        for _ in pairs(roots) do n = n + 1 end
        if n ~= 1 then bad[#bad + 1] = g .. " obejmuje " .. n .. " lancuchow rang" end
    end
    table.sort(groups)
    local g = table.concat(groups, ",")
    if g ~= "AIMED,DETONATOR,LACERATING,PIERCING,SPLIT,TELEPORT,VOLLEY" then bad[#bad + 1] = "grupy: " .. g end
    return #bad == 0 and "PASS" or "FAIL", "7 grup (6 + TELEPORT, pakiet C), po jednej na lancuch rang", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

T.AddSync("static", {id = "S.EXTRA.REG.LISTS", name = "rejestr: listy (ACE, QUICK, TRICKS...) = flagi spelli; wszystkie nazwy z list istnieja", layer = "DATA", check = function()
    local bad = {}
    local function expect(pred, includeInternal)
        local o = {}
        for name, sp in pairs(R.spells) do
            if (includeInternal or not sp.wewnetrzny) and pred(sp) then
                o[#o + 1] = name
                for _, v in ipairs(sp.warianty or {}) do o[#o + 1] = v end
            end
        end
        table.sort(o)
        return o
    end
    -- pakiet 2: koszt per nazwa (wariant z wlasnym kosztem, rejestr koszt_wariantow), nie per kontener
    local function expectCost(c)
        local o = {}
        for name, sp in pairs(R.spells) do
            if sp.kosztuje_akcje then
                for _, n in ipairs({name, table.unpack(sp.warianty or {})}) do
                    if U.TricksCost(n) == c then o[#o + 1] = n end
                end
            end
        end
        table.sort(o)
        return o
    end
    local L = R.lists
    local want = {
        ACE = expect(function(sp) return sp.ma_rzut_na_trafienie end),
        ACE_ALL = expect(function(sp) return sp.ma_rzut_na_trafienie end, true),
        QUICK = expect(function(sp) return sp.kosztuje_akcje end),
        QUICK_T1 = expectCost(1),
        QUICK_T2 = expectCost(2),
        QUICK_T3 = expectCost(3),
        QUICK_BOW = expect(function(sp) return sp.kosztuje_akcje and not sp.bez_uklonu end),
        TRICKS = expect(function(sp) local c = sp.koszt_trikow or 0 return sp.grupa_showmana ~= nil and c >= 1 and c <= 3 and not sp.bez_uklonu end),
        DMG = expect(function(sp) return sp.zadaje_obrazenia end),
        ONCE_PER_TURN = expect(function(sp) return sp.raz_na_ture end),
    }
    for key, exp in pairs(want) do
        local got = {}
        for _, n in ipairs(L[key] or {}) do got[#got + 1] = n end
        table.sort(got)
        if table.concat(got, ",") ~= table.concat(exp, ",") then
            bad[#bad + 1] = ("%s: lista %d, z flag %d"):format(key, #got, #exp)
        end
        if #got == 0 then bad[#bad + 1] = key .. " pusta" end
        local seen = {}
        for _, n in ipairs(got) do
            if seen[n] then bad[#bad + 1] = key .. " duplikat " .. n end
            seen[n] = true
            if Ext.Stats.Get(n) == nil then bad[#bad + 1] = key .. " nieistniejacy " .. n end
        end
    end
    -- zawieranie: T1 i T2 w QUICK, TRICKS bez Detonatora, ACE w ACE_ALL
    local function sub(a, b)
        local set = {}
        for _, n in ipairs(L[b]) do set[n] = true end
        for _, n in ipairs(L[a]) do if not set[n] then return false, n end end
        return true
    end
    for _, p in ipairs({{"QUICK_T1", "QUICK"}, {"QUICK_T2", "QUICK"}, {"QUICK_T3", "QUICK"}, {"ACE", "ACE_ALL"}, {"ACE", "DMG"}}) do
        local ok, n = sub(p[1], p[2])
        if not ok and not (p[1] == "ACE" and p[2] == "DMG") then bad[#bad + 1] = p[1] .. " nie zawiera sie w " .. p[2] .. " (" .. s(n) .. ")" end
    end
    if K.has(L.TRICKS, "AT_Detonator") then bad[#bad + 1] = "TRICKS zawiera Detonatora (A4)" end
    -- TRICKS = skille z grupa Showmana i kosztem 1-3 Trikow: poza DMG tylko Teleportujacy strzal (bez obrazen, pakiet C)
    do
        local dmg, extra = {}, {}
        for _, n in ipairs(L.DMG) do dmg[n] = true end
        for _, n in ipairs(L.TRICKS) do if not dmg[n] then extra[#extra + 1] = n end end
        table.sort(extra)
        if table.concat(extra, ",") ~= "AT_Teleporting" then bad[#bad + 1] = "TRICKS poza DMG: " .. table.concat(extra, ",") .. " (ma byc tylko AT_Teleporting)" end
    end
    if K.has(L.QUICK, "AT_Detonator") then bad[#bad + 1] = "QUICK zawiera Detonatora (nie kosztuje akcji)" end
    if K.has(L.QUICK, "AT_UmbralStep") then bad[#bad + 1] = "QUICK zawiera Kroku w mroku (akcja dodatkowa)" end
    local both = {}
    for _, n in ipairs(L.QUICK_T1) do both[n] = true end
    for _, n in ipairs(L.QUICK_T2) do if both[n] then bad[#bad + 1] = "T1 i T2 maja wspolny " .. n end both[n] = true end
    for _, n in ipairs(L.QUICK_T3) do if both[n] then bad[#bad + 1] = "T3 ma wspolny z T1/T2 " .. n end end
    return #bad == 0 and "PASS" or "FAIL", "listy = flagi", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

-- ================================================================ Ukon: Prestiz i Gwozdz programu (I-III) poza Ukonem (decyzja autora 2026-12-11)
T.AddSync("static", {id = "S.EXTRA.BOW.EXCLUDED", name = "Ukon: Prestiz i Gwozdz programu I-III poza Ukonem (flaga bez_uklonu, listy TRICKS i QUICK_BOW, statusy Ukonu)", layer = "DATA", check = function()
    local bad = {}
    local L = R.lists or {}
    local statuses = {"AT_BOW_FREE", "AT_QUICK_BOW_0", "AT_QUICK_BOW_1", "AT_QUICK_BOW_2", "AT_QUICK_BOW_4", "AT_QUICK_BOW_8"}
    for _, n in ipairs({"AT_Detonator", "AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"}) do
        local sp = R.spells[n]
        if not (sp and sp.bez_uklonu) then bad[#bad + 1] = n .. ": brak flagi bez_uklonu" end
        if K.has(L.TRICKS, n) then bad[#bad + 1] = n .. " na liscie TRICKS" end
        if K.has(L.QUICK_BOW, n) then bad[#bad + 1] = n .. " na liscie QUICK_BOW" end
        for _, st in ipairs(statuses) do
            local v, ex = K.field(st, "Boosts")
            if ex and v ~= nil and K.contains(v, "SpellId('" .. n .. "')") then bad[#bad + 1] = n .. " w Boosts " .. st end
        end
    end
    -- Gwozdz kosztuje akcje (jest w QUICK, Szybkie sztuczki dzialaja normalnie), ale Ukon go nie obejmuje
    for _, n in ipairs({"AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"}) do
        if not K.has(L.QUICK, n) then bad[#bad + 1] = n .. " poza lista QUICK" end
    end
    return #bad == 0 and "PASS" or "FAIL", "Prestiz i Gwozdz poza Ukonem", #bad == 0 and "ok" or table.concat(bad, " | ")
end})

-- ================================================================ STATIC: dane w Ext.Stats vs rejestr
local VALID_RES = {ActionPoint = true, BonusActionPoint = true, ReactionActionPoint = true, Movement = true, AT_Tricks = true}

T.Add("static", {id = "S.EXTRA.STATS.SPELLS", name = "dane spelli: istnieja, nazwa/opis/ikona, koszt = rejestr (takze warianty), znane zasoby", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.STATS.SPELLS."
    local names = allSpellNames()
    for _, n in ipairs(names) do
        local sp = R.spells[n] or T.Spell(n)
        local internal = sp and sp.wewnetrzny
        local st = Ext.Stats.Get(n)
        ctx:Check(I .. "EXISTS." .. n, n .. " istnieje w Ext.Stats", st ~= nil, "istnieje", st and "tak" or "brak")
        if st ~= nil and not internal then
            local dn = K.field(n, "DisplayName")
            local desc = K.field(n, "Description")
            local icon = K.field(n, "Icon")
            if dn ~= nil then ctx:Check(I .. "NAME." .. n, n .. ": DisplayName ustawione", not K.empty(dn), "uchwyt", s(dn)) end
            if desc ~= nil then ctx:Check(I .. "DESC." .. n, n .. ": Description ustawione", not K.empty(desc), "uchwyt", s(desc)) end
            if icon ~= nil then ctx:Check(I .. "ICON." .. n, n .. ": Icon niepusta", not K.empty(icon), "nazwa ikony", s(icon)) end
        end
        -- zasoby w kosztach: tylko znane nazwy, AT_Tricks bez ulamkow, wartosci dodatnie
        local uc = K.field(n, "UseCosts")
        if uc ~= nil and s(uc) ~= "" then
            local badRes = {}
            for res, amount in s(uc):gmatch("([%w_]+):(%d+)") do
                if not VALID_RES[res] then badRes[#badRes + 1] = res end
                if tonumber(amount) <= 0 and res ~= "Movement" then badRes[#badRes + 1] = res .. ":0" end
            end
            ctx:Check(I .. "RES." .. n, n .. ": UseCosts tylko ze znanych zasobow", #badRes == 0, "ActionPoint/Bonus/Reaction/Movement/AT_Tricks", table.concat(badRes, ","))
        end
    end
    done()
end})

-- koszt wariantu: wlasny (rejestr koszt_wariantow, pakiet 2) albo kontenera
local function variantCost(sp, v) return (sp.koszt_wariantow or {})[v] or sp.koszt end

T.Add("static", {id = "S.EXTRA.STATS.VARIANTS", name = "kontenery: ContainerSpells = warianty z rejestru, SpellContainerID wariantu, koszt i blokada wariantu = kontener", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.STATS.VARIANTS."
    for name, sp in pairs(R.spells) do
        if #(sp.warianty or {}) > 0 then
            local cs = K.field(name, "ContainerSpells")
            if cs ~= nil then
                local got = {}
                for x in s(cs):gmatch("[^;]+") do got[#got + 1] = x end
                eq(ctx, I .. "LIST." .. name, name .. ": ContainerSpells = warianty rejestru (kolejnosc)", table.concat(got, ";"), table.concat(sp.warianty, ";"))
            else
                ctx:Skip(I .. "LIST." .. name, name .. ": ContainerSpells", "pole nieczytelne")
            end
            for _, v in ipairs(sp.warianty) do
                local cid = K.field(v, "SpellContainerID")
                if cid ~= nil then eq(ctx, I .. "CID." .. v, v .. ": SpellContainerID = " .. name, cid, name) end
                local vc, vok = K.field(v, "UseCosts")
                if vok and vc ~= nil then
                    ctx:Check(I .. "COST." .. v, v .. ": koszt wariantu = koszt rejestru", U.NormCosts(vc) == U.NormCosts(variantCost(sp, v)), s(variantCost(sp, v)), s(vc))
                end
                local want = sp.raz_na_ture and "OncePerTurn" or (sp.raz_na_walke and "OncePerCombat") or nil
                local cd = K.field(v, "Cooldown")
                if want and cd ~= nil then ctx:Check(I .. "CD." .. v, v .. ": blokada wariantu", s(cd):find(want, 1, true) ~= nil, want, s(cd)) end
            end
        end
    end
    done()
end})

T.Add("static", {id = "S.EXTRA.STATS.COOLDOWN_REV", name = "blokady: spell bez flagi rejestru nie ma OncePerTurn/OncePerCombat (kierunek odwrotny)", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.STATS.COOLDOWN_REV."
    for _, n in ipairs(allSpellNames()) do
        local sp = R.spells[n] or T.Spell(n)
        if sp and not sp.raz_na_ture and not sp.raz_na_walke then
            local cd, ok = K.field(n, "Cooldown")
            if ok and cd ~= nil then
                local c = s(cd)
                ctx:Check(I .. n, n .. ": bez blokady w rejestrze, bez blokady w danych", not c:find("OncePer", 1, true), "brak OncePer", c)
            end
        end
    end
    done()
end})

local function passiveProps(n)
    local v = K.field(n, "Properties")
    return v
end

T.Add("static", {id = "S.EXTRA.STATS.PASSIVES", name = "pasywki z rejestru: istnieja, widoczne maja nazwe/opis/ikone, wybory sa widoczne", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.STATS.PASSIVES."
    local names = {}
    for n in pairs(R.passives) do names[#names + 1] = n end
    table.sort(names)
    for _, n in ipairs(names) do
        local p = R.passives[n]
        ctx:Check(I .. "PREFIX." .. n, n .. ": prefiks AT_ i ASCII", n:sub(1, 3) == "AT_" and not n:find("[^%w_]"), "AT_...", n)
        ctx:Check(I .. "EXISTS." .. n, n .. " istnieje w Ext.Stats", Ext.Stats.Get(n) ~= nil, "istnieje", Ext.Stats.Get(n) and "tak" or "brak")
        ctx:Check(I .. "LEVEL." .. n, n .. ": poziom 1..20", type(p.poziom) == "number" and p.poziom >= 1 and p.poziom <= 20, "1..20", s(p.poziom))
        if Ext.Stats.Get(n) ~= nil then
            local props = passiveProps(n)
            local hidden = props ~= nil and s(props):find("IsHidden", 1, true) ~= nil
            if p.wybor then   -- AT_Bow znowu widoczny (autor 2026-12-03: wybor ma pokazywac akcje Uklon, wzorzec vanilla OneWithShadows)
                ctx:Check(I .. "CHOICE_VISIBLE." .. n, n .. ": wybor ma byc widoczny w panelu", props ~= nil and not hidden, "bez IsHidden", s(props))
            end
            if props ~= nil and not hidden then
                local dn, desc, icon = K.field(n, "DisplayName"), K.field(n, "Description"), K.field(n, "Icon")
                if dn ~= nil then ctx:Check(I .. "NAME." .. n, n .. ": DisplayName", not K.empty(dn), "uchwyt", s(dn)) end
                if desc ~= nil then ctx:Check(I .. "DESC." .. n, n .. ": Description", not K.empty(desc), "uchwyt", s(desc)) end
                if icon ~= nil then ctx:Check(I .. "ICON." .. n, n .. ": Icon", not K.empty(icon), "nazwa ikony", s(icon)) end
            end
        end
    end
    -- wybory A/B: pasywki z rejestru maja flage wybor = klucz listy
    for key, ch in pairs(R.choices or {}) do
        for _, pn in ipairs(ch.pasywki) do
            eq(ctx, I .. "CHOICE_FLAG." .. pn, pn .. ": wybor = " .. key, (R.passives[pn] or {}).wybor, key)
        end
    end
    done()
end})

T.Add("static", {id = "S.EXTRA.STATS.STATUSES", name = "statusy z rejestru istnieja; moje debuffy widoczne (nazwa, ikona); rodziny kompletne", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.STATS.STATUSES."
    local names = {}
    for n in pairs(R.statuses) do names[#names + 1] = n end
    table.sort(names)
    for _, n in ipairs(names) do
        ctx:Check(I .. "EXISTS." .. n, n .. " istnieje w Ext.Stats", Ext.Stats.Get(n) ~= nil, "istnieje", Ext.Stats.Get(n) and "tak" or "brak")
    end
    for _, n in ipairs(R.myDebuffs) do
        ctx:Check(I .. "MINE_FLAG." .. n, n .. ": status ma flage moj_debuff w rejestrze", (R.statuses[n] or {}).moj_debuff == true, "tak", s((R.statuses[n] or {}).moj_debuff))
        -- AT_PRONE dziedziczy nazwe i ikone z vanillowego PRONE (using), mock offline ich nie widzi
        if n ~= "AT_PRONE" then
            local dn, icon = K.field(n, "DisplayName"), K.field(n, "Icon")
            if dn ~= nil then ctx:Check(I .. "NAME." .. n, n .. ": DisplayName", not K.empty(dn), "uchwyt", s(dn)) end
            if icon ~= nil then ctx:Check(I .. "ICON." .. n, n .. ": Icon", not K.empty(icon), "nazwa ikony", s(icon)) end
        end
    end
    -- liczba flag = liczba debuffow
    local flagged = 0
    for _, st in pairs(R.statuses) do if st.moj_debuff then flagged = flagged + 1 end end
    eq(ctx, I .. "MINE_COUNT", "flaga moj_debuff = lista moich debuffow", flagged, #R.myDebuffs)
    -- rodziny (2026-12-04): kazdy poziom istnieje i jest moim debuffem; DoT 5 poziomow (I-V), Zguba 2; DoT ma typ obrazen
    for _, f in ipairs(R.debuffFamilies) do
        local lv = f.poziomy or {}
        local miss, notMine = {}, {}
        for _, n in ipairs(lv) do
            if Ext.Stats.Get(n) == nil then miss[#miss + 1] = n end
            if not K.has(R.myDebuffs, n) then notMine[#notMine + 1] = n end
        end
        ctx:Check(I .. "FAM_LEVELS." .. f.id, f.id .. ": wszystkie poziomy istnieja", #lv > 0 and #miss == 0, "istnieja", #lv .. " / brak: " .. table.concat(miss, ","))
        ctx:Check(I .. "FAM_MINE." .. f.id, f.id .. ": poziomy na liscie moich debuffow", #notMine == 0, "tak", table.concat(notMine, ","))
        eq(ctx, I .. "FAM_N." .. f.id, f.id .. ": liczba poziomow (DoT 5, Zguba 2, Okaleczenie 1)", #lv, f.dot and 5 or (f.poza_prestizem and 1 or 2))
        if f.dot then ctx:Check(I .. "DOT." .. f.id, f.id .. ": DoT ma typ obrazen", f.dot.typ ~= nil, "typ", s(f.dot.typ)) end
    end
    done()
end})

T.Add("static", {id = "S.EXTRA.STATS.LUA_REFS", name = "statusy i spelle, do ktorych odwoluje sie Lua mechanik (stale M.*), istnieja w danych", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.STATS.LUA_REFS."
    local refs = {
        {"Audience.REFUND", Audience.REFUND}, {"LastTrick.STATUS", LastTrick.STATUS}, 
        {"Bow.STATUS", Bow.STATUS}, {"Power.DMG.full", Power.DMG.full}, {"Power.DMG.half", Power.DMG.half}, {"Ace.EV", Ace.EV}, {"Ace.REFUND", Ace.REFUND},
        {"Showman.ARMED", Showman.ARMED}, {"Showman.FINALE", Showman.FINALE}, {"Showman.GRAND", Showman.GRAND}, {"Sentinel.STANCE", Sentinel.STANCE},
        {"Sentinel.HIT", Sentinel.HIT}, {"Sentinel.SPENT", Sentinel.SPENT}, {"Sentinel.SHOT", Sentinel.SHOT}, {"Vanish.FROM", Vanish.FROM}, {"Vanish.VANISHED", Vanish.VANISHED},
        {"Deto.MARK", Deto.MARK}, {"Deto.HIT", Deto.HIT}, {"Deto.REFUND", Deto.REFUND}, {"Deto.SPELL", Deto.SPELL}, {"Deto.STRIKE", Deto.STRIKE},
        {"Piercing.REQ", Piercing.REQ}, {"Split.VISITED", Split.VISITED}, {"Split.STOP", Split.STOP}, {"Split.DMG_STATUS", Split.DMG_STATUS}, {"Split.DMG_STATUS_CRIT", Split.DMG_STATUS_CRIT},
        {"Tempo.MARK", Tempo.MARK}, {"Tempo.BASIC_HIT", Tempo.BASIC_HIT}, {"TC.ATTACK_MARK", TC.ATTACK_MARK}, {"QT.EV", QT.EV}, {"QT.COST_STATUS_FINALE", QT.COST_STATUS_FINALE},
        {"Shield.SPENT_STATUS", Shield.SPENT_STATUS}, {"Shield.MARK", Shield.MARK},
    }
    for _, r in ipairs(refs) do
        ctx:Check(I .. r[1], r[1] .. " = " .. s(r[2]) .. " istnieje w danych", r[2] ~= nil and Ext.Stats.Get(r[2]) ~= nil, "istnieje", s(r[2]) .. (r[2] ~= nil and Ext.Stats.Get(r[2]) ~= nil and "" or " (brak)"))
    end
    local groups = {
        {"Showman.LEVELS", Showman.LEVELS}, {"Step.USED", Step.USED}, {"QT.ALL", QT.ALL}, {"Deto.DMG", Deto.DMG}, {"K.SplitHops()", K.SplitHops()},
    }
    for _, g in ipairs(groups) do
        local miss = {}
        for _, n in ipairs(g[2]) do if Ext.Stats.Get(n) == nil then miss[#miss + 1] = n end end
        ctx:Check(I .. g[1], g[1] .. ": wszystkie wpisy istnieja", #miss == 0, "brak brakow", table.concat(miss, ","))
    end
    local miss = {}
    for _, t in ipairs(Showman.TEXTS) do if Ext.Stats.Get(t) == nil then miss[#miss + 1] = t end end
    for _, t in pairs(Sentinel.NEXT) do if Ext.Stats.Get(t) == nil then miss[#miss + 1] = t end end
    for _, t in pairs(Sentinel.TEXT) do if Ext.Stats.Get(t) == nil then miss[#miss + 1] = t end end
    if Ext.Stats.Get(Sentinel.TEXT_SPENT) == nil then miss[#miss + 1] = Sentinel.TEXT_SPENT end
    ctx:Check(I .. "TEXTS", "napisy nad glowa (Showman, Straznik) istnieja", #miss == 0, "brak brakow", table.concat(miss, ","))
    -- tiki Detonatora: 3 rodziny x 1..TICK_MAX kosci
    local missT = {}
    for _, fam in ipairs({"BLEED", "POISON", "BURN"}) do
        for n = 1, Deto.TICK_MAX do
            local nm = Deto.TickStatus(fam, n)
            if Ext.Stats.Get(nm) == nil then missT[#missT + 1] = nm end
        end
    end
    ctx:Check(I .. "TICKS", "AT_DETO_TICK_<rodzina>_1..TICK_MAX istnieja", #missT == 0, "brak brakow", table.concat(missT, ","))
    -- statusy rzutu k20: wynik 1..20, sukces i porazka
    local missR = {}
    for k = 1, DR.DIE do
        local nm = DR.ShowStatus({ok = k >= DR.DC, kept = k})   -- wynik k20 po wzieciu lepszego: OK od DC, FAIL ponizej
        if nm ~= nil and Ext.Stats.Get(nm) == nil then missR[#missR + 1] = nm end
    end
    ctx:Check(I .. "DROLL", "status porazki k20 (Odparte) istnieje", #missR == 0, "brak brakow", table.concat(missR, ","))
    -- zadania debuffow z pakietow
    local missQ = {}
    for key in pairs(DR.PACKS) do if Ext.Stats.Get(key) == nil then missQ[#missQ + 1] = key end end
    ctx:Check(I .. "DREQ", "statusy-zadania AT_DREQ_* istnieja", #missQ == 0, "brak brakow", table.concat(missQ, ","))
    -- kazdy status Mocy ze zdarzen
    local missE = {}
    for ev in pairs(Power.EV) do if Ext.Stats.Get(ev) == nil then missE[#missE + 1] = ev end end
    for ev in pairs(Split.EV) do if Ext.Stats.Get(ev) == nil then missE[#missE + 1] = ev end end
    ctx:Check(I .. "EVENTS", "zdarzenia Mocy i Rozszczepionego istnieja", #missE == 0, "brak brakow", table.concat(missE, ","))
    done()
end})

-- ================================================================ STATIC: progresja vs rejestr
T.Add("static", {id = "S.EXTRA.PROG.STRUCT", name = "progresja: pasywki dodane raz, zdejmowane po dodaniu, rangi, wybory, brak duplikatow", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.PROG.STRUCT."
    local addedAt, spellAt, dup = {}, {}, {}
    for l = 1, 20 do
        local row = PD.levels[l] or {}
        for _, n in ipairs(row.passivesAdded or {}) do
            if addedAt[n] then dup[#dup + 1] = n .. "@" .. addedAt[n] .. "+" .. l end
            addedAt[n] = l
        end
        for _, n in ipairs(row.spells or {}) do
            if spellAt[n] then dup[#dup + 1] = n .. "@" .. spellAt[n] .. "+" .. l end
            spellAt[n] = l
        end
    end
    ctx:Check(I .. "NODUP", "zadna pasywka ani spell nie jest dodany dwa razy", #dup == 0, "brak", table.concat(dup, ","))
    local badRem = {}
    for l = 1, 20 do
        for _, n in ipairs((PD.levels[l] or {}).passivesRemoved or {}) do
            if addedAt[n] == nil then badRem[#badRem + 1] = n .. "@" .. l .. " (nigdy nie dodana)"
            elseif addedAt[n] >= l then badRem[#badRem + 1] = n .. "@" .. l .. " (dodana na " .. addedAt[n] .. ")" end
        end
    end
    ctx:Check(I .. "REMOVE", "pasywka zdejmowana dopiero po dodaniu", #badRem == 0, "brak", table.concat(badRem, ","))
    -- kazda pasywka dodana w progresji jest w rejestrze (zero cichych dodatkow) albo wsrod znanych wyjatkow
    local notReg = {}
    for n, l in pairs(addedAt) do
        if not R.passives[n] and not (R.spells[n]) and n ~= "FastHands" then notReg[#notReg + 1] = n .. "@" .. l end
    end
    table.sort(notReg)
    ctx:Check(I .. "REGISTERED", "kazda pasywka z progresji jest w rejestrze", #notReg == 0, "brak", table.concat(notReg, ","))
    -- poziom z rejestru = poziom pierwszego dodania (takze pasywki wyborow nie sa dodawane wprost)
    local badLv = {}
    for n, p in pairs(R.passives) do
        if not p.wybor and addedAt[n] ~= nil and addedAt[n] ~= p.poziom then badLv[#badLv + 1] = n .. " rejestr " .. s(p.poziom) .. " progresja " .. addedAt[n] end
        if p.wybor and addedAt[n] ~= nil then badLv[#badLv + 1] = n .. " (wybor dodany wprost na " .. addedAt[n] .. ")" end
    end
    ctx:Check(I .. "LEVELS", "poziom pasywki w rejestrze = poziom w progresji; wybory nie sa dodawane wprost", #badLv == 0, "brak", table.concat(badLv, ","))
    -- rangi (2026-12-04): Mistrzostwo trikow I na 5, II na 7 (zdejmuje I), III na 11 (zdejmuje II)
    eq(ctx, I .. "MASTERY1", "AT_Mastery_I dodana na 5", addedAt["AT_Mastery_I"], 5)
    eq(ctx, I .. "RANK2", "AT_Mastery_II dodana na 7", addedAt["AT_Mastery_II"], 7)
    eq(ctx, I .. "RANK3", "AT_Mastery_III dodana na 11", addedAt["AT_Mastery_III"], 11)
    local r7 = table.concat((PD.levels[7] or {}).passivesRemoved or {}, ",")
    local r11 = table.concat((PD.levels[11] or {}).passivesRemoved or {}, ",")
    ctx:Check(I .. "RANK1_REMOVED", "AT_Mastery_I zdejmowana na 7", r7:find("AT_Mastery_I", 1, true) ~= nil, "tak", r7)
    ctx:Check(I .. "RANK2_REMOVED", "AT_Mastery_II zdejmowana na 11 (zastepuje ja III)", r11:find("AT_Mastery_II", 1, true) ~= nil, "tak", r11)
    -- spelle dodawane wprost w progresji nie sa wewnetrzne (te dostaja sie przez inne spelle)
    local internal = {}
    for n, l in pairs(spellAt) do
        local sp = R.spells[n]
        if sp and sp.wewnetrzny then internal[#internal + 1] = n .. "@" .. l end
    end
    ctx:Check(I .. "NOINTERNAL", "spelle wewnetrzne nie sa dodawane z progresji", #internal == 0, "brak", table.concat(internal, ","))
    -- wiersz multiclass nie dodaje klasowych pasywek progresji wyzszych poziomow
    local mc = PD.multiclass[1] or {}
    ctx:Check(I .. "MULTI", "multiclass: dodaje najwyzej pasywki/spelle poziomu 1", #(mc.passivesAdded or {}) <= #((PD.levels[1] or {}).passivesAdded or {}) + 2, "<= poz. 1 + 2", s(#(mc.passivesAdded or {})))
    -- rejestr: kazdy spell z poziomem ma poziom z zakresu 1..20 i zastepowany pojawia sie wczesniej
    local badP = {}
    for name, sp in pairs(R.spells) do
        if type(sp.poziom) ~= "number" or sp.poziom < 1 or sp.poziom > 20 then badP[#badP + 1] = name end
    end
    ctx:Check(I .. "SPELL_LEVELS", "poziomy spelli rejestru w 1..20", #badP == 0, "brak", table.concat(badP, ","))
    -- pasywki rejestru: wybory na poziomach A/B (pierwszy poziom wyboru = poziom pasywki lub wiekszy)
    local badC = {}
    for key, ch in pairs(R.choices) do
        for _, pn in ipairs(ch.pasywki) do
            local p = R.passives[pn]
            if p and p.poziom < ch.poziomy[1] then badC[#badC + 1] = pn .. " poz. " .. p.poziom .. " < pierwszy wybor " .. ch.poziomy[1] end
        end
    end
    ctx:Check(I .. "CHOICE_LEVEL", "pasywka wyboru dostepna dopiero od pierwszego poziomu wyboru", #badC == 0, "brak", table.concat(badC, ","))
    done()
end})

T.Add("static", {id = "S.EXTRA.PROG.RESOURCE", name = "progresja: pula Trickow rosnie na 1/4/8/12/16, nigdy nie maleje, wiersze maja liczbowe pola", layer = "DATA", run = function(ctx, done)
    local I = "S.EXTRA.PROG.RESOURCE."
    local grow = {}
    for l = 1, 20 do
        local r = (PD.levels[l] or {}).resource
        ctx:Check(I .. "TYPE." .. l, "poz. " .. l .. ": resource liczba lub nil", r == nil or type(r) == "number", "liczba", s(r))
        if r ~= nil and r ~= 0 then grow[#grow + 1] = l .. "+" .. r end
        if r ~= nil then ctx:Check(I .. "NONNEG." .. l, "poz. " .. l .. ": przyrost puli >= 0", r >= 0, ">= 0", s(r)) end
    end
    local g = R.balance.TRICKS_PER_LEVEL
    local want = ("1+%d,4+%d,8+%d,12+%d,16+%d"):format(g, g, g, g, g)
    eq(ctx, I .. "GROW", "przyrosty puli: poz. 1/4/8/12/16 (TRICKS_PER_LEVEL)", table.concat(grow, ","), want)
    -- poziomy z pasywka rzeczy "wybor" (SelectPassives)
    for l = 1, 20 do
        local row = PD.levels[l] or {}
        ctx:Check(I .. "ROW." .. l, "poz. " .. l .. ": wiersz istnieje i ma listy", type(row) == "table" and type(row.passivesAdded or {}) == "table" and type(row.spells or {}) == "table", "tak", s(type(row)))
    end
    done()
end})

-- Wybor A (Tempo / Showman): ta sama lista na poz. 3 i 9, po 1 pasywce. Gra nie pokazuje pasywek, ktore postac juz ma
-- (wzorzec vanilli: Fighter poz. 1 i Champion poz. 10, SelectPassives(da3203d8-...,1,FightingStyle), SharedDev
-- Progressions.lsx:1169 i :1369), wiec na 9 zostaje tylko pasywka niewybrana na 3: od poz. 9 postac ma obie (Wielki pokaz na 18 dziala).
T.Add("static", {id = "S.EXTRA.CHOICE_A_BOTH", name = "wybor A: poz. 3 i 9 z tej samej listy, od 9 Tempo i Showman", layer = "P3", run = function(ctx, done)
    local ch = (R.choices or {}).A or {}
    local function sel(l) return tostring((PD.levels[l] or {}).selectors or "") end
    local function listOf(l) return sel(l):match("SelectPassives%(([%x%-]+),1," .. (ch.selector or "?") .. "%)") end
    local a3, a9 = listOf(3), listOf(9)
    ctx:Check("S.EXTRA.CHOICE_A_BOTH.SAME_LIST", "poz. 3 i 9: ta sama lista, po 1", a3 ~= nil and a3 == a9, "ta sama lista", tostring(a3) .. " / " .. tostring(a9))
    ctx:Check("S.EXTRA.CHOICE_A_BOTH.TWO", "lista A ma dokladnie 2 pasywki i 2 wybory (obie do poz. 9)", #(ch.pasywki or {}) == 2 and #(ch.poziomy or {}) == 2,
        "2 pasywki, 2 poziomy", #(ch.pasywki or {}) .. ", " .. #(ch.poziomy or {}))
    local late = false
    for l = 10, 20 do if listOf(l) then late = true end end
    ctx:Check("S.EXTRA.CHOICE_A_BOTH.NO_LATER", "brak trzeciego wyboru A po poz. 9", not late, "brak", late and "jest" or "brak")
    done()
end})

-- ================================================================ Pakiet 2: Korozja, Porazenie, Okaleczenie
local Shock = Ext.Require("Mechanics/Shock.lua")
T.Add("state", {id = "ST.EXTRA.PAKIET2", name = "Pakiet 2: kubek Okaleczenia, jeden rzut Porazenia na cel, tiki Korozji, koszt wariantu, Prestiz", layer = "P4", run = function(ctx, done)
    local I = "ST.EXTRA.PAKIET2."
    local F = {}
    for _, f in ipairs(R.debuffFamilies) do F[f.id] = f end
    -- CUP.MAIMED: rodzina z 1 poziomem: nowe = CUP_ADD_TURNS, ponowne +CUP_ADD_TURNS, maks CUP_MAX_TURNS, zawsze AT_MAIMED
    local A, MAX = R.balance.CUP_ADD_TURNS, R.balance.CUP_MAX_TURNS
    local d1 = DR.Decide(F, {"MAIMED"}, {}, {noRoll = true, add = A})
    eq(ctx, I .. "CUP.MAIMED.NEW", "nowe Okaleczenie: AT_MAIMED, " .. A .. " tury", s(d1.apply[1]) .. "/" .. s(d1.items[1].turns), "AT_MAIMED/" .. A)
    local d2 = DR.Decide(F, {"MAIMED"}, {MAIMED = {level = 1, turns = 1}}, {noRoll = true, add = A})
    eq(ctx, I .. "CUP.MAIMED.ADD", "ponowne: +" .. A .. " tury", s(d2.apply[1]) .. "/" .. s(d2.items[1].turns), "AT_MAIMED/" .. (1 + A))
    local d3 = DR.Decide(F, {"MAIMED"}, {MAIMED = {level = 1, turns = MAX}}, {noRoll = true, add = A})
    eq(ctx, I .. "CUP.MAIMED.CAP", "przy maksimum tur: nie rosnie ponad CUP_MAX_TURNS", s(d3.items[1].turns), MAX)
    eq(ctx, I .. "CUP.MAIMED.NOROLL", "bez k20: nie rzucano", s(d1.rolled), "false")
    -- SHOCK.ONCE: jeden rzut na (klucz uzycia, cel); inny klucz = nowy rzut; inny cel = nowy rzut
    local set = {}
    eq(ctx, I .. "SHOCK.ONCE.1", "pierwszy strzal: rzut", Shock.Claim(set, "plan#1", "T1", 0), true)
    eq(ctx, I .. "SHOCK.ONCE.2", "drugi i trzeci strzal tego samego uzycia w ten sam cel: bez rzutu", s(Shock.Claim(set, "plan#1", "T1", 1)) .. "/" .. s(Shock.Claim(set, "plan#1", "T1", 2)), "false/false")
    eq(ctx, I .. "SHOCK.ONCE.CAST2", "drugie uzycie skilla (inny klucz): znowu rzut", Shock.Claim(set, "plan#2", "T1", 3), true)
    eq(ctx, I .. "SHOCK.ONCE.TARGET", "inny cel tego samego uzycia: rzut", Shock.Claim(set, "plan#1", "T2", 4), true)
    eq(ctx, I .. "SHOCK.PRUNE", "stare wpisy sa usuwane", Shock.Prune(set, 4 + Shock.KEEP_MS + 1, Shock.KEEP_MS) >= 3, true)
    -- DETO.CORROSION: Korozja III przez 3 tury = 2 kosci/tik (DOT_DICE_CORROSION[3]) x 3 = 6k4; Porazenie III x 3 = 9k6
    local pl = {}
    for _, t in ipairs(Deto.PlanTicks({{"AT_CORROSION_III", 3}, {"AT_SHOCK_III", 3}})) do pl[t.status] = t.dice end
    local cd = R.balance.DOT_DICE_CORROSION[3] * 3
    eq(ctx, I .. "DETO.CORROSION", "Korozja III x 3 tury: kosci z DOT_DICE_CORROSION", s(pl["AT_DETO_TICK_CORROSION_" .. cd]), s(cd))
    eq(ctx, I .. "DETO.SHOCK", "Porazenie III x 3 tury = 9 kosci", s(pl.AT_DETO_TICK_SHOCK_9), "9")
    -- DETO.READY: Zguba i Okaleczenie poza progiem, nowe rodziny licza sie
    local function hs(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return function(x) return t[x] == true end end
    eq(ctx, I .. "DETO.READY.NO", "Krwawienie + Zguba + Okaleczenie: nie gotowy", Deto.Ready(hs("AT_BLEEDING_I", "AT_BANE_I", "AT_MAIMED")), false)
    eq(ctx, I .. "DETO.READY.YES", "Krwawienie + Korozja + Porazenie: gotowy", Deto.Ready(hs("AT_BLEEDING_I", "AT_CORROSION_I", "AT_SHOCK_I")), true)
    eq(ctx, I .. "DETO.BANE_REMOVED", "Zguba nadal zdejmowana Prestizem (grupa w GROUPS)", (function() for _, g in ipairs(Deto.GROUPS) do for _, st in ipairs(g) do if st == "AT_BANE_I" then return true end end end return false end)(), true)
    -- PIERCING.POOL: pula = 5 rodzin DoT, bez Zguby i Okaleczenia
    local ids = {}
    for _, f in ipairs(Piercing.FAMS) do ids[#ids + 1] = f.id end
    eq(ctx, I .. "PIERCING.POOL", "pula Przebicia", table.concat(ids, ","), "BLEEDING,POISONED,BURNING,CORROSION,SHOCK")
    -- COST.VARIANT: koszt wariantu z rejestru
    eq(ctx, I .. "COST.VARIANT", "Rozdanie Porazenie / Krwawienie / Deszcz Porazenie / Deszcz Zgnilizna",
        U.TricksCost("AT_Lacerating_Shock") .. "/" .. U.TricksCost("AT_Lacerating_Bleed") .. "/" .. U.TricksCost("AT_Volley_Shock") .. "/" .. U.TricksCost("AT_Volley_Rot"),
        R.balance.COST_LACERATING_SHOCK .. "/" .. R.balance.COST_LACERATING .. "/" .. R.balance.COST_VOLLEY_SHOCK .. "/" .. R.balance.COST_VOLLEY)
    done()
end})

-- ================================================================ Porazenie: wersja zapasowa rzutu w Lua (Mechanics/ShockFallback.lua)
local FB = Ext.Require("Mechanics/ShockFallback.lua")
T.Add("state", {id = "ST.SHOCKFB", name = "Porazenie, wersja zapasowa: domyslnie OFF = AT_SHOCK_SAVE; ON = rzut Lua (porazka AT_SHOCK_FAILED, sukces nic); DC i wynik", layer = "P4", run = function(ctx, done)
    local I = "ST.SHOCKFB."
    -- czyste: DC = SHOCK_SAVE_DC_BASE + bieglosc strzelca + mod. Charyzmy; wynik = k20 + Kon + (bieglosc, jesli biegly) >= ST
    local base = R.balance.SHOCK_SAVE_DC_BASE
    eq(ctx, I .. "DC", "ST = baza + bieglosc + Cha", FB.DC(base, 3, 2), base + 5)
    eq(ctx, I .. "DC.NEG", "ujemny mod. Charyzmy", FB.DC(base, 2, -1), base + 1)
    local dc = base + 3
    local a = FB.Save({dc = dc, conMod = 1, profBonus = 3, proficient = false}, dc - 1)
    eq(ctx, I .. "SAVE.FAIL", "bez bieglosci: k20 + Kon = ST - 1 + 1 -> zdany tylko przy >= ST", s(a.total) .. "/" .. s(a.saved), s(dc) .. "/true")
    local b = FB.Save({dc = dc, conMod = 1, profBonus = 3, proficient = false}, dc - 2)
    eq(ctx, I .. "SAVE.BELOW", "o 1 ponizej ST: oblany", b.saved, false)
    local c = FB.Save({dc = dc, conMod = 1, profBonus = 3, proficient = true}, dc - 4)
    eq(ctx, I .. "SAVE.PROF", "biegly: bonus = Kon + bieglosc, rowno z ST = zdany", s(c.bonus) .. "/" .. s(c.saved), "4/true")
    local d = FB.Save({dc = dc, conMod = 0, profBonus = 3, proficient = true}, 1)
    eq(ctx, I .. "SAVE.NAT1", "k20 = 1 bez auto-porazki ani auto-sukcesu (liczy suma)", d.saved, 1 + 3 >= dc)
    -- stan: domyslnie wylaczone
    FB.SetEnabled(false)
    eq(ctx, I .. "DEFAULT", "domyslnie wylaczone", FB.Enabled(), false)
    -- Shock.Try: OFF -> AT_SHOCK_SAVE; ON -> rzut Lua
    local calls = {}
    local realOsi = U.Osi
    U.Osi = function(name, ...)
        if name == "ApplyStatus" then calls[#calls + 1] = {...} return true end
        return realOsi(name, ...)
    end
    local inp = {dc = dc, conMod = 0, profBonus = 2, proficient = false}
    local oldGather = FB.Gather
    FB.Gather = function() return inp, {} end
    local ok, err = pcall(function()
        Shock.Clear()
        Shock.Try("SRC", "TGT-1", "k1")
        eq(ctx, I .. "OFF.APPLY", "OFF: nakladany AT_SHOCK_SAVE (rzut w danych)", s(calls[1] and calls[1][2]) .. "/" .. #calls, "AT_SHOCK_SAVE/1")
        FB.SetEnabled(true)
        eq(ctx, I .. "ON.FLAG", "ON: flaga w stanie", FB.Enabled(), true)
        calls = {}
        FB.SetRng(function() return 1 end)
        Shock.Try("SRC", "TGT-2", "k2")
        eq(ctx, I .. "ON.FAIL", "ON, oblany rzut: tylko AT_SHOCK_FAILED, zrodlo = strzelec", s(calls[1] and calls[1][2]) .. "/" .. s(calls[1] and calls[1][5]) .. "/" .. #calls, "AT_SHOCK_FAILED/SRC/1")
        calls = {}
        FB.SetRng(function() return 20 end)
        Shock.Try("SRC", "TGT-3", "k3")
        eq(ctx, I .. "ON.SAVED", "ON, zdany rzut: brak statusu", #calls, 0)
        calls = {}
        Shock.Try("SRC", "TGT-3", "k3")
        eq(ctx, I .. "ON.ONCE", "ON: nadal jeden rzut na cel i uzycie (Claim)", #calls, 0)
    end)
    FB.SetRng(nil); FB.Gather = oldGather; U.Osi = realOsi; FB.SetEnabled(false); Shock.Clear()
    ctx:Check(I .. "NOERR", "test bez bledu", ok, "true", tostring(ok) .. " " .. tostring(err or ""))
    eq(ctx, I .. "RESTORED", "po tescie wylaczone", FB.Enabled(), false)
    done()
end})

-- Regresja z gry 2026-12-11: string.format("%d") z liczba niecalkowita (pula Trikow bywa floatem) wywalal listener TurnStarted (Tempo.lua).
-- U.Num to bezpieczny format do logow: calkowita bez ulamka, inna z max 2 miejscami, nil = "?".
T.AddSync("state", {id = "ST.EXTRA.LOG_NUM", name = "U.Num: log liczby bez bledu dla floatow (Tempo.lua %d)", layer = "L3", check = function()
    local ok, line = pcall(function() return ("tempo: +%s, Tricki %s -> %s"):format(U.Num(2.5), U.Num(17.0), U.Num(14.75)) end)
    local got = table.concat({U.Num(17.0), U.Num(2.5), U.Num(0), U.Num(-3.0), U.Num(1.005 * 0 + 0.3333), U.Num(nil), U.Num("x")}, "|")
    local want = "17|2.5|0|-3|0.33|?|?"
    local fine = ok and line == "tempo: +2.5, Tricki 17 -> 14.75" and got == want
    return fine and "PASS" or "FAIL", want, got .. " / " .. tostring(line)
end})

return true
