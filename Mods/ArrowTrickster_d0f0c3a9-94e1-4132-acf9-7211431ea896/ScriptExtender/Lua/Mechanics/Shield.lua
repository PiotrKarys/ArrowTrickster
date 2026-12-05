-- OWNS: Shield
-- Tarcza ze sztuczek (poz. 3 wg progresji v4; koncept v5 pkt 3 "wydano Tricka", pkt 6; decyzje autora 2026-11-27 Q-B1..Q-B6).
-- Kurtyna (wybor B): na poczatku walki Tarcza jak za 2 wydane Tricki, limit 4 x poziom (M.Curtain). Budowa od zera: tylko backend
-- "health" (zapis Health.TemporaryHp wprost, sprawdzony w grze w starej klasie); wariant B (statusy-progi) i proba !at_shield probe usuniete.
-- Logika tutaj, dane = UI + hook:
--   AT_ShieldOfTricks    pasywka-znacznik (nazwa, opis, ikona, karta postaci); Lua sprawdza HasPassive,
--   AT_TrickSpent_Track  hook OnCast + HasUseCosts('AT_Tricks', true) -> AT_TRICK_SPENT (sciezka zapasowa wykrycia),
--   AT_TRICK_SPENT       status-zdarzenie (czas 0) BEZ funktorow (od migracji nie naklada AT_SHIELD_TEMPHP),
--   AT_SHIELD_TEMPHP     wariant A: nienakladany, zostaje dla save'a; wariant B: StackId drabinki AT_SHIELD_TEMPHP_<n>.
-- Regula (autor, wiazaca):
--   kazdy Trick wydany W WALCE: tymczasowe HP + max(1, mod Zr + mod Cha) (Q-B2: minimum 1),
--   limit: SUMA tymczasowego HP nadanego przez Tarcze w tej walce <= 3 x poziom klasy (Q-B1),
--   Tarcza doklada sie do tymczasowego HP z innych zrodel (Q-B3 -> backend "health"),
--   po walce tymczasowe HP z Tarczy znika (Q-B4; co dokladnie zdjac: M.END_POLICY, pytanie do autora),
--   poza walka brak Tarczy (Q-B5).
-- Wykrycie "wydano Tricka": spadek AT_Tricks.Amount (Events.OnComponent "ActionResources", subskrypcja per postac).
--   Liczy kazde zrodlo kosztu: UseCosts, doplata Szybkich sztuczek (ModifyUseCosts), Aimed 2, doplaty Splittinga
--   pobierane w Lua przez U.SetResource, koszt odjety przez runner testow (Osi.UseSpell nie pobiera kosztu).
--   Zapas: StatusApplied AT_TRICK_SPENT -> ta sama roznica puli. Obie sciezki licza wzgledem JEDNEJ bazy (base[guid]),
--   wiec ten sam spadek nie da Tarczy dwa razy.
-- Stan: ModVars AT_State (U.PVGet/PVSet), klucze plaskie AT_Shield_<pole>_<uuid>. Baza zasobu tylko w pamieci.
local Log = Ext.Require("Core/Log.lua")
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}

M.PASSIVE = "AT_ShieldOfTricks"
M.SPENT_STATUS = "AT_TRICK_SPENT"

