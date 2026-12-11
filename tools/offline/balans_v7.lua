-- Model balansu v7: obrazenia AT liczone na PRAWDZIWYM kodzie moda (Lua przez atrape BG3SE, silnik scenariuszy tools/offline/scen.lua)
-- zamiast osobnego modelu w Pythonie (dawny tools/balance_v6.py). Uruchamia: tools/balance_v7.py (jeden proces = jeden poziom postaci).
-- Wejscie: globalna tabela V7 (ustawia wrapper z balance_v7.py): {variant = "1"|"3"|"boss", combo = {name =, passives = {...}},
--   n = walk w ocenie koncowej, k = ziaren na kandydata w przeszukiwaniu, steps1/steps2 = kroki wspinaczki w 1. i nastepnych rundach, seed =}.
-- Wyjscie: linia "V7RES|poziom|wariant|kombinacja|srednia z 4 tur|1. tura|t1|t2|t3|t4|plan".
--
-- Co robi MOD (prawdziwy kod): koszty i Szybkie sztuczki, Rytm/Showman, Tempo, drabinka, Prestiz, Wielki final, Ostatni trik, Uklon, Moc,
--   As w rekawie (zwrot), rzuty k20 debuffow i kubek (DebuffRoll: zadania AT_DREQ_* nakladane przez model, rzut przez Ext.Math.Random),
--   Salwa (strzaly 2-3, rzut na trafienie, k20 debuffow), Seria (obrazenia skokow, przeniesienie debuffu, doplaty), Przebicie (losowy debuff).
-- Co robi MODEL (tam, gdzie w grze robi to silnik gry): rzut na trafienie k20 vs KP, krytyk (kosci x2), premie do trafienia z danych
--   (statusy/pasywki Boosts), przewaga, znacznik Asa, rzut obronny Przebicia, wybor kolejnych celow Serii, tiki DoT i uplyw statusow,
--   rodzina debuffu: wyzszy poziom zdejmuje nizszy. Liczby: tylko tools/balans.json (R.balance) i dane statow; zalozenia walki: BAZY_PORÓWNAWCZE.
local S = SCEN_S or dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local realPrint = print
-- dziennik diagnostyczny moda wylaczony jak w wydaniu (Core/Log.lua: Log.SetEnabled); bez formatowania linii liczenie jest ok. 2x szybsze.
-- V7.log = true wlacza go (bledy moda "E ..." trafiaja wtedy do ostrzezen V7WARN).
if not (V7 and V7.log) then Ext.Require("Core/Log.lua").SetEnabled(false) end
local H, host = S.H, S.host
local hg = host:sub(-36)
local LEVEL = H.level
local CHOICE_PASSIVES = {"AT_Tempo", "AT_Showman", "AT_Audience", "AT_LongShow"}
local ROUNDS = 4

-- ---------------------------------------------------------------- konfiguracja i zalozenia walki
local cfg = V7 or {variant = "1", combo = {name = "-", passives = {}}, n = 40, k = 3, steps1 = 5, steps2 = 2, seed = 1}
local boss = cfg.variant == "boss"
local NTG = (cfg.variant == "3") and 3 or 1
local ACS = boss and 3 or 0

local function params(L)
    local p = {L = L}
    p.prof = 2 + (L - 1) // 4
    p.dex = L < 4 and 3 or (L < 8 and 4 or 5)
    p.cha = L < 12 and 3 or (L < 16 and 4 or 5)
    p.ench = L < 5 and 0 or (L < 9 and 1 or (L < 12 and 2 or 3))
    p.ac = (L < 5 and 13 or (L < 9 and 14 or (L < 12 and 15 or 16))) + ACS
    p.save = (L < 9 and 2 or (L < 13 and 3 or (L < 17 and 4 or 5))) + ACS   -- zalozenie (jak dawny model v6): mod. rzutu obronnego Sily celu
    return p
end
local P = params(LEVEL)

-- statystyki w atrapie: Zr i Cha wg poziomu, bron k6 + Zr + zaklecie; sztylet k4 + Zr + zaklecie (Prestiz)
H.abilities[3] = 10 + 2 * P.dex
H.abilities[7] = 10 + 2 * P.cha
local dmgEnch = (cfg.no_ench_dmg) and 0 or P.ench   -- V7.no_ench_dmg = true: zaklecie broni tylko w trafieniu (analiza roznic wzgledem v6)
S.WEAPON = {dice = "1d6", mod = P.dex + dmgEnch}
S.MELEE = {dice = "1d4", mod = P.dex + dmgEnch}
S.CHA = P.cha
S.EXTRA.level_token = true
S.EXTRA.melee_token = true

-- pula Trikow: z progresji (run_tests: pula + 1) bez zalozonego bonusu, plus progi sumy mod. Zr+Cha z balans.json
local BASE_POOL = S.max() - 1
local function poolSize()
    local gain, sum = 0, P.dex + P.cha
    for i = 1, 5 do
        local t = R.balance["TRICKS_POOL_THRESHOLD_" .. i]
        if t and sum >= t then gain = gain + (R.balance.TRICKS_POOL_GAIN or 1) end
    end
    return BASE_POOL + gain
