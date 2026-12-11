"""Most plikowy agent -> gra (build 0, docs/projekt_most.md). Strona agenta.

Uzycie:
  python -I tools/bridge.py status                       czy gra odpowiada (puls + at_bridge status)
  python -I tools/bridge.py send <komenda> [arg ...] [--timeout S] [--safe] [--json]
  (pelny przebieg testow na wlaczonej grze: python -I tools/live_suite.py, docs/projekt_most.md)

Pliki w %LocalAppData%\\Larian Studios\\Baldur's Gate 3\\Script Extender\\:
  AT_Cmd.json (pisze agent), AT_CmdResult.json, AT_CmdDone.json, AT_BridgeAlive.json (pisze mod).
Kod wyjscia: 0 ok, 1 blad / odrzucona, 2 brak odpowiedzi (limit czasu), 3 odmowa po stronie agenta.

Warunek autora (CLAUDE.md, Workflow): komendy, ktore tworza wrogow w swiecie (at_spawn bez "clear", at_test z manekinami:
bez argumentow = static+state, a takze state/live/combo/all), wymagaja --safe. --safe wolno dodac tylko wtedy,
gdy autor w czacie potwierdzil, ze stoi w bezpiecznym miejscu na save'ie testowym.
at_obs (zrzut stanu, tylko odczyt) i at_test static nie wymagaja --safe.
"""
import json
import os
import sys
import time
import uuid

SE_DIR = os.path.join(os.environ.get('LOCALAPPDATA', ''), 'Larian Studios', "Baldur's Gate 3", 'Script Extender')
CMD = os.path.join(SE_DIR, 'AT_Cmd.json')
RESULT = os.path.join(SE_DIR, 'AT_CmdResult.json')
ALIVE = os.path.join(SE_DIR, 'AT_BridgeAlive.json')
ALIVE_FRESH_S = 15          # puls co ok. 5 s
DEFAULT_TIMEOUT = {'at_test': 330, 'at_shield': 30, 'at_spawn': 20, 'at_obs': 20}
TIER_WITH_DUMMIES = {'state', 'live', 'combo', 'all'}
TIERS = TIER_WITH_DUMMIES | {'static'}


def read_json(path):
    try:
        with open(path, encoding='utf-8', errors='replace') as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def needs_safe(cmd, args):
    if cmd == 'at_spawn':
        return not (args and args[0] == 'clear')
    if cmd == 'at_force':
        return args[:1] == ['oa']   # rusza manekinem w swiecie; miss tylko nakladamy status na postac
    if cmd == 'at_test':
        tiers = [a for a in args if a in TIERS]
        return not tiers or any(t in TIER_WITH_DUMMIES for t in tiers)
    return False


def local_refusal(cmd, args, safe):
    if cmd == 'at_sync' and 'apply' in args:
        return 'at_sync apply przez most zabronione (decyzja 3: usuwanie tylko recznie)'
    if cmd == 'at_bridge' and args[:1] != ['status']:
        return 'at_bridge przez most tylko "status" (on/off wlacza autor w konsoli)'
    if needs_safe(cmd, args) and not safe:
        return ('komenda tworzy wrogow/manekiny w swiecie: wymaga --safe (tylko po potwierdzeniu autora w czacie, '
                'ze stoi w bezpiecznym miejscu na save\'ie testowym)')
    return None


def alive_info():
    if not os.path.isfile(ALIVE):
        return None, None
    age = time.time() - os.path.getmtime(ALIVE)
    return age, read_json(ALIVE)


