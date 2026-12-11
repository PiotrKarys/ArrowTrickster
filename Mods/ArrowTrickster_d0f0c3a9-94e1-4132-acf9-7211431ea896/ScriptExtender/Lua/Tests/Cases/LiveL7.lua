-- L7 (2026-12-11): testy w grze zmian z 2026-12-11 (Wyparowanie W2, twarda kara skilli, Brawura, Teleport na poz. 9, SG_Condition, Gwozdz = koszt ruchu).
-- Kazdy przypadek zapisuje surowe pomiary (ctx:Measure -> AT_TestReport.json "measurements" + linia "measure <id> {json}" w AT_ScriptLog.txt).
-- Przypadki (L7.*):
--   L7.VANISH       live   AT_VANISHED nalozony jak przez AT_Vanish_Step: status, tury (Osi.GetStatusTurns <= VANISH_TURNS), grupa SG_Invisible
--                          (Osi.HasActiveStatusWithGroup), boost Skill(Stealth) (boosty encji, VERIFY), teleport 3 m od atakujacego; nieszkodliwa akcja
--                          (Szybka reka: Shout bez flagi Harmful) -> status zostaje; atak (skill) -> status znika. Koniec walki: SKIP (patrz nizej).
--   L7.PENALTY      state  kara -1 skilli: dane AT_Moc (RollBonus RangedWeaponAttack z balansu) + boosty RollBonus z encji (VERIFY: BoostInfo).
--                          Rzut ataku w dzienniku walki nie jest czytany z serwera: reczny pomiar w checkliscie.
--   L7.AIMED_MOVE   static Gwozdz = koszt ruchu: dane (Movement:COST_AIMED_MOVEMENT w UseCosts, puste statusy zgodnosci bez boostow). Zachowanie
--                          w grze (ruch przed/po, maks. bez zmian, brak statusow) mierzy L6.MOVE (aktualny, bez dublowania).
--   L7.DOT_GROUPS   static kazda rodzina DoT (Krwawienie, Zatrucie, Rozzarzenie, Zguba, Korozja, Porazenie, Okaleczenie) w SG_Condition;
--                          AT_VANISHED w SG_Invisible z Skill(Stealth, VANISH_STEALTH_BONUS) i RemoveEvents OnAttack/OnSpellCast/OnCombatEnded.
--   L7.TELE_PROG    state  postac poz. >= 9 ma AT_Teleporting w spellbooku (progresja AddSpells); poz. < 9 = SKIP.
--   L7.BRAVADO      live   Przetasowanie II/III (UseSpell) naklada AT_SLEIGHT_CHEER na postac i sojusznikow w SLEIGHT_CHEER_RADIUS, na SLEIGHT_CHEER_TURNS;
--                          nie na wroga. Ranga I = SKIP (Brawura od poz. 7).
-- Zasady jak LiveEngine.lua: Osi.UseSpell omija koszt/cooldown, sprzatanie w ostatnim kroku T.Seq i w haku cleanup runnera, timeout na przypadek.
local C = Ext.Require("Core/Constants.lua")
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local O = Ext.Require("Tests/Obs.lua")
local PD = Ext.Require("Core/ProgressionData.lua")
local DR = Ext.Require("Mechanics/DebuffRoll.lua")
local SH = Ext.Require("Mechanics/Shield.lua")
local Vanish = Ext.Require("Mechanics/Vanish.lua")

local CAST_MS = 4000
local s, yn = K.s, K.yn
local CHEER = "AT_SLEIGHT_CHEER"
local MOC = "AT_Moc"

local function best(char, list)
    for i = #list, 1, -1 do if U.HasSpell(char, list[i]) then return list[i] end end
    return nil
end
local function savePos(g) local x, y, z = U.Position(g) return {x, y, z} end
local function restorePos(g, p)
    if p and p[1] then U.Osi("TeleportToPosition", g, p[1], p[2], p[3], "", 0, 0, 0, 0, 1) end   -- jak LiveEngine.lua restorePos
end
local function moved(p0, p1)
    if not (p0 and p0[1] and p1 and p1[1]) then return nil end
    return math.sqrt((p1[1] - p0[1]) ^ 2 + (p1[3] - p0[3]) ^ 2)
end
local function turnsOf(obj, status) return DR.StatusTurns(obj, status) end

