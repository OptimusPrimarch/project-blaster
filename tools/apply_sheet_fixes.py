"""Port of the Apps Script vwDataFixes* functions, applied to the .xlsx export.

Usage: python3 -I apply_fixes.py IN.xlsx OUT.xlsx
Mirrors each Apps Script helper's check-before-write behaviour and logs every change.
"""
import re
import sys

import openpyxl
from openpyxl.styles import Font
from openpyxl.worksheet.cell_range import MultiCellRange
from openpyxl.worksheet.formula import ArrayFormula
from openpyxl.utils import get_column_letter

TAB_NPCS, TAB_RULES, TAB_CLASSES = 'Master_NPCs', 'Rules_Dictionary', 'Ref_Classes'
TAB_ARMOR, TAB_WEAPONS, TAB_EQUIPMENT = 'Ref_Armor', 'Ref_Weapons', 'Ref_Equipment'
TAB_ABILITIES, TAB_CONDITIONS, TAB_CHANNEL = 'Ref_Abilities', 'Ref_Conditions', 'Ref_Channel'
TAB_MUNITIONS = 'Ref_Munitions'

LOG = []


def log(msg):
    LOG.append(msg)


def S(v):
    return '' if v is None else str(v)


def is_formula(v):
    return isinstance(v, str) and v.startswith('=')


def last_row(ws):
    return ws.max_row


def tokens_of(v):
    return [t.strip() for t in S(v).split(',') if t.strip()]


def next_row_by_a(ws):
    last = 0
    for r in range(1, ws.max_row + 1):
        if S(ws.cell(r, 1).value).strip():
            last = r
    return last + 1


def next_id(ws):
    m = 0
    for r in range(2, ws.max_row + 1):
        try:
            m = max(m, int(float(ws.cell(r, 1).value)))
        except (TypeError, ValueError):
            pass
    return m + 1


def rows_named(ws, name, col=2):
    return [r for r in range(2, ws.max_row + 1)
            if S(ws.cell(r, col).value).strip().upper() == name.upper()]


# ---- dropdown handling (setTraitCell_ / passesListRule_) -------------------

def allowed_trait_names(wb):
    ws = wb[TAB_RULES]
    return {S(ws.cell(r, 1).value).strip().upper() for r in range(2, ws.max_row + 1)
            if S(ws.cell(r, 1).value).strip()}


def remove_cell_from_dv(ws, coord):
    for dv in ws.data_validations.dataValidation:
        if coord not in dv.sqref:
            continue
        cells = []
        for rng in dv.sqref.ranges:
            for row in ws.iter_rows(min_row=rng.min_row, max_row=rng.max_row,
                                    min_col=rng.min_col, max_col=rng.max_col):
                cells += [c.coordinate for c in row]
        keep = [c for c in cells if c != coord]
        dv.sqref = MultiCellRange(' '.join(keep))
        return True
    return False


def set_trait_cell(wb, ws, row, col, value):
    cell = ws.cell(row, col)
    for dv in ws.data_validations.dataValidation:
        if cell.coordinate in dv.sqref and dv.type == 'list' and dv.showErrorMessage:
            allowed = allowed_trait_names(wb)
            if not all(t.upper() in allowed for t in tokens_of(value)):
                remove_cell_from_dv(ws, cell.coordinate)
                log(f'{ws.title} {cell.coordinate}: removed the trait dropdown so the cell can hold a numbered trait')
            break
    cell.value = value


# ---- helpers (one per Apps Script helper) -----------------------------------

def freeze_id_column(ws):
    n = 0
    for r in range(2, ws.max_row + 1):
        v = ws.cell(r, 1).value
        if not is_formula(v):
            continue
        m = re.fullmatch(r'=ROW\((\d+):\1\)-1', v)
        if not m:
            raise ValueError(f'{ws.title} A{r}: unexpected formula {v}')
        ws.cell(r, 1).value = int(m.group(1)) - 1
        n += 1
    if n:
        log(f'{ws.title}: froze {n} ID formulas to plain numbers')


def replace_in_column(ws, col, find, repl):
    for r in range(2, ws.max_row + 1):
        v = ws.cell(r, col).value
        if is_formula(v) or not isinstance(v, str) or find not in v:
            continue
        new = v.replace(find, repl)
        ws.cell(r, col).value = new
        log(f'{ws.title} row {r}: "{v}" -> "{new}"')


