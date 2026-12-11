-- OWNS: DebuffRoll
-- Rzut k20 lekkich debuffow AT_ i "kubek" poziomow (przebudowa bez rang 2026-12-04, docs/PRZEBUDOWA_BEZ_RANG.md zad. 2;
-- decyzje autora: decyzje_i_zmiany.md "rezygnacja z rang" z doprecyzowaniami kubka i Zguby).
--
-- Wariant "status-zadanie": SpellSuccess skilla (PO zwrocie i Mocy) naklada na cel ukryty AT_DREQ_<PAKIET> (czas 0,
-- zrodlo = strzelec). Tu: StatusApplied(cel, AT_DREQ_X, strzelec) -> jeden rzut k20 na pakiet (Rozdanie: 2 x k20, wyzszy,
-- sukces od 7) -> po sukcesie kazda rodzina pakietu idzie przez KUBEK (Salwa: kazda strzala osobno przez M.CupApply,
-- k20 od 10 bez ulatwienia, Mechanics/Volley.lua):
--   brak debuffu rodziny            -> poziom I na M.ADD tur (1; z Bis 2: Mechanics/LongShow.lua),
--   jest debuff                     -> + M.ADD tur (z Bis +2) do pozostalych,
--   wynik >= M.CUP_UP (5) i poziom < maks. -> poziom + 1 i M.CUP_RESET (2) tury,
--   na maksimum (DoT V, Zguba II)   -> tury do M.CUP_MAX (4).
-- Porazka rzutu: nic sie nie zmienia (bez odswiezenia). Czas zawsze jawnie (Osi.ApplyStatus z sekundami), bez StackType Additive.
-- Wyzszy poziom zdejmuje nizsze w danych (OnApplyFunctors RemoveStatus, tools/stats_src/Status_BOOST.txt).
-- "Moj debuff" (od 2026-12-04, decyzja autora): sam HasStatus statusu z rejestru (statuses.moj_debuff), BEZ zrodla statusu.
-- Wspolny warunek M.HasAnyMine: Moc (Power.lua), As w rekawie (Ace.lua), Publicznosc (Audience.lua).
-- Publiczne API kubka: M.RollAndApply (pakiet), M.CupApply (jedna rodzina: strzala Salwy, Mechanics/Volley.lua), M.Cup (czyste),
-- M.OnApplied (hak po udanym nalozeniu rodziny: Mechanics/Shock.lua = rzut obronny Porazenia, pakiet 2; jeden hak dla Rozdania,
-- Salwy, Przebicia i Serii, bo wszystkie ida przez RollAndApply).
--
-- Warstwy: czyste funkcje (Roll, ShowStatus, Cup, Decide, PickTurns) bez Ext/Osi -> testy state bez gry; wykonanie
-- (RollAndApply) czyta swiat przez Core/Util.lua; listener przez Events.On (Core/Events.lua). Zero Osi.* przy ladowaniu pliku.
-- Stan: brak trwalego. Pamiec krotkoterminowa kubka (M.PENDING_MS) dla serii nalozen w jednej klatce / z odstepem napisow.
local Log = Ext.Require("Core/Log.lua")
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local LS = Ext.Require("Mechanics/LongShow.lua")

local M = {}

M.VERSION = "cup1"
M.DC = R.balance.K20_DEBUFF_DC   -- sukces od 7 (koncept v5 pkt 4; balans.json)
M.DIE = 20   -- TECH: kosc k20 (regula gry)
M.SEC_PER_TURN = 6.0   -- TECH: Osi.ApplyStatus: 6 s = 1 tura (Ctx:Apply, Tests/TestRunner.lua:303-306)
M.SHOW = true             -- pokazuj porazke (status AT_DROLL_FAIL "Odparte"); sukces = napis samego debuffu
M.NO_STAGGER = false     -- ustawia Tests/TestRunner.lua na czas !at_test (testy sprawdzaja statusy od razu)
M.STAGGER_MS = C.STAGGER_MS   -- odstep miedzy napisami nad glowa (Core/Constants.lua)
M.SHOW_SEC = 6.0          -- czas statusu wyniku. VERIFY: czas 0 widoczny nad glowa; plan B 6.0 (status znika po turze)

