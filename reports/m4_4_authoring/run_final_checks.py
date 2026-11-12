"""Record the actual final invocation and stream its stage results to disk."""
from pathlib import Path
import datetime, hashlib, json, subprocess, sys

ROOT=Path(__file__).resolve().parents[2]
assert not sys.argv[1:], 'Fresh final run only; preserve interruption evidence before an explicit resume.'
command=[sys.executable,'tools/run_checks.py']
report=ROOT/'reports/m4_4_checks_execution.json'
log=ROOT/'reports/m4_4_full_checks.log'
record={'command':command,'started_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'status':'RUNNING','content_version':json.loads((ROOT/'game/content/master/manifest.json').read_text())['content_version'],
        'log':str(log.relative_to(ROOT)),
        'source_files_at_start':{str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest()
          for directory in ['game','data','tools'] for p in sorted((ROOT/directory).rglob('*'))
          if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}}
report.write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
with log.open('w') as output:
    with subprocess.Popen(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True) as process:
        for line in process.stdout:
            output.write(line);output.flush();print(line,end='',flush=True)
        code=process.wait()
record.update(exit_code=code,finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),status='PASS' if code==0 else 'FAIL')
report.write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
raise SystemExit(code)
