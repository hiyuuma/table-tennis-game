#!/usr/bin/env python3
"""Photograph the extracted Linux RC itself, without editor scripts or project files."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import shutil
import subprocess
import time
import zipfile
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / 'release/table-tennis-run9-rc1-linux.zip'
TARGET = ROOT / 'build/run9-standalone-linux'
PNG = ROOT / 'reports/screenshots_run9/linux_package_1280x720.png'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--inside-xvfb', action='store_true', help=argparse.SUPPRESS)
    args = parser.parse_args()
    if args.inside_xvfb:
        binary = TARGET / 'table-tennis.x86_64'
        command = [str(binary), '--display-driver', 'x11', '--audio-driver', 'Dummy', '--resolution', '1280x720', '--position', '0,0']
        with (ROOT/'reports/run9_linux_render.log').open('w') as log:
            game = subprocess.Popen(command, cwd=TARGET, stdout=log, stderr=subprocess.STDOUT)
            try:
                time.sleep(5)
                if game.poll() is not None:
                    return game.returncode or 1
                PNG.parent.mkdir(exist_ok=True)
                capture = subprocess.run(['import', '-window', 'root', str(PNG)], capture_output=True, text=True, timeout=20)
                print(capture.stdout + capture.stderr)
                return capture.returncode
            finally:
                if game.poll() is None:
                    game.terminate()
                    game.wait(timeout=10)
    report = {'status':'NOT_RUN','scope':'extracted standalone Linux executable; home pixels and human review are separate',
              'started_utc':datetime.now(timezone.utc).isoformat(),'archive':str(ARCHIVE.relative_to(ROOT)), 'visual_review':'NOT_RUN'}
    if not ARCHIVE.exists() or not shutil.which('import'):
        report.update(status='BLOCKED_ENVIRONMENT',reason='Linux RC or ImageMagick import is unavailable.')
    else:
        TARGET.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(ARCHIVE) as archive:
            archive.extractall(TARGET)
        binary = TARGET/'table-tennis.x86_64'
        binary.chmod(0o755)
        report['binary_sha256'] = hashlib.sha256(binary.read_bytes()).hexdigest()
        report['pck_sha256'] = hashlib.sha256((TARGET/'table-tennis.pck').read_bytes()).hexdigest()
        command = ['xvfb-run','-a','-s','-screen 0 1280x720x24','-e','reports/run9_linux_xvfb.log',
                   os.sys.executable,str(Path(__file__).resolve()),'--inside-xvfb']
        run = subprocess.run(command,cwd=ROOT,capture_output=True,text=True,timeout=45)
        log = ROOT/'reports/run9_linux_capture.log'
        log.write_text(run.stdout+run.stderr)
        render_log = ROOT/'reports/run9_linux_render.log'
        output = log.read_text() + (render_log.read_text() if render_log.exists() else '')
        passed = run.returncode == 0 and PNG.is_file() and 'ERROR:' not in output
        report.update(status='PASS' if passed else 'FAIL',command=command,exit_code=run.returncode,log=str(log.relative_to(ROOT)))
        if not passed and ('DisplayServer' in output or 'X11 Display is not available' in output):
            report.update(status='BLOCKED_ENVIRONMENT',reason='Xvfb cannot bind sockets; standalone executable cannot connect to X11. No screenshot.')
        if passed:
            report.update(png=str(PNG.relative_to(ROOT)),png_sha256=hashlib.sha256(PNG.read_bytes()).hexdigest())
    (ROOT/'reports/run9_linux_capture.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps(report,ensure_ascii=False))
    return 0 if report['status']=='PASS' else 2 if report['status']=='BLOCKED_ENVIRONMENT' else 1


if __name__ == '__main__':
    raise SystemExit(main())
