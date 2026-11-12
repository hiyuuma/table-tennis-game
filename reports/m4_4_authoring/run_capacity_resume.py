"""Resume all checks with the verified M4 wall-time capacity adjustment."""
from pathlib import Path
import datetime, hashlib, json, subprocess, sys

ROOT = Path(__file__).resolve().parents[2]
proof = json.loads((ROOT / 'reports/m4_4_timeout_change/compatibility.json').read_text())
current = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
           for directory in ['game', 'data', 'tools'] for p in sorted((ROOT / directory).rglob('*'))
           if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}
assert current == proof['after_source_files'] and proof['status'] == 'PASS'
command = [sys.executable, 'tools/run_checks.py', '--resume-after-timeout-change']
report = ROOT / 'reports/m4_4_capacity_resume_execution.json'
log = ROOT / 'reports/m4_4_capacity_resume.log'
assert not report.exists(), 'Preserve an interruption before another execution.'
record = {'command': command, 'started_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
          'status': 'RUNNING', 'content_version': proof['content_version'],
          'log': str(log.relative_to(ROOT)), 'source_files_at_start': current,
          'compatibility_evidence': 'reports/m4_4_timeout_change/compatibility.json'}
report.write_text(json.dumps(record, ensure_ascii=False, indent=2) + '\n')
with log.open('w') as output:
    with subprocess.Popen(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) as process:
        for line in process.stdout:
            output.write(line); output.flush(); print(line, end='', flush=True)
        code = process.wait()
record.update(exit_code=code, finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(), status='PASS' if code == 0 else 'FAIL')
report.write_text(json.dumps(record, ensure_ascii=False, indent=2) + '\n')
raise SystemExit(code)
