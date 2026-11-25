#!/usr/bin/env python3
"""Validate the supplied production art, import settings, ledger and font without mutation."""
import argparse
from pathlib import Path
import datetime
import hashlib
import json
import re
import struct
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[1]
GDSCRIPT_STRING_OR_COMMENT = re.compile(
    r'("""[\s\S]*?"""|\'\'\'[\s\S]*?\'\'\'|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\')'
    r'|#[^\n]*'
)


def font_source(path):
    source = path.read_text()
    if path.suffix == '.gd':
        return GDSCRIPT_STRING_OR_COMMENT.sub(lambda token: token.group(1) or '', source)
    return source


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "reports/art_validation.json")
    output = parser.parse_args().output
    errors, records = [], []
    manifest = json.loads((ROOT/'game/assets/ASSET_MANIFEST.json').read_text())
    people = json.loads((ROOT/'data/characters.json').read_text())['items']
    expected = {f'game/assets/portraits/{p["id"]}.png': p['id'] for p in people}
    expected['game/assets/backgrounds/gym.png'] = None
    production = [x for x in manifest['items'] if x['status'] == 'production' and x.get('path') in expected]
    prototype = [x for x in manifest['items'] if x['status'] == 'production' and x.get('path') not in expected and x.get('kind') != 'cutout' and x.get('scope') is None]
    run13 = [x for x in manifest['items'] if x.get('scope') == 'run13']
    run14 = [x for x in manifest['items'] if x.get('scope') == 'run14']
    if {x['id'] for x in run14} != {'CG01', 'CG05'}:
        errors.append('Expected Run 14 appointment and new team CGs.')
    if {x['id'] for x in run13} != {'BG_SCHOOLGATE_SPRING', 'CG02'}:
        errors.append('Expected Run 13 spring background and joint practice CG.')
    if len(prototype) != 15 or any(x.get('kind') not in ('expression', 'background') for x in prototype):
        errors.append('Expected 15 RC2 prototype assets.')
    if len(production) != 31 or {x.get('path') for x in production} != set(expected):
        errors.append('Production ledger must match exactly 30 portraits and one gym.')
    if len({x['id'] for x in manifest['items']}) != len(manifest['items']):
        errors.append('Duplicate asset ID.')
    actual = {str(p.relative_to(ROOT)) for folder in ('portraits', 'backgrounds')
              for p in (ROOT/'game/assets'/folder).rglob('*.png')}
    cutouts = [x for x in manifest['items'] if x.get('kind') == 'cutout' and x['status'] == 'production']
    if len(cutouts) != 6 or any(x.get('character_id') != 'C05' for x in cutouts):
        errors.append('Expected six Sakura cutout states.')
    if actual != set(expected) | {x["path"] for x in prototype + cutouts}: errors.append('PNG set differs from the ledger.')
    for item in production + prototype + cutouts + run13 + run14:
        name = item.get('path', '')
        path = ROOT/name
        if not path.is_file():
            errors.append('Missing '+name)
            continue
        raw = path.read_bytes()
        if raw[:8] != b'\x89PNG\r\n\x1a\n' or raw[12:16] != b'IHDR':
            errors.append('Invalid PNG header '+name)
            continue
        if item in cutouts and raw[25] not in (4, 6): errors.append('Cutout lacks alpha channel '+name)
        dimensions = list(struct.unpack('>II', raw[16:24]))
        digest = hashlib.sha256(raw).hexdigest()
        if item.get('sha256') != digest or item.get('dimensions') != dimensions:
            errors.append('Image hash/dimensions mismatch '+name)
        if name in expected and item.get('character_id') != expected[name]:
            errors.append('Character ID mismatch '+name)
        if item in production and (item.get('created') != '2026-11-13' or 'Muse' not in item.get('method', '') or 'ART_DIRECTION.md' not in item.get('method', '')):
            errors.append('Missing production provenance '+name)
        config = path.with_suffix('.png.import')
        settings = config.read_text() if config.is_file() else ''
        required_settings = ['importer="texture"', 'compress/mode=0', 'process/size_limit=0']
        if not name.startswith('game/assets/v2/'):
            required_settings.append('mipmaps/generate=true')
        for required in required_settings:
            if required not in settings: errors.append('Import setting '+required+': '+name)
        records.append({'path': name, 'character_id': item.get('character_id'),
                        'sha256': digest, 'dimensions': dimensions, 'bytes': len(raw)})
    # Check the shipped subset; do not regenerate an otherwise unchanged font.
    font_path = ROOT/'game/assets/fonts/ClubSans.otf'
    with TTFont(font_path) as font:
        cmap = font.getBestCmap()
    texts = [font_source(p) for folder, suffix in [('data', '.json'), ('game/src', '.gd'), ('game/content/story', '.json')]
             for p in (ROOT/folder).rglob('*'+suffix)]
    chars = set(''.join(texts))
    missing = sorted(c for c in chars if not c.isspace() and ord(c) not in cmap)
    if missing: errors.append('Missing font glyphs: '+''.join(missing))
    result = {'status': 'FAIL' if errors else 'PASS', 'timestamp_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
              'production_portraits': 30, 'production_backgrounds': 1, 'checked_assets': records,
              'manifest_sha256': hashlib.sha256((ROOT/'game/assets/ASSET_MANIFEST.json').read_bytes()).hexdigest(),
              'font': {'sha256': hashlib.sha256(font_path.read_bytes()).hexdigest(), 'required_characters': len(chars), 'missing_glyphs': missing},
              'scope': 'Source PNG/ledger/import/font checks; Godot texture decoding and rendered pixels are separate.', 'errors': errors}
    output.write_text(json.dumps(result, ensure_ascii=False, indent=2)+'\n')
    print(result['status'], 'production assets', len(records), 'missing glyphs', len(missing), errors)
    return bool(errors)


if __name__ == '__main__':
    raise SystemExit(main())
