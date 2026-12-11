-- OWNS: AimedKillReset
-- Gwozdz programu (AT_Aimed, rangi AT_Aimed_II/_III; lista KILL_RESET z rejestru): Cooldown OncePerTurn zostaje w danych, a zabojstwo
-- Gwozdziem zdejmuje cooldown, wiec mozna go uzyc ponownie w tej turze (decyzja autora 2026-12-10; bez limitu zabojstw w turze).
-- Dane (tools/stats_src/Passive.txt): ukryta pasywka AT_Aimed_Kill (poz. 5, OnDamage: IsKillingBlow() + SpellId z listy KILL_RESET)
--   naklada AT_AIMED_KILL_EV na strzelcu (czas 0). Wzorce: GustavDev Passive.txt:1874-1880 (OnDamage + IsKillingBlow + ApplyStatus(SELF)),
--   GustavDev Passive.txt:3548-3550 (OnDamage + SpellId).
-- Tu: zdjecie wpisu cooldownu Gwozdzia w komponencie SpellBookCooldowns i status AT_AIMED_RESET (wpis w dzienniku walki).
--   Vanilla nie ma funktora resetu jednego spella: ResetCooldowns(<typ>) zeruje caly typ (SharedDev Spell_Shout.txt:615), a OncePerTurn
--   ma tez Prestiz. Odczyt pola potwierdzony w starej klasie ("OncePerTurn 6.0", ArrowTrickster_old decyzje_i_zmiany.md:1200).
--   Tryb domyslny "remove" (test w grze 2026-12-11: zadzialal): zapis tablicy bez wpisu Gwozdzia (Ext.Types.Serialize) + Replicate.
--   Tryb "zero" (!at_aimed zero) zeruje tylko pole Cooldown wpisu - w grze NIE odblokowal skilla (OncePerTurn nadal blokowal), zostaje do porownan.
-- Kolejnosc: AT_AIMED_KILL_EV (OnDamage) moze przyjsc przed zapisem cooldownu, wiec drugi reset po CastedSpell Gwozdzia (TC SkillDone).
-- Szybkie sztuczki: drugi Gwozdz w turze to zwykle uzycie z listy QUICK (przy zuzytej akcji: doplata i licznik +1, QuickTricks.lua).
-- Showman: drugi Gwozdz w tej samej turze liczy sie jak powtorka skilla (bez wyjatku).
-- Moc: zabojstwo samymi obrazeniami Mocy (status AT_MOC_DMG z Lua) nie ma SpellId Gwozdzia, wiec nie zdejmuje cooldownu (do decyzji).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}

M.PASSIVE = "AT_Aimed_Kill"
M.EV = "AT_AIMED_KILL_EV"
M.STATUS = "AT_AIMED_RESET"
M.STATUS_SEC = 6.0   -- widoczny wpis: czas 0 znika od razu (pulapka statusow-napisow, jak Ladder.STATUS_SEC)
M.SPELLS = U.SetOf((R.lists or {}).KILL_RESET or {})
M.MODES = {zero = true, remove = true}
M.MODE = "remove"   -- decyzja autora 2026-12-11: w grze dziala remove, zero nie
M.PENDING_MS = 6000   -- po AT_AIMED_KILL_EV: czekanie na CastedSpell Gwozdzia (drugi reset), potem ostrzezenie

local function now()
    local ok, t = pcall(Ext.Utils.MonotonicTime)
    return ok and t or 0
end

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- Nazwy spella z wpisu cooldownu: c.SpellId.Prototype i c.SpellId.OriginatorPrototype (pola jak U.SpellCooldown, Core/Util.lua).
local function idsOf(c)
    local ok, p, o = pcall(function() return c.SpellId.Prototype, c.SpellId.OriginatorPrototype end)
    if not ok then return nil, nil end
    return p ~= nil and tostring(p) or nil, o ~= nil and tostring(o) or nil
end

-- Czy wpis cooldownu dotyczy Gwozdzia (dowolna ranga).
function M.Matches(c)
    local p, o = idsOf(c)
    return (p ~= nil and M.SPELLS[p] == true) or (o ~= nil and M.SPELLS[o] == true)
end

