-- GENEROWANE przez tools/gen_progression_lua.py z Progressions.lsx + Lists/SpellLists.lsx. NIE EDYTOWAC RECZNIE.
-- spells = spelle z AddSpells w Selectors; resource = ActionResource(AT_Tricks,N,0) z Boosts poziomu; feat = AllowImprovement; boosts / selectors = pola poziomu (napis).
return {
    classUUID = "b7082d5b-d1d8-46ed-a777-7f56e002a233",
    className = "AT_ArrowTrickster",
    tableUUID = "1721cc40-8607-4cb9-bc82-ca69110ea8df",
    levels = {
        [1] = { uuid = "bad0ef40-48b3-5b5d-a7ef-08ba3ba1d1c8", passivesAdded = {"AT_WeaponTrick", "AT_TricksPool", "AT_TricksShortRest", "AT_TrickSpent_Track", "AT_Lacerating_I", "AT_Moc", "AT_Ace", "AT_Ace_Miss", "AT_Evasion"}, passivesRemoved = {}, spells = {}, resource = 2, feat = false, boosts = "Tag(AT_SKILL_LACERATING);ActionResource(AT_Tricks,2,0);ProficiencyBonus(SavingThrow,Dexterity);ProficiencyBonus(SavingThrow,Charisma);Proficiency(LightArmor);Proficiency(SimpleWeapons);Proficiency(Shortbows);Proficiency(Longbows);Proficiency(LightCrossbows);Proficiency(HandCrossbows);Proficiency(HeavyCrossbows);Proficiency(Daggers)", selectors = "SelectSkills(10feaa8a-d74e-5a4e-8f04-b381ddbab728,4);SelectAbilityBonus(b9149c8e-52c8-46e5-9cb6-fc39301c05fe,AbilityBonus,2,1)" },
        [2] = { uuid = "65a71734-a22c-5577-bd32-857bd89fd849", passivesAdded = {"AT_Unlock_L2"}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "Tag(AT_SKILL_VOLLEY);Tag(AT_SKILL_UMBRALSTEP)", selectors = "" },
        [3] = { uuid = "416c8a4b-af19-57a7-8635-9daf5dcb2d5d", passivesAdded = {"AT_ShieldOfTricks"}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "SelectPassives(9bc7cdb2-1dd5-5365-89c7-63875f0d39e1,1,AT_PerformanceStyle);SelectPassives(a9d677f5-0eb0-554a-8f20-99debc6c263f,1,AT_StageAct)" },
        [4] = { uuid = "f7bacc46-042f-57fe-a359-b616d63d2170", passivesAdded = {"AT_QuickTricks", "AT_Sleight_I", "AT_Info_Sleight"}, passivesRemoved = {}, spells = {}, resource = 0, feat = true, boosts = "", selectors = "" },
        [5] = { uuid = "efd8dba5-0221-5e4a-9ad1-6cc8eab97f26", passivesAdded = {"AT_Unlock_L5", "AT_Split_Track", "AT_Info_Aimed", "AT_Info_Split"}, passivesRemoved = {"AT_Info_Sleight"}, spells = {}, resource = 2, feat = false, boosts = "ActionResource(AT_Tricks,2,0)", selectors = "" },
        [6] = { uuid = "0e993e7c-c66b-5b6e-8009-83877b3c3014", passivesAdded = {"AT_Mastery_II", "AT_Ranks_II"}, passivesRemoved = {"AT_Lacerating_I", "AT_Unlock_L2", "AT_Sleight_I", "AT_Unlock_L5", "AT_Info_Aimed", "AT_Info_Split"}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [7] = { uuid = "3729541a-493a-5ebb-af08-7f59fa8da203", passivesAdded = {"AT_ShadowArcher"}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [8] = { uuid = "e324c6f9-2278-5716-982e-5c7ec15ba227", passivesAdded = {"AT_PiercingRank_I", "AT_Ladder", "AT_Ladder_Track", "AT_Info_Piercing"}, passivesRemoved = {}, spells = {}, resource = 0, feat = true, boosts = "", selectors = "" },
        [9] = { uuid = "9e1c7330-b08f-5f1c-a2f8-df104ecbaf62", passivesAdded = {}, passivesRemoved = {"AT_Info_Piercing"}, spells = {}, resource = 2, feat = false, boosts = "ActionResource(AT_Tricks,2,0)", selectors = "SelectPassives(9bc7cdb2-1dd5-5365-89c7-63875f0d39e1,1,AT_PerformanceStyle);SelectPassives(a9d677f5-0eb0-554a-8f20-99debc6c263f,1,AT_StageAct)" },
        [10] = { uuid = "48cb3f6c-5741-5162-9b58-8874d375dc89", passivesAdded = {"AT_Sentinel"}, passivesRemoved = {}, spells = {"AT_Detonator"}, resource = 0, feat = false, boosts = "", selectors = "AddSpells(9c2258d5-419f-594b-8da8-c371853cb83d)" },
        [11] = { uuid = "6b94ab36-1c84-5285-9215-9d93d31ae9c7", passivesAdded = {"AT_Mastery_III", "AT_Ranks_III"}, passivesRemoved = {"AT_Mastery_II", "AT_Ranks_II", "AT_PiercingRank_I"}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [12] = { uuid = "c88d5520-434d-590f-bbd5-cec029ea47f1", passivesAdded = {"AT_FabledHuntress"}, passivesRemoved = {}, spells = {}, resource = 0, feat = true, boosts = "", selectors = "" },
        [13] = { uuid = "2055d43f-8c8c-5194-bd69-41718ef5cdfd", passivesAdded = {}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "SelectPassives(a9d677f5-0eb0-554a-8f20-99debc6c263f,1,AT_StageAct)" },
        [14] = { uuid = "42e3e3b1-8fdd-5b5b-9dc8-b3fb052f2d95", passivesAdded = {"AT_VanishingArcher"}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [15] = { uuid = "ed669cce-9663-5d83-a6b8-0d21c7148323", passivesAdded = {}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [16] = { uuid = "dd89c256-b2dd-5278-aca7-4945b2141331", passivesAdded = {}, passivesRemoved = {}, spells = {}, resource = 0, feat = true, boosts = "", selectors = "" },
        [17] = { uuid = "f5692068-cb82-586f-baa8-84e4ef102765", passivesAdded = {"AT_LastTrick"}, passivesRemoved = {}, spells = {}, resource = 2, feat = false, boosts = "ActionResource(AT_Tricks,2,0)", selectors = "" },
        [18] = { uuid = "e2d7aa34-728c-5c68-88e7-bd0321a4bfcb", passivesAdded = {"AT_GrandShow"}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [19] = { uuid = "5e74cbde-66ba-5a51-ac6f-97652b7a22ef", passivesAdded = {}, passivesRemoved = {}, spells = {}, resource = 0, feat = false, boosts = "", selectors = "" },
        [20] = { uuid = "74e18df5-133f-5634-97e3-1b38df3ec8b0", passivesAdded = {}, passivesRemoved = {}, spells = {"AT_GrandFinale"}, resource = 0, feat = false, boosts = "", selectors = "AddSpells(8b37b036-f768-5a78-a943-914d5457953f)" },
    },
    multiclass = {
        [1] = { uuid = "18c96caf-ebaa-554d-ab25-84af5429117a", passivesAdded = {"AT_WeaponTrick", "AT_TricksPool", "AT_TricksShortRest", "AT_TrickSpent_Track", "AT_Lacerating_I", "AT_Moc", "AT_Ace", "AT_Ace_Miss", "AT_Evasion"}, passivesRemoved = {}, spells = {}, resource = 2, feat = false, boosts = "Tag(AT_SKILL_LACERATING);ActionResource(AT_Tricks,2,0);Proficiency(LightArmor);Proficiency(Shortbows);Proficiency(Longbows);Proficiency(LightCrossbows);Proficiency(HandCrossbows);Proficiency(HeavyCrossbows)", selectors = "SelectSkills(10feaa8a-d74e-5a4e-8f04-b381ddbab728,1)" },
    },
}
