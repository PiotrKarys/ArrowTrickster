"""Testy na wlaczonej grze przez most plikowy (docs/projekt_most.md, 2026-12-11). Strona agenta.

Uzycie:
  python -I tools/live_suite.py                 bez --safe: tylko at_obs (zrzut stanu, tylko odczyt) + at_test static
  python -I tools/live_suite.py --safe          obs, static, state, live, combo (manekiny: tylko po zgodzie autora w czacie)
  python -I tools/live_suite.py --safe --tiers live,combo [--filter L6] [--label opis]
  python -I tools/live_suite.py --dry-run       nic nie wysyla: pokazuje plan i ostatni raport

Opcje:
  --safe            autor w czacie potwierdzil, ze stoi w bezpiecznym miejscu na save'ie testowym (jak bridge.py --safe)
  --tiers A,B       poziomy po static (domyslnie z --safe: state,live,combo); bez --safe tylko static
  --filter X        tylko przypadki, ktorych id zawiera X (np. L6, L6.MOVE); obs i static zawsze w calosci
  --no-obs          pomin at_obs
  --test-timeout S  ile czekac na raport jednego poziomu (domyslnie 1500 s; in-game okno mostu at_test to 300 s,
                    potem skrypt czeka na nowy AT_TestReport.json)
  --label TEKST     opis przebiegu (do raportu i do at_obs)
  --out KATALOG     katalog raportow (domyslnie tmp/live)

Wynik: tmp/live/raport_<data_godz>.md + .json (PASS/FAIL/SKIP na przypadek, surowe pomiary, FAIL z liniami logu,
porownanie z poprzednim przebiegiem) i kopie plikow gry w tmp/live/<data_godz>/.
Kod wyjscia: 0 przebieg bez FAIL, 1 sa FAIL albo blad komendy, 2 most nie odpowiada, 3 odmowa po stronie agenta.

Zasady: skrypt wysyla tylko at_bridge status, at_obs i at_test (przez bridge.send_wait, te same odmowy co bridge.py);
nigdy at_bridge on/off ani kodu Lua. Gre, most i save wlacza autor.
"""
import glob
import importlib.util
import json
import os
import re
import shutil
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_spec = importlib.util.spec_from_file_location('at_bridge', os.path.join(ROOT, 'tools', 'bridge.py'))
bridge = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(bridge)

REPORT = 'AT_TestReport.json'
OBS = 'AT_Obs.json'
LOG = 'AT_ScriptLog.txt'
ALLOWED = {'at_bridge', 'at_obs', 'at_test'}     # jedyne komendy wysylane przez ten skrypt
SAFE_TIERS = ['state', 'live', 'combo']
REFUSAL_RETRY = 6            # odmowa "postac jest w walce" / "test juz trwa": ponow po chwili
REFUSAL_WAIT_S = 20
FAIL_LOG_LINES = 15


def se(name):
    return os.path.join(bridge.SE_DIR, name)


def mtime(path):
    try:
        return os.path.getmtime(path)
    except OSError:
        return 0.0


def call(cmd, args, timeout, safe):
    """bridge.send_wait z kontrola listy komend (obrona przed pomylka: tylko ALLOWED, at_bridge tylko status)."""
    if cmd not in ALLOWED or (cmd == 'at_bridge' and args != ['status']):
        return 3, None, f'live_suite nie wysyla {cmd} {" ".join(args)}'
    return bridge.send_wait(cmd, args, timeout, safe)


def output_text(r):
    return '\n'.join((r or {}).get('output') or [])


def wait_report(after, tiers, timeout):
    """Czekaj na AT_TestReport.json nowszy niz 'after' z polem tiers == tiers. Zwraca dict albo None."""
    deadline = time.time() + timeout
    path = se(REPORT)
    while time.time() < deadline:
        if mtime(path) > after:
            doc = bridge.read_json(path)
            if doc and list(doc.get('tiers') or []) == list(tiers):
                return doc
        time.sleep(2)
    return None


