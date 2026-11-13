#!/usr/bin/env python3
"""Capture actual Godot pixels, or explicitly prepare fixtures without pixel claims."""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import subprocess
from run_checks import ENGINE, source_files

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--prepare-only', action='store_true')
    options = parser.parse_args()
    label = 'preparation' if options.prepare_only else 'rendering'
    args = [ENGINE, '--headless'] if options.prepare_only else ['xvfb-run', '-a', '-e', 'reports/capture_art_xvfb.log', ENGINE, '--display-driver', 'x11', '--audio-driver', 'Dummy']
    args += ['--path', 'game', '--script', 'res://tests/capture_art.gd', '--']
    if options.prepare_only: args.append('--prepare-only')
    before = source_files()
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    try:
        run = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, timeout=600)
        output, code = run.stdout + run.stderr, run.returncode
    except (OSError, subprocess.TimeoutExpired) as error:
        output, code = str(error), 124
    log = ROOT/f'reports/capture_art_{label}.log'
    log.write_text(output)
    passed = code == 0 and 'ART CAPTURE RESULT PASS' in output and 'SCRIPT ERROR' not in output
    path = ROOT/f'reports/capture_art_{label}.json'
    report = json.loads(path.read_text()) if passed else {'status': 'FAIL', 'captures': []}
    if not options.prepare_only and not passed and ('DisplayServer' in output or 'X11 Display is not available' in output):
        report.update(status='BLOCKED_ENVIRONMENT', reason='Godot cannot connect to X11/Wayland; Xvfb cannot create listening sockets in this environment. No rendered screenshots were produced.')
    after = source_files()
    if before != after:
        passed = False
        report.update(status='FAIL', reason='Source changed during capture.')
    report.update(command=args, exit_code=code, started_utc=started,
                  finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                  log=str(log.relative_to(ROOT)), source_files=before,
                  source_digest=hashlib.sha256(json.dumps(before, sort_keys=True).encode()).hexdigest(),
                  source_unchanged=before == after, visual_review='NOT_RUN')
    path.write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n')
    print('ART CAPTURE', report['status'], label, len(report['captures']), 'states')
    return 0 if passed else 2 if report['status'] == 'BLOCKED_ENVIRONMENT' else 1


if __name__ == '__main__':
    raise SystemExit(main())
