-- !at_force miss on|off|once|status | !at_force oa [dystans] | !at_force off
-- Narzedzia testowe autora (2026-12-11), nie zmieniaja rozgrywki; dzialaja tylko na komende (build wydaniowy ich nie laduje).
-- miss: status AT_TEST_MISS (Boosts RollBonus(Attack,-100);Disadvantage(AttackRoll), tools/stats_src/Status_BOOST.txt) na postaci AT:
--   jej ataki chybiaja (test Asa w rekawie: pudlo skillem -> AT_ACE_MARK na celu). on = do "off", once = zdejmij po nastepnym ataku
--   (skill z listy ACE_ALL albo zwykly atak; zdjecie 500 ms po CastedSpell), off = zdejmij. Reszta (pelny rzut, 0,25% trafienia przy 2 x k20 = 20).
--   Po wczytaniu save'a status jest zdejmowany (LevelGameplayStarted), zeby nie zostal na stale.
-- oa: atak okazyjny postaci AT. Najblizszy manekin z ostatniego !at_spawn (tylko one) jest przenoszony 1,2 m od postaci,
--   po 1 s wysylany ruchem (nie teleportem) 9 m dalej; ruch z zasiegu = przerwanie Interrupt_AttackOfOpportunity (OnLeaveAttackRange,
--   Shared Interrupt.txt:451). Wymaga walki z manekinem (!at_spawn 1) i --safe przez most (rusza obiektami w swiecie).
-- API Osiris (BG3Reference MindWeaver story_header.div): CharacterMoveToPosition(char, x, y, z, speed, event, moveID) :128,
--   TeleportToPosition(obj, x, y, z, event, linked, followers, summons, leaveCombat, snapToGround) :595 (wzor Mechanics/Vanish.lua).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local Spawn = Ext.Require("Tests/Spawn.lua")

local F = {}

F.STATUS = "AT_TEST_MISS"
F.REMOVE_DELAY_MS = 500   -- TECH: po CastedSpell rzut juz sie rozstrzygnal; zapas na skoki
F.NEAR = 1.2              -- TECH: metry od postaci (w zasiegu wrecz)
F.FAR = 9.0               -- TECH: metry ucieczki (poza zasieg)
F.SETTLE_MS = 1000        -- TECH: czas na ustawienie manekina przed ruchem
F.WATCH_MS = 8000         -- TECH: okno logowania reakcji postaci po !at_force oa

local ATTACKS = U.SetOf(R.basicAttacks)
local ACE = U.SetOf((R.lists or {}).ACE_ALL or {})
local onceFor = {}      -- guid -> true (tryb once)
local oaUntil = nil     -- czas (Ext.Utils.MonotonicTime) do ktorego logujemy reakcje

-- Postac testowa: gospodarz, gdy jest AT; inaczej pierwszy AT z druzyny.
local function target()
    local h = U.Host()
    if h and U.IsArrowTrickster(h) then return h end
    for _, g in ipairs(U.PartyMembers()) do
        if U.IsArrowTrickster(g) then return g end
    end
    return nil
end

local function setMiss(char, on)
    if on then
        U.Osi("ApplyStatus", char, F.STATUS, -1.0, 1, char)   -- czas -1: do zdjecia (wzor Mechanics/LastTrick.lua)
    else
        U.Osi("RemoveStatus", char, F.STATUS)
        onceFor[U.Guid(char) or ""] = nil
    end
end

function F.Miss(mode)
    local char = target()
    if char == nil then return Log.Error("force: brak postaci AT w druzynie") end
    if mode == "on" or mode == "once" then
        setMiss(char, true)
        onceFor[U.Guid(char) or ""] = (mode == "once") or nil
        Log.Info(("force: pudlo %s (status %s). Zdjecie: !at_force miss off%s"):format(mode, F.STATUS,
            mode == "once" and " (samo po nastepnym ataku)" or ""))
    elseif mode == "off" then
        setMiss(char, false)
        Log.Info("force: pudlo wylaczone")
    else
        Log.Info(("force: pudlo %s, once %s (uzycie: miss on|off|once)"):format(
            U.HasStatus(char, F.STATUS) and "WLACZONE" or "wylaczone", tostring(onceFor[U.Guid(char) or ""] == true)))
    end
end

