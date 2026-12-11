-- OWNS: Teleporting
-- Teleportujacy strzal (AT_Teleporting; pakiet C, decyzje autora 2026-12-10; projekt: docs/plan/pakiet3_teleport_projekt.md).
-- Dane (tools/stats_src/Spell_Teleportation.txt) robia rzut wroga (OriginSpellRoll + flagi Abort*, sposob A), przeniesienie (typ
-- Teleportation) i wskrzeszenie. Lua: (1) bezpieczne ladowanie po przeniesieniu, (2) siatka bezpieczenstwa przy przepasci,
-- (3) przelacznik sposobow rzutu wroga A / B / C / off (domyslnie A = zero zmian w danych), (4) diagnostyka prob P1-P6 (!at_tele).
-- Spell jest zarejestrowany, ale NIE nadawany przez progresje (decyzja o poziomie: autor); w grze do prob: !at_tele give.
--
-- Wzorce API (plik:linia):
--   Teleported(target, cause, ox, oy, oz, nx, ny, nz, spell): story_header.div (MindWeaver) :307, arnosc 9; uzycie
--     Gustav Act1_DEN_AdventurersQuest.txt:59;
--   IsInDangerousSurfaceFor(x, y, z, character, radius, alsoIfCanStopMovement) -> 1/0: story_header.div :201;
--   FindValidPosition(x, y, z, radius, object, avoidDangerousSurfaces) -> x, y, z: story_header.div :654, 6. argument = 1
--     (Gustav Act1_HAG_HagLair_Combat.txt:916), 6. argument = 0 w Vanish.lua (Act1b_CRE_Brewery.txt:197);
--   TeleportToPosition(obj, x, y, z, event, linked, followers, summons, leaveCombat, snapToGround): :595, wzor Detonator.TeleportTo;
--   EnteredChasm(obj, cause, chasm, fx, fy, fz) :1236 + EnterChasmProcessed(obj, 1) :905: Gustav Act1_FOR_BottomlessWell.txt:683-697;
--   UsingSpellAtPosition(caster, x, y, z, spell, spellType, element, storyActionID) :1268 (tylko sposob B i diagnostyka);
--   Resurrected(character) :313; PlayEffectAtPosition(effect, x, y, z, scale) :660.
-- VERIFY: P1 - czy flagi AbortOnSpellRollFail / AbortOnSecondarySpellRollFail przerywaja Teleportation po nieudanym OriginSpellRoll
--   (sposob A). Gdy nie: !at_tele mode b (P2), potem c (tylko po zgodzie autora), na koncu !at_tele mode off (wrog usuniety).
-- VERIFY: P2 - sposob B: czy UsingSpellAtPosition przychodzi dla Teleportation z punktem docelowym (zapas: SpellCastState w SE).
-- VERIFY: P1/P2 - Ext.Stats.Get(spell) dopuszcza zapis SpellFlags / IgnoreTeleport / OriginTargetConditions / OriginSpellRoll + :Sync()
--   (przelacznik !at_tele mode i dc dziala tylko wtedy; inaczej zmien dane w tools/stats_src i zbuduj ponownie).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local C = Ext.Require("Core/Constants.lua")
local Events = Ext.Require("Core/Events.lua")
local R = Ext.Require("Core/Registry.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local M = {}
M.SPELL = "AT_Teleporting"
M.LIVE = "AT_TELE_LIVE"       -- znacznik zywego celu (dane; Lua zdejmuje)
M.RESIST = "AT_TELE_RESIST"   -- znacznik porazki przeniesienia (OriginSpellFail)
M.GO = "AT_TELE_GO"           -- znacznik udanego rzutu (OriginSpellSuccess); sposob B: Lua przenosi cel
M.AREA = R.balance.TELE_AREA + 0.0            -- balans.json (metry): wspolny promien przeniesienia, ten sam co AreaRadius w danych
M.DC_BASE = R.balance.TELE_SAVE_DC_BASE       -- balans.json: ST wroga = DC_BASE + biegloscia + mod. Charyzmy (dane; tu tylko log)
M.DY_MAX = 1.0         -- TECH: najwiekszy dopuszczalny skok wysokosci (m) miedzy punktem przeniesienia a punktem z FindValidPosition
M.SEARCH = 1.5         -- TECH: promien FindValidPosition wokol punktu przeniesienia (jak Vanish.SEARCH)
M.DANGER_RADIUS = 0.5  -- TECH: promien IsInDangerousSurfaceFor (HDR :201)
M.CHASM_MS = 3000      -- okno siatki przepasci po naszym przeniesieniu
M.UNDO_MS = 2000       -- sposob C: okno sparowania RESIST + Teleported (kolejnosc dowolna)
M.POINT_MS = 10000     -- sposob B: wazny punkt z UsingSpellAtPosition
M.LIVE_CLEAN_MS = 2000 -- zapas: zdjecie AT_TELE_LIVE, gdy nic innego go nie zdjelo
-- Wynik dla kazdego celu w dzienniku walki (decyzja autora 2026-12-11): status-napis z nazwa (dane: AT_TELE_TXT_*, bez DisableCombatlog), naklada Lua.
M.TXT = {moved = "AT_TELE_TXT_MOVED", safe = "AT_TELE_TXT_SAFE", nospot = "AT_TELE_TXT_NOSPOT",
         resist = "AT_TELE_TXT_RESIST", undone = "AT_TELE_TXT_UNDONE", chasm = "AT_TELE_TXT_CHASM"}
M.TXT_SEC = 6.0            -- czas napisu (statusy-napisy z czasem 0 znikaja od razu)
M.FALLBACK_MS = 800        -- zapas: po AT_TELE_LIVE bez Teleported i bez RESIST wynik bierzemy ze statusow (zdarzenie Teleported z gry nie dotarlo)
M.MODES = {a = true, b = true, c = true, off = true}
M.MODE_KEY = "tele_mode"   -- ModVars AT_State: przelacznik przezywa zapis (stat w pamieci trzeba nadac po wczytaniu: LevelGameplayStarted)

local ABORT_FLAGS = {"AbortOnSpellRollFail", "AbortOnSecondarySpellRollFail"}
local ENEMY_BRANCH = "(Enemy() or Ally())"   -- galaz wroga w OriginTargetConditions (tryb off zostawia samo Ally())

-- ---------------------------------------------------------------- funkcje czyste (testy state)
local function now() return Ext.Utils.MonotonicTime() end

-- Czy miejsce z FindValidPosition (wysokosc vy) jest akceptowalne dla celu przeniesionego na wysokosc ny.
function M.Accept(vy, ny)
    if type(vy) ~= "number" or type(ny) ~= "number" then return false end
    return math.abs(vy - ny) <= M.DY_MAX
end

-- Czy od t0 (ms) nie minelo wiecej niz okno ms (t = teraz; domyslnie zegar gry).
function M.InWindow(t0, window, t)
    if type(t0) ~= "number" then return false end
    return ((t or now()) - t0) <= window
end

-- Siatka przepasci: czy cel byl przeniesiony przez nas w ostatnich CHASM_MS.
function M.ChasmWindow(t0, t) return M.InWindow(t0, M.CHASM_MS, t) end

function M.IsOurs(spell) return tostring(spell) == M.SPELL end

-- Lista flag z pola SpellFlags (SE: tablica napisow; zapas: napis rozdzielony ';').
function M.FlagList(v)
    local out = {}
    if type(v) == "string" then
        for f in v:gmatch("[^;]+") do out[#out + 1] = f end
    elseif type(v) == "table" or type(v) == "userdata" then
        for _, f in ipairs(v) do out[#out + 1] = tostring(f) end
    end
    return out
end

local function without(list, drop)
    local skip, out = {}, {}
    for _, f in ipairs(drop) do skip[f] = true end
    for _, f in ipairs(list) do if not skip[f] then out[#out + 1] = f end end
    return out
end

local function withFlags(list, add)
    local have, out = {}, {}
    for _, f in ipairs(list) do have[f] = true out[#out + 1] = f end
    for _, f in ipairs(add) do if not have[f] then out[#out + 1] = f end end
    return out
end

-- Baza = pola spella w stanie z danych (sposob A). Zwraca true, gdy wyglada na nietknieta (przelacznik zmienia stat w pamieci,
-- a po wczytaniu save'a bez restartu gry Lua startuje od zera: wtedy baza bylaby juz zmieniona).
function M.LooksOriginal(base)
    if type(base) ~= "table" then return false end
    local flags = {}
    for _, f in ipairs(M.FlagList(base.SpellFlags)) do flags[f] = true end
    local abortOk = flags[ABORT_FLAGS[1]] and flags[ABORT_FLAGS[2]]
    local cond = tostring(base.OriginTargetConditions or "")
    return (abortOk and cond:find(ENEMY_BRANCH, 1, true) ~= nil and tostring(base.IgnoreTeleport or "No") ~= "Yes") and true or false
end

-- Odtworzenie bazy (sposob A) z pol zmienionych przez wczesniejszy przelacznik (Ext.Stats przezywa wczytanie save'a bez
-- restartu gry, a Lua startuje od zera): flagi Abort*, IgnoreTeleport No, galaz wroga zamiast samego Ally() (sposob off).
-- OriginSpellRoll zostaje bez zmian (ST zmienione przez !at_tele dc wraca dopiero po restarcie gry). Zwraca baza, ok.
function M.RebuildBase(b)
    if type(b) ~= "table" then return nil, false end
    local cond = tostring(b.OriginTargetConditions or "")
    if not cond:find(ENEMY_BRANCH, 1, true) then
        local a, e = cond:find("Ally()", 1, true)
        if a then cond = cond:sub(1, a - 1) .. ENEMY_BRANCH .. cond:sub(e + 1) end
    end
    local r = {SpellFlags = withFlags(M.FlagList(b.SpellFlags), ABORT_FLAGS), IgnoreTeleport = "No",
               OriginTargetConditions = cond, OriginSpellRoll = b.OriginSpellRoll}
    return r, M.LooksOriginal(r)
end

-- Pola spella dla sposobu mode (a|b|c|off) z bazy (sposob A z danych):
--   a   = baza (flagi Abort*, IgnoreTeleport No, wrog w warunkach celu);
--   b   = bez flag Abort*, IgnoreTeleport Yes (silnik nikogo nie przenosi, Lua przenosi po AT_TELE_GO);
--   c   = bez flag Abort* (przenosi zawsze, Lua cofa wroga po AT_TELE_RESIST + Teleported);
--   off = baza bez galezi wroga (OriginTargetConditions: tylko Ally(), czyli zywy sojusznik i wskrzeszenie).
-- Zwraca tabele {SpellFlags = lista, IgnoreTeleport = "Yes"|"No", OriginTargetConditions = napis} albo nil, powod.
function M.Derive(mode, base)
    if not M.MODES[mode] then return nil, "nieznany tryb " .. tostring(mode) end
    if type(base) ~= "table" then return nil, "brak bazy" end
    local flags = M.FlagList(base.SpellFlags)
    local cond = tostring(base.OriginTargetConditions or "")
    if mode == "b" or mode == "c" then
        flags = without(flags, ABORT_FLAGS)
    else
        flags = withFlags(flags, ABORT_FLAGS)
    end
    if mode == "off" then
        local a, b = cond:find(ENEMY_BRANCH, 1, true)
        if a then cond = cond:sub(1, a - 1) .. "Ally()" .. cond:sub(b + 1) end
    end
    return {SpellFlags = flags, IgnoreTeleport = (mode == "b") and "Yes" or "No", OriginTargetConditions = cond}
end

-- OriginSpellRoll z innym ST (test P1: ST 1 = wrog zawsze zdaje, ST 99 = zawsze oblewa). nil = nie da sie zmienic.
-- W grze SE zwraca pole roll jako tablice (test 2026-12-11: "nie umiem zmienic ST w: table"), np. {Default = "..."}:
-- wtedy zmieniamy ST w kazdym napisie tablicy i oddajemy nowa tablice z tymi samymi kluczami.
local function withDCString(roll, dc)
    local head, tail = roll:match("^(.-Ability%.Charisma,).*(,true%))$")
    if head == nil then return nil end
    return head .. U.Num(dc) .. tail
end
function M.WithDC(roll, dc)
    dc = tonumber(dc)
    if dc == nil then return nil end
    if type(roll) == "string" then return withDCString(roll, dc) end
    if type(roll) ~= "table" and type(roll) ~= "userdata" then return nil end
    local out, n = {}, 0
    local ok = pcall(function()
        for k, v in pairs(roll) do
            if type(v) == "string" then
                local w = withDCString(v, dc)
                if w ~= nil then n = n + 1 end
                out[k] = w or v
            else
                out[k] = v
            end
        end
    end)
    if not ok or n == 0 then return nil end
    return out
end

-- ---------------------------------------------------------------- ladowanie (wstrzykiwalne IO dla testow)
-- IO: dangerous(x, y, z, char) -> true/false/nil; find(x, y, z, radius, char) -> vx, vy, vz | nil;
--     teleport(char, x, y, z); remove(char, status); apply(char, status, src); dist(a, b) -> metry | nil.
M.IO = {
    dangerous = function(x, y, z, char)
        local ok, r = U.Osi("IsInDangerousSurfaceFor", x, y, z, char, M.DANGER_RADIUS, 1)
        if not ok or r == nil then return nil end
        return r == 1 or r == true
    end,
    find = function(x, y, z, radius, char)
        local ok, vx, vy, vz = U.Osi("FindValidPosition", x, y, z, radius, char, 1)
        if ok and type(vx) == "number" then return vx, vy, vz end
        return nil
    end,
    teleport = function(char, x, y, z)
        U.Osi("TeleportToPosition", char, x, y, z, "", 0, 0, 0, 0, 1)   -- LeaveCombat 0, SnapToGround 1 (wzor: Detonator.TeleportTo)
    end,
    remove = function(char, status) U.Osi("RemoveStatus", char, status) end,
    apply = function(char, status, src) U.Osi("ApplyStatus", char, status, 6.0, 1, src or char) end,
    dist = function(a, b) return U.Distance(a, b) end,
    fx = function(x, y, z)   -- sposob B: oprawa w punkcie przeniesienia (zasob AT_VFX_Tele_Ribbon)
        if C.TELE_FX ~= nil then U.Osi("PlayEffectAtPosition", C.TELE_FX, x, y, z, 1.0) end   -- VERIFY: P2/P6 - zasob efektu w PlayEffectAtPosition
    end,
    chasm = function(obj) U.Osi("EnterChasmProcessed", obj, 1) end,
    pos = function(obj) return U.Position(obj) end,
    say = function(obj, status, delay)   -- wpis w dzienniku walki: status-napis na celu (odstep C.STAGGER_MS: gra laczy statusy z jednej klatki)
        local function show() U.Osi("ApplyStatus", obj, status, M.TXT_SEC, 1, obj) end
        if (delay or 0) > 0 and Events.After(delay, show) then return end
        show()
    end,   -- HDR :905 (wzor: Gustav Act1_FOR_BottomlessWell.txt:683)
}

local stats = {landed = 0, moved = 0, noSpot = 0, resisted = 0, undone = 0, chasm = 0, go = 0, foreign = 0, viaStatus = 0, said = 0}
local pendingLive = {}     -- guid zywego celu -> token AT_TELE_LIVE (zdjety przez Teleported albo RESIST; inaczej zapas po FALLBACK_MS)
local liveToken = 0
local last = {}       -- guid celu -> ostatni wynik (diagnostyka)
local recent = {}     -- guid celu -> czas naszego przeniesienia (siatka przepasci)
local pendingResist = {}   -- tryb c: guid -> czas AT_TELE_RESIST
local pendingMove = {}     -- tryb c: guid -> {t, ox, oy, oz}
local points = {}     -- tryb b: guid rzucajacego -> {x, y, z, t}
local mode = "a"
local base = nil      -- pola spella z danych (przy pierwszym ApplyMode)

function M.Stats()
    local o = {mode = mode}
    for k, v in pairs(stats) do o[k] = v end
    return o
end
function M.Mode() return mode end
function M.Last(g) return last[g] end

-- Wpis wyniku w dzienniku walki: key z M.TXT. io.say bywa nieobecne w atrapach testow (wtedy nic).
function M.Say(target, key, io, delay)
    io = io or M.IO
    local status = M.TXT[key]
    if status == nil or io.say == nil then return false end
    io.say(target, status, delay)
    stats.said = stats.said + 1
    return true
end

-- Bezpieczne ladowanie celu przeniesionego w (nx, ny, nz). Zwraca "ok" (nic nie trzeba), "moved", x, y, z (przesuniety) albo
-- "nospot" (miejsce niebezpieczne, brak bezpiecznego w DY_MAX: zostaje na miejscu z logiem).
function M.Land(target, nx, ny, nz, io)
    io = io or M.IO
    local danger = io.dangerous(nx, ny, nz, target)
    if danger ~= true then return "ok" end   -- false albo nil (brak odpowiedzi Osiris) = zostaw
    local vx, vy, vz = io.find(nx, ny, nz, M.SEARCH, target)
    if vx == nil or not M.Accept(vy, ny) then return "nospot" end
    io.teleport(target, vx, vy, vz)
    return "moved", vx, vy, vz
end

local function liveOff(g, io)
    if g ~= nil and U.HasStatus(g, M.LIVE) then (io or M.IO).remove(g, M.LIVE) end
end

-- Testy state: ustawienie sposobu bez zapisu do Ext.Stats i ModVars (zwraca poprzedni sposob).
function M.SetModeRaw(m)
    local old = mode
    if M.MODES[m] then mode = m end
    pendingResist, pendingMove = {}, {}
    return old
end

-- Sposob B: zapis punktu docelowego rzutu (UsingSpellAtPosition).
function M.NotePoint(caster, x, y, z, t)
    points[U.Guid(caster)] = {x = x, y = y, z = z, t = t or now()}
end

-- Zdarzenie Teleported naszego spella (arnosc 9). Zwraca wynik Land albo "undo"/"foreign".
function M.OnTeleported(target, cause, ox, oy, oz, nx, ny, nz, spell, io)
    io = io or M.IO
    local g = U.Guid(target)
    -- Nasz teleport: spell z zdarzenia albo cel ma znacznik z naszego rzutu (zdarzenie z gry moze nie niesc nazwy spella; VERIFY P1)
    if not (M.IsOurs(spell) or (g ~= nil and (pendingLive[g] ~= nil or U.HasStatus(g, M.LIVE)))) then
        stats.foreign = stats.foreign + 1
        return "foreign"
    end
    if g ~= nil then pendingLive[g] = nil end
    local t = now()
    if mode == "b" then
        Log.Warn("tele: Teleported w sposobie B (IgnoreTeleport nie zadzialal?), VERIFY P2", g)
    end
    if mode == "c" then
        pendingMove[g] = {t = t, ox = ox, oy = oy, oz = oz}
        local rt = pendingResist[g]
        if rt ~= nil and M.InWindow(rt, M.UNDO_MS, t) then
            pendingResist[g], pendingMove[g] = nil, nil
            io.teleport(target, ox, oy, oz)
            stats.undone = stats.undone + 1
            last[g] = {kind = "undo", to = {ox, oy, oz}}
            TC.Journal("tele_undo", g, {x = ox, y = oy, z = oz})
            M.Say(target, "undone", io, C.STAGGER_MS)
            Log.Info(("tele[c]: cofniecie wroga na stare miejsce %.2f %.2f %.2f"):format(ox, oy, oz), g)
            return "undo"
        end
        -- RESIST jeszcze nie dotarl (cofnie go StatusApplied(AT_TELE_RESIST)); do tego czasu normalne bezpieczne ladowanie,
        -- zeby sojusznik i wrog, ktory oblal, tez dostali FindValidPosition i siatke na przepasc (przeglad kodu 2026-12-11).
    end
    recent[g] = t
    return M.Finish(target, g, nx, ny, nz, io, {ox, oy, oz})
end

-- Wynik ladowania po przeniesieniu (wspolny dla Teleported i zapasu ze statusow): licznik, dziennik, wpis w dzienniku walki.
function M.Finish(target, g, nx, ny, nz, io, from)
    local res, vx, vy, vz = M.Land(target, nx, ny, nz, io)
    stats.landed = stats.landed + 1
    if res == "moved" then
        stats.moved = stats.moved + 1
        recent[g] = now()
        last[g] = {kind = "moved", from = {nx, ny, nz}, to = {vx, vy, vz}}
        TC.Journal("tele_moved", g, {x = vx, y = vy, z = vz, fromx = nx, fromy = ny, fromz = nz})
        M.Say(target, "safe", io)
        Log.Info(("tele: cel na niebezpiecznym gruncie, przesuniety do %.2f %.2f %.2f"):format(vx, vy, vz), g)
    elseif res == "nospot" then
        stats.noSpot = stats.noSpot + 1
        last[g] = {kind = "nospot", at = {nx, ny, nz}}
        TC.Journal("tele_nospot", g, {x = nx, y = ny, z = nz})
        M.Say(target, "nospot", io)
        Log.Warn("tele: brak bezpiecznego miejsca w " .. U.Num(M.SEARCH) .. " m (dy <= " .. U.Num(M.DY_MAX) .. ") - cel zostaje", g)
    else
        last[g] = {kind = "ok", at = {nx, ny, nz}}
        TC.Journal("tele_ok", g, {x = nx, y = ny, z = nz, from = from})
        M.Say(target, "moved", io)
    end
    liveOff(g, io)
    return res
end

-- AT_TELE_RESIST (wrog zdal rzut): dziennik, w sposobie C cofniecie, na koncu zdjecie znacznika. Zwraca "undo" albo "noted".
function M.OnResist(obj, io)
    io = io or M.IO
    local g = U.Guid(obj)
    stats.resisted = stats.resisted + 1
    pendingLive[g] = nil
    last[g] = {kind = "resist"}
    TC.Journal("tele_resist", g, {mode = mode})
    liveOff(g, io)
    local res = "noted"
    local t = now()
    if mode == "c" then
        pendingResist[g] = t
        local pm = pendingMove[g]
        if pm ~= nil and M.InWindow(pm.t, M.UNDO_MS, t) then
            pendingResist[g], pendingMove[g] = nil, nil
            io.teleport(obj, pm.ox, pm.oy, pm.oz)
            stats.undone = stats.undone + 1
            last[g] = {kind = "undo", to = {pm.ox, pm.oy, pm.oz}}
            TC.Journal("tele_undo", g, {x = pm.ox, y = pm.oy, z = pm.oz})
            Log.Info(("tele[c]: cofniecie wroga (RESIST po Teleported) na %.2f %.2f %.2f"):format(pm.ox, pm.oy, pm.oz), g)
            res = "undo"
        end
    end
    if res == "undo" then M.Say(obj, "undone", io, C.STAGGER_MS) else M.Say(obj, "resist", io) end
    Log.Info("tele: cel odparl przeniesienie (zdany rzut obronny)", g)
    io.remove(obj, M.RESIST)
    return res
end

-- Sposob B: AT_TELE_GO -> cel na zapisany punkt (po walidacji ladowania). Zwraca true/false, powod.
function M.Go(target, caster, io)
    io = io or M.IO
    local g, cg = U.Guid(target), U.Guid(caster)
    io.remove(target, M.GO)
    if mode ~= "b" then return false, "tryb " .. mode end
    local p = cg and points[cg]
    if p == nil or not M.InWindow(p.t, M.POINT_MS) then
        Log.Warn("tele[b]: brak punktu docelowego z UsingSpellAtPosition (VERIFY P2)", g)
        return false, "brak punktu"
    end
    local d = io.dist(target, caster)
    local x, y, z = p.x, p.y, p.z
    local vx, vy, vz = io.find(x, y, z, M.SEARCH, target)
    if vx == nil or not M.Accept(vy, y) then
        stats.noSpot = stats.noSpot + 1
        TC.Journal("tele_nospot", g, {x = x, y = y, z = z, mode = "b"})
        M.Say(target, "nospot", io)
        Log.Warn("tele[b]: brak bezpiecznego miejsca przy punkcie docelowym - cel zostaje", g)
        return false, "brak miejsca"
    end
    io.teleport(target, vx, vy, vz)
    recent[g] = now()
    stats.go = stats.go + 1
    last[g] = {kind = "go", to = {vx, vy, vz}, distCaster = d}
    TC.Journal("tele_go", g, {x = vx, y = vy, z = vz})
    M.Say(target, "moved", io)
    Log.Info(("tele[b]: przeniesiony przez Lua do %.2f %.2f %.2f"):format(vx, vy, vz), g)
    io.fx(vx, vy, vz)
    return true, "ok"
end

-- Zapas (P1): AT_TELE_LIVE przychodzi dla kazdego zywego celu naszego rzutu. Gdy w FALLBACK_MS nie przyszedl ani Teleported, ani RESIST,
-- wynik (ladowanie, licznik, wpis w dzienniku walki) bierzemy ze statusow i obecnej pozycji celu. Sposob B robi to w Go().
function M.NoteLive(g)
    if g == nil or mode == "b" then return nil end
    liveToken = liveToken + 1
    pendingLive[g] = liveToken
    return liveToken
end

function M.OnLive(obj, io)
    local token = M.NoteLive(U.Guid(obj))
    if token == nil then return false end
    return Events.After(M.FALLBACK_MS, function() M.Fallback(obj, token, io) end) and true or false
end

function M.Fallback(obj, token, io)
    io = io or M.IO
    local g = U.Guid(obj)
    if g == nil or pendingLive[g] ~= token then return "skip" end
    pendingLive[g] = nil
    stats.viaStatus = stats.viaStatus + 1
    local x, y, z = io.pos(obj)
    recent[g] = now()
    if x == nil then
        stats.landed = stats.landed + 1
        last[g] = {kind = "ok"}
        M.Say(obj, "moved", io)
        return "ok"
    end
    return M.Finish(obj, g, x, y, z, io, nil)
end

-- ---------------------------------------------------------------- zdarzenia
Events.On("Teleported", function(target, cause, ox, oy, oz, nx, ny, nz, spell)
    -- VERIFY: P1 - czy _Spell niesie nazwe spella; test 2026-12-11: przy rzutach z gry liczniki nie rosly (zdarzenie nie dotarlo albo spell inny).
    -- Teraz: nasz = nazwa spella ALBO znacznik AT_TELE_LIVE na celu (OnTeleported), a bez zdarzenia dziala zapas ze statusow (OnLive).
    if Log.Enabled() then Log.Info("probe tele: Teleported", U.Guid(target), "spell", tostring(spell), "z", ox, oy, oz, "na", nx, ny, nz, "t", now()) end
    M.OnTeleported(target, cause, ox, oy, oz, nx, ny, nz, spell)
end)

Events.OnStatus("StatusApplied", {M.LIVE, M.RESIST, M.GO}, function(obj, status, causee)
    status = tostring(status)
    local g = U.Guid(obj)
    if Log.Enabled() then Log.Info("probe tele: StatusApplied", status, g, "t", now()) end
    if status == M.LIVE then
        M.OnLive(obj)
        Events.After(M.LIVE_CLEAN_MS, function() liveOff(g) end)
    elseif status == M.RESIST then
        M.OnResist(obj)
    elseif status == M.GO then
        M.Go(obj, causee)
    end
end)

-- Siatka przepasci (HDR :1236): cel przeniesiony przez nas w ostatnich CHASM_MS i wpadajacy do przepasci wraca na pozycje zapasowa.
-- VERIFY: P5 - czy listener SE zdazy przed smiercia w przepasci (EnterChasmProcessed(obj, 1) wzorem Act1_FOR_BottomlessWell.txt:683).
function M.OnChasm(obj, fx, fy, fz, io)
    io = io or M.IO
    local g = U.Guid(obj)
    if not M.ChasmWindow(recent[g]) then return false end
    stats.chasm = stats.chasm + 1
    io.chasm(obj)
    io.teleport(obj, fx, fy, fz)
    last[g] = {kind = "chasm", back = {fx, fy, fz}}
    TC.Journal("tele_chasm", g, {x = fx, y = fy, z = fz})
    M.Say(obj, "chasm", io)
    Log.Warn(("tele: cel przeniesiony wpadl do przepasci, wraca na %.2f %.2f %.2f"):format(fx, fy, fz), g)
    return true
end

Events.On("EnteredChasm", function(obj, cause, chasm, fx, fy, fz) M.OnChasm(obj, fx, fy, fz) end)

-- Wskrzeszony (Teleportation_Resurrection-podobne funktory): tylko dziennik (zasoby i akcje odbieraja dane, VERIFY P3).
Events.On("Resurrected", function(char)
    local g = U.Guid(char)
    if not M.ChasmWindow(recent[g]) then return end
    TC.Journal("tele_resurrected", g, {})
    if Log.Enabled() then Log.Info("probe tele: Resurrected", g, "t", now()) end
end)

-- Sposob B i diagnostyka P1/P2: punkt docelowy rzutu.
Events.On("UsingSpellAtPosition", function(caster, x, y, z, spell)
    if not M.IsOurs(spell) then return end
    M.NotePoint(caster, x, y, z)
    if Log.Enabled() then Log.Info("probe tele: UsingSpellAtPosition", U.Guid(caster), x, y, z, "t", now()) end
end)

Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if not M.IsOurs(spell) then return end
    if Log.Enabled() then
        local amount = U.GetResource(caster)
        Log.Info("probe tele: UsingSpellOnTarget", U.Guid(caster), "->", U.Guid(target), "wrog", tostring(U.IsEnemy(caster, target)),
            "Triki", tostring(amount), "tryb", mode, "t", now())
    end
end)

Events.On("CastedSpell", function(caster, spell)
    if not M.IsOurs(spell) then return end
    if Log.Enabled() then
        local amount = U.GetResource(caster)
        Log.Info("probe tele: CastedSpell", U.Guid(caster), "Triki po", tostring(amount), "tryb", mode, "t", now())
    end
end)

-- ---------------------------------------------------------------- przelacznik sposobow (P1/P2) i ST
local function statOf()
    local ok, st = pcall(Ext.Stats.Get, M.SPELL)
    if ok then return st end
    return nil
end

local function captureBase(st)
    if base ~= nil then return true end
    local ok, b = pcall(function()
        return {SpellFlags = M.FlagList(st.SpellFlags), IgnoreTeleport = st.IgnoreTeleport,
                OriginTargetConditions = st.OriginTargetConditions, OriginSpellRoll = st.OriginSpellRoll}
    end)
    if not ok then return false, "odczyt pol spella: " .. tostring(b) end
    if not M.LooksOriginal(b) then
        local r, okr = M.RebuildBase(b)
        if not okr then return false, "pola spella wygladaja na zmienione i nie da sie odtworzyc bazy (zrestartuj gre)" end
        Log.Warn("tele: pola spella zmienione (wczytanie bez restartu gry?), baza sposobu A odtworzona z biezacych pol")
        b = r
    end
    base = b
    return true
end

-- Ustawia sposob w pamieci (Ext.Stats): zwraca true albo false, powod. Zapis do danych na dysku nie nastepuje.
function M.ApplyMode(m)
    if not M.MODES[m] then return false, "nieznany tryb " .. tostring(m) .. " (a|b|c|off)" end
    local st = statOf()
    if st == nil then return false, "brak wpisu " .. M.SPELL .. " w Ext.Stats" end
    local ok, why = captureBase(st)
    if not ok then return false, why end
    local d = M.Derive(m, base)
    local okw, err = pcall(function()
        st.SpellFlags = d.SpellFlags
        st.IgnoreTeleport = d.IgnoreTeleport
        st.OriginTargetConditions = d.OriginTargetConditions
        if st.Sync then st:Sync() end
    end)
    if not okw then return false, "zapis pol spella nie dziala (VERIFY P1/P2): " .. tostring(err) end
    mode = m
    pendingResist, pendingMove = {}, {}
    U.PVSet(M.MODE_KEY, m)
    TC.Journal("tele_mode", nil, {mode = m})
    return true
end

-- Zmiana ST testowa (P1): dc = liczba albo "reset". Tylko w pamieci.
function M.ApplyDC(dc)
    local st = statOf()
    if st == nil then return false, "brak wpisu " .. M.SPELL end
    local ok, why = captureBase(st)
    if not ok then return false, why end
    local roll = (dc == "reset") and base.OriginSpellRoll or M.WithDC(base.OriginSpellRoll, dc)
    if roll == nil then return false, "nie umiem zmienic ST w: " .. tostring(base.OriginSpellRoll) end
    local okw, err = pcall(function()
        st.OriginSpellRoll = roll
        if st.Sync then st:Sync() end
    end)
    if not okw then return false, "zapis OriginSpellRoll nie dziala (VERIFY P1): " .. tostring(err) end
    return true, roll
end

-- Po wczytaniu save'a: nadaj zapamietany sposob (domyslnie a = bez zmian).
Events.On("LevelGameplayStarted", function()
    local m = U.PVGet(M.MODE_KEY, "a")
    if m ~= "a" and M.MODES[m] then
        local ok, why = M.ApplyMode(m)
        Log.Info("tele: przywrocenie sposobu " .. m, ok and "ok" or why)
    end
end)

-- ---------------------------------------------------------------- konsola: !at_tele [status | give | remove | mode a|b|c|off | dc <n>|reset | spot | big <guid> | big off <guid>]
Events.Command("at_tele", function(sub, arg, arg2)
    local char = U.Host()
    sub = sub or "status"
    if char == nil then return Log.Warn("tele: brak postaci gospodarza") end
    if sub == "give" then
        local ok = U.Osi("AddSpell", char, M.SPELL, 0, 1)   -- VERIFY: jak Tests/Probe.lua (AddSpell dziala w grze)
        return Log.Info("tele: nadano " .. M.SPELL .. " postaci gospodarza", ok and "ok" or "NIEUDANE")
    elseif sub == "remove" then
        local ok = U.Osi("RemoveSpell", char, M.SPELL, 1)
        return Log.Info("tele: zdjeto " .. M.SPELL, ok and "ok" or "NIEUDANE")
    elseif sub == "mode" then
        local ok, why = M.ApplyMode(arg)
        return Log.Info("tele: sposob " .. tostring(arg), ok and "ustawiony" or ("BLAD: " .. tostring(why)))
    elseif sub == "dc" then
        local ok, why = M.ApplyDC(arg)
        return Log.Info("tele: ST " .. tostring(arg), ok and ("ustawione: " .. tostring(why)) or ("BLAD: " .. tostring(why)))
    elseif sub == "spot" then
        -- P5: czy pozycja gospodarza jest na niebezpiecznym gruncie i co zwraca FindValidPosition (avoid = 1)
        local x, y, z = U.Position(char)
        if x == nil then return Log.Warn("tele: brak pozycji") end
        local danger = M.IO.dangerous(x, y, z, char)
        local vx, vy, vz = M.IO.find(x, y, z, M.SEARCH, char)
        return Log.Info("probe tele: spot", "pozycja", x, y, z, "niebezpieczny", tostring(danger), "FindValidPosition", vx, vy, vz,
            "dy", vy and U.Num(math.abs(vy - y)) or "-", "akceptowalny", tostring(M.Accept(vy, y)))
    elseif sub == "big" then
        -- P4: ENLARGE (vanilla, Duzy) na wskazanym celu; "big off <guid>" zdejmuje
        local off = (arg == "off")
        local target = off and arg2 or arg
        if target == nil then return Log.Warn("tele: !at_tele big <guid celu> | big off <guid celu>") end
        if off then U.Osi("RemoveStatus", target, "ENLARGE") else U.Osi("ApplyStatus", target, "ENLARGE", 30.0, 1, char) end
        return Log.Info("probe tele: ENLARGE " .. (off and "zdjety" or "nalozony"), target)
    end
    Log.Info("tele: status", "sposob", mode, "spell u gospodarza", tostring(U.HasSpell(char, M.SPELL)),
        "ST bazowe", M.DC_BASE, "promien", M.AREA, "koszt Trikow", R.balance.COST_TELEPORTING, "w walce", tostring(U.InCombat(char)))
    Log.Info("tele: liczniki", M.Stats())
    Log.Info("tele: ostatni wynik", last[U.Guid(char)] or "brak")
end)

return M
