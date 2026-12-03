-- OWNS: DebuffRoll
-- Rzut k20 lekkich debuffow AT_ (koncept v5 pkt 4; decyzje autora 2026-11-27, decyzje_i_zmiany.md
-- "odpowiedzi autora na pytania o rzut k20 i Tarcze"). Build 1: Lacerating (6 wariantow); build 2: + Salwa (2 zestawy).
--
-- Wariant "status-zadanie": SpellSuccess skilla (PO zwrocie i Mocy) naklada na cel ukryty AT_DREQ_<PAKIET> (czas 0,
-- zrodlo = strzelec). Tu: StatusApplied(cel, AT_DREQ_X, strzelec) -> jeden rzut 2 x k20 (wyzszy) na pakiet,
-- sukces od 7 (P = 1 - (6/20)^2 = 0.91) -> kazdy debuff pakietu I albo II; wynik z wartoscia nad celem i w dzienniku
-- walki (status AT_DROLL_OK_<nn> / AT_DROLL_FAIL_<nn>, jeden na wartosc). Salwa: jeden rzut na przeciwnika.
-- Reguly autora: nieudane I -> II zostawia I bez odswiezenia czasu; ponowne Odsloniecie bez rzutu; Echo i Piercing
-- bez rzutu (nie uzywaja AT_DREQ_*); Splitting wola M.RollAndApply. Budowa od zera (2026-12-02): bez Echa; M.HasAnyMine = wspolny
-- warunek "cel ma moj debuff" (D8: tylko Lua) dla Mocy (Mechanics/Power.lua), Asa w rekawie (Ace.lua) i Publicznosci (Audience.lua).
--
-- Warstwy: czyste funkcje (Roll, ShowStatus, Decide) bez Ext/Osi -> testy state bez gry; wykonanie (RollAndApply)
-- czyta swiat przez Core/Util.lua; listener przez Events.On (Core/Events.lua). Zero Osi.* przy ladowaniu pliku.
-- Stan: brak trwalego (rzut jest natychmiastowy). Liczniki i ostatni wynik tylko w pamieci (diagnostyka, !at_droll).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}

M.VERSION = "build2"
M.DC = 7                  -- sukces od 7 (koncept v5 pkt 4)
M.DIE = 20
M.TURNS = 2               -- lekkie debuffy: 2 tury (jak ApplyStatus(X,100,2) w danych)
M.SEC_PER_TURN = 6.0      -- Osi.ApplyStatus: 6 s = 1 tura (Ctx:Apply, Tests/TestRunner.lua:303-306). VERIFY: 12 s = 2 tury
M.SHOW = true             -- pokazuj wynik (status AT_DROLL_*)
M.NO_STAGGER = false     -- ustawia Tests/TestRunner.lua na czas !at_test (testy sprawdzaja statusy od razu)
M.STAGGER_MS = 350        -- odstep miedzy napisami nad glowa (gra laczy statusy z tej samej klatki: zgloszenie 2026-11-28, Okulawienie bez napisu)
M.SHOW_SEC = 6.0          -- czas statusu wyniku. VERIFY: czas 0 widoczny nad glowa; plan B 6.0 (status znika po turze)
M.LONG_SHOW_PASSIVE = "AT_LongShow"   -- Dlugi pokaz (wybor B, v4): 3 tury; reszta zrodel: Mechanics/LongShow.lua
-- Lacerating II (pakiet 2): ranga z ogolnej pasywki rangi (AT_Ranks_II na poz. 6, AT_Ranks_III od 11 zamiast niej)
M.LACERATING_II_PASSIVES = {"AT_Ranks_II", "AT_Ranks_III"}
-- Lacerating III (poz. 11, P2.2): po strzale przedluza WSZYSTKIE moje debuffy na celu o M.LACERATING_III_EXTRA tur,
-- takze ten z tego strzalu; przy nieudanym k20 tylko wczesniejsze (przedluzenie to cecha rangi, nie wynik rzutu).
M.LACERATING_III_PASSIVE = "AT_Ranks_III"
M.LACERATING_III_EXTRA = 1

