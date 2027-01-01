#!/usr/bin/env python3
"""Export a Claude Project pack: the live rulebook, dictionary and catalog as Markdown files.

Usage:  VW_SQL_URL=https://<host>/ords/voidwatch_game/_/sql python3 -I tools/export_project_pack.py [OUT_DIR]
        (default OUT_DIR: docs/claude-project)

Writes 01-rulebook.md, 02-dictionary.md, 03-catalog.md from the database, and copies
docs/decisions.md and docs/rules-writing-standard.md next to them. 00-README.md,
INSTRUCTIONS.md and 04-app-guide.md are written by hand and kept as they are.
Run it again after rule changes, then re-upload the changed files to the Project.
Authentication is the same as tools/run_sql.py.
"""
import base64, datetime, json, os, re, shutil, sys, urllib.request

URL = os.environ.get('VW_SQL_URL') or sys.exit('Set VW_SQL_URL to the REST-Enabled SQL endpoint.')
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'docs', 'claude-project')


def query(sql):
    headers = {'Content-Type': 'application/json'}
    user, pw = os.environ.get('VW_SQL_USER'), os.environ.get('VW_SQL_PASSWORD')
    if user and pw:
        headers['Authorization'] = 'Basic ' + base64.b64encode(f'{user}:{pw}'.encode()).decode()
    body = json.dumps({'statementText': sql, 'limit': 100000}).encode()
    with urllib.request.urlopen(urllib.request.Request(URL, data=body, headers=headers), timeout=300) as r:
        item = json.load(r)['items'][0]
    if 'errorMessage' in item:
        sys.exit('SQL error: ' + item['errorMessage'])
    return item['resultSet']['items']


def cell(v):
    """A value for a Markdown table cell."""
    return '' if v is None else str(v).replace('|', '\\|').replace('\r', '').replace('\n', ' ').strip()


def table(head, rows):
    out = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    out += ['| ' + ' | '.join(cell(v) for v in r) + ' |' for r in rows]
    return '\n'.join(out)


def strip_html(s):
    return re.sub(r'<[^>]+>', '', s or '').replace('&middot;', '·').replace('&amp;', '&')


STAMP = datetime.date.today().isoformat()


def header(title, what):
    return (f'# {title}\n\n_Exported from the live Voidwatch TacNET database on {STAMP}. {what} '
            'The app is the source of truth: if this file and the app disagree, the app wins._\n\n')


# Rulebook ------------------------------------------------------------------------
def rulebook():
    secs = query("""select section_id, parent_id, seq, slug, num, title, body_md, level lvl
                      from vw_book_section where status = 'PUBLISHED'
                     start with parent_id is null connect by prior section_id = parent_id
                     order siblings by seq""")
    label = {s['slug']: s['num'] for s in secs}
    conds = query("""select t.code, t.definition, c.applied_by, c.removed_by from vw_condition c
                       join vw_term t on t.term_id = c.term_id where t.status = 'ACTIVE' order by c.sort_order""")
    armor = query("select name, spd, bod, mnd, wil, sig, arm, wounds_mod, traits from vw_armor_v order by arm, name")

    def terms(names):
        rows = []
        for n in names.split('|'):
            d = query(f"select code, definition from vw_term where code = '{n.strip().replace(chr(39), '')}' and status = 'ACTIVE'")
            rows.append((n.strip(), d[0]['definition'] if d else '(not in the dictionary)'))
        return table(['Keyword', 'Rule'], rows)

    def expand(md):
        md = re.sub(r'\{\{sec:([a-z0-9-]+)\}\}',
                    lambda m: f"Section {label[m.group(1)]}" if label.get(m.group(1)) else 'Section ?', md)
        out = []
        for line in md.split('\n'):
            tok = re.fullmatch(r'\s*\{\{([^}]+)\}\}\s*', line)
            if not tok:
                out.append(line)
                continue
            t = tok.group(1)
            if t == 'conditions':
                out.append(table(['Condition', 'Effect', 'Applied by', 'Removed by'],
                                 [(c['code'], c['definition'], c['applied_by'], c['removed_by']) for c in conds]))
            elif t == 'armor':
                out.append(table(['Armor', 'SPD', 'BOD', 'MND', 'WIL', 'SIG', 'ARM', 'Wounds (added to class)', 'Traits'],
                                 [(a['name'], a['spd'], a['bod'], a['mnd'], a['wil'], a['sig'], a['arm'], a['wounds_mod'], a['traits'])
                                  for a in armor]))
            elif t.startswith('terms:'):
                out.append(terms(t[6:]))
            else:
                out.append(f'_(table {t})_')
        return '\n'.join(out)

    toc = ['## Contents', '']
    body = []
    for s in secs:
        name = ' '.join(x for x in (s['num'], s['title']) if x)
        toc.append('  ' * (s['lvl'] - 1) + f'- {name}')
        body.append('#' * min(s['lvl'] + 1, 6) + ' ' + name + '\n\n' + expand(s['body_md'] or '').strip() + '\n')
    return (header('Voidwatch rulebook', 'Every published section, in order, with the live tables filled in.')
            + '\n'.join(toc) + '\n\n' + '\n'.join(body))


