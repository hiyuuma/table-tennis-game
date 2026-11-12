"""Append a sequential production milestone only from completed real evidence."""
from pathlib import Path
import datetime,hashlib,json,shutil,sys
ROOT=Path(__file__).resolve().parents[2]
def read(p):return json.loads((ROOT/p).read_text())
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()
targets=['C21','C22','C23','C25']
owner=sys.argv[1]
ledger=ROOT/'reports/m4_4_authoring/production.json'
items=json.loads(ledger.read_text()) if ledger.exists() else []
assert owner==targets[len(items)],'Finish each person before starting the next'
manuscript=f'game/content/story/{owner}.json';digest=sha(manuscript)
test_path=f'reports/m4_{owner}_tests.json'
test=read(test_path);condition=read(f'reports/m4_{owner}_variants.json')
version=read('game/content/master/manifest.json')['content_version']
assert test['status']==condition['status']=='PASS' and test['content_version']==version
assert condition['manuscript_sha256']==digest
routes=[]
for mode in ['R','F']:
 rid=f'RT{owner[1:]}_{mode}'
 p=f'reports/playthrough_{rid}.json';e=read(p)
 assert e['method']=='calendar_commands_only' and e['final_day']==365 and e['ending_read'] and e['ending']['success'] and not e['error']
 assert e['content_version']==version and e['manuscript_sha256']==digest
 item={'route_id':rid,'commands':e['command_count'],'T':e['T'],'P':e['P'],'ending':e['ending']['event_id'],'read_lines':len(e['transcript']),'evidence':p}
 if owner!='C25':
  independent=read(f'reports/m4_{owner}_both_absent_{mode}.json')
  assert independent['final_day']==365 and independent['ending_read'] and independent['ending']['success'] and not independent['error']
  assert independent['content_version']==version and independent['manuscript_sha256']==digest
  school=next(x['school_id'] for x in read('data/characters.json')['items'] if x['id']==owner)
  assert 'SCH_SHIOKAZE' not in independent['national_schools'] and school not in independent['national_schools']
  item.update(both_absent_evidence=f'reports/m4_{owner}_both_absent_{mode}.json',both_absent_commands=independent['command_count'])
 routes.append(item)

review=ROOT/f'reports/story_review/{owner}'
assert any(json.loads(p.read_text()).get('inputs',{}).get('final',{}).get('sha256')==digest for p in review.glob('attempt-*.json'))
assert (review/'review.md').exists() and 'final=sha256:'+digest[:12] in (review/'verify.log').read_text()
d=read(manuscript)
item={'owner_id':owner,'completed_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'status':'PASS','events':len(d['events']),'base_characters':sum(len(l['text']) for e in d['events'] for l in e['lines']),'manuscript_sha256':digest,'authoring_content_version':version,'assertions':test['assertions'],'condition_assertions':condition['assertions'],'verification_report':test_path,'routes':routes,'review':f'reports/story_review/{owner}/review.md'}
dest=ROOT/f'reports/m4_4_authoring/{owner}';dest.mkdir(exist_ok=True)
evidence_paths=[test_path,f'reports/m4_{owner}_playthroughs.json',f'reports/m4_{owner}_variants.json']
for mode in ['R','F']:
 evidence_paths += [f'reports/playthrough_RT{owner[1:]}_{mode}.json',f'reports/m4_capture_RT{owner[1:]}_{mode}.json']
 if owner!='C25':evidence_paths.append(f'reports/m4_{owner}_both_absent_{mode}.json')
if owner!='C25':evidence_paths.append('reports/m4_independent_paths.json')
for p in evidence_paths:
 shutil.copy2(ROOT/p,dest/Path(p).name)
item['production_evidence']={str(p.relative_to(ROOT)):sha(str(p.relative_to(ROOT))) for p in dest.iterdir()}
items.append(item);ledger.write_text(json.dumps(items,ensure_ascii=False,indent=2)+'\n')
summary=f'{owner}: {item["events"]}イベント。R/F通常年度{'' if owner=='C25' else 'と両校全国不出場R/Fの計4年度'}でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 {version[:12]}。最終版の全体回帰は別途実施。'
for p in [ROOT/'reports/m4_4_authoring/production_milestones.md']+[ROOT/f'docs/{name}.md' for name in ['STATE','TASKS','TRACEABILITY','DECISIONS']]:
 p.write_text(p.read_text()+f'\n第7ラン節目: {summary} 完了 {len(items)}/4名。次は'+(targets[len(items)] if len(items)<len(targets) else '全体回帰・撮影準備・配布更新')+'。\n')
(ROOT/'reports/story_review/m4_4_index.json').write_text(json.dumps({'scope':'M4-4 sequential authoring and review; not automatic prose-quality approval','completed':items},ensure_ascii=False,indent=2)+'\n')
print(summary)
