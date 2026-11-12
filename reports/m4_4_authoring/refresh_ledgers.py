"""Rebuild evidence ledgers after the final annual reports have been completed."""
from pathlib import Path
import datetime, hashlib, json, shutil, subprocess, sys

ROOT = Path(__file__).resolve().parents[2]
checks = json.loads((ROOT / 'reports/checks.json').read_text())
final = json.loads((ROOT / 'reports/m4_4_all_48_routes.json').read_text())
version = json.loads((ROOT / 'game/content/master/manifest.json').read_text())['content_version']
assert len(checks['checks']) == 18 and all(x['status'] == 'PASS' for x in checks['checks'])
assert final['status'] == 'PASS' and final['content_version'] == version
folder = ROOT / 'reports/m4_4_final_ledger'
(folder / 'before').mkdir(parents=True, exist_ok=False)
names = ['content_ledger.json', 'ending_ledger.json', 'm3_system_ledger.json', 'story_validation.json']
before = {}
for name in names:
    source = ROOT / 'reports' / name
    shutil.copy2(source, folder / 'before' / name)
    before[name] = hashlib.sha256(source.read_bytes()).hexdigest()
results = []
for name in ['build_content_ledger', 'validate_story']:
    command = [sys.executable, f'tools/{name}.py']
    run = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    (folder / f'{name}.log').write_text(run.stdout)
    results.append({'command': command, 'exit_code': run.returncode, 'log': f'reports/m4_4_final_ledger/{name}.log'})
    print(run.stdout, end='')
    if run.returncode:
        raise SystemExit(run.returncode)
system = json.loads((ROOT / 'reports/m3_system_ledger.json').read_text())
assert system['content_version'] == version and system['status'] == 'PASS'
report = {'timestamp_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'status': 'PASS',
          'content_version': version, 'commands': results, 'before_sha256': before,
          'after_sha256': {name: hashlib.sha256((ROOT / 'reports' / name).read_bytes()).hexdigest() for name in names},
          'scope': 'Refresh report-only ledgers from the completed final-content annual evidence; no gameplay or test source change.'}
(folder / 'refresh.json').write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
