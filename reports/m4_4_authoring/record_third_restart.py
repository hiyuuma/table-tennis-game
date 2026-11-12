"""Preserve the actual completed M4 work before adding partial-stage recovery."""
from pathlib import Path
import datetime, hashlib, json, shutil

ROOT = Path(__file__).resolve().parents[2]
def read(name): return json.loads((ROOT/name).read_text())
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

folder = ROOT/'reports/m4_4_checks_restart_3'
(folder/'before').mkdir(parents=True, exist_ok=False)
checkpoint = read('reports/checks_in_progress.json')
execution = read('reports/m4_4_final_resume_execution.json')
current = {str(p.relative_to(ROOT)):sha(p) for directory in ['game','data','tools']
           for p in sorted((ROOT/directory).rglob('*'))
           if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}
assert current == checkpoint['source_files'] == execution['source_files_at_start']
assert len(checkpoint['checks']) == 11 and all(x['status']=='PASS' for x in checkpoint['checks'])
version = read('game/content/master/manifest.json')['content_version']
independent = read('reports/m4_independent_paths.json')
assert independent['content_version'] == version and independent['status']=='PASS'
assert len(independent['paths']) == 17 and all(x['status']=='PASS' for x in independent['paths'])
expected = {f'C{i:02}:{mode}' for i in range(15,24) for mode in ['romance','friendship']}
completed = {x['owner_id']+':'+x['mode'] for x in independent['paths']}
assert expected-completed == {'C23:friendship'}
paths = ['reports/checks_in_progress.json','reports/m4_4_final_resume_execution.json',
         'reports/m4_4_final_resume.log','reports/m4_independent_paths.json','tools/run_checks.py']
paths += [x['log'] for x in checkpoint['checks']]
paths += [x['evidence'] for x in independent['paths']]
routes = []
calendar_hashes = {}
runtime_hashes = {('res://'+name.removeprefix('game/')):digest for name,digest in current.items()
                  if name=='game/project.godot' or name.startswith(('game/src/','game/tests/','game/scenes/'))}
for p in sorted((ROOT/'reports/m4_resume').glob('route_RT*.json')):
    d=json.loads(p.read_text())
    if d.get('content_version') != version: continue
    assert d['runtime_source_hashes']==runtime_hashes
    assert len(d['paths'])==1 and d['paths'][0]['status']=='PASS'
    assert len(d['saves'])==4 and all(x['status']=='PASS' for x in d['saves'])
    item=d['paths'][0];routes.append(item['route_id']);paths.append(str(p.relative_to(ROOT)))
    evidence=ROOT/item['evidence'];old=ROOT/'reports/m4_4_timeout_change/before'/item['evidence']
    assert evidence.read_bytes()==old.read_bytes()
    calendar_hashes[item['evidence']]=sha(evidence)
assert len(routes)==42
snapshots={}
for name in paths:
    destination=folder/'before'/name;destination.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(ROOT/name,destination);snapshots[str(destination.relative_to(ROOT))]=sha(destination)
now=datetime.datetime.now(datetime.timezone.utc).isoformat()
proof={'observed_utc':now,'status':'SOURCE_MATCH_CONFIRMED','content_version':version,
       'reason':'User confirmed a third runtime restart; no test process remains; no exit code was reported.',
       'source_files':current,'source_digest':checkpoint['source_digest'],
       'preserved_stages':[x['name'] for x in checkpoint['checks']],
       'preserved_route_ids':routes,'completed_independent_paths':sorted(completed),
       'remaining_independent_paths':sorted(expected-completed),'snapshots':snapshots,
       'unchanged_full_calendar_transcripts':calendar_hashes}
(folder/'restart.json').write_text(json.dumps(proof,ensure_ascii=False,indent=2)+'\n')
execution.update(status='INTERRUPTED',exit_code=None,interruption_observed_utc=now,
                 interruption_evidence='reports/m4_4_checks_restart_3/restart.json')
(ROOT/'reports/m4_4_final_resume_execution.json').write_text(json.dumps(execution,ensure_ascii=False,indent=2)+'\n')
print('Preserved: 11 stages, 42 completed route checkpoints, 17 independent years. Remaining: C23 friendship and conditions.')
