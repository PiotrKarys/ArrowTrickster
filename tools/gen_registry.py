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
Z tools/balans.json idzie tez TRICKS_PER_LEVEL -> ActionResource(AT_Tricks,N,0) w Progressions.lsx i ProgressionDescriptions.lsx
oraz liczba w opisie przyrostu puli (loca EN/PL), a cala sekcja "wartosci" -> Registry.lua (pole balance).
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
MACRO_RE = re.compile(r'\{\{([A-Z_]+):([A-Z0-9_]+)\}\}')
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
    for k, v in reg['_balans'].items():
        if not re.fullmatch(r'[A-Z0-9_]+', k):
            raise ValueError(f'balans.json: klucz {k} (tylko A-Z, 0-9, _)')
        if not isinstance(v, (int, str)) or isinstance(v, bool) or (isinstance(v, str) and (not v.isascii() or '"' in v or not v.strip())):
            raise ValueError(f'balans.json: {k} = {v!r} (liczba albo niepusty tekst ASCII bez cudzyslowow)')
    if not isinstance(reg['_balans'].get('TRICKS_PER_LEVEL'), int) or reg['_balans']['TRICKS_PER_LEVEL'] < 1:
        raise ValueError('balans.json: TRICKS_PER_LEVEL musi byc liczba calkowita >= 1')
    required_ints = {
        'TRICKS_POOL_THRESHOLD_1': 1, 'TRICKS_POOL_THRESHOLD_2': 1, 'TRICKS_POOL_THRESHOLD_3': 1,
        'TRICKS_POOL_THRESHOLD_4': 1, 'TRICKS_POOL_THRESHOLD_5': 1, 'TRICKS_POOL_GAIN': 1,
        'TRICKS_SHORT_REST_PERCENT': 0, 'TRICKS_TEMPO_FIRST_TURN': 0, 'TRICKS_TEMPO_EMPTY': 0,
        'TRICKS_TEMPO_NONEMPTY': 0, 'TRICKS_BASIC_ATTACK_GAIN': 0, 'TRICKS_ACE_REFUND': 0,
        'TRICKS_AUDIENCE_REFUND': 0, 'TRICKS_LADDER_REFUND': 0, 'SHIELD_MIN_THP_PER_TRICK': 1,
        'SHIELD_CAP_PER_LEVEL': 1, 'CURTAIN_CAP_PER_LEVEL': 1, 'CURTAIN_START_TRICKS': 1,
    }
    for key, minimum in required_ints.items():
        value = reg['_balans'].get(key)
        if not isinstance(value, int) or isinstance(value, bool) or value < minimum:
            raise ValueError(f'balans.json: {key} musi byc liczba calkowita >= {minimum}')
    thresholds = [reg['_balans'][f'TRICKS_POOL_THRESHOLD_{i}'] for i in range(1, 6)]
    if thresholds != sorted(set(thresholds)):
        raise ValueError('balans.json: progi TRICKS_POOL_THRESHOLD_1..5 musza byc rosnace')
    if reg['_balans']['TRICKS_SHORT_REST_PERCENT'] > 100:
        raise ValueError('balans.json: TRICKS_SHORT_REST_PERCENT musi byc w zakresie 0..100')
    if max(reg['_balans'][key] for key in ('TRICKS_TEMPO_FIRST_TURN', 'TRICKS_TEMPO_EMPTY', 'TRICKS_TEMPO_NONEMPTY')) > 3:
        raise ValueError('balans.json: wartosci Tempo musza byc w zakresie 0..3 (dostepne opisy statusow 0..3)')
    return reg


def tricks_cost(spell):
    """Koszt w Trikach z pola koszt ("ActionPoint:1;AT_Tricks:2" -> 2; brak = 0)."""
    m = re.search(r'AT_Tricks:(\d+)', spell.get('koszt') or '')
    return int(m.group(1)) if m else 0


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
            if costs is not None and tricks_cost(s) not in costs:
                continue
            names.add(s['name'])
            names.update(s.get('warianty', []))
        out[key] = sorted(names)
    return out


def expand(text, lst, where, errors, bal=None):
    def sub(m):
        kind, key = m.group(1), m.group(2)
        if kind == 'VAL':
            if key not in (bal or {}):
                errors.append(f'{where}: nieznany klucz balansu {key} (tools/balans.json)')
                return m.group(0)
            return str(bal[key])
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
            lines.append(expand(line, lst, f'stats_src/{fn}:{i}', errors, reg['_balans']))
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
        'myDebuffs': sorted(s['name'] for s in reg.get('statuses', []) if s.get('moj_debuff')),
        'debuffFamilies': [strip_keep(f) for f in reg.get('rodziny_debuffow', [])],
        'debuffRequests': {z['name']: strip(z) for z in reg.get('zadania_debuffow', []) if 'name' in z},
        'choices': {k: strip(v) for k, v in reg.get('wybory', {}).items() if not k.startswith('_')},
        'interrupts': {i['name']: strip(i) for i in reg.get('interrupts', [])},
        'basicAttacks': list(reg.get('zwykle_ataki', [])),
        'splitting': strip(reg.get('splitting') or {}),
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