def remove_duplicate_rule(ws, name):
    rows = [r for r in range(2, ws.max_row + 1) if S(ws.cell(r, 1).value).strip().upper() == name.upper()]
    for r in reversed(rows[1:]):
        desc = ws.cell(r, 2).value
        ws.delete_rows(r)
        log(f'{TAB_RULES} row {r}: deleted duplicate {name} ("{desc}")')


def ensure_tab(wb, name, headers):
    if name in wb.sheetnames:
        return wb[name]
    ws = wb.create_sheet(name)
    for i, h in enumerate(headers, 1):
        ws.cell(1, i, h).font = Font(bold=True)
    ws.freeze_panes = 'A2'
    log(f'Created tab {name}')
    return ws


def add_munition_if_missing(ws, name, mtype, traits):
    if rows_named(ws, name):
        return
    r = next_row_by_a(ws)
    nid = next_id(ws)
    for i, v in enumerate([nid, name, mtype, traits], 1):
        ws.cell(r, i, v)
    log(f'{TAB_MUNITIONS} row {r}: added {name} ({mtype}: {traits})')


def move_missiles_to_munitions(eq, mun):
    to_delete = []
    for r in range(2, eq.max_row + 1):
        toks = tokens_of(eq.cell(r, 4).value)
        if not any(t.upper() == 'MISSILE' for t in toks):
            continue
        name = S(eq.cell(r, 2).value).strip()
        add_munition_if_missing(mun, name, 'MISSILE', ', '.join(t for t in toks if t.upper() != 'MISSILE'))
        to_delete.append((r, eq.cell(r, 1).value, name))
    for r, rid, name in reversed(to_delete):
        eq.delete_rows(r)
        log(f'{TAB_EQUIPMENT} row {r}: removed {name} (ID {rid} retired — now launcher ammo)')


def add_rule_if_missing(ws, name, desc):
    if any(S(ws.cell(r, 1).value).strip().upper() == name.upper() for r in range(1, ws.max_row + 1)):
        return
    r = next_row_by_a(ws)
    ws.cell(r, 1, name)
    ws.cell(r, 2, desc)
    log(f'{TAB_RULES} row {r}: added {name}')


def upsert_rule(ws, name, desc):
    for r in range(2, ws.max_row + 1):
        if S(ws.cell(r, 1).value).strip().upper() != name.upper():
            continue
        if S(ws.cell(r, 2).value) == desc:
            return
        ws.cell(r, 2).value = desc
        log(f'{TAB_RULES} row {r}: reworded {name}')
        return
    r = next_row_by_a(ws)
    ws.cell(r, 1, name)
    ws.cell(r, 2, desc)
    log(f'{TAB_RULES} row {r}: added {name}')


def replace_trait_token(ws, col, frm, to):
    for r in range(2, ws.max_row + 1):
        v = ws.cell(r, col).value
        if not isinstance(v, str) or not v:
            continue
        toks = [t.strip() for t in v.split(',')]
        if not any(t.upper() == frm.upper() for t in toks):
            continue
        new = ', '.join(to if t.upper() == frm.upper() else t for t in toks)
        ws.cell(r, col).value = new
        log(f'{ws.title} row {r}: "{v}" -> "{new}"')


def add_unit_keyword(ws, unit, kw):
    for r in rows_named(ws, unit, col=1):
        toks = tokens_of(ws.cell(r, 7).value)
        if any(t.upper() == kw.upper() for t in toks):
            return
        toks = sorted(toks + [kw])
        ws.cell(r, 7).value = ', '.join(toks)
        log(f'{TAB_NPCS} row {r}: {unit} keywords -> {", ".join(toks)}')


INCH_RE = re.compile(r'\b(RANGE|SWEEP|CLEAVE|DETECT|INSPIRING)\s+(\d+)(?![\d"”])', re.I)


def add_distance_inch_marks(ws, col):
    for r in range(2, ws.max_row + 1):
        v = ws.cell(r, col).value
        if is_formula(v) or not isinstance(v, str) or not v:
            continue
        new = INCH_RE.sub(r'\1 \2"', v)
        if new == v:
            continue
        ws.cell(r, col).value = new
        log(f'{ws.title} row {r}: "{v}" -> "{new}"')


