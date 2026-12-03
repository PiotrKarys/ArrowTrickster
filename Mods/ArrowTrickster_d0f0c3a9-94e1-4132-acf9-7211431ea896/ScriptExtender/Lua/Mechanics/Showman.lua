-- OWNS: Showman
-- Showman (wybor A na poz. 3, druga opcja na 9; stara klasa: pakiet 1, build 3; docs/projekt_licznik_tury.md v2 pkt 5).
-- Decyzja Show (inny skill / powtorka / neutralny / zwykly atak) zapada w Mechanics/TurnCounter.lua przy UsingSpell (M.OnUse).
-- Tu: statusy zgodne ze stanem licznika, tylko gdy postac ma pasywke AT_Showman i trwa jej tura:
--   AT_SHOW_ARMED  premia +mod Cha do testu ataku (dane: IF(SpellId(...)):RollBonus(Attack,CharismaModifier)); 2.+ inny skill ciagu,
--                  trwa do nastepnego UsingSpell (skoki Splittinga dziedzicza stan strzalu startowego, B2),
--   AT_SHOW_1..4   wskaznik Show na portrecie (4 = 4 i wiecej),
--   AT_SHOW_FINALE po 4. skillu ciagu: aura 6 m, sojusznicy +1 do testow ataku do poczatku Twojej nastepnej tury.
-- Koniec tury, reset, nowa runda/walka, wczytanie save'a: stan startowy (licznik) -> bez premii i wskaznika.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.PASSIVE = "AT_Showman"
M.ARMED = "AT_SHOW_ARMED"
M.FINALE = "AT_SHOW_FINALE"
M.LEVELS = {"AT_SHOW_1", "AT_SHOW_2", "AT_SHOW_3", "AT_SHOW_4"}
M.FINALE_SEC = 6.0
-- Wielki pokaz (poz. 18, pakiet 5 build 7, D6): AT_SHOW_GRAND (+mod Cha do obrazen skilli, jak premia: takze ujemny),
-- od 5. innego skilla ciagu (licznik: pole grand), trwa do nastepnego UsingSpell, reset razem z Show.
M.GRAND_PASSIVE = "AT_GrandShow"
M.GRAND = "AT_SHOW_GRAND"      -- 1 tura; TickType StartTurn zdejmuje na poczatku Twojej nastepnej tury (wzorzec AT_ECHO_OWNER)

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- Statusy, ktore powinny byc na postaci dla stanu licznika. passive = ma AT_Showman, grandPassive = ma AT_GrandShow.
function M.Want(st, passive, grandPassive)
    st = st or {}
    local out = {armed = false, level = nil, grand = false}
    if not passive or not st.inTurn then return out end
    local show = tonumber(st.show) or 0
    out.armed = st.armed == true
    out.grand = grandPassive == true and st.grand == true
    if show >= 1 then out.level = M.LEVELS[math.min(show, #M.LEVELS)] end
    return out
end

-- Napis nad glowa (pakiet 3, build 0): "Show II/III/IV!" tylko przy wzroscie wskaznika do 2/3/4
-- (bez napisu przy Show 1, resecie, powtorce i 5.+ skillu, bo wskaznik zostaje na 4). have = jak w M.Plan.
M.TEXTS = {nil, "AT_SHOW_TXT_2", "AT_SHOW_TXT_3", "AT_SHOW_TXT_4"}
M.TEXT_SEC = 6.0
function M.Overhead(have, want)
    if not want or not want.level then return nil end
    local new, old = 0, 0
    for i, n in ipairs(M.LEVELS) do
        if n == want.level then new = i end
        if have[n] then old = math.max(old, i) end
    end
    if new >= 2 and new > old then return M.TEXTS[new] end
    return nil
end

-- have = zbior statusow Showmana na postaci (ARMED, LEVELS). Wynik: lista {"remove"|"apply", status}.
function M.Plan(have, want)
    local ops = {}
    for _, n in ipairs(M.LEVELS) do
        if have[n] and n ~= want.level then ops[#ops + 1] = {"remove", n} end
    end
    if want.level and not have[want.level] then ops[#ops + 1] = {"apply", want.level} end
    if want.armed and not have[M.ARMED] then ops[#ops + 1] = {"apply", M.ARMED} end
    if not want.armed and have[M.ARMED] then ops[#ops + 1] = {"remove", M.ARMED} end
    if want.grand and not have[M.GRAND] then ops[#ops + 1] = {"apply", M.GRAND} end
    if not want.grand and have[M.GRAND] then ops[#ops + 1] = {"remove", M.GRAND} end
    return ops
end

-- ---------------------------------------------------------------- gra
local stats = {syncs = 0, ops = 0, finales = 0, armedOn = 0, texts = 0}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function have(char)
    local h = {}
    for _, n in ipairs(M.LEVELS) do if U.HasStatus(char, n) then h[n] = true end end
    if U.HasStatus(char, M.ARMED) then h[M.ARMED] = true end
    if U.HasStatus(char, M.GRAND) then h[M.GRAND] = true end
    return h
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172; -1 = bez limitu (zdejmuje Lua).
function M.Sync(char, st, why)
    local ok, g = TC.IsAT(char)
    if not ok then return 0 end
    st = st or TC.Get(char)
    local want = M.Want(st, U.HasPassive(char, M.PASSIVE), U.HasPassive(char, M.GRAND_PASSIVE))
    local h = have(char)
    local ops = M.Plan(h, want)
    local text = M.Overhead(h, want)
    if text then
        -- Odstep jak napisy rzutu (DebuffRoll.STAGGER_MS): gra laczy statusy z tej samej klatki.
        local function show() U.Osi("ApplyStatus", char, text, M.TEXT_SEC, 1, char) end
        if not Events.After(DR.STAGGER_MS or 350, show) then show() end
        stats.texts = stats.texts + 1
    end
    for _, op in ipairs(ops) do
        if op[1] == "remove" then U.Osi("RemoveStatus", char, op[2])
        else
            U.Osi("ApplyStatus", char, op[2], -1.0, 1, char)
            if op[2] == M.ARMED then stats.armedOn = stats.armedOn + 1 end
        end
    end
    stats.syncs = stats.syncs + 1
    stats.ops = stats.ops + #ops
    if #ops > 0 then
        local list = {}
        for _, op in ipairs(ops) do list[#list + 1] = op[1] .. " " .. op[2] end
        TC.Journal("show_sync", g, {why = why, ops = table.concat(list, ", "), show = st.show, armed = want.armed})
    end
    return #ops
end

TC.Subscribe("Changed", function(char, st, why) M.Sync(char, st, why) end)

-- 4. skill ciagu (licznik: res.finale przy UsingSpell): aura sojusznikow.
TC.Subscribe("SkillUse", function(char, spell, cls, res)
    if not (res and res.finale) or not U.HasPassive(char, M.PASSIVE) then return end
    U.Osi("ApplyStatus", char, M.FINALE, M.FINALE_SEC, 1, char)
    stats.finales = stats.finales + 1
    TC.Journal("show_finale", U.Guid(char), {spell = spell})
    Log.Info("show: 4. skill (" .. tostring(spell) .. "), aura sojusznikow do nastepnej tury")
end)

-- Zapas dla TickType StartTurn: nowa tura postaci i koniec walki zdejmuja aure.
TC.Subscribe("TurnStart", function(char) if U.HasStatus(char, M.FINALE) then U.Osi("RemoveStatus", char, M.FINALE) end end)
Events.On("LeftCombat", function(char)
    if TC.IsAT(char) and U.HasStatus(char, M.FINALE) then U.Osi("RemoveStatus", char, M.FINALE) end
end)

local function eachAT(fn)
    for _, p in ipairs(U.PartyMembers()) do
        if TC.IsAT(p) then fn(p) end
    end
end

-- Po dodaniu pasywki przez QoL_ProgressionSync (1,5 s po wczytaniu / awansie).
Events.On("LevelGameplayStarted", function()
    Events.After(3000, function() eachAT(function(p) M.Sync(p, nil, "wczytanie (po sync)") end) end)
end)
Events.On("LeveledUp", function(char) Events.After(3000, function() M.Sync(char, nil, "awans") end) end)
Events.On("RespecCompleted", function(char) Events.After(3000, function() M.Sync(char, nil, "respec") end) end)

-- ---------------------------------------------------------------- konsola: !at_show [0-4]
-- Ustawia Show gospodarza (ciag z grup-atrap, ktore nie koliduja z prawdziwymi skillami). >= 1: premia uzbrojona.
Events.Command("at_show", function(arg)
    local host = U.Host()
    if host == nil or not TC.IsAT(host) then return Log.Warn("show: gospodarz nie jest AT") end
    local n = tonumber(arg)
    if n ~= nil then
        n = math.floor(n)
        if n < 0 or n > 4 then return Log.Warn("show: !at_show <0-4>") end
        local st = TC.Get(host)
        if not st.inTurn then Log.Warn("show: poza Twoja tura (stan ustawiony, statusy dopiero w turze)") end
        TC.Modify(host, "komenda at_show " .. n, function(s)
            local groups = {}
            for i = 1, n do groups[i] = "TEST" .. i end
            s.chain, s.show, s.armed = table.concat(groups, ","), n, n >= 1
            return s
        end)
    end
    eachAT(function(p)
        local st = TC.Get(p)
        local h = have(p)
        local on = {}
        for k in pairs(h) do on[#on + 1] = k end
        table.sort(on)
        Log.Info(("show: %s pasywka %s, w turze %s, Show %s [%s], premia %s, statusy [%s], aura %s"):format(
            U.Guid(p), tostring(U.HasPassive(p, M.PASSIVE)), tostring(st.inTurn == true), tostring(st.show or 0),
            tostring(st.chain or ""), tostring(st.armed == true), table.concat(on, ","), tostring(U.HasStatus(p, M.FINALE))))
    end)
    Log.Info("show: liczniki", M.Stats())
end)

return M
