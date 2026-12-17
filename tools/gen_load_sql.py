#!/usr/bin/env python3
"""Generate db/20_load_catalog.sql from the Voidwatch Threats Sheet.

Usage:  python3 -I tools/gen_load_sql.py "Voidwatch Threats Sheet.xlsx" db/20_load_catalog.sql

The sheet is the source for this one-time load. After the load, the database is
the single source of truth: edit rules in APEX, not in the sheet.

Every trait token in the sheet ("BRUTAL 1", "ANTI-INF", "CHANNEL (WILL)",
"AURA (ACCURATE 1)") is parsed here against the term list, so a typo stops the
generator instead of loading bad data. The PL/SQL package VW_CATALOG checks the
same rules again in the database.
"""
import re
import sys

import openpyxl

# ---------------------------------------------------------------------------
# Rules vocabulary: classification of sheet terms + additions and fixes
# ---------------------------------------------------------------------------

ACTIONS = {  # code: (tags, definition override or None)
    'ADVANCE':    (['MOVEMENT'], None),
    'REPOSITION': (['MOVEMENT'], None),
    'SHOOT':      (['ATTACK', 'REACTION'], None),
    'STRIKE':     (['ATTACK', 'REACTION'], None),
    'DODGE':      (['MOVEMENT', 'REACTION'], None),
    'INTERACT':   (['INTERACT', 'MOVEMENT'], None),
    'OVERWATCH':  (['PREPARATORY'],
                   'Action (1 AP). Place OVERWATCH tokens by this model: two for a Knight, one for any other model. '
                   'Each token can be spent to make one reaction (SHOOT, STRIKE or DODGE) outside the normal '
                   'activation order. A model may hold several tokens.'),
    'BRACE':      (['PREPARATORY'], None),
    'CHANNEL':    (['CHANNEL'],
                   'Action (1 AP). Manifest a power this model can channel: roll against the attribute named by its '
                   'CHANNEL (X) trait. The power takes effect if the successes reach its STRAIN.'),
}
# COMMAND (rulebook 3.3) is not loaded as an action yet: its code collides with
# the COMMAND unit keyword. Open item in docs/decisions.md.

CONCEPTS = {'TN', 'AP', 'ADVANTAGE (X)', 'DISADVANTAGE (X)', 'STRAIN (X)', 'SUSTAIN'}

MUNITION_TYPES = {  # code: definition override or None (keep sheet text)
    'GRENADE': None,
    'MISSILE': None,
    'MINE': None,
    'VENOM MINE': 'Munition type (Swarm). Every VENOM MINE profile is also a MINE. '
                  'A weapon with MUNITIONS (VENOM MINE) may fire any VENOM MINE profile.',
    'CUSTOM AMMO': None,
}

TERM_REF = {'ANTI-(X)': 'KEYWORD', 'IMMUNITY (X)': 'CONDITION',
            'HEALING (X)': 'KEYWORD', 'MUNITIONS (X)': 'MUNITION_TYPE'}
ATTRIBUTE_REF = {'CHANNEL (X)'}
TRAIT_REF = {'AURA (X)'}
DISTANCE = {'RANGE (X)', 'SWEEP (X)', 'CLEAVE (X)', 'DETECT (X)', 'INSPIRING (X)', 'REACH (X)'}

# Terms the sheet lacks (rulebook text, adjusted to sheet names)
EXTRA_TRAITS = {
    'PINNING (X)': 'If at least one hit is scored, the target gains X PINNED tokens, even if no wounds are dealt.',
    'REACH (X)': 'Enemies up to X" away count as in base contact with this model for melee attacks.',
}

ATTRIBUTE_NAMES = {'SPEED': 'SPD', 'BODY': 'BOD', 'MIND': 'MND', 'WILL': 'WIL',
                   'SIGNATURE': 'SIG', 'ARMOR': 'ARM', 'WOUNDS': 'WND'}

