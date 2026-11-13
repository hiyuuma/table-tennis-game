"""Index additional annual T/P evidence without changing the original 48-route ledger."""
from pathlib import Path
from datetime import datetime, timezone
import json,hashlib
ROOT=Path(__file__).resolve().parents[1]
def read(p):return json.loads((ROOT/p).read_text())
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()

def main():
    checks=read('reports/checks.json')
    assert len(checks['checks'])==23 and all(x['status']=='PASS' for x in checks['checks'])
    version=read('game/content/master/manifest.json')['content_version']
    all48=read('reports/m4_4_all_48_routes.json');assert all48['status']=='PASS' and all48['route_count']==48
    independent=read('reports/m4_independent_paths.json');supplement=read('reports/run9_independent/m4_independent_paths.json')
    assert independent['status']=='PASS' and len(independent['paths'])==18
    assert supplement['status']=='PASS' and len(supplement['paths'])==2
    assert read('reports/run9_independent/result.json')['status']=='PASS'
    paths=[(x['evidence'],'normal_48_routes') for x in all48['routes']]
    paths += [(x['evidence'],'both_schools_absent') for x in independent['paths']+supplement['paths']]
    verified={}
    for path,kind in paths:
        e=read(path);end=e['ending'];owner=end['owner_id'];mode='R' if end['mode']=='romance' else 'F';rid='RT'+owner[1:]+'_'+mode
        manuscript='game/content/story/'+owner+'.json'
        assert e['method']=='calendar_commands_only' and e['final_day']==365 and e['phase']=='year_complete' and e['ending_read'] and end['success'] and not e['error'],path
        if 'content_version' in e:assert e['content_version']==version,path
        if 'manuscript_sha256' in e:assert e['manuscript_sha256']==sha(manuscript),path
        chapter=next(x for x in read(manuscript)['events'] if x['event_id']==end['event_id'])
        transcript=[x for x in e['transcript'] if x['event_id']==end['event_id'] and x['stage']=='lines']
        assert len(transcript)>=len(chapter['lines']) and all(x['index']==i for i,x in enumerate(transcript)),path
        assert [(x['speaker_id'],x['text']) for x in transcript[:len(chapter['lines'])]]==[(x['speaker_id'],x['text']) for x in chapter['lines']],path
        expected=f'EN_{owner}_{mode}_SUCCESS_{end["T"]}_{end["P"]}'
        assert end['id']==expected,path
        verified.setdefault(expected,[]).append({'route_id':rid,'kind':kind,'evidence':path,'sha256':sha(path),'ending':end,'read_lines':len(transcript),'base_chapter_matches':True})
    ledger=read('reports/ending_ledger.json');slots=[]
    for slot in ledger['slots']:
        evidence=verified.get(slot['success_ending_id'],[])
        slots.append({'route_id':slot['route_id'],'T':slot['T'],'P':slot['P'],'ending_id':slot['success_ending_id'],'content_status':slot['content_status'],'calendar_reachability':'PASS' if evidence else 'UNRESOLVED','evidence':evidence})
    assert len(slots)==576 and sum(bool(x['evidence']) for x in slots)==len(verified)
    report={'status':'PASS','scope':'Evidence index, not all-branch completion; no condition fixtures counted as annual reachability','timestamp_utc':datetime.now(timezone.utc).isoformat(),'source_digest':checks['source_digest'],'content_version':version,'normal_routes':48,'independent_annual_examples':20,'unique_success_TP_slots_reached':len(verified),'nominal_slots':576,'unresolved_slots':576-len(verified),'not_authored':0,'impossible_proven':0,'base_ledger':'reports/ending_ledger.json','base_ledger_note':'Original generator binds only 48 main route examples and therefore shows 528 unresolved. This supplementary review additionally binds the 20 nonqualification examples.','slots':slots}
    (ROOT/'reports/run9_ending_reachability.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print({k:v for k,v in report.items() if k!='slots'})

if __name__=='__main__':main()
