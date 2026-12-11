-- Runner testow: !at_test [static|state|live|combo|all] [filtr]  (domyslnie static+state)
-- Start tylko poza walka i poza dialogiem. live/combo ida w prawdziwej walce z wrogim manekinem
-- (SetRelationTemporaryHostile + EnterCombat); przypadek bez walki albo bez tury postaci = SKIP z powodem.
-- Pierwszy rzut w walce mierzy, czy Osi.UseSpell pobiera koszt (cost=game) czy runner musi go odjac (cost=runner).
-- Sprzatanie zawsze (pcall): manekiny, boosty, statusy AT_ i zasoby postaci wracaja do stanu sprzed testu.
-- Raport: Ext.IO.SaveFile(AT_TestReport.json) -> %LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\
-- Wzorce Osiris (plik:linia): UnpackedData\Gustav\Mods\<mod>\Story\RawFiles\Goals\*.txt
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local B = Ext.Require("Core/BuildInfo.lua")
local R = Ext.Require("Core/Registry.lua")
-- Runner nie zna mechanik: mechaniki (przez swoje pliki Tests/Cases/*.lua) dopinaja haki T.Hook(...) i pomiar kosztu
-- T.SetCostProbe(...). Dzieki temu Tests/TestRunner.lua nie zalezy od Mechanics/* (budowa od zera, P0).

local T = {}

-- Haki: startCase (przed kazdym przypadkiem), prepTricks (po zmianie puli przez runner), cleanup (sprzatanie po testach),
-- actionSpent (po ctx:SpendAction: akcja zuzyta, np. Szybkie sztuczki odswiezaja prog).
local hooks = {startCase = {}, prepTricks = {}, cleanup = {}, actionSpent = {}}
function T.Hook(name, fn)
    assert(hooks[name], "nieznany hak " .. tostring(name))
    table.insert(hooks[name], fn)
end
local function runHooks(name, ...)
    for _, fn in ipairs(hooks[name]) do
        local ok, err = pcall(fn, ...)
        if not ok then Log.Error("hak", name, "blad:", err) end
    end
end

-- Pomiar kosztu UseSpell (raz na przebieg live/combo): spell kosztujacy 1 Trick i akcje, status potwierdzajacy rzut,
-- before/after = przygotowanie i sprzatanie (np. wymuszony rzut k20). Bez pomiaru: cost=? (testy kosztu N/A).
local costProbe = nil
function T.SetCostProbe(def) costProbe = def end
T.TIERS = {"static", "state", "live", "combo"}
local cases = {static = {}, state = {}, live = {}, combo = {}}
local running = false
function T.IsRunning() return running end
-- Id przypadkow poziomu (testy state: rejestracja przypadkow live/combo bez gry)
function T.CaseIds(tier)
    local out = {}
    for _, c in ipairs(cases[tier] or {}) do out[#out + 1] = c.id end
    return out
end   -- Watch: rzuty z testow bez werdyktu kosztu (U3)

local COMBAT_START_MS = 8000     -- czekanie na IsInCombat po EnterCombat
local MY_TURN_MS = 45000         -- czekanie na ture postaci
local NEXT_TURN_MS = 90000       -- EndTurn -> ponownie tura postaci
local POLL_MS = 250

-- ---------------------------------------------------------------- GUID i zdarzenia (przez dispatcher Events)
-- Osiris podaje GUID jako "<Nazwa>_<uuid>" albo sam uuid; porownujemy po uuid.
local function guid(s)
    if s == nil then return nil end
    s = tostring(s)
    return s:match("(%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x)$") or s
end
T.Guid = guid

local turns = {owner = nil, count = {}, ended = {}, round = 0, trace = {}}   -- TurnStarted/TurnEnded/runda, slad do diagnostyki
local castLog = {}                         -- UsingSpellOnTarget w trakcie testu
local logging = false

local function trace(s)
    table.insert(turns.trace, s)
    if #turns.trace > 40 then table.remove(turns.trace, 1) end
end

Events.On("TurnStarted", function(char)
    local g = guid(char)
    turns.owner = g
    turns.count[g] = (turns.count[g] or 0) + 1
    trace("start " .. g:sub(1, 8))
end)

Events.On("TurnEnded", function(char)
    local g = guid(char)
    turns.ended[g] = (turns.ended[g] or 0) + 1
    trace("end " .. g:sub(1, 8))
end)

Events.On("CombatRoundStarted", function(_, round)
    turns.round = tonumber(round) or (turns.round + 1)
    trace("runda " .. tostring(round))
end)

Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if not logging then return end
    table.insert(castLog, {caster = guid(caster), target = guid(target), spell = tostring(spell), t = Ext.Utils.MonotonicTime()})
end)

-- ---------------------------------------------------------------- rejestr
-- Wpis rejestru spella albo jego kontenera (warianty nie maja wlasnego wpisu).
function T.Spell(name)
    if R.spells[name] then return R.spells[name] end
    for _, s in pairs(R.spells) do
        for _, v in ipairs(s.warianty or {}) do if v == name then return s end end
    end
    return nil
end

-- Poziom klasy, od ktorego jest spell albo pasywka (rejestr: poziom).
function T.Lvl(name)
    local s = T.Spell(name)
    if s then return s.poziom or 1 end
    if R.passives[name] then return R.passives[name].poziom or 1 end
    local it = (R.interrupts or {})[name]   -- od 2026-11-26 pusta (mod nie ma interruptow)
    if it then return it.poziom or 1 end
    return 1
end

-- Koszt w Trikach z napisu UseCosts ("ActionPoint:1;AT_Tricks:2" -> 2)
function T.TrickCost(costs)
    local n = tostring(costs or ""):match(C.RESOURCE_NAME .. ":(%d+)")
    return tonumber(n) or 0
end

-- Koszt per wariant (pakiet 2: Rozdanie/Deszcz z Porazeniem maja wlasny koszt, rejestr koszt_wariantow): U.TricksCost.
function T.SpellTricks(name) return U.TricksCost(name) end

-- Zdarzenia UsingSpellOnTarget danego spella (z listy z RawCast)
function T.Fired(fired, spell)
    local out = {}
    for _, e in ipairs(fired or {}) do if e.spell == spell then out[#out + 1] = e end end
    return out
end

-- def: {id, name, layer, flaky, needsAT, minLevel, needsCombat, timeout=ms, run=function(ctx, done)}
-- live/combo: needsCombat domyslnie true (false = przypadek, ktory musi isc poza walka; idzie pierwszy).
function T.Add(tier, def)
    assert(cases[tier], "nieznany poziom " .. tostring(tier))
    def.tier = tier
    def.flaky = def.flaky or tier == "live" or tier == "combo"
    if def.needsCombat == nil then def.needsCombat = tier == "live" or tier == "combo" end
    table.insert(cases[tier], def)
end

-- Wersja synchroniczna: check(ctx) zwraca status, expected, actual, message (albo nic, gdy raportuje sam).
function T.AddSync(tier, def)
    local check = def.check
    def.run = function(ctx, done)
        local st, exp, act, msg = check(ctx)
        if st then ctx:Report(def.id, def.name, st, exp, act, msg) end
        done()
    end
    T.Add(tier, def)
end

-- Kroki asynchroniczne po kolei: steps = {function(next) ... next() end, ...}; blad w kroku = FAIL i done().
function T.Seq(ctx, steps, done)
    local i = 0
    local function nxt()
        i = i + 1
        if i > #steps then return done() end
        local ok, err = pcall(steps[i], nxt)
        if not ok then
            ctx:Report((ctx.current and ctx.current.id or "?") .. ".LUA", "blad Lua (krok " .. i .. ")", "FAIL", nil, nil, tostring(err))
            done()
        end
    end
    nxt()
end

-- ---------------------------------------------------------------- kontekst
local Ctx = {}
Ctx.__index = Ctx

local function newCtx(char)
    local amount = U.GetResource(char)
    local ap = U.GetResource(char, C.VANILLA_RESOURCES.ActionPoint)
    local bap = U.GetResource(char, C.VANILLA_RESOURCES.BonusActionPoint)
    local st = U.ListATStatuses(char)
    return setmetatable({
        char = char, g = guid(char), classLevel = U.GetClassLevel(char), results = {}, dummies = {}, boosts = {},
        forced = {}, toggled = {}, used = {}, diag = {}, measures = {},
        costPath = nil, apPath = nil, eventsWork = nil,
        snapshot = {tricks = amount, ap = ap, bap = bap, statuses = st},
    }, Ctx)
end

function Ctx:Diag(fmt, ...)
    local s = select("#", ...) > 0 and fmt:format(...) or fmt
    table.insert(self.diag, s)
    Log.Info("test:", s)
end

-- Surowe pomiary silnika (2026-12-11, testy na wlaczonej grze): tabela danych pod id przypadku, do raportu (pole measurements)
-- i do logu [AT] (jedna linia JSON). Kolejne pomiary pod tym samym id dopisywane jako lista.
function Ctx:Measure(id, data)
    local ok, j = pcall(Ext.Json.Stringify, data)
    Log.Info("measure", id, ok and j or tostring(data))
    local list = self.measures[id] or {}
    list[#list + 1] = data
    self.measures[id] = list
end

function Ctx:Report(id, name, status, expected, actual, message)
    local def = self.current or {}
    if self.token ~= self.reportToken then return end   -- spozniony wynik po timeoucie
    local live = def.tier == "live" or def.tier == "combo"
    table.insert(self.results, {
        id = id, tier = def.tier, layer = def.layer or "-", name = name or def.name or id, status = status,
        expected = expected ~= nil and tostring(expected) or nil, actual = actual ~= nil and tostring(actual) or nil,
        message = message, flaky = def.flaky or false,
        cost = live and (self.costPath and ("cost=" .. self.costPath) or "cost=n/d") or nil,
        combat = live and U.InCombat(self.char) or nil,
    })
end

function Ctx:Check(id, name, cond, expected, actual, message)
    self:Report(id, name, cond and "PASS" or "FAIL", expected, actual, message)
    return cond
end

function Ctx:Skip(id, name, message) self:Report(id, name, "SKIP", nil, nil, message) end

-- Funkcja powyzej obecnego poziomu: SKIP "wymaga poz. X" zamiast FAIL. true = mozna testowac.
function Ctx:Gate(level, id, name)
    if self.classLevel >= level then return true end
    self:Skip(id, name, ("wymaga poz. %d (postac AT %d)"):format(level, self.classLevel))
    return false
end

-- N/A: z zalozenia nie da sie sprawdzic przez Osi.UseSpell (koszt/akcja przy cost=runner). Oddzielone od SKIP.
-- Prawdziwa sciezka kosztu: !at_watch (Tests/Watch.lua); koszty w danych: S.COSTS.*.
function Ctx:NA(id, name, message) self:Report(id, name, "N/A", nil, nil, message) end

-- Czysty koszt (ile zabral skill): sensowny tylko przy cost=game.
function Ctx:CheckCost(id, name, cond, expected, actual, message)
    if self.costPath ~= "game" then
        return self:NA(id, name, "cost=" .. tostring(self.costPath) .. ": UseSpell nie pobiera kosztu; dane: S.COSTS.*, gra: !at_watch")
    end
    return self:Check(id, name, cond, expected, actual, message)
end

-- Bilans Trickow ze zwrotem (zwrot robia dane): wazny w obu sciezkach (przy cost=runner koszt odjal runner).
function Ctx:CheckTricks(id, name, cond, expected, actual, message)
    local m = self.costPath == "runner" and ("cost=runner (koszt odjal runner; mierzony tylko zwrot)" .. (message and ("; " .. message) or "")) or message
    return self:Check(id, name, cond, expected, actual, m)
end

-- Koszt akcji: wazny tylko w walce i gdy UseSpell pobiera akcje.
function Ctx:CheckAction(id, name, cond, expected, actual, message)
    if not U.InCombat(self.char) then return self:Skip(id, name, "poza walka akcje sie nie zuzywaja") end
    if self.apPath ~= "game" then return self:NA(id, name, "ap=" .. tostring(self.apPath) .. ": UseSpell nie pobiera akcji; gra: !at_watch") end
    return self:Check(id, name, cond, expected, actual, message)
end

-- Blokada (raz na ture / walke): czy rzut w ogole poszedl. fired = zdarzenia z RawCast (filtr: ostatni spell).
function Ctx:CheckBlocked(id, name, fired, tricksBefore, message)
    fired = T.Fired(fired, self.lastSpell)
    if self.eventsWork then
        return self:Check(id, name, #fired == 0, "brak rzutu", #fired .. " zdarzen UsingSpellOnTarget", message)
    end
    if self.costPath == "game" then
        return self:Check(id, name, self:Tricks() == tricksBefore, tricksBefore, self:Tricks(), message)
    end
    return self:Skip(id, name, "nie da sie rozpoznac rzutu (brak UsingSpellOnTarget i cost=" .. tostring(self.costPath) .. ")")
end

function Ctx:Wait(ms, fn)
    local token = self.token
    Ext.Timer.WaitFor(ms, function()
        if token ~= self.token then return end
        local ok, err = pcall(fn)
        if not ok then
            self:Report((self.current and self.current.id or "?") .. ".LUA", "blad Lua", "FAIL", nil, nil, tostring(err))
            if self.doneFn then self.doneFn() end
        end
    end)
end

-- cond() co POLL_MS do skutku albo timeoutu; cb(true|false)
function Ctx:Poll(timeout, cond, cb)
    local left = timeout
    local function step()
        if cond() then return cb(true) end
        left = left - POLL_MS
        if left <= 0 then return cb(false) end
        self:Wait(POLL_MS, step)
    end
    step()
end

-- ---------------------------------------------------------------- manekiny (wrogie)
-- Wrogosc: Osi.SetRelationTemporaryHostile(a, b) (Gustav Act1_GOB_SpiderNest.txt:979).
-- VERIFY: czy relacja tymczasowa wystarcza warunkom Enemy() w danych (skoki Splittinga).
function Ctx:MakeHostile(d)
    U.Osi("SetRelationTemporaryHostile", d, self.char)
    U.Osi("SetRelationTemporaryHostile", self.char, d)
    if U.InCombat(self.char) then U.Osi("EnterCombat", d, self.char) end   -- Gustav Act1_CHA_Chapel.txt:2106
end

-- Manekiny: n sztuk przed postacia (cache na caly przebieg), kazdy kolejny 2,5 m od poprzedniego:
-- wszystkie w promieniu skoku Splittinga (TargetRadius 18, Spell_Projectile.txt:240) od pierwszego.
-- cb(lista) albo cb(nil, powod).
-- Osi.CreateAt(template, x, y, z, temporary, playSpawn, event) -> guid (Gustav Act1_DEN_Apprentice.txt:1220)
function Ctx:Dummies(n, cb)
    local need = n - #self.dummies
    if need <= 0 then return cb(self.dummies) end
    local x, y, z = U.Position(self.char)
    if x == nil then return cb(nil, "Osi.GetPosition nieudane") end
    for _ = 1, need do
        local k = #self.dummies + 1
        local okc, g = U.Osi("CreateAt", C.TEMPLATES.DUMMY, x + 3.0 + 2.5 * (k - 1), y, z + 1.0, 1, 0, "")
        if okc and g then
            table.insert(self.dummies, g)
            -- VERIFY: Osi.AddBoosts(target, boosts, cause, source); IncreaseMaxHP = boost vanilli
            U.Osi("AddBoosts", g, "IncreaseMaxHP(500)", C.TEST_BOOST_CAUSE, g)
            -- 2026-12-05: manekin bez ruchu, akcji i reakcji (tylko testy). W turze manekina AI ruszalo sie, postac wyprowadzala
            -- atak okazyjny (reakcja: gra czekala ~80 s na gracza, Tempo dawalo +1 Trick i psulo C2.LASTTRICK).
            -- Wzorzec boostow: Shared Status_BOOST.txt:266 SURPRISED. Zaden test nie kaze manekinowi atakowac.
            U.Osi("AddBoosts", g, C.DUMMY_FREEZE, C.TEST_BOOST_CAUSE, g)
            if self.hostile then self:MakeHostile(g) end   -- wrogi dopiero, gdy test potrzebuje walki
        end
    end
    self:Wait(1500, function()
        for _, d in ipairs(self.dummies) do U.Osi("SetHitpointsPercentage", d, 100.0) end   -- Gustav Act1_DEN_Apprentice.txt:283
        if #self.dummies < n then return cb(nil, "Osi.CreateAt nie utworzyl manekina (template " .. C.TEMPLATES.DUMMY .. ")") end
        -- U17 (2026-12-03): manekin na polce / daleko od reszty = test strefy i skokow niemiarodajny -> SKIP zamiast FAIL
        local bad = self:LayoutProblem(n)
        if bad then return cb(nil, "teren: " .. bad .. " (przestaw postac na plaski, otwarty teren)") end
        cb(self.dummies)
    end)
end

Ctx.LAYOUT_MAX_DY = 1.5   -- m roznicy wysokosci manekina wzgledem postaci
Ctx.LAYOUT_MAX_D1 = 7.0   -- m od 1. manekina (uklad co 2,5 m: m3 = 5 m; skok Rozszczepionego 9 m)
function Ctx:LayoutProblem(n)
    local _, cy = U.Position(self.char)
    for i = 1, math.min(n, #self.dummies) do
        local d = self.dummies[i]
        local _, y = U.Position(d)
        if cy and y and math.abs(y - cy) > Ctx.LAYOUT_MAX_DY then
            return ("m%d %.1f m wyzej/nizej od postaci"):format(i, y - cy)
        end
        local d1 = i > 1 and U.Distance(self.dummies[1], d) or 0
        if d1 and d1 > math.max(Ctx.LAYOUT_MAX_D1, 2.5 * (n - 1) + 0.5) then return ("m%d %.1f m od m1"):format(i, d1) end
    end
    return nil
end

-- Pozycje i odleglosci manekinow (diagnostyka Splittinga). Zwraca opis i max dystans od 1. manekina.
function Ctx:DummyLayout(list)
    local parts, maxd = {}, 0
    for i, d in ipairs(list) do
        local x, y, z = U.Position(d)
        local dc = U.Distance(self.char, d)
        local d1 = i > 1 and U.Distance(list[1], d) or 0
        if d1 and d1 > maxd then maxd = d1 end
        parts[#parts + 1] = ("m%d (%.1f, %.1f, %.1f) od postaci %.1f m, od m1 %.1f m, wrog %s"):format(i, x or 0, y or 0, z or 0,
            dc or -1, d1 or -1, tostring(U.IsEnemy(d, self.char)))
    end
    return table.concat(parts, "; "), maxd
end

-- Zdejmuje wszystkie statusy AT_ z manekina (miedzy testami).
function Ctx:CleanDummy(d)
    local st = U.ListATStatuses(d)
    for s in pairs(st) do U.Osi("RemoveStatus", d, s) end
end

-- Status ze zrodlem = postac. Osi.ApplyStatus(target, status, durationSec, force, source)
-- (Gustav Act1_CAMP_GoblinHuntCelebration: ApplyStatus(_Victim, "ASTARION_WEAK", -1.0, 1, ...)); 6 s = 1 tura
function Ctx:Apply(target, status, turns)
    return U.Osi("ApplyStatus", target, status, (turns or 2) * 6.0, 1, self.char)
end

function Ctx:Boost(target, boost)
    local ok, err = U.Osi("AddBoosts", target, boost, C.TEST_BOOST_CAUSE, self.char)
    if ok then table.insert(self.boosts, {target, boost}) end
    return ok, err
end

-- ---------------------------------------------------------------- walka i tura
-- Walka: wrogi manekin + Osi.EnterCombat(manekin, postac) (Gustav Act1_CHA_Chapel.txt:2106), potem tura postaci,
-- potem (raz na przebieg) pomiar sciezki kosztu. cb(true) albo cb(false, powod).
function Ctx:EnsureCombat(cb)
    if self.combatFailed then return cb(false, self.combatFailed .. " (jak wyzej)") end
    local function fail(why)
        if not U.InCombat(self.char) then self.combatFailed = why end
        cb(false, why)
    end
    self:Dummies(1, function(l, why)
        if not l then return fail(why) end
        local function afterCombat()
            self:WaitMyTurn(MY_TURN_MS, function(ok, why2)
                if not ok then return fail(why2) end
                if self.costPath then return cb(true) end
                self:ProbeCost(l[1], function() cb(true) end)
            end)
        end
        if not self.hostile then
            self.hostile = true
            for _, d in ipairs(self.dummies) do self:MakeHostile(d) end
        end
        if U.InCombat(self.char) then return afterCombat() end
        for _, d in ipairs(l) do U.Osi("EnterCombat", d, self.char) end
        self:Poll(COMBAT_START_MS, function() return U.InCombat(self.char) end, function(ok)
            if not ok then
                return fail(("walka nie wystartowala po EnterCombat (IsEnemy manekin-postac = %s)"):format(tostring(U.IsEnemy(l[1], self.char))))
            end
            self:Diag("walka: start (IsEnemy = %s)", tostring(U.IsEnemy(l[1], self.char)))
            afterCombat()
        end)
    end)
end

local function isMyTurnNow(ctx)
    local t = U.IsMyTurn(ctx.char)
    if t ~= nil then return t end
    return turns.owner == ctx.g
end

-- Tury innych postaci druzyny (sterowanych przez gracza) konczy runner: Osi.EndTurn (Gustav Act1_FOR_ThayanCellar.txt:321)
local function endPartyTurns(ctx)
    local o = turns.owner
    if o == nil or o == ctx.g then return end
    for _, p in ipairs(U.PartyMembers()) do
        if guid(p) == o then U.Osi("EndTurn", p) return end
    end
end

function Ctx:WaitMyTurn(timeout, cb)
    if not U.InCombat(self.char) then return cb(false, "postac nie jest w walce") end
    self:Poll(timeout, function()
        endPartyTurns(self)
        return isMyTurnNow(self)
    end, function(ok)
        if ok then return cb(true) end
        cb(false, ("nie doczekano tury postaci w %d s (IsActiveCombatTurn = %s, ostatni TurnStarted = %s)"):format(
            timeout // 1000, tostring(U.IsMyTurn(self.char)), tostring(turns.owner)))
    end)
end

-- Konczy ture postaci i czeka na nastepna (np. drugi Aimed, OncePerTurn).
-- Sygnal: TurnStarted postaci po EndTurn albo nowa runda (CombatRoundStarted) i znow jej tura.
-- Raport 21:59: EndTurn nie dal nowej tury w 90 s; slad zdarzen tury idzie do powodu SKIP i diagnostics.
function Ctx:NextTurn(cb)
    if not U.InCombat(self.char) then return cb(false, "postac nie jest w walce") end
    local n0, e0, r0 = turns.count[self.g] or 0, turns.ended[self.g] or 0, turns.round
    turns.trace = {}
    local sawOther, retried = false, false
    local okEnd, errEnd = U.Osi("EndTurn", self.char)
    local t0 = Ext.Utils.MonotonicTime()
    self:Poll(NEXT_TURN_MS, function()
        endPartyTurns(self)
        local mine = isMyTurnNow(self)
        if not mine then sawOther = true end
        -- brak TurnEnded postaci po 5 s: jedna ponowna proba EndTurn
        if not retried and (turns.ended[self.g] or 0) == e0 and Ext.Utils.MonotonicTime() - t0 > 5000 then
            retried = true
            U.Osi("EndTurn", self.char)
        end
        return (turns.count[self.g] or 0) > n0 or (sawOther and mine) or (turns.round > r0 and mine and sawOther)
    end, function(ok)
        local tr = ("EndTurn %s, TurnEnded postaci %s, runda %d -> %d, inna tura %s, IsActiveCombatTurn %s, slad: %s"):format(
            okEnd and "ok" or ("blad " .. tostring(errEnd)), tostring((turns.ended[self.g] or 0) > e0), r0, turns.round,
            tostring(sawOther), tostring(U.IsMyTurn(self.char)), table.concat(turns.trace, " | "))
        self:Diag("NextTurn: %s", tr)
        if ok then self.used = {} return cb(true) end
        cb(false, ("nie doczekano nastepnej tury postaci w %d s (%s)"):format(NEXT_TURN_MS // 1000, tr))
    end)
end

function Ctx:UsedThisTurn(spell) return self.used[spell] == (turns.count[self.g] or 0) end

-- Spelle z Cooldown OncePerTurn w danych (wypelnia rejestr: R.lists.ONCE_PER_TURN, jesli jest).
local ONCE_PER_TURN = U.SetOf((R.lists or {}).ONCE_PER_TURN or {})

-- Gdy spell OncePerTurn byl juz w tej turze: nastepna tura, potem cb(true|false, powod).
-- Raport 21:59: Osi.UseSpell omija Cooldown, wiec domyslnie bez czekania (USESPELL_RESPECTS_COOLDOWN = false).
local USESPELL_RESPECTS_COOLDOWN = false
function Ctx:FreshTurnFor(spell, cb)
    if not USESPELL_RESPECTS_COOLDOWN then return cb(true) end
    if not (ONCE_PER_TURN[spell] and U.InCombat(self.char) and self:UsedThisTurn(spell)) then return cb(true) end
    self:NextTurn(cb)
end

-- ---------------------------------------------------------------- zasoby
function Ctx:Tricks() return (U.GetResource(self.char)) end
function Ctx:AP() return (U.GetResource(self.char, C.VANILLA_RESOURCES.ActionPoint)) end

-- Start z max - 2 (zwrot ponad pule jest niemozliwy), akcja i bonusowa = 1.
function Ctx:PrepTricks()
    local _, max = U.GetResource(self.char)
    if max then U.SetResource(self.char, math.max(0, max - 2)) end
    U.SetResource(self.char, 1, C.VANILLA_RESOURCES.ActionPoint)
    U.SetResource(self.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
    runHooks("prepTricks", self.char)   -- np. Tarcza: zmiana puli przez runner to nie wydanie Tricka
end

-- Zuzycie akcji przed rzutem (Szybkie sztuczki bez przelacznika, 2026-12-10: doplata dziala dopiero przy 0 akcji).
-- Akcja 1 -> prawdziwy zwykly atak w cel d (rejestr: zwykle_ataki); Osi.UseSpell moze nie pobrac akcji (pomiar ap=runner), wtedy
-- akcja zerowana recznie. Potem hak actionSpent i krotka pauza. Akcja juz 0 = bez ataku. cb(info) z opisem drogi.
-- Uwaga: trafiony zwykly atak daje +1 Trick raz na runde (Tempo) - mierz Tricki dopiero po SpendAction.
Ctx.SPEND_ATTACK_MS = 2500
Ctx.SPEND_SETTLE_MS = 400
function Ctx:SpendAction(d, cb)
    local function finish(how)
        local ap = self:AP()
        if ap ~= nil and ap > 0 then
            U.SetResource(self.char, 0, C.VANILLA_RESOURCES.ActionPoint)
            how = how .. ", akcja zerowana recznie"
        end
        runHooks("actionSpent", self.char)
        self:Wait(self.SPEND_SETTLE_MS, function() cb(how) end)
    end
    if (self:AP() or 0) <= 0 then return finish("akcja juz zuzyta") end
    local atk = (R.basicAttacks or {})[1] or "Projectile_MainHandAttack"
    if d == nil then return finish("bez celu") end
    self:RawCast(atk, d, self.SPEND_ATTACK_MS, function(ok, why)
        finish(ok and ("zwykly atak " .. atk) or ("atak nieudany: " .. tostring(why)))
    end)
end

-- ---------------------------------------------------------------- trafienie / pudlo
-- Trafienie: boosty postaci. VERIFY: RollBonus(Attack,X) i Advantage(AttackRoll) jako boost Osi
function Ctx:ForceHit()
    self:Unforce()
    for _, b in ipairs({"RollBonus(Attack,50)", "Advantage(AttackRoll)"}) do
        local ok = U.Osi("AddBoosts", self.char, b, C.TEST_BOOST_CAUSE, self.char)
        if ok then table.insert(self.forced, {self.char, b}) end
    end
end

-- Pudlo: KP +100 na manekinie (boost vanilli AC(x): Shared Passive.txt:836). Potwierdzenie: odczyt KP
-- (U.ArmorClass: Armor.ArmorClass, zapas Stats.ArmorClass) albo wzrost liczby boostow typu AC (BoostsContainer).
-- Nic nieczytelne: zrzut pol do diagnostics i SKIP. cb(true, opis) albo cb(false, powod).
function Ctx:ForceMiss(d, cb)
    self:Unforce()
    local ac0, src = U.ArmorClass(d)
    local b0 = U.BoostCount(d, "AC")
    local ok, err = U.Osi("AddBoosts", d, "AC(100)", C.TEST_BOOST_CAUSE, self.char)
    if not ok then return cb(false, "Osi.AddBoosts(AC(100)) blad: " .. tostring(err)) end
    table.insert(self.forced, {d, "AC(100)"})
    self:Wait(300, function()
        local ac1 = U.ArmorClass(d)
        local b1 = U.BoostCount(d, "AC")
        if ac0 and ac1 then
            if ac1 >= ac0 + 50 then return cb(true, ("KP %d -> %d (%s)"):format(ac0, ac1, src)) end
            return cb(false, ("boost AC(100) nie dziala: KP %d -> %d (%s)"):format(ac0, ac1, src))
        end
        if b0 and b1 and b1 > b0 then
            return cb(true, ("KP nieczytelne; boost AC na manekinie: %d -> %d (BoostsContainer)"):format(b0, b1))
        end
        if not self.dumpedArmor then
            self.dumpedArmor = true
            local names = U.ComponentNames(d)
            self:Diag("KP nieczytelne. Komponenty manekina: %s", names and table.concat(names, ",") or "brak (GetAllComponentNames)")
            local e = U.Entity(d)
            for _, comp in ipairs({"Armor", "Stats", "BoostsContainer"}) do
                local okc, v = pcall(function() return e[comp] end)
                self:Diag("zrzut %s: %s", comp, (okc and v ~= nil) and U.Dump(v, 1200) or "brak komponentu")
            end
        end
        cb(false, ("KP i boost nieczytelne (Armor.ArmorClass, Stats.ArmorClass, BoostsContainer %s -> %s; pola w diagnostics)"):format(tostring(b0), tostring(b1)))
    end)
end

-- VERIFY: Osi.RemoveBoosts(target, boosts, removeOnlyFirst, cause, source)
function Ctx:Unforce()
    for _, b in ipairs(self.forced or {}) do U.Osi("RemoveBoosts", b[1], b[2], 0, C.TEST_BOOST_CAUSE, self.char) end
    self.forced = {}
end

-- ---------------------------------------------------------------- rzut
-- Osi.UseSpell(caster, spell, target) (Gustav Act1_DEN_HarpyMeal.txt:444). cb(ok, powod, zdarzenia UsingSpellOnTarget).
function Ctx:RawCast(spell, target, waitMs, cb)
    local mark = #castLog + 1
    logging = true
    local ok, err = U.Osi("UseSpell", self.char, spell, target)
    if not ok then return cb(false, "Osi.UseSpell nieudane: " .. tostring(err), {}) end
    self.used[spell] = turns.count[self.g] or 0
    self.lastSpell = spell
    self:Wait(waitMs or 4000, function()
        local fired = {}
        for i = mark, #castLog do
            local e = castLog[i]
            if e.caster == self.g then fired[#fired + 1] = e end
        end
        cb(true, nil, fired)
    end)
end

-- Rzut z kosztem: przy cost=runner runner odejmuje koszt Trickow z rejestru przed rzutem.
function Ctx:Cast(spell, target, waitMs, cb)
    if self.costPath == "runner" then
        local c, a = T.SpellTricks(spell), self:Tricks()
        if c > 0 and a then U.SetResource(self.char, a - c) end
    end
    self:RawCast(spell, target, waitMs, cb)
end

-- Pomiar: czysty manekin, wymuszone trafienie, spell z T.SetCostProbe (koszt 1 Trick + akcja, bez zwrotu).
function Ctx:ProbeCost(d, cb)
    if costProbe == nil then
        self.costPath, self.apPath = "?", "?"
        self:Diag("pomiar kosztu: brak T.SetCostProbe (zaden skill go nie ustawil)")
        return cb()
    end
    local P = costProbe
    self:CleanDummy(d) self:PrepTricks() self:ForceHit()
    local a, ap = self:Tricks(), self:AP()
    if P.before then pcall(P.before) end
    self:RawCast(P.spell, d, 4000, function(ok, why, fired)
        if P.after then pcall(P.after) end
        local a1, ap1 = self:Tricks(), self:AP()
        fired = T.Fired(fired, P.spell)
        local castSeen = #fired > 0 or (P.status ~= nil and U.HasStatus(d, P.status))
        self.eventsWork = #fired > 0
        if not ok or not castSeen then
            self.costPath, self.apPath = "?", "?"
            self:Report("L2.COST_PROBE", "pomiar kosztu UseSpell", "FAIL", "rzut", "brak rzutu", why or "UseSpell nie rzucil " .. P.spell)
        else
            self.costPath = ((a or 0) - (a1 or 0)) >= 1 and "game" or "runner"
            self.apPath = ((ap or 0) - (ap1 or 0)) >= 1 and "game" or "runner"
            self:Report("L2.COST_PROBE", "pomiar kosztu UseSpell", "PASS", "pomiar",
                ("Tricks %s -> %s, akcja %s -> %s"):format(tostring(a), tostring(a1), tostring(ap), tostring(ap1)),
                ("cost=%s, ap=%s, UsingSpellOnTarget %s"):format(self.costPath, self.apPath, self.eventsWork and "dziala" or "brak"))
        end
        self:Diag("pomiar kosztu: cost=%s ap=%s zdarzenia=%s", self.costPath, self.apPath, tostring(self.eventsWork))
        self:Unforce() self:CleanDummy(d)
        cb()
    end)
end

-- VERIFY: Osi.TogglePassive(char, passive) (brak wzorca w Goals)
function Ctx:Toggle(passive)
    local ok = U.Osi("TogglePassive", self.char, passive)
    if ok then self.toggled[passive] = not self.toggled[passive] end
    return ok
end

-- ---------------------------------------------------------------- sprzatanie i raport
local function cleanup(ctx)
    local steps = {
        function() ctx:Unforce() end,
        function() runHooks("cleanup", ctx.char, "early") end,   -- mechaniki: np. rzut k20 bez wymuszenia po tescie
        function() for p, on in pairs(ctx.toggled) do if on then U.Osi("TogglePassive", ctx.char, p) end end end,
        function() for _, b in ipairs(ctx.boosts) do U.Osi("RemoveBoosts", b[1], b[2], 0, C.TEST_BOOST_CAUSE, ctx.char) end end,
        function()
            -- Osi.RequestDeleteTemporary (GustavDev Act3c_END_HighHallInterior.txt:2506); manekin z CreateAt(temporary=1)
            for _, d in ipairs(ctx.dummies) do
                if not U.Osi("RequestDeleteTemporary", d) then U.Osi("RequestDelete", d) end
            end
        end,
        function()
            local now = U.ListATStatuses(ctx.char)
            for s in pairs(now) do
                if not ctx.snapshot.statuses[s] then U.Osi("RemoveStatus", ctx.char, s) end
            end
        end,
        function()
            if ctx.snapshot.tricks then U.SetResource(ctx.char, ctx.snapshot.tricks) end
            runHooks("prepTricks", ctx.char)
            if ctx.snapshot.ap then U.SetResource(ctx.char, ctx.snapshot.ap, C.VANILLA_RESOURCES.ActionPoint) end
            if ctx.snapshot.bap then U.SetResource(ctx.char, ctx.snapshot.bap, C.VANILLA_RESOURCES.BonusActionPoint) end
        end,
        -- statusy spoza migawki zdjete wyzej: mechaniki odtwarzaja swoj stan (np. prog Szybkich sztuczek)
        function() runHooks("cleanup", ctx.char, "late") end,
    }
    for i, fn in ipairs(steps) do
        local ok, err = pcall(fn)
        if not ok then Log.Error("sprzatanie krok", i, "blad:", err) end
    end
    logging = false
    castLog = {}
end

local function seVersion()
    local ok, v = pcall(Ext.Utils.Version)   -- VERIFY: Ext.Utils.Version() -> numer wersji SE (raport 21:25: 33)
    return ok and v or "?"
end

-- os.date niedostepne w piaskownicy SE (raport 21:25: "monotonic ..."); zapas: Ext.Utils.MonotonicTime()
local function timestamp()
    local ok, v = pcall(function() return os.date("%Y-%m-%d %H:%M:%S") end)
    if ok and v then return v end
    local ok2, t = pcall(Ext.Utils.MonotonicTime)
    return ok2 and ("monotonic " .. tostring(t)) or "?"
end

local function finish(ctx, tiers)
    cleanup(ctx)
    local sum = {pass = 0, fail = 0, skip = 0, na = 0}
    for _, r in ipairs(ctx.results) do
        local k = r.status == "N/A" and "na" or r.status:lower()
        sum[k] = (sum[k] or 0) + 1
    end
    local report = {
        build = B.build, buildInfo = B, timestamp = timestamp(),
        seVersion = seVersion(), character = ctx.char, classLevel = ctx.classLevel, tiers = tiers,
        costPath = ctx.costPath, apPath = ctx.apPath, eventsWork = ctx.eventsWork, diagnostics = ctx.diag,
        summary = sum, results = ctx.results, measurements = ctx.measures,
    }
    local ok, err = pcall(Ext.IO.SaveFile, C.REPORT_FILE, Ext.Json.Stringify(report))
    Log.Info(("TEST %s: PASS %d, FAIL %d, SKIP %d, N/A %d"):format(table.concat(tiers, "+"), sum.pass, sum.fail, sum.skip, sum.na))
    for _, r in ipairs(ctx.results) do
        if r.status == "FAIL" then
            Log.Warn(("FAIL %s%s: oczekiwane %s, jest %s %s"):format(r.id, r.flaky and " (flaky)" or "",
                tostring(r.expected), tostring(r.actual), r.message or ""))
        end
    end
    Log.Info(ok and ("raport: Script Extender\\" .. C.REPORT_FILE) or ("zapis raportu nieudany: " .. tostring(err)))
    running = false
end

local function runQueue(ctx, queue, i, tiers)
    if i > #queue then return finish(ctx, tiers) end
    local def = queue[i]
    ctx.current = def
    ctx.token = (ctx.token or 0) + 1
    ctx.reportToken = ctx.token
    local finished = false
    local function done()
        if finished then return end
        finished = true
        ctx.reportToken = -1
        -- U2/U19: przypadek moze zostawic Tricki poza zakresem (UseSpell pobiera koszt bez blokady, SetResource(40) w L4.SENTINEL)
        pcall(function()
            local a, m = U.GetResource(ctx.char)
            if a and a < 0 then U.SetResource(ctx.char, 0)
            elseif a and m and a > m then U.SetResource(ctx.char, m) end
        end)
        Ext.Timer.WaitFor(100, function() runQueue(ctx, queue, i + 1, tiers) end)
    end
    ctx.doneFn = done
    if def.needsAT and ctx.classLevel <= 0 then
        ctx:Skip(def.id, def.name, "postac nie jest Arrow Trickster")
        return done()
    end
    if def.minLevel and ctx.classLevel < def.minLevel then
        ctx:Skip(def.id, def.name, ("wymaga poz. %d (postac AT %d)"):format(def.minLevel, ctx.classLevel))
        return done()
    end
    local myToken = ctx.token
    local timeout = (def.timeout or 30000) + (def.needsCombat and (COMBAT_START_MS + MY_TURN_MS + 6000) or 0)
    Ext.Timer.WaitFor(timeout, function()
        if not finished and ctx.token == myToken then
            ctx:Report(def.id .. ".TIMEOUT", def.name, "FAIL", nil, nil, "timeout " .. tostring(timeout) .. " ms")
            done()
        end
    end)
    local function start()
        runHooks("startCase", ctx.char, def)   -- np. rzut k20: statusy od razu (bez odstepu napisow)
        local ok, err = pcall(def.run, ctx, done)
        if not ok then
            ctx:Report(def.id, def.name, "FAIL", nil, nil, "blad Lua: " .. tostring(err))
            done()
        end
    end
    if def.needsCombat then
        ctx:EnsureCombat(function(ok, why)
            if not ok then
                ctx:Skip(def.id, def.name, "brak walki: " .. tostring(why))
                return done()
            end
            start()
        end)
    elseif def.needsCombat == false and (def.tier == "live" or def.tier == "combo") and U.InCombat(ctx.char) then
        ctx:Skip(def.id, def.name, "przypadek poza walka, a postac jest w walce")
        done()
    else
        start()
    end
end

function T.Run(args)
    if running then return Log.Warn("test juz trwa") end
    local char = U.Host()
    if char == nil then return Log.Error("brak postaci gracza (Osi.GetHostCharacter)") end
    if U.InCombat(char) then return Log.Warn("odmowa: postac jest w walce (live/combo same zaczynaja walke)") end
    if U.InDialog(char) then return Log.Warn("odmowa: postac jest w dialogu") end
    local want, filter = {}, nil
    for _, a in ipairs(args) do
        if a == "all" then for _, t in ipairs(T.TIERS) do want[t] = true end
        elseif cases[a] then want[a] = true
        else filter = a:lower() end
    end
    if next(want) == nil then want.static, want.state = true, true end
    -- kolejnosc: static, state, przypadki live/combo poza walka, potem w walce
    local tiers, early, late = {}, {}, {}
    for _, t in ipairs(T.TIERS) do
        if want[t] then
            table.insert(tiers, t)
            for _, def in ipairs(cases[t]) do
                if filter == nil or def.id:lower():find(filter, 1, true) then
                    table.insert(def.needsCombat and late or early, def)
                end
            end
        end
    end
    local queue = early
    for _, def in ipairs(late) do table.insert(queue, def) end
    running = true
    local ctx = newCtx(char)
    Log.Info(("TEST start: %s, %d przypadkow, postac %s, AT poz. %d"):format(table.concat(tiers, "+"), #queue, char, ctx.classLevel))
    local ok, err = pcall(runQueue, ctx, queue, 1, tiers)
    if not ok then
        Log.Error("runner blad:", err)
        pcall(finish, ctx, tiers)
    end
end

Events.Command("at_test", function(...) T.Run({...}) end)

return T
