-- OWNS: Audience
-- Publicznosc (wybor B, v4): zabojstwo wroga z Twoim debuffem daje +1 Trick, raz na runde walki (DO AUDYTU: "raz na ture" z opisu
-- autora wdrozone jako raz na runde, jak zwrot za zwykly atak - obejmuje tez zabojstwa poza wlasna tura, np. tikiem Krwawej rany).
-- Wykrycie: licznik tury emituje "Kill" (KilledBy: wlasciciel albo atakujacy = postac AT). "Moj debuff" (D8, Lua): status z rejestru
--   (moj_debuff) na ofierze, bez sprawdzania zrodla (DR.HasAnyMine, audyt D1); zapas: debuff zdjety z ofiary w ostatnich M.GRACE_MS (smierc moze zdejmowac statusy
--   przed KilledBy - VERIFY w grze).
-- Zwrot: status AT_AUDIENCE_REFUND (RestoreResource w danych). Klucz rundy w ModVars (AT_Audience_key_<uuid>).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")

local M = {}

M.PASSIVE = "AT_Audience"
M.REFUND = "AT_AUDIENCE_REFUND"
M.GRACE_MS = 2000
M.MINE = U.SetOf(R.myDebuffs or {})

-- ---------------------------------------------------------------- czyste (testy state)
-- passive, mine (ofiara miala moj debuff), enemy (nil = nieznane: przyjmij), lastKey/key = runda ostatniego zwrotu / biezaca.
function M.Decide(passive, mine, enemy, lastKey, key)
    if passive ~= true then return false, "brak pasywki" end
    if enemy == false then return false, "nie wrog" end
    if mine ~= true then return false, "ofiara bez mojego debuffa" end
    if key ~= nil and lastKey == key then return false, "juz w tej rundzie" end
    return true, "ok"
end

function M.RoundKey(st)
    if st == nil or st.combat == nil then return nil end
    return tostring(st.combat) .. "#" .. tostring(st.round or "?")
end

-- ---------------------------------------------------------------- gra
local stats = {kills = 0, refunds = 0, refused = 0, grace = 0, held = 0}
local removed = {}   -- guid ofiary -> {caster guid -> czas zdjecia mojego debuffa}
local seen = {}      -- guid ofiary -> czas ostatniego nalozenia mojego debuffa (StatusApplied)
function M.Stats()
    local o = {}
    for k, v in pairs(stats) do o[k] = v end
    return o
end

local function now() return Ext.Utils.MonotonicTime() end
local function pvKey(g) return "Audience_key_" .. tostring(g) end

-- StatusRemoved (object, status, causee, storyActionID): Gustav Act1a_Camp.txt:1766. Zapamietaj zdjecie mojego debuffa.
-- Publiczne (audyt C3, decyzja autora 2026-12-04): Detonator zdejmuje moje debuffy bez sprawcy (RemoveStatus), a zaraz potem cios
-- moze zabic. Detonator zglasza zdjecie tutaj, wiec zabojstwo ciosem daje +1 Trick Publicznosci (oprocz +3 Detonatora).
function M.NoteRemoved(victim, caster)
    local go, gc = U.Guid(victim), U.Guid(caster)
    if go == nil or gc == nil then return end
    removed[go] = removed[go] or {}
    removed[go][gc] = now()
end