-- Rodziny, ktorych PONOWNE nalozenie (cel ma juz moj status) idzie bez rzutu. Autor: Odsloniecie (Q-A3).
M.FREE_REFRESH = {EXPOSED = true}
-- Porazka rzutu pakietu, w ktorym jest tez odswiezenie bez rzutu (Salwa Zgnilizna na cel z moim Odslonieciem):
-- false = porazka zabiera caly zestaw, tez odswiezenie (doslownie "porazka zabiera caly zestaw"); true = odswiezenie zostaje.
-- PYTANIE do autora (INTEGRACJA.md P1). W Laceratingu bez znaczenia (pakiet = 1 debuff).
M.FREE_SURVIVES_FAIL = false
-- Cel ma juz moj II tej rodziny: ponowne nalozenie II tez z rzutem (true) czy bez (false). PYTANIE (P2).
M.II_REFRESH_ROLLS = false   -- decyzja autora P2.5 (2026-11-30): ponowne II = odswiezenie bez rzutu

-- Pakiety: status-zadanie -> lista id rodzin (R.debuffFamilies, rejestr "moje_debuffy"). Jeden pakiet = jeden rzut.
M.PACKS = {
    AT_DREQ_BLEED = {"BLEEDING"},
    AT_DREQ_POISON = {"POISONED"},
    AT_DREQ_BURN = {"BURNING"},
    AT_DREQ_BANE = {"BANE"},
    AT_DREQ_SLOW = {"SLOWED"},
    AT_DREQ_EXPOSE = {"EXPOSED"},
    -- build 2: Salwa, jedno zadanie na zestaw = jeden rzut na przeciwnika; porazka = brak calego zestawu na tym celu
    AT_DREQ_BLOODMIST = {"BLEEDING", "SLOWED"},   -- AT_Volley_BloodMist (Krwawa mgla)
    AT_DREQ_ROT = {"POISONED", "EXPOSED"},        -- AT_Volley_Rot (Zgnilizna)
    AT_DREQ_EMBERBANE = {"BURNING", "BANE"},      -- AT_Volley_III_EmbersBane (Zar i niedola, pakiet 2)
}
-- BV2 build 8 (B18, decyzja autora runda 4): rzut Salwy BEZ ulatwienia (jeden k20, sukces od 7 = 70%); reszta z ulatwieniem.
M.NO_ADVANTAGE = {AT_DREQ_BLOODMIST = true, AT_DREQ_ROT = true, AT_DREQ_EMBERBANE = true}
-- Zadania Laceratinga (promocja rangi II dotyczy tylko ich).
M.LACERATING = {AT_DREQ_BLEED = true, AT_DREQ_POISON = true, AT_DREQ_BURN = true, AT_DREQ_BANE = true,
    AT_DREQ_SLOW = true, AT_DREQ_EXPOSE = true}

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
-- Jeden rzut z ulatwieniem. opts: {rng = fn(lo, hi), dc = 7, advantage = true}.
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

-- Nazwa statusu wyniku (dane: gen_droll_data.py). Format w napisie z %, zeby check_mod nie bral go za literal statu.
function M.ShowStatus(res)
    return ("AT_DROLL_%s_%02d"):format(res.ok and "OK" or "FAIL", res.kept)
end

