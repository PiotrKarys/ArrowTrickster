-- Scenariusze brzegowe v1.0 (docs/archiwum/audyty/AUDYT_DO_ZROBIENIA.md sekcje 3-4) w atrapie offline:
--   python -P tools/offline/run_tests.py --level 20 --exec tools/offline/sim_klasa_v1_brzegowe.lua
-- Tempo R6, Detonator (okno 3 s, 3 DoT-y), Uklon + Szybkie sztuczki, Kurtyna, Publicznosc, Wielki final, As w rekawie.
-- Linie "FAIL" = rozbieznosc mechaniki z audytem (opis: docs/TESTY_OFFLINE_BRZEGOWE.md). Nie zmienia mechanik.
local U = Ext.Require("Core/Util.lua")
local C = Ext.Require("Core/Constants.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local Shield = Ext.Require("Mechanics/Shield.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local Aud = Ext.Require("Mechanics/Audience.lua")
Ext.Require("Mechanics/GrandFinale.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
local Wt = Ext.Require("Tests/Watch.lua")

local nfail = 0
local function check(label, cond, extra)
    if not cond then nfail = nfail + 1 end
    print((cond and "PASS " or "FAIL ") .. label .. ((not cond and extra) and (" [" .. tostring(extra) .. "]") or ""))
end
local function calls(name, target, status)
    local n = 0
    for _, c in ipairs(OSI_CALLS) do
        if c.name == name and (target == nil or tostring(c.args[1]):find(target, 1, true)) and (status == nil or c.args[2] == status) then n = n + 1 end
    end
    return n
end

local seq = 0
local function uuid(prefix)
    seq = seq + 1
    return ("%s0000000-0000-0000-0000-%012d"):format(prefix, seq)
end
-- Nowy AT (poz. 20) z pasywkami i pula Trickow.
local function mkAT(passives, tricks, max, combat)
    local g = uuid("a")
    local c = W_ADD(g, {level = 20, combat = combat})
    for _, p in ipairs(passives) do c.passives[p] = true end
    c.res[C.RESOURCE_UUID] = {{Amount = tricks, MaxAmount = max or 20}}
    return c
end
local function mkEnemy(combat) return W_ADD(uuid("e"), {enemy = true, combat = combat}) end
local function tricks(c) return c.res[C.RESOURCE_UUID][1].Amount end
local function setTricks(c, n) c.res[C.RESOURCE_UUID][1].Amount = n end

------------------------------------------------------------------ 1. Tempo R6
print("-- Tempo R6")
-- a) tor normalny: EnteredCombat -> TurnStarted (+1), koniec z 0 -> +3, koniec z 2 -> +2
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Tempo"}, 5, 30, cmb)
    DISPATCH("EnteredCombat", A.g, cmb)
    DISPATCH("CombatRoundStarted", cmb, 1)
    DISPATCH("TurnStarted", A.g)
    check("Tempo normalnie: tura 1 = +1", tricks(A) == 6, tricks(A))
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 2); DISPATCH("TurnStarted", A.g)
    check("Tempo normalnie: tura 2 po 0 Trickach = +3", tricks(A) == 3, tricks(A))
    setTricks(A, 2); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 3); DISPATCH("TurnStarted", A.g)
    check("Tempo normalnie: tura 3 po 2 Trickach = +2", tricks(A) == 4, tricks(A))
end
-- b) R6: TurnStarted PRZED EnteredCombat (walka otwarta wlasnym atakiem), ta sama walka
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Tempo"}, 5, 30, cmb)
    DISPATCH("CombatRoundStarted", cmb, 1)
    DISPATCH("TurnStarted", A.g)                    -- wyprzedza EnteredCombat
    check("R6 otwarcie: pierwszy TurnStarted bez EnteredCombat = +1", tricks(A) == 6, tricks(A))
    DISPATCH("EnteredCombat", A.g, cmb)             -- ~20 ms pozniej
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 2); DISPATCH("TurnStarted", A.g)
    check("R6 otwarcie: tura 2 po 0 Trickach = +3 (nie +1)", tricks(A) == 3, tricks(A))
    setTricks(A, 1); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 3); DISPATCH("TurnStarted", A.g)
    check("R6 otwarcie: tura 3 po 1 Tricku = +2", tricks(A) == 3, tricks(A))
