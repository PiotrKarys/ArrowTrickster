-- !at_clog on|off|status: dziennik walki do konsoli i AT_ScriptLog.txt (linie "clog ..."). Tylko obserwacja: nic nie zmienia w grze.
-- Cel: agent czyta z logu kazde zdarzenie walki bez screenow dziennika gry.
-- Loguje (gdy wlaczony):
--   CAST   UsingSpell / CastedSpell druzyny (spell, Tricki postaci AT w chwili zdarzenia), cel z UsingSpellOnTarget
--   HIT    AttackedBy: cel, kwota, typ, atakujacy (Osiris; NIE lapie obrazen ze statusow, stara klasa decyzje_i_zmiany 1577)
--   HP     zmiana HP / temp HP sledzonych postaci (probkowanie co SAMPLE_MS; lapie tez DoT ze statusow i leczenie)
--   TRICK  zmiana AT_Tricks postaci AT (probkowanie)
--   ST+/ST- StatusApplied / StatusRemoved, gdy cel albo zrodlo jest sledzone, albo status ma prefiks AT_
--   KILL, TURN, COMBAT start/koniec, wejscie/wyjscie z walki
-- Sledzone: druzyna + kazdy, kto byl celem, atakujacym albo dostal status od druzyny (od wlaczenia).
-- Zdarzenia (Core/Events.lua): UsingSpell, CastedSpell, UsingSpellOnTarget, AttackedBy, StatusApplied, StatusRemoved,
--   KilledBy, TurnStarted, CombatStarted, CombatEnded, EnteredCombat, LeftCombat.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")

local SAMPLE_MS = 300
local PARTY_REFRESH_MS = 3000
local MAX_TRACKED = 60

local CL = {on = false, loop = 0, tracked = {}, nTracked = 0, hp = {}, tricks = {}, party = {}, partyAt = -1e9, names = {}, count = 0, last = {}}

local function now() return Ext.Utils.MonotonicTime() end

-- Nazwa czytelna: nazwa wyswietlana (VERIFY: Osi.GetDisplayName -> uchwyt, Osi.ResolveTranslatedString -> tekst),
-- inaczej czesc nazwy przed uuid ("S_FOR_Courier_bf84..." -> "S_FOR_Courier"), na koncu 4 znaki uuid (rozroznia klony).
function CL.Name(guid)
    if guid == nil or guid == "" then return "-" end
    local g = U.Guid(guid)
    if CL.names[g] then return CL.names[g] end
    local name
    local ok, h = U.Osi("GetDisplayName", guid)
    if ok and h and h ~= "" then
        local ok2, s = U.Osi("ResolveTranslatedString", h)
        if ok2 and s and s ~= "" then name = s end
    end
    if name == nil then name = tostring(guid):match("^(.-)_%x%x%x%x%x%x%x%x%-") or "?" end
    name = name .. "#" .. tostring(g):sub(1, 4)
    CL.names[g] = name
    return name
end

local function isParty(guid)
    return guid ~= nil and CL.party[U.Guid(guid)] == true
end

local function refreshParty(force)
    if not force and now() - CL.partyAt < PARTY_REFRESH_MS then return end
    CL.partyAt = now()
    CL.party = {}
    for _, p in ipairs(U.PartyMembers()) do
        CL.party[U.Guid(p)] = true
        CL.Track(p)
    end
end

function CL.Track(guid)
    if guid == nil or guid == "" then return end
    local g = U.Guid(guid)
    if CL.tracked[g] then return end
    if CL.nTracked >= MAX_TRACKED then return end
    CL.tracked[g] = guid
    CL.nTracked = CL.nTracked + 1
    local hp, _, thp = U.HP(guid)
    CL.hp[g] = {hp = hp, thp = thp}
    CL.tricks[g] = U.GetResource(guid)
end

local function out(kind, fmt, ...)
    CL.count = CL.count + 1
    Log.Info(("clog %-6s " .. fmt):format(kind, ...))
end

local function tricksOf(guid)
    local a, m = U.GetResource(guid)
    if a == nil then return "" end
    return (" [Tricki %s/%s]"):format(tostring(a), tostring(m))
end

local function relevant(a, b)
    return isParty(a) or isParty(b)
end

-- ---------------------------------------------------------------- probkowanie HP i Trickow
local function sample()
    for g, guid in pairs(CL.tracked) do
        local hp, max, thp = U.HP(guid)
        local prev = CL.hp[g] or {}
        if hp ~= nil and prev.hp ~= nil and hp ~= prev.hp then
            out("HP", "%s %d -> %d (%+d) / max %s", CL.Name(guid), prev.hp, hp, hp - prev.hp, tostring(max))
        end
        if thp ~= nil and prev.thp ~= nil and thp ~= prev.thp then
            out("THP", "%s temp HP %d -> %d (%+d)", CL.Name(guid), prev.thp, thp, thp - prev.thp)
        end
        CL.hp[g] = {hp = hp, thp = thp}
        local t = U.GetResource(guid)
        local pt = CL.tricks[g]
        if t ~= nil and pt ~= nil and t ~= pt then
            out("TRICK", "%s Tricki %s -> %s (%+d)", CL.Name(guid), tostring(pt), tostring(t), t - pt)
        end
        CL.tricks[g] = t
    end
