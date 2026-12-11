-- OWNS: SplitCarry
-- OWNS: SplitSurcharge
-- OWNS: SplitHopDamage
-- Splitting Shot (koncept v5 pkt 3, 5, 6; migracja 3, wariant A: skok w danych NIE zadaje obrazen ani nie naklada efektow).
-- Dane = UI + lot lancucha + hook zdarzen. Logika tutaj:
--   AT_Split          strzal startowy (akcja + 1 Trick, obrazenia w danych, Moc: zdarzenie AT_MOC_EV -> Power.lua, IsAttack). Po trafieniu spawnuje
--                     AT_Split_Hop, jesli strzelca stac na doplate celu 2 (HasActionResource w danych = blokada kosztu).
--   AT_Split_Hop      skok na cel 2 (nazwa sprzed migracji, zostaje dla list Ace / save'a), AT_Split_Hop3/4/5 = cele 3/4/5.
--                     Skok = tylko pocisk z prawdziwym rzutem silnika (SpellRoll Attack, bez IsAttack jak vanilla Ricochet)
--                     i spawn nastepnego. SpellSuccess skoku wykonuje sie takze przy PUDLE (AT_ProbeLog, runda 2), wiec
--                     obrazen z danych nie ma, a spawn bramkuje AT_SPLIT_STOP (nalozony przez hook na strzelca przy pudle).
--   AT_Split_Track    ukryta pasywka OnAttack (hak): trafienie / pudlo / krytyk kazdego pocisku lancucha
--                     -> AT_SPLIT_EV_HIT / _MISS / _CRIT (czas 0) na cel; HIT i CRIT sa rozlaczne (krytyk = tylko CRIT).
--                     Przy pudle dodatkowo AT_SPLIT_STOP na strzelcu. To jedyne zrodlo zdarzen skokow (UsingSpellOnTarget
--                     nie odpala dla SpawnExtraProjectiles, raport 21:59).
-- Lua (ten plik), po zdarzeniu trafienia skoku (SAW_HIT / SAW_CRIT), w tej kolejnosci:
--   SplitHopDamage  obrazenia skoku: ukryty status AT_SPLIT_DMG (AT_SPLIT_DMG_CRIT przy krytyku) nakladany Osi.ApplyStatus ze
--                   zrodlem = strzelec; OnApplyFunctors = DealDamage(max(1,1d8-2+Zr+AT_SkillBonus), Piercing) (v4: stala kosc). Wzorzec
--                   z gry: Trick Shot (AT_TRICKSHOT_DMG_I, DealDamage(1d6) w OnApplyFunctors statusu nakladanego z Lua, w dzienniku
--                   walki, na wroga); vanilla BARBED_ARROW_DAMAGE (Gustav Status_BOOST.txt:1781). Opcja B (hook w danych):
--                   INTEGRACJA.md; przelacznik M.DMG_MODE = "off" + patch danych.
--                   + Moc POLOWA przez Mechanics/Power.lua (M.Apply "half": pasywka AT_Moc i MOJ debuff na celu PRZED debuffami skoku).
--   SplitCarry      przeniesienie 1 debuffa z 1. celu (priorytet z rejestru: split_priorytet) na kazdy trafiony skok, przez
--                   DebuffRoll.RollAndApply (k20 od 10 bez ulatwienia + kubek, PO obrazeniach; audyt B6). Bazowe Okulawienie usuniete z klasy (2026-12-04),
--                   wiec 1. cel i skoki bez debuffu do przeniesienia nie rzucaja.
--   SplitSurcharge  doplaty za trafione skoki (cel 2 +1, cel 3 +2, cel 4 +2, cel 5 0) pobierane PO lancuchu (U.SetResource;
--                   Tarcza liczy spadek zasobu sama). Blokada "nie stac = stop" jest w danych (progi 1/3/5 = suma doplat),
--                   dlatego pobranie jest odroczone do konca lancucha: progi w danych widza zasob bez niepobranych doplat.
--   + punkty zaczepienia: drabinka (krytyk 1. celu), Showman (Splitting liczy sie raz), koniec lancucha.
-- Cel skoku wybiera silnik (decyzja autora P1), krytyki skokow zostaja (P2). Pudlo = brak obrazen i efektow + koniec lancucha:
-- strzal w locie po pudle (spawn z danych idzie o jeden skok za pozno) jest ignorowany (licznik stray).
-- Stan lancucha tylko w pamieci (trwa < 3 s); nic w ModVars. Zero Osi.* przy ladowaniu pliku.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}