-- Decyzja dla pakietu (czysta). fams: mapa id -> rodzina {id, I, II}; ids: lista id pakietu;
-- has: mapa id -> {I = bool, II = bool} (MOJE statusy na celu PRZED nalozeniem);
-- opts: {rng, promote = fn(fam) -> bool (Lacerating II), freeRefresh, freeSurvivesFail, iiRefreshRolls,
--        advantage = false (Salwa, B18; domyslnie z ulatwieniem)}.
-- Zwraca: {rolled = bool, roll = wynik|nil, apply = {nazwy}, lost = {nazwy}, items = {{id, status, kind}}}
--   kind: "new" (I), "promote" (I -> II), "refreshII" (II -> II), "free" (odswiezenie bez rzutu).
function M.Decide(fams, ids, has, opts)
    opts = opts or {}
    local freeRefresh = opts.freeRefresh or M.FREE_REFRESH
    local survives = opts.freeSurvivesFail
    if survives == nil then survives = M.FREE_SURVIVES_FAIL end
    local iiRolls = opts.iiRefreshRolls
    if iiRolls == nil then iiRolls = M.II_REFRESH_ROLLS end
    local out = {rolled = false, roll = nil, apply = {}, lost = {}, items = {}}
    local needRoll = false
    for _, id in ipairs(ids) do
        local fam = fams[id]
        if fam then
            local h = has[id] or {}
            local item = {id = id}
            if fam.II == nil then
                item.status = fam.I
                item.kind = (h.I and freeRefresh[id]) and "free" or "new"
            elseif h.II then
                item.status = fam.II
                item.kind = iiRolls and "refreshII" or "free"
            elseif h.I or (opts.promote and opts.promote(fam)) then
                item.status = fam.II
                item.kind = "promote"
            else
                item.status = fam.I
                item.kind = "new"
            end
            if item.kind ~= "free" then needRoll = true end
            out.items[#out.items + 1] = item
        end
    end
    local ok = true
    if needRoll then
        out.rolled = true
        out.roll = M.Roll({rng = opts.rng, advantage = opts.advantage})
        ok = out.roll.ok
    end
    for _, item in ipairs(out.items) do
        local keep = ok or (item.kind == "free" and survives)
        item.applied = keep
        if keep then out.apply[#out.apply + 1] = item.status else out.lost[#out.lost + 1] = item.status end
    end
    return out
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

local stats = {requests = 0, rolls = 0, ok = 0, fail = 0, free = 0, noCaster = 0, dead = 0, noShow = 0}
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

-- Moj status na celu: dane uzywaja HasStatus(...,context.Target,context.Source).
-- VERIFY: U.StatusSource (ST.DEBUFF.*.SOURCE PASS, raport 2026-11-26 22:44); nil = nie da sie odczytac -> samo HasStatus.
local function hasMine(target, caster, status)
    if status == nil or not U.HasStatus(target, status) then return false end
    local src = U.StatusSource(target, status)
    if src == nil then return true end
    return U.Guid(src) == U.Guid(caster)
end

local function hasMap(target, caster, ids)
    local has = {}
    for _, id in ipairs(ids) do
        local fam = FAMS[id]
        if fam then has[id] = {I = hasMine(target, caster, fam.I), II = fam.II ~= nil and hasMine(target, caster, fam.II)} end
    end
    return has
end

local function turnsFor(caster)
    if M.LONG_SHOW_PASSIVE and U.HasPassive(caster, M.LONG_SHOW_PASSIVE) then return 3 end
    return M.TURNS
end

-- Lacerating II (poz. 6): "na cel z INNYM moim debuffem nowy debuff wchodzi od razu na II". Nieaktywne, dopoki
-- Aktywne przy dowolnej pasywce z M.LACERATING_II_PASSIVES. Promocja nadal wymaga udanego rzutu.
local function hasLaceratingII(caster)
    for _, p in ipairs(M.LACERATING_II_PASSIVES) do
        if U.HasPassive(caster, p) then return true end
    end
    return false
end
M._hasLaceratingII = hasLaceratingII
-- "Cel ma moj debuff" (D8): dowolny status z rejestru (statuses.moj_debuff: rodziny lekkie I/II + AT_PRONE) ze zrodlem = caster.
-- except = zbior statusow pomijanych (np. nalozonych tym samym strzalem). Czysta wersja dla testow: M.AnyMine(list, hasFn).
function M.AnyMine(list, hasFn)
    for _, st in ipairs(list or {}) do
        if hasFn(st) then return true, st end
    end
    return false, nil
end

function M.HasAnyMine(target, caster, except)
    return M.AnyMine(R.myDebuffs or {}, function(st)
        if except and except[st] then return false end
        return hasMine(target, caster, st)
    end)
end
M.HasMine = function(target, caster, status) return hasMine(target, caster, status) end

local function laceratingPromote(caster, target)
    if not hasLaceratingII(caster) then return nil end
    return function(fam)
        for id, other in pairs(FAMS) do
            if id ~= fam.id and (hasMine(target, caster, other.I) or hasMine(target, caster, other.II)) then return true end
        end
        return false
    end
end
M._laceratingPromote = laceratingPromote

-- VERIFY: Osi.IsDead(obj) -> 1/0 (Osiris IsDead(_Char, 0|1), Gustav Act1_GOB_SpiderNest.txt:48). Brak = zywy.
local function isDead(obj)
    local ok, v = U.Osi("IsDead", obj)
    return ok and U.Truthy(v)
end

local function statExists(name)
    local ok, st = pcall(Ext.Stats.Get, name)
    return ok and st ~= nil
end

-- PUBLICZNE (Splitting, migracja 3). Jeden rzut na pakiet `ids` (lista id rodzin) dla pary strzelec -> cel.
-- opts: {why = napis do logu, promote = fn(fam) -> bool, show = bool (domyslnie M.SHOW), turns = liczba tur,
--        advantage = false (bez ulatwienia, Salwa B18),
--        has = mapa id -> {I, II} (stan PRZED nalozeniem; domyslnie odczyt z gry)}.
-- Zwraca decyzje (M.Decide) z polami: rolled, roll {a, b, kept, dc, ok}, apply, lost, items, show (nazwa statusu|nil).
-- Kontrakt: INTEGRACJA.md "Kontrakt RollAndApply".
function M.RollAndApply(caster, target, ids, opts)
    opts = opts or {}
    stats.requests = stats.requests + 1
    if isDead(target) then
        stats.dead = stats.dead + 1
        Log.Info(("debuffroll[%s]: cel %s martwy - bez rzutu"):format(tostring(opts.why), tostring(U.Guid(target))))
        return {rolled = false, apply = {}, lost = {}, items = {}, dead = true}
    end
    local has = opts.has or hasMap(target, caster, ids)
    local d = M.Decide(FAMS, ids, has, {promote = opts.promote, advantage = opts.advantage})
    if d.rolled then
        stats.rolls = stats.rolls + 1
        if d.roll.ok then stats.ok = stats.ok + 1 else stats.fail = stats.fail + 1 end
        local show = opts.show
        if show == nil then show = M.SHOW end
        if show then
            local name = M.ShowStatus(d.roll)
            if statExists(name) then
                -- najpierw wynik, potem debuff: kolejnosc napisow nad glowa i w dzienniku
                U.Osi("ApplyStatus", target, name, M.SHOW_SEC, 1, caster)
                d.show = name
            else
                stats.noShow = stats.noShow + 1
                Log.Warn("debuffroll: brak statusu wyniku", name, "(DC zmienione bez gen_droll_data.py?)")
            end
        end
    else
        stats.free = stats.free + 1
    end
    local sec = (opts.turns or turnsFor(caster)) * M.SEC_PER_TURN
    for i, status in ipairs(d.apply) do
        -- Osi.ApplyStatus(obj, status, durationSec, force, source). II zdejmuje I przez OnApplyFunctors (dane, bez zmian).
        -- Kolejne statusy z odstepem M.STAGGER_MS, zeby kazdy mial wlasny napis nad glowa (wynik rzutu jest pierwszy).
        local delay = M.NO_STAGGER and 0 or (i - 1 + (d.show and 1 or 0)) * (M.STAGGER_MS or 0)   -- NO_STAGGER: runner testow
        local function apply() U.Osi("ApplyStatus", target, status, sec, 1, caster) end
        if delay <= 0 or not pcall(Ext.Timer.WaitFor, delay, apply) then apply() end
    end
    local g = U.Guid(target)
    d.caster, d.target, d.why = U.Guid(caster), g, opts.why
    last[g] = d
    lastAny = d
    Log.Info(("debuffroll[%s]: %s -> %s, %s, nalozone: %s, utracone: %s"):format(tostring(opts.why), tostring(d.caster),
        tostring(g), M.Describe(d.roll), #d.apply > 0 and table.concat(d.apply, ",") or "-",
        #d.lost > 0 and table.concat(d.lost, ",") or "-"))
    return d
end

-- Pozostale tury statusu. VERIFY (R4): Osi.GetStatusTurns(obj, status, _Turns) (Gustav Act1_UND_KuoToaGod_Combat.txt:66);
-- SE zwraca parametr wyjsciowy jako wynik. nil = nie da sie odczytac (wtedy bez przedluzenia, log).
function M.StatusTurns(obj, status)
    local ok, v = U.Osi("GetStatusTurns", obj, status)
    return ok and tonumber(v) or nil
end

-- Lacerating III: przedluza moje debuffy na celu (ponowne ApplyStatus z czasem (tury + extra) * 6 s).
-- Ponowne nalozenie II: OnApplyFunctors zdejmuje I, ktorego juz nie ma (bez skutku). Zwraca liste "status:tury".
function M.ExtendMine(caster, target, extra)
    extra = extra or M.LACERATING_III_EXTRA
    local done, unread = {}, 0
    for _, fam in pairs(FAMS) do
        for _, status in ipairs({fam.I, fam.II or false}) do
            if status and hasMine(target, caster, status) then
                local t = M.StatusTurns(target, status)
                if t == nil then
                    unread = unread + 1
                elseif t > 0 then
                    U.Osi("ApplyStatus", target, status, (t + extra) * M.SEC_PER_TURN, 1, caster)
                    done[#done + 1] = status .. ":" .. t .. "->" .. (t + extra)
                end
            end
        end
    end
    stats.extended = (stats.extended or 0) + #done
    Log.Info(("debuffroll[lacerating III]: %s -> %s, przedluzone: %s%s"):format(tostring(U.Guid(caster)), tostring(U.Guid(target)),
        #done > 0 and table.concat(done, ",") or "-", unread > 0 and (" (nie odczytano tur: %d, R4)"):format(unread) or ""))
    return done, unread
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
    local promote = M.LACERATING[status] and laceratingPromote(causee, obj) or nil
    local d = M.RollAndApply(causee, obj, ids, {why = status, promote = promote, advantage = not M.NO_ADVANTAGE[status]})
    if M.LACERATING[status] and not (d and d.dead) and U.HasPassive(causee, M.LACERATING_III_PASSIVE) then
        -- po nalozeniu debuffa z tego strzalu (z odstepem napisow); NO_STAGGER (testy): od razu
        local n = d and #d.apply or 0
        local delay = M.NO_STAGGER and 0 or (n + 1) * (M.STAGGER_MS or 0) + 150
        local function ext() M.ExtendMine(causee, obj) end
        if delay <= 0 or not pcall(Ext.Timer.WaitFor, delay, ext) then ext() end
    end
    return d
end

-- StatusApplied (object, status, causee, storyActionID): Core/Events.lua (Gustav Act1_CHA_Chapel.txt:2357).
-- causee = strzelec dla statusu z SpellSuccess na cel (AT_WatchLog 23:01: AT_ACE_MARK, cause = postac AT).
-- VERIFY F13: StatusApplied przychodzi dla statusu z czasem 0.
Events.On("StatusApplied", function(obj, status, causee) M.OnRequest(obj, status, causee) end)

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
            Log.Info(("at_droll: ostatnio [%s] %s -> %s: %s, nalozone %s, utracone %s, wynik %s"):format(tostring(d.why),
                tostring(d.caster), tostring(d.target), M.Describe(d.roll), table.concat(d.apply, ","),
                table.concat(d.lost, ","), tostring(d.show)))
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

return M
