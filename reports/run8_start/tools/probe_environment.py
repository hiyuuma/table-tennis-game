#!/usr/bin/env python3
"""Record observed local capabilities, without installing or downloading anything."""
import datetime
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
GODOT = Path(os.environ.get('GODOT_BIN', '/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64'))
TEMPLATES = Path.home() / '.local/share/godot/export_templates/4.7.2.stable'


def run(args):
    try:
        result = subprocess.run(args, cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
        return {'command': args, 'exit_code': result.returncode, 'output': result.stdout}
    except (OSError, subprocess.TimeoutExpired) as error:
        return {'command': args, 'exit_code': None, 'error': str(error)}


def main():
    paths = ['web_debug.zip', 'web_release.zip', 'web_nothreads_debug.zip', 'web_nothreads_release.zip']
    template_info = []
    for name in paths:
        path = TEMPLATES / name
        info = {'path': str(path), 'exists': path.is_file()}
        if path.is_file():
            info['size'] = path.stat().st_size
            try:
                with zipfile.ZipFile(path) as archive:
                    info['zip_valid'] = archive.testzip() is None
                    info['entries'] = archive.namelist()
            except zipfile.BadZipFile:
                info['zip_valid'] = False
        template_info.append(info)
    def previous(name, default):
        path = ROOT / 'reports' / name
        return json.loads(path.read_text()) if path.exists() else default
    network = {'scope': 'loopback bind capability only'}
    import socket
    try:
        with socket.socket() as server:
            server.bind(('127.0.0.1', 0))
            network['status'] = 'PASS'
    except OSError as error:
        network.update(status='BLOCKED', error=str(error), errno=error.errno)
    result = {
        'timestamp_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'platform': platform.platform(), 'cpu_count': os.cpu_count(),
        'disk_free_bytes': shutil.disk_usage(ROOT).free,
        'memory_total': next((line for line in Path('/proc/meminfo').read_text().splitlines() if line.startswith('MemTotal:')), 'unknown'),
        'commands': [run([str(GODOT), '--version']),
                     run([str(GODOT), '--headless', '--path', str(ROOT / 'game'), '--script', 'res://tests/environment_probe.gd']),
                     run(['python3', 'tools/validate_inputs.py']),
                     run(['/opt/meta-chromium/chrome', '--version']),
                     run(['node', '--version'])],
        'templates': template_info,
        'ios_simulator': shutil.which('xcrun'),
        'gpu_devices': [str(p) for p in Path('/dev/dri').glob('*')],
        'image_generation': 'tool available, not invoked; M1 uses procedural placeholders',
        'audio': 'not produced or auditioned',
        'browser_capability_probe': previous('browser_probe.json', {'status':'NOT_RUN'})['status'],
        'browser_game_test': 'NOT_RUN: browser policy requirement; actual HTTP bind blocked',
        'loopback_http': network,
        'web_export': previous('web_export.json', {'status':'NOT_RUN'})['status'] if all(x.get('zip_valid') for x in template_info) else 'BLOCKED: templates installation pending',
        'git_commit': 'BLOCKED: .git/index.lock read-only file system, git add exit 128',
    }
    path = ROOT / 'reports/environment.json'
    path.parent.mkdir(exist_ok=True)
    path.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()

