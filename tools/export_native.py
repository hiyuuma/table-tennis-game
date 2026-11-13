#!/usr/bin/env python3
"""Build versioned local Windows/Linux release candidates; verify actual PCKs."""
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


def run_logged(command, log, timeout):
    try:
        run = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=timeout)
        code, output = run.returncode, run.stdout+run.stderr
    except subprocess.TimeoutExpired as error:
        def decoded(value): return value.decode(errors='replace') if isinstance(value, bytes) else (value or '')
        code, output = 124, decoded(error.stdout)+decoded(error.stderr)+'\nTIMEOUT\n'
    log.write_text(output)
    return code, output


def main():
    results = []
    for platform, preset, binary in [('windows', 'Windows Desktop', 'table-tennis.exe'), ('linux', 'Linux', 'table-tennis.x86_64')]:
        target = ROOT/'build/run9-rc1'/platform
        target.mkdir(parents=True, exist_ok=True)
        command = [ENGINE, '--headless', '--path', 'game', '--export-release', preset, str(target/binary)]
        log = ROOT/f'reports/{platform}_export.log'
        code, output = run_logged(command, log, 600)
        files = [target/binary, target/'table-tennis.pck']
        passed = code == 0 and 'SCRIPT ERROR' not in output and all(p.is_file() for p in files)
        # Release templates do not expose the editor's --script option. Check
        # each actual PCK with the editor, then launch the Linux binary itself.
        probe_command = [ENGINE, '--main-pack', str(target/'table-tennis.pck')]
        probe_command += ['--headless', '--script', str(ROOT/'tools/godot_pck_probe.gd'), '--', '--expected-art='+str(ROOT/'reports/art_tests.json')]
        probe_log = ROOT/f'reports/{platform}_package_probe.log'
        probe_code, probe_output = run_logged(probe_command, probe_log, 120) if passed else (None, 'NOT_RUN: export failed')
        if probe_code is None: probe_log.write_text(probe_output)
        passed = passed and probe_code == 0 and 'PACKAGE_CONTENT_PASS' in probe_output and 'PACKAGE_ART_PASS' in probe_output and 'SCRIPT ERROR' not in probe_output
        startup = {'status':'NOT_RUN', 'scope':'Windows executable requires a Windows environment'}
        if platform == 'linux':
            startup = {'status':'NOT_RUN', 'scope':'export or PCK probe failed'}
            if passed:
                startup_command = [str(target/binary), '--headless', '--quit-after', '3']
                startup_log = ROOT/'reports/linux_startup.log'
                startup_code, startup_output = run_logged(startup_command, startup_log, 30)
                startup_pass = startup_code == 0 and 'ERROR:' not in startup_output and 'SCRIPT ERROR' not in startup_output
                startup = {'status':'PASS' if startup_pass else 'FAIL', 'command':startup_command, 'exit_code':startup_code,
                           'log':str(startup_log.relative_to(ROOT)), 'scope':'shipped executable startup for three iterations; no rendered pixels or interaction test'}
                passed = passed and startup_pass
        record = {'platform': platform, 'status': 'PASS' if passed else 'FAIL', 'command': command, 'exit_code': code,
                  'log': str(log.relative_to(ROOT)), 'package_probe': {'command': probe_command, 'exit_code': probe_code, 'log': str(probe_log.relative_to(ROOT)),
                  'scope': platform+' PCK loaded by native Linux Godot: gameplay/save and 31 texture pixel hashes; not a platform executable test'},
                  'executable_startup':startup, 'rendering': 'NOT_RUN'}
        if passed:
            archive = ROOT/f'release/table-tennis-run9-rc1-{platform}.zip'
            entries = {p.name: p for p in files}
            entries.update({'README.md':ROOT/f'release/README-{platform}.md','PLAYING.md':ROOT/'release/README.md','FONT_LICENSE.txt':ROOT/'game/assets/fonts/LICENSE.txt',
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
