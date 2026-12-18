-- SHROUD: a model regains it only out of every enemy's melee range (1", or X" with REACH), not just out of base contact.
-- (docs/decisions.md, 2026-12-18.) Run after 44_smoke_persistence.sql. Exact-sentence replaces, safe to re-run.
set define off

update vw_book_section
   set body_md = replace(body_md, 'when it ends an action in cover and not in base contact with an enemy model.',
                                  'when it ends an action in cover and not in an enemy model''s melee range ({{sec:melee-attacks}}).')
 where slug = 'stealth-extended-rules'
   and instr(body_md, 'when it ends an action in cover and not in base contact with an enemy model.') > 0;

update vw_book_section
   set body_md = replace(body_md, 'In cover and not in base contact with an enemy = SHROUD.',
                                  'In cover and out of every enemy''s melee range = SHROUD.')
 where slug = 'stealth-check'
   and instr(body_md, 'In cover and not in base contact with an enemy = SHROUD.') > 0;

update vw_term
   set definition = replace(definition, 'regain it by ending an action in cover and not in base contact with an enemy.',
                                        'regain it by ending an action in cover and not in an enemy''s melee range.')
 where code = 'SHROUD'
   and dbms_lob.instr(definition, 'not in base contact with an enemy.') > 0;

update vw_condition
   set applied_by = 'STEALTH: deploys with it; regained by ending an action in cover, out of every enemy''s melee range'
 where applied_by = 'STEALTH: deploys with it; regained by ending an action in cover, out of base contact';

commit;

select 'rulebook 10.1' what, case when instr(body_md, 'melee range ({{sec:melee-attacks}})') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_book_section where slug = 'stealth-extended-rules'
union all
select 'quick ref', case when instr(body_md, 'melee range = SHROUD') > 0 then 'OK' else 'NOT CHANGED' end from vw_book_section where slug = 'stealth-check'
union all
select 'dictionary', case when dbms_lob.instr(definition, 'melee range') > 0 then 'OK' else 'NOT CHANGED' end from vw_term where code = 'SHROUD'
union all
select 'conditions table', case when c.applied_by like '%melee range' then 'OK' else 'NOT CHANGED' end
  from vw_condition c join vw_term t on t.term_id = c.term_id where t.code = 'SHROUD';
