"""Bind a one-line numeric fix to actual save probes; never restamp old execution hashes."""
from pathlib import Path
import hashlib,json,subprocess,sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools'))
from run_checks import source_files,ENGINE
def read(p):return json.loads((ROOT/p).read_text())
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()
before=read('reports/m4_2_save_fix/checks.json')['source_files']
original=(ROOT/'reports/m4_2_save_fix/story_resolver.gd').read_text()
old='result.get("winner") in [0, 1]'
new='(result.get("winner") == 0 or result.get("winner") == 1)'
assert original.count(old)==1 and sha('reports/m4_2_save_fix/story_resolver.gd')==before['game/src/domain/story_resolver.gd']
assert (ROOT/'game/src/domain/story_resolver.gd').read_text()==original.replace(old,new,1)
after=source_files()
changed={p for p in set(before)|set(after) if before.get(p)!=after.get(p)}
assert changed=={'game/src/domain/story_resolver.gd','game/tests/m4_runner.gd','tools/run_checks.py'},changed
# Only C15 authored scenes use the new encounter fact. Other manuscripts are byte-identical.
for p in (ROOT/'game/content/story').glob('*.json'):
 assert sha(str(p.relative_to(ROOT)))==before[str(p.relative_to(ROOT))]
 if 'encounter.' in p.read_text():assert p.stem=='C15'
for pattern in ['normal','both_absent','manager']:
 d=read('reports/m3_annual_'+pattern+'.json')
 assert not any(k.startswith('EV_C15') for k in d['completed_events'])
command=[ENGINE,'--headless','--path','game','--script',str(ROOT/'reports/m4_2_save_fix/probe.gd')]
r=subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=180)
(ROOT/'reports/m4_2_save_fix/probe.log').write_text(r.stdout)
assert r.returncode==0 and 'RESULT PASS' in r.stdout and 'SCRIPT ERROR' not in r.stdout,r.stdout
probe=read('reports/m4_2_save_fix/probe.json');assert probe['status']=='PASS' and len(probe['captures'])==24
result={'status':'PASS','scope':'Only numeric winner membership changes; all integer winner behavior is preserved and parsed numeric winners restore the actual stored text. C15 annuals must rerun; other routes retain original execution hashes and replay their real final-chapter saves.','before_source_files':before,'after_source_files':after,'changed_files':sorted(changed),'unchanged_route_owners':['C02','C03','C04','C06','C07','C08','C09','C10','C11','C12','C13'],'affected_owner':'C15','probe_files':{p:sha(p) for p in ['reports/m4_2_save_fix/probe.gd','reports/m4_2_save_fix/verify.py']},'probe_report':'reports/m4_2_save_fix/probe.json','command':command,'content_version':read('game/content/master/manifest.json')['content_version']}
(ROOT/'reports/m4_2_save_fix/compatibility.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print('Verified one-line numeric fix; 24 real final-chapter saves; C15 excluded from annual reuse')