def remove_unit_weapon_trait(ws, unit, trait):
    for r in rows_named(ws, unit, col=1):
        for c in (4, 5):
            v = S(ws.cell(r, c).value)
            parts = v.split('|')
            if len(parts) < 2:
                continue
            toks = tokens_of(parts[1])
            kept = [t for t in toks if t.upper() != trait.upper()]
            if len(kept) == len(toks):
                continue
            new = parts[0].strip() + ' | ' + ', '.join(kept)
            ws.cell(r, c).value = new
            log(f'{TAB_NPCS} row {r}: "{v}" -> "{new}"')


def set_unit_channel(ws, unit, attr):
    for r in rows_named(ws, unit, col=1):
        v = S(ws.cell(r, 6).value)
        new = re.sub(r'CHANNEL\s*\(\s*[A-Z]+\s*\)', f'CHANNEL ({attr})', v, count=1, flags=re.I)
        if new == v:
            return
        ws.cell(r, 6).value = new
        log(f'{TAB_NPCS} row {r}: {unit} "{v}" -> "{new}"')


def set_power_keywords(ws, power, row_filter, transform):
    for r in rows_named(ws, power):
        toks = [t.upper() for t in tokens_of(ws.cell(r, 4).value)]
        if row_filter and not row_filter(toks):
            continue
        new = ', '.join(transform(list(toks)))
        if new == ', '.join(toks):
            continue
        ws.cell(r, 4).value = new
        log(f'{TAB_CHANNEL} row {r}: {power} keywords "{", ".join(toks)}" -> "{new}"')


def set_power_description(ws, power, desc):
    for r in rows_named(ws, power):
        cur = S(ws.cell(r, 3).value)
        m = re.match(r'(STRAIN \d+\.\s+)', cur, re.I)
        want = m.group(1) + desc if (m and not re.match(r'STRAIN \d+', desc, re.I)) else desc
        if cur == want:
            continue
        ws.cell(r, 3).value = want
        log(f'{TAB_CHANNEL} row {r}: reworded {power}')


def add_power_if_missing(ws, power, keywords, desc):
    want = ','.join(sorted(k.upper() for k in keywords))
    for r in rows_named(ws, power):
        have = ','.join(sorted(t.upper() for t in tokens_of(ws.cell(r, 4).value)))
        if have == want:
            return
    r = next_row_by_a(ws)
    for i, v in enumerate([next_id(ws), power, desc, ', '.join(keywords)], 1):
        ws.cell(r, i, v)
    log(f'{TAB_CHANNEL} row {r}: added {power} ({", ".join(keywords)})')


def add_condition_if_missing(ws, name, effect):
    if any(S(ws.cell(r, 1).value).strip().upper() == name.upper() for r in range(1, ws.max_row + 1)):
        return
    r = next_row_by_a(ws)
    ws.cell(r, 1, name)
    ws.cell(r, 2, effect)
    log(f'{TAB_CONDITIONS} row {r}: added {name}')


def edit_item_traits(wb, ws, item, transform):
    for r in rows_named(ws, item):
        v = S(ws.cell(r, 4).value)
        toks = tokens_of(v)
        new = ', '.join(transform(list(toks)))
        if new == ', '.join(toks):
            continue
        set_trait_cell(wb, ws, r, 4, new)
        log(f'{ws.title} row {r}: {item} "{v}" -> "{new}"')


def set_item_trait_token(wb, ws, item, frm, to):
    edit_item_traits(wb, ws, item, lambda ts: [to if t.upper() == frm.upper() else t for t in ts])


def add_item_trait(wb, ws, item, trait):
    edit_item_traits(wb, ws, item, lambda ts: ts if any(t.upper() == trait.upper() for t in ts) else ts + [trait])


