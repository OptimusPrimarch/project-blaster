-- A model that becomes DOWNED removes all of its BURNED tokens (docs/decisions.md, 2027-01-01; Change 40).
-- Run after 69_powers.sql, and with the 07_game.sql of the same date: it removes the tokens on the game board.
-- Exact-text inserts, safe to re-run.
set define off

update vw_book_section
   set body_md = replace(body_md, 'and conditions do not affect it. It stays on the table',
                                  'and conditions do not affect it. A model that becomes DOWNED removes all of its BURNED tokens. It stays on the table')
 where slug = 'downed-casualties'
   and dbms_lob.instr(body_md, 'BURNED') = 0;

update vw_book_section
   set body_md = replace(body_md, '- Extra wounds from the attack that made it DOWNED are lost.',
                                  '- A Knight that becomes DOWNED removes all of its BURNED tokens.' || chr(10)
                                  || '- Extra wounds from the attack that made it DOWNED are lost.')
 where slug = 'downed'
   and dbms_lob.instr(body_md, 'BURNED') = 0;

update vw_term
   set definition = replace(definition, 'or be affected by conditions.',
                                        'or be affected by conditions. A model that becomes DOWNED removes all of its BURNED tokens.')
 where code = 'DOWNED'
   and dbms_lob.instr(definition, 'BURNED') = 0;

commit;

select 'DOWNED texts with the rule (3 expected)' what, count(*) result
  from (select 1 x from vw_book_section where slug in ('downed-casualties', 'downed') and instr(body_md, 'all of its BURNED tokens') > 0
        union all select 1 from vw_term where code = 'DOWNED' and instr(definition, 'all of its BURNED tokens') > 0);