def run_tier(tier, flt, safe, test_timeout, log):
    args = [tier] + ([flt] if flt and tier != 'static' else [])
    for attempt in range(1, REFUSAL_RETRY + 1):
        sent = time.time()
        code, r, msg = call('at_test', args, bridge.DEFAULT_TIMEOUT['at_test'], safe)
        if msg:
            log(msg)
        if code == 3:
            return {'tier': tier, 'error': msg, 'code': 3}
        out = output_text(r)
        if r is not None and r.get('status') != 'ok' and re.search(r'odmowa: postac jest w walce|test juz trwa', out):
            log(f'{tier}: odmowa w grze (proba {attempt}/{REFUSAL_RETRY}), czekam {REFUSAL_WAIT_S} s: {out.strip()[:200]}')
            time.sleep(REFUSAL_WAIT_S)
            continue
        if r is not None and r.get('status') != 'ok' and not r.get('timedOut'):
            return {'tier': tier, 'error': (r.get('error') or '') + ' ' + out.strip()[:500], 'code': 1, 'bridge': r}
        # wynik ok albo limit mostu (dlugi poziom live/combo): raport z pliku
        doc = wait_report(sent - 1, [tier], test_timeout)
        if doc is None:
            return {'tier': tier, 'error': f'brak AT_TestReport.json dla {tier} po {test_timeout} s', 'code': 2, 'bridge': r}
        return {'tier': tier, 'report': doc, 'code': 0, 'bridge': r}
    return {'tier': tier, 'error': 'odmowa w grze po wszystkich probach (walka albo trwajacy test)', 'code': 1}


def copy_files(dst, since):
    os.makedirs(dst, exist_ok=True)
    copied = []
    for p in sorted(glob.glob(se('AT_*'))):
        if os.path.isfile(p) and mtime(p) >= since - 1 and not p.endswith(('AT_Cmd.json', '.tmp')):
            shutil.copy2(p, dst)
            copied.append(os.path.basename(p))
    return copied


def log_lines_for(log_text, case_id, n):
    if not log_text:
        return []
    base = case_id.split('.')[0] + '.' + case_id.split('.')[1] if case_id.count('.') >= 1 else case_id
    hits = [ln for ln in log_text.splitlines() if case_id in ln or (base and base in ln)]
    return hits[-n:]


def find_previous(out_dir, current):
    files = sorted(f for f in glob.glob(os.path.join(out_dir, 'raport_*.json')) if os.path.abspath(f) != os.path.abspath(current))
    return bridge.read_json(files[-1]) if files else None, (files[-1] if files else None)


def compare(prev, cases):
    if not prev:
        return []
    old = {c['key']: c for c in prev.get('cases') or []}
    diff = []
    for c in cases:
        o = old.get(c['key'])
        if o is None:
            diff.append({'key': c['key'], 'was': '-', 'now': c['status']})
        elif o.get('status') != c['status'] or o.get('actual') != c.get('actual'):
            diff.append({'key': c['key'], 'was': f"{o.get('status')} ({o.get('actual')})", 'now': f"{c['status']} ({c.get('actual')})"})
    now = {c['key'] for c in cases}
    for k in old:
        if k not in now:
            diff.append({'key': k, 'was': old[k].get('status'), 'now': 'brak w tym przebiegu'})
    return diff


def obs_summary(doc):
    if not doc:
        return ['(brak AT_Obs.json)']
    lines = [f"build {doc.get('build')}, SE {doc.get('seVersion')}, opis: {doc.get('why')}"]
    for c in doc.get('characters') or []:
        mv, hp, tr = c.get('movement') or {}, c.get('hp') or {}, c.get('tricks') or {}
        lines.append(f"- {c.get('name')}: AT {c.get('classLevel')} (postac {c.get('characterLevel')}), HP {hp.get('hp')}/{hp.get('max')}, "
                     f"Triki {tr.get('amount')}/{tr.get('max')}, ruch {mv.get('cur')}/{mv.get('max')} m, rasa {mv.get('race')}, "
                     f"Obciazenie {mv.get('encumbrance')}, w walce {c.get('inCombat')}")
    warns = doc.get('warnings') or []
    lines.append(f"- ostrzezenia ({len(warns)}):" + ('' if warns else ' brak'))
    lines += [f'  - {w}' for w in warns]
    return lines


