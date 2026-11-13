#!/usr/bin/env python3
"""Run 9 screenshot matrix. Preparation never implies rendered or reviewed pixels."""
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
    command = [ENGINE, '--headless'] if options.prepare_only else [
        'xvfb-run', '-a', '-s', '-screen 0 1920x1080x24', '-e', 'reports/run9_capture_xvfb.log',
        ENGINE, '--display-driver', 'x11', '--audio-driver', 'Dummy']
    command += ['--path', 'game', '--script', 'res://tests/capture_rc.gd', '--']
    if options.prepare_only:
        command.append('--prepare-only')
    before = source_files()
    start = datetime.datetime.now(datetime.timezone.utc).isoformat()
    try:
        run = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=600)
        code, output = run.returncode, run.stdout + run.stderr
    except (OSError, subprocess.TimeoutExpired) as error:
        code, output = 124, str(error)
    log = ROOT / f'reports/capture_rc_{label}.log'
    log.write_text(output)
    passed = code == 0 and 'RC CAPTURE RESULT PASS' in output and 'SCRIPT ERROR' not in output
    path = ROOT / f'reports/capture_rc_{label}.json'
    report = json.loads(path.read_text()) if passed else {'status': 'FAIL', 'captures': []}
    if not options.prepare_only and not passed and ('DisplayServer' in output or 'X11 Display is not available' in output):
        report.update(status='BLOCKED_ENVIRONMENT', reason='Xvfb cannot bind listening sockets; no display connection, no new PNGs.')
    after = source_files()
    if before != after:
        passed = False
        report.update(status='FAIL', reason='Source changed during capture.')
    report.update(command=command, exit_code=code, started_utc=start,
                  finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                  source_digest=hashlib.sha256(json.dumps(before, sort_keys=True).encode()).hexdigest(),
                  source_unchanged=before == after, log=str(log.relative_to(ROOT)), visual_review='NOT_RUN')
    path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    print('RC CAPTURE', report['status'], label, len(report['captures']), 'states')
    return 0 if passed else 2 if report['status'] == 'BLOCKED_ENVIRONMENT' else 1


if __name__ == '__main__':
    raise SystemExit(main())