end

local function tick(loop)
    Events.Every(SAMPLE_MS, function()
        if not CL.on or loop ~= CL.loop then return false end
        refreshParty(false)
        sample()
        return true
    end)
end

-- ---------------------------------------------------------------- zdarzenia
Events.On("UsingSpell", function(caster, spell)
    if not CL.on or not isParty(caster) then return end
    CL.last[U.Guid(caster)] = tostring(spell)
    out("CAST>", "%s zaczyna %s%s", CL.Name(caster), tostring(spell), tricksOf(caster))
end)

Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if not CL.on or not relevant(caster, target) then return end
    CL.Track(caster); CL.Track(target)
    out("TARGET", "%s -> %s: %s", CL.Name(caster), CL.Name(target), tostring(spell))
end)

Events.On("CastedSpell", function(caster, spell)
    if not CL.on or not isParty(caster) then return end
    out("CAST<", "%s koniec %s%s", CL.Name(caster), tostring(spell), tricksOf(caster))
end)

-- AttackedBy (defender, attackerOwner, attacker, damageType, damageAmount, damageCause, storyActionID): Gustav Act1a_FOR_Courier.txt:54
Events.On("AttackedBy", function(defender, owner, attacker, dtype, amount, cause)
    if not CL.on then return end
    if not (relevant(defender, owner) or isParty(attacker) or CL.tracked[U.Guid(defender)]) then return end
    CL.Track(defender); CL.Track(attacker)
    local hp, max = U.HP(defender)
    local spell = CL.last[U.Guid(attacker)] or CL.last[U.Guid(owner)] or "-"
    out("HIT", "%s <- %s %s od %s (wlasciciel %s, przyczyna %s, ostatni skill %s), HP teraz %s/%s",
        CL.Name(defender), tostring(amount), tostring(dtype), CL.Name(attacker), CL.Name(owner), tostring(cause),
        spell, tostring(hp), tostring(max))
end)

local function statusEvent(sign, obj, status, causee)
    if not CL.on then return end
    status = tostring(status)
    local at = status:sub(1, 3) == "AT_"
    local tracked = CL.tracked[U.Guid(obj)] ~= nil
    if not (at or tracked or isParty(causee)) then return end
    if isParty(causee) then CL.Track(obj) end
    out(sign, "%s %s (zrodlo %s)", CL.Name(obj), status, CL.Name(causee))
end

Events.On("StatusApplied", function(obj, status, causee) statusEvent("ST+", obj, status, causee) end)
Events.On("StatusRemoved", function(obj, status, causee) statusEvent("ST-", obj, status, causee) end)

Events.On("KilledBy", function(victim, owner, attacker)
    if not CL.on then return end
    if not (CL.tracked[U.Guid(victim)] or relevant(owner, attacker)) then return end
    out("KILL", "%s zabity przez %s (wlasciciel %s)", CL.Name(victim), CL.Name(attacker), CL.Name(owner))
end)

Events.On("TurnStarted", function(char)
    if not CL.on or not CL.tracked[U.Guid(char)] then return end
    local hp, max = U.HP(char)
    out("TURN", "tura: %s (HP %s/%s)%s", CL.Name(char), tostring(hp), tostring(max), tricksOf(char))
end)

Events.On("CombatStarted", function(combat) if CL.on then out("COMBAT", "start %s", tostring(combat)) end end)
Events.On("CombatEnded", function(combat) if CL.on then out("COMBAT", "koniec %s", tostring(combat)) end end)
Events.On("EnteredCombat", function(char)
    if not CL.on then return end
    CL.Track(char)
    out("ENTER", "%s wchodzi do walki", CL.Name(char))
end)
Events.On("LeftCombat", function(char)
    if CL.on and CL.tracked[U.Guid(char)] then out("LEAVE", "%s wychodzi z walki", CL.Name(char)) end
end)

-- ---------------------------------------------------------------- komenda
Events.Command("at_clog", function(arg)
    arg = arg and tostring(arg):lower() or "status"
    if arg == "on" then
        if CL.on then return Log.Info("clog: juz wlaczony") end
        CL.on, CL.loop, CL.count = true, CL.loop + 1, 0
        CL.tracked, CL.nTracked, CL.hp, CL.tricks, CL.last = {}, 0, {}, {}, {}
        refreshParty(true)
        tick(CL.loop)
        Log.Info(("clog: WLACZONY (sledzonych %d; linie 'clog' w AT_ScriptLog.txt)"):format(CL.nTracked))
    elseif arg == "off" then
        CL.on = false
        Log.Info(("clog: WYLACZONY, zdarzen %d"):format(CL.count))
        Log.Flush()
    else
        Log.Info(("clog: %s, zdarzen %d, sledzonych %d"):format(CL.on and "wlaczony" or "wylaczony", CL.count, CL.nTracked))
    end
end)

return CL
