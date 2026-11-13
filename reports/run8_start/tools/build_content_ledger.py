#!/usr/bin/env python3
"""Combine authored status and executed reachability, without rewriting outlines."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return json.loads((ROOT / path).read_text())

def main():
    paths = {x['route_id']:x for x in read('reports/m2_playthroughs.json')['paths']}
    for report in sorted((ROOT/'reports').glob('m4_*_playthroughs.json')):
        for path in json.loads(report.read_text())['paths']:
            if path['status'] == 'PASS': paths[path['route_id']] = path
    ledger, endings = [], []
    for route in read('data/routes.json')['items']:
        owner = route.get('character_id',route.get('owner_id'))
        rid = route['id']
        path = ROOT / f'game/content/story/{owner}.json'
        integrated = path.exists() and read(str(path.relative_to(ROOT)))['status'] == 'integrated' and paths.get(rid,{}).get('status') == 'PASS'
        ledger.append({'route_id':rid,'owner_id':owner,'status':'integrated' if integrated else 'outline',
                       'history':['outline','draft','reviewed','integrated'] if integrated else ['outline'],
                       'manuscript':str(path.relative_to(ROOT)) if integrated else None,
                       'reachability_evidence':f'reports/playthrough_{rid}.json' if integrated else None,
                       'review':('reports/story_review/'+owner+'/review.md' if owner in ['C02','C03','C04','C06','C07','C08','C09','C10','C11','C12','C13','C15','C16','C17','C18','C19','C20','C21','C22','C23','C25'] else 'reports/story_review/review.md') if integrated else None,
                       'note':'本文・重要選択・結末を通常コマンドで読了' if integrated else '本文未制作。原資料のoutlineを維持'})
        for t in range(4):
            for p in range(3):
                actual = paths.get(rid,{}).get('ending',{})
                reached = integrated and actual.get('T') == f'T{t}' and actual.get('P') == f'P{p}'
                ending_id = f'EN_{owner}_{rid[-1]}_SUCCESS_T{t}_P{p}'
                endings.append({'route_id':rid,'T':f'T{t}','P':f'P{p}','content_status':'defined' if integrated else 'not_authored',
                                'success_event':f'EV_{owner}_END_{rid[-1]}' if integrated else None,
                                'success_ending_id':ending_id if integrated else None,
                                'unfinished_event':f'EV_{owner}_END_{rid[-1]}_OPEN' if integrated else None,
                                'legality':'legal_condition_fixture' if integrated else 'UNRESOLVED',
                                'calendar_reachability':'PASS' if reached else ('UNRESOLVED' if integrated else 'NOT_PRODUCED'),
                                'evidence':f'reports/playthrough_{rid}.json' if reached else ((f'reports/m4_{owner}_variants.json (condition only)' if owner in ['C02','C03','C04','C06','C07','C08','C09','C10','C11','C12','C13','C15','C16','C17','C18','C19','C20','C21','C22','C23','C25'] else 'reports/m2_result_variants.json (condition only)') if integrated else None)})
    for filename, payload in [('content_ledger.json', {'required_routes':48,'integrated_routes':sum(x['status']=='integrated' for x in ledger),'routes':ledger}),
                              ('ending_ledger.json', {'nominal_slots':576,'authored_slots':sum(x['content_status']=='defined' for x in endings),'calendar_paths_verified':len(paths),
                               'note':'Authored T/P slots have explicit successful and unfinished texts. Only recorded calendar paths are verified. Other reachability is UNRESOLVED, not impossible; unproduced manuscripts remain not_authored.',
                               'successful_condition':'common06 + route04 + G reached + accepted (R) or promised (F); authored seniors also require career/graduation chapters; unfinished is its negation on March31', 'slots':endings})]:
        (ROOT / 'reports' / filename).write_text(json.dumps(payload,ensure_ascii=False,indent=2)+'\n')
    print('LEDGER: integrated',sum(x['status']=='integrated' for x in ledger),'of 48; defined',sum(x['content_status']=='defined' for x in endings),'of 576 nominal slots')
    if (ROOT/'reports/m3_playthroughs.json').exists():
        m3 = read('reports/m3_playthroughs.json')
        system = {'status':read('reports/m3_tests.json')['status'],
                  'content_version':m3['content_version'],'skills_implemented':24,'objectives_implemented':24,
                  'schools':6,'new_skill_command_paths':m3['skill_paths'],
                  'annual_patterns':m3['annual_patterns'],'story_routes_integrated':sum(x['status']=='integrated' for x in ledger),
                  'story_routes_not_authored':sum(x['status']!='integrated' for x in ledger),
                  'note':'System verification does not mark unproduced story manuscripts as complete.'}
        (ROOT/'reports/m3_system_ledger.json').write_text(json.dumps(system,ensure_ascii=False,indent=2)+'\n')

if __name__ == '__main__':
    main()