-- ------------------------------------------------------------------ przelaczniki
-- BACKEND "health" (jedyny, Q-B3): zapis Health.TemporaryHp / MaxTemporaryHp wprost + Replicate("Health");
--   Tarcza DOKLADA SIE do tymczasowego HP z innych zrodel. Wariant "tiers" (statusy AT_SHIELD_TEMPHP_<n>) usuniety (audyt E).
M.BACKEND = "health"
M.PER_TRICK_MIN = 1      -- Q-B2
M.CAP_PER_LEVEL = 3      -- Q-B1: suma nadana w walce <= 3 x poziom
M.CURTAIN_PASSIVE = "AT_Curtain"   -- Kurtyna (wybor B, v4)
M.CURTAIN_CAP_PER_LEVEL = 4        -- Kurtyna: limit 4 x poziom
M.CURTAIN_TRICKS = 2               -- Kurtyna: Tarcza na start walki jak za 2 wydane Tricki
-- Co zdjac po walce (Q-B4: silnik ma JEDNA pule TemporaryHp, wiec czesc Tarczy to zalozenie). PYTANIE DO AUTORA:
--   "shield_last"  (domyslnie): obrazenia zjadaja najpierw inne zrodla, Tarcze na koncu -> po walce zdejmujemy
--                  min(Tarcza, temp HP); Tarcza nigdy nie przechodzi do nastepnej walki, inne zrodla moga stracic.
--   "shield_first": obrazenia zjadaja najpierw Tarcze -> zdejmujemy tylko to, co z niej zostalo; inne zrodla nietkniete.
--   "all":          po walce zdejmujemy cale tymczasowe HP (takze z innych zrodel).
M.END_POLICY = "shield_last"


-- ------------------------------------------------------------------ funkcje czyste (testy state bez gry)
function M.PerTrick(dexMod, chaMod)
    local v = (tonumber(dexMod) or 0) + (tonumber(chaMod) or 0)
    if v < M.PER_TRICK_MIN then v = M.PER_TRICK_MIN end
    return v
end

function M.Cap(level, curtain)
    local per = curtain and M.CURTAIN_CAP_PER_LEVEL or M.CAP_PER_LEVEL
    return per * math.max(0, tonumber(level) or 0)
end

-- Ile Trickow wydano miedzy dwoma odczytami zasobu. Spadek przez przyciecie do nizszego maksimum
-- (np. zdjety przedmiot z Zr w walce zmniejsza pule z modow) nie jest wydaniem.
function M.DetectSpent(prevAmount, prevMax, amount, max)
    if prevAmount == nil or amount == nil then return 0 end
    local drop = prevAmount - amount
    if drop <= 0 then return 0 end
    if prevMax ~= nil and max ~= nil and max < prevMax then drop = drop - (prevMax - max) end
    return math.max(0, math.floor(drop + 0.5))
end

-- Czesc Tarczy w puli temp HP po zmianach z zewnatrz od ostatniego zapisu (obrazenia; inne zrodla dokladaja).
-- mine = Tarcza wg sledzenia, lastTemp = pula po naszym ostatnim zapisie, cur = pula teraz.
function M.Reconcile(mine, lastTemp, cur, policy)
    mine = math.max(0, tonumber(mine) or 0)
    cur = math.max(0, tonumber(cur) or 0)
    if lastTemp ~= nil and cur < lastTemp then
        local loss = lastTemp - cur
        if (policy or M.END_POLICY) == "shield_first" then
            mine = mine - loss
        else   -- "shield_last" i "all": obrazenia najpierw z innych zrodel
            local other = math.max(0, lastTemp - mine)
            mine = mine - math.max(0, loss - other)
        end
    end
    return math.max(0, math.min(mine, cur))
end

-- Jeden krok "wydano `spent` Trickow" (bez I/O).
-- st  = {granted, mine, lastTemp, maxAdd}   (stan walki z ModVars)
-- now = {temp, maxTemp, per, cap, policy}
-- Wynik: {reason = "applied"|"capped"|"none", add, newTemp, newMax, st = nowy stan}
function M.Plan(st, spent, now)
    st = st or {}
    local granted = tonumber(st.granted) or 0
    local cur = math.max(0, tonumber(now.temp) or 0)
    local mine = M.Reconcile(st.mine, st.lastTemp, cur, now.policy)
    -- W8 (przeglad 2026-12-05): znacznik Kurtyny przechodzi dalej; bez tego kazdy wydany Trick go kasowal i Kurtyna wracala co ture
    local nst = {granted = granted, mine = mine, lastTemp = cur, maxAdd = tonumber(st.maxAdd) or 0, curtain = st.curtain}
    spent = math.max(0, tonumber(spent) or 0)
    local room = math.max(0, (now.cap or 0) - granted)
    local add = math.min(spent * (now.per or 0), room)
    if add <= 0 then
        return {reason = spent > 0 and "capped" or "none", add = 0, newTemp = cur, newMax = now.maxTemp, st = nst}
    end
    nst.granted = granted + add
    nst.mine = mine + add
    local res = {reason = "applied", add = add, st = nst}
    res.newTemp = cur + add
    local maxTemp = math.max(0, tonumber(now.maxTemp) or 0)
    res.newMax = math.max(maxTemp, res.newTemp)
    nst.maxAdd = nst.maxAdd + (res.newMax - maxTemp)
    nst.lastTemp = res.newTemp
    return res