def send_wait(cmd, args, timeout, safe):
    """Wyslij komende i czekaj na wynik. Zwraca (kod, wynik|None, komunikat): kod jak send (0/1/2/3).
    Uzywa tools/live_suite.py; te same odmowy po stronie agenta co send."""
    why = local_refusal(cmd, args, safe)
    if why:
        return 3, None, 'ODMOWA (agent): ' + why
    age, info = alive_info()
    note = ''
    if age is None or age > ALIVE_FRESH_S or not (info or {}).get('on'):
        note = (f'UWAGA: brak swiezego pulsu mostu (wiek {age if age is None else round(age, 1)} s, on={(info or {}).get("on")}). '
                'Gra wylaczona, save niewczytany albo most wylaczony (!at_bridge on). Wysylam mimo to.')
    cid = time.strftime('%Y%m%d-%H%M%S') + '-' + uuid.uuid4().hex[:8]
    doc = {'id': cid, 'cmd': cmd, 'args': args, 'sent': time.strftime('%Y-%m-%d %H:%M:%S')}
    os.makedirs(SE_DIR, exist_ok=True)
    tmp = CMD + '.tmp'
    with open(tmp, 'w', encoding='utf-8') as f:
        json.dump(doc, f)
    os.replace(tmp, CMD)    # zapis atomowy: mod nigdy nie czyta polowy pliku
    deadline = time.time() + timeout
    while time.time() < deadline:
        r = read_json(RESULT)
        if r and r.get('id') == cid:
            return (0 if r.get('status') == 'ok' else 1), r, note
        time.sleep(0.5)
    return 2, None, (note + ' ' if note else '') + f'BRAK ODPOWIEDZI po {timeout} s (id {cid}, {cmd} {" ".join(args)}).'


def send(cmd, args, timeout, safe, as_json):
    code, r, msg = send_wait(cmd, args, timeout, safe)
    if msg:
        print(msg)
    if r is None:
        return code
    return report(r, as_json)


def report(r, as_json):
    if as_json:
        print(json.dumps(r, ensure_ascii=False, indent=1))
    else:
        dur = None
        if isinstance(r.get('t_start'), (int, float)) and isinstance(r.get('t_end'), (int, float)):
            dur = round((r['t_end'] - r['t_start']) / 1000.0, 1)
        print(f'{r.get("status", "?").upper()}  {r.get("cmd")} {" ".join(r.get("args") or [])}  id {r.get("id")}'
              f'  czas {dur} s  build {r.get("build")}' + ('  (limit czasu w grze)' if r.get('timedOut') else ''))
        if r.get('error'):
            print('blad:', r['error'])
        out = r.get('output') or []
        print(f'--- wyjscie ({len(out)} linii) ---')
        for line in out:
            print(line)
        if r.get('files'):
            print('--- pliki:', ', '.join(r['files']))
    return 0 if r.get('status') == 'ok' else 1


def status():
    age, info = alive_info()
    if age is None:
        print('Brak AT_BridgeAlive.json: most nigdy nie byl wlaczony na tym komputerze albo build bez mostu.')
        return 2
    print(f'Puls: {round(age, 1)} s temu, {json.dumps(info, ensure_ascii=False)}')
    if age > ALIVE_FRESH_S or not (info or {}).get('on'):
        print('Most nie odpowiada (gra wylaczona, save niewczytany albo most wylaczony).')
        return 2
    return send('at_bridge', ['status'], 15, False, False)


def main(argv):
    if not argv or argv[0] in ('-h', '--help'):
        print(__doc__)
        return 0
    if argv[0] == 'status':
        return status()
    if argv[0] != 'send' or len(argv) < 2:
        print(__doc__)
        return 3
    rest, timeout, safe, as_json, args = argv[2:], None, False, False, []
    i = 0
    while i < len(rest):
        a = rest[i]
        if a == '--timeout' and i + 1 < len(rest):
            timeout = float(rest[i + 1])
            i += 2
            continue
        if a == '--safe':
            safe = True
        elif a == '--json':
            as_json = True
        else:
            args.append(a)
        i += 1
    cmd = argv[1]
    if timeout is None:
        timeout = DEFAULT_TIMEOUT.get(cmd, 20)
    return send(cmd, args, timeout, safe, as_json)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
