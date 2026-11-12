"""Resume the interrupted Run 7 without overwriting its execution evidence."""
from pathlib import Path
import datetime, hashlib, json, subprocess, sys

ROOT = Path(__file__).resolve().parents[2]
proof = json.loads((ROOT / 'reports/m4_4_checks_restart/restart.json').read_text())
current = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
           for directory in ['game', 'data', 'tools'] for p in sorted((ROOT / directory).rglob('*'))
           if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}
assert current == proof['source_files']
command = [sys.executable, 'tools/run_checks.py', '--resume']
report = ROOT / 'reports/m4_4_resume_checks_execution.json'
log = ROOT / 'reports/m4_4_resume_checks.log'
assert not report.exists(), 'Preserve a second interruption before launching another resume.'
record = {'command': command, 'started_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
          'status': 'RUNNING', 'content_version': proof['content_version'],
          'log': str(log.relative_to(ROOT)), 'source_files_at_start': current,
          'preserved_stages': proof['completed_stages'],
          'restart_evidence': 'reports/m4_4_checks_restart/restart.json'}
report.write_text(json.dumps(record, ensure_ascii=False, indent=2) + '\n')
with log.open('w') as output:
    with subprocess.Popen(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) as process:
        for line in process.stdout:
            output.write(line); output.flush(); print(line, end='', flush=True)
        code = process.wait()
record.update(exit_code=code, finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(), status='PASS' if code == 0 else 'FAIL')
report.write_text(json.dumps(record, ensure_ascii=False, indent=2) + '\n')
raise SystemExit(code)
