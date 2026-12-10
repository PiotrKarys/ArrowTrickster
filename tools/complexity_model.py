"""Zlozonosc klas z danych gry (tylko odczyt): wpisy w panelu awansu, aktywne zdolnosci, zasoby.
Uzycie (z katalogu projektu):
  python -I tools/complexity_model.py            tabela: AT, Nightbringer, buildy z docs/BAZY_PORÓWNAWCZE.md
  python -I tools/complexity_model.py --dump     lista wpisow per poziom (do recznej kontroli)
Zrodla (scalone po UUID, pozniejsze nadpisuja wczesniejsze): Shared, SharedDev, Gustav, GustavDev, GustavX,
BG3Reference/UnlockLevelCurve (poz. 13-20), BG3Reference/Nightbringer, Public/ArrowTrickster.
Metoda: docs/archiwum/analizy/ZLOZONOSC.md."""

import os, re, sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODS = os.path.dirname(ROOT)
UNP = os.path.join(MODS, 'BG3Tools', 'Multitool', 'UnpackedData')
REF = os.path.join(MODS, 'BG3Reference')

def _first(pattern_dir, sub):
    if not os.path.isdir(pattern_dir):
        return None
    for d in sorted(os.listdir(pattern_dir)):
        p = os.path.join(pattern_dir, d, sub)
        if os.path.exists(p):
            return p
    return None

# kolejnosc ladowania = kolejnosc nadpisywania
PACKS = [
    os.path.join(UNP, 'Shared', 'Public', 'Shared'),
    os.path.join(UNP, 'Shared', 'Public', 'SharedDev'),
    os.path.join(UNP, 'Gustav', 'Public', 'Gustav'),
    os.path.join(UNP, 'Gustav', 'Public', 'GustavDev'),
    os.path.join(UNP, 'GustavX', 'Public', 'GustavX'),
]
for base in (os.path.join(REF, 'UnlockLevelCurve', 'Public'), os.path.join(REF, 'Nightbringer', 'Public'),
             os.path.join(ROOT, 'Public')):
    if os.path.isdir(base):
        for d in sorted(os.listdir(base)):
            PACKS.append(os.path.join(base, d))


ORDER = {}


def lsx_nodes(path, node_id):
    out = []
    if not os.path.exists(path):
        return out
    for n in ET.parse(path).getroot().iter('node'):
        if n.get('id') != node_id:
            continue
        a = {x.get('id'): x.get('value') for x in n.findall('attribute')}
        a['_file'] = path
        a['_order'] = ORDER.setdefault(path, len(ORDER))
        out.append(a)
    return out


PROG, SPELLS, PASSLISTS, STATS, TABLE, PREPARE = {}, {}, {}, {}, {}, {}
for pk in PACKS:
    for a in lsx_nodes(os.path.join(pk, 'ClassDescriptions', 'ClassDescriptions.lsx'), 'ClassDescription'):
        if a.get('Name') and a.get('ProgressionTableUUID'):
            TABLE[a['Name']] = a['ProgressionTableUUID']
            PREPARE[a['Name']] = (a.get('MustPrepareSpells') or '').lower() == 'true'
    for a in lsx_nodes(os.path.join(pk, 'Progressions', 'Progressions.lsx'), 'Progression'):
        PROG[a['UUID']] = a
    for a in lsx_nodes(os.path.join(pk, 'Lists', 'SpellLists.lsx'), 'SpellList'):
        SPELLS[a['UUID']] = [s for s in (a.get('Spells') or '').split(';') if s]
    for a in lsx_nodes(os.path.join(pk, 'Lists', 'PassiveLists.lsx'), 'PassiveList'):
        PASSLISTS[a['UUID']] = [s for s in re.split(r'[;,]', a.get('Passives') or '') if s]
    sd = os.path.join(pk, 'Stats', 'Generated', 'Data')
    if os.path.isdir(sd):
        for fn in sorted(os.listdir(sd)):
            if not fn.endswith('.txt'):
                continue
            cur = None
            with open(os.path.join(sd, fn), encoding='utf-8', errors='replace') as f:
                for line in f:
                    line = line.strip()
                    m = re.match(r'new entry "([^"]+)"', line)
                    if m:
                        cur = {'name': m.group(1), 'data': {}, 'using': None, 'type': None}
                        STATS[cur['name']] = cur
                        continue
                    if cur is None:
                        continue
                    m = re.match(r'type "([^"]+)"', line)
                    if m:
                        cur['type'] = m.group(1); continue
                    m = re.match(r'using "([^"]+)"', line)
                    if m:
                        cur['using'] = m.group(1); continue
                    m = re.match(r'data "([^"]+)" "(.*)"$', line)
                    if m:
                        cur['data'][m.group(1)] = m.group(2)


