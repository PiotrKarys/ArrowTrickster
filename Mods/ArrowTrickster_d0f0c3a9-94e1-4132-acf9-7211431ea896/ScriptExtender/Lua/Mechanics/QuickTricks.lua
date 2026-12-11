-- OWNS: QuickTricks
-- Szybkie sztuczki (poz. 4): doplata 1/2/4/8 w turze (tabela w TurnCounter.QuickCost; Wielki final: 0/0/0/1/4/8, A2) (stara klasa:
-- pakiet 1, build 2; docs/projekt_licznik_tury.md v2 pkt 4). Rozped (poz. 16 starej klasy) usuniety (R13: feat na 16).
-- Dane: stala pasywka AT_QuickTricks (bez przelacznika, decyzja autora 2026-12-10; OnCast -> znacznik AT_QUICK_EV; blokada przez koszt skilla z doplata)
--       i statusy progu AT_QUICK_COST_1/2/4/8 (Boosts: IF(not HasActionResource('ActionPoint',...)):UnlockSpellVariant(..., +N Trickow, akcja 0)).
-- Lua (tu): trzyma na postaci dokladnie jeden status progu zgodny z licznikiem tury (Mechanics/TurnCounter.lua, pole quick).
--   Start tury, koniec tury, nowa runda/walka, koniec walki, wczytanie save'a: prog 1 (licznik wraca do stanu startowego).
--   Uzycie (AT_QUICK_EV): licznik +1 -> prog 2, 4, 8 (dalej 8). Poza walka bez liczenia (prog 1).
-- Koszt i blokada zostaja w danych (decyzja autora 4: Lua wybiera tylko prog).
-- Odswiezenie progu (GATE): IF(not HasActionResource('ActionPoint',...)) w Boosts statusu progu (i warstw AT_QUICK_SHADOW_N /
--   AT_QUICK_BOW_N z jego OnApplyFunctors) liczy sie tylko przy nalozeniu statusu (T1.1, pulapka w docs/zasady/00_ZASADY_I_PULAPKI.md).
--   Bez przelacznika zmiana warunku = zmiana akcji, wiec prog nakladamy ponownie (M.Refresh): po kazdym rzucie postaci w walce
--   (CastedSpell: akcja juz pobrana, T1.3), na starcie tury (akcja wraca, M.TURN_REFRESH_MS), po walce (M.LEFT_REFRESH_MS),
--   po wczytaniu, awansie i respecu. VERIFY: czy HasActionResource w IF statusu tez liczy sie tylko przy nalozeniu (jesli liczy sie
--   na biezaco, odswiezenie jest zbedne, ale nieszkodliwe); czy Overwrite odpala ponownie OnApplyFunctors (warstwy cienia i Uklonu).
--   Wielki final, wariant B (autor 2026-12-11): prog 0 (AT_QUICK_COST_0, AT_QUICK_SHADOW_0) nie ma w Boosts warunku akcji - darmowe
--   uzycia nie zuzywaja akcji takze przy wolnej akcji. Skutki tutaj: (1) prog 0 jest zawsze "uzbrojony" (armed = true), wiec
--   AT_QUICK_EV liczy uzycie bez wzgledu na akcje; (2) AT_IN_SHADOW (wariant przy wolnej akcji) ma w Boosts wyjatek na AT_QUICK_COST_0,
--   wiec przy kazdym nalozeniu/zdjeciu progu 0 odswiezamy AT_IN_SHADOW (T1.1). Po 3. darmowym uzyciu prog 1/4/8 wraca do warunku akcji.
--   Luka: akcja oddana postaci przez kogos innego (np. Przyspieszenie od sojusznika) bez rzutu postaci = prog nieodswiezony do jej rzutu.
-- Tryby do testu (do konca sesji Lua, !at_quick gate|swap):
--   GATE "refresh" (domyslnie): prog nakladany ponownie (Overwrite) w chwilach wyzej; "readd": zdjecie + nalozenie;
--        "data": bez odswiezania (IF w Boosts liczylby sie sam).
--   SWAP "defer" (domyslnie): nowy prog po zakonczeniu rzutu (CastedSpell / DEFER_MS), zeby biezacy
--        rzut na pewno zaplacil stary prog; "now": od razu przy AT_QUICK_EV (wersja z projektu pkt 4.2; T1.3).
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local R = Ext.Require("Core/Registry.lua")