def fill_unit_ap(ws, elite_cost):
    COL = 15
    if not S(ws.cell(1, COL).value).strip():
        ws.cell(1, COL, 'AP').font = Font(bold=True)
        log(f'{TAB_NPCS}: added column O header "AP"')
    filled = {2: [], 3: []}
    for r in range(2, ws.max_row + 1):
        name = S(ws.cell(r, 1).value).strip()
        if not name or S(ws.cell(r, COL).value).strip():
            continue
        try:
            cost = float(ws.cell(r, 2).value or 0)
        except ValueError:
            cost = 0
        ap = 3 if cost >= elite_cost else 2
        ws.cell(r, COL, ap)
        filled[ap].append(name)
    if filled[3]:
        log(f'{TAB_NPCS}: AP 3 (Threat Cost {elite_cost}+) for {len(filled[3])} units: {", ".join(filled[3])}')
    if filled[2]:
        log(f'{TAB_NPCS}: AP 2 for {len(filled[2])} units')


def set_munition_traits(wb, ws, name, traits):
    for r in rows_named(ws, name):
        cur = S(ws.cell(r, 4).value)
        if cur == traits:
            continue
        set_trait_cell(wb, ws, r, 4, traits)
        log(f'{TAB_MUNITIONS} row {r}: {name} "{cur}" -> "{traits}"')


def set_power_strain(ws, power, strain):
    for r in rows_named(ws, power):
        desc = S(ws.cell(r, 3).value)
        if re.match(r'STRAIN \d+', desc, re.I):
            continue
        ws.cell(r, 3).value = f'STRAIN {strain}. {desc}'
        log(f'{TAB_CHANNEL} row {r}: {power} -> STRAIN {strain}')


# ---- the four fix passes -------------------------------------------------------

def fixes_20260929(wb):
    log('== vwDataFixes20260929 ==')
    for t in [TAB_CLASSES, TAB_ARMOR, TAB_WEAPONS, TAB_EQUIPMENT, TAB_ABILITIES, TAB_CHANNEL]:
        freeze_id_column(wb[t])
    replace_in_column(wb[TAB_NPCS], 4, 'HYRBRID TALONS', 'HYBRID TALONS')
    replace_in_column(wb[TAB_NPCS], 4, 'VENOM CANON', 'VENOM CANNON')
    replace_in_column(wb[TAB_EQUIPMENT], 2, 'Morbid Assisant Drone', 'Morbid Assistant Drone')
    replace_in_column(wb[TAB_RULES], 2, 'Oncer per activation', 'Once per activation')
    replace_in_column(wb[TAB_CHANNEL], 3, 'immediatlely', 'immediately')
    remove_duplicate_rule(wb[TAB_RULES], 'STRONG')
    mun = ensure_tab(wb, TAB_MUNITIONS, ['Munition_ID', 'Munition_Name', 'Munition_Type', 'Traits'])
    move_missiles_to_munitions(wb[TAB_EQUIPMENT], mun)
    add_munition_if_missing(mun, 'Accurate Rounds', 'CUSTOM AMMO', 'ACCURATE 2')
    add_munition_if_missing(mun, 'Incendiary Rounds', 'CUSTOM AMMO', 'BURN 2')
    add_munition_if_missing(mun, 'Penetrator Rounds', 'CUSTOM AMMO', 'PEN 1')
    R = wb[TAB_RULES]
    add_rule_if_missing(R, 'GRENADE', 'Munition type. A weapon with `MUNITIONS (GRENADE)` may fire any GRENADE profile.')
    add_rule_if_missing(R, 'MISSILE', 'Munition type. A weapon with `MUNITIONS (MISSILE)` may fire any MISSILE profile.')
    add_rule_if_missing(R, 'MINE', 'Munition type. A weapon with `MUNITIONS (MINE)` may fire any MINE profile.')