def stat(name, field, depth=0):
    e = STATS.get(name)
    if e is None or depth > 20:
        return None
    if field in e['data']:
        return e['data'][field]
    return stat(e['using'], field, depth + 1) if e['using'] else None


def passive_hidden(p):
    return 'IsHidden' in (stat(p, 'Properties') or '')


def passive_unlocks(p):
    out = []
    for b in (stat(p, 'Boosts') or '').split(';'):
        m = re.match(r'\s*UnlockSpell\(([^,)]+)', b)
        if m:
            out.append(m.group(1).strip())
    return out


def rows(name, ptype, level, multi=False):
    r = [a for a in PROG.values() if a.get('Name') == name and int(a.get('ProgressionType', 0)) == ptype
         and int(a.get('Level', 0)) == level and (name not in TABLE or a.get('TableUUID') == TABLE[name])]
    if not r:
        return []
    last = max(a['_order'] for a in r)      # stara tabela w Shared i nowsza w SharedDev: gra bierze nowsza
    r = [a for a in r if a['_order'] == last]
    ism = [a for a in r if (a.get('IsMulticlass') or '').lower() == 'true']
    nom = [a for a in r if (a.get('IsMulticlass') or '').lower() != 'true']
    if multi and ism:
        return ism
    return nom or r


SEL = re.compile(r'(\w+)\(([^()]*)\)')
NONCOMBAT_PASS = {'FavoredEnemy', 'NaturalExplorer', 'FightingStyle'}
NONCOMBAT_SEL = {'SelectSkills', 'SelectSkillsExpertise', 'SelectEquipment', 'AddEquipment', 'SelectAbilityBonus'}


def level_entries(row, prepare=False):
    """ent = wpisy panelu awansu; act = nowe zdolnosci na pasku (zawsze dostepne);
    pool = spelle do przygotowania (klasy MustPrepareSpells); res = zasoby; choice = wybory przy awansie."""
    ent, act, pool, res = [], [], [], []
    for p in [x for x in (row.get('PassivesAdded') or '').split(';') if x]:
        act += passive_unlocks(p)
        if not passive_hidden(p):
            ent.append('P:' + p)
    for fn, args in SEL.findall(row.get('Selectors') or ''):
        a = [x.strip() for x in args.split(',')]
        if fn == 'AddSpells':
            sp = SPELLS.get(a[0], [])
            always = 'AlwaysPrepared' in args
            if prepare and not always:
                pool += sp
                ent.append(f'pula czarow +{len(sp)}')
            else:
                act += sp
                ent += ['S:' + x for x in sp]
        elif fn == 'SelectSpells':
            n = int(a[1]) if len(a) > 1 and a[1].isdigit() else 1
            if n:
                ent.append(f'wybor {n} z {len(SPELLS.get(a[0], []))} spelli')
                act += [f'(wybrany spell)'] * n
        elif fn == 'SelectPassives':
            n = int(a[1]) if len(a) > 1 and a[1].isdigit() else 1
            lst = PASSLISTS.get(a[0], [])
            ent.append(f'wybor {n} z {len(lst)} pasywek ({a[2] if len(a) > 2 else ""})')
            tag = a[2] if len(a) > 2 else ''
            if tag not in NONCOMBAT_PASS and lst and sum(1 for x in lst if passive_unlocks(x)) * 2 > len(lst):
                act += ['(wybrany manewr/akcja)'] * n
        elif fn in NONCOMBAT_SEL:
            pass
        else:
            ent.append(fn)
    for b in (row.get('Boosts') or '').split(';'):
        m = re.match(r'\s*ActionResource\((\w+),', b)
        if m:
            res.append(m.group(1))
        m = re.match(r'\s*UnlockSpell\(([^,)]+)', b)
        if m:
            act.append(m.group(1))
    if (row.get('AllowImprovement') or '').lower() == 'true':
        ent.append('FEAT')
    return ent, act, pool, res


