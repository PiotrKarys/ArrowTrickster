"""Model balansu Arrow Trickster (dane po pakiecie 5): walka 4 tur, 1 cel, wartosci oczekiwane.
Uzycie (z katalogu projektu):
  python -I tools/balance_model.py                 tabela poziomow 5-19, build bez SS i z Sharpshooterem
  python -I tools/balance_model.py --levels 11,12   wybrane poziomy
  python -I tools/balance_model.py --levels 20 --skip T,P   poziom 20: bez --skip przeszukiwanie zajmuje kilka GB pamieci
  python -I tools/balance_model.py --boss           KP celu +3
  python -I tools/balance_model.py --nerf           propozycja 2026-12-01: maks. 2 akcje (bez +1 na 10), Show = pol Cha, Moc 1k4/2k4/3k4 (1/9/13)
  python -I tools/balance_model.py --v2             decyzja v2 2026-12-01: zawsze 1 akcja, Show = pelna Cha, Moc maks. 3k4 (bez 4k4 na 13), bez featu na 16
  python -I tools/balance_model.py --deto           warianty Detonatora (D-a kosc, D-b tiki, D-c1 zwrot 1 Tricka)
  python -I tools/balance_model.py --v4 [-v]       v1.0 / progresja v4: wybor A (Tempo / Showman), opcje B, pula+, BV2 i % topki (poz. 1-20)
  python -I tools/balance_model.py --skills [--levels ...]   tabela skill/poziom: dmg na uzycie, na Trick, % sredniej tury top4 (v4)
  python -I tools/balance_model.py --extra          kontrola (Przebijajacy, Toksyna, Niedola), Salwa na grupe, SS na skill
Zalozenia statystyk jak docs/sesja_2026-11-27_zestawienie.md (runda 2). Opis wynikow: docs/balans_2026-12-01.md.
Metoda: najlepsza sekwencja w turze (DFS z pamiecia), chciwie tura po turze (jak r6 z 28.11); szum okolo +-10%.
Pominiete: krytyk i zabojstwo jako szczeble drabinki, As, ciemnosc (Cienisty lucznik), wysoki teren, przedmioty."""

import sys, itertools
from functools import lru_cache

DOT = ('bleed', 'poison', 'burn')
DOT_DIE = [2.5]   # srednia k4 na tik poziomu I (analiza wkladu: 0 = bez obrazen z tikow)
LIGHT = ('bleed', 'poison', 'burn', 'bane', 'slow', 'exposed')


def params(L, build='base', acs=0):
    p = {}
    p['L'] = L
    p['prof'] = 2 if L < 5 else 3 if L < 9 else 4 if L < 13 else 5 if L < 17 else 6
    if build == 'ss':           # Sharpshooter na 4 zamiast premii do cech
        p['dex'] = 3 if L < 8 else 4 if L < 12 else 5
        p['cha'] = 3 if L < 16 else 4
        p['ss'] = L >= 4
    else:
        p['dex'] = 3 if L < 4 else 4 if L < 8 else 5
        p['cha'] = 3 if L < 12 else 4 if L < 16 else 5
        p['ss'] = False
    p['bow'] = 0 if L < 5 else 1 if L < 9 else 2 if L < 12 else 3
    p['ac'] = (13 if L < 5 else 14 if L < 9 else 15 if L < 12 else 16) + acs
    p['crit'] = 19 if L >= 12 else 20
    p['moc'] = 1 if L < 5 else 2 if L < 9 else 3 if L < 13 else 4
    p['mochalf'] = 1 if L < 13 else 2
    p['pool'] = (2 if L < 5 else 4 if L < 9 else 6 if L < 17 else 8) + (p['dex'] + p['cha']) // 4
    p['acts'] = 1 if L < 10 else 2 if L < 20 else 3
    p['rank'] = 1 if L < 6 else 2 if L < 11 else 3
    p['dur'] = 3 if L >= 15 else 2
    p['quick'] = (1, 1, 2, 4, 8) if L >= 16 else (1, 2, 4, 8)
    p['strsave'] = 2 if L < 9 else 3 if L < 13 else 4 if L < 17 else 5
    p['deto'] = None if L < 11 else (6, 2) if L < 15 else (8, 3) if L < 19 else (10, 4)
    return p


def phit(bonus, ac, crit, adv=False):
    h = c = 0
    for r in range(2, 21):
        if r >= crit:
            h += 1; c += 1
        elif r + bonus >= ac:
            h += 1
    h /= 20; c /= 20
    if adv:
        h = 1 - (1 - h) ** 2; c = 1 - (1 - c) ** 2
    return h, c


