#!/usr/bin/env python3
"""Rebuild local Windows/Linux prototypes and verify artwork inside each PCK."""
from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
ENGINE = os.environ.get('GODOT_BIN', '/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64')


def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    results = []
    for platform, preset, binary in [('windows', 'Windows Desktop', 'table-tennis.exe'), ('linux', 'Linux', 'table-tennis.x86_64')]:
        target = ROOT/'build'/platform
        target.mkdir(parents=True, exist_ok=True)
        command = [ENGINE, '--headless', '--path', 'game', '--export-release', preset, str(target/binary)]
        run = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=600)
        log = ROOT/f'reports/{platform}_export.log'
        log.write_text(run.stdout+run.stderr)
        files = [target/binary, target/'table-tennis.pck']
        passed = run.returncode == 0 and 'SCRIPT ERROR' not in log.read_text() and all(p.is_file() for p in files)
        probe_command = [str(target/binary)] if platform == 'linux' else [ENGINE, '--main-pack', str(target/'table-tennis.pck')]
        probe_command += ['--headless', '--script', str(ROOT/'tools/godot_pck_probe.gd'), '--', '--expected-art='+str(ROOT/'reports/art_tests.json')]
        probe = subprocess.run(probe_command, cwd=ROOT, capture_output=True, text=True, timeout=120) if passed else None
        probe_output = probe.stdout+probe.stderr if probe else 'NOT_RUN: export failed'
        probe_log = ROOT/f'reports/{platform}_package_probe.log'
        probe_log.write_text(probe_output)
        passed = passed and probe is not None and probe.returncode == 0 and 'PACKAGE_CONTENT_PASS' in probe_output and 'PACKAGE_ART_PASS' in probe_output and 'SCRIPT ERROR' not in probe_output
        record = {'platform': platform, 'status': 'PASS' if passed else 'FAIL', 'command': command, 'exit_code': run.returncode,
                  'log': str(log.relative_to(ROOT)), 'package_probe': {'command': probe_command, 'exit_code': probe.returncode if probe else None, 'log': str(probe_log.relative_to(ROOT)),
                  'scope': 'shipped Linux executable, headless gameplay/save and 31 texture pixel hashes' if platform == 'linux' else 'Windows PCK loaded by native Linux Godot; NOT a Windows executable test'},
                  'windows_execution': 'NOT_RUN', 'rendering': 'NOT_RUN'}
        if passed:
            archive = ROOT/f'build/table-tennis-run8-{platform}.zip'
            entries = {p.name: p for p in files}
            entries.update({'README.md':ROOT/'release/README.md','FONT_LICENSE.txt':ROOT/'game/assets/fonts/LICENSE.txt',
                            'ASSET_MANIFEST.json':ROOT/'game/assets/ASSET_MANIFEST.json','ART_DIRECTION.md':ROOT/'reports/art_samples/ART_DIRECTION.md'})
            with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as out:
                for name, path in entries.items():
                    info = zipfile.ZipInfo(name, (2026,11,13,0,0,0))
                    info.external_attr = (0o100755 if name == binary else 0o100644) << 16
                    out.writestr(info, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
            with zipfile.ZipFile(archive) as packed:
                matched = packed.testzip() is None and all(hashlib.sha256(packed.read(name)).hexdigest() == sha(path) for name,path in entries.items())
            record.update(status='PASS' if matched else 'FAIL', files={str(p.relative_to(ROOT)):{'bytes':p.stat().st_size,'sha256':sha(p)} for p in files},
                          archive={'path':str(archive.relative_to(ROOT)),'bytes':archive.stat().st_size,'sha256':sha(archive),'entries_match_export':matched})
        results.append(record)
    report = {'status':'PASS' if all(x['status']=='PASS' for x in results) else 'FAIL',
              'timestamp_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(), 'packages':results,
              'inputs':{name:sha(ROOT/name) for name in ['game/export_presets.cfg','tools/export_native.py','tools/godot_pck_probe.gd','reports/art_tests.json']}}
    (ROOT/'reports/native_export.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps(report,ensure_ascii=False))
    return 0 if report['status']=='PASS' else 1


if __name__ == '__main__': raise SystemExit(main())
