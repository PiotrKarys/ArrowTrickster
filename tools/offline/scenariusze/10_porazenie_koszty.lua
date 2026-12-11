-- Pakiet 2: koszty wariantow Porazenia (Rozdanie: Porazenie COST_LACERATING_SHOCK, Deszcz sztuczek: Porazenie COST_VOLLEY_SHOCK),
-- zwykle warianty bez zmian; doplata Szybkich sztuczek na wariancie z wlasnym kosztem. Zniżka w cieniu (D1) jest w danych
-- (AT_IN_SHADOW: QUICK_T3 -> 2), sprawdza ja check_mod, silnik scen.lua cienia nie modeluje.
-- poziom: 12
local S = dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local B = R.balance
local Q = B.QUICK_COSTS
S.setup({tricks = 40, max = 40, passives_on = {"AT_Tempo", "AT_Showman"}})
local E = S.enemy("Troll", {})
S.turn_start()
S.expect("koszt Rozdanie: Porazenie = COST_LACERATING_SHOCK", S.cost("AT_Lacerating_Shock") == B.COST_LACERATING_SHOCK, S.cost("AT_Lacerating_Shock"))
S.expect("koszt Rozdanie: Korozja = COST_LACERATING", S.cost("AT_Lacerating_Corrosion") == B.COST_LACERATING, S.cost("AT_Lacerating_Corrosion"))
S.expect("koszt Deszcz: Porazenie = COST_VOLLEY_SHOCK", S.cost("AT_Volley_Shock") == B.COST_VOLLEY_SHOCK, S.cost("AT_Volley_Shock"))
S.expect("koszt Deszcz: Zgnilizna = COST_VOLLEY", S.cost("AT_Volley_Rot") == B.COST_VOLLEY, S.cost("AT_Volley_Rot"))
S.expect("Szybkie: Porazenie = koszt + Q[1]", S.cost("AT_Lacerating_Shock", {quick = true}) == B.COST_LACERATING_SHOCK + Q[1], S.cost("AT_Lacerating_Shock", {quick = true}))
local before = S.tricks()
S.use("AT_Lacerating_Shock", E, {label = "Rozdanie: Porazenie"})
S.expect("po uzyciu pula spadla o koszt", before - S.tricks() == B.COST_LACERATING_SHOCK, before - S.tricks())
S.use("AT_Volley_Shock", E, {quick = true, label = "Deszcz: Porazenie (Szybkie)"})
S.turn_end()
