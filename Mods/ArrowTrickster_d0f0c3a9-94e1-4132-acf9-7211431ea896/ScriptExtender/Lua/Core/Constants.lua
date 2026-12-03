-- Stale Arrow Trickster (budowa od zera, P0 2026-12-02). UUID = uuid_registry.md (check_mod.py porownuje).
-- Zero wywolan Osi.* przy ladowaniu pliku.
local C = {}

C.MOD_TABLE = "ArrowTrickster"           -- = ModTable w ScriptExtender/Config.json
C.MOD_UUID = "d0f0c3a9-94e1-4132-acf9-7211431ea896"
-- Zarezerwowane w P0, uzywane od P1 (ClassDescriptions.lsx, Progressions.lsx, ActionResourceDefinitions.lsx):
C.CLASS_UUID = "b7082d5b-d1d8-46ed-a777-7f56e002a233"
C.CLASS_NAME = "AT_ArrowTrickster"
C.PROGRESSION_TABLE_UUID = "1721cc40-8607-4cb9-bc82-ca69110ea8df"
C.RESOURCE_UUID = "8b7ef601-893c-4877-b3aa-6682e55f0cbe"
C.RESOURCE_NAME = "AT_Tricks"

C.TEMPLATES = {
    -- WPN_Longbow (ekwipunek startowy od P1): UnpackedData/Shared/Public/Shared/Stats/Generated/Data/Weapon.txt:285 data "RootTemplate"
    LONGBOW = "86e3d864-309c-4c17-ba38-877ce487d481",
    -- Manekin testow: Humans_Female_Teaser, Stats "Commoner" (zwykly czlowiek, bez odpornosci)
    -- UnpackedData/Shared/Public/Shared/RootTemplates/_merged.lsf (po konwersji do lsx: GameObjects MapKey, linia 638836)
    DUMMY = "dc0bfbbe-1c25-49d0-8959-0796073be777",
}

-- Zasoby vanilli (testy live: koszt akcji). UnpackedData/Shared/Public/Shared/ActionResourceDefinitions/ActionResourceDefinitions.lsx
C.VANILLA_RESOURCES = {
    ActionPoint = "734cbcfb-8922-4b6d-8330-b2a7e4c14b6a",       -- :15
    BonusActionPoint = "420c8df5-45c2-4253-93c2-7ec44e127930",  -- :24
}

-- Slot broni dystansowej. VERIFY: nazwa slotu w Osi.GetEquippedItem (Stats uzywa "Ranged Main Weapon", Weapon.txt:292)
C.SLOT_RANGED = "Ranged Main Weapon"

C.LOG_PREFIX = "[AT]"
C.PV_PREFIX = "AT_"                       -- kazdy klucz stanu (ModVars AT_State) z prefiksem
C.REPORT_FILE = "AT_TestReport.json"      -- Ext.IO.SaveFile -> %LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\
C.TEST_BOOST_CAUSE = "AT_Test"            -- przyczyna boostow testowych (sprzatanie po nazwie)

return C