# Conditions: applied_by, definition (effect), removed_by, track_in_play.
# Rulebook section 10, renamed to the sheet's condition names. BLIND per Q7.
CONDITIONS = {
    'BURNED':   ('Incendiary weapons, BURN (X)',
                 'On activation, make a BODY test. Fail: 1 wound per BURNED token (bypasses ARM). Pass: no wounds. '
                 'Remove one token after the test either way.',
                 'REPOSITION (1 AP) clears all remaining BURNED tokens.', 'Y'),
    'PINNED':   ('Suppressive weapons, PINNING (X), abilities',
                 'Cannot take Movement actions (including INTERACT). May still take Attack and Channel actions.',
                 'Remove one PINNED token at the end of activation.', 'Y'),
    'STUNNED':  ('Concussive weapons, some melee, STUN (X)',
                 'Can take Movement actions. Cannot take Attack or Channel actions next activation.',
                 'Remove one STUNNED token at the end of activation.', 'Y'),
    'PRONE':    ('REPOSITION', None, 'REPOSITION', 'Y'),
    'HUNKERED': ('HUNKER', None, 'Moving or taking another action', 'Y'),
    'BLIND':    ('Flashbangs, gas, abilities, blinding weapons',
                 'Cannot make ranged attacks.',
                 'Remove one BLIND token at the end of activation.', 'Y'),
    'DOWNED':   ('Reduced to 0 wounds',
                 'Cannot activate, react, or be affected by conditions. May be targeted: any damage makes it a casualty.',
                 'First aid (INTERACT by an allied model). Otherwise it becomes a casualty at the end of the round.', 'N'),
    'INSPIRED': ('INSPIRING (X)', None, 'Leaving the INSPIRING range', 'Y'),
    'TARGETED': ('Hackers, spotters, abilities, DETECT (X)',
                 'All incoming attacks gain ADVANTAGE 1. This model loses SHROUD and cannot gain it.',
                 'MIND test passed when activated.', 'Y'),
    'SHROUD':   ('STEALTH: deploys with it; regained by ending an action in cover, out of base contact',
                 None,  # keep the sheet text
                 'Firing a non-SILENT weapon, or gaining TARGETED.', 'Y'),
    'HACKED':   ('Hackers (HACKABLE targets only)',
                 'Must pass a MIND test or become BLIND and PINNED. Only affects models with the HACKABLE keyword.',
                 'MIND test passed when activated.', 'Y'),
    'JAMMED':   ('Hackers (HACKABLE targets only)',
                 'Must pass a MIND test or become BLIND and STUNNED. Only affects models with the HACKABLE keyword.',
                 'MIND test passed when activated.', 'Y'),
}

EXTRA_KEYWORDS = {
    'KNIGHT': 'A Voidwatch knight (a player model).',
    'VOIDWATCH': 'The player faction.',
    'HACKABLE': 'Can be HACKED or JAMMED. High-end equipment may grant this keyword as a tradeoff.',
    'ORGANIC': 'A living target (used by HEALING (X)).',
    'INORGANIC': 'A machine or construct (used by HEALING (X)).',
    'ALL': 'Every model counts as having this keyword (used by ANTI-ALL).',
    'RECON': 'Wears Recon armor.',
    'TACTICAL': 'Wears Tactical armor.',
    'REINFORCED': 'Wears Reinforced armor.',
    'BREACHER': 'Wears Breacher armor.',
}

# alias text: (term code, fixed ref term code, fixed number, kind)
ALIASES = {
    'FLY':        ('FLYER', None, None, 'LEGACY'),
    'BURNING (X)': ('BURN (X)', None, None, 'LEGACY'),
    'WATCHFUL':   ('WATCHER', None, None, 'LEGACY'),
    'PIN':        ('PINNED', None, None, 'LEGACY'),
    'BLINDED':    ('BLIND', None, None, 'VERB'),
    'ANTI-INF':   ('ANTI-(X)', 'INFANTRY', None, 'ABBREV'),
    'ANTI-X':     ('ANTI-(X)', None, None, 'LEGACY'),
    'IMMUNE (X)': ('IMMUNITY (X)', None, None, 'LEGACY'),
    'ENGULF (X)': ('BLAST (X)', None, None, 'SYNONYM'),
    'STAGGER':    ('PINNING (X)', None, 1, 'LEGACY'),
}

# Unit data fixes (decisions.md)
FACTION_KEYWORD = {'SWARM': 'SWARM'}          # not repeated on each unit
DROP_UNIT_KEYWORDS = {('PARASITE FLYER', 'FLYER'),    # collides with the FLYER trait it already has
                      ('LEAPER NIGHTMARE', 'PSIONIC')}  # Q17: not a caster

# Enemy weapons that share a name but not a profile: label the variants.
VARIANT_LABELS = {('HULKING TALONS', ('BRUTAL (X)=3', 'STUN (X)=1')): 'Siege'}

