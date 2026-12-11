-- OWNS: Detonator
-- Detonator (poz. 10, AddSpells; jedna ranga). Decyzje autora (v3/v4, R12; BV2 B6/B7; 2026-12-01 po BV2):
--   koszt 3 Tricki bez akcji, raz na ture (decyzja autora 2026-12-10, wczesniej raz na walke), zasieg 12 m, sztylet w glownej rece (dane),
--   CEL: 3 ROZNE moje rodziny z 5 rodzin DoT: Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie (dowolny poziom) -> znacznik AT_DETONABLE (Lua).
--        Pakiet 2 (decyzja autora 2026-12-11): Zguba i Okaleczenie NIE licza sie do progu (Z4 2026-12-05 wlaczala Zgube).
--   CIOS: 2k10 za kazdy moj debuff na celu bez limitu (rodzina = 1 niezaleznie od poziomu, Zguba = 1, przewrocenie = 1; AT_DETO_D10_1..7;
--         Okaleczenie poza liczeniem: rejestr rodziny_debuffow.poza_prestizem),
--         + Moc (Mechanics/Power.lua, przed czyszczeniem) + od razu wszystkie pozostale tiki moich DoT-ow (AT_DETO_TICK_*;
--         kosci = kosci poziomu DoT-u x pozostale tury, poziom V x 4 tury = max 20; Korozja: DOT_DICE_CORROSION),
--         potem zdjecie moich debuffow (Zguba tez; Okaleczenie ZOSTAJE, decyzja autora 2026-12-11 (D4)); ZABOJSTWO ciosem zwraca 3 Tricki (status AT_DETO_REFUND, okno M.KILL_MS).
-- Przebieg: AT_Detonator = sama oprawa (dane, bez teleportu). Po jego CastedSpell Lua teleportuje postac na wolny punkt
--   M.TP_DIST od celu (FindValidPosition + TeleportToPosition, wzorzec Vanish.lua; decyzja autora 2026-12-05, wariant (a):
--   teleport z danych ladowal za blisko celu, gra wypychala postac, atak okazyjny przerywal cios), potem rzuca
--   AT_Detonator_Strike (ruch pchniecia sztyletem, znacznik AT_DETO_HIT); brak ciosu w STRIKE_FALLBACK_MS -> detonacja bez animacji.
-- "Moj" w Detonatorze = status z rejestru na celu, bez sprawdzania zrodla (decyzja autora 2026-12-04, jak DebuffRoll.HasMine).
-- Tury DoT-ow dwiema drogami (Osi.GetStatusTurns i Ext.Entity), rozbieznosc = log [AT] i mniejsza wartosc (decyzja autora);
-- odczyt wspolny z kubkiem: DebuffRoll.PickTurns / EntityTurns.
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local Audience = Ext.Require("Mechanics/Audience.lua")

local M = {}
M.MARK = "AT_DETONABLE"
M.MIN_DOTS = R.balance.DETONATOR_MIN_DEBUFFS   -- balans.json; v4/R12: 3 rozne moje DoT-y na celu
-- Cios: 2 kosci k10 za kazdy detonowany debuff (AT_DETO_D10_<k>, k = liczba moich debuffow na celu), bez limitu (BV2 B6).
-- Status obrazen = Force; Moc osobnym statusem. Wiecej grup niz statusow (nowa rodzina w rejestrze) = ostatni status + log.
M.HIT = "AT_DETO_HIT"
M.DMG = {"AT_DETO_D10_1", "AT_DETO_D10_2", "AT_DETO_D10_3", "AT_DETO_D10_4", "AT_DETO_D10_5", "AT_DETO_D10_6", "AT_DETO_D10_7"}
M.REFUND = "AT_DETO_REFUND"   -- zabojstwo ciosem: zwrot TRICKS_DETONATOR_REFUND Trickow (balans.json; RestoreResource w danych)
M.KILL_MS = 3000               -- okno: KilledBy celu po ciosie
-- Tiki DoT-ow (B7). Kosci tiku = numer poziomu (rejestr rodziny_debuffow: poziomy, dot.typ; Status_BOOST.txt AT_BLEEDING_I 1d4 ...
-- AT_BLEEDING_V 5d4); pola funktorow nieczytelne w SE v33, zgodnosc pilnuje test S.BV2.B7.DATA w atrapie offline.
M.TICK_FAM = {BLEEDING = "BLEED", POISONED = "POISON", BURNING = "BURN", CORROSION = "CORROSION", SHOCK = "SHOCK"}   -- id rodziny -> czesc nazwy AT_DETO_TICK_<X>_<n>
M.DOTS = {}
for _, f in ipairs(R.debuffFamilies or {}) do
    if f.dot and M.TICK_FAM[f.id] then
        for i, s in ipairs(f.poziomy or {}) do
            -- liczba kosci tiku: numer poziomu; Korozja (decyzja autora 5A) ma wlasna liste DOT_DICE_CORROSION (1/1/2/2/3)
            local dice = i
            if f.id == "CORROSION" then dice = R.balance.DOT_DICE_CORROSION[i] end
            M.DOTS[s] = {fam = M.TICK_FAM[f.id], dice = dice, type = f.dot.typ}
        end
    end
