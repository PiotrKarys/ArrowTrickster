-- Silnik scenariuszy tur na atrapie BG3SE (decyzja autora 2026-12-10, usprawnienie 2). Uruchamia: tools/offline/run_scenarios.py.
-- Scenariusz (tools/offline/scenariusze/*.lua): local S = dofile("tools/offline/scen.lua"), potem kroki S.turn_start(), S.use(...),
-- S.kill(...), S.attack(...), S.turn_end(), S.expect(...). Kazdy krok wywoluje PRAWDZIWE zdarzenia moda (Osiris przez DISPATCH),
-- a silnik dopisuje to, co w grze robi silnik gry:
--   koszt   = Triki z rejestru (R.spells[root].koszt, AT_Tricks:N) + doplata Szybkich sztuczek (TC.QuickCost, jak prog w danych),
--   zwrot   = (kolumna: cala zmiana puli poza kosztem) statusy nalozone na postac z OnApplyFunctors RestoreResource(AT_Tricks,N) (Lua: As, drabinka, Prestiz, Oklaski)
--             i SpellProperties skilla z RestoreResource(SELF,AT_Tricks,N); Tempo i inne zmiany z Lua (U.SetResource) wprost w puli,
--   obr.    = srednia z kosci: TooltipDamageList skilla (MainRangedWeapon = S.WEAPON, LevelMapValue z balans.json) + statusy z
--             OnApplyFunctors DealDamage nalozone przez Lua na cel (Moc, cios Prestizu, tiki) + DamageBonus ze statusow postaci
--             (Wielki pokaz). Zawsze trafienie (chyba ze hit = false), bez krytykow, odpornosci i premii do trafienia.
-- Wynik: linie "ROW|..." (tabela) i "EXPECT PASS|FAIL ..." (asercje). Bez gry, bez rzutow k20 (debuffy podaje scenariusz).
local C = Ext.Require("Core/Constants.lua")
local R = Ext.Require("Core/Registry.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")

local S = {}
S.WEAPON = {dice = "1d6", mod = 3}   -- krotki luk + mod. Zr 16 (atrapa: Zr 16)
S.CHA = 3                             -- mod. Cha 16 (atrapa), CharismaModifier w premiach
S.LEVEL_MAP = {AT_SkillBonus = "SKILL_BONUS_BY_LEVEL", AT_Moc = "MOC_BY_LEVEL", AT_MocHalf = "MOC_HALF_BY_LEVEL"}
-- Opcje modelu balansu v7 (tools/offline/balans_v7.lua); domyslnie wylaczone = zachowanie scenariuszy bez zmian.
S.EXTRA = {level_token = false, melee_token = false}   -- level_token: "Level" w formule = poziom postaci; melee_token: MainMeleeWeapon = S.MELEE
S.MELEE = {dice = "1d4", mod = 3}                       -- sztylet + mod. Zr (tylko przy EXTRA.melee_token)

local host = WORLD.host
local hg = host:sub(-36)
local H = W_CHAR(hg)
WORLD.dispatchStatus = true
S.host, S.H = host, H

local combat = "c0000000-0000-0000-0000-00000000c0de"
local round, nEnemy, step = 0, 0, 0
local fails = 0
local seen = #OSI_CALLS

-- ---------------------------------------------------------------- model akcji (opt-in: S.action)
-- Domyslnie wylaczony: scenariusze bez S.action zachowuja sie jak dotad (doplata Szybkich sztuczek wg tabeli, akcja nie istnieje).
-- S.action(1|0) wlacza model: 1 = akcja wolna, 0 = zuzyta (zasob ActionPoint w atrapie; S.action(nil) wylacza). Tura (S.turn_start) przywraca
-- akcje. Skill z listy QUICK (o.quick): gdy wariant z doplata jest wylaczony (QuickTricks.Armed == false: prog nalozony przy wolnej
-- akcji), skill kosztuje zwykla akcje (doplata 0, akcja zuzyta); gdy wlaczony - doplata z TC.QuickCost, akcji nie zuzywa
-- (zuzyta albo Wielki final, wariant B: prog 0 bez warunku akcji).
local AP_UUID = C.VANILLA_RESOURCES.ActionPoint
function S.action(n)
    if n == nil then H.res[AP_UUID] = nil else H.res[AP_UUID] = {{Amount = n, MaxAmount = 1}} end
    if n ~= nil and QT.Refresh then QT.Refresh(host, "scenariusz: akcja") end
end
function S.ap() local r = H.res[AP_UUID] return r and r[1].Amount or nil end
-- doplata Szybkich sztuczek za to uzycie; variant = czy wariant z doplata jest wlaczony (bez modelu akcji: zawsze)
local function quickSur(o, st)
    if not o.quick then return 0, false end
    if H.res[AP_UUID] ~= nil and QT.Armed(host) == false then return 0, false end
    return TC.QuickCost(st.quick, TC.WithFinale(st, {})), true
end

-- ---------------------------------------------------------------- pula Trikow
local function res() return H.res[C.RESOURCE_UUID][1] end
function S.tricks() return res().Amount end
function S.max() return res().MaxAmount end
local function add(n)
    local r = res()
    local v = math.max(0, math.min(r.MaxAmount, r.Amount + n))
    if v ~= r.Amount then
        r.Amount = v
        FIRE_SUB("ActionResources", hg)   -- jak w grze: zmiana puli -> subskrypcje komponentu (Tarcza, podsumowanie tury)
    end
end

-- Wrog ginie od statusu obrazen z Lua o nazwie z prefiksem (opts.dies, np. "AT_DETO_D10"): KilledBy chwile pozniej (jak w grze,
-- po rozliczeniu obrazen), w oknie zwrotu za zabojstwo.
local dying = {}
Ext.Osiris.RegisterListener("StatusApplied", 4, "after", function(obj, s)
    local g = tostring(obj):sub(-36)
    local pre = dying[g]
    if pre == nil or tostring(s):sub(1, #pre) ~= pre then return end
    dying[g] = nil
    Ext.Timer.WaitFor(10, function()
        local e = W_CHAR(g)
        if e and not e.dead then
            e.dead = true
            DISPATCH("KilledBy", g, host, host, 1)
        end
    end)
end)

function S.setup(o)
    o = o or {}
    if o.max then res().MaxAmount = o.max end
    if o.tricks then res().Amount = math.min(o.tricks, res().MaxAmount) end
    if o.weapon then S.WEAPON = o.weapon end
    for _, p in ipairs(o.passives_off or {}) do H.passives[p] = nil end
    for _, p in ipairs(o.passives_on or {}) do H.passives[p] = true end   -- wybory (np. AT_Tempo, AT_Showman z poz. 3)
    if o.combat ~= false then
        H.combat = combat
        DISPATCH("EnteredCombat", host, combat)
        PUMP()
    end
    seen = #OSI_CALLS
end

-- enemy(nazwa, {STATUS = tury} (moje efekty), {pos = {x,y,z}, dies = "AT_DETO_D10"})
function S.enemy(name, statuses, opts)
    nEnemy = nEnemy + 1
    local g = ("e%07d-0000-0000-0000-%012d"):format(nEnemy, nEnemy)
    local e = W_ADD(g, {enemy = true, combat = combat, pos = (opts and opts.pos) or {3 * nEnemy, 0, 0}})
    e.name = name
    for s, turns in pairs(statuses or {}) do e.statuses[s] = {turns = turns, src = hg} end
    if opts and opts.dies then dying[g] = opts.dies end
    return g
end

-- ---------------------------------------------------------------- liczenie z danych
local function stat(name, key)
    local st = Ext.Stats.Get(name)
    if st == nil then return "" end
    return tostring(st[key] or "")
end

local function avgDice(expr)
    local total = 0
    for n, d in expr:gmatch("(%d+)d(%d+)") do total = total + tonumber(n) * (tonumber(d) + 1) / 2 end
    return total
end

-- Srednia jednej formuly DealDamage(<formula>,...): kosci, liczby, MainRangedWeapon, LevelMapValue, DexterityModifier.
function S.AvgFormula(f, crit)
    local lvl = H.level > 0 and H.level or 20
    f = f:gsub("MainRangedWeapon", S.WEAPON.dice .. "+" .. S.WEAPON.mod)
    if S.EXTRA.melee_token then f = f:gsub("MainMeleeWeapon", S.MELEE.dice .. "+" .. S.MELEE.mod) end
    f = f:gsub("DexterityModifier", tostring(S.WEAPON.mod))
    f = f:gsub("CharismaModifier", tostring(S.CHA))
    f = f:gsub("LevelMapValue%(([%w_]+)%)", function(m)
        local key = S.LEVEL_MAP[m]
        local v = key and R.balance[key] and R.balance[key][lvl]
        return v and tostring(v) or "0"
    end)
    if S.EXTRA.level_token then f = f:gsub("%f[%w_]Level%f[^%w_]", tostring(lvl)) end   -- "Level" (Gwozdz programu): poziom postaci
    local v = avgDice(f) * (crit and 2 or 1)   -- krytyk (o.crit): podwojone kosci
    local rest = f:gsub("%d+d%d+", "")
    for sign, n in rest:gmatch("([%+%-])(%d+)") do v = v + (sign == "-" and -1 or 1) * tonumber(n) end
    return v
end

-- 1. argument kazdego DealDamage( do przecinka na poziomie 0 nawiasow (formula moze miec LevelMapValue(...), max(...)).
local function damageOf(text, crit)
    local v = 0
    text = tostring(text)
    local i = 1
    while true do
        local a, b = text:find("DealDamage(", i, true)
        if a == nil then break end
        local depth, j = 0, b + 1
        while j <= #text do
            local ch = text:sub(j, j)
            if ch == "(" then depth = depth + 1
            elseif ch == ")" then if depth == 0 then break end depth = depth - 1
            elseif ch == "," and depth == 0 then break end
            j = j + 1
        end
        v = v + S.AvgFormula(text:sub(b + 1, j - 1), crit)
        i = j
    end
    return v
end

local function trickRestore(text)
    local n = 0
    for v in tostring(text):gmatch("RestoreResource%([%w_]*,?%s*AT_Tricks,%s*(%d+)") do n = n + tonumber(v) end
    return n
end

-- Nowe wywolania Osi od ostatniego kroku: zwroty na postaci, obrazenia Lua na wrogach, nazwy statusow.
local function scan()
    local refund, dmg, names = 0, 0, {}
    for i = seen + 1, #OSI_CALLS do
        local c = OSI_CALLS[i]
        if c.name == "ApplyStatus" then
            local target, s = tostring(c.args[1]), tostring(c.args[2])
            local on = target:sub(-36)
            if on == hg then
                local n = trickRestore(stat(s, "OnApplyFunctors"))
                if n > 0 then refund = refund + n names[#names + 1] = s .. "(+" .. n .. ")" end
            else
                local d = damageOf(stat(s, "OnApplyFunctors"))
                if d > 0 then dmg = dmg + d names[#names + 1] = s end
            end
        end
    end
    seen = #OSI_CALLS
    return refund, dmg, names
end

-- ---------------------------------------------------------------- wiersz tabeli
local function state() return TC.Get(host) or {} end

-- zwrot = cala zmiana puli w kroku poza kosztem (statusy RestoreResource i zmiany wprost z Lua: Tempo, zwykly atak)
local function row(label, before, cost, refund, dmg, names)
    step = step + 1
    refund = S.tricks() - before + (cost or 0)
    S.last = {label = label, cost = cost or 0, refund = refund, dmg = dmg or 0, names = names or {}}   -- wynik ostatniego kroku (model v7)
    local st = state()
    local nextQuick = TC.QuickCost(st.quick, TC.WithFinale(st, {}))
    print(("ROW|%d|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s"):format(step, label, tostring(before), cost and tostring(cost) or "",
        (refund and refund > 0) and ("+" .. refund) or "", tostring(S.tricks()), tostring(st.show or 0),
        tostring(st.quick or 0) .. "/" .. tostring(nextQuick), tostring(st.ladderStep or 0),
        (dmg and dmg > 0) and ("%.1f"):format(dmg) or "", table.concat(names or {}, ",")))
end

local function settle(label, before, cost, extraRefund, dmg0)
    PUMP()
    local refund, dmg, names = scan()
    refund = refund + (extraRefund or 0)
    add(refund)
    row(label, before, cost, refund, (dmg0 or 0) + dmg, names)
end

-- ---------------------------------------------------------------- kroki
function S.round()
    round = round + 1
    CLOCK = CLOCK + 1000
    DISPATCH("CombatRoundStarted", combat, round)
    PUMP()
end

function S.turn_start(label)
    S.round()
    local before = S.tricks()
    CLOCK = CLOCK + 100
    if H.res[AP_UUID] ~= nil then H.res[AP_UUID][1].Amount = 1 end   -- model akcji: nowa tura = wolna akcja
    DISPATCH("TurnStarted", host)
    settle(label or ("start tury (runda " .. round .. ")"), before)
end

local function rootOf(spell)
    if R.spells[spell] then return spell, R.spells[spell] end
    for name, s in pairs(R.spells) do
        for _, v in ipairs(s.warianty or {}) do if v == spell then return name, s end end
    end
    return spell, nil
end

-- use(spell, cel, {quick = true, debuffs = {STATUS = tury}, events = {"AT_ACE_EV"}, hit = false, label = "..."}).
-- debuffs = udany rzut (nalozone przed koncem rzutu); hit = false: pudlo (bez zdarzen z trafienia i bez obrazen).
function S.use(spell, target, o)
    o = o or {}
    local root, reg = rootOf(spell)
    -- pakiet 2: wariant z wlasnym kosztem (rejestr koszt_wariantow) liczy sie wg niego, nie wg kontenera
    local base = reg and tonumber(tostring((reg.koszt_wariantow or {})[spell] or reg.koszt or ""):match("AT_Tricks:(%d+)")) or 0
    local st = state()
    local sur, variant = quickSur(o, st)
    local cost = base + sur
    if o.free then cost = 0 end   -- v7: skill za darmo (Uklon: koszt zerowy w danych AT_BOW_FREE)
    local before = S.tricks()
    if cost > before then
        print(("EXPECT FAIL %s: za malo Trikow (%d < %d)"):format(spell, before, cost))
        fails = fails + 1
    end
    add(-cost)
    CLOCK = CLOCK + 100
    if o.quick and not variant and H.res[AP_UUID] ~= nil then H.res[AP_UUID][1].Amount = 0 end   -- zwykle uzycie: koszt akcji pobrany przed OnCast (T1.3)
    if o.quick then Osi.ApplyStatus(host, "AT_QUICK_EV", 0, 1, host) end
    DISPATCH("UsingSpell", host, spell, "Projectile", "None", 1)
    if target then DISPATCH("UsingSpellOnTarget", host, target, spell, "Projectile", "None", 1) end
    CLOCK = CLOCK + 1200
    if target then
        -- zdarzenia z trafienia (SpellSuccess skilla: statusy *_EV na celu, np. AT_MOC_EV = Atut) i o.events (np. AT_ACE_EV z pasywki),
        -- przed debuffami z tego strzalu (Atut sprawdza "moj debuff" sprzed strzalu)
        local evs = {}
        for ev in stat(spell, "SpellSuccess"):gmatch("ApplyStatus%((AT_[%w_]-_EV)[,%)]") do evs[#evs + 1] = ev end
        local nData = #evs
        for _, ev in ipairs(o.events or {}) do evs[#evs + 1] = ev end
        if o.hit ~= false then
            for _, ev in ipairs(evs) do Osi.ApplyStatus(target, ev, 0, 1, host) end
        end
        for s, turns in pairs(o.debuffs or {}) do
            local e = W_CHAR(target)
            e.statuses[s] = {turns = turns, src = hg}
            DISPATCH("StatusApplied", target, s, host, 1)
        end
        -- v7 (domyslnie brak): o.on_hit(cel, trafiony) = zadania debuffow i zdarzenia Serii z modelu; o.extra = dodatkowe cele
        -- {g, hit, crit, on_hit} (Deszcz, Przebicie): zdarzenia z danych skilla przy trafieniu, obrazenia liczone nizej
        if o.on_hit then o.on_hit(target, o.hit ~= false) end
        for _, x in ipairs(o.extra or {}) do
            if x.hit ~= false then
                for i = 1, nData do Osi.ApplyStatus(x.g, evs[i], 0, 1, host) end
            end
            if x.on_hit then x.on_hit(x.g, x.hit ~= false) end
        end
    end
    -- statusy na siebie z danych skilla (SpellProperties/SpellSuccess: ApplyStatus(SELF,X,...), np. AT_GRAND_FINALE, AT_BOW_FREE)
    for _, key in ipairs({"SpellProperties", "SpellSuccess"}) do
        for sx in stat(spell, key):gmatch("ApplyStatus%(SELF,(AT_[%w_]+)") do
            if sx ~= "AT_QUICK_EV" and sx ~= "AT_QUICK_ON" then Osi.ApplyStatus(host, sx, 6, 1, host) end
        end
    end
    DISPATCH("CastedSpell", host, spell, "Projectile", "None", 1)
    local selfRefund = trickRestore(stat(spell, "SpellProperties"))
    local dmg = (target and o.hit ~= false) and damageOf(stat(spell, "TooltipDamageList"), o.crit) or 0
    -- premie z statusow postaci: IF(SpellId('<skill>')...):DamageBonus(X,...) (Wielki pokaz) dla tego skilla albo kontenera
    local function premium()
        local v = 0
        for sname in pairs(H.statuses) do
            local boosts = stat(sname, "Boosts")
            for cond, x in boosts:gmatch("IF%(([^:]-)%):DamageBonus%(([^,%)]+)") do
                if cond:find("'" .. spell .. "'", 1, true) or cond:find("'" .. root .. "'", 1, true) then v = v + S.AvgFormula(x) end
            end
        end
        return v
    end
    if dmg > 0 then dmg = dmg + premium() end
    for _, x in ipairs(o.extra or {}) do   -- v7: dodatkowe cele z trafieniem (o.extra = {{g, hit, crit}})
        if x.hit ~= false then
            local d = damageOf(stat(spell, "TooltipDamageList"), x.crit)
            if d > 0 then d = d + premium() end
            dmg = dmg + d
        end
    end
    settle(o.label or (spell .. (o.quick and " (Szybkie)" or "")), before, cost, selfRefund, dmg)
end

function S.kill(target, label)
    local before = S.tricks()
    local e = W_CHAR(target)
    e.dead = true
    CLOCK = CLOCK + 50
    DISPATCH("KilledBy", target, host, host, 1)
    settle(label or ("zabojstwo " .. tostring(e.name or target)), before)
end

-- Zwykly atak bronia (hak AT_WeaponTrick, Passive.txt: ApplyStatus(SELF,AT_TEMPO_ATTACKED) i przy trafieniu ApplyStatus(SELF,AT_BASIC_HIT)).
function S.attack(target, label, o)
    local before = S.tricks()
    CLOCK = CLOCK + 100
    Osi.ApplyStatus(host, "AT_TEMPO_ATTACKED", -1, 1, host)
    if target then Osi.ApplyStatus(host, "AT_BASIC_HIT", 0, 1, host) end
    settle(label or "zwykly atak", before, 0, 0, target and S.AvgFormula("MainRangedWeapon", o and o.crit) or 0)
end

function S.status(target, s, label)
    local before = S.tricks()
    Osi.ApplyStatus(target, s, 6, 1, host)
    settle(label or ("status " .. s), before)
end

function S.turn_end(label)
    local before = S.tricks()
    CLOCK = CLOCK + 100
    DISPATCH("TurnEnded", host)
    settle(label or "koniec tury", before)
end

function S.expect(label, cond, got)
    if not cond then fails = fails + 1 end
    print(("EXPECT %s %s%s"):format(cond and "PASS" or "FAIL", label, got ~= nil and (" [" .. tostring(got) .. "]") or ""))
end

function S.state() return state() end
S.DamageOf = damageOf   -- v7: srednie obrazenia z tekstu funktorow (TickFunctors, OnApplyFunctors); crit = podwojone kosci
S.Stat = stat           -- v7: odczyt pola statu ("" gdy brak)
function S.fails() return fails end
function S.journal(kind)
    local n = 0
    for _, l in ipairs(LOGS) do if tostring(l):find(kind, 1, true) then n = n + 1 end end
    return n
end

-- ---------------------------------------------------------------- dodatki dla fuzzera (U2, tools/offline/fuzz.lua); nie zmieniaja zachowania krokow wyzej
_G.SCEN_S = S   -- fuzz.lua (i scenariusze regresji) uzywaja tego samego silnika, bez drugiego wczytania scen.lua

-- Koszt uzycia bez wykonania (ta sama logika co w S.use): baza z rejestru + doplata Szybkich sztuczek.
function S.cost(spell, o)
    o = o or {}
    local _, reg = rootOf(spell)
    local base = reg and tonumber(tostring((reg.koszt_wariantow or {})[spell] or reg.koszt or ""):match("AT_Tricks:(%d+)")) or 0
    return base + (quickSur(o, state()))
end

-- Jak w grze: koszt wiekszy niz pula = zdolnosc niedostepna (nic sie nie dzieje, false); inaczej S.use i true.
function S.try_use(spell, target, o)
    if S.cost(spell, o) > S.tricks() then return false end
    S.use(spell, target, o)
    return true
end

-- Wyciszenie drukowania tabeli (ROW) i EXPECT (fuzzer nie potrzebuje tabel, tylko przy odtwarzaniu).
local realPrint = print
function S.quiet(on)
    if on then print = function() end else print = realPrint end
end

-- Czyszczenie dziennikow atrapy miedzy krokami (pamiec i czas przy tysiacach krokow); wolac po odczycie nowych wpisow.
function S.clear_calls()
    for i = #OSI_CALLS, 1, -1 do OSI_CALLS[i] = nil end
    for i = #LOGS, 1, -1 do LOGS[i] = nil end
    seen = 0
end

-- Koniec walki i czysty start nastepnej: LeftCombat/CombatEnded, usuniecie wrogow i statusow postaci (potem S.setup).
function S.end_combat()
    DISPATCH("LeftCombat", host, combat)
    DISPATCH("CombatEnded", combat)
    PUMP()
    for g, c in pairs(WORLD.chars) do
        if c.enemy then WORLD.chars[g] = nil end
    end
    dying = {}
    H.statuses = {}
    H.combat = nil
    seen = #OSI_CALLS
end

return S
