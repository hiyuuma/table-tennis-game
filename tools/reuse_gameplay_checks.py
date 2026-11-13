"""Narrow Run 8 evidence reuse: unchanged gameplay, data and annual test expectations.

UI/import/art checks must run anew. This never presents old annual runs as new runs.
"""
from pathlib import Path
import datetime
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]
SNAPSHOT = ROOT/'reports/run8_start'
STAGES = {'m2_tests', 'm3_tests', 'm4_tests'}
ALLOWED = {
    'game/src/ui/art_resources.gd', 'game/src/ui/art_resources.gd.uid',
    'game/src/ui/story_portrait.gd', 'game/src/ui/story_screen.gd',
    'game/src/ui/court_view.gd', 'game/src/ui/main.gd',
    'game/tests/ui_runner.gd', 'game/tests/capture_m4.gd',
    'game/tests/art_runner.gd', 'game/tests/art_runner.gd.uid',
    'game/tests/capture_art.gd', 'game/tests/capture_art.gd.uid',
    'game/assets/ASSET_MANIFEST.json', 'game/export_presets.cfg',
    'tools/run_checks.py', 'tools/reuse_gameplay_checks.py',
    'tools/validate_art.py', 'tools/capture_art.py',
    'tools/export_web.py', 'tools/export_native.py', 'tools/package_source.py',
    'tools/godot_pck_probe.gd',
}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def recover(current):
    start = json.loads((SNAPSHOT/'baseline.json').read_text())
    old_path = SNAPSHOT/'reports/checks.json'
    if sha(old_path) != start['prior_checks_sha256']:
        raise SystemExit('Run 8 preserved checks hash changed.')
    old = json.loads(old_path.read_text())
    if not all(x['status'] == 'PASS' for x in old['checks']):
        raise SystemExit('Prior checks were not all PASS.')
    before = old['source_files']
    changed = sorted(p for p in set(before) | set(current) if before.get(p) != current.get(p))
    image_pattern = r'game/assets/(?:portraits/C(?:0[1-9]|[12][0-9]|30)|backgrounds/gym)\.png(?:\.import)?'
    disallowed = [p for p in changed if p not in ALLOWED and not re.fullmatch(image_pattern, p)]
    if disallowed:
        raise SystemExit('Gameplay reuse refused: source changed outside art/UI integration: '+str(disallowed))
    for path, digest in start['source_files'].items():
        if re.fullmatch(image_pattern, path) and not path.endswith('.import') and current.get(path) != digest:
            raise SystemExit('Supplied artwork changed: '+path)
    # Verify ALL saved evidence against the immutable run-start snapshot. Only
    # annual-result files below must also still match the active reports tree.
    retained = {}
    for name, digest in start['evidence_files'].items():
        if sha(SNAPSHOT/name) != digest: raise SystemExit('Preserved evidence changed: '+name)
        annual = (re.fullmatch(r'reports/(?:m[234]_(?:tests|all_tests|playthroughs|all_playthroughs|independent_paths)|m2_result_variants|m3_(?:annual_[a-z_]+|skill_C\d\d|objective_boundaries)|playthrough_RT\d\d_[RF]|m4_C\d\d_(?:tests|playthroughs|variants|both_absent_[RF])|m4_capture_RT\d\d_[RF])\.json', name)
                  or name.startswith('reports/m4_resume/route_'))
        if annual:
            if not (ROOT/name).is_file() or sha(ROOT/name) != digest:
                raise SystemExit('Annual evidence no longer matches run start: '+name)
            retained[name] = digest
    version = json.loads((ROOT/'game/content/master/manifest.json').read_text())['content_version']
    for name in ('m2_tests', 'm3_tests', 'm4_all_tests'):
        result = json.loads((SNAPSHOT/f'reports/{name}.json').read_text())
        if result['status'] != 'PASS' or result['content_version'] != version:
            raise SystemExit('Prior result not current: '+name)
    # Confirm these headless runners cannot load changed UI scripts via a static
    # dependency. All core .gd files and test bodies are byte-identical above.
    dependency_files = [p for p in current if p.endswith('.gd') and
                        (p.startswith(('game/src/domain/', 'game/src/application/', 'game/src/infrastructure/')) or
                         p in {'game/tests/'+n+'.gd' for n in ('m2_runner','m3_runner','m4_runner','calendar_bot','m3_bot','m4_bot')})]
    for name in dependency_files:
        if 'res://src/ui/' in (ROOT/name).read_text() or 'res://scenes/' in (ROOT/name).read_text():
            raise SystemExit('Annual dependency unexpectedly loads UI: '+name)
    proof_path = 'reports/run8_gameplay_reuse.json'
    recovered = {}
    for item in old['checks']:
        if item['name'] not in STAGES: continue
        log = SNAPSHOT/item['log']
        output = log.read_text()
        if item['exit_code'] != 0 or 'RESULT PASS' not in output or 'SCRIPT ERROR' in output or 'FAIL' in output:
            raise SystemExit('Prior stage log not PASS: '+item['name'])
        recovered[item['name']] = {**item, 'log': str(log.relative_to(ROOT)),
                                  'result_origin': 'retained actual Run 7 completed gameplay stage; NOT re-executed in Run 8',
                                  'original_source_digest': old['source_digest'],
                                  'compatibility_evidence': proof_path}
    if set(recovered) != STAGES: raise SystemExit('Missing prior annual stages.')
    proof = {'status': 'PASS', 'timestamp_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
             'scope': 'Only M2/M3/M4 headless gameplay results retained; UI/import/art rerun. No assertion count is added as newly executed.',
             'baseline': str(old_path.relative_to(ROOT)), 'baseline_sha256': sha(old_path),
             'before_source_files': before, 'after_source_files': current,
             'changed_files': changed, 'unchanged_gameplay_dependencies': dependency_files,
             'retained_evidence_hashes': retained, 'content_version': version,
             'stages': recovered}
    (ROOT/proof_path).write_text(json.dumps(proof, ensure_ascii=False, indent=2)+'\n')
    return recovered
