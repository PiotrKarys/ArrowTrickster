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
    -- Manekin testow: Humans_Female_Teaser, Stats "Commoner" (zwykly czlowiek, bez odpornosci)
    -- UnpackedData/Shared/Public/Shared/RootTemplates/_merged.lsf (po konwersji do lsx: GameObjects MapKey, linia 638836)
    -- AT_TestDummy (Public/.../RootTemplates/ad225e96-3099-467c-af80-cc7388b36adf.lsx): dziecko Humans_Female_Teaser (dc0bfbbe-..., bez DisplayName =
    -- puste nazwy w dzienniku walki) z nazwa "Manekin AT" (wzor: vanilla Tadpole Supreme, Shared RootTemplates/_merged).
    DUMMY = "ad225e96-3099-467c-af80-cc7388b36adf",
}

-- Zasoby vanilli (testy live: koszt akcji). UnpackedData/Shared/Public/Shared/ActionResourceDefinitions/ActionResourceDefinitions.lsx
C.VANILLA_RESOURCES = {
    ActionPoint = "734cbcfb-8922-4b6d-8330-b2a7e4c14b6a",       -- :15
    BonusActionPoint = "420c8df5-45c2-4253-93c2-7ec44e127930",  -- :24
}

-- Slot broni dystansowej. VERIFY: nazwa slotu w Osi.GetEquippedItem (Stats uzywa "Ranged Main Weapon", Weapon.txt:292)
C.SLOT_RANGED = "Ranged Main Weapon"

-- Teleportujacy strzal (sposob B, Mechanics/Teleporting.lua): zasob efektu AT_VFX_Tele_Ribbon (uuid_registry.md), PlayEffectAtPosition.
C.TELE_FX = "4e7a725a-0690-4d11-93ec-ffe0bd4c2f03"

C.LOG_PREFIX = "[AT]"
C.PV_PREFIX = "AT_"                       -- kazdy klucz stanu (ModVars AT_State) z prefiksem
C.REPORT_FILE = "AT_TestReport.json"      -- Ext.IO.SaveFile -> %LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\
C.STAGGER_MS = 350                        -- odstep napisow nad glowa: gra laczy statusy z tej samej klatki (zgloszenie 2026-11-28; audyt E)
C.TEST_BOOST_CAUSE = "AT_Test"            -- przyczyna boostow testowych (sprzatanie po nazwie)
C.DUMMY_FREEZE = "ActionResourceBlock(Movement);ActionResourceBlock(ActionPoint);ActionResourceBlock(BonusActionPoint);ActionResourceBlock(ReactionActionPoint)"   -- manekin testowy bez tury (TestRunner Dummies)

return C
