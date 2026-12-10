-- Podsumowanie tury: wydane i odzyskane Triki, Rytm, prognoza Tempa w tekscie statusu AT_TURN_SUMMARY
-- poziom: 10
local S = dofile("tools/offline/scen.lua")
local TS = Ext.Require("Mechanics/TurnSummary.lua")
S.setup({tricks = 12, passives_on = {"AT_Tempo", "AT_Showman"}})
local fam = {AT_BLEEDING_I = 2, AT_POISONED_I = 2, AT_BURNING_I = 2}
local A = S.enemy("Bandyta", fam, {dies = "AT_DETO_D10"})
S.turn_start()
S.use("AT_Lacerating_Bleed", A)
S.use("AT_Detonator", A)
S.turn_end()
local txt = TS.Last(S.host) or ""
print("tekst: " .. txt)
S.expect("status nalozony", S.journal("podsumowanie tury:") >= 1)
S.expect("tekst nazwy statusu podmieniony", LOCA[TS.NAME] == txt and txt ~= "", LOCA[TS.NAME])
local R = Ext.Require("Core/Registry.lua")
local want = TS.Format(TS.FALLBACK, {spent = R.balance.COST_LACERATING + R.balance.COST_DETONATOR, gained = R.balance.TRICKS_DETONATOR_REFUND, show = 2, best = 2}, R.balance.TRICKS_TEMPO_NONEMPTY)
S.expect("tekst = " .. want, txt == want, txt)
