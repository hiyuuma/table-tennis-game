#!/usr/bin/env python3
"""Deterministic data/ -> res:// conversion. Never edit generated files by hand."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'game/content/master'


def encode(value):
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2) + '\n').encode()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    result = subprocess.run([sys.executable, str(ROOT / 'tools/validate_inputs.py')], cwd=ROOT, capture_output=True, text=True)
    if result.returncode:
        print(result.stdout, result.stderr)
        return result.returncode
    output, hashes, masters = {}, {}, {}
    for path in sorted((ROOT / 'data').glob('*.json')):
        raw = path.read_bytes()
        doc = json.loads(raw)
        if not all(k in doc for k in ('schema_version', 'source_document', 'status', 'items')):
            raise ValueError(f'Incomplete metadata: {path}')
        ids = [x['id'] for x in doc['items']]
        if len(ids) != len(set(ids)):
            raise ValueError(f'Duplicate IDs: {path}')
        hashes[str(path.relative_to(ROOT))] = hashlib.sha256(raw).hexdigest()
        masters[path.stem] = doc['items']
        output[path.name] = encode(doc)
    rules = masters['runtime_rules'][0]
    calendar, month, day, year = [], 4, 1, 1
    for index in range(365):
        weekday = (rules['calendar']['start_weekday'] + index) % 7
        calendar.append({'index': index, 'id': f'Y{year}-{month:02}-{day:02}', 'month': month,
                         'day': day, 'weekday': weekday, 'major_slots': 2 if weekday >= 5 else 1,
                         'short_slots': 1, 'practice': index == rules['practice_day_index']})
        day += 1
        if day > rules['calendar']['month_lengths'][month - 1]:
            day, month = 1, month + 1
            if month == 13:
                month, year = 1, 2
    output['calendar.json'] = encode({'items': calendar, 'status': 'calendar_only_annual_events_not_authored'})
    paths = []
    for route in masters['routes']:
        paths.append({'route_id': route['id'], 'owner_id': route['owner_id'], 'mode': route['mode'],
                      'skill_id': f"SK{route['owner_id'][1:]}", 'result_profile_id': f"RP{route['owner_id'][1:]}",
                      'contact_channel': 'club' if int(route['owner_id'][1:]) not in range(14, 24) else 'public_exchange_and_remote_contact',
                      'requires_team_victory': False, 'requires_nationals': False,
                      'requires_other_romance': False, 'status': 'structural_foundation_only',
                      'playthrough_verified': False})
    output['route_foundations.json'] = encode({'items': paths, 'status': 'not_playthrough_evidence'})
    story_hashes = {str(p.relative_to(ROOT / 'game')): hashlib.sha256(p.read_bytes()).hexdigest()
                    for p in sorted((ROOT / 'game/content/story').glob('*.json'))}
    digest = hashlib.sha256(encode({'data': hashes, 'story': story_hashes})).hexdigest()
    output['manifest.json'] = encode({'generator': 'tools/sync_data.py', 'content_version': digest,
                                     'source_hashes': hashes,
                                     'story_hashes': story_hashes,
                                     'output_hashes': {k: hashlib.sha256(v).hexdigest() for k,v in output.items()},
                                     'counts': {k: len(v) for k,v in masters.items()}})
    stale = []
    OUT.mkdir(parents=True, exist_ok=True)
    for name, payload in output.items():
        path = OUT / name
        if args.check:
            if not path.exists() or path.read_bytes() != payload:
                stale.append(name)
        else:
            path.write_bytes(payload)
    extras = set(p.name for p in OUT.glob('*.json')) - output.keys()
    stale.extend(sorted(extras))
    if stale:
        print('STALE generated files:', ', '.join(stale))
        return 1
    print(f"{'CHECK' if args.check else 'SYNC'} PASS: {len(output)} files, content {digest}")
    return 0


if __name__ == '__main__':
    raise SystemExit(main())

