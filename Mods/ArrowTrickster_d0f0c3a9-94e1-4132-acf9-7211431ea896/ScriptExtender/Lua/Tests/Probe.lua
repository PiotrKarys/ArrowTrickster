-- !at_probe [give|remove|status]  Proby techniczne: spelle AT_Probe_* z rejestru (R.probe.spells) na postac gospodarza.
-- Spelle probne nigdy nie sa w progresji ani na listach (check_mod); usuwa je "remove" (albo nowy build bez nich).
-- VERIFY: Osi.AddSpell(char, spell, showNotification, addContainerSpells), Osi.RemoveSpell(char, spell, removeContainer)
--   (stara klasa: Mechanics/QoL_ProgressionSync.lua, dzialalo w grze 2026-11-30).
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")
local R = Ext.Require("Core/Registry.lua")

local P = {}

function P.Spells() return (R.probe or {}).spells or {} end

function P.Give(char)
    local n = 0
    for _, s in ipairs(P.Spells()) do
        if U.Osi("AddSpell", char, s, 0, 1) then n = n + 1 end
    end
    return n
end

function P.Remove(char)
    local n = 0
    for _, s in ipairs(P.Spells()) do
        if U.Osi("RemoveSpell", char, s, 1) then n = n + 1 end
    end
    return n
end

Events.Command("at_probe", function(sub)
    local char = U.Host()
    if char == nil then return Log.Error("probe: brak postaci gracza") end
    sub = sub or "status"
    if sub == "give" then
        Log.Info(("probe: nadane %d/%d spelli probnych: %s"):format(P.Give(char), #P.Spells(), table.concat(P.Spells(), ", ")))
    elseif sub == "remove" then
        Log.Info(("probe: zdjete %d/%d spelli probnych"):format(P.Remove(char), #P.Spells()))
    else
        local have = {}
        for _, s in ipairs(P.Spells()) do have[#have + 1] = s .. "=" .. tostring(U.HasSpell(char, s)) end
        Log.Info("probe: " .. (#have > 0 and table.concat(have, ", ") or "brak spelli probnych w rejestrze"))
    end
end)

return P