BASELINE_ABILITIES = {'Supersoldier'}
POWER_FACTIONS = {'KNIGHT': 'VOIDWATCH', 'SWARM': 'SWARM'}


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def q(v):
    """SQL literal."""
    if v is None:
        return 'null'
    if isinstance(v, (int, float)):
        return str(int(v)) if float(v).is_integer() else str(v)
    s = str(v)
    assert '\n' not in s and '&' not in s, f'unsafe text: {s!r}'
    return "'" + s.replace("'", "''") + "'"


def clean(text):
    if text is None:
        return None
    t = str(text).strip().replace('`', '').replace('~', '')
    t = t.replace('\u201c', '"').replace('\u201d', '"').replace('\u2019', "'").replace('\u2014', '-')
    return re.sub(r'\s+', ' ', t)


def split_list(cell):
    if cell is None:
        return []
    return [p.strip() for p in str(cell).split(',') if p.strip()]


def id_list(cell):
    if cell is None:
        return []
    return [int(p) for p in str(cell).replace(' ', '').split(',') if p]


def rows(ws):
    hdr = [c.value for c in ws[1]]
    for r in ws.iter_rows(min_row=2, values_only=True):
        if r[0] is None or (len(r) > 1 and r[1] is None and r[0] is None):
            continue
        yield dict(zip(hdr, r))


class Terms:
    def __init__(self):
        self.t = {}        # code -> dict(type, kind, ref_type, definition)
        self.order = []

    def add(self, code, ttype, definition=None, kind='NONE', ref_type=None):
        assert code not in self.t, f'duplicate term {code}'
        self.t[code] = dict(type=ttype, kind=kind, ref_type=ref_type, definition=definition)
        self.order.append(code)

    def kind(self, code):
        return self.t[code]['kind']

    def ttype(self, code):
        return self.t[code]['type']

    # -- token parsing ------------------------------------------------------
    def lookup(self, word):
        """code or alias -> (code, fixed_ref, fixed_num) or None"""
        if word in self.t:
            return word, None, None
        if word in ALIASES:
            a = ALIASES[word]
            return a[0], a[1], a[2]
        return None

    def parse(self, token):
        """'BRUTAL 1' -> dict(code, num, ref, attr, children)"""
        tok = clean(token).upper()
        res = dict(code=None, num=None, ref=None, attr=None, children=[])

        def done(code, num=None, ref=None, attr=None, children=None):
            res.update(code=code, num=num, ref=ref, attr=attr, children=children or [])
            self.check(res, token)
            return res

        hit = self.lookup(tok)
        if hit:
            return done(hit[0], hit[2], hit[1])

        m = re.match(r'^(.*?)\s*(\d+(?:\.\d+)?)\s*"?$', tok)
        if m and m.group(1):
            base, n = m.group(1).strip(), float(m.group(2))
            for cand in (base + ' (X)', base + '(X)'):
                hit = self.lookup(cand)
                if hit:
                    return done(hit[0], n)

        m = re.match(r'^(.*?)\s*\((.+)\)$', tok)
        if m:
            base, param = m.group(1).strip(), m.group(2).strip()
            hit = self.lookup(base + ' (X)')
            if hit:
                code = hit[0]
                k = self.kind(code)
                if k == 'TERM_REF':
                    ref = self.lookup(param)
                    assert ref, f'{token}: unknown reference {param}'
                    return done(code, ref=ref[0])
                if k == 'ATTRIBUTE_REF':
                    assert param in ATTRIBUTE_NAMES, f'{token}: unknown attribute {param}'
                    return done(code, attr=ATTRIBUTE_NAMES[param])
                if k == 'TRAIT_REF':
                    return done(code, children=[self.parse(param)])
                raise AssertionError(f'{token}: {code} does not take a word value')

        if tok.startswith('ANTI-'):
            kw = self.lookup(tok[5:])
            assert kw and self.ttype(kw[0]) == 'KEYWORD', f'{token}: unknown keyword'
            return done('ANTI-(X)', ref=kw[0])

        hit = self.lookup(tok + ' (X)')
        if hit and self.kind(hit[0]) in ('NUMBER', 'DISTANCE'):
            return done(hit[0])   # bare STUN / SCATTER / PINNING: value not given

        raise AssertionError(f'cannot parse trait token {token!r}')

    def check(self, r, token):
        code = r['code']
        assert code in self.t, f'{token}: unknown term {code}'
        k = self.kind(code)
        if k == 'TERM_REF':
            assert r['ref'], f'{token}: needs a value'
            want = self.t[code]['ref_type']
            got = self.ttype(r['ref'])
            assert got == want, f'{token}: {r["ref"]} is a {got}, {code} needs a {want}'
        elif k in ('NUMBER', 'DISTANCE'):
            assert not r['ref'] and not r['attr'], token
        elif k == 'NONE':
            assert r['num'] is None and not r['ref'] and not r['attr'], f'{token}: {code} takes no value'


