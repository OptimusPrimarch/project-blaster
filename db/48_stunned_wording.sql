-- STUNNED applies during the model's activation, not "next activation" (docs/decisions.md, 2026-12-24).
-- The definition feeds the dictionary and the conditions table in Section 10.
-- Run after 47_appendix_a.sql. Exact-sentence replace, safe to re-run.
set define off

update vw_term
   set definition = replace(definition,
         'Cannot take Attack or Channel actions next activation.',
         'Cannot take Attack or Channel actions during its activation.')
 where code = 'STUNNED'
   and instr(definition, 'Cannot take Attack or Channel actions next activation.') > 0;

commit;

select 'STUNNED wording' what, case when instr(definition, 'Cannot take Attack or Channel actions during its activation.') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_term where code = 'STUNNED';