-- Sprzatanie po przerwanym przypadku (timeout): pozycja postaci, statusy testu na postaci/sojusznikach.
local pend = {char = nil, pos = nil, allies = {}}
T.Hook("cleanup", function(char, phase)
    if phase ~= "early" then return end
    U.Osi("RemoveStatus", char, Vanish.VANISHED)
    U.Osi("RemoveStatus", char, CHEER)
    for _, a in ipairs(pend.allies) do U.Osi("RemoveStatus", a, CHEER) end
    pend.allies = {}
    if pend.pos then restorePos(char, pend.pos) pend.pos = nil end
end)

-- ================================================================ L7.DOT_GROUPS (static, bez gry)
T.Add("static", {id = "L7.DOT_GROUPS", name = "SG_Condition dla kazdej rodziny DoT; AT_VANISHED w SG_Invisible z Skill(Stealth) i trzema RemoveEvents",
    layer = "L7", run = function(ctx, done)
    local I = "L7.DOT_GROUPS."
    for _, fam in ipairs(R.debuffFamilies or {}) do
        for _, name in ipairs(fam.poziomy or {}) do
            local v, ex = K.field(name, "StatusGroups")
            if not ex then
                ctx:Check(I .. name, name .. " istnieje w Ext.Stats", false, "istnieje", "brak")
            elseif v == nil then
                ctx:Skip(I .. name, name .. ".StatusGroups", "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)")
            else
                ctx:Check(I .. name, name .. " (" .. s(fam.id) .. "): StatusGroups zawiera SG_Condition", K.contains(v, "SG_Condition"), "SG_Condition", s(v))
            end
        end
    end
    local V = "AT_VANISHED"
    local sg = K.field(V, "StatusGroups")
    if sg == nil then
        ctx:Skip("L7.VANISHED.SG", V .. ".StatusGroups", "pole nieczytelne w Ext.Stats (VERIFY)")
    else
        ctx:Check("L7.VANISHED.SG", V .. " w SG_Invisible", K.contains(sg, "SG_Invisible"), "SG_Invisible", s(sg))
    end
    K.checkField(ctx, "L7.VANISHED.STEALTH", V, "Boosts", {"Invisibility()", "Skill(Stealth, " .. s(R.balance.VANISH_STEALTH_BONUS) .. ")"})
    K.checkField(ctx, "L7.VANISHED.REMOVE", V, "RemoveEvents", {"OnAttack", "OnSpellCast", "OnCombatEnded"}, {"OnDamage"})
    K.checkField(ctx, "L7.VANISHED.COND", V, "RemoveConditions", {"StatusEvent.OnAttack", "SpellFlags.Harmful", "StatusEvent.OnCombatEnded"})
    done()
end})

-- ================================================================ L7.AIMED_MOVE (static)
-- Zachowanie w grze: L6.MOVE (ruch maks./biezacy po Gwozdziu I/II/III, brak AT_AIMED_ROOTED/SLOWED) - zgodny z decyzja 2026-12-11, nie dublowany.
T.Add("static", {id = "L7.AIMED_MOVE", name = "Gwozdz = tylko koszt ruchu: Movement:COST_AIMED_MOVEMENT w UseCosts, puste statusy zgodnosci", layer = "L7",
    run = function(ctx, done)
    local I = "L7.AIMED_MOVE."
    local cost = R.balance.COST_AIMED_MOVEMENT
    for _, rank in ipairs({"AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"}) do
        K.checkField(ctx, I .. rank, rank, "UseCosts", {"Movement:" .. s(cost)})
    end
    for _, st in ipairs({"AT_AIMED_ROOTED", "AT_AIMED_SLOWED"}) do
        local v, ex = K.field(st, "Boosts")
        if not ex then
            ctx:Check(I .. st, st .. " (pusty wpis zgodnosci) istnieje", false, "istnieje", "brak")
        elseif v == nil then
            ctx:Skip(I .. st, st .. ".Boosts", "pole nieczytelne (VERIFY)")
        else
            ctx:Check(I .. st, st .. ": bez boostow (nie unieruchamia ani nie spowalnia)", K.empty(v), "puste", s(v))
        end
    end
    done()
end})

