-- Gwozdz programu: zabojstwo zdejmuje cooldown OncePerTurn (decyzja autora 2026-12-10; Mechanics/AimedReset.lua).
-- static: hak AT_Aimed_Kill i statusy w danych, lista KILL_RESET z rejestru, poziom haka = progresja; state: wybor wpisow cooldownu
-- (funkcje czyste na atrapie listy); live: prawdziwe zabojstwo Gwozdziem (manekin z 1 PW) -> hak, zdjecie cooldownu.
local U = Ext.Require("Core/Util.lua")
local R = Ext.Require("Core/Registry.lua")
local T = Ext.Require("Tests/TestRunner.lua")
local K = Ext.Require("Tests/CaseUtil.lua")
local TC = Ext.Require("Mechanics/TurnCounter.lua")
local AR = Ext.Require("Mechanics/AimedReset.lua")

local s, yn = K.s, K.yn
local CAST_MS = 4000

-- ---------------------------------------------------------------- static
T.Add("static", {id = "S.AIMED_RESET", name = "Gwozdz programu: hak zabojstwa, statusy, lista KILL_RESET", layer = "L3", run = function(ctx, done)
    local I = "S.AIMED_RESET."
    -- lista z flagi rejestru: wszystkie rangi Gwozdzia, nic wiecej
    local want = {"AT_Aimed", "AT_Aimed_II", "AT_Aimed_III"}
    local list = K.sorted(R.lists.KILL_RESET or {})   -- napis "a,b,c"
    ctx:Check(I .. "LIST", "KILL_RESET = rangi Gwozdzia", list == table.concat(want, ","), table.concat(want, ","), list)
    for _, sp in ipairs(want) do
        local cd = K.field(sp, "Cooldown")
        if cd ~= nil then ctx:Check(I .. "ONCE." .. sp, sp .. ": Cooldown OncePerTurn zostaje", s(cd) == "OncePerTurn", "OncePerTurn", s(cd)) end
    end
    K.exists(ctx, I .. "PASSIVE", AR.PASSIVE)
    K.checkField(ctx, I .. "CONTEXT", AR.PASSIVE, "StatsFunctorContext", {"OnDamage"})
    local cond = {"IsKillingBlow()", "Enemy()", "not Self()"}
    for _, sp in ipairs(want) do cond[#cond + 1] = "SpellId('" .. sp .. "')" end
    K.checkField(ctx, I .. "COND", AR.PASSIVE, "Conditions", cond)
    K.checkField(ctx, I .. "FUNCTOR", AR.PASSIVE, "StatsFunctors", {"ApplyStatus(SELF," .. AR.EV .. ",100,0)"}, {"ResetCooldowns"})
    K.checkField(ctx, I .. "HIDDEN", AR.PASSIVE, "Properties", {"IsHidden"})
    K.checkField(ctx, I .. "EV_FLAGS", AR.EV, "StatusPropertyFlags", {"DisableCombatlog", "DisableOverhead"})
    -- wpis w dzienniku walki (wydanie bez konsoli): status po zdjeciu cooldownu bez DisableCombatlog
    K.checkField(ctx, I .. "LOG_ENTRY", AR.STATUS, "StatusPropertyFlags", {"IgnoreResting"}, {"DisableCombatlog"})
    local lvl = (R.passives[AR.PASSIVE] or {}).poziom
    ctx:Check(I .. "LEVEL", "hak od poziomu Gwozdzia (rejestr)", lvl == (R.spells.AT_Aimed or {}).poziom, s((R.spells.AT_Aimed or {}).poziom), s(lvl))
    ctx:Check(I .. "MODE", "tryb domyslny remove (w grze zero nie odblokowywal skilla)", AR.MODE == "remove" and AR.MODES.zero == true, "remove", s(AR.MODE))
    done()
end})

-- ---------------------------------------------------------------- state
T.AddSync("state", {id = "ST.AIMED_RESET.PICK", name = "Gwozdz programu: wybor wpisow cooldownu do zdjecia", layer = "L3", check = function()
    local function e(proto, origin, cd) return {SpellId = {Prototype = proto, OriginatorPrototype = origin}, Cooldown = cd, CooldownType = "OncePerTurn"} end
    local list = {
        e("AT_Detonator", "AT_Detonator", 6.0),      -- Prestiz: tez OncePerTurn, nie rusza
        e("AT_Aimed_II", "AT_Aimed_II", 6.0),        -- Gwozdz II: zdjac
        e("AT_Aimed", "AT_Aimed", 0.0),              -- juz zero: tryb zero pomija
        e("Projectile_X", "AT_Aimed_III", 6.0),      -- po OriginatorPrototype: zdjac
        {Broken = true},                             -- wpis nieczytelny: pomija
    }
    local z = table.concat(AR.Pick(list, "zero"), ",")
    local r = table.concat(AR.Pick(list, "remove"), ",")
    local ok = z == "2,4" and r == "2,3,4" and AR.Matches(list[2]) and not AR.Matches(list[1]) and not AR.Matches(list[5])
    return ok and "PASS" or "FAIL", "zero 2,4 / remove 2,3,4", ("zero %s / remove %s"):format(z, r)
end})

-- ---------------------------------------------------------------- live
-- Prawdziwe zabojstwo: manekin z 1 PW, wymuszone trafienie, Gwozdz przez Osi.UseSpell. Hak w danych (OnDamage + IsKillingBlow)
-- -> AT_AIMED_KILL_EV -> AimedReset. Osi.UseSpell moze nie zapisywac cooldownu (omija go w walce): wtedy COOLDOWN = N/A.
local function best(char, list)
    for _, sp in ipairs(list) do if U.HasSpell(char, sp) then return sp end end
    return nil
end

T.Add("live", {id = "L3.AIMED_RESET", name = "Gwozdz programu: zabojstwo zdejmuje cooldown (hak + Lua)", layer = "L3", needsAT = true,
    minLevel = T.Lvl("AT_Aimed"), timeout = 40000 + 90000,
    run = function(ctx, done)
        local sp = best(ctx.char, {"AT_Aimed_III", "AT_Aimed_II", "AT_Aimed"})
        if sp == nil then ctx:Skip("L3.AIMED_RESET", "Gwozdz", "postac nie ma Gwozdzia programu") return done() end
        if not U.HasPassive(ctx.char, AR.PASSIVE) then
            ctx:Skip("L3.AIMED_RESET", "Gwozdz", "postac nie ma haka " .. AR.PASSIVE .. " (progresja poz. 5; !at_sync)")
            return done()
        end
        local function unroot()
            U.Osi("RemoveStatus", ctx.char, "AT_AIMED_ROOTED")
            U.Osi("RemoveStatus", ctx.char, "AT_AIMED_SLOWED")
        end
        ctx:Dummies(2, function(l, why)
            if not l then ctx:Skip("L3.AIMED_RESET", "Gwozdz", why) return done() end
            local d = l[2]
            ctx:FreshTurnFor(sp, function(ok, why2)
                if not ok then ctx:Skip("L3.AIMED_RESET", "swieza tura", why2) return done() end
                ctx:CleanDummy(d) ctx:PrepTricks() ctx:ForceHit() unroot()
                U.Osi("SetHitpoints", d, 1)
                local st0 = AR.Stats()
                local k0 = (TC.Stats() or {}).kills or 0
                ctx:RawCast(sp, d, CAST_MS, function(okc, whyc)
                    if not okc then ctx:Skip("L3.AIMED_RESET", "rzut", whyc) unroot() ctx:Unforce() return done() end
                    local st1 = AR.Stats()
                    local dead = ((TC.Stats() or {}).kills or 0) > k0 or (U.HP(d) or 1) <= 0
                    if not dead then
                        ctx:Skip("L3.AIMED_RESET", "zabojstwo", "cel przezyl (PW " .. s(U.HP(d)) .. ")")
                    else
                        ctx:Check("L3.AIMED_RESET.HOOK", "zabojstwo Gwozdziem: hak AT_Aimed_Kill -> AT_AIMED_KILL_EV",
                            (st1.kills or 0) == (st0.kills or 0) + 1, (st0.kills or 0) + 1, s(st1.kills))
                        local ty, val = U.SpellCooldown(ctx.char, sp)
                        local resets = (st1.resets or 0) - (st0.resets or 0)
                        if resets == 0 and (st1.empty or 0) > (st0.empty or 0) then
                            ctx:NA("L3.AIMED_RESET.COOLDOWN", "cooldown zdjety", "brak wpisu cooldownu po Osi.UseSpell (omija cooldown) - sprawdz recznie: drugi Gwozdz w turze")
                        else
                            ctx:Check("L3.AIMED_RESET.COOLDOWN", "cooldown Gwozdzia zdjety (brak wpisu albo 0)",
                                resets >= 1 and (ty == nil or (tonumber(val) or 0) <= 0), "zdjety", ("%s %s, resety +%d, tryb %s"):format(s(ty), s(val), resets, AR.MODE),
                                s((AR.Last() or {}).err))
                        end
                    end
                    unroot()
                    ctx:Unforce()
                    done()
                end)
            end)
        end)
    end})

return true