def trait_key(p):
    return f"{p['code']}={'' if p['num'] is None else q(p['num'])}{p['ref'] or ''}{p['attr'] or ''}" + \
        ''.join('(' + trait_key(c) + ')' for c in p['children'])


def trait_calls(owner, var, parsed, out, seq_start=10):
    """PL/SQL lines that write parsed traits for owner ('item'|'unit'|'class')."""
    seq = seq_start
    for p in parsed:
        args = [var, q(p['code'])]
        if p['num'] is not None:
            args.append('p_num => ' + q(p['num']))
        if p['ref']:
            args.append('p_ref => ' + q(p['ref']))
        if p['attr']:
            args.append('p_attr => ' + q(p['attr']))
        args.append(f'p_seq => {seq}')
        if p['children']:
            out.append(f"  l_parent := vw_catalog.new_{owner}_trait({', '.join(args)});")
            for i, c in enumerate(p['children']):
                cargs = [var, q(c['code'])]
                if c['num'] is not None:
                    cargs.append('p_num => ' + q(c['num']))
                if c['ref']:
                    cargs.append('p_ref => ' + q(c['ref']))
                if c['attr']:
                    cargs.append('p_attr => ' + q(c['attr']))
                cargs.append('p_parent => l_parent')
                cargs.append(f'p_seq => {10 * (i + 1)}')
                out.append(f"  vw_catalog.{owner}_trait({', '.join(cargs)});")
        else:
            out.append(f"  vw_catalog.{owner}_trait({', '.join(args)});")
        seq += 10


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main(src, dst):
    wb = openpyxl.load_workbook(src)
    terms = Terms()
    out = []
    w = out.append

    # ---- terms from the rules dictionary --------------------------------
    sheet_rules = []
    for r in wb['Rules_Dictionary'].iter_rows(min_row=2, max_col=2, values_only=True):
        if r[0]:
            sheet_rules.append((clean(r[0]).upper(), clean(r[1])))

    cond_defs = {}
    for r in rows(wb['Ref_Conditions']):
        cond_defs[clean(r['Condition_Name']).upper()] = clean(r.get('Condition_Effect'))

    for code, definition in sheet_rules:
        if code in ACTIONS:
            terms.add(code, 'ACTION', ACTIONS[code][1] or definition)
        elif code in CONCEPTS:
            terms.add(code, 'CONCEPT', definition, 'NUMBER' if code.endswith('(X)') else 'NONE')
        elif code in MUNITION_TYPES:
            terms.add(code, 'MUNITION_TYPE', MUNITION_TYPES[code] or definition)
        elif code in TERM_REF:
            terms.add(code, 'TRAIT', definition, 'TERM_REF', TERM_REF[code])
        elif code in ATTRIBUTE_REF:
            terms.add(code, 'TRAIT', definition, 'ATTRIBUTE_REF')
        elif code in TRAIT_REF:
            terms.add(code, 'TRAIT', definition, 'TRAIT_REF')
        elif code in DISTANCE:
            terms.add(code, 'TRAIT', definition, 'DISTANCE')
        elif code.endswith('(X)'):
            terms.add(code, 'TRAIT', definition, 'NUMBER')
        else:
            terms.add(code, 'TRAIT', definition)

    for code, (tags, d) in ACTIONS.items():
        if code not in terms.t:
            terms.add(code, 'ACTION', d)
    for code, d in MUNITION_TYPES.items():
        if code not in terms.t:
            terms.add(code, 'MUNITION_TYPE', d)
    for code, d in EXTRA_TRAITS.items():
        terms.add(code, 'TRAIT', d, 'DISTANCE' if code in DISTANCE else 'NUMBER')

    for code, (_, effect, _, _) in CONDITIONS.items():
        terms.add(code, 'CONDITION', effect or cond_defs.get(code))
    for code in cond_defs:
        assert code in CONDITIONS, f'condition {code} has no section 10 mapping'

    # keywords: units' keyword column + extras
    unit_rows = [r for r in rows(wb['Master_NPCs']) if r.get('NAME')]
    kw_seen = []
    for r in unit_rows:
        for k in split_list(r['KEYWORDS']):
            k = k.upper()
            if k not in kw_seen and k not in EXTRA_KEYWORDS:
                kw_seen.append(k)
    for k in sorted(kw_seen):
        if k in terms.t:
            # only allowed where the keyword is one we drop from its unit anyway
            assert any(k == kw for (_, kw) in DROP_UNIT_KEYWORDS), f'keyword {k} collides with a {terms.ttype(k)}'
            continue
        terms.add(k, 'KEYWORD')
    for k, d in EXTRA_KEYWORDS.items():
        terms.add(k, 'KEYWORD', d)

    for a, (code, ref, num, kind) in ALIASES.items():
        assert a not in terms.t, f'alias {a} is also a code'
        assert code in terms.t and (ref is None or ref in terms.t), a

    # ---- header -----------------------------------------------------------
    w('--------------------------------------------------------------------------------')
    w('-- Voidwatch: catalog load (GENERATED by tools/gen_load_sql.py - do not edit)')
    w(f'-- Source: {src.split("/")[-1]}')
    w('-- Run after 10_seed_reference.sql, on empty catalog tables.')
    w('--------------------------------------------------------------------------------')
    w('set define off')
    w('begin vw_audit.set_logging(false); end;')
    w('/')
    w('')

    # ---- terms --------------------------------------------------------------
    w('-- Rules vocabulary ------------------------------------------------------------')
    for code in terms.order:
        t = terms.t[code]
        w('insert into vw_term (code, term_type, value_kind, value_ref_type, definition) values '
          f"({q(code)}, {q(t['type'])}, {q(t['kind'])}, {q(t['ref_type'])}, {q(t['definition'])});")
    w('')
    for i, (code, (applied, _, removed, track)) in enumerate(CONDITIONS.items()):
        w('insert into vw_condition (term_id, applied_by, removed_by, track_in_play, sort_order) '
          f"select term_id, {q(applied)}, {q(removed)}, {q(track)}, {10 * (i + 1)} from vw_term where code = {q(code)};")
    for code, (tags, _) in ACTIONS.items():
        w(f"insert into vw_action (term_id, ap_cost) select term_id, 1 from vw_term where code = {q(code)};")
        for tag in tags:
            w(f"insert into vw_action_tag (term_id, tag_code) select term_id, {q(tag)} from vw_term where code = {q(code)};")
    w('')
    for a, (code, ref, num, kind) in ALIASES.items():
        w('insert into vw_term_alias (alias_text, term_id, fixed_ref_term_id, fixed_num_value, alias_kind) '
          f"values ({q(a)}, vw_catalog.term_id({q(code)}), "
          f"{'vw_catalog.term_id(' + q(ref) + ')' if ref else 'null'}, {q(num)}, {q(kind)});")
    w('')

    # ---- factions -------------------------------------------------------------
    w('-- Factions ---------------------------------------------------------------------')
    w("insert into vw_faction (code, name, is_player_side, status, sort_order) values ('VOIDWATCH', 'Voidwatch', 'Y', 'ACTIVE', 10);")
    w("insert into vw_faction_keyword (faction_id, keyword_term_id) values (vw_catalog.faction_id('VOIDWATCH'), vw_catalog.term_id('KNIGHT'));")
    w("insert into vw_faction_keyword (faction_id, keyword_term_id) values (vw_catalog.faction_id('VOIDWATCH'), vw_catalog.term_id('VOIDWATCH'));")
    for r in rows(wb['Ref_ThreatTypes']):
        code = r['Short_Name'].strip().upper()
        status = 'ACTIVE' if code in FACTION_KEYWORD else 'COMING_LATER'
        w(f"insert into vw_faction (code, name, is_player_side, status, sort_order) values "
          f"({q(code)}, {q(clean(r['Faction_Name']))}, 'N', {q(status)}, {10 * (int(r['Faction_Id']) + 1)});")
        if code in FACTION_KEYWORD:
            w(f"insert into vw_faction_keyword (faction_id, keyword_term_id) values "
              f"(vw_catalog.faction_id({q(code)}), vw_catalog.term_id({q(FACTION_KEYWORD[code])}));")
    w('')

    # ---- classes --------------------------------------------------------------
    w('-- Knight classes ---------------------------------------------------------------')
    class_names = {}
    for r in rows(wb['Ref_Classes']):
        cid, name = int(r['Class_ID']), clean(r['Class_Name'])
        class_names[cid] = name
        attr = clean(r['Stats']).upper()
        attr = ATTRIBUTE_NAMES.get(attr, attr)
        lines = []
        trait_calls('class', 'l_id', [terms.parse(t) for t in split_list(r['Traits'])], lines)
        w('declare l_id number; l_parent number; begin')
        w(f"  insert into vw_class (name, base_wounds, bonus_attribute_code, sort_order) values "
          f"({q(name)}, {q(r['Base_Wounds'])}, {q(attr)}, {10 * cid}) returning class_id into l_id;")
        out.extend(lines)
        w('end;')
        w('/')
    all_classes = set(class_names)
    w('')

    def allowed_class_lines(cell, out_lines):
        ids = set(id_list(cell))
        assert ids <= all_classes, f'unknown class id in {cell}'
        if ids and ids != all_classes:
            for cid in sorted(ids):
                out_lines.append(f"  insert into vw_item_allowed_class (item_id, class_id) values (l_id, vw_catalog.class_id({q(class_names[cid])}));")

    # ---- armor ----------------------------------------------------------------
    w('-- Armor --------------------------------------------------------------------------')
    armor_names = {}
    for r in rows(wb['Ref_Armor']):
        aid, name = int(r['Armor_ID']), clean(r['Armor_Name'])
        armor_names[aid] = name
        stats = {k.strip().upper(): int(v) for k, v in (p.split(':') for p in str(r['Profile']).split('|'))}
        lines = []
        trait_calls('item', 'l_id', [terms.parse(t) for t in split_list(r['Traits'])], lines)
        allowed_class_lines(r['Allowed_Classes'], lines)
        w('declare l_id number; l_parent number; begin')
        w(f"  insert into vw_item (item_type, faction_id, name) values ('ARMOR', vw_catalog.faction_id('VOIDWATCH'), {q(name)}) returning item_id into l_id;")
        w(f"  insert into vw_armor (item_id, spd, bod, mnd, wil, sig, arm, wounds_mod, keyword_term_id) values "
          f"(l_id, {stats['SPD']}, {stats['BOD']}, {stats['MND']}, {stats['WIL']}, {stats['SIG']}, {stats['ARM']}, "
          f"{q(r['Wounds_Mod'])}, vw_catalog.term_id({q(name.upper())}));")
        out.extend(lines)
        w('end;')
        w('/')
    all_armor = set(armor_names)
    w('')

    def required_armor_lines(cell, out_lines):
        ids = set(id_list(cell))
        assert ids <= all_armor, f'unknown armor id in {cell}'
        if ids and ids != all_armor:
            for aid in sorted(ids):
                out_lines.append(f"  insert into vw_item_required_armor (item_id, armor_item_id) values "
                                 f"(l_id, vw_catalog.item_id('ARMOR', {q(armor_names[aid])}, 'VOIDWATCH'));")

    def item_block(item_type, faction, name, traits_cell, rules_text=None, subtype_sql=None,
                   classes=None, armor=None, munition_types=(), variant=None, base=None):
        parsed, muns = [], list(munition_types)
        for tok in split_list(traits_cell):
            p = terms.parse(tok)
            if terms.ttype(p['code']) == 'MUNITION_TYPE':
                if item_type == 'ABILITY':      # an Order that grants a munition type
                    parsed.append(dict(code='MUNITIONS (X)', num=None, ref=p['code'], attr=None, children=[]))
                elif p['code'] not in muns:
                    muns.append(p['code'])
                continue
            parsed.append(p)
        lines = []
        trait_calls('item', 'l_id', parsed, lines)
        for m in muns:
            lines.append(f"  insert into vw_item_munition_type (item_id, munition_type_term_id) values (l_id, vw_catalog.term_id({q(m)}));")
        allowed_class_lines(classes, lines)
        required_armor_lines(armor, lines)
        w('declare l_id number; l_parent number; begin')
        base_sql = f"vw_catalog.item_id({q(item_type)}, {q(base)}, {q(faction)})" if base else 'null'
        w(f"  insert into vw_item (item_type, faction_id, name, base_item_id, variant_label, rules_text) values "
          f"({q(item_type)}, vw_catalog.faction_id({q(faction)}), {q(name)}, {base_sql}, {q(variant)}, {q(rules_text)}) "
          f"returning item_id into l_id;")
        if subtype_sql:
            w('  ' + subtype_sql)
        out.extend(lines)
        w('end;')
        w('/')

    # ---- knight weapons, equipment, abilities, munitions -----------------------
    w('-- Knight weapons -----------------------------------------------------------------')
    for r in rows(wb['Ref_Weapons']):
        item_block('WEAPON', 'VOIDWATCH', clean(r['Weapon_Name']), r['Traits'], clean(r['Profile']),
                   f"insert into vw_weapon (item_id, slot_code) values (l_id, {q(clean(r['Wep_Slot']).upper())});",
                   r['Allowed_Classes'], r['Allowed_Armor'])
    w('')
    w('-- Equipment ----------------------------------------------------------------------')
    for r in rows(wb['Ref_Equipment']):
        item_block('EQUIPMENT', 'VOIDWATCH', clean(r['Equip_Name']), r['Traits'], clean(r['Profile']),
                   None, r['Allowed_Classes'], r['Allowed_Armor'])
    w('')
    w('-- Abilities and Orders -----------------------------------------------------------')
    for r in rows(wb['Ref_Abilities']):
        name = clean(r['Ability_Name'])
        kind = 'BASELINE' if name in BASELINE_ABILITIES else 'ORDER'
        item_block('ABILITY', 'VOIDWATCH', name, r['Traits'], clean(r['Profile']),
                   f"insert into vw_ability (item_id, ability_kind) values (l_id, {q(kind)});",
                   r['Allowed_Classes'])
    w('')
    w('-- Munition profiles --------------------------------------------------------------')
    for r in rows(wb['Ref_Munitions']):
        mtype = clean(r['Munition_Type']).upper()
        faction = 'SWARM' if mtype == 'VENOM MINE' else 'VOIDWATCH'
        item_block('MUNITION', faction, clean(r['Munition_Name']), r['Traits'], munition_types=[mtype])
    w('')

    # ---- enemy weapons ------------------------------------------------------------
    w('-- Enemy weapons (from the units\' weapon columns) ---------------------------------')
    weapons = {}   # name -> {key: (traits_cell, count)}
    first_seen = []
    for r in unit_rows:
        for col in ('WEAP_P', 'WEAP_S'):
            cell = r[col]
            if not cell:
                continue
            name, _, traits = str(cell).partition('|')
            name, traits = clean(name).upper(), clean(traits)
            key = tuple(sorted(trait_key(terms.parse(t)) for t in split_list(traits)))
            weapons.setdefault(name, {})
            cnt = weapons[name].get(key, (traits, 0))[1]
            weapons[name][key] = (traits, cnt + 1)
            if name not in first_seen:
                first_seen.append(name)
    weapon_variant = {}   # (name, key) -> variant label or None
    for name in first_seen:
        profiles = weapons[name]
        base_key = max(profiles, key=lambda k: profiles[k][1])
        weapon_variant[(name, base_key)] = None
        item_block('WEAPON', 'SWARM', name, profiles[base_key][0],
                   subtype_sql="insert into vw_weapon (item_id, slot_code) values (l_id, null);")
        for key, (traits, _) in profiles.items():
            if key == base_key:
                continue
            label = VARIANT_LABELS.get((name, key))
            assert label, f'enemy weapon {name} has an unlabelled variant {key}; add it to VARIANT_LABELS'
            weapon_variant[(name, key)] = label
            item_block('WEAPON', 'SWARM', name, traits, variant=label, base=name,
                       subtype_sql="insert into vw_weapon (item_id, slot_code) values (l_id, null);")
    w('')

    # ---- units ------------------------------------------------------------------
    w('-- Threat units -------------------------------------------------------------------')
    for r in unit_rows:
        name = clean(r['NAME']).upper()
        faction = 'SWARM'
        lines = []
        trait_calls('unit', 'l_id', [terms.parse(t) for t in split_list(r['TRAITS'])], lines)
        for k in split_list(r['KEYWORDS']):
            k = k.upper()
            if k == FACTION_KEYWORD.get(faction) or (name, k) in DROP_UNIT_KEYWORDS:
                continue
            lines.append(f"  insert into vw_unit_keyword (unit_id, keyword_term_id) values (l_id, vw_catalog.term_id({q(k)}));")
        for col, slot in (('WEAP_P', 'PRIMARY'), ('WEAP_S', 'SECONDARY')):
            cell = r[col]
            if not cell:
                continue
            wname, _, traits = str(cell).partition('|')
            wname = clean(wname).upper()
            key = tuple(sorted(trait_key(terms.parse(t)) for t in split_list(clean(traits))))
            label = weapon_variant[(wname, key)]
            lines.append(f"  insert into vw_unit_weapon (unit_id, item_id, slot) values "
                         f"(l_id, vw_catalog.item_id('WEAPON', {q(wname)}, 'SWARM', {q(label)}), {q(slot)});")
        w('declare l_id number; l_parent number; begin')
        w(f"  insert into vw_unit (faction_id, name, threat_cost, spd, bod, mnd, wil, sig, arm, wnd, ap) values "
          f"(vw_catalog.faction_id({q(faction)}), {q(name)}, {q(r['COST'])}, {q(r['SPEED'])}, {q(r['BODY'])}, "
          f"{q(r['MIND'])}, {q(r['WILL'])}, {q(r['SIGNATURE'])}, {q(r['ARMOR'])}, {q(r['WOUNDS'])}, {q(r['AP'])}) "
          f"returning unit_id into l_id;")
        out.extend(lines)
        w('end;')
        w('/')
    w('')

    # ---- powers -------------------------------------------------------------------
    w('-- Channeled powers ---------------------------------------------------------------')
    powers = {}
    for r in rows(wb['Ref_Channel']):
        name = clean(r['Power_Name'])
        desc = clean(r['Power_Description'])
        m = re.match(r'^STRAIN\s+(\d+)\.\s*(.*)$', desc)
        strain, desc = (int(m.group(1)), m.group(2)) if m else (None, desc)
        kws = [k.upper() for k in split_list(r['Power_Keywords'])]
        p = powers.setdefault(name, dict(desc=desc, strain=strain, sustain='N', access=[]))
        assert p['desc'] == desc and p['strain'] == strain, f'power {name} listed twice with different text'
        if 'SUSTAIN' in kws:
            p['sustain'] = 'Y'
        facs = [POWER_FACTIONS[k] for k in kws if k in POWER_FACTIONS]
        attrs = [ATTRIBUTE_NAMES[k] for k in kws if k in ATTRIBUTE_NAMES]
        others = [k for k in kws if k not in POWER_FACTIONS and k not in ATTRIBUTE_NAMES and k != 'SUSTAIN']
        assert facs and attrs and not others, f'power {name}: keywords {kws}'
        for f in facs:
            for a in attrs:
                if (f, a) not in p['access']:
                    p['access'].append((f, a))
    for name, p in powers.items():
        w('declare l_id number; begin')
        w(f"  insert into vw_power (name, description, strain, sustain) values "
          f"({q(name)}, {q(p['desc'])}, {q(p['strain'])}, {q(p['sustain'])}) returning power_id into l_id;")
        for f, a in p['access']:
            w(f"  insert into vw_power_access (power_id, faction_id, attribute_code) values (l_id, vw_catalog.faction_id({q(f)}), {q(a)});")
        w('end;')
        w('/')
    w('')

    w('begin vw_audit.set_logging(true); end;')
    w('/')
    w('commit;')
    w('')
    w('-- What was loaded')
    w("select 'terms' what, count(*) n from vw_term union all")
    w("select 'aliases', count(*) from vw_term_alias union all")
    w("select 'factions', count(*) from vw_faction union all")
    w("select 'classes', count(*) from vw_class union all")
    w("select 'items: ' || lower(item_type), count(*) from vw_item group by item_type union all")
    w("select 'units', count(*) from vw_unit union all")
    w("select 'powers', count(*) from vw_power union all")
    w("select 'item traits', count(*) from vw_item_trait union all")
    w("select 'unit traits', count(*) from vw_unit_trait;")

    for line in out:
        assert len(line.encode('utf-8')) < 2400, f'line too long for SQL*Plus: {line[:80]}'
    with open(dst, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + '\n')

    print(f'{dst}: {len(terms.order)} terms, {len(ALIASES)} aliases, {len(unit_rows)} units, '
          f'{len(first_seen)} enemy weapons, {len(powers)} powers')


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
