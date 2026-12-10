-- Regresja z fuzzera: dwa zabojstwa z Prestizu w jednej rundzie, zwrot tylko raz (ziarno 3, poz. 20, sekw. 15, 11 krokow)
-- poziom: 20
-- Wygenerowano przez tools/offline/run_fuzz.py z mutanta (Detonator.RefundRoundOk = true, 2026-12-10); na poprawnym kodzie PASS,
-- przy zepsutym limicie zwrotu raz na runde FAIL (niezmienniki z tools/offline/fuzz.lua).
local S = dofile("tools/offline/scen.lua")
local F = dofile("tools/offline/fuzz.lua")
F.setup({choice={"AT_Tempo", "AT_Showman", "AT_Audience", "AT_Curtain", "AT_LongShow"}, rng=498849, tricks=16})
F.enemy("e2", "Cel 2", {AT_BLEEDING_I=3, AT_POISONED_I=3}, {dies="AT_DETO_D10", pos={1, 0, 2}})
F.enemy("e3", "Cel 3", {AT_BLEEDING_I=3, AT_POISONED_I=3}, {dies="AT_DETO_D10", pos={-2, 0, 1}})
F.enemy("e4", "Cel 4", {AT_BLEEDING_I=3, AT_POISONED_I=3}, {dies="AT_DETO_D10", pos={0, 0, -3}})
F.turn_start()
F.use("AT_Lacerating_Bleed", "e2", {debuffs={AT_BLEEDING_I=3, AT_BURNING_I=3, AT_POISONED_I=3}})
F.use("AT_Detonator", "e2", {})
F.finale()
F.use("AT_Volley_BloodMist", "e4", {hit=false, quick=true})
F.use("AT_Piercing_I", "e3", {quick=true})
F.use("AT_Volley_BloodMist", "e3", {debuffs={AT_BLEEDING_I=3}, quick=true})
F.finish()