# Dictionary ----------------------------------------------------------------------
def dictionary():
    terms = query("""select t.code, t.term_type, t.value_kind, t.definition,
                            (select listagg(a.alias_text || ' (' || lower(a.alias_kind) || ')', ', ')
                                    within group (order by a.alias_text)
                               from vw_term_alias a where a.term_id = t.term_id) aliases
                       from vw_term t where t.status = 'ACTIVE' order by t.term_type, t.code""")
    out = [header('Voidwatch dictionary', 'Every rules term (UPPERCASE in the rulebook) with its definition. '
                  'Aliases are other spellings that mean the same term; LEGACY aliases are old names.')]
    for ttype in sorted({t['term_type'] for t in terms}):
        out.append(f"## {ttype.replace('_', ' ').title()}s\n")
        out.append(table(['Term', 'Definition', 'Also written'],
                         [(t['code'], t['definition'], t['aliases']) for t in terms if t['term_type'] == ttype]))
        out.append('')
    return '\n'.join(out)


# Catalog -------------------------------------------------------------------------
def catalog():
    out = [header('Voidwatch catalog', 'Knight classes, armor, the items knights can take, enemy factions and '
                  'units, spawn rules and the game settings.')]
    s = query('select code, num_value, text_value, description from vw_setting order by code')
    out += ['## Game settings\n', table(['Setting', 'Value', 'Meaning'],
            [(r['code'], r['num_value'] if r['num_value'] is not None else r['text_value'], r['description']) for r in s]), '']
    c = query("select name, base_wounds, bonus_attribute_code from vw_class where status = 'ACTIVE' order by sort_order, name")
    out += ['## Knight classes\n', table(['Class', 'Base wounds', 'Bonus attribute'],
            [(r['name'], r['base_wounds'], r['bonus_attribute_code']) for r in c]), '']
    a = query('select name, spd, bod, mnd, wil, sig, arm, wounds_mod, keyword, traits, allowed_classes from vw_armor_v order by arm, name')
    out += ['## Armor (sets a knight\'s attributes)\n', table(
        ['Armor', 'SPD', 'BOD', 'MND', 'WIL', 'SIG', 'ARM', 'Wounds', 'Keyword', 'Traits', 'Classes'],
        [(r['name'], r['spd'], r['bod'], r['mnd'], r['wil'], r['sig'], r['arm'], r['wounds_mod'], r['keyword'],
          r['traits'], r['allowed_classes']) for r in a]), '']
    p = query("""select initcap(kind) kind, name, strain, decode(sustain, 'Y', 'Yes') sustain, decode(contested, 'Y', 'Yes') contested,
                        access_list, description from vw_power_v where status = 'ACTIVE' order by kind, name""")
    out += ['## Powers\n', table(['Name', 'Type', 'STRAIN', 'SUSTAIN', 'Contest', 'Who can use it', 'Effect'],
            [(r['name'], r['kind'], r['strain'], r['sustain'], r['contested'], r['access_list'], r['description']) for r in p]), '']
    items = query("""select item_type, faction_name, display_name, slot_code, ability_kind, traits, rules_text,
                            munition_types, allowed_classes, required_armor
                       from vw_item_v where status = 'ACTIVE' and item_type <> 'ARMOR'
                      order by item_type, faction_name, display_name""")
    for itype in ('WEAPON', 'MUNITION', 'EQUIPMENT', 'ABILITY'):
        rows = [r for r in items if r['item_type'] == itype]
        if not rows:
            continue
        out += [f'## {itype.title()}s\n', table(
            ['Name', 'Faction', 'Slot / kind', 'Traits', 'Rules', 'Classes', 'Armor needed'],
            [(r['display_name'], r['faction_name'], r['slot_code'] or r['ability_kind'] or r['munition_types'],
              r['traits'], r['rules_text'], r['allowed_classes'], r['required_armor']) for r in rows]), '']
    f = query("select code, name, is_player_side from vw_faction where status = 'ACTIVE' order by sort_order, name")
    u = query("""select faction_code, name, threat_cost, stat_line, keywords, traits, primary_weapon, secondary_weapon, notes
                   from vw_unit_v where status = 'ACTIVE' order by faction_code, threat_cost desc, name""")
    for fac in f:
        rows = [r for r in u if r['faction_code'] == fac['code']]
        if not rows:
            continue
        out += [f"## Enemy units: {fac['name']}\n", table(
            ['Unit', 'Threat Cost', 'Profile', 'Keywords', 'Traits', 'Primary weapon', 'Secondary weapon', 'Notes'],
            [(r['name'], r['threat_cost'], r['stat_line'], r['keywords'], r['traits'], strip_html(r['primary_weapon']),
              strip_html(r['secondary_weapon']), r['notes']) for r in rows]), '']
    sp = query('select cost_min, cost_max, qty_min, qty_max from vw_spawn_rule order by cost_min')
    out += ['## Spawn group sizes (by Threat Cost)\n', table(['Threat Cost', 'Group size'],
            [(f"{r['cost_min']}–{r['cost_max']}", f"{r['qty_min']}–{r['qty_max']}") for r in sp]), '']
    return '\n'.join(out)


os.makedirs(OUT, exist_ok=True)
for name, fn in (('01-rulebook.md', rulebook), ('02-dictionary.md', dictionary), ('03-catalog.md', catalog)):
    with open(os.path.join(OUT, name), 'w', encoding='utf-8') as fh:
        fh.write(fn())
    print('wrote', name)
for src, dst in (('decisions.md', '05-decisions.md'), ('rules-writing-standard.md', '06-rules-writing-standard.md')):
    shutil.copyfile(os.path.join(ROOT, 'docs', src), os.path.join(OUT, dst))
    print('copied', dst)
