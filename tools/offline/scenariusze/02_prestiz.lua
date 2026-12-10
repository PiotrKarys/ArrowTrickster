-- Prestiz: cios za 3 rodziny, zwrot za zabojstwo raz na runde, uzycie w kolejnych turach po sobie
-- poziom: 10
local S = dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local REF = R.balance.TRICKS_DETONATOR_REFUND
S.setup({tricks = 10, passives_on = {"AT_Tempo"}})
local fam = {AT_BLEEDING_I = 2, AT_POISONED_I = 2, AT_BURNING_I = 2}
local A = S.enemy("Ork A", fam, {dies = "AT_DETO_D10"})
local B = S.enemy("Ork B", fam, {dies = "AT_DETO_D10"})
S.turn_start()
local t = S.tricks()
S.use("AT_Detonator", A, {label = "Prestiz w Orka A (ginie od ciosu)"})
S.expect("1. tura: zwrot " .. REF .. " za zabojstwo", S.tricks() == t - R.balance.COST_DETONATOR + REF, S.tricks())
S.turn_end()
S.turn_start()
t = S.tricks()
S.use("AT_Detonator", B, {label = "Prestiz w Orka B (ginie od ciosu)"})
S.expect("2. tura z rzedu: Prestiz i zwrot znowu", S.tricks() == t - R.balance.COST_DETONATOR + REF, S.tricks())
S.turn_end()