end
local POOL = cfg.pool or poolSize()   -- V7.pool: nadpisanie puli (analiza roznic wzgledem v6)

-- KP celu w atrapie (U.ArmorClass czyta Armor.ArmorClass)
do
    local orig = Ext.Entity.Get
    Ext.Entity.Get = function(g)
        local e = orig(g)
        local c = W_CHAR(g)
        if e and c and c.ac then e.Armor = {ArmorClass = c.ac} end
        return e
    end
end

-- ---------------------------------------------------------------- losowosc (stale ziarno; dwa strumienie: mod i silnik)
local function lcg(seed)
    local st = (seed * 2654435761 + 12345) % 2147483648
    if st == 0 then st = 1 end
    local function nxt()
        st = (st * 1103515245 + 12345) % 2147483648
        return st / 2147483648
    end
    for _ = 1, 4 do nxt() end
    return function(a, b)
        local x = nxt()
        if a == nil then return x end
        if b == nil then return 1 + math.floor(x * a) end
        return a + math.floor(x * (b - a + 1))
    end
end
local rM, rA = lcg(1), lcg(2)
Ext.Math.Random = function(a, b) return rM(a, b) end   -- rzuty moda (DebuffRoll, Salwa, Seria, Przebicie)
local function d20() return rA(20) end
local function rollDice(expr)
    local n, d = expr:match("^(%d+)d(%d+)$")
    local t = 0
    for _ = 1, tonumber(n) do t = t + rA(tonumber(d)) end
    return t
end

-- ---------------------------------------------------------------- rejestr: skille
local REG = R.spells
local function highest(rootName)
    -- najwyzsza dostepna ranga (Mistrzostwo: zastepuje)
    local cur = rootName
    while true do
        local nxt
        for name, s in pairs(REG) do
            if s.zastepuje == cur and (s.poziom or 99) <= LEVEL then nxt = name end
        end
        if nxt == nil then return cur end
        cur = nxt
    end
