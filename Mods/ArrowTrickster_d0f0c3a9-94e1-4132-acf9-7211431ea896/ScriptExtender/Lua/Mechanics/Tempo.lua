-- OWNS: Tempo
-- Tempo (wybor A na poz. 3, druga opcja na 9; docs/projekt_progresji.md v4). Logika tutaj, dane tylko UI + hak:
--   AT_Tempo          pasywka widoczna (nazwa, ikona, opis) = znacznik "postac ma Tempo" (Lua: HasPassive),
--   AT_WeaponTrick    ukryty hak OnAttack zwyklego ataku (od poz. 1): AT_TEMPO_ATTACKED (atak, takze pudlo) i AT_BASIC_HIT (trafienie),
--   AT_TEMPO_ATTACKED status-znacznik "zwykly atak od poczatku poprzedniej tury" (nakladaja dane, zdejmuje Lua).
-- Regula (v4, bez rang): na poczatku tury w walce, jesli w poprzedniej turze nie bylo zwyklego ataku: +3 gdy poprzednia tura
--   skonczyla sie z 0 Trickow, +2 gdy z 1 lub wiecej. Pierwsza tura walki: +1. Kasuje: zwykly atak (Straznik mroku nie kasuje, autor 2026-12-03).
--   Tempo II i Przeplyw usuniete (decyzje autora 2026-12-01).
-- Atak poza wlasna tura (decyzja autora 2026-12-05): atak okazyjny w turze wroga daje +1 Trick (B17) i zeruje Show
--   (TurnCounter, ten sam znacznik), ale NIE blokuje odzysku na poczatku nastepnej tury: znacznik AT_TEMPO_ATTACKED
--   nalozony poza tura postaci (stan inTurn) Lua zdejmuje od razu; Osiris (atkOsi) tez go nie liczy.
-- Zwykly atak = +1 Trick (BV2 B17): w walce, raz na runde walki, tylko przy trafieniu, od poz. 1 (hak AT_WeaponTrick, znacznik
--   AT_BASIC_HIT). Atak (takze pudlo) nadal kasuje Tempo, gdy postac je ma. Poza walka bez zwrotu. Nigdy ponad maksimum puli.
-- R6 (blad starej klasy, poprawiony): pierwszy TurnStarted postaci potrafi wyprzedzic EnteredCombat (~20 ms: walka otwarta
--   wlasnym atakiem, dolaczenie do cudzej walki). EnteredCombat nie zeruje juz stanu, gdy TurnStarted zapisal te sama walke.
-- E11: Osiris TurnStarted / TurnEnded + straznik duplikatu (inTurn + klucz rundy). Stan w ModVars AT_State (U.PVGet/PVSet).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}

M.PASSIVE = "AT_Tempo"
M.MARK = "AT_TEMPO_ATTACKED"

-- ---------------------------------------------------------------- tabela (pokretla playtestu)
M.FIRST_TURN_GAIN = R.balance.TRICKS_TEMPO_FIRST_TURN
M.GAIN = {zero = R.balance.TRICKS_TEMPO_EMPTY, some = R.balance.TRICKS_TEMPO_NONEMPTY}
-- Zrodlo wykrycia zwyklego ataku:
--   "status" (domyslnie): znacznik AT_TEMPO_ATTACKED z hooka w danych (OnAttack + SpellId; dzialalo w tescie 17:58),
--   "osiris": Lua po CastedSpell/UsingSpell ze spellem z R.basicAttacks (rejestr: zwykle_ataki; bez hooka w danych).
-- Oba sa liczone zawsze (diagnostyka !at_tempo, testy), o wyniku decyduje DETECT.
M.DETECT = "status"

-- Zwykly atak: +1 Trick (B17).
M.BASIC_PASSIVE = "AT_WeaponTrick"
M.BASIC_GAIN = R.balance.TRICKS_BASIC_ATTACK_GAIN
-- Z2: napis "Tempo +N" (dane: AT_TEMPO_TXT_0..3, TickType EndTurn). Osi.ApplyStatus: 6 s = 1 tura (Mechanics/DebuffRoll.lua SEC_PER_TURN).
M.TEXTS = {[0] = "AT_TEMPO_TXT_0", "AT_TEMPO_TXT_1", "AT_TEMPO_TXT_2", "AT_TEMPO_TXT_3"}
M.TEXT_SEC = 6.0
function M.TextFor(gain)
    gain = math.floor(tonumber(gain) or 0)
    if gain < 0 then gain = 0 end
    if gain > 3 then gain = 3 end
    return M.TEXTS[gain]