-- Lista wpisow (tablica albo tablica SE) -> indeksy wpisow Gwozdzia: wszystkich (tryb remove, domyslny) albo tylko z cooldownem > 0 (tryb zero).
function M.Pick(list, mode)
    local out = {}
    for i, c in pairs(list or {}) do
        if M.Matches(c) then
            local okc, cd = pcall(function() return c.Cooldown end)
            if mode == "remove" or (okc and (tonumber(cd) or 0) > 0) then out[#out + 1] = i end
        end
    end
    table.sort(out)
    return out
end

-- ---------------------------------------------------------------- stan sesji
local pending = {}   -- g -> {t, shown} po AT_AIMED_KILL_EV (do CastedSpell Gwozdzia)
local stats = {kills = 0, resets = 0, empty = 0, errors = 0}
local last = nil

function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end
function M.Last() return last end

-- Zdjecie cooldownu Gwozdzia na postaci. Wynik: liczba zdjetych wpisow (0 = nic do zdjecia) albo nil, powod.
-- VERIFY: e.SpellBookCooldowns.Cooldowns (zapis pola Cooldown / przypisanie tablicy) i EntityHandle:Replicate (Mechanics/Shield.lua:157).
function M.Reset(char)
    local e = U.Entity(char)
    if e == nil then return nil, "brak encji" end
    local n = 0
    local ok, err = pcall(function()
        local comp = e.SpellBookCooldowns
        if comp == nil then error("brak komponentu SpellBookCooldowns") end
        local list = comp.Cooldowns
        local idx = M.Pick(list, M.MODE)
        n = #idx
        if n == 0 then return end
        if M.MODE == "remove" then
            local drop = U.SetOf(idx)
            local keep = {}
            for i, c in pairs(list) do
                if not drop[i] then keep[#keep + 1] = Ext.Types.Serialize(c) end
            end
            comp.Cooldowns = keep
        else
            for _, i in ipairs(idx) do list[i].Cooldown = 0.0 end
        end
        e:Replicate("SpellBookCooldowns")
    end)
    if not ok then return nil, tostring(err) end
    return n, "ok"
end

local function tryReset(char, g, why)
    local n, err = M.Reset(char)
    local p = pending[g]
    last = {g = g, why = why, n = n, err = n == nil and err or nil, mode = M.MODE, t = now()}
    if n == nil then
        stats.errors = stats.errors + 1
        Log.Warn("aimed: zdjecie cooldownu nieudane (" .. tostring(why) .. "): " .. tostring(err))
        return nil
    end
    if n > 0 then
        stats.resets = stats.resets + 1
        if p and not p.shown then
            p.shown = true
            U.Osi("ApplyStatus", char, M.STATUS, M.STATUS_SEC, 1, char)
        end
        TC.Journal("aimed_reset", g, {why = why, n = n, mode = M.MODE})
        Log.Info(("aimed: zabojstwo Gwozdziem - cooldown zdjety (%s, wpisow %d, tryb %s)"):format(tostring(why), n, M.MODE))
    end
    return n
end

local function settle(char, g, why)
    local p = pending[g]
    if p == nil then return end
    pending[g] = nil
    if not p.shown then
        stats.empty = stats.empty + 1
        Log.Warn("aimed: zabojstwo Gwozdziem, ale brak cooldownu do zdjecia (" .. tostring(why) .. ", tryb " .. M.MODE .. ")")
    end
end

-- ---------------------------------------------------------------- zdarzenia
-- StatusApplied (object, status, causee, storyActionID): Gustav Act1_CHA_Chapel.txt:2357 (Core/Events.lua). obj = strzelec (SELF).
Events.OnStatus("StatusApplied", M.EV, function(obj, status)
    if tostring(status) ~= M.EV then return end
    local ok, g = TC.IsAT(obj)
    if not ok then return end
    stats.kills = stats.kills + 1
    local t = now()
    pending[g] = {t = t, shown = false}
    TC.Journal("aimed_kill", g, {})
    tryReset(obj, g, "zabojstwo")
    Events.After(M.PENDING_MS, function()
        local p = pending[g]
        if p and p.t == t then settle(obj, g, "bez CastedSpell") end
    end)
end)

-- CastedSpell Gwozdzia (licznik: SkillDone): drugi reset, gdy cooldown zapisuje sie dopiero na koncu rzutu.
TC.Subscribe("SkillDone", function(char, spell)
    if not M.SPELLS[tostring(spell)] then return end
    local g = U.Guid(char)
    if g == nil or pending[g] == nil then return end
    tryReset(char, g, "po rzucie")
    settle(char, g, "po rzucie")
end)

-- Zgodnosc ze starymi save'ami (decyzja autora 2026-12-11: Gwozdz kosztuje tylko 3 m biezacego ruchu, bez unieruchomienia i spowolnienia).
-- AT_AIMED_ROOTED / AT_AIMED_SLOWED zostaly w statach jako puste wpisy (tools/stats_src/Status_BOOST.txt), bo save z nimi na postaci
-- wysypywal gre przy wczytaniu; tu je zdejmujemy (wzor: QuickTricks.LEGACY_STATUS).
M.LEGACY_STATUSES = {"AT_AIMED_ROOTED", "AT_AIMED_SLOWED"}
Events.On("LevelGameplayStarted", function()
    pending = {}
    for _, p in ipairs(U.PartyMembers()) do
        if TC.IsAT(p) then
            for _, st in ipairs(M.LEGACY_STATUSES) do
                if U.HasStatus(U.Guid(p), st) then
                    U.Osi("RemoveStatus", p, st)
                    Log.Info("aimed: zdjety stary status", st, "(save sprzed 2026-12-11)")
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------- konsola: !at_aimed [remove|zero] (domyslnie remove)
Events.Command("at_aimed", function(arg)
    arg = arg and tostring(arg):lower() or ""
    if M.MODES[arg] then
        M.MODE = arg
        Log.Info("aimed: tryb zdjecia cooldownu =", arg, "(do konca sesji Lua)")
    elseif arg ~= "" then
        return Log.Warn("aimed: !at_aimed [remove|zero] (domyslnie remove)")
    end
    for _, p in ipairs(U.PartyMembers()) do
        if TC.IsAT(p) then
            local cds = {}
            for sp in pairs(M.SPELLS) do
                local ty, val = U.SpellCooldown(p, sp)
                if ty ~= nil then cds[#cds + 1] = ("%s %s %s"):format(sp, ty, tostring(val)) end
            end
            table.sort(cds)
            Log.Info(("aimed: %s hak %s, cooldown Gwozdzia [%s], tryb %s"):format(tostring(U.Guid(p)),
                tostring(U.HasPassive(p, M.PASSIVE)), #cds > 0 and table.concat(cds, "; ") or "brak", M.MODE))
        end
    end
    Log.Info("aimed: liczniki", M.Stats(), "ostatnio", last or "brak")
end)

return M