def fixes_20260930(wb):
    log('== vwDataFixes20260930 ==')
    R = wb[TAB_RULES]
    upsert_rule(R, 'PARRY', 'Melee attacks against the bearer of this weapon have DISADVANTAGE 1.')
    upsert_rule(R, 'HEAVY', 'This weapon cannot be used in an activation in which the bearer has already moved, and the bearer may not take movement actions after using it in the same activation.')
    upsert_rule(R, 'GUIDED', 'Attacks with this weapon against a `TARGETED` model ignore all DISADVANTAGE and need no line of sight.')
    upsert_rule(R, 'SILENT', "This weapon's attacks are not an eligible trigger for OVERWATCH.")
    upsert_rule(R, 'BODY +(X)', "Treat this model's BODY as X higher for BODY checks.")
    upsert_rule(R, 'MIND +(X)', "Treat this model's MIND as X higher for tests made using this item (usually INTERACT actions).")
    upsert_rule(R, 'WILL +(X)', "Treat this model's WILL as X higher for tests made using this item (usually INTERACT actions).")
    upsert_rule(R, 'LOBBED', "This profile is thrown. Use the thrower's BODY as the TN instead of SIG, or instead of the X in `SCATTER (X)`. Fired from a `MUNITIONS (X)` weapon, it is launched instead: it loses LOBBED and gains SCATTER 6.")
    upsert_rule(R, 'MUNITIONS (X)', 'This weapon chooses a profile from the X list each time it fires. A `LOBBED` profile fired this way is launched, not thrown: it loses LOBBED and gains SCATTER 6.')
    upsert_rule(R, 'INSPIRING (X)', 'Allied models within X" of this one are `INSPIRED`.')
    replace_trait_token(wb[TAB_EQUIPMENT], 4, 'FLY', 'FLYER')
    replace_trait_token(wb[TAB_ABILITIES], 4, 'IMMUNE (BURNED)', 'IMMUNITY (BURNED)')
    add_unit_keyword(wb[TAB_NPCS], 'TYRANT ASSASSIN', 'PSIONIC')
    for t, c in [(TAB_WEAPONS, 4), (TAB_EQUIPMENT, 4), (TAB_ABILITIES, 4), (TAB_ARMOR, 4), (TAB_CLASSES, 5),
                 (TAB_NPCS, 4), (TAB_NPCS, 5), (TAB_NPCS, 6)]:
        add_distance_inch_marks(wb[t], c)
    N = wb[TAB_NPCS]
    replace_in_column(N, 4, 'MUNITIONS (MINE)', 'MUNITIONS (VENOM MINE)')
    replace_in_column(N, 5, 'MUNITIONS (MINE)', 'MUNITIONS (VENOM MINE)')
    remove_unit_weapon_trait(N, 'MORTAR MINELAYER', 'BURN 2')
    mun = ensure_tab(wb, TAB_MUNITIONS, ['Munition_ID', 'Munition_Name', 'Munition_Type', 'Traits'])
    add_munition_if_missing(mun, 'Acid Burster', 'VENOM MINE', 'BLAST 3, BURN 2, TEMPLATE (L)')
    add_munition_if_missing(mun, 'Bore Mine', 'VENOM MINE', 'BLAST 5, PEN 3, TEMPLATE (S)')
    add_munition_if_missing(mun, 'Spore Cloud', 'VENOM MINE', 'BLAST 1, SMOKE, STUN, TEMPLATE (L)')
    for n in ['FLOATER WARLOCK', 'LEAPER WARLOCK', 'FLOATER SORCERER', 'HYBRID COMMANDER', 'MORTAR WARLOCK',
              'TYRANT COMMANDER', 'SIEGE WARLOCK', 'TYRANT MESSENGER', 'TYRANT ASSASSIN', 'TYRANT FLOATER']:
        set_unit_channel(N, n, 'WILL')
    C = wb[TAB_CHANNEL]
    for p in ['Creeping Tendrils', 'Venomous Thoughts', 'Psionic Maw', 'Frothing Hunger']:
        set_power_keywords(C, p, None, lambda kw: ['WILL' if k == 'MIND' else k for k in kw])
    lance = ('Make an attack against a target in your line of sight, using the attribute this model channels '
             'with as the TN. Unless the target has the PSIONIC keyword, this attack ignores armor.')
    set_power_keywords(C, 'Psionic Lance', lambda kw: 'KNIGHT' in kw, lambda kw: ['KNIGHT', 'MIND'])
    add_power_if_missing(C, 'Psionic Lance', ['SWARM', 'WILL'], lance)
    set_power_description(C, 'Psionic Lance', lance)
    set_power_description(C, 'Creeping Tendrils', "Choose a point of impact in this model's line of sight, then scatter it using the attribute this model channels with as the TN. Resolve this effect at the new point of impact with BLAST 5, STUN, and TEMPLATE (B).")


