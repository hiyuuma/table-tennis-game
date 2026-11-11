#!/usr/bin/env python3
"""Validate the handoff seed data against its source requirements, using stdlib only.

This checks authored development inputs. It does not execute a game or mark
any acceptance criterion as passed.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import sys
from pathlib import Path
from typing import Any

EXPECTED = {
    'characters.json': 30,
    'schools.json': 6,
    'relationships.json': 53,
    'routes.json': 48,
    'skills.json': 24,
    'result_profiles.json': 24,
    'feature_traceability.json': 74,
    'balance_defaults.json': 1,
}


def table_cells(line: str) -> list[str]:
    return [cell.strip() for cell in line.strip().strip('|').split('|')]


def compact(value: str) -> str:
    return re.sub(r'\s+', '', value)


def validate(pack_root: Path, source_path: Path) -> dict[str, Any]:
    errors: list[str] = []
    datasets: dict[str, list[dict[str, Any]]] = {}
    envelopes: dict[str, dict[str, Any]] = {}
    for filename, expected_count in EXPECTED.items():
        path = pack_root / 'data' / filename
        try:
            payload = json.loads(path.read_text(encoding='utf-8'))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            errors.append(f'{filename}: read/decode failed: {exc}')
            continue
        if not isinstance(payload, dict):
            errors.append(f'{filename}: top level must be an object')
            continue
        envelopes[filename] = payload
        for field in ('schema_version', 'source_document', 'status', 'items'):
            if field not in payload:
                errors.append(f'{filename}: missing {field}')
        if payload.get('schema_version') != '1.0.0':
            errors.append(f'{filename}: unsupported schema_version')
        if not isinstance(payload.get('status'), str) or not payload.get('status'):
            errors.append(f'{filename}: status must be a nonempty string')
        items = payload.get('items')
        if not isinstance(items, list) or not all(isinstance(x, dict) for x in items):
            errors.append(f'{filename}: items must be an array of objects')
            continue
        datasets[filename] = items
        if len(items) != expected_count:
            errors.append(f'{filename}: expected {expected_count} items, got {len(items)}')
        ids = [x.get('id') for x in items]
        if not all(isinstance(x, str) and x for x in ids):
            errors.append(f'{filename}: every item requires a string id')
        if len(set(str(x) for x in ids)) != len(ids):
            errors.append(f'{filename}: duplicate ids')
    if len(datasets) != len(EXPECTED):
        return {'validation': 'failed', 'errors': errors, 'game_tests': 'not_executed'}

    try:
        source_bytes = source_path.read_bytes()
        source_text = source_bytes.decode('utf-8')
    except (OSError, UnicodeError) as exc:
        errors.append(f'source requirements unavailable: {exc}')
        return {'validation': 'failed', 'errors': errors, 'game_tests': 'not_executed'}
    source_hash = hashlib.sha256(source_bytes).hexdigest()
    for filename, payload in envelopes.items():
        provenance = payload.get('source_document')
        if not isinstance(provenance, dict):
            errors.append(f'{filename}: source_document must contain path and sha256')
            continue
        if provenance.get('path') != 'docs/00_requirements.md':
            errors.append(f'{filename}: unexpected source path')
        if provenance.get('sha256') != source_hash:
            errors.append(f'{filename}: source hash mismatch; regenerate or review data')

    characters = {x['id']: x for x in datasets['characters.json']}
    expected_character_ids = {f'C{i:02}' for i in range(1, 31)}
    targets = {f'C{i:02}' for i in range(2, 26)}
    if set(characters) != expected_character_ids:
        errors.append('characters: IDs must be C01..C30')
    source_people = {
        f'C{match[1]}': (match[2], match[3])
        for match in re.finditer(r'^### C(\d{2})　(.+?)（([^）]+)）$', source_text, re.M)
    }
    if set(source_people) != expected_character_ids:
        errors.append('source: expected 30 character headings')
    for cid, item in characters.items():
        if source_people.get(cid) != (item.get('name'), item.get('reading')):
            errors.append(f'{cid}: name/reading differ from source')
        is_target = cid in targets
        if item.get('romance_target') is not is_target or item.get('friendship_target') is not is_target:
            errors.append(f'{cid}: target flags inconsistent')
        for field in ('role_and_playstyle', 'profile_and_conflict', 'appearance', 'existing_relationships_text'):
            if not isinstance(item.get(field), str) or not item[field]:
                errors.append(f'{cid}: missing required character field {field}')
    schools = {x['id']: x for x in datasets['schools.json']}
    if set(schools) != {'SCH_SHIOKAZE', 'SCH_A', 'SCH_B', 'SCH_C', 'SCH_D', 'SCH_E'}:
        errors.append('schools: expected home plus SCH_A..SCH_E')
    for cid, item in characters.items():
        if item.get('school_id') is not None and item['school_id'] not in schools:
            errors.append(f'{cid}: unknown school')
    for sid, item in schools.items():
        for field in ('named_player_ids', 'manager_ids', 'support_character_ids'):
            for cid in item.get(field, []):
                if cid not in characters or characters[cid].get('school_id') != sid:
                    errors.append(f'{sid}: {field} references an unknown/mismatched character {cid}')

    relationships = {x['id']: x for x in datasets['relationships.json']}
    if set(relationships) != {f'r{i:02}' for i in range(1, 54)}:
        errors.append('relationships: IDs must be r01..r53')
    source_relationships = {}
    name_to_id = {compact(x['name']): cid for cid, x in characters.items()}
    for line in source_text.splitlines():
        if re.match(r'^\| r\d{2} \|', line):
            row = table_cells(line)
            source_relationships[row[0]] = row
    for rid, item in relationships.items():
        a, b = item.get('character_a_id'), item.get('character_b_id')
        if a not in characters or b not in characters:
            errors.append(f'{rid}: unknown character')
        if item.get('direction') not in ('→', '↔'):
            errors.append(f'{rid}: invalid direction')
        row = source_relationships.get(rid)
        if row is None or (
            name_to_id.get(compact(row[1])), row[2], name_to_id.get(compact(row[3])), row[4], row[5], row[6], row[7]
        ) != (
            a, item.get('direction'), b, item.get('category'), item.get('current_relationship'),
            item.get('development_proposal'), item.get('original_setting_status')
        ):
            errors.append(f'{rid}: source relationship mismatch')
        if item.get('initial_development_completed') is not False:
            errors.append(f'{rid}: candidate development must not be pre-completed')
    for cid, item in characters.items():
        expected_links = {rid for rid, rel in relationships.items() if cid in (rel['character_a_id'], rel['character_b_id'])}
        if set(item.get('relationship_ids', [])) != expected_links:
            errors.append(f'{cid}: incomplete relationship index')

    source_routes = {}
    for line in source_text.splitlines():
        if re.match(r'^\| RT\d{2}／', line):
            row = table_cells(line)
            owner = 'C' + re.match(r'RT(\d{2})', row[0])[1]
            source_routes[owner] = row
    route_pairs = set()
    for item in datasets['routes.json']:
        owner, mode = item.get('owner_id'), item.get('mode')
        pair = (owner, mode)
        if owner not in targets or mode not in ('romance', 'friendship'):
            errors.append(f"{item.get('id')}: unknown route owner/mode")
        if pair in route_pairs:
            errors.append(f'{owner}: duplicate {mode} route')
        route_pairs.add(pair)
        suffix = 'R' if mode == 'romance' else 'F'
        if isinstance(owner, str) and item.get('id') != f'RT{owner[1:]}_{suffix}':
            errors.append(f'{owner}: inconsistent route id')
        row = source_routes.get(owner)
        if row is None or item.get('common_conflict_and_events_outline') != row[1]:
            errors.append(f'{owner}: common outline differs from source')
        elif item.get('relationship_development_outline') != row[2 if mode == 'romance' else 3]:
            errors.append(f'{owner}: {mode} outline differs from source')
        elif item.get('results_branch_examples') != row[4]:
            errors.append(f'{owner}: result examples differ from source')
        if set(item.get('relationship_ids', [])) - set(relationships):
            errors.append(f'{owner}: route contains unknown relationship IDs')
        if item.get('content_status') != 'outline' or item.get('dialogue_status') != 'not_authored' or item.get('ending_script_status') != 'not_authored':
            errors.append(f'{owner}: input outlines must not claim completed dialogue/endings')
    if route_pairs != {(cid, mode) for cid in targets for mode in ('romance', 'friendship')}:
        errors.append('routes: not all 24 owners have exactly two modes')

    skills = datasets['skills.json']
    if {x.get('owner_id') for x in skills} != targets:
        errors.append('skills: missing/unknown owners')
    for item in skills:
        owner = item.get('owner_id')
        expected_kind = 'manager_support' if owner in ('C24', 'C25') else 'player_competition'
        if item.get('kind') != expected_kind:
            errors.append(f'{owner}: wrong skill kind')
        if isinstance(owner, str) and item.get('id') != 'SK' + owner[1:]:
            errors.append(f'{owner}: inconsistent skill id')
        row = source_routes.get(owner)
        match = re.fullmatch(r'\*\*(.+?)\*\*：(.+)', row[5]) if row else None
        if not match or (item.get('name_proposal'), item.get('effect_direction_proposal')) != match.groups():
            errors.append(f'{owner}: skill differs from source')
        if set(item.get('relationship_mode_parity', [])) != {'romance', 'friendship', 'common_interaction'}:
            errors.append(f'{owner}: skill parity is missing')
        if item.get('details_status') != 'proposal_not_runtime_effect_definition':
            errors.append(f'{owner}: skill details must remain marked as proposals')

    profiles = datasets['result_profiles.json']
    if {x.get('owner_id') for x in profiles} != targets:
        errors.append('result profiles: missing/unknown owners')
    source_profiles = {}
    for line in source_text.splitlines():
        if re.match(r'^\| C\d{2} ', line):
            row = table_cells(line)
            if len(row) == 3:
                source_profiles[row[0].split(' ')[0]] = row
    for item in profiles:
        owner = item.get('owner_id')
        if item.get('P2_requires_P1') is not True:
            errors.append(f'{owner}: P2 must explicitly require P1')
        if item.get('classification_priority') != ['P2', 'P1', 'P0']:
            errors.append(f'{owner}: invalid classification priority')
        row = source_profiles.get(owner)
        if row is None or (item.get('P1_text'), item.get('P2_text')) != (row[1], row[2]):
            errors.append(f'{owner}: profile thresholds differ from source')
        kind = 'manager_work' if owner in ('C24', 'C25') else 'player_competition'
        if item.get('result_kind') != kind:
            errors.append(f'{owner}: incorrect result kind')
    koharu = next((x for x in profiles if x.get('owner_id') == 'C11'), {})
    if koharu.get('P2_requires_at_least_one_played_match_win') is not True:
        errors.append('C11: initial victory requires at least one played match win')

    trace = {x['id']: x for x in datasets['feature_traceability.json']}
    fr_ids = {f'FR{i:02}' for i in range(1, 36)}
    ac_ids = {f'AC{i:02}' for i in range(1, 40)}
    if set(trace) != fr_ids | ac_ids:
        errors.append('traceability: expected FR01..FR35 and AC01..AC39')
    for fid in fr_ids & set(trace):
        item = trace[fid]
        if item.get('type') != 'functional_requirement':
            errors.append(f'{fid}: incorrect type')
        links = item.get('acceptance_criterion_ids', [])
        if not links or set(links) - ac_ids:
            errors.append(f'{fid}: missing/unknown AC references')
        line = next((x for x in source_text.splitlines() if x.startswith(f'| {fid} |')), '')
        row = table_cells(line)
        if len(row) != 4 or (item.get('requirement_text'), item.get('basis_text'), links) != (row[1], row[2], re.findall(r'AC\d{2}', row[3])):
            errors.append(f'{fid}: requirement differs from source')
    for aid in ac_ids & set(trace):
        item = trace[aid]
        if item.get('type') != 'acceptance_criterion' or item.get('verification_status') != 'not_run_game_not_implemented':
            errors.append(f'{aid}: definition must not claim a test run')
        line = next((x for x in source_text.splitlines() if x.startswith(f'| {aid} |')), '')
        row = table_cells(line)
        if len(row) != 4 or (item.get('given'), item.get('when'), item.get('then')) != (row[1], row[2], row[3]):
            errors.append(f'{aid}: acceptance definition differs from source')

    # These are new, explicitly labelled trial defaults, not extracted character facts.
    # Validate their internal references/ranges and the formulas adopted in the
    # technical contract, without pretending game balance has been measured.
    balance_items = datasets['balance_defaults.json']
    balance = balance_items[0] if balance_items else {}
    if balance.get('id') != 'BALANCE_INITIAL':
        errors.append('balance: expected BALANCE_INITIAL')
    if envelopes['balance_defaults.json'].get('status') != 'proposal_not_game_tested':
        errors.append('balance: status must identify an untested proposal')
    expected_attributes = {
        'serve', 'receive', 'drive', 'block', 'cut', 'finish',
        'footwork', 'stamina', 'tactics', 'adapt', 'focus', 'calm',
    }
    attribute_keys = balance.get('attribute_keys', [])
    if len(attribute_keys) != 12 or set(attribute_keys) != expected_attributes:
        errors.append('balance: expected exactly 12 known attribute keys')
    if balance.get('attribute_range') != [0, 100]:
        errors.append('balance: attribute range must be 0..100')

    def numeric(value: Any) -> bool:
        return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)

    def within(value: Any, minimum: float, maximum: float) -> bool:
        return numeric(value) and minimum <= value <= maximum

    def check_weights(label: str, weights: Any, *, empty_rest: bool = False) -> None:
        if not isinstance(weights, dict):
            errors.append(f'{label}: weights must be an object')
            return
        if empty_rest and not weights:
            return
        if not weights or set(weights) - expected_attributes:
            errors.append(f'{label}: missing weights or unknown attribute key')
        if any(not within(value, 0, 1) for value in weights.values()):
            errors.append(f'{label}: weights must be finite numbers in 0..1')
        elif not math.isclose(sum(weights.values()), 1.0, rel_tol=0.0, abs_tol=1e-9):
            errors.append(f'{label}: weights must sum to 1')

    match_defaults = balance.get('match', {})
    styles = match_defaults.get('style_weights', {})
    expected_styles = {
        'counter', 'attack', 'chop', 'front_drive', 'serve_attack', 'front_pips',
        'block', 'mid_drive', 'beginner', 'allround', 'power', 'spin_drive',
        'pen_attack', 'endurance',
    }
    if not isinstance(styles, dict) or set(styles) != expected_styles:
        errors.append('balance: expected the 14 named style profiles')
    for style_name, weights in styles.items():
        check_weights(f'style {style_name}', weights)
    players = balance.get('player_initials', [])
    expected_players = {f'C{i:02}' for i in range(2, 24)}
    player_ids = [item.get('character_id') for item in players]
    if len(players) != 22 or set(player_ids) != expected_players or len(set(player_ids)) != len(player_ids):
        errors.append('balance: expected unique initial values for C02..C23')
    for player in players:
        cid = player.get('character_id')
        if cid not in characters or characters[cid].get('group') not in ('home_player', 'rival_player'):
            errors.append(f'balance {cid}: initial values must reference an existing player')
        attributes = player.get('attributes', {})
        if not isinstance(attributes, dict) or set(attributes) != expected_attributes:
            errors.append(f'balance {cid}: exactly 12 attributes are required')
        elif any(not within(value, 0, 100) for value in attributes.values()):
            errors.append(f'balance {cid}: attribute values must be finite numbers in 0..100')
        if player.get('style_profile') not in styles:
            errors.append(f'balance {cid}: unknown style profile')
        if not within(player.get('fatigue'), 0, 100):
            errors.append(f'balance {cid}: fatigue must be in 0..100')
        if player.get('condition') not in ('very_poor', 'poor', 'normal', 'good', 'excellent'):
            errors.append(f'balance {cid}: unknown condition level')
        if player.get('status') != 'proposal_unbalanced':
            errors.append(f'balance {cid}: must be labelled as unbalanced proposal')
    menus = balance.get('menus', [])
    expected_menus = {
        'TR_BASIC', 'TR_SERVE', 'TR_RECEIVE', 'TR_DEFENSE', 'TR_FOOTWORK',
        'TR_TACTICS', 'TR_DOUBLES', 'TR_MATCH', 'TR_REVIEW', 'TR_REST',
    }
    menu_ids = [item.get('id') for item in menus]
    if len(menus) != 10 or set(menu_ids) != expected_menus or len(set(menu_ids)) != len(menu_ids):
        errors.append('balance: expected 10 unique training menus')
    for menu in menus:
        mid = menu.get('id')
        is_rest = mid == 'TR_REST'
        check_weights(f'menu {mid}', menu.get('attribute_weights'), empty_rest=is_rest)
        if is_rest and menu.get('attribute_weights') != {}:
            errors.append('balance TR_REST: rest must not award technical growth')
        fatigue = menu.get('base_fatigue')
        if not within(fatigue, -100 if is_rest else 0, 0 if is_rest else 100):
            errors.append(f'balance {mid}: inconsistent fatigue sign/range')

    growth = balance.get('growth', {})
    formula_constants = {
        'base_gain': 2.0, 'secondary_menu_multiplier': 0.4, 'learning_bonus_cap': 0.2,
        'freshness_floor': 0.25, 'freshness_fatigue_divisor': 140,
        'diminishing_divisor': 120,
    }
    for key, expected in formula_constants.items():
        if not numeric(growth.get(key)) or not math.isclose(growth[key], expected, rel_tol=0.0, abs_tol=1e-9):
            errors.append(f'balance growth.{key}: differs from the adopted trial formula')
    if growth.get('store_fractional_growth') is not True:
        errors.append('balance: fractional growth must be preserved')
    # A divisor larger than the maximum attribute avoids negative learning gains.
    if not numeric(growth.get('diminishing_divisor')) or growth['diminishing_divisor'] <= 100:
        errors.append('balance: diminishing divisor must exceed maximum base attribute')
    intensity = balance.get('intensity', {})
    if set(intensity) != {'light', 'normal', 'strong'}:
        errors.append('balance: expected light/normal/strong intensity levels')
    for label in ('light', 'normal', 'strong'):
        level = intensity.get(label, {})
        for factor in ('growth', 'fatigue'):
            if not numeric(level.get(factor)) or level[factor] <= 0:
                errors.append(f'balance intensity {label}.{factor}: must be positive')
    if all(numeric(intensity.get(label, {}).get(factor)) for label in ('light', 'normal', 'strong') for factor in ('growth', 'fatigue')):
        for factor in ('growth', 'fatigue'):
            if not intensity['light'][factor] <= intensity['normal'][factor] <= intensity['strong'][factor]:
                errors.append(f'balance intensity: {factor} must increase with load')
        if intensity['strong']['fatigue'] / intensity['strong']['growth'] <= intensity['normal']['fatigue'] / intensity['normal']['growth']:
            errors.append('balance intensity: strong load must have a greater fatigue/growth tradeoff')
    recovery = balance.get('recovery', {})
    if recovery.get('fatigue_range') != [0, 100]:
        errors.append('balance recovery: fatigue range must be 0..100')
    if not within(recovery.get('overnight_fatigue_reduction'), 0, 100):
        errors.append('balance recovery: overnight recovery out of range')
    if not within(recovery.get('activity_restriction_threshold'), 1, 100):
        errors.append('balance recovery: invalid activity restriction threshold')
    if not within(recovery.get('effective_attribute_floor_factor'), 0, 1):
        errors.append('balance recovery: effective floor must be in 0..1')
    if not within(recovery.get('effective_attribute_fatigue_coefficient'), 0, 0.01):
        errors.append('balance recovery: invalid fatigue coefficient')
    probability_min, probability_max = match_defaults.get('point_probability_min'), match_defaults.get('point_probability_max')
    if not within(probability_min, 0, 0.5) or not within(probability_max, 0.5, 1) or probability_min >= probability_max:
        errors.append('balance match: inconsistent point probability bounds')
    for key, expected in {'logistic_scale': 12, 'point_probability_min': 0.03, 'point_probability_max': 0.97, 'serve_phase_weight': 0.4, 'rally_phase_weight': 0.6}.items():
        if not numeric(match_defaults.get(key)) or not math.isclose(match_defaults[key], expected, rel_tol=0.0, abs_tol=1e-9):
            errors.append(f'balance match.{key}: differs from the adopted trial formula')
    phase_weights = [match_defaults.get('serve_phase_weight'), match_defaults.get('rally_phase_weight')]
    if not all(within(value, 0, 1) for value in phase_weights) or not math.isclose(sum(phase_weights), 1.0, rel_tol=0.0, abs_tol=1e-9):
        errors.append('balance match: phase weights must sum to 1')
    if match_defaults.get('visual_rng_separate') is not True:
        errors.append('balance match: visual RNG must be separate')

    expected_cheer = {
        'starting_cp': 3, 'max_cp': 5, 'normal_cost': 1, 'signature_cost': 2,
        'cp_per_finished_game': 1, 'normal_cooldown_points': 2, 'active_normal_limit': 1,
        'timeout_per_match': 1, 'signature_per_owner_per_match': 1,
        'same_attribute_bonus_cap_fraction': 0.2, 'doubles_min_link': 50,
    }
    cheer = balance.get('cheer', {})
    for key, expected in expected_cheer.items():
        value = cheer.get(key)
        if not numeric(value) or not math.isclose(value, expected, rel_tol=0.0, abs_tol=1e-9):
            errors.append(f'balance cheer.{key}: differs from the requirements trial specification')
    tasks = balance.get('growth_tasks', {})
    if tasks.get('skill_bond_min') != 60 or tasks.get('skill_trust_min') != 50:
        errors.append('balance skill tasks: expected bond60/trust50 requirements thresholds')
    if tasks.get('romance_required') is not False or tasks.get('growth_status_separate') is not True:
        errors.append('balance skill tasks: romance parity and separate annual growth are required')

    return {
        'validation': 'failed' if errors else 'passed',
        'scope': 'development_input_structural_consistency_only',
        'source_sha256': source_hash,
        'counts': {name: len(items) for name, items in datasets.items()},
        'functional_requirements': len(fr_ids & set(trace)),
        'acceptance_criteria_definitions': len(ac_ids & set(trace)),
        'balance_player_initials': len(players),
        'balance_style_profiles': len(styles),
        'balance_training_menus': len(menus),
        'errors': errors,
        'game_tests': 'not_executed',
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--pack-root', type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument('--source', type=Path, help='Override the source requirements location, for prepack validation.')
    args = parser.parse_args()
    source = args.source or args.pack_root / 'docs' / '00_requirements.md'
    try:
        report = validate(args.pack_root, source)
    except (KeyError, TypeError, IndexError, ValueError) as exc:
        report = {'validation': 'failed', 'errors': [f'invalid input structure: {exc}'], 'game_tests': 'not_executed'}
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report['validation'] == 'passed' else 1


if __name__ == '__main__':
    sys.exit(main())
