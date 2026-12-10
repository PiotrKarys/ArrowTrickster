-- OWNS: TurnSummary
-- Podsumowanie tury w dzienniku walki (decyzja autora 2026-12-10, usprawnienie 1). Na koniec tury postaci AT jeden wpis:
--   Triki wydane i odzyskane w tej turze, Rytm (dlugosc ciagu na koniec tury i najdluzszy w turze), prognoza Tempa na nastepna ture.
-- Tylko build testowy (M.ENABLED = Log.Enabled(): wydanie wylacza), !at_summary on|off w trakcie gry.
-- Droga do gracza: status AT_TURN_SUMMARY (dane: Status_BOOST.txt). Tekst nazwy i opisu podmienia Lua przez
--   Ext.Loca.UpdateTranslatedString (SE v33: funkcja jest w BG3ScriptExtender.dll; VERIFY: tekst widoczny w dzienniku walki
--   i nad glowa po podmianie z serwera). Szablon jezyka gry: uchwyt M.TEMPLATE (loca EN/PL, [1]..[5]), nieprzypiety do statow,
--   wiec podmiana nazwy statusu go nie nadpisuje. Ten sam tekst idzie do logu [AT] (Log.Info).
-- Triki: subskrypcja ActionResources tylko w trakcie wlasnej tury (Events.OnComponent), spadek = wydane (Shield.DetectSpent:
--   przyciecie maksimum to nie wydatek), wzrost = odzyskane. Zwrot Tempa na poczatku tury idzie przed subskrypcja.
-- Rytm: zdarzenie Changed licznika tury (pole show). Tempo: Tempo.Gain(Triki na koniec, zwykly atak w turze, nie 1. tura).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local Shield = Ext.Require("Mechanics/Shield.lua")

local M = {}
M.STATUS = "AT_TURN_SUMMARY"
M.NAME = "hf299ad71g6679g4c8cg9887g8637aedf1bbe"       -- DisplayName statusu (podmieniany)
M.DESC = "h1b8f0bdcgd46cg43a0g8a1cg331c0a972e91"       -- Description statusu (podmieniany)
M.TEMPLATE = "h7c3daa18g3562g40c8g9acbg4063630274d6"   -- szablon z [1]..[5] (tylko odczyt)
M.FALLBACK = "Turn: Tricks spent [1], regained [2]; Rhythm [3] (best [4]); Tempo next turn +[5]"
M.SEC = 6.0                -- TECH: czas statusu (1 tura)
M.END_DELAY_MS = 200       -- TECH: po TurnEnded czekamy na doplaty z TurnEnded innych mechanik (Tempo.END_REREAD_MS = 100)
M.ENABLED = Log.Enabled()

-- ---------------------------------------------------------------- funkcje czyste (testy state bez gry)
function M.NewAcc(amount, max)
    return {spent = 0, gained = 0, show = 0, best = 0, amount = amount, max = max}
end

-- Zmiana zasobu: spadek = wydane (bez przyciecia maksimum), wzrost = odzyskane.
function M.Account(acc, amount, max)
    if acc == nil or amount == nil then return acc end
    local prev, prevMax = acc.amount, acc.max
    acc.amount, acc.max = amount, max
    if prev == nil then return acc end
    if amount < prev then
        acc.spent = acc.spent + Shield.DetectSpent(prev, prevMax, amount, max)
    elseif amount > prev then
        acc.gained = acc.gained + math.floor(amount - prev + 0.5)
    end
    return acc
end

function M.Rhythm(acc, show)
    if acc == nil then return acc end
    show = tonumber(show) or 0
    acc.show = show
    if show > acc.best then acc.best = show end
    return acc
end

-- Prognoza Tempa na nastepna ture (bez pasywki Tempa: nil).
function M.Prognosis(hasTempo, tricksAtEnd, attacked)
    if not hasTempo then return nil end
    return (Tempo.Gain(tricksAtEnd, attacked == true, false))
end

