-- Hunkering: HUNKER clears BURNED tokens and rules out PRONE, and HUNKERED no longer contradicts its own move
-- (docs/decisions.md, 2026-12-25). The definitions feed the dictionary and the conditions table in Section 10.
-- Run after 51_missing_values_text.sql. Exact-text replace, safe to re-run: text edited in the app is left alone
-- and shows as NOT CHANGED below.
set define off

update vw_term
   set definition = 'This model cannot take the REPOSITION action or become PRONE. Instead, it can hunker (1 AP, Movement). '
                 || 'It removes all of its BURNED tokens, moves up to half its SPEED, and becomes HUNKERED.'
 where code = 'HUNKER'
   and dbms_lob.compare(definition, to_clob('This model cannot take the REPOSITION action. Instead, it can hunker: it moves at half SPEED, '
                 || 'its height does not change, and it treats its ARM as 1 higher while HUNKERED.')) = 0;

update vw_term
   set definition = 'Dug in behind its armor (HUNKER, taken in place of REPOSITION). '
                 || 'It treats its ARM as 1 higher, and its height does not change.'
 where code = 'HUNKERED'
   and dbms_lob.compare(definition, to_clob('Dug in behind its armor (HUNKER, taken in place of REPOSITION). It moves at half SPEED '
                 || 'and its height does not change, but it treats its ARM as 1 higher.')) = 0;

update vw_condition
   set removed_by = 'Taking any other action'
 where term_id = (select term_id from vw_term where code = 'HUNKERED')
   and removed_by = 'Moving or taking another action';

update vw_condition
   set removed_by = 'REPOSITION or hunkering (1 AP) clears all remaining BURNED tokens.'
 where term_id = (select term_id from vw_term where code = 'BURNED')
   and removed_by = 'REPOSITION (1 AP) clears all remaining BURNED tokens.';

update vw_item
   set rules_text = replace(rules_text, 'its full SPEED when it repositions', 'its full SPEED when it hunkers')
 where name = 'Order of the Stormfront'
   and instr(rules_text, 'its full SPEED when it repositions') > 0;

commit;

select 'HUNKER' what, case when instr(definition, 'or become PRONE. Instead, it can hunker (1 AP, Movement).') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_term where code = 'HUNKER'
union all
select 'HUNKERED', case when instr(t.definition, 'It treats its ARM as 1 higher, and') > 0 and c.removed_by = 'Taking any other action' then 'OK' else 'NOT CHANGED' end
  from vw_term t join vw_condition c on c.term_id = t.term_id where t.code = 'HUNKERED'
union all
select 'BURNED', case when c.removed_by like 'REPOSITION or hunkering (1 AP)%' then 'OK' else 'NOT CHANGED' end
  from vw_term t join vw_condition c on c.term_id = t.term_id where t.code = 'BURNED'
union all
select 'Order of the Stormfront', case when instr(rules_text, 'when it hunkers') > 0 then 'OK' else 'NOT CHANGED' end
  from vw_item where name = 'Order of the Stormfront';
