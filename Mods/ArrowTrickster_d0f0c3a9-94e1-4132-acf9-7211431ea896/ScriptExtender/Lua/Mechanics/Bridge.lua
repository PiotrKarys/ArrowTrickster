-- OWNS: Bridge
-- Most plikowy agent <-> gra (build 0, docs/projekt_most.md). Agent (tools/bridge.py) zapisuje AT_Cmd.json
-- {id, cmd, args}; mod (most wlaczony recznie: !at_bridge on) co POLL_MS czyta plik, wykonuje komende z BIALEJ LISTY
-- raz i zapisuje AT_CmdResult.json. Pliki w folderze Script Extender\ (jak AT_TestReport.json, Core/Constants.lua:35).
-- Zasady: tylko komendy at_* z tabeli WHITELIST (wolane przez Events.RunCommand = te same funkcje co z konsoli),
-- zero wykonywania dowolnego kodu, zero "at_sync apply" (usuwanie z save'a tylko recznie, decyzja 3),
-- "at_bridge" przez most tylko "status" (wlacza i wylacza tylko autor). Timer i listenery: Core/Events.lua.
-- Stan "wlaczony": ModVars AT_State (AT_Bridge_on). Wykonane id: AT_CmdDone.json (plik, nie save: starszy save
-- nie zna nowszych id) + AT_Bridge_lastId w ModVars. Ostatnie DONE_MAX id, reszta przycinana.
-- Warunek autora (CLAUDE.md, Workflow): "at_spawn" bez "clear" i at_test z manekinami agent wysyla tylko po
-- potwierdzeniu autora w czacie (bezpieczne miejsce na save'ie testowym); pilnuje tego tools/bridge.py (--safe).
-- VERIFY: Ext.IO.LoadFile w trakcie gry na pliku zmienianym z zewnatrz (odczyt po wczytaniu save'a dziala:
--   Mechanics/Shield.lua:431-436 przy LevelGameplayStarted, proba 2026-11-28; brak dowodu, ze SE nie buforuje pliku).
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local BuildInfo = Ext.Require("Core/BuildInfo.lua")

local M = {}

M.CMD_FILE = "AT_Cmd.json"
M.RESULT_FILE = "AT_CmdResult.json"
M.DONE_FILE = "AT_CmdDone.json"
M.ALIVE_FILE = "AT_BridgeAlive.json"
M.POLL_MS = 1000
M.ALIVE_TICKS = 5   -- TECH: puls co 5 obiegow (ok. 5 s)
M.DONE_MAX = 500   -- TECH: decyzja autora 2026-11-29
M.DEFAULT_WAIT_MS = 3000     -- okno zbierania wyjscia komendy synchronicznej
M.OUTPUT_MAX = 400   -- TECH: linii wyjscia w wyniku
M.MAX_ARGS = 8   -- TECH: limit mostu plikowego (argumenty)
M.MAX_ARG_LEN = 64   -- TECH: limit mostu plikowego (dlugosc argumentu)

-- Biala lista. wait = okno zbierania wyjscia (ms); done = wzorzec linii logu konczacej komende (wtedy wynik od razu);
-- stop = wzorce linii odmowy (wynik "blad" od razu); deny = argumenty zabronione (dowolna pozycja); only = dozwolone pierwsze argumenty; files = logi, ktore komenda pisze.
local LOGF = Log.FILE
M.WHITELIST = {
    -- stop: odmowy z Tests/TestRunner.lua (T.Run: "test juz trwa", "odmowa: ...", "brak postaci ...") = wynik od razu
    at_test   = {wait = 300000, done = "%[AT%] TEST [^:]+: PASS %d+",
                 stop = {"%[AT%] test juz trwa", "%[AT%] odmowa:", "%[AT%] brak postaci"}, files = {C.REPORT_FILE, LOGF}},
    at_spawn  = {wait = 4000, files = {LOGF}},
    at_force  = {files = {LOGF}},                      -- Tests/Force.lua (wymuszone pudlo, proba ataku okazyjnego; oa tylko z --safe)
    at_probe  = {files = {LOGF}},                      -- P0: proby techniczne (Tests/Probe.lua)
    at_bridge = {only = {status = true}, files = {LOGF}},
    -- komendy diagnostyczne mechanik (klasa 1-20, 2026-12-02); at_sync tylko suchy przebieg (D7)
    at_sync   = {deny = {apply = true}, files = {LOGF}},
    at_turn   = {files = {"AT_TurnLog.json", LOGF}},
    at_quick  = {files = {"AT_TurnLog.json", LOGF}},
    at_show   = {files = {"AT_TurnLog.json", LOGF}},
    at_ladder = {files = {"AT_TurnLog.json", LOGF}},
    at_tempo  = {files = {"AT_TempoLog.json", LOGF}},
    at_droll  = {files = {LOGF}},
    at_volley = {files = {LOGF}},
    at_moc    = {files = {LOGF}},
    at_ace    = {files = {LOGF}},
    at_aimed  = {files = {"AT_TurnLog.json", LOGF}},  -- Mechanics/AimedReset.lua (Gwozdz programu: reset cooldownu)
    at_split  = {files = {LOGF}},
    at_piercing = {files = {LOGF}},
    at_shock = {files = {LOGF}},
    at_maimed = {files = {LOGF}},
    at_shield = {files = {LOGF}},
    at_step   = {files = {LOGF}},
    at_bow    = {files = {LOGF}},
    at_audience = {files = {LOGF}},
    at_sentinel = {files = {"AT_TurnLog.json", LOGF}},
    at_vanish = {files = {"AT_TurnLog.json", LOGF}},
    at_tele   = {files = {"AT_TurnLog.json", LOGF}},                -- Mechanics/Teleporting.lua (Teleportujacy strzal: give, mode, dc, spot, big)
    at_deto   = {files = {"AT_TurnLog.json", LOGF}},
    at_longshow = {files = {LOGF}},
    at_lasttrick = {files = {LOGF}},
    at_finale = {files = {"AT_TurnLog.json", LOGF}},
    at_summary = {files = {LOGF}},
    at_shadow = {files = {LOGF}},
    at_clog   = {files = {LOGF}},
    at_res    = {files = {LOGF}},                      -- Tests/Diag.lua (zasob postaci do testow recznych)
    at_snap   = {files = {LOGF}},                      -- Tests/Diag.lua (migawka postaci)
    at_diag   = {files = {LOGF}},                      -- Tests/Diag.lua (przelacznik diagnostyki)
    at_watch  = {files = {"AT_WatchLog.json", LOGF}},   -- Tests/Watch.lua (diagnostyka zdarzen, stara klasa)
    -- Tests/Obs.lua: zrzut stanu postaci i moda, tylko odczyt (bez --safe; pierwsza komenda po wczytaniu gry, tools/live_suite.py)
    at_obs    = {wait = 5000, done = "%[AT%] OBS zapisany", files = {"AT_Obs.json", LOGF}},
}

-- ---------------------------------------------------------------- funkcje czyste (testy state bez gry)
local ID_RE = "^[%w_%-%.]+$"

-- Tekst pliku komend -> {id, cmd, args} albo nil, powod.
function M.Parse(text)
    if type(text) ~= "string" or text == "" then return nil, "pusty plik" end
    local ok, doc = pcall(Ext.Json.Parse, text)
    if not ok or type(doc) ~= "table" then return nil, "zly JSON" end
    local id, cmd, args = doc.id, doc.cmd, doc.args
    if type(id) ~= "string" or #id == 0 or #id > 64 or not id:match(ID_RE) then return nil, "zle id" end
    if type(cmd) ~= "string" or not cmd:match("^at_[%w_]+$") then return nil, "zla komenda", id end
    local out = {}
    if args ~= nil then
        if type(args) ~= "table" then return nil, "args nie jest lista", id end
        for i, a in ipairs(args) do
            if type(a) == "number" then a = tostring(a) end
            if type(a) ~= "string" or #a > M.MAX_ARG_LEN or not a:match(ID_RE) then return nil, "zly argument " .. i, id end
            out[#out + 1] = a
        end
        if #out > M.MAX_ARGS then return nil, "za duzo argumentow", id end
    end
    return {id = id, cmd = cmd, args = out}
end

-- Czy komende wolno wykonac (biala lista + reguly argumentow + powtorka id). Zwraca true albo false, powod.
function M.Allowed(c, doneSet, hasCommand)
    if doneSet and doneSet[c.id] then return false, "powtorka id" end
    local spec = M.WHITELIST[c.cmd]
    if spec == nil then return false, "komenda spoza bialej listy" end
    if hasCommand and not hasCommand(c.cmd) then return false, "komenda niezarejestrowana" end
    for _, a in ipairs(c.args or {}) do
        if spec.deny and spec.deny[a] then return false, "argument zabroniony: " .. a end
    end
    if spec.only and not spec.only[(c.args or {})[1] or ""] then
        local keys = {}
        for k in pairs(spec.only) do keys[#keys + 1] = k end
        table.sort(keys)
        return false, "dozwolone tylko: " .. table.concat(keys, ",")
    end
    return true
end

-- Lista id po dodaniu nowego, przycieta do max (najstarsze wypadaja).
function M.TrimDone(list, max)
    local out = {}
    local from = math.max(1, #list - max + 1)
    for i = from, #list do out[#out + 1] = list[i] end
    return out
end

-- ---------------------------------------------------------------- stan
local st = {gen = 0, ready = false, looping = false, busy = false, ticks = 0, lastRaw = nil, done = nil, doneSet = nil,
            executed = 0, rejected = 0, lastId = nil}

local function enabled() return U.PVGet("Bridge_on", false) == true end

local function now()
    local ok, t = pcall(Ext.Utils.MonotonicTime)
    return ok and t or 0
end

local function save(file, tbl)
    local ok, s = pcall(Ext.Json.Stringify, tbl)
    if not ok then return false end
    return pcall(Ext.IO.SaveFile, file, s)
end

local function loadDone()
    st.done, st.doneSet = {}, {}
    local ok, s = pcall(Ext.IO.LoadFile, M.DONE_FILE)
    if ok and type(s) == "string" and s ~= "" then
        local ok2, doc = pcall(Ext.Json.Parse, s)
        if ok2 and type(doc) == "table" and type(doc.ids) == "table" then
            for _, id in ipairs(doc.ids) do
                if type(id) == "string" then st.done[#st.done + 1] = id end
            end
        end
    end
    local last = U.PVGet("Bridge_lastId", nil)
    if type(last) == "string" then st.done[#st.done + 1] = last end
    st.done = M.TrimDone(st.done, M.DONE_MAX)
    for _, id in ipairs(st.done) do st.doneSet[id] = true end
end

local function markDone(id)
    if st.done == nil then loadDone() end
    st.done[#st.done + 1] = id
    st.done = M.TrimDone(st.done, M.DONE_MAX)
    st.doneSet = {}
    for _, d in ipairs(st.done) do st.doneSet[d] = true end
    save(M.DONE_FILE, {file = M.DONE_FILE, max = M.DONE_MAX, ids = st.done})
    U.PVSet("Bridge_lastId", id)
    st.lastId = id
end

local function alive()
    save(M.ALIVE_FILE, {file = M.ALIVE_FILE, on = enabled(), ready = st.ready, busy = st.busy, ticks = st.ticks,
                        t = now(), lastId = st.lastId, executed = st.executed, rejected = st.rejected,
                        build = BuildInfo.build})
end

local function writeResult(c, status, extra)
    Log.Flush()
    local r = {file = M.RESULT_FILE, id = c.id, cmd = c.cmd, args = c.args or {}, status = status, build = BuildInfo.build}
    for k, v in pairs(extra or {}) do r[k] = v end
    save(M.RESULT_FILE, r)
end

-- ---------------------------------------------------------------- wykonanie
local function finish(c, spec, mark, t0, ok, err, timedOut)
    local out = Log.Since(mark, M.OUTPUT_MAX)
    writeResult(c, ok and "ok" or "blad", {error = (not ok) and tostring(err) or nil, t_start = t0, t_end = now(),
        timedOut = timedOut or false, output = out, files = spec.files or {LOGF}})
    Log.Info("bridge: wynik", c.id, c.cmd, ok and "ok" or "blad", "(" .. #out .. " linii)")
    st.busy = false
    alive()
end

local function execute(c)
    local spec = M.WHITELIST[c.cmd]
    st.busy = true
    markDone(c.id)
    st.executed = st.executed + 1
    local mark = Log.Mark()
    local t0 = now()
    Log.Info("bridge: wykonuje", c.id, c.cmd, table.concat(c.args, " "))
    local ok, err = Events.RunCommand(c.cmd, c.args)
    if not ok then return finish(c, spec, mark, t0, false, err) end
    local wait = spec.wait or M.DEFAULT_WAIT_MS
    if spec.done then
        -- komenda asynchroniczna: wynik po linii konczacej albo po limicie
        local deadline = t0 + wait
        local started = Events.Every(500, function()
            for _, l in ipairs(Log.Since(mark)) do
                if l:find(spec.done) then finish(c, spec, mark, t0, true) return false end
                for _, p in ipairs(spec.stop or {}) do
                    if l:find(p) then finish(c, spec, mark, t0, false, "odmowa komendy: " .. l) return false end
                end
            end
            if now() >= deadline then finish(c, spec, mark, t0, true, nil, true) return false end
            return true
        end)
        if not started then finish(c, spec, mark, t0, true) end   -- review O15: bez timera most nie zostaje zajety
    else
        local function done() finish(c, spec, mark, t0, true) end
        if not Events.After(wait, done) then done() end   -- review D6: bez timera most nie zostaje zajety
    end
end

-- Odrzucone id tez trafia do wykonanych (2026-12-03: at_probe odrzucone 12-02 jako spoza listy, wykonane dzien pozniej
-- po dopisaniu at_probe do listy, bo plik komend zostal). Wyjatek: "powtorka id" juz jest na liscie.
local function reject(c, why)
    if why ~= "powtorka id" and type(c.id) == "string" then markDone(c.id) end
    st.rejected = st.rejected + 1
    Log.Warn("bridge: odrzucona", c.id, c.cmd, why)
    writeResult(c, why == "powtorka id" and "odrzucona" or "blad", {error = why, t_start = now(), t_end = now(), output = {}})
end

local function tick(gen)
    if gen ~= st.gen then return false end   -- starsza petla (nowsza wystartowala po LevelGameplayStarted / on)
    if not enabled() then
        st.looping = false
        alive()
        Log.Info("bridge: petla zatrzymana (most wylaczony)")
        return false
    end
    st.ticks = st.ticks + 1
    if st.ticks % M.ALIVE_TICKS == 1 then alive() end
    if st.busy or not st.ready or U.Host() == nil then return true end
    local okR, raw = pcall(Ext.IO.LoadFile, M.CMD_FILE)
    if not okR or type(raw) ~= "string" or raw == "" or raw == st.lastRaw then return true end
    st.lastRaw = raw
    local c, why, id = M.Parse(raw)
    if c == nil then
        if id then reject({id = id, cmd = "?", args = {}}, why) else Log.Warn("bridge: plik komend nieczytelny:", why) end
        return true
    end
    if st.done == nil then loadDone() end
    local okA, whyA = M.Allowed(c, st.doneSet, Events.HasCommand)
    if not okA then reject(c, whyA) return true end
    execute(c)
    return true
end

local function startLoop(why)
    if st.looping or not enabled() then return end
    st.looping = true
    st.gen = st.gen + 1
    local gen = st.gen
    -- poprzedni plik komend przy starcie traktujemy jak nowy tylko, jesli id nie bylo wykonane (doneSet)
    st.lastRaw = nil
    loadDone()
    Log.Info("bridge: petla start (" .. tostring(why) .. "), co", M.POLL_MS, "ms, plik", M.CMD_FILE)
    if not Events.Every(M.POLL_MS, function() return tick(gen) end) then
        st.looping = false
        Log.Warn("bridge: timer niedostepny, petla nie wystartowala")
    end
end

function M.Status()
    return {on = enabled(), ready = st.ready, looping = st.looping, busy = st.busy, ticks = st.ticks, lastId = st.lastId,
            executed = st.executed, rejected = st.rejected, done = st.done and #st.done or 0, pollMs = M.POLL_MS,
            cmdFile = M.CMD_FILE, resultFile = M.RESULT_FILE}
end

-- ---------------------------------------------------------------- zdarzenia i konsola
-- LevelGameplayStarted (levelName, isEditorMode): Core/Events.lua:12. Postac istnieje dopiero po wczytaniu poziomu.
Events.On("LevelGameplayStarted", function()
    st.ready = true
    st.looping = false        -- stan Lua po wczytaniu jest swiezy, ale petla mogla zerwac sie na ekranie ladowania
    startLoop("LevelGameplayStarted")
end)

-- !at_bridge on | off | status (on/off tylko z konsoli; przez most tylko status, WHITELIST.at_bridge.only)
Events.Command("at_bridge", function(sub)
    if sub == "on" then
        U.PVSet("Bridge_on", true)
        st.ready = st.ready or U.Host() ~= nil
        Log.Info("bridge: WLACZONY (stan w save'ie, AT_Bridge_on)")
        startLoop("at_bridge on")
    elseif sub == "off" then
        U.PVSet("Bridge_on", false)
        Log.Info("bridge: WYLACZONY")
    end
    Log.Info("bridge: status", M.Status())
end)

return M
