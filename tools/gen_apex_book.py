"""Rulebook pages for app 100. Called by tools/gen_apex_pages.py (run that, not this).
  90  Rulebook       contents, one chapter at a time, search (?p90_section=cover, ?p90_q=smoke)
  91  Edit Section   modal, admins: title, number, place in the book, Markdown text
The text lives in VW_BOOK_SECTION; rendering, search and saving are in vw_book_api (db/08_book.sql).
"""
from gen_apex_pages import T_REGION_BLANK_NO_GRID
from gen_apex_squads import FormPage, src, T_REGION_BUTTONS

RELOAD_ON_DIALOG = "$(document).on('apexafterclosedialog', function () { location.reload(); });"

EDIT_HELP = """Markdown: a blank line starts a new paragraph; **bold**, *italic*; lines starting "- " or "1. " make lists;
| Head | Head | rows make a table. Live tables, each on its own line: {{conditions}}, {{armor}},
{{terms:BLAST (X)|PEN (X)}} (each keyword with its current definition). UPPERCASE rules terms get popups by themselves."""


def book_pages():
    out = []

    # 90 Rulebook -----------------------------------------------------------------
    p = FormPage(90, 'Rulebook', 'RULEBOOK', title='Rulebook', protection='N', css=src('vw-book.css'),
                 js=src('vw-book.js'), js_onload='vwBook.init();\n' + RELOAD_ON_DIALOG,
                 help_text='The core rules. Pick a chapter from the contents, or search. Tap any highlighted '
                           'rules term for its definition; the link button next to a heading copies a link to that section.')
    p.page()
    r = p.region('Rulebook', 10, template=T_REGION_BLANK_NO_GRID, static_id='rulebook',
                 plsql='vw_book_api.print_reader(:P90_SECTION, :P90_Q, :P90_HL);')
    for it in ('P90_SECTION', 'P90_Q', 'P90_HL'):
        p.hidden(r, it, protected=False)
    out.append(p)

    # 91 Edit section (admins) ----------------------------------------------------------
    p = FormPage(91, 'Edit Section', 'EDIT-SECTION', title='Rulebook Section', modal=True, width='900', admin=True,
                 help_text=EDIT_HELP)
    p.page()
    f = p.region('Section', 10, template=T_REGION_BLANK_NO_GRID, static_id='section')
    b = p.region('Buttons', 20, template=T_REGION_BUTTONS, point='REGION_POSITION_03', static_id='buttons')
    p.hidden(f, 'P91_SECTION_ID')
    p.text(f, 'P91_TITLE', 'Title', 200, required=True)
    p.text(f, 'P91_NUM', 'Number (as printed, e.g. 6.2)', 10)
    p.select(f, 'P91_PARENT_ID', 'Part of', """
select lpad(' ', (level - 1) * 4, '.') || trim(num || ' ' || title) d, section_id r
  from vw_book_section
 where level <= 2
 start with parent_id is null
connect by prior section_id = parent_id
 order siblings by seq, section_id""", null_text='- Top level: a chapter -')
    p.text(f, 'P91_SEQ', 'Order (lower comes first)', 5, tag_attrs='inputmode="numeric"')
    p.select(f, 'P91_STATUS', 'Status', """
select d, r from (
  select 'Published (everyone sees it)' d, 'PUBLISHED' r, 1 s from dual union all
  select 'Draft (admins only)', 'DRAFT', 2 from dual)
 order by s""", required=True, null_text='- Pick -')
    p.textarea(f, 'P91_BODY', 'Text (Markdown)', maxlen=32000, height=18)
    p.region('How to format', 15, html='<p class="vw-hint">' + EDIT_HELP.replace('<', '').replace('\n', ' ') + '</p>',
             template=T_REGION_BLANK_NO_GRID, static_id='format-help')
    p.cancel_button(b)
    p.button(b, 'DELETE', 'Delete', 15, danger=True, position='PREVIOUS',
             confirm='Delete this section? Its text is kept in the change log, but links to it stop working.',
             cond_item='P91_SECTION_ID', cond_type='ITEM_IS_NOT_NULL')
    p.button(b, 'SAVE', 'Save', 20, hot=True)
    p.process('Load', 10, """
if :P91_SECTION_ID is not null then
  select title, num, parent_id, seq, status, body_md
    into :P91_TITLE, :P91_NUM, :P91_PARENT_ID, :P91_SEQ, :P91_STATUS, :P91_BODY
    from vw_book_section where section_id = :P91_SECTION_ID;
else
  -- New section: last in its chapter, as a draft.
  select nvl(max(seq), 0) + 10 into :P91_SEQ from vw_book_section
   where (parent_id = :P91_PARENT_ID or (parent_id is null and :P91_PARENT_ID is null));
  :P91_STATUS := 'DRAFT';
end if;""", point='BEFORE_HEADER')
    p.process('Save', 10, """
declare
  l_id number := :P91_SECTION_ID;
begin
  if :P91_SEQ is not null and not regexp_like(:P91_SEQ, '^[0-9]{1,5}$') then
    raise_application_error(-20300, 'Order must be a whole number.');
  end if;
  vw_book_api.save_section(l_id, :P91_PARENT_ID, to_number(:P91_SEQ), :P91_NUM, :P91_TITLE, :P91_BODY, :P91_STATUS);
  :P91_SECTION_ID := l_id;
end;""", when_requests='SAVE')
    p.process('Delete', 20, 'vw_book_api.delete_section(:P91_SECTION_ID);', when_requests='DELETE')
    p.close_dialog(30, 'SAVE,DELETE')
    out.append(p)
    return out
