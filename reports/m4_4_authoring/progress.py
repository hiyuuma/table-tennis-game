"""Read-only progress; file creation is provisional until the stage itself passes."""
from pathlib import Path
import datetime
import json

ROOT = Path(__file__).resolve().parents[2]
execution = json.loads((ROOT / 'reports/m4_4_checks_execution.json').read_text())
started = datetime.datetime.fromisoformat(execution['started_utc']).timestamp()
attempt_path = ROOT / 'reports/m4_4_checkpoint_resume_execution.json'
if not attempt_path.exists():
    attempt_path = ROOT / 'reports/m4_4_final_resume_execution.json'
if not attempt_path.exists():
    attempt_path = ROOT / 'reports/m4_4_capacity_resume_execution.json'
attempt_started = datetime.datetime.fromisoformat(json.loads(attempt_path.read_text())['started_utc']).timestamp() if attempt_path.exists() else started
checkpoint = json.loads((ROOT / 'reports/checks_in_progress.json').read_text())
paths = [path for path in (ROOT / 'reports').glob('playthrough_RT*.json') if path.stat().st_mtime >= started]
latest = None
if paths:
    path = max(paths, key=lambda path: path.stat().st_mtime)
    evidence = json.loads(path.read_text())
    latest = {'route': path.stem.removeprefix('playthrough_'), 'day': evidence['final_day'],
              'success': evidence.get('ending', {}).get('success', False),
              'updated': datetime.datetime.fromtimestamp(path.stat().st_mtime, datetime.timezone.utc).isoformat()}
independent = []
attempt_independent = []
for path in sorted((ROOT / 'reports').glob('m4_C*_both_absent_*.json')):
    if path.stat().st_mtime >= started:
        evidence = json.loads(path.read_text())
        if evidence.get('content_version') == execution['content_version']:
            independent.append(path.stem)
            if path.stat().st_mtime >= attempt_started:
                attempt_independent.append(path.stem)
fresh_m3 = [path.stem for pattern in ['m3_annual_*.json', 'm3_skill_C*.json']
            for path in sorted((ROOT / 'reports').glob(pattern)) if path.stat().st_mtime >= started]
current_conditions = []
condition_failures = []
for path in sorted((ROOT / 'reports').glob('m4_C*_variants.json')):
    if path.stat().st_mtime >= attempt_started:
        evidence = json.loads(path.read_text())
        current_conditions.append(path.stem)
        if evidence.get('status') != 'PASS':
            condition_failures.append(path.stem)
independent_summary = json.loads((ROOT / 'reports/m4_independent_paths.json').read_text())
independent_failures = [item['owner_id'] + ':' + item['mode'] for item in independent_summary['paths']
                        if item['status'] != 'PASS'] if independent_summary['content_version'] == execution['content_version'] else []
route_failures = []
replayed_routes = []
attempt_replayed = []
for path in sorted((ROOT / 'reports/m4_resume').glob('route_RT*.json')):
    checkpoint_route = json.loads(path.read_text())
    if checkpoint_route.get('content_version') == execution['content_version']:
        route_failures.extend(item['route_id'] for item in checkpoint_route['paths'] if item['status'] != 'PASS')
        replayed_routes.extend(item['route_id'] for item in checkpoint_route['paths'] if item.get('reuse') and item['status'] == 'PASS')
        if path.stat().st_mtime >= attempt_started:
            attempt_replayed.extend(item['route_id'] for item in checkpoint_route['paths'] if item.get('reuse') and item['status'] == 'PASS')
print(json.dumps({'time': datetime.datetime.now(datetime.timezone.utc).isoformat(),
                  'current_stage': checkpoint['current_stage'], 'completed_stages': len(checkpoint['checks']),
                  'failed_stages': [x['name'] for x in checkpoint['checks'] if x['status'] != 'PASS'],
                  'failed_route_checkpoints': route_failures,
                  'failed_independent_paths': independent_failures,
                  'replayed_route_count': len(replayed_routes), 'current_attempt_replays': len(attempt_replayed),
                  'fresh_transcripts': len(paths), 'last_fresh_transcript': latest,
                  'fresh_independent_transcripts': len(independent),
                  'current_attempt_independent': len(attempt_independent),
                  'current_attempt_condition_owners': len(current_conditions),
                  'failed_current_conditions': condition_failures,
                  'fresh_m3_evidence_count': len(fresh_m3),
                  'scope': 'provisional progress; not the final test result'}, ensure_ascii=False))
