# Szacunek DPR dwoch topowych buildow BG3 (bazy dla tools/balance_v7.py; metoda jak dawny balance_model.py):
# 4 tury, 1 cel, wartosci oczekiwane, KP 13/14/15/16 (poz. 1-4/5-8/9-11/12+), bron +0/+1/+2/+3 (1/5/9/12),
# bez Haste, eliksirow i przedmiotow "przy trafieniu". Poz. 13-20: dalej poziomy Wojownika (UnlockLevelCurve).

ACS = 0   # premia KP celu (boss: +3); ustawia tools/balance_v7.py
def ac(l): return (13 if l <= 4 else 14 if l <= 8 else 15 if l <= 11 else 16) + ACS
def ench(l): return 0 if l < 5 else 1 if l < 9 else 2 if l < 12 else 3
def prof(l): return 2 + (l - 1) // 4

def p_hit(bonus, kp, adv=False):
    need = kp - bonus  # trzeba wyrzucic >= need
    p = min(0.95, max(0.05, (21 - need) / 20))
    return 1 - (1 - p) ** 2 if adv else p

def p_crit(adv=False, threshold=20):
    p = max(0.0, min(1.0, (21 - threshold) / 20))
    return 1 - (1 - p) ** 2 if adv else p

def atk(bonus, kp, dice, flat, adv=False, crit_extra=0.0, crit_threshold=20):
    p = p_hit(bonus, kp, adv)
    pc = p_crit(adv, crit_threshold)
    return p * (dice + flat) + pc * (dice + crit_extra)

def throwzerker(l):
    # Barbarzynca 1-5 (Berserker 3, TB na 4, Extra Attack 5), Lotr 6-8 (Zlodziej 8), Wojownik 9-12 (Action Surge 10),
    # 13-20 Wojownik 5-12 (feat 14 -> Str 20, Extra Attack 2 = Wojownik 11 = poz. 19)
    kp, e, pb = ac(l), ench(l), prof(l)
    st = 3 + (1 if l >= 4 else 0)            # Str 17 -> 18 (TB +1)
    if l >= 12: st = 4                       # feat Wojownika 4 -> 19, mod +4
    if l >= 14: st = 5                       # Str 20
    tb = l >= 4
    rage = 2                                 # premia szalu wg poziomu Barbarzyncy (max 5) = +2
    dice = 3.5                               # bron rzucana k6
    flat = st * (2 if tb else 1) + rage + e
    bonus = st * (2 if tb else 1) + pb + e
    per = atk(bonus, kp, dice, flat)
    main = 1 if l < 5 else 2
    if l >= 19: main = 3
    out = []
    for t in range(4):
        n = main
        bonus_actions = 1 + (1 if l >= 8 else 0)
        if l >= 3:
            # T1: 1 akcja dodatkowa idzie na Szal (Frenzy); kolejne tury: rzut szalu
            n += (bonus_actions - 1) if t == 0 else bonus_actions
        if t == 0 and l >= 10: n += main      # Action Surge
        if l < 3: n = main                   # rage bez frenzy, akcja dodatkowa na rage
        out.append(n * per)
    return out

def gloom(l):
    # Lowca 1-5 (Archery 2, Gloom 3, SS 4, Extra Attack 5), Lotr 6-8 (Assassin 8), Wojownik 9-12 (Action Surge 10, feat 12)
    # 13-20 Wojownik 5-12 (feat 14, Extra Attack 2 na poz. 19). Dwie kusze reczne.
    kp, e, pb = ac(l), ench(l), prof(l)
    dx = 3 if l < 12 else 4
    if l >= 14: dx = 5
    archery = 2 if l >= 2 else 0
    dice = 3.5
    ss = l >= 4
    main = 1 if l < 5 else 2
    if l >= 19: main = 3
    sneak = 0 if l < 6 else 3.5 if l < 8 else 7.0
    out = []
    for t in range(4):
        adv = (t == 0 and l >= 8)            # Assassinate: przewaga na wrogach, ktorzy nie dzialali
        def best(flat_extra=0, off=False):
            fl = (0 if off else dx) + e + flat_extra
            b = dx + pb + e + archery
            a = atk(b, kp, dice, fl, adv)
            if ss:
                a = max(a, atk(b - 5, kp, dice, fl + 10, adv))
            return a
        dmg = main * best()
        dmg += best(off=True)                # atak druga reka (akcja dodatkowa)
        if t == 0 and l >= 3:
            dmg += best(flat_extra=4.5)      # Dread Ambusher: +1 atak, +1k8
        if t == 0 and l >= 10:
            dmg += main * best()             # Action Surge
        if sneak:
            ph = p_hit(dx + pb + e + archery - 5, kp, adv)
            dmg += sneak * (1.0 if t == 0 and l >= 8 else 0.7) * ph
        out.append(dmg)
    return out

