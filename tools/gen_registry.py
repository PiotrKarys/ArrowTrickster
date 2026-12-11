"""Rejestr Arrow Trickster v2: tools/at_registry.json -> dane i Lua (budowa od zera, P0 2026-12-02).

Uzycie:  python -I tools/gen_registry.py [--check] [--quiet]
  bez flag  zapisuje: ScriptExtender/Lua/Core/Registry.lua oraz Public/<mod>/Stats/Generated/Data/<plik>.txt
            z kazdego tools/stats_src/<plik>.txt (rozwiniete makra list).
  --check   nic nie zapisuje; kod 1, gdy wygenerowane pliki na dysku roznia sie od tego, co powstaloby teraz
            (check_mod.py wola to przed PASS: dane = zrodlo + rejestr, bez recznych poprawek w Public).

Makra w tools/stats_src/*.txt (tylko w wartosciach data "..."):
  {{SPELLID_OR:LISTA}}   SpellId('A') or SpellId('B') ...       (warunki: Conditions, IF(...))
  {{NAMES:LISTA}}        A;B;C                                    (ContainerSpells, listy nazw)
  {{VAL:KLUCZ}}          wartosc z tools/balans.json "wartosci"   (formuly obrazen, liczby balansu)
  {{IDX:KLUCZ:N}}        element N (od 1) listy z balans.json
  {{SUM:KLUCZ:N}}        suma pierwszych N elementow listy (progi Serii z SPLIT_HOP_COSTS)
  {{COST:SPELL}}         pole koszt spella/przerwania z at_registry.json (po rozwinieciu {{VAL:COST_*}}); dla wariantu kontenera:
                         wlasny koszt z pola koszt_wariantow, a bez wpisu koszt kontenera (pakiet 2, decyzja autora 7A)
Pole koszt w at_registry.json tez moze zawierac {{VAL:}}/{{IDX:}} (rozwijane przy wczytaniu, przed listami).
Z tools/balans.json idzie tez TRICKS_PER_LEVEL -> ActionResource(AT_Tricks,N,0) w Progressions.lsx i ProgressionDescriptions.lsx,
liczby w 9 opisach loca EN/PL, HP_BASE/HP_PER_LEVEL -> ClassDescriptions.lsx, *_BY_LEVEL -> Levelmaps/LevelMapValues.lsx,
a cala sekcja "wartosci" -> Registry.lua (pole balance).
Lista = klucz z "listy" w rejestrze; sklad liczony z flag spelli (kontener + warianty). Pusta lista w makrze = blad.
Kod wyjscia: 0 OK, 1 --check: roznice, 2 blad rejestru/zrodla.
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REG = os.path.join(ROOT, 'tools', 'at_registry.json')
BAL = os.path.join(ROOT, 'tools', 'balans.json')
SRC = os.path.join(ROOT, 'tools', 'stats_src')
GEN_HEADER = '// GENEROWANE przez tools/gen_registry.py z tools/stats_src/{name}. NIE EDYTOWAC RECZNIE.\n'
MACRO_RE = re.compile(r'\{\{([A-Z_]+):([A-Za-z0-9_]+)(?::(\d+))?\}\}')
# Pliki ze stats_src, ktore trafiaja do Stats/Generated/ (nie do Data/): ekwipunek startowy.
OUTSIDE_DATA = {'Equipment.txt'}


def mod_dirs():
    mods = os.path.join(ROOT, 'Mods')
    name = [d for d in os.listdir(mods) if os.path.isdir(os.path.join(mods, d))][0]
    return os.path.join(mods, name), os.path.join(ROOT, 'Public', name)


MOD_DIR, PUB_DIR = mod_dirs()
DATA_DIR = os.path.join(PUB_DIR, 'Stats', 'Generated', 'Data')
LUA_OUT = os.path.join(MOD_DIR, 'ScriptExtender', 'Lua', 'Core', 'Registry.lua')


def load_registry():
    with open(REG, encoding='utf-8') as f:
        reg = json.load(f)
    if reg.get('schemat') != 2:
        raise ValueError('at_registry.json: schemat != 2')
    with open(BAL, encoding='utf-8') as f:
        bal = json.load(f)
    reg['_balans'] = {k: v for k, v in bal.get('wartosci', {}).items() if not k.startswith('_')}
    validate_balance(reg['_balans'])
    # koszt w rejestrze odwoluje sie do balansu ({{VAL:}} / {{IDX:}}): rozwijamy przed listami i tricks_cost()
    errors = []
    for section in ('spells', 'interrupts'):
        for s in reg.get(section, []):
            if isinstance(s.get('koszt'), str) and '{{' in s['koszt']:
                s['koszt'] = expand(s['koszt'], {}, f'at_registry.json {s["name"]}.koszt', errors, reg['_balans'])
            for v, c in (s.get('koszt_wariantow') or {}).items():
                if v not in (s.get('warianty') or []):
                    errors.append(f'at_registry.json {s["name"]}.koszt_wariantow: {v} nie jest wariantem')
                elif isinstance(c, str) and '{{' in c:
                    s['koszt_wariantow'][v] = expand(c, {}, f'at_registry.json {s["name"]}.koszt_wariantow.{v}', errors, reg['_balans'])
    if errors:
        raise ValueError('; '.join(errors))
    return reg


def _is_int(v):
    return isinstance(v, int) and not isinstance(v, bool)


def _is_text(v):
    return isinstance(v, str) and v.isascii() and '"' not in v and bool(v.strip())


# Zakresy liczb calkowitych w balans.json: klucz -> (min, max albo None). Brak klucza = blad generatora.
BALANCE_INTS = {
    'TRICKS_PER_LEVEL': (1, None),
    'TRICKS_POOL_THRESHOLD_1': (1, None), 'TRICKS_POOL_THRESHOLD_2': (1, None), 'TRICKS_POOL_THRESHOLD_3': (1, None),
    'TRICKS_POOL_THRESHOLD_4': (1, None), 'TRICKS_POOL_THRESHOLD_5': (1, None), 'TRICKS_POOL_GAIN': (1, None),
    'TRICKS_SHORT_REST_PERCENT': (0, 100),
    # Tempo 0..3: dostepne statusy napisu AT_TEMPO_TXT_0..3 (Mechanics/Tempo.lua)
    'TRICKS_TEMPO_FIRST_TURN': (0, 3), 'TRICKS_TEMPO_EMPTY': (0, 3), 'TRICKS_TEMPO_NONEMPTY': (0, 3),
    'TRICKS_BASIC_ATTACK_GAIN': (0, None), 'TRICKS_ACE_REFUND': (0, None),
    'TRICKS_AUDIENCE_REFUND': (0, None), 'TRICKS_LADDER_REFUND': (0, None), 'TRICKS_DETONATOR_REFUND': (0, None),
    'SHIELD_MIN_THP_PER_TRICK': (1, None), 'SHIELD_CAP_PER_LEVEL': (1, None),
    'CURTAIN_ACTIVE_PER_LEVEL': (1, None),
    'K20_DEBUFF_DC': (1, 20), 'K20_PIERCING_DC': (1, 20), 'K20_VOLLEY_DC': (1, 20), 'K20_SPLIT_CARRY_DC': (1, 20),
    'CUP_ADD_TURNS': (1, None), 'CUP_ADD_TURNS_BIS': (1, None), 'CUP_LEVEL_UP_TURNS': (1, None),
    'CUP_RESET_TURNS': (1, None), 'CUP_MAX_TURNS': (1, None),
    'COST_LACERATING': (0, None), 'COST_SPLIT': (0, None), 'COST_VOLLEY': (0, None), 'COST_PIERCING': (0, None),
    'COST_LACERATING_SHOCK': (1, 3), 'COST_VOLLEY_SHOCK': (1, 3),
    'COST_AIMED': (0, None), 'COST_AIMED_MOVEMENT': (0, None), 'COST_DETONATOR': (0, None), 'COST_VANISH': (0, None), 'COST_CURTAIN': (0, None), 'COST_TELEPORTING': (0, None),
    'FINALE_FREE_USES': (0, None), 'STEP_EXTRA_COST': (0, None), 'SHADOW_DISCOUNT': (0, None),
    'DETONATOR_MIN_DEBUFFS': (1, None),
    'SPLIT_HOP_RADIUS': (1, None), 'VOLLEY_AREA_RADIUS': (1, None), 'UMBRAL_STEP_RANGE': (1, None),
    'SENTINEL_RANGE': (1, None), 'DETONATOR_RANGE': (1, None), 'PIERCING_RANGE': (1, None),
    'SLEIGHT_CHEER_RADIUS': (1, None), 'GRAND_SHOW_AURA_RADIUS': (1, None), 'VANISH_TELEPORT_DIST': (1, None), 'VANISH_STEALTH_BONUS': (0, None), 'VANISH_TURNS': (1, None),
    'DOT_DIE': (2, None), 'DOT_DIE_CORROSION': (2, None), 'DOT_DIE_SHOCK': (2, None), 'BANE_I_DIE': (2, None), 'BANE_II_DIE': (2, None), 'DETONATOR_DIE': (2, None),
    'DETONATOR_DICE_PER_DEBUFF': (1, None), 'SLEIGHT_CHEER_DIE': (2, None), 'SLEIGHT_CHEER_TURNS': (1, None),
    'SHOCK_SAVE_DC_BASE': (0, None), 'SHOCK_DISADV_TURNS': (1, None), 'MAIMED_SLOW_PERCENT': (1, 99),
    'ACE_MARK_TURNS': (1, None), 'SKILL_ATTACK_PENALTY': (None, 0),
    'GRAND_SHOW_ALLY_ATTACK': (0, None), 'PIERCING_SAVE_DC_BASE': (0, None), 'TELE_AREA': (1, None), 'TELE_SAVE_DC_BASE': (0, None),
    'VOLLEY_SHOTS_MIN': (1, None), 'VOLLEY_SHOTS_MAX': (1, None), 'SHOW_FINALE_AT': (1, None),
    'HP_BASE': (1, None), 'HP_PER_LEVEL': (1, None),
}
# Listy liczb calkowitych: klucz -> (dlugosc albo None, minimum elementu, rosnaca?)
BALANCE_INT_LISTS = {
    'SPLIT_HOP_COSTS': (None, 0, False), 'SENTINEL_COSTS': (2, 0, True), 'QUICK_COSTS': (4, 1, True),
    'FINALE_COSTS': (3, 1, True), 'SKILL_BONUS_BY_LEVEL': (20, 0, False),
    # pakiet 2: Korozja po 5 poziomach, wartosci >= 1, niemalejace (kosci DoT-u i kara KP rosna z poziomem)
    'DOT_DICE_CORROSION': (5, 1, 'nondecreasing'), 'CORROSION_AC_PENALTY': (5, 1, 'nondecreasing'),
}
# Kosci DoT-ow: tylko prawdziwe kosci gry (k4/k6/k8/k10/k12)
BALANCE_DOT_DICE = ('DOT_DIE', 'DOT_DIE_CORROSION', 'DOT_DIE_SHOCK')
# Klucze czytane bezposrednio przez ten generator (progresja, loca, ClassDescriptions, LevelMapy); check_mod.py liczy je
# jako uzyte (pozostale klucze musza wystapic w stats_src, at_registry.json albo R.balance w Lua).
GENERATOR_KEYS = {
    'TRICKS_PER_LEVEL', 'TRICKS_POOL_THRESHOLD_1', 'TRICKS_POOL_THRESHOLD_2', 'TRICKS_POOL_THRESHOLD_3',
    'TRICKS_POOL_THRESHOLD_4', 'TRICKS_POOL_THRESHOLD_5', 'TRICKS_POOL_GAIN', 'TRICKS_SHORT_REST_PERCENT',
    'TRICKS_TEMPO_FIRST_TURN', 'TRICKS_TEMPO_EMPTY', 'TRICKS_TEMPO_NONEMPTY', 'TRICKS_BASIC_ATTACK_GAIN',
    'TRICKS_ACE_REFUND', 'TRICKS_AUDIENCE_REFUND', 'TRICKS_LADDER_REFUND',
    'HP_BASE', 'HP_PER_LEVEL', 'MOC_BY_LEVEL', 'MOC_HALF_BY_LEVEL', 'SKILL_BONUS_BY_LEVEL',
}
# Listy tekstow (formuly kosci) dlugosci 20: wartosci LevelMap na poziomy 1..20
BALANCE_TEXT_LISTS = {'MOC_BY_LEVEL': 20, 'MOC_HALF_BY_LEVEL': 20}


def validate_balance(bal):
    for k, v in bal.items():
        if not re.fullmatch(r'[A-Z0-9_]+', k):
            raise ValueError(f'balans.json: klucz {k} (tylko A-Z, 0-9, _)')
        if isinstance(v, list):
            if not v or not (all(_is_int(x) for x in v) or all(_is_text(x) for x in v)):
                raise ValueError(f'balans.json: {k} = {v!r} (niepusta lista samych liczb calkowitych albo samych tekstow ASCII)')
        elif not (_is_int(v) or _is_text(v)):
            raise ValueError(f'balans.json: {k} = {v!r} (liczba, niepusty tekst ASCII bez cudzyslowow albo lista)')
    for key, (lo, hi) in BALANCE_INTS.items():
        v = bal.get(key)
        if not _is_int(v) or (lo is not None and v < lo) or (hi is not None and v > hi):
            raise ValueError(f'balans.json: {key} musi byc liczba calkowita w zakresie {lo if lo is not None else "..."}..{hi if hi is not None else "..."}')
    for key, (n, lo, rising) in BALANCE_INT_LISTS.items():
        v = bal.get(key)
        if not isinstance(v, list) or not v or not all(_is_int(x) and x >= lo for x in v) or (n and len(v) != n):
            raise ValueError(f'balans.json: {key} musi byc lista {n or ">= 2"} liczb calkowitych >= {lo}')
        if rising == 'nondecreasing':
            if v != sorted(v):
                raise ValueError(f'balans.json: {key} musi byc niemalejaca')
        elif rising and v != sorted(set(v)):
            raise ValueError(f'balans.json: {key} musi rosnac')
    for key in BALANCE_DOT_DICE:
        if bal[key] not in (4, 6, 8, 10, 12):
            raise ValueError(f'balans.json: {key} musi byc koscia gry (4, 6, 8, 10 albo 12)')
    if len(bal['SPLIT_HOP_COSTS']) < 2:
        raise ValueError('balans.json: SPLIT_HOP_COSTS - co najmniej 2 cele (doplata za cel k, cel 1 = strzal startowy)')
    for key, n in BALANCE_TEXT_LISTS.items():
        v = bal.get(key)
        if not isinstance(v, list) or len(v) != n or not all(_is_text(x) for x in v):
            raise ValueError(f'balans.json: {key} musi byc lista {n} tekstow (poziomy 1..{n})')
    thresholds = [bal[f'TRICKS_POOL_THRESHOLD_{i}'] for i in range(1, 6)]
    if thresholds != sorted(set(thresholds)):
        raise ValueError('balans.json: progi TRICKS_POOL_THRESHOLD_1..5 musza byc rosnace')
    if bal['VOLLEY_SHOTS_MIN'] > bal['VOLLEY_SHOTS_MAX']:
        raise ValueError('balans.json: VOLLEY_SHOTS_MIN > VOLLEY_SHOTS_MAX')
    if not _is_text(bal.get('SLEIGHT_RESTORE')):
        raise ValueError('balans.json: SLEIGHT_RESTORE musi byc formula (tekst)')


def tricks_cost(spell, variant=None):
    """Koszt w Trikach z pola koszt ("ActionPoint:1;AT_Tricks:2" -> 2; brak = 0). variant = nazwa wariantu kontenera:
    wlasny koszt z koszt_wariantow, bez wpisu koszt kontenera."""
    cost = spell.get('koszt') or ''
    if variant is not None:
        cost = (spell.get('koszt_wariantow') or {}).get(variant, cost) or ''
    m = re.search(r'AT_Tricks:(\d+)', cost)
    return int(m.group(1)) if m else 0


def variant_costs(reg):
    """Warianty z wlasnym kosztem: nazwa wariantu -> koszt w Trikach (Registry.lua: variantTricks)."""
    return {v: tricks_cost(s, v) for s in reg.get('spells', []) for v in (s.get('koszt_wariantow') or {})}


def lists(reg):
    """LISTA -> posortowane nazwy (spell + jego warianty) wg definicji listy w rejestrze:
    flaga (albo flagi = dowolna z nich), koszt_trikow (liczba albo lista dozwolonych kosztow), wewnetrzne (true = takze
    spelle wewnetrzne: skoki Splittinga), bez_flagi (flagi wykluczajace, np. bez_uklonu). Spell wewnetrzny bez
    wewnetrzne=true nie trafia na liste."""
    out = {}
    for key, d in reg.get('listy', {}).items():
        flags = d.get('flagi') or ([d['flaga']] if d.get('flaga') else [])
        excl = d.get('bez_flagi') or []
        costs = d.get('koszt_trikow')
        if isinstance(costs, int):
            costs = [costs]
        names = set()
        for s in reg.get('spells', []):
            if s.get('wewnetrzny') and not d.get('wewnetrzne'):
                continue
            if flags and not any(s.get(f) for f in flags):
                continue
            if any(s.get(f) for f in excl):
                continue
            # koszt liczony osobno dla kontenera i dla kazdego wariantu (koszt_wariantow, pakiet 2)
            if costs is None or tricks_cost(s) in costs:
                names.add(s['name'])
            for v in s.get('warianty', []):
                if costs is None or tricks_cost(s, v) in costs:
                    names.add(v)
        out[key] = sorted(names)
    return out


def expand(text, lst, where, errors, bal=None, reg=None):
    def sub(m):
        kind, key, idx = m.group(1), m.group(2), m.group(3)
        if (idx is not None) != (kind in ('IDX', 'SUM')):
            errors.append(f'{where}: makro {kind} {"wymaga" if kind in ("IDX", "SUM") else "nie przyjmuje"} indeksu :N')
            return m.group(0)
        if kind == 'COST':
            spells = {s['name']: s for s in (reg or {}).get('spells', []) + (reg or {}).get('interrupts', [])}
            for s in (reg or {}).get('spells', []):   # wariant kontenera: wlasny koszt albo koszt kontenera
                for v in s.get('warianty', []):
                    if v in (s.get('koszt_wariantow') or {}):
                        spells[v] = {'koszt': s['koszt_wariantow'][v]}
                    elif v not in spells:
                        spells[v] = s
            if key not in spells or not spells[key].get('koszt'):
                errors.append(f'{where}: COST - brak kosztu {key} w at_registry.json')
                return m.group(0)
            return spells[key]['koszt']
        if kind in ('VAL', 'IDX', 'SUM'):
            if key not in (bal or {}):
                errors.append(f'{where}: nieznany klucz balansu {key} (tools/balans.json)')
                return m.group(0)
            v = bal[key]
            if kind == 'VAL':
                if isinstance(v, list):
                    errors.append(f'{where}: {key} to lista - uzyj {{{{IDX:{key}:N}}}} albo {{{{SUM:{key}:N}}}}')
                    return m.group(0)
                return str(v)
            n = int(idx)
            if not isinstance(v, list) or not 1 <= n <= len(v) or (kind == 'SUM' and not all(_is_int(x) for x in v)):
                errors.append(f'{where}: {kind}:{key}:{n} - poza lista (1..{len(v) if isinstance(v, list) else 0})')
                return m.group(0)
            return str(v[n - 1]) if kind == 'IDX' else str(sum(v[:n]))
        if key not in lst:
            errors.append(f'{where}: nieznana lista {key}')
            return m.group(0)
        names = lst[key]
        if not names:
            errors.append(f'{where}: lista {key} jest pusta (makro {kind})')
            return m.group(0)
        if kind == 'SPELLID_OR':
            return ' or '.join(f"SpellId('{n}')" for n in names)
        if kind == 'NAMES':
            return ';'.join(names)
        errors.append(f'{where}: nieznane makro {kind}')
        return m.group(0)
    return MACRO_RE.sub(sub, text)


def gen_stats(reg, errors):
    """{sciezka wyjscia: tresc} z tools/stats_src/*.txt."""
    out = {}
    if not os.path.isdir(SRC):
        return out
    lst = lists(reg)
    for fn in sorted(os.listdir(SRC)):
        if not fn.endswith('.txt'):
            continue
        with open(os.path.join(SRC, fn), encoding='utf-8') as f:
            src_lines = f.read().splitlines()
        lines = []
        for i, line in enumerate(src_lines, 1):
            if '{{' in line and not line.lstrip().startswith('data '):
                errors.append(f'stats_src/{fn}:{i}: makro poza wartoscia data')
            lines.append(expand(line, lst, f'stats_src/{fn}:{i}', errors, reg['_balans'], reg))
        if fn in OUTSIDE_DATA:   # Equipment.txt: bez naglowka-komentarza (inny format pliku niz Data/*.txt)
            out[os.path.join(os.path.dirname(DATA_DIR), fn)] = '\n'.join(lines).rstrip('\n') + '\n'
        else:
            out[os.path.join(DATA_DIR, fn)] = GEN_HEADER.format(name=fn) + '\n'.join(lines).rstrip('\n') + '\n'
    return out


# ------------------------------------------------------------------ Lua
LUA_KEYWORDS = {'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'goto', 'if', 'in', 'local',
                'nil', 'not', 'or', 'repeat', 'return', 'then', 'true', 'until', 'while'}


def lua(v, ind=0):
    sp = '    ' * ind
    if v is None:
        return 'nil'
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, int):
        return repr(v)
    if isinstance(v, float):
        # audyt D11: inf/nan nie maja literalu w Lua (repr daje 'inf'/'nan' = zmienna nil) -> blad generatora
        if v != v or v in (float('inf'), float('-inf')):
            raise ValueError(f'lua(): {v!r} nie ma literalu w Lua')
        return repr(v)
    if isinstance(v, str):
        # audyt D11: znaki sterujace (nowa linia, tab...) jako \ddd, zeby literal nie lamal linii
        body = v.replace('\\', '\\\\').replace('"', '\\"')
        return '"' + ''.join(c if 32 <= ord(c) != 127 else '\\%03d' % ord(c) for c in body) + '"'
    if isinstance(v, (list, tuple)):
        if not v:
            return '{}'
        return '{\n' + ''.join(f'{sp}    {lua(x, ind + 1)},\n' for x in v) + sp + '}'
    if isinstance(v, dict):
        if not v:
            return '{}'
        parts = []
        for k in sorted(v, key=str):
            # audyt D11: slowo kluczowe Lua (end, function...) albo nie-identyfikator -> ["klucz"]
            ident = isinstance(k, str) and re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', k) and k not in LUA_KEYWORDS
            key = k if ident else f'[{lua(k)}]'
            parts.append(f'{sp}    {key} = {lua(v[k], ind + 1)},\n')
        return '{\n' + ''.join(parts) + sp + '}'
    raise TypeError(type(v))


def gen_lua(reg):
    def strip(d):
        return {k: v for k, v in d.items() if not k.startswith('_') and k != 'name'}

    def strip_keep(d):
        return {k: v for k, v in d.items() if not k.startswith('_') and v is not None}
    data = {
        'schema': reg['schemat'],
        'mod': dict(reg['mod']),
        'spells': {s['name']: dict(strip(s), koszt_trikow=tricks_cost(s)) for s in reg.get('spells', [])},
        'passives': {p['name']: strip(p) for p in reg.get('passives', [])},
        'statuses': {s['name']: strip(s) for s in reg.get('statuses', [])},
        'variantTricks': variant_costs(reg),
        'myDebuffs': sorted(s['name'] for s in reg.get('statuses', []) if s.get('moj_debuff')),
        'debuffFamilies': [strip_keep(f) for f in reg.get('rodziny_debuffow', [])],
        'debuffRequests': {z['name']: strip(z) for z in reg.get('zadania_debuffow', []) if 'name' in z},
        'choices': {k: strip(v) for k, v in reg.get('wybory', {}).items() if not k.startswith('_')},
        'interrupts': {i['name']: strip(i) for i in reg.get('interrupts', [])},
        'basicAttacks': list(reg.get('zwykle_ataki', [])),
        'lists': lists(reg),
        'probe': {'spells': list(reg.get('probe', {}).get('spells', []))},
        'balance': dict(reg['_balans']),
    }
    return ('-- GENEROWANE przez tools/gen_registry.py z tools/at_registry.json. NIE EDYTOWAC RECZNIE.\n'
            '-- Zrodlo prawdy: tools/at_registry.json (build.ps1 regeneruje przed pakowaniem).\n'
            'return ' + lua(data) + '\n')


def check_requests(reg, errors):
    """zadania_debuffow (audyt E): znane rodziny, wariant nalezy do skilla, kazdy wariant Rozdania i Salwy ma dokladnie jedno zadanie."""
    fams = {f['id'] for f in reg.get('rodziny_debuffow', [])}
    spells = {s['name']: s for s in reg.get('spells', [])}
    seen = {}
    for z in reg.get('zadania_debuffow', []):
        if 'name' not in z:
            continue
        n = z['name']
        pref = {'AT_Lacerating': 'AT_DREQ_', 'AT_Volley': 'AT_VREQ_'}.get(z.get('skill'))
        if pref is None or not n.startswith(pref):
            errors.append(f'zadania_debuffow: {n} - skill {z.get("skill")} (AT_Lacerating -> AT_DREQ_*, AT_Volley -> AT_VREQ_*)')
        if not z.get('rodziny'):
            errors.append(f'zadania_debuffow: {n} - brak rodzin')
        for f in z.get('rodziny') or []:
            if f not in fams:
                errors.append(f'zadania_debuffow: {n} - nieznana rodzina {f}')
        if z.get('wariant') not in (spells.get(z.get('skill')) or {}).get('warianty', []):
            errors.append(f'zadania_debuffow: {n} - {z.get("wariant")} nie jest wariantem {z.get("skill")}')
        seen.setdefault(z.get('wariant'), []).append(n)
    for sk in ('AT_Lacerating', 'AT_Volley'):
        for w in (spells.get(sk) or {}).get('warianty', []):
            if len(seen.get(w, [])) != 1:
                errors.append(f'zadania_debuffow: wariant {w} ma {len(seen.get(w, []))} zadan (ma byc 1)')


TRICKS_RX = re.compile(r'ActionResource\(AT_Tricks,\d+,0\)')
# Opis przyrostu puli w loca (uchwyt -> wzorzec z liczba w grupie 2). Brak dopasowania = blad generatora.
TRICKS_LOCA = {
    'ha406df1fg77b6g5c75g8b31g9a1b08269e60': [r'(pool of )(\d+)( Tricks)', r'(pulę )(\d+)( trików)'],
    'h6b8ca297g8309g4364g9ea8g8d22f23596eb': [r'(increase by )(\d+)(\.)', r'(rośnie o )(\d+)(\.)'],
}
def replace_loca_content(body, handle, text, lang, errors):
    match = re.search(r'(<content contentuid="' + handle + r'"[^>]*>)(.*?)(</content>)', body)
    if not match:
        errors.append(f'loca {lang}: brak uchwytu {handle}')
        return body
    return body[:match.start(2)] + text + body[match.end(2):]


def polish_tricks(n):
    if n == 1:
        return 'trik'
    if n % 10 in (2, 3, 4) and n % 100 not in (12, 13, 14):
        return 'triki'
    return 'trik\u00f3w'


def polish_extra_tricks(n):
    """Liczba + 'dodatkowy trik' w odmianie (1 dodatkowy trik, 2-4 dodatkowe triki, 5+ dodatkowych trikow)."""
    if n == 1:
        return 'dodatkowy trik'
    if n % 10 in (2, 3, 4) and n % 100 not in (12, 13, 14):
        return 'dodatkowe triki'
    return 'dodatkowych trik\u00f3w'


def gen_tricks_per_level(reg, errors):
    """TRICKS_PER_LEVEL z balans.json -> wartosci zasobu w progresji i opisach oraz liczba w loca EN/PL."""
    n = expand('{{VAL:TRICKS_PER_LEVEL}}', {}, 'progresja', errors, reg['_balans'])
    if errors:
        return {}
    out = {}
    for rel in ('Progressions/Progressions.lsx', 'Progressions/ProgressionDescriptions.lsx'):
        p = os.path.join(PUB_DIR, *rel.split('/'))
        body = read(p)
        if body is None or not TRICKS_RX.search(body):
            errors.append(f'{rel}: brak ActionResource(AT_Tricks,N,0)')
            continue
        out[p] = TRICKS_RX.sub(f'ActionResource(AT_Tricks,{n},0)', body)
    for lang in ('English/english.xml', 'Polish/polish.xml'):
        p = os.path.join(MOD_DIR, 'Localization', *lang.split('/'))
        body = read(p)
        if body is None:
            errors.append(f'loca {lang}: brak pliku')
            continue
        for handle, pats in TRICKS_LOCA.items():
            m = re.search(r'(<content contentuid="' + handle + r'"[^>]*>)(.*?)(</content>)', body)
            if not m:
                errors.append(f'loca {lang}: brak uchwytu {handle}')
                continue
            text, hits = m.group(2), 0
            for pat in pats:
                text, k = re.subn(pat, lambda mm: f'{mm.group(1)}{n}{mm.group(3)}', text, count=1)
                hits += k
            if hits != 1:
                errors.append(f'loca {lang}: {handle} - nie znalazlem liczby trikow do podmiany')
                continue
            body = body[:m.start(2)] + text + body[m.end(2):]
        balance = reg['_balans']
        thresholds = [balance[f'TRICKS_POOL_THRESHOLD_{i}'] for i in range(1, 6)]
        if lang.startswith('English'):
            threshold_text = ', '.join(map(str, thresholds[:-1])) + ', and ' + str(thresholds[-1])
            tempo_text = (
                f"At the start of your turn in combat, regain {balance['TRICKS_TEMPO_NONEMPTY']} Tricks, "
                f"or {balance['TRICKS_TEMPO_EMPTY']} if you ended your previous turn with none. "
                f"You regain nothing if you made a basic attack in your previous turn. "
                f"On your first turn in combat, regain {balance['TRICKS_TEMPO_FIRST_TURN']} "
                f"{'Trick' if balance['TRICKS_TEMPO_FIRST_TURN'] == 1 else 'Tricks'}."
            )
            pool_text = (
                f"Your pool of Tricks increases by {balance['TRICKS_POOL_GAIN']} for each combined "
                f"Dexterity and Charisma modifier threshold met: {threshold_text}."
            )
        else:
            threshold_text = ', '.join(map(str, thresholds[:-1])) + ' oraz ' + str(thresholds[-1])
            first = balance['TRICKS_TEMPO_FIRST_TURN']
            nonempty = balance['TRICKS_TEMPO_NONEMPTY']
            empty = balance['TRICKS_TEMPO_EMPTY']
            tempo_text = (
                f"Na początku tury w walce odzyskujesz {nonempty} {polish_tricks(nonempty)}, "
                f"a {empty} {polish_tricks(empty)}, jeśli poprzednią turę skończyłeś bez trików. "
                f"Nic nie odzyskujesz, jeśli w poprzedniej turze wykonałeś zwykły atak. "
                f"W pierwszej turze walki odzyskujesz {first} {polish_tricks(first)}."
            )
            pool_text = (
                f"Twoja pula trików zwiększa się o {balance['TRICKS_POOL_GAIN']} za każdy osiągnięty "
                f"próg sumy modyfikatorów Zręczności i Charyzmy: {threshold_text}."
            )
        short_rest = balance['TRICKS_SHORT_REST_PERCENT']
        basic_gain = balance['TRICKS_BASIC_ATTACK_GAIN']
        ace_refund = balance['TRICKS_ACE_REFUND']
        audience_refund = balance['TRICKS_AUDIENCE_REFUND']
        ladder_refund = balance['TRICKS_LADDER_REFUND']
        if lang.startswith('English'):
            resource_text = (
                "Resource of the Arrow Trickster. Spent on trick shots. "
                f"Fully restored on a Long Rest; a Short Rest restores {short_rest}%."
            )
            short_rest_text = f"A Short Rest restores {short_rest}% of your Tricks."
            class_text = (
                f"You gain a pool of {n} Tricks, the resource of your abilities, plus {balance['TRICKS_POOL_GAIN']} "
                f"for each combined Dexterity and Charisma modifier threshold met: {threshold_text}. "
                f"A Long Rest restores all of them; a Short Rest restores {short_rest}% of the pool. "
                f"In combat, your first basic weapon attack that hits each round restores {basic_gain} "
                f"{'Trick' if basic_gain == 1 else 'Tricks'}."
            )
            ace_text = (
                "Your abilities deal an extra [1] to targets that already have one of your conditions. "
                f"Abilities that make an Attack Roll have {balance['SKILL_ATTACK_PENALTY']} to the &lt;LSTag Tooltip=&quot;AttackRoll&quot;&gt;Attack Roll&lt;/LSTag&gt;."
                "&lt;br&gt;&lt;LSTag Type=&quot;Status&quot; Tooltip=&quot;AT_ACE_MARK&quot;&gt;Ace in the Hole&lt;/LSTag&gt;: when you miss a target "
                "with an ability, your next attack against it has &lt;LSTag Tooltip=&quot;Advantage&quot;&gt;Advantage&lt;/LSTag&gt;. "
                "If that attack is an ability that hits a target with one of your conditions, "
                f"regain {ace_refund} {'Trick' if ace_refund == 1 else 'Tricks'}. "
                "&lt;LSTag Tooltip=&quot;OpportunityAttack&quot;&gt;Opportunity Attacks&lt;/LSTag&gt; don't use it up."
            )
            audience_text = (
                "When you kill an enemy that has one of your conditions, "
                f"regain {audience_refund} {'Trick' if audience_refund == 1 else 'Tricks'}. Once per round. "
                "You also gain the &lt;LSTag Type=&quot;Spell&quot; Tooltip=&quot;AT_Curtain_Active&quot;&gt;Curtain Call&lt;/LSTag&gt; ability."
            )
            ladder_text = (
                "On your turn, a &lt;LSTag Tooltip=&quot;CriticalHit&quot;&gt;Critical Hit&lt;/LSTag&gt; with an ability, killing an enemy, "
                "and your fourth ability in Rhythm each grant one ovation per turn. The first ovation restores an "
                "&lt;LSTag Tooltip=&quot;Action&quot;&gt;Action&lt;/LSTag&gt;, the second a "
                "&lt;LSTag Type=&quot;ActionResource&quot; Tooltip=&quot;BonusActionPoint&quot;&gt;Bonus Action&lt;/LSTag&gt;, "
                f"and the third restores {ladder_refund} {'Trick' if ladder_refund == 1 else 'Tricks'}. "
                "If your turn ends with no Tricks and you earned an ovation during it, "
                f"you gain {ladder_refund} extra {'Trick' if ladder_refund == 1 else 'Tricks'} at the start of your next turn, unless "
                "&lt;LSTag Type=&quot;Passive&quot; Tooltip=&quot;AT_Tempo&quot;&gt;Tempo&lt;/LSTag&gt; already granted you its bonus for ending with none."
            )
        else:
            resource_text = (
                "Zasób sztukmistrza łuku. Wydawany na trikowe strzały. "
                f"Długi odpoczynek przywraca całość, a krótki {short_rest}% zasobu."
            )
            short_rest_text = (
                f"&lt;LSTag Tooltip=&quot;ShortRest&quot;&gt;Krótki odpoczynek&lt;/LSTag&gt; "
                f"przywraca {short_rest}% twoich trików."
            )
            class_text = (
                f"Zyskujesz pulę {n} trików, zasobu twoich zdolności, plus {balance['TRICKS_POOL_GAIN']} za każdy "
                f"osiągnięty próg sumy modyfikatorów Zręczności i Charyzmy: {threshold_text}. "
                f"Długi odpoczynek przywraca całość, a krótki {short_rest}% puli. "
                f"W walce pierwszy trafiony zwykły atak bronią w rundzie przywraca {basic_gain} "
                f"{polish_tricks(basic_gain)}."
            )
            ace_text = (
                "Twoje zdolności zadają dodatkowo [1] celom, które mają już jeden z twoich efektów. "
                f"Zdolności z testem ataku mają {balance['SKILL_ATTACK_PENALTY']} do &lt;LSTag Tooltip=&quot;AttackRoll&quot;&gt;testu ataku&lt;/LSTag&gt;."
                "&lt;br&gt;&lt;LSTag Type=&quot;Status&quot; Tooltip=&quot;AT_ACE_MARK&quot;&gt;As w rękawie&lt;/LSTag&gt;: gdy chybisz cel zdolnością, "
                "następny atak przeciwko niemu ma &lt;LSTag Tooltip=&quot;Advantage&quot;&gt;ułatwienie&lt;/LSTag&gt;. "
                "Jeśli to zdolność, która trafi cel z twoim efektem, odzyskujesz "
                f"{ace_refund} {polish_tricks(ace_refund)}. "
                "&lt;LSTag Tooltip=&quot;OpportunityAttack&quot;&gt;Ataki okazyjne&lt;/LSTag&gt; go nie zużywają."
            )
            audience_text = (
                "Gdy zabijesz wroga z jednym z twoich efektów, odzyskujesz "
                f"{audience_refund} {polish_tricks(audience_refund)}. Raz na rundę. "
                "Zyskujesz też zdolność &lt;LSTag Type=&quot;Spell&quot; Tooltip=&quot;AT_Curtain_Active&quot;&gt;Podniesienie kurtyny&lt;/LSTag&gt;."
            )
            ladder_text = (
                "W twojej turze &lt;LSTag Tooltip=&quot;CriticalHit&quot;&gt;trafienie krytyczne&lt;/LSTag&gt; zdolnością, zabicie wroga "
                "i czwarta zdolność w Rytmie dają po jednej owacji raz na turę. Pierwsza owacja przywraca "
                "&lt;LSTag Tooltip=&quot;Action&quot;&gt;akcję&lt;/LSTag&gt;, druga "
                "&lt;LSTag Type=&quot;ActionResource&quot; Tooltip=&quot;BonusActionPoint&quot;&gt;akcję dodatkową&lt;/LSTag&gt;, "
                f"a trzecia przywraca {ladder_refund} {polish_tricks(ladder_refund)}. "
                "Jeśli skończysz turę bez trików, a w jej trakcie zdobyłeś owację, na początku następnej tury "
                f"zyskujesz {ladder_refund} {polish_extra_tricks(ladder_refund)}, chyba że "
                "&lt;LSTag Type=&quot;Passive&quot; Tooltip=&quot;AT_Tempo&quot;&gt;Tempo&lt;/LSTag&gt; wypłaciło ci już premię za brak trików."
            )
        body = replace_loca_content(
            body, 'h61f2891dg30d5g4427gab65g1bbf9515d4c5', tempo_text, lang, errors)
        body = replace_loca_content(
            body, 'hecfd9c11g22dfg4e82gb0d5gd556a215d935', pool_text, lang, errors)
        body = replace_loca_content(body, 'ha2870e3cg6dffg48eagb3f0g2d7577810fe2', resource_text, lang, errors)
        body = replace_loca_content(body, 'he047e6acge554g456agb922gd01a2f5cc3c1', short_rest_text, lang, errors)
        body = replace_loca_content(body, 'ha406df1fg77b6g5c75g8b31g9a1b08269e60', class_text, lang, errors)
        body = replace_loca_content(body, 'h25c7c972ge654g5fceg9818gfaffc7225c14', ace_text, lang, errors)
        body = replace_loca_content(body, 'h835a43dag6851g59aegbe0fg448f429a5c7a', audience_text, lang, errors)
        body = replace_loca_content(body, 'hf68caf19gbca8g4e13gabc8ge650af7d59cf', ladder_text, lang, errors)
        out[p] = body
    return out


LEVELMAP_KEYS = {'AT_Moc': 'MOC_BY_LEVEL', 'AT_MocHalf': 'MOC_HALF_BY_LEVEL', 'AT_SkillBonus': 'SKILL_BONUS_BY_LEVEL'}


def gen_class_numbers(reg, errors):
    """balans.json -> HP klasy (ClassDescriptions.lsx: BaseHp, HpPerLevel) i LevelMapy AT_Moc/AT_MocHalf/AT_SkillBonus
    (Levelmaps/LevelMapValues.lsx: Level1..Level20). Podmiana wartosci w miejscu; reszta pliku bez zmian."""
    bal, out = reg['_balans'], {}
    p = os.path.join(PUB_DIR, 'ClassDescriptions', 'ClassDescriptions.lsx')
    body = read(p)
    if body is None:
        errors.append('ClassDescriptions.lsx: brak pliku')
    else:
        for attr, key in (('BaseHp', 'HP_BASE'), ('HpPerLevel', 'HP_PER_LEVEL')):
            body, k = re.subn(r'(<attribute id="' + attr + r'" type="int32" value=")\d+(")',
                              lambda m: f'{m.group(1)}{bal[key]}{m.group(2)}', body)
            if k != 1:
                errors.append(f'ClassDescriptions.lsx: {attr} wystepuje {k} razy (ma byc 1)')
        out[p] = body
    p = os.path.join(PUB_DIR, 'Levelmaps', 'LevelMapValues.lsx')
    body = read(p)
    if body is None:
        errors.append('LevelMapValues.lsx: brak pliku')
        return out
    nodes = list(re.finditer(r'<node id="LevelMapSeries">.*?</node>', body, re.S))
    found, parts, pos = set(), [], 0
    for m in nodes:
        node = m.group(0)
        name = re.search(r'<attribute id="Name" type="FixedString" value="([^"]+)"/>', node)
        key = LEVELMAP_KEYS.get(name.group(1)) if name else None
        if key:
            found.add(name.group(1))
            values = bal[key]

            def level(mm, values=values):
                return f'{mm.group(1)}{values[int(mm.group(2)) - 1]}{mm.group(3)}'
            node, k = re.subn(r'(<attribute id="Level(\d+)" type="LSString" value=")[^"]*(")', level, node)
            if k != 20:
                errors.append(f'LevelMapValues.lsx: {name.group(1)} ma {k} poziomow (ma byc 20)')
        parts.append(body[pos:m.start()] + node)
        pos = m.end()
    parts.append(body[pos:])
    for n in LEVELMAP_KEYS:
        if n not in found:
            errors.append(f'LevelMapValues.lsx: brak LevelMap {n}')
    out[p] = ''.join(parts)
    return out


def outputs(reg, errors):
    check_requests(reg, errors)
    out = {LUA_OUT: gen_lua(reg)}
    out.update(gen_stats(reg, errors))
    out.update(gen_tricks_per_level(reg, errors))
    out.update(gen_class_numbers(reg, errors))
    return out


def read(path):
    try:
        with open(path, encoding='utf-8', newline='') as f:
            return f.read()
    except OSError:
        return None


def main():
    quiet = '--quiet' in sys.argv
    try:
        reg = load_registry()
    except (OSError, ValueError) as e:
        print(f'FAIL rejestr: {e}')
        return 2
    errors = []
    out = outputs(reg, errors)
    if errors:
        for e in errors:
            print('FAIL', e)
        return 2
    # pliki Data bez zrodla w stats_src = reczne staty w Public (zakazane od P0)
    orphans = []
    if os.path.isdir(DATA_DIR):
        for fn in sorted(os.listdir(DATA_DIR)):
            if fn.endswith('.txt') and os.path.join(DATA_DIR, fn) not in out:
                orphans.append(fn)
    if '--check' in sys.argv:
        diff = [p for p, body in out.items() if read(p) != body]
        for p in diff:
            print('DIFF', os.path.relpath(p, ROOT))
        for fn in orphans:
            print('ORPHAN', f'Stats/Generated/Data/{fn} bez zrodla w tools/stats_src/')
        if not quiet:
            print(f'gen_registry --check: {len(out)} plikow, roznic {len(diff)}, sierot {len(orphans)}')
        return 1 if diff or orphans else 0
    for p, body in out.items():
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'w', encoding='utf-8', newline='\n') as f:
            f.write(body)
    for fn in orphans:
        print('WARN', f'Stats/Generated/Data/{fn} bez zrodla w tools/stats_src/ (check_mod da FAIL)')
    if not quiet:
        for p in out:
            print('zapis', os.path.relpath(p, ROOT))
    return 0


if __name__ == '__main__':
    sys.exit(main())