-- Szablon z [1]..[5] -> tekst. Prognoza nil = "-".
function M.Format(tpl, acc, tempo)
    local vals = {acc.spent, acc.gained, acc.show, acc.best, tempo == nil and "-" or tempo}
    return (tostring(tpl or M.FALLBACK):gsub("%[(%d)%]", function(i) return tostring(vals[tonumber(i)] or "?") end))
end

-- ---------------------------------------------------------------- stan (pamiec Lua; wczytanie save'a w turze = podsumowanie od wczytania)
local acc = {}      -- g -> akumulator biezacej tury
local stats = {turns = 0, shown = 0, locaFail = 0}
local lastText = {}
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end
function M.Last(char) return lastText[U.Guid(char)] end
function M.Acc(char) return acc[U.Guid(char)] end

local function observe(char)
    local a = acc[U.Guid(char)]
    if a == nil then return end
    local amount, max = U.GetResource(char)
    M.Account(a, amount, max)
end

-- VERIFY: Ext.Loca.GetTranslatedString(handle, fallback) / UpdateTranslatedString(handle, text) po stronie serwera (SE v33).
local function template()
    local ok, s = pcall(function() return Ext.Loca.GetTranslatedString(M.TEMPLATE, M.FALLBACK) end)
    if ok and type(s) == "string" and s ~= "" and s ~= M.TEMPLATE then return s end
    return M.FALLBACK
end

local function setText(text)
    local ok = pcall(function()
        Ext.Loca.UpdateTranslatedString(M.NAME, text)
        Ext.Loca.UpdateTranslatedString(M.DESC, text)
    end)
    if not ok then stats.locaFail = stats.locaFail + 1 end
    return ok
end

function M.Show(char, a)
    local amount = U.GetResource(char)
    local tempo = M.Prognosis(U.HasPassive(char, Tempo.PASSIVE), amount, U.HasStatus(char, Tempo.MARK))
    local text = M.Format(template(), a, tempo)
    lastText[U.Guid(char)] = text
    stats.shown = stats.shown + 1
    setText(text)
    U.Osi("ApplyStatus", char, M.STATUS, M.SEC, 1, char)
    Log.Info("podsumowanie tury: " .. text)
    return text
end

-- ---------------------------------------------------------------- zdarzenia
TC.Subscribe("TurnStart", function(char)
    if not M.ENABLED or not TC.IsAT(char) then return end
    local g = U.Guid(char)
    acc[g] = M.NewAcc(U.GetResource(char))
    Events.OnComponent("TurnSummary", "ActionResources", g, function() observe(char) end)
end)

TC.Subscribe("Changed", function(char, st)
    local a = acc[U.Guid(char)]
    if a ~= nil and st ~= nil and st.inTurn then M.Rhythm(a, st.show) end
end)

TC.Subscribe("TurnEnd", function(char)
    local g = U.Guid(char)
    local a = acc[g]
    if a == nil then return end
    local function finish()
        observe(char)   -- ostatni odczyt (doplaty z TurnEnded innych mechanik)
        Events.OffComponent("TurnSummary", "ActionResources", g)
        acc[g] = nil
        stats.turns = stats.turns + 1
        if M.ENABLED then M.Show(char, a) end
    end
    if not Events.After(M.END_DELAY_MS, finish) then finish() end
end)

Events.On("LeftCombat", function(char)
    local g = U.Guid(char)
    if acc[g] == nil then return end
    Events.OffComponent("TurnSummary", "ActionResources", g)
    acc[g] = nil
end)

-- ---------------------------------------------------------------- konsola: !at_summary [on|off]
Events.Command("at_summary", function(a)
    if a == "on" then M.ENABLED = true elseif a == "off" then M.ENABLED = false end
    local host = U.Host()
    Log.Info("podsumowanie tury:", M.ENABLED and "wlaczone" or "wylaczone", "liczniki", M.Stats(),
        "ostatnie", host and lastText[U.Guid(host)] or "-")
end)

return M