def monk(l):
    # Mnich Otwartej Dloni 1-20, Tavern Brawler na 4 (Str 18), cecha na 8 (Str 20). Kostka sztuk walki k4/k6/k8/k10
    # (1/5/11/17, 17 = UnlockLevelCurve). Akcja: 1 cios (2 od poz. 5), akcja dodatkowa: Grad ciosow 2 ciosy (od 2).
    kp, e, pb = ac(l), ench(l), prof(l)
    st = 3 if l < 4 else 4 if l < 8 else 5
    tb = l >= 4
    die = 2.5 if l < 5 else 3.5 if l < 11 else 4.5 if l < 17 else 5.5
    flat = st * (2 if tb else 1) + e
    bonus = st * (2 if tb else 1) + pb + e
    per = atk(bonus, kp, die, flat)
    main = 1 if l < 5 else 2
    n = main + (2 if l >= 2 else 1)
    return [n * per] * 4

def fighter(l, haste=False):
    # Wojownik Mistrz bitewny 1-20, Archery, dwie kusze reczne, SS na 4, Zr 17 -> 19 (6) -> 20 (8).
    # Ataki na akcje: 1/2/3/4 (1/5/11/20 - 20 z UnlockLevelCurve). Action Surge: tura 1 od poz. 2, tury 1-2 od 17.
    # Kosci przewagi k8 (k10 od 10): 4 na walke, 1 na ture. Haste: +1 akcja kazdej tury.
    kp, e, pb = ac(l), ench(l), prof(l)
    dx = 3 if l < 6 else 4 if l < 8 else 5
    dice = 3.5
    main = 1 if l < 5 else 2 if l < 11 else 3 if l < 20 else 4
    sup = 0 if l < 3 else 4.5 if l < 10 else 5.5
    b = dx + pb + e + 2
    def best(off=False):
        fl = (0 if off else dx) + e
        a = atk(b, kp, dice, fl)
        if l >= 4:
            a = max(a, atk(b - 5, kp, dice, fl + 10))
        return a
    out = []
    for t in range(4):
        acts = 1 + (1 if haste else 0)
        if (t == 0 and l >= 2) or (t == 1 and l >= 17):
            acts += 1
        dmg = acts * main * best() + best(off=True)
        dmg += sup * p_hit(b - 5 if l >= 4 else b, kp)
        out.append(dmg)
    return out

