-- Szybkie sztuczki: doplata rosnie do ostatniej wartosci QUICK_COSTS i tam zostaje; powtorka skilla zeruje Rytm
-- poziom: 12
local S = dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local Q = R.balance.QUICK_COSTS
S.setup({tricks = 40, max = 40, passives_on = {"AT_Tempo", "AT_Showman"}})
local E = S.enemy("Troll", {})
S.turn_start()
S.use("AT_Lacerating_Bleed", E)
S.use("AT_Volley_Rot", E, {quick = true})
S.expect("Rytm 2", (S.state().show or 0) == 2, S.state().show)
S.use("AT_Lacerating_Poison", E, {quick = true, label = "powtorka Rozdania (Szybkie)"})
S.expect("powtorka: Rytm od nowa (0)", (S.state().show or 0) == 0, S.state().show)
for i = 3, #Q + 1 do S.use("AT_Split", E, {quick = true, label = "Rozszczepiony (Szybkie, uzycie " .. i .. ")"}) end
local st = S.state()
local nextCost = Ext.Require("Mechanics/TurnCounter.lua").QuickCost(st.quick, {})
S.expect("po " .. st.quick .. " uzyciach doplata zostaje " .. Q[#Q], nextCost == Q[#Q], nextCost)
S.turn_end()
S.turn_start()
S.expect("nowa tura: doplata od " .. Q[1], Ext.Require("Mechanics/TurnCounter.lua").QuickCost(S.state().quick, {}) == Q[1])
S.turn_end()
