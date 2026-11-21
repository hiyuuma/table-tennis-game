#!/usr/bin/env python3
"""Authored content contract. This is not a reachability test."""
import argparse
from pathlib import Path
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return json.loads((ROOT / path).read_text())

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "reports/story_validation.json")
    output = parser.parse_args().output
    owners = read('data/annual_rules.json')['items'][0]['owners']
    allowed_owners = {f'C{i:02}' for i in range(2,26)}
    profiles = {x['id']:x for x in read('data/characters.json')['items']}
    people = set(profiles)
    relations = {x['id'] for x in read('data/relationships.json')['items']}
    days = {x['id'] for x in read('game/content/master/calendar.json')['items']}
    assets = {x['id']: x for x in read('game/assets/ASSET_MANIFEST.json')['items']}
    events, files, errors = {}, {}, []
    def require(ok, message):
        if not ok: errors.append(message)
    require(len(owners) == len(set(owners)) and set(owners) <= allowed_owners, 'M4-4 integrated owner allowlist')
    for path in sorted((ROOT / 'game/content/story').glob('*.json')):
        doc = json.loads(path.read_text())
        files[str(path.relative_to(ROOT))] = hashlib.sha256(path.read_bytes()).hexdigest()
        for e in doc['events']:
            require(e['event_id'] not in events, 'duplicate ' + e['event_id'])
            require(e['owner_id'] == doc['owner_id'], 'file owner ' + e['event_id'])
            events[e['event_id']] = e
    def condition(c):
        if 'all' in c or 'any' in c:
            for child in c.get('all', c.get('any')): condition(child)
        elif 'not' in c: condition(c['not'])
        else:
            require(c.get('op') in ['eq','ne','gte','lte','in','exists'], 'unknown operator ' + str(c))
            fact = c.get('fact', '')
            require(bool(re.fullmatch(r'(completed\.EV_[A-Z0-9_]+|flag\.[A-Za-z0-9_]+|relation\.C\d{2}\.(bond|trust|affection|growth_status|romance_status|friendship_status)|skill\.C\d{2}\.(learned|skill_task)|route\.(owner|mode)|summer\.(T|frozen|P\.C\d{2})|year\.[a-z_]+|student\.C\d{2}\.(status|career|career_stage|interaction)|entry\.C\d{2}|encounter\.C\d{2}\.C\d{2}|school\.SCH_[A-E]_qualified|calendar\.day|youth\.(?:lover\.owner|buddy\.owner|outing\.count\.C\d{2}|outing\.destination\.C\d{2}\.D\d{2}))', fact)), 'unknown fact ' + fact)
            if fact.startswith('completed.'): require(fact[10:] in events, 'missing predecessor ' + fact)
    def lines(items, eid):
        require(bool(items), 'empty text ' + eid)
        for line in items:
            require(line['speaker_id'] in people | {'NARRATOR'}, 'speaker ' + eid)
            require(bool(line['text'].strip()), 'empty line ' + eid)
            require(line['background_id'] in assets, 'missing background ' + eid)
            if cg_id := line.get('cg_id'):
                cg = assets.get(cg_id, {})
                require(cg.get('kind') == 'cg' and eid in cg.get('allowed_events', []), 'CG reference ' + eid)
            expression = line.get('expression_id', '')
            speaker = line['speaker_id']
            require(expression == 'placeholder' or (speaker in allowed_owners and
                    re.fullmatch(re.escape(speaker) + r'_(NEUTRAL|JOY|FRUSTRATED|UNCERTAIN|SHY|FOCUSED)', expression)),
                    'unregistered expression ' + eid)
    def effects(items):
        for effect in items:
            require(effect['op'] in ['relationship','flag','growth','romance','friendship','skill_task','learn','reconsider'], 'effect allowlist ' + str(effect))
            if effect['op'] != 'flag': require(effect.get('owner_id') in owners, 'effect owner')
    counts = {}
    for eid,e in events.items():
        youth = e['type'] in {'seasonal', 'date', 'lover', 'buddy'}
        require(e['content_status'] == 'integrated', 'status ' + eid)
        if youth:
            added_effects = e['effects'] + [effect for c in e['choices'] for effect in c['effects']]
            require(all(effect['op'] == 'flag' for effect in added_effects), 'youth effect: ' + eid)
        for cameo in e.get('cameos', {}).values():
            for cameo_lines in cameo.values(): lines(cameo_lines, eid)
        require(e['window']['start'] in days and e['window']['end'] in days and e['window']['start'] <= e['window']['end'], 'window ' + eid)
        require(e['slot'] in ['major','fixed','outing'], 'slot ' + eid)
        require(set(e['characters']) <= people and set(e['relationship_ids']) <= relations, 'character/rID ' + eid)
        condition(e['requires']); lines(e['lines'], eid); effects(e['effects'])
        ids = [c['choice_id'] for c in e['choices']]
        require(len(set(ids)) == len(ids), 'duplicate choice ' + eid)
        for c in e['choices']:
            condition(c['requires']); lines(c['response_lines'], eid); effects(c['effects'])
            require(c['next'] == 'complete', 'unsupported next ' + eid)
        for group in e.get('result_variants', []):
            for index, variant in enumerate(group['variants']):
                condition(variant['requires'])
                # Period choices are optional, so their ending insert can fall through without dialogue.
                if (e['type'] == 'ending' and group.get('group_id', '').startswith('youth_')
                        and index == len(group['variants']) - 1 and variant == {'requires': {'all': []}, 'lines': []}):
                    continue
                lines(variant['lines'], eid)
        for nxt in e['completion']['next_candidates']: require(nxt in events, 'dangling next ' + eid)
        require(e['completion'].get('mark_completed', eid) == eid and not e['completion']['repeatable'], 'completion ' + eid)
        counts[eid] = sum(len(l['text']) for l in e['lines'])
    for owner in owners:
        for kind,n in [('COMMON',6),('R',4),('F',4),('SKILL',2)]:
            for i in range(1,n+1): require(f'EV_{owner}_{kind}_{i:02}' in events, 'missing design unit')
        r,f = events[f'EV_{owner}_END_R'],events[f'EV_{owner}_END_F']
        require(r['lines'] != f['lines'], 'friendship ending must be independent')
        require(events[f'EV_{owner}_R_02']['choices'] != events[f'EV_{owner}_F_02']['choices'], 'important choice must be independent')
        if owner in allowed_owners:
            used = {rid for e in events.values() if e['owner_id']==owner for rid in e['relationship_ids']}
            require(set(profiles[owner]['relationship_ids']) <= used, 'missing original relationship ' + owner)
    require({e['owner_id'] for e in events.values() if e['owner_id']} == set(owners), 'selectable owners match authored files')
    expected = 1 + 21*len(owners) + 2*len(set(owners) & {'C02','C03','C04','C16'})
    require(sum(e['type'] not in {'seasonal', 'date', 'lover', 'buddy'} and e['content_status'] == 'integrated' for e in events.values()) == expected, 'integrated event count')
    require(len(events) == expected + 260, 'event count including RC2 additions')
    for owner in set(owners) & {'C02','C03','C04','C16'}:
        for key in ['CAREER_01','GRADUATION_01']: require(f'EV_{owner}_{key}' in events, 'senior chapter')
    # Predecessor references must have no cycles.
    visiting, done = set(), set()
    def predecessors(value):
        found = []
        if isinstance(value, dict):
            if value.get('fact','').startswith('completed.') and value.get('value') is True:
                found.append(value['fact'][10:])
            for child in value.values(): found.extend(predecessors(child))
        elif isinstance(value,list):
            for child in value: found.extend(predecessors(child))
        return found
    def visit(eid):
        if eid in visiting: errors.append('predecessor cycle ' + eid); return
        if eid in done or eid not in events: return
        visiting.add(eid)
        for pred in predecessors(events[eid]['requires']): visit(pred)
        visiting.remove(eid); done.add(eid)
    for eid in events: visit(eid)
    ledger = read('reports/content_ledger.json')['routes']
    require(len(ledger) == 48 and sum(x['status']=='integrated' for x in ledger) == 2*len(owners), '48 ledger / authored owners')
    result = {'status':'FAIL' if errors else 'PASS','scope':'content/reference/schema checks, not playthroughs','event_count':len(events),'integrated_routes':2*len(owners),'remaining_outline_routes':48-2*len(owners),'files':files,'base_text_characters':counts,'relationship_ids_used':sorted(set(r for e in events.values() for r in e['relationship_ids'])),'errors':errors}
    output.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    print(result['status'],len(events),'events;',len(errors),'errors')
    for error in errors: print(error)
    return bool(errors)

if __name__ == '__main__':
    raise SystemExit(main())