-- Smierc zdejmuje statusy bez sprawcy, zanim przyjdzie KilledBy (live L5.AUDIENCE 2026-12-05: 3 zabojstwa "ofiara bez mojego
-- debuffa", mimo debuffa na m3/m4). "Moj" = status z rejestru bez sprawdzania zrodla (decyzja autora 2026-12-04), wiec zdjecie bez
-- sprawcy (albo przez nie-AT) zapisujemy pod kluczem M.ANY: liczy sie dla kazdej postaci AT.
M.ANY = "*"
Events.OnStatus("StatusRemoved", M.MINE, function(obj, status, causee)
    if not M.MINE[tostring(status)] then return end
    if causee ~= nil and TC.IsAT(causee) then return M.NoteRemoved(obj, causee) end
    local go = U.Guid(obj)
    if go == nil or TC.IsAT(obj) then return end
    removed[go] = removed[go] or {}
    removed[go][M.ANY] = now()
end)

-- Live L5.AUDIENCE po poprawce zdjec (2026-12-05): dalej "ofiara bez mojego debuffa" i brak zdjecia w GRACE_MS, czyli smierc
-- czysci statusy bez StatusRemoved. Zapas 2: ostatnie nalozenie mojego debuffa bez pozniejszego zdjecia = debuff byl na ofierze
-- w chwili smierci. StatusApplied (object, status, causee, storyActionID): Gustav Act1_CHA_Chapel.txt:2357.
Events.OnStatus("StatusApplied", M.MINE, function(obj, status)
    if not M.MINE[tostring(status)] or TC.IsAT(obj) then return end
    local go = U.Guid(obj)
    if go ~= nil then seen[go] = now() end
end)

-- Czy ofiara miala moj debuff w chwili smierci wg zdarzen (czysta funkcja, testy state):
-- seenT = ostatnie nalozenie, lastRemovedT = ostatnie zdjecie (dowolne). true gdy nalozenie bez pozniejszego zdjecia.
-- Live 2026-12-05 (diag): StatusRemoved potrafi przyjsc kilka ms PO StatusApplied (odswiezenie statusu), wiec zdjecie w oknie
-- M.REFRESH_MS po nalozeniu nie liczy sie jako zdjecie debuffa.
M.REFRESH_MS = 250
function M.HeldAtDeath(seenT, lastRemovedT)
    if seenT == nil then return false end
    return lastRemovedT == nil or seenT + M.REFRESH_MS >= lastRemovedT
end

-- Zabojstwo przez postac AT (TC "Kill"); publiczne dla testow state (audyt C3). Zwraca true przy zwrocie.
function M.OnKill(char, victim, st)
    stats.kills = stats.kills + 1
    local g = U.Guid(char)
    local mine = DR.HasAnyMine(victim, char)
    do   -- diagnostyka (live L5.AUDIENCE 2026-12-05): skad bierze sie "moj debuff" przy zabojstwie
        local gv0 = U.Guid(victim)
        local rv0, lastR = gv0 and removed[gv0], nil
        for _, v in pairs(rv0 or {}) do if lastR == nil or v > lastR then lastR = v end end
        local n = now()
        Log.Info(("publicznosc[diag]: ofiara %s hasAny=%s seen=%s zdjecie=%s"):format(tostring(gv0), tostring(mine),
            seen[gv0 or ""] and ("-" .. (n - seen[gv0]) .. "ms") or "brak", lastR and ("-" .. (n - lastR) .. "ms") or "brak"))
    end
    if not mine then
        local gv = U.Guid(victim)
        local rv = gv and removed[gv]
        local t = rv and (rv[g] or rv[M.ANY])
        if rv and rv[g] and rv[M.ANY] then t = math.max(rv[g], rv[M.ANY]) end
        if t and now() - t <= M.GRACE_MS then
            mine = true
            stats.grace = stats.grace + 1
        else
            local last
            for _, v in pairs(rv or {}) do if last == nil or v > last then last = v end end
            if gv and M.HeldAtDeath(seen[gv], last) then
                mine = true
                stats.held = (stats.held or 0) + 1
            end
        end
    end
    local enemy = U.IsEnemy(char, victim)
    local cur = TC.Get(char) or st
    local key = M.RoundKey(cur)
    local ok, why = M.Decide(U.HasPassive(char, M.PASSIVE), mine == true, enemy, U.PVGet(pvKey(g), nil), key)
    if not ok then
        stats.refused = stats.refused + 1
        if why ~= "brak pasywki" then Log.Info("publicznosc: zabojstwo bez zwrotu (" .. why .. ")") end
        return false
    end
    U.PVSet(pvKey(g), key)
    U.Osi("ApplyStatus", char, M.REFUND, 0, 1, char)
    stats.refunds = stats.refunds + 1
    TC.Journal("audience_refund", g, {victim = victim, key = key})
    Log.Info(("publicznosc: zabojstwo celu z moim debuffem -> +%d Trick"):format(R.balance.TRICKS_AUDIENCE_REFUND))
    return true
end
TC.Subscribe("Kill", function(char, victim, st) M.OnKill(char, victim, st) end)

Events.On("LeftCombat", function(char)
    if TC.IsAT(char) then U.PVSet(pvKey(U.Guid(char)), nil) end
end)

Events.Command("at_audience", function()
    Log.Info("publicznosc: liczniki", M.Stats())
end)

-- Audyt D9: zapas "debuff zdjety" (okno kilku sekund) rosnie z kazda ofiara; koniec walki i wczytanie czyszcza.
function M.ClearMemory() removed = {} seen = {} end
Events.On("CombatEnded", function() M.ClearMemory() end)
Events.On("LevelGameplayStarted", function() M.ClearMemory() end)

return M
