-- STUN 1 and PINNING 1 in the 3 rules texts that named the trait with no value (docs/decisions.md, 2026-12-25):
-- SKYSTRIKE, Creeping Tendrils, Psionic Maw. Run after 50_missions.sql. Exact-text replaces, safe to re-run.
set define off

update vw_term
   set definition = replace(definition, 'BLAST 3, STUN, TEMPLATE (B)', 'BLAST 3, STUN 1, TEMPLATE (B)')
 where code = 'SKYSTRIKE' and instr(definition, 'BLAST 3, STUN, TEMPLATE (B)') > 0;

update vw_power
   set description = replace(description, 'BLAST 5, STUN, and TEMPLATE (B)', 'BLAST 5, STUN 1, and TEMPLATE (B)')
 where name = 'Creeping Tendrils' and instr(description, 'BLAST 5, STUN, and TEMPLATE (B)') > 0;

update vw_power
   set description = replace(description, 'ANTI-KNIGHT and PINNING.', 'ANTI-KNIGHT and PINNING 1.')
 where name = 'Psionic Maw' and instr(description, 'ANTI-KNIGHT and PINNING.') > 0;

commit;

select code what, case when instr(definition, 'STUN 1,') > 0 then 'OK' else 'NOT CHANGED' end result from vw_term where code = 'SKYSTRIKE'
union all
select name, case when instr(description, 'STUN 1,') > 0 or instr(description, 'PINNING 1.') > 0 then 'OK' else 'NOT CHANGED' end
  from vw_power where name in ('Creeping Tendrils', 'Psionic Maw');
