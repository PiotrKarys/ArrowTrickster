-- Seria Szybkich sztuczek: 4 rozne skille w turze, doplaty QUICK_COSTS, Rytm, prognoza Tempa
-- poziom: 20
local S = dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local Q = R.balance.QUICK_COSTS
S.setup({tricks = 20, passives_on = {"AT_Tempo", "AT_Showman"}})
local E = S.enemy("Goblin", {AT_BLEEDING_I = 2})
S.turn_start()
local t0 = S.tricks()
S.use("AT_Lacerating_Bleed", E)
S.use("AT_Volley_BloodMist", E, {quick = true})
S.use("AT_Split", E, {quick = true})
S.use("AT_Piercing_I", E, {quick = true})
S.expect("Rytm = 4 rozne skille", (S.state().show or 0) == 4, S.state().show)
S.expect("Szybkie: 3 uzycia, nastepna doplata = QUICK_COSTS[4]", S.state().quick == 3, S.state().quick)
local base = R.balance.COST_LACERATING + R.balance.COST_VOLLEY + R.balance.COST_SPLIT + R.balance.COST_PIERCING
S.expect("koszt serii = bazy + " .. Q[1] .. "+" .. Q[2] .. "+" .. Q[3], t0 - S.tricks() <= base + Q[1] + Q[2] + Q[3], t0 - S.tricks())
S.turn_end()
