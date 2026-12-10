# NIE UZYWAC do liczb: model nieaktualny (stan 2026-12-08); zrodlem prawdy sa kod i tools/balans.json.
"""Model balansu Arrow Trickster v6 (klasa po przebudowie bez rang i audycie 2026-12-04): Monte Carlo, walka 4 rund.
Uzycie (z katalogu projektu):
  python -I tools/balance_v6.py                     3 scenariusze (1 cel, 3 wrogow, boss KP+3), poz. 1-20, % topek
  python -I tools/balance_v6.py --levels 5,9 -v     wybrane poziomy + przykladowe tury
  python -I tools/balance_v6.py --n 4000            liczba walk na wynik (domyslnie 3000)
Zasady 1:1 z kodu (plik:linia w docs/archiwum/balans/BALANS_v6.md; model NIEAKTUALNY, do zastapienia: docs/PLAN_USPRAWNIEN_OFFLINE.md U3). Statystyki jak docs/BAZY_PORÓWNAWCZE.md: KP 13/14/15/16 (1/5/9/12),
luk +0/+1/+2/+3, Zr 3/4/5 (1/4/8), Cha 3/4/5 (1/12/16), bez Haste, przedmiotow, towarzyszy, cienia, wysokiego terenu.
Gracz = polityka "najlepszy nastepny ruch" (wartosc oczekiwana + cena Tricka lambda; lambda przeszukana na poziom).
Pominiete: zabojstwa (wrogowie przezywaja 4 rundy: Publicznosc, zwrot Prestizu, drabinka za zabojstwo = 0), obrona
(Tarcza, Kurtyna, Straznik, Znikajacy lucznik), Migniecie, sojusznicy (Przetasowanie II/III: tylko premia dla AT)."""

import sys, random

DOTS = ('bleed', 'poison', 'burn')
FAMS = ('bleed', 'poison', 'burn', 'bane')
MAXLV = {'bleed': 5, 'poison': 5, 'burn': 5, 'bane': 2}
VOLLEY_PAIRS = (('bleed', 'poison'), ('poison', 'burn'), ('bleed', 'burn'))   # Krwawa mgla, Zgnilizna, Zar
SPLIT_PRIO = ('bleed', 'poison', 'burn', 'bane')     # rejestr rodziny_debuffow.split_priorytet 1..4
GROUP = {'L': 'LAC', 'V': 'VOL', 'S': 'SPL', 'A': 'AIM', 'P': 'PIE', 'D': 'DET'}
COST = {'L': 1, 'V': 2, 'S': 1, 'A': 2, 'P': 2}      # Trikow (dane: UseCosts)
QUICK_COSTS = (1, 2, 4, 8)                           # TurnCounter.lua:28
FINALE_COSTS = (0, 0, 0, 1, 4, 8)                    # TurnCounter.lua:186-187


def params(L, acs=0):
    p = {'L': L}
    p['prof'] = 2 + (L - 1) // 4
    p['dex'] = 3 if L < 4 else 4 if L < 8 else 5
    p['cha'] = 3 if L < 12 else 4 if L < 16 else 5
    p['ench'] = 0 if L < 5 else 1 if L < 9 else 2 if L < 12 else 3
    p['ac'] = (13 if L < 5 else 14 if L < 9 else 15 if L < 12 else 16) + acs
    p['crit'] = 19 if L >= 12 else 20                                    # Basniowa lowczyni
    p['moc'] = 1 if L < 5 else 2 if L < 9 else 3                         # LevelMap AT_Moc (k4)
    p['bonus'] = (0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3)[L - 1]   # LevelMap AT_SkillBonus
    p['pool'] = (2 if L < 5 else 4 if L < 9 else 6 if L < 17 else 8) + (p['dex'] + p['cha']) // 4
    p['strsave'] = (2 if L < 9 else 3 if L < 13 else 4 if L < 17 else 5) + acs
    p['aimed_n'] = 0 if L < 5 else 2 if L < 7 else 3 if L < 11 else 4   # Gwozdz I/II/III (Mistrzostwo 5/7/11)
    p['aimed_pen'] = -1 if 5 <= L < 7 else 0                             # Passive.txt AT_Mastery_I
    return p


def has(p, f):
    L = p['L']
    return L >= {'V': 2, 'quick': 4, 'S': 4, 'A': 5, 'sleight': 5, 'cheer': 7, 'P': 8, 'ladder': 8, 'D': 10,
                 'last': 17, 'grand': 18, 'finale': 20}[f]


