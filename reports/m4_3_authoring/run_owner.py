"""Run one owner's existing public-command bot with a durable streaming log."""
from pathlib import Path
import datetime,hashlib,json,subprocess,sys
ROOT=Path(__file__).resolve().parents[2]
owner=sys.argv[1]
assert owner in ['C16','C17','C18','C19','C20']
command=['/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64','--headless','--path','game','--script','res://tests/m4_runner.gd','--',owner]
folder=ROOT/f'reports/m4_3_authoring/{owner}';folder.mkdir(exist_ok=True)
record={'command':command,'started_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'source_files':{str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for d in ['game','data','tools'] for p in sorted((ROOT/d).rglob('*')) if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}}
(folder/'execution.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
output=[]
with (folder/'run.log').open('w') as log:
 with subprocess.Popen(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True) as proc:
  for line in proc.stdout:
   output.append(line);log.write(line);log.flush();print(line,end='',flush=True)
  code=proc.wait()
record.update(exit_code=code,finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),status='PASS' if code==0 and any('M4 RESULT PASS' in s for s in output) and not any('SCRIPT ERROR' in s for s in output) else 'FAIL')
(folder/'execution.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
raise SystemExit(code if record['status']=='PASS' else 1)
