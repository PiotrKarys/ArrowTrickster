-- Fuzzer losowych tur z niezmiennikami (decyzja autora 2026-12-10, usprawnienie U2; docs/PLAN_USPRAWNIEN_OFFLINE.md).
-- Dwa tryby (ten sam plik):
--   * fuzz: globalna tabela FUZZ = {seed=, n=, len=} (ustawia ja wrapper z tools/offline/run_fuzz.py): losuje n sekwencji po ~len krokow,
--     po kazdym kroku sprawdza niezmienniki, przy naruszeniu drukuje "FUZZ FAIL ..." i kroki sekwencji ("FUZZSEQ|<kod Lua>").
--     FUZZ.replay = {kroki...} odtwarza gotowa liste (minimalizacja w run_fuzz.py).
--   * biblioteka (brak FUZZ): scenariusze regresji (tools/offline/scenariusze/regresja_*.lua) wolaja F.setup/F.enemy/F.turn_start/
--     F.use/... (te same kroki, co w losowaniu), a naruszenie niezmiennika to S.expect FAIL.
-- Kroki to ZWYKLE ZDANIA Lua (F.use("AT_Volley_Rot", "e1", {quick=true})): sekwencja = lista napisow, bez osobnego formatu.
-- Silnik: tools/offline/scen.lua (prawdziwe zdarzenia moda przez atrape BG3SE). Kroki niedostepne w grze (koszt > pula, raz na ture,
-- brak akcji, brak celu) sa pomijane po cichu (jak w grze: zdolnosc niedostepna).
local S = SCEN_S or dofile("tools/offline/scen.lua")
local C = Ext.Require("Core/Constants.lua")
local R = Ext.Require("Core/Registry.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local TS = Ext.Require("Mechanics/TurnSummary.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local Tempo = Ext.Require("Mechanics/Tempo.lua")
local U = Ext.Require("Core/Util.lua")

local realPrint = print
local H, host = S.H, S.host
local hg = host:sub(-36)
local FUZZMODE = FUZZ ~= nil
local F = {}

-- Wlasny generator dla rzutow moda (Ext.Math.Random): niezalezny od losowania sekwencji, ziarno z F.setup({rng = N}) =
-- odtworzenie sekwencji kroku po kroku daje te same rzuty (minimalizacja i scenariusze regresji sa deterministyczne).
local rs = 1
local function modRandom(a, b)
    rs = (rs * 1103515245 + 12345) % 2147483648
    local x = rs / 2147483648
    if a == nil then return x end
    if b == nil then return 1 + math.floor(x * a) end
    return a + math.floor(x * (b - a + 1))
end
Ext.Math.Random = modRandom

-- ---------------------------------------------------------------- rejestr: klasyfikacja skilli
local rootOfVariant = {}
for name, s in pairs(R.spells) do
    rootOfVariant[name] = name
    for _, v in ipairs(s.warianty or {}) do rootOfVariant[v] = name end
end
local VARFAM = {AT_Lacerating_Bleed = "BLEEDING", AT_Lacerating_Poison = "POISONED", AT_Lacerating_Burn = "BURNING",
                AT_Lacerating_Bane = "BANE", AT_Volley_BloodMist = "BLEEDING", AT_Volley_Rot = "POISONED", AT_Volley_Embers = "BURNING",
                AT_Lacerating_Corrosion = "CORROSION", AT_Lacerating_Shock = "SHOCK", AT_Volley_Shock = "SHOCK"}
local FAMS, FAMLV = {}, {}
-- Okaleczenie (poza_prestizem): osobny znacznik, nie liczy sie do rodzin Prestizu; zostaje poza losowaniem rodzin celu
for _, f in ipairs(R.debuffFamilies or {}) do
    if not f.poza_prestizem then FAMS[#FAMS + 1] = f.id FAMLV[f.id] = f.poziomy end
end
table.sort(FAMS)

-- Wybory poziomu (docs: tools/at_registry.json "wybory"): A = Tempo/Showman (poz. 3, 9), B = Publicznosc (Oklaski, odblokowuja Kurtyne) / Dlugi pokaz (3, 9).
local CHOICE_A = {"AT_Tempo", "AT_Showman"}
local CHOICE_B = {"AT_Audience", "AT_LongShow"}
local function choiceCounts(level)
    local a = (level >= 9 and 2) or (level >= 3 and 1) or 0
    local b = (level >= 9 and 2) or (level >= 3 and 1) or 0
    return a, b
end

local function available(level)
    local out, replaced = {}, {}
    for name, s in pairs(R.spells) do
        if s.zastepuje and (s.poziom or 99) <= level then replaced[s.zastepuje] = true end
    end
    for name, s in pairs(R.spells) do
        if (s.poziom or 99) <= level and not s.wewnetrzny and not s.debug and not s.probe and not replaced[name] then
            out[#out + 1] = name
        end
    end
    table.sort(out)
    return out
end

-- ---------------------------------------------------------------- serializacja kroku (kod Lua)
local function ser(v)
    local t = type(v)
    if t == "string" then return ("%q"):format(v) end
    if t == "table" then
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        local parts = {}
        local isArr = #v == #keys
        for _, k in ipairs(keys) do
            if isArr then parts[#parts + 1] = ser(v[k])
            elseif type(k) == "string" and k:match("^[%a_][%w_]*$") then parts[#parts + 1] = k .. "=" .. ser(v[k])
            else parts[#parts + 1] = "[" .. ser(k) .. "]=" .. ser(v[k]) end
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return tostring(v)
end
F.ser = ser

-- ---------------------------------------------------------------- stan fuzzera (poza grą: tylko to, co potrzebne do niezmienników i dostępności)
local stepNo, firstFail, nfail
local inCombat = false
local ids = {}            -- id wroga ("e1") -> guid
local combatUsed = {}     -- root -> true (raz na walke)
local T = {open = false}  -- stan bieżącej tury
local expectMode = not FUZZMODE

local cov = {refund2 = 0, bis_kill = 0, summary = 0, use = 0, quick = 0, deto = 0, finale = 0, bis = 0, refund = 0, attack = 0, kill = 0, turns = 0, skip = 0, crit = 0, ladder = 0, q4 = 0}
F.cov = cov

local function fail(msg)
    nfail = (nfail or 0) + 1
    if firstFail == nil then firstFail = {step = stepNo, msg = msg} end
    if expectMode then S.expect("niezmiennik, krok " .. tostring(stepNo) .. ": " .. msg, false) end
end

-- Gotowosc do detonacji liczona niezaleznie od Mechanics/Detonator.lua (z rejestru): >= DETONATOR_MIN_DEBUFFS roznych rodzin DoT
-- (dot i nie poza_prestizem: Okaleczenie i Zguba sie nie licza), dowolny poziom, wg statusow celu w atrapie swiata.
local function readyIndep(g)
    local e = W_CHAR(g)
    if e == nil then return false end
    local n = 0
    for _, f in ipairs(R.debuffFamilies or {}) do
        if f.dot and not f.poza_prestizem then
            for _, st in ipairs(f.poziomy or {}) do
                if e.statuses[st] then n = n + 1 break end
            end
        end
    end
    return n >= R.balance.DETONATOR_MIN_DEBUFFS
end

-- Niezmiennik: bis Wielkiego finalu (Deto.Encore) odpala tylko na celu gotowym do detonacji (3 z 5 rodzin DoT; decyzja autora 2026-12-11).
do
    local origEncore = Deto.Encore
    Deto.Encore = function(caster, target)
        if not readyIndep(target) then fail("bis Wielkiego finalu na celu niegotowym do detonacji (" .. tostring(target):sub(-8) .. ")") end
        return origEncore(caster, target)
    end
end

-- Niezmiennik: znacznik AT_DETONABLE na zywym wrogu => gotowosc liczona z rejestru (Okaleczenie nie liczy sie do Prestizu).
-- Tylko w jedna strone: wrog stworzony z gotowymi statusami nie dostaje znacznika bez zdarzenia (atrapa).
local function checkMarks()
    for id, g in pairs(ids) do
        local e = W_CHAR(g)
        if e and not e.dead and e.enemy and e.statuses.AT_DETONABLE ~= nil and not readyIndep(g) then
            fail(("znacznik AT_DETONABLE na %s, a cel niegotowy wg rejestru (3 z 5 rodzin DoT)"):format(id))
            return
        end
    end
end

-- Niezmiennik (raz na sekwencje): koszt wariantu w Trikach wg Util.TricksCost = koszt z rejestru (koszt_wariantow, inaczej kontenera).
local function checkVariantCosts()
    for name, reg in pairs(R.spells) do
        local function want(v)
            return tonumber(tostring((reg.koszt_wariantow or {})[v] or reg.koszt or ""):match("AT_Tricks:(%d+)")) or 0
        end
        if U.TricksCost(name) ~= want(name) then fail(("U.TricksCost(%s) = %s, rejestr %d"):format(name, tostring(U.TricksCost(name)), want(name))) end
        for _, v in ipairs(reg.warianty or {}) do
            if U.TricksCost(v) ~= want(v) then fail(("U.TricksCost(%s) = %s, rejestr %d (wariant z wlasnym kosztem?)"):format(v, tostring(U.TricksCost(v)), want(v))) end
        end
    end
end

local function newTurnState()
    return {open = false, groups = {}, ngroups = 0, free = 0, skills = 0, actions = 1, bonus = 1, once = {},
            prevNQ = nil, prevFinale = false, ladder = {}, quickUses = 0, refunds = 0, bis = 0, startPool = nil, spentSeen = nil}
end
T = newTurnState()

function F.reset_all()
    stepNo, firstFail, nfail = 0, nil, 0
    ids = {}
    combatUsed = {}
    T = newTurnState()
end
F.reset_all()

-- ---------------------------------------------------------------- niezmienniki
local START = {chain = "", show = 0, armed = false, quick = 0, ladderSrc = "", ladderStep = 0, pending4 = false,
               freeRepeat = false, finale = false, finaleAt = 0, skills = 0, grand = false}

local function nextQuick(st) return TC.QuickCost(st.quick, TC.WithFinale(st, {})) end

local function checkStartFields(st, where)
    for k, v in pairs(START) do
        local got = st[k]
        if got == nil then got = v end
        if got ~= v then return fail(("pola tury po %s: %s = %s (ma byc %s)"):format(where, k, tostring(got), tostring(v))) end
    end
end

-- Odczyt nowych wpisow atrapy po kroku: bledy "E", Prestiz (zwrot), bis; potem czyszczenie dziennikow.
local function drain()
    local err, bis, refunds = nil, 0, 0
    local ladder = {}
    local skipRefund = 0
    for i = 1, #LOGS do
        local l = tostring(LOGS[i])
        if l:find("zwrot juz w tej rundzie", 1, true) then skipRefund = skipRefund + 1 end
        if err == nil and l:sub(1, 2) == "E " then err = l end
        if l:find("bis - darmowy Prestiz", 1, true) then bis = bis + 1 end
    end
    for i = 1, #OSI_CALLS do
        local c = OSI_CALLS[i]
        if c.name == "ApplyStatus" and tostring(c.args[1]):sub(-36) == hg then
            local st = tostring(c.args[2])
            if st == "AT_DETO_REFUND" then refunds = refunds + 1
            elseif (st:sub(1, 10) == "AT_LADDER_" and st ~= "AT_LADDER_EV_CRIT") or st == "AT_OVATION_TRICK" then ladder[st] = (ladder[st] or 0) + 1 end
        end
    end
    S.clear_calls()
    return err, bis, refunds, ladder, skipRefund
end

local function check(kind)
    local err, bis, refunds, ladder, skipRefund = drain()
    if err then fail("brak bledow w logu: " .. err:sub(1, 200)) end
    if next(OSI_UNKNOWN) ~= nil then
        local n = {}
        for k in pairs(OSI_UNKNOWN) do n[#n + 1] = tostring(k) end
        table.sort(n)
        fail("atrapa nie zna Osi." .. table.concat(n, ","))
        for k in pairs(OSI_UNKNOWN) do OSI_UNKNOWN[k] = nil end
    end
    local pool, max = S.tricks(), S.max()
    if pool < 0 or pool > max then fail(("Triki w [0, max]: %s, max %s"):format(tostring(pool), tostring(max))) end
    local st = S.state()
    local nq = nextQuick(st)
    if T.open then
        -- doplata Szybkich w turze nie maleje; wyjatek: aktywacja Wielkiego finalu (celowo 0, 0, 0 od aktywacji)
        local activated = st.finale == true and not T.prevFinale
        if T.prevNQ ~= nil and nq < T.prevNQ and not activated then
            fail(("doplata Szybkich maleje w turze: %d -> %d (Szybkie uzyc %s, finale %s)"):format(T.prevNQ, nq, tostring(st.quick), tostring(st.finale)))
        end
        T.prevNQ, T.prevFinale = nq, st.finale == true
        -- Rytm: dlugosc ciagu <= liczba roznych grup skilli w turze; Show <= grupy + darmowe powtorki (Szybka reka III: nastepny skill nie jest powtorka)
        local show = tonumber(st.show) or 0
        if show > T.ngroups + T.free then
            fail(("Rytm %d > rozne skille w turze %d (+ %d darmowych powtorek)"):format(show, T.ngroups, T.free))
        end
        local chainLen = #TC.List(st.chain)
        if chainLen > T.ngroups then fail(("ciag Rytmu %d > rozne grupy %d"):format(chainLen, T.ngroups)) end
        if (tonumber(st.quick) or 0) ~= T.quickUses then
            fail(("licznik Szybkich sztuczek %s != wykonane Szybkie uzycia %d"):format(tostring(st.quick), T.quickUses))
        end
        if (tonumber(st.skills) or 0) ~= T.skills then
            fail(("licznik skilli w turze %s != wykonane skille %d"):format(tostring(st.skills), T.skills))
        end
    end
    -- drabinka: kazdy szczebel najwyzej raz na ture, razem najwyzej 3 (akcja, akcja dodatkowa, Trick)
    for name, n in pairs(ladder) do
        T.ladder[name] = (T.ladder[name] or 0) + n
        if T.ladder[name] > 1 then fail(("drabinka: szczebel %s %d razy w jednej turze"):format(name, T.ladder[name])) end
    end
    if (tonumber(st.ladderStep) or 0) > #TC.LADDER_RUNGS then fail("drabinka: szczebel " .. tostring(st.ladderStep) .. " > " .. #TC.LADDER_RUNGS) end
    -- Owacja na stojaco tylko gdy Tempo nie wyplacilo premii za 0 Trikow w tej turze (Ladder.Ovation, wariant C)
    if (ladder["AT_OVATION_TRICK"] or 0) > 0 and Tempo.PaidZero(host) then fail("Owacja na stojaco zwrocona mimo premii Tempa za 0 Trikow") end
    checkMarks()
    -- Prestiz: zwrot za zabojstwo najwyzej raz na runde (1 tura = 1 runda w scenariuszach)
    T.refunds = T.refunds + refunds
    cov.refund = cov.refund + refunds
    cov.bis = cov.bis + bis
    cov.refund2 = cov.refund2 + skipRefund   -- proba drugiego zwrotu w rundzie (mod ja odrzuca)
    if bis > 0 and (refunds > 0 or skipRefund > 0) then cov.bis_kill = cov.bis_kill + 1 end
    if (tonumber(st.quick) or 0) > cov.q4 then cov.q4 = tonumber(st.quick) end
    if (tonumber(st.ladderStep) or 0) > cov.ladder then cov.ladder = tonumber(st.ladderStep) end
    if T.refunds > 1 then fail("zwrot Prestizu " .. T.refunds .. " razy w jednej rundzie") end
    -- bis: najwyzej raz na final
    T.bis = T.bis + bis
    if FUZZ and FUZZ.selftest and bis > 0 then fail("selftest: bis wystapil (sztuczny niezmiennik do sprawdzenia minimalizacji)") end
    if T.bis > 1 then fail("bis Wielkiego finalu " .. T.bis .. " razy w jednym finale") end
    return st
end

-- Uklon (AT_BOW_FREE, Mechanics/Bow.lua): nastepny skill z listy TRICKS bez Trikow, bez akcji i bez liczenia Szybkich sztuczek (Z1).
-- Silnik scen.lua nadal pobiera koszt z rejestru (nie modeluje zniżki danych): pula jest wtedy zanizona, niezmienniki puli bez zmian.
local TRICKS = {}
for _, n in ipairs((R.lists or {}).TRICKS or {}) do TRICKS[n] = true end
local QUICK_BOW = {}
for _, n in ipairs((R.lists or {}).QUICK_BOW or {}) do QUICK_BOW[n] = true end
local function bowFree(spell)
    local cls = TC.Classify(spell)
    return H.statuses.AT_BOW_FREE ~= nil and cls.kind == "skill" and cls.group ~= nil and TRICKS[cls.root] == true
end

-- ---------------------------------------------------------------- dostepnosc (jak w grze: zdolnosc niedostepna = krok pominiety)
local function alive(id)
    local g = ids[id]
    local e = g and W_CHAR(g)
    return e and not e.dead and g or nil
end

local function avail(spell, id, o)
    o = o or {}
    local root = rootOfVariant[spell]
    local reg = root and R.spells[root]
    if reg == nil or not T.open then return false end
    if reg.wewnetrzny or reg.debug or reg.probe then return false end
    if (reg.poziom or 99) > H.level then return false end
    for name, s in pairs(R.spells) do
        if s.zastepuje == root and (s.poziom or 99) <= H.level then return false end   -- zastapiona wyzsza ranga
    end
    if reg.raz_na_ture and T.once[root] then return false end
    if reg.raz_na_walke and combatUsed[root] then return false end
    local cls = TC.Classify(spell)
    local quick = o.quick == true
    if quick and not (H.passives.AT_QuickTricks and cls.kind == "skill" and reg.kosztuje_akcje) then return false end
    -- Uklon + Szybkie sztuczki: warstwa AT_QUICK_BOW_N tylko dla listy QUICK_BOW; skill z bez_uklonu (Gwozdz programu, 2026-12-11) przy Uklonie bez wariantu Szybkich
    if quick and H.statuses.AT_BOW_FREE ~= nil and not QUICK_BOW[spell] then return false end
    local needsTarget = (reg.zadaje_obrazenia or reg.ma_rzut_na_trafienie) and true or false
    if needsTarget then
        local g = alive(id)
        if g == nil then return false end
        if root == "AT_Detonator" and not (W_CHAR(g).statuses.AT_DETONABLE) then return false end
    end
    if reg.kosztuje_akcje and not quick and not bowFree(spell) and T.actions <= 0 then return false end
    if tostring(reg.koszt or ""):find("BonusActionPoint", 1, true) and T.bonus <= 0 then return false end
    if S.cost(spell, o) > S.tricks() then return false end
    return true
end
F.avail = avail

-- ---------------------------------------------------------------- kroki
local function guarded(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then fail("blad Lua w kroku: " .. tostring(err):sub(1, 300)) end
end

function F.setup(o)
    o = o or {}
    if inCombat then guarded(S.end_combat) end
    F.reset_all()
    rs = tonumber(o.rng) or 1
    for _, p in ipairs(CHOICE_A) do H.passives[p] = nil end
    for _, p in ipairs(CHOICE_B) do H.passives[p] = nil end
    for _, p in ipairs(o.choice or {}) do H.passives[p] = true end
    guarded(S.setup, {tricks = o.tricks, max = o.max})
    checkVariantCosts()
    inCombat = true
    S.clear_calls()
    stepNo = 0
end

function F.enemy(id, name, statuses, opts)
    stepNo = stepNo + 1
    guarded(function() ids[id] = S.enemy(name or id, statuses or {}, opts) end)
    check("enemy")
end

function F.turn_start()
    stepNo = stepNo + 1
    if T.open or not inCombat then return end
    T = newTurnState()
    T.open = true
    cov.turns = cov.turns + 1
    guarded(S.turn_start)
    T.startPool = S.tricks()
    -- Zwroty z poczatku tury (Owacja na stojaco) atrapa naklada dopiero po rozliczeniu kroku, juz po bazie podsumowania; w grze status
    -- dziala od razu (baza je zawiera), wiec liczymy je do puli startowej, nie do "odzyskanych".
    do local acc = TS.Acc(host) T.startGain = acc and acc.gained or 0 end
    local st = check("turn_start")
    if nextQuick(st) ~= TC.QUICK_COSTS[1] then fail("start tury: doplata Szybkich nie jest QUICK_COSTS[1]: " .. nextQuick(st)) end
    checkStartFields(st, "starcie tury")
    T.prevNQ, T.prevFinale = nextQuick(st), st.finale == true
end

function F.turn_end()
    stepNo = stepNo + 1
    if not T.open then return end
    guarded(S.turn_end)
    T.open = false   -- niezmienniki "w turze" nie dotycza stanu po koncu tury
    local st = check("turn_end")
    if nextQuick(st) ~= TC.QUICK_COSTS[1] then
        fail(("po koncu tury doplata Szybkich %d (ma byc QUICK_COSTS[1] = %d)"):format(nextQuick(st), TC.QUICK_COSTS[1]))
    end
    checkStartFields(st, "koncu tury")
    if st.inTurn == true then fail("po koncu tury inTurn = true") end
    if H.statuses.AT_GRAND_FINALE then fail("po koncu tury status AT_GRAND_FINALE zostal na postaci") end
    -- podsumowanie tury: wydane i odzyskane zgadzaja sie ze zmiana puli w turze
    local txt = TS.Last(host)
    if TS.ENABLED and txt and T.startPool then
        local spent, gained = tostring(txt):match("spent (%d+), regained (%d+)")
        if spent then
            cov.summary = cov.summary + 1
            local delta = S.tricks() - T.startPool
            if tonumber(gained) - (T.startGain or 0) - tonumber(spent) ~= delta then
                fail(("podsumowanie tury: odzyskane %s - wydane %s != zmiana puli %d (%s)"):format(gained, spent, delta, txt))
            end
        end
    end
end

function F.use(spell, id, o)
    stepNo = stepNo + 1
    o = o or {}
    if not avail(spell, id, o) then cov.skip = cov.skip + 1 return end
    local root = rootOfVariant[spell]
    cov.use = cov.use + 1
    if o.quick then cov.quick = cov.quick + 1 if not bowFree(spell) then T.quickUses = T.quickUses + 1 end end
    if root == "AT_Detonator" then cov.deto = cov.deto + 1 end
    if root == "AT_GrandFinale" then cov.finale = cov.finale + 1 end
    local reg = R.spells[root]
    local cls = TC.Classify(spell)
    local target = nil
    if reg.zadaje_obrazenia or reg.ma_rzut_na_trafienie then target = alive(id) end
    local bow = bowFree(spell)
    if reg.kosztuje_akcje and not o.quick and not bow then T.actions = T.actions - 1 end
    if tostring(reg.koszt or ""):find("BonusActionPoint", 1, true) then T.bonus = T.bonus - 1 end
    if reg.raz_na_ture then T.once[root] = true end
    if reg.raz_na_walke then combatUsed[root] = true end
    if cls.kind == "skill" and cls.group then
        T.skills = T.skills + 1
        if not T.groups[cls.group] then T.groups[cls.group] = true T.ngroups = T.ngroups + 1 end
    end
    if cls.freeNext then T.free = T.free + 1 end
    local so = {quick = o.quick, debuffs = o.debuffs, events = o.events, hit = o.hit}
    guarded(S.use, spell, target, so)
    check("use")
end

function F.finale() return F.use("AT_GrandFinale", nil, {}) end

function F.attack(id)
    stepNo = stepNo + 1
    if not T.open then return end
    local g = alive(id)
    if g == nil or T.actions <= 0 then return end
    T.actions = T.actions - 1
    cov.attack = cov.attack + 1
    guarded(S.attack, g)
    check("attack")
end

function F.kill(id)
    stepNo = stepNo + 1
    if not T.open then return end
    local g = alive(id)
    if g == nil then return end
    cov.kill = cov.kill + 1
    guarded(S.kill, g)
    check("kill")
end

-- trafienie krytyczne skilla (znacznik drabinki; w grze nakladany na postac przez hak OnAttack)
function F.crit()
    stepNo = stepNo + 1
    if not T.open then return end
    cov.crit = cov.crit + 1
    guarded(S.status, host, "AT_LADDER_EV_CRIT", "krytyk")
    check("crit")
end

function F.finish()
    if expectMode then
        S.expect(("niezmienniki (%d krokow)"):format(stepNo), nfail == 0, (nfail ~= 0) and firstFail.msg or nil)
    end
    return nfail == 0
end
F.failure = function() return firstFail end

-- ---------------------------------------------------------------- losowanie
-- Krok jest losowany i od razu wykonywany (generator widzi stan: dostepnosc skilli, akcje, pule), wiec prawie kazdy krok cos robi.
local function pick(t) return t[math.random(#t)] end

local function randDebuff(fam)
    local lv = FAMLV[fam]
    local i = 1
    local r = math.random()
    if r > 0.55 then i = 2 end
    if r > 0.85 then i = 3 end
    i = math.min(i, #lv)
    return lv[i], math.random(1, 4)
end

local function families(g)
    local n, seen = 0, {}
    for s in pairs(W_CHAR(g).statuses) do
        for _, f in ipairs(FAMS) do
            for _, name in ipairs(FAMLV[f]) do
                if name == s and not seen[f] then seen[f] = true n = n + 1 end
            end
        end
    end
    return n
end

local STOP = {}

local function genSequence(level, len, emit)
    local function E(src) if not emit(src) then error(STOP, 0) end end
    local a, b = choiceCounts(level)
    local pa, pb = {table.unpack(CHOICE_A)}, {table.unpack(CHOICE_B)}
    local choice = {}
    for _ = 1, a do choice[#choice + 1] = table.remove(pa, math.random(#pa)) end
    for _ = 1, b do choice[#choice + 1] = table.remove(pb, math.random(#pb)) end
    local combo = level >= 10 and math.random() < 0.2
    E(("F.setup(%s)"):format(ser({tricks = combo and S.max() or math.random(0, S.max()), choice = choice, rng = math.random(1, 1000000)})))
    local elist, nE = {}, 0
    local function newEnemy()
        nE = nE + 1
        local id = "e" .. nE
        elist[#elist + 1] = id
        local st = {}
        if math.random() < 0.4 then
            local fams = {table.unpack(FAMS)}
            for _ = 1, math.random(1, 3) do
                local f = table.remove(fams, math.random(#fams))
                local s, t = randDebuff(f)
                st[s] = t
            end
        end
        -- Okaleczenie (poza_prestizem) na co drugim wrogu: nie moze liczyc sie do gotowosci Prestizu (bez losowania: strumien zrodel bez zmian)
        if nE % 2 == 0 then st.AT_MAIMED = 2 end
        local o = {pos = {math.random(-6, 6), 0, math.random(-6, 6)}}
        if math.random() < 0.5 then o.dies = "AT_DETO_D10" end
        E(("F.enemy(%s, %s, %s, %s)"):format(ser(id), ser("Wrog " .. nE), ser(st), ser(o)))
    end
    for _ = 1, math.random(1, 3) do newEnemy() end
    local skills = available(level)
    local pool, hasDeto, hasFinale = {}, false, false
    for _, name in ipairs(skills) do
        if name == "AT_Detonator" then hasDeto = true
        elseif name == "AT_GrandFinale" then hasFinale = true
        else
            local reg = R.spells[name]
            if #(reg.warianty or {}) > 0 then
                for _, v in ipairs(reg.warianty) do pool[#pool + 1] = v end
            else
                pool[#pool + 1] = name
            end
        end
    end
    local function aliveList()
        local out = {}
        for _, id in ipairs(elist) do if alive(id) then out[#out + 1] = id end end
        return out
    end
    local function targetPick()
        local al = aliveList()
        if #al == 0 then return nil end
        if math.random() < 0.55 then   -- celuj w wroga z najwieksza liczba rodzin (Prestiz bywa mozliwy)
            local best, bn = al[1], -1
            for _, id in ipairs(al) do local n = families(ids[id]) if n > bn then best, bn = id, n end end
            return best
        end
        return pick(al)
    end
    local function makeOpts(spell, id, forceQuick)
        local o = {}
        if level >= 4 and (forceQuick or T.actions <= 0 or math.random() < 0.4) then o.quick = true end
        if id then
            if math.random() < 0.12 then o.hit = false
            else
                local fam = VARFAM[spell]
                if fam == nil and math.random() < 0.4 then fam = pick(FAMS) end
                if fam then
                    o.debuffs = {}
                    local s, t = randDebuff(fam)
                    o.debuffs[s] = t
                    if math.random() < 0.3 then
                        local s2, t2 = randDebuff(pick(FAMS))
                        o.debuffs[s2] = t2
                    end
                end
                if math.random() < 0.1 then o.events = {"AT_ACE_EV"} end
            end
        end
        return o
    end
    -- losuje dostepny skill (do 8 prob); zwraca true, gdy wykonal krok
    local function useRandom(forceQuick)
        for _ = 1, 8 do
            local spell = pick(pool)
            local reg = R.spells[rootOfVariant[spell]]
            local needs = reg.zadaje_obrazenia or reg.ma_rzut_na_trafienie
            local id = needs and targetPick() or nil
            local o = makeOpts(spell, id, forceQuick)
            if avail(spell, id, o) then
                E(("F.use(%s, %s, %s)"):format(ser(spell), id and ser(id) or "nil", ser(o)))
                return true
            end
        end
        return false
    end
    local function useDeto()
        if not hasDeto then return false end
        for _, id in ipairs(aliveList()) do
            if avail("AT_Detonator", id, {}) then
                E(("F.use(\"AT_Detonator\", %s, {})"):format(ser(id)))
                return true
            end
        end
        return false
    end
    local steps = 1 + #elist
    local turns = 0
    -- Ukierunkowane kombinacje (Prestiz + bis zabijajace w jednej rundzie, Prestiz w kolejnych turach): zwrot za zabojstwo raz na runde
    if combo then
        local fam3 = {AT_BLEEDING_I = 3, AT_POISONED_I = 3, AT_BURNING_I = 3}
        local function dEnemy(pos)
            nE = nE + 1
            local id = "e" .. nE
            elist[#elist + 1] = id
            E(("F.enemy(%s, %s, %s, %s)"):format(ser(id), ser("Cel " .. nE), ser({AT_BLEEDING_I = 3, AT_POISONED_I = 3}),
                ser({pos = pos, dies = "AT_DETO_D10"})))
            return id
        end
        local x, y, z = dEnemy({1, 0, 2}), dEnemy({-2, 0, 1}), dEnemy({0, 0, -3})
        local function prime(id, quick)   -- trzecia rodzina => AT_DETONABLE
            E(("F.use(\"AT_Lacerating_Bleed\", %s, %s)"):format(ser(id), ser({debuffs = fam3, quick = quick or nil})))
        end
        local function detoOn(id) E(("F.use(\"AT_Detonator\", %s, {})"):format(ser(id))) end
        local function finaleBurst()
            E("F.finale()")
            for _ = 1, 3 do useRandom(true) end
            steps = steps + 4
        end
        E("F.turn_start()")
        prime(x) prime(y, level >= 4)
        local order = math.random(3)
        if level == 20 and order == 1 then      -- Prestiz zabija, potem bis zabija w tej samej rundzie
            detoOn(x) finaleBurst()
        elseif level == 20 and order == 2 then  -- bis zabija, potem Prestiz w tej samej rundzie
            finaleBurst() detoOn(x)
        else
            detoOn(x)
        end
        E("F.turn_end()")
        E("F.turn_start()")                     -- kolejna runda: zwrot znowu dozwolony
        prime(y) prime(z, level >= 4)
        detoOn(y)
        E("F.turn_end()")
        steps = steps + 12
    end
    while steps < len and turns < 40 do
        turns = turns + 1
        E("F.turn_start()") steps = steps + 1
        local n = math.random(1, 7)
        local i = 0
        while i < n do
            i = i + 1
            local r = math.random()
            local al = aliveList()
            if r < 0.52 then
                if not useRandom() then break end
            elseif r < 0.64 then
                if not useDeto() then useRandom() end
            elseif r < 0.70 then
                if #al > 0 then E(("F.attack(%s)"):format(ser(pick(al)))) end
            elseif r < 0.77 then
                if #al > 0 then E(("F.kill(%s)"):format(ser(pick(al)))) end
            elseif r < 0.82 and level >= 8 then
                E("F.crit()")
            elseif r < 0.90 and hasFinale and not combatUsed.AT_GrandFinale then
                E("F.finale()")
                if math.random() < 0.8 then   -- seria Szybkich sztuczek w finale (3 darmowe, bis, potem doplaty)
                    for _ = 1, math.random(3, 6) do useRandom(true) steps = steps + 1 end
                end
            elseif r < 0.95 and nE < 7 then
                newEnemy()
            else
                useRandom()
            end
            steps = steps + 1
        end
        E("F.turn_end()") steps = steps + 1
    end
end

-- Wykonanie jednego kroku zapisanego jako kod Lua.
local env = {F = F}
local function execSrc(src)
    local fn, err = load(src, "krok", "t", env)
    if fn == nil then fail("zly krok " .. tostring(err)) return end
    local ok, e = pcall(fn)
    if not ok then fail("blad Lua w kroku: " .. tostring(e):sub(1, 300)) end
end

if FUZZMODE then
    local t0 = os.clock()
    S.quiet(true)
    -- diagnostyka na dysk (dziennik tur, log) niepotrzebna w fuzzerze: bez zapisu plikow i bez serializacji dziennikow
    local origSave = Ext.IO.SaveFile
    Ext.IO.SaveFile = function() return true end
    local origStringify = Ext.Json.Stringify   -- glowny koszt czasu; mod nie czyta wyniku
    Ext.Json.Stringify = function() return "{}" end
    local level = H.level
    local seed, nseq, len = FUZZ.seed or 1, FUZZ.n or 100, FUZZ.len or 40
    local totalSteps, totalFail, shown = 0, 0, {}
    if FUZZ.replay then
        F.reset_all()
        local bad
        for i, src in ipairs(FUZZ.replay) do
            execSrc(src)
            if firstFail then bad = i break end
        end
        if bad then realPrint(("FUZZREPLAY|FAIL|%d|%s"):format(bad, firstFail.msg)) else realPrint("FUZZREPLAY|OK") end
    else
        for k = (FUZZ.first or 0) + 1, (FUZZ.first or 0) + nseq do
            math.randomseed(seed * 100003 + level * 1009 + k)
            F.reset_all()
            local list = {}
            local function emit(src)
                list[#list + 1] = src
                execSrc(src)
                return firstFail == nil
            end
            local ok, err = pcall(genSequence, level, len, emit)
            if not ok and err ~= STOP then fail("blad generatora: " .. tostring(err)) end
            totalSteps = totalSteps + #list
            if firstFail then
                totalFail = totalFail + 1
                local key = firstFail.msg:match("^([^:%d%(]+)") or firstFail.msg
                shown[key] = (shown[key] or 0) + 1
                if shown[key] <= 2 then
                    realPrint(("FUZZ FAIL seed=%d level=%d seq=%d step=%d niezmiennik: %s"):format(seed, level, k, #list, firstFail.msg))
                    for i = 1, #list do realPrint("FUZZSEQ|" .. list[i]) end
                    realPrint("FUZZEND")
                end
            end
        end
        realPrint(("FUZZSTAT|%d|%d|%d|%.2f"):format(nseq, totalSteps, totalFail, os.clock() - t0))
        realPrint("FUZZCOV|" .. ser(F.cov))
    end
    Ext.IO.SaveFile = origSave
    Ext.Json.Stringify = origStringify
    S.quiet(false)
end

return F