def write_report(out_dir, stamp, data):
    jpath = os.path.join(out_dir, f'raport_{stamp}.json')
    with open(jpath, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    md = [f"# Testy na wlaczonej grze {data['started']}", '',
          f"Tryb: {'--safe' if data['safe'] else 'bez --safe (obs + static)'}; poziomy: {', '.join(data['tiers'])}; "
          f"filtr: {data.get('filter') or '-'}; opis: {data.get('label') or '-'}", '',
          f"Podsumowanie: PASS {data['summary']['PASS']}, FAIL {data['summary']['FAIL']}, SKIP {data['summary']['SKIP']}, "
          f"N/A {data['summary']['N/A']}; bledy komend {len(data['errors'])}", '']
    if data['errors']:
        md += ['## Bledy komend', ''] + [f'- {e}' for e in data['errors']] + ['']
    md += ['## Stan postaci (at_obs)', ''] + obs_summary(data.get('obs')) + ['']
    fails = [c for c in data['cases'] if c['status'] == 'FAIL']
    if fails:
        md += ['## FAIL', '']
        for c in fails:
            md.append(f"### {c['key']}: {c.get('name')}")
            md.append(f"oczekiwane `{c.get('expected')}`, jest `{c.get('actual')}`; {c.get('message') or ''}")
            if c.get('log'):
                md += ['```'] + c['log'] + ['```']
            md.append('')
    md += ['## Przypadki', '', '| poziom | id | status | oczekiwane | jest | uwagi |', '|---|---|---|---|---|---|']
    for c in data['cases']:
        def cell(v):
            return str(v if v is not None else '').replace('|', '/').replace('\n', ' ')[:160]
        md.append(f"| {c['tier']} | {c['id']} | {c['status']} | {cell(c.get('expected'))} | {cell(c.get('actual'))} | {cell(c.get('message'))} |")
    md.append('')
    if data['measurements']:
        md += ['## Surowe pomiary (ctx:Measure)', '']
        for tier, ms in data['measurements'].items():
            for mid, lst in (ms or {}).items():
                md.append(f'### {tier}: {mid}')
                md += ['```json', json.dumps(lst, ensure_ascii=False, indent=1)[:6000], '```', '']
    md += ['## Porownanie z poprzednim przebiegiem', '']
    if data.get('previous') is None:
        md.append('(brak poprzedniego raportu)')
    elif not data['diff']:
        md.append(f"bez zmian wzgledem {os.path.basename(data['previous'])}")
    else:
        md += [f"wzgledem {os.path.basename(data['previous'])}:", '', '| przypadek | bylo | jest |', '|---|---|---|']
        md += [f"| {d['key']} | {d['was']} | {d['now']} |" for d in data['diff']]
    md += ['', f"Pliki gry: {data['files_dir']} ({', '.join(data['files'])})", '']
    mpath = os.path.join(out_dir, f'raport_{stamp}.md')
    with open(mpath, 'w', encoding='utf-8') as f:
        f.write('\n'.join(md))
    return mpath, jpath


def parse(argv):
    o = {'safe': False, 'tiers': None, 'filter': None, 'obs': True, 'test_timeout': 1500.0, 'label': '', 'dry': False,
         'out': os.path.join(ROOT, 'tmp', 'live')}
    i = 0
    while i < len(argv):
        a = argv[i]
        val = argv[i + 1] if i + 1 < len(argv) else None
        if a in ('-h', '--help'):
            return None
        if a == '--safe':
            o['safe'] = True
        elif a == '--no-obs':
            o['obs'] = False
        elif a == '--dry-run':
            o['dry'] = True
        elif a in ('--tiers', '--filter', '--test-timeout', '--label', '--out') and val is not None:
            if a == '--tiers':
                o['tiers'] = [t.strip() for t in val.split(',') if t.strip()]
            elif a == '--test-timeout':
                o['test_timeout'] = float(val)
            else:
                o[a[2:].replace('-', '_')] = val
            i += 1
        else:
            raise SystemExit(f'nieznana opcja: {a} (python -I tools/live_suite.py --help)')
        i += 1
    if o['tiers'] is None:
        o['tiers'] = SAFE_TIERS if o['safe'] else []
    bad = [t for t in o['tiers'] if t not in bridge.TIERS or t == 'static']
    if bad:
        raise SystemExit(f'nieznane poziomy: {bad} (dozwolone: state, live, combo; static idzie zawsze)')
    if o['tiers'] and not o['safe']:
        raise SystemExit('poziomy state/live/combo tworza manekiny: wymagaja --safe (tylko po zgodzie autora w czacie)')
    return o


def main(argv):
    try:
        o = parse(argv)
    except SystemExit as e:
        print(e)
        return 3
    if o is None:
        print(__doc__)
        return 0
    tiers = ['static'] + o['tiers']
    if o['dry']:
        print('Plan:', ('at_obs, ' if o['obs'] else '') + ', '.join(f'at_test {t}' for t in tiers), '| SE:', bridge.SE_DIR)
        prev, path = find_previous(o['out'], '')
        print('Ostatni raport:', path or 'brak', (prev or {}).get('summary'))
        return 0
    start = time.time()
    stamp = time.strftime('%Y-%m-%d_%H%M%S')
    os.makedirs(o['out'], exist_ok=True)
    msgs = []

    def log(m):
        print(m)
        msgs.append(m)

    data = {'started': time.strftime('%Y-%m-%d %H:%M:%S'), 'safe': o['safe'], 'tiers': tiers, 'filter': o['filter'], 'label': o['label'],
            'errors': [], 'cases': [], 'measurements': {}, 'reports': {}, 'obs': None, 'log': msgs}
    # 1. most zyje?
    age, info = bridge.alive_info()
    code, r, msg = call('at_bridge', ['status'], 15, False)
    if code != 0:
        log(f'Most nie odpowiada (puls {age if age is None else round(age, 1)} s, on={(info or {}).get("on")}): {msg}')
        log('Autor: wlacz gre, wczytaj save testowy, w konsoli SE !at_bridge on; potem ponow.')
        return 2
    log('Most: ' + output_text(r).strip()[:200])
    # 2. zrzut stanu (tylko odczyt)
    if o['obs']:
        t0 = time.time()
        code, r, msg = call('at_obs', [o['label']] if o['label'] else [], bridge.DEFAULT_TIMEOUT['at_obs'], False)
        if code != 0:
            data['errors'].append(f'at_obs: kod {code} {msg} {output_text(r)[:300]}')
        deadline = time.time() + 10
        while time.time() < deadline and mtime(se(OBS)) < t0 - 1:
            time.sleep(0.5)
        data['obs'] = bridge.read_json(se(OBS)) if mtime(se(OBS)) >= t0 - 1 else None
        for line in obs_summary(data['obs']):
            log('obs ' + line)
    # 3. testy
    for tier in tiers:
        log(f'at_test {tier}' + (f' {o["filter"]}' if o['filter'] and tier != 'static' else '') + ' ...')
        res = run_tier(tier, o['filter'], o['safe'], o['test_timeout'], log)
        if res.get('code'):
            data['errors'].append(f"at_test {tier}: {res.get('error')}")
            if res['code'] == 3:
                break
            continue
        doc = res['report']
        data['reports'][tier] = {k: doc.get(k) for k in ('build', 'timestamp', 'seVersion', 'character', 'classLevel', 'tiers',
                                                         'costPath', 'apPath', 'eventsWork', 'summary', 'diagnostics')}
        data['measurements'][tier] = doc.get('measurements') or {}
        for c in doc.get('results') or []:
            c = dict(c)
            c['key'] = f"{tier}:{c.get('id')}"
            data['cases'].append(c)
        s = doc.get('summary') or {}
        log(f"  {tier}: PASS {s.get('pass')}, FAIL {s.get('fail')}, SKIP {s.get('skip')}, N/A {s.get('na')}")
        # raport czesciowy po kazdym poziomie (test 2026-12-11: przerwany runner nie zostawil raportu)
        if tier != tiers[-1]:
            data['partial'] = f'po poziomie {tier}'
            try:
                finish(o, stamp, start, data, log, quiet=True)
            except Exception as e:   # raport czesciowy nie moze przerwac przebiegu
                log(f'  (raport czesciowy nieudany: {e})')
    data.pop('partial', None)
    return finish(o, stamp, start, data, log)


def finish(o, stamp, start, data, log, quiet=False):
    # 4. pliki, FAIL z logiem, porownanie
    files_dir = os.path.join(o['out'], stamp)
    data['files'] = copy_files(files_dir, start)
    data['files_dir'] = files_dir
    log_text = ''
    try:
        with open(se(LOG), encoding='utf-8', errors='replace') as f:
            log_text = f.read()
    except OSError:
        pass
    for c in data['cases']:
        if c.get('status') == 'FAIL':
            c['log'] = log_lines_for(log_text, str(c.get('id')), FAIL_LOG_LINES)
    data['summary'] = {k: sum(1 for c in data['cases'] if c.get('status') == k) for k in ('PASS', 'FAIL', 'SKIP', 'N/A')}
    prev, prev_path = find_previous(o['out'], os.path.join(o['out'], f'raport_{stamp}.json'))
    data['previous'] = prev_path
    data['diff'] = compare(prev, data['cases'])
    mpath, jpath = write_report(o['out'], stamp, data)
    if quiet:
        log(f'  raport czesciowy: {mpath}')
        return None
    log(f"Raport: {mpath} (+ .json). PASS {data['summary']['PASS']}, FAIL {data['summary']['FAIL']}, SKIP {data['summary']['SKIP']}, "
        f"zmian wzgledem poprzedniego {len(data['diff'])}")
    return 1 if data['summary']['FAIL'] or data['errors'] else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
