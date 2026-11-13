#!/usr/bin/env python3
"""Prepare/capture actual command-driven screens; never fabricate pixels."""
from pathlib import Path
import argparse
import json
import os
import subprocess

ROOT = Path(__file__).resolve().parents[1]
ENGINE = os.environ.get('GODOT_BIN', '/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64')

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--prepare-only', action='store_true')
    args = parser.parse_args()
    targets = [(screen, None) for screen in ['home','actions','training','match','result','members','records','routes']]
    targets += [('event', f'RT{owner}_{mode}') for owner in ['05','14','24'] for mode in ['R','F']]
    evidence = []
    out = ROOT / 'reports/screenshots'
    out.mkdir(exist_ok=True)
    for screen,route in targets:
        command = ([ENGINE, '--headless'] if args.prepare_only else ['xvfb-run','-a',ENGINE,'--display-driver','x11','--audio-driver','Dummy'])
        command += ['--path','game','--resolution','390x844','-s','res://tests/capture_screens.gd','--',f'--screen={screen}']
        if args.prepare_only: command.append('--dry-run')
        if route: command.append(f'--route={route}')
        try:
            result = subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=300)
            output,code = result.stdout,result.returncode
        except subprocess.TimeoutExpired:
            output,code = 'TIMEOUT after 300s',124
        name = screen + ('_' + route if route else '')
        log = f'reports/screenshots/{name}_' + ('preparation' if args.prepare_only else 'render') + '.log'
        (ROOT/log).write_text(output)
        passed = code == 0 and 'CAPTURE PREPARATION PASS' in output and 'SCRIPT ERROR' not in output
        evidence.append({'screen':screen,'route':route,'status':'PASS' if passed else ('BLOCKED' if not args.prepare_only and 'DisplayServer' in output else 'FAIL'),'command':command,'exit_code':code,'log':log})
        print(name,evidence[-1]['status'],flush=True)
        if not args.prepare_only and evidence[-1]['status'] == 'BLOCKED':
            break  # The display is unavailable; do not attempt sandbox workarounds.
    report = {'method':'headless state preparation only; no pixel evidence' if args.prepare_only else 'Xvfb/X11 real rendering','results':evidence,'requested_targets':targets,'commander_m1_home':'reports/screenshots/home_390x844.png (preexisting M1 evidence)'}
    (ROOT / ('reports/capture_preparation.json' if args.prepare_only else 'reports/capture_rendering.json')).write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    return 0 if all(x['status']=='PASS' for x in evidence) else 1

if __name__ == '__main__':
    raise SystemExit(main())
