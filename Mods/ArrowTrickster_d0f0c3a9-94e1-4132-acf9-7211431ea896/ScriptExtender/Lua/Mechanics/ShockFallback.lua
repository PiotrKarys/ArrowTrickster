-- OWNS: ShockFallback
-- =====================================================================================================================
-- WERSJA ZAPASOWA - DOMYSLNIE WYLACZONA.
-- Zapasowy rzut obronny Porazenia po stronie Lua. Normalnie rzut jest w danych (status AT_SHOCK_SAVE, OnApplyFunctors z
-- SavingThrow(Ability.Constitution, ST), tools/stats_src/Status_BOOST.txt); skladnia context.Source.ProficiencyBonus /
-- GetModifier(context.Source.Charisma) w statusie nie wystepuje w vanilli (VERIFY G2, docs/CHECKLISTA_TESTU_GRA.md).
-- KIEDY WLACZYC: tylko gdy test G2 w grze pokaze, ze rzut w AT_SHOCK_SAVE nie dziala (brak rzutu / brak efektu przy porazce).
-- JAK WLACZYC:   konsola SE `!at_shock fallback on` (stan trwaly w ModVars AT_State, klucz AT_shock_fallback; przez most tez dozwolone:
--                at_shock jest na bialej liscie), sprawdzenie `!at_shock fallback status`, wylaczenie `!at_shock fallback off`.
--                Po wlaczeniu Mechanics/Shock.lua M.Try wola tu M.Roll zamiast nakladac AT_SHOCK_SAVE.
-- JAK USUNAC:    gdy rzut w danych dziala: usun ten plik, wpis w BootstrapServer.lua, wykrywacz 'ShockFallback' w tools/check_mod.py
--                (OWNS_DATA), rozgalezienie "if FB.Enabled()" w Mechanics/Shock.lua i testy ST.SHOCKFB.* (Tests/Cases/ExtraCases.lua).
-- Rzut: k20 celu + mod. Kondycji celu + (biegloscia celu, jesli biegly w rzutach na Kondycje) kontra
--       ST = SHOCK_SAVE_DC_BASE + bieglosc strzelca + mod. Charyzmy strzelca. Porazka -> AT_SHOCK_FAILED (jak w danych). Zdany = brak efektu (D2).
-- Dziennik walki / napis nad glowa: brak (P7A: rzuty Lua nie wpisuja k20 do dziennika, wzorzec DebuffRoll); wynik tylko w logu [AT].
-- =====================================================================================================================
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}
M.KEY = "shock_fallback"            -- klucz stanu (U.PVGet/PVSet -> AT_shock_fallback)
M.FAILED = "AT_SHOCK_FAILED"        -- status porazki (ten sam co w danych, AT_SHOCK_SAVE)
M.DC_BASE = R.balance.SHOCK_SAVE_DC_BASE
M.CON_INDEX = 4                     -- TECH: indeks Kondycji w entity.Stats.Abilities (1=None, 2=Str, 3=Dex, 4=Con; jak U.AbilityModifier)

-- ------------------------------------------------------------------ czyste (testy state/offline)
-- ST rzutu: baza + bieglosc strzelca + mod. Charyzmy strzelca.
function M.DC(base, srcProf, srcCha)
    return (tonumber(base) or 0) + (tonumber(srcProf) or 0) + (tonumber(srcCha) or 0)
end

-- Wynik rzutu. inp = {dc, conMod, profBonus, proficient}; d20 = wynik kosci. Zwraca {d20, bonus, total, dc, saved}.
-- Rzut obronny bez automatycznego sukcesu/porazki na 20/1 (zasady 5e/BG3: tylko rzuty ataku i testy smierci).
function M.Save(inp, d20)
    local bonus = (tonumber(inp.conMod) or 0) + (inp.proficient and (tonumber(inp.profBonus) or 0) or 0)
    local total = (tonumber(d20) or 1) + bonus
    local dc = tonumber(inp.dc) or 0
    return {d20 = tonumber(d20) or 1, bonus = bonus, total = total, dc = dc, saved = total >= dc}
end

-- ------------------------------------------------------------------ stan (przelacznik)
function M.Enabled() return U.PVGet(M.KEY, false) == true end
function M.SetEnabled(on) U.PVSet(M.KEY, on and true or false) end

