from pathlib import Path
from datetime import datetime,timezone
import json
root=Path(__file__).resolve().parents[1]
def read(p):return json.loads((root/p).read_text())
execution=read('reports/run9_checks_execution.json')
start=datetime.fromisoformat(execution.get('full_run_started_utc',execution['started_utc'])).timestamp()
checkpoint=read('reports/checks_in_progress.json')
chars={x['id']:x['name'] for x in read('data/characters.json')['items']}
def completed(pattern):
    found=[];failed=[]
    for p in (root/'reports').glob(pattern):
        if p.stat().st_mtime<start:continue
        try:r=json.loads(p.read_text())
        except (OSError,json.JSONDecodeError):continue
        if r.get('final_day')==365 and not r.get('error') and r.get('ending_read') and r.get('ending',{}).get('success'):
            e=r['ending'];found.append((p.stat().st_mtime,p.name,chars[e['owner_id']],e['mode']))
        else:failed.append(p.name)
    return sorted(found),failed
normal,bad=completed('playthrough_RT*.json');independent,bad_independent=completed('m4_C*_both_absent_*.json')
print(json.dumps({'time':datetime.now(timezone.utc).isoformat(),'checks_completed':len(checkpoint['checks']),'checks_passed':sum(x['status']=='PASS' for x in checkpoint['checks']),'check_failures':[x['name'] for x in checkpoint['checks'] if x['status']!='PASS'],'stage':checkpoint['current_stage'],'normal_years':str(len(normal))+'/48','latest':normal[-2:],'independent_years':str(len(independent))+'/18 (+ C14 2 supplementary PASS)','incomplete_evidence':bad+bad_independent,'execution':read('reports/run9_checks_execution.json')['status']},ensure_ascii=False))
