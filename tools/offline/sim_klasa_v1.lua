-- Symulacja v1.0 w atrapie offline: python -P tools/offline/run_tests.py --level 10 --exec tools/offline/sim_klasa_v1.lua
-- Moc, As w rekawie, Detonator (3 DoT-y, zwrot za zabojstwo), Uklon, Publicznosc, Kurtyna.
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
for _, p in ipairs({"AT_Bow", "AT_Audience", "AT_Tempo", "AT_Showman"}) do H.passives[p] = true end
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
-- 2026-12-04 (bez rang, zad. 2): "moj debuff" bez sprawdzania zrodla -> debuff AT_ innego zrodla tez sie liczy
local F = W_ADD("f0000000-0000-0000-0000-000000000001", {enemy = true})
F.statuses.AT_BLEEDING_I = {turns = 2, src = "x0000000-0000-0000-0000-000000000009"}
check("Moc: debuff AT_ innego zrodla tez sie liczy", Power.Apply(host, F.g, "full", "sim") == "AT_MOC_DMG")
local C0 = W_ADD("f0000000-0000-0000-0000-000000000002", {enemy = true})

-- 2. As w rekawie
check("As: zwrot przy moim debuffie", Ace.OnHit(eg, host) == true and calls("ApplyStatus", hg, "AT_ACE_REFUND") == 1)
check("As: bez zwrotu na czysty cel", Ace.OnHit(C0.g, host) == false)

-- 3. Detonator: 3 rozne rodziny z 4 (Krwawienie, Zatrucie, Rozzarzenie, Zguba; Z4 2026-12-05) -> gotowy; cios; zwrot za zabojstwo
E.statuses.AT_POISONED_I = {turns = 2, src = hg}
Deto.Refresh(eg, host, "sim")
check("Detonator: 2 rodziny (Krwawienie + Zatrucie) = nie gotowy", E.statuses.AT_DETONABLE == nil)
E.statuses.AT_BANE_I = {turns = 2, src = hg}
Deto.Refresh(eg, host, "sim")
-- pakiet 2 (decyzja autora 2026-12-11): Zguba nie liczy sie do progu Prestizu (wczesniej Z4 2026-12-05: liczyla sie)
check("Detonator: 2 DoT-y + Niedola = nie gotowy (Zguba poza progiem, pakiet 2)", E.statuses.AT_DETONABLE == nil)
E.statuses.AT_BURNING_II = {turns = 2, src = hg}
Deto.Refresh(eg, host, "sim")
check("Detonator: 3 DoT-y + Niedola = gotowy (AT_DETONABLE)", E.statuses.AT_DETONABLE ~= nil)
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
DISPATCH("UsingSpell", host, "AT_Lacerating_Bleed", "", "", 0)
DISPATCH("CastedSpell", host, "AT_Lacerating_Bleed", "", "", 0)
check("Uklon: skill zjada", H.statuses.AT_BOW_FREE == nil)
local st = TC.Get(host)
check("licznik: 1 skill w turze (Krok w mroku neutralny)", st and st.skills == 1)

-- 5. Publicznosc: zabojstwo celu z moim debuffem, raz na runde
local G = W_ADD("g0000000-0000-0000-0000-000000000001", {enemy = true, combat = H.combat})
G.statuses.AT_BANE_I = {turns = 2, src = hg}
DISPATCH("KilledBy", G.g, host, host, 0)
local K = W_ADD("k0000000-0000-0000-0000-000000000001", {enemy = true, combat = H.combat})
K.statuses.AT_BLEEDING_I = {turns = 2, src = hg}
DISPATCH("KilledBy", K.g, host, host, 0)
check("Publicznosc: jeden zwrot w rundzie", calls("ApplyStatus", hg, "AT_AUDIENCE_REFUND") == 1)

