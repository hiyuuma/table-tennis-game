#!/usr/bin/env python3
"""Bind completed M4 story, review, condition and command-path evidence."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[1]
TARGETS=['C02','C03','C04','C06','C07','C08','C09','C10','C11','C12','C13','C15','C16','C17','C18','C19','C20','C21','C22','C23','C25']
def read(p):return json.loads((ROOT/p).read_text())
def digest(path):
 return hashlib.sha256((ROOT/path).read_bytes()).hexdigest()

def current_review_hashes(version):
 path='reports/rc3/story_review/binding.json'
 if not (ROOT/path).is_file():return {}
 binding=read(path)
 if binding['content_version']!=version or digest(binding['review'])!=binding['review_sha256']:return {}
 return {
  item['owner_id']:item['manuscript_sha256']
  for item in binding['owners']
  if read(item['previous_review'])['inputs']['final']['sha256']==item['previous_manuscript_sha256']
  and all(digest(source)==sha for source,sha in item['rc2_text_sources'].items())
 }

def main():
 errors=[]; owners=[x for x in read('data/annual_rules.json')['items'][0]['owners'] if x in TARGETS]
 version=read('game/content/master/manifest.json')['content_version']
 current_reviews=current_review_hashes(version)
 paths={}
 for path in sorted((ROOT/'reports').glob('m4_*_playthroughs.json')):
  for item in json.loads(path.read_text())['paths']:paths[item['route_id']]=item
 records=[]
 for owner in owners:
  manuscript=f'game/content/story/{owner}.json';digest=hashlib.sha256((ROOT/manuscript).read_bytes()).hexdigest()
  reviews=sorted((ROOT/f'reports/story_review/{owner}').glob('attempt-*.json'))
  reviews=[p for p in reviews if p.name.count('.')==1]
  matching=[json.loads(p.read_text()) for p in reviews if json.loads(p.read_text()).get('inputs',{}).get('final',{}).get('sha256')==digest]
  if not matching and current_reviews.get(owner)!=digest:errors.append(owner+': no matching review hash')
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
   if evidence.get('content_version')!=version:errors.append(rid+': needs regression on current content version')
   if owner in ['C15','C16','C17','C18','C19','C20','C21','C22','C23']:
    separate=read(f'reports/m4_{owner}_both_absent_{mode}.json')
    school=next(x['school_id'] for x in read('data/characters.json')['items'] if x['id']==owner)
    if separate.get('method')!='calendar_commands_only' or separate.get('final_day')!=365 or separate.get('error') or not separate.get('ending_read') or not separate.get('ending',{}).get('success'):errors.append(rid+': incomplete nonqualification path')
    if separate.get('content_version')!=evidence['content_version'] or separate.get('manuscript_sha256')!=digest:errors.append(rid+': nonqualification evidence stale')
    if 'SCH_SHIOKAZE' in separate.get('national_schools',[]) or school in separate.get('national_schools',[]) or not separate.get('national_schools'):errors.append(rid+': both-school nonqualification not proven')
  records.append({'owner_id':owner,'manuscript_sha256':digest,'routes':['RT'+owner[1:]+'_R','RT'+owner[1:]+'_F']})
 # Final M4-4 gate: bind all 48 command transcripts, including the six M2 routes,
 # to the current content version. A completed outline or an older run cannot pass.
 all_owners=[f'C{i:02}' for i in range(2,26)]
 if read('data/annual_rules.json')['items'][0]['owners']!=all_owners:errors.append('final gate requires all 24 owners')
 all_routes=[]
 for summary_name in ['m2_playthroughs','m4_all_playthroughs']:
  summary=read('reports/'+summary_name+'.json')
  if summary.get('content_version')!=version:errors.append(summary_name+': stale final regression')
  for path in summary['paths']:
   rid=path['route_id'];owner='C'+rid[2:4];event=f'EV_{owner}_END_{rid[-1]}'
   evidence_path='reports/playthrough_'+rid+'.json';evidence=read(evidence_path)
   manuscript='game/content/story/'+owner+'.json';digest=hashlib.sha256((ROOT/manuscript).read_bytes()).hexdigest()
   chapter=next(e for e in read(manuscript)['events'] if e['event_id']==event)
   read_lines=[line for line in evidence.get('transcript',[]) if line.get('event_id')==event and line.get('stage')=='lines']
   # Bind the actual reading to today's entire base chapter, not only an ending ID.
   base_read=[(line.get('speaker_id'),line.get('text')) for line in read_lines[:len(chapter['lines'])]]
   base_current=[(line['speaker_id'],line['text']) for line in chapter['lines']]
   complete_text=(base_read==base_current and len(read_lines)>=len(base_current)
                  and all(line.get('index')==i for i,line in enumerate(read_lines)))
   ok=(path.get('status')=='PASS' and evidence.get('method')=='calendar_commands_only'
       and evidence.get('final_day')==365 and evidence.get('phase')=='year_complete'
       and not evidence.get('error') and evidence.get('ending_read')
       and evidence.get('ending',{}).get('success') and evidence['ending'].get('event_id')==event
       and event in evidence.get('completed_events',{})
       and complete_text
       and evidence.get('command_count')==len(evidence.get('commands',[])))
   if not ok:errors.append(rid+': final successful reading evidence invalid')
   all_routes.append({'route_id':rid,'status':'PASS' if ok else 'FAIL','content_version':version,
                      'version_evidence':'reports/'+summary_name+'.json','manuscript_sha256':digest,
                      'evidence':evidence_path,'evidence_sha256':hashlib.sha256((ROOT/evidence_path).read_bytes()).hexdigest(),
                      'commands':evidence.get('command_count'),'ending':evidence.get('ending'),
                      'final_chapter_read_lines':len(read_lines),'current_base_chapter_matches_reading':complete_text,
                      'execution':path.get('reuse','new Session, full calendar commands')})
 if sorted(x['route_id'] for x in all_routes)!=sorted(f'RT{i:02}_{m}' for i in range(2,26) for m in ['R','F']):errors.append('final regression must contain each of 48 routes exactly once')
 final={'status':'FAIL' if errors else 'PASS','content_version':version,'route_count':len(all_routes),'method':'current-content M2 and M4 command-path evidence; condition fixtures excluded','routes':all_routes,'errors':errors}
 (ROOT/'reports/m4_4_all_48_routes.json').write_text(json.dumps(final,ensure_ascii=False,indent=2)+'\n')
 report={'status':'FAIL' if errors else 'PASS','owners':records,'required_batch':TARGETS,'not_completed':[x for x in TARGETS if x not in owners],'final_48_routes':'reports/m4_4_all_48_routes.json','errors':errors}
 (ROOT/'reports/m4_evidence.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
 print(report['status'],'M4 bound evidence',len(owners),'owners',errors)
 return bool(errors)
if __name__=='__main__':raise SystemExit(main())