end
-- c) R6: dolaczenie do cudzej walki (postac juz w walce wg Osiris, pierwszy zdarzenie to TurnStarted)
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Tempo"}, 8, 30, cmb)
    DISPATCH("CombatRoundStarted", cmb, 3)
    DISPATCH("TurnStarted", A.g)
    check("R6 dolaczenie: TurnStarted bez EnteredCombat = +1", tricks(A) == 9, tricks(A))
    DISPATCH("EnteredCombat", A.g, cmb)
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 4); DISPATCH("TurnStarted", A.g)
    check("R6 dolaczenie: nastepna tura = +3", tricks(A) == 3, tricks(A))
end
-- d) R6: EnteredCombat po TurnStarted, ale TurnEnded juz byl (st.inTurn = false, lastKey ustawiony)
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Tempo"}, 5, 30, cmb)
    DISPATCH("CombatRoundStarted", cmb, 1)
    DISPATCH("TurnStarted", A.g)
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    DISPATCH("EnteredCombat", A.g, cmb)             -- bardzo opozniony EnteredCombat
    DISPATCH("CombatRoundStarted", cmb, 2); DISPATCH("TurnStarted", A.g)
    check("R6 opozniony EnteredCombat po TurnEnded: tura 2 = +3", tricks(A) == 3, tricks(A))
end
-- e) inna walka: EnteredCombat z INNYM guidem resetuje (pierwsza tura nowej walki = +1)
do
    local cmb1, cmb2 = uuid("c"), uuid("c")
    local A = mkAT({"AT_Tempo"}, 5, 30, cmb1)
    DISPATCH("CombatRoundStarted", cmb1, 1); DISPATCH("TurnStarted", A.g)
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    A.combat = cmb2
    DISPATCH("EnteredCombat", A.g, cmb2)
    DISPATCH("CombatRoundStarted", cmb2, 1); DISPATCH("TurnStarted", A.g)
    check("Tempo: nowa walka (inny guid) = pierwsza tura +1", tricks(A) == 1, tricks(A))
end
-- f) atak w poprzedniej turze kasuje Tempo (znacznik), straznik kasuje Tempo, limit puli
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Tempo"}, 5, 30, cmb)
    DISPATCH("EnteredCombat", A.g, cmb); DISPATCH("CombatRoundStarted", cmb, 1); DISPATCH("TurnStarted", A.g)
    A.statuses.AT_TEMPO_ATTACKED = {turns = -1}
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 2); DISPATCH("TurnStarted", A.g)
    check("Tempo: zwykly atak w poprzedniej turze = 0", tricks(A) == 0, tricks(A))
    check("Tempo: znacznik ataku zdjety po turze", A.statuses.AT_TEMPO_ATTACKED == nil)
    setTricks(A, 0); DISPATCH("TurnEnded", A.g)
    DISPATCH("CombatRoundStarted", cmb, 3); DISPATCH("TurnStarted", A.g)
    check("Tempo: tura bez ataku po 0 Trickach = +3 (Straznik nie kasuje, autor 2026-12-03)", tricks(A) == 3, tricks(A))
    -- przyciecie do maksimum
    local B = mkAT({"AT_Tempo"}, 19, 20, cmb)
    DISPATCH("EnteredCombat", B.g, cmb); DISPATCH("TurnStarted", B.g)
    check("Tempo: nie ponad maksimum puli (19/20 + 1 = 20)", tricks(B) == 20, tricks(B))
end
-- g) podwojny TurnStarted (E11) nie wyplaca drugi raz
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Tempo"}, 5, 30, cmb)
    DISPATCH("EnteredCombat", A.g, cmb); DISPATCH("CombatRoundStarted", cmb, 1)
    DISPATCH("TurnStarted", A.g); DISPATCH("TurnStarted", A.g)
    check("Tempo E11: podwojny TurnStarted = jedna wyplata", tricks(A) == 6, tricks(A))
end