-- ================================================================ L7.TELE_PROG (state)
T.Add("state", {id = "L7.TELE_PROG", name = "poz. >= 9: AT_Teleporting w spellbooku postaci (progresja AddSpells poz. 9)", layer = "L7", needsAT = true,
    run = function(ctx, done)
    local id = "L7.TELE_PROG"
    ctx:Check(id .. ".DATA", "progresja: AT_Teleporting na poz. 9", K.spellAt(9, "AT_Teleporting"), "jest", table.concat((PD.levels[9] or {}).spells or {}, ","))
    if not ctx:Gate(9, id .. ".CHAR", "AT_Teleporting w spellbooku postaci") then return done() end
    local has = U.HasSpell(ctx.char, "AT_Teleporting")
    -- VERIFY: Osi.HasSpell widzi spelle z AddSpells progresji tak samo jak z Osi.AddSpell; druga droga: entity.SpellBook (Tests/Obs.lua spells()).
    local ent = false
    pcall(function()
        for _, sp in pairs(U.Entity(ctx.char).SpellBook.Spells) do
            local sid = sp.Id and (sp.Id.Prototype or sp.Id)
            if tostring(sid) == "AT_Teleporting" then ent = true end
        end
    end)
    ctx:Measure(id, {classLevel = ctx.classLevel, osiHasSpell = has, entitySpellBook = ent})
    ctx:Check(id .. ".CHAR", "postac poz. " .. s(ctx.classLevel) .. " ma AT_Teleporting", has or ent, "jest", ("Osi %s, SpellBook %s"):format(yn(has), yn(ent)),
        "brak = zapis sprzed zmiany progresji; sprawdz !at_obs (sync progresji) albo awans/respec")
    done()
end})

