-- Symulacja v1.0 w atrapie offline: python -P tools/offline/run_tests.py --level 10 --exec tools/offline/sim_klasa_v1.lua
-- Moc, As w rekawie, Detonator (3 DoT-y, zwrot za zabojstwo), Uklon, Strzal teleportujacy (1. skill), Publicznosc, Kurtyna.
local U = Ext.Require("Core/Util.lua")
local Power = Ext.Require("Mechanics/Power.lua")
local Ace = Ext.Require("Mechanics/Ace.lua")
local Deto = Ext.Require("Mechanics/Detonator.lua")
local Shield = Ext.Require("Mechanics/Shield.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")

local host = WORLD.host
local hg = host:sub(-36)
local H = W_CHAR(hg)
H.combat = "c0000000-0000-0000-0000-000000000001"
for _, p in ipairs({"AT_Bow", "AT_Audience", "AT_Curtain", "AT_Tempo", "AT_Showman"}) do H.passives[p] = true end
local E = W_ADD("e0000000-0000-0000-0000-000000000001", {enemy = true, combat = H.combat})
local eg = E.g

local function calls(name, target, status)
    local n = 0
    for _, c in ipairs(OSI_CALLS) do
        if c.name == name and (target == nil or tostring(c.args[1]):find(target, 1, true)) and (status == nil or c.args[2] == status) then n = n + 1 end
    end
    return n
end
local function check(label, cond) print((cond and "PASS " or "FAIL ") .. label) end

-- 1. Moc: czysty cel -> bez Mocy; cel z moim debuffem -> AT_MOC_DMG
check("Moc: czysty cel bez Mocy", Power.Apply(host, eg, "full", "sim") == nil)
E.statuses.AT_BLEEDING_I = {turns = 2, src = hg}
check("Moc: cel z moim debuffem -> AT_MOC_DMG", Power.Apply(host, eg, "full", "sim") == "AT_MOC_DMG" and calls("ApplyStatus", eg, "AT_MOC_DMG") == 1)
check("Moc polowa -> AT_MOC_HALF_DMG", Power.Apply(host, eg, "half", "sim") == "AT_MOC_HALF_DMG")
-- debuff innego zrodla nie liczy sie jako moj
local F = W_ADD("f0000000-0000-0000-0000-000000000001", {enemy = true})
F.statuses.AT_BLEEDING_I = {turns = 2, src = "x0000000-0000-0000-0000-000000000009"}
check("Moc: debuff cudzy nie liczy sie", Power.Apply(host, F.g, "full", "sim") == nil)

-- 2. As w rekawie
check("As: zwrot przy moim debuffie", Ace.OnHit(eg, host) == true and calls("ApplyStatus", hg, "AT_ACE_REFUND") == 1)
check("As: bez zwrotu na czysty cel", Ace.OnHit(F.g, host) == false)

-- 3. Detonator: 2 DoT-y -> nie gotowy; 3 -> gotowy; cios; zwrot za zabojstwo
E.statuses.AT_POISONED_I = {turns = 2, src = hg}
E.statuses.AT_BANE_I = {turns = 2, src = hg}
Deto.Refresh(eg, host, "sim")
check("Detonator: 2 DoT-y + Niedola = nie gotowy", E.statuses.AT_DETONABLE == nil)
E.statuses.AT_BURNING_II = {turns = 2, src = hg}
Deto.Refresh(eg, host, "sim")
check("Detonator: 3 DoT-y = gotowy (AT_DETONABLE)", E.statuses.AT_DETONABLE ~= nil)
local p = Deto.OnHit(eg, host)
check("Detonator: 4 debuffy -> AT_DETO_D10_4 + Moc", p.dmg == "AT_DETO_D10_4" and p.moc == true)
check("Detonator: debuffy zdjete", E.statuses.AT_BLEEDING_I == nil and E.statuses.AT_BURNING_II == nil and E.statuses.AT_DETONABLE == nil)
DISPATCH("KilledBy", eg, host, host, 0)
check("Detonator: zabojstwo ciosem -> AT_DETO_REFUND (raz)", calls("ApplyStatus", hg, "AT_DETO_REFUND") == 1)

-- 4. Uklon: status znika po pierwszym skillu (CastedSpell skilla z grupa), nie po neutralnym
DISPATCH("TurnStarted", host)
H.statuses.AT_BOW_FREE = {turns = 1, src = hg}
DISPATCH("UsingSpell", host, "AT_UmbralStep", "", "", 0)
DISPATCH("CastedSpell", host, "AT_UmbralStep", "", "", 0)
check("Uklon: Krok w mroku nie zjada", H.statuses.AT_BOW_FREE ~= nil)
check("Strzal teleportujacy: znacznik 1. skilla po poczatku tury", H.statuses.AT_FIRST_SKILL ~= nil)
DISPATCH("UsingSpell", host, "AT_Lacerating_Bleed", "", "", 0)
DISPATCH("CastedSpell", host, "AT_Lacerating_Bleed", "", "", 0)
check("Uklon: skill zjada", H.statuses.AT_BOW_FREE == nil)
check("Strzal teleportujacy: skill zjada znacznik 1. skilla", H.statuses.AT_FIRST_SKILL == nil)
local st = TC.Get(host)
check("licznik: 1 skill w turze (Krok w mroku neutralny)", st and st.skills == 1)

-- 5. Publicznosc: zabojstwo celu z moim debuffem, raz na runde
local G = W_ADD("g0000000-0000-0000-0000-000000000001", {enemy = true, combat = H.combat})
G.statuses.AT_EXPOSED = {turns = 2, src = hg}
DISPATCH("KilledBy", G.g, host, host, 0)
local K = W_ADD("k0000000-0000-0000-0000-000000000001", {enemy = true, combat = H.combat})
K.statuses.AT_SLOWED_I = {turns = 2, src = hg}
DISPATCH("KilledBy", K.g, host, host, 0)
check("Publicznosc: jeden zwrot w rundzie", calls("ApplyStatus", hg, "AT_AUDIENCE_REFUND") == 1)

-- 6. Kurtyna: wejscie do walki -> Tarcza jak za 2 Tricki
local before = Shield.Stats().applied or 0
DISPATCH("EnteredCombat", host, "c0000000-0000-0000-0000-000000000002")
check("Kurtyna: Tarcza na start walki", (Shield.Stats().applied or 0) > before)
check("Kurtyna: limit 4 x poziom (10 -> 40)", Shield.Cap(10, true) == 40)