end
M.TICK_MAX = 20   -- TECH: najwiecej kosci w jednym statusie (statusy _1.._20: poziom V x 4 tury); wiecej = przyciecie + log
M.TICK_FMT = "AT_DETO_TICK_%s_%d"
-- VERIFY (B7, test w grze): czy GetStatusTurns liczy takze tik biezacej rundy. Pozostale tiki = tury + TICK_OFFSET.
M.TICK_OFFSET = 0   -- TECH: przesuniecie indeksu statusu (techniczne)
-- Wskazany cel (UsingSpellOnTarget); znacznik AT_DETO_HIT na innym celu jest pomijany.
M.SPELL = "AT_Detonator"
M.STRIKE = "AT_Detonator_Strike"
M.TARGET_MS = 15000
-- 1:1 z old (repo ArrowTrickster_old, F4). Proba C.DETO_STRIKE 2026-12-05 (50 ms = brak ciosu) szla razem ze sprawdzeniem cienia
-- 300 ms po teleporcie (W4, wycofane decyzja autora 2026-12-05): status na postaci w trakcie ciosu = podejrzana przyczyna.
M.STRIKE_DELAY_MS = 50          -- odstep po zakonczeniu teleportu
-- Teleport z Lua (wariant (a), 2026-12-05). Punkt na linii cel -> postac, TP_DIST od celu; zajete = obrot o TP_ANGLES.
-- Akceptowany punkt: w poziomie TP_MIN..TP_MAX od celu (zasieg sztyletu 1,5 m, cios TargetRadius 4).
-- Gra 2026-12-05: przy 1,5 m animacja ciosu cofala postac do ~2,2 m; decyzja autora: blizej (1,0 m).
-- Gra 2026-12-10 (slad, 4/4 przebiegi; wczesniej 19/30): z 1,0 m postac i tak cofa sie do ~2,0-2,2 m przed ciosem, cios trafia
-- z ~2,2 m. Decyzja autora 2026-12-10 (wariant B): teleport od razu na ~2,0 m, gdzie gra i tak ustawia postac do ciosu.
M.TP_DIST = 2.0   -- TECH: geometria teleportu za cel (metry, techniczne)
M.TP_SEARCH = 1.0   -- TECH: promien FindValidPosition
M.TP_MIN = 1.2   -- TECH: geometria teleportu (minimum, techniczne)
M.TP_MAX = 2.6   -- TECH: geometria teleportu (maksimum, techniczne)
-- Bez ataku okazyjnego od teleportu do konca ciosu (decyzja autora 2026-12-05): status z IgnoreLeaveAttackRange().
M.NOAOO = "AT_DETO_NOAOO"
M.NOAOO_SEC = 6                 -- zapas w danych; Lua zdejmuje po ciosie
M.NOAOO_TAIL_MS = 800           -- zdjecie po detonacji (koniec animacji ciosu)
M.TP_ANGLES = {0, math.pi / 4, -math.pi / 4, math.pi / 2, -math.pi / 2}
-- Strona celu (propozycja autora 2026-12-10, do sprawdzenia w grze): "behind" = za plecami celu, po drugiej stronie niz postac
-- (wrog zwykle stoi twarza do strzelca; hipoteza: cios od tylu nie cofa postaci poza zasieg). "front" = miedzy celem a postacia
-- (wariant 2026-12-05). "facing" (decyzja autora 2026-12-10, wariant A, domyslny) = za plecami wzgledem kierunku, w ktory patrzy
-- cel (Osi.GetRotation celu); brak obrotu albo brak wolnego miejsca -> "behind". !at_deto tp facing|behind|front.
-- Konwencja kata Y (slad Prestizu 2026-12-10, 30+ przebiegow): postac zwrocona do celu ma obrot Y = kierunek do celu + 180 st.,
-- gdzie kierunek = atan2(dx, dz) w stopniach; czyli plecy postaci o obrocie r leza w strone (sin r, cos r).
-- VERIFY: ta sama konwencja dla wroga (potwierdzona tylko na postaci gracza) - slad loguje obrot celu i strone ladowania.
M.TP_SIDE = "facing"
M.TP_WAIT_STEP_MS = 100         -- cios dopiero gdy pozycja po teleporcie widoczna (odleglosc <= TP_MAX + 0.3)
M.TP_WAIT_TRIES = 8   -- TECH: liczba prob oczekiwania na teleport (techniczne)
M.STRIKE_FALLBACK_MS = 3000     -- brak AT_DETO_HIT po tym czasie -> detonacja z Lua