def nightbringer(l, boss=False):
    # Mod Nightbringer (BG3Reference/Nightbringer). Cha 17 -> 18 (4) -> 20 (8), Ostrze z cienia: atak i obrazenia z Cha, typ Force.
    # Miecz dwureczny 2k6 + styl Great Weapon Fighting (~+1,3) od 4. Nightfall = bron + Nk4 (LevelMap Nightfall_NB438: 1k4..10k4),
    # wymaga Pietna Nocy i (przewagi albo sojusznika w 4 m). Ataki na akcje 1/2/3 (1/5/11). Bez akcji dodatkowej na obrazenia.
    # Od 3: tura 1 = Klatka ciemnosci (akcja; Pietno + Oslepienie = przewaga na cala walke; Oko Nocy: raz na krotki odpoczynek).
    # Poz. 1-2: na zmiane Mroczny wybuch (sztuczka 1k6 Force, Pietno) i Nightfall (sojusznik obok 80%).
    # boss=True: od 10 Polnocne lowy (raz na dlugi odpoczynek, akcja dodatkowa w turze 1): podatnosc na Force = obrazenia x2.
    kp, e, pb = ac(l), ench(l), prof(l)
    ch = 3 if l < 4 else 4 if l < 8 else 5
    nf = 2.5 * ((l + 1) // 2)                 # Nk4, N = 1,1,2,2,3...
    wd = 7.0 + (1.3 if l >= 4 else 0)
    dice = wd + nf
    flat = ch + e
    main = 1 if l < 5 else 2 if l < 11 else 3
    cant = 3.5 * (1 if l < 5 else 2 if l < 11 else 3 if l < 17 else 4)
    b = ch + pb + e
    if l < 3:
        nfall = atk(b, kp, dice, flat) * 0.8
        c = p_hit(b, kp) * cant + 0.05 * cant
        return [c, nfall, c, nfall]
    per = atk(b, kp, dice, flat, adv=True)
    mult = 2 if (boss and l >= 10) else 1
    return [0.0] + [main * per * mult] * 3

def nightbringer_equipped(l, loadout, realm_turns=0, style="two_weapon", boss=False):
    if loadout not in ("swords", "spear"):
        raise ValueError("loadout must be 'swords' or 'spear'")
    if not 0 <= realm_turns <= 4:
        raise ValueError("realm_turns must be between 0 and 4")
    if style not in ("two_weapon", "great_weapon", "none"):
        raise ValueError("style must be 'two_weapon', 'great_weapon', or 'none'")

    kp, pb = ac(l), prof(l)
    ch = 3 if l < 4 else 4 if l < 8 else 5
    nf = 2.5 * ((l + 1) // 2)
    balancing = -2 if l < 5 else -1 if l < 10 else 0
    main = 1 if l < 5 else 2 if l < 11 else 3
    critical_threshold = 19
    weapon_die = 3.5 if loadout == "swords" else 7.0
    if loadout == "spear" and style == "great_weapon" and l >= 4:
        weapon_die += 1.3

    def weapon_attack(adv, realm_active, offhand=False):
        penalty = -10 if loadout == "spear" and not realm_active else 0
        bonus = ch + pb + 3 + balancing + penalty
        flat = ch + 3 + balancing + penalty
        dice = weapon_die + nf
        if offhand and loadout == "swords":
            if style != "two_weapon" or l < 4:
                flat -= ch
        threshold = 18 if realm_active else critical_threshold
        return atk(bonus, kp, dice, flat, adv=adv, crit_threshold=threshold)

    cantrip = nightbringer(l)[0]
    out = []
    for t in range(4):
        realm_active = t >= 4 - realm_turns
        adv = realm_active or (l >= 3)
        if l < 3 and not realm_active:
            if t % 2 == 0:
                dmg = cantrip
            else:
                dmg = 0.8 * weapon_attack(False, False)
                if loadout == "swords":
                    dmg += 0.8 * weapon_attack(False, False, offhand=True)
        elif l >= 3 and t == 0 and not realm_active:
            # Cage of Darkness uses the action; Nightfall can still use the offhand.
            dmg = weapon_attack(True, False, offhand=True) if loadout == "swords" else 0.0
        else:
            dmg = main * weapon_attack(adv, realm_active)
            if loadout == "swords":
                dmg += weapon_attack(adv, realm_active, offhand=True)
            elif realm_active:
                # The full set's helmet lets Nightfall spend the bonus action in the Realm.
                dmg += weapon_attack(adv, realm_active)
        if boss and l >= 10:
            dmg *= 2
        out.append(dmg)
    return out

# dawny balance_model.py --v2 (decyzja 2026-12-01): zawsze 1 akcja, Show = pelna Cha, Moc maks. 3k4; lepszy z bez SS / z SS
AT_V2 = {1: 8.5, 2: 8.5, 3: 13.9, 4: 23.1, 5: 33.0, 6: 38.5, 7: 38.7, 8: 44.5, 9: 61.4, 10: 61.7, 11: 60.4, 12: 80.3,
         13: 83.9, 14: 84.1, 15: 84.7, 16: 114.4, 17: 111.4, 18: 112.6, 19: 114.3, 20: 172.4}
AT_V2_T1 = {1: 6.6, 2: 6.6, 3: 22.7, 4: 25.9, 5: 49.6, 6: 58.5, 7: 59.5, 8: 66.2, 9: 109.2, 10: 110.1, 11: 104.8,
            12: 148.1, 13: 156.6, 14: 157.6, 15: 158.5, 16: 188.7, 17: 201.8, 18: 206.5, 19: 207.5, 20: 317.3}

AT_NERF = {1: 8.5, 2: 8.5, 3: 13.3, 4: 15.2, 5: 27.9, 6: 35.4, 7: 36.2, 8: 40.2, 9: 54.9, 10: 56.6, 11: 54.4, 12: 64.9,
           13: 80.4, 14: 81.2, 15: 81.8, 16: 113.1, 17: 112.5, 18: 117.2, 19: 116.5, 20: 191.7}
AT_NERF_T1 = {1: 6.6, 2: 6.6, 3: 22.2, 4: 26.2, 5: 42.1, 6: 53.0, 7: 54.0, 8: 63.7, 9: 98.1, 10: 99.0, 11: 96.5,
              12: 124.0, 13: 145.1, 14: 146.0, 15: 146.9, 16: 177.7, 17: 195.9, 18: 199.7, 19: 200.6, 20: 315.4}

AT = {1: 8.5, 2: 8.5, 3: 13.9, 4: 23.1, 5: 33.0, 6: 37.7, 7: 38.2, 8: 43.5, 9: 61.4, 10: 85.4, 11: 87.2,
      12: 92.4, 13: 101.9, 14: 117.3, 15: 118.1, 16: 133.5, 17: 144.1, 18: 131.4, 19: 132.6, 20: 216.3}
AT_SS = {4: 17.0, 5: 29.1, 6: 38.5, 7: 38.7, 8: 44.5, 9: 57.7, 10: 83.6, 11: 93.0, 12: 107.3, 13: 119.2,
         14: 123.6, 15: 124.1, 16: 148.9, 17: 159.8, 18: 163.5, 19: 167.9}
AT_T1 = {1: 6.6, 3: 22.7, 4: 25.9, 5: 49.6, 6: 60.1, 7: 61.1, 8: 67.4, 9: 109.2, 10: 133.0, 11: 138.4, 12: 155.2,
         13: 169.8, 14: 170.7, 15: 171.7, 16: 195.4, 17: 197.6, 18: 199.2, 19: 200.2, 20: 341.3}

if __name__ == '__main__':
    print("poz | AT old | AT nerf | Throw | Gloom | Monk | Fight | F+Haste | top* | old/top | nerf/top | nerf/F+H | T1 nerf | T1 top* | T1 F+H")
    for l in range(1, 21):
        bl = {'throw': throwzerker(l), 'gloom': gloom(l), 'monk': monk(l), 'fight': fighter(l)}
        fh = fighter(l, haste=True)
        avg = {k: sum(v) / 4 for k, v in bl.items()}
        top = max(avg.values())
        t1top = max(v[0] for v in bl.values())
        old = max(AT[l], AT_SS.get(l, 0))
        nerf = AT_NERF[l]
        print(f"{l:3} | {old:6.1f} | {nerf:7.1f} | {avg['throw']:5.1f} | {avg['gloom']:5.1f} | {avg['monk']:4.1f} | {avg['fight']:5.1f} | "
              f"{sum(fh)/4:7.1f} | {top:5.1f} | {old/top*100:6.0f}% | {nerf/top*100:7.0f}% | {nerf/(sum(fh)/4)*100:7.0f}% | "
              f"{AT_NERF_T1[l]:7.1f} | {t1top:6.1f} | {fh[0]:6.1f}")
    print("* top = najlepszy z 4 buildow bez Haste")
    print()
    print("== Nightbringer: pelny Dreamvein set + bronie z new version chest ==")
    print("poz | miecze (Two-Weapon) | wlocznia poza Realm | wlocznia: 2 tury Realm | wlocznia: 4 tury Realm")
    for l in range(1, 21):
        swords = sum(nightbringer_equipped(l, "swords")) / 4
        spear_out = sum(nightbringer_equipped(l, "spear")) / 4
        spear_2r = sum(nightbringer_equipped(l, "spear", realm_turns=2)) / 4
        spear_4r = sum(nightbringer_equipped(l, "spear", realm_turns=4)) / 4
        print(f"{l:3} | {swords:17.1f} | {spear_out:18.1f} | {spear_2r:21.1f} | {spear_4r:21.1f}")
    print()
    print("== Decyzja v2: AT vs 4 topki vanilli i Nightbringer (model bazowy) ==")
    print("poz | AT v2 | top4 | v2/top4 | F+Haste | v2/F+H | NB base | NB boss | v2/NB | T1 v2 | T1 top4")
    for l in range(1, 21):
        bl = [throwzerker(l), gloom(l), monk(l), fighter(l)]
        top = max(sum(v) / 4 for v in bl)
        t1 = max(v[0] for v in bl)
        fh = sum(fighter(l, haste=True)) / 4
        nb, nbb = sum(nightbringer(l)) / 4, sum(nightbringer(l, boss=True)) / 4
        v = AT_V2[l]
        print(f"{l:3} | {v:5.1f} | {top:4.1f} | {v/top*100:6.0f}% | {fh:7.1f} | {v/fh*100:5.0f}% | {nb:4.1f} | {nbb:7.1f} | "
              f"{v/nb*100:4.0f}% | {AT_V2_T1[l]:5.1f} | {t1:6.1f}")
