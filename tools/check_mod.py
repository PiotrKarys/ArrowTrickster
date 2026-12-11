"""Kontrola spojnosci moda Arrow Trickster (tylko odczyt). Wersja 2: budowa od zera (P0, 2026-12-02).

Uzycie:  python -I tools/check_mod.py [--rebuild-icon-cache]
Kod wyjscia 0 = PASS (ostrzezenia WARN nie blokuja), 1 = FAIL.

Reguly ogolne (od P0): staty (ASCII, limit 4000 znakow, cudzyslowy, komentarze, duplikaty, prefiks AT_), dane = zrodlo
(tools/stats_src) + rejestr (gen_registry --check: zero recznych statow w Public), loca EN = PL = uzyte, ikony,
UUID (unikalne, w uuid_registry.md), referencje AT_*, kolejnosc using, G7 (ten sam spell w kilku UnlockSpellVariant),
proby AT_Probe_* poza progresja i listami, D8 ("moj debuff" tylko w Lua: zakaz list HasAnyStatus z debuffami AT_),
BG3SE (Config.json, Ext.Require, skladnia Lua 5.4, literaly AT_, OWNS, most), efekty, pola calkowite.
Reguly mechanik (OWNS_DATA, kontrole list i kosztow) wracaja razem z mechanika w jej pakiecie.
"""
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VANILLA = r'C:\Users\piotr\Documents\BG3Mods\BG3Tools\Multitool\UnpackedData'
CACHE = os.path.join(ROOT, 'tools', '.cache', 'vanilla_icons.txt')

# Nazwy bez prefiksu AT_ dozwolone celowo (od 2026-11-26 pusta: zasob Tricks -> AT_Tricks).
NAME_WHITELIST = set()
# Zasob klasy: Name w ActionResourceDefinitions.lsx; ikony GUI/Assets/**/<Name>.DDS (wzorzec MW MW_ArcanePool).
RESOURCE = 'AT_Tricks'
RESOURCE_ICONS = ['Assets/ActionResources_c/Icons', 'Assets/CC/icons_resources', 'Assets/Shared/Resources',
                  'Assets/Shared/Resources/Highlight', 'Assets/Shared/Resources/Missing', 'Assets/Shared/Resources/Used']
# Gola nazwa zasobu jako identyfikator (Tricks:1, (Tricks,  ,Tricks,  'Tricks'  value="Tricks").
BARE_RESOURCE_RE = re.compile(r"(?<![\w'.])Tricks(?=[:,)])|'Tricks'|value=\"Tricks\"")
# Proby techniczne (tools/stats_src/AT_PROBE_*.txt, Tests/Probe.lua, sekcja "probe" w tools/at_registry.json):
# wpisy AT_Probe_* / AT_PROBE_* nigdy na listach SpellId ani w progresji / SpellLists. Bez wpisow DEPRECATED (save'ow brak).
PROBE_RE = re.compile(r'^AT_(?:Probe|PROBE)_')

errors, warns = [], []
# (bledy z parsowania statow zbierane od razu)


def err(msg):
    errors.append(msg)


def warn(msg):
    warns.append(msg)


def find_mod_dirs():
    mods = os.path.join(ROOT, 'Mods')
    name = [d for d in os.listdir(mods) if os.path.isdir(os.path.join(mods, d))][0]
    return os.path.join(mods, name), os.path.join(ROOT, 'Public', name)


MOD_DIR, PUB_DIR = find_mod_dirs()

# ---------------------------------------------------------------- stats
ENTRY_RE = re.compile(r'^\s*new entry "([^"]+)"')
TYPE_RE = re.compile(r'^\s*type "([^"]+)"')
USING_RE = re.compile(r'^\s*using "([^"]+)"')
DATA_RE = re.compile(r'^\s*data "([^"]+)" "(.*)"\s*$')
EQUIP_RE = re.compile(r'^\s*new equipment "([^"]+)"')


DATA_MAX = 4000   # twardy limit dlugosci jednej wartosci data (pakiet 1: kontrola kazdego buildu)


def parse_stats():
    entries = {}   # name -> dict(type, using, data, file, line)
    dup = []
    equip = []
    for dp, _, fns in os.walk(os.path.join(PUB_DIR, 'Stats')):
        for fn in fns:
            if not fn.lower().endswith('.txt'):
                continue
            path = os.path.join(dp, fn)
            rel = os.path.relpath(path, ROOT)
            cur = None
            in_entry = False
            with open(path, encoding='utf-8-sig') as f:
                for i, line in enumerate(f, 1):
                    if any(ord(c) > 127 for c in line):
                        err(f'znak spoza ASCII w Stats (podejrzany o zawieszenie wczytywania, 2b): {rel}:{i}')
                    if len(line) > 4000:
                        warn(f'linia {len(line)} znakow (> 4000): {rel}:{i}')
                    if not line.strip():
                        in_entry = False
                        continue
                    if not line.lstrip().startswith('//'):
                        # uszkodzone cudzyslowy (2026-11-26: Passive.txt:236 "SpellId('AT_Split')\"")
                        if '\\"' in line:
                            err(f'backslash przed cudzyslowem: {rel}:{i}')
                        if line.lstrip().startswith('data ') and line.count('"') % 2:
                            err(f'nieparzysta liczba cudzyslowow w linii data: {rel}:{i}')
                    if line.lstrip().startswith('//'):
                        if in_entry:
                            err(f'komentarz wewnatrz wpisu: {rel}:{i}')
                        continue
                    if ENTRY_RE.match(line) or EQUIP_RE.match(line):
                        in_entry = True
                    m = ENTRY_RE.match(line)
                    if m:
                        name = m.group(1)
                        if name in entries:
                            dup.append((name, entries[name]['where'], f'{rel}:{i}'))
                        cur = {'type': None, 'using': None, 'data': {}, 'where': f'{rel}:{i}'}
                        entries[name] = cur
                        continue
                    m = EQUIP_RE.match(line)
                    if m:
                        equip.append((m.group(1), f'{rel}:{i}'))
                        cur = None
                        continue
                    if cur is None:
                        continue
                    m = TYPE_RE.match(line)
                    if m:
                        cur['type'] = m.group(1)
                        continue
                    m = USING_RE.match(line)
                    if m:
                        cur['using'] = m.group(1)
                        continue
                    m = DATA_RE.match(line)
                    if m:
                        cur['data'][m.group(1)] = m.group(2)
                        # CLAUDE.md pkt 10: wartosc > ok. 4000 znakow zawiesza wczytywanie (Splitting 4718, 2b)
                        if len(m.group(2)) >= DATA_MAX:
                            err(f'wartosc {name}.{m.group(1)}: {len(m.group(2))} znakow (limit {DATA_MAX}): {rel}:{i}')
    return entries, dup, equip


ENTRIES, DUPS, EQUIP = parse_stats()


def resolved(name, key, depth=0):
    e = ENTRIES.get(name)
    if e is None or depth > 20:
        return None
    if key in e['data']:
        return e['data'][key]
    if e['using']:
        return resolved(e['using'], key, depth + 1)
    return None


# ---------------------------------------------------------------- lsx
def lsx_files(base):
    for dp, _, fns in os.walk(base):
        for fn in fns:
            if fn.lower().endswith('.lsx'):
                yield os.path.join(dp, fn)


def lsx_attrs(path):
    try:
        tree = ET.parse(path)
    except ET.ParseError as e:
        err(f'lsx nie parsuje sie: {os.path.relpath(path, ROOT)}: {e}')
        return []
    out = []
    for node in tree.iter('node'):
        attrs = {a.get('id'): a for a in node.findall('attribute')}
        out.append((node.get('id'), attrs))
    return out


LSX = {p: lsx_attrs(p) for p in list(lsx_files(PUB_DIR)) + list(lsx_files(MOD_DIR))}

# ---------------------------------------------------------------- 1. lokalizacja
HANDLE_RE = re.compile(r'\b(h[0-9a-f]{8}g[0-9a-f]{4}g[0-9a-f]{4}g[0-9a-f]{4}g[0-9a-f]{12})(?:;(\d+))?')


def load_loca(lang, fname):
    path = os.path.join(MOD_DIR, 'Localization', lang, fname)
    if not os.path.exists(path):
        err(f'brak {os.path.relpath(path, ROOT)}')
        return {}
    try:
        tree = ET.parse(path)
    except ET.ParseError as e:
        err(f'{lang} xml nie parsuje sie: {e}')
        return {}
    out = {}
    for c in tree.getroot().iter('content'):
        h = c.get('contentuid')
        if h in out:
            err(f'{lang}: duplikat uchwytu {h}')
        out[h] = (c.get('version'), c.text or '')
    return out


EN = load_loca('English', 'english.xml')
PL = load_loca('Polish', 'polish.xml')

used = {}  # handle -> set(versions)
for name, e in ENTRIES.items():
    for k, v in e['data'].items():
        for m in HANDLE_RE.finditer(v):
            used.setdefault(m.group(1), set()).add(m.group(2) or '1')
for p, nodes in LSX.items():
    for _, attrs in nodes:
        for a in attrs.values():
            h = a.get('handle')
            if h:
                used.setdefault(h, set()).add(a.get('version') or '1')

for h in sorted(set(used) - set(EN)):
    err(f'loca: uchwyt uzyty w Public, brak w EN: {h}')
for h in sorted(set(used) - set(PL)):
    err(f'loca: uchwyt uzyty w Public, brak w PL: {h}')
# 2026-12-10 (TurnSummary): szablon tekstu czytany z Lua (Ext.Loca) - uchwyt wpisany jawnie w pliku mechaniki liczy sie jako uzyty.
_lua_handles = set()
for _dp, _dn, _fn in os.walk(os.path.join(ROOT, 'Mods')):
    for _f in _fn:
        if _f.endswith('.lua') and 'Mechanics' in _dp:
            _lua_handles |= set(re.findall(r'"(h[0-9a-f]{8}g[0-9a-f]{4}g[0-9a-f]{4}g[0-9a-f]{4}g[0-9a-f]{12})"', open(os.path.join(_dp, _f), encoding='utf-8').read()))
for h in sorted(_lua_handles - set(EN)):
    err(f'loca: uchwyt z Lua (Mechanics) bez wpisu w EN: {h}')
for h in sorted(_lua_handles - set(PL)):
    err(f'loca: uchwyt z Lua (Mechanics) bez wpisu w PL: {h}')
for _h in _lua_handles:
    used.setdefault(_h, set()).add((EN.get(_h) or ('1', ''))[0] or '1')   # Lua nie podaje wersji: zgodna z EN
for h in sorted(set(EN) - set(used)):
    err(f'loca: uchwyt w EN nieuzyty w Public: {h}')
for h in sorted(set(PL) - set(used)):
    err(f'loca: uchwyt w PL nieuzyty w Public: {h}')
for h in set(EN) & set(PL):
    if EN[h][0] != PL[h][0]:
        err(f'loca: rozne version EN/PL dla {h}')
    if not EN[h][1].strip() or not PL[h][1].strip():
        err(f'loca: pusty tekst {h}')
    if re.findall(r'\[\d\]', EN[h][1]) != re.findall(r'\[\d\]', PL[h][1]):
        warn(f'loca: rozne placeholdery [n] EN/PL dla {h}')
for h, vs in used.items():
    if h in EN and EN[h][0] not in vs:
        err(f'loca: wersja w Public {sorted(vs)} != EN {EN[h][0]} dla {h}')

# ---------------------------------------------------------------- 2. SpellId, G7, proby
# kazde SpellId('AT_...') gdziekolwiek istnieje (listy generuje tools/gen_registry.py z rejestru)
SPELLID_RE = re.compile(r"SpellId\('(AT_[A-Za-z0-9_]+)'\)")
for name, e in ENTRIES.items():
    for k, v in e['data'].items():
        for s in SPELLID_RE.findall(v):
            if s not in ENTRIES or ENTRIES[s]['type'] != 'SpellData':
                err(f"{name}.{k}: SpellId('{s}') nie istnieje (SpellData)")
# 2b''. G7 (2026-11-30): ten sam spell w dwoch UnlockSpellVariant jednego pola = crash gry przy ladowaniu (nawet z wykluczajacymi sie IF).
for name, e in ENTRIES.items():
    for k, v in e['data'].items():
        if v.count('UnlockSpellVariant(') > 1:
            ids = SPELLID_RE.findall(v)
            dup = sorted({x for x in ids if ids.count(x) > 1})
            if dup:
                err(f'{name}.{k}: ten sam spell w kilku wariantach jednego pola (crash przy ladowaniu, G7): {dup[:5]}')
# 2b'. build probny: zadne SpellId('AT_Probe_*') poza wlasnymi wpisami probnymi
for name, e in ENTRIES.items():
    if PROBE_RE.match(name):
        continue
    for k, v in e['data'].items():
        for s in SPELLID_RE.findall(v):
            if PROBE_RE.match(s):
                err(f"{name}.{k}: SpellId('{s}') - spell probny na liscie spoza proby")

# 2c. SpellLists (AddSpells w progresji): kazdy spell istnieje jako SpellData
_sl = os.path.join(PUB_DIR, 'Lists', 'SpellLists.lsx')
if os.path.exists(_sl):
    for _s in re.findall(r'id="Spells" type="LSString" value="([^"]*)"', open(_sl, encoding='utf-8').read()):
        for _n in filter(None, _s.split(';')):
            if _n not in ENTRIES or ENTRIES[_n]['type'] != 'SpellData':
                err(f'SpellLists.lsx: spell {_n} nie istnieje (SpellData)')
            if PROBE_RE.match(_n):
                err(f'SpellLists.lsx: spell probny {_n} w progresji (nadaje go tylko !at_probe give)')

# ---------------------------------------------------------------- 3. ikony
atlas_keys = set()
for p, nodes in LSX.items():
    if os.path.basename(p) == 'AT_Icons.lsx':
        for nid, attrs in nodes:
            if nid == 'IconUV' and 'MapKey' in attrs:
                atlas_keys.add(attrs['MapKey'].get('value'))


def vanilla_icons(rebuild=False):
    if not rebuild and os.path.exists(CACHE):
        with open(CACHE, encoding='utf-8') as f:
            return set(x.strip() for x in f if x.strip())
    keys = set()
    rx = re.compile(r'id="MapKey" type="FixedString" value="([^"]+)"')
    for dp, _, fns in os.walk(VANILLA):
        if os.path.basename(dp) != 'GUI':
            continue
        for fn in fns:
            if fn.lower().endswith('.lsx'):
                with open(os.path.join(dp, fn), encoding='utf-8', errors='ignore') as f:
                    keys.update(rx.findall(f.read()))
    os.makedirs(os.path.dirname(CACHE), exist_ok=True)
    with open(CACHE, 'w', encoding='utf-8') as f:
        f.write('\n'.join(sorted(keys)))
    return keys


