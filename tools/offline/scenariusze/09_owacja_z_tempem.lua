-- Owacja na stojaco z Tempem: premia Tempa za 0 Trikow wypiera owacje; zwykly atak blokuje Tempo, wtedy owacja dziala
-- poziom: 10
local S = dofile("tools/offline/scen.lua")
local R = Ext.Require("Core/Registry.lua")
local B = R.balance
S.setup({tricks = 2, passives_on = {"AT_Tempo"}})
local E1 = S.enemy("Wilk A", {})
local E2 = S.enemy("Wilk B", {})
S.turn_start("1. tura (Tempo pierwszej tury)")
local n = S.tricks()
for i = 1, n do S.use("AT_Lacerating_Bleed", E1) end
S.kill(E1, "zabojstwo (szczebel: akcja)")
S.expect("tura konczy sie z 0 Trikow", S.tricks() == 0, S.tricks())
S.turn_end("koniec tury z 0 Trikow i szczeblem")
S.turn_start("2. tura (Tempo po 0, bez owacji)")
S.expect("Tempo wyplaca " .. B.TRICKS_TEMPO_EMPTY .. ", owacji brak (nie dubluje)", S.tricks() == B.TRICKS_TEMPO_EMPTY, S.tricks())
S.attack(E2, "zwykly atak (blokuje Tempo, +" .. B.TRICKS_BASIC_ATTACK_GAIN .. " Trick)")
local m = S.tricks()
for i = 1, m do S.use("AT_Lacerating_Poison", E2) end
S.kill(E2, "zabojstwo (szczebel: akcja)")
S.expect("2. tura konczy sie z 0 Trikow", S.tricks() == 0, S.tricks())
S.turn_end("koniec tury z 0 Trikow, szczeblem i zwyklym atakiem")
S.turn_start("3. tura (Tempo zablokowane atakiem, owacja)")
S.expect("Tempo zablokowane atakiem: owacja +" .. B.TRICKS_LADDER_REFUND, S.tricks() == B.TRICKS_LADDER_REFUND, S.tricks())
S.turn_end()
