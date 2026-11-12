#!/usr/bin/env python3
"""Cross-reference runtime systems, keeping authored content counts separate."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]

def load(name):
    return json.loads((ROOT/'data'/f'{name}.json').read_text())['items']

def main():
    errors=[]
    def require(ok, message):
        if not ok: errors.append(message)
    owners={f'C{i:02}' for i in range(2,26)}
    skills=load('skill_runtime'); objectives=load('objective_runtime')
    people={x['id']:x for x in load('characters')}
    menus={x['id'] for x in load('balance_defaults')[0]['menus']}
    attributes=set(load('balance_defaults')[0]['attribute_keys'])
    require(len(people)==30 and len(load('routes'))==48 and len(load('relationships'))==53,'source counts preserved')
    for name,items,prefix in [('skills',skills,'SK'),('objectives',objectives,'RP')]:
        require(len(items)==24 and {x['owner_id'] for x in items}==owners,f'{name}: 24 owners')
        for item in items:
            require(item['id']==prefix+item['owner_id'][1:],f'{name}: owner join')
    for skill in skills:
        require(skill['cost']==2 and skill['max_uses']==1 and 1<=skill['duration']<=3,skill['id']+': resources')
        require(skill['bond']==60 and skill['trust']==50,skill['id']+': parity thresholds')
        require(set(skill['bonuses'])<=attributes and all(0<v<=.2 for v in skill['bonuses'].values()),skill['id']+': effect cap')
        require((skill['kind']=='support') == (people[skill['owner_id']]['group']=='manager'),skill['id']+': role')
        if 'training_menu' in skill['task']: require(skill['task']['training_menu'] in menus,skill['id']+': task menu')
        if skill['kind']=='doubles': require(skill['conditions'].get('minimum_coordination')==50 and skill['conditions'].get('agreement_required'),skill['id']+': partner contract')
    for profile in objectives:
        if profile['kind']=='competition':
            require(profile['series_id'] in ['SUMMER_SINGLES','SUMMER_DOUBLES','SUMMER_OPEN'],profile['id']+': series')
            for key in ['p1','p2']: require(profile[key]['metric'] in ['wins','games','prefecture_rank','national_rank','national_entry'] and profile[key]['threshold']>0,profile['id']+': predicate')
    annual=load('annual_rules')[0]
    require(set(annual['evaluation_owners'])==owners,'summer/year scope')
    require(set(annual['owners'])=={p.stem for p in (ROOT/'game/content/story').glob('C*.json')},'only authored routes selectable')
    schools=load('schools')
    require({x['id'] for x in annual['schools']} == {x['id'] for x in schools},'six annual schools')
    support=load('support_players')
    require(len({x['id'] for x in support})==len(support),'support IDs unique')
    for school in schools[1:]:
        require(len(school['named_player_ids'])+sum(x['school_id']==school['id'] for x in support)>=5,school['id']+': complete roster')
    require(annual['schools'][0]['region_id']==annual['schools'][1]['region_id']=='HYOGO','single shared prefecture')
    require(len({x['region_id'] for x in annual['schools']})==5,'five regions')
    require(set(annual['seniors'])=={'C02','C03','C04','C16'},'four seniors')
    report={'status':'FAIL' if errors else 'PASS','errors':errors,'runtime_skills':len(skills),'runtime_objectives':len(objectives),'annual_schools':6,'authored_routes':2*len(annual['owners']),'not_authored_routes':48-2*len(annual['owners']),'source_hashes':{str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted((ROOT/'data').glob('*.json'))}}
    (ROOT/'reports/m3_data_validation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print(report['status'],'M3 runtime references;',len(errors),'errors')
    return bool(errors)

if __name__=='__main__':
    raise SystemExit(main())