-- once: po ataku postaci AT zdejmij status (skill z ACE_ALL albo zwykly atak).
local function onCast(caster, spell)
    if caster == nil then return end
    local g = U.Guid(caster)
    if g == nil then return end
    if oaUntil and Ext.Utils.MonotonicTime() < oaUntil and U.IsArrowTrickster(caster) then
        Log.Info(("force oa: postac %s uzyla %s"):format(tostring(g), tostring(spell)))
    end
    if not onceFor[g] then return end
    local name = tostring(spell)
    if not (ACE[name] or ATTACKS[name]) then return end
    Events.After(F.REMOVE_DELAY_MS, function()
        setMiss(caster, false)
        Log.Info(("force: pudlo once zdjete po ataku %s"):format(name))
    end)
end
Events.On("CastedSpell", onCast)

-- Po wczytaniu save'a: zdejmij status (stan once jest w pamieci, wiec zostalby na stale).
Events.On("LevelGameplayStarted", function()
    onceFor = {}
    for _, g in ipairs(U.PartyMembers()) do
        if U.HasStatus(g, F.STATUS) then
            U.Osi("RemoveStatus", g, F.STATUS)
            Log.Info("force: zdjeto AT_TEST_MISS po wczytaniu")
        end
    end
end)

local function nearestDummy(char)
    local best, bd
    for _, d in ipairs(Spawn.Spawned()) do
        local okD, dead = U.Osi("IsDead", d)   -- VERIFY: Osi.IsDead 1/0 (jak Mechanics/Ace.lua)
        local dist = U.Distance(char, d)
        if dist and not (okD and U.Truthy(dead)) and (bd == nil or dist < bd) then best, bd = d, dist end
    end
    return best, bd
end

function F.OA(dist)
    local char = target()
    if char == nil then return Log.Error("force oa: brak postaci AT w druzynie") end
    if not U.InCombat(char) then return Log.Warn("force oa: postac nie jest w walce (najpierw !at_spawn 1)") end
    if U.InDialog(char) then return Log.Warn("force oa: postac jest w dialogu") end
    local d = nearestDummy(char)
    if d == nil then return Log.Warn("force oa: brak manekina z !at_spawn (ruszam tylko nimi), uzyj !at_spawn 1") end
    local x, y, z = U.Position(char)
    if x == nil then return Log.Error("force oa: Osi.GetPosition nieudane") end
    local far = math.max(F.NEAR + 2.0, math.min(20.0, tonumber(dist) or F.FAR))
    Log.Info(("force oa: manekin %s -> %.1f m od postaci, potem ruch na %.1f m (VERIFY: czy ruch skryptowy wyzwala AoO)"):format(
        tostring(U.Guid(d)), F.NEAR, far))
    U.Osi("TeleportToPosition", d, x + F.NEAR, y, z, "", 0, 0, 0, 0, 1)
    oaUntil = Ext.Utils.MonotonicTime() + F.SETTLE_MS + F.WATCH_MS
    Events.After(F.SETTLE_MS, function()
        local dist0 = U.Distance(char, d)
        local ok, err = U.Osi("CharacterMoveToPosition", d, x + far, y, z, "Run", "force_oa_move", 0)
        if not ok then   -- zapas: PROC z goali Gustav (Act1_CHA_Chapel.txt:1426), bez moveID
            ok, err = U.Osi("PROC_CharacterMoveToPosition", d, x + far, y, z, "Run", "force_oa_move")
        end
        Log.Info(("force oa: start ruchu (odleglosc przed %s) %s"):format(tostring(dist0), ok and "ok" or ("BLAD: " .. tostring(err))))
        Events.After(F.WATCH_MS - 2000, function()
            local p = U.Distance(char, d)
            Log.Info(("force oa: po ruchu odleglosc %s. Reakcje postaci: linie 'force oa: postac ... uzyla' / dziennik walki (!at_clog)"):format(tostring(p)))
        end)
    end)
end

Events.Command("at_force", function(what, arg)
    if what == "miss" then return F.Miss(arg)
    elseif what == "oa" then return F.OA(arg)
    elseif what == "off" then return F.Miss("off")
    end
    Log.Info("force: !at_force miss on|off|once|status | !at_force oa [dystans] | !at_force off")
end)

return F