-- Kubek (decyzja autora 2026-12-04).
M.ADD = R.balance.CUP_ADD_TURNS   -- tury za udane nalozenie (Bis: LongShow.Add -> 2; balans.json)
M.CUP_UP = R.balance.CUP_LEVEL_UP_TURNS   -- (balans.json) prog skoku poziomu (decyzja autora 2026-12-05: 1 wiecej, na pasku widac jeszcze 4 tury)
M.CUP_RESET = R.balance.CUP_RESET_TURNS   -- tury po skoku (balans.json)
M.CUP_MAX = R.balance.CUP_MAX_TURNS   -- maks. tur na najwyzszym poziomie (balans.json)
M.TURNS_UNREAD = 1   -- TECH: status jest, tur nie da sie odczytac -> przyjmij tyle (log, licznik unread)
M.PENDING_MS = 1500       -- wlasny zapis kubka wazniejszy od odczytu z gry przez tyle ms (nalozenie odroczone o STAGGER_MS,
                          -- kilka strzal Salwy na jeden cel w jednej klatce)

-- Pakiety Rozdania: status-zadanie -> lista id rodzin (R.debuffFamilies). Jeden pakiet = jeden rzut (z ulatwieniem).
-- Z rejestru (zadania_debuffow, skill AT_Lacerating; audyt E). Salwa (AT_VREQ_*) w Mechanics/Volley.lua.
M.PACKS = {}
for name, z in pairs(R.debuffRequests or {}) do
    if z.skill == "AT_Lacerating" then M.PACKS[name] = z.rodziny end
end

-- ------------------------------------------------------------------ RNG (wstrzykiwany w testach)
local forced = nil        -- kolejka wymuszonych wynikow pojedynczych k20 (M.ForceRolls); pusta = prawdziwy RNG
local rngOverride = nil   -- funkcja rng(lo, hi) (M.SetRng); tylko testy, zawsze zdejmowac (SetRng(nil))

