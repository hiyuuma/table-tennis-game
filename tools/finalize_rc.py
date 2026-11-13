#!/usr/bin/env python3
"""Bind Run 9 counts, preserved inputs, checks and local release hashes."""
from pathlib import Path
import argparse
import hashlib
import json
from datetime import datetime, timezone
from run_checks import source_files

ROOT = Path(__file__).resolve().parents[1]


def read(name):
    return json.loads((ROOT/name).read_text())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--preservation-only', action='store_true')
    options = parser.parse_args()
    baseline = read('reports/run9_start/baseline.json')
    current = source_files()
    mismatch = [p for p, digest in baseline['protected_files'].items() if current.get(p) != digest]
    saves = [p for p, digest in baseline['prior_save_hashes'].items() if sha(ROOT/p) != digest]
    counts = {name: len(read('data/'+name+'.json')['items']) for name in ['characters','routes','relationships','skills']}
    counts['targets'] = len(read('data/annual_rules.json')['items'][0]['owners'])
    counts['events'] = sum(len(json.loads(p.read_text())['events']) for p in (ROOT/'game/content/story').glob('*.json'))
    assert counts == {'characters':30,'routes':48,'relationships':53,'skills':24,'targets':24,'events':513}, counts
    assert not mismatch and not saves, (mismatch, saves)
    if options.preservation_only:
        report = {'status':'PASS','timestamp_utc':datetime.now(timezone.utc).isoformat(),'counts':counts,
                  'protected_files':baseline['protected_files'],'prior_save_hashes':baseline['prior_save_hashes'],
                  'content_version':read('game/content/master/manifest.json')['content_version'],
                  'source_changes':{p:{'before':baseline['source_files'].get(p),'after':current.get(p)}
                                    for p in sorted(set(current)|set(baseline['source_files'])) if current.get(p)!=baseline['source_files'].get(p)},
                  'scope':'data, all story text, image/font assets, domain/application/save code unchanged; prior real saves retained byte-for-byte'}
        (ROOT/'reports/run9_preservation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
        print('PRESERVATION PASS',counts,len(baseline['protected_files']),'protected files')
        return
    checks = read('reports/checks.json')
    assert len(checks['checks']) == 23 and all(x['status']=='PASS' for x in checks['checks']), 'automatic gate incomplete'
    assert checks['source_files'] == current, 'source changed after automatic checks'
    mapping = read('reports/run9_traceability.json')
    expected = {x['id'] for x in read('data/feature_traceability.json')['items']}
    assert len(mapping['items']) == 74 and {x['id'] for x in mapping['items']} == expected, 'FR/AC coverage incomplete'
    stages = {x['name'] for x in checks['checks']}
    for item in mapping['items']:
        assert item['status'] and item['judgment'] and item['implementation'] and item['evidence'], item['id']
        assert set(item['checks']).issubset(stages), item['id']
        for path in item['implementation']+item['evidence']:
            assert (ROOT/path).exists(), (item['id'],path)
    web, native, source = [read('reports/'+name+'.json') for name in ['web_export','native_export','source_archive']]
    assert all(x['status']=='PASS' for x in [web,native,source])
    packages = [{**p['archive'],'platform':p['platform']} for p in native['packages']]
    packages += [{**web['archive'],'platform':'web'}, {k:source[k] for k in ['path','bytes','sha256']} | {'platform':'source'}]
    for package in packages:
        path = ROOT/package['path']
        assert path.stat().st_size == package['bytes'] and sha(path) == package['sha256'], package['path']
    report = {'status':'PASS','timestamp_utc':datetime.now(timezone.utc).isoformat(),'release':'run9-rc1',
              'scope':'local package and evidence integrity; not all acceptance criteria or environment certification',
              'counts':counts,'source_digest':checks['source_digest'],'content_version':read('game/content/master/manifest.json')['content_version'],
              'artifacts':packages,'requirements':{kind:{status:sum(x['id'].startswith(kind) and x['status']==status for x in mapping['items'])
                             for status in sorted({x['status'] for x in mapping['items'] if x['id'].startswith(kind)})} for kind in ['FR','AC']},
              'checks':[{'name':x['name'],'status':x['status'],'origin':x.get('result_origin','executed'), 'command':x['command']} for x in checks['checks']],
              'source_archive_manifest':'reports/source_archive.json',
              'rendering':read('reports/capture_rc_rendering.json')['status'],
              'linux_rendering':read('reports/run9_linux_capture.json')['status'],
              'windows_execution':'NOT_RUN','browser_execution':'NOT_RUN','device_touch':'NOT_RUN'}
    (ROOT/'reports/run9_release_manifest.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k!='checks'},ensure_ascii=False))


if __name__ == '__main__':
    main()