-- ---------------------------------------------------------------- tabela (z rejestru)
-- Doplaty i promien skoku pochodza z tools/balans.json (SPLIT_HOP_COSTS, SPLIT_HOP_RADIUS) przez R.balance (Core/Registry.lua);
-- w Lua nie ma literalow. Brak kluczy = blad przy ladowaniu (glosny) zamiast cichych zer; pilnuje check_mod (progi
-- HasActionResource w danych).
M.SPELL = "AT_Split"
local BAL = R.balance
if type(BAL) ~= "table" or type(BAL.SPLIT_HOP_COSTS) ~= "table" or type(BAL.SPLIT_HOP_RADIUS) ~= "number" then
    error("Splitting: brak SPLIT_HOP_COSTS / SPLIT_HOP_RADIUS w R.balance (Core/Registry.lua; zrodlo tools/balans.json, uruchom gen_registry.py)", 0)
end
M.COSTS = {}                      -- doplata za trafiony cel k (cel 1 = strzal startowy, 0). Suma 0/1/3/5/5.
for i, v in ipairs(BAL.SPLIT_HOP_COSTS) do M.COSTS[i] = tonumber(v) or 0 end
M.MAX_TARGETS = #M.COSTS          -- 5
M.HOP_RADIUS = BAL.SPLIT_HOP_RADIUS -- = TargetRadius skokow w danych (diagnostyka zatrzymania lancucha)
M.EV = {["AT_SPLIT_EV_HIT"] = "hit", ["AT_SPLIT_EV_MISS"] = "miss", ["AT_SPLIT_EV_CRIT"] = "crit"}
M.VISITED = "AT_SPLIT_VISITED"    -- znacznik "trafiony w tym lancuchu" (SpellProperties), zdejmowany na koncu lancucha
M.STOP = "AT_SPLIT_STOP"          -- nakladany przez hook na strzelca przy pudle; bramka spawnu w danych; zdejmowany tu
M.CLOSE_MS = 1500                 -- cisza po ostatnim zdarzeniu = koniec lancucha (skoki co ok. 100-250 ms, AT_ProbeLog)
M.START_MS = 6000                 -- UsingSpell bez zadnego trafienia (anulowany rzut) - zamkniecie
M.STRAY_MS = 800                  -- po wczesnym zamknieciu (pudlo / 5 celow) zdarzenia z pocisku w locie sa ignorowane

-- Obrazenia skoku (wariant A). "status" = ukryty status z OnApplyFunctors (domyslnie), "off" = obrazenia robi hook w danych
-- (opcja B, INTEGRACJA.md) - Lua nie nie naklada nic. Typ obrazen = typ broni (MainRangedWeaponDamageType).
M.DMG_MODE = "status"
M.DMG_STATUS = "AT_SPLIT_DMG"
M.DMG_STATUS_CRIT = "AT_SPLIT_DMG_CRIT"
-- Moc polowa na skokach: "power" = Mechanics/Power.lua (M.Apply), "off" = bez Mocy na skokach (diagnostyka).
M.MOC_MODE = "power"
M.STATUS_SEC = 0.0                -- czas statusu obrazen (0 = tylko OnApplyFunctors; jak DebuffRoll M.SHOW_SEC)

M.DIAG_STOP = false               -- review S7: domyslnie wylaczone (skan wszystkich encji); !at_split diag on. Po lancuchu: wrogowie w zasiegu ostatniego celu (diagnoza przerywania lancucha)
M.SHOWMAN_GROUP = "SPLIT"         -- R.spells.AT_Split.grupa_showmana; skoki (wewnetrzny) nie buduja Show


-- ---------------------------------------------------------------- funkcje czyste (testy state bez gry)
function M.HopCost(i) return M.COSTS[i] or 0 end

-- Suma doplat za cele 2..n (n = liczba trafionych celow lancucha).
function M.CumCost(n)
    local s = 0
    for i = 2, math.min(n or 0, M.MAX_TARGETS) do s = s + M.HopCost(i) end
    return s
end

