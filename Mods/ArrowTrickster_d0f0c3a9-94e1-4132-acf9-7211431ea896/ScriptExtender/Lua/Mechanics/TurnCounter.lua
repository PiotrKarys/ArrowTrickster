-- OWNS: TurnCounter
-- Licznik tury (pakiet 1, docs/projekt_licznik_tury.md wersja 2, pkt 3). Jedno zrodlo prawdy o tym, co postac AT zrobila
-- w biezacej turze i w biezacym ciagu Show. Build 1: bez efektu w grze (stan, log, diagnostyka). Szybkie sztuczki (build 2),
-- Showman (build 3) i drabinka (build 4) czytaja stan (M.Get, M.Markers) i subskrybuja zdarzenia (M.Subscribe).
--
-- Wejscie (Core/Events.lua): TurnStarted, TurnEnded, CombatRoundStarted, CombatEnded, EnteredCombat, LeftCombat, UsingSpell,
-- CastedSpell, StatusApplied, StatusRemoved, KilledBy, LevelGameplayStarted.
-- Leniwy reset (A3): kazde zdarzenie najpierw M.Ensure (zmiana walki / rundy = czysty stan tury), wiec kolejnosc
-- TurnStarted wzgledem innych zdarzen nie ma znaczenia. (Budowa od zera, 2026-12-02: Strzala echa i Rozped usuniete z klasy;
-- pole skills = liczba skilli w turze (Strzal teleportujacy: 1. skill), finaleAt = uzycia Szybkich sztuczek przed Wielkim finalem.)
-- Reset Show przez zwykly atak: znacznik AT_TEMPO_ATTACKED (ten sam sygnal co Tempo, B6), bez drugiego detektora.
-- Przerwany rzut: brak CastedSpell w M.ABORT_MS po UsingSpell = rzut "spozniony" (bez cofania; plan naprawczy 2026-12-05, W3:
-- animacje dawaly 6 s i licznik cofal Show). Cofniecie zmian Show dopiero, gdy rzut na pewno przepadl: kolejne UsingSpell
-- postaci przed CastedSpell spoznionego albo M.LATE_MS bez CastedSpell (kazde cofniecie = WARN).
-- Stan w ModVars AT_State: klucze AT_Turn_<pole>_<uuid>, wartosci proste. Czasy w ms (Ext.Utils.MonotonicTime).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}

