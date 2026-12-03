-- OWNS: QoL_AutoEquip
-- Po kreatorze i po respecu: postac AT bez broni w slocie dystansowym zaklada luk z ekwipunku
-- (template WPN_Shortbow z ekwipunku startowego). Raz na postac (flaga AT_AutoEquip_<guid> w ModVars AT_State).
-- Dane: initialweaponset "Ranged" w Equipment.txt zostaje (to UI/definicja, nie logika).
local C = Ext.Require("Core/Constants.lua")
local Log = Ext.Require("Core/Log.lua")
local U = Ext.Require("Core/Util.lua")
local Events = Ext.Require("Core/Events.lua")

local M = {}
local DELAY_MS = 1500   -- ekwipunek startowy pojawia sie po zdarzeniu (VERIFY: czas)

-- VERIFY: Osi.GetEquippedItem(char, slot) -> guid albo nil
local function rangedEquipped(char)
    local ok, item = U.Osi("GetEquippedItem", char, C.SLOT_RANGED)
    if not ok then return nil, false end
    if item == nil or item == "" or item == "NULL_00000000-0000-0000-0000-000000000000" then return nil, true end
    return item, true
end

-- VERIFY: Osi.GetItemByTemplateInInventory(template, char) -> guid albo nil
local function findBow(char)
    local ok, item = U.Osi("GetItemByTemplateInInventory", C.TEMPLATES.SHORTBOW, char)
    if ok and item ~= nil and item ~= "" then return item end
    return nil
end

function M.Try(char, reason)
    if not U.IsArrowTrickster(char) then return "nie AT" end
    local flag = "AutoEquip_" .. tostring(U.Guid(char) or char)   -- review D5
    if U.PVGet(flag, false) then return "juz wykonane" end
    local equipped, known = rangedEquipped(char)
    if not known then
        Log.Warn("AutoEquip: nie da sie odczytac slotu dystansowego", char)
        return "brak API slotu"
    end
    if equipped then
        U.PVSet(flag, true)
        return "ma bron dystansowa"
    end
    local bow = findBow(char)
    if bow == nil then
        Log.Info("AutoEquip:", char, "brak luku", C.TEMPLATES.SHORTBOW, "w ekwipunku (", reason, ")")
        return "brak luku"
    end
    local ok, err = U.Osi("Equip", char, bow)   -- VERIFY: Osi.Equip(char, item)
    if not ok then
        Log.Error("AutoEquip: Equip nieudane", err)
        return "Equip nieudane"
    end
    U.PVSet(flag, true)
    Log.Info("AutoEquip:", char, "zalozony luk", bow, "(", reason, ")")
    return "zalozony"
end

local function later(char, reason)
    if not Events.After(DELAY_MS, function() M.Try(char, reason) end) then   -- review D4
        Log.Warn("AutoEquip: timer niedostepny, proba od razu")
        pcall(M.Try, char, reason)
    end
end

Events.On("CharacterCreationFinished", function()
    for _, char in ipairs(U.PartyMembers()) do later(char, "kreator") end
end)

Events.On("RespecCompleted", function(char)
    later(char, "respec")
end)

return M
