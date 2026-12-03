-- OWNS: Teleporting
-- Strzal teleportujacy (poz. 3, v4). Dane (Spell_Teleportation.txt, AT_Teleporting): akcja + 1 Trick, raz na walke, celowanie 9 m,
-- przeniesienie maks. 6 m; sojusznik bez rzutu (leczenie 1k4 + Cha, podnosi powalonego), wrog: rzut na Charyzme + 1k4.
-- Tu dwie rzeczy, ktorych dane nie umieja:
--   (1) "jako 1. skill w turze wrog rzuca z utrudnieniem": znacznik AT_FIRST_SKILL na strzelcu od poczatku jego tury w walce do
--       pierwszego skilla (CastedSpell skilla z grupa Showmana: licznik tury SkillDone; neutralne Krok w mroku / Szybka reka / Uklon
--       go nie zjadaja). OriginSpellRoll czyta go w 4. argumencie SavingThrow (utrudnienie).
--   (2) udany rzut wroga = brak przeniesienia: silnik teleportuje cel zawsze (typ Teleportation), wiec OriginSpellFail naklada
--       AT_TELE_RESIST, a Lua odsyla cel na pozycje sprzed rzutu (UsingSpellOnTarget). Wzorzec teleportu z Lua: Mechanics/Vanish.lua
--       (TeleportToPosition, Gustav Act1b_CRE_Brewery.txt:199).
-- VERIFY (test w grze): UsingSpellOnTarget podaje pierwszy cel (istote); kolejnosc OriginSpellFail -> teleport (odeslanie po
--   M.BACK_MS); znacznik AT_FIRST_SKILL widoczny dla OriginSpellRoll (context.Source).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}

M.SPELL = "AT_Teleporting"
M.FIRST = "AT_FIRST_SKILL"
M.RESIST = "AT_TELE_RESIST"
M.BACK_MS = 1200          -- odeslanie po zakonczeniu teleportu silnika
M.CHECK_MS = 800          -- review S6: kontrola pozycji po cofnieciu (silnik mogl dokonczyc teleport pozniej)
M.BACK_TRIES = 2          -- ile razy najwyzej powtorzyc cofniecie
M.BACK_TOL = 1.0          -- metry
M.ORIGIN_MS = 15000       -- zapis pozycji celu wazny tyle ms

-- ---------------------------------------------------------------- czyste (testy state)
-- Czy po rzuceniu spella zdjac znacznik pierwszego skilla (cls = TurnCounter.Classify).
function M.ConsumesFirst(cls) return cls ~= nil and cls.kind == "skill" and cls.group ~= nil end

-- Czy znacznik nalezy nalozyc na poczatku tury (postac AT w walce).
function M.GrantFirst(inCombat) return inCombat == true end

-- ---------------------------------------------------------------- gra
local stats = {first = 0, consumed = 0, resisted = 0, sentBack = 0, noOrigin = 0}
local origin = {}   -- guid strzelca -> {target, x, y, z, t}
local last = nil
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function now() return Ext.Utils.MonotonicTime() end

local function drop(char, why)
    if U.HasStatus(char, M.FIRST) then
        U.Osi("RemoveStatus", char, M.FIRST)
        if why == "skill" then stats.consumed = stats.consumed + 1 end
    end
end

-- Osi.ApplyStatus(obj, status, durationSec, force, source): -1 = do zdjecia przez Lua (Mechanics/Shield.lua starej klasy).
TC.Subscribe("TurnStart", function(char)
    if not M.GrantFirst(U.InCombat(char)) then return end
    U.Osi("ApplyStatus", char, M.FIRST, -1.0, 1, char)
    stats.first = stats.first + 1
end)
TC.Subscribe("SkillDone", function(char, spell)
    if M.ConsumesFirst(TC.Classify(spell)) then drop(char, "skill") end
end)
TC.Subscribe("TurnEnd", function(char) drop(char, "koniec tury") end)
Events.On("LeftCombat", function(char) if TC.IsAT(char) then drop(char, "koniec walki") end end)

-- UsingSpellOnTarget (caster, target, spell, ...): Gustav Act1_DEN_HarpyMeal.txt:555. Pozycja celu przed teleportem.
Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if tostring(spell) ~= M.SPELL or not TC.IsAT(caster) then return end
    local x, y, z = U.Position(target)
    origin[U.Guid(caster)] = {target = U.Guid(target), x = x, y = y, z = z, t = now()}
end)

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357. obj = wrog, ktory zdal rzut; causee = strzelec.
Events.On("StatusApplied", function(obj, status, causee)
    if tostring(status) ~= M.RESIST or causee == nil or not TC.IsAT(causee) then return end
    stats.resisted = stats.resisted + 1
    local g = U.Guid(causee)
    local o = origin[g]
    if o == nil or o.x == nil or o.target ~= U.Guid(obj) or now() - o.t > M.ORIGIN_MS then
        stats.noOrigin = stats.noOrigin + 1
        return Log.Warn("teleporting: udany rzut wroga bez zapisanej pozycji - cel zostaje przeniesiony", tostring(U.Guid(obj)))
    end
    origin[g] = nil
    local tries = 0
    local back
    local function check()
        local x, y, z = U.Position(obj)
        if x == nil then return end
        local d = math.sqrt((x - o.x) ^ 2 + (y - o.y) ^ 2 + (z - o.z) ^ 2)
        if d <= M.BACK_TOL or tries >= M.BACK_TRIES then
            if d > M.BACK_TOL then Log.Warn("teleporting: cel nadal poza miejscem po", tries, "probach, odleglosc", d) end
            return
        end
        stats.corrections = (stats.corrections or 0) + 1
        Log.Info("teleporting: korekta cofniecia, odleglosc", d)
        back()
    end
    back = function()
        tries = tries + 1
        U.Osi("TeleportToPosition", obj, o.x, o.y, o.z, "", 0, 0, 0, 0, 1)
        if tries == 1 then
            stats.sentBack = stats.sentBack + 1
            last = {target = o.target, x = o.x, y = o.y, z = o.z}
            Log.Info("teleporting: wrog zdal rzut na Charyzme - cofniety na miejsce", o.target)
        end
        Events.After(M.CHECK_MS, check)
    end
    if not Events.After(M.BACK_MS, back) then back() end
end)

Events.Command("at_tele", function()
    local h = U.Host()
    Log.Info("teleporting: pierwszy skill", h and U.HasStatus(h, M.FIRST), "liczniki", M.Stats(), "ostatnio", last or "brak")
end)

return M
