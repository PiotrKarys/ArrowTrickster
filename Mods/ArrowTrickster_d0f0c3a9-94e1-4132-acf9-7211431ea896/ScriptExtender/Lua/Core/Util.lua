-- Wspolne funkcje. Zero wywolan Osi.* przy ladowaniu pliku (tylko wewnatrz funkcji).
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local R = Ext.Require("Core/Registry.lua")
local U = {}

-- ---------------------------------------------------------------- ogolne
function U.Truthy(v)
    return v == true or v == 1
end

-- Wywolanie Osi.* w pcall: zwraca ok, wynik(i). Brak funkcji = ok=false.
function U.Osi(name, ...)
    local fn = Osi[name]
    if fn == nil then return false, "brak Osi." .. name end
    return pcall(fn, ...)
end

-- Osiris podaje GUID jako "<Nazwa>_<uuid>" albo sam uuid; zwraca sam uuid (porownania). Jak T.Guid w Tests/TestRunner.lua.
-- Liczba do logu bez ryzyka: string.format("%d") rzuca blad dla liczby bez reprezentacji calkowitej (pula Trikow i temp HP to floaty,
-- blad z gry 2026-12-11: Tempo.lua "number has no integer representation"). Calkowita -> bez czesci ulamkowej, inna -> max 2 miejsca.
function U.Num(n)
    n = tonumber(n)
    if n == nil then return "?" end
    if n ~= n or n == math.huge or n == -math.huge then return tostring(n) end
    if n == math.floor(n) then return ("%d"):format(n) end
    local s = ("%.2f"):format(n):gsub("0+$", ""):gsub("%.$", "")
    return s
end

function U.Guid(s)
    if s == nil then return nil end
    s = tostring(s)
    return s:match("(%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x)$") or s
end

function U.Entity(guid)
    if guid == nil then return nil end
    local ok, e = pcall(Ext.Entity.Get, guid)
    if ok then return e end
    return nil
end

function U.Host()
    local ok, g = U.Osi("GetHostCharacter")
    if ok then return g end
    return nil
end

-- ---------------------------------------------------------------- nazwy AT_
-- Statusy i pasywki: ^AT_. Spelle: w danych moda kazdy spell ma nazwe AT_<Skill>[_<Wariant>]
-- (bez prefiksu typu Projectile_/Target_ jak w vanilli), np. AT_Lacerating_Bleed, AT_Split_Hop, AT_Echo_Return.
function U.IsATName(name)
    return type(name) == "string" and name:sub(1, 3) == "AT_"
end

-- Koszt skilla w Trikach z rejestru (Core/Registry.lua): wariant z wlasnym kosztem (R.variantTricks, rejestr koszt_wariantow:
-- Rozdanie z Porazeniem, Deszcz sztuczek z Porazeniem) albo koszt skilla/kontenera, do ktorego nalezy wariant. Nieznany = 0.
function U.TricksCost(name)
    name = tostring(name)
    local own = (R.variantTricks or {})[name]
    if own ~= nil then return own end
    local sp = (R.spells or {})[name]
    if sp then return sp.koszt_trikow or 0 end
    for _, parent in pairs(R.spells or {}) do
        for _, v in ipairs(parent.warianty or {}) do
            if v == name then return parent.koszt_trikow or 0 end
        end
    end
    return 0
end

-- ---------------------------------------------------------------- klasa
-- VERIFY: komponent Classes: entity.Classes.Classes = lista {ClassUUID, SubClassUUID, Level}
function U.GetClassLevel(guid)
    local e = U.Entity(guid)
    if e == nil or e.Classes == nil or e.Classes.Classes == nil then return 0 end
    for _, cls in pairs(e.Classes.Classes) do
        if tostring(cls.ClassUUID) == C.CLASS_UUID then
            return cls.Level or 0
        end
    end
    return 0
end

-- Poziom postaci = suma poziomow klas (multiklasa). Ten sam komponent co U.GetClassLevel.
function U.CharacterLevel(guid)
    local e = U.Entity(guid)
    if e == nil or e.Classes == nil or e.Classes.Classes == nil then return 0 end
    local n = 0
    for _, cls in pairs(e.Classes.Classes) do n = n + (tonumber(cls.Level) or 0) end
    return n
end

-- Premia z bieglosci wg poziomu postaci (5e/BG3: 1-4 = 2, 5-8 = 3, 9-12 = 4, 13-16 = 5, 17-20 = 6).
function U.ProficiencyBonus(level)
    local l = math.max(1, tonumber(level) or 1)
    return 2 + math.floor((l - 1) / 4)
