"""Verify the Run 6 changes against the actual start snapshot."""
from pathlib import Path
import datetime, hashlib, json

ROOT = Path(__file__).resolve().parents[2]
def read(name): return json.loads((ROOT/name).read_text())
def sha(name): return hashlib.sha256((ROOT/name).read_bytes()).hexdigest()

baseline = read('reports/m4_3_start/baseline.json')
before = baseline['source_files']
targets = ['C16', 'C17', 'C18', 'C19', 'C20']
groups = {
    'original_data_except_owner_selection': [p for p in before if p.startswith('data/') and p != 'data/annual_rules.json'],
    'game_runtime': [p for p in before if p.startswith('game/src/')],
    'existing_manuscripts_and_team': [p for p in before if p.startswith('game/content/story/')],
    'windows_linux_web_presets': ['game/export_presets.cfg'],
}
result = {'observed_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
          'baseline': 'reports/m4_3_start/baseline.json', 'groups': {}, 'errors': []}
for name, paths in groups.items():
    changed = [p for p in paths if not (ROOT/p).is_file() or sha(p) != before[p]]
    result['groups'][name] = {'status': 'FAIL' if changed else 'PASS',
                             'compared_files': {p: before[p] for p in paths}, 'changed': changed}
    result['errors'].extend(changed)

# Bind the read-only HEAD copy to the start snapshot before comparing fields.
import subprocess
proc = subprocess.run(['git', 'show', 'HEAD:data/annual_rules.json'], cwd=ROOT,
                      capture_output=True, text=True, check=True)
original_annual = json.loads(proc.stdout)
assert hashlib.sha256(proc.stdout.encode()).hexdigest() == before['data/annual_rules.json']
current_annual = read('data/annual_rules.json')
old_owners = original_annual['items'][0]['owners']
new_owners = current_annual['items'][0]['owners']
current_annual['items'][0]['owners'] = old_owners
result['annual_rules_only_owner_additions'] = current_annual == original_annual and new_owners == sorted(old_owners+targets)
if not result['annual_rules_only_owner_additions']: result['errors'].append('annual_rules changed beyond requested owners')
old_story = {Path(p).name for p in groups['existing_manuscripts_and_team']}
new_story = {p.name for p in (ROOT/'game/content/story').glob('*.json')} - old_story
result['new_manuscripts'] = sorted(new_story)
if new_story != {x+'.json' for x in targets}: result['errors'].append('unexpected new manuscripts')
result['requirements_preserved'] = {}
for p in sorted((ROOT/'reports/m4_3_start/docs').glob('0*.md')):
    rel = 'docs/'+p.name
    matched = sha(rel) == hashlib.sha256(p.read_bytes()).hexdigest()
    result['requirements_preserved'][rel] = matched
    if not matched: result['errors'].append(rel)
result['status'] = 'FAIL' if result['errors'] else 'PASS'
(ROOT/'reports/m4_3_preservation.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print(result['status'], 'original data, runtime, manuscripts, presets; owners', len(new_owners))
raise SystemExit(bool(result['errors']))