end
local function has(rootName) return REG[rootName] ~= nil and (REG[rootName].poziom or 99) <= LEVEL end
local SPELL = {}   -- symbol -> spell glowny (kontener)
local function buildSymbols()
    local syms = {}
    local function add(sym, rootName)
        if has(rootName) then SPELL[sym] = highest(rootName) syms[#syms + 1] = sym end
    end
    add("L", "AT_Lacerating")
    add("V", "AT_Volley")
    add("S", "AT_Split")
    add("A", "AT_Aimed")
    add("P", "AT_Piercing_I")
    add("D", "AT_Detonator")
    add("Z", "AT_Sleight")
    local bis = false   -- Uklon (AT_TakeABow) daje pasywka Dlugi pokaz (Bis, wybor B)
    for _, pn in ipairs(cfg.combo.passives or {}) do if pn == "AT_LongShow" then bis = true end end
    if bis then add("B", "AT_TakeABow") end
    add("F", "AT_GrandFinale")
    syms[#syms + 1] = "W"   -- zwykly atak
    return syms
end
local SYMS = buildSymbols()

local TRICKS_LIST = {}
for _, n in ipairs((R.lists or {}).TRICKS or {}) do TRICKS_LIST[n] = true end

-- rodziny debuffow
local FAM, FAMORDER = {}, {}
for _, f in ipairs(R.debuffFamilies or {}) do FAM[f.id] = f FAMORDER[#FAMORDER + 1] = f.id end
local STATUS_FAM = {}
for id, f in pairs(FAM) do for i, s in ipairs(f.poziomy) do STATUS_FAM[s] = {id = id, level = i} end end
local DOTS = {"BLEEDING", "POISONED", "BURNING", "CORROSION", "SHOCK"}   -- pakiet 2: 5 rodzin DoT (Prestiz: 3 z 5)
local VOLLEY_PAIRS = {AT_Volley_BloodMist = {"BLEEDING", "POISONED"}, AT_Volley_Rot = {"POISONED", "BURNING"}, AT_Volley_Embers = {"BLEEDING", "BURNING"}, AT_Volley_Shock = {"SHOCK"}}
local LAC_FAM = {BLEEDING = "AT_Lacerating_Bleed", POISONED = "AT_Lacerating_Poison", BURNING = "AT_Lacerating_Burn", BANE = "AT_Lacerating_Bane", CORROSION = "AT_Lacerating_Corrosion", SHOCK = "AT_Lacerating_Shock"}

-- ---------------------------------------------------------------- stan jednej walki
local G = nil          -- biezaca walka
local inCombat = false

local function sortedKeys(t)
    local k = {}
    for key in pairs(t) do k[#k + 1] = key end
    table.sort(k)
    return k
end

local C = Ext.Require("Core/Constants.lua")
local function res() return H.res[C.RESOURCE_UUID][1] end
local function addPool(n)
    local r = res()
    local v = math.max(0, math.min(r.MaxAmount, r.Amount + n))
    if v ~= r.Amount then r.Amount = v FIRE_SUB("ActionResources", hg) end
end

local function begin(seed)
    if inCombat then
        S.end_combat()
        inCombat = false
    end
    S.clear_calls()
    rM, rA = lcg(seed * 2 + 1), lcg(seed * 2 + 2)
    for _, p in ipairs(CHOICE_PASSIVES) do H.passives[p] = nil end
    for _, p in ipairs(cfg.combo.passives or {}) do H.passives[p] = true end
    S.setup({tricks = math.min(POOL, cfg.start_tricks or POOL), max = POOL})   -- V7.start_tricks: pula Trikow na starcie walki (domyslnie pelna)
    inCombat = true
    G = {round = 0, ids = {}, mark = {}, once = {}, onceCombat = {}, actions = 1, bonus = 1, ladder = {}, spent = 0, total = 0, perRound = {}}
    for i = 1, NTG do
        local g = S.enemy("Wrog " .. i, {}, {pos = {3 * i, 0, 0}})
        W_CHAR(g).ac = P.ac
        G.ids[i] = g
    end
    S.clear_calls()
end

-- ---------------------------------------------------------------- Boosts z danych: premie do trafienia, przewaga, prog krytyka
local boostCache = {}
local function parseBoosts(name)
    local c = boostCache[name]
    if c then return c end
    c = {}
    local text = S.Stat(name, "Boosts")
    for entry in (text .. ";"):gmatch("([^;]*);") do
        local cond, body = entry:match("^IF%((.*)%):(.+)$")
        body = body or entry
        local kind, val = body:match("^RollBonus%(([%w]+),([^%)]+)%)$")
        if kind == "Attack" or kind == "RangedWeaponAttack" then
            c[#c + 1] = {cond = cond, t = "bonus", v = val}
        elseif body:match("^Advantage%(AttackRoll%)$") then
            c[#c + 1] = {cond = cond, t = "adv"}
        else
            local n = body:match("^ReduceCriticalAttackThreshold%((%d+)%)$")
            if n then c[#c + 1] = {cond = cond, t = "crit", v = tonumber(n)} end
        end
    end
    boostCache[name] = c
    return c
end
local function condOk(cond, spell, root)
    if cond == nil then return true end
    if spell and cond:find("'" .. spell .. "'", 1, true) then return true end
    if root and cond:find("'" .. root .. "'", 1, true) then return true end
    return false
end
local function evalBonus(v)
    if v == "CharismaModifier" then return P.cha end
    if v == "DexterityModifier" then return P.dex end
    if v:match("^%-?%d+$") then return tonumber(v) end
    local sign, n, d = v:match("^(%-?)(%d+)d(%d+)$")
    if sign then local t = rollDice(n .. "d" .. d) return sign == "-" and -t or t end
    return 0
end

local function rootOf(spell)
    if REG[spell] then return spell end
    for name, s in pairs(REG) do
        for _, v in ipairs(s.warianty or {}) do if v == spell then return name end end
    end
    return spell
end

local function attackMods(spell)
    local root = rootOf(spell or "")
    local bonus, adv, critRed = 0, false, 0
    local function scan(tbl)
        for _, name in ipairs(sortedKeys(tbl)) do
            for _, e in ipairs(parseBoosts(name)) do
                if condOk(e.cond, spell, root) then
                    if e.t == "bonus" then bonus = bonus + evalBonus(e.v)
                    elseif e.t == "adv" then adv = true
                    elseif e.t == "crit" then critRed = critRed + e.v end
                end
            end
        end
    end
    scan(H.statuses)
    scan(H.passives)
    return bonus, adv, 20 - critRed
end

local function markValid(g) return G.mark[g] ~= nil and G.round - G.mark[g] <= 1 end

-- rzut ataku: {hit, crit}; spell = id do warunkow premii; markOk = znacznik Asa wolno uzyc
local function rollAttack(spell, g)
    local bonus, adv, critMin = attackMods(spell)
    if markValid(g) and H.passives.AT_Ace then adv = true end
    local total = P.dex + P.prof + P.ench + bonus
    local r = d20()
    if adv then r = math.max(r, d20()) end
    if r == 1 then return {hit = false, crit = false} end
    if r >= critMin then return {hit = true, crit = true} end
    return {hit = r + total >= W_CHAR(g).ac, crit = false}
end

-- znacznik Asa (dane: AT_Ace_Miss / AT_Ace): pudlo skillem oznacza cel; trafienie oznaczonego daje AT_ACE_EV i zdejmuje znacznik
local function aceBefore(g, res)
    local evs
    if res.hit then
        if markValid(g) and H.passives.AT_Ace then evs = {"AT_ACE_EV"} G.mark[g] = nil end
    elseif H.passives.AT_Ace_Miss then
        G.mark[g] = G.round
    end
    return evs
end

-- ---------------------------------------------------------------- dane skilla: statusy na celu przy sukcesie (zadania debuffow, Powalenie)
local succCache = {}
local function successStatuses(spell)
    local c = succCache[spell]
    if c then return c end
    c = {}
    local text = S.Stat(spell, "SpellSuccess")
    for st, turns in text:gmatch("ApplyStatus%((AT_[%w_]+),100,(%d+)%)") do
        if not st:match("_EV$") then c[#c + 1] = {st, tonumber(turns)} end
    end
    succCache[spell] = c
    return c
end
local function applySuccess(spell, g)
    for _, e in ipairs(successStatuses(spell)) do
        Osi.ApplyStatus(g, e[1], e[2] * 6.0, 1, host)
    end
end

-- ---------------------------------------------------------------- rodziny debuffow na celu
local function famState(g)
    local out = {}
    local e = W_CHAR(g)
    for _, id in ipairs(FAMORDER) do
        local lv = FAM[id].poziomy
        for i = #lv, 1, -1 do
            local st = e.statuses[lv[i]]
            if st then out[id] = {level = i, turns = st.turns or 0} break end
        end
    end
    return out
end

-- wyzszy poziom zdejmuje nizsze (OnApplyFunctors RemoveStatus w danych; atrapa tego nie robi)
local function normalizeFamilies()
    for _, g in ipairs(G.ids) do
        local e = W_CHAR(g)
        for _, id in ipairs(FAMORDER) do
            local lv = FAM[id].poziomy
            local top
            for i = #lv, 1, -1 do if e.statuses[lv[i]] then top = i break end end
            if top then
                for i = 1, top - 1 do
                    if e.statuses[lv[i]] then Osi.RemoveStatus(g, lv[i]) end
                end
            end
        end
    end
end

-- wybor wariantu Rozdania: pierwsza brakujaca rodzina DoT (kolejnosc rejestru), potem DoT o najmniejszej liczbie tur (odswiezenie kubka)
local function pickLacerating(g)
    local fs = famState(g)
    for _, id in ipairs(DOTS) do
        if fs[id] == nil then return LAC_FAM[id] end
    end
    local best, bt
    for _, id in ipairs(DOTS) do
        local t = fs[id].turns + (fs[id].level - 1) * 10   -- niski poziom i malo tur = najblizej skoku kubka
        if bt == nil or t < bt then best, bt = id, t end
    end
    return LAC_FAM[best]
end

-- wybor wariantu Salwy: para pokrywajaca najwiecej brakujacych rodzin DoT na wszystkich celach, remis: mniej tur
local function pickVolley()
    local bestV, bs
    for _, v in ipairs({"AT_Volley_BloodMist", "AT_Volley_Rot", "AT_Volley_Embers", "AT_Volley_Shock"}) do
        local score = 0
        for _, g in ipairs(G.ids) do
            local fs = famState(g)
            for _, id in ipairs(VOLLEY_PAIRS[v]) do
                score = score + (fs[id] == nil and 100 or (50 - fs[id].turns))
            end
        end
        if bs == nil or score > bs then bestV, bs = v, score end
    end
    return bestV
end

-- ---------------------------------------------------------------- wykonanie skilli
local function alive(i) local g = G.ids[i] return g and not W_CHAR(g).dead and g or nil end

local function afterUse(res)
    S.clear_calls()
    normalizeFamilies()
    -- drabinka: zwrot akcji / akcji dodatkowej (status z danych); akcja nie wydana przepada (max 1)
    if H.statuses.AT_LADDER_ACTION and not G.ladder.action then G.ladder.action = true G.actions = 1 end
    if H.statuses.AT_LADDER_BONUS and not G.ladder.bonus then G.ladder.bonus = true G.bonus = 1 end
    local d = S.last and S.last.dmg or 0
    G.turnDmg = G.turnDmg + d
    G.spent = G.spent + (S.last and S.last.cost or 0)
end

-- jak wykonac skill: "free" (Uklon), "action" (akcja), "quick" (Szybka sztuczka); nil = niedostepny
local function howTo(spell, root)
    local reg = REG[root]
    if reg.raz_na_ture and G.once[root] then return nil end
    if reg.raz_na_walke and G.onceCombat[root] then return nil end
    local bonusSpell = tostring(reg.koszt or ""):find("BonusActionPoint", 1, true) ~= nil
    if bonusSpell then
        if G.bonus <= 0 then return nil end
        if S.cost(spell, {}) > S.tricks() then return nil end
        return "bonus"
    end
    if not reg.kosztuje_akcje then   -- Prestiz: bez akcji
        if S.cost(spell, {}) > S.tricks() then return nil end
        return "none"
    end
    if H.statuses.AT_BOW_FREE and TRICKS_LIST[root] then return "free" end
    if G.actions > 0 then
        if S.cost(spell, {}) > S.tricks() then return nil end
        return "action"
    end
    if H.passives.AT_QuickTricks then
        if S.cost(spell, {quick = true}) > S.tricks() then return nil end
        return "quick"
    end
    return nil
end

local function consume(how, root)
    if how == "action" then G.actions = G.actions - 1 end
    if how == "bonus" then G.bonus = G.bonus - 1 end
    local reg = REG[root]
    if reg.raz_na_ture then G.once[root] = true end
    if reg.raz_na_walke then G.onceCombat[root] = true end
end

local function useOpts(how, extra)
    local o = extra or {}
    o.quick = (how == "quick")
    o.free = (how == "free")
    return o
end

local function critLadder(res)
    if res.crit then Osi.ApplyStatus(host, "AT_LADDER_EV_CRIT", 0, 1, host) end
end

-- skill z rzutem ataku w jeden cel (Rozdanie, Gwozdz programu)
local function castSingle(sym, spell, how, tIdx)
    local g = alive(tIdx)
    if g == nil then return end
    local root = rootOf(spell)
    local res = rollAttack(spell, g)
    local evs = aceBefore(g, res)
    local o = useOpts(how, {hit = res.hit, crit = res.crit, events = evs})
    o.on_hit = function(tg, hit)
        if hit then applySuccess(spell, tg) critLadder(res) end
    end
    consume(how, root)
    S.use(spell, g, o)
    afterUse(res)
end

-- Deszcz sztuczek: rzut ataku w kazdy cel w okregu (wszyscy wrogowie), Moc i strzaly 2-3 liczy mod
local function castVolley(sym, how)
    local spell = pickVolley()
    local root = rootOf(spell)
    local rs, evsT = {}, {}
    local idx = {}
    for i = 1, NTG do if alive(i) then idx[#idx + 1] = i end end
    if #idx == 0 then return end
    for k, i in ipairs(idx) do
        local g = G.ids[i]
        rs[k] = rollAttack(spell, g)
        evsT[k] = aceBefore(g, rs[k])
    end
    local o = useOpts(how, {hit = rs[1].hit, crit = rs[1].crit, events = evsT[1], extra = {}})
    o.on_hit = function(tg, hit)
        if hit then applySuccess(spell, tg) end
        for k = 1, #idx do if rs[k].crit then critLadder(rs[k]) break end end
    end
    for k = 2, #idx do
        local g = G.ids[idx[k]]
        local r, ev = rs[k], evsT[k]
        o.extra[#o.extra + 1] = {g = g, hit = r.hit, crit = r.crit, on_hit = function(tg, hit)
            if hit then
                for _, e in ipairs(ev or {}) do Osi.ApplyStatus(tg, e, 0, 1, host) end
                applySuccess(spell, tg)
            end
        end}
    end
    consume(how, root)
    S.use(spell, G.ids[idx[1]], o)
    afterUse(rs[1])
end

-- Przebijajacy strzal: rzut obronny Sily (do 2 celow); obrazenia i Moc zawsze, Powalenie i losowy debuff przy porazce celu
local function castPiercing(sym, spell, how)
    local root = rootOf(spell)
    local idx = {}
    for i = 1, math.min(NTG, 2) do if alive(i) then idx[#idx + 1] = i end end
    if #idx == 0 then return end
    local dc = (R.balance.PIERCING_SAVE_DC_BASE or 8) + P.prof + P.cha
    local failed = {}
    for k, i in ipairs(idx) do
        local g = G.ids[i]
        local bonus = P.save
        local e = W_CHAR(g)
        for _, name in ipairs(sortedKeys(e.statuses)) do
            local b = S.Stat(name, "Boosts")
            for dice in b:gmatch("RollBonus%(SavingThrow,%-(%dd%d)%)") do bonus = bonus - rollDice(dice) end
        end
        local r = d20()
        failed[k] = (r + bonus < dc)   -- nat 1/20 nie dotyczy rzutow obronnych celu w BG3 (liczy sie suma)
    end
    local o = useOpts(how, {hit = true, extra = {}})
    o.on_hit = function(tg, hit) if failed[1] then applySuccess(spell, tg) end end
    for k = 2, #idx do
        local fail = failed[k]
        o.extra[#o.extra + 1] = {g = G.ids[idx[k]], hit = true, crit = false, on_hit = function(tg) if fail then applySuccess(spell, tg) end end}
    end
    consume(how, root)
    S.use(spell, G.ids[idx[1]], o)
    afterUse({})
end

-- Seria: strzal startowy w cel 1, potem skoki (silnik wybiera kolejne cele; model: kolejni wrogowie po kolei), doplaty i obrazenia skokow liczy mod
local HOPS = {"AT_Split_Hop", "AT_Split_Hop3", "AT_Split_Hop4", "AT_Split_Hop5"}
local function castSplit(sym, spell, how)
    local g1 = alive(1)
    if g1 == nil then return end
    local root = rootOf(spell)
    local res = rollAttack(spell, g1)
    local evs = aceBefore(g1, res)
    local o = useOpts(how, {hit = res.hit, crit = res.crit, events = evs})
    local cum, run = {}, 0
    for i, c in ipairs(R.balance.SPLIT_HOP_COSTS) do run = run + c cum[i] = run end
    o.on_hit = function(tg, hit)
        local ev = res.crit and "AT_SPLIT_EV_CRIT" or (hit and "AT_SPLIT_EV_HIT" or "AT_SPLIT_EV_MISS")
        if hit then applySuccess(spell, tg) critLadder(res) end
        Osi.ApplyStatus(tg, ev, 0, 1, host)
        if not hit then return end
        for k = 2, math.min(#cum, NTG, #HOPS + 1) do
            local g = alive(k)
            if g == nil then break end
            if S.tricks() < cum[k] then break end                     -- w danych skok nie powstaje bez progu doplat
            local hs = HOPS[k - 1]
            local r = rollAttack(hs, g)
            local aev = aceBefore(g, r)
            for _, e in ipairs(aev or {}) do Osi.ApplyStatus(g, e, 0, 1, host) end
            Osi.ApplyStatus(g, r.crit and "AT_SPLIT_EV_CRIT" or (r.hit and "AT_SPLIT_EV_HIT" or "AT_SPLIT_EV_MISS"), 0, 1, host)
            if not r.hit then break end
        end
    end
    consume(how, root)
    S.use(spell, g1, o)
    afterUse(res)
end

PRESTIGE_USES = 0   -- licznik uzyc Prestizu (ocena koncowa)
local function castPrestige(spell)
    local tg
    for i = 1, NTG do
        local g = alive(i)
        if g and W_CHAR(g).statuses.AT_DETONABLE then tg = g break end
    end
    if tg == nil then return end
    local how = howTo(spell, rootOf(spell))
    if how == nil then return end
    consume(how, rootOf(spell))
    PRESTIGE_USES = PRESTIGE_USES + 1
    S.use(spell, tg, useOpts("none", {}))
    afterUse({})
end

local function castBonusSelf(spell)
    local root = rootOf(spell)
    local how = howTo(spell, root)
    if how ~= "bonus" then return end
    consume(how, root)
    local before = S.tricks()
    S.use(spell, nil, {})
    -- Pokaz sztuczek (Sleight): zwrot formula w danych (max(1,CharismaModifier)) - silnik scen.lua liczy tylko stale liczby
    local props = S.Stat(spell, "SpellProperties")
    local f = props:match("RestoreResource%(SELF,AT_Tricks,(.-),%d+%)")
    if f and not f:match("^%d+$") then
        local m = f:match("^max%((%d+),CharismaModifier%)$")
        if m then addPool(math.max(tonumber(m), P.cha)) end
    end
    afterUse({})
end

local function castBasic()
    if G.actions <= 0 then return end
    local g = alive(1)
    if g == nil then return end
    G.actions = G.actions - 1
    local bonus, adv, critMin = attackMods("")
    if markValid(g) and H.passives.AT_Ace then adv = true end
    local total = P.dex + P.prof + P.ench + bonus
    local r = d20()
    if adv then r = math.max(r, d20()) end
    local hit, crit
    if r == 1 then hit, crit = false, false
    elseif r >= critMin then hit, crit = true, true
    else hit, crit = (r + total >= W_CHAR(g).ac), false end
    G.mark[g] = nil   -- zwykly atak zdejmuje znacznik takze pudlem
    if hit then S.attack(g, nil, {crit = crit}) else S.attack(nil) end
    afterUse({})
end

-- ---------------------------------------------------------------- tura wg szablonu
local function enemyPhase()
    local dmg = 0
    for _, g in ipairs(G.ids) do
        local e = W_CHAR(g)
        for _, s in ipairs(sortedKeys(e.statuses)) do
            local st = e.statuses[s]
            if st then
                local turns = st.turns or 0
                if turns <= 0 then
                    e.statuses[s] = nil   -- znacznik chwilowy (czas 0): bez tiku
                else
                    local tick = S.Stat(s, "TickFunctors")
                    if tick ~= "" then dmg = dmg + S.DamageOf(tick) end
                    st.turns = turns - 1
                    if st.turns <= 0 then Osi.RemoveStatus(g, s) end
                end
            end
        end
    end
    S.clear_calls()
    return dmg
end

local function hostTick()
    for _, s in ipairs(sortedKeys(H.statuses)) do
        local st = H.statuses[s]
        if st and st.turns and st.turns > 0 then
            st.turns = st.turns - 1
            if st.turns <= 0 then H.statuses[s] = nil end
        end
    end
end

local function runTurn(tpl)
    G.round = G.round + 1
    S.turn_start()
    S.clear_calls()
    G.actions, G.bonus, G.once, G.ladder, G.turnDmg, G.spent = 1, 1, {}, {}, 0, 0
    H.statuses.AT_LADDER_ACTION, H.statuses.AT_LADDER_BONUS, H.statuses.AT_LADDER_TRICK, H.statuses.AT_OVATION_TRICK = nil, nil, nil, nil
    for _, sym in ipairs(tpl) do
        local spell = SPELL[sym]
        if sym ~= "W" and spell == nil then   -- symbol niedostepny na tym poziomie / bez wyboru: pomijany (jak w grze zdolnosc niedostepna)
        elseif sym == "W" then castBasic()
        elseif sym == "L" then
            local sp = pickLacerating(G.ids[1])
            local how = howTo(sp, "AT_Lacerating")
            if how then castSingle(sym, sp, how, 1) end
        elseif sym == "V" then
            local how = howTo("AT_Volley_BloodMist", "AT_Volley")
            if how then castVolley(sym, how) end
        elseif sym == "S" then
            local how = howTo(spell, rootOf(spell))
            if how then castSplit(sym, spell, how) end
        elseif sym == "A" then
            local how = howTo(spell, rootOf(spell))
            if how then castSingle(sym, spell, how, 1) end
        elseif sym == "P" then
            local how = howTo(spell, rootOf(spell))
            if how then castPiercing(sym, spell, how) end
        elseif sym == "D" then castPrestige(spell)
        elseif spell then castBonusSelf(spell)   -- Z, B, F
        end
    end
    S.turn_end()
    S.clear_calls()
    hostTick()
    local tick = enemyPhase()
    normalizeFamilies()
    local d = G.turnDmg + tick
    G.perRound[G.round] = d
    G.total = G.total + d
    return d
end

-- wartosc stanu po turze (do wiazki): obrazenia DoT do konca walki (z danych TickFunctors i pozostalych tur) i pula Trikow
local function dotFuture(rem)
    local v = 0
    if rem <= 0 then return 0 end
    for _, g in ipairs(G.ids) do
        local e = W_CHAR(g)
        for _, s in ipairs(sortedKeys(e.statuses)) do
            local st = e.statuses[s]
            local tick = S.Stat(s, "TickFunctors")
            if tick ~= "" and st.turns and st.turns > 0 then v = v + S.DamageOf(tick) * math.min(st.turns, rem) end
        end
    end
    return v
end

-- ---------------------------------------------------------------- szukanie planu: wiazka po rundach + wspinaczka po szablonach tury
local function key(t) return table.concat(t, ",") end

local function neighbors(t)
    local out, seen = {}, {}
    local function add(c)
        local k = key(c)
        if not seen[k] then seen[k] = true out[#out + 1] = c end
    end
    local function legal(c)
        if #c > 7 then return false end
        for i, s in ipairs(c) do if s == "W" and i ~= 1 then return false end end
        return true
    end
    local present = {}
    for _, s in ipairs(t) do present[s] = true end
    local function copy() local c = {} for i, s in ipairs(t) do c[i] = s end return c end
    for pos = 1, #t + 1 do
        for _, s in ipairs(SYMS) do
            if not present[s] then
                local c = copy()
                table.insert(c, pos, s)
                if legal(c) then add(c) end
            end
        end
    end
    for pos = 1, #t do
        local c = copy()
        table.remove(c, pos)
        add(c)
        for _, s in ipairs(SYMS) do
            if not present[s] then
                local c2 = copy()
                c2[pos] = s
                if legal(c2) then add(c2) end
            end
        end
    end
    for pos = 1, #t - 1 do
        local c = copy()
        c[pos], c[pos + 1] = c[pos + 1], c[pos]
        if legal(c) then add(c) end
    end
    return out
end

local nEval = 0
-- srednie po ziarnach: {cum = obrazenia rund 1..r, dot = DoT do konca, pool = Triki po turze, spent = wydane w turze r}
local function evaluate(prefix, cand, seeds)
    local r = #prefix + 1
    local acc = {cum = 0, dot = 0, pool = 0, spent = 0}
    for _, sd in ipairs(seeds) do
        begin(sd)
        for _, t in ipairs(prefix) do runTurn(t) end
        runTurn(cand)
        acc.cum = acc.cum + G.total
        acc.dot = acc.dot + dotFuture(ROUNDS - r)
        acc.pool = acc.pool + S.tricks()
        acc.spent = acc.spent + G.spent
        nEval = nEval + 1
    end
    local n = #seeds
    return {cum = acc.cum / n, dot = acc.dot / n, pool = acc.pool / n, spent = acc.spent / n}
end

local function objective(ev, r, lam)
    if r >= ROUNDS then return ev.cum end
    return ev.cum + ev.dot + lam * ev.pool
end

local searchSeed = cfg.seed or 1
local function seedsFor(round, k)
    local s = {}
    for j = 1, k do s[j] = searchSeed * 100003 + round * 1009 + j * 7 end
    return s
end

-- wspinaczka: od szablonow startowych, kroki = liczba ulepszen; zwraca najlepszy szablon i jego ocene
local function climb(prefix, starts, lam, seeds, steps)
    local r = #prefix + 1
    local cache = {}
    local function score(t)
        local k = key(t)
        if cache[k] == nil then cache[k] = evaluate(prefix, t, seeds) end
        return objective(cache[k], r, lam), cache[k]
    end
    local best, bj, bev
    for _, t in ipairs(starts) do
        local j, ev = score(t)
        if bj == nil or j > bj then best, bj, bev = t, j, ev end
    end
    for _ = 1, steps do
        local improved = false
        local cands = neighbors(best)
        for _, t in ipairs(cands) do
            local j, ev = score(t)
            if j > bj + 1e-9 then best, bj, bev, improved = t, j, ev, true end
        end
        if not improved then break end
    end
    return best, bj, bev
end

local function searchPlan()
    local k = cfg.k or 3
    -- runda 1: lam = 0; lam0 = obrazenia na wydany Trick najlepszego szablonu 1. rundy
    -- punkty startowe 1. rundy: pusty szablon i "wszystko po kolei" (bonusy, potem skille w kolejnosci poziomow)
    local full = {}
    for _, sym in ipairs({"F", "B", "Z", "L", "V", "S", "A", "P", "D"}) do
        if SPELL[sym] then full[#full + 1] = sym end
    end
    local best1, _, ev1 = climb({}, {{}, full}, 0, seedsFor(1, k), cfg.steps1 or 5)
    local lam0 = ev1.spent > 0 and (ev1.cum / ev1.spent) or 0
    local beam = {{plan = {best1}, lam = 0}}
    if lam0 > 0 then
        local best1b = climb({}, {best1}, lam0, seedsFor(1, k), 1)
        beam[2] = {plan = {best1b}, lam = lam0}
    end
    for r = 2, ROUNDS do
        local nextBeam = {}
        for _, b in ipairs(beam) do
            local prev = b.plan[#b.plan]
            local t, j = climb(b.plan, {prev, {}}, b.lam, seedsFor(r, k), cfg.steps2 or 2)
            local plan = {}
            for i, x in ipairs(b.plan) do plan[i] = x end
            plan[#plan + 1] = t
            nextBeam[#nextBeam + 1] = {plan = plan, lam = b.lam, j = j}
        end
        beam = nextBeam
    end
    table.sort(beam, function(a, b) if a.j ~= b.j then return a.j > b.j end return a.lam < b.lam end)
    return beam[1].plan
end

-- ---------------------------------------------------------------- ocena koncowa planu na nowych ziarnach
local function finalEval(plan, n, base)
    local sum, first = 0, 0
    local per = {0, 0, 0, 0}
    PRESTIGE_USES = 0
    for i = 1, n do
        begin((base or 900000) + i * 31)
        for r = 1, ROUNDS do runTurn(plan[r]) end
        sum = sum + G.total
        first = first + G.perRound[1]
        for r = 1, ROUNDS do per[r] = per[r] + G.perRound[r] end
    end
    return sum / n / ROUNDS, first / n, per, n
end

local function describe(plan)
    local out = {}
    for r = 1, ROUNDS do out[r] = table.concat(plan[r], "") end
    return table.concat(out, "/")
end

-- ---------------------------------------------------------------- start
S.quiet(not cfg.trace)
Ext.IO.SaveFile = function() return true end
Ext.Json.Stringify = function() return "{}" end

-- kilka niezaleznych przeszukan (inne ziarna), wybor planu po osobnej walidacji (inne ziarna niz ocena koncowa)
local function searchBest()
    local plan, bestV
    for i = 1, (cfg.restarts or 2) do
        searchSeed = (cfg.seed or 1) + (i - 1) * 1000
        local cand = searchPlan()
        local v = finalEval(cand, cfg.nval or 40, 700000)
        if bestV == nil or v > bestV then plan, bestV = cand, v end
    end
    return plan
end

local t0 = os.clock()
local plan = (cfg.fixed ~= nil) and cfg.fixed or searchBest()
local searchTime = os.clock() - t0
local mean, first, per, n = finalEval(plan, cfg.n or 40, 900000 + (cfg.seed or 1))
S.quiet(false)
realPrint(("V7RES|%d|%s|%s|%.3f|%.3f|%.3f|%.3f|%.3f|%.3f|%s|%d|%.1f|%.3f"):format(LEVEL, cfg.variant, cfg.combo.name, mean, first,
    per[1] / n, per[2] / n, per[3] / n, per[4] / n, describe(plan), nEval, searchTime, PRESTIGE_USES / n))
local unknown = {}
for k in pairs(OSI_UNKNOWN) do unknown[#unknown + 1] = tostring(k) end
if #unknown > 0 then table.sort(unknown) realPrint("V7WARN|atrapa nie zna Osi." .. table.concat(unknown, ",")) end
for _, l in ipairs(LOGS) do if tostring(l):sub(1, 2) == "E " then realPrint("V7WARN|" .. tostring(l):sub(1, 200)) break end end