VAN_ICONS = vanilla_icons('--rebuild-icon-cache' in sys.argv)
if not VAN_ICONS:
    warn('pusta lista ikon vanilli (cache) - pomijam kontrole ikon vanilli')
used_atlas = set()
for name, e in ENTRIES.items():
    icon = e['data'].get('Icon')
    if icon is None:
        continue
    if icon in atlas_keys:
        used_atlas.add(icon)
    elif VAN_ICONS and icon not in VAN_ICONS:
        err(f'ikona "{icon}" ({name}, {e["where"]}) nie istnieje ani w atlasie, ani w vanilli')
for k in sorted(atlas_keys - used_atlas):
    warn(f'ikona atlasu nieuzyta w statach: {k}')

# ---------------------------------------------------------------- 4. UUID
reg_path = os.path.join(ROOT, 'uuid_registry.md')
with open(reg_path, encoding='utf-8') as f:
    registry = f.read().lower()
UUID_RE = re.compile(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
defined = {}
for p, nodes in LSX.items():
    rel = os.path.relpath(p, ROOT)
    for nid, attrs in nodes:
        a = attrs.get('UUID')
        if a is None:
            continue
        u = (a.get('value') or '').lower()
        if not UUID_RE.match(u):
            continue
        if nid in ('ModuleInfo', 'Dependency', 'ModuleShortDesc'):
            continue  # meta.lsx: zaleznosci/mod (UUID moda jest w naglowku rejestru)
        if u in defined:
            err(f'UUID {u} zdefiniowane 2x: {defined[u]} i {rel} ({nid})')
        defined[u] = f'{rel} ({nid})'
        if u not in registry and nid != 'EffectInfo':   # EffectInfo = UUID wezlow MEI (build 5b), poza rejestrem
            err(f'UUID {u} ({rel}, {nid}) nie ma w uuid_registry.md')
# referencje TableUUID itd. musza wskazywac na zdefiniowane
for p, nodes in LSX.items():
    rel = os.path.relpath(p, ROOT)
    for nid, attrs in nodes:
        for key in ('TableUUID', 'ProgressionTableUUID'):
            a = attrs.get(key)
            if a is not None and (a.get('value') or '').lower() not in registry:
                err(f'{rel}: {key} {a.get("value")} spoza rejestru')
# UUID w statach (np. SelectPassives, StatusEffect pomijamy - to vanilla) - tylko listy moda w lsx

# ---------------------------------------------------------------- 5. moj debuff (D8: tylko Lua)
# Decyzja autora D8 (2026-12-01): warunek "cel ma moj debuff" i Moc licza sie w Lua. W danych zakaz list
# HasAnyStatus z 3+ statusami AT_ (dawne 21 kopii warunku w 14 polach). Krotkie warunki (1-2 statusy) dozwolone.
lists = []
for name, e in ENTRIES.items():
    for k, v in e['data'].items():
        for m in re.finditer(r"HasAnyStatus\(\{([^}]*)\}", v):
            ats = re.findall(r"'(AT_[A-Za-z0-9_]+)'", m.group(1))
            if len(ats) >= 3:
                lists.append(f'{name}.{k}')
                err(f'D8: lista "moj debuff" w danych ({name}.{k}, {len(ats)} statusow AT_) - warunek ma byc w Lua')

# ---------------------------------------------------------------- 6. prefiksy
for name, e in ENTRIES.items():
    if not name.startswith('AT_') and name not in NAME_WHITELIST:
        err(f'nazwa bez prefiksu AT_: {name} ({e["where"]})')
for name, where in EQUIP:
    if not name.startswith('EQP_CC_AT_'):
        err(f'ekwipunek bez prefiksu: {name} ({where})')
for p, nodes in LSX.items():
    rel = os.path.relpath(p, ROOT)
    for nid, attrs in nodes:
        if nid in ('LevelMapSeries', 'ClassDescription', 'Progression', 'ActionResourceDefinition'):
            a = attrs.get('Name')
            if a is not None:
                v = a.get('value')
                if not v.startswith('AT_') and v not in NAME_WHITELIST:
                    err(f'{rel}: {nid} Name bez prefiksu: {v}')

# 6b. zasob: zero golych identyfikatorow "Tricks" w Stats i lsx (poza komentarzami; zakomentowany kod //data
#     tez sprawdzany), Name zasobu = RESOURCE, 6 plikow ikon <RESOURCE>.DDS, zero starych Tricks.DDS.
for dp, _, fns in os.walk(PUB_DIR):
    for fn in fns:
        if not fn.lower().endswith(('.txt', '.lsx')):
            continue
        path = os.path.join(dp, fn)
        with open(path, encoding='utf-8-sig') as f:
            for i, line in enumerate(f, 1):
                st = line.lstrip()
                if st.startswith('//') and not st.startswith('//data'):
                    continue
                if st.startswith('<!--'):
                    continue
                if BARE_RESOURCE_RE.search(line):
                    err(f'gola nazwa zasobu "Tricks" (ma byc {RESOURCE}): {os.path.relpath(path, ROOT)}:{i}')
res_names = [attrs['Name'].get('value') for p, nodes in LSX.items() for nid, attrs in nodes
             if nid == 'ActionResourceDefinition' and 'Name' in attrs]
_mods = os.path.join(ROOT, 'Mods'); _gui = os.path.join(_mods, os.listdir(_mods)[0], 'GUI')
if res_names:   # P0: zasobu jeszcze nie ma (wchodzi w P1)
    if res_names != [RESOURCE]:
        err(f'ActionResourceDefinitions: Name {res_names}, oczekiwane [{RESOURCE}]')
    for sub in RESOURCE_ICONS:
        if not os.path.isfile(os.path.join(_gui, *sub.split('/'), RESOURCE + '.DDS')):
            err(f'brak ikony zasobu GUI/{sub}/{RESOURCE}.DDS')
for dp, _, fns in (os.walk(_gui) if os.path.isdir(_gui) else []):
    if 'Tricks.DDS' in fns:
        err(f'stara ikona zasobu: {os.path.relpath(os.path.join(dp, "Tricks.DDS"), ROOT)}')

# ---------------------------------------------------------------- 7. duplikaty
for name, a, b in DUPS:
    err(f'duplikat nazwy statu {name}: {a} i {b}')

# ---------------------------------------------------------------- 8. referencje AT_*
levelmaps = set()
for p, nodes in LSX.items():
    for nid, attrs in nodes:
        if nid == 'LevelMapSeries' and 'Name' in attrs:
            levelmaps.add(attrs['Name'].get('value'))
REF_PATTERNS = [
    (re.compile(r'(?:ApplyStatus|RemoveStatus)\((?:[A-Za-z_]+,\s*)?(AT_[A-Za-z0-9_]+)'), 'StatusData'),
    (re.compile(r"(?:HasStatus|HasAnyStatus)\([^)]*?'(AT_[A-Za-z0-9_]+)'"), 'StatusData'),
    (re.compile(r'(?:UnlockSpell|UnlockSpellVariant)\((AT_[A-Za-z0-9_]+)'), 'SpellData'),
    (re.compile(r'UnlockInterrupt\((AT_[A-Za-z0-9_]+)'), 'InterruptData'),
    (re.compile(r"HasPassive\('(AT_[A-Za-z0-9_]+)'"), 'PassiveData'),
]
for name, e in ENTRIES.items():
    if e['using'] and e['using'].startswith('AT_') and e['using'] not in ENTRIES:
        err(f'{name}: using "{e["using"]}" nie istnieje')
    # using na wpis nizej w tym samym pliku: gra nie dziedziczy pol (P2, build 8c: kontenery II bez kosztu i IsLinkedSpellContainer)
    if e['using'] in ENTRIES:
        cf, cl = e['where'].rsplit(':', 1)
        pf, pl = ENTRIES[e['using']]['where'].rsplit(':', 1)
        if cf == pf and int(pl) > int(cl):
            err(f'{name} ({e["where"]}): using "{e["using"]}" stoi nizej w pliku ({pf}:{pl}); gra nie odziedziczy pol')
    for k, v in e['data'].items():
        for rx, typ in REF_PATTERNS:
            for m in rx.finditer(v):
                ref = m.group(1)
                if ref not in ENTRIES:
                    err(f'{name}.{k}: odwolanie do nieistniejacego {ref}')
                elif ENTRIES[ref]['type'] != typ:
                    err(f'{name}.{k}: {ref} ma typ {ENTRIES[ref]["type"]}, oczekiwano {typ}')
        for m in re.finditer(r"HasAnyStatus\(\{([^}]*)\}", v):
            for ref in re.findall(r"'(AT_[A-Za-z0-9_]+)'", m.group(1)):
                if ref not in ENTRIES:
                    err(f'{name}.{k}: HasAnyStatus z nieistniejacym {ref}')
        for m in re.finditer(r'LevelMapValue\(([A-Za-z0-9_]+)\)', v):
            if m.group(1).startswith('AT_') and m.group(1) not in levelmaps:
                err(f'{name}.{k}: LevelMap {m.group(1)} nie istnieje')
    for k in ('ContainerSpells', 'SpellContainerID'):
        v = e['data'].get(k)
        if v:
            for ref in v.split(';'):
                if ref and ref.startswith('AT_') and ref not in ENTRIES:
                    err(f'{name}.{k}: {ref} nie istnieje')
    # wariant kontenera musi byc na liscie ContainerSpells swojego kontenera
    cid = e['data'].get('SpellContainerID')
    if cid and cid in ENTRIES:
        cs = (resolved(cid, 'ContainerSpells') or '').split(';')
        if name not in cs:
            err(f'{name}: SpellContainerID {cid}, ale nie ma go w ContainerSpells kontenera')
VANILLA_PASSIVES_OK = {'FastHands'}   # vanillowe pasywki dozwolone w PassivesAdded (poza statami moda)
for p, nodes in LSX.items():
    rel = os.path.relpath(p, ROOT)
    for nid, attrs in nodes:
        if nid != 'Progression':
            continue
        for key in ('PassivesAdded', 'PassivesRemoved'):
            a = attrs.get(key)
            if a is None:
                continue
            for ref in (a.get('value') or '').split(';'):
                if ref and PROBE_RE.match(ref):
                    err(f'{rel}: {key} {ref} - pasywka probna w progresji (nadaje ja tylko !at_probe give)')
                if ref in VANILLA_PASSIVES_OK:
                    continue   # decyzja autora 2026-12-11: akcja dodatkowa 1:1 jak u Zlodzieja (FastHands, Shared Passive.txt:768)
                if ref and ref not in ENTRIES:
                    err(f'{rel}: {key} {ref} nie istnieje w statach')
                elif ref and ENTRIES[ref]['type'] != 'PassiveData':
                    err(f'{rel}: {key} {ref} to nie PassiveData')

# ---------------------------------------------------------------- 10. BG3SE (Lua)
import json
import shutil
import subprocess

SE_DIR = os.path.join(MOD_DIR, 'ScriptExtender')
LUA_DIR = os.path.join(SE_DIR, 'Lua')
MOD_TABLE = 'ArrowTrickster'
# Literaly "AT_..." w Lua, ktore nie sa wpisami Stats (zasob = Name w lsx, przyczyna boostow testowych).
# Audyt D10: pliki Mechanics/ bez "-- OWNS:" (bez logiki mechaniki: tylko diagnostyka).
LUA_NO_OWNS = {'ShadowArcher.lua'}
LUA_LITERAL_EXCEPTIONS = {RESOURCE,'AT_Test', 'AT_State', 'AT_ArrowTrickster'}  # AT_State = ModVars; klasa/zasob: Constants (P0 przed lsx)
# + nazwy definicji z lsx moda (klasa, zasob, LevelMapy)
LUA_LITERAL_EXCEPTIONS |= {attrs['Name'].get('value') for p, nodes in LSX.items() for nid, attrs in nodes
                           if nid in ('ClassDescription', 'ActionResourceDefinition', 'LevelMapSeries') and 'Name' in attrs}
# + SelectorId wyborow (ProgressionDescriptions; rejestr: wybory.*.selector -> Registry.lua)
LUA_LITERAL_EXCEPTIONS |= {attrs['SelectorId'].get('value') for p, nodes in LSX.items() for nid, attrs in nodes
                           if nid == 'ProgressionDescription' and 'SelectorId' in attrs}
# Mechaniki z "-- OWNS: <nazwa>" w Lua -> wykrywacz recznej logiki tej mechaniki w danych (True = jest w danych).
# Wykrywacze wracaja razem z mechanika (stara wersja: ArrowTrickster_old tools/check_mod.py, OWNS_DATA).
# ---------------------------------------------------------------- 10a. mechaniki (klasa 1-20, 2026-12-02)
# Wykrywacze recznej logiki w danych (True = podwojna implementacja z Lua). Przeniesione ze starej klasy (ArrowTrickster_old
# tools/check_mod.py, OWNS_DATA) w skroconej postaci, dostosowane do decyzji v4 (Moc i "moj debuff" w Lua, D8).
def _applies(rx):
    """Czy jakiekolwiek pole danych naklada status pasujacy do wzorca nazwy (ApplyStatus(...,<nazwa>,...))."""
    r = re.compile(r'ApplyStatus\((?:[A-Za-z_]+,\s*)?(?:' + rx + r')\b')
    return any(r.search(v or '') for e in ENTRIES.values() for v in e['data'].values())


def _any_data(rx):
    r = re.compile(rx)
    return any(r.search(v or '') for e in ENTRIES.values() for v in e['data'].values())


def _fields(name, keys):
    return any((resolved(name, k) or '').strip() for k in keys)


_LOGIC_KEYS = ('StatsFunctorContext', 'Conditions', 'StatsFunctors', 'Boosts', 'OnApplyFunctors', 'OnRemoveFunctors', 'TickFunctors')
_LIGHT = r'AT_(?:BLEEDING|POISONED|BURNING|CORROSION|SHOCK)_(?:I|II|III|IV|V)|AT_BANE_I{1,2}|AT_MAIMED|AT_SHOCK_DISADV'   # kubek (2026-12-04): DoT I-V (5 rodzin od pakietu 2), Zguba I-II, Okaleczenie
_WEAPON_TRICK = re.compile(r'^(?:ApplyStatus\(SELF,AT_TEMPO_ATTACKED,100,-1\)'
                           r'|IF\(not \(IsMiss\(\) or IsCriticalMiss\(\)\)\):ApplyStatus\(SELF,AT_BASIC_HIT,100,0\))$')
_SPLIT_EV = re.compile(r'ApplyStatus\(AT_SPLIT_EV_(?:HIT|MISS|CRIT),100,0\)|ApplyStatus\(SELF,AT_SPLIT_STOP,100,1\)')
_SPLIT_SPAWN_IF = re.compile(r"IF\([^;]*?\):SpawnExtraProjectiles\(AT_[A-Za-z0-9_]+\)")


def _split_spells():
    return [n for n in ENTRIES if n == 'AT_Split' or n.startswith('AT_Split_Hop')]


def _tempo_in_data():
    if _fields('AT_Tempo', _LOGIC_KEYS):
        return True
    hook = (resolved('AT_WeaponTrick', 'StatsFunctors') or '').strip()
    if hook and not all(_WEAPON_TRICK.match(f.strip()) for f in hook.split(';') if f.strip()):
        return True
    if _any_data(r'RemoveStatus\((?:SELF,)?AT_TEMPO_ATTACKED\b'):
        return True
    for name, e in ENTRIES.items():
        if e['type'] == 'PassiveData' and 'OnTurn' in (resolved(name, 'StatsFunctorContext') or '').split(';') \
                and 'RestoreResource(AT_Tricks' in (resolved(name, 'StatsFunctors') or '').replace(' ', ''):
            return True
    return False


def _shield_in_data():
    if _applies('AT_SHIELD_MARK') or _any_data(r"HasPassive\('AT_ShieldOfTricks'"):
        return True
    if _fields('AT_TRICK_SPENT', _LOGIC_KEYS) or _fields('AT_ShieldOfTricks', _LOGIC_KEYS):
        return True
    # Podniesienie kurtyny (2026-12-11): zdolnosc odblokowuja Oklaski (AT_Audience); jedyne dozwolone pole logiki pasywki to nosnik zdolnosci
    # (PW nadaje Lua, Shield.OnCurtain). Osobnej pasywki AT_Curtain nie ma (decyzja autora 2026-12-11).
    # Wyjatek 2026-12-11: AT_Curtain istnieje wylacznie jako pusty wpis zgodnosci ze starymi save'ami (bez zadnego pola logiki).
    if 'AT_Curtain' in ENTRIES and _fields('AT_Curtain', _LOGIC_KEYS):
        return True
    if any((resolved('AT_Audience', k) or '').strip() for k in _LOGIC_KEYS if k != 'Boosts'):
        return True
    if (resolved('AT_Audience', 'Boosts') or '').strip() != 'UnlockSpell(AT_Curtain_Active)':
        return True
    hook = (resolved('AT_TrickSpent_Track', 'StatsFunctors') or '').replace(' ', '').strip()
    return bool(hook) and hook != 'ApplyStatus(SELF,AT_TRICK_SPENT,100,0)'


def _debuffroll_in_data():
    r = re.compile(r'ApplyStatus\((?:[A-Za-z_]+,\s*)?(?:' + _LIGHT + r')\b')
    for name, e in ENTRIES.items():
        if e['type'] == 'SpellData' and name.startswith(('AT_Lacerating', 'AT_Volley')):
            if any(r.search(resolved(name, k) or '') for k in ('SpellSuccess', 'SpellProperties', 'SpellFail')):
                return True
    return False


def _volley_in_data():
    """Salwa (zad. 3, 2026-12-04): 2. i 3. strzala, ich rzut na trafienie (audyt B3) i k20 w Lua (Mechanics/Volley.lua).
    W danych tylko 1. strzala; statusy strzal i napisow trafienia nakladane tylko z Lua."""
    if _applies('AT_VOLLEY_(?:SHOT|TXT)_[0-9A-Z]+'):
        return True
    for name, e in ENTRIES.items():
        if e['type'] == 'SpellData' and name.startswith('AT_Volley'):
            for k in ('SpellSuccess', 'SpellProperties', 'SpellFail'):
                v = resolved(name, k) or ''
                if v.count('DealDamage(') > 1 or 'SpawnExtraProjectiles' in v:
                    return True
    return False


def _split_carry_in_data():
    r = re.compile(r'ApplyStatus\((?:[A-Za-z_]+,\s*)?(?:' + _LIGHT + r')\b')
    if any(r.search(resolved(n, k) or '') for n in _split_spells() for k in ('SpellSuccess', 'SpellFail', 'SpellProperties')):
        return True
    hook = resolved('AT_Split_Track', 'StatsFunctors') or ''
    return 'ApplyStatus' in _SPLIT_EV.sub('', hook) or 'RestoreResource' in hook or 'DealDamage' in hook


def _split_surcharge_in_data():
    for k in ('UseCosts', 'DualWieldingUseCosts'):
        if any(p.strip() != f'AT_Tricks:{_bal().get("COST_SPLIT")}' for p in (resolved('AT_Split', k) or '').split(';') if 'AT_Tricks' in p):
            return True
    for n in _split_spells():
        if n != 'AT_Split' and _fields(n, ('UseCosts', 'DualWieldingUseCosts')):
            return True
        if any(x in (resolved(n, k) or '') for k in ('SpellSuccess', 'SpellFail', 'SpellProperties') for x in ('RestoreResource', 'UseActionResource')):
            return True
    return False


def _split_hopdamage_in_data():
    for n in _split_spells():
        if n == 'AT_Split':
            continue
        if _SPLIT_SPAWN_IF.sub('', resolved(n, 'SpellSuccess') or '').replace(';', '').strip():
            return True
        if (resolved(n, 'SpellFail') or '').strip():
            return True
        if (resolved(n, 'SpellProperties') or '').replace(' ', '').strip(';') != 'ApplyStatus(AT_SPLIT_VISITED,100,1)':
            return True
    return 'DealDamage' in (resolved('AT_Split_Track', 'StatsFunctors') or '')


def _moc_in_data():
    """Moc w danych = obrazenia Mocy w funktorach skilli (LevelMapValue(AT_Moc/AT_MocHalf) poza statusami AT_MOC_*), nakladanie
    AT_MOC_DMG/HALF_DMG w danych albo warunek HasPassive('AT_Moc') (D8: Lua)."""
    if _applies('AT_MOC_DMG|AT_MOC_HALF_DMG') or _any_data(r"HasPassive\('AT_Moc'"):
        return True
    for name, e in ENTRIES.items():
        if e['type'] == 'SpellData':
            for k in ('SpellSuccess', 'SpellFail', 'SpellProperties', 'OriginSpellSuccess', 'OriginSpellFail'):
                if 'LevelMapValue(AT_Moc' in (resolved(name, k) or ''):
                    return True
    return False


def _owns_simple(rx):
    return lambda: _applies(rx)


def _teleporting_in_data():
    """Teleportujacy strzal (Mechanics/Teleporting.lua): w danych zostaje rzut, przeniesienie i wskrzeszenie spella oraz znaczniki AT_TELE_*;
    logika ladowania, cofania (sposob C) i przenoszenia punktu (sposob B) jest w Lua. True = reczna logika w danych: statusy AT_TELE_*
    z funktorami/boostami, sposob B (IgnoreTeleport) jako domyslny w danych albo AT_TELE_* naklady poza spellem."""
    for n in ('AT_TELE_LIVE', 'AT_TELE_RESIST', 'AT_TELE_GO'):
        if _fields(n, _LOGIC_KEYS):
            return True
    if (resolved('AT_Teleporting', 'IgnoreTeleport') or 'No').strip() != 'No':
        return True
    r = re.compile(r'ApplyStatus\((?:[A-Za-z_]+,\s*)?AT_TELE_')
    return any(r.search(v or '') for n, e in ENTRIES.items() if n != 'AT_Teleporting' for v in e['data'].values())


def _teleporting_errors():
    """Reguly AT_Teleporting (pakiet C, decyzje autora 2026-12-10; projekt docs/plan/pakiet3_teleport_projekt.md): jeden spell typu
    Teleportation, sposob A w danych (flagi Abort*), rzut wroga tylko przez SpellAutoResolveOnAlly (U6), bez obrazen, rozmiar do Sredniego,
    koszt i zasieg z balansu, spell zarejestrowany jako nieprzyznany (poziom do decyzji autora), brak wariantow AT_Teleporting_*."""
    out = []
    n = 'AT_Teleporting'
    if n not in ENTRIES:
        return [f'{n} nie istnieje w danych']
    f = lambda k: resolved(n, k) or ''
    bal = _bal()
    if f('SpellType') != 'Teleportation':
        out.append(f'{n}.SpellType = "{f("SpellType")}" (ma byc Teleportation)')
    if f('Cooldown') != 'OncePerCombat':
        out.append(f'{n}.Cooldown = "{f("Cooldown")}" (ma byc OncePerCombat)')
    if bal and str(f('AreaRadius')) != str(bal.get('TELE_AREA')):
        out.append(f'{n}.AreaRadius = "{f("AreaRadius")}" != balans.json TELE_AREA {bal.get("TELE_AREA")} (przeniesienie wspolne dla kazdego celu)')
    if f('TargetRadius') != 'RangedMainWeaponRange':
        out.append(f'{n}.TargetRadius = "{f("TargetRadius")}" (cel w zasiegu broni: RangedMainWeaponRange)')
    roll = f('OriginSpellRoll')
    if 'SpellAutoResolveOnAlly' not in roll:
        out.append(f'{n}.OriginSpellRoll bez SpellAutoResolveOnAlly (U6: sojusznik bez okna rzutu)')
    if re.search(r'(?<![A-Za-z])SavingThrow\(', roll):
        out.append(f'{n}.OriginSpellRoll z golym SavingThrow( (U6: sojusznik widzialby okno rzutu; uzyj SpellAutoResolveOnAlly)')
    if 'Ability.Charisma' not in roll or 'ProficiencyBonus' not in roll or 'GetModifier(context.Source.Charisma)' not in roll:
        out.append(f'{n}.OriginSpellRoll: ST ma byc DC_BASE + biegloscia + mod. Charyzmy strzelca na Charyzme')
    if bal and not re.search(r'Ability\.Charisma,' + str(bal.get('TELE_SAVE_DC_BASE')) + r'\+', roll):
        out.append(f'{n}.OriginSpellRoll: podstawa ST != balans.json TELE_SAVE_DC_BASE {bal.get("TELE_SAVE_DC_BASE")}')
    flags = set(x.strip() for x in f('SpellFlags').split(';') if x.strip())
    for fl in ('AbortOnSpellRollFail', 'AbortOnSecondarySpellRollFail'):
        if fl not in flags:
            out.append(f'{n}.SpellFlags bez {fl} (sposob A jest domyslny; B, C i off przelacza tylko Lua: !at_tele mode)')
    if (f('IgnoreTeleport') or 'No') != 'No':
        out.append(f'{n}.IgnoreTeleport w danych (sposob B tylko z Lua: !at_tele mode b)')
    cond = f('OriginTargetConditions')
    for need in ('TargetSizeEqualOrSmaller(Size.Medium)', '(Enemy() or Ally())', "Tagged('PLAYABLE')", "not Tagged('BLOCK_RESURRECTION')", 'not Self()'):
        if need not in cond:
            out.append(f'{n}.OriginTargetConditions bez {need}')
    if "not Surface('SurfaceChasm')" not in f('TargetConditions'):
        out.append(f"{n}.TargetConditions bez not Surface('SurfaceChasm') (blokada punktu nad przepascia)")
    props = f('OriginSpellProperties')
    for need in ('ApplyStatus(AT_TELE_LIVE', 'Resurrect(', 'RegainHitPoints(1)', 'ApplyStatus(RESURRECTING'):
        if need not in props:
            out.append(f'{n}.OriginSpellProperties bez {need}')
    for k in ('SpellProperties', 'SpellSuccess', 'SpellFail', 'OriginSpellProperties', 'OriginSpellSuccess', 'OriginSpellFail', 'TargetConditions'):
        if re.search(r'DealDamage|HealAmount|RegainHitPoints\((?!1\))', f(k)):
            out.append(f'{n}.{k}: obrazenia albo leczenie (decyzja autora: bez obrazen i leczenia, wskrzeszenie z 1 PW)')
    if f('TeleportSelf') != 'No':
        out.append(f'{n}.TeleportSelf != No')
    try:
        sys.path.insert(0, os.path.join(ROOT, 'tools'))
        import gen_registry as _grt
        _regt = _grt.load_registry()
    except (OSError, ValueError, ImportError) as e:
        return out + [f'rejestr nieczytelny: {e}']
    sp = [s for s in _regt.get('spells', []) if s.get('name') == n]
    if sp:
        s0 = sp[0]
        if s0.get('warianty'):
            out.append(f'rejestr: {n} ma warianty (decyzja autora: jeden skill bez wariantow)')
        if not (s0.get('kosztuje_akcje') and s0.get('raz_na_walke')):
            out.append(f'rejestr: {n} ma miec kosztuje_akcje i raz_na_walke')
    else:
        out.append(f'rejestr: brak {n}')
    extra = [e for e in ENTRIES if e.startswith('AT_Teleporting_')]
    if extra:
        out.append(f'warianty {extra}: spell ma byc jeden (decyzja autora 2026-12-10)')
    for fx in ('PrepareEffect', 'CastEffect', 'PositionEffect', 'DisappearEffect'):
        if f(fx) in ('2908cce7-75fc-4974-a288-0838dd77b435', '51159429-494a-43d7-ba48-89dbe6aa5f93', '85f0abae-ef16-4d90-bd70-54db7c3d65a5', 'ab17058d-c01c-45d2-881a-a8f0618b8bfc'):
            out.append(f'{n}.{fx}: stare MEI AT_Mark_*/AT_Door_* zakazane (decyzja autora: nowe UUID AT_Tele_*)')
    return out


OWNS_DATA = {
    'Bridge': lambda: False,                # most plikowy: bez danych
    'TurnCounter': lambda: False,           # licznik tury: tylko stan w Lua
    'QoL_ProgressionSync': lambda: False,   # D7: suchy przebieg
    'Tempo': _tempo_in_data,
    'Shield': _shield_in_data,
    'DebuffRoll': _debuffroll_in_data,
    'Volley': _volley_in_data,
    'SplitCarry': _split_carry_in_data,
    'SplitSurcharge': _split_surcharge_in_data,
    'SplitHopDamage': _split_hopdamage_in_data,
    'Moc': _moc_in_data,
    'AceRefund': lambda: 'RestoreResource' in (resolved('AT_Ace', 'StatsFunctors') or '') or _applies('AT_ACE_REFUND'),
    # 2026-12-10: zdjecie cooldownu Gwozdzia w Lua; w danych tylko hak AT_Aimed_Kill -> AT_AIMED_KILL_EV
    'AimedKillReset': lambda: _any_data(r'ResetCooldowns\(') or _applies('AT_AIMED_RESET'),
    'QuickTricks': _owns_simple('AT_QUICK_COST_[0-9]+'),
    'GrandFinale': lambda: _applies('AT_QUICK_COST_0') or _fields('AT_GrandFinale', ('Boosts',)),
    'Showman': _owns_simple('AT_SHOW_(?:ARMED|[1-4]|FINALE|GRAND|TXT_[2-4])'),
    'Ladder': _owns_simple('AT_(?:LADDER_(?:ACTION|BONUS|TRICK)|OVATION_TRICK)'),
    'UmbralStep': _owns_simple('AT_STEP_USED_[0-9]+'),
    'Sentinel': lambda: any(k in (resolved('AT_Interrupt_Sentinel', 'Properties') or '') for k in ('RemoveStatus', 'RestoreResource', 'AT_Tricks')),
    'Teleporting': _teleporting_in_data,   # pakiet C (2026-12-11): znaczniki AT_TELE_* bez logiki, sposob A w danych
    'Vanish': lambda: any('Teleport' in (resolved(n, k) or '') for n, k in (('AT_Vanish_Step', 'SpellProperties'), ('AT_Interrupt_Vanish', 'Properties'))),
    'Detonator': lambda: _applies('AT_DETONABLE|AT_DETO_D10_[0-9]+|AT_DETO_TICK_[A-Z]+_[0-9]+|AT_DETO_REFUND|AT_DETO_NOAOO')
                         or 'Teleport' in (resolved('AT_Detonator', 'SpellProperties') or ''),   # teleport z Lua (2026-12-05)
    # pakiet 2 (True = logika Lua tez w danych): Porazenie - dane maja tylko lancuch AT_SHOCK_SAVE -> AT_SHOCK_FAILED -> DISARM/AT_SHOCK_DISADV,
    # a AT_SHOCK_SAVE naklada tylko Lua (Mechanics/Shock.lua) i DISARM nie idzie z innych wpisow; Okaleczenie - dane nakladaja tylko znacznik
    # AT_MAIM_REQ, sam AT_MAIMED naklada Lua przez kubek (Mechanics/Maimed.lua).
    'ShockDisarm': lambda: _applies('AT_SHOCK_SAVE') or any(
        re.search(r'ApplyStatus\((?:[A-Za-z_]+,)?DISARM\b', v or '') for n, e in ENTRIES.items() if n != 'AT_SHOCK_FAILED' for v in e['data'].values()),
    'Maimed': lambda: _applies('AT_MAIMED'),
    # wersja zapasowa rzutu Porazenia (Mechanics/ShockFallback.lua): AT_SHOCK_FAILED w danych naklada tylko AT_SHOCK_SAVE (rzut w danych = wariant domyslny)
    'ShockFallback': lambda: any(re.search(r'ApplyStatus\((?:[A-Za-z_]+,)?AT_SHOCK_FAILED\b', v or '') for n, e in ENTRIES.items() if n != 'AT_SHOCK_SAVE' for v in e['data'].values()),
    'PiercingDebuff': lambda: any(re.search(r'ApplyStatus\((?:[A-Za-z_]+,)?(?:' + _LIGHT + r')\b', resolved(n, k) or '')
                                  for n in ENTRIES if n.startswith('AT_Piercing') for k in ('SpellSuccess', 'SpellFail')),
    'LastTrick': _owns_simple('AT_LAST_TRICK'),
    'TurnSummary': _owns_simple('AT_TURN_SUMMARY'),   # 2026-12-10: status nakladany tylko z Lua
    # Bis (2026-12-04): +2 tury kubka w Lua; dane nakladajace lekki debuff na 2+ tury = czas poza kubkiem (podpowiedzi maja 1).
    'LongShow': lambda: _any_data(r'ApplyStatus\((?:[A-Za-z_]+,)?(?:' + _LIGHT + r'),\d+,(?:[2-9]|\d\d)\)'),
    'Bow': lambda: _any_data(r'RemoveStatus\((?:SELF,)?AT_BOW_FREE\)'),
    'Audience': lambda: _applies('AT_AUDIENCE_REFUND') or _any_data(r"HasPassive\('AT_Audience'"),
}


HELPER_FLAGS = {'DisableOverhead', 'DisableCombatlog', 'DisablePortraitIndicator', 'IgnoreResting'}
# Statusy pomocnicze (zdarzenia, znaczniki, warianty kosztu bez UI): pulapka silnika ze starej klasy - bez DisableCombatlog
# pusty wpis w dzienniku, znaczniki takze bez napisu nad glowa i ikony na portrecie (CLAUDE.md, koniec checklisty).
# Progi kosztu AT_QUICK_COST_N i AT_STEP_USED_N tez bez ikony na portrecie (koszt widac na skillu; decyzja autora 2026-12-04).
# Z3 cofniete (autor 2026-12-05): doplata tylko w podpowiedzi skilla, AT_QUICK_COST_N znow pomocnicze.
HELPER_STATUS_RE = re.compile(r'^AT_(?:[A-Z_]+_EV(?:_[A-Z]+)?|DREQ_[A-Z]+|VREQ_[A-Z_]+|VOLLEY_SHOT_(?:\d+|CRIT)|QUICK_COST_\d+|QUICK_SHADOW_\d+|QUICK_BOW_\d+|STEP_USED_\d+|STEP_SHADOW_\d+|MOC_(?:HALF_)?DMG|'
                              r'SPLIT_(?:VISITED|STOP|DMG|DMG_CRIT)|TRICK_SPENT|BASIC_HIT|TEMPO_ATTACKED|'
                              r'DETO_HIT|DETO_D10_\d+|DETO_TICK_[A-Z]+_\d+|PIERCE_REQ|MAIM_REQ|SHOCK_SAVE|SHOCK_FAILED|VANISH_FROM|TELE_(?:LIVE|RESIST|GO)|TEST_MISS|SENTINEL_HIT|SHOW_ARMED|SHOW_GRAND)$')
_BAL_CACHE = {}


def _bal():
    """tools/balans.json (wartosci) po walidacji generatora; pusty slownik, gdy nieczytelny (blad zglasza gen_registry --check)."""
    if 'v' not in _BAL_CACHE:
        try:
            sys.path.insert(0, os.path.join(ROOT, 'tools'))
            import gen_registry as _grb
            _BAL_CACHE['v'] = _grb.load_registry()['_balans']
        except (OSError, ValueError, ImportError):
            _BAL_CACHE['v'] = {}
    return _BAL_CACHE['v']


# progi doplaty Szybkich sztuczek (statusy AT_QUICK_COST_N): balans.json QUICK_COSTS + FINALE_COSTS
QUICK_N = tuple(sorted(set(_bal().get('QUICK_COSTS', [])) | set(_bal().get('FINALE_COSTS', []))))
Q_ACT = "HasActionResource('ActionPoint',1,0,false,false,context.Source)"  # GustavDev Spell_Shout.txt:1967
Q_ON = "not " + Q_ACT  # Szybkie sztuczki zawsze aktywne: tryb = akcja zuzyta (decyzja autora 2026-12-10)
Q_SH = "HasStatus('AT_IN_SHADOW',context.Source)"
Q_BOW = "HasStatus('AT_BOW_FREE',context.Source)"


def _ids(v):
    return re.findall(r"SpellId\('([A-Za-z0-9_]+)'\)", v or '')


def _lst_ids(reg_lists, name):
    return ' or '.join(f"SpellId('{n}')" for n in reg_lists.get(name, []))


def _uklon_errors(reg, reg_lists):
    """Uklon (regula 10a): kazdy spell z grupa_showmana, kosztem w Trikach i bez flagi bez_uklonu (takze kazdy wariant,
    z koszt_wariantow) musi byc na liscie TRICKS; koszt wiekszy niz max koszt_trikow listy TRICKS wypada z Uklonu."""
    out = []
    d = (reg.get('listy') or {}).get('TRICKS') or {}
    costs = d.get('koszt_trikow')
    costs = [costs] if isinstance(costs, int) else list(costs or [])
    mx = max(costs) if costs else 0
    excl = d.get('bez_flagi') or ['bez_uklonu']
    tricks = set(reg_lists.get('TRICKS', []))
    for sp in reg.get('spells', []):
        if not sp.get('grupa_showmana') or sp.get('wewnetrzny') or any(sp.get(f) for f in excl):
            continue
        for n, c in [(sp['name'], _gr_cost(sp))] + [(v, _gr_cost(sp, v)) for v in sp.get('warianty', [])]:
            if c <= 0:
                continue
            if c > mx:
                out.append(f'Uklon: {n} kosztuje {c} Trikow - koszt {c} wypadnie z Uklonu; dodaj {c} do koszt_trikow listy TRICKS (rejestr, listy.TRICKS)')
            elif n not in tricks:
                out.append(f'Uklon: {n} (grupa_showmana, koszt {c} Trikow, bez bez_uklonu) nie jest na liscie TRICKS')
    return out


def _gr_cost(sp, variant=None):
    sys.path.insert(0, os.path.join(ROOT, 'tools'))
    import gen_registry as _g
    return _g.tricks_cost(sp, variant)


def _rules_errors(reg_lists, reg=None):
    """Reguly strukturalne mechanik (przeniesione ze starej klasy: _quick_errors, _show_errors, _ladder_errors; dostosowane do v4)
    + panel awansu (jedna ramka "Akcje" na poziom, R7; unikalne ikony widocznych wpisow)."""
    out = []
    balance = (reg or {}).get('_balans', {})
    # --- statusy pomocnicze
    for name, e in ENTRIES.items():
        if e['type'] == 'StatusData' and HELPER_STATUS_RE.match(name):
            flags = set((resolved(name, 'StatusPropertyFlags') or '').split(';'))
            if not HELPER_FLAGS <= flags:
                out.append(f'{name}: status pomocniczy bez flag {sorted(HELPER_FLAGS - flags)}')
    # --- Migniecie (PRZEBUDOWA_BEZ_RANG.md zad. 4, wariant b): 1. uzycie akcja dodatkowa, kolejne 2 Tricki bez akcji dodatkowej
    # (w cieniu 1), bez limitu: jeden prog AT_STEP_USED_1 + AT_STEP_SHADOW_1, bez blokady po uzyciu w RequirementConditions.
    us = 'AT_UmbralStep'
    if 'AT_STEP_' in (resolved(us, 'RequirementConditions') or ''):
        out.append(f'{us}.RequirementConditions: bez blokady po uzyciu (AT_STEP_*), kolejne uzycia za Tricki')
    if resolved(us, 'UseCosts') != 'BonusActionPoint:1':
        out.append(f'{us}.UseCosts: 1. uzycie = BonusActionPoint:1')
    step_used = sorted(n for n in ENTRIES if re.match(r'^AT_STEP_(?:USED|SHADOW)_\d+$', n))
    if step_used != ['AT_STEP_SHADOW_1', 'AT_STEP_USED_1']:
        out.append(f'Migniecie: progi kosztu {step_used} != [AT_STEP_SHADOW_1, AT_STEP_USED_1] (jeden prog, bez limitu)')
    bvar = "UnlockSpellVariant(SpellId('AT_UmbralStep'),ModifyUseCosts(Replace,BonusActionPoint,0,0,BonusActionPoint),ModifyUseCosts(Add,AT_Tricks,{},0),"
    step, disc = balance.get('STEP_EXTRA_COST'), balance.get('SHADOW_DISCOUNT', 0)
    if not (resolved('AT_STEP_USED_1', 'Boosts') or '').startswith(f'IF(not {Q_SH}):' + bvar.format(step)):
        out.append(f'AT_STEP_USED_1.Boosts: poza cieniem akcja dodatkowa 0, +{step} Tricki (balans.json STEP_EXTRA_COST)')
    if not (resolved('AT_STEP_SHADOW_1', 'Boosts') or '').startswith(f'IF({Q_SH}):' + bvar.format(max(0, step - disc))):
        out.append(f'AT_STEP_SHADOW_1.Boosts: w cieniu akcja dodatkowa 0, +{max(0, step - disc)} (STEP_EXTRA_COST - SHADOW_DISCOUNT)')
    # V1 (plan naprawczy 2026-12-05): funktory progu (w grze nieczytelne w Ext.Stats, test static robi SKIP)
    if resolved('AT_STEP_USED_1', 'OnApplyFunctors') != 'ApplyStatus(SELF,AT_STEP_SHADOW_1,100,-1)'             or resolved('AT_STEP_USED_1', 'OnRemoveFunctors') != 'RemoveStatus(AT_STEP_SHADOW_1)':
        out.append('AT_STEP_USED_1: OnApply naklada AT_STEP_SHADOW_1, OnRemove go zdejmuje')
    # --- Szybkie sztuczki: warstwy kosztu (Uklon > Szybkie sztuczki > cien), kazdy skill QUICK dokladnie raz w statusie (G7)
    quick = set(reg_lists.get('QUICK', []))
    quick_bow = set(reg_lists.get('QUICK_BOW', []))
    t1, t2, t3 = set(reg_lists.get('QUICK_T1', [])), set(reg_lists.get('QUICK_T2', [])), set(reg_lists.get('QUICK_T3', []))
    q = 'AT_QuickTricks'
    if set(_ids(resolved(q, 'Conditions'))) != quick:
        out.append(f'{q}.Conditions != lista QUICK z rejestru')
    if resolved(q, 'ToggleOnFunctors') or 'IsToggled' in (resolved(q, 'Properties') or '') or resolved(q, 'StatsFunctorContext') != 'OnCast' \
            or resolved(q, 'StatsFunctors') != 'ApplyStatus(SELF,AT_QUICK_EV,100,0)':
        out.append(f'{q}: stala pasywka bez przelacznika, OnCast -> AT_QUICK_EV (decyzja 2026-12-10)')
    if t1 | t2 | t3 != quick or t1 & t2 or t1 & t3 or t2 & t3:
        out.append('listy QUICK_T1 + QUICK_T2 + QUICK_T3 maja dzielic QUICK (koszt bazowy 1, 2 albo 3 Tricki, rozlacznie)')
    # Przelacznik zawsze dostepny (decyzja autora 2026-12-05): bez EnabledConditions; blokada = koszt skilla z doplata
    if resolved(q, 'EnabledConditions') or resolved(q, 'EnabledContext'):
        out.append(f'{q}: przelacznik ma byc zawsze dostepny (bez EnabledConditions/EnabledContext)')
    bow_ids = set()
    for n in (0,) + QUICK_N:
        st, sh = f'AT_QUICK_COST_{n}', f'AT_QUICK_SHADOW_{n}'
        if st not in ENTRIES or sh not in ENTRIES:
            out.append(f'brak {st} albo {sh}')
            continue
        b = resolved(st, 'Boosts') or ''
        # Wielki final, wariant B (autor 2026-12-11): prog 0 bez warunku akcji zuzytej (darmowe uzycia takze przy wolnej akcji)
        q_on = '' if n == 0 else f'{Q_ON} and '
        if not b.startswith(f'IF({q_on}not {Q_SH} and not {Q_BOW}):UnlockSpellVariant(') or b.count('UnlockSpellVariant(') != 1:
            out.append(f'{st}.Boosts: jeden wariant z warunkiem Szybkie sztuczki' + (' (prog 0: bez warunku akcji)' if n == 0 else '') + ', bez cienia, bez Uklonu')
        if n == 0 and 'HasActionResource' in b:
            out.append(f'{st}.Boosts: prog 0 (Wielki final) nie moze zalezec od akcji (wariant B, 2026-12-11)')
        if set(_ids(b)) != quick or 'ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)' not in b:
            out.append(f'{st}.Boosts: lista != QUICK albo brak akcji 0')
        if n > 0 and f'ModifyUseCosts(Add,AT_Tricks,{n},0)' not in b:
            out.append(f'{st}.Boosts: brak doplaty +{n}')
        bw = f'AT_QUICK_BOW_{n}'
        if resolved(st, 'OnApplyFunctors') != f'ApplyStatus(SELF,{sh},100,-1);ApplyStatus(SELF,{bw},100,-1)' \
                or resolved(st, 'OnRemoveFunctors') != f'RemoveStatus({sh});RemoveStatus({bw})':
            out.append(f'{st}: OnApply/OnRemove ma nakladac/zdejmowac {sh} i {bw}')
        # Uklon + Szybkie sztuczki (decyzja autora 2026-12-05, Z1: Uklon wygrywa): Tricki 0 (bez doplaty), akcja 0
        bb = resolved(bw, 'Boosts') or ''
        if bw not in ENTRIES or bb.count('UnlockSpellVariant(') != 1 or not bb.startswith(f'IF({Q_ON} and {Q_BOW}):') \
                or set(_ids(bb)) != quick_bow or 'ModifyUseCosts(Replace,AT_Tricks,0,0,AT_Tricks)' not in bb \
                or 'ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)' not in bb:
            out.append(f'{bw}: jeden wariant QUICK_BOW (QUICK bez bez_uklonu) przy Uklonie i Szybkich sztuczkach: Tricki 0 (Uklon wygrywa, Z1), akcja 0')
        bow_ids |= set(_ids(bb))
        sb = resolved(sh, 'Boosts') or ''
        seen = _ids(sb)
        if len(seen) != len(set(seen)) or set(seen) != quick:
            out.append(f'{sh}.Boosts: kazdy skill QUICK dokladnie raz (G7)')
        if any(f'IF({q_on}{Q_SH} and not {Q_BOW}):' not in ('IF(' + x if not x.startswith('IF(') else x) for x in sb.split(';IF(') if x):
            out.append(f'{sh}.Boosts: kazdy wariant ma wymagac ' + ('' if n == 0 else 'Szybkich sztuczek, ') + 'cienia i braku Uklonu')
        if n == 0 and 'HasActionResource' in sb:
            out.append(f'{sh}.Boosts: prog 0 (Wielki final) nie moze zalezec od akcji (wariant B, 2026-12-11)')
        sd = n - balance.get('SHADOW_DISCOUNT', 0)
        if sd > 0 and f'ModifyUseCosts(Add,AT_Tricks,{sd},0)' not in sb:
            out.append(f'{sh}.Boosts: brak doplaty +{sd} (cien: N - SHADOW_DISCOUNT)')
    if 'ModifyUseCosts(Add,' in (resolved('AT_QUICK_SHADOW_0', 'Boosts') or '') or 'ModifyUseCosts(Add,' in (resolved('AT_IN_SHADOW', 'Boosts') or ''):
        out.append('cien: zniżka tylko przez Replace (ujemny Add nie dziala, G6)'.replace('ż', 'z'))
    # wariant B (2026-12-11): AT_IN_SHADOW (przy wolnej akcji) ustepuje progowi 0 Wielkiego finalu (inaczej dwa warianty tego samego skilla, G7)
    _isb = resolved('AT_IN_SHADOW', 'Boosts') or ''
    if _isb.count("not HasStatus('AT_QUICK_COST_0',context.Source)") != _isb.count('UnlockSpellVariant('):
        out.append("AT_IN_SHADOW.Boosts: kazdy wariant ma wymagac not HasStatus('AT_QUICK_COST_0') (wariant B Wielkiego finalu)")
    if set(_ids(resolved('AT_IN_SHADOW', 'Boosts'))) != t2 | t3:
        out.append('AT_IN_SHADOW: wariant tylko dla skilli za 2 i 3 Tricki (QUICK_T2 + QUICK_T3; Detonator bez zniżki)'.replace('ż', 'z'))
    # znizka w cieniu dla kosztu 3 (D1): Replace = 3 - SHADOW_DISCOUNT (min. 1), jak dla kosztu 2 (2 - SHADOW_DISCOUNT)
    for _lst, _base in (('QUICK_T2', 2), ('QUICK_T3', 3)):
        _want = max(1, _base - balance.get('SHADOW_DISCOUNT', 0))
        for _st in ('AT_IN_SHADOW', 'AT_QUICK_SHADOW_0'):
            _b = resolved(_st, 'Boosts') or ''
            if reg_lists.get(_lst) and f'UnlockSpellVariant({_lst_ids(reg_lists, _lst)},ModifyUseCosts(Replace,AT_Tricks,{_want},0,AT_Tricks)' not in _b:
                out.append(f'{_st}.Boosts: skille {_lst} w cieniu: Replace AT_Tricks {_want} ({_base} - SHADOW_DISCOUNT, min. 1; D1)')
    # Podniesienie kurtyny (decyzja autora 2026-12-10): aktywna zdolnosc raz na walke, koszt tylko w Trikach (bez akcji i akcji dodatkowej),
    # nosnik UnlockSpell w pasywce AT_Audience (Oklaski), PW nadaje Lua (Shield.OnCurtain); spell poza lista QUICK (nie kosztuje akcji).
    ca = 'AT_Curtain_Active'
    if ca not in ENTRIES:
        out.append(f'{ca}: brak spella Podniesienia kurtyny')
    else:
        uc = resolved(ca, 'UseCosts') or ''
        if resolved(ca, 'Cooldown') != 'OncePerCombat':
            out.append(f'{ca}.Cooldown: OncePerCombat (raz na walke)')
        if 'ActionPoint' in uc or 'AT_Tricks:' not in uc:
            out.append(f'{ca}.UseCosts: tylko AT_Tricks, bez ActionPoint/BonusActionPoint (jest: {uc!r})')
        if 'AT_CURTAIN_EV' not in (resolved(ca, 'SpellProperties') or ''):
            out.append(f'{ca}.SpellProperties: naklada AT_CURTAIN_EV (zdarzenie dla Lua)')
        if ca in reg_lists.get('QUICK', []):
            out.append(f'{ca}: na liscie QUICK, a nie kosztuje akcji')
    tricks = set(reg_lists.get('TRICKS', []))
    bf = resolved('AT_BOW_FREE', 'Boosts') or ''
    if set(_ids(bf)) != tricks or not bf.startswith(f'IF({Q_ACT}):') or 'ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)' not in bf:
        out.append('AT_BOW_FREE: wariant bez Szybkich sztuczek dla listy TRICKS, Tricki 0 i akcja 0 (Z1)')
    if tricks - quick:
        out.append(f'Uklon: skille TRICKS spoza QUICK {sorted(tricks - quick)} nie maja warstwy przy Szybkich sztuczkach')
    if 'AT_BOW_FREE_Q' in ENTRIES or 'AT_BOW_FREE_Q' in (resolved('AT_BOW_FREE', 'OnApplyFunctors') or ''):
        out.append('AT_BOW_FREE_Q usuniety (Uklon z Szybkimi sztuczkami: AT_QUICK_BOW_N)')
    qids = list(bow_ids)
    # A4 (decyzja autora 2026-12-02): spelle z flaga bez_uklonu (Detonator) bez wariantu kosztu 0 w zadnej warstwie Uklonu
    nobow = set()
    for sp in (reg or {}).get('spells', []):
        if sp.get('bez_uklonu'):
            nobow.add(sp['name'])
            nobow.update(sp.get('warianty', []))
    if nobow & (set(_ids(bf)) | set(qids)):
        out.append(f'Uklon (A4): {sorted(nobow & (set(_ids(bf)) | set(qids)))} z flaga bez_uklonu ma wariant kosztu 0')
    out += _uklon_errors(reg or {}, reg_lists)
    # Szybkie sztuczki i Wielki final: progi tylko z balans.json (Lua czyta R.balance; statusy AT_QUICK_COST_N w danych
    # sprawdza petla wyzej). Wielki final (A2): progi po darmowych musza miec statusy AT_QUICK_COST_N.
    if not set(balance.get('FINALE_COSTS', [])) <= set(balance.get('QUICK_COSTS', [])):
        out.append('balans.json: FINALE_COSTS musi byc podzbiorem QUICK_COSTS (statusy AT_QUICK_COST_N)')
    tlua = os.path.join(LUA_DIR, 'Mechanics', 'TurnCounter.lua')
    if os.path.isfile(tlua):
        tsrc = open(tlua, encoding='utf-8').read()
        for key in ('QUICK_COSTS', 'FINALE_COSTS', 'FINALE_FREE_USES', 'SHOW_FINALE_AT'):
            if f'R.balance.{key}' not in tsrc:
                out.append(f'TurnCounter.lua: brak odczytu R.balance.{key} (liczby Szybkich sztuczek i Show tylko z balans.json)')
    # --- Showman i Ostatni trik: premie tylko dla skilli z rzutem na trafienie (lista ACE), Wielki pokaz: DMG
    ace, dmg = set(reg_lists.get('ACE', [])), set(reg_lists.get('DMG', []))
    for st, want, tail in (('AT_SHOW_ARMED', ace, ':RollBonus(Attack,CharismaModifier)'), ('AT_LAST_TRICK', ace, ':Advantage(AttackRoll)'),
                           ('AT_SHOW_GRAND', dmg, ':DamageBonus(CharismaModifier,Force)')):
        b = resolved(st, 'Boosts') or ''
        if set(_ids(b)) != want or not b.endswith(tail):
            out.append(f'{st}.Boosts: IF(lista z rejestru){tail}')
    for n in ('AT_SHOW_1', 'AT_SHOW_2', 'AT_SHOW_3', 'AT_SHOW_4'):
        if 'DisablePortraitIndicator' in (resolved(n, 'StatusPropertyFlags') or '') or resolved(n, 'Boosts'):
            out.append(f'{n}: wskaznik widoczny na portrecie, bez Boosts')
    if resolved('AT_SHOW_FINALE', 'AuraRadius') != str(balance.get('GRAND_SHOW_AURA_RADIUS')) or resolved('AT_SHOW_FINALE', 'TickType') != 'StartTurn' \
            or resolved('AT_SHOW_ALLY', 'Boosts') != f'RollBonus(Attack,{balance.get("GRAND_SHOW_ALLY_ATTACK")})':
        out.append('AT_SHOW_FINALE / AT_SHOW_ALLY: aura GRAND_SHOW_AURA_RADIUS do poczatku Twojej tury, sojusznicy +GRAND_SHOW_ALLY_ATTACK do testow ataku')
    # --- drabinka: hak krytyka = lista ACE (bez skokow), zwroty widoczne w dzienniku
    lt = 'AT_Ladder_Track'
    if resolved(lt, 'StatsFunctorContext') != 'OnAttack' or resolved(lt, 'Properties') != 'IsHidden' \
            or resolved(lt, 'StatsFunctors') != 'IF(IsCritical()):ApplyStatus(SELF,AT_LADDER_EV_CRIT,100,0)' or set(_ids(resolved(lt, 'Conditions'))) != ace:
        out.append(f'{lt}: ukryty hak OnAttack, lista ACE, krytyk -> AT_LADDER_EV_CRIT')
    for n, f in (('AT_LADDER_ACTION', 'RestoreResource(ActionPoint,1,0)'), ('AT_LADDER_BONUS', 'RestoreResource(BonusActionPoint,1,0)'),
                 ('AT_LADDER_TRICK', f'RestoreResource(AT_Tricks,{balance.get("TRICKS_LADDER_REFUND")},0)'),
                 ('AT_OVATION_TRICK', f'RestoreResource(AT_Tricks,{balance.get("TRICKS_LADDER_REFUND")},0)'),
                 ('AT_ACE_REFUND', f'RestoreResource(AT_Tricks,{balance.get("TRICKS_ACE_REFUND")},0)'),
                 ('AT_AUDIENCE_REFUND', f'RestoreResource(AT_Tricks,{balance.get("TRICKS_AUDIENCE_REFUND")},0)'),
                 ('AT_DETO_REFUND', f'RestoreResource(AT_Tricks,{balance.get("TRICKS_DETONATOR_REFUND")},0)')):
        if resolved(n, 'OnApplyFunctors') != f:
            out.append(f'{n}: OnApplyFunctors ma byc {f}')
        if 'DisableCombatlog' in (resolved(n, 'StatusPropertyFlags') or ''):
            out.append(f'{n}: zwrot ma byc widoczny w dzienniku walki (bez DisableCombatlog)')
    # --- panel awansu: jedna ramka "Akcje" na poziom (R7) i unikalne ikony widocznych wpisow
    prog = os.path.join(PUB_DIR, 'Progressions', 'Progressions.lsx')
    lists = os.path.join(PUB_DIR, 'Lists', 'SpellLists.lsx')
    if os.path.isfile(prog) and os.path.isfile(lists):
        sl = {}
        for u, sp in re.findall(r'id="Spells" type="LSString" value="([^"]*)"\s*/>\s*<attribute id="UUID" type="guid" value="([^"]+)"',
                                open(lists, encoding='utf-8').read()):
            pass
        lt_txt = open(lists, encoding='utf-8').read()
        for node in re.findall(r'<node id="SpellList">(.*?)</node>', lt_txt, re.S):
            u = re.search(r'id="UUID" type="guid" value="([^"]+)"', node).group(1)
            sl[u] = [x for x in re.search(r'id="Spells" type="LSString" value="([^"]*)"', node).group(1).split(';') if x]
        icons = {}
        for node in re.findall(r'<node id="Progression">(.*?)</node>', open(prog, encoding='utf-8').read(), re.S):
            if 'IsMulticlass' in node:
                continue
            lvl = int(re.search(r'id="Level" type="uint8" value="(\d+)"', node).group(1))
            added = re.search(r'id="PassivesAdded" type="LSString" value="([^"]*)"', node)
            sel = re.search(r'id="Selectors" type="LSString" value="([^"]*)"', node)
            frames = 0
            for pname in (added.group(1).split(';') if added else []):
                if not pname or 'IsHidden' in (resolved(pname, 'Properties') or ''):
                    continue
                icons.setdefault(resolved(pname, 'Icon'), []).append(f'{lvl}:{pname}')
                if 'UnlockSpell(' in (resolved(pname, 'Boosts') or ''):
                    frames += 1
            for u in re.findall(r'AddSpells\(([0-9a-f-]{36})', sel.group(1) if sel else ''):
                frames += 1
                for sp in sl.get(u, []):
                    icons.setdefault(resolved(sp, 'Icon'), []).append(f'{lvl}:{sp}')
            if frames > 1:
                out.append(f'panel poz. {lvl}: {frames} ramki "Akcje" (widoczne pasywki z UnlockSpell + AddSpells), ma byc najwyzej 1 (R7)')
        for icon, who in icons.items():
            if icon and len(who) > 1:
                out.append(f'panel: ta sama ikona {icon} w wpisach {who}')
    return out


def _mechanics_errors():
    """Reguly zgodnosci danych z rejestrem i mechanikami (FAIL, nie tylko wykrywacze podwojnej logiki)."""
    out = []
    try:
        # rejestr po rozwinieciu makr balansu (koszt = {{VAL:COST_*}}) - ta sama sciezka co generator
        sys.path.insert(0, os.path.join(ROOT, 'tools'))
        import gen_registry as _gr0
        reg = _gr0.load_registry()
        balance = reg['_balans']
    except (OSError, ValueError, ImportError) as e:
        return [f'rejestr nieczytelny: {e}']
    norm = lambda c: ';'.join(sorted(x.strip() for x in (c or '').split(';') if x.strip()))
    req_of = {z.get('wariant'): z['name'] for z in reg.get('zadania_debuffow', []) if 'name' in z}   # audyt E
    for z in reg.get('zadania_debuffow', []):
        if 'name' in z and z['name'] not in ENTRIES:
            out.append(f'rejestr: zadanie {z["name"]} nie istnieje w Stats')
    for sp in reg.get('spells', []):
        name = sp['name']
        if name not in ENTRIES:
            out.append(f'rejestr: spell {name} nie istnieje w Stats')
            continue
        if not sp.get('wewnetrzny') and norm(resolved(name, 'UseCosts')) != norm(sp.get('koszt')):
            out.append(f'koszt {name}: dane "{resolved(name, "UseCosts")}" != rejestr "{sp.get("koszt")}"')
        # Moc: pierwszy funktor SpellSuccess (i SpellFail Przebijajacego) = zdarzenie Mocy wg rejestru
        ev = {'pelna': 'ApplyStatus(AT_MOC_EV,100,0)', 'polowa': 'ApplyStatus(AT_MOC_HALF_EV,100,0)'}.get(sp.get('moc'))
        targets = sp.get('warianty') or [name]
        for t in targets:
            if t not in ENTRIES:
                out.append(f'rejestr: wariant {t} nie istnieje')
                continue
            # koszt wariantu (pakiet 2, decyzja 7A): wlasny z koszt_wariantow, inaczej taki jak kontenera
            if sp.get('warianty'):
                want = sp.get('koszt_wariantow', {}).get(t, sp.get('koszt'))
                for fld in ('UseCosts', 'DualWieldingUseCosts'):
                    if fld == 'DualWieldingUseCosts' and resolved(t, fld) is None:   # Salwa (vanilla Target_Volley) go nie ma
                        continue
                    if norm(resolved(t, fld)) != norm(want):
                        out.append(f'koszt wariantu {t}.{fld}: dane "{resolved(t, fld)}" != rejestr "{want}"')
            for k in (('SpellSuccess', 'SpellFail') if name.startswith('AT_Piercing') else ('SpellSuccess',)):
                v = (resolved(t, k) or '').replace(' ', '')
                has_ev = 'AT_MOC_EV' in v or 'AT_MOC_HALF_EV' in v
                if ev and not v.startswith(ev):
                    out.append(f'Moc: {t}.{k} ma zaczynac sie od {ev} (rejestr moc={sp.get("moc")})')
                if not ev and has_ev:
                    out.append(f'Moc: {t}.{k} ma zdarzenie Mocy, a rejestr moc=null')
        # DebuffRoll / Volley: kazdy wariant Laceratinga (AT_DREQ_*) i Salwy (AT_VREQ_*, zad. 3) ma dokladnie jedno zadanie na koncu SpellSuccess
        if name.startswith(('AT_Lacerating', 'AT_Volley')):
            pref = 'AT_VREQ_[A-Z_]+' if name.startswith('AT_Volley') else 'AT_DREQ_[A-Z]+'
            for t in sp.get('warianty') or []:
                succ = (resolved(t, 'SpellSuccess') or '').replace(' ', '')
                reqs = re.findall(r'ApplyStatus\((AT_[DV]REQ_[A-Z_]+),', succ)
                if (len(reqs) != 1 or not re.fullmatch(pref, reqs[0])
                        or not succ.rstrip(';').endswith(f'ApplyStatus({reqs[0] if reqs else "?"},100,0)')):
                    out.append(f'DebuffRoll: {t}.SpellSuccess ma miec jedno zadanie {pref} na koncu, jest {reqs}')
                want = req_of.get(t)
                if reqs and want != reqs[0]:
                    out.append(f'DebuffRoll: {t} konczy sie zadaniem {reqs[0]}, a rejestr zadania_debuffow mowi {want}')
    # Rozszczepiony: progi spawnu = suma doplat (balans.json SPLIT_HOP_COSTS), bramka STOP na skokach
    costs = balance.get('SPLIT_HOP_COSTS') or []
    chain = [('AT_Split', 'AT_Split_Hop', 2), ('AT_Split_Hop', 'AT_Split_Hop3', 3), ('AT_Split_Hop3', 'AT_Split_Hop4', 4), ('AT_Split_Hop4', 'AT_Split_Hop5', 5)]
    for src, dst, k in chain:
        need = sum(costs[i - 1] for i in range(2, k + 1)) if len(costs) >= k else None
        succ = resolved(src, 'SpellSuccess') or ''
        m = re.search(r"IF\(([^;]*?)\):SpawnExtraProjectiles\(" + dst + r"\)", succ)
        if not m:
            out.append(f'Rozszczepiony: {src} nie spawnuje {dst}')
            continue
        g = re.search(r"HasActionResource\('AT_Tricks',(\d+),", m.group(1))
        prev = sum(costs[i - 1] for i in range(2, k)) if len(costs) >= k else None
        if need is not None and need != prev and (g is None or int(g.group(1)) != need):
            out.append(f'Rozszczepiony: prog {src} -> {dst} ma byc {need} (suma doplat), jest {g.group(1) if g else "brak"}')
        if src != 'AT_Split' and "not HasStatus('AT_SPLIT_STOP',context.Source)" not in m.group(1):
            out.append(f'Rozszczepiony: {src} -> {dst} bez bramki AT_SPLIT_STOP')
    # Kontenery (R5, wariant C): bez IsAttack i bez WeaponTypes
    for sp in reg.get('spells', []):
        if sp.get('warianty') and sp['name'] in ENTRIES:
            flags = resolved(sp['name'], 'SpellFlags') or ''
            if 'IsAttack' in flags.split(';') or (resolved(sp['name'], 'WeaponTypes') or '').strip():
                out.append(f'kontener {sp["name"]}: bez IsAttack i WeaponTypes (R5, wariant C)')
    return out
lua_files = []
if not os.path.isdir(SE_DIR):
    err('brak ScriptExtender/ w Mods (BG3SE = twarda zaleznosc)')
else:
    # Config.json
    try:
        cfg = json.load(open(os.path.join(SE_DIR, 'Config.json'), encoding='utf-8-sig'))
        if not isinstance(cfg.get('RequiredVersion'), int):
            err('Config.json: RequiredVersion musi byc liczba calkowita')
        if cfg.get('ModTable') != MOD_TABLE:
            err(f'Config.json: ModTable {cfg.get("ModTable")!r}, oczekiwane {MOD_TABLE!r}')
        if 'Lua' not in (cfg.get('FeatureFlags') or []):
            err('Config.json: FeatureFlags bez "Lua"')
    except (OSError, ValueError) as e:
        err(f'Config.json niepoprawny: {e}')
    for dp, _, fns in os.walk(LUA_DIR):
        lua_files += [os.path.join(dp, f) for f in fns if f.endswith('.lua')]
    if not os.path.isfile(os.path.join(LUA_DIR, 'BootstrapServer.lua')):
        err('brak Lua/BootstrapServer.lua')
    # Skladnia: Lua 5.4 load() przez lupa (pip install --user lupa) = kompilacja bez uruchamiania (jak luac -p).
    # check_mod idzie z -I (bez site-packages uzytkownika), wiec lupa w podprocesie z -P (jak Pillow w build.ps1).
    luac = shutil.which('luac') or shutil.which('luac5.4')
    lupa_errs = None
    if not luac:
        probe = ('import sys, json\nimport lupa.lua54 as L\nld = L.LuaRuntime().eval("load")\nout = {}\n'
                 'for p in sys.argv[1:]:\n    src = open(p, encoding="utf-8").read()\n'
                 '    r = ld(src, "@" + p)\n    out[p] = None if r is not None and not isinstance(r, tuple) else str(r[1])\n'
                 'print(json.dumps(out))')
        try:
            r = subprocess.run([sys.executable, '-P', '-c', probe] + lua_files, capture_output=True, text=True, timeout=120)
            if r.returncode == 0:
                lupa_errs = json.loads(r.stdout)
            else:
                warn('Lua: lupa niedostepna (python -m pip install --user lupa) - skladnia tylko heurystycznie: '
                     + (r.stderr.strip().splitlines() or ['?'])[-1])
        except (OSError, ValueError, subprocess.TimeoutExpired) as e:
            warn(f'Lua: kompilacja przez lupa nieudana ({e}) - skladnia tylko heurystycznie')
    owns_seen = {}
    for path in lua_files:
        rel = os.path.relpath(path, ROOT)
        src = open(path, encoding='utf-8').read()
        # Ext.Require tylko przy ladowaniu pliku: wciete wywolanie = wewnatrz funkcji (blad SE w grze, test 2026-12-03)
        for i, line in enumerate(src.splitlines(), 1):
            if re.match(r'^\s+[^-\s].*\bExt\.Require\(', line):
                err(f'{rel}:{i}: Ext.Require wewnatrz funkcji (dozwolone tylko przy ladowaniu pliku)')
        if any(ord(c) > 127 for c in src):
            warn(f'Lua: znak spoza ASCII: {rel}')
        for m in re.finditer(r'Ext\.Require\("([^"]+)"\)', src):
            if not os.path.isfile(os.path.join(LUA_DIR, *m.group(1).split('/'))):
                err(f'Lua: Ext.Require("{m.group(1)}") - brak pliku ({rel})')
        code = re.sub(r'--\[(=*)\[.*?\]\1\]', ' ', src, flags=re.S)
        code = re.sub(r'\[(=*)\[.*?\]\1\]', '""', code, flags=re.S)
        strings = []
        def _keep(m):
            strings.append(m.group(0)[1:-1])
            return '""'
        code = re.sub(r'"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'', _keep, code)
        code = re.sub(r'--[^\n]*', ' ', code)
        for s in strings:
            # prefiks "AT_X_" (nazwa skladana z liczby balansu, np. "AT_QUICK_COST_" .. n): ma istniec wpis z tym prefiksem
            if s.endswith('_') and re.fullmatch(r'AT_[A-Za-z0-9_]+', s) and any(n.startswith(s) for n in ENTRIES):
                continue
            if re.fullmatch(r'AT_[A-Za-z0-9_]+', s) and s not in ENTRIES and s not in LUA_LITERAL_EXCEPTIONS:
                err(f'Lua: literal "{s}" nie istnieje w Stats ani na liscie wyjatkow ({rel})')
        if luac:
            r = subprocess.run([luac, '-p', path], capture_output=True, text=True)
            if r.returncode != 0:
                err(f'Lua: skladnia {rel}: {(r.stderr or r.stdout).strip()}')
        elif lupa_errs is not None:
            if lupa_errs.get(path):
                err(f'Lua: skladnia (Lua 5.4) {rel}: {lupa_errs[path]}')
        else:
            words = re.findall(r'\b(function|if|do|repeat|end|until|elseif)\b', code)
            depth = sum(1 for w in words if w in ('function', 'if', 'do', 'repeat')) - \
                sum(1 for w in words if w in ('end', 'until'))
            if depth != 0:
                err(f'Lua: niezbalansowane bloki ({depth:+d} bez "end") {rel}')
            for a, b in ('()', '{}', '[]'):
                if code.count(a) != code.count(b):
                    err(f'Lua: niezbalansowane {a}{b} ({code.count(a)}/{code.count(b)}) {rel}')
        for m in re.finditer(r'^--\s*OWNS:\s*(\S+)', src, re.M):
            owns_seen[m.group(1)] = rel
        # Audyt D10: zasady Lua z CLAUDE.md jako reguly (dotad tylko w przegladzie).
        relu = rel.replace('\\', '/')
        base = os.path.basename(path)
        if '/Mechanics/' in relu and base not in LUA_NO_OWNS and not src.startswith('-- OWNS:'):
            err(f'Lua: {rel}: plik mechaniki bez "-- OWNS: <mechanika>" w 1. linii (wyjatki: LUA_NO_OWNS)')
        if 'RegisterListener' in code and not relu.endswith('Core/Events.lua'):
            err(f'Lua: {rel}: Ext.Osiris.RegisterListener poza Core/Events.lua (listenery tylko przez Events)')
        # 2026-12-10 (decyzja autora): przelacznik diagnostyki (slad, log, diag) nie jest wlaczony na stale - wydanie go nie wylacza.
        for _m in re.finditer(r'^M\.((?:TRACE|DIAG|LOG)\w*)\s*=\s*true\b', code, re.M):
            err(f'Lua: {rel}: M.{_m.group(1)} = true - przelacznik diagnostyki na stale; uzyj Log.Enabled() (wylaczone w wydaniu)')
        if '/Mechanics/' in relu and re.search(r'^[^-\n]*\bEvents\.On\(\s*"Status(?:Applied|Removed)"', src, re.M):
            err(f'Lua: {rel}: Events.On("StatusApplied/Removed") w mechanice - uzyj Events.OnStatus(kind, filtr, fn) (audyt D3)')
        declared = set(re.findall(r'\blocal\s+(?:function\s+)?([A-Za-z_]\w*)', code))
        for i, line in enumerate(code.splitlines(), 1):
            g = re.match(r'^([A-Za-z_]\w*)\s*=(?!=)', line) or re.match(r'^function\s+([A-Za-z_]\w*)\s*\(', line)
            if g and g.group(1) not in declared:
                err(f'Lua: {rel}:{i}: globalna "{g.group(1)}" (bez local; stan tylko w ModVars AT_State)')
            if re.match(r'^[A-Za-z_]', line) and 'function' not in line and re.search(r'\bOsi\.|\bU\.Osi\(', line):
                err(f'Lua: {rel}:{i}: Osi przy ladowaniu pliku (dozwolone tylko w funkcjach i zdarzeniach)')
    for mech, rel in owns_seen.items():
        det = OWNS_DATA.get(mech)
        if det is None:
            err(f'Lua: OWNS {mech} ({rel}) - nieznana mechanika, dopisz wykrywacz do OWNS_DATA w check_mod.py')
        elif det():
            err(f'podwojna implementacja: {mech} w Lua ({rel}) i reczna logika w danych')
    for _m in _mechanics_errors():
        err('Mechaniki: ' + _m)
    for _m in _teleporting_errors():
        err('Teleportujacy strzal: ' + _m)
    try:
        sys.path.insert(0, os.path.join(ROOT, 'tools'))
        import gen_registry as _gr
        _rl = _gr.load_registry()
        for _m in _rules_errors(_gr.lists(_rl), _rl):
            err('Reguly: ' + _m)
    except (OSError, ValueError, ImportError) as _e:
        err(f'Reguly: nie da sie policzyc list rejestru ({_e})')
    # Most plikowy (build 0, docs/projekt_most.md): biala lista = zarejestrowane komendy, zero wykonywania kodu,
    # at_sync bez apply, at_bridge przez most tylko status, AT_CmdDone przycinany do 500.
    _bridge = os.path.join(LUA_DIR, 'Mechanics', 'Bridge.lua')
    if os.path.isfile(_bridge):
        bsrc = open(_bridge, encoding='utf-8').read()
        bcode = re.sub(r'--[^\n]*', ' ', bsrc)
        for tok in ('load(', 'loadstring', 'dofile', 'Ext.Utils.Include', 'Ext.Require(c', '_G[', 'setmetatable', 'debug.'):
            if tok in bcode:
                err(f'Bridge.lua: zakazane "{tok}" (most nie wykonuje dowolnego kodu)')
        if 'RunCommand(c.cmd' not in bcode or 'M.Allowed(c' not in bcode:
            err('Bridge.lua: wykonanie nie idzie przez M.Allowed + Events.RunCommand')
        wl = re.search(r'M\.WHITELIST\s*=\s*\{(.*?)\n\}', bcode, re.S)
        if not wl:
            err('Bridge.lua: brak tabeli M.WHITELIST')
        else:
            names = re.findall(r'^\s*(at_[a-z_]+)\s*=\s*\{', wl.group(1), re.M)
            registered = set()
            for path in lua_files:
                registered |= set(re.findall(r'Events\.Command\("(at_[a-z_]+)"', open(path, encoding='utf-8').read()))
            for n in names:
                if n not in registered:
                    err(f'Bridge.lua: {n} na bialej liscie, ale nie ma Events.Command("{n}")')
            line = {n: re.search(r'^\s*' + n + r'\s*=\s*\{([^\n]*)', wl.group(1), re.M).group(1) for n in names}
            if 'at_sync' in line and 'apply = true' not in line['at_sync']:
                err('Bridge.lua: at_sync bez deny = {apply = true}')
            if 'at_bridge' in line and 'only = {status = true}' not in line['at_bridge']:
                err('Bridge.lua: at_bridge przez most ma byc tylko status')
        if not re.search(r'M\.DONE_MAX\s*=\s*500', bcode):
            err('Bridge.lua: M.DONE_MAX ma byc 500 (decyzja autora 2026-11-29)')
    else:
        err('brak Mechanics/Bridge.lua (build 0)')
    # UUID w Constants.lua: nasze = uuid_registry.md; vanilla = w UnpackedData (wskazany plik)
    const = os.path.join(LUA_DIR, 'Core', 'Constants.lua')
    if os.path.isfile(const):
        vanilla_src = {
            'ActionPoint': os.path.join(VANILLA, 'Shared', 'Public', 'Shared', 'ActionResourceDefinitions', 'ActionResourceDefinitions.lsx'),
            'BonusActionPoint': os.path.join(VANILLA, 'Shared', 'Public', 'Shared', 'ActionResourceDefinitions', 'ActionResourceDefinitions.lsx'),
        }
        for m in re.finditer(r'(\w+)\s*=\s*"([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})"',
                             open(const, encoding='utf-8').read()):
            key, u = m.group(1), m.group(2)
            if key in vanilla_src:
                p = vanilla_src[key]
                if os.path.isfile(p) and u not in open(p, encoding='utf-8', errors='ignore').read():
                    err(f'Constants.lua: {key} {u} nie wystepuje w {os.path.relpath(p, VANILLA)}')
            elif key == 'DUMMY':
                own = os.path.join(PUB_DIR, 'RootTemplates', u + '.lsx')
                if own and os.path.isfile(own):
                    if u not in registry:
                        err(f'Constants.lua: DUMMY {u} nie ma w uuid_registry.md')
                    elif 'id="DisplayName"' not in open(own, encoding='utf-8').read():
                        err(f'Constants.lua: DUMMY {u}: szablon bez DisplayName (puste nazwy w dzienniku walki)')
                    continue
                warn(f'Constants.lua: DUMMY {u} (RootTemplates _merged.lsf, binarny) - bez automatycznej kontroli')
            elif u not in registry:
                err(f'Constants.lua: {key} {u} nie ma w uuid_registry.md')
    # Registry.lua / ProgressionData.lua / BuildInfo.lua generowane
    for gen in ('Registry.lua', 'ProgressionData.lua', 'BuildInfo.lua'):
        if not os.path.isfile(os.path.join(LUA_DIR, 'Core', gen)):
            err(f'brak Core/{gen} (generuje build.ps1)')
    # 2026-12-10: BuildInfo.lua w repo stały (build = "dev"); data buildu tylko w paku (build.ps1 --stamp w stagingu)
    r = subprocess.run([sys.executable, '-I', os.path.join(ROOT, 'tools', 'gen_buildinfo.py'), '--check'], capture_output=True, text=True)
    if r.returncode != 0:
        err('gen_buildinfo --check: ' + ((r.stdout + r.stderr).strip() or '?'))
    # P8 (2026-12-08): ProgressionData.lua musi byc aktualny - gen_progression_lua.py --check (wzorzec 10b: gen_registry)
    _genp = os.path.join(ROOT, 'tools', 'gen_progression_lua.py')
    r = subprocess.run([sys.executable, '-I', _genp, '--check', '--quiet'], capture_output=True, text=True)
    if r.returncode != 0:
        for line in (r.stdout + r.stderr).strip().splitlines() or ['?']:
            err(f'gen_progression_lua --check: {line} (uruchom python -I tools/gen_progression_lua.py)')

# 11. UUID efektow w statach: nasz MultiEffectInfos albo vanilla (MEI / zasob efektu); MEI moda -> zasoby efektow
FX_UUID_RE = re.compile(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}')
CACHE_MEI = os.path.join(ROOT, 'tools', '.cache', 'vanilla_mei.txt')
CACHE_FXIDS = os.path.join(ROOT, 'tools', '.cache', 'vanilla_effect_ids.txt')


def vanilla_mei(rebuild=False):
    if not rebuild and os.path.exists(CACHE_MEI):
        with open(CACHE_MEI, encoding='utf-8') as f:
            return set(x.strip().lower() for x in f if x.strip())
    ids = set()
    for dp, _, fns in os.walk(VANILLA):
        if os.path.basename(dp) != 'MultiEffectInfos':
            continue
        for fn in fns:
            if FX_UUID_RE.fullmatch(os.path.splitext(fn)[0]):
                ids.add(os.path.splitext(fn)[0].lower())
    os.makedirs(os.path.dirname(CACHE_MEI), exist_ok=True)
    with open(CACHE_MEI, 'w', encoding='utf-8') as f:
        f.write(chr(10).join(sorted(ids)))
    return ids


VAN_MEI = vanilla_mei('--rebuild-icon-cache' in sys.argv)
VAN_FX = None
if os.path.exists(CACHE_FXIDS):
    with open(CACHE_FXIDS, encoding='utf-8') as f:
        VAN_FX = set(x.strip().lower() for x in f if x.strip())
else:
    warn('brak tools/.cache/vanilla_effect_ids.txt - pomijam kontrole zasobow efektow vanilli (EffectResourceGuid w MEI moda, Effect w statach)')
if not VAN_MEI:
    warn('pusta lista MultiEffectInfos vanilli (cache) - pomijam kontrole efektow vanilli')

MOD_MEI = {}
_mei_dir = os.path.join(PUB_DIR, 'MultiEffectInfos')
if os.path.isdir(_mei_dir):
    for fn in os.listdir(_mei_dir):
        base, ext = os.path.splitext(fn)
        if ext.lower() in ('.lsx', '.lsf') and FX_UUID_RE.fullmatch(base):
            MOD_MEI[base.lower()] = os.path.join(_mei_dir, fn)
MOD_FX = {}   # ID zasobu efektu -> (plik banku, SourceFile)
for dp, _, fns in os.walk(os.path.join(PUB_DIR, 'Content')):
    for fn in fns:
        if not fn.lower().endswith('.lsx'):
            continue
        txt = open(os.path.join(dp, fn), encoding='utf-8-sig').read()
        if 'region id="EffectBank"' not in txt:
            continue
        for blk in re.findall(r'<node id="Resource">(.*?)</node>\s*(?:<node id="Resource">|</children>)', txt, re.S) or [txt]:
            mid = re.search(r'id="ID" type="\w+" value="([^"]+)"', blk)
            msf = re.search(r'id="SourceFile" type="\w+" value="([^"]*)"', blk)
            if mid:
                MOD_FX[mid.group(1).lower()] = (os.path.relpath(os.path.join(dp, fn), ROOT), msf.group(1) if msf else '')

_fx_checked = 0
for _name, _e in ENTRIES.items():
    for _k, _v in _e['data'].items():
        if not _k.endswith('Effect'):
            continue
        for _u in FX_UUID_RE.findall(_v):
            _fx_checked += 1
            _ul = _u.lower()
            if _ul in MOD_MEI or _ul in VAN_MEI or not VAN_MEI:
                continue
            err(f'efekt {_name}.{_k} = {_u}: brak w MultiEffectInfos moda i w vanilli (kopia efektu z cudzego moda? uzyj AT_ MEI z nowym UUID)')
for _uid, _mp in MOD_MEI.items():
    if not _mp.lower().endswith('.lsx'):
        continue   # .lsf nie czytamy (zrodlo w repo to .lsx)
    _txt = open(_mp, encoding='utf-8-sig').read()
    for _g in set(re.findall(r'id="EffectResourceGuid" type="guid" value="([^"]+)"', _txt)):
        _gl = _g.lower()
        if _gl in MOD_FX:
            continue
        if VAN_FX is None or _gl in VAN_FX:
            continue
        err(f'MEI {os.path.relpath(_mp, ROOT)}: EffectResourceGuid {_g} nie jest zasobem moda ani vanilli')
for _uid, (_bf, _sf) in MOD_FX.items():
    if not _sf or not os.path.isfile(os.path.join(ROOT, *_sf.split('/'))):
        err(f'zasob efektu {_uid} ({_bf}): SourceFile "{_sf}" nie wskazuje istniejacego pliku w repo')
print(f'[11] pola *Effect w statach: {_fx_checked} UUID sprawdzonych; MEI moda: {len(MOD_MEI)}; zasoby efektow moda: {len(MOD_FX)}')

# 11b. RootTemplates moda (pakiet 4, build 4): ParentTemplateId i VisualTemplate = nasz szablon albo vanilla
#      (cache tools/.cache/vanilla_templates.txt: MapKey i VisualTemplate z RootTemplates/_merged vanilli; brak = WARN).
VT_CACHE = os.path.join(ROOT, 'tools', '.cache', 'vanilla_templates.txt')
mod_tpls = {}
for p_, nodes in LSX.items():
    if os.sep + 'RootTemplates' + os.sep in p_:
        for nid, attrs in nodes:
            if nid == 'GameObjects' and 'MapKey' in attrs:
                mod_tpls[attrs['MapKey'].get('value')] = (p_, attrs)
if mod_tpls:
    if os.path.exists(VT_CACHE):
        vt = set(x.strip() for x in open(VT_CACHE, encoding='utf-8') if x.strip())
        for key, (p_, attrs) in mod_tpls.items():
            for fld in ('ParentTemplateId', 'VisualTemplate'):
                a_ = attrs.get(fld)   # Element bez dzieci jest 'falszywy': tylko porownanie z None
                v = a_.get('value') if a_ is not None else None
                if v and v not in vt and v not in mod_tpls:
                    err(f'RootTemplate {key}: {fld} {v} spoza moda i vanilli ({os.path.basename(p_)})')
    else:
        warn('brak tools/.cache/vanilla_templates.txt - pomijam kontrole RootTemplates')
# Summon(<szablon>) w statach: szablon moda albo vanilla
for name, e in ENTRIES.items():
    for k, v in e['data'].items():
        for t in re.findall(r'Summon\(([0-9a-f\-]{36})', v):
            if t not in mod_tpls and (not os.path.exists(VT_CACHE) or t not in open(VT_CACHE, encoding='utf-8').read()):
                err(f'{name}.{k}: Summon({t}) - szablon spoza moda i vanilli')

# 11c. Pola calkowite (ConstantInt w Shared Stats/Generated/Structure/Modifiers.txt; cache tools/.cache/int_fields.txt):
#      wartosc musi byc liczba calkowita (gra obcina np. Base "2.5" do 2: znalezione w grze 2026-11-30, Piercing III).
INT_CACHE = os.path.join(ROOT, 'tools', '.cache', 'int_fields.txt')
if os.path.exists(INT_CACHE):
    INT_FIELDS = set(x.strip() for x in open(INT_CACHE, encoding='utf-8') if x.strip())
    for name, e in ENTRIES.items():
        for k, v in e['data'].items():
            if k in INT_FIELDS and v.strip() and not re.fullmatch(r'-?\d+', v.strip()) and re.fullmatch(r'-?\d*\.\d+', v.strip()):
                err(f'{name}.{k} = "{v}": pole calkowite (ConstantInt), gra obetnie wartosc')
else:
    warn('brak tools/.cache/int_fields.txt - pomijam kontrole pol calkowitych')

# 10b. dane = zrodlo + rejestr: Public/.../Stats/Generated/Data tylko z tools/stats_src (gen_registry --check)
_gen = os.path.join(ROOT, 'tools', 'gen_registry.py')
r = subprocess.run([sys.executable, '-I', _gen, '--check', '--quiet'], capture_output=True, text=True)
if r.returncode != 0:
    for line in (r.stdout + r.stderr).strip().splitlines() or ['?']:
        err(f'gen_registry --check: {line} (uruchom python -I tools/gen_registry.py)')

# 10c. balans w jednym pliku (2026-12-06): obrazenia skilli w tools/stats_src/Spell_*.txt tylko makrem {{VAL:KLUCZ}}
# z tools/balans.json. Wyjatek: Detonator (2k10 za debuff; drabinka AT_DETO_D10_* w Status_BOOST.txt i Lua).
_BAL_EXEMPT = {'AT_Detonator'}
_BAL_STATUS_ENTRIES = {'AT_VOLLEY_SHOT_2', 'AT_VOLLEY_SHOT_3', 'AT_VOLLEY_SHOT_CRIT',
                       'AT_SPLIT_DMG', 'AT_SPLIT_DMG_CRIT'}
for _fn in sorted(os.listdir(os.path.join(ROOT, 'tools', 'stats_src'))):
    if not ((_fn.startswith('Spell_') and _fn.endswith('.txt')) or _fn == 'Status_BOOST.txt'):
        continue
    _entry = None
    with open(os.path.join(ROOT, 'tools', 'stats_src', _fn), encoding='utf-8') as _f:
        for _i, _line in enumerate(_f, 1):
            _m = re.match(r'new entry "([^"]+)"', _line)
            if _m:
                _entry = _m.group(1)
            _is_skill = _fn.startswith('Spell_') and _entry not in _BAL_EXEMPT
            _is_balance_status = _fn == 'Status_BOOST.txt' and _entry in _BAL_STATUS_ENTRIES
            if (_line.startswith('data ') and 'DealDamage(' in _line and '{{VAL:' not in _line
                    and (_is_skill or _is_balance_status)):
                err(f'stats_src/{_fn}:{_i} ({_entry}): obrazenia wpisane recznie - uzyj {{{{VAL:KLUCZ}}}} z tools/balans.json')

# 10d. balans w jednym pliku (centralizacja 2026-12-10, decyzje autora 1-9): tools/balans.json = jedyne zrodlo liczb
# rozgrywki. Kazdy klucz uzyty; Lua bez nieznanych kluczy i bez golych liczb w stalych modulow; stats_src bez
# literalow kosztow/zasiegow/kosci/zwrotow; statusy kodujace wartosc w nazwie zgodne z balansem; liczby w loca z tabela.
_BAL = _bal()
_SRC_DIR = os.path.join(ROOT, 'tools', 'stats_src')
_src_text = ''.join(open(os.path.join(_SRC_DIR, f), encoding='utf-8').read() for f in sorted(os.listdir(_SRC_DIR)) if f.endswith('.txt'))
_reg_text = open(os.path.join(ROOT, 'tools', 'at_registry.json'), encoding='utf-8').read()
_lua_mech = {}
for _p in lua_files:
    _rel = os.path.relpath(_p, LUA_DIR).replace('\\', '/')
    if not _rel.startswith('Tests/') and _rel not in ('Core/Registry.lua', 'Core/ProgressionData.lua', 'Core/BuildInfo.lua'):
        _lua_mech[_rel] = open(_p, encoding='utf-8').read()
_lua_all = {os.path.relpath(_p, LUA_DIR).replace('\\', '/'): open(_p, encoding='utf-8').read() for _p in lua_files}
try:
    import gen_registry as _grk
    _gen_keys = set(_grk.GENERATOR_KEYS)
except (ImportError, AttributeError):
    _gen_keys = set()
_used = set(re.findall(r'\{\{(?:VAL|IDX|SUM):([A-Z0-9_]+)', _src_text + _reg_text)) | _gen_keys
# klucze, z ktorych check_mod liczy wartosci pochodne w danych (np. cien = koszt - SHADOW_DISCOUNT)
_used |= set(re.findall(r"(?:balance|_BAL|_bal\(\))(?:\.get\(|\[)['\"]([A-Z0-9_]+)['\"]", open(os.path.abspath(__file__), encoding='utf-8').read()))
for _src in _lua_mech.values():
    _used |= set(re.findall(r'R\.balance\.([A-Z0-9_]+)', _src))
for _k in sorted(set(_BAL) - _used):
    err(f'balans.json: klucz {_k} nieuzywany (brak {{{{VAL:{_k}}}}} w stats_src/at_registry, R.balance.{_k} w Lua i w generatorze)')
for _rel, _src in sorted(_lua_all.items()):
    for _k in sorted(set(re.findall(r'R\.balance\.([A-Z0-9_]+)', _src)) - set(_BAL)):
        err(f'Lua {_rel}: R.balance.{_k} - brak klucza w tools/balans.json')
# Lua: stale modulu M.X = liczba / {liczby} tylko z R.balance; wyjatki: timery *_MS/*_SEC i linie z "-- TECH:"
_NUM_RHS = re.compile(r'^\s*(?:-?\d+(?:\.\d+)?|\{\s*-?\d+(?:\.\d+)?(?:\s*,\s*-?\d+(?:\.\d+)?)*\s*,?\s*\})\s*$')
for _rel, _src in sorted(_lua_mech.items()):
    if not _rel.startswith('Mechanics/'):
        continue
    for _i, _line in enumerate(_src.splitlines(), 1):
        _m = re.match(r'^(?:M\.|local\s+)([A-Z][A-Z0-9_]*)\s*=\s*(.*?)\s*(--.*)?$', _line)
        if not _m or not _NUM_RHS.match(_m.group(2)):
            continue
        if re.search(r'_(?:MS|SEC)$', _m.group(1)) or (_m.group(3) or '').startswith('-- TECH:'):
            continue
        err(f'Lua {_rel}:{_i}: {_m.group(1)} = {_m.group(2)} - liczba balansu tylko z R.balance (tools/balans.json); techniczna: dopisz "-- TECH: powod"')
# stats_src: literaly balansu w polach (zrodlo, przed rozwinieciem makr). Wyjatki jawnie: (wpis, pole).
_LIT_FIELDS = {
    'UseCosts': r'AT_Tricks:\d', 'DualWieldingUseCosts': r'AT_Tricks:\d', 'Cost': r'AT_Tricks:\d',
    'TargetRadius': r'^\d+(?:\.\d+)?$', 'AreaRadius': r'^\d+(?:\.\d+)?$', 'AuraRadius': r'^\d+(?:\.\d+)?$', 'Range': r'^\d+(?:\.\d+)?$',
}
# pola z formulami (nie animacje/efekty z UUID, w ktorych "3d4" to fragment szesnastkowy)
_LIT_ANY_FIELDS = {'SpellSuccess', 'SpellFail', 'SpellProperties', 'SpellRoll', 'TooltipDamageList', 'TooltipStatusApply',
                   'DescriptionParams', 'ExtraDescriptionParams', 'TooltipDamage', 'TickFunctors', 'OnApplyFunctors',
                   'OnRemoveFunctors', 'Boosts', 'StatsFunctors', 'Conditions', 'RequirementConditions', 'TargetConditions',
                   'EnableCondition', 'ToggleOnFunctors', 'ToggleOffFunctors'}
_LIT_ANY = [(r"RestoreResource\((?:SELF,)?AT_Tricks, ?\d", 'zwrot Trikow'), (r"HasActionResource\('AT_Tricks',\d", 'prog Trikow'),
            (r'(?<![\w{}])\d+d\d+', 'kosc'), (r'Distance\(\d', 'zasieg w opisie'),
            (r'(?<![\w{}])AC\(-?\d+\)', 'kara/premia KP'), (r'ActionResourceMultiplier\(Movement,\d', 'mnoznik ruchu')]
# swiadome wyjatki: geometria ciosu Detonatora, opis Lucznika z cienia (widzenie 18 m, vanilla), progi/koszty statusow
# kodujacych wartosc w nazwie (AT_QUICK_*, AT_STEP_SHADOW_1 = STEP_EXTRA_COST - SHADOW_DISCOUNT; spojnosc ponizej i w Regulach)
_LIT_EXEMPT_ENTRIES = re.compile(r'^AT_(?:QUICK_COST_\d+|QUICK_SHADOW_\d+|QUICK_BOW_\d+|STEP_SHADOW_1|IN_SHADOW|BOW_FREE)$')
_LIT_EXEMPT = {('AT_Detonator_Strike', 'TargetRadius'), ('AT_ShadowArcher', 'DescriptionParams')}
for _fn in sorted(os.listdir(_SRC_DIR)):
    if not _fn.endswith('.txt'):
        continue
    _entry = None
    for _i, _line in enumerate(open(os.path.join(_SRC_DIR, _fn), encoding='utf-8'), 1):
        _m = re.match(r'new entry "([^"]+)"', _line)
        if _m:
            _entry = _m.group(1)
        _d = DATA_RE.match(_line)
        if not _d or not _entry or _LIT_EXEMPT_ENTRIES.match(_entry) or (_entry, _d.group(1)) in _LIT_EXEMPT:
            continue
        _f, _v = _d.group(1), re.sub(r'\{\{[^}]*\}\}', 'X', _d.group(2))
        _rx = _LIT_FIELDS.get(_f)
        _functor = _f in _LIT_ANY_FIELDS
        if _rx and re.search(_rx, _v):
            err(f'stats_src/{_fn}:{_i} ({_entry}.{_f}): liczba wpisana recznie - uzyj {{{{VAL:}}}}/{{{{COST:}}}} z tools/balans.json')
        for _rx2, _what in (_LIT_ANY if _functor else ()):
            if re.search(_rx2, _v):
                err(f'stats_src/{_fn}:{_i} ({_entry}.{_f}): {_what} wpisany recznie - uzyj makra z tools/balans.json')
# spojnosc: statusy kodujace wartosc w nazwie i liczby kosci Detonatora (decyzja autora 5: regula, nie szablon)
if _BAL:
    _sc = _BAL.get('SENTINEL_COSTS') or []
    if len(_sc) >= 2:
        for _n in (f'AT_SENTINEL_NEXT_{_sc[1]}', f'AT_SENTINEL_TXT_{_sc[1]}'):
            if _n not in ENTRIES:
                err(f'balans.json SENTINEL_COSTS[2]={_sc[1]}: brak statusu {_n} w danych')
    for _n in range(1, 8):
        _dd = resolved(f'AT_DETO_D10_{_n}', 'OnApplyFunctors') or ''
        _want = f"DealDamage({_n * _BAL['DETONATOR_DICE_PER_DEBUFF']}d{_BAL['DETONATOR_DIE']},Force,Magical)"
        if f'AT_DETO_D10_{_n}' in ENTRIES and _dd != _want:
            err(f'AT_DETO_D10_{_n}: OnApplyFunctors ma byc {_want} (n x DETONATOR_DICE_PER_DEBUFF, DETONATOR_DIE)')
# loca: tools/balans_loca.json - fragmenty z liczbami balansu musza wystepowac w tekscie uchwytu (EN i PL)
def _loca_raw(lang, fname):
    t = open(os.path.join(MOD_DIR, 'Localization', lang, fname), encoding='utf-8').read()
    return {m.group(1): re.sub(r'&lt;.*?&gt;', '', m.group(2))
            for m in re.finditer(r'<content contentuid="([^"]+)"[^>]*>(.*?)</content>', t, re.S)}


def _render_loca(tpl, lang):
    def r(m):
        k, mod = m.group(1), m.group(2)
        if k not in _BAL:
            raise KeyError(k)
        v = _BAL[k]
        if mod is None:
            return str(v)
        if mod.isdigit():
            return str(v[int(mod) - 1])
        if mod == 'abs':
            return str(abs(v))
        if mod == 'dice':
            d = re.findall(r'\d+d\d+', v)[-1]
            return d.replace('d', 'k') if lang == 'pl' else d
        if mod == 'minus':
            return re.search(r'-(\d+)', v).group(1)
        if mod == 'szansa_adv':
            # szansa slownie dla progu k20 z ulatwieniem (decyzja autora 2026-12-11: >70% wysoka, 40-70% srednia, ponizej mala)
            p = 1 - ((int(v) - 1) / 20) ** 2
            i = 0 if p > 0.70 else (1 if p >= 0.40 else 2)
            return (['wysoką', 'średnią', 'małą'] if lang == 'pl' else ['high', 'moderate', 'low'])[i]
        raise KeyError(f'{k}.{mod}')
    return re.sub(r'\{([A-Z0-9_]+)(?:\.(\w+))?\}', r, tpl)


_loca_tab = os.path.join(ROOT, 'tools', 'balans_loca.json')
if _BAL and os.path.isfile(_loca_tab):
    _texts = {'en': _loca_raw('English', 'english.xml'), 'pl': _loca_raw('Polish', 'polish.xml')}
    try:
        _links = json.load(open(_loca_tab, encoding='utf-8')).get('powiazania', [])
    except ValueError as _e:
        _links = []
        err(f'balans_loca.json nie parsuje sie: {_e}')
    for _l in _links:
        for _lang in ('en', 'pl'):
            _t = _texts[_lang].get(_l.get('uchwyt'))
            if _t is None:
                err(f'balans_loca.json: brak uchwytu {_l.get("uchwyt")} w loca {_lang.upper()}')
                continue
            for _tpl in _l.get(_lang, []):
                try:
                    _frag = _render_loca(_tpl, _lang)
                except (KeyError, IndexError, TypeError, AttributeError) as _e:
                    err(f'balans_loca.json {_l["uchwyt"]}: zly szablon "{_tpl}" ({_e})')
                    continue
                if _frag not in _t:
                    err(f'loca {_lang.upper()} {_l["uchwyt"]} ({_l.get("opis", "")}): brak "{_frag}" - tekst nie zgadza sie z tools/balans.json (popraw english.xml i polish.xml)')

# dokumenty .md (2026-12-10): `KLUCZ` (wartosc) / `KLUCZ` = wartosc zgodne z balans.json; fragmenty z balans_loca.json "dokumenty"
def _doc_value(v):
    if isinstance(v, list):
        return '/'.join(_doc_value(x) for x in v)
    return re.sub(r'(\d)d(\d)', r'\1k\2', str(v))


if _BAL and os.path.isfile(_loca_tab):
    try:
        _docs = json.load(open(_loca_tab, encoding='utf-8')).get('dokumenty', [])
    except ValueError:
        _docs = []
    for _d in _docs:
        _dp = os.path.join(ROOT, _d.get('plik', ''))
        if not os.path.isfile(_dp):
            err(f'balans_loca.json dokumenty: brak pliku {_d.get("plik")}')
            continue
        _dt = open(_dp, encoding='utf-8').read()
        for _ln, _line in enumerate(_dt.splitlines(), 1):
            for _m in re.finditer(r'`([A-Z][A-Z0-9_]+)`\s*(?:\(([^()`]+)\)|=\s*([^\s,;.)`]+))', _line):
                _k, _shown = _m.group(1), (_m.group(2) or _m.group(3)).strip()
                if _k not in _BAL:
                    err(f'{_d["plik"]}:{_ln}: `{_k}` nie ma w tools/balans.json')
                elif _shown != _doc_value(_BAL[_k]):
                    err(f'{_d["plik"]}:{_ln}: `{_k}` ({_shown}) - w tools/balans.json jest {_doc_value(_BAL[_k])} (popraw dokument)')
        for _tpl in _d.get('pl', []):
            try:
                _frag = _render_loca(_tpl, 'pl')
            except (KeyError, IndexError, TypeError, AttributeError) as _e:
                err(f'balans_loca.json dokumenty {_d["plik"]}: zly szablon "{_tpl}" ({_e})')
                continue
            if _frag not in _dt:
                err(f'{_d["plik"]} ({_d.get("opis", "")}): brak "{_frag}" - tekst nie zgadza sie z tools/balans.json (popraw dokument)')

# ---------------------------------------------------------------- raport
print(f'Lua: {len(lua_files)} plikow')
print(f'Stats: {len(ENTRIES)} wpisow, loca EN {len(EN)} / PL {len(PL)} / uzyte {len(used)}, '
      f'UUID {len(defined)}, ikony atlasu {len(atlas_keys)}, listy "moj debuff" w danych {len(lists)} (D8: ma byc 0)')
for w in warns:
    print('WARN ', w)
for e in errors:
    print('FAIL ', e)
print('PASS' if not errors else f'FAIL ({len(errors)})')
sys.exit(1 if errors else 0)