def build_levels(plan):
    """plan: lista (klasa, podklasa, liczba poziomow). Zwraca 20 slownikow."""
    out, clvl = [], {}
    first = plan[0][0]
    for cls, sub, n in plan:
        for _ in range(n):
            clvl[cls] = clvl.get(cls, 0) + 1
            k = clvl[cls]
            r = rows(cls, 0, k, multi=(cls != first and k == 1))
            if sub:
                r += rows(sub, 1, k)
            ent, act, pool, res = [], [], [], []
            for row in r:
                e, a, pl, rs = level_entries(row, PREPARE.get(cls, False))
                ent += e; act += a; pool += pl; res += rs
            if cls != first and k == 1:
                ent.append('(multiclass: ' + cls + ')')
            out.append({'cls': cls, 'k': k, 'ent': ent, 'act': act, 'pool': pool, 'res': res})
    return out


BUILDS = {
    'AT': [('AT_ArrowTrickster', None, 20)],
    'Nightbringer': [('NIGHTBRINGER_NB438', None, 20)],
    'Wojownik BM': [('Fighter', 'BattleMaster', 20)],
    'Mnich OD': [('Monk', 'OpenHand', 20)],
    'Throwzerker': [('Barbarian', 'BerserkerPath', 5), ('Rogue', 'Thief', 3), ('Fighter', 'BattleMaster', 12)],
    'Gloom/Assassin': [('Ranger', 'GloomStalker', 5), ('Rogue', 'Assassin', 3), ('Fighter', 'BattleMaster', 12)],
}

# Poza walka albo bez wplywu na decyzje w walce (nie licza sie do "aktywnych na pasku")
NONCOMBAT_ACT = {'Shout_DisguiseSelf', 'Target_MinorIllusion', 'Target_Guidance', 'Target_CreateDestroyWater',
                 'Target_ArcaneLock', 'Target_FindFamiliar', 'Target_Longstrider', 'Target_Jump'}

# Aktywacje zdolnosci klasy na ture (srednia z 4 tur, 1 cel). Zwykly atak, atak druga reka i featy (SS) sie nie licza.
# AT: sekwencje z dawnego `balance_model.py --v4 -v` (usuniety 2026-12-10, historia Git) (Tempo; poz. 20 = 19 + 3 darmowe Szybkie sztuczki Wielkiego finalu w 1 turze).
AT_SEQ = {1: 'L L L W', 2: 'L L L W', 3: 'L L L L', 4: 'LlZl Ll Ll Ll', 5: 'LlZa Ll Ll Ll', 6: 'LlZa Ll Ll A',
          7: 'LlZa A Ll A', 8: 'LlZa La Ll A', 9: 'LaZl La La Ll', 10: 'LaZl La La Ll', 11: 'LaZl La La A',
          12: 'LaZll A A A', 13: 'LaZll A A A', 14: 'LaZll A A A', 15: 'LaZll A A A', 16: 'laZLl A A A',
          17: 'LllZaX A A A', 18: 'LllZaX A A A', 19: 'LllZaX A A A', 20: 'LllZaXlll A A A'}


def at_act(l):
    t = AT_SEQ[l].split()
    return sum(len(x.replace('W', '')) for x in t) / 4


def at_dec(l):
    # kazda aktywacja = wybor skilla; Rozdanie (L/l) dodatkowo wybor wariantu (4); od 4 co ture wybor: akcja czy Szybkie sztuczki
    t = AT_SEQ[l].split()
    var = sum(x.lower().count('l') for x in t) / 4
    return at_act(l) + var + (1 if l >= 4 else 0)