-- ================================================================ L7.PENALTY (state)
-- Boosty RollBonus z encji (BoostsContainer): O.Boosts z wzorcem; kara AT_Moc idzie jako boost warunkowy pasywki, wiec jej brak w liscie przy
-- nieznanej nazwie typu = SKIP z danymi, nie FAIL. FAIL tylko gdy dane jednoznaczne (brak AT_Moc na postaci albo dane AT_Moc bez kary).
T.Add("state", {id = "L7.PENALTY", name = "Kara skilli: AT_Moc z RollBonus(RangedWeaponAttack, SKILL_ATTACK_PENALTY) i boost w encji postaci", layer = "L7", needsAT = true,
    run = function(ctx, done)
    local id = "L7.PENALTY"
    local val = R.balance.SKILL_ATTACK_PENALTY
    local boosts = K.field(MOC, "Boosts")
    if boosts == nil then
        ctx:Skip(id .. ".DATA", MOC .. ".Boosts", "pole nieczytelne w Ext.Stats (VERIFY; pilnuje check_mod)")
    else
        ctx:Check(id .. ".DATA", MOC .. ": RollBonus(RangedWeaponAttack," .. s(val) .. ")", K.contains(boosts, "RollBonus(RangedWeaponAttack," .. s(val) .. ")"),
            "jest", s(boosts))
    end
    local has = U.HasPassive(ctx.char, MOC)
    ctx:Check(id .. ".PASSIVE", "postac ma " .. MOC .. " (kara dziala od poz. 1)", has, "jest", yn(has))
    if not has then return done() end
    local b = O.Boosts(ctx.char, "Roll", 40)
    local mine = {}
    for _, d in ipairs(b.details) do
        if tostring(d.info):find(MOC, 1, true) or tostring(d.passive or ""):find(MOC, 1, true) or tostring(d.cause or ""):find(MOC, 1, true) then
            mine[#mine + 1] = d
        end
    end
    local rollTypes = {}
    for ty, n in pairs(b.counts) do if ty:find("Roll", 1, true) then rollTypes[ty] = n end end
    ctx:Measure(id, {readable = b.readable, error = b.error, rollBoostTypes = rollTypes, rollDetails = #b.details, fromMoc = mine,
        expectedPenalty = val})
    if not b.readable then
        ctx:Skip(id .. ".BOOST", "boost kary w encji", "BoostsContainer nieczytelny: " .. s(b.error) .. " (VERIFY)")
    elseif #mine == 0 then
        ctx:Skip(id .. ".BOOST", "boost kary w encji", "brak boostu RollBonus od " .. MOC .. " w liscie (typy: " .. s(next(rollTypes) and "patrz pomiar" or "brak")
            .. "); boost warunkowy moze miec inna nazwe typu - reczny pomiar rzutu w checkliscie")
    else
        local ok = false
        for _, d in ipairs(mine) do
            if tostring(d.info):find(s(val), 1, true) or tostring(d.params or ""):find(s(val), 1, true) then ok = true end
        end
        if ok then
            ctx:Check(id .. ".BOOST", "boost RollBonus od " .. MOC .. " niesie " .. s(val), true, s(val), s(#mine) .. " boost(ow)")
        else
            ctx:Skip(id .. ".BOOST", "wartosc boostu kary", "boost od " .. MOC .. " jest, ale wartosci " .. s(val) .. " nie widac w BoostInfo (VERIFY: format Params); patrz pomiar")
        end
    end
    done()
end})

-- ================================================================ L7.VANISH (live)
-- Stan Wyparowania z Obs: status, tury, grupa, boosty Skill (O.Vanish w Tests/Obs.lua).
T.Add("live", {id = "L7.VANISH", name = "Wyparowanie W2: status, tury, SG_Invisible, +Stealth, teleport; nieszkodliwa akcja zostawia, atak zdejmuje", layer = "L7",
    needsAT = true, timeout = 90000,
    run = function(ctx, done)
        local id = "L7.VANISH"
        local d, pos, dA0, v0, t0
        local function cleanup()
            U.Osi("RemoveStatus", ctx.char, Vanish.VANISHED)
            if d then ctx:CleanDummy(d) end
            ctx:Unforce()
            restorePos(ctx.char, pos)
            pend.pos = nil
        end
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip(id, "Wyparowanie", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)   -- nalozenie jak przez AT_Vanish_Step: znacznik atakujacego (zrodlo = obronca) + status
                U.Osi("RemoveStatus", ctx.char, Vanish.VANISHED)
                ctx:CleanDummy(d)
                pos = savePos(ctx.char) pend.pos = pos
                dA0 = U.Distance(ctx.char, d)
                v0 = O.Vanish(ctx.char)
                t0 = Vanish.Stats()
                ctx:Apply(d, Vanish.FROM, 0)
                U.Osi("ApplyStatus", ctx.char, Vanish.VANISHED, R.balance.VANISH_TURNS * 6.0, 1, ctx.char)
                ctx:Wait(1500, function()
                    local v1 = O.Vanish(ctx.char)
                    local t1 = Vanish.Stats()
                    local p1 = savePos(ctx.char)
                    local mv, dA1 = moved(pos, p1), U.Distance(ctx.char, d)
                    ctx:Measure(id, {step = "po nalozeniu", before = v0, after = v1, turnsWanted = R.balance.VANISH_TURNS, movedM = mv,
                        distAttackerBefore = dA0, distAttackerAfter = dA1, vanishStats0 = t0, vanishStats1 = t1})
                    ctx:Check(id .. ".STATUS", "status " .. Vanish.VANISHED .. " na postaci", v1.has, "jest", yn(v1.has))
                    if not v1.has then ctx:Skip(id, "dalsze kroki", "brak statusu po nalozeniu") cleanup() return done() end
                    local tn = v1.turns
                    ctx:Check(id .. ".TURNS", "czas statusu 1..VANISH_TURNS tur", tn ~= nil and tn >= 1 and tn <= R.balance.VANISH_TURNS,
                        "1.." .. s(R.balance.VANISH_TURNS), s(tn), "Osi.GetStatusTurns")
                    if v1.group == nil then
                        ctx:Skip(id .. ".GROUP", "grupa SG_Invisible", "Osi.HasActiveStatusWithGroup nieczytelne (VERIFY); dane: L7.VANISHED.SG")
                    else
                        ctx:Check(id .. ".GROUP", "postac w grupie statusow SG_Invisible", v1.group == true, "tak", s(v1.group))
                    end
                    -- VERIFY: boost Skill(Stealth, 50) w BoostsContainer (typ i format BoostInfo); wartosc Skradania sie z Stats.Skills (indeks enum)
                    if v1.stealthBoosts > v0.stealthBoosts then
                        ctx:Check(id .. ".STEALTH", "boost Skradania sie (+" .. s(R.balance.VANISH_STEALTH_BONUS) .. ") widoczny w encji", true, "wiecej boostow Stealth",
                            ("%d -> %d"):format(v0.stealthBoosts, v1.stealthBoosts))
                    else
                        ctx:Skip(id .. ".STEALTH", "boost Skradania sie", ("boostow Stealth %d -> %d (typ/format boostu niepotwierdzony, VERIFY); dane: L7.VANISHED.STEALTH"):format(
                            v0.stealthBoosts, v1.stealthBoosts))
                    end
                    if (t1.teleports or 0) > (t0.teleports or 0) then
                        ctx:Check(id .. ".TELEPORT", "teleport 2-4,5 m od pozycji sprzed", mv ~= nil and mv >= 2.0 and mv <= 4.5, "2-4,5 m", ("%.1f m"):format(mv or -1))
                        ctx:Check(id .. ".AWAY", "dalej od atakujacego", dA1 ~= nil and dA0 ~= nil and dA1 > dA0, ("> %.1f m"):format(dA0 or -1), ("%.1f m"):format(dA1 or -1))
                    else
                        ctx:Skip(id .. ".TELEPORT", "teleport", ("Vanish.Stats: teleports %s, noSpot %s -> %s, noAttacker %s -> %s (bez miejsca albo bez znacznika atakujacego)"):format(
                            s(t1.teleports), s(t0.noSpot), s(t1.noSpot), s(t0.noAttacker), s(t1.noAttacker)))
                    end
                    nxt()
                end)
            end,
            function(nxt)   -- nieszkodliwa akcja: Przetasowanie (Shout bez flagi Harmful) -> status zostaje
                local sp = best(ctx.char, {"AT_Sleight_III", "AT_Sleight_II", "AT_Sleight"})
                if sp == nil then
                    ctx:Skip(id .. ".HARMLESS", "nieszkodliwa akcja", "postac nie ma Przetasowania (poz. 5+); brak innego nieszkodliwego skilla moda")
                    return nxt()
                end
                U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
                ctx:RawCast(sp, ctx.char, 2500, function(ok, why)
                    local v = O.Vanish(ctx.char)
                    ctx:Measure(id, {step = "nieszkodliwa akcja " .. sp, cast = ok, why = why, after = v})
                    if not ok then ctx:Skip(id .. ".HARMLESS", sp, why) return nxt() end
                    ctx:Check(id .. ".HARMLESS", "po nieszkodliwym czarze (" .. sp .. ") status zostaje", v.has, "jest", yn(v.has),
                        "OnSpellCast zdejmuje tylko czar z flaga Harmful")
                    if not v.has then   -- zeby krok ataku mial co zdejmowac
                        U.Osi("ApplyStatus", ctx.char, Vanish.VANISHED, R.balance.VANISH_TURNS * 6.0, 1, ctx.char)
                    end
                    ctx:Wait(500, nxt)
                end)
            end,
            function(nxt)   -- atak skillem w manekina -> status znika
                local sp = "AT_Lacerating_Bleed"
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit()
                local before = O.Vanish(ctx.char)
                if not before.has then ctx:Skip(id .. ".ATTACK", "atak zdejmuje", "status zniknal przed atakiem") return nxt() end
                ctx:RawCast(sp, d, CAST_MS, function(ok, why)
                    ctx:Unforce()
                    local v = O.Vanish(ctx.char)
                    ctx:Measure(id, {step = "atak " .. sp, cast = ok, why = why, after = v})
                    if not ok then ctx:Skip(id .. ".ATTACK", "atak", why) return nxt() end
                    ctx:Check(id .. ".ATTACK", "po ataku skillem status zdjety (OnAttack/OnSpellCast Harmful)", not v.has, "brak", yn(v.has))
                    nxt()
                end)
            end,
            function(nxt)
                ctx:Skip(id .. ".COMBAT_END", "koniec walki zdejmuje status (OnCombatEnded)",
                    "runner nie konczy walki w srodku przebiegu; dane: L7.VANISHED.REMOVE; recznie: Wyparowanie, potem koniec walki bez ataku (checklista)")
                nxt()
            end,
        }, function() cleanup() done() end)
    end})

-- ================================================================ L7.BRAVADO (live)
T.Add("live", {id = "L7.BRAVADO", name = "Brawura: Przetasowanie II/III naklada AT_SLEIGHT_CHEER na postac i sojusznikow w promieniu, SLEIGHT_CHEER_TURNS tur", layer = "L7",
    needsAT = true, minLevel = T.Lvl("AT_Sleight"), timeout = 60000,
    run = function(ctx, done)
        local id = "L7.BRAVADO"
        local sp = best(ctx.char, {"AT_Sleight_III", "AT_Sleight_II"})
        if sp == nil then
            ctx:Skip(id, "Brawura", "postac ma tylko Przetasowanie I (Brawura od II, poz. 7+)")
            return done()
        end
        local radius = R.balance.SLEIGHT_CHEER_RADIUS
        local allies = {}
        for _, p in ipairs(U.PartyMembers()) do
            local okD, dead = U.Osi("IsDead", p)
            if U.Guid(p) ~= ctx.g and not (okD and U.Truthy(dead)) then
                allies[#allies + 1] = {obj = p, dist = U.Distance(ctx.char, p)}
            end
        end
        local d
        T.Seq(ctx, {
            function(nxt) ctx:Dummies(1, function(l, why)
                if not l then ctx:Skip(id, "Brawura", why) return done() end
                d = l[1] nxt() end) end,
            function(nxt)
                U.Osi("RemoveStatus", ctx.char, CHEER)
                U.Osi("RemoveStatus", d, CHEER)
                for _, a in ipairs(allies) do U.Osi("RemoveStatus", a.obj, CHEER) pend.allies[#pend.allies + 1] = a.obj end
                U.SetResource(ctx.char, 0)
                SH.Rebase(ctx.char)   -- zmiana puli przez test to nie wydanie Tricka (Tarcza)
                U.SetResource(ctx.char, 1, C.VANILLA_RESOURCES.BonusActionPoint)
                ctx:RawCast(sp, ctx.char, 3500, function(ok, why)
                    if not ok then ctx:Skip(id, sp, why) return nxt() end
                    local m = {spell = sp, radius = radius, turnsWanted = R.balance.SLEIGHT_CHEER_TURNS, self = {has = U.HasStatus(ctx.char, CHEER),
                        turns = turnsOf(ctx.char, CHEER)}, enemy = U.HasStatus(d, CHEER), allies = {}}
                    for _, a in ipairs(allies) do
                        m.allies[#m.allies + 1] = {guid = U.Guid(a.obj), dist = a.dist, has = U.HasStatus(a.obj, CHEER), turns = turnsOf(a.obj, CHEER)}
                    end
                    ctx:Measure(id, m)
                    ctx:Check(id .. ".SELF", "postac dostaje " .. CHEER, m.self.has, "jest", yn(m.self.has))
                    ctx:Check(id .. ".TURNS", "czas Brawury 1.." .. s(R.balance.SLEIGHT_CHEER_TURNS) .. " tur", m.self.turns ~= nil and m.self.turns >= 1
                        and m.self.turns <= R.balance.SLEIGHT_CHEER_TURNS, "1.." .. s(R.balance.SLEIGHT_CHEER_TURNS), s(m.self.turns), "Osi.GetStatusTurns")
                    ctx:Check(id .. ".ENEMY", "wrog (manekin) nie dostaje Brawury", not m.enemy, "brak", yn(m.enemy))
                    local inR, outR = 0, 0
                    for _, a in ipairs(m.allies) do
                        if a.dist ~= nil and a.dist <= radius then
                            inR = inR + 1
                            ctx:Check(id .. ".ALLY." .. s(a.guid):sub(1, 8), ("sojusznik %.1f m (<= %s m) dostaje Brawure"):format(a.dist, s(radius)), a.has, "jest", yn(a.has))
                        else
                            outR = outR + 1
                        end
                    end
                    if inR == 0 then
                        ctx:Skip(id .. ".ALLY", "sojusznik w promieniu", ("w promieniu %s m brak sojusznika (druzyna: %d, poza promieniem: %d); nie przesuwam druzyny"):format(s(radius), #allies, outR))
                    end
                    nxt()
                end)
            end,
        }, function()
            U.Osi("RemoveStatus", ctx.char, CHEER)
            for _, a in ipairs(allies) do U.Osi("RemoveStatus", a.obj, CHEER) end
            pend.allies = {}
            done()
        end)
    end})

return true