def fixes_20260930b(wb):
    log('== vwDataFixes20260930b ==')
    R = wb[TAB_RULES]
    for name, desc in [
        ('TN', 'Target number. Roll 4d10: each die under the TN is one success, and a die equal to the TN is a critical hit worth two. Checks, tests and saves all mean the same thing: a roll against a TN.'),
        ('AP', 'Action points. A model spends AP on actions during its activation; unused AP is lost when it ends. Most models have 2 AP; Knights and elite enemies have 3. A model that reacts before activating loses 1 AP from that activation.'),
        ('ADVANTAGE (X)', 'Roll X extra dice along with the standard 4, then remove X dice, choosing the worst unsuccessful results. Count successes from the rest.'),
        ('DISADVANTAGE (X)', 'Roll X extra dice along with the standard 4, then remove X dice, choosing the best successful results. Count successes from the rest.'),
        ('STRAIN (X)', 'This power needs X or more successes on its Channel roll to take effect. A Channel roll with 0 successes is a Perilous Act: the power fails, and the channeler takes 1 wound (bypassing ARM) and gains a STUNNED token.'),
        ('SUSTAIN', 'This power can be maintained after it is manifested: spend 1 AP each activation to keep it active (no roll needed). It ends at once if the AP is not spent or the channeler is DOWNED.'),
        ('ADVANCE', "Action (1 AP). Move up to SPEED in inches. Difficult terrain and climbing cost double. The model can't move through other models or impassable terrain unless it is a FLYER."),
        ('REPOSITION', 'Action (1 AP). Change stance to standing or PRONE, then move up to half SPEED.'),
        ('SHOOT', 'Action (1 AP). A ranged attack against a visible target in range and in the front arc. It can also be made as a reaction.'),
        ('STRIKE', 'Action (1 AP). A melee attack against an enemy within 1". It can also be made as a reaction.'),
        ('DODGE', 'Action (1 AP), also a reaction. Make a BODY test and move up to 1" per success. As a reaction, if the dodger scores more successes, it moves before the attack resolves and may escape it; otherwise the attack resolves first and the model moves afterwards if it survives.'),
        ('INTERACT', 'Action (1 AP). Covers First Aid, hacking, operating objectives and picking things up. The model must be within 1" of its target, not within 1" of an enemy (unless that enemy is the target), and able to take movement actions.'),
        ('OVERWATCH', 'Action (1 AP). Place one OVERWATCH token by this model. Each token can be spent to make one reaction (SHOOT, STRIKE or DODGE) outside the normal activation order. A model may hold several tokens.'),
        ('BRACE', 'Action (1 AP). Until it moves, this model may attack with HEAVY weapons even without STRONG.'),
        ('HEAVY', 'Unless the bearer has STRONG, it must take the BRACE action before attacking with this weapon.'),
        ('SILENT', 'Firing this weapon does not break SHROUD, and its attacks cannot trigger reactions (including OVERWATCH).'),
        ('ACCURATE (X)', 'Attacks with this weapon gain ADVANTAGE X.'),
        ('BODY +(X)', "Treat this model's BODY as X higher for BODY checks (also called tests or saves), such as throwing a LOBBED profile or resisting BURNED."),
    ]:
        upsert_rule(R, name, desc)
    cond = wb[TAB_CONDITIONS]
    if not S(cond.cell(1, 2).value).strip():   # Code.gs schema: B = Condition_Effect
        cond.cell(1, 2, 'Condition_Effect').font = Font(bold=True)
        log(f'{TAB_CONDITIONS}: added column B header "Condition_Effect"')
    add_condition_if_missing(cond, 'SHROUD', "Concealed: this model can't be chosen as the target of a ranged attack, and can't be reacted to unless its own action breaks SHROUD. It gains +1 ARM against BLAST. Firing a non-SILENT weapon breaks SHROUD, and TARGETED removes it. Only models with STEALTH can gain SHROUD: they deploy with it and regain it by ending an action in cover, not in base contact with an enemy. A camo marker may stand in for the model while it is hidden.")
    set_power_description(wb[TAB_CHANNEL], 'Veil Sight', "STRAIN 3. Enemy models in this model's line of sight immediately lose SHROUD, and can't regain it until the end of the round. Do not resolve SHADOW, if they have it.")
    upsert_rule(R, 'DAMPENER', 'This model ignores Perilous Acts: a Channel roll with 0 successes simply fails. Once per round, when an enemy within 12" channels a power, this model may contest it with a WILL test; if it wins, the power fails.')
    set_item_trait_token(wb, wb[TAB_EQUIPMENT], 'Psionic Dampener Cowl', 'MIND +1', 'DAMPENER')
    upsert_rule(R, 'INTERACT ADVANTAGE (X)', 'This model performs INTERACT actions with ADVANTAGE X.')
    upsert_rule(R, 'INTERACT DISADVANTAGE (X)', 'This model performs INTERACT actions with DISADVANTAGE X.')
    A = wb[TAB_ARMOR]
    add_item_trait(wb, A, 'Recon', 'INTERACT ADVANTAGE 1')
    add_item_trait(wb, A, 'Reinforced', 'INTERACT DISADVANTAGE 1')
    add_item_trait(wb, A, 'Breacher', 'INTERACT DISADVANTAGE 2')
    fill_unit_ap(wb[TAB_NPCS], 5)