end

-- Koniec walki (bez I/O). now = {temp, maxTemp, policy}. Wynik: {removed, newTemp, newMax}
function M.EndPlan(st, now)
    st = st or {}
    local cur = math.max(0, tonumber(now.temp) or 0)
    local policy = now.policy or M.END_POLICY
    local mine = M.Reconcile(st.mine, st.lastTemp, cur, policy)
    local removed = (policy == "all") and cur or mine
    local newTemp = cur - removed
    local maxTemp = math.max(0, tonumber(now.maxTemp) or 0)
    local newMax = math.max(newTemp, maxTemp - (tonumber(st.maxAdd) or 0))
    return {removed = removed, newTemp = newTemp, newMax = newMax}
end

-- ------------------------------------------------------------------ srodowisko (atrapa w testach state: M.SetEnv)
local function pvKey(g, field) return "Shield_" .. field .. "_" .. tostring(g) end

local REAL = {}
function REAL.inCombat(c) return U.InCombat(c) end
function REAL.hasPassive(c) return U.HasPassive(c, M.PASSIVE) end
function REAL.curtain(c) return U.HasPassive(c, M.CURTAIN_PASSIVE) end
function REAL.level(c) return U.GetClassLevel(c) end
function REAL.mods(c) return U.AbilityModifier(c, "Dexterity"), U.AbilityModifier(c, "Charisma") end
function REAL.resource(c) return U.GetResource(c) end
-- VERIFY: HealthComponent {Hp, MaxHp, TemporaryHp, MaxTemporaryHp, ...} (bg3se GameDefinitions/Components/Data.h);
-- odczyt TemporaryHp potwierdzony (L2.E7.SHIELD_TEMPHP PASS 2026-11-26), ZAPIS niepotwierdzony -> !at_shield probe.
function REAL.temp(c)
    local e = U.Entity(c)
    if e == nil or e.Health == nil then return nil end
    return e.Health.TemporaryHp, e.Health.MaxTemporaryHp
end
local repFail = 0
function REAL.writeTemp(c, temp, maxTemp)
    local e = U.Entity(c)
    if e == nil or e.Health == nil then return false, "brak Health" end
    local ok, err = pcall(function()
        if maxTemp ~= nil and maxTemp >= temp then e.Health.MaxTemporaryHp = maxTemp end
        e.Health.TemporaryHp = temp
        if maxTemp ~= nil and maxTemp < temp then e.Health.MaxTemporaryHp = maxTemp end
    end)
    if not ok then return false, err end
    -- VERIFY: EntityHandle:Replicate(type) (IDE helpers DLL v33) odswieza pasek u klienta
    local okR = pcall(function() e:Replicate("Health") end)
    if not okR then repFail = repFail + 1 end
    return true
end
-- Znacznik na portrecie (AT_SHIELD_MARK, bez Boosts): widac, skad temp HP. -1 = do zdjecia (koniec walki / temp HP 0).
M.MARK = "AT_SHIELD_MARK"
function REAL.mark(c, on)
    if on then return U.Osi("ApplyStatus", c, M.MARK, -1.0, 1, c) end
    return U.Osi("RemoveStatus", c, M.MARK)
end
-- VERIFY: Osi.CombatGetGuidFor(char) -> guid walki (Gustav Act1_FOR_BottomlessWell.txt:390; ten sam VERIFY co Tempo)
function REAL.combat(c)
    local ok, v = U.Osi("CombatGetGuidFor", c)
    if ok and v ~= nil and tostring(v) ~= "" then return U.Guid(v) end
    return nil
