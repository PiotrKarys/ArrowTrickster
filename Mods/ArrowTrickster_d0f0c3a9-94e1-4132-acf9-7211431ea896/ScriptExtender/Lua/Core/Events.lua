-- Jedyne miejsce rejestracji listenerow (Osiris, Ext.Events), subskrypcji komponentow encji (Events.OnComponent) i komend konsoli.
-- Mechaniki zapisuja sie przez Events.On(<zdarzenie>, fn) i Events.Command(<nazwa>, fn) przy ladowaniu
-- (bez wywolan Osi.*). Listenery Osiris rejestrowane tu raz, przy ladowaniu tego pliku
-- (Ext.Osiris.RegisterListener to API SE, nie Osi.*).
local Log = Ext.Require("Core/Log.lua")
local Events = {}

local handlers = {}   -- nazwa -> lista fn
local commands = {}   -- nazwa komendy at_* -> fn (most plikowy wola je bez konsoli, Mechanics/Bridge.lua)

-- Zdarzenia Osiris: nazwa -> arnosc. Wzorce z UnpackedData\Gustav\Mods\<mod>\Story\RawFiles\Goals\*.txt.
local OSIRIS = {
    LevelGameplayStarted = 2,        -- (levelName, isEditorMode): Gustav Act1_CRA_Escape_IntellectDevourers.txt:228
    CharacterCreationFinished = 0,   -- () : Shared Z_Shared_CharacterCreation.txt:171 (IF CharacterCreationFinished())
    RespecCompleted = 1,             -- (character): GustavDev GLO_Achievements_Gustav.txt:440
    LeveledUp = 1,                   -- (character): GustavDev GLO_Spells_PostEA.txt:461
    CombatStarted = 1,               -- (combatGuid): Gustav Act1_DEN_AttackOnDen.txt:2914
    TurnStarted = 1,                 -- (character): Gustav Act1_CHA_LaezelRecruit.txt:1016 (runner: czyja tura)
    -- (caster, target, spell, spellType, spellElement, storyActionID): Gustav Act1_DEN_HarpyMeal.txt:555 (runner: log rzutow)
    -- Raport 21:59: NIE odpala dla pociskow z SpawnExtraProjectiles (AT_Split_Hop)
    UsingSpellOnTarget = 6,
    -- !at_watch i diagnostyka tury (Gustav, Goals):
    UsingSpell = 5,                  -- (caster, spell, spellType, spellElement, storyActionID): Act1_FOR_BottomlessWell_Combat.txt:39
    CastedSpell = 5,                 -- (caster, spell, spellType, spellElement, storyActionID): Act1_DEN_AttackOnDen_Combat.txt:595
    StatusApplied = 4,               -- (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357
    TurnEnded = 1,                   -- (character): Act1_CHA_LaezelRecruit.txt:1000
    CombatRoundStarted = 2,          -- (combatGuid, round): Act1_DEN_AttackOnDen.txt:1901
    CombatEnded = 1,                 -- (combatGuid): Act1_CHA_Chapel.txt:1238
    EnteredCombat = 2,               -- (character, combatGuid): Gustav Act1a_Camp.txt:1461 (Tempo: 1. tura walki)
    LeftCombat = 2,                  -- (character, combatGuid): Gustav Act1_CHA_Chapel.txt:2158 (Tempo: czyszczenie stanu; Tarcza: koniec walki postaci)
    -- pakiet 1 (licznik tury, Mechanics/TurnCounter.lua):
    StatusRemoved = 4,               -- (object, status, causee, storyActionID): Gustav Act1a_Camp.txt:1766 (zdjecie statusow AT_: Detonator, DebuffRoll, Power, Audience)
    -- krok 11 (odzysk Tricka przy odpornosci): (character, status, causee, storyActionID): Gustav Act2_SCL_ShadowCurse.txt:945. Jeszcze bez sluchacza;
    -- w dispatch brak handlerow = nic nie robi. VERIFY (proba techniczna autora): czy przychodzi dla statusu z AT_ przy odpornosci celu.
    StatusAttemptFailed = 4,
    KilledBy = 4,                    -- (victim, attackOwner, attacker, storyActionID): Gustav Act1_CRA_Escape_Mindflayer.txt:136 (drabinka: zabojstwo)
    -- !at_clog (Tests/CombatLog.lua): (defender, attackerOwner, attacker, damageType, damageAmount, damageCause, storyActionID)
    AttackedBy = 7,                  -- Gustav Act1a_FOR_Courier.txt:54; nie lapie obrazen ze statusow (pomiar HP w CombatLog)
    -- Teleportujacy strzal (Mechanics/Teleporting.lua, pakiet C). Sygnatury: MindWeaver story_header.div (BG3Reference):
    Teleported = 9,                  -- (target, cause, oldX, oldY, oldZ, newX, newY, newZ, spell): story_header.div :307; uzycie Gustav Act1_DEN_AdventurersQuest.txt:59
    EnteredChasm = 6,                -- (object, cause, chasm, fallbackX, fallbackY, fallbackZ): story_header.div :1236; Gustav Act1_FOR_BottomlessWell.txt:683
    Resurrected = 1,                 -- (character): story_header.div :313 (dziennik wskrzeszenia Teleportujacego strzalu)
    UsingSpellAtPosition = 8,        -- (caster, x, y, z, spell, spellType, spellElement, storyActionID): story_header.div :1268 (sposob B i proby P1/P2)
}

-- Czy zdarzenie jest w tabeli OSIRIS (testy static).
function Events.Known(name) return OSIRIS[name] ~= nil end

-- ---------------------------------------------------------------- rozdzielacz statusow (audyt D3)
-- StatusApplied / StatusRemoved odpalaja dla KAZDEGO statusu w grze. Mechaniki rejestruja sie przez Events.OnStatus z lista
-- nazw (albo prefiksem), a rozdzielacz wola tylko pasujace handlery (lookup po nazwie, lista zbudowana raz na nazwe).
-- Kolejnosc wywolan = kolejnosc rejestracji (jak przy Events.On). Events.On(<StatusApplied|StatusRemoved>) = wszystkie statusy
-- (tylko diagnostyka, np. Tests/CombatLog.lua).
local STATUS_EVENTS = {StatusApplied = true, StatusRemoved = true}
local seq = 0
local statusSubs = {StatusApplied = {}, StatusRemoved = {}}   -- lista {seq, names = zbior|nil, prefix = napis|nil, all, fn}
local statusCache = {StatusApplied = {}, StatusRemoved = {}}  -- nazwa statusu -> lista fn (pusta lista = nikt nie slucha)
local statusStats = {calls = 0, matched = 0}

local function matches(sub, name)
    if sub.all then return true end
    if sub.names and sub.names[name] then return true end
    if sub.prefix and name:sub(1, #sub.prefix) == sub.prefix then return true end
    return false
end

local function statusList(kind, name)
    local cache = statusCache[kind]
    local list = cache[name]
    if list then return list end
    list = {}
    for _, sub in ipairs(statusSubs[kind]) do
        if matches(sub, name) then list[#list + 1] = sub.fn end
    end
    cache[name] = list
    return list
end

local function addStatusSub(kind, sub)
    seq = seq + 1
    sub.seq = seq
    table.insert(statusSubs[kind], sub)
    statusCache[kind] = {}   -- rejestracja tylko przy ladowaniu plikow: przebudowa listy przy nastepnym statusie
end

local function dispatchStatus(kind, obj, status, ...)
    statusStats.calls = statusStats.calls + 1
    local list = statusList(kind, tostring(status))
    if #list == 0 then return end
    statusStats.matched = statusStats.matched + 1
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, obj, status, ...)
        if not ok then Log.Error("listener", kind, tostring(status), "blad:", err) end
    end
end

local function dispatch(name, ...)
    if STATUS_EVENTS[name] then return dispatchStatus(name, ...) end
    for _, fn in ipairs(handlers[name] or {}) do
        local ok, err = pcall(fn, ...)
        if not ok then Log.Error("listener", name, "blad:", err) end
    end
end

function Events.On(name, fn)
    if OSIRIS[name] == nil and name ~= "SessionLoaded" then
        Log.Error("Events.On: nieznane zdarzenie", name)
        return
    end
    if STATUS_EVENTS[name] then return addStatusSub(name, {all = true, fn = fn}) end
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end

-- Handler statusu tylko dla wybranych nazw. kind = "StatusApplied" | "StatusRemoved".
-- filter: nazwa (napis), lista nazw, zbior {nazwa = true|cokolwiek} albo {prefix = "AT_"}. fn(obj, status, causee, storyActionID).
function Events.OnStatus(kind, filter, fn)
    if not STATUS_EVENTS[kind] then
        Log.Error("Events.OnStatus: nieznane zdarzenie", kind)
        return
    end
    local sub = {fn = fn}
    if type(filter) == "string" then
        sub.names = {[filter] = true}
    elseif type(filter) == "table" and filter.prefix then
        sub.prefix = tostring(filter.prefix)
    elseif type(filter) == "table" then
        sub.names = {}
        for k, v in pairs(filter) do
            if type(k) == "number" then sub.names[tostring(v)] = true else sub.names[tostring(k)] = true end
        end
    else
        Log.Error("Events.OnStatus: zly filtr", tostring(filter))
        return
    end
    addStatusSub(kind, sub)
end

-- Diagnostyka (testy, !at_diag): liczba zdarzen statusu i ile z nich mialo sluchacza; handlery dla nazwy.
function Events.StatusStats() return {calls = statusStats.calls, matched = statusStats.matched} end
function Events.StatusHandlers(kind, name) return #statusList(kind, tostring(name)) end
-- Testy: wywolanie rozdzielacza jak z Osirisa.
Events.DispatchStatus = dispatchStatus

-- Komenda konsoli SE: "!<name> arg1 arg2". Nazwy z prefiksem at_.
function Events.Command(name, fn)
    if name:sub(1, 3) ~= "at_" then
        Log.Error("Events.Command: komenda bez prefiksu at_:", name)
        return
    end
    commands[name] = fn
    Ext.RegisterConsoleCommand(name, function(cmd, ...)
        local ok, err = pcall(fn, ...)
        if not ok then Log.Error("komenda", cmd, "blad:", err) end
    end)
end

-- Wywolanie zarejestrowanej komendy at_* z kodu (most plikowy). args = lista napisow. Zwraca ok, blad.
-- Te same argumenty co z konsoli (Ext.RegisterConsoleCommand podaje (cmd, arg1, arg2, ...); fn dostaje arg1...).
function Events.RunCommand(name, args)
    local fn = commands[name]
    if fn == nil then return false, "brak komendy " .. tostring(name) end
    return pcall(fn, table.unpack(args or {}))
end

function Events.HasCommand(name) return commands[name] ~= nil end

-- ---------------------------------------------------------------- timery (most plikowy; nowe mechaniki)
-- Ext.Timer.WaitFor(ms, fn): uzywany w trakcie gry od 2b (Tests/Watch.lua:80 petla probkowania, Core/Log.lua:52).
-- VERIFY: zachowanie timera na ekranie ladowania / w menu (lancuch moze sie zerwac; wznawia LevelGameplayStarted).
function Events.After(ms, fn)
    return pcall(Ext.Timer.WaitFor, ms, function()
        local ok, err = pcall(fn)
        if not ok then Log.Error("timer blad:", err) end
    end)
end

-- Cykliczny timer: fn() co ms, dopoki fn nie zwroci false. Lancuch WaitFor (jak Tests/Watch.lua:80).
function Events.Every(ms, fn)
    local function step()
        local ok, again = pcall(fn)
        if not ok then Log.Error("timer cykliczny blad:", again) end
        if ok and again == false then return end
        if not Events.After(ms, step) then Log.Warn("timer cykliczny: WaitFor niedostepny, petla zatrzymana") end
    end
    return Events.After(ms, step)
end

-- ---------------------------------------------------------------- komponenty encji (Ext.Entity.Subscribe)
-- Jedyne miejsce wywolania Ext.Entity.Subscribe / Unsubscribe (regula: listenery tylko w Core/Events.lua).
-- Mechanika wola Events.OnComponent W CZASIE GRY (encja musi istniec; np. po LevelGameplayStarted), nie przy ladowaniu pliku.
-- Klucz (owner, komponent, guid) = jedna subskrypcja: ponowne wywolanie nic nie robi. Stan Lua po wczytaniu save'a jest
-- pusty, wiec mechanika subskrybuje od nowa (LevelGameplayStarted).
-- VERIFY: Ext.Entity.Subscribe(type, callback, entity, flags) -> id = SubscribeReplication
--   (bg3se BG3Extender/Lua/Libs/Entity.inl; DLL v33 139984-139985, OnChange = alias). Argumenty callbacku
--   (entity, componentType, component) niepotwierdzone: przekazywane dalej, mechaniki ich nie uzywaja.
-- VERIFY: callback odpala dla zmian po stronie serwera (koszt spella, U.SetResource + Replicate).
-- VERIFY: Ext.Entity.Unsubscribe(id).
local compSubs = {}   -- "owner|komponent|guid" -> {id = id subskrypcji, t = czas}

local function compKey(owner, component, guid)
    return tostring(owner) .. "|" .. tostring(component) .. "|" .. tostring(guid)
end

-- Zwraca true, id (albo false, powod). fn(...) w pcall: blad mechaniki nie zrywa subskrypcji.
function Events.OnComponent(owner, component, guid, fn)
    local key = compKey(owner, component, guid)
    if compSubs[key] then return true, compSubs[key].id end
    local okE, entity = pcall(Ext.Entity.Get, guid)
    if not okE or entity == nil then return false, "brak encji " .. tostring(guid) end
    local ok, id = pcall(Ext.Entity.Subscribe, component, function(...)
        local okc, err = pcall(fn, ...)
        if not okc then Log.Error("komponent", component, owner, "blad:", err) end
    end, entity)
    if not ok or id == nil then return false, tostring(id) end
    compSubs[key] = {id = id, t = Ext.Utils.MonotonicTime()}
    return true, id
end

function Events.OffComponent(owner, component, guid)
    local key = compKey(owner, component, guid)
    local s = compSubs[key]
    if s == nil then return false end
    compSubs[key] = nil
    local ok = pcall(Ext.Entity.Unsubscribe, s.id)
    return ok
end

-- Diagnostyka (!at_shield, testy static): lista aktywnych subskrypcji.
function Events.ComponentSubs()
    local out = {}
    for k, v in pairs(compSubs) do out[k] = tostring(v.id) end
    return out
end

for name, arity in pairs(OSIRIS) do
    local ok, err = pcall(Ext.Osiris.RegisterListener, name, arity, "after", function(...)
        dispatch(name, ...)
    end)
    if not ok then Log.Warn("RegisterListener", name, "nieudane:", err) end
end

Ext.Events.SessionLoaded:Subscribe(function() dispatch("SessionLoaded") end)

return Events
