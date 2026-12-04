-- !at_diag on|off|status: jeden przelacznik diagnostyki dla agenta (stala flaga w ModVars AT_State, przezywa wczytanie save'a):
--   wlacza !at_clog (dziennik walki) i !at_watch (koszty rzutow), po wczytaniu save'a wlacza je sam (LevelGameplayStarted).
-- !at_res tricks [N] | action | bonus: ustawia zasob postaci gospodarza (testy reczne, nie przekracza maksimum).
-- !at_snap [opis]: migawka stanu postaci AT druzyny do AT_ScriptLog.txt (linie "snap ..."). Tylko odczyt: nic nie zmienia w grze.
--   Poziom klasy i postaci, HP, KP, modyfikatory Zr/Cha, Tricki, bron w slotach (template), pasywki/spelle/statusy AT_ (z turami),
--   roznica pasywek i spelli wzgledem poprzedniej migawki (awans: co doszlo, co zniklo).
-- Automatycznie, gdy diagnostyka wlaczona: po kreatorze, po wczytaniu, po awansie (+ !at_sync suchy przebieg), po respecu,
--   na starcie i koncu walki.
-- API Osiris (wzorce Gustav, Goals): GetEquippedItem(char, "Melee Main Weapon", _) Act1_DEN_*:1024, GetTemplate(item, _)
--   Act1_CHA_ShadowHeartRecruitment.txt:394, GetLevel(char, _) Act1_PLA_GithChokepoint.txt:935,
--   GetStatusTurns(obj, status, _) Act1_UND_KuoToaGod_Combat.txt:66.
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local CL = Ext.Require("Tests/CombatLog.lua")

local FLAG = "DiagAuto"
local SLOT_MELEE = "Melee Main Weapon"
local SLOT_OFF = "Melee Offhand Weapon"   -- VERIFY: nazwa slotu drugiej reki

local D = {prev = {}}

local function osi1(name, ...)
    local ok, v = U.Osi(name, ...)
    if ok then return v end
    return nil
end

local function itemOf(char, slot)
    local item = osi1("GetEquippedItem", char, slot)
    if item == nil or item == "" or tostring(item):find("^NULL_") then return "-" end
    local tpl = osi1("GetTemplate", item)
    return tostring(tpl or item):match("^(.-)_%x%x%x%x%x%x%x%x%-") or tostring(tpl or item)
end

local function sortedList(set)
    local out = U.SortedKeys(set)
    return #out, table.concat(out, ", ")
end

local function diff(prev, cur)
    local plus, minus = {}, {}
    for k in pairs(cur) do if not prev[k] then plus[#plus + 1] = k end end
    for k in pairs(prev) do if not cur[k] then minus[#minus + 1] = k end end
    table.sort(plus); table.sort(minus)
    return plus, minus
end

function D.Snap(char, why)
    local name = CL.Name(char)
    local g = U.Guid(char)
    local hp, max, thp = U.HP(char)
    local tr, trMax = U.GetResource(char)
    local p = ("snap %s [%s]"):format(name, tostring(why or "-"))
    Log.Info(("%s poziom klasy AT %s, postaci %s, HP %s/%s (+%s temp), KP %s, Zr %s, Cha %s, Tricki %s/%s, walka %s"):format(
        p, tostring(U.GetClassLevel(char)), tostring(osi1("GetLevel", char)), tostring(hp), tostring(max), tostring(thp),
        tostring(U.ArmorClass(char)), tostring(U.AbilityModifier(char, "Dexterity")),
        tostring(U.AbilityModifier(char, "Charisma")), tostring(tr), tostring(trMax), tostring(U.InCombat(char))))
    Log.Info(("%s bron: glowna %s, druga %s, dystansowa %s"):format(p, itemOf(char, SLOT_MELEE), itemOf(char, SLOT_OFF),
        itemOf(char, C.SLOT_RANGED)))
    local passives, okP = U.ListATPassives(char)
    local spells, okS = U.ListATSpells(char)
    local statuses = U.ListATStatuses(char)
    local n, s = sortedList(passives)
    Log.Info(("%s pasywki AT (%d%s): %s"):format(p, n, okP and "" or ", NIECZYTELNE", s))
    n, s = sortedList(spells)
    Log.Info(("%s spelle AT (%d%s): %s"):format(p, n, okS and "" or ", NIECZYTELNE", s))
    local st = {}
    for _, name2 in ipairs(U.SortedKeys(statuses)) do
        local turns = osi1("GetStatusTurns", char, name2)
        st[#st + 1] = turns and (name2 .. "(" .. tostring(turns) .. ")") or name2
    end
    Log.Info(("%s statusy AT (%d): %s"):format(p, #st, table.concat(st, ", ")))
    local prev = D.prev[g]
    if prev then
        local pp, pm = diff(prev.passives, passives)
        local sp, sm = diff(prev.spells, spells)
        if #pp + #pm + #sp + #sm > 0 then
            Log.Info(("%s ZMIANA od [%s]: pasywki +[%s] -[%s], spelle +[%s] -[%s]"):format(p, prev.why,
                table.concat(pp, ", "), table.concat(pm, ", "), table.concat(sp, ", "), table.concat(sm, ", ")))
        end
    end
    D.prev[g] = {passives = passives, spells = spells, why = tostring(why)}
end

function D.SnapParty(why)
    local n = 0
    for _, char in ipairs(U.PartyMembers()) do
        if U.IsArrowTrickster(char) then D.Snap(char, why); n = n + 1 end
    end
    if n == 0 then Log.Info("snap: brak postaci AT w druzynie (" .. tostring(why) .. ")") end
    Log.Flush()
end

local function enabled() return U.PVGet(FLAG, false) == true end

local function later(ms, fn)
    if not Events.After(ms, fn) then pcall(fn) end
end

local function startTools()
    Events.RunCommand("at_clog", {"on"})
    Events.RunCommand("at_watch", {"on"})
end

-- ---------------------------------------------------------------- wyzwalacze automatyczne
Events.On("LevelGameplayStarted", function()
    later(3000, function()
        if not enabled() then return end
        Log.Info("diag: wczytanie gry, diagnostyka wlaczona (flaga w save'ie)")
        startTools()
        D.SnapParty("wczytanie")
    end)
end)

Events.On("CharacterCreationFinished", function()
    later(4000, function() if enabled() then D.SnapParty("kreator") end end)   -- po zaladowaniu ekwipunku startowego
end)

Events.On("LeveledUp", function(char)
    later(2000, function()
        if not enabled() or not U.IsArrowTrickster(char) then return end
        D.Snap(char, "awans")
        Events.RunCommand("at_sync", {})
        Log.Flush()
    end)
end)

Events.On("RespecCompleted", function(char)
    later(2500, function() if enabled() and U.IsArrowTrickster(char) then D.Snap(char, "respec") end end)
end)

Events.On("CombatStarted", function()
    later(500, function() if enabled() then D.SnapParty("start walki") end end)
end)
Events.On("CombatEnded", function()
    later(1000, function() if enabled() then D.SnapParty("koniec walki") end end)
end)

-- ---------------------------------------------------------------- komendy
Events.Command("at_snap", function(...)
    local why = table.concat({...}, " ")
    D.SnapParty(why ~= "" and why or "recznie")
end)

-- !at_res tricks [N] | action | bonus: narzedzie testow recznych (U9). Bez N = maksimum puli. Postac gospodarza.
Events.Command("at_res", function(what, n)
    local char = U.Host()
    if char == nil then return Log.Warn("res: brak postaci gospodarza") end
    what = what and tostring(what):lower() or ""
    local uuid = nil
    if what == "action" then uuid = C.VANILLA_RESOURCES.ActionPoint
    elseif what == "bonus" then uuid = C.VANILLA_RESOURCES.BonusActionPoint
    elseif what ~= "tricks" then return Log.Warn("res: uzycie !at_res tricks [N] | action | bonus") end
    local cur, max = U.GetResource(char, uuid)
    if cur == nil then return Log.Warn("res: postac nie ma zasobu " .. what) end
    local want = tonumber(n) or max or 1
    if max and want > max then want = max end
    if want < 0 then want = 0 end
    U.SetResource(char, want, uuid)
    Log.Info(("res: %s %s -> %s (maks. %s)"):format(what, tostring(cur), tostring(want), tostring(max)))
end)

Events.Command("at_diag", function(arg)
    arg = arg and tostring(arg):lower() or "status"
    if arg == "on" then
        U.PVSet(FLAG, true)
        startTools()
        D.SnapParty("diag on")
        Log.Info("diag: WLACZONA (clog + watch + migawki; wlacza sie sama po wczytaniu tego save'a)")
    elseif arg == "off" then
        U.PVSet(FLAG, false)
        Events.RunCommand("at_clog", {"off"})
        Events.RunCommand("at_watch", {"off"})
        Log.Info("diag: WYLACZONA")
        Log.Flush()
    else
        Log.Info("diag: " .. (enabled() and "wlaczona" or "wylaczona"))
    end
end)

return D