-- Progi w danych: spawn skoku na cel k+1 wymaga AT_Tricks >= CumCost(k+1) (pobranie odroczone).
-- Zwraca liste {cel = k+1, prog} dla k = 1..MAX-1. Cel 5 ma doplate 0, wiec jego prog = prog celu 4 (spawn bez warunku).
function M.Gates()
    local out = {}
    for k = 1, M.MAX_TARGETS - 1 do out[#out + 1] = {target = k + 1, need = M.CumCost(k + 1)} end
    return out
end

-- Czy po n trafionych celach (wszystkie trafione, bo pudlo przerywa) stac na skok na cel n+1.
-- tricks = zasob BEZ niepobranych doplat lancucha (tak widza go progi w danych). Zwraca ok, powod.
function M.CanContinue(n, tricks)
    if n >= M.MAX_TARGETS then return false, "max" end
    if (tonumber(tricks) or 0) < M.CumCost(n + 1) then return false, "no_tricks" end
    return true, nil
end

-- Ile celow trafi lancuch przy samych trafieniach i braku limitu celow w zasiegu (pomoc do testow i opisu).
function M.MaxTargetsFor(tricks)
    local n = 1
    while M.CanContinue(n, tricks) do n = n + 1 end
    return n
end

-- Diagnostyka zatrzymania lancucha (silnik wybiera cel sam, wiec to NIE jest regula): wrogowie nietrafieni w lancuchu w promieniu
-- od ostatniego celu + liczba juz trafionych wrogow w tym promieniu (hipoteza "silnik losuje takze juz trafionych").
-- prev = {x, y, z}; cands = lista {g, x, y, z, enemy = bool, dead = bool}; visited = zbior g -> true.
-- Zwraca left = lista {g, d} posortowana po dystansie (remis: g), visitedIn = liczba trafionych w promieniu.
function M.Remaining(prev, cands, visited, radius)
    local left, visitedIn = {}, 0
    if prev == nil then return left, visitedIn end
    radius = radius or M.HOP_RADIUS
    for _, c in ipairs(cands or {}) do
        if c.x then
            local d = math.sqrt((c.x - prev[1]) ^ 2 + (c.y - prev[2]) ^ 2 + (c.z - prev[3]) ^ 2)
            if d <= radius and d > 0.001 then
                if (visited or {})[c.g] then visitedIn = visitedIn + 1
                elseif c.enemy and not c.dead then left[#left + 1] = {g = c.g, d = d} end
            end
        end
    end
    table.sort(left, function(a, b) if a.d ~= b.d then return a.d < b.d end return tostring(a.g) < tostring(b.g) end)
    return left, visitedIn
end

-- Czy cel ma dowolny poziom rodziny (rejestr: poziomy).
local function hasFam(f, hasFn)
    for _, s in ipairs(f.poziomy or {}) do if hasFn(s) then return true end end
    return false
end

-- Rodzina debuffa do przeniesienia z 1. celu: pierwsza wg split_priorytet (1 = najwyzszy), ktora cel ma (dowolny poziom).
-- fams = R.debuffFamilies; hasFn(statusName) -> bool. Rodzina bez split_priorytet nie jest przenoszona.
function M.CarryFamily(fams, hasFn)
    local list = {}
    for _, f in ipairs(fams or {}) do if f.split_priorytet then list[#list + 1] = f end end
    table.sort(list, function(a, b) return a.split_priorytet < b.split_priorytet end)
    for _, f in ipairs(list) do
        if hasFam(f, hasFn) then return f.id end
    end
    return nil
end

-- Czy cel ma ktorykolwiek MOJ debuff (Moc: "przeciw celowi z twoim debuffem"). fams = R.debuffFamilies, hasFn(status) -> bool.
function M.HasAnyOfMine(fams, hasFn)
    for _, f in ipairs(fams or {}) do
        if hasFam(f, hasFn) then return true end
    end
    return false
end

-- Pakiet rzutu k20 dla trafionego celu: skok = przeniesiony debuff (jesli jest); cel 1 i skok bez przeniesienia = pusty (bez rzutu).
function M.PackFor(index, carryId)
    if index > 1 and carryId then return {carryId} end
    return {}
end

-- Statusy obrazen skoku po trafieniu (crit = krytyk skoku). Pusta lista przy DMG_MODE "off". Moc: osobno (Power.lua).
function M.HopStatuses(crit)
    local out = {}
    if M.DMG_MODE == "status" then out[#out + 1] = crit and M.DMG_STATUS_CRIT or M.DMG_STATUS end
    return out
end

-- ---------------------------------------------------------------- lancuch (reduktor bez I/O)
-- ch = {id, caster, target1, t0, tLast, order = {g...}, idx = {g -> i}, outcome = {i -> "hit"|"miss"},
--       crit = {i -> true}, inferred = {i -> true}, due, hits, carry, closed, reason}
-- env = {carryOf = fn(target1) -> id|nil}. Akcje: lista tabel {op = ...}:
--   {op="hit", index, target, crit, ids}   trafienie: skok (index >= 2) dostaje obrazenia + Moc, kazdy cel rzut k20 (DebuffRoll)
--   {op="ladder", target}                  krytyk 1. celu
--   {op="latecrit", index, target}         krytyk skoku po wczesniejszym HIT tego samego celu (dane nie rozlaczaja HIT/CRIT)
--   {op="anomaly", what, index, target}    zdarzenie sprzeczne z modelem (diagnostyka)
--   {op="stray", what, target}             zdarzenie po zamknieciu lancucha (pocisk w locie po pudle): ignorowane
--   {op="close", reason}                   koniec lancucha znany od razu (pudlo, 5 celow)
function M.NewChain(caster, target1, t, id)
    return {id = id or 0, caster = caster, target1 = target1, t0 = t or 0, tLast = t or 0, order = {}, idx = {},
        outcome = {}, crit = {}, inferred = {}, due = 0, hits = 0, carry = nil, closed = false, reason = nil,
        events = 0}
end

local function carryOf(ch, env)
    if ch.carry == nil then
        local c = env and env.carryOf and env.carryOf(ch.target1) or nil
        ch.carry = c or false
    end
    return ch.carry or nil
end

local function resolveHit(ch, i, env, acts, inferred, crit)
    ch.outcome[i] = "hit"
    ch.hits = ch.hits + 1
    if inferred then ch.inferred[i] = true end
    if crit then ch.crit[i] = true end
    if i >= 2 then ch.due = ch.due + M.HopCost(i) end
    local target = ch.order[i]
    acts[#acts + 1] = {op = "hit", index = i, target = target, crit = crit == true,
        ids = M.PackFor(i, i > 1 and carryOf(ch, env) or nil)}
    if crit and i == 1 then acts[#acts + 1] = {op = "ladder", target = target} end
    if i >= M.MAX_TARGETS then acts[#acts + 1] = {op = "close", reason = "max"} end
end

-- Nowy indeks w lancuchu. Poprzedni cel bez zdarzenia: lancuch poszedl dalej, wiec go trafil (zdarzenie zgubione).
local function register(ch, target, env, acts)
    if #ch.order >= M.MAX_TARGETS then
        acts[#acts + 1] = {op = "anomaly", what = "ponad 5 celow", target = target}
        return nil
    end
    local prev = #ch.order
    if prev >= 1 and ch.outcome[prev] == nil then resolveHit(ch, prev, env, acts, true, false) end
    local i = prev + 1
    ch.order[i], ch.idx[target] = target, i
    return i
end

-- kind: "hit" | "miss" | "crit". Zwraca liste akcji.
function M.OnEvent(ch, kind, target, t, env)
    local acts = {}
    if ch.closed then
        acts[#acts + 1] = {op = "stray", what = tostring(kind), target = target}
        return acts
    end
    ch.events = ch.events + 1
    ch.tLast = t or ch.tLast
    local i = ch.idx[target]
    if i == nil then
        -- pierwsze zdarzenie na innym celu niz 1. cel z UsingSpellOnTarget: 1. cel trafiony (bez zdarzenia)
        if #ch.order == 0 and ch.target1 ~= nil and target ~= ch.target1 then
            ch.order[1], ch.idx[ch.target1] = ch.target1, 1
        end
        if ch.target1 == nil then ch.target1 = target end
        i = register(ch, target, env, acts)
        if i == nil then return acts end
    end
    if kind == "miss" then
        if ch.outcome[i] == "hit" then
            acts[#acts + 1] = {op = "anomaly", what = "pudlo po trafieniu", index = i, target = target}
        elseif ch.outcome[i] == nil then
            ch.outcome[i] = "miss"
            acts[#acts + 1] = {op = "close", reason = (i == 1) and "first_miss" or "miss"}
        end
        return acts
    end
    -- hit / crit. Krytyk = osobne zdarzenie (HIT nie przychodzi); stare dane: HIT, potem CRIT (late crit)
    if ch.outcome[i] == nil then
        resolveHit(ch, i, env, acts, false, kind == "crit")
    elseif ch.outcome[i] == "miss" then
        acts[#acts + 1] = {op = "anomaly", what = "trafienie po pudle", index = i, target = target}
    elseif kind == "crit" and not ch.crit[i] then
        ch.crit[i] = true
        if i == 1 then acts[#acts + 1] = {op = "ladder", target = target}
        else acts[#acts + 1] = {op = "latecrit", index = i, target = target} end
    end
    return acts
end

-- Powod konca (gdy nie znany z pudla / 5 celow): tricks = zasob przed pobraniem doplat, remaining = liczba nietrafionych wrogow
-- w zasiegu ostatniego celu (nil = nie wiadomo).
function M.StopReason(ch, tricks, remaining)
    if #ch.order == 0 then return "no_event" end
    if ch.outcome[1] == "miss" then return "first_miss" end
    if ch.outcome[#ch.order] == "miss" then return "miss" end
    if ch.hits >= M.MAX_TARGETS then return "max" end
    local ok, why = M.CanContinue(ch.hits, tricks)
    if not ok then return why end
    if remaining == 0 then return "no_target" end
    if remaining ~= nil and remaining > 0 then return "engine" end   -- silnik nie skoczyl mimo celu (zasieg / linia strzalu / losowanie)
    return "stopped"
end

-- Zamkniecie lancucha (bez akcji: obrazenia i rzuty poszly przy zdarzeniach). Zwraca pusta liste (API zgodne z v1).
function M.Finish(ch, reason, env)
    if ch.closed then return {} end
    ch.closed = true
    ch.reason = reason or ch.reason or "stopped"
    return {}
end

-- ---------------------------------------------------------------- gra
local FAMS = R.debuffFamilies or {}

-- DebuffRoll (migracja 2) - kontrakt w INTEGRACJA.md. Ext.Require dziala TYLKO przy ladowaniu plikow (test 2026-11-28:
-- leniwe pcall(Ext.Require) w trakcie gry zawodzilo i Splitting nie nakladal debuffow), wiec modul pobieramy tutaj.
local DR_LOADED = Ext.Require("Mechanics/DebuffRoll.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local DR, drTried = nil, false
function M.SetDebuffRoll(mod) DR, drTried = mod, true end   -- testy (atrapa)
M.CARRY_DC = R.balance.K20_SPLIT_CARRY_DC   -- balans.json; k20 przeniesienia debuffu na skok (audyt B6)
local function getDR()
    if not drTried then
        drTried = true
        local m = DR_LOADED
        if type(m) == "table" and type(m.RollAndApply) == "function" then DR = m
        else Log.Error("split: brak Mechanics/DebuffRoll.lua (RollAndApply) - debuffy Splittinga NIE beda nakladane") end
    end
    return DR
end
M.GetDebuffRoll = getDR

local chains = {}     -- uuid strzelca -> lancuch (tylko pamiec)
local last = {}       -- uuid strzelca -> podsumowanie ostatniego lancucha (testy, !at_split)
local recent = {}     -- uuid strzelca -> {t, reason}: wczesne zamkniecie (pudlo / 5 celow), do ignorowania pociskow w locie
local seq = 0
local stats = {chains = 0, hits = 0, hops = 0, charged = 0, debt = 0, misses = 0, hopCrit = 0, firstCrit = 0,
    anomaly = 0, stray = 0, lateCrit = 0, inferred = 0, noDR = 0, rolls = 0, noResource = 0, implicit = 0,
    dmgApplied = 0, mocApplied = 0, dmgFailed = 0, dead = 0}

function M.Stats()
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    return out
end
function M.Last(char) return last[U.Guid(char)] end
function M.Open(char) return chains[U.Guid(char)] end

local function now() return Ext.Utils.MonotonicTime() end

-- Moj status na celu: jedno miejsce definicji w DebuffRoll.HasMine (audyt D1; bez zrodla, decyzja autora 2026-12-04).
local function hasMine(target, caster, status)
    return DR_LOADED.HasMine(target, caster, status) == true
end

local function envFor(caster)
    return {
        carryOf = function(t1)
            if t1 == nil then return nil end
            return M.CarryFamily(FAMS, function(s) return hasMine(t1, caster, s) end)
        end,
    }
end

-- Wrogowie w promieniu od encji. VERIFY: Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter") (lista encji),
-- entity.Uuid.EntityUuid. nil = API niedostepne (wtedy brak diagnostyki zatrzymania lancucha).
function M.NearbyEnemies(caster, center, radius)
    local cx, cy, cz = U.Position(center)
    if cx == nil then return nil end
    local ok, list = pcall(function() return Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter") end)
    if not ok or type(list) ~= "table" then return nil end
    local out, me = {}, U.Guid(caster)
    for _, e in pairs(list) do
        local okg, g = pcall(function() return e.Uuid.EntityUuid end)
        if okg and g and g ~= me then
            local x, y, z = U.Position(g)
            if x and math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2 + (z - cz) ^ 2) <= radius then
                -- VERIFY: Osi.IsDead(obj) -> 1/0 (Gustav Act1_GOB_SpiderNest.txt:48)
                local okd, dead = U.Osi("IsDead", g)
                out[#out + 1] = {g = g, x = x, y = y, z = z, enemy = U.IsEnemy(caster, g) == true, dead = okd and U.Truthy(dead)}
            end
        end
    end
    return out
end

-- Przeniesienie debuffu na skok (SplitCarry): DebuffRoll.RollAndApply(caster, target, ids, opts) -> decyzja {apply, roll, dead}.
-- Rzut k20 od M.CARRY_DC bez ulatwienia (audyt B6, decyzja autora 2026-12-04: jak Salwa i Przebicie; wczesniej 2xk20 od 7).
local function rollDebuffs(ch, a)
    local dr = getDR()
    if dr == nil then stats.noDR = stats.noDR + 1 return {skipped = "noDR"} end
    if a.ids == nil or #a.ids == 0 then return {skipped = "empty"} end
    stats.rolls = stats.rolls + 1
    local why = ("split#%d"):format(a.index)
    local ok, r1 = pcall(dr.RollAndApply, ch.caster, a.target, a.ids, {why = why, dc = M.CARRY_DC, advantage = false})
    if ok and type(r1) == "table" then return {ok = r1.roll and r1.roll.ok, apply = r1.apply, rolled = r1.rolled, dead = r1.dead} end
    Log.Error("split: DebuffRoll.RollAndApply blad:", tostring(r1))
    return {error = tostring(r1)}
end
M.RollDebuffs = rollDebuffs   -- testy state (audyt B6)

-- Obrazenia i Moc skoku (SplitHopDamage). Moc (Power.Apply) sprawdza "moj debuff" PRZED rzutem k20 skoku (debuffy skoku pozniej).
-- P4 (2026-12-08): plan obrazen skoku (czyste, testy state). Martwy cel = bez statusow obrazen i bez Mocy (zamierzone:
-- Moc nie idzie na trupa, takze przy krytyku). Wzorzec: DebuffRoll.lua:311-315 (isDead) i Volley.lua:163-167.
function M.HopDamagePlan(dead, crit)
    if dead then return {dead = true, statuses = {}} end
    return {dead = false, statuses = M.HopStatuses(crit)}
end

-- VERIFY: Osi.IsDead(obj) -> 1/0 (Osiris IsDead(_Char, 0|1), Gustav Act1_GOB_SpiderNest.txt:48). Brak odczytu = zywy.
local function isDead(obj)
    local ok, v = U.Osi("IsDead", obj)
    return ok and U.Truthy(v)
end

local function hopDamage(ch, a)
    -- P4: sprawdzenie zycia na wejsciu - nic nie idzie na cel zabity w trakcie lancucha (np. po pierwszym tiku).
    local plan = M.HopDamagePlan(isDead(a.target), a.crit)
    if plan.dead then
        stats.dead = stats.dead + 1
        Log.Info(("split: skok %d na martwy cel %s - bez obrazen i Mocy"):format(tonumber(a.index) or 0, tostring(a.target)))
        return {statuses = {}, moc = false, crit = a.crit, dead = true}
    end
    local applied = {}
    for _, st in ipairs(plan.statuses) do
        -- Osi.ApplyStatus(obj, status, durationSec, force, source): zrodlo = strzelec (obrazenia przypisane strzelcowi)
        local ok = U.Osi("ApplyStatus", a.target, st, M.STATUS_SEC, 1, ch.caster)
        if ok then
            applied[#applied + 1] = st
            stats.dmgApplied = stats.dmgApplied + 1
        else
            stats.dmgFailed = stats.dmgFailed + 1
            Log.Warn("split: ApplyStatus", st, "na", tostring(a.target), "nieudane")
        end
    end
    local moc = nil
    if M.MOC_MODE == "power" and type(Power) == "table" and Power.Apply then
        moc = Power.Apply(ch.caster, a.target, "half", ("split#%d"):format(a.index))
        if moc then stats.mocApplied = stats.mocApplied + 1 end
    end
    return {statuses = applied, moc = moc ~= nil, crit = a.crit}
end

local finalize   -- forward

local function run(ch, acts)
    for _, a in ipairs(acts) do
        if a.op == "hit" then
            stats.hits = stats.hits + 1
            if ch.inferred[a.index] then stats.inferred = stats.inferred + 1 end
            local rec = {index = a.index, target = a.target, ids = a.ids, crit = a.crit}
            if a.index >= 2 then
                stats.hops = stats.hops + 1
                if a.crit then stats.hopCrit = stats.hopCrit + 1 end
                rec.damage = hopDamage(ch, a)
            end
            rec.result = rollDebuffs(ch, a)   -- po obrazeniach: DebuffRoll sam pomija martwy cel (P6)
            ch.rolls = ch.rolls or {}
            ch.rolls[#ch.rolls + 1] = rec
        elseif a.op == "ladder" then
            stats.firstCrit = stats.firstCrit + 1   -- drabinka liczy krytyk przez AT_LADDER_EV_CRIT (Ladder.lua), nie tu
        elseif a.op == "latecrit" then
            stats.lateCrit = stats.lateCrit + 1
            Log.Warn(("split: krytyk skoku %d po zdarzeniu HIT (dane maja rozlaczac HIT i CRIT) - obrazenia bez krytyka"):format(a.index))
        elseif a.op == "anomaly" then
            stats.anomaly = stats.anomaly + 1
            Log.Warn("split: anomalia:", a.what, tostring(a.index or "-"), tostring(a.target))
        elseif a.op == "stray" then
            stats.stray = stats.stray + 1
        elseif a.op == "close" then
            ch.reason = a.reason
        end
    end
    if ch.reason and not ch.closed then finalize(ch) end
end

local function scheduleClose(ch, ms)
    local id, caster = ch.id, ch.caster
    Events.After(ms, function()   -- review D4: pcall + log [AT]
        local c = chains[caster]
        if c == nil or c.id ~= id or c.closed then return end
        -- nowsze zdarzenie zaplanowalo wlasny licznik: ten jest nieaktualny
        if now() - c.tLast >= ms - 50 then c.closeBy = c.closeBy or "cisza" finalize(c) end
    end)
end

-- Diagnostyka zatrzymania: nietrafieni wrogowie w zasiegu ostatniego celu (+ odleglosc od strzelca) i ilu trafionych tam stoi.
local function diagStop(ch)
    if not M.DIAG_STOP or #ch.order == 0 then return nil end
    local lastG = ch.order[#ch.order]
    local cands = M.NearbyEnemies(ch.caster, lastG, M.HOP_RADIUS)
    if cands == nil then return nil end
    local visited, pos = {}, nil
    for _, g in ipairs(ch.order) do visited[g] = true end
    for _, c in ipairs(cands) do if c.g == lastG then pos = {c.x, c.y, c.z} end end
    if pos == nil then
        local x, y, z = U.Position(lastG)
        if x then pos = {x, y, z} end
    end
    for _, c in ipairs(cands) do
        if visited[c.g] then c.dead, c.enemy = false, true end   -- trafiony w lancuchu byl zywym wrogiem w chwili skoku
    end
    local left, visitedIn = M.Remaining(pos, cands, visited, M.HOP_RADIUS)
    for _, l in ipairs(left) do l.dCaster = U.Distance(ch.caster, l.g) end
    return {last = lastG, left = left, visitedIn = visitedIn}
end

finalize = function(ch)
    if ch.closed then return end
    local tricks = U.GetResource(ch.caster)   -- przed pobraniem doplat (tak widza go progi w danych)
    local known = ch.reason                   -- z akcji "close" (pudlo, 5 celow) albo nil
    M.Finish(ch, known)
    local diag = diagStop(ch)
    if known == nil then ch.reason = M.StopReason(ch, tricks, diag and #diag.left or nil) end
    -- doplaty (SplitSurcharge): jedna operacja po lancuchu
    local charged = 0
    if ch.due > 0 then
        local amount = U.GetResource(ch.caster)
        if amount == nil then
            stats.noResource = stats.noResource + 1
            Log.Warn("split: brak zasobu AT_Tricks na postaci", ch.caster)
        else
            local new = math.max(0, amount - ch.due)
            charged = amount - new
            if charged < ch.due then
                stats.debt = stats.debt + (ch.due - charged)
                Log.Warn(("split: doplata %s, a zasob %s (roznica %s) - wyscig z innym kosztem?"):format(U.Num(ch.due), U.Num(amount), U.Num(ch.due - charged)))
            end
            U.SetResource(ch.caster, new)
            stats.charged = stats.charged + charged
        end
    end
    -- sprzatanie znacznikow (VISITED na celach, STOP na strzelcu)
    for _, g in ipairs(ch.order) do U.Osi("RemoveStatus", g, M.VISITED) end
    U.Osi("RemoveStatus", ch.caster, M.STOP)
    if ch.reason == "miss" or ch.reason == "first_miss" then stats.misses = stats.misses + 1 end
    if ch.reason == "miss" or ch.reason == "first_miss" or ch.reason == "max" then
        recent[ch.caster] = {t = now(), reason = ch.reason}
    end
    local outcomes = {}
    for i = 1, #ch.order do outcomes[i] = (ch.outcome[i] or "?") .. (ch.inferred[i] and "*" or "") .. (ch.crit[i] and "!" or "") end
    local summary = {id = ch.id, caster = ch.caster, order = ch.order, outcomes = outcomes, hits = ch.hits, due = ch.due,
        charged = charged, tricksBefore = tricks, reason = ch.reason, carry = ch.carry or nil, rolls = ch.rolls or {},
        stop = diag, crit1 = ch.crit[1] == true, ms = now() - ch.t0, t = now()}
    last[ch.caster] = summary
    chains[ch.caster] = nil
    -- W5 (test 2026-12-04): "przeniesione" = faktyczny wynik k20 na skokach, nie sama zaplanowana rodzina
    local hops, landed = 0, 0
    for _, r in ipairs(ch.rolls or {}) do
        if (r.index or 0) >= 2 then
            hops = hops + 1
            if type(r.result) == "table" and r.result.ok == true then landed = landed + 1 end
        end
    end
    summary.carryLanded, summary.carryHops = landed, hops
    local carried = (ch.carry and landed > 0) and ("%s (%d/%d skokow)"):format(tostring(ch.carry), landed, hops)
        or (hops > 0 and ("- (0/%d skokow)"):format(hops) or "-")
    Log.Info(("split: #%d %s, cele %d (%s), doplata %s/%s, Tricki %s -> %s, przeniesione %s"):format(
        ch.id, ch.reason, #ch.order, table.concat(outcomes, ","), U.Num(charged), U.Num(ch.due), tostring(tricks),
        tostring(U.GetResource(ch.caster)), carried))
    if ch.reason == "no_event" then
        -- W5 (#9, test 2026-12-04): rzut bez zdarzenia trafienia/pudla; co zamknelo lancuch i jaki byl 1. cel
        local t1 = ch.target1
        Log.Warn(("split:   no_event: zamkniete przez %s po %d ms, 1. cel %s (%s m), poza zdarzeniem trafienia/pudla - zasieg/linia strzalu?"):format(
            tostring(ch.closeBy or "?"), now() - ch.t0, t1 and tostring(t1):sub(1, 8) or "brak",
            t1 and ("%.1f"):format(U.Distance(ch.caster, t1) or -1) or "?"))
    end
    if diag then
        local l = {}
        for _, c in ipairs(diag.left) do l[#l + 1] = ("%s %.1f m (od strzelca %s)"):format(tostring(c.g):sub(1, 8), c.d, tostring(c.dCaster and ("%.1f"):format(c.dCaster) or "?")) end
        Log.Info(("split:   koniec na %s: nietrafieni wrogowie w %.0f m: %s; trafionych w tym promieniu: %d"):format(
            tostring(diag.last):sub(1, 8), M.HOP_RADIUS, #l > 0 and table.concat(l, ", ") or "brak", diag.visitedIn))
    end
end

local function startChain(caster, target1, implicit)
    local g = U.Guid(caster)
    local old = chains[g]
    if old then old.closeBy = old.closeBy or "nowy rzut" finalize(old) end   -- drugi Splitting w tej samej chwili (Szybkie sztuczki): najpierw rozlicz poprzedni
    seq = seq + 1
    local ch = M.NewChain(g, target1 and U.Guid(target1) or nil, now(), seq)
    chains[g] = ch
    stats.chains = stats.chains + 1
    if implicit then stats.implicit = stats.implicit + 1 end
    U.Osi("RemoveStatus", g, M.STOP)   -- zapas po poprzednim lancuchu (bramka spawnu w danych)
    scheduleClose(ch, M.START_MS)
    return ch
end

-- UsingSpell (caster, spell, spellType, spellElement, storyActionID): Act1_FOR_BottomlessWell_Combat.txt:39.
-- AT_ProbeLog 01:49: przychodzi ok. 1 s przed trafieniem 1. celu (rzuty 1-3).
Events.On("UsingSpell", function(caster, spell)
    if tostring(spell) ~= M.SPELL or caster == nil then return end
    recent[U.Guid(caster)] = nil
    startChain(caster, nil, false)
end)

-- UsingSpellOnTarget (caster, target, spell, ...): Act1_DEN_HarpyMeal.txt:555. Tylko 1. cel (dla skokow nie odpala).
Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if tostring(spell) ~= M.SPELL then return end
    local ch = chains[U.Guid(caster)]
    if ch == nil or ch.closed then ch = startChain(caster, target, true) end
    if ch.target1 == nil then ch.target1 = U.Guid(target) end
end)

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357. Zdarzenia z haka AT_Split_Track.
-- AT_ProbeLog 01:49: statusy czasu 0 z OnAttack przychodza dla startera i skokow, causee = strzelec.
Events.OnStatus("StatusApplied", M.EV, function(obj, status, causee)
    local kind = M.EV[tostring(status)]
    if kind == nil then return end
    local g = U.Guid(causee)
    if g == nil or g == "" then return Log.Warn("split: zdarzenie bez sprawcy", tostring(status)) end
    local ch = chains[g]
    if ch == nil or ch.closed then
        local rc = recent[g]
        if rc and now() - rc.t < M.STRAY_MS then
            stats.stray = stats.stray + 1   -- pocisk w locie po pudle: spawn z danych idzie o jeden skok za pozno
            return
        end
        ch = startChain(g, obj, true)
    end
    run(ch, M.OnEvent(ch, kind, U.Guid(obj), now(), envFor(g)))
    if not ch.closed then scheduleClose(ch, M.CLOSE_MS) end
end)

-- Koniec tury: rozlicz otwarty lancuch (zapas, normalnie zamyka go cisza CLOSE_MS).
Events.On("TurnEnded", function(char)
    local ch = chains[U.Guid(char)]
    if ch and not ch.closed then ch.closeBy = ch.closeBy or "koniec tury" finalize(ch) end
end)

-- ---------------------------------------------------------------- konsola: !at_split [close|diag on|off|dmg status|off|moc status|off]
Events.Command("at_split", function(a, b)
    local char = U.Host()
    if char == nil then return Log.Warn("split: brak postaci gospodarza") end
    local g = U.Guid(char)
    if a == "close" and chains[g] then finalize(chains[g]) end
    if a == "diag" then M.DIAG_STOP = (b ~= "off") end
    if a == "dmg" then M.DMG_MODE = (b == "off") and "off" or "status" end
    if a == "moc" then M.MOC_MODE = (b == "off") and "off" or "power" end
    Log.Info("split: DMG_MODE", M.DMG_MODE, "MOC_MODE", M.MOC_MODE, "diag", M.DIAG_STOP, "DebuffRoll", getDR() ~= nil,
        "Tricki", tostring((U.GetResource(char))), "progi", M.Gates())
    Log.Info("split: otwarty", chains[g] and {id = chains[g].id, order = chains[g].order, due = chains[g].due} or "brak")
    Log.Info("split: ostatni", last[g] or "brak")
    Log.Info("split: liczniki", M.Stats())
end)

return M
