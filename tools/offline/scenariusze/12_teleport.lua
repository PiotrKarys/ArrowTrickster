-- Teleportujacy strzal (AT_Teleporting, pakiet C, decyzje autora 2026-12-10): akcja + COST_TELEPORTING Trikow, raz na walke (cooldown w danych),
-- grupa Showmana TELEPORT, doplata Szybkich sztuczek jak dla kazdego skilla za akcje. Przeniesienie, rzut wroga i wskrzeszenie robia dane
-- i Lua (Mechanics/Teleporting.lua; testy state), scenariusz pilnuje tylko kosztow i zwrotow w turze.
-- Spell jest nieprzyznany w progresji (poziom do decyzji autora): scenariusz nadaje go postaci recznie.
-- poziom: 12
local S = dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local B = R.balance
local Q = B.QUICK_COSTS
S.setup({tricks = 40, max = 40, passives_on = {"AT_Tempo", "AT_Showman"}})
local E = S.enemy("Wilk", {})
S.turn_start()
S.expect("koszt = COST_TELEPORTING", S.cost("AT_Teleporting") == B.COST_TELEPORTING, S.cost("AT_Teleporting"))
S.expect("Szybkie: koszt + Q[1]", S.cost("AT_Teleporting", {quick = true}) == B.COST_TELEPORTING + Q[1], S.cost("AT_Teleporting", {quick = true}))
local before = S.tricks()
S.use("AT_Teleporting", E, {label = "Teleportujacy strzal na wroga"})
S.expect("pula spadla o COST_TELEPORTING (bez zwrotu)", before - S.tricks() >= B.COST_TELEPORTING - 1 and before - S.tricks() <= B.COST_TELEPORTING, before - S.tricks())
S.expect("grupa Showmana TELEPORT", R.spells.AT_Teleporting.grupa_showmana == "TELEPORT", R.spells.AT_Teleporting.grupa_showmana)
S.turn_end()