def fixes_20261009(wb):
    log('== vwDataFixes20261009 ==')
    R = wb[TAB_RULES]
    upsert_rule(R, 'MINE', "A mine stays on the table where it is placed or lands. It detonates when an enemy model moves, or is moved, within its template: a small teardrop, TEMPLATE (S), with the narrow end at the mine, pointing the way the placing player chooses. Resolve the mine's profile against every model under the template, then remove the mine. A weapon with `MUNITIONS (MINE)` may fire any MINE profile, and VENOM MINE profiles are mines too.")
    E = wb[TAB_EQUIPMENT]
    set_item_trait_token(wb, E, 'Frag Mines', 'TEMPLATE (L)', 'TEMPLATE (S)')
    set_item_trait_token(wb, E, 'Shock Mines', 'TEMPLATE (L)', 'TEMPLATE (S)')
    M = wb[TAB_MUNITIONS]
    set_munition_traits(wb, M, 'Acid Burster', 'BLAST 3, BURN 2, MINE, SCATTER 6, TEMPLATE (S)')
    set_munition_traits(wb, M, 'Bore Mine', 'BLAST 5, BURN 2, MINE, PEN 3, SCATTER 6, TEMPLATE (S)')
    set_munition_traits(wb, M, 'Spore Cloud', 'BLAST 1, BURN 2, MINE, SCATTER 6, SMOKE, STUN, TEMPLATE (S)')
    upsert_rule(R, 'STRAIN (X)', 'This power needs X or more successes on its Channel roll to take effect. A typical channeler averages about 3 successes, so STRAIN 1-2 is easy, 3 is a fair gamble, and 4-5 is hard. A Channel roll with 0 successes is a Perilous Act: the power fails, and the channeler takes 1 wound (bypassing ARM) and gains a STUNNED token.')
    C = wb[TAB_CHANNEL]
    for p, s in [('We Do Not Fall', 2), ('Psionic Lance', 3), ('Psionic Maw', 3), ('Living Weapons', 3),
                 ('Inferno', 4), ('Creeping Tendrils', 4)]:
        set_power_strain(C, p, s)


def rebuild_sorted_names(wb):
    """Rules_Dictionary C: keep the SORT() array formula, refresh the values it spills."""
    ws = wb[TAB_RULES]
    names = sorted((S(ws.cell(r, 1).value) for r in range(2, ws.max_row + 1) if S(ws.cell(r, 1).value).strip()),
                   key=str.upper)
    for r in range(3, 1004):
        ws.cell(r, 3).value = None
    ws['C2'] = ArrayFormula('C2:C1003', '=SORT(A2:A1003)')
    for i, n in enumerate(names[1:], 3):
        ws.cell(i, 3).value = n
    log(f'{TAB_RULES}: refreshed SORTED NAMES ({len(names)} rules)')


def main(src, dst):
    wb = openpyxl.load_workbook(src)
    fixes_20260929(wb)
    fixes_20260930(wb)
    fixes_20260930b(wb)
    fixes_20261009(wb)
    rebuild_sorted_names(wb)
    wb.calculation.fullCalcOnLoad = True
    wb.save(dst)
    print('\n'.join(LOG))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
