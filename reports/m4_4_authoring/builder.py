"""Authoring aid: reuse M2 structure only. Runtime manuscripts are story/*.json."""
import json,copy
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def fact(k,v,op='eq'): return {'fact':k,'op':op,'value':v}
def allof(*v): return {'all':list(v)}
def lines(text):
 return [{'speaker_id':'NARRATOR' if w=='N' else w,'text':b,'expression_id':'placeholder','background_id':'BG_CODE_GYM'} for w,b in (r.split('|',1) for r in text.strip().splitlines())]
class Manuscript:
 def __init__(self,owner,senior=False):
  self.owner=owner;self.senior=senior;self.events={}
  def ids(v):
   if isinstance(v,str): return v.replace('C05',owner)
   if isinstance(v,list): return [ids(x) for x in v]
   if isinstance(v,dict): return {k:ids(x) for k,x in v.items()}
   return v
  self.doc=ids(json.loads((ROOT/'game/content/story/C05.json').read_text()));self.doc['status']='draft'
  for e in self.doc['events']:
   key=e['event_id'][len('EV_'+owner+'_'):]
   e.update(content_status='draft',lines=[],result_variants=[],characters=[],relationship_ids=[])
   for c in e['choices']: c.update(label='',response_lines=[],unavailable='前の選択と、信頼60・好意40を確認してください。')
   if senior and key in ['COMMON_01','COMMON_02','COMMON_03','COMMON_04','SKILL_01','SKILL_02']:
    e['window'].update(end='Y1-08-31',on_expire='expire_with_notice')
   if senior and key.startswith('END_'):
    s=e['requires']['all'][0]['all'][-1];(s['not'] if 'not' in s else s)['all'].append(fact('completed.EV_'+owner+'_GRADUATION_01',True))
   self.events[key]=e
 def event(self,k,title,text,rels=()):
  e=self.events[k];e.update(title=title,lines=lines(text),relationship_ids=list(rels));return e
 def choice(self,k,i,label,text,new_id=None):
  c=self.events[k]['choices'][i];c.update(label=label,response_lines=lines(text))
  if new_id:c['choice_id']=new_id
 def add(self,k,title,text,start,requires,rels=()):
  e=copy.deepcopy(self.events['COMMON_06']);e.update(event_id='EV_'+self.owner+'_'+k,title=title,type='message',requires=requires,lines=lines(text),effects=[],choices=[],result_variants=[],relationship_ids=list(rels),completion={'repeatable':False,'on_unavailable':'defer_with_reason','next_candidates':[]})
  e['window']={'start':start,'end':'Y2-03-30','on_expire':'reschedule_equivalent'};e['priority']=45
  self.doc['events'].append(e);self.events[k]=e;return e
 def group(self,k,group,branches):
  self.events[k]['result_variants'].append({'group':group,'variants':[{'requires':c,'lines':lines(t)} for c,t in branches]})
 def results(self,k,ts,ps,entries):
  self.group(k,'T',[(fact('summer.T','T'+str(i)),v) for i,v in enumerate(ts)])
  self.group(k,'P',[(fact('summer.P.'+self.owner,'P'+str(i)),v) for i,v in enumerate(ps)])
  self.group(k,'entry',[(fact('entry.'+self.owner,['not_entered','absent','bench'],'in'),entries[0]),(fact('entry.'+self.owner,'walkover'),entries[1]),(fact('entry.'+self.owner,'withdrawn'),entries[2]),(allof(),entries[3])])
 def career(self,k,texts): self.group(k,'career',[(fact('student.'+self.owner+'.career',v),t) for v,t in zip(['study','competition','work','undecided'],texts)])
 def save(self):
  for k,e in self.events.items():
   assert e['lines'] and all(c['label'] and c['response_lines'] for c in e['choices']),k
   chunks=e['lines']+[l for c in e['choices'] for l in c['response_lines']]+[l for g in e['result_variants'] for v in g['variants'] for l in v['lines']]
   e['characters']=sorted({self.owner,'C01'}|{l['speaker_id'] for l in chunks if l['speaker_id']!='NARRATOR'})
  p=ROOT/'game/content/story'/f'{self.owner}.json';p.write_text(json.dumps(self.doc,ensure_ascii=False,indent=2)+'\n');return p
