"""Verify the type guard without repeating completed valid-state annuals."""
from pathlib import Path
import hashlib,json,subprocess,sys
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools'))
from run_checks import source_files,ENGINE
def read(p):return json.loads((ROOT/p).read_text())
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()
before=read('reports/m4_2_type_guard/checks.json')['source_files']
original=(ROOT/'reports/m4_2_type_guard/story_resolver.gd').read_text()
old='and (result.get("winner") == 0 or result.get("winner") == 1)'
new='and typeof(result.get("winner")) in [TYPE_INT, TYPE_FLOAT] and (result.get("winner") == 0 or result.get("winner") == 1)'
assert sha('reports/m4_2_type_guard/story_resolver.gd')==before['game/src/domain/story_resolver.gd']
assert original.count(old)==1 and (ROOT/'game/src/domain/story_resolver.gd').read_text()==original.replace(old,new,1)
after=source_files()
changed={p for p in set(before)|set(after) if before.get(p)!=after.get(p)}
assert changed=={'game/src/domain/story_resolver.gd','tools/run_checks.py'},changed
assert all(x['status']=='PASS' for x in read('reports/m4_2_type_guard/checks.json')['checks'])
command=[ENGINE,'--headless','--path','game','--script',str(ROOT/'reports/m4_2_type_guard/probe.gd')]
r=subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=240)
(ROOT/'reports/m4_2_type_guard/probe.log').write_text(r.stdout)
assert r.returncode==0 and 'RESULT PASS' in r.stdout and 'SCRIPT ERROR' not in r.stdout,r.stdout
probe=read('reports/m4_2_type_guard/probe.json');assert probe['status']=='PASS' and len(probe['captures'])==24
result={'status':'PASS','scope':'The added type guard leaves every valid int/float winner unchanged and ignores nonnumeric values without exceptions. All 24 actual final-chapter saves restore identical text, state and RNG. Completed valid-state annuals and conditions are retained with their original source provenance.','before_source_files':before,'after_source_files':after,'changed_files':sorted(changed),'probe_files':{p:sha(p) for p in ['reports/m4_2_type_guard/probe.gd','reports/m4_2_type_guard/verify.py']},'probe_report':'reports/m4_2_type_guard/probe.json','content_version':read('game/content/master/manifest.json')['content_version']}
(ROOT/'reports/m4_2_type_guard/compatibility.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print('Verified numeric type guard: valid-state behavior unchanged; invalid types safely ignored; 24 actual save roundtrips')