def phit_frac(bonus, ac, crit, adv=False):
    lo = int(bonus // 1); f = bonus - lo
    a = phit(lo, ac, crit, adv); b = phit(lo + 1, ac, crit, adv)
    return a[0] * (1 - f) + b[0] * f, a[1] * (1 - f) + b[1] * f


def ev(h, c, dice, flat):
    return (h - c) * (dice + flat) + c * (2 * dice + flat)


def pdeb(deb):
    q = 1.0
    for f, m, d, qq in deb:
        q *= (1 - qq)
    return 1 - q


def get(deb, fam):
    for x in deb:
        if x[0] == fam:
            return x
    return None


def put(deb, fam, m, d, q):
    lst = [x for x in deb if x[0] != fam]
    if q > 0.005 and d > 0:
        lst.append((fam, round(m, 2), d, round(min(q, 1.0), 2)))
    return tuple(sorted(lst))


def apply(deb, fam, qa, p, rank_new2):
    """Naklada rodzine z prawdopodobienstwem qa. rank_new2 = szansa wejscia od razu na II (Lacerating II/III)."""
    cur = get(deb, fam)
    d = p['dur']
    if fam == 'prone':
        return put(deb, 'prone', 1, 1, (cur[3] if cur else 0) + (1 - (cur[3] if cur else 0)) * qa)
    if cur:
        _, m, d0, q0 = cur
        m2 = m if fam == 'exposed' else m + (2 - m) * qa
        q2 = q0 + (1 - q0) * qa
        return put(deb, fam, m2, max(d0, d), q2)
    m = 1 + rank_new2
    return put(deb, fam, m, d, qa)


def tick(deb):
    dmg = 0; out = []
    for f, m, d, q in deb:
        if f in DOT:
            dmg += DOT_DIE[0] * m * q
        if d - 1 > 0:
            out.append((f, m, d - 1, q))
    return dmg, tuple(sorted(out))


def future(deb, left):
    v = 0
    for f, m, d, q in deb:
        if f in DOT:
            v += DOT_DIE[0] * m * q * min(d, left)
    return v


SK = {}  # kod -> (nazwa, poziom odblokowania)
SK.update({'L': ('Lacerating', 1), 'V': ('Salwa', 2), 'E': ('Echo', 4), 'A': ('Aimed', 5), 'S': ('Splitting', 5),
           'P': ('Piercing', 8), 'T': ('Teleporting', 9), 'D': ('Detonator', 11)})


def run(L, build='base', acs=0, turns=4, no=frozenset(), verbose=False, cmoc=1.0, opts=None):
    opts = opts or {}
    p = params(L, build, acs)
    if 'pool' in opts:
        p['pool'] = opts['pool']
    p['showcha'] = p['cha']
    if 'deto_from' in opts:
        df = opts['deto_from']
        p['deto'] = opts['deto_tuple'] if ('deto_tuple' in opts and L >= df) else None if L < df else (6, 2) if (opts.get('deto_single') or L < 15) else (8, 3) if L < 19 else (10, 4)
    if opts.get('nerf'):        # propozycja autora 2026-12-01: bez +1 akcji na 10 (maks. 2 akcje), Show = pol Cha, Moc wolniej
        p['acts'] = 1 if L < 20 else 2
        p['showcha'] = p['cha'] // 2
        p['moc'] = 1 if L < 9 else 2 if L < 13 else 3
        p['mochalf'] = p['moc'] / 2
    if opts.get('v2'):          # decyzja autora 2026-12-01 (v2): zawsze 1 akcja (bez +1 na 10 i 20), Show = pelna Cha, Moc bez wzrostu po 12
        p['acts'] = 1
        p['moc'] = min(p['moc'], 3)
        p['mochalf'] = 1
        if L >= 16:             # feat na 16 usuniety (decyzja 2026-12-01): cecha zostaje jak na 15
            p['cha'] = 3 if build == 'ss' else 4
    if opts.get('no_moc'):    # analiza wkladu Mocy
        p['moc'] = 0; p['mochalf'] = 0
    V4 = bool(opts.get('v4'))
    if V4:                      # v1.0 / progresja v4 (2026-12-02): 1 akcja, Moc 1k4/2k4/3k4, feat na 16 jest, Dlugi pokaz = opcja B
        p['acts'] = 1
        p['moc'] = min(p['moc'], 3)
        p['mochalf'] = 1
        p['dur'] = 3 if opts.get('longshow') else 2
        p['quick'] = (1, 2, 4, 8)
        p['deto'] = (10, 99) if L >= 10 else None    # 2k10 za kazdy moj debuff, bez limitu
        p['pool'] += opts.get('pool_add', 0)
    has_show = opts.get('showman', True)            # +Cha do trafienia 2.+ innego skilla ciagu
    rp = opts.get('rp')         # kara Rozpedu: ('disc', f) = 2. przyspieszony skill w turze x f; ('all', f) = kazdy przyspieszony od 16 x f
    sk = dict(SK)
    if V4:
        del sk['E']; sk['T'] = ('Teleporting', 3); sk['D'] = ('Detonator', 10)
    avail = [k for k, (n, lv) in sk.items() if L >= lv and k not in no]
    if opts.get('basic'):       # zwykly atak lukiem: akcja, 0 Trickow, bez Mocy, neutralny dla Show
        avail.append('W')
    W_dice = 4.5
    W_flat = p['dex'] + p['bow']
    SS = 10 if p['ss'] else 0
    gfL = L >= 20
    results = []

    def attack_bonus(show, aimed1):
        b = p['prof'] + p['dex'] + p['bow'] + (p['showcha'] if show else 0) - (5 if p['ss'] else 0) - (1 if aimed1 else 0)
        return b

    def skill(k, st, slot):
        """Zwraca (dmg_teraz, nowy_stan) albo None. st: dict."""
        acts, qn, tr, chain, clen, show4, rungs, once, deb, echo, gf, ba, adv1, sleightbuf, zused, gfused, nsk, gshow, bowact, bowused = st
        if k in ('A', 'D', 'T') and k in once:
            return None
        if k == 'T' and p.get('tele_used'):
            return None
        if V4:
            cost = {'L': 1, 'V': 2, 'A': opts.get('aimed_cost', 2), 'S': 1, 'P': 2, 'T': 1, 'D': 3, 'W': 0}[k]
        else:
            cost = {'L': opts.get('lac_cost', 1), 'V': 1, 'E': 1, 'A': 2, 'S': opts.get('split_cost', 0), 'P': 2, 'T': 2, 'D': opts.get('deto_cost', 0), 'W': 0}[k]
        if k == 'W' and slot != 'act':
            return None
        if slot == 'act' and k in opts.get('free_act', ()):   # wariant: skill za 0 Trickow, gdy uzyty za akcje
            cost = 0
        p3 = 1.0
        if k == 'D':
            if p['deto'] is None or (slot == 'act' and acts < 1) or (slot == 'q' and not opts.get('deto_quick'))                     or (slot == 'ba' and (not opts.get('deto_ba') or (ba < 1 and not opts.get('deto_free')))):
                return None
            cnt = sum(x[3] for x in deb)
            if V4:              # warunek v4: 3 rozne moje DoT-y (Krwawienie, Trucizna, Plonienie) na celu
                for f in DOT:
                    x = get(deb, f); p3 *= (x[3] if x else 0)
                if p3 < 0.3:
                    return None
            elif cnt < (1.4 if opts.get('deto_exact') else 1.8):
                return None
        bowfree = bool(bowact) and k not in ('W', 'D')   # A4: Detonator poza Uklonem
        sur = 0
        if slot == 'ba':                   # wariant: Detonator za akcje bonusowa
            acts2, qn2, gf2 = acts, qn, gf
        elif slot == 'act':
            if acts < 1:
                return None
            acts2, qn2, gf2 = acts - 1, qn, gf
        else:
            if L < opts.get("quick_from", 3):
                return None
            acts2, qn2 = acts, qn + 1
            if gf > 0:
                sur = 0; gf2 = gf - 1
                if V4:          # Wielki final v4: 0/0/0, potem 1/2/4/8 (darmowe uzycia nie przesuwaja progu)
                    qn2 = qn
            else:
                tbl = (1, 4, 8) if (V4 and gfused and not opts.get('gf_old')) else p['quick']   # A2: po 3 darmowych 1/4/8
                sur = tbl[min(qn, len(tbl) - 1)]; gf2 = gf
        if bowfree:             # Uklon: nastepny skill bez kosztu Trickow i bez doplaty (A4); bow_nosur = doplata dalej platna
            cost = 0
            if opts.get('bow_waive'):       # stara wykladnia (przed A4): Uklon zwalnia tez z doplaty
                sur = 0
        if tr + 1e-9 < cost + sur:
            return None
        tr2 = tr - cost - sur
        # Show
        repeat = k in chain
        if k == 'W':
            if V4:              # v4: zwykly atak zeruje Show
                chain2, clen2, showb = frozenset(), 0, False
            else:
                chain2, clen2, showb = chain, clen, False
        elif repeat and not gshow:
            chain2, clen2, showb = frozenset(), 0, False
        else:
            showb = clen >= 1 and L >= 3 and has_show
            chain2, clen2 = chain | {k}, clen + 1
            if opts.get('show_refund') and has_show and clen2 == 2:   # dzwignia: 2. inny skill ciagu zwraca N Trickow
                tr2 += opts['show_refund']
        grand = L >= 18 and clen2 >= 5
        pd = pdeb(deb)
        qexp = get(deb, 'exposed')[3] if get(deb, 'exposed') else 0
        dmg = 0
        deb2 = deb
        echo2 = echo
        once2 = once | ({k} if k in ('A', 'D', 'T') else set())
        hbonus = sleightbuf
        adv = adv1
        dmg0, tr0, deb0, echo0 = dmg, tr2, deb2, echo2
        if k in ('L', 'V', 'E', 'A', 'S', 'W'):
          bestopt = None
          for ssflag in ((True, False) if p['ss'] else (False,)):
            SSv = 10 if ssflag else 0
            b = attack_bonus(showb, k == 'A' and p['rank'] == 1) + hbonus + (0 if ssflag or not p['ss'] else 5)
            h0, c0 = phit_frac(b, p['ac'], p['crit'], adv)
            h1, c1 = phit_frac(b + 1, p['ac'], p['crit'], adv)
            h = h0 * (1 - qexp) + h1 * qexp; c = c0 * (1 - qexp) + c1 * qexp
            mocd = 2.5 * p['moc'] * pd
            gflat = p['cha'] if grand else 0
            if k == 'W':
                dmg = ev(h, c, W_dice, W_flat + SSv)
                tr2 += h if V4 else opts.get('basic_trick', 0)   # v4: +1 Trick tylko przy trafieniu
            elif k == 'L':
                dmg = ev(h, c, W_dice + (0 if opts.get('lac_nomoc') else mocd), W_flat + SSv + gflat - opts.get('lac_pen', 0))
                tr2 += h * pd * opts.get('lac_refund_f', 1.0)   # zwrot: cel mial moj debuff
                fam = choose_fam(deb, ('bleed', 'poison', 'burn', 'bane', 'exposed', 'slow'))
                deb2 = apply(deb, fam, h * 0.91, p, pd if p['rank'] >= 2 else 0)
                if p['rank'] == 3 and h > 0.5:     # III: +1 tura wszystkim moim
                    deb2 = tuple(sorted((f, m, d + 1, q) for f, m, d, q in deb2))
            elif k == 'S':
                dmg = ev(h, c, W_dice + mocd, max(1, W_flat - 2) + SSv + gflat)
                deb2 = apply(deb, 'slow', h * 0.91, p, 0)
            elif k == 'E':
                dmg = ev(h, c, W_dice + mocd, W_flat + SSv + gflat)
                if opts.get('echo_refund'):        # wariant: zwrot jak Lacerating
                    tr2 += h * pd * opts.get('echo_refund_f', 1.0)
                frac = opts.get('echo_frac', {1: 0.25, 2: 0.5, 3: 0.75})[p['rank']]
                echo2 = (frac, round(h, 2))
            elif k == 'A':
                kd = {1: 2, 2: 3, 3: 4}[p['rank']] + opts.get('aimed_kd', 0)   # wariant: -1 kosc celowania
                if V4:          # 1k8 + poziom + 2 x Zr + kosci celowania (bez premii skilli)
                    dmg = ev(h, c, W_dice + kd * 4.5 + mocd, L + 2 * p['dex'] + SSv + gflat)
                else:
                    dmg = ev(h, c, W_dice + kd * 4.5 + mocd, W_flat + L + p['dex'] + SSv + gflat)
            elif k == 'V':
                half = p['rank'] == 1
                md = 2.5 * (p['mochalf'] if half else p['moc']) * pd
                if V4:          # v1.0 (A6): 1k6 + premia AT_SkillBonus, BEZ Zr
                    dmg = ev(h, c, 3.5 + md, p['bow'] + SSv + gflat)
                else:
                    dmg = ev(h, c, W_dice + md, p['bow'] + SSv + gflat)
                sets = [('bleed', 'slow'), ('poison', 'exposed')] + ([('burn', 'bane')] if p['rank'] == 3 else [])
                best = max(sets, key=lambda s: sum(1 for f in s if not get(deb, f)) * 2 + sum(1 for f in s if f in DOT))
                for f in best:
                    deb2 = apply(deb2, f, h * opts.get('salwa_q', 0.91), p, 0)
            cand = (dmg + h * 5, dmg, tr2, deb2, echo2)
            if bestopt is None or cand[0] > bestopt[0]:
                bestopt = cand
            dmg, tr2, deb2, echo2 = dmg0, tr0, deb0, echo0
          dmg, tr2, deb2, echo2 = bestopt[1], bestopt[2], bestopt[3], bestopt[4]
          adv = False
        elif k == 'P':
            dc = 8 + p['prof'] + p['cha']
            pf = min(0.95, max(0.05, (dc - p['strsave'] - 1) / 20))
            dmg = (3.5 + p['dex'] if V4 else W_dice) + p['bow'] + 2.5 * p['moc'] * pd + (p['cha'] if grand else 0)
            absent = [f for f in LIGHT if not get(deb, f)]
            if absent:
                fam = next((f for f in DOT if f in absent), absent[0])
                deb2 = apply(deb2, fam, pf * len(absent) / 6, p, 0)
            deb2 = apply(deb2, 'prone', pf, p, 0)
        elif k == 'T':
            dmg = 2.5 if V4 else 0      # v4: 1k4 od mocy zawsze, bez Mocy
        elif k == 'D':
            die, lim = p['deto']
            die += opts.get('deto_die', 0)
            cnt = sum(x[3] for x in deb)
            if V4:                # warunkowo na 3 DoT-ach: 2k10 za kazdy moj debuff + pozostale tiki + Moc, potem czyszczenie
                other = sum(x[3] for x in deb if x[0] not in DOT)
                ticks = sum(2.5 * m * d for f, m, d, q in deb if f in DOT)
                dmg = p3 * (2 * (die + 1) / 2 * (3 + other) + ticks + 2.5 * p['moc'] + (p['cha'] if grand else 0))
                deb2 = tuple(sorted((f, m, d, round(q * (1 - p3), 2)) for f, m, d, q in deb if f != 'prone' and q * (1 - p3) > 0.005))
            else:
                nd = opts.get('deto_n', 2)     # kosci na debuff (dane: 2)
                if opts.get('deto_exact'):     # rozklad liczby debuffow (kazdy z wlasnym q), Detonator tylko przy >= 2
                    dist = [1.0]
                    for x in deb:
                        q = x[3]; nxt = [0.0] * (len(dist) + 1)
                        for i, v in enumerate(dist):
                            nxt[i] += v * (1 - q); nxt[i + 1] += v * q
                        dist = nxt
                    dmg = sum(pk * nd * (die + 1) / 2 * min(i, lim) for i, pk in enumerate(dist) if i >= 2)
                else:
                    dmg = nd * (die + 1) / 2 * min(cnt, lim)
                dmg += 2.5 * p['moc'] * pd + (p['cha'] if grand else 0)
                if opts.get('deto_dot') and (opts.get('deto_dot') != 'r1' or p['deto'][0] == 6):
                    dmg += sum(2.5 * m * q * d for f, m, d, q in deb if f in DOT)
                if opts.get('deto_refund'):
                    tr2 += max(0, min(cnt, lim) - 1)
                if opts.get('deto_flat'):
                    tr2 += 1
                if opts.get('deto_keep'):      # wariant: II spada do I zamiast czyszczenia
                    deb2 = tuple(sorted((f, 1, d, q) for f, m, d, q in deb if f != 'prone'))
                else:
                    deb2 = ()
        if rp and L >= 16 and (gf == 0 or opts.get("gf_pen")) and (slot == 'q' or rp[0] == 'every_flat') and (rp[0] in ('all', 'all_flat', 'every_flat') or qn == 1):
            if rp[0].endswith('flat'):   # stala kara (np. 1k4 = 2,5) odjeta od trafienia
                hh = locals().get('h', 1.0) if k in ('L', 'V', 'E', 'A', 'S') else 1.0
                dmg = max(0.0, dmg - rp[1] * hh)
            else:
                dmg *= rp[1]
        # drabinka: 4. inny skill w Show
        acts3, rungs2, ba2, show42 = acts2, rungs, ba - (1 if slot == 'ba' and not opts.get('deto_free') else 0), show4
        if L >= opts.get('ladder_from', 5) and clen2 >= 4 and not show4:
            show42 = True
            if rungs == 0:
                acts3 = min(p['acts'], acts2 + 1)
            elif rungs == 1:
                ba2 = ba + 1
            else:
                tr2 = min(p['pool'], tr2 + 1)
            rungs2 = rungs + 1
        tr2 = min(p['pool'], tr2)
        return dmg, (acts3, qn2, round(tr2, 2), chain2, clen2, show42, rungs2, frozenset(once2), deb2, echo2, gf2, ba2,
                     adv, sleightbuf, zused, gfused, nsk + 1, gshow, (0 if bowfree else bowact), bowused)

    gf_active = [False]

    def choose_fam(deb, order):
        for f in order:
            if not get(deb, f):
                return f
        lows = [x for x in deb if x[0] in DOT]
        return min(lows, key=lambda x: x[1])[0] if lows else order[0]

    left = [turns]

    @lru_cache(maxsize=None)
    def best(st):
        acts, qn, tr, chain, clen, show4, rungs, once, deb, echo, gf, ba, adv1, sleightbuf, zused, gfused, nsk, gshow, bowact, bowused = st
        # wartosc konca tury: przyszle tiki + powrot Echa + Moc w nastepnej turze
        tl = left[0] - 1
        endv = future(deb, tl + 1) + (echo[0] * (W_dice + W_flat) * echo[1] if echo else 0) \
            + (cmoc * 2.5 * p['moc'] * pdeb(deb) if tl > 0 else 0) + (opts.get('tval', 0) * tr * min(tl, 1))
        bestv, bestseq = endv, ()
        # akcja bonusowa: Szybka reka (raz na walke), Wielki final (raz na walke)
        if ba > 0 and L >= opts.get('sleight_from', 3) and not zused:
            tr2 = min(p['pool'], tr + p['cha'])
            sb = 2.5 if L >= 6 else 0
            v, s = best((acts, qn, round(tr2, 2), chain, clen, show4, rungs, once, deb, echo, gf, ba - 1, adv1, sb, True, gfused, nsk, gshow, bowact, bowused))
            if v > bestv:
                bestv, bestseq = v, ('Z',) + s
        if ba > 0 and gfL and not gfused:
            v, s = best((acts, qn, tr, chain, clen, show4, rungs, once, deb, echo, opts.get('gf_n', 4), ba - 1, adv1, sleightbuf, zused, True, nsk, 1, bowact, bowused))
            if v > bestv:
                bestv, bestseq = v, ('G',) + s
        if ba > 0 and opts.get('bow') and L >= 3 and not bowused:     # Uklon (opcja B v4): akcja bonusowa, raz na walke
            v, s = best((acts, qn, tr, chain, clen, show4, rungs, once, deb, echo, gf, ba - 1, adv1, sleightbuf, zused, gfused, nsk, gshow, 1, True))
            if v > bestv:
                bestv, bestseq = v, ('B',) + s
        for k in avail:
            slots = ['act'] if acts > 0 else ['q']
            if acts > 0 and k != 'D' and p['deto'] and 'D' not in once:
                slots = ['act', 'q']
            if k == 'D':
                slots = (['act'] if acts > 0 else []) + (['q'] if opts.get('deto_quick') else []) + (['ba'] if opts.get('deto_ba') and (ba > 0 or opts.get('deto_free')) else [])
            for sl in slots:
                r = skill(k, st, sl)
                if r is None:
                    continue
                d, st2 = r
                v, s = best(st2)
                if d + v > bestv:
                    bestv, bestseq = d + v, (('X' if sl == 'ba' else k if sl == 'act' else k.lower()),) + s
        return bestv, bestseq

    tr = p['pool']; deb = (); echo = None; total = 0; zused = False; gfused = False; sb_left = 0; bowused = False
    has_tempo = bool(opts.get('tempo')) and L >= 3
    prev_end = None
    used_w = False
    for t in range(turns):
        left[0] = turns - t
        best.cache_clear()
        # poczatek tury: Tempo, powrot Echa
        before = tr
        if V4:                     # Tempo v4: 1. tura +1, potem +3 (koniec poprzedniej z 0) / +2; zwykly atak kasuje
            tempo = 0 if not has_tempo else 1 if t == 0 else 0 if used_w else (3 if prev_end < 0.5 else 2)
            if not has_tempo and t > 0 and opts.get('show_income'):   # dzwignia: Showman bez Tempa daje +N na poczatku tury
                tempo = opts['show_income']
            tr = min(p["pool"], tr + tempo)
        else:
            tempo = 1 if t == 0 else ((3 if L >= 14 else 2) if prev_end < 0.5 else (2 if L >= 14 else 1))
            if t > 0 and used_w:       # zwykly atak kasuje Tempo na nastepna ture (koncept pkt 3)
                tempo = 0
            tempo = 0 if L < opts.get("tempo_from", 1) else tempo
            tr = min(p["pool"], tr + tempo + (opts.get('tempo_add', 0) if t > 0 else 0))
        imm = 0
        if echo:
            frac, qh = echo
            imm += frac * (W_dice + W_flat) * qh
            if p['rank'] == 3:
                imm += 2.5 * p['moc'] * pdeb(deb) * qh
                deb = tuple(sorted((f, m, d, round(q * (1 - qh), 2)) for f, m, d, q in deb if q * (1 - qh) > 0.005))
            else:
                deb = tuple(sorted((f, (m if f in ('exposed', 'prone') else m + (2 - m) * qh), max(d, p['dur']) if f != 'prone' else d, q)
                                   for f, m, d, q in deb))
            echo = None
        adv1 = (L >= 17 and (before if V4 else tr) < 0.5)   # Ostatni trik (v4: stan przed Tempo)
        gf_active[0] = False
        st = (p['acts'], 0, round(tr, 2), frozenset(), 0, False, 0, frozenset(), deb, None, 0, 1, adv1, (2.5 if sb_left > 0 else 0), zused, gfused, 0, 0, 0, bowused)
        sb_left = max(0, sb_left - 1)
        v, seq = best(st)
        # odtworzenie sekwencji (z efektami)
        cur = st; dmg = 0
        for k in seq:
            if k == 'Z':
                a = list(cur); a[2] = round(min(p['pool'], a[2] + p['cha']), 2); a[11] -= 1; a[13] = 2.5 if L >= 6 else 0; a[14] = True
                cur = tuple(a); zused = True; sb_left = 1 if L >= 6 else 0; continue
            if k == 'G':
                a = list(cur); a[10] = opts.get('gf_n', 4); a[11] -= 1; a[15] = True; a[17] = 1; cur = tuple(a); gfused = True; gf_active[0] = True; continue
            if k == 'B':
                a = list(cur); a[11] -= 1; a[18] = 1; a[19] = True; cur = tuple(a); bowused = True; continue
            d, cur = skill('D', cur, 'ba') if k == 'X' else skill(k.upper(), cur, 'act' if k.isupper() else 'q')
            dmg += d
        tr = cur[2]; deb = cur[8]; echo = cur[9]
        used_w = 'W' in seq
        if opts.get('deto_combat') and 'X' in seq:
            p['deto'] = None
        if V4 and ('T' in seq or 't' in seq):     # Strzal teleportujacy: raz na walke
            p['tele_used'] = True
        # tura celu: tiki
        tk, deb = tick(deb)
        total += imm + dmg + tk
        prev_end = tr
        results.append(dict(t=t + 1, seq=''.join(seq), dmg=round(imm + dmg + tk, 1), tr_end=round(tr, 1), n=cur[16]))
        # Szybka reka II: premia trwa 2 tury (uproszczenie: tylko tura uzycia i nastepna)
    return total / turns, results, p


def fmt(res):
    return ' | '.join(f"T{r['t']}:{r['seq']}={r['dmg']}" for r in res)



def extra_report():
    def pf(dc, s, dis=False):
        f = min(0.95, max(0.05, (dc - s - 1) / 20)); return 1-(1-f)**2 if dis else f
    print("== Przebijajacy: szansa porazki rzutu na Sile (ST = 8 + biegl. + Cha) ==")
    for L in (8,11,13,16,20):
        p=params(L); dc=8+p['prof']+p['cha']
        row=[f"Str+{s}: {pf(dc,s):.0%}/{pf(dc,s,True):.0%}" for s in (1,3,5,8)]
        print(f"L{L} ST {dc}: " + '  '.join(row) + "   (zwykle / z utrudnieniem, np. cel juz powalony)")
    print()
    print("== Toksyna: utrudnienie wroga na atak (spadek trafien przeciwnika) ==")
    for name,atk,ac in (("Akt 1",5,16),("Akt 2",7,17),("Akt 3",9,18),("boss Akt 3",11,19)):
        h=phit(atk,ac,20)[0]; hd=phit(atk,ac,20,False)
        h2=1-(1-h)  # placeholder
        # disadvantage: both rolls must hit
        hd=h*h
        print(f"{name}: wrog +{atk} vs KP {ac}: trafia {h:.0%} -> z utrudnieniem {hd:.0%}  (obrazenia wroga -{1-hd/h:.0%})")
    for name,atk,ac in (("Akt 3",9,18),):
        h=phit(atk,ac,20)[0]
        for bane in (2.5,3.5):
            hb=phit_frac(atk-bane,ac,20)[0]
            print(f"{name}: Niedola -{bane}: trafia {h:.0%} -> {hb:.0%} (-{1-hb/h:.0%})")
    print()
    print("== Salwa na grupe: obrazenia na 1 Trick (cel 2.+ w Show), bez SS / z SS (-5/+10) ==")
    for L in (5,9,12,16,20):
        p=params(L); pss=params(L,'ss')
        for lab,pp,ss in (("bez SS",p,0),("SS",pss,1)):
            b=pp['prof']+pp['dex']+pp['bow']+pp['cha']-(5 if ss else 0)
            h,c=phit(b,pp['ac'],pp['crit'])
            md=2.5*(pp['mochalf'] if pp['rank']==1 else pp['moc'])
            per=ev(h,c,4.5+md,pp['bow']+(10 if ss else 0))
            print(f"L{L} {lab:6s}: trafienie {h:.0%}, na cel {per:5.1f}, 3 cele {3*per:5.1f}, 4 cele {4*per:5.1f}  (+2 debuffy na cel, 91%)")
    print()
    print("== Pojedynczy skill (Lacerating, 2.+ w Show, cel z debuffem): bez SS vs z SS ==")
    for L in (5,9,12,16,20):
        for bl in ('base','ss'):
            pp=params(L,bl); W=4.5+2.5*pp['moc']; flat=pp['dex']+pp['bow']
            out=[]
            for ssf in ((False,True) if pp['ss'] else (False,)):
                b=pp['prof']+pp['dex']+pp['bow']+pp['cha']-(5 if ssf else 0)
                h,c=phit(b,pp['ac'],pp['crit'])
                out.append(f"{'SS' if ssf else 'bez'} {ev(h,c,W,flat+(10 if ssf else 0)):5.1f} ({h:.0%})")
            print(f"L{L} build {bl:4s}: " + ' | '.join(out))
    print()
    print("== Koszt netto Laceratinga na celu z debuffem (zwrot przy trafieniu) ==")
    for L in (3,5,12):
        p=params(L); b=p['prof']+p['dex']+p['bow']+p['cha']; h=phit(b,p['ac'],p['crit'])[0]
        print(f"L{L}: trafienie {h:.0%} -> koszt netto {1-h:.2f} Tricka")


# Pakiet "balans v2 + rdzen" (decyzje autora 2026-12-01, rundy 1-4; docs/projekt_balans_v2.md v4).
# Tempo +1 (ranga I) liczone na poz. 3-9 przez bv2_opts(L). Zwykly atak pominiety od poz. 3 (gracz racjonalny).
BV2 = {'v2': 1, 'deto_exact': 1, 'lac_refund_f': 0, 'echo_frac': {1: 0.5, 2: 0.75, 3: 1.0}, 'split_cost': 1, 'deto_dot': 1,
       'deto_ba': 1, 'deto_free': 1, 'deto_from': 10, 'deto_cost': 1, 'deto_tuple': (10, 9), 'deto_combat': 1,
       'rp': ('all_flat', 4.5), 'quick_from': 4, 'tempo_from': 3, 'sleight_from': 4, 'salwa_q': 0.70}


def bv2_opts(L):
    o = dict(BV2)
    if 3 <= L <= 9:
        o['tempo_add'] = 1
    if L < 3:
        o['basic'] = 1; o['basic_trick'] = 1
    return o


# v1.0 / progresja v4 (2026-12-02). Wybor A na 3: 'tempo' albo 'show' (druga opcja na 9 -> od 9 oba).
# Opcje B liczone: 'bow' (Uklon), 'long' (Dlugi pokaz); Kurtyna (obrona) i Publicznosc (1 cel: ok. 0) = 'none'.
def v4_opts(L, a='tempo', b=(), pool_add=0, income=0, refund=0, ladder5=False):
    both = L >= 9
    tempo = (a == 'tempo' or both) and L >= 3
    o = {'v4': 1, 'tempo': tempo, 'showman': (a == 'show' or both) and L >= 3, 'lac_refund_f': 0, 'salwa_q': 0.70,
         'deto_ba': 1, 'deto_free': 1, 'deto_combat': 1, 'quick_from': 4, 'sleight_from': 4, 'ladder_from': 8, 'gf_n': 3,
         'bow': 'bow' in b and L >= 3, 'longshow': 'long' in b and L >= 3}
    if not tempo:               # zwykly atak (+1 Trick przy trafieniu); z Tempem pominiety (kasuje Tempo: gracz racjonalny)
        o['basic'] = 1
    if pool_add and 3 <= L <= 8:
        o['pool_add'] = pool_add
    if income and 3 <= L <= 8:
        o['show_income'] = income
    if refund and 3 <= L <= 8 and not tempo:
        o['show_refund'] = refund
    if ladder5:
        o['ladder_from'] = 5
    return o


# Srednia z 4 tur topek vanilli bez Haste (docs/BAZY_PORÓWNAWCZE.md, tools/vanilla_top_model.py): Throwzerker, Gloom/Assassin,
# wojownik lucznik, mnich; plus wojownik + Haste i Nightbringer (bez Polnocnych lowow).
BASES = {  # poz: (throw, gloom, fighter, fighter_haste, monk, nb)
    1: (5.7, 6.8, 7.8, 12.9, 7.4, 4.7), 2: (5.7, 7.8, 9.1, 14.2, 11.1, 4.7), 3: (10.0, 10.0, 12.5, 17.5, 11.1, 10.7),
    4: (21.6, 18.0, 19.7, 28.1, 28.7, 12.8), 5: (38.4, 30.8, 35.1, 54.7, 48.2, 31.6), 6: (38.4, 32.2, 39.8, 62.3, 48.2, 31.6),
    7: (38.4, 32.2, 39.8, 62.3, 48.2, 35.4), 8: (52.3, 38.8, 44.7, 70.4, 55.8, 37.7), 9: (55.9, 43.9, 50.5, 79.5, 59.6, 43.8),
    10: (63.3, 51.8, 51.2, 80.2, 59.6, 43.8), 11: (63.3, 51.8, 69.3, 112.9, 63.6, 71.8), 12: (67.4, 60.0, 72.7, 118.3, 67.4, 74.0),
    13: (67.4, 63.4, 77.8, 126.7, 67.4, 80.9), 14: (75.4, 68.9, 77.8, 126.7, 67.4, 80.9), 15: (75.4, 68.9, 77.8, 126.7, 67.4, 87.1),
    16: (75.4, 68.9, 77.8, 126.7, 67.4, 87.1), 17: (75.4, 72.1, 96.0, 148.1, 71.4, 93.8), 18: (75.4, 72.1, 96.0, 148.1, 71.4, 93.8),
    19: (97.6, 95.6, 96.0, 148.1, 71.4, 100.0), 20: (97.6, 95.6, 122.0, 191.5, 71.4, 100.0)}


def top4(L):
    t = BASES[L]
    return max(t[0], t[1], t[2], t[4])


TVALS = (0, 1, 2, 3, 4, 6)


def vbest(L, o, acs=0, skip=frozenset()):
    """Chciwie tura po turze, ale z wartoscia Tricka zostawionego na koniec tury (tval); bierze najlepszy wynik 4 tur.
    Gracz racjonalny nie wydaje calej puli w 1. turze, gdy nie ma Tempa (Showman bez Tempa na 3-8)."""
    out = None
    for tv in TVALS:
        r = run(L, 'base', acs=acs, no=skip, opts=dict(o, tval=tv))
        if out is None or r[0] > out[0]:
            out = r
    return out


def v4_report(levels, acs=0, skip=frozenset(), verbose=False):
    cols = [('Tempo', 'tempo', ()), ('Showman', 'show', ()), ('T+Uklon', 'tempo', ('bow',)), ('S+Uklon', 'show', ('bow',)),
            ('T+Dlugi', 'tempo', ('long',)), ('S+Dlugi', 'show', ('long',)), ('S pula+2', 'show', (), 2), ('S pula+4', 'show', (), 4),
            ('S +1/ture', 'show', (), 0, 1), ('S+1,pula+2', 'show', (), 2, 1), ('S zwrotShow', 'show', (), 0, 0, 1),
            ('S zwrot+p2', 'show', (), 2, 0, 1), ('T drab.5', 'tempo', (), 0, 0, 0, True)]
    print('poz | top4 | ' + ' | '.join(f'{c[0]:>9s}' for c in cols) + ' | Tempo% | Show% | BV2 | BV2%')
    for L in levels:
        row = []
        for c in cols:
            pa = c[3] if len(c) > 3 else 0
            inc = c[4] if len(c) > 4 else 0
            rf = c[5] if len(c) > 5 else 0
            l5 = c[6] if len(c) > 6 else False
            if (pa or inc or rf or l5) and not (3 <= L <= 8):
                row.append(None); continue
            avg, res, p = vbest(L, v4_opts(L, c[1], c[2], pa, inc, rf, l5), acs, skip)
            row.append(avg)
            if verbose:
                print(f'   L{L} {c[0]:9s} {avg:6.1f} pula {p["pool"]} {fmt(res)}', flush=True)
        bv, _, _ = run(L, 'base', acs=acs, no=skip, opts=bv2_opts(L))
        tp = top4(L)
        print(f'{L:3d} | {tp:4.1f} | ' + ' | '.join(('    -    ' if v is None else f'{v:9.1f}') for v in row)
              + f' | {row[0] / tp * 100:5.0f}% | {row[1] / tp * 100:4.0f}% | {bv:4.1f} | {bv / tp * 100:3.0f}%', flush=True)


def skill_report(levels):
    """Tabela skill/poziom: obrazenia na uzycie (wartosc oczekiwana, v1.0/v4), cel z moim debuffem (Moc pelna), trafienie z Showmanem
    (+Cha, 2.+ inny skill ciagu) i bez. Odniesienie: srednia z 4 tur najlepszej topki vanilli (top4) i 'tura 1 akcji' = top4 / liczba atakow.
    Kolumny: dmg/uzycie | dmg na Trick (koszt w Trikach) | % sredniej tury top4. DoT (tiki) i debuffy pominiete poza Detonatorem."""
    rows = []
    print('poz | top4/tura | ' + ' | '.join(['Rozdz.(1T)', 'Salwa(2T)', 'Wymierz.(2T)', 'Rozszcz.(1T)', 'Przebij.(2T)', 'Teleport(1T)', 'Detonator(3T)', 'Zwykly atak']))
    for L in levels:
        p = params(L)
        q = 1.0; moc = 2.5 * (1 if L < 5 else 2 if L < 9 else 3)
        pb = p['bow']; dex = p['dex']; cha = p['cha']
        b = p['prof'] + dex + pb
        def hit(bonus):
            h, c = phit_frac(bonus, p['ac'], p['crit']); return h, c
        out = {}
        for name, show in (('s', True), ('n', False)):
            bb = b + (cha if show else 0)
            h, c = hit(bb)
            md = moc
            out['L' + name] = ev(h, c, 4.5 + md, dex + pb)
            out['V' + name] = ev(h, c, 3.5 + (md if L >= 6 else md / 2), pb)   # rzut k20 Salwy bez ulatwienia (70%) pominiety: dmg na 1. cel
            kd = 2 if L < 6 else 3 if L < 11 else 4
            h2, c2 = hit(bb - (1 if L < 6 else 0))
            out['A' + name] = ev(h2, c2, 4.5 + kd * 4.5 + md, L + 2 * dex)
            out['S' + name] = ev(h, c, 4.5 - 2 + md, max(1, dex + pb))   # max(1, 1k8-2+Zr+premia) ~ srednia bez zaokraglenia
            out['W' + name] = ev(h, c, 4.5, dex + pb)
        pierce = 3.5 + dex + pb + moc
        tele = 2.5
        dc = 8 + p['prof'] + cha
        tp = top4(L)
        det = (2 * 5.5 * (3 + 0) + 3 * 2.5 * 2 + moc) if L >= 10 else None   # 3 DoT-y: 2k10 za debuff x3 + reszta tikow (2 tury) + Moc
        cells = []
        def cell(v, cost):
            if v is None: return '   -   '
            return f'{v:5.1f}/{v / max(cost, 1):4.1f}/{v / tp * 100:3.0f}%'
        W = out['Wn']
        cells.append(cell(out['Ls'], 1))
        cells.append(cell(out['Vs'], 2) if L >= 2 else None)
        cells.append(cell(out['As'], 2) if L >= 5 else None)
        cells.append(cell(out['Ss'], 1) if L >= 5 else None)
        cells.append(cell(pierce, 2) if L >= 8 else None)
        cells.append(cell(tele, 1) if L >= 3 else None)
        cells.append(cell(det, 3) if det else None)
        cells.append(cell(W, 0))
        print(f'{L:3d} | {tp:5.1f}     | ' + ' | '.join(c or '   -   ' for c in cells))
    print('(komorka: dmg/uzycie / dmg na Trick / % sredniej tury top4 [= dmg / srednia tura top4; skill za akcje ~ cala tura]; "ev" jednego uzycia z Showmanem)')


if __name__ == '__main__':
    args = sys.argv[1:]
    levels = [5, 9, 11, 12, 13, 15, 16, 17, 19]
    if '--levels' in args:
        levels = [int(x) for x in args[args.index('--levels') + 1].split(',')]
    if '--extra' in args:
        extra_report(); sys.exit(0)
    acs = 3 if '--boss' in args else 0
    skip = frozenset(args[args.index('--skip') + 1].split(',')) if '--skip' in args else frozenset()
    if '--deto' in args:
        variants = [('obecnie', {}), ('D-a kosc +1 stopien', {'deto_die': 2}), ('D-b tiki (ranga I)', {'deto_dot': 'r1'}),
                    ('D-b tiki (wszystkie)', {'deto_dot': 1}), ('D-c1 zwrot 1 Tricka', {'deto_flat': 1})]
        for L in levels:
            for name, o in variants:
                avg, res, p = run(L, 'base', acs=acs, opts=o, no=skip)
                print(f"L{L:2d} {name:22s} avg {avg:6.1f}  Detonator x{sum(r['seq'].count('D') for r in res)}  {fmt(res)}", flush=True)
        sys.exit(0)
    if '--skills' in args:
        skill_report(levels if '--levels' in args else list(range(1, 21)))
        sys.exit(0)
    if '--v4' in args:
        lv = levels if '--levels' in args else list(range(1, 21))
        v4_report(lv, acs=acs, skip=skip, verbose='-v' in args)
        sys.exit(0)
    if '--bv2' in args:
        for L in levels:
            avg, res, p = run(L, 'base', acs=acs, no=skip, opts=bv2_opts(L))
            print(f"L{L:2d} BV2  KP{p['ac']} avg {avg:6.1f}  pula {p['pool']:2d}  {fmt(res)}", flush=True)
        sys.exit(0)
    nerf = {'nerf': 1} if '--nerf' in args else {'v2': 1} if '--v2' in args else {}
    for L in levels:
        for b in ('base', 'ss'):
            avg, res, p = run(L, b, acs=acs, no=skip, opts=nerf)
            print(f"L{L:2d} {b:4s} KP{p['ac']} avg {avg:6.1f}  pula {p['pool']:2d}  {fmt(res)}", flush=True)
