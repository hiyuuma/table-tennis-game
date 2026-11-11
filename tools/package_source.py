#!/usr/bin/env python3
"""Package the local source and evidence without Git metadata or recursive ZIPs."""
from pathlib import Path
import datetime
import hashlib
import json
import zipfile

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / 'release/table-tennis-m1-source.zip'
REPORT = ROOT / 'reports/source_archive.json'
IGNORED_PARTS = {'.git', '.godot', '__pycache__', 'browser-profile', 'test-user-data'}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    candidates = [p for p in ROOT.iterdir() if p.is_file() and (p.suffix in ('.md', '.json') or p.name == '.gitignore')]
    for folder in ('data', 'docs', 'game', 'prompts', 'tools', 'reports'):
        candidates.extend((ROOT / folder).rglob('*'))
    candidates.append(ROOT / 'release/README.md')
    files = sorted(p for p in candidates if p.is_file() and p != REPORT
                   and not IGNORED_PARTS.intersection(p.relative_to(ROOT).parts)
                   and p.suffix not in ('.pyc', '.tmp', '.zip'))
    checks = json.loads((ROOT / 'reports/checks.json').read_text())
    if not all(item['status'] == 'PASS' for item in checks['checks']):
        raise SystemExit('The latest automatic checks did not all pass.')
    # Documentation and environment probes can be updated after the tests;
    # every delivered gameplay/test/data/asset file must match the tested snapshot.
    runtime = [p for p in files if p.relative_to(ROOT).parts[0] in ('game', 'data') and p.suffix != '.md']
    mismatch = [str(p.relative_to(ROOT)) for p in runtime
                if checks['source_files'].get(str(p.relative_to(ROOT))) != sha(p)]
    if mismatch:
        raise SystemExit('Untested gameplay/data changes: ' + ', '.join(mismatch))
    file_hashes = {str(p.relative_to(ROOT)): sha(p) for p in files}
    ARCHIVE.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(ARCHIVE, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in files:
            entry = zipfile.ZipInfo(str(path.relative_to(ROOT)), (1980, 1, 1, 0, 0, 0))
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    with zipfile.ZipFile(ARCHIVE) as archive:
        if archive.testzip() is not None:
            raise SystemExit('ZIP integrity check failed.')
    result = {
        'timestamp_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'status': 'PASS', 'path': str(ARCHIVE.relative_to(ROOT)), 'bytes': ARCHIVE.stat().st_size,
        'sha256': sha(ARCHIVE), 'files': file_hashes, 'file_count': len(files),
        'tested_source_digest': checks['source_digest'], 'runtime_matches_tested_snapshot': True,
        'runtime_files_compared': len(runtime),
        'excluded': ['.git', '.godot', 'build/', 'run1.log', 'release/*.zip', 'reports/source_archive.json'],
        'local_git_commit': 'BLOCKED_READ_ONLY_GIT',
    }
    REPORT.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print(json.dumps({k: v for k, v in result.items() if k != 'files'}, ensure_ascii=False))


if __name__ == '__main__':
    main()
