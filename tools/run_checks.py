#!/usr/bin/env python3
"""Run reproducible M0/M1/M2/M3 checks, preserving output and exact return codes."""
from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
ENGINE = os.environ.get('GODOT_BIN', '/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64')


def run(name, args, timeout=120):
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    try:
        result = subprocess.run(args,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=timeout)
        output, code = result.stdout, result.returncode
    except subprocess.TimeoutExpired as error:
        output = (error.stdout or b'').decode() if isinstance(error.stdout,bytes) else (error.stdout or '')
        output += '\nTIMEOUT\n'
        code = 124
    (ROOT / f'reports/{name}.log').write_text(output)
    passed = code == 0 and 'SCRIPT ERROR' not in output and 'FAIL' not in output
    # Socket/listen errors are editor services blocked by this environment;
    # retain them as warnings, without confusing them with script compilation.
    if name == 'godot_import':
        errors = [line for line in output.splitlines() if line.startswith('ERROR:')]
        passed = code == 0 and 'SCRIPT ERROR' not in output and all('_sock == -1' in line or 'err != OK' in line for line in errors)
    if name in ('m1_tests','ui_tests','m2_tests','m3_tests'):
        passed = passed and ('RESULT PASS' in output)
    item = {'name':name,'command':args,'started_utc':started,'exit_code':code,
            'status':'PASS' if passed else 'FAIL','log':f'reports/{name}.log'}
    print(name, item['status'], f'exit={code}',flush=True)
    return item


def main():
    (ROOT/'reports').mkdir(exist_ok=True)
    commands = [
        ('input_validation_run',[sys.executable,'tools/validate_inputs.py']),
        ('data_sync_check',[sys.executable,'tools/sync_data.py','--check']),
        ('story_validation',[sys.executable,'tools/validate_story.py']),
        ('m3_data_validation',[sys.executable,'tools/validate_m3.py']),
        ('m3_text_binding',[sys.executable,'tools/extract_m3_text.py','--check']),
        ('godot_import',[ENGINE,'--headless','--path','game','--editor','--import']),
        ('m1_tests',[ENGINE,'--headless','--path','game','--script','res://tests/test_runner.gd']),
        ('ui_tests',[ENGINE,'--headless','--path','game','--script','res://tests/ui_runner.gd']),
        ('m2_tests',[ENGINE,'--headless','--path','game','--script','res://tests/m2_runner.gd']),
        ('m3_tests',[ENGINE,'--headless','--path','game','--script','res://tests/m3_runner.gd']),
        ('m3_capture_preparation',[sys.executable,'tools/capture_m3.py','--prepare-only']),
    ]
    results=[]
    for name,args in commands:
        results.append(run(name,args,timeout=3600 if name in ('m2_tests','m3_tests') else (1000 if name == 'm3_capture_preparation' else 600)))
    files={}
    for directory in ('game','data','tools'):
        for path in sorted((ROOT/directory).rglob('*')):
            if path.is_file() and '.godot' not in path.parts and '__pycache__' not in path.parts:
                files[str(path.relative_to(ROOT))]=hashlib.sha256(path.read_bytes()).hexdigest()
    result={'timestamp_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'checks':results,'source_files':files,
            'source_digest':hashlib.sha256(json.dumps(files,sort_keys=True).encode()).hexdigest()}
    (ROOT/'reports/checks.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    return 0 if all(x['status']=='PASS' for x in results) else 1


if __name__ == '__main__':
    raise SystemExit(main())
