-- Reacting does not end HUNKERED unless the model moves as part of the reaction (docs/decisions.md, 2026-12-25).
-- Feeds the "Removed by" column of the conditions table in Section 10.
-- Run after 52_hunkering.sql. Exact-text replace, safe to re-run.
set define off

update vw_condition
   set removed_by = 'Taking any other action. A reaction removes it only if the model moves as part of that reaction.'
 where term_id = (select term_id from vw_term where code = 'HUNKERED')
   and removed_by = 'Taking any other action';

commit;

select 'HUNKERED reactions' what, case when c.removed_by like '%only if the model moves as part of that reaction.' then 'OK' else 'NOT CHANGED' end result
  from vw_condition c join vw_term t on t.term_id = c.term_id where t.code = 'HUNKERED';