# ---------- rzuty ----------
def chance(bonus, ac, critmin, adv=False, cheer=False):
    """(P trafienia, P krytyka); 1 = pudlo, >= critmin = krytyk; cheer = +1k4."""
    bs = [bonus + k for k in (1, 2, 3, 4)] if cheer else [bonus]
    H = C = 0.0
    for b in bs:
        h = sum(1 for r in range(2, 21) if r >= critmin or r + b >= ac) / 20
        c = (21 - critmin) / 20
        if adv:
            h, c = 1 - (1 - h) ** 2, 1 - (1 - c) ** 2
        H += h; C += c
    return H / len(bs), C / len(bs)


def roll_attack(rng, bonus, ac, critmin, adv=False, cheer=False):
    r = rng.randint(1, 20)
    if adv:
        r = max(r, rng.randint(1, 20))
    if r == 1:
        return 0
    b = bonus + (rng.randint(1, 4) if cheer else 0)
    if r >= critmin:
        return 2
    return 1 if r + b >= ac else 0


def d(rng, n, s):
    return sum(rng.randint(1, s) for _ in range(n))


# ---------- kubek (DebuffRoll.lua:39-42, LongShow.lua:13-14) ----------
def cup_apply(fams, fam, add):
    cur = fams.get(fam)
    if cur is None:
        fams[fam] = [1, add]
        return
    cur[1] += add
    if cur[1] >= 4 and cur[0] < MAXLV[fam]:
        cur[0] += 1; cur[1] = 2
    elif cur[0] >= MAXLV[fam]:
        cur[1] = min(cur[1], 4)


def dot_future(fams, R):
    return sum(2.5 * lv * min(t, R) for f, (lv, t) in fams.items() if f in DOTS)


def dot_gain(fams, fam, add, R):
    if fam not in DOTS:
        return 0.0
    tmp = {k: list(v) for k, v in fams.items()}
    before = dot_future(tmp, R)
    cup_apply(tmp, fam, add)
    return dot_future(tmp, R) - before


class Target:
    __slots__ = ('fams', 'prone', 'ace')

    def __init__(self):
        self.fams, self.prone, self.ace = {}, 0, False

    def mine(self):
        return bool(self.fams) or self.prone > 0