end
M.BASIC_HIT = "AT_BASIC_HIT"   -- znacznik trafienia zwyklym atakiem (dane: hak AT_WeaponTrick)

-- ---------------------------------------------------------------- funkcje czyste (testy state bez gry)
-- Zwrot Tempo. Wejscie: tricksAtEnd (Tricki na koncu poprzedniej tury), attacked (zwykly atak od poczatku poprzedniej tury),
-- firstTurn (pierwsza tura postaci w tej walce), level (poziom AT, diagnostyka).
-- Wyjscie: gain (ile dodac przed przycieciem do maksimum), reason. Kolejnosc: pierwsza tura > zwykly atak > tabela.
function M.Gain(tricksAtEnd, attacked, firstTurn, level)
    if firstTurn then return M.FIRST_TURN_GAIN, "first" end
    if attacked then return 0, "attack" end
    if (tonumber(tricksAtEnd) or 0) <= 0 then return M.GAIN.zero, "zero" end
    return M.GAIN.some, "some"
end

-- Nowa wartosc zasobu: amount + gain, nie ponad max, nie ponizej amount (gain >= 0). max nil = bez przyciecia.
function M.Clamp(amount, gain, max)
    amount = tonumber(amount) or 0
    local v = amount + math.max(0, tonumber(gain) or 0)
    if max ~= nil and v > max then v = math.max(amount, max) end
    return v
end

