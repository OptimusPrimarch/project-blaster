-- All the wounds of an attack go to its target, and a Knight always goes DOWNED before it is a CASUALTY
-- (docs/decisions.md, 2026-12-29; Changes 17 and 18). Exact-text replaces, safe to re-run.
-- The conditions table in Section 10 reads the dictionary, so its DOWNED row changes too.
set define off

-- Change 17. Section 6.4, Applying Damage.
update vw_book_section
   set body_md = replace(body_md,
         q'~Each hit that remains deals 1 wound. Only the BRUTAL keyword makes a weapon deal extra damage.~',
         q'~Each hit that remains deals 1 wound to the target. Only the BRUTAL keyword makes a weapon deal extra damage. All the wounds go to the target, even if it is in a group. If the target takes more wounds than it has left, the extra wounds are lost. An attack affects more than 1 model only if a keyword says so (SWEEP, CLEAVE, TEMPLATE or BLAST).~')
 where slug = 'applying-damage';

-- Change 18. Section 6.5, Downed & Casualties.
update vw_book_section
   set body_md = replace(body_md,
         q'~Any damage to a DOWNED model makes it a CASUALTY: remove it from play.~',
         q'~The attack or effect that makes a model DOWNED cannot also make it a CASUALTY. Any damage from a later attack or effect makes a DOWNED model a CASUALTY: remove it from play.~')
 where slug = 'downed-casualties';

-- Section 6.1, step 7.
update vw_book_section
   set body_md = replace(body_md,
         q'~Apply the wounds. A model at 0 wounds is DOWNED. Any further damage to a DOWNED model makes it a CASUALTY.~',
         q'~Apply the wounds to the target ({{sec:applying-damage}}). A model at 0 wounds is DOWNED, and extra wounds are lost ({{sec:downed-casualties}}).~')
 where slug = 'attack-resolution-sequence';

-- Quick Reference cards: Attack, and Downed and First Aid.
update vw_book_section
   set body_md = replace(body_md,
         q'~If there is at least 1, add the weapon's BRUTAL wounds.~' || chr(10) || chr(10) || '| Situation',
         q'~If there is at least 1, add the weapon's BRUTAL wounds.~' || chr(10)
         || '7. All the wounds go to the target. Extra wounds are lost.' || chr(10) || chr(10) || '| Situation')
 where slug = 'attack-sequence';

update vw_book_section
   set body_md = replace(body_md,
         q'~- Any damage to a DOWNED model makes it a CASUALTY.~',
         q'~- Extra wounds from the attack that made it DOWNED are lost.~' || chr(10)
         || q'~- Any damage from a later attack or effect makes a DOWNED model a CASUALTY.~')
 where slug = 'downed';

-- Dictionary: DOWNED (also the Section 10 table) and CASUALTY.
update vw_term
   set definition = replace(definition,
         q'~May be targeted: any damage makes it a CASUALTY.~',
         q'~May be targeted: any damage from a later attack or effect makes it a CASUALTY.~')
 where code = 'DOWNED';

update vw_term
   set definition = replace(definition,
         q'~A DOWNED model becomes a CASUALTY when it takes any damage, or at the end of the round if it is still DOWNED.~',
         q'~A DOWNED model becomes a CASUALTY when it takes damage from a later attack or effect, or at the end of the round if it is still DOWNED.~')
 where code = 'CASUALTY';

commit;

select slug what, case when dbms_lob.instr(body_md, 'xtra wounds') > 0 or dbms_lob.instr(body_md, 'later attack or effect') > 0
                       then 'OK' else 'NOT CHANGED' end result
  from vw_book_section
 where slug in ('applying-damage', 'downed-casualties', 'attack-resolution-sequence', 'attack-sequence', 'downed')
union all
select code, case when dbms_lob.instr(definition, 'later attack or effect') > 0 then 'OK' else 'NOT CHANGED' end
  from vw_term where code in ('DOWNED', 'CASUALTY');
