-- OWNS: Detonator
-- Detonator (poz. 10, AddSpells; jedna ranga). Decyzje autora (v3/v4, R12; BV2 B6/B7; 2026-12-01 po BV2):
--   koszt 3 Tricki bez akcji, raz na walke, zasieg 12 m, sztylet w glownej rece (dane),
--   CEL: 3 ROZNE moje DoT-y zadajace obrazenia (Krwawa rana, Toksyna, Rozzarzenie; poziom I albo II) -> znacznik AT_DETONABLE (Lua),
--   CIOS: 2k10 za kazdy moj debuff na celu bez limitu (rodzina lekka I/II = 1, przewrocenie = 1; statusy AT_DETO_D10_1..7),
--         + Moc (Mechanics/Power.lua, przed czyszczeniem) + od razu wszystkie pozostale tiki moich DoT-ow (AT_DETO_TICK_*),
--         potem zdjecie wszystkich moich debuffow; ZABOJSTWO ciosem zwraca 3 Tricki (status AT_DETO_REFUND, okno M.KILL_MS).
-- Przebieg (poprawka F4 starej klasy): AT_Detonator = szybki teleport obok celu (dane), po jego CastedSpell Lua rzuca
--   AT_Detonator_Strike (ruch pchniecia sztyletem, znacznik AT_DETO_HIT); brak ciosu w STRIKE_FALLBACK_MS -> detonacja bez animacji.
-- "Moj" w Detonatorze = zrodlo statusu to postac AT (U.StatusSource; zrodlo nieczytelne = liczymy, licznik w statystykach).
-- Tury DoT-ow dwiema drogami (Osi.GetStatusTurns i Ext.Entity), rozbieznosc = log [AT] i mniejsza wartosc (decyzja autora).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Power = Ext.Require("Mechanics/Power.lua")

local M = {}
M.MARK = "AT_DETONABLE"
M.MIN_DOTS = 3            -- v4/R12: 3 rozne moje DoT-y na celu
-- Cios: 2 kosci k10 za kazdy detonowany debuff (AT_DETO_D10_<k>, k = liczba moich debuffow na celu), bez limitu (BV2 B6).
-- Status obrazen = Force; Moc osobnym statusem. Wiecej grup niz statusow (nowa rodzina w rejestrze) = ostatni status + log.
M.HIT = "AT_DETO_HIT"
M.LIMIT = nil
M.DMG = {"AT_DETO_D10_1", "AT_DETO_D10_2", "AT_DETO_D10_3", "AT_DETO_D10_4", "AT_DETO_D10_5", "AT_DETO_D10_6", "AT_DETO_D10_7"}
M.REFUND = "AT_DETO_REFUND"   -- zabojstwo ciosem: +3 Tricki (RestoreResource w danych)
M.KILL_MS = 3000               -- okno: KilledBy celu po ciosie
-- Tiki DoT-ow (B7). Kosci tiku i typ obrazen = TickFunctors statusow w danych (Status_BOOST.txt: AT_BLEEDING_I 1d4 Slashing itd.;
-- pola funktorow nieczytelne w SE v33, zgodnosc pilnuje test S.BV2.B7.DATA w atrapie offline).
M.DOTS = {
    AT_BLEEDING_I = {fam = "BLEED", dice = 1, type = "Slashing"}, AT_BLEEDING_II = {fam = "BLEED", dice = 2, type = "Slashing"},
    AT_POISONED_I = {fam = "POISON", dice = 1, type = "Poison"}, AT_POISONED_II = {fam = "POISON", dice = 2, type = "Poison"},
    AT_BURNING_I = {fam = "BURN", dice = 1, type = "Fire"}, AT_BURNING_II = {fam = "BURN", dice = 2, type = "Fire"},
}
M.TICK_MAX = 8            -- najwiecej kosci w jednym statusie (statusy _1.._8); wiecej = przyciecie + log
M.TICK_FMT = "AT_DETO_TICK_%s_%d"
-- VERIFY (B7, test w grze): czy GetStatusTurns liczy takze tik biezacej rundy. Pozostale tiki = tury + TICK_OFFSET.
M.TICK_OFFSET = 0
-- Wskazany cel (UsingSpellOnTarget); znacznik AT_DETO_HIT na innym celu jest pomijany.
M.SPELL = "AT_Detonator"
M.STRIKE = "AT_Detonator_Strike"
M.TARGET_MS = 15000
M.STRIKE_DELAY_MS = 50          -- odstep po zakonczeniu teleportu
M.STRIKE_FALLBACK_MS = 3000     -- brak AT_DETO_HIT po tym czasie -> detonacja z Lua

