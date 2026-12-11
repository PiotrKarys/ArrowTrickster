-- Uklon przy 0 Trikow (blad z testu w grze 2026-12-11, pkt 6): skill po Uklonie ma byc za darmo takze, gdy pula = 0.
-- Po stronie Lua nic nie blokuje: koszt zeruje dane (AT_BOW_FREE, ModifyUseCosts Replace 0), Lua tylko zdejmuje Uklon po skillu.
-- Ten scenariusz pilnuje strony Lua (brak zuzycia Uklonu przez nie-skill, zdjecie po skillu, pula 0 bez zmian). Dostepnosc skilla
-- na pasku przy 0 Trikow rozstrzyga silnik gry (VERIFY, komenda !at_bow w grze).
-- poziom: 12
local S = dofile("tools/offline/scen.lua")
local Bow = Ext.Require("Mechanics/Bow.lua")
S.setup({tricks = 0, max = 17, passives_on = {"AT_LongShow"}})
local E = S.enemy("Wilk", {})
S.turn_start("tura z 0 Trikow")
S.expect("start tury z 0 Trikow (bez Tempa)", S.tricks() == 0, S.tricks())
S.use("AT_TakeABow", nil, {label = "Uklon (akcja dodatkowa)"})
S.expect("Uklon nalozony", Osi.HasActiveStatus(S.host, Bow.STATUS) == 1, "brak")
S.expect("Uklon nie kosztuje Trikow", S.tricks() == 0, S.tricks())
S.use("AT_Lacerating_Bleed", E, {free = true, label = "Rozdanie za darmo po Uklonie"})
S.expect("pula nadal 0 (skill za darmo)", S.tricks() == 0, S.tricks())
S.expect("Uklon zuzyty po skillu", Osi.HasActiveStatus(S.host, Bow.STATUS) ~= 1, "nadal jest")
S.turn_end()