local M = {}

M.PASSIVE = "AT_QuickTricks"
M.EV = "AT_QUICK_EV"
M.BOW = "AT_BOW_FREE"   -- Uklon (Mechanics/Bow.lua): uzycie bez doplaty i bez liczenia (Z1)
M.REFRESH_ALSO = {"AT_IN_SHADOW"}   -- warstwa Cienistego lucznika: IF(HasActionResource) w Boosts, odswiezana razem z progiem
-- Progi = QUICK_COSTS u FINALE_COSTS (balans.json), kazdy ma status AT_QUICK_COST_<prog> w danych (check_mod).
local THRESHOLDS = {}
do
    local seen = {}
    for _, list in ipairs({R.balance.QUICK_COSTS, R.balance.FINALE_COSTS}) do
        for _, v in ipairs(list) do
            if not seen[v] then seen[v] = true THRESHOLDS[#THRESHOLDS + 1] = v end
        end
    end
    table.sort(THRESHOLDS)
end
M.COST_STATUS = {}
for _, n in ipairs(THRESHOLDS) do M.COST_STATUS[n] = ("AT_QUICK_COST_%d"):format(n) end
M.COST_STATUS_FINALE = "AT_QUICK_COST_0"   -- Wielki final (pakiet 5 build 10, D9): doplata 0
M.COST_STATUS[0] = M.COST_STATUS_FINALE
M.ALL = {M.COST_STATUS_FINALE}
for _, n in ipairs(THRESHOLDS) do M.ALL[#M.ALL + 1] = M.COST_STATUS[n] end
M.GATES = {data = true, refresh = true, readd = true}
M.SWAPS = {now = true, defer = true}
M.GATE = "refresh"
M.SWAP = "defer"
M.DEFER_MS = 4000       -- zapas, gdy CastedSpell nie przyjdzie
M.LATE_SYNC_MS = 3000   -- po wczytaniu / awansie: QoL_ProgressionSync dodaje pasywki po 1,5 s
M.TURN_REFRESH_MS = 500 -- start tury: odswiezenie progu po przywroceniu akcji (VERIFY: kolejnosc TurnStarted i odnowienia akcji)
M.LEFT_REFRESH_MS = 6500  -- po walce: akcja wraca z runda poza walka (6 s)
M.LADDER_REFRESH_MS = 150 -- zwrot akcji z Drabinki (AT_LADDER_ACTION, RestoreResource w OnApplyFunctors): odswiezenie progu po zwrocie
M.LADDER_ACTION = "AT_LADDER_ACTION"

local function now()
    local ok, t = pcall(Ext.Utils.MonotonicTime)
    return ok and t or 0
end

-- ---------------------------------------------------------------- funkcje czyste (testy state)
function M.StatusFor(cost)
    return M.COST_STATUS[tonumber(cost)] or M.COST_STATUS[THRESHOLDS[#THRESHOLDS]]
end

-- have = zbior statusow progu na postaci, want = nazwa albo nil (nil = zdjac wszystkie), gate = tryb odswiezenia (albo nil).
-- Wynik: lista operacji {"remove"|"apply", status}. Jeden prog na postaci; odswiezenie tylko na zadanie (M.Refresh: zmiana akcji).
function M.Plan(have, want, gate)
    local ops = {}
    for _, n in ipairs(M.ALL) do
        if have[n] and n ~= want then ops[#ops + 1] = {"remove", n} end
    end
    if want then
        if not have[want] then
            ops[#ops + 1] = {"apply", want}
        elseif gate == "refresh" then
            ops[#ops + 1] = {"apply", want}
        elseif gate == "readd" then
            ops[#ops + 1] = {"remove", want}
            ops[#ops + 1] = {"apply", want}
        end
    end
    return ops
end

-- Prog pokazywany teraz: w trakcie rzutu (SWAP defer) zostaje stary, potem z licznika. opts = TC.QuickOpts.
function M.ShownCost(st, flight, swap, opts)
    if flight and swap == "defer" then return flight.cost end
    return TC.Markers(st, opts).quickCost
end

-- ---------------------------------------------------------------- stan sesji
local inFlight = {}   -- g -> {cost = prog zaplacony w biezacym rzucie, t}
local last = {}       -- g -> ostatnia synchronizacja (diagnostyka)
local armed = {}      -- g -> akcja 0 przy ostatnim nalozeniu progu (true/false; nil = nieczytelne): stan IF w Boosts (T1.1)
local stats = {ev = 0, syncs = 0, ops = 0, refresh = 0, deferred = 0, deferTimeout = 0}

-- P6 (2026-12-08, 05 §2 poz. 10): wpis "w trakcie rzutu" nie przechodzi do nastepnej walki. Czyszczenie TYLKO po walce:
-- w turze wpis jest potrzebny trybowi SWAP "defer" (koniec rzutu), a zapas na brak konca rzutu to timeout M.DEFER_MS.
-- char = nil -> wszyscy (CombatEnded); char -> tylko ta postac (LeftCombat). Zwraca liczbe usunietych wpisow.
function M.ClearFlights(why, char)
    local n = 0
    if char ~= nil then
        local g = U.Guid(char)
        if g ~= nil and inFlight[g] ~= nil then inFlight[g] = nil n = 1 end
    else
        for g in pairs(inFlight) do inFlight[g] = nil n = n + 1 end
    end
    if n > 0 then Log.Info(("quick: czyszczenie po walce (%s), wpisow %d"):format(tostring(why), n)) end
    return n
end
-- Testy state (jak Power.NoteApplied): zapis i odczyt wpisu bez gry.
function M.NoteFlight(g, cost, t) inFlight[g] = {cost = cost, t = t} end
function M.InFlight(g) return inFlight[g] end

function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function have(char)
    local h = {}
    for _, n in ipairs(M.ALL) do
        if U.HasStatus(char, n) then h[n] = true end
    end
    return h
end

-- Stala pasywka (bez przelacznika) odpala AT_QUICK_EV przy KAZDYM rzucie skilla z listy QUICK, takze 1. uzyciu za akcje.
-- Uzycie liczy sie jako Szybkie tylko, gdy wariant z doplata byl wlaczony: prog nalozony przy akcji 0 (armed). Akcji nie da sie
-- sprawdzic przy OnCast (koszt pobrany przed OnCast, T1.3: akcja zawsze juz 0). Czysta decyzja (testy state):
-- armed = true/false/nil (nil = akcja nieczytelna: liczy sie jak dawniej), bow = AT_BOW_FREE na postaci.
-- Wynik: "count" (licznik +1, doplata zaplacona) | "action" (zwykle uzycie za akcje, bez liczenia) | "bow" (Uklon wygrywa, Z1).
function M.UseKind(isArmed, bow)
    if isArmed == false then return "action" end
    if bow then return "bow" end
    return "count"
end

-- Stan "uzbrojenia" po nalozeniu progu `status`: prog 0 (Wielki final) bez warunku akcji = zawsze true; pozostale = akcja zuzyta
-- (spent: true/false/nil). Czysta (testy state).
function M.ArmedFor(status, spent)
    if status == M.COST_STATUS_FINALE then return true end
    return spent
end

-- Czy plan operacji naklada albo zdejmuje prog 0 (wtedy AT_IN_SHADOW wymaga odswiezenia). Czysta (testy state).
function M.TouchesFinale(ops)
    for _, op in ipairs(ops or {}) do
        if op[2] == M.COST_STATUS_FINALE then return true end
    end
    return false
end

function M.Armed(char)
    local g = U.Guid(char)
    return g and armed[g]
end

-- Testy state: ustawienie stanu bez gry.
function M.SetArmed(g, v) armed[g] = v end

local function actionSpent(char)
    local ap = U.GetResource(char, C.VANILLA_RESOURCES.ActionPoint)
    if type(ap) ~= "number" then return nil end
    return ap <= 0
end

function M.CurrentCost(char)
    local st = TC.Get(char)
    if st == nil then return nil end
    return M.ShownCost(st, inFlight[U.Guid(char)], M.SWAP, TC.QuickOpts(char))
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): -1 = bez limitu (Mechanics/Shield.lua:172, wzorzec Gustav Goals).
-- Osi.RemoveStatus(obj, status): Gustav Act1_CAMP_GoblinHuntCelebration.txt:1266 (Core/Util.lua).
function M.Sync(char, st, why, gate)
    local ok, g = TC.IsAT(char)
    if not ok then return nil, 0 end
    st = st or TC.Get(char)
    local want
    if U.HasPassive(char, M.PASSIVE) then want = M.StatusFor(M.ShownCost(st, inFlight[g], M.SWAP, TC.QuickOpts(char))) end
    local h = have(char)
    local ops = M.Plan(h, want, gate)
    for _, op in ipairs(ops) do
        if op[1] == "remove" then U.Osi("RemoveStatus", char, op[2])
        else U.Osi("ApplyStatus", char, op[2], -1.0, 1, char) end
    end
    -- prog nalozony (na nowo): IF w Boosts policzony teraz, przy tej akcji (T1.1) -> stan do rozliczenia AT_QUICK_EV.
    -- Prog 0 (Wielki final) nie ma warunku akcji: zawsze uzbrojony (M.ArmedFor).
    if want == nil then
        armed[g] = nil
    else
        for _, op in ipairs(ops) do
            if op[1] == "apply" then armed[g] = M.ArmedFor(op[2], actionSpent(char)) break end
        end
    end
    -- AT_IN_SHADOW ma wyjatek na AT_QUICK_COST_0 (Boosts liczone przy nalozeniu, T1.1): po kazdej zmianie progu 0 nalozony na nowo.
    if M.TouchesFinale(ops) and U.HasStatus(char, "AT_IN_SHADOW") then U.Osi("ApplyStatus", char, "AT_IN_SHADOW", -1.0, 1, char) end
    stats.syncs = stats.syncs + 1
    stats.ops = stats.ops + #ops
    if gate and gate ~= "data" then stats.refresh = stats.refresh + 1 end
    last[g] = {why = why, want = want, ops = #ops, gate = gate, t = now()}
    if #ops > 0 then
        local list = {}
        for _, op in ipairs(ops) do list[#list + 1] = op[1] .. " " .. op[2] end
        TC.Journal("quick_sync", g, {why = why, want = want, ops = table.concat(list, ", "), gate = gate, armed = armed[g]})
    end
    return want, #ops
end

-- Tryb odswiezenia dla Sync (nil = bez odswiezania, gdy GATE "data").
local function gateNow() return M.GATE ~= "data" and M.GATE or nil end

-- Ponowne nalozenie progu, zeby IF(HasActionResource) w Boosts policzyl sie od nowa (naglowek: GATE). Publiczne dla testow.
-- Razem z progiem: warstwy kosztu z tym samym warunkiem akcji, ktore nie maja czasu ani OnApplyFunctors (M.REFRESH_ALSO;
-- AT_IN_SHADOW naklada pasywka AT_ShadowArcher przy ruchu, Overwrite, -1). AT_BOW_FREE celowo nie: ma czas 1 tury, a jego
-- wariant i warstwa AT_QUICK_BOW_N daja ten sam koszt (0 Trikow, 0 akcji).
function M.Refresh(char, why)
    if not TC.IsAT(char) then return nil, 0 end
    stats.refreshCalls = (stats.refreshCalls or 0) + 1
    if gateNow() then
        for _, n in ipairs(M.REFRESH_ALSO) do
            if U.HasStatus(char, n) then U.Osi("ApplyStatus", char, n, -1.0, 1, char) end
        end
    end
    return M.Sync(char, nil, why, gateNow())
end

local function syncLater(char, why)
    Events.After(M.LATE_SYNC_MS, function() M.Refresh(char, why) end)
end

-- ---------------------------------------------------------------- zdarzenia
-- Kazda zmiana licznika (start/koniec tury, reset, uzycie, wczytanie) -> prog zgodny ze stanem.
TC.Subscribe("Changed", function(char, st, why) M.Sync(char, st, why) end)

local function endFlight(char, g, why, gate)
    local f = inFlight[g]
    inFlight[g] = nil
    M.Sync(char, nil, why, gate)
    return f
end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357 (Core/Events.lua).
Events.OnStatus("StatusApplied", {M.EV}, function(obj, status)
    status = tostring(status)
    if status ~= M.EV then return end
    local ok, g = TC.IsAT(obj)
    if not ok then return end
    if status == M.EV then
        stats.ev = stats.ev + 1
        local kind = M.UseKind(armed[g], U.HasStatus(obj, M.BOW))
        if kind == "action" then
            -- 1. uzycie za akcje (wariant z doplata byl wylaczony): bez liczenia; akcja juz zuzyta -> prog odswiezy CastedSpell
            stats.action = (stats.action or 0) + 1
            TC.Journal("quick_action", g, {})
            return
        end
        -- Z1 (decyzja autora 2026-12-05): Uklon wygrywa z Szybkimi sztuczkami - skill po Uklonie bez doplaty (dane: AT_QUICK_BOW_N
        -- = Tricki 0) i bez podnoszenia progu (tu: licznik bez zmian). AT_BOW_FREE schodzi dopiero po CastedSpell (Bow.lua).
        if kind == "bow" then
            stats.bowSkip = (stats.bowSkip or 0) + 1
            TC.Journal("quick_bow", g, {})
            Log.Info("quick: uzycie z Uklonem - bez doplaty, prog bez zmian")
            return
        end
        local paid = M.CurrentCost(obj)
        local t = now()
        if M.SWAP == "defer" then
            M.NoteFlight(g, paid, t)
            stats.deferred = stats.deferred + 1
            Events.After(M.DEFER_MS, function()
                local f = inFlight[g]
                if f and f.t == t then
                    stats.deferTimeout = stats.deferTimeout + 1
                    Log.Warn("quick: brak konca rzutu po", M.DEFER_MS, "ms, prog z licznika (", g, ")")
                    endFlight(obj, g, "po rzucie (czas)", gateNow())
                end
            end)
        end
        local st, nextCost = TC.QuickUse(obj)
        Log.Info(("quick: uzycie %s w turze, zaplacono doplate %s, nastepna %s (%s)"):format(
            tostring(st and st.quick), tostring(paid), tostring(nextCost), M.SWAP))
    end
end)

-- CastedSpell (licznik: SkillDone, kazdy rzut postaci AT). Koniec rzutu (jedyny sygnal poza DEFER_MS) i odswiezenie progu:
-- akcja mogla zostac zuzyta (albo oddana, np. Przyplyw akcji), a IF w Boosts liczy sie tylko przy nalozeniu (naglowek: GATE).
-- Poza walka bez odswiezania (akcja wraca sama z runda; prog odswieza wyjscie z walki).
TC.Subscribe("SkillDone", function(char)
    local g = U.Guid(char)
    if inFlight[g] then
        endFlight(char, g, "CastedSpell", gateNow())
    elseif U.InCombat(char) then
        M.Refresh(char, "po rzucie")
    end
end)

-- Zwrot akcji z Drabinki (szczebel show4/kill = akcja): status nakladany po SkillDone, czyli po odswiezeniu progu wyzej; bez
-- ponownego nalozenia IF w Boosts zostaje przy "akcja 0" i nastepny skill z listy szedlby z doplata (przeglad kodu 2026-12-11).
Events.OnStatus("StatusApplied", M.LADDER_ACTION, function(obj, status)
    if tostring(status) ~= M.LADDER_ACTION then return end
    if TC.IsAT(obj) and U.InCombat(obj) then
        Events.After(M.LADDER_REFRESH_MS, function() M.Refresh(obj, "zwrot akcji (drabinka)") end)
    end
end)
-- Start tury: akcja wraca (TurnStarted, Core/Events.lua). Odswiezenie od razu i drugi raz z opoznieniem, bo kolejnosc zdarzenia
-- i odnowienia akcji nie jest potwierdzona (VERIFY); rzut w pierwszych M.TURN_REFRESH_MS tury moze trafic na stary stan.
TC.Subscribe("TurnStart", function(char)
    M.Refresh(char, "start tury")
    Events.After(M.TURN_REFRESH_MS, function() M.Refresh(char, "start tury (po " .. M.TURN_REFRESH_MS .. " ms)") end)
end)

local function eachAT(fn)
    for _, p in ipairs(U.PartyMembers()) do
        if TC.IsAT(p) then fn(p) end
    end
end

-- LevelGameplayStarted (Core/Events.lua:12): stan z save'a juz zsynchronizowany przez Changed z licznika; tu drugi raz po
-- dodaniu pasywek przez QoL_ProgressionSync. LeveledUp / RespecCompleted: pasywka mogla dojsc albo zniknac.
-- Zgodnosc ze starymi save'ami (2026-12-11): status AT_QUICK_ON (dawny przelacznik) zostal w statach jako pusty wpis
-- (tools/stats_src/Status_BOOST.txt), bo save z nim na postaci wysypywal gre przy wczytaniu; tu go zdejmujemy.
M.LEGACY_STATUS = "AT_QUICK_ON"
Events.On("LevelGameplayStarted", function()
    inFlight = {}
    armed = {}
    eachAT(function(p)
        if U.HasStatus(U.Guid(p), M.LEGACY_STATUS) then
            U.Osi("RemoveStatus", p, M.LEGACY_STATUS)
            Log.Info("quick: zdjety stary status", M.LEGACY_STATUS, "(save sprzed pakietu 1)")
        end
    end)
    eachAT(function(p) M.Refresh(p, "wczytanie") end)   -- od razu (armed puste do LATE_SYNC_MS; przeglad kodu 2026-12-11)
    Events.After(M.LATE_SYNC_MS, function() eachAT(function(p) M.Refresh(p, "wczytanie (po sync)") end) end)
end)
Events.On("LeveledUp", function(char) syncLater(char, "awans") end)
Events.On("RespecCompleted", function(char) syncLater(char, "respec") end)

-- P6 (2026-12-08, 05 §2 poz. 10): koniec walki czysci wpisy "w trakcie rzutu" (LeftCombat = per postac, CombatEnded = wszyscy).
-- Po walce prog odswiezany, gdy akcja wroci (M.LEFT_REFRESH_MS): inaczej wariant z doplata zostaje wlaczony poza walka.
Events.On("LeftCombat", function(char)
    M.ClearFlights("LeftCombat", char)
    if TC.IsAT(char) then Events.After(M.LEFT_REFRESH_MS, function() M.Refresh(char, "po walce") end) end
end)
Events.On("CombatEnded", function() M.ClearFlights("CombatEnded") end)

-- ---------------------------------------------------------------- konsola: !at_quick [1|2|4|8 | gate data|refresh|readd | swap now|defer]
local INDEX = {}   -- prog -> liczba uzyc w turze, po ktorej obowiazuje (QUICK_COSTS[i] -> i - 1)
for i, v in ipairs(R.balance.QUICK_COSTS) do INDEX[v] = i - 1 end

Events.Command("at_quick", function(arg, val)
    arg = arg and tostring(arg):lower() or ""
    if arg == "gate" or arg == "swap" then
        local set = arg == "gate" and M.GATES or M.SWAPS
        val = val and tostring(val):lower() or ""
        if not set[val] then return Log.Warn("quick: !at_quick " .. arg .. " " .. (arg == "gate" and "data|refresh|readd" or "now|defer")) end
        if arg == "gate" then M.GATE = val else M.SWAP = val end
        Log.Info("quick: tryb", arg, "=", val, "(do konca sesji Lua)")
        eachAT(function(p) M.Sync(p, nil, "zmiana trybu", M.GATE ~= "data" and M.GATE or nil) end)
    elseif INDEX[tonumber(arg)] then
        local n = INDEX[tonumber(arg)]
        local host = U.Host()
        if host == nil or not TC.IsAT(host) then return Log.Warn("quick: gospodarz nie jest AT") end
        inFlight[U.Guid(host)] = nil
        TC.Modify(host, "komenda at_quick " .. arg, function(st) st.quick = n return st end)
        Log.Info("quick: prog ustawiony na", arg, "(uzyc w turze:", n, ")")
    elseif arg ~= "" then
        return Log.Warn("quick: !at_quick [1|2|4|8 | gate data|refresh|readd | swap now|defer]")
    end
    eachAT(function(p)
        local g = U.Guid(p)
        local st = TC.Get(p)
        local h = have(p)
        local on = {}
        for _, n in ipairs(M.ALL) do if h[n] then on[#on + 1] = n end end
        local ap = U.GetResource(p, C.VANILLA_RESOURCES.ActionPoint)
        Log.Info(("quick: %s pasywka %s, akcja %s (doplata dziala przy 0), prog nalozony przy akcji 0: %s, uzyc w turze %s, doplata teraz %s, statusy progu [%s], w trakcie rzutu %s | gate %s, swap %s"):format(
            g, tostring(U.HasPassive(p, M.PASSIVE)), tostring(ap), tostring(armed[g]), tostring(st and st.quick or 0),
            tostring(M.CurrentCost(p)), table.concat(on, ","), tostring(inFlight[g] ~= nil), M.GATE, M.SWAP))
        Log.Info("quick: ostatnia synchronizacja", last[g] or "brak")
    end)
    Log.Info("quick: liczniki", M.Stats())
end)

return M
