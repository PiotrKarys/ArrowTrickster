-- OWNS: Vanish
-- Znikajacy lucznik (poz. 14 wg v4): teleport 3 m od atakujacego (stara klasa: pakiet 3, build 8; koncept v6 pkt 6, D5; docs/projekt_pakiet3.md pkt 6).
-- Dane: przerwanie AT_Interrupt_Vanish (reakcja + 1 Trick przy trafieniu) naklada znacznik AT_VANISH_FROM na atakujacym
-- (zrodlo = obronca) i rzuca AT_Vanish_Step (ruch Misty Step), ktory naklada niewidzialnosc AT_VANISHED.
-- Tu: po nalozeniu AT_VANISHED (czyli PO niewidzialnosci, D5) teleport na linii atakujacy -> postac, 3 m dalej od atakujacego.
-- API (wzorce vanilla Osiris): FindValidPosition(x, y, z, promien, obiekt, 0) -> x, y, z (Gustav Act1b_CRE_Brewery.txt:197),
-- TeleportToPosition(obj, x, y, z, "", 0, 0, 0, 0, 1) (Act1b_CRE_Brewery.txt:199), GetPosition (Core/Util.lua U.Position).
-- VERIFY (S6): czy SE zwraca parametry wyjsciowe FindValidPosition jako wyniki; zachowanie na krawedziach, scianach, wysokosciach.
-- Wyparowanie W2 (decyzja autora 2026-12-11): niewidzialnosc "twarda" w danych (Status_INVISIBLE.txt: w SG_Invisible (decyzja autora: zwykla niewidzialnosc, wykrycie tylko nat. 20), zdejmuje ja atak
-- lub szkodliwy czar, maks. VANISH_TURNS tur z AT_Vanish_Step). Tu NIE MA ponownego nakladania AT_VANISHED (dawny mechanizm G9 usuniety).
-- Zdejmowanie (poprawka po tescie w grze 2026-12-11): w danych tylko OnCombatEnded; zdarzenia OnAttack/OnSpellCast w danych
-- zdejmowaly status od razu (rzut samej reakcji, nieszkodliwe Przetasowanie). Atak lub szkodliwy czar postaci zdejmuje go tu,
-- przy CastedSpell (po rzucie, wiec ulatwienie z niewidzialnosci dziala jeszcze na ten atak).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local R = Ext.Require("Core/Registry.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}
M.FROM = "AT_VANISH_FROM"
M.VANISHED = "AT_VANISHED"
M.DIST = R.balance.VANISH_TELEPORT_DIST + 0.0   -- balans.json (metry); +0.0 = zmiennoprzecinkowe jak dawne 3.0
M.SEARCH = 1.5   -- TECH: promien FindValidPosition wokol punktu docelowego
M.PENDING_MS = 10000    -- znacznik atakujacego wazny tyle ms (reakcja -> spell -> status trwa ulamek sekundy)

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- Punkt dist od atakujacego dalej w poziomie (os Y = gora w BG3). angle (radiany) = obrot kierunku w poziomie (zapas: bok).
-- Atakujacy w tym samym miejscu (dlugosc ~0) -> kierunek +X.
function M.Dest(cx, cy, cz, ax, ay, az, dist, angle)
    local dx, dz = cx - ax, cz - az
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.01 then dx, dz, len = 1, 0, 1 end
    dx, dz = dx / len, dz / len
    if angle and angle ~= 0 then
        local c, s = math.cos(angle), math.sin(angle)
        dx, dz = dx * c - dz * s, dx * s + dz * c
    end
    return cx + dx * dist, cy, cz + dz * dist
end

-- Czy rzucony spell zdejmuje Wyparowanie: atak albo czar szkodliwy (flagi IsAttack / IsHarmful), poza samym AT_Vanish_Step.
M.STEP = "AT_Vanish_Step"
M.BREAK_FLAGS = {IsAttack = true, IsHarmful = true}
function M.Breaks(spell, flags)
    if spell == nil or tostring(spell) == M.STEP then return false end
    for _, f in ipairs(flags or {}) do if M.BREAK_FLAGS[tostring(f)] then return true end end
    return false
end

local function flagList(v)
    local out = {}
    if type(v) == "string" then
        for f in v:gmatch("[^;]+") do out[#out + 1] = f end
    elseif type(v) == "table" or type(v) == "userdata" then
        pcall(function() for _, f in ipairs(v) do out[#out + 1] = tostring(f) end end)
    end
    return out
end

function M.SpellFlags(spell)
    local ok, st = pcall(Ext.Stats.Get, tostring(spell))
    if not ok or st == nil then return {} end
    local okF, v = pcall(function() return st.SpellFlags end)
    return okF and flagList(v) or {}
end

-- Kolejnosc prob: wprost od atakujacego, potem w bok (+-90 st.), potem skos (+-45 st.).
M.ANGLES = {0, math.pi / 2, -math.pi / 2, math.pi / 4, -math.pi / 4}

-- ---------------------------------------------------------------- gra
local stats = {marks = 0, teleports = 0, noAttacker = 0, noSpot = 0, broken = 0}
local pending = {}
local last = {}

function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function now() return Ext.Utils.MonotonicTime() end

-- Teleport postaci char 3 m od pozycji atakujacego (ax, ay, az). Zwraca true/false, powod.
function M.TeleportAway(char, ax, ay, az, why)
    local g = U.Guid(char)
    local cx, cy, cz = U.Position(char)
    if cx == nil then return false, "brak pozycji postaci" end
    for i, ang in ipairs(M.ANGLES) do
        local x, y, z = M.Dest(cx, cy, cz, ax, ay, az, M.DIST, ang)
        local ok, vx, vy, vz = U.Osi("FindValidPosition", x, y, z, M.SEARCH, char, 0)
        if ok and type(vx) == "number" then
            U.Osi("TeleportToPosition", char, vx, vy, vz, "", 0, 0, 0, 0, 1)
            stats.teleports = stats.teleports + 1
            last[g] = {why = why, try = i, from = {cx, cy, cz}, to = {vx, vy, vz}, attacker = {ax, ay, az}}
            TC.Journal("vanish_teleport", g, {why = why, try = i, x = vx, y = vy, z = vz})
            Log.Info(("vanish[%s]: teleport %.1f m (proba %d) -> %.2f %.2f %.2f"):format(tostring(why), M.DIST, i, vx, vy, vz))
            return true, "ok"
        end
    end
    stats.noSpot = stats.noSpot + 1
    last[g] = {why = why, fail = "brak miejsca"}
    Log.Warn("vanish: brak miejsca do teleportu w 3 m (zostaje niewidzialnosc bez teleportu)", g)
    return false, "brak miejsca"
end

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357.
Events.OnStatus("StatusApplied", {M.FROM, M.VANISHED}, function(obj, status, causee)
    status = tostring(status)
    if status == M.FROM then
        if causee == nil or not TC.IsAT(causee) then return end
        local x, y, z = U.Position(obj)
        pending[U.Guid(causee)] = {attacker = U.Guid(obj), x = x, y = y, z = z, t = now()}
        stats.marks = stats.marks + 1
    elseif status == M.VANISHED then
        if not TC.IsAT(obj) then return end
        local g = U.Guid(obj)
        local p = pending[g]
        pending[g] = nil
        if p == nil or p.x == nil or now() - p.t > M.PENDING_MS then
            stats.noAttacker = stats.noAttacker + 1
            return Log.Warn("vanish: niewidzialnosc bez znanego atakujacego - bez teleportu", g)
        end
        M.TeleportAway(obj, p.x, p.y, p.z, "reakcja")
    end
end)

-- CastedSpell (caster, spell, spellType, spellElement, storyActionID): atak / szkodliwy czar zdejmuje Wyparowanie.
Events.On("CastedSpell", function(caster, spell)
    if not U.HasStatus(caster, M.VANISHED) then return end
    if not M.Breaks(spell, M.SpellFlags(spell)) then return end
    U.Osi("RemoveStatus", caster, M.VANISHED, "")
    stats.broken = stats.broken + 1
    Log.Info("vanish: niewidzialnosc zdjeta po", tostring(spell))
end)

-- Teleportujacy strzal na wroga (decyzja autora 2026-12-11, 1A): spell bez flag IsAttack/IsHarmful (dziala tez na sojusznikow),
-- wiec CastedSpell go nie liczy; znacznik zywego celu AT_TELE_LIVE (zrodlo = strzelec) na wrogu zdejmuje Wyparowanie.
M.TELE_LIVE = "AT_TELE_LIVE"
Events.OnStatus("StatusApplied", M.TELE_LIVE, function(obj, status, causee)
    if causee == nil or not U.HasStatus(causee, M.VANISHED) then return end
    if U.IsEnemy(causee, obj) ~= true then return end
    U.Osi("RemoveStatus", causee, M.VANISHED, "")
    stats.broken = stats.broken + 1
    Log.Info("vanish: niewidzialnosc zdjeta po Teleportujacym strzale na wroga")
end)

-- ---------------------------------------------------------------- konsola: !at_vanish [sim]
-- sim = niewidzialnosc + teleport 3 m tak, jakby atakujacy stal 1 m na -X od postaci (proba bez walki).
Events.Command("at_vanish", function(arg)
    local char = U.Host()
    if char == nil then return Log.Warn("vanish: brak postaci gospodarza") end
    local g = U.Guid(char)
    if arg == "sim" then
        local x, y, z = U.Position(char)
        if x ~= nil then
            pending[g] = {attacker = "sim", x = x - 1, y = y, z = z, t = now()}
            U.Osi("ApplyStatus", char, M.VANISHED, R.balance.VANISH_TURNS * 6.0, 1, char)
        end
    end
    local amount, max = U.GetResource(char)
    Log.Info("vanish: postac", g, "pasywka", U.HasPassive(char, "AT_VanishingArcher"), "niewidzialny", U.HasStatus(char, M.VANISHED),
        "Tricki", tostring(amount) .. "/" .. tostring(max), "walka", U.InCombat(char))
    Log.Info("vanish: ostatnie", last[g] or "brak")
    Log.Info("vanish: liczniki", M.Stats())
end)

return M
