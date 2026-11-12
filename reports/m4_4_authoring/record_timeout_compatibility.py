"""Prove the M4 timeout adjustment changes no gameplay, test, or stage command."""
from pathlib import Path
import ast, datetime, hashlib, json

ROOT = Path(__file__).resolve().parents[2]
folder = ROOT / 'reports/m4_4_timeout_change'
baseline = json.loads((folder / 'before/reports/checks_in_progress.json').read_text())
current = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
           for directory in ['game', 'data', 'tools'] for p in sorted((ROOT / directory).rglob('*'))
           if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts}
changed = sorted(name for name in set(current) | set(baseline['source_files'])
                 if current.get(name) != baseline['source_files'].get(name))
assert changed == ['tools/run_checks.py']
before = ast.parse((folder / 'before/tools/run_checks.py').read_text())
after = ast.parse((ROOT / 'tools/run_checks.py').read_text())
def function(tree, name):
    return next(x for x in tree.body if isinstance(x, ast.FunctionDef) and x.name == name)
unchanged = {}
for name in ['source_files', 'persist', 'recovered_stages', 'run']:
    unchanged[name] = ast.dump(function(before, name)) == ast.dump(function(after, name))
assert all(unchanged.values())
def command_assignment(tree):
    return next(x for x in function(tree, 'main').body if isinstance(x, ast.Assign)
                and any(isinstance(t, ast.Name) and t.id == 'commands' for t in x.targets))
assert ast.dump(command_assignment(before)) == ast.dump(command_assignment(after))
assert len(command_assignment(after).value.elts) == 18
version = json.loads((ROOT / 'game/content/master/manifest.json').read_text())['content_version']
for name in ['m2_tests', 'm3_tests']:
    result = json.loads((ROOT / 'reports' / (name + '.json')).read_text())
    assert result['status'] == 'PASS' and result['content_version'] == version
retained = {}
for item in baseline['checks']:
    assert item['status'] == 'PASS'
    original = folder / 'before' / item['log']
    actual = ROOT / item['log']
    assert original.read_bytes() == actual.read_bytes()
    retained[item['log']] = hashlib.sha256(actual.read_bytes()).hexdigest()
proof = {'timestamp_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'status': 'PASS',
         'content_version': version, 'before_source_files': baseline['source_files'], 'after_source_files': current,
         'changed_files': changed, 'unchanged_function_asts': unchanged, 'stage_commands_ast_unchanged': True,
         'stage_count': 18, 'retained_logs': retained, 'M4_timeout_seconds': {'before': 7200, 'after': 10800},
         'scope': 'Only the orchestration timeout and a source-guarded resume option changed. All gameplay, test, content, and data bytes are unchanged. Passed stages retain their original timestamps and source provenance.'}
(folder / 'compatibility.json').write_text(json.dumps(proof, ensure_ascii=False, indent=2) + '\n')
print('PASS: only tools/run_checks.py changed; 18 stage commands and execution/validation functions are identical.')