# Vanilla i Nightbringer: struktura tur z tools/vanilla_top_model.py (te same tury co w bazach)
def van_act(b, l):
    if b == 'Wojownik BM':      # Action Surge T1 (od 2, T2 od 17), kosc przewagi 1/ture (od 3)
        return (0.25 if l >= 2 else 0) + (0.25 if l >= 17 else 0) + (1 if l >= 3 else 0)
    if b == 'Mnich OD':         # Grad ciosow co ture (od 2)
        return 1 if l >= 2 else 0
    if b == 'Throwzerker':      # Szal T1; od 3 rzut szalu akcja dodatkowa (T2-4), od 8 dwie; Action Surge od 10
        if l < 3: return 0.25
        a = 0.25 + (0.75 if l < 8 else 1.75)
        return a + (0.25 if l >= 10 else 0)
    if b == 'Gloom/Assassin':   # Dread Ambusher T1 (3), Sneak Attack 1/ture (6), Action Surge T1 (10)
        return (0.25 if l >= 3 else 0) + (1 if l >= 6 else 0) + (0.25 if l >= 10 else 0)
    if b == 'Nightbringer':     # 1-2: Mroczny wybuch / Nightfall; od 3: Klatka T1, potem Nightfall co ture
        return 1.0
    return 0


def van_dec(b, l):
    a = van_act(b, l)
    if b == 'Wojownik BM' and l >= 3: a += 1             # ktory manewr (3-9 znanych)
    if b == 'Mnich OD' and l >= 3: a += 1                # technika Otwartej dloni przy Gradzie ciosow (3 opcje)
    if b == 'Gloom/Assassin' and l >= 11: a += 1         # manewr Wojownika
    if b == 'Throwzerker' and l >= 11: a += 1
    if b == 'Nightbringer' and l >= 3: a += 0.25         # wybor czaru w turze 1 (Klatka albo inny)
    return a


# Liczniki stanu w walce, ktore gracz musi sledzic (oprocz HP). Recznie, z danych i Lua; poziom -> nowe liczniki.
STATES = {
    'AT': {1: ['pula Trikow', 'moj debuff na celu (Atut/Moc)', 'As w rekawie (znacznik po pudle)', '+1 Trik ze zwyklego ataku raz na runde'],
           2: ['kubek DoT na kazdym celu (tury, poziom I-V)', 'Migniecie: ktore uzycie w turze (doplata)'],
           3: ['Tarcza (PW za wydane triki)', 'Tempo (0 trikow na koniec tury / atak kasuje) albo Rytm (ciag roznych skilli)', 'opcja B (Publicznosc raz na runde / Uklon raz na walke)'],
           4: ['Szybkie sztuczki: doplata 1/2/4/8 w turze'],
           5: ['Gwozdz raz na ture', 'Przetasowanie raz na walke'],
           7: ['cien: znizka w oslonie'],
           8: ['Owacja: drabinka (krytyk, zabojstwo, 4 skille)'],
           9: ['drugi styl (Tempo i Rytm naraz)', 'druga opcja B'],
           10: ['Prestiz: 3 rodziny DoT na celu, raz na walke', 'Straznik: przechwycenia 2/4, zdejmuje debuffy'],
           13: ['trzecia opcja B'],
           14: ['Znikajacy lucznik raz na walke'],
           17: ['Ostatni trik (0 trikow na start tury)'],
           20: ['Wielki final: 3 darmowe, potem 1/4/8']},
    'Nightbringer': {1: ['miejsca na czary', 'Pietno Nocy na celu', 'warunek Nightfall (przewaga albo sojusznik)'],
                     2: ['Oko Nocy (przywolaniec)'], 3: ['koncentracja (Klatka)'], 7: ['Pozerajaca noc'],
                     10: ['Polnocne lowy raz na dlugi odpoczynek']},
    'Wojownik BM': {1: ['Drugi oddech'], 2: ['Action Surge'], 3: ['kosci przewagi'], 9: ['Nieustepliwosc']},
    'Mnich OD': {1: ['punkty ki'], 3: ['Odbijanie pociskow'], 5: ['Oszalamiajacy cios (ki)']},
    'Throwzerker': {1: ['Szal (aktywny, ladunki)'], 2: ['Lekkomyslny atak'], 6: ['Atak z zaskoczenia raz na ture'],
                    9: ['Drugi oddech'], 10: ['Action Surge'], 11: ['kosci przewagi'], 17: ['Nieustepliwosc']},
    'Gloom/Assassin': {2: ['miejsca na czary', 'koncentracja (Znak lowcy)'], 3: ['Dread Ambusher T1'],
                       6: ['Atak z zaskoczenia raz na ture'], 8: ['Zabojstwo (1. tura)'], 9: ['Drugi oddech'],
                       10: ['Action Surge'], 11: ['kosci przewagi'], 17: ['Nieustepliwosc']},
}