def check_splitting(reg, errors):
    """P5 (2026-12-08): sekcja splitting = jedyne zrodlo M.COSTS i M.HOP_RADIUS (Mechanics/Splitting.lua czyta R.splitting).
    Wartosci liczbowe bez zmian względem poprzednich literałow; walidacja pilnuje, zeby eksport nie zniknal po cichu."""
    sp = reg.get('splitting')
    if not isinstance(sp, dict):
        errors.append('splitting: brak sekcji w at_registry.json (R.splitting w Core/Registry.lua)')
        return
    costs = sp.get('koszty_skokow')
    if not isinstance(costs, list) or len(costs) < 2 or any(
            not isinstance(v, int) or isinstance(v, bool) or v < 0 for v in costs):
        errors.append('splitting.koszty_skokow: lista co najmniej 2 liczb calkowitych >= 0 (doplata za cel k)')
    radius = sp.get('promien_skoku')
    if not isinstance(radius, (int, float)) or isinstance(radius, bool) or radius <= 0:
        errors.append('splitting.promien_skoku: liczba > 0 (TargetRadius skokow w danych)')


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
                "Your abilities deal an extra [1] to targets that already have one of your conditions."
                "&lt;br&gt;&lt;LSTag Type=&quot;Status&quot; Tooltip=&quot;AT_ACE_MARK&quot;&gt;Ace in the Hole&lt;/LSTag&gt;: when you miss a target "
                "with an ability, your next attack against it has &lt;LSTag Tooltip=&quot;Advantage&quot;&gt;Advantage&lt;/LSTag&gt;. "
                "If that attack is an ability that hits a target with one of your conditions, "
                f"regain {ace_refund} {'Trick' if ace_refund == 1 else 'Tricks'}."
            )
            audience_text = (
                "When you kill an enemy that has one of your conditions, "
                f"regain {audience_refund} {'Trick' if audience_refund == 1 else 'Tricks'}. Once per round."
            )
            ladder_text = (
                "On your turn, a &lt;LSTag Tooltip=&quot;CriticalHit&quot;&gt;Critical Hit&lt;/LSTag&gt; with an ability, killing an enemy, "
                "and your fourth ability in Rhythm each grant one ovation per turn. The first ovation restores an "
                "&lt;LSTag Tooltip=&quot;Action&quot;&gt;Action&lt;/LSTag&gt;, the second a "
                "&lt;LSTag Type=&quot;ActionResource&quot; Tooltip=&quot;BonusActionPoint&quot;&gt;Bonus Action&lt;/LSTag&gt;, "
                f"and the third restores {ladder_refund} {'Trick' if ladder_refund == 1 else 'Tricks'}."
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
                "Twoje zdolności zadają dodatkowo [1] celom, które mają już jeden z twoich negatywnych efektów."
                "&lt;br&gt;&lt;LSTag Type=&quot;Status&quot; Tooltip=&quot;AT_ACE_MARK&quot;&gt;As w rękawie&lt;/LSTag&gt;: gdy chybisz cel zdolnością, "
                "następny atak przeciwko niemu ma &lt;LSTag Tooltip=&quot;Advantage&quot;&gt;ułatwienie&lt;/LSTag&gt;. "
                "Jeśli to zdolność, która trafi cel z twoim efektem, odzyskujesz "
                f"{ace_refund} {polish_tricks(ace_refund)}."
            )
            audience_text = (
                "Gdy zabijesz wroga z twoim negatywnym efektem, odzyskujesz "
                f"{audience_refund} {polish_tricks(audience_refund)}. Raz na rundę."
            )
            ladder_text = (
                "W twojej turze &lt;LSTag Tooltip=&quot;CriticalHit&quot;&gt;trafienie krytyczne&lt;/LSTag&gt; zdolnością, zabicie wroga "
                "i czwarta zdolność w Rytmie dają po jednej owacji raz na turę. Pierwsza owacja przywraca "
                "&lt;LSTag Tooltip=&quot;Action&quot;&gt;akcję&lt;/LSTag&gt;, druga "
                "&lt;LSTag Type=&quot;ActionResource&quot; Tooltip=&quot;BonusActionPoint&quot;&gt;akcję dodatkową&lt;/LSTag&gt;, "
                f"a trzecia przywraca {ladder_refund} {polish_tricks(ladder_refund)}."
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


def outputs(reg, errors):
    check_requests(reg, errors)
    check_splitting(reg, errors)
    out = {LUA_OUT: gen_lua(reg)}
    out.update(gen_stats(reg, errors))
    out.update(gen_tricks_per_level(reg, errors))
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