------------------------------------------------------------------ 2. Detonator
print("-- Detonator")
local function mkTarget(cmb) return mkEnemy(cmb) end
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Bow"}, 10, 30, cmb)
    local T = mkTarget(cmb)
    -- 3 DoT-y z tej samej rodziny (I i II) = 1 grupa, nie gotowy
    T.statuses.AT_BLEEDING_I = {turns = 2, src = A.g}
    T.statuses.AT_BLEEDING_II = {turns = 2, src = A.g}
    T.statuses.AT_POISONED_I = {turns = 2, src = A.g}
    Deto.Refresh(T.g, A.g, "sim")
    check("Detonator: 2 rodziny DoT (I+II tej samej liczy sie raz) = nie gotowy", T.statuses.AT_DETONABLE == nil)
    T.statuses.AT_BURNING_I = {turns = 2, src = A.g}
    Deto.Refresh(T.g, A.g, "sim")
    check("Detonator: 3 rozne rodziny DoT = gotowy", T.statuses.AT_DETONABLE ~= nil)
    -- 2026-12-04: zrodlo nie ma znaczenia; DoT spoza AT (vanilla BURNING) nie liczy sie
    local T2 = mkTarget(cmb)
    T2.statuses.AT_BLEEDING_I = {turns = 2, src = A.g}
    T2.statuses.AT_POISONED_I = {turns = 2, src = A.g}
    T2.statuses.BURNING = {turns = 2, src = uuid("x")}
    Deto.Refresh(T2.g, A.g, "sim")
    check("Detonator: trzeci DoT spoza AT (vanilla) nie daje gotowosci", T2.statuses.AT_DETONABLE == nil)
    -- zdjecie jednego DoT-a zdejmuje znacznik
    T.statuses.AT_BURNING_I = nil
    Deto.Refresh(T.g, A.g, "sim")
    check("Detonator: zdjecie DoT-a zdejmuje znacznik gotowosci", T.statuses.AT_DETONABLE == nil)
    -- cel z 0 debuffow: cios bez obrazen i bez Mocy
    local T0 = mkTarget(cmb)
    local p = Deto.OnHit(T0.g, A.g)
    check("Detonator: cios w czysty cel = bez obrazen i bez Mocy", p.dmg == nil and p.moc == false and p.count == 0)