def summary(name, lv):
    seen_act, seen_res, rows_ = set(), set(), []
    states = 0
    for i, d in enumerate(lv, 1):
        ent = [e for e in d['ent'] if not e.startswith('(multiclass')]
        choice = sum(1 for e in ent if e.startswith('wybor') or e == 'FEAT')
        for a in d['act']:
            if a in NONCOMBAT_ACT:
                continue
            base = re.sub(r'_(II|III)$', '', a)
            seen_act.add(base if not a.startswith('(') else f'{a}#{len(seen_act)}')
        seen_res.update(d['res'])
        states += len(STATES.get(name, {}).get(i, []))
        if name == 'AT':
            act, dec = at_act(i), at_dec(i)
        else:
            act, dec = van_act(name, i), van_dec(name, i)
        rows_.append({'L': i, 'ent': len(ent), 'choice': choice, 'act': len(seen_act), 'pool': len(d['pool']),
                      'res': len(seen_res), 'states': states, 'apt': act, 'dpt': dec})
    return rows_


if __name__ == '__main__':
    dump = '--dump' in sys.argv
    allrows = {}
    for name, plan in BUILDS.items():
        lv = build_levels(plan)
        allrows[name] = summary(name, lv)
        if dump:
            print(f'===== {name}')
            for i, d in enumerate(lv, 1):
                print(f'{i:2} {d["cls"]}{d["k"]}: ENT={d["ent"]} ACT={d["act"]} POOL={len(d["pool"])} RES={d["res"]}')
    if dump:
        sys.exit(0)
    names = list(BUILDS)
    for title, key, fmt in (('Wpisy w panelu awansu (na poziom)', 'ent', '{:>4}'),
                            ('Aktywne zdolnosci klasy na pasku (narastajaco, bez czarow do przygotowania)', 'act', '{:>4}'),
                            ('Liczniki stanu do sledzenia w walce (narastajaco)', 'states', '{:>4}'),
                            ('Aktywacje zdolnosci klasy na ture (1 cel, srednia z 4 tur)', 'apt', '{:>4.2f}'),
                            ('Decyzje na ture (aktywacje + wybor wariantu/manewru/trybu)', 'dpt', '{:>4.2f}')):
        print(f'\n== {title}')
        print('poz | ' + ' | '.join(f'{n:>14}' for n in names))
        for l in range(1, 21):
            print(f'{l:3} | ' + ' | '.join(f'{fmt.format(allrows[n][l-1][key]):>14}' for n in names))
    print('\n== Pasma (wpisy i wybory: suma; reszta: srednia z poziomow pasma)')
    print('pasmo | build          | wpisy | wybory | aktywne | liczniki | aktyw./ture | decyzje/ture')
    for lo, hi in ((1, 8), (9, 20)):
        for n in names:
            r = allrows[n][lo-1:hi]
            k = len(r)
            print(f'{lo:>2}-{hi:<2} | {n:14} | {sum(x["ent"] for x in r):5} | {sum(x["choice"] for x in r):6} | '
                  f'{sum(x["act"] for x in r)/k:7.1f} | {sum(x["states"] for x in r)/k:8.1f} | '
                  f'{sum(x["apt"] for x in r)/k:11.2f} | {sum(x["dpt"] for x in r)/k:12.2f}')
    nb = allrows['Nightbringer']
    print(f'\nNightbringer: pula czarow do przygotowania (poza tabela) narastajaco na 20: {sum(x["pool"] for x in nb)}')