-- ---------------------------------------------------------------- pokretla
M.ABORT_MS = 5000         -- P1-A 2026-11-30: skille AT UsingSpell -> CastedSpell 1,2-1,6 s (max 1568 ms, n=8), x3 z zapasem
M.LATE_MS = 15000         -- plan naprawczy 2026-12-05 (W3): spozniony rzut cofany najpozniej po tym czasie
M.DUP_WINDOW_MS = 3000    -- nieznana runda (po wczytaniu save'a): drugi poczatek tury w tym oknie = duplikat (podwojny TurnStarted, E11)
M.LOG_FILE = "AT_TurnLog.json"
M.LOG_MAX = 200   -- TECH: limit dziennika tur (diagnostyka)
M.LOG_FLUSH_MS = 500
M.END_REREAD_MS = 100   -- TECH: ponowny odczyt puli po TurnEnded (Owacja na stojaco; jak Tempo.END_REREAD_MS)
M.ATTACK_MARK = "AT_TEMPO_ATTACKED"   -- nakladany przez hak AT_WeaponTrick (OnAttack zwyklego ataku), zdejmuje Tempo.lua
M.QUICK_COSTS = {}                    -- balans.json QUICK_COSTS; koncept v6 pkt 6: doplata Szybkich sztuczek wg liczby uzyc w turze (ostatnia = 4. i dalsze)
for i, v in ipairs(R.balance.QUICK_COSTS) do M.QUICK_COSTS[i] = v end
M.LADDER_RUNGS = {"action", "bonus", "trick"}   -- koncept v6 pkt 6: 1. zwrot akcja, 2. bonusowa, 3. Trick
M.LADDER_SOURCES = {crit = true, kill = true, show4 = true}
M.SHOW_FINALE = R.balance.SHOW_FINALE_AT   -- balans.json

local function now()
    local ok, t = pcall(Ext.Utils.MonotonicTime)
    return ok and t or 0
end

-- ---------------------------------------------------------------- klasyfikacja spella (rejestr, Core/Registry.lua)
-- kind: "skill" (grupa Showmana), "neutral" (neutralny_show: Szybka reka, Krok w mroku, Uklon), "internal" (wewnetrzny: skoki, cios),
-- "other" (spoza rejestru, debug, zwykly atak). Warianty kontenera = grupa kontenera (wariant = powtorka, A1).
local CLASS = {}
for name, s in pairs(R.spells or {}) do
    local kind = "other"
    if s.debug or s.probe then kind = "other"
    elseif s.wewnetrzny then kind = "internal"
    elseif s.neutralny_show then kind = "neutral"
    elseif s.grupa_showmana then kind = "skill" end
    local c = {kind = kind, group = s.grupa_showmana, root = name, freeNext = s.nastepny_nie_powtorka == true}
    CLASS[name] = c
    for _, v in ipairs(s.warianty or {}) do CLASS[v] = c end
end

function M.Classify(spell)
    return CLASS[tostring(spell)] or {kind = "other", root = tostring(spell)}
end

-- ---------------------------------------------------------------- funkcje czyste (testy state bez gry)
local function copy(st)
    local o = {}
    for k, v in pairs(st or {}) do o[k] = v end
    return o
end
M.Copy = copy

function M.List(s)
    local out = {}
    for x in tostring(s or ""):gmatch("[^,]+") do out[#out + 1] = x end
    return out
end

-- Pola tury: wracaja do stanu startowego przy kazdym resecie i na koncu tury.
function M.ResetTurnFields(st)
    local o = copy(st)
    o.chain, o.show, o.armed, o.quick, o.ladderSrc, o.ladderStep, o.pending4 = "", 0, false, 0, "", 0, false
    o.freeRepeat = false   -- Szybka reka III (P2.4): nastepny skill w tej turze nie jest powtorka
    o.finale = false       -- Wielki final (pakiet 5 build 10, D9): aktywny do konca tury
    o.finaleAt = 0         -- Wielki final: uzycia Szybkich sztuczek w turze przed aktywacja (darmowe licza sie od niej)
    o.skills = 0           -- skille (kind skill) uzyte w tej turze, takze powtorki (Strzal teleportujacy: 1. skill w turze)
    o.grand = false        -- Wielki pokaz (pakiet 5 build 7, D6): biezacy skill to 5. lub dalszy inny skill ciagu
    return o
end

-- now = {combat = guid|nil (nil = poza walka), round = liczba|nil (nil = nieznana, np. po wczytaniu save'a), t = ms}.
-- Wynik: stan, czy_reset, powod.
function M.Ensure(st, now_)
    st = st or {}
    if now_.combat == nil then
        if st.combat ~= nil or st.inTurn or (tonumber(st.quick) or 0) > 0 or (tonumber(st.show) or 0) > 0
            or st.endLadder ~= nil or st.endTricks ~= nil then
            local o = M.ResetTurnFields(st)
            o.combat, o.round, o.inTurn = nil, nil, false
            o.endLadder, o.endTricks = nil, nil   -- Owacja na stojaco: waznosc tylko do nastepnej tury w tej walce
            return o, true, "poza walka"
        end
        return st, false, nil
    end
    if st.combat ~= now_.combat then
        local o = M.ResetTurnFields(st)
        o.combat, o.round, o.inTurn = now_.combat, now_.round, false
        o.endLadder, o.endTricks = nil, nil   -- Owacja na stojaco: czyszczone przy nowej walce
        return o, true, "nowa walka"
    end
    if now_.round ~= nil and st.round ~= nil and now_.round ~= st.round then
        local o = M.ResetTurnFields(st)
        o.round, o.inTurn = now_.round, false
        return o, true, "nowa runda"
    end
    if now_.round ~= nil and st.round == nil then
        local o = copy(st)
        o.round = now_.round
        return o, false, "runda znana"
    end
    return st, false, nil
end

-- Poczatek tury (TurnStarted). Straznik duplikatu (E11 jak Tempo): ta sama znana runda
-- przy trwajacej turze, albo nieznana runda i poczatek tury mniej niz DUP_WINDOW_MS temu. Wynik: stan, powod ("dup" = bez zmian).
function M.StartTurn(st, now_)
    local s, reset, why = M.Ensure(st, now_)
    if s.inTurn then
        local known = now_.round ~= nil and s.round == now_.round
        local t0, t = tonumber(s.tStart), tonumber(now_.t)
        local recent = t0 ~= nil and t ~= nil and t >= t0 and (t - t0) <= M.DUP_WINDOW_MS
        if (now_.round ~= nil and known) or (now_.round == nil and recent) then return s, "dup" end
    end
    local o = M.ResetTurnFields(s)
    o.inTurn, o.tStart = true, now_.t
    if now_.round ~= nil then o.round = now_.round end
    return o, reset and why or "start"
end

-- Koniec tury (TurnEnded). tricksEnd = pula Trikow na koncu tury (Owacja na stojaco, wariant C, decyzja autora 2026-12-10):
-- zapisujemy endTricks i endLadder (padl >= 1 szczebel drabinki w tej turze; ladderStep liczy tylko postac z AT_Ladder), bo ResetTurnFields
-- zeruje szczeble. Decyzje podejmuje Mechanics/Ladder.lua na poczatku NASTEPNEJ tury tej postaci (M.Ovation); pola nie sa polami "tury":
-- ResetTurnFields ich nie rusza, czysci je Ensure (nowa walka / poza walka), LeftCombat i Ladder po rozpatrzeniu. Bez tricksEnd (LeftCombat,
-- testy): pola puste. Ponowny koniec tury zastepuje poprzedni zapis (zadnej kumulacji: dwa pola, nie licznik).
function M.EndTurn(st, tricksEnd)
    local o = M.ResetTurnFields(st)
    o.inTurn = false
    if tricksEnd ~= nil then
        o.endTricks = tonumber(tricksEnd)
        o.endLadder = (tonumber((st or {}).ladderStep) or 0) >= 1
    else
        o.endTricks, o.endLadder = nil, nil
    end
    return o
end

-- Showman (projekt pkt 5, decyzja przy UsingSpell). Wynik: stan, res {action = none|reset|add, armed, show, group, finale, why}.
function M.OnUse(st, cls)
    st = st or {}
    if not st.inTurn then return st, {action = "none", why = "poza tura"} end
    if cls.freeNext then
        -- Szybka reka III: znacznik dla najblizszego skilla w tej turze (sam skill jest neutralny dla Showmana)
        local o = copy(st)
        o.freeRepeat = true
        return o, {action = "none", why = "nastepny bez powtorki"}
    end
    if cls.kind ~= "skill" or not cls.group then return st, {action = "none", why = cls.kind} end
    st = copy(st)
    st.skills = (tonumber(st.skills) or 0) + 1
    local groups = M.List(st.chain)
    local free = st.freeRepeat == true
    for _, g in ipairs(groups) do
        if g == cls.group and not free and st.finale == true then
            -- Wielki final (D9): powtorka w tej turze nie zeruje Show i go nie podnosi
            return st, {action = "none", group = cls.group, why = "powtorka w Wielkim finale"}
        end
        if g == cls.group and not free then
            local o = copy(st)
            o.chain, o.show, o.armed, o.grand = "", 0, false, false
            return o, {action = "reset", armed = false, show = 0, group = cls.group, why = "powtorka"}
        end
    end
    local o = copy(st)
    o.freeRepeat = false                     -- znacznik Szybkiej reki III zuzywa najblizszy skill (powtorka albo nie)
    local show = tonumber(st.show) or 0
    o.armed = show >= 1                      -- premia z Cha od 2. innego skilla (decyzja autora 2)
    o.grand = show >= M.SHOW_FINALE          -- Wielki pokaz (D6): +Cha do obrazen od 5. innego skilla (Showman: pasywka)
    o.show = show + 1
    local dup = false
    for _, g in ipairs(groups) do if g == cls.group then dup = true end end
    if not dup then groups[#groups + 1] = cls.group end
    o.chain = table.concat(groups, ",")
    local finale = o.show == M.SHOW_FINALE
    if finale then o.pending4 = true end     -- drabinka za 4. skill dopiero po CastedSpell (po pobraniu kosztu)
    return o, {action = "add", armed = o.armed, grand = o.grand, show = o.show, group = cls.group, finale = finale}
end

-- Reset Show (zwykly atak, komenda). Szybkie sztuczki i drabinka bez zmian.
function M.ShowReset(st)
    local o = copy(st)
    o.chain, o.show, o.armed, o.grand = "", 0, false, false
    return o
end

-- Doplata Szybkich sztuczek dla nastepnego uzycia po `uses` uzyciach w turze. opts = {finale = Wielki final aktywny,
-- finaleAt = uzycia przed aktywacja finalu} albo nil (tabela podstawowa 1/2/4/8, dalej 8).
-- Wielki final (decyzja autora A2, 2026-12-02): od aktywacji 0, 0, 0, potem 1, 4, 8 (dalej 8).
M.FINALE_FREE = R.balance.FINALE_FREE_USES   -- balans.json
M.FINALE_COSTS = {}   -- balans.json FINALE_COSTS; po darmowych; kazdy prog ma status AT_QUICK_COST_N (Mechanics/QuickTricks.lua)
for i, v in ipairs(R.balance.FINALE_COSTS) do M.FINALE_COSTS[i] = v end
function M.QuickCost(uses, opts)
    local n = math.floor(tonumber(uses) or 0)
    local tbl = M.QUICK_COSTS
    if opts and opts.finale then
        n = n - math.floor(tonumber(opts.finaleAt) or 0)
        if n < 0 then n = 0 end
        if n < M.FINALE_FREE then return 0 end
        n = n - M.FINALE_FREE
        tbl = M.FINALE_COSTS
    end
    local i = n + 1
    if i < 1 then i = 1 end
    if i > #tbl then i = #tbl end
    return tbl[i]
end

-- Opcje doplaty dla postaci (pasywki). Nie czysta (czyta gre).
function M.QuickOpts(char)
    return {}   -- Rozped (stara klasa, poz. 16) usuniety: feat na 16 (R13); tabela doplat bez pasywek
end

-- Uzycie Szybkich sztuczek (znacznik AT_QUICK_EV, build 2). Poza walka bez liczenia (brak tur: doplata zostaje 1).
-- opts: jak QuickCost; finale bierze sie ze stanu tury (st.finale).
local function withFinale(st, opts)
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    o.finale = (st or {}).finale == true
    o.finaleAt = tonumber((st or {}).finaleAt) or 0
    return o
end
M.WithFinale = withFinale

function M.OnQuickUse(st, opts)
    st = st or {}
    opts = withFinale(st, opts)
    if st.combat == nil then return st, M.QuickCost(0, opts), "poza walka" end
    local o = copy(st)
    o.quick = (tonumber(st.quick) or 0) + 1
    return o, M.QuickCost(o.quick, opts), "ok"
end

-- Drabinka (projekt pkt 6, build 4). gate = {passive = bool}. Wynik: stan, szczebel|nil, powod. Kazde zrodlo raz na ture.
function M.Ladder(st, src, gate)
    st = st or {}
    if not M.LADDER_SOURCES[src] then return st, nil, "nieznane zrodlo" end
    if not (gate and gate.passive) then return st, nil, "brak pasywki (poz. 4)" end
    if not st.inTurn then return st, nil, "poza tura" end
    local used = M.List(st.ladderSrc)
    for _, s in ipairs(used) do
        if s == src then return st, nil, "zrodlo juz uzyte w turze" end
    end
    local o = copy(st)
    used[#used + 1] = src
    o.ladderSrc = table.concat(used, ",")
    local step = (tonumber(st.ladderStep) or 0) + 1
    if step > #M.LADDER_RUNGS then return o, nil, "brak szczebla" end
    o.ladderStep = step
    return o, M.LADDER_RUNGS[step], "ok"
end

-- Znaczniki, ktore mechaniki pokazuja w grze dla danego stanu (Szybkie sztuczki: prog; Showman: premia uzbrojona, wskaznik).
function M.Markers(st, opts)
    st = st or {}
    opts = withFinale(st, opts)
    return {quickCost = M.QuickCost(st.quick, opts), armed = st.armed == true, grand = st.grand == true, show = math.min(tonumber(st.show) or 0, M.SHOW_FINALE)}
end
M.START_MARKERS = M.Markers({})

-- Cofniecie przerwanego rzutu: przywraca pola Show sprzed uzycia `seq`, tylko gdy to nadal ostatnie uzycie w tej samej turze.
function M.Undo(cur, snap, seq)
    cur = cur or {}
    if tonumber(cur.useSeq) ~= tonumber(seq) then return cur, false, "pozniejsze uzycie" end
    if not cur.inTurn or cur.tStart ~= snap.tStart then return cur, false, "tura sie zmienila" end
    local o = copy(cur)
    o.chain, o.show, o.armed, o.pending4, o.grand, o.skills = snap.chain, snap.show, snap.armed, snap.pending4, snap.grand, snap.skills
    return o, true, "cofniete"
end

-- ---------------------------------------------------------------- stan postaci (ModVars)
M.FIELDS = {"combat", "round", "inTurn", "tStart", "chain", "show", "armed", "quick", "ladderSrc", "ladderStep", "pending4", "useSeq",
            "freeRepeat", "grand", "finale", "finaleAt", "skills", "endTricks", "endLadder"}   -- kazde pole stanu tury MUSI tu byc (inaczej nie przetrwa Save/Load; P2 build 8f)

local function pvKey(g, f) return "Turn_" .. f .. "_" .. g end

function M.Load(g)
    local keys = {}
    for i, f in ipairs(M.FIELDS) do keys[i] = pvKey(g, f) end
    local got, st = U.PVGetMany(keys), {}   -- audyt D4: jeden odczyt stanu zamiast jednego na pole
    for i, f in ipairs(M.FIELDS) do st[f] = got[keys[i]] end
    return st
end

function M.Save(g, st)
    local keys, map = {}, {}
    for _, f in ipairs(M.FIELDS) do
        local k = pvKey(g, f)
        keys[#keys + 1] = k
        map[k] = st[f]
    end
    U.PVSetMany(keys, map)
end

local function same(a, b)
    for _, f in ipairs(M.FIELDS) do
        if a[f] ~= b[f] then return false end
    end
    return true
end

-- ---------------------------------------------------------------- subskrypcje (mechaniki pakietu 1)
-- Szyna zdarzen LOGIKI klasy (nie listenery silnika: te tylko w Core/Events.lua). Zostaje osobno (decyzja autora 2026-12-04, audyt E).
-- Changed(char, st, why): po kazdej zmianie stanu (i przy wczytaniu). TurnStart/TurnEnd(char, st), SkillUse(char, spell, cls, res, st),
-- SkillDone(char, spell, st), ShowReset(char, why, st), Kill(char, victim, st), QuickEv(char, st, cost).
local subs = {}
function M.Subscribe(name, fn)
    subs[name] = subs[name] or {}
    table.insert(subs[name], fn)
end

local function emit(name, ...)
    for _, fn in ipairs(subs[name] or {}) do
        local ok, err = pcall(fn, ...)
        if not ok then Log.Error("turn: subskrybent", name, "blad:", err) end
    end
end

-- ---------------------------------------------------------------- dziennik AT_TurnLog.json (czasy zdarzen: dowod do pkt 2 projektu)
local journal = {}
local jpending = false
local lastUse = {}   -- g -> {t, spell, seq}

local function flushJournal()
    jpending = false
    pcall(Ext.IO.SaveFile, M.LOG_FILE, Ext.Json.Stringify({file = M.LOG_FILE, abortMs = M.ABORT_MS, entries = journal}))
end

local function J(kind, g, d)
    if not Log.Enabled() then return end   -- audyt D5: dziennik tylko z diagnostyka
    d = d or {}
    d.kind, d.g, d.t = kind, g, now()
    local lu = g and lastUse[g]
    if lu then d.dtUse, d.useSpell = d.t - lu.t, lu.spell end   -- ms od ostatniego UsingSpell tej postaci
    journal[#journal + 1] = d
    while #journal > M.LOG_MAX do table.remove(journal, 1) end
    if not jpending then
        jpending = true
        if not Events.After(M.LOG_FLUSH_MS, flushJournal) then flushJournal() end
    end
end

M.Journal = J   -- wspolny dziennik dla mechanik pakietu 1 (QuickTricks)

-- ---------------------------------------------------------------- diagnostyka
local stats = {uses = 0, casted = 0, aborted = 0, late = 0, undone = 0, dup = 0, starts = 0, kills = 0, attackResets = 0,
               unmatchedCast = 0, dtMax = 0, dtSum = 0, dtN = 0}
local dtRecent = {}

function M.Stats()
    local o = copy(stats)
    o.dtAvg = stats.dtN > 0 and math.floor(stats.dtSum / stats.dtN) or nil
    o.dtRecent = copy(dtRecent)
    return o
end

-- ---------------------------------------------------------------- srodowisko gry
local rounds = {}      -- combatGuid -> runda (pamiec; po wczytaniu save'a nieznana do CombatRoundStarted)
local pending = {}     -- g -> lista {seq, spell, cls, t0, snap, changed, casted}
local seqN = 0

local function isAT(char)
    local g = U.Guid(char)
    if g == nil then return false, nil end
    return U.IsArrowTrickster(char) == true, g   -- pamiec wyniku w Util (audyt D6)
end
M.IsAT = isAT

-- VERIFY: Osi.CombatGetGuidFor(char) -> guid walki (Gustav Act1_FOR_BottomlessWell.txt:390; ten sam VERIFY co Tempo.lua).
local function combatOf(char, st)
    if not U.InCombat(char) then return nil end
    local ok, c = U.Osi("CombatGetGuidFor", char)
    if ok and c ~= nil and tostring(c) ~= "" then return U.Guid(c) end
    return (st and st.combat) or "?"
end

local function nowFor(char, st)
    local c = combatOf(char, st)
    return {combat = c, round = c and rounds[c] or nil, t = now()}
end

local function tricks(char)
    local a = U.GetResource(char)
    return a
end

-- Zapis + zdarzenie Changed (tylko gdy stan sie zmienil albo force).
local function commit(char, g, old, new, why, force)
    if force or not same(old, new) then
        M.Save(g, new)
        emit("Changed", char, new, why)
    end
    return new
end

-- Stan po leniwym resecie (zapisany, gdy reset zaszedl).
local function ensured(char, g)
    local st = M.Load(g)
    local s, reset, why = M.Ensure(st, nowFor(char, st))
    if reset then
        J("reset", g, {why = why, combat = s.combat, round = s.round})
        commit(char, g, st, s, why)
    elseif not same(st, s) then
        commit(char, g, st, s, why)
    end
    return s
end

function M.Get(char)
    local ok, g = isAT(char)
    if not ok then return nil end
    return ensured(char, g)
end

-- Ustawienie stanu z komendy testowej (!at_quick N, !at_show N). fn(st) -> nowy stan.
function M.Modify(char, why, fn)
    local ok, g = isAT(char)
    if not ok then return nil end
    local st = ensured(char, g)
    local new = fn(copy(st))
    J("modify", g, {why = why, show = new.show, quick = new.quick, chain = new.chain})
    return commit(char, g, st, new, why, true)
end

-- Uzycie Szybkich sztuczek (znacznik AT_QUICK_EV z OnCast stalej pasywki AT_QuickTricks; wola Mechanics/QuickTricks.lua). Wynik: stan, nowa doplata.
function M.QuickUse(char)
    local ok, g = isAT(char)
    if not ok then return nil end
    local st = ensured(char, g)
    local opts = M.QuickOpts(char)
    local new, cost, why = M.OnQuickUse(st, opts)
    J("quick_ev", g, {uses = new.quick, nextCost = cost, why = why, paid = M.QuickCost(st.quick, withFinale(st, opts)),
                      finale = st.finale == true, tricks = tricks(char)})
    commit(char, g, st, new, "Szybkie sztuczki (" .. why .. ")")
    return new, cost
end

-- Zrodlo drabinki (wola Mechanics/Ladder.lua). gate = {passive = ma AT_Ladder}. clear4 = zdjac pending4 (4. skill po CastedSpell).
-- Wynik: szczebel ("action"|"bonus"|"trick") albo nil, powod.
function M.LadderUse(char, src, gate, clear4)
    local ok, g = isAT(char)
    if not ok then return nil, "nie AT" end
    local st = ensured(char, g)
    local new, rung, why = M.Ladder(st, src, gate)
    if clear4 then new = copy(new) new.pending4 = false end
    J("ladder", g, {src = src, rung = rung, why = why, step = new.ladderStep, used = new.ladderSrc, inTurn = st.inTurn == true})
    commit(char, g, st, new, "drabinka " .. src)
    return rung, why
end

local function startTurn(char, g, src)
    local st = M.Load(g)
    local new, why = M.StartTurn(st, nowFor(char, st))
    if why == "dup" then
        stats.dup = stats.dup + 1
        J("turn_start_dup", g, {src = src, round = new.round})
        Log.Warn("turn: drugi poczatek tury bez konca (pominiety)", g, src, tostring(new.round))
        return
    end
    stats.starts = stats.starts + 1
    pending[g] = {}
    J("turn_start", g, {src = src, why = why, combat = new.combat, round = new.round, tricks = tricks(char)})
    commit(char, g, st, new, "poczatek tury (" .. src .. ")", true)
    emit("TurnStart", char, new)
end

-- ---------------------------------------------------------------- zdarzenia
-- TurnStarted (character): Gustav Act1_CHA_LaezelRecruit.txt:1016
Events.On("TurnStarted", function(char)
    local ok, g = isAT(char)
    if ok then startTurn(char, g, "TurnStarted") end
end)

-- TurnEnded (character): Gustav Act1_CHA_LaezelRecruit.txt:1000. Koniec tury = stan startowy znacznikow.
Events.On("TurnEnded", function(char)
    local ok, g = isAT(char)
    if not ok then return end
    local st = M.Load(g)
    local tEnd = tricks(char)
    local new = M.EndTurn(st, tEnd)
    pending[g] = {}
    J("turn_end", g, {show = st.show, chain = st.chain, quick = st.quick, ladderSrc = st.ladderSrc, tricks = tEnd,
                      endLadder = new.endLadder, endTricks = new.endTricks})
    commit(char, g, st, new, "koniec tury", true)
    emit("TurnEnd", char, new)
    -- Owacja na stojaco: TurnEnded Splittinga (doplaty za lancuch) idzie po tym handlerze (kolejnosc w BootstrapServer.lua), jak przy Tempo
    -- (review O1): ponowny odczyt puli po chwili, jesli nastepna tura jeszcze sie nie zaczela.
    if new.endLadder == true and tEnd ~= nil then
        Events.After(M.END_REREAD_MS, function()
            local cur = M.Load(g)
            if cur.inTurn or cur.endTricks == nil then return end
            local again = tricks(char)
            if again ~= nil and again ~= cur.endTricks then
                J("turn_end_reread", g, {before = cur.endTricks, tricks = again})
                cur.endTricks = again
                M.Save(g, cur)
            end
        end)
    end
end)

-- CombatRoundStarted (combatGuid, round): Gustav Act1_DEN_AttackOnDen.txt:1901
Events.On("CombatRoundStarted", function(combat, round)
    local c = U.Guid(combat)
    rounds[c] = tonumber(round) or round
    J("round", nil, {combat = c, round = rounds[c]})
end)

-- CombatEnded (combatGuid): Gustav Act1_CHA_Chapel.txt:1238
Events.On("CombatEnded", function(combat) rounds[U.Guid(combat)] = nil end)

-- EnteredCombat (character, combatGuid): Gustav Act1a_Camp.txt:1461. Nowa walka = czysty stan.
Events.On("EnteredCombat", function(char)
    local ok, g = isAT(char)
    if not ok then return end
    local s = ensured(char, g)
    J("entered_combat", g, {combat = s.combat, round = s.round})
end)

-- LeftCombat (character, combatGuid): Gustav Act1_CHA_Chapel.txt:2158. Poza walka = stan startowy.
Events.On("LeftCombat", function(char)
    local ok, g = isAT(char)
    if not ok then return end
    local st = M.Load(g)
    local new = M.Ensure(st, {combat = nil, t = now()})
    new = M.EndTurn(new)   -- bez tricksEnd: czysci tez stan Owacji na stojaco
    new.combat, new.round = nil, nil
    pending[g] = {}
    J("left_combat", g)
    commit(char, g, st, new, "koniec walki", true)
end)

-- UsingSpell (caster, spell, spellType, spellElement, storyActionID): Act1_FOR_BottomlessWell_Combat.txt:39.
-- Zmierzone 2026-11-28: ok. 0,93 s przed rzutem na trafienie (projekt pkt 2). Tu decyduje Showman (build 3).
-- Cofniecie zmian Show uzycia p, ktorego rzut przepadl (brak CastedSpell). why = powod do logu.
local function abortUse(caster, g, p, why0)
    if p.casted or p.aborted then return end
    p.aborted = true
    local list = pending[g] or {}
    for i = #list, 1, -1 do
        if list[i] == p then table.remove(list, i) end
    end
    stats.aborted = stats.aborted + 1
    if not p.changed then
        Log.Warn(("turn: brak CastedSpell dla %s (#%d, %s), bez zmian Show"):format(p.spell, p.seq, why0))
        J("abort", g, {spell = p.spell, seq = p.seq, undone = false, why = "bez zmian", src = why0})
        return
    end
    local cur = M.Load(g)
    local back, did, why = M.Undo(cur, p.snap, p.seq)
    if did then
        stats.undone = stats.undone + 1
        commit(caster, g, cur, back, "cofniecie " .. p.spell, true)
    end
    Log.Warn(("turn: przerwany rzut, brak CastedSpell dla %s (#%d, %s): %s (Show %s -> %s)"):format(
        p.spell, p.seq, why0, why, tostring(cur.show), tostring(back.show)))
    J("abort", g, {spell = p.spell, seq = p.seq, undone = did, why = why, src = why0, show = back.show, chain = back.chain})
end
M._AbortUse = abortUse   -- testy

Events.On("UsingSpell", function(caster, spell)
    local ok, g = isAT(caster)
    if not ok then return end
    spell = tostring(spell)
    -- spoznione rzuty tej postaci bez CastedSpell: nowy rzut = tamte przepadly (cofniecie przed nowym uzyciem)
    local open = {}
    for _, q in ipairs(pending[g] or {}) do open[#open + 1] = q end
    for _, q in ipairs(open) do
        if q.late and not q.casted then abortUse(caster, g, q, "kolejne uzycie") end
    end
    local st = ensured(caster, g)
    local cls = M.Classify(spell)
    local new, res = M.OnUse(st, cls)
    seqN = seqN + 1
    local seq = seqN
    new = copy(new)
    new.useSeq = seq
    stats.uses = stats.uses + 1
    local t0 = now()
    lastUse[g] = {t = t0, spell = spell, seq = seq}
    local p = {seq = seq, spell = spell, cls = cls, t0 = t0, snap = st, changed = res.action ~= "none"}
    pending[g] = pending[g] or {}
    table.insert(pending[g], p)
    J("using", g, {spell = spell, seq = seq, cls = cls.kind, group = cls.group, action = res.action, why = res.why,
                   show = new.show, chain = new.chain, armed = new.armed, finale = res.finale, inTurn = st.inTurn == true,
                   tricks = tricks(caster)})
    commit(caster, g, st, new, "uzycie " .. spell)
    emit("SkillUse", caster, spell, cls, res, new)
    if res.action == "reset" then emit("ShowReset", caster, "powtorka", new) end
    Events.After(M.ABORT_MS, function()
        if p.casted or p.aborted then return end
        if not p.changed then return abortUse(caster, g, p, M.ABORT_MS .. " ms") end
        p.late = true
        stats.late = stats.late + 1
        Log.Info(("turn: rzut %s (#%d) bez CastedSpell po %d ms - czekam (bez cofania Show)"):format(spell, seq, M.ABORT_MS))
        J("late", g, {spell = spell, seq = seq})
        Events.After(math.max(1000, M.LATE_MS - M.ABORT_MS), function() abortUse(caster, g, p, M.LATE_MS .. " ms") end)
    end)
end)

-- CastedSpell (caster, spell, ...): Act1_DEN_AttackOnDen_Combat.txt:595. Para z najnowszym otwartym uzyciem tego samego skilla
-- (ten sam spell albo ten sam kontener). Czas od UsingSpell -> AT_TurnLog.json (dowod do progu ABORT_MS).
Events.On("CastedSpell", function(caster, spell)
    local ok, g = isAT(caster)
    if not ok then return end
    spell = tostring(spell)
    local root = M.Classify(spell).root
    local list = pending[g] or {}
    local found
    for i = #list, 1, -1 do
        local p = list[i]
        if not p.casted and (p.spell == spell or p.cls.root == root) then
            found = p
            table.remove(list, i)
            break
        end
    end
    local dt
    if found then
        found.casted = true
        dt = now() - found.t0
        stats.casted = stats.casted + 1
        stats.dtSum, stats.dtN = stats.dtSum + dt, stats.dtN + 1
        if dt > stats.dtMax then stats.dtMax = dt end
        dtRecent[#dtRecent + 1] = {spell = spell, ms = dt}
        while #dtRecent > 20 do table.remove(dtRecent, 1) end
    else
        stats.unmatchedCast = stats.unmatchedCast + 1
    end
    J("casted", g, {spell = spell, matched = found ~= nil, seq = found and found.seq, dtCast = dt, tricks = tricks(caster)})
    local st = M.Load(g)
    emit("SkillDone", caster, spell, st, found ~= nil)   -- 5. argument: para z UsingSpell (drabinka za 4. skill)
end)

-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357.
-- AT_TEMPO_ATTACKED na postaci = zwykly atak -> reset Show. Inne statusy AT_ postaci (na niej albo przez nia) -> dziennik:
-- znaczniki OnCast (AT_TRICK_SPENT, AT_QUICK_EV), OnAttack (AT_SPLIT_EV_*, AT_ACE_MARK), SpellSuccess (AT_DREQ_*, AT_MOC_EV, debuffy).
Events.OnStatus("StatusApplied", {prefix = "AT_"}, function(obj, status, causee)
    status = tostring(status)
    local okO, gO = isAT(obj)
    if status == M.ATTACK_MARK and okO then
        local st = ensured(obj, gO)
        local new = M.ShowReset(st)
        stats.attackResets = stats.attackResets + 1
        J("attack_mark", gO, {show = st.show, chain = st.chain})
        commit(obj, gO, st, new, "zwykly atak")
        emit("ShowReset", obj, "zwykly atak", new)
        return
    end
    local okC, gC = isAT(causee)
    if okO or okC then
        local who = okC and causee or obj
        J("status", okC and gC or gO, {status = status, obj = U.Guid(obj), self = U.Guid(obj) == (okC and gC or gO),
                                        tricks = tricks(who)})
    end
end)

-- KilledBy (victim, attackOwner, attacker, storyActionID): Gustav Act1_CRA_Escape_Mindflayer.txt:136.
-- Build 1: tylko dziennik (drabinka w buildzie 4). Ryzyko 6: zabojca przy obrazeniach ze statusow nakladanych z Lua.
Events.On("KilledBy", function(victim, owner, attacker)
    local okO, gO = isAT(owner)
    local okA, gA = isAT(attacker)
    if not (okO or okA) then return end
    local g = okO and gO or gA
    local char = okO and owner or attacker
    local st = M.Load(g)
    stats.kills = stats.kills + 1
    J("kill", g, {victim = U.Guid(victim), owner = U.Guid(owner), attacker = U.Guid(attacker), inTurn = st.inTurn == true})
    emit("Kill", char, U.Guid(victim), st)
end)

-- LevelGameplayStarted (levelName, isEditorMode): Core/Events.lua:12. Po wczytaniu save'a: stan z ModVars, leniwy reset,
-- Changed z force (mechaniki ustawiaja znaczniki zgodnie ze stanem, takze po wczytaniu save'a w trakcie tury).
Events.On("LevelGameplayStarted", function()
    U.ClearATCache()
    pending = {}
    for _, p in ipairs(U.PartyMembers()) do
        local ok, g = isAT(p)
        if ok then
            local st = M.Load(g)
            local s = M.Ensure(st, nowFor(p, st))
            J("load", g, {combat = s.combat, round = s.round, inTurn = s.inTurn, show = s.show, quick = s.quick})
            commit(p, g, st, s, "wczytanie", true)
        end
    end
end)

local function forget(char) U.ForgetAT(char) end
Events.On("LeveledUp", forget)
Events.On("RespecCompleted", forget)
Events.On("CharacterCreationFinished", function() U.ClearATCache() end)   -- audyt D6: klasa wybrana w kreatorze

-- ---------------------------------------------------------------- konsola: !at_turn [reset|log|abort <ms>]
Events.Command("at_turn", function(arg, val)
    arg = arg and tostring(arg):lower() or ""
    if arg == "abort" then
        local ms = tonumber(val)
        if ms and ms >= 1000 and ms <= 60000 then
            M.ABORT_MS = ms
            Log.Info("turn: ABORT_MS =", ms, "(do konca sesji Lua)")
        else
            Log.Warn("turn: !at_turn abort <1000-60000>")
        end
        return
    end
    if arg == "log" then
        flushJournal()
        Log.Info("turn: dziennik zapisany", M.LOG_FILE, "wpisow", #journal)
        return
    end
    local any = false
    for _, p in ipairs(U.PartyMembers()) do
        local ok, g = isAT(p)
        if ok then
            any = true
            if arg == "reset" then
                M.Modify(p, "komenda reset", function(st) local o = M.ResetTurnFields(st) o.inTurn = st.inTurn return o end)
            end
            local st = M.Get(p)
            local mk = M.Markers(st, M.QuickOpts(p))
            Log.Info(("turn: %s walka %s runda %s w turze %s | Show %s ciag [%s] premia %s | Szybkie: uzyc %s, doplata %d | drabinka [%s] szczebel %s, czeka 4. %s | otwarte rzuty %d"):format(
                g, tostring(st.combat), tostring(st.round), tostring(st.inTurn == true), tostring(st.show or 0), tostring(st.chain or ""),
                tostring(mk.armed), tostring(st.quick or 0), mk.quickCost, tostring(st.ladderSrc or ""), tostring(st.ladderStep or 0),
                tostring(st.pending4 == true), #(pending[g] or {})))
        end
    end
    if not any then Log.Warn("turn: brak postaci AT w druzynie") end
    local s = M.Stats()
    Log.Info(("turn: uzyc %d, CastedSpell %d (bez pary %d), przerwanych %d (cofnietych %d), duplikatow tury %d, startow %d, zabojstw %d, resetow atakiem %d"):format(
        s.uses, s.casted, s.unmatchedCast, s.aborted, s.undone, s.dup, s.starts, s.kills, s.attackResets))
    Log.Info(("turn: UsingSpell -> CastedSpell: max %d ms, srednio %s ms (n=%d), ABORT_MS %d"):format(
        s.dtMax, tostring(s.dtAvg), s.dtN, M.ABORT_MS))
    flushJournal()
end)

return M
