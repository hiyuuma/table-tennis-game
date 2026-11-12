#!/usr/bin/env python3
"""Bind completed M4 story, review, condition and command-path evidence."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[1]
TARGETS=['C02','C03','C04','C06','C07','C08','C09','C10','C11','C12','C13','C15','C16','C17','C18','C19','C20']
def read(p):return json.loads((ROOT/p).read_text())
def main():
 errors=[]; owners=[x for x in read('data/annual_rules.json')['items'][0]['owners'] if x in TARGETS]
 paths={}
 for path in sorted((ROOT/'reports').glob('m4_*_playthroughs.json')):
  for item in json.loads(path.read_text())['paths']:paths[item['route_id']]=item
 records=[]
 for owner in owners:
  manuscript=f'game/content/story/{owner}.json';digest=hashlib.sha256((ROOT/manuscript).read_bytes()).hexdigest()
  reviews=sorted((ROOT/f'reports/story_review/{owner}').glob('attempt-*.json'))
  reviews=[p for p in reviews if p.name.count('.')==1]
  matching=[json.loads(p.read_text()) for p in reviews if json.loads(p.read_text()).get('inputs',{}).get('final',{}).get('sha256')==digest]
  if not matching:errors.append(owner+': no matching review hash')
  if not (ROOT/f'reports/story_review/{owner}/verify.log').exists():errors.append(owner+': no verify output')
  if not (ROOT/f'reports/story_review/{owner}/review.md').exists():errors.append(owner+': no review decisions')
  for mode in ['R','F']:
   rid='RT'+owner[1:]+'_'+mode;p=paths.get(rid,{})
   evidence=read('reports/playthrough_'+rid+'.json')
   if p.get('status')!='PASS' or p.get('manuscript_sha256')!=digest:errors.append(rid+': path missing/stale')
   if evidence.get('method')!='calendar_commands_only' or evidence.get('final_day')!=365 or not evidence.get('ending_read') or not evidence.get('ending',{}).get('success'):errors.append(rid+': incomplete playthrough')
   if evidence.get('manuscript_sha256')!=digest:errors.append(rid+': transcript stale')
  condition=read(f'reports/m4_{owner}_variants.json')
  if not condition['method'].startswith('CONDITION_TEST_ONLY'):errors.append(owner+': condition classification')
  if condition.get('status')!='PASS' or condition.get('manuscript_sha256')!=digest:errors.append(owner+': condition result missing/stale')
  for mode in ['R','F']:
   rid='RT'+owner[1:]+'_'+mode
   evidence=read('reports/playthrough_'+rid+'.json')
   if evidence.get('content_version')!=read('game/content/master/manifest.json')['content_version']:errors.append(rid+': needs regression on current content version')
   if owner in ['C15','C16','C17','C18','C19','C20']:
    separate=read(f'reports/m4_{owner}_both_absent_{mode}.json')
    school=next(x['school_id'] for x in read('data/characters.json')['items'] if x['id']==owner)
    if separate.get('method')!='calendar_commands_only' or separate.get('final_day')!=365 or separate.get('error') or not separate.get('ending_read') or not separate.get('ending',{}).get('success'):errors.append(rid+': incomplete nonqualification path')
    if separate.get('content_version')!=evidence['content_version'] or separate.get('manuscript_sha256')!=digest:errors.append(rid+': nonqualification evidence stale')
    if 'SCH_SHIOKAZE' in separate.get('national_schools',[]) or school in separate.get('national_schools',[]) or not separate.get('national_schools'):errors.append(rid+': both-school nonqualification not proven')
  records.append({'owner_id':owner,'manuscript_sha256':digest,'routes':['RT'+owner[1:]+'_R','RT'+owner[1:]+'_F']})
 report={'status':'FAIL' if errors else 'PASS','owners':records,'required_batch':TARGETS,'not_completed':[x for x in TARGETS if x not in owners],'errors':errors}
 (ROOT/'reports/m4_evidence.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
 print(report['status'],'M4 bound evidence',len(owners),'owners',errors)
 return bool(errors)
if __name__=='__main__':raise SystemExit(main())
