-- VOLATILE overheats on a 10 instead of asking for a MIND test, and Twin Plasma Blitzers get VOLATILE
-- (Changes 14 and 16, docs/decisions.md, 2026-12-26).
-- Run after 58_pistol_ranges.sql. Exact-text match, safe to re-run.
-- The keyword table in Section 8.2 reads the dictionary, so it changes too.
-- To undo: put the old text (the instr() string below) back in vw_term for VOLATILE,
-- and delete the VOLATILE row of Twin Plasma Blitzers from vw_item_trait.
set define off

update vw_term
   set definition = q'~Immediately after an attack with this weapon, count the 10s rolled in the attack roll. Count every die, even dice that ADVANTAGE or DISADVANTAGE removes. If there is one 10, the wielder takes 1 wound. If there are 2 or more, the wielder takes 1d5 wounds instead. Nothing can prevent these wounds.~'
 where code = 'VOLATILE'
   and dbms_lob.instr(definition, 'Immediately after an attack with this weapon, the wielder makes a MIND test. Each failed die deals 1 wound to the wielder. Nothing can prevent these wounds.') = 1;

begin
  for r in (select i.item_id
              from vw_item i
             where i.item_type = 'WEAPON'
               and i.name = 'Twin Plasma Blitzers'
               and not exists (select null
                                 from vw_item_trait it join vw_term t on t.term_id = it.term_id
                                where it.item_id = i.item_id and t.code = 'VOLATILE')) loop
    vw_catalog.item_trait(r.item_id, 'VOLATILE', p_seq => 40);
  end loop;
end;
/

commit;

select code what, case when dbms_lob.instr(definition, 'count the 10s rolled') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_term where code = 'VOLATILE';

select display_name what, traits result from vw_item_v where traits like '%VOLATILE%' order by display_name;
