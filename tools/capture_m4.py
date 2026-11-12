#!/usr/bin/env python3
"""Prepare each M4 final chapter from its recorded calendar; real capture is opt-in."""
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
    parser.add_argument('--batch', choices=['m4-1','m4-2','m4-3','m4-4'], default='m4-1')
    args = parser.parse_args()
    command = [ENGINE, '--headless'] if args.prepare_only else ['xvfb-run','-a',ENGINE,'--display-driver','x11','--audio-driver','Dummy']
    command += ['--path','game','--script','res://tests/capture_m4.gd','--']
    command.append('--batch='+args.batch)
    if args.prepare_only:
        command.append('--prepare-only')
    result = subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=1800)
    label = 'preparation' if args.prepare_only else 'rendering'
    prefix = {'m4-1':'m4', 'm4-2':'m4_2', 'm4-3':'m4_3', 'm4-4':'m4_4'}[args.batch]
    log = ROOT / f'reports/capture_{prefix}_{label}.log'
    log.write_text(result.stdout)
    passed = result.returncode == 0 and 'M4 CAPTURE RESULT PASS' in result.stdout and 'SCRIPT ERROR' not in result.stdout
    report = ROOT / f'reports/capture_{prefix}_{label}.json'
    data = json.loads(report.read_text()) if passed else {'status':'FAIL','scope':label}
    data.update(command=command,exit_code=result.returncode,log=str(log.relative_to(ROOT)))
    report.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
    print('M4 CAPTURE', 'PASS' if passed else 'FAIL', label, flush=True)
    return 0 if passed else 1

if __name__ == '__main__':
    raise SystemExit(main())
