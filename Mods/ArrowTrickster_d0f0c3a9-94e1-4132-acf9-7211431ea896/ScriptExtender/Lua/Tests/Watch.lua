-- !at_watch on|off|clear|status: dziennik prawdziwych rzutow spelli AT_ w normalnej grze (sciezka gracza, ktorej Osi.UseSpell
-- nie pokrywa: koszt, akcja, cooldown). Tylko obserwacja: nic nie zmienia w grze. Przeniesione ze starej klasy (Tests/Watch.lua),
-- dopasowane do v1.0: oczekiwany koszt liczy warstwy kosztu z danych (tools/stats_src/Status_BOOST.txt; wykluczajace sie warunki):
--   Uklon (AT_BOW_FREE; z Szybkimi sztuczkami AT_QUICK_BOW_N: tez 0, Z1 2026-12-05) > Szybkie sztuczki (akcja zuzyta, prog 0/1/2/4/8) > cien (AT_IN_SHADOW),
--   Migniecie (AT_STEP_USED_1: 2. i kolejne uzycia), Straznik mroku (2, potem 4: nadwyzka z Lua), Rozszczepiony (doplaty skokow z Lua).
--   Listy spelli z rejestru (QUICK, QUICK_T1, QUICK_T2, TRICKS), bez recznie przepisanych nazw.
-- Na rzut: Tricki i akcje przed / minimum / po (probkowanie co SAMPLE_MS), koszt oczekiwany, zgodnosc (OK / ZLY KOSZT), zwroty,
-- nalozone statusy AT_, skoki Rozszczepionego (po statusach na innych celach), blokada cooldownu (raz na ture / walke).
-- Zapis: Ext.IO.SaveFile(AT_WatchLog.json) obok AT_TestReport.json (%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\).
-- Zdarzenia (Core/Events.lua): UsingSpell, CastedSpell, UsingSpellOnTarget, StatusApplied, TurnStarted, CombatStarted.
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local B = Ext.Require("Core/BuildInfo.lua")
local R = Ext.Require("Core/Registry.lua")
local SPLIT = Ext.Require("Mechanics/Splitting.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local AR = Ext.Require("Mechanics/AimedReset.lua")
local SEN = Ext.Require("Mechanics/Sentinel.lua")
local STEP = Ext.Require("Mechanics/UmbralStep.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local T = Ext.Require("Tests/TestRunner.lua")

local FILE = "AT_WatchLog.json"
local SAMPLE_MS = 100
local SETTLE_MS = 2500        -- po CastedSpell: zwroty i statusy z SpellSuccess / OnAttack / Lua
local ABORT_MS = 10000        -- brak CastedSpell (rzut przerwany): zamkniecie wpisu
local MAX_ENTRIES = 300
local PARTY_REFRESH_MS = 2000

local W = {
    on = false, loop = 0, entries = {}, active = {}, sample = {}, party = {}, partyAt = -1e9, seq = 0,
    turnN = {}, combatN = 0, perTurn = {}, perCombat = {},
    aimedCredit = {},   -- g#tura -> zdjete cooldowny Gwozdzia (AT_AIMED_RESET; zabojstwo pozwala na kolejny rzut w turze)
}

-- Statusy warstw kosztu (nazwy jak w danych; check_mod pilnuje, ze istnieja).
W.SHADOW = "AT_IN_SHADOW"
W.BOW = "AT_BOW_FREE"
W.SENTINEL = "AT_Interrupt_Sentinel"
W.STEP = {AT_UmbralStep = true}     -- jeden spell bez rang od 2026-12-04; kolejne uzycia w turze: AT_STEP_USED_1

local SET = {}
for _, k in ipairs({"QUICK", "QUICK_BOW", "QUICK_T1", "QUICK_T2", "TRICKS"}) do SET[k] = U.SetOf((R.lists or {})[k]) end

local function now() return Ext.Utils.MonotonicTime() end

-- ---------------------------------------------------------------- funkcje czyste (testy state: Tests/Cases/Live.lua)
-- Koszt z napisu rejestru ("ActionPoint:1;AT_Tricks:2" -> {tricks = 2, ap = 1, bap = 0}).
-- %f[%w]: "ActionPoint" nie moze trafic w srodek "BonusActionPoint" (blad starej klasy z 23:01).
function W.ParseCost(koszt)
    local function n(res) return tonumber(tostring(koszt or ""):match("%f[%w]" .. res .. ":(%d+)")) or 0 end
    return {tricks = n(C.RESOURCE_NAME), ap = n("ActionPoint"), bap = n("BonusActionPoint")}
end

-- Wpis rejestru spella (kontener dla wariantu) albo przerwania.
function W.CostOf(spell)
    local s = T.Spell(spell)
    local it = (R.interrupts or {})[spell]
    -- koszt per wariant (pakiet 2, rejestr koszt_wariantow: Rozdanie/Deszcz z Porazeniem) przed kosztem kontenera
    local koszt = (s and (s.koszt_wariantow or {})[spell]) or (s and s.koszt) or (it and it.koszt) or ""
    local c = W.ParseCost(koszt)
    c.raw, c.known, c.internal = koszt, s ~= nil or it ~= nil, (s and s.wewnetrzny) == true
    return c
end

-- Blokada z rejestru: raz_na_ture / raz_na_walke (spelle), cooldown (przerwania).
function W.CooldownOf(spell)
    local s = T.Spell(spell)
    if s then
        if s.raz_na_ture then return "OncePerTurn" end
        if s.raz_na_walke then return "OncePerCombat" end
        return s.cooldown
    end
    local it = (R.interrupts or {})[spell]
    return it and it.cooldown or nil
end

-- Oczekiwany koszt rzutu. base = W.CostOf(spell), f = flagi z chwili UsingSpell:
-- {quick = Szybkie sztuczki aktywne (prog nalozony przy akcji 0: QuickTricks.Armed), quickCost = prog 0/1/2/4/8, shadow = AT_IN_SHADOW, bow = AT_BOW_FREE,
--  steps = prog Migniecia w tej turze (AT_STEP_USED_1: 0 albo 1), sentinelUses = przechwycenia w tej walce}.
-- Wynik: {tricks, ap, bap, layer}. Warstwy jak w danych (Status_BOOST.txt), od najwyzszej.
function W.Expected(spell, base, f)
    f = f or {}
    local e = {tricks = base.tricks, ap = base.ap, bap = base.bap, layer = "baza"}
    if W.STEP[spell] then
        -- AT_STEP_USED_1 (2. i kazde nastepne uzycie w turze): akcja dodatkowa 0, +2 Tricki (cien: AT_STEP_SHADOW_1, +1); bez limitu
        local n = tonumber(f.steps) or 0
        if n >= 1 then
            local c = K.StepNextCost(n, f.shadow)
            e.bap, e.tricks, e.layer = c.bap, base.tricks + c.tricks, "krok 2+" .. (f.shadow and "+cien" or "")
        end
        return e
    end
    if spell == W.SENTINEL then
        -- koszt w danych 2, drugie przechwycenie 4 (nadwyzka pobierana w Mechanics/Sentinel.lua)
        local p = SEN.Plan(tonumber(f.sentinelUses) or 0)
        e.tricks, e.layer = p.cost, "straznik " .. p.uses
        return e
    end
    if f.quick then
        -- Uklon + Szybkie sztuczki: skill spoza QUICK_BOW (Gwozdz programu, bez_uklonu) nie ma warstwy (QUICK_COST_N wylaczone przy Uklonie)
        if SET.QUICK[spell] and not (f.bow and not SET.QUICK_BOW[spell]) then
            e.ap = 0
            local n = tonumber(f.quickCost) or 1
            if f.bow then e.tricks, e.layer = 0, "uklon+szybkie (Uklon wygrywa)"                   -- AT_QUICK_BOW_N: 0 (autor 2026-12-05)
            elseif f.shadow and n >= 1 then e.tricks, e.layer = base.tricks + n - 1, "szybkie+cien"  -- AT_QUICK_SHADOW_N: doplata N-1
            elseif f.shadow then                                                                  -- AT_QUICK_SHADOW_0 (Wielki final)
                e.tricks, e.layer = SET.QUICK_T2[spell] and 1 or base.tricks, "szybkie(0)+cien"
            else e.tricks, e.layer = base.tricks + n, "szybkie" end                                -- AT_QUICK_COST_N
        end                                     -- Detonator: poza Uklonem (A4) i poza Szybkimi sztuczkami (bez akcji)
        return e
    end
    if f.bow and SET.TRICKS[spell] then e.tricks, e.ap, e.layer = 0, 0, "uklon"                    -- AT_BOW_FREE: 0 Trickow, 0 akcji
    elseif f.shadow and SET.QUICK_T2[spell] then e.tricks, e.layer = 1, "cien" end                 -- AT_IN_SHADOW: 2 -> 1
    return e
end

-- ---------------------------------------------------------------- probki zasobow
local function sampleNow(g)
    return {
        t = now(), tricks = U.GetResource(g),
        ap = U.GetResource(g, C.VANILLA_RESOURCES.ActionPoint),
        bap = U.GetResource(g, C.VANILLA_RESOURCES.BonusActionPoint),
    }
end

local function refreshParty()
    if now() - W.partyAt < PARTY_REFRESH_MS then return end
    W.partyAt = now()
    W.party = {}
    for _, p in ipairs(U.PartyMembers()) do
        if U.IsArrowTrickster(p) then W.party[#W.party + 1] = p end
    end
end

local function tick(loopId)
    if not W.on or loopId ~= W.loop then return end
    local ok, err = pcall(function()
        refreshParty()
        for _, p in ipairs(W.party) do
            local g = T.Guid(p)
            local smp = sampleNow(p)
            W.sample[g] = smp
            local rec = W.active[g]
            if rec then table.insert(rec.series, smp) end
        end
    end)
    if not ok then Log.Warn("watch: probka blad:", err) end
    Ext.Timer.WaitFor(SAMPLE_MS, function() tick(loopId) end)
end

-- ---------------------------------------------------------------- zapis
local function save()
    local data = {build = B.build, file = FILE, count = #W.entries, entries = W.entries}
    local ok, err = pcall(Ext.IO.SaveFile, FILE, Ext.Json.Stringify(data))
    if not ok then Log.Warn("watch: zapis nieudany:", err) end
end

local function minOf(series, key, start)
    local m = start
    for _, s in ipairs(series) do
        if type(s[key]) == "number" and (m == nil or s[key] < m) then m = s[key] end
    end
    return m
end

local function fmt(v) return v == nil and "?" or tostring(v) end

-- Flagi warstw kosztu z chwili UsingSpell (statusy na postaci, liczniki mechanik).
local function flagsOf(caster, g)
    local f = {
        quick = U.HasPassive(caster, QT.PASSIVE) and QT.Armed(caster) == true, quickCost = QT.CurrentCost(caster),
        shadow = U.HasStatus(caster, W.SHADOW), bow = U.HasStatus(caster, W.BOW),
    }
    local have = {}
    for _, s in ipairs(STEP.USED) do if U.HasStatus(caster, s) then have[s] = true end end
    f.steps = STEP.Count(have)
    local okc, st = pcall(function() return TC.Get(caster) end)
    local combat = okc and st and st.combat or nil
    local oks, sen = pcall(function() return SEN.Fresh(SEN.Load(g), combat) end)
    f.sentinelUses = oks and sen and sen.uses or 0
    return f
end

-- Zwroty z tego samego rzutu (W6, test 2026-12-04): status -> ile Trikow przywraca (RestoreResource w Status_BOOST.txt).
-- Zwrot wpadajacy przed pobraniem doplaty podnosi minimum, wiec koszt "przed - minimum" wychodzi za niski.
W.REFUNDS = {AT_ACE_REFUND = 1, AT_AUDIENCE_REFUND = 1, AT_DETO_REFUND = 3}

function W.SameCastRefund(statuses, caster)
    local n = 0
    for _, s in ipairs(statuses or {}) do
        local v = W.REFUNDS[tostring(s.status)]
        if v and s.target == caster then n = n + v end
    end
    return n
end

W.FlagsOf = flagsOf   -- Tests/Cases/SweepCases.lua: warstwy kosztu przed rzutem

-- ---------------------------------------------------------------- domkniecie wpisu
local function finalize(rec, why)
    if rec.closed then return end
    rec.closed = true
    if W.active[rec.caster] == rec then W.active[rec.caster] = nil end
    local after = sampleNow(rec.casterRaw)
    table.insert(rec.series, after)
    local before = rec.before
    local cost = W.CostOf(rec.spell)
    -- Szybkie sztuczki (bez przelacznika, 2026-12-10): flaga z chwili UsingSpell (prog nalozony przy akcji 0). Znacznik AT_QUICK_EV
    -- przychodzi przy kazdym rzucie skilla z listy QUICK (takze za akcje), wiec nie rozstrzyga - tylko do dziennika.
    local quickEv = false
    for _, s in ipairs(rec.statuses) do if s.status == QT.EV and s.target == rec.caster then quickEv = true end end
    local f = rec.flags
    f.quickEv = quickEv
    local exp = W.Expected(rec.spell, cost, f)
    local e = {
        id = rec.id, spell = rec.spell, caster = rec.caster, combat = rec.combat, turn = rec.turn, note = why,
        costRaw = cost.raw, layer = exp.layer, flags = f, targets = rec.targets, statuses = rec.statuses, internal = rec.internal,
    }
    -- Tricki: koszt = przed - minimum, zwrot = po - minimum
    local tMin = minOf(rec.series, "tricks", before.tricks)
    local tExp = exp.tricks
    -- Rozszczepiony: doplaty za skoki pobiera Lua po lancuchu -> oczekiwany koszt = warstwy + pobrane doplaty
    if rec.spell == "AT_Split" then
        local l = SPLIT.Last and SPLIT.Last(rec.casterRaw) or nil
        if l and l.t and rec.t0 and l.t >= rec.t0 then tExp = tExp + (l.charged or 0) e.splitCharged = l.charged end
    end
    e.tricks = {before = before.tricks, min = tMin, after = after.tricks, expected = tExp}
    if before.tricks and tMin and after.tricks then
        e.tricks.cost = before.tricks - tMin
        e.tricks.refund = after.tricks - tMin
        local rf = W.SameCastRefund(rec.statuses, rec.caster)
        e.tricks.sameCastRefund = rf
        if not cost.known then e.tricks.verdict = "n/d (spoza rejestru)"
        elseif e.tricks.cost == tExp then e.tricks.verdict = "OK"
        elseif rf > 0 and e.tricks.cost + rf >= tExp and e.tricks.cost <= tExp then
            e.tricks.verdict = ("OK (zwrot +%d w tym rzucie)"):format(rf)
        else e.tricks.verdict = "ZLY KOSZT" end
    else
        e.tricks.verdict = "n/d (brak zasobu AT_Tricks)"
    end
    -- Akcja i bonusowa: tylko w walce (poza walka gra ich nie zuzywa)
    local function action(key, want)
        local mn = minOf(rec.series, key, before[key])
        local r = {before = before[key], min = mn, after = after[key], expected = want}
        if not rec.combat then r.verdict = "n/d (poza walka)"
        elseif before[key] and mn then
            r.cost = before[key] - mn
            r.verdict = (not cost.known) and "n/d (spoza rejestru)" or (r.cost == want and "OK" or "ZLY KOSZT")
        else r.verdict = "n/d (nieczytelne)" end
        return r
    end
    e.ap = action("ap", exp.ap)
    e.bap = action("bap", exp.bap)
    -- U3: rzuty z runnera (UseSpell, SetResource) nie sa prawdziwa sciezka kosztu -> bez werdyktu
    if T.IsRunning and T.IsRunning() then
        e.test = true
        for _, k in ipairs({"tricks", "ap", "bap"}) do if e[k] then e[k].verdict = "n/d (test)" end end
    end
    -- Skoki Rozszczepionego: statusy AT_ na celach innych niz pierwszy
    if rec.spell == "AT_Split" then
        local first = rec.targets[1] and rec.targets[1].target
        local hops, seen = {}, {}
        for _, s in ipairs(rec.statuses) do
            if s.target ~= first and s.target ~= rec.caster and not seen[s.target] then
                seen[s.target] = true
                hops[#hops + 1] = s.target
            end
        end
        e.splitHops = {first = first, hopTargets = hops, count = #hops}
    end
    -- Cooldown: liczba rzutow w turze / walce i stan spellbooka po rzucie
    local cd = W.CooldownOf(rec.spell)
    if cd and cd ~= "None" and cd ~= "" then
        local ty, val = U.SpellCooldown(rec.casterRaw, rec.spell)
        local c = {expected = cd, count = rec.cdCount, spellbook = ty and (ty .. " " .. fmt(val)) or "nieczytelne (VERIFY SpellBookCooldowns)"}
        if not rec.combat then c.verdict = "n/d (poza walka: tura = runda 6 s)"
        elseif (rec.cdCount or 1) > 1 and AR.SPELLS[rec.spell] and (rec.aimedCredit or 0) >= rec.cdCount - 1 then
            c.verdict = ("OK (%d. rzut po zdjeciu cooldownu za zabojstwo)"):format(rec.cdCount)
        elseif (rec.cdCount or 1) > 1 then c.verdict = ("ZLA BLOKADA (%d. rzut w %s)"):format(rec.cdCount, cd == "OncePerTurn" and "turze" or "walce")
        else c.verdict = "OK (1. rzut)" end
        e.cooldown = c
    end
    table.insert(W.entries, e)
    while #W.entries > MAX_ENTRIES do table.remove(W.entries, 1) end
    save()
    local st = {}
    for _, s in ipairs(rec.statuses) do st[#st + 1] = s.status end
    Log.Info(("watch #%d %s: Tricki %s->%s->%s (koszt %s, oczek. %d, warstwa %s) %s, zwrot +%s; akcja %s; bonus %s%s%s; statusy: %s%s"):format(
        e.id, e.spell, fmt(e.tricks.before), fmt(e.tricks.min), fmt(e.tricks.after), fmt(e.tricks.cost), tExp, exp.layer,
        e.tricks.verdict, fmt(e.tricks.refund), e.ap.verdict, e.bap.verdict,
        e.cooldown and ("; cooldown " .. e.cooldown.verdict) or "",
        e.splitHops and ("; skoki " .. e.splitHops.count) or "",
        #st > 0 and table.concat(st, ",") or "-", why and (" [" .. why .. "]") or ""))
end

-- ---------------------------------------------------------------- zdarzenia
Events.On("TurnStarted", function(char)
    local g = T.Guid(char)
    W.turnN[g] = (W.turnN[g] or 0) + 1
end)

Events.On("CombatStarted", function() W.combatN = W.combatN + 1 end)

Events.On("UsingSpell", function(caster, spell)
    if not W.on or not U.IsATName(spell) then return end
    local g = T.Guid(caster)
    local s = T.Spell(tostring(spell))
    -- spelle wewnetrzne (skoki Rozszczepionego, cios Detonatora, strzal Straznika) dopisuja sie do otwartego wpisu
    if s and s.wewnetrzny and W.active[g] then
        table.insert(W.active[g].internal, tostring(spell))
        return
    end
    if W.active[g] then finalize(W.active[g], "kolejny rzut przed domknieciem") end
    W.seq = W.seq + 1
    local combat = U.InCombat(caster)
    -- "przed" = maksimum z ostatniej probki i odczytu teraz (koszt zasoby tylko obniza)
    local before, cur = W.sample[g], sampleNow(caster)
    if before then
        local b = {}
        for k, v in pairs(before) do b[k] = v end
        for _, k in ipairs({"tricks", "ap", "bap"}) do
            if type(cur[k]) == "number" and (b[k] == nil or cur[k] > b[k]) then b[k] = cur[k] end
        end
        before = b
    else before = cur end
    local rec = {
        id = W.seq, spell = tostring(spell), caster = g, casterRaw = caster, t0 = now(), combat = combat,
        turn = W.turnN[g] or 0, before = before, series = {}, targets = {}, statuses = {}, internal = {},
        flags = flagsOf(caster, g),   -- warstwy kosztu przed rzutem (Uklon i prog zmieniaja sie dopiero po nim)
    }
    local cd = W.CooldownOf(rec.spell)
    if combat and cd == "OncePerTurn" then
        local k = rec.spell .. "@" .. g .. "#" .. rec.turn
        W.perTurn[k] = (W.perTurn[k] or 0) + 1
        rec.cdCount = W.perTurn[k]
        rec.aimedCredit = W.aimedCredit[g .. "#" .. rec.turn] or 0
    elseif combat and cd == "OncePerCombat" then
        local k = rec.spell .. "@" .. g .. "#" .. W.combatN
        W.perCombat[k] = (W.perCombat[k] or 0) + 1
        rec.cdCount = W.perCombat[k]
    end
    W.active[g] = rec
    Ext.Timer.WaitFor(ABORT_MS, function()
        if not rec.closed and not rec.casted then finalize(rec, "brak CastedSpell (rzut przerwany?)") end
    end)
end)

Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if not W.on then return end
    local rec = W.active[T.Guid(caster)]
    if rec then table.insert(rec.targets, {target = T.Guid(target), spell = tostring(spell)}) end
end)

Events.OnStatus("StatusApplied", {prefix = "AT_"}, function(obj, status, causee)
    if not W.on then return end
    local cg = causee and T.Guid(causee)
    local rec = cg and W.active[cg]
    if rec == nil then   -- bez sprawcy: jedyny otwarty wpis
        local only, n = nil, 0
        for _, r in pairs(W.active) do only, n = r, n + 1 end
        if n == 1 then rec = only end
    end
    if rec then table.insert(rec.statuses, {target = T.Guid(obj), status = tostring(status), cause = cg}) end
    if tostring(status) == AR.STATUS then
        local og = T.Guid(obj)
        local k = og .. "#" .. (W.turnN[og] or 0)
        W.aimedCredit[k] = (W.aimedCredit[k] or 0) + 1
    end
end)

Events.On("CastedSpell", function(caster, spell)
    if not W.on then return end
    local rec = W.active[T.Guid(caster)]
    if rec and rec.spell == tostring(spell) then
        rec.casted = true
        Ext.Timer.WaitFor(SETTLE_MS, function() finalize(rec) end)
    end
end)

-- ---------------------------------------------------------------- komenda
Events.Command("at_watch", function(arg)
    arg = arg and tostring(arg):lower() or "status"
    if arg == "on" then
        if W.on then return Log.Info("watch: juz wlaczony") end
        W.on = true
        W.loop = W.loop + 1
        W.partyAt = -1e9
        tick(W.loop)
        Log.Info("watch: WLACZONY (rzuty AT_ -> Script Extender\\" .. FILE .. ")")
    elseif arg == "off" then
        W.on = false
        for _, r in pairs(W.active) do finalize(r, "watch wylaczony") end
        save()
        Log.Info(("watch: WYLACZONY, wpisow %d (%s)"):format(#W.entries, FILE))
    elseif arg == "clear" then
        W.entries, W.perTurn, W.perCombat = {}, {}, {}
        save()
        Log.Info("watch: dziennik wyczyszczony")
    else
        local bad = 0
        for _, e in ipairs(W.entries) do
            if (e.tricks and e.tricks.verdict == "ZLY KOSZT") or (e.ap and e.ap.verdict == "ZLY KOSZT")
                or (e.bap and e.bap.verdict == "ZLY KOSZT") or (e.cooldown and tostring(e.cooldown.verdict):find("ZLA", 1, true)) then
                bad = bad + 1
            end
        end
        Log.Info(("watch: %s, wpisow %d, niezgodnych %d"):format(W.on and "wlaczony" or "wylaczony", #W.entries, bad))
    end
end)

return W
