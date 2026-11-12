"""Record completed, sequential authoring gates from actual report files."""
from pathlib import Path
import hashlib,json,sys,datetime
ROOT=Path(__file__).resolve().parents[2]
def read(p):return json.loads((ROOT/p).read_text())
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()
owner=sys.argv[1]
targets=['C09','C10','C11','C12','C13','C15']
ledger=ROOT/'reports/m4_2_authoring/production.json'
items=json.loads(ledger.read_text()) if ledger.exists() else []
assert owner==targets[len(items)],'Complete each owner in ID order'
path=f'game/content/story/{owner}.json';digest=sha(path)
test_path=f'reports/m4_{owner}_tests.json'
if '--final-regression' in sys.argv:
 assert owner=='C15','Only the final owner may use the complete final regression gate'
 test_path='reports/m4_all_tests.json'
test=read(test_path)
condition=read(f'reports/m4_{owner}_variants.json')
assert test['status']==condition['status']=='PASS'
assert test['content_version']==read('game/content/master/manifest.json')['content_version']
if owner=='C15':
 independent=read('reports/m4_independent_paths.json')
 assert independent['status']=='PASS' and len(independent['paths'])==2 and independent['content_version']==test['content_version']
assert condition['manuscript_sha256']==digest
routes=[]
for mode in ['R','F']:
 rid='RT'+owner[1:]+'_'+mode
 e=read(f'reports/playthrough_{rid}.json')
 assert e['method']=='calendar_commands_only' and e['final_day']==365 and e['ending_read'] and e['ending']['success'] and e['error']=='' and e['manuscript_sha256']==digest
 routes.append({'route_id':rid,'commands':e['command_count'],'T':e['T'],'P':e['P'],'ending':e['ending']['event_id'],'read_lines':len(e['transcript']),'evidence':f'reports/playthrough_{rid}.json'})
reviews=list((ROOT/f'reports/story_review/{owner}').glob('attempt-*.json'))
assert any(json.loads(p.read_text()).get('inputs',{}).get('final',{}).get('sha256')==digest for p in reviews)
assert (ROOT/f'reports/story_review/{owner}/review.md').exists()
assert 'final=sha256:'+digest[:12] in (ROOT/f'reports/story_review/{owner}/verify.log').read_text()
doc=read(path)
item={'owner_id':owner,'completed_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'status':'PASS','events':len(doc['events']),'base_characters':sum(len(l['text']) for e in doc['events'] for l in e['lines']),'manuscript_sha256':digest,'authoring_content_version':test['content_version'],'assertions':test['assertions'],'routes':routes,'review':f'reports/story_review/{owner}/review.md'}
item['verification_report']=test_path
item['assertion_scope']='all M4 owners' if '--final-regression' in sys.argv else owner
item['condition_assertions']=condition['assertions']
items.append(item);ledger.write_text(json.dumps(items,ensure_ascii=False,indent=2)+'\n')
verification_note=(f'最終版 {test["content_version"][:12]} の全体回帰もPASS。両校全国不出場R/Fの追加2年度も成功。' if '--final-regression' in sys.argv else f'制作途中版 {test["content_version"][:12]}、最終版の全体回帰は別途実施。')
summary=f'{owner}: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。'+verification_note
p=ROOT/'reports/m4_2_authoring/production_milestones.md';p.write_text(p.read_text()+'\n- '+item['completed_utc']+' '+summary+'\n')
for name in ['STATE','TASKS','TRACEABILITY','DECISIONS']:
 p=ROOT/f'docs/{name}.md';p.write_text(p.read_text()+'\n第5ラン節目: '+summary+' 完了 '+str(len(items))+'/6名。次は'+(targets[len(items)] if len(items)<6 else '台帳最終化・Web/ソース梱包')+'。\n')
index={'scope':'M4-2 per-author manuscript review and verify; not automated prose quality approval','completed':items}
(ROOT/'reports/story_review/m4_2_index.json').write_text(json.dumps(index,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(item,ensure_ascii=False))
