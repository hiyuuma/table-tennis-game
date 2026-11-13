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
    target = ROOT/'build/run9-rc1/web'
    target.mkdir(parents=True,exist_ok=True)
    template_dir=Path.home()/'.local/share/godot/export_templates/4.7.2.stable'
    template=template_dir/'web_nothreads_release.zip'
    if not template.is_file():
        print('BLOCKED: 単一スレッドWebテンプレート導入中につき未実施')
        return 2
    command=[ENGINE,'--headless','--path','game','--export-release','Web',str(target/'index.html')]
    run=subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (ROOT/'reports/web_export.log').write_text(run.stdout)
    required=['index.html','index.js','index.wasm','index.pck']
    passed=run.returncode==0 and 'SCRIPT ERROR' not in run.stdout and all((target/name).is_file() for name in required)
    probe_command=[ENGINE,'--headless','--main-pack',str(target/'index.pck'),'--script',str(ROOT/'tools/godot_pck_probe.gd'),'--','--expected-art='+str(ROOT/'reports/art_tests.json')]
    probe=subprocess.run(probe_command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=120) if passed else None
    (ROOT/'reports/web_package_probe.log').write_text(probe.stdout if probe else 'NOT_RUN: export failed\n')
    package_pass=probe is not None and probe.returncode==0 and 'PACKAGE_CONTENT_PASS' in probe.stdout and 'PACKAGE_ART_PASS' in probe.stdout and 'SCRIPT ERROR' not in probe.stdout
    passed=passed and package_pass
    files={p.name:{'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in sorted(target.iterdir()) if p.is_file()}
    result={'timestamp_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'command':command,'exit_code':run.returncode,'status':'PASS' if passed else 'FAIL',
            'export_inputs':{name:hashlib.sha256((ROOT/name).read_bytes()).hexdigest() for name in ['game/export_presets.cfg','tools/export_web.py','tools/godot_pck_probe.gd','reports/art_tests.json']},
            'template':str(template),'template_sha256':hashlib.sha256(template.read_bytes()).hexdigest(),
            'template_version':(template_dir/'version.txt').read_text().strip(),
            'single_threaded':True,'files':files,'total_bytes':sum(v['bytes'] for v in files.values()),'browser_game_test':'NOT_RUN','browser_save_persistence':'NOT_RUN',
            'package_content_probe':{'status':'PASS' if package_pass else 'FAIL','command':probe_command,'exit_code':probe.returncode if probe else None,'log':'reports/web_package_probe.log','scope':'native headless load of exported PCK, not a browser test'}}
    if passed:
        release=ROOT/'release'
        release.mkdir(exist_ok=True)
        archive=release/'table-tennis-run9-rc1-web.zip'
        with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as output:
            for name in files:
                info=zipfile.ZipInfo('web/'+name,date_time=(2026,11,13,0,0,0))
                info.compress_type=zipfile.ZIP_DEFLATED
                info.external_attr=0o100644 << 16
                output.writestr(info,(target/name).read_bytes())
            for source,name in [('release/README.md','README.md'),('game/assets/fonts/LICENSE.txt','FONT_LICENSE.txt'),('game/assets/ASSET_MANIFEST.json','ASSET_MANIFEST.json'),('reports/art_samples/ART_DIRECTION.md','ART_DIRECTION.md')]:
                output.write(ROOT/source,name)
        with zipfile.ZipFile(archive) as packaged:
            archive_verified = packaged.testzip() is None and all(hashlib.sha256(packaged.read('web/'+name)).hexdigest() == detail['sha256'] for name,detail in files.items())
        passed = passed and archive_verified
        result['status'] = 'PASS' if passed else 'FAIL'
        result['archive']={'path':str(archive.relative_to(ROOT)),'bytes':archive.stat().st_size,'sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'entries_match_export':archive_verified}
    (ROOT/'reports/web_export.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ['files','command']},ensure_ascii=False))
    return 0 if passed else 1


if __name__=='__main__':
    raise SystemExit(main())
