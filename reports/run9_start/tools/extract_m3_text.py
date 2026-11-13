#!/usr/bin/env python3
"""Extract newly introduced Japanese literals for prose review; bind them to sources."""
from pathlib import Path
import argparse
import hashlib
import json
import re

ROOT=Path(__file__).resolve().parents[1]
BASELINE=ROOT/'reports/system_review/baseline_literals.json'
JAPANESE=re.compile('[ぁ-んァ-ヶ一-龥]')
QUOTED=re.compile(r'"(?:\\.|[^"\\])*"')

def strings(raw):
    result=[]
    for match in QUOTED.finditer(raw):
        try: value=json.loads(match.group())
        except ValueError: continue
        if JAPANESE.search(value): result.append((raw[:match.start()].count('\n')+1,value))
    return result

def extract():
    paths=sorted((ROOT/'game/src').rglob('*.gd'))+[ROOT/'data/runtime_rules.json']
    # A source ZIP has no Git metadata, and the next commit changes HEAD.
    # Retain the M2 baseline once so both contexts can verify the same review.
    if not BASELINE.is_file():
        raise SystemExit('Missing M2 literal baseline; restore reports/system_review/baseline_literals.json')
    baseline=json.loads(BASELINE.read_text())
    items=[]; hashes={}
    for path in paths:
        rel=str(path.relative_to(ROOT))
        old_values=set(baseline['files'].get(rel,[]))
        current=path.read_text()
        additions=[{'source':rel,'line':line,'text':text} for line,text in strings(current) if text not in old_values]
        if additions:
            items.extend(additions)
            hashes[rel]=hashlib.sha256(path.read_bytes()).hexdigest()
    return {'scope':'new Japanese literals in gameplay/UI and action labels; M2 story unchanged','items':items},hashes

def main():
    parser=argparse.ArgumentParser(); parser.add_argument('--check',action='store_true'); args=parser.parse_args()
    text,hashes=extract()
    path=ROOT/'reports/system_review/ui_text.json'
    binding=ROOT/'reports/system_review/source_binding.json'
    if args.check:
        expected=json.loads(path.read_text())
        current=json.loads(binding.read_text())
        if expected!=text or current['source_hashes']!=hashes or current['text_sha256']!=hashlib.sha256(path.read_bytes()).hexdigest():
            raise SystemExit('FAIL M3 reviewed text/source mismatch')
        print('PASS M3 reviewed text/source binding',len(text['items']),'literals')
    else:
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_text(json.dumps(text,ensure_ascii=False,indent=2)+'\n')
        binding.write_text(json.dumps({'source_hashes':hashes,'text_sha256':hashlib.sha256(path.read_bytes()).hexdigest()},indent=2)+'\n')
        print('Extracted',len(text['items']),'new Japanese literals')

if __name__=='__main__': main()
