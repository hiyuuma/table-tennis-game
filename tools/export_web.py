#!/usr/bin/env python3
"""Build and package a local Web artifact; no hosting, upload or publication."""
from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
ENGINE = os.environ.get('GODOT_BIN','/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64')


def main():
    target = ROOT/'build/web'
    target.mkdir(parents=True,exist_ok=True)
    template_dir=Path.home()/'.local/share/godot/export_templates/4.7.2.stable'
    template=template_dir/'web_nothreads_release.zip'
    if not template.is_file():
        print('BLOCKED: 単一スレッドWebテンプレート導入中につき未実施')
        return 2
    command=[ENGINE,'--headless','--path','game','--export-release','Web','../build/web/index.html']
    run=subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (ROOT/'reports/web_export.log').write_text(run.stdout)
    required=['index.html','index.js','index.wasm','index.pck']
    passed=run.returncode==0 and 'SCRIPT ERROR' not in run.stdout and all((target/name).is_file() for name in required)
    files={p.name:{'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in sorted(target.iterdir()) if p.is_file()}
    result={'timestamp_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'command':command,'exit_code':run.returncode,'status':'PASS' if passed else 'FAIL',
            'template':str(template),'template_sha256':hashlib.sha256(template.read_bytes()).hexdigest(),
            'template_version':(template_dir/'version.txt').read_text().strip(),
            'single_threaded':True,'files':files,'total_bytes':sum(v['bytes'] for v in files.values()),'browser_game_test':'BLOCKED_ENVIRONMENT'}
    if passed:
        release=ROOT/'release'
        release.mkdir(exist_ok=True)
        archive=release/'table-tennis-m1-web.zip'
        with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as output:
            for name in files:
                info=zipfile.ZipInfo('web/'+name,date_time=(2026,11,11,0,0,0))
                info.compress_type=zipfile.ZIP_DEFLATED
                info.external_attr=0o100644 << 16
                output.writestr(info,(target/name).read_bytes())
            for path in [ROOT/'release/README.md',ROOT/'game/assets/fonts/LICENSE.txt']:
                if path.is_file(): output.write(path,'README.md' if path.suffix=='.md' else 'FONT_LICENSE.txt')
        result['archive']={'path':str(archive.relative_to(ROOT)),'bytes':archive.stat().st_size,'sha256':hashlib.sha256(archive.read_bytes()).hexdigest()}
    (ROOT/'reports/web_export.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ['files','command']},ensure_ascii=False))
    return 0 if passed else 1


if __name__=='__main__':
    raise SystemExit(main())
