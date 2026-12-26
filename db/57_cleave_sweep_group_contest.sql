-- CLEAVE and SWEEP use 1 attack roll, and what happens when the target of a GROUP ATTACK wins the contest
-- (docs/decisions.md, 2026-12-26). Run after 56. Exact-text replaces, safe to re-run.
-- The keyword tables in Section 8.2 and Quick Reference read the dictionary, so they change too.
set define off

update vw_term
   set definition = q'~When you make a melee attack with this weapon, make 1 attack roll. The hits also apply to each visible enemy within X" of the original target. Subtract each model's own ARM.~'
 where code = 'CLEAVE (X)'
   and dbms_lob.instr(definition, 'Melee attacks made with this weapon may also affect') = 1;

update vw_term
   set definition = q'~When you make a ranged attack with this weapon, make 1 attack roll. The hits also apply to each visible enemy within X" of the declared target. Subtract each model's own ARM.~'
 where code = 'SWEEP (X)'
   and dbms_lob.instr(definition, 'Ranged attacks made with this weapon may also affect') = 1;

-- Section 13.2, Horde Activations.
update vw_book_section
   set body_md = replace(body_md,
         q'~The target can make only 1 reaction against a GROUP ATTACK. Subtract ARM once.~',
         q'~The target can make only 1 reaction against a GROUP ATTACK. If the target wins the contest with a STRIKE, remove the 2 worst dice from the group's roll for each attacker that becomes a CASUALTY. The other attackers still attack. If the target wins with a DODGE, the attack misses only if the target leaves the range of every attacker. Subtract ARM once.~')
 where slug = 'horde-activations'
   and dbms_lob.instr(body_md, 'wins the contest with a STRIKE') = 0;

-- The GROUP ATTACK popup.
update vw_term
   set definition = replace(definition,
         q'~The target can make only 1 reaction. Subtract ARM once.~',
         q'~The target can make only 1 reaction. If it wins the contest with a STRIKE, remove the 2 worst dice from the group's roll for each attacker that becomes a CASUALTY; the others still attack. If it wins with a DODGE, the attack misses only if it leaves the range of every attacker. Subtract ARM once.~')
 where code = 'GROUP ATTACK'
   and dbms_lob.instr(definition, 'wins the contest with a STRIKE') = 0;

commit;

select code what, case when dbms_lob.instr(definition, 'make 1 attack roll. The hits also apply') > 0
                         or dbms_lob.instr(definition, 'wins the contest with a STRIKE') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_term where code in ('CLEAVE (X)', 'SWEEP (X)', 'GROUP ATTACK')
union all
select slug, case when dbms_lob.instr(body_md, 'wins the contest with a STRIKE') > 0 then 'OK' else 'NOT CHANGED' end
  from vw_book_section where slug = 'horde-activations';