-- Grupy liczenia: rodziny lekkie (I/II) + kazdy ciezki debuff osobno. Zbior wszystkich "moich" statusow.
M.GROUPS = {}
M.MINE = {}
M.DOT_GROUPS = {}   -- rodziny z obrazeniami co ture (rejestr rodziny_debuffow.dot): Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie
M.READY_FAMILIES = {}   -- pakiet 2 (2026-12-11): do gotowosci licza sie tylko rodziny DoT; Zguba (Z4 2026-12-05) i Okaleczenie juz nie
M.READY_GROUPS = {}
do
    local inFam, outside = {}, {}   -- outside: statusy rodzin poza_prestizem (Okaleczenie): bez liczenia i bez zdejmowania Prestizem
    for _, f in ipairs(R.debuffFamilies or {}) do
        local g = {}
        for _, s in ipairs(f.poziomy or {}) do g[#g + 1] = s end
        if f.poza_prestizem then
            for _, s in ipairs(g) do outside[s] = true end
        else
            M.GROUPS[#M.GROUPS + 1] = g
            if f.dot then M.DOT_GROUPS[#M.DOT_GROUPS + 1] = g end
            if f.dot or M.READY_FAMILIES[f.id] then M.READY_GROUPS[#M.READY_GROUPS + 1] = g end
        end
        for _, s in ipairs(g) do inFam[s] = true end
    end
    for _, s in ipairs(R.myDebuffs or {}) do
        if not outside[s] then
            M.MINE[s] = true
            if not inFam[s] then M.GROUPS[#M.GROUPS + 1] = {s} end
        end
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

-- Czy cel jest gotowy do detonacji (v4/R12; pakiet 2): co najmniej M.MIN_DOTS roznych rodzin z M.READY_GROUPS
-- (Krwawienie, Zatrucie, Rozzarzenie, Korozja, Porazenie; dowolny poziom; Zguba i Okaleczenie sie nie licza).
function M.Ready(has) return M.Count(has, M.READY_GROUPS) >= M.MIN_DOTS end

-- Zwrot za zabojstwo (czyste): rec = {target, t} ostatniego ciosu strzelca, victim = guid ofiary, nowMs.
function M.KillRefund(rec, victim, nowMs)
    return rec ~= nil and rec.target == victim and (nowMs - (rec.t or 0)) <= M.KILL_MS
end

-- Zwrot za zabojstwo raz na runde walki (decyzja autora 2026-12-10): sam Prestiz raz na ture, zwrot nie czesciej niz raz na runde.
-- key = runda walki (Audience.RoundKey: "<walka>#<runda>"); brak klucza (poza walka) = bez limitu.
function M.RefundRoundOk(lastKey, key)
    return key == nil or lastKey ~= key
end
local function refundKey(g) return "Deto_refund_round_" .. tostring(g) end

-- Plan ciosu: n = moje debuffy na celu (grupy). Moc: Mechanics/Power.lua (M.Apply "full") przed czyszczeniem.
-- Wynik: {count (detonowane = n, bez limitu), dmg (status obrazen albo nil), over (n > liczby statusow)}.
function M.PlanHit(n)
    n = math.max(0, tonumber(n) or 0)
    return {count = n, dmg = n > 0 and M.DMG[math.min(n, #M.DMG)] or nil, over = n > #M.DMG}
end

-- Nazwa statusu tikow (fam = BLEED/POISON/BURN/CORROSION/SHOCK, n = kosci 1..TICK_MAX).
function M.TickStatus(fam, n) return M.TICK_FMT:format(fam, n) end

-- Pozostale tury z dwoch odczytow (czyste): wspolne z kubkiem (DebuffRoll.PickTurns). Rozbieznosc = mniejsza wartosc.
M.PickTurns = DR.PickTurns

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
local stats = {marked = 0, unmarked = 0, checks = 0, hits = 0, cleared = 0, otherTargets = 0, strikes = 0, fallbacks = 0}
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

-- Tury statusu przez Ext.Entity: wspolne z kubkiem (DebuffRoll.EntityTurns, VERIFY tam).
M.EntityTurns = function(target, status) return DR.EntityTurns(target, status) end

-- Tury DoT-ow na celu: lista {status, turns}; diagnostyka w `diag`.
local function dotTurns(target, diag)
    local out = {}
    for s in pairs(M.DOTS) do
        if U.HasStatus(target, s) then
            local osi = DR.StatusTurns(target, s)   -- R4 potwierdzone 2026-11-30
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

-- Czy status na celu jest "moj": jedno miejsce definicji w DebuffRoll.HasMine (audyt D1; bez zrodla, decyzja autora 2026-12-04).
local function mine(target, s)
    return DR.HasMine(target, nil, s) == true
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
    if caster ~= nil then M.NoAooOff(caster) end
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
    -- audyt C3: zdjecie bez sprawcy -> zapas Publicznosci (zabojstwo ciosem = +3 Detonatora i +1 Publicznosci)
    if #removed > 0 then Audience.NoteRemoved(target, caster) end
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

-- Status bez ataku okazyjnego: nalozenie przed teleportem, zdjecie NOAOO_TAIL_MS po detonacji (cios albo zapas).
-- ApplyStatus / RemoveStatus jak reszta mechanik (Ace.lua, Bow.lua).
function M.NoAooOn(caster)
    U.Osi("ApplyStatus", caster, M.NOAOO, M.NOAOO_SEC, 1, caster)
    if M.TraceNote then M.TraceNote("nalozony " .. M.NOAOO .. " (bez ataku okazyjnego)") end
end
function M.NoAooOff(caster)
    local function off()
        U.Osi("RemoveStatus", caster, M.NOAOO)
        if M.TraceNote then M.TraceNote("zdjety " .. M.NOAOO) end
    end
    if not Events.After(M.NOAOO_TAIL_MS, off) then off() end
end

-- Punkt dist od celu (tx, ty, tz) w strone postaci (cx, cz), obrocony o angle w poziomie (os Y = gora). Postac na celu -> +X.
-- side = "behind": po przeciwnej stronie celu niz postac (za plecami celu); nil / "front": w strone postaci.
function M.Beside(cx, cy, cz, tx, ty, tz, dist, angle, side)
    local dx, dz = cx - tx, cz - tz
    if side == "behind" then dx, dz = -dx, -dz end
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 1e-3 then dx, dz, len = (side == "behind") and -1 or 1, 0, 1 end
    dx, dz = dx / len, dz / len
    local c, sn = math.cos(angle or 0), math.sin(angle or 0)
    local rx, rz = dx * c - dz * sn, dx * sn + dz * c
    return tx + rx * dist, ty, tz + rz * dist
end

-- Punkt dist od celu w strone jego plecow (obrot Y celu rotY w stopniach, konwencja jak wyzej), obrocony o angle.
function M.BehindFacing(rotY, tx, ty, tz, dist, angle)
    local r = math.rad(rotY)
    local dx, dz = math.sin(r), math.cos(r)
    local c, sn = math.cos(angle or 0), math.sin(angle or 0)
    local rx, rz = dx * c - dz * sn, dx * sn + dz * c
    return tx + rx * dist, ty, tz + rz * dist
end

-- Obrot Y celu (stopnie) albo nil. Osi.GetRotation(obj) -> x, y, z: Gustav Act1b_CRE_StatuePuzzle.txt:223.
function M.TargetRotY(target)
    local ok, _, ry = U.Osi("GetRotation", target)
    if ok and type(ry) == "number" then return ry end
    return nil
end

-- Czy punkt (x, z) lezy w poziomie TP_MIN..TP_MAX od celu.
function M.SpotOk(x, z, tx, tz)
    local d = math.sqrt((x - tx) ^ 2 + (z - tz) ^ 2)
    return d >= M.TP_MIN and d <= M.TP_MAX, d
end

-- Teleport postaci obok celu. FindValidPosition / TeleportToPosition: Gustav Act1b_CRE_Brewery.txt:197/199 (jak Vanish.lua,
-- S6 potwierdzone w grze). Zwraca true/false, opis.
function M.TeleportTo(caster, target)
    local cx, cy, cz = U.Position(caster)
    local tx, ty, tz = U.Position(target)
    if cx == nil or tx == nil then return false, "brak pozycji" end
    -- kolejnosc prob: "facing" -> katy za plecami celu, potem katy po stronie "behind" (zapas); inne tryby jak dotad
    local tries = {}
    local rotY = (M.TP_SIDE == "facing") and M.TargetRotY(target) or nil
    if rotY ~= nil then
        for _, ang in ipairs(M.TP_ANGLES) do tries[#tries + 1] = {side = "facing", ang = ang} end
    end
    local fallbackSide = (M.TP_SIDE == "facing") and "behind" or M.TP_SIDE
    for _, ang in ipairs(M.TP_ANGLES) do tries[#tries + 1] = {side = fallbackSide, ang = ang} end
    if M.TraceNote then
        M.TraceNote(("tryb %s, obrot Y celu %s, plan %.1f m"):format(M.TP_SIDE, rotY and ("%.0f"):format(rotY) or "nieczytelny", M.TP_DIST))
    end
    for i, tr in ipairs(tries) do
        local x, y, z
        if tr.side == "facing" then
            x, y, z = M.BehindFacing(rotY, tx, ty, tz, M.TP_DIST, tr.ang)
        else
            x, y, z = M.Beside(cx, cy, cz, tx, ty, tz, M.TP_DIST, tr.ang, tr.side)
        end
        local ok, vx, vy, vz = U.Osi("FindValidPosition", x, y, z, M.TP_SEARCH, caster, 0)
        if ok and type(vx) == "number" then
            local good, d = M.SpotOk(vx, vz, tx, tz)
            if good then
                U.Osi("TeleportToPosition", caster, vx, vy, vz, "", 0, 0, 0, 0, 1)
                -- obrot twarza do celu od razu (gra 2026-12-05: postac po teleporcie tylem do celu, obrot w trakcie ciosu
                -- cofal ja o ~0,6 m poza zasieg wroga -> atak okazyjny przerywal cios). SteerTo(postac, cel, 1 = natychmiast):
                -- Gustav GLO_HagHonourMode.txt:269
                U.Osi("SteerTo", caster, target, 1)
                stats.teleports = (stats.teleports or 0) + 1
                local msg = ("teleport (%s) proba %d, %.2f m od celu -> %.2f %.2f %.2f, SteerTo do celu"):format(tr.side, i, d, vx, vy, vz)
                TC.Journal("deto_teleport", U.Guid(caster), {try = i, side = tr.side, d = d, x = vx, y = vy, z = vz})
                Log.Info("detonator: " .. msg)
                return true, msg
            end
            if M.TraceNote then M.TraceNote(("punkt proby %d odrzucony: %.2f m od celu"):format(i, d)) end
        end
    end
    stats.noSpot = (stats.noSpot or 0) + 1
    Log.Warn("detonator: brak wolnego miejsca obok celu - cios bez teleportu", target)
    return false, "brak miejsca"
end

-- UsingSpellOnTarget (caster, target, spell, spellType, spellElement, storyActionID): Gustav Act1_DEN_HarpyMeal.txt:555.
Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if tostring(spell) ~= M.SPELL or not TC.IsAT(caster) then return end
    aimed[U.Guid(caster)] = {target = U.Guid(target), t = Ext.Utils.MonotonicTime()}
end)

-- Po oprawie (CastedSpell AT_Detonator): teleport z Lua, potem cios sztyletem. Osi.UseSpell(caster, spell, target): Gustav Act1_DEN_HarpyMeal.txt:444
-- (jak Tests/TestRunner.lua RawCast). Zapas: brak znacznika AT_DETO_HIT po STRIKE_FALLBACK_MS -> M.OnHit bez animacji.
-- CastedSpell (caster, spell, ...): Act1_DEN_AttackOnDen_Combat.txt:595.
local function execute(caster, rec)
    local g = U.Guid(caster)
    M.NoAooOn(caster)
    local tpOk, tpMsg = M.TeleportTo(caster, rec.target)
    if M.TraceNote then M.TraceNote("teleport z Lua: " .. tostring(tpMsg)) end
    local function strike()
        local ok, err = U.Osi("UseSpell", caster, M.STRIKE, rec.target)
        stats.strikes = stats.strikes + 1
        if M.TraceNote then M.TraceNote("wydany cios Osi.UseSpell " .. M.STRIKE .. (ok and "" or (" BLAD " .. tostring(err)))) end
    end
    -- cios dopiero gdy gra pokazuje postac w nowym miejscu (UseSpell z dalekiej pozycji = podejscie do celu)
    local tries = 0
    local function waitAndStrike()
        local d = U.Distance(caster, rec.target)
        if not tpOk or (d and d <= M.TP_MAX + 0.3) or tries >= M.TP_WAIT_TRIES then return strike() end
        tries = tries + 1
        if not Events.After(M.TP_WAIT_STEP_MS, waitAndStrike) then strike() end
    end
    if not Events.After(M.STRIKE_DELAY_MS, waitAndStrike) then waitAndStrike() end
    Events.After(M.STRIKE_FALLBACK_MS, function()
        if aimed[g] ~= rec then return end          -- cios juz byl (OnHit czysci zapis)
        aimed[g] = nil
        fellBack[g] = {target = rec.target, t = Ext.Utils.MonotonicTime()}
        stats.fallbacks = stats.fallbacks + 1
        Log.Warn("detonator: brak ciosu po " .. M.STRIKE_FALLBACK_MS .. " ms - detonacja bez animacji", rec.target)
        if M.TraceNote then M.TraceNote("ZAPAS: brak ciosu po " .. M.STRIKE_FALLBACK_MS .. " ms, detonacja bez animacji") end
        M.OnHit(rec.target, caster)
        if M.TraceEnd then M.TraceEnd("zapas") end
    end)
end

Events.On("CastedSpell", function(caster, spell)
    if tostring(spell) ~= M.SPELL or not TC.IsAT(caster) then return end
    local rec = aimed[U.Guid(caster)]
    if rec == nil then return Log.Warn("detonator: teleport bez zapisanego celu - brak ciosu") end
    execute(caster, rec)
end)

-- Bis Wielkiego finalu (decyzja autora 2026-12-10, Mechanics/GrandFinale.lua): ten sam przebieg (teleport, cios, detonacja,
-- zwrot za zabojstwo) bez rzucania AT_Detonator - bez kosztu i zuzycia cooldownu. Cel tylko gotowy do detonacji (ten sam warunek co
-- Detonator: M.ReadyOn = 3 z 5 rodzin = znacznik AT_DETONABLE; decyzja autora 2026-12-11, wariant A).
-- Wybor celu: M.PickEncore (kandydat z polem ready = M.ReadyOn). Brak gotowego celu = brak bisu.
function M.PickEncore(cands)
    local best
    for _, c in ipairs(cands or {}) do
        if c.ready == true and (best == nil or c.n > best.n or (c.n == best.n and (c.d or 1e9) < (best.d or 1e9))) then best = c end
    end
    return best
end

function M.Encore(caster, target)
    local g = U.Guid(caster)
    local rec = {target = U.Guid(target), t = Ext.Utils.MonotonicTime()}
    aimed[g] = rec
    stats.encores = (stats.encores or 0) + 1
    TC.Journal("deto_encore", g, {target = rec.target})
    Log.Info("detonator: bis Wielkiego finalu (bez kosztu i cooldownu)", rec.target)
    execute(caster, rec)
    return true
end

-- StatusApplied / StatusRemoved (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357, Act1a_Camp.txt:1766.
-- Wrogowie nie sa AT, wiec postacie AT pomijamy (ich wlasne statusy to nie cele).
local refreshPending = {}   -- guid celu -> true: przeliczenie juz zaplanowane (audyt D2: jedno na klatke zamiast na status)
local function onStatus(obj, status, causee, applied)
    if applied and tostring(status) == M.HIT then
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
    -- zdjecie II usuwa I (OnApplyFunctors) i odwrotnie: przeliczenie po klatce, gdy stan sie ustali; kilka zmian w tej klatce = jedno
    local og = U.Guid(obj)
    if og == nil or refreshPending[og] then return end
    local why = (applied and "nalozony " or "zdjety ") .. tostring(status)
    local function run()
        refreshPending[og] = nil
        M.Refresh(obj, causee, why)
    end
    refreshPending[og] = true
    if not Events.After(50, run) then run() end
end
-- Audyt D2/D3: rozdzielacz wola te handlery tylko dla AT_DETO_HIT i moich debuffow (nie dla kazdego statusu w grze).
do
    local applied = {[M.HIT] = true}
    for s in pairs(M.MINE) do applied[s] = true end
    Events.OnStatus("StatusApplied", applied, function(obj, status, causee) onStatus(obj, status, causee, true) end)
    Events.OnStatus("StatusRemoved", M.MINE, function(obj, status, causee) onStatus(obj, status, causee, false) end)
end

-- Zabojstwo ciosem (licznik tury: KilledBy, wlasciciel albo atakujacy = AT): +3 Tricki. Osi.ApplyStatus jak wyzej.
TC.Subscribe("Kill", function(char, victim, st)
    local g = U.Guid(char)
    if not M.KillRefund(hits[g], victim, Ext.Utils.MonotonicTime()) then return end
    hits[g] = nil
    local cur = TC.Get(char) or st
    local key = (cur and cur.combat ~= nil) and (tostring(cur.combat) .. "#" .. tostring(cur.round or "?")) or nil
    if not M.RefundRoundOk(U.PVGet(refundKey(g), nil), key) then
        TC.Journal("deto_kill_refund_skip", g, {victim = victim, key = key})
        Log.Info("detonator: zabojstwo ciosem, zwrot juz w tej rundzie")
        return
    end
    U.PVSet(refundKey(g), key)
    U.Osi("ApplyStatus", char, M.REFUND, 0, 1, char)
    stats.killRefunds = (stats.killRefunds or 0) + 1
    TC.Journal("deto_kill_refund", g, {victim = victim})
    Log.Info("detonator: zabojstwo ciosem -> +3 Tricki")
end)

-- ---------------------------------------------------------------- slad Prestizu (diagnostyka, prosba autora 2026-12-05)
-- Od UsingSpell AT_Detonator do konca skilla (cios / zapas + M.TRACE_TAIL_MS): w konsoli [AT] "deto-trace +ms ..." kazde zdarzenie
-- postaci, celu i kazdej innej postaci (rzuty wrogow = atak okazyjny / reakcja), statusy na postaci i celu, trafienia (AttackedBy),
-- co M.TRACE_STEP_MS pozycja postaci, przesuniecie od poprzedniej probki i odleglosc do celu. Wylacznie log (zero wplywu na gre).
-- Wydanie (BuildInfo.release, build.ps1 -Release): slad wylaczony od startu, bez probkowania pozycji (decyzja autora 2026-12-10).
-- Build testowy: wlaczony; !at_deto trace on|off w trakcie gry. Regula check_mod: przelacznik diagnostyki nie moze byc "= true".
M.TRACE = Log.Enabled()
M.TRACE_STEP_MS = 100
M.TRACE_MAX_MS = 8000
M.TRACE_TAIL_MS = 1500
local trace = nil   -- {g, caster, target, t0, last = {x,y,z}, endAt}

local function tnow() return Ext.Utils.MonotonicTime() end
local function tlog(fmt, ...)
    if trace == nil then return end
    Log.Info(("deto-trace +%d ms " .. fmt):format(tnow() - trace.t0, ...))
end
local function short(g) return tostring(U.Guid(g) or g):sub(1, 8) end
local function who(g)
    local x = U.Guid(g)
    if trace and x == trace.g then return "POSTAC" end
    if trace and x == trace.target then return "CEL" end
    return "inny " .. short(g)
end
local function pos(g)
    local x, y, z = U.Position(g)
    if x == nil then return nil end
    return {x, y, z}
end
local function d3(a, b)
    if not (a and b) then return -1 end
    return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
end

local function traceStep()
    if trace == nil then return end
    if not M.TRACE then trace = nil return end   -- wylaczony w trakcie: koniec probkowania
    local p = pos(trace.caster)
    local moved = d3(trace.last, p)
    -- obrot: Osi.GetRotation(obj) -> x, y, z (Gustav Act1b_CRE_StatuePuzzle.txt:223); kierunek do celu = atan2(dx, dz) w stopniach.
    -- VERIFY: konwencja kata Y w grze (porownac rotY z "do celu" przy postaci zwroconej twarza do celu).
    local okR, _, ry = U.Osi("GetRotation", trace.caster)
    local tp = pos(trace.target)
    local bearing = (p and tp) and math.deg(math.atan(tp[1] - p[1], tp[3] - p[3])) or nil
    local rot = (okR and type(ry) == "number") and ("%.0f"):format(ry) or "?"
    if moved >= 0.05 or trace.ticks % 5 == 0 or rot ~= trace.lastRot then
        tlog("pozycja %.2f %.2f %.2f, przesuniecie %.2f m, do celu %.2f m, obrot Y %s, kierunek do celu %s", p and p[1] or 0, p and p[2] or 0,
            p and p[3] or 0, moved, U.Distance(trace.caster, trace.target) or -1, rot, bearing and ("%.0f"):format(bearing) or "?")
    end
    trace.lastRot = rot
    if p then trace.last = p end
    trace.ticks = trace.ticks + 1
    local t = tnow()
    if (trace.endAt and t >= trace.endAt) or t - trace.t0 >= M.TRACE_MAX_MS then
        tlog("KONIEC sladu (cios %d, zapas %d)", stats.hits, stats.fallbacks)
        trace = nil
        return
    end
    Events.After(M.TRACE_STEP_MS, traceStep)
end

local function traceEnd(why)
    if trace == nil then return end
    tlog("koniec skilla: %s", why)
    trace.endAt = trace.endAt or (tnow() + M.TRACE_TAIL_MS)
end
M.TraceEnd = traceEnd
M.TraceNote = function(msg) tlog("%s", tostring(msg)) end

-- UsingSpellOnTarget (caster, target, spell, ...): start sladu dla Prestizu; dla innych postaci tylko wpis.
Events.On("UsingSpellOnTarget", function(caster, target, spell)
    if not M.TRACE then return end
    spell = tostring(spell)
    if spell == M.SPELL and TC.IsAT(caster) then
        local p = pos(caster)
        trace = {g = U.Guid(caster), caster = caster, target = U.Guid(target), t0 = tnow(), last = p, ticks = 0}
        tlog("START %s -> CEL %s, pozycja %.2f %.2f %.2f, do celu %.2f m", spell, short(target), p and p[1] or 0, p and p[2] or 0,
            p and p[3] or 0, U.Distance(caster, target) or -1)
        Events.After(M.TRACE_STEP_MS, traceStep)
        return
    end
    if trace then tlog("UsingSpellOnTarget %s: %s -> %s", who(caster), spell, who(target)) end
end)
Events.On("UsingSpell", function(caster, spell)
    if trace then tlog("UsingSpell %s: %s", who(caster), tostring(spell)) end
end)
Events.On("CastedSpell", function(caster, spell)
    if trace == nil then return end
    tlog("CastedSpell %s: %s, do celu %.2f m", who(caster), tostring(spell), U.Distance(trace.caster, trace.target) or -1)
    if tostring(spell) == M.STRIKE and U.Guid(caster) == trace.g then traceEnd("CastedSpell ciosu") end
end)
-- AttackedBy (defender, attackerOwner, attacker, damageType, damageAmount, damageCause, storyActionID): Act1a_FOR_Courier.txt:54
Events.On("AttackedBy", function(defender, owner, attacker, dmgType, amount, cause)
    if trace == nil then return end
    local d = U.Guid(defender)
    if d ~= trace.g and d ~= trace.target then return end
    tlog("AttackedBy %s <- %s: %s %s (%s)", who(defender), who(attacker), tostring(amount), tostring(dmgType), tostring(cause))
end)
local function traceStatus(kind, obj, status, causee)
    if trace == nil then return end
    local o = U.Guid(obj)
    if o ~= trace.g and o ~= trace.target then return end
    tlog("%s %s: %s (sprawca %s)", kind, who(obj), tostring(status), causee and who(causee) or "-")
    if kind == "status+" and tostring(status) == M.HIT then traceEnd("znacznik ciosu " .. M.HIT) end
end
-- Tylko wybrane statusy (audyt D3: bez handlerow na kazdy status gry): cios, gotowosc, obrazenia, zwrot, moje debuffy.
do
    local names = {[M.HIT] = true, [M.MARK] = true, [M.REFUND] = true, AT_AIMED_ROOTED = true, AT_IN_SHADOW = true, [M.NOAOO] = true}
    for _, st in ipairs(M.DMG) do names[st] = true end
    for st in pairs(M.MINE) do names[st] = true end
    Events.OnStatus("StatusApplied", names, function(obj, status, causee) traceStatus("status+", obj, status, causee) end)
    Events.OnStatus("StatusRemoved", names, function(obj, status, causee) traceStatus("status-", obj, status, causee) end)
end

-- ---------------------------------------------------------------- konsola: !at_deto [trace on|off]
Events.Command("at_deto", function(a, b)
    if a == "tp" then
        if b == "front" or b == "behind" or b == "facing" then M.TP_SIDE = b end
        local names = {facing = "za plecy wzgledem kierunku celu (facing)", behind = "na druga strone celu niz postac (behind)",
            front = "przed cel (front)"}
        return Log.Info("detonator: teleport", names[M.TP_SIDE] or M.TP_SIDE)
    end
    if a == "trace" then
        if b == "on" then M.TRACE = true elseif b == "off" then M.TRACE = false end
        return Log.Info("detonator: slad", M.TRACE and "wlaczony" or "wylaczony")
    end
    Log.Info("detonator: grupy", #M.GROUPS, "liczniki", M.Stats())
    Log.Info("detonator: ostatni cios", last)
end)

return M
