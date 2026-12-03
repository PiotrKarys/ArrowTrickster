-- OWNS: Sentinel
-- Straznik mroku (poz. 10 wg progresji v4, JEDNA ranga, R15). Parametry rangi = DO DECYZJI AUTORA; wdrozona najprostsza interpretacja:
-- dawna ranga I (poz. 7 w BV2): 2 przechwycenia w walce za 2 i 4 Tricki, kazde kasuje nastepne Tempo.
-- Postawa = pasywka-przelacznik AT_Sentinel (ToggleOn naklada AT_SENTINEL_STANCE), Lua wylacza przelacznik po kazdej walce
-- (Osi.TogglePassive) i po wczytaniu save'a poza walka. Przerwanie AT_Interrupt_Sentinel (koszt 2 w danych, bez reakcji; blokada
-- drugiego progu: AT_SENTINEL_NEXT_4 + HasActionResource; wyczerpanie: AT_SENTINEL_SPENT), oprawa AT_Sentinel_Shot, znacznik
-- AT_SENTINEL_HIT (na atakujacym, zrodlo = obserwator).
-- Tu: po przechwyceniu zdjecie moich debuffow z atakujacego, licznik w walce, nadwyzka kosztu ponad 2 (D8), prog nastepnego
-- (status + napis), wyczerpanie, Tempo.CancelNext. Stan (combat, uses, roundUses) w ModVars AT_State.
-- R10 (stara klasa: reakcja tylko z bliska, niespojnie): bez zmian w danych, VERIFY w grze (docs/AUDYT_DO_ZROBIENIA.md).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}
M.TOGGLES = {"AT_Sentinel"}   -- pasywka-przelacznik (jedna ranga)
M.SHOT = "AT_Sentinel_Shot"
M.STANCE = "AT_SENTINEL_STANCE"
M.HIT = "AT_SENTINEL_HIT"
M.SPENT = "AT_SENTINEL_SPENT"
M.DATA_COST = 2                                  -- koszt w danych (AT_Interrupt_Sentinel.Cost)
-- Koszt kolejnych przechwycen w walce (jedna ranga, do decyzji autora): 2, 4, potem wyczerpany.
M.COSTS = {[1] = {2, 4}}
M.UNLIMITED = {}
M.PER_ROUND = false
M.NEXT = {[4] = "AT_SENTINEL_NEXT_4"}
M.TEXT = {[4] = "AT_SENTINEL_TXT_4"}
M.TEXT_SPENT = "AT_SENTINEL_TXT_SPENT"
M.TEXT_SEC = 6.0

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- rank 1|2, usesBefore = przechwycenia przed tym w tej walce. Wynik:
-- {cost, extra (ponad koszt z danych), uses, next (koszt nastepnego albo nil), spent, nextStatus, text, cancelTempo}
function M.Plan(rank, usesBefore)
    local list = M.COSTS[rank] or M.COSTS[1]
    local uses = (tonumber(usesBefore) or 0) + 1
    local cost = list[math.min(uses, #list)]
    local nxt = list[uses + 1]
    if M.UNLIMITED[rank] then nxt = list[math.min(uses + 1, #list)] end
    local p = {cost = cost, extra = math.max(0, cost - M.DATA_COST), uses = uses, next = nxt, spent = nxt == nil,
               cancelTempo = true}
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
    if type(saved) ~= "table" or saved.combat ~= combat then return {combat = combat, uses = 0, roundUses = 0} end
    return {combat = saved.combat, uses = tonumber(saved.uses) or 0, roundUses = tonumber(saved.roundUses) or 0}
end

-- ---------------------------------------------------------------- gra
local stats = {toggles = 0, intercepts = 0, extra = 0, debuffsRemoved = 0, tempoCancel = 0, ignored = 0}
local last = {}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function pvKey(g) return "Sentinel_" .. g end
function M.Load(g) return U.PVGet(pvKey(g), nil) end
function M.Save(g, st) U.PVSet(pvKey(g), st) end

function M.Rank(char) return 1 end   -- jedna ranga (R15)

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

-- Moje debuffy na atakujacym (zrodlo = obserwator; zrodlo nieczytelne = tez zdejmujemy, z logiem).
local function removeMine(attacker, observer)
    local og, out = U.Guid(observer), {}
    for _, s in ipairs(R.myDebuffs or {}) do
        if U.HasStatus(attacker, s) then
            local src = U.StatusSource(attacker, s)
            if src == nil or U.Guid(src) == og then
                U.Osi("RemoveStatus", attacker, s)
                out[#out + 1] = s .. (src == nil and "(zrodlo?)" or "")
            end
        end
    end
    stats.debuffsRemoved = stats.debuffsRemoved + #out
    return out
end

-- Przechwycenie (zdarzenie AT_SENTINEL_HIT albo komenda). attacker moze byc nil (symulacja z konsoli).
function M.OnIntercept(char, attacker, why)
    local g = U.Guid(char)
    local tc = TC.Get(char)
    if tc == nil then return Log.Warn("sentinel: postac spoza AT", tostring(g)) end   -- review S10
    local st = M.Fresh(M.Load(g), tc.combat)
    local rank = M.Rank(char)
    local p = M.Plan(rank, (M.UNLIMITED[rank] and M.PER_ROUND) and st.roundUses or st.uses)
    st.uses = st.uses + 1
    st.roundUses = st.roundUses + 1
    M.Save(g, st)
    stats.intercepts = stats.intercepts + 1
    -- nadwyzka ponad koszt z danych (D8): blokada progu jest w danych (EnableCondition), tu tylko pobranie
    if p.extra > 0 then
        local amount = U.GetResource(char)
        if amount ~= nil then
            U.SetResource(char, math.max(0, amount - p.extra))
            stats.extra = stats.extra + p.extra
        end
    end
    clearMarks(char)
    if p.spent then U.Osi("ApplyStatus", char, M.SPENT, -1.0, 1, char)
    elseif p.nextStatus then U.Osi("ApplyStatus", char, p.nextStatus, -1.0, 1, char) end
    if p.text then
        local function show() U.Osi("ApplyStatus", char, p.text, M.TEXT_SEC, 1, char) end
        if not Events.After(DR.STAGGER_MS or 350, show) then show() end
    end
    local removed = attacker and removeMine(attacker, char) or {}
    if p.cancelTempo then
        Tempo.CancelNext(char, "Umbral Sentinel")
        stats.tempoCancel = stats.tempoCancel + 1
    end
    last[g] = {why = why, rank = rank, plan = p, attacker = attacker and U.Guid(attacker), removed = removed}
    TC.Journal("sentinel_intercept", g, {why = why, rank = rank, uses = p.uses, cost = p.cost, extra = p.extra,
        next = p.next, spent = p.spent, removed = table.concat(removed, ","), attacker = attacker and U.Guid(attacker)})
    Log.Info(("sentinel[%s]: przechwycenie %d (ranga %d), koszt %d (+%d z Lua), nastepne %s, zdjete: %s"):format(
        tostring(why), p.uses, rank, p.cost, p.extra, p.next and tostring(p.next) or "brak (wyczerpany)",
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

-- Ranga III: poczatek tury postaci = nowa runda (D10): licznik rundy od zera, prog z powrotem 2.
function M.NewRound(char)
    if M.Rank(char) ~= 2 or not M.PER_ROUND then return end   -- BV2 B14: bez powrotu progu w nowej rundzie
    local g = U.Guid(char)
    local saved = M.Load(g)
    if type(saved) ~= "table" or (tonumber(saved.roundUses) or 0) == 0 then return end
    saved.roundUses = 0
    M.Save(g, saved)
    clearMarks(char)
    TC.Journal("sentinel_round", g, {})
end

-- ---------------------------------------------------------------- zdarzenia
TC.Subscribe("TurnStart", function(char) M.NewRound(char) end)

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357. causee = obserwator (zrodlo statusu).
Events.On("StatusApplied", function(obj, status, causee)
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
-- sim = przechwycenie bez atakujacego (koszt, prog, napis, Tempo) do proby bez walki z prawdziwym atakiem.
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
    Log.Info("sentinel: postac", g, "ranga", M.Rank(char), "postawa", U.HasStatus(char, M.STANCE), "wyczerpany",
        U.HasStatus(char, M.SPENT), "prog", #nxt > 0 and table.concat(nxt, ",") or "2", "stan", M.Load(g) or "-",
        "Tricki", tostring(amount) .. "/" .. tostring(max), "walka", U.InCombat(char))
    Log.Info("sentinel: ostatnie", last[g] or "brak")
    Log.Info("sentinel: liczniki", M.Stats())
end)

return M
