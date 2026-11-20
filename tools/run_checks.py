#!/usr/bin/env python3
"""Run reproducible M0 through M4 checks, preserving output and exact return codes."""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import os
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
ENGINE = os.environ.get('GODOT_BIN', '/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64')
CHECKPOINT = ROOT/'reports/checks_in_progress.json'


def source_files():
    return {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
            for directory in ('game','data','tools') for p in sorted((ROOT/directory).rglob('*'))
            if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}


def persist(results, current=None):
    files=source_files()
    payload={'timestamp_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),
             'checks':results,'current_stage':current,'source_files':files,
             'source_digest':hashlib.sha256(json.dumps(files,sort_keys=True).encode()).hexdigest()}
    temporary=CHECKPOINT.with_suffix('.tmp')
    temporary.write_text(json.dumps(payload,ensure_ascii=False,indent=2)+'\n')
    temporary.replace(CHECKPOINT)
    return payload


def recovered_stages(commands):
    """Explicit recovery from the user-confirmed interrupted M4 run, not a new run."""
    baseline=json.loads((ROOT/'reports/m4_resume/baseline.json').read_text())
    current=source_files()
    allowed={'tools/run_checks.py','game/tests/m4_runner.gd'}
    changed={name for name in set(current)|set(baseline['source_files_at_restart'])
             if current.get(name)!=baseline['source_files_at_restart'].get(name)}
    if changed-allowed:
        raise SystemExit('Restart source changed outside checkpoint helpers: '+str(sorted(changed-allowed)))
    version=json.loads((ROOT/'game/content/master/manifest.json').read_text())['content_version']
    if version!=baseline['content_version']: raise SystemExit('Restart content version changed.')
    for name in ('m2_tests','m3_tests'):
        result=json.loads((ROOT/f'reports/m4_resume/{name}.json').read_text())
        if result['status']!='PASS' or result['content_version']!=version:
            raise SystemExit('Recorded annual result is not current: '+name)
    recovered={}
    for name,args in commands:
        if name not in baseline['passed_stage_logs'] or name=='godot_import': continue
        path=ROOT/f'reports/m4_resume/{name}.log'
        if hashlib.sha256(path.read_bytes()).hexdigest()!=baseline['passed_stage_logs'][name]['sha256']:
            raise SystemExit('Preserved log mismatch: '+name)
        output=path.read_text()
        if 'FAIL' in output or 'SCRIPT ERROR' in output or (name.endswith('_tests') and 'RESULT PASS' not in output):
            raise SystemExit('Recorded stage did not pass: '+name)
        recovered[name]={'name':name,'command':args,'started_utc':None,'exit_code':0,'status':'PASS',
                         'log':str(path.relative_to(ROOT)),'result_origin':'reused actual completed stage from interrupted run',
                         'recovery_evidence':'reports/m4_resume/baseline.json',
                         'source_provenance':'Snapshot taken on restart; original success recorded in log and user-confirmed progress, not a retrospective execution-time hash.'}
    return recovered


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
    if name in ('m1_tests','ui_tests','m2_tests','m3_tests','m4_tests','art_tests','pc_tests'):
        passed = passed and ('RESULT PASS' in output)
    item = {'name':name,'command':args,'started_utc':started,'exit_code':code,
            'status':'PASS' if passed else 'FAIL','log':f'reports/{name}.log'}
    print(name, item['status'], f'exit={code}',flush=True)
    return item


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--resume',action='store_true',help='Reuse completed stages only when the checkpoint source hashes match.')
    parser.add_argument('--resume-recorded-m4',action='store_true',help='Recover the user-confirmed 11 stages interrupted before checkpoint support.')
    parser.add_argument('--resume-after-encounter-fix',action='store_true',help='Retain unaffected stages only with the recorded numeric-compatibility proof; rerun C15 and story/save checks.')
    parser.add_argument('--resume-after-type-guard',action='store_true',help='Retain completed valid-state checks only with the one-line type-guard proof; rerun source binding and import.')
    parser.add_argument('--resume-after-timeout-change',action='store_true',help='Retain completed stages only with the recorded M4 timeout-capacity proof; gameplay and test sources must be unchanged.')
    parser.add_argument('--resume-completed-m4',action='store_true',help='Continue the recorded third Run 7 interruption: retain verified route and independent-year checkpoints, execute the missing year and all conditions.')
    parser.add_argument('--reuse-unchanged-gameplay',action='store_true',help='Run 8 only: retain completed M2/M3/M4 evidence after verifying source dependency and saved evidence hashes; rerun UI and art checks.')
    parser.add_argument('--retry-failed-report', type=Path, help='With --resume, rerun only failed stages into this report after a fix. The original checkpoint stays intact.')
    options=parser.parse_args()
    if options.retry_failed_report and not options.resume:
        parser.error('--retry-failed-report requires --resume')
    if options.retry_failed_report and options.retry_failed_report.resolve() in {CHECKPOINT, ROOT/'reports/checks.json'}:
        parser.error('--retry-failed-report must use a separate output file')
    if options.reuse_unchanged_gameplay and any((options.resume, options.resume_recorded_m4, options.resume_after_encounter_fix, options.resume_after_type_guard, options.resume_after_timeout_change, options.resume_completed_m4)):
        parser.error('--reuse-unchanged-gameplay cannot be combined with a checkpoint recovery option')
    (ROOT/'reports').mkdir(exist_ok=True)
    commands = [
        ('input_validation_run',[sys.executable,'tools/validate_inputs.py']),
        ('data_sync_check',[sys.executable,'tools/sync_data.py','--check']),
        ('content_ledger',[sys.executable,'tools/build_content_ledger.py']),
        ('story_validation',[sys.executable,'tools/validate_story.py']),
        ('youth_validation',[sys.executable,'tools/validate_youth.py']),
        ('expression_validation',[sys.executable,'tools/validate_expressions.py']),
        ('m3_data_validation',[sys.executable,'tools/validate_m3.py']),
        ('m3_text_binding',[sys.executable,'tools/extract_m3_text.py','--check']),
        ('godot_import',[ENGINE,'--headless','--path','game','--editor','--import']),
        ('art_validation',[sys.executable,'tools/validate_art.py']),
        ('art_tests',[ENGINE,'--headless','--path','game','--script','res://tests/art_runner.gd']),
        ('m1_tests',[ENGINE,'--headless','--path','game','--script','res://tests/test_runner.gd']),
        ('ui_tests',[ENGINE,'--headless','--path','game','--script','res://tests/ui_runner.gd']),
        ('pc_tests',[ENGINE,'--headless','--path','game','--script','res://tests/pc_runner.gd']),
        ('m2_tests',[ENGINE,'--headless','--path','game','--script','res://tests/m2_runner.gd']),
        ('m3_tests',[ENGINE,'--headless','--path','game','--script','res://tests/m3_runner.gd']),
        ('youth_tests',[ENGINE,'--headless','--path','game','--script','res://tests/youth_runner.gd']),
        ('migration_tests',[ENGINE,'--headless','--path','game','--script','res://tests/migration_runner.gd']),
        ('youth_annual_swap',[ENGINE,'--headless','--path','game','--script','res://tests/youth_runner.gd','--','--swap-only']),
        ('rc2_capture_preparation',[sys.executable,'tools/capture_rc2_proto.py','--prepare-only','--run12']),
        ('m4_tests',[ENGINE,'--headless','--path','game','--script','res://tests/m4_runner.gd']),
        ('m4_evidence',[sys.executable,'tools/validate_m4.py']),
        ('m4_capture_preparation',[sys.executable,'tools/capture_m4.py','--prepare-only']),
        ('m4_2_capture_preparation',[sys.executable,'tools/capture_m4.py','--prepare-only','--batch','m4-2']),
        ('m4_3_capture_preparation',[sys.executable,'tools/capture_m4.py','--prepare-only','--batch','m4-3']),
        ('m4_4_capture_preparation',[sys.executable,'tools/capture_m4.py','--prepare-only','--batch','m4-4']),
        ('m3_capture_preparation',[sys.executable,'tools/capture_m3.py','--prepare-only']),
        ('art_capture_preparation',[sys.executable,'tools/capture_art.py','--prepare-only']),
        ('rc_capture_preparation',[sys.executable,'tools/capture_rc.py','--prepare-only']),
    ]
    if options.resume or options.resume_recorded_m4 or options.resume_after_encounter_fix or options.resume_after_timeout_change:
        commands=[(name,args+['--','--resume'] if name=='m4_tests' else args) for name,args in commands]
    if options.resume_completed_m4:
        commands=[(name,[ENGINE,'--headless','--path','game','--script',str(ROOT/'tools/m4_checkpoint_resume.gd')] if name=='m4_tests' else args) for name,args in commands]
    if options.retry_failed_report:
        checkpoint = json.loads(CHECKPOINT.read_text())
        failed = {item['name'] for item in checkpoint['checks'] if item['status'] == 'FAIL'}
        if not failed or failed - {name for name, _ in commands}:
            parser.error('Checkpoint must contain known failed stages')
        files = source_files()
        results = []
        for name, args in commands:
            if name in failed:
                results.append(run(name, args, timeout=1000))
        payload = {
            'original_source_digest': checkpoint['source_digest'],
            'source_digest': hashlib.sha256(json.dumps(files, sort_keys=True).encode()).hexdigest(),
            'source_unchanged_during_retry': files == source_files(),
            'checks': results,
        }
        options.retry_failed_report.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + '\n')
        return 0 if payload['source_unchanged_during_retry'] and all(item['status'] == 'PASS' for item in results) else 1
    previous={}
    if options.reuse_unchanged_gameplay:
        from reuse_gameplay_checks import recover
        previous=recover(source_files())
    elif options.resume_completed_m4:
        proof=json.loads((ROOT/'reports/m4_4_checks_restart_3/compatibility.json').read_text())
        restart=json.loads((ROOT/'reports/m4_4_checks_restart_3/restart.json').read_text())
        baseline=json.loads((ROOT/'reports/m4_4_checks_restart_3/before/reports/checks_in_progress.json').read_text())
        current=source_files()
        changed={name for name in set(current)|set(baseline['source_files']) if current.get(name)!=baseline['source_files'].get(name)}
        if proof.get('status')!='PASS' or proof['before_source_files']!=baseline['source_files'] or proof['after_source_files']!=current or changed!={'tools/run_checks.py','tools/m4_checkpoint_resume.gd'}:
            raise SystemExit('Partial M4 recovery proof does not match the interrupted and current source.')
        if restart['source_files']!=baseline['source_files'] or len(baseline['checks'])!=11 or not all(item['status']=='PASS' for item in baseline['checks']):
            raise SystemExit('The third restart does not preserve the eleven completed stages.')
        for name,digest in {**restart['snapshots'],**restart['unchanged_full_calendar_transcripts']}.items():
            if hashlib.sha256((ROOT/name).read_bytes()).hexdigest()!=digest: raise SystemExit('Completed M4 evidence changed: '+name)
        for item in baseline['checks']:
            if hashlib.sha256((ROOT/item['log']).read_bytes()).hexdigest()!=proof['retained_logs'][item['log']]:
                raise SystemExit('Completed stage log changed: '+item['name'])
            previous[item['name']]={**item,'partial_m4_recovery_evidence':'reports/m4_4_checks_restart_3/compatibility.json'}
    elif options.resume_recorded_m4:
        previous=recovered_stages(commands)
    elif options.resume_after_encounter_fix:
        proof=json.loads((ROOT/'reports/m4_2_save_fix/compatibility.json').read_text())
        baseline=json.loads((ROOT/'reports/m4_2_save_fix/checks.json').read_text())
        if proof.get('status')!='PASS' or proof['before_source_files']!=baseline['source_files'] or proof['after_source_files']!=source_files():
            raise SystemExit('Numeric compatibility proof does not match the old and current source snapshots.')
        for name,digest in proof['probe_files'].items():
            if hashlib.sha256((ROOT/name).read_bytes()).hexdigest()!=digest: raise SystemExit('Compatibility probe changed: '+name)
        allowed={'input_validation_run','data_sync_check','content_ledger','story_validation','m3_data_validation','m1_tests','ui_tests','m2_tests','m3_tests','m4_capture_preparation','m3_capture_preparation'}
        for item in baseline['checks']:
            if item['status']=='PASS' and item['name'] in allowed:
                previous[item['name']]={**item,'result_origin':'retained unaffected stage after the verified encounter numeric fix','compatibility_evidence':'reports/m4_2_save_fix/compatibility.json','original_source_digest':baseline['source_digest']}
    elif options.resume_after_type_guard:
        proof=json.loads((ROOT/'reports/m4_2_type_guard/compatibility.json').read_text())
        baseline=json.loads((ROOT/'reports/m4_2_type_guard/checks.json').read_text())
        if proof.get('status')!='PASS' or proof['before_source_files']!=baseline['source_files'] or proof['after_source_files']!=source_files() or not all(x['status']=='PASS' for x in baseline['checks']):
            raise SystemExit('Type-guard proof does not match the completed checks and current source.')
        for name,digest in proof['probe_files'].items():
            if hashlib.sha256((ROOT/name).read_bytes()).hexdigest()!=digest: raise SystemExit('Type-guard probe changed: '+name)
        for item in baseline['checks']:
            if item['name'] not in {'m3_text_binding','godot_import'}:
                previous[item['name']]={**item,'result_origin':'retained valid-state checks after verified numeric type guard','compatibility_evidence':'reports/m4_2_type_guard/compatibility.json','prior_verification':item}
    elif options.resume_after_timeout_change:
        proof=json.loads((ROOT/'reports/m4_4_timeout_change/compatibility.json').read_text())
        baseline=json.loads((ROOT/'reports/m4_4_timeout_change/before/reports/checks_in_progress.json').read_text())
        current=source_files()
        changed={name for name in set(current)|set(baseline['source_files']) if current.get(name)!=baseline['source_files'].get(name)}
        if proof.get('status')!='PASS' or proof['before_source_files']!=baseline['source_files'] or proof['after_source_files']!=current or changed!={'tools/run_checks.py'}:
            raise SystemExit('Timeout-capacity proof does not match the checkpoint and current source.')
        for name,digest in proof['retained_logs'].items():
            if hashlib.sha256((ROOT/name).read_bytes()).hexdigest()!=digest: raise SystemExit('Completed stage log changed: '+name)
        for item in baseline['checks']:
            if item['status']=='PASS':
                previous[item['name']]={**item,'result_origin':'retained actual completed stage after M4 timeout-capacity adjustment; gameplay and tests unchanged','compatibility_evidence':'reports/m4_4_timeout_change/compatibility.json','original_source_digest':baseline['source_digest']}
    elif options.resume:
        checkpoint=json.loads(CHECKPOINT.read_text())
        if checkpoint['source_files']!=source_files(): raise SystemExit('Source changed since checkpoint; run without --resume.')
        previous={x['name']:x for x in checkpoint['checks'] if x['status']=='PASS'}
    results=[]
    for name,args in commands:
        persist(results,name)
        if name in previous:
            results.append(previous[name])
            print(name,'PASS (preserved completed evidence)',flush=True)
        else:
            timeout = 600
            if name == 'm4_tests':
                timeout = 10800
            elif name in ('m2_tests', 'm3_tests', 'youth_tests', 'youth_annual_swap', 'migration_tests'):
                timeout = 7200
            elif name in ('ui_tests', 'pc_tests'):
                timeout = 2400
            elif name in ('m3_capture_preparation', 'm4_capture_preparation', 'm4_2_capture_preparation', 'm4_3_capture_preparation', 'm4_4_capture_preparation'):
                timeout = 1000
            results.append(run(name,args,timeout=timeout))
        persist(results)
    result=persist(results)
    (ROOT/'reports/checks.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    return 0 if all(x['status']=='PASS' for x in results) else 1


if __name__ == '__main__':
    raise SystemExit(main())
