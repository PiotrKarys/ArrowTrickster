-- OWNS: Audience
-- Publicznosc (wybor B, v4): zabojstwo wroga z Twoim debuffem daje +1 Trick, raz na runde walki (DO AUDYTU: "raz na ture" z opisu
-- autora wdrozone jako raz na runde, jak zwrot za zwykly atak - obejmuje tez zabojstwa poza wlasna tura, np. tikiem Krwawej rany).
-- Wykrycie: licznik tury emituje "Kill" (KilledBy: wlasciciel albo atakujacy = postac AT). "Moj debuff" (D8, Lua): status z rejestru
--   (moj_debuff) ze zrodlem = zabojca na ofierze; zapas: debuff zdjety z ofiary w ostatnich M.GRACE_MS (smierc moze zdejmowac statusy
--   przed KilledBy - VERIFY w grze).
-- Zwrot: status AT_AUDIENCE_REFUND (RestoreResource w danych). Klucz rundy w ModVars (AT_Audience_key_<uuid>).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.PASSIVE = "AT_Audience"
M.REFUND = "AT_AUDIENCE_REFUND"
M.GRACE_MS = 2000
M.MINE = U.SetOf(R.myDebuffs or {})

-- ---------------------------------------------------------------- czyste (testy state)
-- passive, mine (ofiara miala moj debuff), enemy (nil = nieznane: przyjmij), lastKey/key = runda ostatniego zwrotu / biezaca.
function M.Decide(passive, mine, enemy, lastKey, key)
    if passive ~= true then return false, "brak pasywki" end
    if enemy == false then return false, "nie wrog" end
    if mine ~= true then return false, "ofiara bez mojego debuffa" end
    if key ~= nil and lastKey == key then return false, "juz w tej rundzie" end
    return true, "ok"
end

function M.RoundKey(st)
    if st == nil or st.combat == nil then return nil end
    return tostring(st.combat) .. "#" .. tostring(st.round or "?")
end

-- ---------------------------------------------------------------- gra
local stats = {kills = 0, refunds = 0, refused = 0, grace = 0}
local removed = {}   -- guid ofiary -> {caster guid -> czas zdjecia mojego debuffa}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function now() return Ext.Utils.MonotonicTime() end
local function pvKey(g) return "Audience_key_" .. tostring(g) end

-- StatusRemoved (object, status, causee, storyActionID): Gustav Act1a_Camp.txt:1766. Zapamietaj zdjecie mojego debuffa.
Events.On("StatusRemoved", function(obj, status, causee)
    if not M.MINE[tostring(status)] or causee == nil then return end
    local gc = U.Guid(causee)
    if gc == nil or not TC.IsAT(causee) then return end
    local go = U.Guid(obj)
    removed[go] = removed[go] or {}
    removed[go][gc] = now()
end)

TC.Subscribe("Kill", function(char, victim, st)
    stats.kills = stats.kills + 1
    local g = U.Guid(char)
    local mine = DR.HasAnyMine(victim, char)
    if not mine then
        local t = removed[victim] and removed[victim][g]
        if t and now() - t <= M.GRACE_MS then
            mine = true
            stats.grace = stats.grace + 1
        end
    end
    local enemy = U.IsEnemy(char, victim)
    local cur = TC.Get(char) or st
    local key = M.RoundKey(cur)
    local ok, why = M.Decide(U.HasPassive(char, M.PASSIVE), mine == true, enemy, U.PVGet(pvKey(g), nil), key)
    if not ok then
        stats.refused = stats.refused + 1
        if why ~= "brak pasywki" then Log.Info("publicznosc: zabojstwo bez zwrotu (" .. why .. ")") end
        return
    end
    U.PVSet(pvKey(g), key)
    U.Osi("ApplyStatus", char, M.REFUND, 0, 1, char)
    stats.refunds = stats.refunds + 1
    TC.Journal("audience_refund", g, {victim = victim, key = key})
    Log.Info("publicznosc: zabojstwo celu z moim debuffem -> +1 Trick")
end)

Events.On("LeftCombat", function(char)
    if TC.IsAT(char) then U.PVSet(pvKey(U.Guid(char)), nil) end
end)

Events.Command("at_audience", function()
    Log.Info("publicznosc: liczniki", M.Stats())
end)

return M