end
function REAL.get(g, f) return U.PVGet(pvKey(g, f), nil) end
function REAL.set(g, f, v) U.PVSet(pvKey(g, f), v) end
-- Audyt D4: caly stan jednym odczytem / zapisem (Load/Save uzywaja ich, gdy srodowisko je ma).
function REAL.getMany(g, fields)
    local keys = {}
    for i, f in ipairs(fields) do keys[i] = pvKey(g, f) end
    local got, out = U.PVGetMany(keys), {}
    for i, f in ipairs(fields) do out[f] = got[keys[i]] end
    return out
end
function REAL.setMany(g, fields, st)
    local keys, map = {}, {}
    for i, f in ipairs(fields) do keys[i] = pvKey(g, f) map[keys[i]] = st[f] end
    U.PVSetMany(keys, map)
end

M.env = REAL
function M.SetEnv(env) M.env = env or REAL end
function M.ResetEnv() M.env = REAL end
M.REAL = REAL

-- ------------------------------------------------------------------ stan walki postaci
local FIELDS = {"granted", "mine", "lastTemp", "maxAdd", "combat", "curtain"}

function M.Load(g)
    if M.env.getMany then return M.env.getMany(g, FIELDS) end
    local st = {}
    for _, f in ipairs(FIELDS) do st[f] = M.env.get(g, f) end
    return st
end

function M.Save(g, st)
    if M.env.setMany then return M.env.setMany(g, FIELDS, st) end
    for _, f in ipairs(FIELDS) do M.env.set(g, f, st[f]) end
end

function M.Clear(g) M.Save(g, {}) end

local function hasState(st)
    return (tonumber(st.granted) or 0) > 0 or (tonumber(st.mine) or 0) > 0
end

-- ------------------------------------------------------------------ diagnostyka
local stats = {resource = 0, status = 0, other = 0, spentStatus = 0, tricks = 0, applied = 0, capped = 0,
               outOfCombat = 0, noPassive = 0, errors = 0, ends = 0, hpRemoved = 0, newCombat = 0}
local last = {}   -- uuid -> ostatnie nadanie (testy live, !at_shield)

function M.Stats()
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    out.replicateFail = repFail
    return out
end

function M.Last(char) return last[U.Guid(char)] end

-- ------------------------------------------------------------------ nadanie
-- Glowne wejscie: postac wydala `spent` Trickow (zrodlo `why`: resource|status|command|test).
-- Zwraca reason ("applied", "capped", "outOfCombat", "noPassive", "noHealth", "error", "none") i wynik Plan.
function M.OnSpent(char, spent, why)
    local env = M.env
    spent = tonumber(spent) or 0
    if spent <= 0 then return "none" end
    if not env.hasPassive(char) then stats.noPassive = stats.noPassive + 1 return "noPassive" end
    if not env.inCombat(char) then
        stats.outOfCombat = stats.outOfCombat + 1
        Log.Info(("shield[%s]: %d Trick(ow) poza walka - bez Tarczy"):format(tostring(why), spent))
        return "outOfCombat"
    end
    local g = U.Guid(char)
    local st = M.Load(g)
    local combat = env.combat(char)
    if combat ~= nil and st.combat ~= nil and st.combat ~= combat then
        -- poprzednia walka bez LeftCombat/CombatEnded (np. zdarzenie pominiete): najpierw sprzatanie, potem od zera
        stats.newCombat = stats.newCombat + 1
        M.EndCombat(char, "nowa walka")
        st = M.Load(g)
    end
    local temp, maxTemp = env.temp(char)
    if temp == nil then
        stats.errors = stats.errors + 1
        Log.Warn("shield: brak komponentu Health", g)
        return "noHealth"
    end
    local dex, cha = env.mods(char)
    local level = env.level(char)
    local now = {temp = temp, maxTemp = maxTemp, per = M.PerTrick(dex, cha), cap = M.Cap(level, env.curtain and env.curtain(char)),
                 backend = M.BACKEND, policy = M.END_POLICY}
    local res = M.Plan(st, spent, now)
    stats.tricks = stats.tricks + spent
    res.st.combat = combat or st.combat
    if res.reason ~= "applied" then
        stats.capped = stats.capped + 1
        M.Save(g, res.st)
        Log.Info(("shield[%s]: %d Trick(ow), limit %d osiagniety (nadane %d, Tarcza %d, temp HP %d)"):format(
            tostring(why), spent, now.cap, res.st.granted, res.st.mine, temp))
        last[g] = {why = why, spent = spent, add = 0, reason = res.reason, before = temp, after = temp, cap = now.cap,
                   granted = res.st.granted, per = now.per}
        return res.reason, res
    end
    local ok, err
    ok, err = env.writeTemp(char, res.newTemp, res.newMax)
    if not ok then
        stats.errors = stats.errors + 1
        Log.Warn("shield: nadanie nieudane", now.backend, tostring(err))
        return "error", res
    end
    M.Save(g, res.st)
    if env.mark then pcall(env.mark, char, true) end
    stats.applied = stats.applied + 1
    last[g] = {why = why, spent = spent, add = res.add, reason = "applied", before = temp, after = res.newTemp,
               cap = now.cap, granted = res.st.granted, per = now.per, backend = now.backend}
    Log.Info(("shield[%s]: %d Trick(ow) x %d = +%d (nadane %d/%d), temp HP %d -> %d [%s]"):format(
        tostring(why), spent, now.per, res.add, res.st.granted, now.cap, temp, res.newTemp, now.backend))
    return "applied", res
