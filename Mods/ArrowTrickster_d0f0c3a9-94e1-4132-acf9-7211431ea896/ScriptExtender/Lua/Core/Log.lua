-- Logi z prefiksem [AT]. Ext.Utils.Print/PrintWarning/PrintError: wbudowane w BG3SE v33 (BuiltinLibrary).
-- Dodatkowo kazda linia trafia do bufora (ostatnie MAX_LINES) i jest zapisywana do pliku AT_ScriptLog.txt
-- (Script Extender\ obok AT_TestReport.json), bo konsola SE sama sie nie zapisuje. Zapis z opoznieniem (debounce),
-- bez Osi.*, w pcall: blad zapisu nigdy nie psuje mechanik. Flush na zadanie: Log.Flush().
-- Audyt D5 (decyzja autora 2026-12-04): w wydaniu (BuildInfo.release, build.ps1 -Release) diagnostyka jest wylaczona:
-- nic w konsoli SE i nic w plikach. Gracz widzi zdarzenia w dzienniku walki (statusy wyniku), nie w konsoli.
-- Log.SetEnabled(true) wlacza ja w trakcie gry; dzienniki mechanik (TurnCounter, Tempo) pytaja Log.Enabled().
local C = Ext.Require("Core/Constants.lua")
local B = Ext.Require("Core/BuildInfo.lua")
local Log = {}

local enabled = B.release ~= true
function Log.Enabled() return enabled end
function Log.SetEnabled(on) enabled = on == true end

local FILE = "AT_ScriptLog.txt"
local MAX_LINES = 8000
local FLUSH_MS = 3000   -- review S8: rzadszy zapis calego bufora w walce; Log.Flush() na zadanie mostu

local lines = {}
local dropped = 0     -- linie usuniete z poczatku bufora (numeracja ciagla dla Log.Mark/Log.Since)
local dirty = false
local pending = false

-- Wczytanie save'a / restart Lua zeruje stan, wiec dolaczamy poprzednia zawartosc pliku (log calej sesji testowej).
if enabled then
    local ok, prev = pcall(Ext.IO.LoadFile, FILE)
    if ok and type(prev) == "string" and prev ~= "" then
        for l in prev:gmatch("[^%c]+") do lines[#lines + 1] = l end
        while #lines > MAX_LINES do table.remove(lines, 1) end
    end
    lines[#lines + 1] = "=== NOWA SESJA LUA (wczytanie save'a albo start gry) ==="
    dirty = true
end

local function stamp()
    local ok, t = pcall(Ext.Utils.MonotonicTime)
    return ok and t or 0
end

local function fmt(...)
    local parts = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if type(v) == "table" then
            local ok, js = pcall(Ext.Json.Stringify, v)   -- review O14: tabela z cyklem / nieserializowalna
            parts[#parts + 1] = ok and js or tostring(v)
        else
            parts[#parts + 1] = tostring(v)
        end
    end
    return C.LOG_PREFIX .. " " .. table.concat(parts, " ")
end

function Log.Flush()
    pending = false
    if not dirty then return true end
    local ok = pcall(Ext.IO.SaveFile, FILE, table.concat(lines, "\n") .. "\n")
    if ok then dirty = false end
    return ok
end

local function schedule()
    if pending then return end
    pending = true
    local ok = pcall(Ext.Timer.WaitFor, FLUSH_MS, function() Log.Flush() end)
    if not ok then pending = false end   -- timer niedostepny (np. za wczesnie przy ladowaniu): zapis przy nastepnej linii / Log.Flush()
end

local function push(level, text)
    lines[#lines + 1] = ("[%d] %s %s"):format(stamp(), level, text)
    if #lines > MAX_LINES + 200 then
        local keep = {}
        for i = #lines - MAX_LINES + 1, #lines do keep[#keep + 1] = lines[i] end
        dropped = dropped + (#lines - #keep)
        lines = keep
    end
    dirty = true
    schedule()
end

function Log.Info(...)
    if not enabled then return end
    local s = fmt(...)
    push("I", s)
    Ext.Utils.Print(s)
end

function Log.Warn(...)
    if not enabled then return end
    local s = fmt(...)
    push("W", s)
    Ext.Utils.PrintWarning(s)
end

function Log.Error(...)
    if not enabled then return end
    local s = fmt(...)
    push("E", s)
    Ext.Utils.PrintError(s)
end

-- Tylko do pliku (bez konsoli): szczegolowe zrzuty i diagnostyka, ktorych nie chcemy w oknie.
function Log.File(...)
    if not enabled then return end
    push("F", fmt(...))
end

-- Wycinek bufora (most plikowy: wyjscie komendy). Mark = numer ostatniej linii; Since(mark, max) = linie po nim.
function Log.Mark() return dropped + #lines end

function Log.Since(mark, max)
    local out = {}
    local first = math.max(1, (tonumber(mark) or 0) - dropped + 1)
    for i = first, #lines do out[#out + 1] = lines[i] end
    if max and #out > max then
        local keep = {}
        for i = #out - max + 1, #out do keep[#keep + 1] = out[i] end
        out = keep
    end
    return out
end

Log.FILE = FILE
return Log