-- Grupy liczenia: rodziny lekkie (I/II) + kazdy ciezki debuff osobno. Zbior wszystkich "moich" statusow.
M.GROUPS = {}
M.MINE = {}
M.DOT_GROUPS = {}   -- rodziny z obrazeniami co ture (rejestr rodziny_debuffow.dot): Krwawa rana, Toksyna, Rozzarzenie
do
    local inFam = {}
    for _, f in ipairs(R.debuffFamilies or {}) do
        local g = {f.I}
        if f.II then g[#g + 1] = f.II end
        M.GROUPS[#M.GROUPS + 1] = g
        if f.dot then M.DOT_GROUPS[#M.DOT_GROUPS + 1] = g end
        for _, s in ipairs(g) do inFam[s] = true end
    end
    for _, s in ipairs(R.myDebuffs or {}) do
        M.MINE[s] = true
        if not inFam[s] then M.GROUPS[#M.GROUPS + 1] = {s} end
    end
end

-- ---------------------------------------------------------------- funkcje czyste (testy state)
-- has(status) -> bool (status "moj" na celu). Wynik: liczba grup (groups = M.GROUPS albo M.DOT_GROUPS).
function M.Count(has, groups)
    local n = 0
    for _, g in ipairs(groups or M.GROUPS) do
        for _, s in ipairs(g) do
            if has(s) then n = n + 1; break end
        end
    end
    return n
end

-- Czy cel jest gotowy do detonacji (v4/R12): co najmniej M.MIN_DOTS roznych rodzin DoT.
function M.Ready(has) return M.Count(has, M.DOT_GROUPS) >= M.MIN_DOTS end

-- Zwrot za zabojstwo (czyste): rec = {target, t} ostatniego ciosu strzelca, victim = guid ofiary, nowMs.
function M.KillRefund(rec, victim, nowMs)
    return rec ~= nil and rec.target == victim and (nowMs - (rec.t or 0)) <= M.KILL_MS
end

-- Plan ciosu: n = moje debuffy na celu (grupy). Moc: Mechanics/Power.lua (M.Apply "full") przed czyszczeniem.
-- Wynik: {count (detonowane = n, bez limitu), dmg (status obrazen albo nil), over (n > liczby statusow)}.
function M.PlanHit(n)
    n = math.max(0, tonumber(n) or 0)
    return {count = n, dmg = n > 0 and M.DMG[math.min(n, #M.DMG)] or nil, over = n > #M.DMG}
end

-- Nazwa statusu tikow (fam = BLEED/POISON/BURN, n = kosci 1..TICK_MAX).
function M.TickStatus(fam, n) return M.TICK_FMT:format(fam, n) end

-- Pozostale tury z dwoch odczytow (czyste). osi/ent = liczba albo nil. Wynik: tury (nil = brak odczytu), note.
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

-- Plan tikow (czyste). dots = lista {status, turns}. Wynik: lista {status (AT_DETO_TICK_*), src, fam, type, dice, turns, capped}.
-- Status spoza M.DOTS albo 0 tur (+ TICK_OFFSET) = pominiety.
function M.PlanTicks(dots)
    local out = {}
    for _, d in ipairs(dots or {}) do
        local def = M.DOTS[d[1]]
        local t = (tonumber(d[2]) or 0) + M.TICK_OFFSET
        if def and t > 0 then
            local n = def.dice * t
            local capped = n > M.TICK_MAX
            if capped then n = M.TICK_MAX end
            out[#out + 1] = {status = M.TickStatus(def.fam, n), src = d[1], fam = def.fam, type = def.type, dice = n, turns = t, capped = capped}
        end
    end
    table.sort(out, function(a, b) return a.status < b.status end)
    return out
end

-- ---------------------------------------------------------------- gra
local stats = {marked = 0, unmarked = 0, unknownSource = 0, checks = 0, hits = 0, cleared = 0, otherTargets = 0, strikes = 0, fallbacks = 0}
local aimed = {}   -- caster guid -> {target, t}
local hits = {}    -- caster guid -> {target, t}: ostatni cios (zwrot za zabojstwo)
local fellBack = {} -- caster guid -> {target, t}: detonacja z zapasu; spozniony AT_DETO_HIT na ten cel = pomin (review S3)
M.LATE_HIT_MS = 3000
local last = {}
-- Ostatni cios (testy live L4.DETO, diagnostyka): {target, n, plan, removed}.
function M.Last() return last end

function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

-- Tury statusu przez Ext.Entity. VERIFY: entity.ServerCharacter.StatusManager.Statuses[i].StatusId / CurrentLifeTime / LifeTime
-- (wzorzec Tests/Cases/DebuffRoll.lua:38). Czas w sekundach (LifeTime wielokrotnosc 6, np. 12 = 2 tury) albo w turach.
function M.EntityTurns(target, status)
    local ok, cur, full = pcall(function()
        for _, st in pairs(U.Entity(target).ServerCharacter.StatusManager.Statuses) do
            if st.StatusId == status then return st.CurrentLifeTime, st.LifeTime end
        end
    end)
    cur, full = ok and tonumber(cur) or nil, ok and tonumber(full) or nil
    if cur == nil then return nil end
    if cur < 0 then return -1 end
    if full ~= nil and full >= 6 and full % 6 == 0 then return math.floor(cur / 6 + 0.5) end
    return math.floor(cur + 0.5)
end

-- Tury DoT-ow na celu: lista {status, turns}; diagnostyka w `diag`.
local function dotTurns(target, diag)
    local out = {}
    for s in pairs(M.DOTS) do
        if U.HasStatus(target, s) then
            local ok, v = U.Osi("GetStatusTurns", target, s)   -- R4 potwierdzone 2026-11-30 (DebuffRoll.StatusTurns)
            local osi = ok and tonumber(v) or nil
            local ent = M.EntityTurns(target, s)
            local t, note = M.PickTurns(osi, ent)
            diag[#diag + 1] = ("%s osi=%s ent=%s -> %s (%s)"):format(s, tostring(osi), tostring(ent), tostring(t), note)
            if note:find("rozbieznosc", 1, true) then
                stats.tickMismatch = (stats.tickMismatch or 0) + 1
                Log.Warn("detonator: tury DoT-a - " .. note, s, "(biore mniejsza)")
            end
            if t ~= nil then out[#out + 1] = {s, t} else stats.tickUnread = (stats.tickUnread or 0) + 1 end
        end
    end
    return out
end

-- Czy status na celu jest "moj" (zrodlo = dowolna postac AT).
local function mine(target, s)
    if not U.HasStatus(target, s) then return false end
    local src = U.StatusSource(target, s)
    if src == nil then
        stats.unknownSource = stats.unknownSource + 1
        return true
    end
    return TC.IsAT(src) == true
end

function M.CountOn(target)
    return M.Count(function(s) return mine(target, s) end)
end

function M.ReadyOn(target)
    return M.Ready(function(s) return mine(target, s) end)
end

-- Przelicz znacznik na celu. source = postac AT (zrodlo znacznika) albo nil.
function M.Refresh(target, source, why)
    stats.checks = stats.checks + 1
    local n = M.CountOn(target)
    local ready = M.ReadyOn(target)
    local has = U.HasStatus(target, M.MARK)
    if ready and not has then
        U.Osi("ApplyStatus", target, M.MARK, -1.0, 1, source or target)
        stats.marked = stats.marked + 1
        Log.Info("detonator: gotowy do detonacji", U.Guid(target), n, "debuffy (" .. tostring(why) .. ")")
    elseif not ready and has then
        U.Osi("RemoveStatus", target, M.MARK)
        stats.unmarked = stats.unmarked + 1
    end
    return n
end

-- Cios (znacznik AT_DETO_HIT na celu, zrodlo = strzelec): obrazenia i Moc PRZED czyszczeniem (Moc wymaga mojego debuffu),
-- potem zdjecie WSZYSTKICH moich debuffow i znacznika gotowosci (BV2: bez przeskoku).
-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172.
function M.OnHit(target, caster)
    local n = M.CountOn(target)
    local p = M.PlanHit(n)
    if p.over then Log.Warn("detonator: wiecej debuffow niz statusow obrazen", n, #M.DMG) end
    if p.dmg then U.Osi("ApplyStatus", target, p.dmg, 0, 1, caster) end
    p.moc = Power.Apply(caster, target, "full", "detonator") ~= nil
    -- B7: tiki moich DoT-ow (tylko moje: mine()), przed czyszczeniem
    local diag, mineDots = {}, {}
    for _, d in ipairs(dotTurns(target, diag)) do
        if mine(target, d[1]) then mineDots[#mineDots + 1] = d end
    end
    local ticks = M.PlanTicks(mineDots)
    for _, tk in ipairs(ticks) do
        U.Osi("ApplyStatus", target, tk.status, 0, 1, caster)
        if tk.capped then Log.Warn("detonator: tiki przyciete do", M.TICK_MAX, "kosci", tk.src) end
    end
    stats.ticks = (stats.ticks or 0) + #ticks
    local removed = {}
    for s in pairs(M.MINE) do
        if mine(target, s) then
            U.Osi("RemoveStatus", target, s)
            removed[#removed + 1] = s
        end
    end
    table.sort(removed)
    if U.HasStatus(target, M.MARK) then U.Osi("RemoveStatus", target, M.MARK) end
    stats.hits = stats.hits + 1
    stats.cleared = stats.cleared + #removed
    local tickNames = {}
    for _, tk in ipairs(ticks) do tickNames[#tickNames + 1] = tk.status end
    last = {target = U.Guid(target), n = n, plan = p, removed = removed, ticks = ticks, tickDiag = diag}
    hits[U.Guid(caster)] = {target = U.Guid(target), t = Ext.Utils.MonotonicTime()}
    TC.Journal("deto_hit", U.Guid(caster), {target = U.Guid(target), n = n, count = p.count,
        dmg = p.dmg, moc = p.moc, removed = table.concat(removed, ","), ticks = table.concat(tickNames, ","),
        tickDiag = table.concat(diag, "; ")})
    Log.Info(("detonator: cios, debuffy %d (bez limitu) -> %s%s, tiki: %s, zdjete: %s"):format(n,
        tostring(p.dmg), p.moc and " + Moc" or "", #tickNames > 0 and table.concat(tickNames, ",") or "-",
        #removed > 0 and table.concat(removed, ",") or "-"))
    if #diag > 0 then Log.Info("detonator: tury DoT-ow: " .. table.concat(diag, "; ")) end
    return p
end

-- Czy znacznik trafienia dotyczy wskazanego celu (brak zapisu albo przeterminowany = przyjmij; zgodnosc z rzutem z konsoli).
function M.IsAimed(casterG, targetG, nowMs, rec)
    rec = rec or aimed[casterG]
    if rec == nil or (nowMs - rec.t) > M.TARGET_MS then return true end
    return rec.target == targetG
end

-- Spozniony znacznik trafienia po detonacji z zapasu (ten sam cel, w oknie LATE_HIT_MS) - czysta funkcja do testow.
function M.IsLateHit(rec, targetG, nowMs)
    return rec ~= nil and rec.target == targetG and (nowMs - rec.t) <= M.LATE_HIT_MS
end

-- UsingSpellOnTarget (caster, target, spell, spellType, spellElement, storyActionID): Gustav Act1_DEN_HarpyMeal.txt:555.
Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if tostring(spell) ~= M.SPELL or not TC.IsAT(caster) then return end
    aimed[U.Guid(caster)] = {target = U.Guid(target), t = Ext.Utils.MonotonicTime()}
end)

-- Po teleporcie (CastedSpell AT_Detonator): cios sztyletem. Osi.UseSpell(caster, spell, target): Gustav Act1_DEN_HarpyMeal.txt:444
-- (jak Tests/TestRunner.lua RawCast). Zapas: brak znacznika AT_DETO_HIT po STRIKE_FALLBACK_MS -> M.OnHit bez animacji.
-- CastedSpell (caster, spell, ...): Act1_DEN_AttackOnDen_Combat.txt:595.
Events.On("CastedSpell", function(caster, spell)
    if tostring(spell) ~= M.SPELL or not TC.IsAT(caster) then return end
    local g = U.Guid(caster)
    local rec = aimed[g]
    if rec == nil then return Log.Warn("detonator: teleport bez zapisanego celu - brak ciosu") end
    local function strike()
        U.Osi("UseSpell", caster, M.STRIKE, rec.target)
        stats.strikes = stats.strikes + 1
    end
    if not Events.After(M.STRIKE_DELAY_MS, strike) then strike() end
    Events.After(M.STRIKE_FALLBACK_MS, function()
        if aimed[g] ~= rec then return end          -- cios juz byl (OnHit czysci zapis)
        aimed[g] = nil
        fellBack[g] = {target = rec.target, t = Ext.Utils.MonotonicTime()}
        stats.fallbacks = stats.fallbacks + 1
        Log.Warn("detonator: brak ciosu po " .. M.STRIKE_FALLBACK_MS .. " ms - detonacja bez animacji", rec.target)
        M.OnHit(rec.target, caster)
    end)
end)

-- StatusApplied / StatusRemoved (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357, Act1a_Camp.txt:1766.
-- Wrogowie nie sa AT, wiec postacie AT pomijamy (ich wlasne statusy to nie cele).
local function onStatus(obj, status, causee, why)
    if tostring(status) == M.HIT and why:sub(1, 8) == "nalozony" then
        if causee == nil or not TC.IsAT(causee) then return end
        local cg, og = U.Guid(causee), U.Guid(obj)
        if M.IsLateHit(fellBack[cg], og, Ext.Utils.MonotonicTime()) then
            fellBack[cg] = nil
            stats.lateHits = (stats.lateHits or 0) + 1
            return Log.Info("detonator: cios po detonacji z zapasu - pominiety", og)
        end
        if not M.IsAimed(U.Guid(causee), U.Guid(obj), Ext.Utils.MonotonicTime()) then
            stats.otherTargets = stats.otherTargets + 1
            return Log.Info("detonator: znacznik na innym celu niz wskazany (szarza po drodze) - pominiety", U.Guid(obj))
        end
        aimed[U.Guid(causee)] = nil
        M.OnHit(obj, causee)
        return
    end
    if not M.MINE[tostring(status)] then return end
    if TC.IsAT(obj) then return end
    -- zdjecie II usuwa I (OnApplyFunctors) i odwrotnie: przeliczenie po klatce, gdy stan sie ustali
    if not Events.After(50, function() M.Refresh(obj, causee, why) end) then M.Refresh(obj, causee, why) end
end
Events.On("StatusApplied", function(obj, status, causee) onStatus(obj, status, causee, "nalozony " .. tostring(status)) end)
Events.On("StatusRemoved", function(obj, status, causee) onStatus(obj, status, causee, "zdjety " .. tostring(status)) end)

-- Zabojstwo ciosem (licznik tury: KilledBy, wlasciciel albo atakujacy = AT): +3 Tricki. Osi.ApplyStatus jak wyzej.
TC.Subscribe("Kill", function(char, victim)
    local g = U.Guid(char)
    if not M.KillRefund(hits[g], victim, Ext.Utils.MonotonicTime()) then return end
    hits[g] = nil
    U.Osi("ApplyStatus", char, M.REFUND, 0, 1, char)
    stats.killRefunds = (stats.killRefunds or 0) + 1
    TC.Journal("deto_kill_refund", g, {victim = victim})
    Log.Info("detonator: zabojstwo ciosem -> +3 Tricki")
end)

-- ---------------------------------------------------------------- konsola: !at_deto
Events.Command("at_deto", function()
    Log.Info("detonator: grupy", #M.GROUPS, "liczniki", M.Stats())
    Log.Info("detonator: ostatni cios", last)
end)

return M