-- 6. Kurtyna (aktywna zdolnosc, 2026-12-10): wejscie do walki NIE daje Tarczy; AT_CURTAIN_EV daje PW poza limitem Tarczy
local before = Shield.Stats().applied or 0
DISPATCH("EnteredCombat", host, "c0000000-0000-0000-0000-000000000002")
check("Kurtyna: brak automatu na starcie walki", (Shield.Stats().applied or 0) == before and (Shield.Stats().curtain or 0) == 0)
check("Kurtyna: limit Tarczy zostaje 3 x poziom (10 -> 30)", Shield.Cap(10) == 30 and Shield.CurtainAmount(10) == 20)

-- 7. Decyzje autora z audytu 2026-12-02
-- A2 Wielki final: dopłaty 0,0,0,1,4,8,8
local fin = {}
for u = 0, 6 do fin[#fin + 1] = TC.QuickCost(u, {finale = true, finaleAt = 0}) end
check("A2 Wielki final: dopłaty 0,0,0,1,4,8,8 (jest " .. table.concat(fin, ",") .. ")", table.concat(fin, ",") == "0,0,0,1,4,8,8")

-- A4 Uklon bez Detonatora
local Bow = Ext.Require("Mechanics/Bow.lua")
check("A4 Uklon: Detonator go nie zjada (Consumes=false)", Bow.Consumes(TC.Classify("AT_Detonator")) == false)
check("A4 Uklon: Lacerating_Bleed zjada (Consumes=true)", Bow.Consumes(TC.Classify("AT_Lacerating_Bleed")) == true)
DISPATCH("TurnStarted", host)
H.statuses.AT_BOW_FREE = {turns = 1, src = hg}
DISPATCH("UsingSpell", host, "AT_Detonator", "", "", 0)
DISPATCH("CastedSpell", host, "AT_Detonator", "", "", 0)
check("A4 Uklon: po Detonatorze AT_BOW_FREE zostaje", H.statuses.AT_BOW_FREE ~= nil)
DISPATCH("UsingSpell", host, "AT_Lacerating_Bleed", "", "", 0)
DISPATCH("CastedSpell", host, "AT_Lacerating_Bleed", "", "", 0)
check("A4 Uklon: po skillu Lacerating AT_BOW_FREE znika", H.statuses.AT_BOW_FREE == nil)

-- Wyrocznia kosztu (Tests/Watch.lua)
local Wt = Ext.Require("Tests/Watch.lua")
local ev = Wt.Expected("AT_Volley_BloodMist", Wt.CostOf("AT_Volley_BloodMist"), {quick = true, quickCost = 4, bow = true})
-- Z1 (decyzja autora 2026-12-05): Uklon wygrywa z Szybkimi sztuczkami - 0 Trickow i 0 akcji (AT_QUICK_BOW_N = 0)
check("Wyrocznia: Salwa + Uklon + Szybkie(4) = 0 trikow, 0 AP (Z1; jest " .. tostring(ev.tricks) .. "/" .. tostring(ev.ap) .. ")", ev.tricks == 0 and ev.ap == 0)
local ed = Wt.Expected("AT_Detonator", Wt.CostOf("AT_Detonator"), {bow = true})
check("Wyrocznia: Detonator z Uklonem = 3 triki (jest " .. tostring(ed.tricks) .. ")", ed.tricks == 3)

-- Salwa: 1. strzala = obrazenia broni (2026-12-06, balans.json DMG_VOLLEY_FIRST); 2. i 3. w Mechanics/Volley.lua (DMG_VOLLEY_FOLLOWUP)
local R = Ext.Require("Core/Registry.lua")
local vs = Ext.Stats.Get("AT_Volley_BloodMist")
local ss = vs and tostring(vs.SpellSuccess or "") or ""
check("Salwa: SpellSuccess ma DealDamage(DMG_VOLLEY_FIRST)", ss:find("DealDamage(" .. R.balance.DMG_VOLLEY_FIRST, 1, true) ~= nil)
check("A6 Salwa: SpellSuccess bez DexterityModifier", ss ~= "" and ss:find("DexterityModifier", 1, true) == nil)

-- A10 bez sredniego pancerza
local PD = Ext.Require("Core/ProgressionData.lua")
check("A10: poz. 2 bez MediumArmor w boosts", tostring(PD.levels[2].boosts):find("MediumArmor", 1, true) == nil)