end
-- okno 3 s zwrotu za zabojstwo: 3000 ms tak, 3001 nie, inny cel nie, drugi raz nie
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Bow"}, 10, 30, cmb)
    -- 2026-12-10: zwrot raz na runde walki -> kazdy przypadek w nowej rundzie (CombatRoundStarted)
    local rnd = 100
    local function nextRound() rnd = rnd + 1 DISPATCH("CombatRoundStarted", cmb, rnd) end
    local function hitAndKill(delay, victimIsTarget)
        nextRound()
        local T = mkTarget(cmb)
        T.statuses.AT_BLEEDING_I = {turns = 2, src = A.g}
        T.statuses.AT_POISONED_I = {turns = 2, src = A.g}
        T.statuses.AT_BURNING_I = {turns = 2, src = A.g}
        Deto.OnHit(T.g, A.g)
        CLOCK = CLOCK + delay
        local before = calls("ApplyStatus", A.g, "AT_DETO_REFUND")
        local V = victimIsTarget and T or mkTarget(cmb)
        DISPATCH("KilledBy", V.g, A.g, A.g, 0)
        return calls("ApplyStatus", A.g, "AT_DETO_REFUND") - before
    end
    check("Detonator: zabojstwo w 0 ms = zwrot", hitAndKill(0, true) == 1)
    check("Detonator: zabojstwo w 3000 ms = zwrot (granica wlacznie)", hitAndKill(3000, true) == 1)
    check("Detonator: zabojstwo w 3001 ms = brak zwrotu", hitAndKill(3001, true) == 0)
    check("Detonator: zabojstwo innego celu = brak zwrotu", hitAndKill(100, false) == 0)
    -- ten sam cel dwa razy: zwrot tylko raz
    nextRound()
    local T = mkTarget(cmb)
    T.statuses.AT_BLEEDING_I = {turns = 2, src = A.g}
    Deto.OnHit(T.g, A.g)
    local b = calls("ApplyStatus", A.g, "AT_DETO_REFUND")
    DISPATCH("KilledBy", T.g, A.g, A.g, 0)
    DISPATCH("KilledBy", T.g, A.g, A.g, 0)
    check("Detonator: dwa KilledBy tego samego celu = jeden zwrot", calls("ApplyStatus", A.g, "AT_DETO_REFUND") - b == 1)
    -- 2026-12-10: drugi cios i zabojstwo w tej samej rundzie = bez zwrotu; nastepna runda = zwrot
    local T2 = mkTarget(cmb)
    T2.statuses.AT_BLEEDING_I = {turns = 2, src = A.g}
    Deto.OnHit(T2.g, A.g)
    local b2 = calls("ApplyStatus", A.g, "AT_DETO_REFUND")
    DISPATCH("KilledBy", T2.g, A.g, A.g, 0)
    check("Detonator: drugie zabojstwo w tej samej rundzie = brak zwrotu", calls("ApplyStatus", A.g, "AT_DETO_REFUND") - b2 == 0)
    check("Detonator: zabojstwo w nastepnej rundzie = zwrot", hitAndKill(0, true) == 1)
    -- plan obrazen dla wielu debuffow (bez limitu 7 statusow, przyciecie do ostatniego)
    check("Detonator: PlanHit(9) przycina do AT_DETO_D10_7 i oznacza over", Deto.PlanHit(9).dmg == "AT_DETO_D10_7" and Deto.PlanHit(9).over == true)
    -- tiki: DoT z 0 tur pominiety, limit kosci
    local pl = Deto.PlanTicks({{"AT_BLEEDING_I", 0}, {"AT_POISONED_I", 30}})
    check("Detonator: PlanTicks pomija 0 tur i przycina do TICK_MAX", #pl == 1 and pl[1].capped == true and pl[1].dice == Deto.TICK_MAX)
end

------------------------------------------------------------------ 3. Uklon + Szybkie sztuczki (warstwy kosztu, Wyrocznia)
print("-- Uklon + Szybkie sztuczki")
do
    local sp = "AT_Lacerating_Bleed"
    local base = Wt.CostOf(sp)
    local plain = Wt.Expected(sp, base, {})
    local bow = Wt.Expected(sp, base, {bow = true})
    local q1 = Wt.Expected(sp, base, {quick = true, quickCost = 1})
    local qb1 = Wt.Expected(sp, base, {quick = true, quickCost = 1, bow = true})
    local qb4 = Wt.Expected(sp, base, {quick = true, quickCost = 4, bow = true})
    local qs0 = Wt.Expected(sp, base, {quick = true, quickCost = 0, shadow = true})
    check("Koszt: Uklon sam = 0 Trickow (warstwa uklon)", bow.tricks == 0, bow.tricks)
    check("Koszt: Szybkie(1) bez Uklonu = baza + 1, 0 AP", q1.tricks == base.tricks + 1 and q1.ap == 0, q1.tricks .. "/" .. tostring(q1.ap))
    -- Z1 (decyzja autora 2026-12-05): Uklon wygrywa z Szybkimi sztuczkami - bez bazy i bez doplaty (AT_QUICK_BOW_N = 0), 0 AP
    check("Koszt: Uklon + Szybkie(1) = 0 Trickow, 0 AP (Z1)", qb1.tricks == 0 and qb1.ap == 0, qb1.tricks .. "/" .. tostring(qb1.ap))
    check("Koszt: Uklon + Szybkie(4) = 0 Trickow (Z1)", qb4.tricks == 0, qb4.tricks)
    check("Koszt: warstwy rozlaczne - Szybkie z Uklonem nie wymaga cienia", qs0.layer ~= qb1.layer)
    -- tabela QuickCost w turze: 1/2/4/8/8 (uzycia 1..5) i monotonicznosc
    local row = {}
    for u = 0, 4 do row[#row + 1] = TC.QuickCost(u) end   -- QuickCost(u) = doplata kolejnego uzycia po u uzyciach
    check("Szybkie sztuczki: doplata 1,2,4,8,8 dla uzyc 1..5 (jest " .. table.concat(row, ",") .. ")", table.concat(row, ",") == "1,2,4,8,8")
    -- Uklon: zjadany tylko przez skill z grupa; Detonator nie
    local H = mkAT({"AT_Bow", "AT_Showman"}, 10, 30, uuid("c"))
    DISPATCH("TurnStarted", H.g)
    H.statuses.AT_BOW_FREE = {turns = 1, src = H.g}
    DISPATCH("UsingSpell", H.g, "AT_Detonator", "", "", 0); DISPATCH("CastedSpell", H.g, "AT_Detonator", "", "", 0)
    check("Uklon: Detonator (nawet z Szybkimi) nie zjada AT_BOW_FREE", H.statuses.AT_BOW_FREE ~= nil)
    check("Uklon: Bow.Consumes(Detonator) = false", Bow.Consumes(TC.Classify("AT_Detonator")) == false)
    -- Uklon ze statusem AT_QUICK_ON w turze: skill zjada Uklon raz, drugi skill nie ma Uklonu
    DISPATCH("UsingSpell", H.g, sp, "", "", 0); DISPATCH("CastedSpell", H.g, sp, "", "", 0)
    check("Uklon: pierwszy skill zjada AT_BOW_FREE", H.statuses.AT_BOW_FREE == nil)
    local st = TC.Get(H.g)
    DISPATCH("UsingSpell", H.g, sp, "", "", 0); DISPATCH("CastedSpell", H.g, sp, "", "", 0)
    check("Uklon: drugi skill nie psuje stanu (nadal brak AT_BOW_FREE)", H.statuses.AT_BOW_FREE == nil)
end

------------------------------------------------------------------ 4. Kurtyna: limit 4 x poziom
print("-- Kurtyna")
do
    local fake = {temp = 0, maxTemp = 0, level = 20, curtain = true, passive = true, combat = "cmb-K", inCombat = true, store = {}, written = {}}
    local env = {
        hasPassive = function() return fake.passive end, inCombat = function() return fake.inCombat end,
        curtain = function() return fake.curtain end, level = function() return fake.level end,
        mods = function() return 3, 3 end, combat = function() return fake.combat end,
        temp = function() return fake.temp, fake.maxTemp end,
        writeTemp = function(_, t, m) fake.temp, fake.maxTemp = t, m; fake.written[#fake.written + 1] = t; return true end,
        mark = function() end,
        get = function(g, f) return fake.store[g .. f] end, set = function(g, f, v) fake.store[g .. f] = v end,
    }
    Shield.SetEnv(env)
    local g = uuid("a")
    -- limit: Kurtyna 4 x 20 = 80, bez Kurtyny 3 x 20 = 60
    check("Kurtyna: Cap(20, true) = 80, Cap(20, false) = 60", Shield.Cap(20, true) == 80 and Shield.Cap(20, false) == 60)
    check("Kurtyna: poziom 0 = limit 0", Shield.Cap(0, true) == 0)
    -- start walki: 2 Tricki x (3+3) = 12
    Shield.Curtain(g, "cmb-K", "sim")
    check("Kurtyna: start walki = 2 x (Zr+Cha) = 12 temp HP", fake.temp == 12, fake.temp)
    -- raz na walke
    Shield.Curtain(g, "cmb-K", "sim")
    check("Kurtyna: druga proba w tej samej walce nic nie daje", fake.temp == 12, fake.temp)
    -- dojscie do limitu 80: kolejne wydatki
    for _ = 1, 20 do Shield.OnSpent(g, 3, "sim") end
    local last = Shield.Last(g)
    check("Kurtyna: suma nadana nie przekracza 80 (jest " .. tostring(last and last.granted) .. ")", last and last.granted <= 80 and last.granted == 80, last and last.granted)
    local r = Shield.OnSpent(g, 1, "sim")
    check("Kurtyna: po limicie kolejny wydatek = capped", r == "capped", r)
    check("Kurtyna: temp HP nie rosnie ponad limit (<= 80)", fake.temp <= 80, fake.temp)
    -- brak Kurtyny: limit 60 i brak startowej Tarczy
    fake.curtain, fake.temp, fake.maxTemp, fake.combat = false, 0, 0, "cmb-L"
    local g2 = uuid("a")
    check("Kurtyna: bez pasywki Curtain() = none", Shield.Curtain(g2, "cmb-L", "sim") == "none" and fake.temp == 0)
    for _ = 1, 25 do Shield.OnSpent(g2, 3, "sim") end
    check("Kurtyna wylaczona: limit 3 x 20 = 60", (Shield.Last(g2) or {}).granted == 60, (Shield.Last(g2) or {}).granted)
    -- poza walka: Curtain nic nie robi, OnSpent poza walka bez Tarczy
    fake.curtain, fake.inCombat, fake.temp, fake.combat = true, false, 0, "cmb-M"
    local g3 = uuid("a")
    Shield.Curtain(g3, "cmb-M", "sim")
    check("Kurtyna: poza walka (InCombat=false) bez Tarczy", fake.temp == 0, fake.temp)
    -- niski poziom: poziom 3 -> limit 12 = dokladnie Kurtyna 2 x 6
    fake.inCombat, fake.level, fake.temp, fake.maxTemp, fake.combat = true, 3, 0, 0, "cmb-N"
    local g4 = uuid("a")
    Shield.Curtain(g4, "cmb-N", "sim")
    check("Kurtyna: poz. 3 limit 12 = start 12 (bez przyciecia)", fake.temp == 12, fake.temp)
    local r4 = Shield.OnSpent(g4, 1, "sim")
    check("Kurtyna: poz. 3 po starcie limit wyczerpany", r4 == "capped", r4)
    Shield.ResetEnv()
end

------------------------------------------------------------------ 5. Publicznosc
print("-- Publicznosc")
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Audience"}, 5, 30, cmb)
    DISPATCH("EnteredCombat", A.g, cmb); DISPATCH("CombatRoundStarted", cmb, 1); DISPATCH("TurnStarted", A.g)
    local function kills(victim, mine)
        local b = calls("ApplyStatus", A.g, "AT_AUDIENCE_REFUND")
        DISPATCH("KilledBy", victim.g, A.g, A.g, 0)
        return calls("ApplyStatus", A.g, "AT_AUDIENCE_REFUND") - b
    end
    local V1 = mkEnemy(cmb); V1.statuses.AT_BANE_I = {turns = 2, src = A.g}
    check("Publicznosc: zabojstwo celu z moim debuffem = +1", kills(V1) == 1)
    local V2 = mkEnemy(cmb); V2.statuses.AT_BANE_I = {turns = 2, src = A.g}
    check("Publicznosc: drugie zabojstwo w tej samej rundzie = 0", kills(V2) == 0)
    -- runda 2: znowu mozna
    DISPATCH("TurnEnded", A.g); DISPATCH("CombatRoundStarted", cmb, 2); DISPATCH("TurnStarted", A.g)
    local V3 = mkEnemy(cmb); V3.statuses.AT_BANE_I = {turns = 2, src = A.g}
    check("Publicznosc: nowa runda = znowu +1", kills(V3) == 1)
    -- zabojstwo czystego celu
    DISPATCH("TurnEnded", A.g); DISPATCH("CombatRoundStarted", cmb, 3); DISPATCH("TurnStarted", A.g)
    local V4 = mkEnemy(cmb)
    check("Publicznosc: cel bez debuffa = 0", kills(V4) == 0)
    -- debuff cudzy (zrodlo spoza AT)
    local V5 = mkEnemy(cmb); V5.statuses.BLEEDING = {turns = 2, src = uuid("x")}
    check("Publicznosc: debuff spoza AT (vanilla) = 0", kills(V5) == 0)
    -- debuff zdjety tuz przed smiercia (zapas 2 s)
    local V6 = mkEnemy(cmb)
    DISPATCH("StatusRemoved", V6.g, "AT_BANE_I", A.g, 0)
    CLOCK = CLOCK + 1500
    check("Publicznosc: debuff zdjety 1,5 s przed smiercia (zapas) = +1", kills(V6) == 1)
    DISPATCH("TurnEnded", A.g); DISPATCH("CombatRoundStarted", cmb, 4); DISPATCH("TurnStarted", A.g)
    local V7 = mkEnemy(cmb)
    DISPATCH("StatusRemoved", V7.g, "AT_BANE_I", A.g, 0)
    CLOCK = CLOCK + 2500
    check("Publicznosc: debuff zdjety 2,5 s przed smiercia (po zapasie) = 0", kills(V7) == 0)
    -- sojusznik (nie wrog) z moim debuffem
    local V8 = W_ADD(uuid("e"), {enemy = false, combat = cmb}); V8.statuses.AT_BANE_I = {turns = 2, src = A.g}
    check("Publicznosc: zabity nie-wrog = 0", kills(V8) == 0)
    -- bez pasywki
    local B = mkAT({}, 5, 30, cmb)
    DISPATCH("CombatRoundStarted", cmb, 5); DISPATCH("TurnStarted", B.g)
    local V9 = mkEnemy(cmb); V9.statuses.AT_BANE_I = {turns = 2, src = B.g}
    local b9 = calls("ApplyStatus", B.g, "AT_AUDIENCE_REFUND")
    DISPATCH("KilledBy", V9.g, B.g, B.g, 0)
    check("Publicznosc: bez pasywki = 0", calls("ApplyStatus", B.g, "AT_AUDIENCE_REFUND") - b9 == 0)
    -- zabojstwo poza wlasna tura (tik): atakujacy to ktos inny, wlasciciel = AT
    DISPATCH("TurnEnded", A.g); DISPATCH("CombatRoundStarted", cmb, 6)
    local V10 = mkEnemy(cmb); V10.statuses.AT_BANE_I = {turns = 2, src = A.g}
    local b10 = calls("ApplyStatus", A.g, "AT_AUDIENCE_REFUND")
    DISPATCH("KilledBy", V10.g, A.g, V10.g, 0)   -- owner = AT, attacker = np. sam status
    check("Publicznosc: kill tikiem (owner = AT, poza jego tura) = +1", calls("ApplyStatus", A.g, "AT_AUDIENCE_REFUND") - b10 == 1)
end

------------------------------------------------------------------ 6. Wielki final
print("-- Wielki final")
do
    local function row(opts, from, to) local t = {} for u = from, to do t[#t + 1] = TC.QuickCost(u, opts) end return table.concat(t, ",") end
    check("Final: uzycia 0..6 od aktywacji w pustej turze = 0,0,0,1,4,8,8 (A2) (jest " .. row({finale = true, finaleAt = 0}, 0, 6) .. ")",
        row({finale = true, finaleAt = 0}, 0, 6) == "0,0,0,1,4,8,8")
    -- aktywacja po 2 uzyciach: doplata liczona od aktywacji (uzycia 2,3,4 darmowe)
    check("Final: aktywacja po 2 uzyciach: uzycia 2..7 = 0,0,0,1,4,8 (jest " .. row({finale = true, finaleAt = 2}, 2, 7) .. ")",
        row({finale = true, finaleAt = 2}, 2, 7) == "0,0,0,1,4,8")
    check("Final: uzycia sprzed aktywacji maja doplate 0 (n < 0 obciete)", TC.QuickCost(0, {finale = true, finaleAt = 2}) == 0)
    check("Final: bez finalu 1,2,4,8", row({}, 0, 3) == "1,2,4,8")
    -- pelen przebieg w tej samej turze: Szybkie x2, Final, Szybkie
    local cmb = uuid("c")
    local A = mkAT({"AT_Showman"}, 20, 30, cmb)
    DISPATCH("EnteredCombat", A.g, cmb); DISPATCH("CombatRoundStarted", cmb, 1); DISPATCH("TurnStarted", A.g)
    local st = TC.Get(A.g)
    check("Final: stan tury bez finalu na starcie", st and st.finale ~= true)
    A.statuses.AT_GRAND_FINALE = {turns = 1, src = A.g}
    DISPATCH("StatusApplied", A.g, "AT_GRAND_FINALE", A.g, 0)
    st = TC.Get(A.g)
    check("Final: StatusApplied w turze = pole finale w liczniku", st and st.finale == true)
    DISPATCH("TurnEnded", A.g)
    check("Final: koniec tury zdejmuje status AT_GRAND_FINALE", A.statuses.AT_GRAND_FINALE == nil)
    st = TC.Get(A.g)
    check("Final: koniec tury czysci pole finale", st and st.finale ~= true)
    -- poza tura: bez skutku
    local B = mkAT({"AT_Showman"}, 20, 30, cmb)
    DISPATCH("StatusApplied", B.g, "AT_GRAND_FINALE", B.g, 0)
    local stb = TC.Get(B.g)
    check("Final: aktywacja poza tura = bez skutku", stb == nil or stb.finale ~= true)
    -- Wyrocznia: finale + Uklon + Szybkie(0): 0 Trickow
    local sp = "AT_Lacerating_Bleed"
    local e0 = Wt.Expected(sp, Wt.CostOf(sp), {quick = true, quickCost = 0, bow = true})
    check("Final: Wyrocznia Uklon + Szybkie(0) = 0 Trickow, 0 AP", e0.tricks == 0 and e0.ap == 0, e0.tricks)
end

------------------------------------------------------------------ 7. As w rekawie
print("-- As w rekawie")
do
    local cmb = uuid("c")
    local A = mkAT({"AT_Moc"}, 5, 30, cmb)
    local T = mkEnemy(cmb)
    -- trafienie oznaczonego celu bez mojego debuffa: bez zwrotu
    local b = calls("ApplyStatus", A.g, "AT_ACE_REFUND")
    DISPATCH("StatusApplied", T.g, "AT_ACE_EV", A.g, 0)
    check("As: AT_ACE_EV na czystym celu = bez zwrotu", calls("ApplyStatus", A.g, "AT_ACE_REFUND") == b)
    -- debuff dodany w tym samym strzale po AT_ACE_EV (kolejnosc zdarzen): na celu juz jest -> zwrot
    T.statuses.AT_BLEEDING_I = {turns = 2, src = A.g}
    DISPATCH("StatusApplied", T.g, "AT_ACE_EV", A.g, 0)
    check("As: AT_ACE_EV na celu z moim debuffem = +1", calls("ApplyStatus", A.g, "AT_ACE_REFUND") == b + 1)
    -- bez Atutu sztukmistrza (AT_Moc)
    local N = mkAT({}, 5, 30, cmb)
    local bn = calls("ApplyStatus", N.g, "AT_ACE_REFUND")
    DISPATCH("StatusApplied", T.g, "AT_ACE_EV", N.g, 0)
    check("As: bez AT_Moc = bez zwrotu", calls("ApplyStatus", N.g, "AT_ACE_REFUND") == bn)
    -- zrodlo zdarzenia nie-AT
    local X = uuid("x")
    local bx = #OSI_CALLS
    DISPATCH("StatusApplied", T.g, "AT_ACE_EV", X, 0)
    check("As: zrodlo AT_ACE_EV spoza AT = bez zwrotu", calls("ApplyStatus", X, "AT_ACE_REFUND") == 0)
    -- debuff cudzy
    local T3 = mkEnemy(cmb); T3.statuses.BLEEDING = {turns = 2, src = uuid("x")}
    local b3 = calls("ApplyStatus", A.g, "AT_ACE_REFUND")
    DISPATCH("StatusApplied", T3.g, "AT_ACE_EV", A.g, 0)
    check("As: cel z debuffem spoza AT (vanilla) = bez zwrotu", calls("ApplyStatus", A.g, "AT_ACE_REFUND") == b3)
    -- dwa trafienia pod rzad: kazde daje zwrot (znacznik AT_ACE_MARK jest jednorazowy w danych, nie w Lua)
    local b4 = calls("ApplyStatus", A.g, "AT_ACE_REFUND")
    DISPATCH("StatusApplied", T.g, "AT_ACE_EV", A.g, 0); DISPATCH("StatusApplied", T.g, "AT_ACE_EV", A.g, 0)
    check("As: Lua nie ogranicza zwrotu do raz na ture (limit tylko znacznikiem w danych)", calls("ApplyStatus", A.g, "AT_ACE_REFUND") == b4 + 2)
end

------------------------------------------------------------------ review S3: spozniony cios po detonacji z zapasu
print("-- Detonator: spozniony cios (review S3)")
do
    local rec = {target = "T", t = 1000}
    check("S3: ten sam cel w oknie = pominiety", Deto.IsLateHit(rec, "T", 1000 + Deto.LATE_HIT_MS) == true)
    check("S3: po oknie = normalny cios", Deto.IsLateHit(rec, "T", 1001 + Deto.LATE_HIT_MS) == false)
    check("S3: inny cel = normalny cios", Deto.IsLateHit(rec, "X", 1000) == false)
    check("S3: brak detonacji z zapasu = normalny cios", Deto.IsLateHit(nil, "T", 1000) == false)
end

print(("PODSUMOWANIE brzegowe: FAIL %d"):format(nfail))
