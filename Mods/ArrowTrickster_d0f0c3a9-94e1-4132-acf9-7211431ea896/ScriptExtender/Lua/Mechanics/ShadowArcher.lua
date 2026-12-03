-- Cienisty lucznik (pakiet 3, build 2; koncept v6 pkt 6, D4). Logika w danych:
--   AT_ShadowArcher (pasywka): OnMovedDistance/OnObscurityChanged -> znacznik AT_IN_SHADOW (zaslonienie lekkie lub ciezkie),
--   AT_IN_SHADOW: proba D4a = wariant Aimeda; G6: ModifyUseCosts(Replace,AT_Tricks,1,0,AT_Tricks) (Add -1 nie dzialal w grze; Aimed I-III koszt 2 -> 1).
-- Tu tylko diagnostyka: !at_shadow [on|off] (wymuszenie znacznika do proby tooltipu i kosztu bez szukania cienia).
-- Zapas D4b (zwrot z Lua) dopiero, gdy proba D4a nie zadziala; wtedy ten plik dostanie "-- OWNS: ShadowDiscount".
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}
M.PASSIVE = "AT_ShadowArcher"
M.MARK = "AT_IN_SHADOW"

-- ---------------------------------------------------------------- konsola: !at_shadow [on|off]
-- Osi.ApplyStatus(obj, status, durationSec, force, source): Mechanics/Shield.lua:172; -1 = bez limitu.
-- Uwaga: pasywka zdejmie wymuszony znacznik przy ruchu poza cieniem (tak ma byc).
Events.Command("at_shadow", function(arg)
    local char = U.Host()
    if char == nil then return Log.Warn("shadow: brak postaci gospodarza") end
    if arg == "on" then U.Osi("ApplyStatus", char, M.MARK, -1.0, 1, char)
    elseif arg == "off" then U.Osi("RemoveStatus", char, M.MARK) end
    local amount, max = U.GetResource(char)
    Log.Info("shadow: postac", U.Guid(char), "AT", U.GetClassLevel(char), "pasywka", U.HasPassive(char, M.PASSIVE),
        "w cieniu", U.HasStatus(char, M.MARK), "Tricki", tostring(amount) .. "/" .. tostring(max))
end)

return M
