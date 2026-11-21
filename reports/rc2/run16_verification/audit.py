from pathlib import Path
from collections import Counter
import subprocess,json
from fontTools.ttLib import TTFont

def read(path):
    return json.loads(Path(path).read_text())

base='be84165'
paths=sorted(Path('game/content/story').glob('*.json'))
events={e['event_id']:e for p in paths for e in read(p)['events']}
old={e['event_id']:e for p in paths for e in json.loads(subprocess.check_output(['git','show',f'{base}:{p}']))['events']}
owners=[f'C{i:02}' for i in range(2,26)]
suffixes=[f'DATE_{mode}_{i:02}' for mode in ('R','F') for i in (1,2)]+[f'{period}_{i:02}' for period in ('LOVER','BUDDY') for i in (1,2,3)]
individual={f'EV_{cid}_{suffix}' for cid in owners for suffix in suffixes}
shared={f'EV_SEASON_{i:02}' for i in range(1,15)} | {'EV_YOUTH_CALENDAR_INTRO','NEWTEAM_START','EV_YOUTH_OUTING_INTRO','ALBUM_YEAR','EV_YOUTH_LOVER_NOTICE','EV_YOUTH_BUDDY_NOTICE'}
assert set(events)>=individual | shared
assert len(set(events)-individual-shared)==513
assert set(old)<=set(events) and len(events)-len(old)==52
changes=[e for e in old if old[e]!=events[e]]
assert set(changes)=={'EV_SEASON_06'}|{f'EV_C{i}_END_{mode}' for i in range(21,26) for mode in ('R','F')}
assert all(old[e]=={**events[e], 'result_variants':events[e]['result_variants'][:-2]} for e in changes if e!='EV_SEASON_06')
festival=events['EV_SEASON_06']
assert all(festival['cameos'][cid]==values for cid,values in old['EV_SEASON_06']['cameos'].items())
assert all(festival[k]==v for k,v in old['EV_SEASON_06'].items() if k not in ('characters','cameos'))
g=read('data/outing_dialogue.json')['items']
old_short=json.loads(subprocess.check_output(['git','show',f'{base}:data/outing_dialogue.json']))['items']
assert all(next(x for x in g if x['id']==e['id'])['legacy_c05_lines']==e['lines'] for e in old_short)
chars=set()
def add_text(v):
 if isinstance(v,dict):
  for key, val in v.items():
   if key in {'text','label','title'} and isinstance(val,str):chars.update(val)
   else:add_text(val)
 if isinstance(v,list):
  for item in v:add_text(item)
for e in events.values():add_text(e)
add_text(g)
cmap=TTFont('game/assets/fonts/ClubSans.otf').getBestCmap()
missing=sorted(c for c in chars if not c.isspace() and ord(c) not in cmap)
assert not missing,missing
print(f'PASS baseline={len(old)}, addition={len(events)-len(old)}, total={len(events)}')
print(f'PASS RC1=513 individual={len(individual)} {dict(Counter(events[e]["type"] for e in sorted(individual)))} shared={len(shared)}')
print('PASS prior event IDs retained, edits limited to 10 ending inserts and the 24 new festival branches')
print(f'PASS festival={len(festival["cameos"])} owners × 2 branches, existing 24 preserved')
print(f'PASS short IDs={len(g)}, legacy variations retained={len(old_short)}, included in authored count=0')
print(f'PASS font cmap characters in story and shorts={len(chars)} missing={len(missing)}')
print('NOTICE body/choice lengths',[(x,sum(len(t['text']) for t in events[x]['lines']),sum(len(c['label'])+sum(len(t['text']) for t in c['response_lines']) for c in events[x]['choices'])) for x in sorted(shared) if x.endswith('_NOTICE')])
print('Period lengths',[(c,min(ns),max(ns)) for c in owners[-5:] for ns in [[sum(len(t['text']) for t in events[e]['lines']) for e in individual if e.startswith(f'EV_{c}_') and events[e]['type'] in ('lover','buddy')]]])