function M.ForceRolls(list)
    if list == nil then forced = nil return end
    forced = {}
    for _, v in ipairs(list) do forced[#forced + 1] = math.max(1, math.min(M.DIE, math.floor(tonumber(v) or 1))) end
end

function M.ForcedLeft() return forced and #forced or 0 end

function M.SetRng(fn) rngOverride = fn end

-- VERIFY: Ext.Math.Random(lo, hi) = calkowita z [lo, hi] (port math.random Lua 5.4; DLL v33: "interval is empty",
-- "wrong number of arguments"). Nieziarnowalny (math.randomseed rzuca blad), stad wstrzykiwanie w testach.
local function liveRng(lo, hi)
    if forced and #forced > 0 then return table.remove(forced, 1) end
    if rngOverride then return rngOverride(lo, hi) end
    return Ext.Math.Random(lo, hi)
end

-- ------------------------------------------------------------------ czysta logika
-- Jeden rzut (domyslnie z ulatwieniem). opts: {rng = fn(lo, hi), dc = 7, advantage = true}.
function M.Roll(opts)
    opts = opts or {}
    local rng = opts.rng or liveRng
    local dc = opts.dc or M.DC
    local a = rng(1, M.DIE)
    local b, kept = nil, a
    if opts.advantage ~= false then
        b = rng(1, M.DIE)
        if b > kept then kept = b end
    end
    return {a = a, b = b, kept = kept, dc = dc, ok = kept >= dc}
end

-- Napis wyniku nad celem (decyzja autora 2026-12-04, docs/PLAN_PO_AUDYCIE.md): nazwa efektu bez liczby k20.
-- Sukces: brak osobnego napisu (debuff ma wlasny napis nad glowa). Porazka: AT_DROLL_FAIL ("Odparte"). Liczba k20 tylko w logu.
M.FAIL_STATUS = "AT_DROLL_FAIL"
function M.ShowStatus(res)
    if res == nil or res.ok then return nil end
    return M.FAIL_STATUS
end

-- W2 (plan naprawczy 2026-12-05): wpis wyniku w dzienniku walki z liczba k20 ("Trik udany (14)" / "Trik nieudany (4)"),
-- bez napisu nad celem (dane: AT_DROLL_OK_07..20, AT_DROLL_FAIL_01..09; DisableOverhead).
-- P7 faza A (2026-12-08): wpis WYLACZONY - w dzienniku walki byl pusty (stara klasa 2026-11-28), wiec nie wnosil nic.
-- Statusy AT_DROLL_*, ich loca i wpisy w Status_BOOST.txt zostaja do fazy B (decyzja autora); LogStatus zostaje dla
-- testow danych i przyszlego wlaczenia (M.LOG_ROLL = true przywraca wpis bez zmian w kodzie).
M.LOG_ROLL = false
M.LOG_SEC = 6.0
function M.LogStatus(res)
    if res == nil or res.kept == nil then return nil end
    return ("AT_DROLL_%s_%02d"):format(res.ok and "OK" or "FAIL", res.kept)
end

-- Poziomy rodziny (rejestr rodziny_debuffow[].poziomy, od najnizszego).
function M.Levels(fam) return (fam and fam.poziomy) or {} end

-- Kubek (czysty). level = obecny poziom (0 = brak), turns = pozostale tury (nil = nieczytelne), add = tury za nalozenie,
-- maxLevel = liczba poziomow rodziny. Wynik: {level, turns, kind}; kind: "new" | "add" | "up" | "cap" (maksimum, przyciete do CUP_MAX).
function M.Cup(level, turns, add, maxLevel)
    level = tonumber(level) or 0
    add = tonumber(add) or M.ADD
    maxLevel = tonumber(maxLevel) or 1
    if level <= 0 then
        local t = add
        if maxLevel <= 1 and t > M.CUP_MAX then t = M.CUP_MAX end
        return {level = 1, turns = t, kind = "new"}
    end
    if level > maxLevel then level = maxLevel end
    local now = tonumber(turns)
    if now == nil then now = M.TURNS_UNREAD end
    if now < 0 then now = 0 end
    local t = now + add
    if level < maxLevel then
        if t >= M.CUP_UP then return {level = level + 1, turns = M.CUP_RESET, kind = "up"} end
        return {level = level, turns = t, kind = "add"}
    end
    if t > M.CUP_MAX then return {level = level, turns = M.CUP_MAX, kind = "cap"} end
    return {level = level, turns = t, kind = "add"}
end

-- Decyzja dla pakietu (czysta). fams: mapa id -> rodzina {id, poziomy}; ids: lista id pakietu;
-- has: mapa id -> {level = 0..max, turns = n|nil} (stan na celu PRZED nalozeniem);
-- opts: {rng, dc, advantage = false (bez ulatwienia), add = tury za nalozenie (domyslnie M.ADD), noRoll = true (bez k20)}.
-- Zwraca: {rolled, roll|nil, apply = {nazwy}, lost = {nazwy}, items = {{id, status, level, turns, kind, from = {level, turns}, applied}}}.
function M.Decide(fams, ids, has, opts)
    opts = opts or {}
    local out = {rolled = false, roll = nil, apply = {}, lost = {}, items = {}}
    for _, id in ipairs(ids) do
        local fam = fams[id]
        local lv = M.Levels(fam)
        if #lv > 0 then
            local h = has[id] or {}
            local c = M.Cup(h.level, h.turns, opts.add, #lv)
            out.items[#out.items + 1] = {id = id, status = lv[c.level], level = c.level, turns = c.turns, kind = c.kind,
                from = {level = tonumber(h.level) or 0, turns = h.turns}}
        end
    end
    local ok = true
    if #out.items > 0 and not opts.noRoll then
        out.rolled = true
        out.roll = M.Roll({rng = opts.rng, advantage = opts.advantage, dc = opts.dc})
        ok = out.roll.ok
    end
    for _, item in ipairs(out.items) do
        item.applied = ok
        if ok then out.apply[#out.apply + 1] = item.status else out.lost[#out.lost + 1] = item.status end
    end
    return out
end

-- Pozostale tury z dwoch odczytow (czyste; Detonator.PickTurns = to samo). osi/ent = liczba albo nil.
-- Rozbieznosc: mniejsza wartosc (decyzja autora, runda 4). Ujemne (-1 = bez konca) = brak odczytu.
function M.PickTurns(osi, ent)
    osi, ent = tonumber(osi), tonumber(ent)
    if osi ~= nil and osi < 0 then osi = nil end
    if ent ~= nil and ent < 0 then ent = nil end
    if osi == nil and ent == nil then return nil, "brak odczytu" end
    if osi == nil then return ent, "tylko Ext.Entity" end
    if ent == nil then return osi, "tylko Osiris" end
    if osi ~= ent then return math.min(osi, ent), ("rozbieznosc osi=%d ent=%d"):format(osi, ent) end
    return osi, "zgodne"
end

-- Tekst do logu.
function M.Describe(res)
    if res == nil then return "bez rzutu" end
    if res.b then
        return ("2 x k20: %d / %d -> %d vs %d: %s"):format(res.a, res.b, res.kept, res.dc, res.ok and "sukces" or "porazka")
    end
    return ("k20: %d vs %d: %s"):format(res.kept, res.dc, res.ok and "sukces" or "porazka")
end

-- ------------------------------------------------------------------ gra
local FAMS = {}
for _, f in ipairs(R.debuffFamilies or {}) do FAMS[f.id] = f end
M.FAMS = FAMS

local stats = {requests = 0, rolls = 0, ok = 0, fail = 0, free = 0, noCaster = 0, dead = 0, noShow = 0,
    new = 0, add = 0, up = 0, cap = 0, unread = 0, pendingUsed = 0}
function M.Stats()
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    return out
end

local last = {}           -- guid celu -> ostatnia decyzja (pamiec; testy i !at_droll last)
local lastAny = nil
function M.Last(target)
    if target == nil then return lastAny end
    return last[U.Guid(target)]
end

-- "Moj debuff" bez zrodla (decyzja autora 2026-12-04): status z rejestru na celu wystarczy. caster zostaje w sygnaturze (API).
local function hasMine(target, caster, status)
    return status ~= nil and U.HasStatus(target, status) == true
end

-- "Cel ma moj debuff" (D8): dowolny status z rejestru (statuses.moj_debuff: poziomy rodzin + AT_PRONE).
-- except = zbior statusow pomijanych (np. nalozonych tym samym strzalem). Czysta wersja dla testow: M.AnyMine(list, hasFn).
function M.AnyMine(list, hasFn)
    for _, st in ipairs(list or {}) do
        if hasFn(st) then return true, st end
    end
    return false, nil
end

-- Ostatni widziany moj debuff na celu (T9, test w grze 2026-12-10): trafienie, ktore zabija, zdejmuje statusy celu, zanim dojdzie
-- zdarzenie Asa (AT_ACE_EV po KILL), a Moc z tego samego strzalu widziala jeszcze debuff. Pamiec tylko dla trupa (Ace.lua).
local seen = {}   -- guid celu -> {st = status, t = ms}
local function nowMs()
    local ok, t = pcall(function() return Ext.Utils.MonotonicTime() end)
    return ok and tonumber(t) or nil
end
-- Czysta decyzja (testy state): rec = {st, t}, now i maxMs w ms -> status albo nil.
function M.RecentPick(rec, now, maxMs)
    if type(rec) ~= "table" or rec.st == nil or now == nil or rec.t == nil then return nil end
    if now - rec.t < 0 or now - rec.t > (maxMs or 0) then return nil end
    return rec.st
end
function M.RecentMine(target, maxMs)
    return M.RecentPick(seen[U.Guid(target) or ""], nowMs(), maxMs)
end

function M.HasAnyMine(target, caster, except)
    local mine, st = M.AnyMine(R.myDebuffs or {}, function(st)
        if except and except[st] then return false end
        return hasMine(target, caster, st)
    end)
    if mine then
        local g = U.Guid(target)
        if g then seen[g] = {st = st, t = nowMs()} end
    end
    return mine, st
end
M.HasMine = function(target, caster, status) return hasMine(target, caster, status) end

-- Tury statusu przez Ext.Entity. VERIFY: entity.ServerCharacter.StatusManager.Statuses[i].StatusId / CurrentLifeTime / LifeTime
-- (wzorzec Tests/Cases/DebuffRoll.lua:38). Czas w sekundach (LifeTime wielokrotnosc 6, np. 12 = 2 tury) albo w turach.
-- Czas statusu z Ext.Entity -> tury (czyste). W7a (test 2026-12-04: osi=2 ent=1 przy Prestizu): zaokraglenie do najblizszej
-- zanizalo czesc tury (np. 8,9 s = 1,48 -> 1), a Osiris i portret licza kazda rozpoczeta ture (2). Teraz w gore (z tolerancja).
function M.SecToTurns(cur, full)
    cur, full = tonumber(cur), tonumber(full)
    if cur == nil then return nil end
    if cur < 0 then return -1 end
    if full ~= nil and full >= 6 and full % 6 == 0 then return math.max(0, math.ceil(cur / 6 - 0.01)) end
    return math.max(0, math.ceil(cur - 0.01))
end

function M.EntityTurns(target, status)
    local ok, cur, full = pcall(function()
        for _, st in pairs(U.Entity(target).ServerCharacter.StatusManager.Statuses) do
            if st.StatusId == status then return st.CurrentLifeTime, st.LifeTime end
        end
    end)
    if not ok then return nil end
    return M.SecToTurns(cur, full)
end

-- Pozostale tury statusu. Osi.GetStatusTurns(obj, status, _Turns) (Gustav Act1_UND_KuoToaGod_Combat.txt:66; R4 potwierdzone
-- w grze 2026-11-30). nil = nie da sie odczytac.
function M.StatusTurns(obj, status)
    local ok, v = U.Osi("GetStatusTurns", obj, status)
    return ok and tonumber(v) or nil
end

-- Tury dwiema drogami (jak Detonator): Osiris i Ext.Entity, rozbieznosc = mniejsza wartosc + log.
function M.ReadTurns(target, status)
    local t, note = M.PickTurns(M.StatusTurns(target, status), M.EntityTurns(target, status))
    if note:find("rozbieznosc", 1, true) then Log.Warn("debuffroll: tury - " .. note, status, "(biore mniejsza)") end
    return t, note
end

-- Pamiec kubka: guid celu .. "|" .. id rodziny -> {level, turns, t}. Zapis przy kazdym nalozeniu; wazny M.PENDING_MS.
local pending = {}
local function nowMs() return Ext.Utils.MonotonicTime() end
function M.ClearPending() pending = {} end

-- Stan rodziny na celu: najwyzszy obecny poziom i jego tury.
function M.FamState(target, famId)
    local fam = FAMS[famId]
    local lv = M.Levels(fam)
    local key = tostring(U.Guid(target)) .. "|" .. tostring(famId)
    local p = pending[key]
    if p and (nowMs() - p.t) <= M.PENDING_MS then
        stats.pendingUsed = stats.pendingUsed + 1
        return {level = p.level, turns = p.turns, source = "pending"}
    end
    pending[key] = nil
    for i = #lv, 1, -1 do
        if U.HasStatus(target, lv[i]) then
            local t = M.ReadTurns(target, lv[i])
            if t == nil then
                stats.unread = stats.unread + 1
                Log.Warn("debuffroll: nie odczytano tur", lv[i], U.Guid(target), "- przyjmuje", M.TURNS_UNREAD)
            end
            return {level = i, turns = t, source = "gra"}
        end
    end
    return {level = 0, turns = nil, source = "gra"}
end

local function remember(target, famId, level, turns)
    pending[tostring(U.Guid(target)) .. "|" .. tostring(famId)] = {level = level, turns = turns, t = nowMs()}
end

-- Haki po udanym nalozeniu rodziny (pakiet 2): fn(caster, target, item, opts, decision) dla kazdej rodziny z item.applied.
-- Rejestruje Mechanics/Shock.lua; wywolanie w pcall (blad haka nie zrywa nakladania kubka).
local appliedHooks = {}
function M.OnApplied(fn) appliedHooks[#appliedHooks + 1] = fn end

-- Zdjecie statusu (Detonator, koniec czasu) czysci pamiec rodziny, gdy zdjety jest zapamietany poziom.
local STATUS_FAM = {}
for id, f in pairs(FAMS) do for i, s in ipairs(M.Levels(f)) do STATUS_FAM[s] = {id = id, level = i} end end
M.STATUS_FAM = STATUS_FAM

-- Tury za nalozenie dla strzelca (Bis: Mechanics/LongShow.lua).
function M.AddFor(caster)
    return LS.Add(caster) or M.ADD
end

-- VERIFY: Osi.IsDead(obj) -> 1/0 (Osiris IsDead(_Char, 0|1), Gustav Act1_GOB_SpiderNest.txt:48). Brak = zywy.
local function isDead(obj)
    local ok, v = U.Osi("IsDead", obj)
    return ok and U.Truthy(v)
end

local function statExists(name)
    local ok, st = pcall(Ext.Stats.Get, name)
    return ok and st ~= nil
end

-- PUBLICZNE (Splitting, Piercing, Salwa). Jeden rzut na pakiet `ids` (lista id rodzin) dla pary strzelec -> cel, potem kubek.
-- opts: {why = napis do logu, show = bool (domyslnie M.SHOW), advantage = false (bez ulatwienia), dc = prog (domyslnie 7),
--        noRoll = true (bez k20: Przebicie), add = tury za nalozenie (domyslnie Bis/M.ADD),
--        has = mapa id -> {level, turns} (stan PRZED nalozeniem; domyslnie odczyt z gry + pamiec kubka)}.
-- Zwraca decyzje (M.Decide) z polami: rolled, roll {a, b, kept, dc, ok}, apply, lost, items, show (nazwa statusu|nil).
function M.RollAndApply(caster, target, ids, opts)
    opts = opts or {}
    stats.requests = stats.requests + 1
    if isDead(target) then
        stats.dead = stats.dead + 1
        Log.Info(("debuffroll[%s]: cel %s martwy - bez rzutu"):format(tostring(opts.why), tostring(U.Guid(target))))
        return {rolled = false, apply = {}, lost = {}, items = {}, dead = true}
    end
    local has = opts.has
    if has == nil then
        has = {}
        for _, id in ipairs(ids) do has[id] = M.FamState(target, id) end
    end
    local add = opts.add or M.AddFor(caster)
    local d = M.Decide(FAMS, ids, has, {advantage = opts.advantage, dc = opts.dc, add = add, noRoll = opts.noRoll})
    if d.rolled then
        stats.rolls = stats.rolls + 1
        if d.roll.ok then stats.ok = stats.ok + 1 else stats.fail = stats.fail + 1 end
        if M.LOG_ROLL then   -- P7 faza A: domyslnie false (wpis w dzienniku byl pusty); dane AT_DROLL_* zostaja na faze B
            local logName = M.LogStatus(d.roll)
            if logName and statExists(logName) then
                U.Osi("ApplyStatus", target, logName, M.LOG_SEC, 1, caster)
                d.log = logName
            elseif logName then
                stats.noLog = (stats.noLog or 0) + 1
            end
        end
        local show = opts.show
        if show == nil then show = M.SHOW end
        if show then
            local name = M.ShowStatus(d.roll)
            if name == nil then
                -- sukces: napis da sam debuff
            elseif statExists(name) then
                -- najpierw wynik, potem debuff: kolejnosc napisow nad glowa i w dzienniku
                U.Osi("ApplyStatus", target, name, M.SHOW_SEC, 1, caster)
                d.show = name
            else
                stats.noShow = stats.noShow + 1
                Log.Warn("debuffroll: brak statusu wyniku", name)
            end
        end
    else
        stats.free = stats.free + 1
    end
    local i = 0
    for _, item in ipairs(d.items) do
        if item.applied then
            i = i + 1
            stats[item.kind] = (stats[item.kind] or 0) + 1
            remember(target, item.id, item.level, item.turns)
            local sec = item.turns * M.SEC_PER_TURN
            local status = item.status
            -- Osi.ApplyStatus(obj, status, durationSec, force, source). Wyzszy poziom zdejmuje nizsze przez OnApplyFunctors (dane).
            -- VERIFY: ponowne nalozenie tego samego statusu z dluzszym czasem ustawia nowy czas (nie sumuje, nie bierze starego).
            local delay = M.NO_STAGGER and 0 or (i - 1 + (d.show and 1 or 0)) * (M.STAGGER_MS or 0)   -- NO_STAGGER: runner testow
            local function apply() U.Osi("ApplyStatus", target, status, sec, 1, caster) end
            if delay <= 0 or not Events.After(delay, apply) then apply() end
        end
    end
    for _, item in ipairs(d.items) do
        if item.applied then
            for _, hook in ipairs(appliedHooks) do
                local okh, errh = pcall(hook, caster, target, item, opts, d)
                if not okh then Log.Error("debuffroll: hak po nalozeniu - blad:", tostring(errh)) end
            end
        end
    end
    local g = U.Guid(target)
    d.caster, d.target, d.why, d.add = U.Guid(caster), g, opts.why, add
    last[g] = d
    lastAny = d
    local parts = {}
    for _, item in ipairs(d.items) do
        parts[#parts + 1] = ("%s %s(%s/%s -> %s/%d)"):format(item.applied and "+" or "-", item.id, tostring(item.from.level),
            tostring(item.from.turns), tostring(item.status), item.turns)
    end
    Log.Info(("debuffroll[%s]: %s -> %s, %s, kubek +%d: %s"):format(tostring(opts.why), tostring(d.caster), tostring(g),
        M.Describe(d.roll), add, #parts > 0 and table.concat(parts, ", ") or "-"))
    return d
end

-- PUBLICZNE (Salwa: Mechanics/Volley.lua): jedna rodzina `famId`. opts jak RollAndApply (np. {dc = 10, advantage = false, why = "volley#2"}).
function M.CupApply(caster, target, famId, opts)
    return M.RollAndApply(caster, target, {famId}, opts)
end

-- Obsluga zadania (wydzielona dla testow bez gry).
function M.OnRequest(obj, status, causee)
    status = tostring(status)
    local ids = M.PACKS[status]
    if ids == nil then return nil end
    -- Plan B (VERIFY F13): jesli dane naloza zadanie z czasem 1, zdejmujemy je tutaj. Przy czasie 0 nic nie robi.
    U.Osi("RemoveStatus", obj, status)
    local g = U.Guid(causee)
    if causee == nil or g == "" or g == "00000000-0000-0000-0000-000000000000" or (g or ""):find("^NULL") then
        stats.noCaster = stats.noCaster + 1
        Log.Warn("debuffroll: brak sprawcy", status, "na", tostring(obj), "- pominiete")
        return nil
    end
    return M.RollAndApply(causee, obj, ids, {why = status})
end

-- StatusApplied (object, status, causee, storyActionID): Core/Events.lua (Gustav Act1_CHA_Chapel.txt:2357).
-- causee = strzelec dla statusu z SpellSuccess na cel (AT_WatchLog 23:01: AT_ACE_MARK, cause = postac AT).
-- VERIFY F13: StatusApplied przychodzi dla statusu z czasem 0.
Events.OnStatus("StatusApplied", M.PACKS, function(obj, status, causee) M.OnRequest(obj, status, causee) end)

-- StatusRemoved (object, status, causee, storyActionID): Act1a_Camp.txt:1766. Zdjety zapamietany poziom = pamiec kubka nieaktualna
-- (Detonator, koniec czasu). Zdjecie nizszego poziomu przy skoku (OnApplyFunctors) pamieci nie rusza.
Events.OnStatus("StatusRemoved", STATUS_FAM, function(obj, status)
    local sf = STATUS_FAM[tostring(status)]
    if sf == nil then return end
    local key = tostring(U.Guid(obj)) .. "|" .. sf.id
    local p = pending[key]
    if p and p.level == sf.level then pending[key] = nil end
end)

-- !at_droll [n]        n rzutow (domyslnie 1000), odsetek sukcesow (oczekiwane ok. 91%)
-- !at_droll force a b  nastepne rzuty k20 wymuszone (np. "force 1 1" = porazka nastepnego zadania); "force" = wyczysc
-- !at_droll last       ostatnia decyzja i liczniki
Events.Command("at_droll", function(sub, ...)
    local args = {...}
    if sub == "force" then
        if #args == 0 then M.ForceRolls(nil) Log.Info("at_droll: wymuszenie wyczyszczone") return end
        M.ForceRolls(args)
        Log.Info("at_droll: wymuszone k20:", table.concat(args, " "), "(zuzywane po kolei, potem prawdziwy RNG)")
        return
    end
    if sub == "last" then
        local d = M.Last()
        Log.Info("at_droll: liczniki", M.Stats())
        if d then
            local parts = {}
            for _, item in ipairs(d.items or {}) do
                parts[#parts + 1] = ("%s %s/%d (%s)"):format(item.id, tostring(item.status), item.turns, item.kind)
            end
            Log.Info(("at_droll: ostatnio [%s] %s -> %s: %s, nalozone %s, utracone %s, kubek %s, wynik %s"):format(tostring(d.why),
                tostring(d.caster), tostring(d.target), M.Describe(d.roll), table.concat(d.apply, ","),
                table.concat(d.lost, ","), table.concat(parts, "; "), tostring(d.show)))
        end
        return
    end
    local n = tonumber(sub) or 1000
    local okN, lo, hi = 0, 99, 0
    for _ = 1, n do
        local r = M.Roll({rng = function(a, b) return Ext.Math.Random(a, b) end})
        if r.ok then okN = okN + 1 end
        lo, hi = math.min(lo, r.a, r.b), math.max(hi, r.a, r.b)
    end
    Log.Info(("at_droll: %d rzutow, sukces %d (%.1f%%, oczekiwane 91.0%%), zakres k20 %d..%d"):format(n, okN, 100 * okN / n, lo, hi))
end)

-- Audyt D9: pamiec kubka i ostatnie decyzje rosna z kazdym celem; koniec walki i wczytanie czyszcza.
-- CombatEnded (combatGuid): Core/Events.lua (Act1_CHA_Chapel.txt:1238).
function M.ClearMemory()
    pending, last, lastAny = {}, {}, nil
end
Events.On("CombatEnded", function() M.ClearMemory() end)
Events.On("LevelGameplayStarted", function() M.ClearMemory() end)

return M