class Sim:
    def __init__(self, p, ntg, tempo, showman, bis, lam, rng, log=False, deto_w=4.0, deto_last=False):
        self.p, self.ntg, self.tempo, self.showman, self.bis, self.lam, self.rng = p, ntg, tempo, showman, bis, lam, rng
        self.deto_w, self.deto_last = deto_w, deto_last
        self.log = log
        self.add = 2 if bis else 1
        self.tr = p['pool']
        self.tg = [Target() for _ in range(ntg)]
        self.used = set()            # raz na walke: sleight, bow, finale, D
        self.dmg = 0.0
        self.cheer = 0
        self.attacked_prev = False
        self.lines = []

    # --- pomocnicze ---
    def atk_bonus(self, armed):
        p = self.p
        return p['dex'] + p['prof'] + p['ench'] + (p['cha'] if armed else 0)

    def gain(self, n):
        self.tr = min(self.p['pool'], self.tr + n)

    def quick_cost(self):
        k = self.ts['quick']
        if self.ts['finale']:
            return FINALE_COSTS[min(k, len(FINALE_COSTS) - 1)]
        return QUICK_COSTS[min(k, 3)]

    def show_use(self, g):
        """TurnCounter.OnUse: zwraca (armed, grand) dla tego skilla i aktualizuje stan Show."""
        ts = self.ts
        if g in ts['chain'] and not ts['finale']:
            ts['chain'], ts['show'], ts['grand'] = set(), 0, False
            return False, False
        if g in ts['chain']:
            return ts['show'] >= 1 and self.showman, ts['grand']
        armed = ts['show'] >= 1 and self.showman
        if ts['show'] >= 4 and has(self.p, 'grand'):
            ts['grand'] = True
        ts['show'] += 1
        ts['chain'].add(g)
        if ts['show'] == 4:
            self.ladder('show4')
        return armed, ts['grand']

    def ladder(self, src):
        if not has(self.p, 'ladder') or src in self.ts['lad_src']:
            return
        self.ts['lad_src'].add(src)
        rung = self.ts['lad_step']
        self.ts['lad_step'] += 1
        if rung == 0:
            self.ts['action'] = True
        elif rung == 1:
            self.ts['bonus'] = True
        else:
            self.gain(1)

    def ace(self, t, res):
        tg = self.tg[t]
        if res == 0:
            tg.ace = True
        elif tg.ace:
            tg.ace = False
            if tg.mine():
                self.gain(1)

    def moc(self, t, half=False):
        if self.tg[t].mine():
            return d(self.rng, 1 if half else self.p['moc'], 4)
        return 0

    # --- wartosc oczekiwana (polityka) ---
    def ev_attack(self, t, armed, extra_pen=0):
        tg = self.tg[t]
        adv = tg.ace or self.ts['last']
        return chance(self.atk_bonus(armed) + extra_pen, self.p['ac'], self.p['crit'], adv, self.cheer > 0)

    def peek_armed(self, g):
        ts = self.ts
        if g in ts['chain'] and not ts['finale']:
            return False, False
        return ts['show'] >= 1 and self.showman, ts['grand'] or (ts['show'] >= 4 and has(self.p, 'grand'))

    def enable_value(self, t, R):
        # pierwszy moj debuff na celu: Moc na kolejnych trafieniach (ok. 1,2 trafienia skillem na ture)
        return 0.0 if self.tg[t].mine() else 2.5 * self.p['moc'] * min(R - 1, 3) * 1.2 * 0.7

    def deto_value(self, t, fam):
        # przygotowanie Prestizu: nowa rodzina DoT na celu, gdy Prestiz jeszcze nie uzyty
        if not has(self.p, 'D') or 'D' in self.used or fam not in DOTS or fam in self.tg[t].fams:
            return 0.0
        return self.deto_w

    def ev(self, k, opt):
        """Oczekiwane obrazenia (do konca walki) akcji k z opcja opt."""
        p, R = self.p, 4 - self.turn
        cha = p['cha']
        if k == 'W':
            h, c = self.ev_attack(0, False)
            return h * (3.5 + p['dex'] + p['ench']) + c * 3.5
        g = GROUP[k]
        armed, grand = self.peek_armed(g)
        gd = cha if grand else 0
        if k == 'L':
            t, fam = opt
            h, c = self.ev_attack(t, armed)
            m = 2.5 * p['moc'] if self.tg[t].mine() else 0
            pa = 0.91
            v = h * (4.5 + p['dex'] + p['bonus'] + gd + m) + c * 4.5
            v += h * pa * (dot_gain(self.tg[t].fams, fam, self.add, R) + self.enable_value(t, R) + self.deto_value(t, fam))
            return v
        if k == 'A':
            t = opt
            h, c = self.ev_attack(t, armed, p['aimed_pen'])
            dice = 4.5 * (1 + p['aimed_n'])
            m = 2.5 * p['moc'] if self.tg[t].mine() else 0
            return h * (dice + p['L'] + 2 * p['dex'] + gd + m) + c * dice
        if k == 'V':
            pair = opt
            v = 0.0
            for t in range(self.ntg):
                h, c = self.ev_attack(t, armed)
                h2, c2 = chance(p['dex'] + p['prof'], p['ac'], 21)
                c2 = 0.05; h2 = max(h2, 0.05)
                m = 2.5 * p['moc'] if self.tg[t].mine() else 0
                arrows = 1 + 1.5 * h2
                dv = sum(dot_gain(self.tg[t].fams, f, self.add, R) for f in pair) / 2
                v += h * (2.5 + gd + m + 1.5 * h2 * 2.5 + arrows * 0.55 * (dv + self.deto_value(t, pair[0]) / 2)
                          + self.enable_value(t, R))
                v += c * 2.5
            return v
        if k == 'S':
            t0 = opt
            h, c = self.ev_attack(t0, armed)
            base = max(1, 2.5 + p['dex'] + p['bonus']) + gd
            m = 2.5 * p['moc'] if self.tg[t0].mine() else 0
            v = h * (base + m) + c * 4.5
            tr = self.tr - COST['S']
            chain = h
            for i, hop in enumerate((1, 2)):
                if hop >= self.ntg or tr < hop:
                    break
                t = (t0 + hop) % self.ntg
                hh, cc = self.ev_attack(t, armed)
                chain *= hh
                mh = 2.5 if self.tg[t].mine() else 0
                v += chain * (base + mh) + chain * cc / max(hh, 1e-9) * 4.5 - self.lam * hop * chain
                tr -= hop
            return v
        if k == 'P':
            v = 0.0
            dc = 8 + p['prof'] + cha
            for t in range(min(self.ntg, 2)):
                tg = self.tg[t]
                sb = p['strsave'] - (2.5 if tg.fams.get('bane', [0])[0] == 1 else 3.5 if 'bane' in tg.fams else 0)
                pf = min(0.95, max(0.05, (dc - sb - 1) / 20))
                if tg.prone:
                    pf = 1 - (1 - pf) ** 2
                m = 2.5 * p['moc'] if tg.mine() else 0
                dv = sum(dot_gain(tg.fams, f, self.add, R) for f in FAMS) / 4
                v += 3.5 + p['dex'] + p['bonus'] + gd + m + pf * (0.55 * dv + self.enable_value(t, R))
            return v
        if k == 'D':
            t = opt
            tg = self.tg[t]
            n = len(tg.fams) + (1 if tg.prone else 0)
            ticks = sum(2.5 * lv * min(tt, 20 // max(lv, 1)) for f, (lv, tt) in tg.fams.items() if f in DOTS)
            lost = dot_future(tg.fams, R)
            return 11 * n + 2.5 * p['moc'] + ticks - lost
        return 0.0

    # --- wykonanie ---
    def do(self, k, opt, mode):
        p, rng, R = self.p, self.rng, 4 - self.turn
        ts = self.ts
        cost = COST.get(k, 0)
        if k == 'D':
            cost = 3
        elif ts['bow'] and k != 'W':
            cost = 0
            ts['bow'] = False
        if mode == 'quick':
            cost += self.quick_cost()
            ts['quick'] += 1
        elif mode == 'action':
            ts['action'] = False
        self.tr -= cost
        if k == 'W':
            self.attacked = True
            ts['chain'], ts['show'], ts['grand'] = set(), 0, False
            tg = self.tg[0]
            adv = tg.ace
            tg.ace = False
            res = roll_attack(rng, p['dex'] + p['prof'] + p['ench'], p['ac'], p['crit'], adv, self.cheer > 0)
            if res:
                self.dmg += d(rng, res, 6) + p['dex'] + p['ench']
                if not self.basic_hit:
                    self.basic_hit = True
                    self.gain(1)
            return
        armed, grand = self.show_use(GROUP[k])
        gd = p['cha'] if grand else 0
        last = ts['last']
        if k in 'LAVS':
            ts['last'] = False
        if k == 'L':
            t, fam = opt
            tg = self.tg[t]
            res = roll_attack(rng, self.atk_bonus(armed), p['ac'], p['crit'], tg.ace or last, self.cheer > 0)
            self.ace(t, res)
            if res:
                self.dmg += d(rng, res, 8) + p['dex'] + p['bonus'] + gd + self.moc(t)
                if res == 2:
                    self.ladder('crit')
                if max(rng.randint(1, 20), rng.randint(1, 20)) >= 7:
                    cup_apply(tg.fams, fam, self.add)
        elif k == 'A':
            t = opt
            ts['aimed'] = True
            tg = self.tg[t]
            res = roll_attack(rng, self.atk_bonus(armed) + p['aimed_pen'], p['ac'], p['crit'], tg.ace or last, self.cheer > 0)
            self.ace(t, res)
            if res:
                self.dmg += d(rng, res * (1 + p['aimed_n']), 8) + p['L'] + 2 * p['dex'] + gd + self.moc(t)
                if res == 2:
                    self.ladder('crit')
        elif k == 'V':
            pair = opt
            for t in range(self.ntg):
                tg = self.tg[t]
                res = roll_attack(rng, self.atk_bonus(armed), p['ac'], p['crit'], tg.ace or last, self.cheer > 0)
                self.ace(t, res)
                if not res:
                    continue
                if res == 2:
                    self.ladder('crit')
                self.dmg += d(rng, res, 4) + gd + self.moc(t)
                hits = [res]
                for _ in range(rng.choice((1, 2))):          # Volley.lua:25-26: 2 albo 3 strzaly (50/50)
                    r = rng.randint(1, 20)
                    hr = 2 if r == 20 else 0 if r == 1 else (1 if r + p['dex'] + p['prof'] >= p['ac'] else 0)
                    if hr:
                        self.dmg += d(rng, hr, 4)
                        hits.append(hr)
                for _ in hits:
                    if rng.randint(1, 20) >= 10:
                        cup_apply(tg.fams, rng.choice(pair), self.add)
        elif k == 'S':
            t0 = opt
            tg0 = self.tg[t0]
            carry = next((f for f in SPLIT_PRIO if f in tg0.fams), None)
            res = roll_attack(rng, self.atk_bonus(armed), p['ac'], p['crit'], tg0.ace or last, self.cheer > 0)
            self.ace(t0, res)
            if res:
                if res == 2:
                    self.ladder('crit')
                self.dmg += max(1, d(rng, 1, 8) - 2 + p['dex'] + p['bonus']) + (d(rng, 1, 8) if res == 2 else 0) + gd + self.moc(t0)
                for hop in (1, 2):                            # Splitting.lua:42 doplaty 1, 2 (cel 2, 3)
                    if hop >= self.ntg or self.tr < hop:
                        break
                    t = (t0 + hop) % self.ntg
                    tg = self.tg[t]
                    self.tr -= hop
                    r = roll_attack(rng, self.atk_bonus(armed), p['ac'], p['crit'], tg.ace, self.cheer > 0)
                    self.ace(t, r)
                    if not r:
                        break
                    self.dmg += max(1, d(rng, 1, 8) - 2 + p['dex'] + p['bonus']) + (d(rng, 1, 8) if r == 2 else 0) + self.moc(t, half=True)
                    if carry and rng.randint(1, 20) >= 10:     # Splitting.lua:280 CARRY_DC
                        cup_apply(tg.fams, carry, self.add)
        elif k == 'P':
            dc = 8 + p['prof'] + p['cha']
            for t in range(min(self.ntg, 2)):
                tg = self.tg[t]
                sb = p['strsave'] - (d(rng, 1, 4) if tg.fams.get('bane', [0])[0] == 1 else d(rng, 1, 6) if 'bane' in tg.fams else 0)
                r = rng.randint(1, 20)
                if tg.prone:
                    r = min(r, rng.randint(1, 20))
                self.dmg += d(rng, 1, 6) + p['dex'] + p['bonus'] + gd + self.moc(t)
                if r + sb < dc:
                    tg.prone = max(tg.prone, 1)
                    if rng.randint(1, 20) >= 10:
                        cup_apply(tg.fams, rng.choice(FAMS), self.add)
        elif k == 'D':
            t = opt
            tg = self.tg[t]
            self.used.add('D')
            n = len(tg.fams) + (1 if tg.prone else 0)
            self.dmg += d(rng, 2 * n, 10) + self.moc(t)
            for f, (lv, tt) in tg.fams.items():
                if f in DOTS:
                    self.dmg += d(rng, min(20, lv * tt), 4)
            tg.fams, tg.prone = {}, 0

    # --- tura ---
    def options(self):
        p, ts, out = self.p, self.ts, []
        modes = []
        if ts['action']:
            modes.append('action')
        if has(p, 'quick'):
            modes.append('quick')
        qc = self.quick_cost() if has(p, 'quick') else 99
        for mode in modes:
            extra = qc if mode == 'quick' else 0
            for k in ('L', 'V', 'S', 'A', 'P'):
                if k != 'L' and not has(p, k):
                    continue
                if k == 'A' and ts['aimed']:
                    continue
                cost = (0 if ts['bow'] else COST[k]) + extra
                if cost > self.tr:
                    continue
                if k == 'L':
                    for t in range(self.ntg):
                        for fam in FAMS:
                            out.append((k, (t, fam), mode, cost))
                elif k == 'V':
                    for pair in VOLLEY_PAIRS:
                        out.append((k, pair, mode, cost))
                elif k in 'SA':
                    for t in range(self.ntg):
                        out.append((k, t, mode, cost))
                else:
                    out.append((k, None, mode, cost))
        if ts['action']:
            out.append(('W', None, 'action', 0))
        if has(p, 'D') and self.deto_w >= 0 and 'D' not in self.used and self.tr >= 3 and (not self.deto_last or self.turn == 3):
            for t in range(self.ntg):
                if sum(1 for f in DOTS if f in self.tg[t].fams) == 3:
                    out.append(('D', t, 'free', 3))
        return out

    def score(self, k, opt, mode, cost):
        v = self.ev(k, opt) - self.lam * cost
        if k == 'W':
            h, _ = self.ev_attack(0, False)
            if not self.basic_hit:
                v += self.lam * h
            if self.tempo and self.turn < 3:
                v -= self.lam * 2.5                       # zwykly atak kasuje Tempo nastepnej tury
            if self.ts['show'] >= 1 and self.showman:
                v -= 1.0
        return v

    def turn_start(self):
        p = self.p
        last = has(p, 'last') and self.tr == 0           # LastTrick.lua: stan przed Tempo
        if self.tempo and not self.attacked_prev:
            self.gain(1 if self.turn == 0 else (3 if self.end_tricks == 0 else 2))   # Tempo.lua:25-26
        self.ts = {'action': True, 'bonus': True, 'quick': 0, 'chain': set(), 'show': 0, 'grand': False,
                   'aimed': False, 'lad_src': set(), 'lad_step': 0, 'bow': False, 'finale': False, 'last': last}
        self.attacked = False
        self.basic_hit = False

    def bonus_phase(self, before_main):
        """Akcja dodatkowa: Wielki final (tura 1), Przetasowanie (gdy brakuje), Uklon (przed drogim skillem)."""
        p, ts = self.p, self.ts
        if not ts['bonus']:
            return
        if has(p, 'finale') and 'finale' not in self.used and before_main:
            self.used.add('finale'); ts['finale'] = True; ts['bonus'] = False
            self.lines.append('F')
            return
        if has(p, 'sleight') and 'sleight' not in self.used:
            g = min(max(1, p['cha']), p['pool'] - self.tr)
            if g >= max(1, p['cha']) - 1 or self.turn == 3:
                self.used.add('sleight'); ts['bonus'] = False
                self.gain(max(1, p['cha']))
                if has(p, 'cheer'):
                    self.cheer = 2
                self.lines.append('Z')
                return
        if self.bis and 'bow' not in self.used and before_main and (self.tr >= 2 or self.turn == 3):
            self.used.add('bow'); ts['bonus'] = False; ts['bow'] = True
            self.lines.append('B')

    def play_turn(self):
        self.turn_start()
        self.lines = []
        self.bonus_phase(True)
        steps = 0
        while steps < 12:
            steps += 1
            opts = self.options()
            if not opts:
                break
            best = max(opts, key=lambda o: self.score(*o))
            if self.score(*best) <= 0:
                break
            k, opt, mode, cost = best
            self.do(k, opt, mode)
            self.lines.append((k if mode != 'quick' else k.lower()) + (str(opt[0]) if isinstance(opt, tuple) and k == 'L' else ''))
            if self.ts['bonus']:
                self.bonus_phase(False)
        self.end_tricks = self.tr
        self.attacked_prev = self.attacked
        # tury celow: tiki DoT (StartTurn), spadek czasu, przewrocenie
        for tg in self.tg:
            for f in list(tg.fams):
                lv, tt = tg.fams[f]
                if f in DOTS:
                    self.dmg += d(self.rng, lv, 4)
                if tt - 1 <= 0:
                    del tg.fams[f]
                else:
                    tg.fams[f][1] = tt - 1
            tg.prone = max(0, tg.prone - 1)
        self.cheer = max(0, self.cheer - 1)
        return ' '.join(self.lines)

    def fight(self):
        self.end_tricks = self.tr
        seq = []
        for self.turn in range(4):
            seq.append(self.play_turn())
        return self.dmg, seq


def run(L, ntg, acs, tempo, showman, bis, lam, n, seed=1, verbose=False, deto_w=4.0, deto_last=False):
    p = params(L, acs)
    tot = 0.0
    seq = None
    for i in range(n):
        s = Sim(p, ntg, tempo, showman, bis, lam, random.Random(seed * 100003 + i), deto_w=deto_w, deto_last=deto_last)
        dmg, sq = s.fight()
        tot += dmg
        if i == 0:
            seq = sq
    return tot / n / 4, seq


def configs(L):
    """(nazwa, tempo, showman, bis). Wybor A na 3 (drugi na 9), B na 3/9/13: Bis albo opcja bez wplywu na model."""
    if L < 3:
        return [('-', False, False, False)]
    if L < 9:
        return [('Tempo', True, False, False), ('Tempo+Bis', True, False, True),
                ('Rytm', False, True, False), ('Rytm+Bis', False, True, True)]
    return [('T+R', True, True, False), ('T+R+Bis', True, True, True)]


LAMS = (0.0, 1.0, 2.0, 3.0, 4.0, 6.0)


def best(L, ntg, acs, n, verbose=False):
    out = {}
    for name, tp, sh, bis in configs(L):
        # Prestiz (od 10): gracz moze go gonic (premia za nowa rodzine DoT) i/lub trzymac do ostatniej tury
        dws = [(0.0, False), (4.0, False), (0.0, True), (4.0, True), (-1.0, False)] if L >= 10 else [(0.0, False)]
        cand = [(run(L, ntg, acs, tp, sh, bis, lam, max(300, n // 6), deto_w=dw, deto_last=dl)[0], lam, dw, dl)
                for lam in LAMS for dw, dl in dws]
        _, lam, dw, dl = max(cand)
        v, seq = run(L, ntg, acs, tp, sh, bis, lam, n, seed=7, deto_w=dw, deto_last=dl)
        out[name] = (v, f'{lam}' + ('/bezP' if dw < 0 else '/gon' if dw else '') + ('/ost' if dl else ''), seq)
    return out


def _job(a):
    L, ntg, acs, n = a
    return (L, ntg, acs), {k: (v[0], v[1], v[2]) for k, v in best(L, ntg, acs, n).items()}


SCEN = (('1 cel', 1, 0), ('3 wrogow (skupieni, bez zabojstw)', 3, 0), ('boss (KP +3)', 1, 3))
COLS = ('Tempo', 'Tempo+Bis', 'Rytm', 'Rytm+Bis')

if __name__ == '__main__':
    import os, json
    from multiprocessing import Pool
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import vanilla_top_model as V
    args = sys.argv[1:]
    n = int(args[args.index('--n') + 1]) if '--n' in args else 3000
    levels = [int(x) for x in args[args.index('--levels') + 1].split(',')] if '--levels' in args else list(range(1, 21))
    verbose = '-v' in args
    jobs = [(L, ntg, acs, n) for _, ntg, acs in SCEN for L in levels]
    with Pool(max(1, (os.cpu_count() or 2) - 1)) as pool:
        res = dict(pool.map(_job, jobs))
    dump = {}
    for title, ntg, acs in SCEN:
        V.ACS = acs
        print(f'\n===== {title}: srednia obrazen na ture z 4 rund (suma po celach). Od 9: Tempo i Rytm naraz (T+R).')
        print('poz |  Tempo | T+Bis |  Rytm | R+Bis | top4 | best%top4 | Rytm%top4 |   NB | best%NB | Woj+Haste')
        for L in levels:
            r = res[(L, ntg, acs)]
            if L >= 9:
                row = [r['T+R'][0], r['T+R+Bis'][0], r['T+R'][0], r['T+R+Bis'][0]]
            elif L >= 3:
                row = [r[c][0] for c in COLS]
            else:
                row = [r['-'][0]] * 4
            top = max(sum(f(L)) / 4 for f in (V.throwzerker, V.gloom, V.monk, V.fighter))
            nb = sum(V.nightbringer(L, boss=(acs > 0))) / 4
            fh = sum(V.fighter(L, haste=True)) / 4
            bst, ryt = max(row), max(row[2], row[3])
            print(f'{L:3} | {row[0]:6.1f} | {row[1]:5.1f} | {row[2]:5.1f} | {row[3]:5.1f} | {top:4.1f} | {bst/top*100:8.0f}% | '
                  f'{ryt/top*100:8.0f}% | {nb:4.1f} | {bst/nb*100:6.0f}% | {fh:5.1f}')
            dump[f'{title}|{L}'] = {'at': {k: v[0] for k, v in r.items()}, 'lam': {k: v[1] for k, v in r.items()},
                                    'top4': top, 'nb': nb, 'fh': fh, 'seq': {k: v[2] for k, v in r.items()}}
            if verbose:
                for name, (v, lam, seq) in r.items():
                    print(f'      {name:<10} {v:6.1f} lambda={lam}  tury: ' + ' | '.join(seq))
    if '--json' in args:
        with open(args[args.index('--json') + 1], 'w', encoding='utf-8') as f:
            json.dump(dump, f, ensure_ascii=False, indent=1)