-- ------------------------------------------------------------------ gra
-- Czy cel jest biegly w rzutach obronnych na Kondycje. VERIFY: sciezka komponentu nie potwierdzona w SE v33; kandydaci w pcall,
-- brak odczytu = nil (liczony jak brak bieglosci, wpis w logu).
local function targetProficient(guid)
    local e = U.Entity(guid)
    if e == nil then return nil end
    -- VERIFY: entity.Stats.SavingThrowProficiencies[idx] / entity.SavingThrowProficiencies (nazwa pola hipotetyczna)
    local ok, v = pcall(function()
        local st = e.Stats and e.Stats.SavingThrowProficiencies or e.SavingThrowProficiencies
        if st == nil then return nil end
        return st[M.CON_INDEX]
    end)
    if ok and v ~= nil then return v == true or v == 1 end
    return nil
end

-- Premia z bieglosci celu. VERIFY: entity.Stats.ProficiencyBonus (liczba); zapas: wg poziomu postaci (U.ProficiencyBonus), potwory bez klas = 2.
local function targetProfBonus(guid)
    local e = U.Entity(guid)
    if e ~= nil then
        local ok, v = pcall(function() return e.Stats and e.Stats.ProficiencyBonus end)
        if ok and tonumber(v) then return tonumber(v) end
    end
    local lvl = U.CharacterLevel(guid)
    return U.ProficiencyBonus(lvl > 0 and lvl or 1)
end

-- Zbiera wejscie rzutu z encji. Zwraca {dc, conMod, profBonus, proficient} i opis notatek (brakujace odczyty).
function M.Gather(src, target)
    local notes = {}
    local srcCha = U.AbilityModifier(src, "Charisma")
    if srcCha == nil then srcCha = 0; notes[#notes + 1] = "brak Cha strzelca" end
    local srcLvl = U.CharacterLevel(src)
    local srcProf = U.ProficiencyBonus(srcLvl > 0 and srcLvl or 1)
    local conMod = U.AbilityModifier(target, "Constitution")
    if conMod == nil then conMod = 0; notes[#notes + 1] = "brak Kon celu" end
    local prof = targetProficient(target)
    if prof == nil then notes[#notes + 1] = "bieglosc celu nieznana (jak brak)" end
    return {dc = M.DC(M.DC_BASE, srcProf, srcCha), conMod = conMod, profBonus = targetProfBonus(target), proficient = prof == true,
            srcProf = srcProf, srcCha = srcCha}, notes
end

local rngOverride = nil   -- funkcja rng(lo, hi); tylko testy (M.SetRng), zawsze zdejmowac (M.SetRng(nil))
function M.SetRng(fn) rngOverride = fn end

-- PUBLICZNE (wola Mechanics/Shock.lua M.Try przy wlaczonej wersji zapasowej): rzut celu; porazka -> AT_SHOCK_FAILED ze zrodlem = strzelec.
-- opts (testy): {inputs = {...}, d20 = n}. Zwraca wynik M.Save + pole applied (czy nalozono AT_SHOCK_FAILED).
function M.Roll(src, target, opts)
    opts = opts or {}
    local inp, notes = opts.inputs, {}
    if inp == nil then inp, notes = M.Gather(src, target) end
    local d20 = opts.d20
    if d20 == nil then
        -- VERIFY: Ext.Math.Random(lo, hi) = calkowita z [lo, hi] (jak Mechanics/DebuffRoll.lua)
        d20 = rngOverride and rngOverride(1, 20) or Ext.Math.Random(1, 20)
    end
    local res = M.Save(inp, d20)
    res.applied = false
    if not res.saved then
        -- Osi.ApplyStatus(obj, status, durationSec, force, source): jak Mechanics/Shock.lua; czas 0 = same OnApplyFunctors
        U.Osi("ApplyStatus", target, M.FAILED, 0, 1, src)
        res.applied = true
    end
    Log.Info("shock (zapas Lua): rzut Kon k20", res.d20, "+", res.bonus, "=", res.total, "vs ST", res.dc,
        res.saved and "ZDANY" or "OBLANY -> AT_SHOCK_FAILED", #notes > 0 and table.concat(notes, ", ") or "")
    return res
end

-- !at_shock fallback on|off|status  (wolane z Mechanics/Shock.lua; komenda at_shock jest na bialej liscie mostu)
function M.Command(arg)
    if arg == "on" then M.SetEnabled(true) elseif arg == "off" then M.SetEnabled(false) end
    Log.Info("shock (zapas Lua): rzut obronny po stronie Lua", M.Enabled() and "WLACZONY (AT_SHOCK_SAVE pomijany)" or "wylaczony (rzut w danych, AT_SHOCK_SAVE)")
end

return M
