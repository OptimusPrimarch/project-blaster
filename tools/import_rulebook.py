"""One-time import of the rulebook (.docx) into VW_BOOK_SECTION.

    python3 -I tools/import_rulebook.py "Voidwatch Core Rules.docx" > db/40_rulebook.sql

Heading 1 = chapter, Heading 2 = section, Heading 3 = subsection. A leading number
("6.2 Ranged Attacks", "0. GAME SETUP") goes into NUM, the rest into TITLE; the text
under a heading becomes Markdown in BODY_MD. Tables whose rules live in the database
are replaced by tokens the reader renders live ({{conditions}}, {{terms:A|B|..}}).
Everything after the second Title paragraph (playtest notes) is skipped.

After the import the app is the source of truth: the generated script only inserts
sections whose slug is not there yet, so re-running it never overwrites in-app edits.
"""
import re
import sys

import docx
from docx.oxml.ns import qn
from docx.table import Table
from docx.text.paragraph import Paragraph

SMALL = {'a', 'an', 'and', 'or', 'of', 'the', 'to', 'in', 'on', 'vs', 'for', 'at', 'by'}
KEEP_UPPER = {'AP', 'TN', 'LOS', 'TTS', 'ARM', 'SIG', 'SPD'}


def title_case(t):
    if t != t.upper():
        return t
    words = t.split(' ')
    out = []
    for i, w in enumerate(words):
        if w in KEEP_UPPER or re.fullmatch(r'[A-Z]:?', w):
            out.append(w)
        elif i > 0 and w.lower() in SMALL:
            out.append(w.lower())
        else:
            out.append(w[:1] + w[1:].lower())
    return ' '.join(out)


def slugify(t):
    return re.sub(r'-+', '-', re.sub(r'[^a-z0-9]+', '-', t.lower())).strip('-')[:70]


def run_md(p):
    """Paragraph text with **bold** and *italic* runs."""
    out = []
    for r in p.runs:
        t = r.text
        if not t:
            continue
        lead = len(t) - len(t.lstrip())
        trail = len(t) - len(t.rstrip())
        core = t.strip()
        if core and r.bold:
            core = f'**{core}**'
        elif core and r.italic:
            core = f'*{core}*'
        out.append(t[:lead] + core + (t[len(t) - trail:] if trail else ''))
    s = ''.join(out)
    s = s.replace('****', '')  # adjacent bold runs
    return s.replace('\u2019', "'").replace('\u2018', "'").replace('\u201c', '"').replace('\u201d', '"')


def list_kind(doc, p):
    numpr = p._p.find(qn('w:pPr'))
    numpr = numpr.find(qn('w:numPr')) if numpr is not None else None
    if numpr is None:
        return None
    num_id = numpr.find(qn('w:numId')).get(qn('w:val'))
    ilvl = numpr.find(qn('w:ilvl'))
    ilvl = ilvl.get(qn('w:val')) if ilvl is not None else '0'
    numbering = doc.part.numbering_part.element
    for n in numbering.findall(qn('w:num')):
        if n.get(qn('w:numId')) == num_id:
            abs_id = n.find(qn('w:abstractNumId')).get(qn('w:val'))
            for a in numbering.findall(qn('w:abstractNum')):
                if a.get(qn('w:abstractNumId')) == abs_id:
                    for lvl in a.findall(qn('w:lvl')):
                        if lvl.get(qn('w:ilvl')) == ilvl:
                            fmt = lvl.find(qn('w:numFmt')).get(qn('w:val'))
                            return 'ol' if fmt == 'decimal' else 'ul'
    return 'ul'


def cell_md(c):
    return ' '.join(run_md(p) for p in c.paragraphs if p.text.strip()).replace('|', '\\|')


def table_md(t):
    rows = [[cell_md(c) for c in r.cells] for r in t.rows]
    head = rows[0]
    md = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    md += ['| ' + ' | '.join(r) + ' |' for r in rows[1:]]
    return '\n'.join(md)


