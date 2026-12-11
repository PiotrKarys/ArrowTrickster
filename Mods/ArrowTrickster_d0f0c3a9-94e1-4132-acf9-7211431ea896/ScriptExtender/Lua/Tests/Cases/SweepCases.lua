-- Przeglad wszystkich skilli postaci (prosba autora 2026-12-05: "jak najwiecej na raz automatycznie, wszystkie skille").
-- combo, w walce z wrogim manekinem: kazdy skill, ktory postac ma (najwyzsza ranga, kontener = kazdy wariant), rzucony raz
-- przez Osi.UseSpell / UseSpellAtPosition. Dla kazdego:
--   CAST     przyszlo CastedSpell (TurnCounter: dtRecent)            -> wykrywa rzut "zawieszony" / przerwany
--   DT       czas UsingSpell -> CastedSpell <= DT_MAX_MS (2,5 s)      -> 6 s opoznienia z testu 2026-12-04 (W3)
--   NO_ABORT licznik przerwanych/spoznionych rzutow bez zmian        -> TurnCounter ABORT_MS / LATE_MS
--   COST     koszt Trickow = przed - minimum w oknie (zwroty po fakcie nie myla), oczekiwany wg warstw !at_watch
--   ACTION   akcja / akcja dodatkowa wg warstw (minimum w oknie: drabinka moze ja oddac po krytyku)
--   DMG      spadek PW manekina dla skilli z "zadaje_obrazenia" (wymuszone trafienie)
--   LUA      brak nowych linii bledu [AT] (E) w czasie rzutu
-- Wielki final na koncu (zmienia progi Szybkich sztuczek), Detonator z 3 DoT-ami (warunek AT_DETONABLE w danych).
-- Teleporty (Migniecie, Detonator) wracaja na pozycje sprzed rzutu. Osi.UseSpell omija koszt przy cost=runner: COST = N/A.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Log = Ext.Require("Core/Log.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local W = Ext.Require("Tests/Watch.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local QT = Ext.Require("Mechanics/QuickTricks.lua")
local DET = Ext.Require("Mechanics/Detonator.lua")

local s, yn = K.s, K.yn
local M = {}
M.DT_MAX_MS = 2500        -- cel z planu naprawczego 2026-12-05 (bylo ok. 6000)
M.WINDOW_MS = 4000        -- okno pomiaru po rzucie (koszt, akcja, obrazenia)
-- Prestiz: cios z Lua po teleporcie, zapas po STRIKE_FALLBACK_MS, licznik przerwan po ABORT_MS (5 s): okno dluzsze, zeby
-- nieudany cios nie trafil do kolejnego skilla (przeglad 2026-12-05: NO_ABORT przypisany Gwozdziowi)
M.WINDOW = {AT_Detonator = 5600}
M.SAMPLE_MS = 100
M.LAST = {AT_GrandFinale = true}          -- zmienia progi Szybkich sztuczek: na koniec
M.POSITION = {AT_UmbralStep = true}       -- rzut w punkt (CanStand), 2 m w bok
M.TELEPORT = {AT_UmbralStep = true, AT_Detonator = true}
-- Pomijane w przegladzie: AT_Teleporting (Teleportation) ma dwa cele (postac + punkt) i Osi.UseSpell z jednym celem go nie rzuca
-- (".CAST: brak", casted 97 -> 97; raporty 2026-12-11 R2.2, blad testu). Pokrywa go L6.TELE (UseSpell z celem i znacznikiem).
M.SKIP = {AT_Teleporting = true}

-- Skill na siebie (SpellType Shout). Ext.Stats tylko w trakcie gry (przy ladowaniu pliku staty moga nie byc gotowe).
function M.IsSelf(spell)
    local ok, st = pcall(Ext.Stats.Get, spell)
    return ok and st ~= nil and st.SpellType == "Shout"
end

-- ---------------------------------------------------------------- plan (funkcja czysta, test state ponizej)
-- has(name) -> bool. Wynik: lista {spell, base, poziom, self, pos, dmg}; ranga nizsza wypada, gdy postac ma wyzsza.
-- withStats = false: bez Ext.Stats (rejestracja przypadkow przy ladowaniu pliku); self liczy wtedy runOne.
function M.Plan(has, withStats)
    local replaced = {}   -- R.spells: mapa nazwa -> wpis (Core/Registry.lua)
    for name, sp in pairs(R.spells or {}) do
        if sp.zastepuje and has(name) then replaced[sp.zastepuje] = true end
    end
    local out = {}
    for name, sp in pairs(R.spells or {}) do
        if not sp.wewnetrzny and not M.SKIP[name] and has(name) and not replaced[name] then
            local list = (sp.warianty and #sp.warianty > 0) and sp.warianty or {name}
            for _, v in ipairs(list) do
                out[#out + 1] = {spell = v, base = name, poziom = sp.poziom or 0,
                    self = withStats ~= false and M.IsSelf(v) or nil, pos = M.POSITION[name] == true,
                    dmg = sp.zadaje_obrazenia == true}
            end
        end
    end
    table.sort(out, function(a, b)
        local la, lb = M.LAST[a.base] and 1 or 0, M.LAST[b.base] and 1 or 0
        if la ~= lb then return la < lb end
        if a.poziom ~= b.poziom then return a.poziom < b.poziom end
        return a.spell < b.spell
    end)
    return out
end

-- Pierwsze CastedSpell danego spella po n0 (dtRecent trzyma 20 ostatnich).
function M.FindDt(recent, casted0, casted1, spell)
    local fresh = (casted1 or 0) - (casted0 or 0)
    if fresh <= 0 then return nil end
    local from = math.max(1, #recent - fresh + 1)
    for i = from, #recent do
        if recent[i].spell == spell then return recent[i].ms end
    end
    return nil
end

-- Linie bledu [AT] w wycinku logu ("[t] E [AT] ...").
function M.CountErrors(lines)
    local n, first = 0, nil
    for _, l in ipairs(lines or {}) do
        if tostring(l):match("^%[%d+%] E ") then
            n = n + 1
            first = first or l
        end
    end
    return n, first
end

-- ---------------------------------------------------------------- pomocnicze (gra)
local function now() return Ext.Utils.MonotonicTime() end
local function savePos(ctx) local x, y, z = U.Position(ctx.char) return {x, y, z} end
local function restorePos(ctx, p)
    if p and p[1] then U.Osi("TeleportToPosition", ctx.char, p[1], p[2], p[3], "", 0, 0, 0, 0, 1) end
end

local FAM = {}
for _, f in ipairs(R.debuffFamilies or {}) do FAM[f.id] = (f.poziomy or {})[1] end

-- Czysty stan postaci przed skillem: pelna pula, akcja i bonusowa 1, bez Uklonu, Szybkich sztuczek i unieruchomienia.
-- Szybkie sztuczki bez przelacznika (2026-12-10): nieaktywne przy akcji 1; prog odswiezany po ustawieniu akcji (QT.Refresh).
local function prep(ctx)
    U.Osi("RemoveStatus", ctx.char, W.BOW)
    local _, max = U.GetResource(ctx.char)
    if max then U.SetResource(ctx.char, max) end
    U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.ActionPoint)
    U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
    QT.Refresh(ctx.char, "test: sweep prep")
end

local function sampleNow(ctx)
    return {tricks = U.GetResource(ctx.char), ap = U.GetResource(ctx.char, C.VANILLA_RESOURCES.ActionPoint),
            bap = U.GetResource(ctx.char, C.VANILLA_RESOURCES.BonusActionPoint)}
end

-- Probki co SAMPLE_MS przez ms: minimum kazdego zasobu.
local function sampleMin(ctx, ms, cb)
    local mn = sampleNow(ctx)
    local left = ms
    local function step()
        local c = sampleNow(ctx)
        for k, v in pairs(c) do
            if type(v) == "number" and (mn[k] == nil or v < mn[k]) then mn[k] = v end
        end
        left = left - M.SAMPLE_MS
        if left <= 0 then return cb(mn) end
        ctx:Wait(M.SAMPLE_MS, step)
    end
    ctx:Wait(M.SAMPLE_MS, step)
end

local function cast(ctx, p, d, cb)
    if p.pos then
        local x, y, z = U.Position(ctx.char)
        if x == nil then return cb(false, "Osi.GetPosition nieudane") end
        local ok, err = U.Osi("UseSpellAtPosition", ctx.char, p.spell, x + 2.0, y, z - 1.0)
        return cb(ok, ok and nil or ("Osi.UseSpellAtPosition: " .. s(err)))
    end
    local ok, err = U.Osi("UseSpell", ctx.char, p.spell, p.self and ctx.char or d)
    cb(ok, ok and nil or ("Osi.UseSpell: " .. s(err)))
end

-- Przed Detonatorem: 3 rozne DoT-y na celu (gotowosc AT_DETONABLE z Lua).
local function primeDetonator(ctx, d, cb)
    for _, id in ipairs({"BLEEDING", "POISONED", "BURNING"}) do
        if FAM[id] then ctx:Apply(d, FAM[id], 3) end
    end
    ctx:Poll(4000, function() return U.HasStatus(d, DET.MARK) end, cb)
end

local function runOne(ctx, p, d, cb)
    local id = "C.SWEEP." .. p.spell
    if p.self == nil then p.self = M.IsSelf(p.spell) end
    prep(ctx)
    ctx:CleanDummy(d)
    U.Osi("SetHitpointsPercentage", d, 100.0)
    ctx:ForceHit()
    local function go()
        ctx:Wait(400, function()   -- statusy z prep (zdjecie Uklonu, progi) zdazyly przeliczyc warstwy kosztu
            local pos = M.TELEPORT[p.base] and savePos(ctx) or nil
            local before, hp0 = sampleNow(ctx), U.HP(d)
            local flags = W.FlagsOf(ctx.char, U.Guid(ctx.char))
            local exp = W.Expected(p.spell, W.CostOf(p.spell), flags)
            local tc0, det0 = TC.Stats(), DET.Stats()
            local mark = Log.Mark()
            local t0 = now()
            cast(ctx, p, d, function(ok, why)
                if not ok then
                    ctx:Check(id .. ".CAST", p.spell .. ": rzut", false, "rzut", "brak", why)
                    ctx:Unforce()
                    return cb()
                end
                sampleMin(ctx, M.WINDOW[p.base] or M.WINDOW_MS, function(mn)
                    local tc1 = TC.Stats()
                    local dt = M.FindDt(tc1.dtRecent or {}, tc0.casted, tc1.casted, p.spell)
                    ctx:Check(id .. ".CAST", p.spell .. ": CastedSpell w oknie pomiaru", dt ~= nil, "jest",
                        dt and "jest" or "brak", ("casted %s -> %s, okno %d ms"):format(s(tc0.casted), s(tc1.casted), now() - t0))
                    if dt then
                        ctx:Check(id .. ".DT", p.spell .. ": UsingSpell -> CastedSpell <= " .. M.DT_MAX_MS .. " ms", dt <= M.DT_MAX_MS,
                            "<= " .. M.DT_MAX_MS, dt .. " ms")
                    end
                    local ab = (tc1.aborted or 0) - (tc0.aborted or 0) + (tc1.late or 0) - (tc0.late or 0)
                    ctx:Check(id .. ".NO_ABORT", p.spell .. ": bez przerwanych / spoznionych rzutow", ab == 0, 0, ab)
                    if before.tricks and mn.tricks then
                        local cost = before.tricks - mn.tricks
                        ctx:CheckCost(id .. ".COST", ("%s: koszt %d Trickow (warstwa %s)"):format(p.spell, exp.tricks, s(exp.layer)),
                            cost == exp.tricks, exp.tricks, cost, ("Tricki %s -> min %s -> %s"):format(s(before.tricks), s(mn.tricks), s(U.GetResource(ctx.char))))
                    end
                    if before.ap and mn.ap then
                        ctx:CheckAction(id .. ".AP", p.spell .. ": akcja " .. exp.ap, before.ap - mn.ap == exp.ap, exp.ap, before.ap - mn.ap)
                    end
                    if before.bap and mn.bap then
                        ctx:CheckAction(id .. ".BAP", p.spell .. ": akcja dodatkowa " .. exp.bap, before.bap - mn.bap == exp.bap, exp.bap, before.bap - mn.bap)
                    end
                    if p.dmg then
                        local hp1 = U.HP(d)
                        ctx:Check(id .. ".DMG", p.spell .. ": obrazenia na manekinie (wymuszone trafienie)", hp0 and hp1 and hp1 < hp0,
                            "spadek PW", ("%s -> %s"):format(s(hp0), s(hp1)), "brak = pudlo mimo wymuszenia, strefa obok celu albo cios nie doszedl")
                    end
                    if p.base == DET.SPELL then
                        local det1 = DET.Stats()
                        local hits, fb = (det1.hits or 0) - (det0.hits or 0), (det1.fallbacks or 0) - (det0.fallbacks or 0)
                        ctx:Check(id .. ".STRIKE", "Prestiz: cios sztyletem po teleporcie (bez zapasu z Lua)", hits == 1 and fb == 0,
                            "cios 1, zapas 0", ("cios %d, zapas %d, odleglosc %.1f m"):format(hits, fb, U.Distance(ctx.char, d) or -1),
                            "zapas = AT_Detonator_Strike nie skonczyl sie w " .. DET.STRIKE_FALLBACK_MS .. " ms (W7)")
                    end
                    local nE, firstE = M.CountErrors(Log.Since(mark))
                    ctx:Check(id .. ".LUA", p.spell .. ": bez bledow [AT] w logu", nE == 0, 0, nE, firstE)
                    ctx:Unforce()
                    if pos then restorePos(ctx, pos) end
                    ctx:Wait(pos and 1200 or 600, cb)
                end)
            end)
        end)
    end
    if p.base == DET.SPELL then
        return primeDetonator(ctx, d, function(ready)
            if not ready then
                ctx:Skip(id, p.spell, "manekin bez " .. DET.MARK .. " po 3 DoT-ach (gotowosc z Lua)")
                ctx:Unforce()
                return cb()
            end
            go()
        end)
    end
    go()
end

-- ---------------------------------------------------------------- test state: plan z rejestru
T.Add("state", {id = "ST.SWEEP", name = "Przeglad skilli: plan z rejestru (rangi, warianty, kolejnosc)", layer = "L1", run = function(ctx, done)
    local all = M.Plan(function() return true end)
    local names, seen = {}, {}
    for _, p in ipairs(all) do names[#names + 1] = p.spell seen[p.spell] = p end
    ctx:Check("ST.SWEEP.RANKS", "z wszystkimi rangami: tylko najwyzsza (Sleight_III, Aimed_III)",
        seen.AT_Sleight_III ~= nil and seen.AT_Sleight == nil and seen.AT_Aimed_III ~= nil and seen.AT_Aimed_II == nil, "III", K.join(names))
    ctx:Check("ST.SWEEP.VARIANTS", "kontener = warianty (Rozdanie 6, Deszcz 4), bez samego kontenera",
        seen.AT_Lacerating == nil and seen.AT_Lacerating_Bane ~= nil and seen.AT_Volley_Embers ~= nil and seen.AT_Volley == nil, "warianty", K.join(names))
    ctx:Check("ST.SWEEP.INTERNAL", "bez spelli wewnetrznych (skoki, cios, przerwania)",
        seen.AT_Split_Hop == nil and seen.AT_Detonator_Strike == nil and seen.AT_Vanish_Step == nil, "brak", K.join(names))
    ctx:Check("ST.SWEEP.LAST", "Wielki final ostatni", #all > 0 and all[#all].base == "AT_GrandFinale", "AT_GrandFinale", all[#all] and all[#all].spell)
    ctx:Check("ST.SWEEP.TARGETS", "Uklon/Szybka reka na siebie, Migniecie w punkt",
        seen.AT_TakeABow and seen.AT_TakeABow.self and seen.AT_UmbralStep and seen.AT_UmbralStep.pos and not seen.AT_Split.self, "tak", "nie")
    local low = M.Plan(function(n) return n == "AT_Sleight" or n == "AT_Lacerating" end)
    ctx:Check("ST.SWEEP.OWNED", "tylko posiadane: Szybka reka I + 6 wariantow Rozdania (pakiet 2)", #low == 7, 7, #low)
    ctx:Check("ST.SWEEP.FINDDT", "FindDt: nowy wpis danego spella",
        M.FindDt({{spell = "A", ms = 1}, {spell = "B", ms = 2}, {spell = "A", ms = 3}}, 5, 6, "A") == 3
        and M.FindDt({{spell = "A", ms = 1}}, 5, 5, "A") == nil, "3, nil", "inne")
    local n = M.CountErrors({"[1] I [AT] ok", "[2] E [AT] blad", "[3] W [AT] uwaga"})
    ctx:Check("ST.SWEEP.ERRORS", "CountErrors liczy tylko linie E", n == 1, 1, n)
    done()
end})

-- ---------------------------------------------------------------- combo: kazdy skill postaci
-- Jeden przypadek na skill (filtr: !at_test combo sweep). Timeout: walka + okno pomiaru + teleport.
for _, p in ipairs(M.Plan(function() return true end, false)) do
    local id = "C.SWEEP." .. p.spell
    T.Add("combo", {id = id, name = "Przeglad: " .. p.spell, layer = "L2", needsAT = true, needsCombat = true,
        minLevel = T.Lvl(p.base), timeout = 30000,
        run = function(ctx, done)
            if not U.HasSpell(ctx.char, p.base) then
                ctx:Skip(id, p.spell, "postac nie ma " .. p.base .. " (ranga zastapiona albo wybor)")
                return done()
            end
            -- wyzsza ranga u postaci: ta nizsza wypada (plan z faktycznych spelli)
            local mine = M.Plan(function(n) return U.HasSpell(ctx.char, n) end)
            local ok = false
            for _, q in ipairs(mine) do if q.spell == p.spell then ok = true end end
            if not ok then
                ctx:Skip(id, p.spell, "postac ma wyzsza range")
                return done()
            end
            ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip(id, p.spell, why) return done() end
                runOne(ctx, p, l[1], done)
            end)
        end})
end

-- ---------------------------------------------------------------- proba: cios Prestizu (W7, przeglad 2026-12-05: "brak ciosu po 3000 ms")
-- 1) sam AT_Detonator_Strike z miejsca (bez teleportu): czy silnik konczy cios (CastedSpell);
-- 2) pelny Prestiz z odstepem ciosu biezacym odstepem (DET.STRIKE_DELAY_MS) po teleporcie: czy cios wchodzi bez zapasu (DET.Stats().fallbacks bez zmian).
T.Add("combo", {id = "C.DETO_STRIKE", name = "Proba: cios Prestizu sam i po teleporcie z roznym odstepem", layer = "L2", needsAT = true,
    needsCombat = true, minLevel = T.Lvl(DET.SPELL), timeout = 60000,
    run = function(ctx, done)
        local d
        local delay0 = DET.STRIKE_DELAY_MS
        local function finish() DET.STRIKE_DELAY_MS = delay0 ctx:Unforce() done() end
        local function strikeAlone(nxt)
            prep(ctx) ctx:ForceHit()
            local tc0 = TC.Stats()
            local dist = U.Distance(ctx.char, d)
            local ok, err = U.Osi("UseSpell", ctx.char, DET.STRIKE, d)
            ctx:Wait(M.WINDOW_MS, function()
                local tc1 = TC.Stats()
                local dt = M.FindDt(tc1.dtRecent or {}, tc0.casted, tc1.casted, DET.STRIKE)
                ctx:Check("C.DETO_STRIKE.ALONE", ("sam cios z miejsca (%.1f m): CastedSpell"):format(dist or -1), ok and dt ~= nil, "jest",
                    dt and (dt .. " ms") or "brak", ok and nil or ("Osi.UseSpell: " .. s(err)))
                nxt()
            end)
        end
        local function withDelay(ms)
            return function(nxt)
                prep(ctx) ctx:CleanDummy(d) ctx:ForceHit()
                DET.STRIKE_DELAY_MS = ms
                primeDetonator(ctx, d, function(ready)
                    if not ready then ctx:Skip("C.DETO_STRIKE.D" .. ms, "odstep " .. ms, "brak " .. DET.MARK) return nxt() end
                    local pos, st0 = savePos(ctx), DET.Stats()
                    U.Osi("UseSpell", ctx.char, DET.SPELL, d)
                    ctx:Wait(DET.STRIKE_FALLBACK_MS + ms + 1500, function()
                        local st1 = DET.Stats()
                        local hits, fb = (st1.hits or 0) - (st0.hits or 0), (st1.fallbacks or 0) - (st0.fallbacks or 0)
                        ctx:Check("C.DETO_STRIKE.D" .. ms, ("Prestiz, cios %d ms po teleporcie: cios bez zapasu"):format(ms), hits == 1 and fb == 0,
                            "cios 1, zapas 0", ("cios %d, zapas %d, odleglosc po teleporcie %.1f m"):format(hits, fb, U.Distance(ctx.char, d) or -1))
                        restorePos(ctx, pos)
                        ctx:Wait(1500, nxt)
                    end)
                end)
            end
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip("C.DETO_STRIKE", "proba", why) return finish() end
                d = l[1] nxt() end) end,
            strikeAlone, withDelay(delay0),   -- D1500 usuniete 2026-12-05: odstep + teleport z Lua > zapas 3 s (artefakt proby)
        }, finish)
    end})