end

-- Audyt D6: wynik w pamieci (StatusApplied/zasoby pytaja o to bardzo czesto). Zapis tylko, gdy encja istnieje (brak encji
-- przy ladowaniu nie utrwala "nie AT"). Czyszczenie: Mechanics/TurnCounter.lua (wczytanie, kreator, awans, respec).
local atCache = {}
function U.IsArrowTrickster(guid)
    local g = U.Guid(guid)
    if g == nil then return false end
    local v = atCache[g]
    if v ~= nil then return v end
    v = U.GetClassLevel(guid) > 0
    if U.Entity(guid) ~= nil then atCache[g] = v end
    return v
end
function U.ForgetAT(guid) atCache[U.Guid(guid) or ""] = nil end
function U.ClearATCache() atCache = {} end

-- Postacie gracza (druzyna). VERIFY: Osi.DB_Players:Get(nil) zwraca liste krotek {guid}
function U.PartyMembers()
    local out = {}
    local ok, rows = pcall(function() return Osi.DB_Players:Get(nil) end)
    if ok and type(rows) == "table" then
        for _, r in pairs(rows) do out[#out + 1] = r[1] end
    end
    if #out == 0 then
        local h = U.Host()
        if h then out[1] = h end
    end
    return out
end

-- ---------------------------------------------------------------- zasob AT_Tricks (po UUID)
-- VERIFY: entity.ActionResources.Resources[<uuid zasobu>] = lista {Amount, MaxAmount, ResourceUUID, ...}
local function resourceEntry(guid, uuid)
    uuid = uuid or C.RESOURCE_UUID
    local e = U.Entity(guid)
    if e == nil or e.ActionResources == nil or e.ActionResources.Resources == nil then return nil, e end
    local list = e.ActionResources.Resources[uuid]
    if list == nil then
        for k, v in pairs(e.ActionResources.Resources) do
            if tostring(k) == uuid then list = v break end
        end
    end
    if list == nil then return nil, e end
    return list[1] or list, e
end

-- zwraca amount, max (nil, nil = postac nie ma zasobu). uuid domyslnie AT_Tricks.
function U.GetResource(guid, uuid)
    local r = resourceEntry(guid, uuid)
    if r == nil then return nil, nil end
    return r.Amount, r.MaxAmount
end

function U.SetResource(guid, amount, uuid)
    local r, e = resourceEntry(guid, uuid)
    if r == nil then return false end
    r.Amount = amount
    -- VERIFY: replikacja komponentu do klienta (pasek zasobu)
    pcall(function() e:Replicate("ActionResources") end)
    return true
end

-- ---------------------------------------------------------------- staty postaci
-- VERIFY: entity.Stats.Abilities indeksowane jak w BG3SE (1=None, 2=Str, 3=Dex, 4=Con, 5=Int, 6=Wis, 7=Cha)
function U.AbilityModifier(guid, ability)
    local idx = ({Strength = 2, Dexterity = 3, Constitution = 4, Intelligence = 5, Wisdom = 6, Charisma = 7})[ability]
    local e = U.Entity(guid)
    if e and e.Stats and e.Stats.Abilities and idx then
        local score = e.Stats.Abilities[idx]
        if score then return math.floor((score - 10) / 2) end
    end
    return nil
end

-- VERIFY: entity.Health.Hp / .MaxHp / .TemporaryHp
function U.HP(guid)
    local e = U.Entity(guid)
    if e and e.Health then return e.Health.Hp, e.Health.MaxHp, e.Health.TemporaryHp end
    return nil
end

-- ---------------------------------------------------------------- stan gry
function U.InCombat(guid)
    local ok, v = U.Osi("IsInCombat", guid)
    return ok and U.Truthy(v)
end

-- VERIFY: Osi.IsInDialog / Osi.SpeakerIsInDialog nie potwierdzone; brak obu = false + WARN w logu
function U.InDialog(guid)
    for _, fn in ipairs({"IsInDialog", "SpeakerIsInDialog"}) do
        local ok, v = U.Osi(fn, guid)
        if ok then return U.Truthy(v) end
    end
    Log.Warn("nie da sie sprawdzic dialogu (brak Osi.IsInDialog/SpeakerIsInDialog)")
    return false
end

-- ---------------------------------------------------------------- pasywki / spelle / statusy
-- Osi.HasPassive(char, passive) 1/0 (GustavDev, Goals: HasPassive(_Character,"...",1)); Osi.AddPassive / RemovePassive(char, passive)
-- (Goals: AddPassive(_Player,"..."), RemovePassive(_Face,"...")). VERIFY: zwrot 1/0 w Lua
function U.HasPassive(guid, name)
    local ok, v = U.Osi("HasPassive", guid, name)
    return ok and U.Truthy(v)
end

-- VERIFY: Osi.HasSpell(char, spell) (1/0)
function U.HasSpell(guid, name)
    local ok, v = U.Osi("HasSpell", guid, name)
    return ok and U.Truthy(v)
end

-- Osi.HasActiveStatus(obj, status) (Gustav Act1_CHA_Chapel: HasActiveStatus(.., "CRIME_DISTRACTED", 0));
-- Osi.RemoveStatus(obj, status[, cause]) (Gustav Act1_CAMP_GoblinHuntCelebration.txt:1266). VERIFY: zwrot 1/0 w Lua
function U.HasStatus(guid, name)
    local ok, v = U.Osi("HasActiveStatus", guid, name)
    return ok and U.Truthy(v)
end

-- Lista pasywek AT_ postaci. VERIFY: entity.PassiveContainer.Passives = lista encji z komponentem Passive.PassiveId
function U.ListATPassives(guid)
    local out, e = {}, U.Entity(guid)
    if e and e.PassiveContainer and e.PassiveContainer.Passives then
        for _, p in pairs(e.PassiveContainer.Passives) do
            local id = p.Passive and p.Passive.PassiveId
            if U.IsATName(id) then out[id] = true end
        end
        return out, true
    end
    return out, false
end

-- Lista spelli AT_ postaci. VERIFY: entity.SpellBook.Spells[i].Id.Prototype
function U.ListATSpells(guid)
    local out, e = {}, U.Entity(guid)
    if e and e.SpellBook and e.SpellBook.Spells then
        for _, s in pairs(e.SpellBook.Spells) do
            local id = s.Id and s.Id.Prototype
            if U.IsATName(id) then out[id] = true end
        end
        return out, true
    end
    return out, false
end

-- Statusy AT_ na encji. VERIFY: entity.StatusContainer.Statuses = mapa {uchwyt encji statusu -> nazwa}
function U.ListATStatuses(guid)
    local out, e = {}, U.Entity(guid)
    if e and e.StatusContainer and e.StatusContainer.Statuses then
        for _, name in pairs(e.StatusContainer.Statuses) do
            if U.IsATName(name) then out[name] = true end
        end
        return out, true
    end
    return out, false
end

-- Zrodlo statusu (guid sprawcy) albo nil, gdy nie da sie odczytac.
-- VERIFY: esv status: entity.ServerCharacter.StatusManager.Statuses[i].StatusId / .Cause (EntityHandle) / .CauseGUID
-- Licznik (review S11): status znaleziony, ale bez czytelnego sprawcy / blad odczytu. Duzy "unknown" = "moj debuff" nie rozroznia
-- strzelcow (nazwy pol SE inne niz zakladane). Wypisuje !at_moc.
local sourceStats = {found = 0, unknown = 0, errors = 0}
function U.StatusSourceStats() return {found = sourceStats.found, unknown = sourceStats.unknown, errors = sourceStats.errors} end

function U.StatusSource(guid, status)
    local e = U.Entity(guid)
    local ok, res, seen = pcall(function()
        for _, s in pairs(e.ServerCharacter.StatusManager.Statuses) do
            if s.StatusId == status then
                if s.CauseGUID then return tostring(s.CauseGUID), true end
                if s.Cause and s.Cause.Uuid then return s.Cause.Uuid.EntityUuid, true end
                return nil, true
            end
        end
        return nil, false
    end)
    if not ok then
        sourceStats.errors = sourceStats.errors + 1
        return nil
    end
    if seen then
        if res == nil then sourceStats.unknown = sourceStats.unknown + 1 else sourceStats.found = sourceStats.found + 1 end
    end
    return res
end

-- ---------------------------------------------------------------- stan w save'ie: ModVars
-- BG3SE v33 loguje "PersistentVars is deprecated; consider using ModVars/UserVars instead" (DLL).
-- Jedna zmienna moda AT_State (tabela klucz -> wartosc, klucze z prefiksem AT_), zapisywana w save'ie.
-- Rejestracja przy ladowaniu pliku (API Ext.*, nie Osi.*). Odczyt/zapis dopiero po wczytaniu sesji.
-- VERIFY: Ext.Vars.RegisterModVariable(modUuid, nazwa, opcje); opcje z DLL v33: Server, Client,
-- WriteableOnServer, WriteableOnClient, Persistent, SyncToClient, SyncToServer, SyncOnWrite, SyncOnTick, DontCache.
-- VERIFY: Ext.Vars.GetModVariables(modUuid)[nazwa]; zmiana zagniezdzonej tabeli wymaga ponownego przypisania.
local MODVAR = "AT_State"
local modVarOk = pcall(Ext.Vars.RegisterModVariable, C.MOD_UUID, MODVAR, {
    Server = true, Client = false, WriteableOnServer = true, WriteableOnClient = false,
    Persistent = true, SyncToClient = false, SyncToServer = false,
})
if not modVarOk then Log.Warn("Ext.Vars.RegisterModVariable nieudane: stan tylko w pamieci (do wyjscia z gry)") end

local memState = {}   -- zapas, gdy ModVars niedostepne

local function readState()
    if modVarOk then
        local ok, vars = pcall(Ext.Vars.GetModVariables, C.MOD_UUID)
        if ok and vars then
            local st = vars[MODVAR]
            if type(st) == "table" then return st end
            return {}
        end
    end
    return memState
end

local function writeState(st)
    if modVarOk then
        local ok, vars = pcall(Ext.Vars.GetModVariables, C.MOD_UUID)
        if ok and vars then
            vars[MODVAR] = st
            return true
        end
    end
    memState = st
    return false
end

-- Kopia stanu jako zwykla tabela (wartosci proste: liczby, napisy, bool).
local function copyState()
    local out = {}
    for k, v in pairs(readState()) do out[k] = v end
    return out
end

function U.PVGet(key, default)
    local v = readState()[C.PV_PREFIX .. key]
    if v == nil then return default end
    return v
end

function U.PVSet(key, value)
    local st = copyState()
    st[C.PV_PREFIX .. key] = value
    writeState(st)
end

-- Odczyt wielu kluczy jednym odczytem stanu (audyt D4). keys: lista kluczy bez prefiksu. Wynik: mapa klucz -> wartosc.
function U.PVGetMany(keys)
    local st, out = readState(), {}
    for _, k in ipairs(keys) do out[k] = st[C.PV_PREFIX .. k] end
    return out
end

-- Wiele kluczy naraz (jedna kopia stanu zamiast jednej na klucz). map: klucz bez prefiksu -> wartosc (nil = usun).
-- keys: lista kluczy (pozwala zapisac nil, ktorego pairs() nie widzi).
function U.PVSetMany(keys, map)
    local st = copyState()
    for _, k in ipairs(keys) do st[C.PV_PREFIX .. k] = map[k] end
    writeState(st)
end

-- ---------------------------------------------------------------- tabele
function U.SetOf(list)
    local s = {}
    for _, v in ipairs(list or {}) do s[v] = true end
    return s
end

function U.SortedKeys(t)
    local out = {}
    for k in pairs(t) do out[#out + 1] = k end
    table.sort(out)
    return out
end

function U.NormCosts(s)
    local parts = {}
    for p in tostring(s or ""):gmatch("[^;]+") do
        p = p:gsub("^%s+", ""):gsub("%s+$", "")
        if p ~= "" then parts[#parts + 1] = p end
    end
    table.sort(parts)
    return table.concat(parts, ";")
end

-- ---------------------------------------------------------------- walka i przestrzen (runner testow)
-- Wzorce Osiris: UnpackedData\Gustav\Mods\<mod>\Story\RawFiles\Goals\*.txt (plik:linia przy funkcji).
-- Osi.GetPosition(obj) -> x, y, z (Gustav Act1a_Camp.txt:1729)
function U.Position(guid)
    local ok, x, y, z = U.Osi("GetPosition", guid)
    if ok and x ~= nil then return x, y, z end
    return nil
end

-- Czy obiekt d lezy w prostokacie wzdluz linii a -> b (plaszczyzna XZ): odleglosc od osi <= halfW, rzut na os w [from, to] m.
-- nil = brak pozycji. Uzywane przez testy strefy Square (Przebijajacy strzal).
function U.InZoneLine(a, b, d, halfW, from, to)
    local ax, _, az = U.Position(a)
    local bx, _, bz = U.Position(b)
    local dx, _, dz = U.Position(d)
    if not (ax and bx and dx) then return nil end
    local ux, uz = bx - ax, bz - az
    local len = math.sqrt(ux * ux + uz * uz)
    if len < 0.01 then return nil end
    ux, uz = ux / len, uz / len
    local px, pz = dx - ax, dz - az
    local along = px * ux + pz * uz
    local perp = math.abs(px * uz - pz * ux)
    return perp <= halfW and along >= from and along <= to
end

-- Osi.GetDistanceTo(a, b) -> dystans (Gustav Act1a_FOR_Courier.txt:58); zapas: z pozycji
function U.Distance(a, b)
    local ok, d = U.Osi("GetDistanceTo", a, b)
    if ok and type(d) == "number" then return d end
    local ax, ay, az = U.Position(a)
    local bx, by, bz = U.Position(b)
    if ax and bx then return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2 + (az - bz) ^ 2) end
    return nil
end

-- Osi.IsEnemy(a, b) 1/0 (Gustav Act1_CHA_LaezelRecruit.txt:2474). nil = nie da sie sprawdzic
function U.IsEnemy(a, b)
    local ok, v = U.Osi("IsEnemy", a, b)
    if ok and v ~= nil then return U.Truthy(v) end
    return nil
end

-- Czy trwa tura postaci w walce. VERIFY: entity.TurnBased.IsActiveCombatTurn (nazwa pola z DLL v33). nil = nieczytelne
function U.IsMyTurn(guid)
    local e = U.Entity(guid)
    local ok, v = pcall(function() return e.TurnBased.IsActiveCombatTurn end)
    if ok and v ~= nil then return v == true end
    return nil
end

-- KP. VERIFY: entity.Armor.ArmorClass (komponent Armor); zapas entity.Stats.ArmorClass (raport 21:59: pusty).
-- Zwraca kp, zrodlo albo nil.
function U.ArmorClass(guid)
    local e = U.Entity(guid)
    if e == nil then return nil end
    -- U1 (2026-12-03): Armor.ArmorClass / Stats.ArmorClass w grze nil. VERIFY: ResistancesComponent.AC (BG3SE)
    for _, path in ipairs({{"Armor", "ArmorClass"}, {"Resistances", "AC"}, {"Stats", "ArmorClass"}}) do
        local ok, v = pcall(function() return e[path[1]][path[2]] end)
        if ok and type(v) == "number" then return v, path[1] .. "." .. path[2] end
    end
    return nil
end

-- Liczba boostow danego typu na encji (np. "AC"). nil = nieczytelne.
-- VERIFY: entity.BoostsContainer.Boosts = lista/mapa {Type, Boosts = {encje boostow}} (nazwy z DLL v33)
function U.BoostCount(guid, boostType)
    local e = U.Entity(guid)
    local ok, n = pcall(function()
        local cnt = 0
        for k, v in pairs(e.BoostsContainer.Boosts) do
            local t = type(v) == "table" or type(v) == "userdata"
            local ty = (t and v.Type ~= nil) and tostring(v.Type) or tostring(k)
            if ty == boostType then
                local list = (t and v.Boosts) or v
                for _ in pairs(list) do cnt = cnt + 1 end
            end
        end
        return cnt
    end)
    if ok then return n end
    return nil
end

-- Zrzut obiektu SE do tekstu (diagnostyka pol). VERIFY: Ext.DumpExport(obj) -> napis JSON; zapas Ext.Json.Stringify
function U.Dump(obj, maxLen)
    local s
    local ok, v = pcall(Ext.DumpExport, obj)
    if ok and type(v) == "string" then s = v
    else
        local ok2, v2 = pcall(Ext.Json.Stringify, obj, {IterateUserdata = true, StringifyInternalTypes = true, Beautify = false})
        s = ok2 and tostring(v2) or ("brak zrzutu: " .. tostring(v) .. " / " .. tostring(v2))
    end
    maxLen = maxLen or 1500
    if #s > maxLen then s = s:sub(1, maxLen) .. "..." end
    return s
end

-- Nazwy komponentow encji. VERIFY: entity:GetAllComponentNames(false)
function U.ComponentNames(guid)
    local e = U.Entity(guid)
    local ok, names = pcall(function() return e:GetAllComponentNames(false) end)
    if ok and type(names) == "table" then
        local out = {}
        for k, v in pairs(names) do out[#out + 1] = type(k) == "string" and k or tostring(v) end
        table.sort(out)
        return out
    end
    return nil
end

-- Cooldown spella w spellbooku postaci: typ i wartosc albo nil.
-- VERIFY: entity.SpellBookCooldowns.Cooldowns[i] = {SpellId = {Prototype}, CooldownType, Cooldown}
function U.SpellCooldown(guid, spell)
    local e = U.Entity(guid)
    local ok, ty, val = pcall(function()
        for _, c in pairs(e.SpellBookCooldowns.Cooldowns) do
            if c.SpellId and c.SpellId.Prototype == spell then return tostring(c.CooldownType), c.Cooldown end
        end
        return nil
    end)
    if ok then return ty, val end
    return nil
end

return U