def main(path):
    d = docx.Document(path)
    sections = []        # dicts: level, num, title, lines
    titles_seen = 0
    for el in d.element.body.iterchildren():
        if el.tag == qn('w:p'):
            p = Paragraph(el, d)
            style = p.style.name
            text = p.text.strip()
            if style == 'Title':
                titles_seen += 1
                if titles_seen > 1:
                    break
                continue
            if style.startswith('Heading'):
                level = int(style.split()[-1])
                m = re.match(r'^(\d+(?:\.\d+)?)\.?\s+(.*)$', text)
                num, title = (m.group(1), m.group(2)) if m else (None, text)
                sections.append({'level': level, 'num': num, 'title': title_case(title), 'lines': []})
                continue
            if not sections or not text:
                continue
            kind = list_kind(d, p)
            line = run_md(p).strip()
            if kind == 'ol':
                line = '1. ' + line
            elif kind == 'ul':
                line = '- ' + line
            sections[-1]['lines'].append((kind, line))
        elif el.tag == qn('w:tbl') and sections:
            sections[-1]['lines'].append(('table', table_md(Table(el, d))))
            sections[-1].setdefault('tables', []).append(Table(el, d))

    # Live tables: conditions (chapter 10) and the weapon keyword reference (8.2).
    for s in sections:
        if s['title'].lower() == 'conditions' and s['level'] == 1:
            s['lines'] = [(k, l) if k != 'table' else ('table', '{{conditions}}') for k, l in s['lines']]
        if s['title'].lower().startswith('appendix a'):
            s['lines'] = [(k, l) if k != 'table' else ('table', '{{armor}}') for k, l in s['lines']]
        if s['num'] == '8.2':
            codes = [cell_md(r.cells[0]).replace('**', '') for r in s['tables'][0].rows[1:]]
            s['lines'] = [(k, l) if k != 'table' else ('table', '{{terms:' + '|'.join(codes) + '}}') for k, l in s['lines']]

    # Markdown body: blank line between blocks, none inside a list.
    out_rows = []
    used = set()
    parents = {}
    seq_at = {}
    for s in sections:
        body = []
        prev = None
        for kind, line in s['lines']:
            if body and not (kind in ('ol', 'ul') and prev == kind):
                body.append('')
            body.append(line)
            prev = kind
        # Slug from the title alone (numbers can change); "(1 AP) [Movement]" is dropped.
        base = slugify(re.sub(r'\(.*?\)|\[.*?\]', '', s['title']))
        slug = base
        if slug in used:
            slug = slugify(sections_parent_title(sections, s) + ' ' + base)
        i = 2
        while slug in used:
            slug = f'{base}-{i}'; i += 1
        used.add(slug)
        parents[s['level']] = slug
        parent = parents.get(s['level'] - 1) if s['level'] > 1 else None
        seq_at[parent] = seq_at.get(parent, 0) + 10
        out_rows.append((slug, parent, seq_at[parent], s['num'], s['title'], '\n'.join(body).strip()))

    print("set define off\n-- Generated by tools/import_rulebook.py from the Core Rules .docx. Inserts only missing sections:")
    print("-- after the first run the rulebook is edited in the app, and re-running this never overwrites it.")
    for slug, parent, seq, num, title, body in out_rows:
        print(f"""insert into vw_book_section (slug, parent_id, seq, num, title, body_md, status)
select {lit(slug)}, {('(select section_id from vw_book_section where slug = ' + lit(parent) + ')') if parent else 'null'}, {seq}, {lit(num)}, {lit(title)}, {clob_lit(body)}, 'PUBLISHED'
  from dual where not exists (select 1 from vw_book_section where slug = {lit(slug)});""")
    print('commit;')


def sections_parent_title(sections, s):
    i = sections.index(s)
    for prev in reversed(sections[:i]):
        if prev['level'] < s['level']:
            return re.sub(r'\(.*?\)|\[.*?\]', '', prev['title'])
    return ''


def lit(v):
    if v is None:
        return 'null'
    return "'" + v.replace("'", "''") + "'"


def clob_lit(v):
    if not v:
        return 'null'
    parts = [v[i:i + 3000] for i in range(0, len(v), 3000)]
    return ' || '.join('to_clob(' + lit(p) + ')' for p in parts)


if __name__ == '__main__':
    main(sys.argv[1])
