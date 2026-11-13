"""Finish local RC documentation and packaging after the full check process exits.
Log goes to build/, so it cannot create a source-archive hash cycle.
"""
from pathlib import Path
from datetime import datetime,timezone
import json,hashlib,subprocess,time,zipfile,sys
ROOT=Path(__file__).resolve().parents[1]
def read(p):return json.loads((ROOT/p).read_text())
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()
def run(script,*args):
    print('RUN',script,*args,flush=True)
    subprocess.run(['python3',script,*args],cwd=ROOT,check=True)

def main():
    while read('reports/run9_checks_execution.json')['status']=='RUNNING': time.sleep(5)
    execution=read('reports/run9_checks_execution.json')
    assert execution['status']=='PASS' and execution['source_unchanged']
    # Documentation-only revision: keep the already verified native/Web artifacts.
    if '--source-only' not in sys.argv:
        run('tools/build_content_ledger.py')
        run('tools/finalize_rc.py','--preservation-only')
        run('reports/run9_endings_review.py')
        # Repackage after the final README explicitly preserves the asset ledger's
        # missing provenance/conditions evidence. Runtime source remains frozen.
        run('tools/export_native.py')
        run('tools/export_web.py')
        assert sha('build/run9-rc1/linux/table-tennis.x86_64')==read('reports/run9_linux_standalone.json')['files']['table-tennis.x86_64']
        assert sha('build/run9-rc1/linux/table-tennis.pck')==read('reports/run9_linux_standalone.json')['files']['table-tennis.pck']
        # The README changes the ZIP hash, not either executed file. Keep original
        # standalone-test provenance and bind its exact files to the final ZIP.
        linux=next(x for x in read('reports/native_export.json')['packages'] if x['platform']=='linux')
        old=read('reports/run9_linux_standalone.json')
        old.update(final_archive_sha256=linux['archive']['sha256'],final_archive_file_identity='Same executable and PCK bytes as the extracted files actually started; final ZIP differs only in documentation.')
        (ROOT/'reports/run9_linux_standalone.json').write_text(json.dumps(old,ensure_ascii=False,indent=2)+'\n')
    run('reports/run9_build_traceability.py','--final')
    checkpoint=read('reports/checks_in_progress.json')
    checkpoint['release_checkpoint']={'automatic':'PASS 23/23; full run interrupted by runtime restart; final resume retains 14 same-source completed stages and executes 9; M4 replays 35 completed years and runs 7 new + 18 independent years','rendering':'BLOCKED_ENVIRONMENT: 0 new PNGs; Xvfb socket restriction and missing ImageMagick for Linux capture','handoff':'reports/run9_visual_handoff.md','next_actions':['python3 tools/capture_rc.py','python3 tools/capture_linux.py','Review all 80 RC PNGs plus the Linux package home; record visual_review separately.'],'windows_execution':'NOT_RUN','browser_execution':'NOT_RUN','device_touch':'NOT_RUN'}
    (ROOT/'reports/checks_in_progress.json').write_text(json.dumps(checkpoint,ensure_ascii=False,indent=2)+'\n')
    run('reports/run9_finish_documents.py')
    run('tools/package_source.py')
    run('tools/finalize_rc.py')
    manifest=read('reports/run9_release_manifest.json')
    audits=[]
    for package in manifest['artifacts']:
        assert sha(package['path'])==package['sha256'] and (ROOT/package['path']).stat().st_size==package['bytes']
        with zipfile.ZipFile(ROOT/package['path']) as z:
            assert z.testzip() is None
            audit={'platform':package['platform'],'archive':package['path'],'bytes':package['bytes'],'sha256':package['sha256'],'zip_crc':'PASS'}
            if package['platform']=='source':
                source_manifest=read('reports/source_archive.json')
                assert set(z.namelist())==set(source_manifest['files'])
                for name,digest in source_manifest['files'].items():
                    assert hashlib.sha256(z.read(name)).hexdigest()==digest==sha(name),name
                load=lambda name:json.loads(z.read(name))
                counts={n:len(load('data/'+n+'.json')['items']) for n in ['characters','routes','relationships','skills']}
                counts['targets']=len(load('data/annual_rules.json')['items'][0]['owners'])
                counts['events']=sum(len(load(name)['events']) for name in z.namelist() if name.startswith('game/content/story/') and name.endswith('.json'))
                assert counts=={'characters':30,'routes':48,'relationships':53,'skills':24,'targets':24,'events':513}
                art=[x for x in load('game/assets/ASSET_MANIFEST.json')['items'] if x['status']=='production'];assert len(art)==31
                for item in art:assert hashlib.sha256(z.read(item['path'])).hexdigest()==item['sha256'],item['path']
                audit.update(source_entry_hashes='PASS',source_file_count=len(source_manifest['files']),counts=counts,production_images=31,image_raw_hashes='PASS',tested_source_digest=source_manifest['tested_source_digest'])
            else:
                names=[name for name in z.namelist() if name.endswith('.pck')];assert len(names)==1
                packed=hashlib.sha256(z.read(names[0])).hexdigest()
                original='build/run9-rc1/web/index.pck' if package['platform']=='web' else 'build/run9-rc1/'+package['platform']+'/table-tennis.pck'
                assert packed==sha(original)
                log='reports/'+package['platform']+'_package_probe.log'
                text=(ROOT/log).read_text()
                for marker in ['PACKAGE_ART_PASS 31','PACKAGE_COUNTS_PASS characters=30 targets=24 routes=48 relationships=53 skills=24 events=513','PACKAGE_CONTENT_PASS 513']:assert marker in text,log
                audit.update(pck_sha256=packed,pck_matches_probed_file=True,pck_probe_log=log,pck_probe_log_sha256=sha(log),production_images=31,counts={'characters':30,'targets':24,'routes':48,'relationships':53,'skills':24,'events':513},scope='PCK loaded by Linux Godot editor; Windows/Web executable environment verification is NOT_RUN')
            audits.append(audit)
    result={'status':'PASS','timestamp_utc':datetime.now(timezone.utc).isoformat(),'scope':'Final local ZIP CRC, entry hashes, real PCK evidence binding and source counts; not all-environment or visual certification.','artifacts':audits}
    (ROOT/'release/CONTENTS-run9-rc1.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    (ROOT/'release/SHA256SUMS-run9-rc1.txt').write_text(''.join(p['sha256']+'  '+Path(p['path']).name+'\n' for p in manifest['artifacts']))
    manifest.update(content_audit='release/CONTENTS-run9-rc1.json',content_audit_sha256=sha('release/CONTENTS-run9-rc1.json'),checksums='release/SHA256SUMS-run9-rc1.txt')
    (ROOT/'reports/run9_release_manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    subprocess.run(['git','diff','--check'],cwd=ROOT,check=True)
    print('RUN9 LOCAL RC FINALIZATION PASS; VISUAL REVIEW BLOCKED; WINDOWS/BROWSER/TOUCH NOT_RUN',flush=True)

if __name__=='__main__':main()