end

-- Koniec walki postaci: zdjecie Tarczy wg M.END_POLICY i wyzerowanie stanu. Idempotentne.
function M.EndCombat(char, why)
    local env = M.env
    local g = U.Guid(char)
    local st = M.Load(g)
    if not hasState(st) then
        if st.combat ~= nil or st.curtain ~= nil then M.Clear(g) end   -- W8: znacznik Kurtyny tez schodzi po walce
        return "none"
    end
    local temp, maxTemp = env.temp(char)
    local plan = M.EndPlan(st, {temp = temp or 0, maxTemp = maxTemp, policy = M.END_POLICY})
    local wrote = false
    if temp ~= nil and plan.removed > 0 then
        wrote = env.writeTemp(char, plan.newTemp, plan.newMax)
    end
    M.Clear(g)
    if env.mark then pcall(env.mark, char, false) end
    stats.ends = stats.ends + 1
    stats.hpRemoved = stats.hpRemoved + (plan.removed or 0)
    Log.Info(("shield: koniec walki (%s), zdjete %d temp HP (%s), temp HP %s -> %d, nadane w walce %s, zapis %s"):format(
        tostring(why), plan.removed, M.END_POLICY, tostring(temp), plan.newTemp, tostring(st.granted), tostring(wrote)))
    return "removed", plan
end

