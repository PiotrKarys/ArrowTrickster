-- !at_spawn [n=3] [hp=80] | !at_spawn clear
-- Narzedzie testowe: n wrogich manekinow (Commoner, ten sam template co runner) 6-10 m przed postacia, w grupie
-- (wszystkie w promieniu skoku Splittinga 18 m od siebie), +hp max HP, od razu walka (EnterCombat).
-- Obiekty tymczasowe (CreateAt temporary=1); "clear" usuwa je (RequestDeleteTemporary). Nic nie zmienia w danych.
-- Wzorce Osiris: CreateAt Gustav Act1_DEN_Apprentice.txt:1220, SetRelationTemporaryHostile Act1_GOB_SpiderNest.txt:979,
-- EnterCombat Act1_CHA_Chapel.txt:2106, RequestDeleteTemporary GustavDev Act3c_END_HighHallInterior.txt:2506.
-- Wspolne funkcje (S.CreateHostiles, S.Delete) uzywa tez Tests/Probe.lua (!at_probe spawn|clear).
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")

local S = {}
local spawned = {}

-- Usuwa podane manekiny (obiekty tymczasowe). Zwraca liczbe.
function S.Delete(list)
    local n = 0
    for _, d in ipairs(list or {}) do
        if not U.Osi("RequestDeleteTemporary", d) then U.Osi("RequestDelete", d) end
        n = n + 1
    end
    return n
end

-- Wrogie manekiny w podanych pozycjach {{x,y,z},...}: +hp max HP, wrogosc z char; po 1 s pelne HP i walka,
-- potem onReady(made). Zwraca liste guidow (pusta = CreateAt nieudany).
function S.CreateHostiles(char, positions, hp, onReady)
    local made = {}
    for _, p in ipairs(positions) do
        local ok, g = U.Osi("CreateAt", C.TEMPLATES.DUMMY, p[1], p[2], p[3], 1, 0, "")
        if ok and g then
            made[#made + 1] = g
            -- VERIFY: Osi.AddBoosts(target, boosts, cause, source)
            if hp > 0 then U.Osi("AddBoosts", g, ("IncreaseMaxHP(%d)"):format(hp), C.TEST_BOOST_CAUSE, g) end
            U.Osi("SetRelationTemporaryHostile", g, char)
            U.Osi("SetRelationTemporaryHostile", char, g)
        end
    end
    if #made == 0 then return made end
    Ext.Timer.WaitFor(1000, function()
        for _, g in ipairs(made) do
            U.Osi("SetHitpointsPercentage", g, 100.0)
            U.Osi("EnterCombat", g, char)
        end
        if onReady then onReady(made) end
    end)
    return made
end

-- Manekiny z ostatniego !at_spawn (kopia listy; Tests/Force.lua: !at_force oa rusza tylko nimi).
function S.Spawned()
    local out = {}
    for i, g in ipairs(spawned) do out[i] = g end
    return out
end

local function clear()
    local n = S.Delete(spawned)
    spawned = {}
    Log.Info(("spawn: usunieto %d"):format(n))
end

Events.Command("at_spawn", function(a, b)
    if a == "clear" then return clear() end
    local char = U.Host()
    if char == nil then return Log.Error("spawn: brak postaci gracza") end
    if U.InDialog(char) then return Log.Warn("spawn: postac jest w dialogu") end
    local n = math.max(1, math.min(6, tonumber(a) or 3))
    local hp = math.max(0, math.min(1000, tonumber(b) or 80))
    local x, y, z = U.Position(char)
    if x == nil then return Log.Error("spawn: Osi.GetPosition nieudane") end
    local pos = {}
    for i = 1, n do
        pos[i] = {x + 6.0 + 2.0 * (i - 1), y, z + ((i % 2 == 0) and 1.5 or -1.5)}
    end
    local made = S.CreateHostiles(char, pos, hp, function(list)
        Log.Info(("spawn: %d wrogow (+%d HP), walka: %s. Po walce: !at_spawn clear"):format(#list, hp, tostring(U.InCombat(char))))
    end)
    for _, g in ipairs(made) do spawned[#spawned + 1] = g end
    if #made == 0 then return Log.Error("spawn: Osi.CreateAt nie utworzyl manekina (template " .. C.TEMPLATES.DUMMY .. ")") end
end)

return S