-- Jeden krok poczatku tury na stanie postaci (bez I/O).
-- st  = {combat, first, tricksEnd, atkOsi, inTurn, lastKey} (z ModVars),
-- now = {amount, max, level, roundKey, atkStatus}.
-- Wynik: {skip, reason, gain, newAmount, tricksEnd, tricksSrc, attacked, st = nowy stan}.
function M.Evaluate(st, now)
    st = st or {}
    -- straznik duplikatu (E11): drugi TurnStarted bez TurnEnded w tej samej rundzie (albo w nieznanej rundzie)
    if st.inTurn and st.lastKey == now.roundKey then
        return {skip = true, reason = "dup", st = st}
    end
    local tricksEnd, src = st.tricksEnd, "end"
    if tricksEnd == nil then tricksEnd, src = now.amount, "now" end   -- brak TurnEnded (wczytanie save'a, pominiete zdarzenie)
    local attacked
    if M.DETECT == "osiris" then attacked = st.atkOsi == true else attacked = now.atkStatus == true end
    local gain, reason = M.Gain(tricksEnd, attacked, st.first == true, now.level)
    local nst = {}
    for k, v in pairs(st) do nst[k] = v end
    nst.first, nst.atkOsi, nst.tricksEnd = false, false, nil
    nst.inTurn, nst.lastKey = true, now.roundKey
    return {skip = false, reason = reason, gain = gain, newAmount = M.Clamp(now.amount, gain, now.max),
            tricksEnd = tricksEnd, tricksSrc = src, attacked = attacked, st = nst}
end

-- Czy atak blokuje odzysk Tempo: tylko we wlasnej turze (inTurn ze stanu postaci).
function M.CountsAttack(inTurn) return inTurn == true end

-- Zwykly atak (B17, czyste): zwrot tylko w walce i raz na runde (lastKey = runda ostatniego zwrotu, key = biezaca).
function M.BasicRefund(inCombat, lastKey, key)
    return inCombat == true and key ~= nil and lastKey ~= key
end

-- ---------------------------------------------------------------- stan postaci (ModVars AT_State, klucze plaskie)
-- Klucz: AT_Tempo<Pole>_<uuid> (prefiks AT_ dodaje U.PVSet). Wartosci proste (liczby, napisy, bool).
local FIELDS = {"combat", "first", "tricksEnd", "atkOsi", "inTurn", "lastKey"}

local function pvKey(g, field) return "Tempo_" .. field .. "_" .. g end

-- Audyt D4: jeden odczyt / jeden zapis stanu na wywolanie (PVGetMany / PVSetMany) zamiast jednego na pole.
local function keysFor(g)
    local keys = {}
    for i, f in ipairs(FIELDS) do keys[i] = pvKey(g, f) end
    return keys
end

function M.Load(g)
    local keys = keysFor(g)
    local got, st = U.PVGetMany(keys), {}
    for i, f in ipairs(FIELDS) do st[f] = got[keys[i]] end
    return st
end

function M.Save(g, st)
    local keys, map = keysFor(g), {}
    for i, f in ipairs(FIELDS) do map[keys[i]] = st[f] end
    U.PVSetMany(keys, map)
end

function M.Clear(g) M.Save(g, {}) end

-- ---------------------------------------------------------------- rundy (pamiec; po wczytaniu save'a nieznane do nastepnej rundy)
local rounds = {}   -- combatGuid (uuid) -> runda

local function roundKey(combat)
    if combat == nil then return "?" end
    return tostring(combat) .. "#" .. tostring(rounds[combat] or "?")
end

-- VERIFY: Osi.CombatGetGuidFor(char) -> guid walki (zapytanie Osiris z parametrem wyjsciowym;
-- Gustav Act1_FOR_BottomlessWell.txt:390 CombatGetGuidFor(_Player, _CombatId)). Zapas: walka zapamietana z EnteredCombat.
local function combatOf(char, st)
    local ok, c = U.Osi("CombatGetGuidFor", char)
    if ok and c ~= nil and tostring(c) ~= "" then return U.Guid(c) end
    return st and st.combat or nil
end

-- ---------------------------------------------------------------- diagnostyka (testy live, !at_tempo)
local stats = {turns = 0, granted = 0, dup = 0, noResource = 0, atkStatus = 0, atkOsi = 0, mismatch = 0, offTurn = 0}
local last = {}     -- uuid -> ostatni wynik (kopia do testow)

function M.Stats()
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    return out
end

function M.Last(g) return last[U.Guid(g)] end

local function relevant(char)
    return char ~= nil and U.HasPassive(char, M.PASSIVE) and U.IsArrowTrickster(char)
end

-- Owacja na stojaco (Mechanics/Ladder.lua, wariant C, 2026-12-10): czy Tempo wyplacilo premie za 0 Trikow (reason "zero", gain > 0)
-- na poczatku BIEZACEJ tury postaci. Zapis w pamieci, zerowany na kazdym TurnStarted postaci AT, wiec nie ma przeterminowanych wartosci.
-- Handler TurnStarted Tempo rejestruje sie przed TurnCounter i Ladder (BootstrapServer.lua: Tempo.lua ladowany pierwszy), a Events.On
-- wola handlery w kolejnosci rejestracji: do chwili, gdy Ladder czyta PaidZero (subskrypcja TurnCounter "TurnStart"), Tempo jest rozliczone.
local zeroPaid = {}   -- uuid -> true
function M.PaidZero(char) return zeroPaid[U.Guid(char)] == true end
-- Czysta regula (testy): czy rozliczenie Tempo wyplacilo premie za 0 Trikow.
function M.IsZeroPayout(reason, gain) return reason == "zero" and (tonumber(gain) or 0) > 0 end

-- ---------------------------------------------------------------- punkty zaczepienia (inne mechaniki)
-- Szyna zdarzen logiki klasy (nie listener silnika; decyzja autora 2026-12-04, audyt E: zostaje obok Core/Events.lua).
-- Subskrypcja poczatku tury: fn(char, info), info = {before = Tricki PRZED wyplata Tempo, after, gain, reason,
--   tricksEnd = Tricki na koncu poprzedniej tury postaci (brak zapisu / pierwsza tura: = before)}.
-- Wolana po wyplacie (nie przy duplikacie). Ostatni trik (pakiet 5 build 6, D5) czyta `before`.
local subs = {}
function M.Subscribe(fn) subs[#subs + 1] = fn end

-- ---------------------------------------------------------------- dziennik do pliku (konsola SE nie zapisuje sie sama)
-- AT_TempoLog.json obok AT_TestReport.json: ostatnie 200 zdarzen Tempo. Audyt D5: tylko z diagnostyka (Log.Enabled),
-- zapis z opoznieniem (jeden na serie zdarzen, jak dziennik TurnCounter), nie synchronicznie przy kazdym.
local JFILE = "AT_TempoLog.json"
local JFLUSH_MS = 2000
local journal = {}
local jpending = false
local function flushJournal()
    jpending = false
    pcall(Ext.IO.SaveFile, JFILE, Ext.Json.Stringify({file = JFILE, entries = journal}))
end
local function J(kind, data)
    if not Log.Enabled() then return end
    data = data or {}
    data.kind = kind
    data.t = Ext.Utils.MonotonicTime()
    journal[#journal + 1] = data
    while #journal > 200 do table.remove(journal, 1) end
    if jpending then return end
    jpending = true
    if not Events.After(JFLUSH_MS, flushJournal) then flushJournal() end
end

-- Zwykly atak wykryty poza hookiem w danych (Lua: CastedSpell/UsingSpell; w przyszlosci np. Showman).
function M.MarkAttack(char, spell)
    local g = U.Guid(char)
    if g == nil then return end
    if not M.CountsAttack(U.PVGet(pvKey(g, "inTurn"), false)) then return end   -- atak poza tura (okazyjny): bez blokady
    if U.PVGet(pvKey(g, "atkOsi"), false) ~= true then
        U.PVSet(pvKey(g, "atkOsi"), true)
        stats.atkOsi = stats.atkOsi + 1
        Log.Info("tempo: zwykly atak (Osiris)", g, tostring(spell))
        J("attack_osiris", {g = g, spell = tostring(spell)})
    end
end

-- ---------------------------------------------------------------- zdarzenia
local ATTACKS = U.SetOf(R.basicAttacks)   -- rejestr: zwykle_ataki (generowany)

local function onTurnStarted(char)
    local gz = char ~= nil and U.Guid(char) or nil
    if gz ~= nil then zeroPaid[gz] = nil end
    -- postac AT bez Tempo (poz. 1-2 albo Showman z wyboru A do poz. 9): znacznik zwyklego ataku nie przechodzi dalej
    if char ~= nil and not relevant(char) and U.HasStatus(char, M.MARK) and U.IsArrowTrickster(char) then
        U.Osi("RemoveStatus", char, M.MARK)
    end
    if not relevant(char) or not U.InCombat(char) then return end
    local g = U.Guid(char)
    local st = M.Load(g)
    local combat = combatOf(char, st)
    if combat ~= nil and st.combat ~= combat then
        -- walka bez EnteredCombat w stanie (wczytany save sprzed migracji, dolaczenie do walki): pierwsza tura
        st = {combat = combat, first = true}
    end
    local amount, max = U.GetResource(char)
    if amount == nil then
        stats.noResource = stats.noResource + 1
        Log.Warn("tempo: brak zasobu na postaci", g)
        return
    end
    local atkStatus = U.HasStatus(char, M.MARK)
    local now = {amount = amount, max = max, level = U.GetClassLevel(char), roundKey = roundKey(combat), atkStatus = atkStatus}
    local res = M.Evaluate(st, now)
    stats.turns = stats.turns + 1
    if res.skip then
        stats.dup = stats.dup + 1
        Log.Warn("tempo: drugi TurnStarted bez TurnEnded (E11), pominiete", g, now.roundKey)
        J("dup", {g = g, roundKey = now.roundKey})
        return
    end
    if atkStatus then stats.atkStatus = stats.atkStatus + 1 end
    if atkStatus ~= (st.atkOsi == true) and not st.first then stats.mismatch = stats.mismatch + 1 end
    if res.newAmount ~= amount then
        U.SetResource(char, res.newAmount)
        stats.granted = stats.granted + 1
    end
    if atkStatus then U.Osi("RemoveStatus", char, M.MARK) end
    zeroPaid[g] = M.IsZeroPayout(res.reason, res.gain) or nil
    M.Save(g, res.st)
    last[g] = {gain = res.gain, reason = res.reason, before = amount, after = res.newAmount, max = max,
               tricksEnd = res.tricksEnd, tricksSrc = res.tricksSrc, first = st.first == true,
               atkStatus = atkStatus, atkOsi = st.atkOsi == true, roundKey = now.roundKey, t = Ext.Utils.MonotonicTime()}
    J("turn", {g = g, roundKey = now.roundKey, gain = res.gain, reason = res.reason, before = amount, after = res.newAmount,
               max = max, tricksEnd = res.tricksEnd, tricksSrc = res.tricksSrc, first = st.first == true,
               atkStatus = atkStatus, atkOsi = st.atkOsi == true})
    Log.Info(("tempo: %s %s +%s (%s), Tricki %s -> %s / %s, koniec poprzedniej tury %s (%s), atak status=%s osiris=%s"):format(
        g, now.roundKey, U.Num(res.gain), res.reason, U.Num(amount), U.Num(res.newAmount), tostring(max), tostring(res.tricksEnd), res.tricksSrc,
        tostring(atkStatus), tostring(st.atkOsi == true)))
    -- Z2 (decyzja autora 2026-12-05): status informacyjny "Tempo +N" na te ture (N = faktycznie zwrocone Tricki, 0-3)
    local txt = M.TextFor(res.newAmount - amount)
    if txt then U.Osi("ApplyStatus", char, txt, M.TEXT_SEC, 1, char) end
    local info = {before = amount, after = res.newAmount, gain = res.gain, reason = res.reason, tricksEnd = res.tricksEnd}
    for _, fn in ipairs(subs) do
        local ok, err = pcall(fn, char, info)
        if not ok then Log.Error("tempo: subskrybent blad:", err) end
    end
end

-- TurnStarted (character): Gustav Act1_CHA_LaezelRecruit.txt:1016
Events.On("TurnStarted", onTurnStarted)

-- TurnEnded (character): Gustav Act1_CHA_LaezelRecruit.txt:1000. Zapis Trickow na koniec tury.
M.END_REREAD_MS = 100
Events.On("TurnEnded", function(char)
    if not relevant(char) then return end
    local g = U.Guid(char)
    local amount = U.GetResource(char)
    U.PVSet(pvKey(g, "tricksEnd"), amount)
    U.PVSet(pvKey(g, "inTurn"), false)
    J("turn_end", {g = g, tricks = amount})
    -- review O1: TurnEnded Splittinga (doplaty za lancuch) idzie po tym handlerze (kolejnosc w BootstrapServer.lua);
    -- ponowny odczyt po chwili, jesli nastepna tura jeszcze sie nie zaczela.
    Events.After(M.END_REREAD_MS, function()
        if U.PVGet(pvKey(g, "inTurn"), false) == true then return end
        local again = U.GetResource(char)
        if again ~= nil and again ~= amount then
            U.PVSet(pvKey(g, "tricksEnd"), again)
            J("turn_end_reread", {g = g, tricks = again, before = amount})
        end
    end)
end)

-- EnteredCombat (character, combatGuid): Gustav Act1a_Camp.txt:1461. Pierwsza tura walki; czysci znacznik ataku
-- (zastepuje AT_Tempo_Reset / OnCombatStarted: atak z ukrycia otwierajacy walke nie zabiera Tempo, opcja A).
-- VERIFY: EnteredCombat przed pierwszym TurnStarted postaci i po CastedSpell ataku otwierajacego walke.
-- R6: TurnStarted bywa ~20 ms przed EnteredCombat; wtedy stan tej walki juz jest (pierwsza tura policzona) i nie zerujemy go.
function M.R6Keep(st, combat)
    return st ~= nil and st.combat ~= nil and st.combat == combat and (st.inTurn == true or st.lastKey ~= nil)
end

Events.On("EnteredCombat", function(char, combat)
    if not relevant(char) then return end
    local g = U.Guid(char)
    local c = U.Guid(combat)
    if M.R6Keep(M.Load(g), c) then
        J("entered_combat_after_turn", {g = g})
        return
    end
    M.Save(g, {combat = c, first = true})
    U.Osi("RemoveStatus", char, M.MARK)
    J("entered_combat", {g = g})
end)

-- LeftCombat (character, combatGuid): Gustav Act1_CHA_Chapel.txt:2158
Events.On("LeftCombat", function(char)
    if not relevant(char) then return end
    M.Clear(U.Guid(char))
    U.Osi("RemoveStatus", char, M.MARK)
end)

-- CombatRoundStarted (combatGuid, round): Gustav Act1_DEN_AttackOnDen.txt:1901
Events.On("CombatRoundStarted", function(combat, round)
    rounds[U.Guid(combat)] = tonumber(round) or round
end)

-- CombatEnded (combatGuid): Gustav Act1_CHA_Chapel.txt:1238
Events.On("CombatEnded", function(combat)
    rounds[U.Guid(combat)] = nil
end)

-- Wykrycie zwyklego ataku przez Osiris (diagnostyka; decyduje, gdy DETECT = "osiris").
-- CastedSpell (caster, spell, spellType, spellElement, storyActionID): Act1_DEN_AttackOnDen_Combat.txt:595
-- UsingSpell  (caster, spell, ...): Act1_FOR_BottomlessWell_Combat.txt:39
-- VERIFY: czy zwykly atak bronia (Projectile_MainHandAttack itd.) i atak okazyjny (Interrupt_AttackOfOpportunity: UseAttack())
-- wywoluja te zdarzenia i z jaka nazwa spella.
local function onSpell(caster, spell)
    if ATTACKS[tostring(spell)] and relevant(caster) then M.MarkAttack(caster, spell) end
end
Events.On("CastedSpell", onSpell)
Events.On("UsingSpell", onSpell)

-- Zwykly atak = +1 Trick (B17), tylko trafienie: StatusApplied AT_BASIC_HIT (obj = strzelec; czas 0, VERIFY F13 jak AT_DREQ_*).
-- StatusApplied (object, status, causee, storyActionID): Act1_CHA_Chapel.txt:2357.
-- Klucz rundy w ModVars (AT_Tempo_basicKey_<uuid>): po wczytaniu save'a runda "?" do nastepnej rundy (jeden zwrot).
local function onBasicAttack(caster, status)
    if tostring(status) ~= M.BASIC_HIT then return end
    local spell = "zwykly atak"
    if caster == nil or not U.IsArrowTrickster(caster) or not U.HasPassive(caster, M.BASIC_PASSIVE) then return end
    local g = U.Guid(caster)
    local inCombat = U.InCombat(caster)
    local key = inCombat and roundKey(combatOf(caster, M.Load(g))) or nil
    if not M.BasicRefund(inCombat, U.PVGet(pvKey(g, "basicKey"), nil), key) then return end
    local amount, max = U.GetResource(caster)
    if amount == nil then return end
    U.PVSet(pvKey(g, "basicKey"), key)
    local new = M.Clamp(amount, M.BASIC_GAIN, max)
    if new ~= amount then U.SetResource(caster, new) end
    stats.basic = (stats.basic or 0) + 1
    J("basic_attack", {g = g, spell = tostring(spell), before = amount, after = new, roundKey = key})
    Log.Info(("tempo: zwykly atak %s (%s) -> +%s Trick, %s -> %s / %s"):format(g, tostring(spell), U.Num(M.BASIC_GAIN), U.Num(amount), U.Num(new), tostring(max)))
end
Events.OnStatus("StatusApplied", M.BASIC_HIT, function(obj, status) onBasicAttack(obj, status) end)

-- Znacznik ataku poza tura postaci (atak okazyjny w turze wroga): zdjecie, odzysk Tempo zostaje (decyzja autora 2026-12-05).
-- Reset Show przez TurnCounter dzieje sie na tym samym StatusApplied (przed zdjeciem). RemoveStatus jak w onTurnStarted.
Events.OnStatus("StatusApplied", M.MARK, function(obj, status)
    if tostring(status) ~= M.MARK or not relevant(obj) or not U.InCombat(obj) then return end
    local g = U.Guid(obj)
    if g == nil or M.CountsAttack(U.PVGet(pvKey(g, "inTurn"), false)) then return end
    U.Osi("RemoveStatus", obj, M.MARK)
    stats.offTurn = stats.offTurn + 1
    J("attack_off_turn", {g = g})
    Log.Info("tempo: atak poza tura (np. okazyjny) - bez blokady odzysku", g)
end)

-- ---------------------------------------------------------------- konsola: !at_tempo
Events.Command("at_tempo", function(arg)
    local char = U.Host()
    if char == nil then return Log.Warn("tempo: brak postaci gospodarza") end
    local g = U.Guid(char)
    local amount, max = U.GetResource(char)
    Log.Info("tempo: postac", g, "AT", U.GetClassLevel(char), "pasywka", U.HasPassive(char, M.PASSIVE), "walka", U.InCombat(char),
        "Tricki", tostring(amount) .. "/" .. tostring(max), "znacznik", U.HasStatus(char, M.MARK), "DETECT", M.DETECT)
    Log.Info("tempo: stan", M.Load(g))
    Log.Info("tempo: ostatni", last[g] or "brak")
    Log.Info("tempo: liczniki", M.Stats())
end)

return M