-- ------------------------------------------------------------------ wykrycie wydania
local base = {}         -- uuid -> {amount, max}: ostatnio znana pula (pamiec; po wczytaniu save'a z Track/Rebase)
local subscribed = {}   -- uuid -> true (Events.OnComponent udane)
local subFailed = {}    -- uuid -> true (jedna proba na sesje; potem tylko zapas AT_TRICK_SPENT)

-- Baza = obecna pula, bez nadania. Wolac po kazdej zmianie puli, ktora NIE jest wydaniem (testy: PrepTricks).
function M.Rebase(char)
    local a, m = M.env.resource(char)
    base[U.Guid(char)] = a ~= nil and {amount = a, max = m} or nil
end

-- Porownanie z baza; spadek -> M.OnSpent. Zwraca liczbe wykrytych Trickow. src: "resource" | "status" | inne.
function M.Observe(char, src)
    local g = U.Guid(char)
    local a, m = M.env.resource(char)
    if a == nil then return 0 end
    local b = base[g]
    if b and b.amount == a and b.max == m then return 0 end   -- audyt D7: zmiana innego zasobu (ruch, akcje) = nic do roboty
    base[g] = {amount = a, max = m}
    if b == nil then return 0 end
    local spent = M.DetectSpent(b.amount, b.max, a, m)
    if spent > 0 then
        local k = (src == "resource" or src == "status") and src or "other"
        stats[k] = stats[k] + 1
        M.OnSpent(char, spent, src)
    end
    return spent
end

function M.IsTracked(char) return subscribed[U.Guid(char)] == true end

-- Subskrypcja ActionResources postaci z Tarcza (listener rejestruje Core/Events.lua: Events.OnComponent).
function M.Track(char)
    local g = U.Guid(char)
    if g == nil or subscribed[g] then return subscribed[g] == true end
    if not M.env.hasPassive(char) then return false end
    if base[g] == nil then M.Rebase(char) end
    if subFailed[g] then return false end
    local ok, info = Events.OnComponent("Shield", "ActionResources", g, function() M.Observe(char, "resource") end)
    if ok then
        subscribed[g] = true
        Log.Info("shield: subskrypcja ActionResources", g, tostring(info))
    else
        subFailed[g] = true
        Log.Warn("shield: subskrypcja ActionResources nieudana, tylko zapas AT_TRICK_SPENT:", g, tostring(info))
    end
    return ok
end

local function eachAT(fn)
    for _, p in ipairs(U.PartyMembers()) do
        if U.IsArrowTrickster(p) then fn(p) end
    end
end

-- ------------------------------------------------------------------ zdarzenia (rejestracja: Core/Events.lua)
-- Zapas wykrycia: AT_TrickSpent_Track (Passive.txt, OnCast + HasUseCosts('AT_Tricks', true)) -> AT_TRICK_SPENT.
-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357. VERIFY: zdarzenie dla statusu z czasem 0 (F13).
Events.OnStatus("StatusApplied", M.SPENT_STATUS, function(obj, status)
    if tostring(status) ~= M.SPENT_STATUS then return end
    stats.spentStatus = stats.spentStatus + 1
    if not subscribed[U.Guid(obj)] then M.Track(obj) end
    M.Observe(obj, "status")
end)

-- Start sesji / wczytanie save'a: subskrypcje od nowa (stan Lua po wczytaniu jest pusty), sprzatanie po walce,
-- ktorej koniec przepadl (save z walki wczytany poza nia nie istnieje, ale zdarzenie mogl zgubic stary build).
-- Przejscie miedzy poziomami (ekran ladowania) bez wczytania save'a: stan Lua zostaje, a uchwyt encji moze byc nowy,
-- wiec stare subskrypcje zdejmujemy i zakladamy od nowa (review S2, docs/REVIEW_LUA_v1.md).
function M.Resubscribe()
    for g in pairs(subscribed) do Events.OffComponent("Shield", "ActionResources", g) end
    subscribed, subFailed, base = {}, {}, {}
end

Events.On("LevelGameplayStarted", function()
    M.Resubscribe()
    eachAT(function(p)
        M.Track(p)
        if not M.env.inCombat(p) and hasState(M.Load(U.Guid(p))) then M.EndCombat(p, "wczytanie poza walka") end
    end)
end)
Events.On("CombatStarted", function() eachAT(M.Track) end)
Events.On("LeveledUp", function(char) if U.IsArrowTrickster(char) then M.Track(char) end end)

-- LeftCombat (character, combatGuid): Gustav Act1_CHA_Chapel.txt:2158 (dopisywane do Events.lua, jak w pakiecie Tempo)
Events.On("LeftCombat", function(char)
    if U.IsArrowTrickster(char) then M.EndCombat(char, "LeftCombat") end
end)
-- CombatEnded (combatGuid): Act1_CHA_Chapel.txt:1238. Zapas, gdy LeftCombat nie przyszlo (EndCombat jest idempotentne).
Events.On("CombatEnded", function()
    eachAT(function(p) if not M.env.inCombat(p) then M.EndCombat(p, "CombatEnded") end end)
end)

-- ------------------------------------------------------------------ Kurtyna (wybor B, v4)
-- "Na poczatku kazdej walki tymczasowe HP z Tarczy jak za 2 wydane Tricki, limit Tarczy 4 x poziom (zamiast 3 x)". Wymaga Tarczy
-- (oba od poz. 3). Raz na walke (pole curtain = guid walki). VERIFY: EnteredCombat przychodzi, gdy U.InCombat jest juz prawdziwe.
M.CURTAIN_ANY = "any"   -- Kurtyna dana w biezacej walce o nieczytelnym guidzie (czyszczone przez EndCombat)
function M.Curtain(char, combat, why)
    local env = M.env
    if not env.hasPassive(char) or not env.curtain(char) then return "none" end
    local g = U.Guid(char)
    local st = M.Load(g)
    combat = combat or env.combat(char)
    -- W8 (test 2026-12-04): przy TurnStarted guid walki bywa nieczytelny (nil) - wtedy kazde zapisane pole curtain = "dana".
    -- Inny znany guid niz zapisany = nowa walka bez zamkniecia poprzedniej (Kurtyna znowu).
    if st.curtain ~= nil and (combat == nil or st.curtain == combat) then return "done" end
    local reason = M.OnSpent(char, M.CURTAIN_TRICKS, why or "kurtyna")
    -- review O3: odmowa (InCombat jeszcze falszywe, brak zdrowia) nie zuzywa Kurtyny; ponowienie na poczatku tury
    if reason == "outOfCombat" or reason == "noHealth" then
        stats.curtainRetry = (stats.curtainRetry or 0) + 1
        return reason
    end
    local st2 = M.Load(g)
    st2.curtain = combat or M.CURTAIN_ANY
    M.Save(g, st2)
    stats.curtain = (stats.curtain or 0) + 1
    return reason
end

-- EnteredCombat (character, combatGuid): Gustav Act1a_Camp.txt:1461.
Events.On("EnteredCombat", function(char, combat)
    if U.IsArrowTrickster(char) then M.Curtain(char, U.Guid(combat), "kurtyna") end
end)
-- Zapas (review O3): jesli przy EnteredCombat Tarcza odmowila, Kurtyna przy pierwszej turze tej walki ("done" = juz dana).
-- TurnStarted (character): Gustav Act1_CHA_LaezelRecruit.txt:1016
Events.On("TurnStarted", function(char)
    if U.IsArrowTrickster(char) and M.env.inCombat(char) then M.Curtain(char, nil, "kurtyna (tura)") end
end)

-- ------------------------------------------------------------------ konsola: !at_shield [spend N|end|rebase|curtain]
Events.Command("at_shield", function(sub, arg)
    local h = U.Host()
    if h == nil then return Log.Warn("shield: brak postaci gospodarza") end
    if sub == "spend" then
        Log.Info("shield spend:", M.OnSpent(h, tonumber(arg) or 1, "command"))
    elseif sub == "end" then
        Log.Info("shield end:", M.EndCombat(h, "command"))
    elseif sub == "rebase" then
        M.Rebase(h)
    elseif sub == "curtain" then
        Log.Info("shield curtain:", M.Curtain(h, nil, "command"))
    end
    local g = U.Guid(h)
    local temp, maxTemp = REAL.temp(h)
    local amount, max = U.GetResource(h)
    Log.Info("shield: postac", g, "AT", U.GetClassLevel(h), "pasywka", U.HasPassive(h, M.PASSIVE), "kurtyna", U.HasPassive(h, M.CURTAIN_PASSIVE),
        "walka", U.InCombat(h), "Tricki", tostring(amount) .. "/" .. tostring(max), "temp HP", tostring(temp) .. " (max " .. tostring(maxTemp) .. ")",
        "limit", M.Cap(U.GetClassLevel(h), U.HasPassive(h, M.CURTAIN_PASSIVE)), "END_POLICY", M.END_POLICY, "subskrypcja", M.IsTracked(h))
    Log.Info("shield: stan", M.Load(g))
    Log.Info("shield: ostatnie", last[g] or "brak")
    Log.Info("shield: liczniki", M.Stats())
end)

return M
