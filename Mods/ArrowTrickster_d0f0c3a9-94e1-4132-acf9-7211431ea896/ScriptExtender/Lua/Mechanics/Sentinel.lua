-- OWNS: Sentinel
-- Straznik mroku (poz. 10 wg progresji v4, bez rang): 2 przechwycenia w walce za 2 i 4 Tricki. Bez wplywu na Tempo (autor 2026-12-03).
-- Postawa = pasywka-przelacznik AT_Sentinel (ToggleOn naklada AT_SENTINEL_STANCE), Lua wylacza przelacznik po kazdej walce
-- (Osi.TogglePassive) i po wczytaniu save'a poza walka. Przerwanie AT_Interrupt_Sentinel (koszt 2 w danych, bez reakcji; blokada
-- drugiego progu: AT_SENTINEL_NEXT_4 + HasActionResource; wyczerpanie: AT_SENTINEL_SPENT), oprawa AT_Sentinel_Shot, znacznik
-- AT_SENTINEL_HIT (na atakujacym, zrodlo = obserwator).
-- Tu: po przechwyceniu zdjecie moich debuffow z atakujacego, licznik w walce, nadwyzka kosztu ponad 2 (D8), prog nastepnego
-- (status + napis), wyczerpanie. Stan (combat, uses) w ModVars AT_State, klucze plaskie (audyt E).
-- "Moj debuff" bez zrodla (audyt B5, decyzja autora 2026-12-04): DebuffRoll.HasMine, jak reszta klasy.
-- R10 (stara klasa: reakcja tylko z bliska, niespojnie): bez zmian w danych, VERIFY w grze (docs/AUDYT_DO_ZROBIENIA.md).
local Log = Ext.Require("Core/Log.lua")
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.TOGGLES = {"AT_Sentinel"}   -- pasywka-przelacznik (jedna ranga)
M.SHOT = "AT_Sentinel_Shot"
M.STANCE = "AT_SENTINEL_STANCE"
M.HIT = "AT_SENTINEL_HIT"
M.SPENT = "AT_SENTINEL_SPENT"
M.DATA_COST = R.balance.SENTINEL_COSTS[1]         -- koszt w danych (AT_Interrupt_Sentinel.Cost; balans.json SENTINEL_COSTS[1])
-- Koszt kolejnych przechwycen w walce (balans.json SENTINEL_COSTS), potem wyczerpany.
M.COSTS = {}
for i, v in ipairs(R.balance.SENTINEL_COSTS) do M.COSTS[i] = v end
-- Status progu nastepnego przechwycenia (drugi koszt; pierwszy jest w danych): AT_SENTINEL_NEXT_<koszt>.
M.NEXT = {[M.COSTS[2]] = ("AT_SENTINEL_NEXT_%d"):format(M.COSTS[2])}
M.TEXT = {[M.COSTS[2]] = ("AT_SENTINEL_TXT_%d"):format(M.COSTS[2])}
M.TEXT_SPENT = "AT_SENTINEL_TXT_SPENT"
M.TEXT_SEC = 6.0

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- usesBefore = przechwycenia przed tym w tej walce. Wynik:
-- {cost, extra (ponad koszt z danych), uses, next (koszt nastepnego albo nil), spent, nextStatus, text}
function M.Plan(usesBefore)
    local list = M.COSTS
    local uses = (tonumber(usesBefore) or 0) + 1
    local cost = list[math.min(uses, #list)]
    local nxt = list[uses + 1]
    local p = {cost = cost, extra = math.max(0, cost - M.DATA_COST), uses = uses, next = nxt, spent = nxt == nil}
    if nxt then
        p.nextStatus = M.NEXT[nxt]            -- prog 2 nie potrzebuje statusu (koszt w danych)
        p.text = M.TEXT[nxt]
    else
        p.text = M.TEXT_SPENT
    end
    return p
end

-- Stan walki: nowa walka (inny combat) = od zera.
function M.Fresh(saved, combat)
    if type(saved) ~= "table" or saved.combat ~= combat then return {combat = combat, uses = 0} end
    return {combat = saved.combat, uses = tonumber(saved.uses) or 0}
end

-- P6 (2026-12-08, 05 §2 poz. 9): nadwyzka kosztu ponad koszt z danych (D8). Zwraca ile pobrac (paid) i ile zabraklo
-- (short): przy braku Trickow pobierane jest mniej, a OnIntercept loguje WARN z brakujaca liczba. amount = nil (brak
-- odczytu zasobu) -> nil, nil (nic nie pobieramy, bez logu - jak dotad).
function M.PayExtra(amount, extra)
    amount, extra = tonumber(amount), tonumber(extra)
    if amount == nil then return nil, nil end
    if extra == nil or extra <= 0 then return 0, 0 end
    amount = math.max(0, amount)
    local paid = math.min(amount, extra)
    return paid, extra - paid
end

-- ---------------------------------------------------------------- gra
local stats = {toggles = 0, intercepts = 0, extra = 0, extraShort = 0, debuffsRemoved = 0, ignored = 0}
local last = {}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

-- ModVars: klucze plaskie AT_Sentinel_<pole>_<uuid> jak Tarcza (audyt E; wczesniej jedna zagniezdzona tabela).
-- Load zwraca nil, gdy nic nie zapisano (M.Fresh traktuje to jak nowa walke); Save(g, nil) czysci oba pola.
M.FIELDS = {"combat", "uses"}
local function pvKey(g, f) return "Sentinel_" .. f .. "_" .. tostring(g) end
function M.Load(g)
    local keys = {}
    for i, f in ipairs(M.FIELDS) do keys[i] = pvKey(g, f) end
    local got = U.PVGetMany(keys)
    local st, any = {}, false
    for i, f in ipairs(M.FIELDS) do
        st[f] = got[keys[i]]
        if st[f] ~= nil then any = true end
    end
    return any and st or nil
end
function M.Save(g, st)
    local keys, map = {}, {}
    for i, f in ipairs(M.FIELDS) do
        keys[i] = pvKey(g, f)
        map[keys[i]] = st and st[f]
    end
    U.PVSetMany(keys, map)
end

local function clearMarks(char)
    for _, s in pairs(M.NEXT) do if U.HasStatus(char, s) then U.Osi("RemoveStatus", char, s) end end
    if U.HasStatus(char, M.SPENT) then U.Osi("RemoveStatus", char, M.SPENT) end
end

-- Przelacznik rangi postaci (pasywka z IsToggled) albo nil.
function M.TogglePassive(char)
    for _, p in ipairs(M.TOGGLES) do if U.HasPassive(char, p) then return p end end
    return nil
end

-- Wylaczenie postawy: Osi.TogglePassive(char, pasywka) (jak Tests/TestRunner.lua cleanup; ToggleOff zdejmuje status),
-- zapas: gdy status nadal jest po 500 ms, zdejmujemy go wprost (przelacznik na pasku moze wtedy wygladac na wlaczony).
function M.TurnOff(char, why)
    if not U.HasStatus(char, M.STANCE) then return false end
    local p = M.TogglePassive(char)
    if p then U.Osi("TogglePassive", char, p) end
    Events.After(500, function()
        if U.HasStatus(char, M.STANCE) then
            U.Osi("RemoveStatus", char, M.STANCE)
            Log.Warn("sentinel: TogglePassive nie zdjal postawy - zdjeta wprost (" .. tostring(why) .. ")")
        end
    end)
    stats.toggles = stats.toggles + 1
    TC.Journal("sentinel_off", U.Guid(char), {why = why, passive = p})
    Log.Info("sentinel: postawa wylaczona (" .. tostring(why) .. ")")
    return true
end

-- Moje debuffy na atakujacym: kazdy status z rejestru (moj_debuff), bez sprawdzania zrodla (DebuffRoll.HasMine).
local function removeMine(attacker, observer)
    local out = {}
    for _, s in ipairs(R.myDebuffs or {}) do
        if DR.HasMine(attacker, observer, s) then
            U.Osi("RemoveStatus", attacker, s)
            out[#out + 1] = s
        end
    end
    stats.debuffsRemoved = stats.debuffsRemoved + #out
    return out
end
M.RemoveMine = removeMine   -- testy state (audyt B5)

-- Przechwycenie (zdarzenie AT_SENTINEL_HIT albo komenda). attacker moze byc nil (symulacja z konsoli).
function M.OnIntercept(char, attacker, why)
    local g = U.Guid(char)
    local tc = TC.Get(char)
    if tc == nil then return Log.Warn("sentinel: postac spoza AT", tostring(g)) end   -- review S10
    local st = M.Fresh(M.Load(g), tc.combat)
    local p = M.Plan(st.uses)
    st.uses = st.uses + 1
    M.Save(g, st)
    stats.intercepts = stats.intercepts + 1
    -- nadwyzka ponad koszt z danych (D8): blokada progu jest w danych (EnableCondition), tu tylko pobranie
    if p.extra > 0 then
        local amount = U.GetResource(char)
        local paid, short = M.PayExtra(amount, p.extra)
        if paid ~= nil then
            U.SetResource(char, amount - paid)
            stats.extra = stats.extra + paid
            -- P6 (05 §2 poz. 9): brak Trickow na nadwyzke = pobrane mniej, ale glosno (ile zabraklo)
            if short > 0 then
                stats.extraShort = stats.extraShort + short
                Log.Warn(("sentinel: brak %s Trickow na nadwyzke kosztu (mial %s, potrzebne %s, przechwycenie %s)"):format(
                    U.Num(short), U.Num(amount), U.Num(p.extra), U.Num(p.uses)))
            end
        end
    end
    clearMarks(char)
    if p.spent then U.Osi("ApplyStatus", char, M.SPENT, -1.0, 1, char)
    elseif p.nextStatus then U.Osi("ApplyStatus", char, p.nextStatus, -1.0, 1, char) end
    if p.text then
        local function show() U.Osi("ApplyStatus", char, p.text, M.TEXT_SEC, 1, char) end
        if not Events.After(C.STAGGER_MS, show) then show() end
    end
    local removed = attacker and removeMine(attacker, char) or {}
    last[g] = {why = why, plan = p, attacker = attacker and U.Guid(attacker), removed = removed}
    TC.Journal("sentinel_intercept", g, {why = why, uses = p.uses, cost = p.cost, extra = p.extra,
        next = p.next, spent = p.spent, removed = table.concat(removed, ","), attacker = attacker and U.Guid(attacker)})
    Log.Info(("sentinel[%s]: przechwycenie %s, koszt %s (+%s z Lua), nastepne %s, zdjete: %s"):format(
        tostring(why), U.Num(p.uses), U.Num(p.cost), U.Num(p.extra), p.next and tostring(p.next) or "brak (wyczerpany)",
        #removed > 0 and table.concat(removed, ",") or "-"))
    return p
end

-- Licznik i progi do zera (postawy nie rusza; wylaczenie przelacznika: M.TurnOff).
function M.Reset(char, why)
    local g = U.Guid(char)
    if g == nil then return end
    M.Save(g, nil)
    clearMarks(char)
    TC.Journal("sentinel_reset", g, {why = why})
end

-- ---------------------------------------------------------------- zdarzenia
-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357. causee = obserwator (zrodlo statusu).
Events.OnStatus("StatusApplied", M.HIT, function(obj, status, causee)
    if tostring(status) ~= M.HIT then return end
    if causee == nil or not TC.IsAT(causee) then
        stats.ignored = stats.ignored + 1
        return Log.Warn("sentinel: znacznik bez zrodla AT", tostring(obj), tostring(causee))
    end
    M.OnIntercept(causee, obj, "przechwycenie")
end)

-- Koniec walki: licznik do zera i przelacznik wylaczony (decyzja autora F5).
Events.On("LeftCombat", function(char)
    if not TC.IsAT(char) then return end
    M.Reset(char, "koniec walki")
    M.TurnOff(char, "koniec walki")
end)

-- Wczytanie save'a poza walka z wlaczona postawa (np. zapis w walce): wylaczamy.
Events.On("LevelGameplayStarted", function()
    Events.After(2500, function()
        for _, p in ipairs(U.PartyMembers()) do
            if TC.IsAT(p) and not U.InCombat(p) then M.TurnOff(p, "wczytanie poza walka") end
        end
    end)
end)

-- ---------------------------------------------------------------- konsola: !at_sentinel [stance|sim|reset]
-- sim = przechwycenie bez atakujacego (koszt, prog, napis) do proby bez walki z prawdziwym atakiem.
Events.Command("at_sentinel", function(arg)
    local char = U.Host()
    if char == nil then return Log.Warn("sentinel: brak postaci gospodarza") end
    if arg == "stance" then
        local p = M.TogglePassive(char)
        if p then U.Osi("TogglePassive", char, p) end
    elseif arg == "sim" then M.OnIntercept(char, nil, "komenda sim")
    elseif arg == "reset" then M.Reset(char, "komenda") end
    local g = U.Guid(char)
    local amount, max = U.GetResource(char)
    local nxt = {}
    for n, s in pairs(M.NEXT) do if U.HasStatus(char, s) then nxt[#nxt + 1] = n end end
    Log.Info("sentinel: postac", g, "postawa", U.HasStatus(char, M.STANCE), "wyczerpany",
        U.HasStatus(char, M.SPENT), "prog", #nxt > 0 and table.concat(nxt, ",") or tostring(M.COSTS[1]), "stan", M.Load(g) or "-",
        "Tricki", tostring(amount) .. "/" .. tostring(max), "walka", U.InCombat(char))
    Log.Info("sentinel: ostatnie", last[g] or "brak")
    Log.Info("sentinel: liczniki", M.Stats())
end)

return M
