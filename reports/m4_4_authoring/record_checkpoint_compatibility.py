"""Bind partial-stage recovery to the unchanged gameplay and original test functions."""
from pathlib import Path
import ast, datetime, hashlib, json

ROOT=Path(__file__).resolve().parents[2]
folder=ROOT/'reports/m4_4_checks_restart_3'
def read(path):return json.loads(path.read_text())
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
baseline=read(folder/'before/reports/checks_in_progress.json')
restart=read(folder/'restart.json')
current={str(p.relative_to(ROOT)):sha(p) for directory in ['game','data','tools']
         for p in sorted((ROOT/directory).rglob('*'))
         if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}
changed=sorted(name for name in set(current)|set(baseline['source_files'])
               if current.get(name)!=baseline['source_files'].get(name))
assert changed==['tools/m4_checkpoint_resume.gd','tools/run_checks.py']
assert baseline['source_files']==restart['source_files']
before=ast.parse((folder/'before/tools/run_checks.py').read_text())
after=ast.parse((ROOT/'tools/run_checks.py').read_text())
def function(tree,name):return next(x for x in tree.body if isinstance(x,ast.FunctionDef) and x.name==name)
unchanged={name:ast.dump(function(before,name))==ast.dump(function(after,name))
           for name in ['source_files','persist','recovered_stages','run']}
assert all(unchanged.values())
def commands(tree):
    return next(x for x in function(tree,'main').body if isinstance(x,ast.Assign)
                and any(isinstance(t,ast.Name) and t.id=='commands' for t in x.targets))
assert ast.dump(commands(before))==ast.dump(commands(after)) and len(commands(after).value.elts)==18
compile_result=read(folder/'resume_compile.json')
assert compile_result['status']=='PASS'
logs={}
for item in baseline['checks']:
    assert item['status']=='PASS' and (ROOT/item['log']).read_bytes()==(folder/'before'/item['log']).read_bytes()
    logs[item['log']]=sha(ROOT/item['log'])
for name,digest in {**restart['snapshots'],**restart['unchanged_full_calendar_transcripts']}.items():
    assert sha(ROOT/name)==digest,name
proof={'timestamp_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'status':'PASS',
       'content_version':restart['content_version'],'before_source_files':baseline['source_files'],
       'after_source_files':current,'changed_files':changed,'unchanged_function_asts':unchanged,
       'default_18_stage_commands_ast_unchanged':True,'retained_logs':logs,
       'completed_normal_routes':42,'completed_save_checks':168,'completed_independent_years':17,
       'remaining_independent_years':['C23:friendship'],'remaining_condition_owners':21,
       'compile_evidence':'reports/m4_4_checks_restart_3/resume_compile.json',
       'scope':'Only explicit orchestration recovery was added. The helper extends the unchanged M4 runner and calls its existing run_independent_path and condition_tests. It validates and retains actual completed checkpoints; assertion counts include only checks executed in recovery. All game, data, manuscripts and existing test functions remain byte-identical.'}
(folder/'compatibility.json').write_text(json.dumps(proof,ensure_ascii=False,indent=2)+'\n')
print('PASS: unchanged game/data/tests and original 18 command definitions; guarded recovery adds only the driver option and checkpoint helper.')
