-- OWNS: ShockDisarm
-- Porazenie: rzut obronny celu na upuszczenie broni (pakiet 2, decyzje autora 6 i 8A, 2026-12-11).
-- Dane (tools/stats_src/Status_BOOST.txt): AT_SHOCK_SAVE ma w OnApplyFunctors rzut na Kondycje (ST = SHOCK_SAVE_DC_BASE + bieglosc
-- + mod. Charyzmy strzelca); porazka -> AT_SHOCK_FAILED: z bronia w glownej rece DISARM, bez broni AT_SHOCK_DISADV (utrudnienie w testach
-- ataku na SHOCK_DISADV_TURNS tur). Zdany rzut = brak efektu (decyzja autora 2026-12-11 (D2)).
-- Tu: jeden rzut na CEL przy JEDNYM uzyciu skilla (8A): znacznik (klucz uzycia + cel); klucz da wolajacy (Salwa: numer planu celu,
-- kilka strzal Porazenia w ten sam cel = jeden rzut), a bez klucza powstaje nowy (Rozdanie, Przebicie, Seria: jedno nalozenie = jedno uzycie na celu).
-- Wyzwalacz: DebuffRoll.OnApplied (hak po udanym nalozeniu rodziny SHOCK; wszystkie skille ida przez DebuffRoll.RollAndApply:
-- Rozdanie, Salwa, Przebicie, Seria, D7). Naklada AT_SHOCK_SAVE z zrodlem = strzelec (VERIFY G2: context.Source w OnApplyFunctors).
-- Warstwy: czyste (Claim, NewKey) bez Ext/Osi -> testy state; wykonanie przez Core/Util.lua. Zero Osi.* przy ladowaniu pliku.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local FB = Ext.Require("Mechanics/ShockFallback.lua")   -- wersja zapasowa rzutu w Lua (domyslnie wylaczona)

local M = {}
M.FAMILY = "SHOCK"            -- id rodziny (rejestr rodziny_debuffow)
M.SAVE = "AT_SHOCK_SAVE"      -- status pomocniczy z rzutem obronnym (dane)
M.KEEP_MS = 30000             -- wpisy "juz rzucono" starsze niz to sa usuwane (pamiec krotkoterminowa; klucze i tak sa unikalne)

-- ------------------------------------------------------------------ czyste
-- Czy rzucac dla pary (klucz uzycia, cel): true tylko za pierwszym razem. set = tabela {"klucz:cel" = t}.
function M.Claim(set, key, target, now)
    local k = tostring(key) .. ":" .. tostring(target)
    if set[k] ~= nil then return false end
    set[k] = now or 0
    return true
end

-- Usuwa wpisy starsze niz maxMs (czyste). Zwraca liczbe usunietych.
function M.Prune(set, now, maxMs)
    local n = 0
    for k, t in pairs(set) do
        if now - t > maxMs then set[k] = nil; n = n + 1 end
    end
    return n
end

-- ------------------------------------------------------------------ gra
local done = {}      -- "klucz:cel" -> czas (ms)
local seq = 0
local stats = {tries = 0, rolled = 0, dup = 0}
function M.Stats() return {tries = stats.tries, rolled = stats.rolled, dup = stats.dup} end

local function nowMs()
    local ok, t = pcall(function() return Ext.Utils.MonotonicTime() end)
    return ok and tonumber(t) or 0
end

-- Nowy unikalny klucz uzycia (gdy wolajacy nie podal wlasnego).
function M.NewKey(tag)
    seq = seq + 1
    return ("%s#%d"):format(tostring(tag or "shock"), seq)
end

-- PUBLICZNE: rzut obronny Porazenia dla pary strzelec -> cel. key = klucz uzycia skilla (8A). Zwraca true, gdy nalozono AT_SHOCK_SAVE.
function M.Try(src, target, key)
    stats.tries = stats.tries + 1
    local now = nowMs()
    M.Prune(done, now, M.KEEP_MS)
    local g = U.Guid(target)
    if not M.Claim(done, key or M.NewKey("try"), g, now) then
        stats.dup = stats.dup + 1
        return false
    end
    if FB.Enabled() then
        -- WERSJA ZAPASOWA (Mechanics/ShockFallback.lua, !at_shock fallback on): rzut liczy Lua zamiast statusu AT_SHOCK_SAVE.
        FB.Roll(src, target)
    else
        -- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172. Czas 0 = same OnApplyFunctors.
        U.Osi("ApplyStatus", target, M.SAVE, 0, 1, src)
    end
    stats.rolled = stats.rolled + 1
    Log.Info("shock: rzut obronny na Kondycje (rzut w danych) ->", tostring(g), "klucz", tostring(key))
    return true
end

-- Hak DebuffRoll: po udanym nalozeniu rodziny SHOCK (item.id) przez dowolny skill.
DR.OnApplied(function(caster, target, item, opts)
    if item == nil or item.id ~= M.FAMILY then return end
    M.Try(caster, target, (opts and opts.key) or M.NewKey(opts and opts.why))
end)

function M.Clear() done = {} end
Events.On("CombatEnded", function() M.Clear() end)
Events.On("LevelGameplayStarted", function() M.Clear() end)

-- !at_shock  liczniki (diagnostyka; biala lista mostu)
-- !at_shock fallback on|off|status  przelacznik wersji zapasowej (Mechanics/ShockFallback.lua)
Events.Command("at_shock", function(a, b)
    if a == "fallback" then FB.Command(b) return end
    Log.Info("shock: liczniki", M.Stats(), "zapas Lua", FB.Enabled() and "wlaczony" or "wylaczony")
end)

return M
