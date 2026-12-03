"""Progressions.lsx -> ScriptExtender/Lua/Core/ProgressionData.lua.

Uzycie: python -I tools/gen_progression_lua.py [--quiet]

Per poziom (wiersz single-class i osobno wiersz multiclass):
  PassivesAdded, PassivesRemoved, spelle z AddSpells(<uuid>) w Selectors rozwiniete przez Lists/SpellLists.lsx,
  zasob z Boosts ActionResource(AT_Tricks,N,0). SelectPassives / SelectSkills / SelectAbilityBonus pomijamy.
Kod wyjscia 2 = AddSpells z UUID spoza SpellLists.lsx albo blad parsowania.
"""
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
mods = os.path.join(ROOT, 'Mods')
NAME = [d for d in os.listdir(mods) if os.path.isdir(os.path.join(mods, d))][0]
MOD_DIR, PUB_DIR = os.path.join(mods, NAME), os.path.join(ROOT, 'Public', NAME)
OUT = os.path.join(MOD_DIR, 'ScriptExtender', 'Lua', 'Core', 'ProgressionData.lua')
RESOURCE = 'AT_Tricks'


def attrs(node):
    return {a.get('id'): a.get('value') for a in node.findall('attribute')}


def split(v):
    return [x for x in (v or '').split(';') if x]


def q(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


def lua_list(xs):
    return '{' + ', '.join(q(x) for x in xs) + '}'


def parse_or_empty(path):
    """Brak pliku (P0: klasy jeszcze nie ma) = pusta tabela; ProgressionData.lua i tak powstaje."""
    return ET.parse(path).iter('node') if os.path.isfile(path) else iter(())


def main():
    spell_lists = {}
    for node in parse_or_empty(os.path.join(PUB_DIR, 'Lists', 'SpellLists.lsx')):
        if node.get('id') == 'SpellList':
            a = attrs(node)
            spell_lists[a['UUID'].lower()] = split(a.get('Spells'))
    class_uuid = class_name = table = None
    for node in parse_or_empty(os.path.join(PUB_DIR, 'ClassDescriptions', 'ClassDescriptions.lsx')):
        if node.get('id') == 'ClassDescription':
            a = attrs(node)
            class_uuid, class_name, table = a['UUID'], a['Name'], a['ProgressionTableUUID']
    rows = {'single': {}, 'multi': {}}
    errors = []
    for node in parse_or_empty(os.path.join(PUB_DIR, 'Progressions', 'Progressions.lsx')):
        if node.get('id') != 'Progression':
            continue
        a = attrs(node)
        if a.get('TableUUID') != table:
            continue
        lvl = int(a['Level'])
        spells = []
        for u in re.findall(r'AddSpells\(([0-9a-fA-F-]{36})', a.get('Selectors') or ''):
            if u.lower() not in spell_lists:
                errors.append(f'poz. {lvl}: AddSpells({u}) spoza Lists/SpellLists.lsx')
            spells += spell_lists.get(u.lower(), [])
        res = sum(int(n) for n in re.findall(r'ActionResource\(' + RESOURCE + r',(\d+),0\)', a.get('Boosts') or ''))
        kind = 'multi' if a.get('IsMulticlass') == 'true' else 'single'
        rows[kind][lvl] = {'uuid': a['UUID'], 'add': split(a.get('PassivesAdded')),
                           'rem': split(a.get('PassivesRemoved')), 'spells': spells, 'res': res,
                           'feat': a.get('AllowImprovement') == 'true', 'boosts': a.get('Boosts') or '',
                           'selectors': a.get('Selectors') or ''}
    if errors:
        for e in errors:
            print('FAIL', e)
        return 2
    out = ['-- GENEROWANE przez tools/gen_progression_lua.py z Progressions.lsx + Lists/SpellLists.lsx. NIE EDYTOWAC RECZNIE.',
           '-- spells = spelle z AddSpells w Selectors; resource = ActionResource(AT_Tricks,N,0) z Boosts poziomu; feat = AllowImprovement; boosts / selectors = pola poziomu (napis).',
           'return {',
           f'    classUUID = {q(class_uuid) if class_uuid else "nil"},',
           f'    className = {q(class_name) if class_name else "nil"},',
           f'    tableUUID = {q(table) if table else "nil"},']
    for kind, key in (('single', 'levels'), ('multi', 'multiclass')):
        out.append(f'    {key} = {{')
        for lvl in sorted(rows[kind]):
            r = rows[kind][lvl]
            out.append(f'        [{lvl}] = {{ uuid = {q(r["uuid"])}, passivesAdded = {lua_list(r["add"])}, '
                       f'passivesRemoved = {lua_list(r["rem"])}, spells = {lua_list(r["spells"])}, resource = {r["res"]}, '
                       f'feat = {"true" if r["feat"] else "false"}, boosts = {q(r["boosts"])}, selectors = {q(r["selectors"])} }},')
        out.append('    },')
    out.append('}')
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + '\n')
    if '--quiet' not in sys.argv:
        print(f'ProgressionData.lua: {os.path.relpath(OUT, ROOT)} (poziomy {sorted(rows["single"])}, multiclass {sorted(rows["multi"])})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