-- ---------------------------------------------------------------- Prestiz: cios po teleporcie z pomiarem ruchu (W7)
-- Proba 2026-12-05: WeaponTypes Melee = brak CastedSpell ciosu, WeaponTypes None = cios po 1,2 s (wariant wszedl do AT_Detonator_Strike).
-- Pelny Prestiz, probki pozycji co 100 ms: cios bez zapasu, CastedSpell ciosu; ruch po wydaniu ciosu tylko w logu
-- (0,71 m we wszystkich wariantach proby, takze bez podejscia: przyczyna nieznana, do oceny na oko).
M.PROBE_STRIKES = {"AT_Detonator_Strike"}

local function dist3(a, b)
    if not (a and b and a[1] and b[1]) then return nil end
    local dx, dy, dz = a[1] - b[1], a[2] - b[2], a[3] - b[3]
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

T.Add("combo", {id = "C.DETO_PROBE", name = "Proba: warianty ciosu Prestizu (ruch postaci, cios, CastedSpell)", layer = "L2", needsAT = true,
    needsCombat = true, minLevel = T.Lvl(DET.SPELL), timeout = 90000,
    run = function(ctx, done)
        local d
        local strike0 = DET.STRIKE
        local function finish() DET.STRIKE = strike0 ctx:Unforce() done() end
        local function variant(sp)
            return function(nxt)
                local id = "C.DETO_PROBE." .. sp
                if not U.HasSpell(ctx.char, DET.SPELL) then
                    ctx:Skip(id, sp, "postac nie ma Prestizu")
                    return nxt()
                end
                prep(ctx) ctx:CleanDummy(d) ctx:ForceHit()
                DET.STRIKE = sp
                primeDetonator(ctx, d, function(ready)
                    if not ready then ctx:Skip(id, sp, "brak " .. DET.MARK) return nxt() end
                    local pos0, st0, tc0 = savePos(ctx), DET.Stats(), TC.Stats()
                    local posStrike, maxMove, distStrike = nil, 0, nil
                    U.Osi("UseSpell", ctx.char, DET.SPELL, d)
                    local left = DET.STRIKE_FALLBACK_MS + 2000
                    local function step()
                        local st = DET.Stats()
                        local p = savePos(ctx)
                        if posStrike == nil and (st.strikes or 0) > (st0.strikes or 0) then
                            posStrike, distStrike = p, U.Distance(ctx.char, d)
                        elseif posStrike then
                            local m = dist3(posStrike, p) or 0
                            if m > maxMove then maxMove = m end
                        end
                        left = left - 100
                        if left > 0 then return ctx:Wait(100, step) end
                        local st1, tc1 = DET.Stats(), TC.Stats()
                        local hits, fb = (st1.hits or 0) - (st0.hits or 0), (st1.fallbacks or 0) - (st0.fallbacks or 0)
                        local dt = M.FindDt(tc1.dtRecent or {}, tc0.casted, tc1.casted, sp)
                        local ab = (tc1.aborted or 0) - (tc0.aborted or 0) + (tc1.late or 0) - (tc0.late or 0)
                        local info = ("cios %d, zapas %d, CastedSpell %s, przerwane %d, odl. przy ciosie %.1f m, ruch po ciosie %.2f m, teleport %.1f m"):format(
                            hits, fb, dt and (dt .. " ms") or "brak", ab, distStrike or -1, maxMove, dist3(pos0, posStrike) or -1)
                        ctx:Check(id .. ".HIT", sp .. ": cios bez zapasu, z CastedSpell", hits == 1 and fb == 0 and dt ~= nil, "cios 1, zapas 0, CastedSpell", info)
                        Log.Info("deto_probe: " .. sp .. ": " .. info)
                        restorePos(ctx, pos0)
                        ctx:Wait(1500, nxt)
                    end
                    ctx:Wait(100, step)
                end)
            end
        end
        local seq = {function(nxt) ctx:Dummies(1, function(l, why)
            if not l then ctx:Skip("C.DETO_PROBE", "proba", why) return finish() end
            d = l[1] nxt() end) end}
        for _, sp in ipairs(M.PROBE_STRIKES) do seq[#seq + 1] = variant(sp) end
        T.Seq(ctx, seq, finish)
    end})

return M
