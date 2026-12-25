-- Values for the 11 catalog traits that had none, and FLYER for COMMAND WARRIOR FLYER (docs/decisions.md, 2026-12-24).
-- STUN 1, PINNING 1, SCATTER 6, SCATTER TWICE 6. Run after 48_stunned_wording.sql.
-- Fills only empty values, so a value changed later in the app is kept. Safe to re-run.
set define off

update vw_item_trait it
   set it.num_value = 1
 where it.num_value is null
   and it.term_id = (select term_id from vw_term where code = 'STUN (X)')
   and it.item_id in (select item_id from vw_item
                       where name in ('Fists', 'Judgment Mace', 'Meteor Gauntlet', 'Meteor Mace', 'Twin Meteor Gauntlets',
                                      'Spore Cloud', 'Shock Grenades', 'Shock Mines'));

update vw_item_trait it
   set it.num_value = 1
 where it.num_value is null
   and it.term_id = (select term_id from vw_term where code = 'PINNING (X)')
   and it.item_id in (select item_id from vw_item where name = 'Suppression Cannon');

update vw_item_trait it
   set it.num_value = 6
 where it.num_value is null
   and (   (    it.term_id = (select term_id from vw_term where code = 'SCATTER (X)')
            and it.item_id in (select item_id from vw_item where name = 'SALVO SPITTER'))
        or (    it.term_id = (select term_id from vw_term where code = 'SCATTER TWICE (X)')
            and it.item_id in (select item_id from vw_item where name = 'ANNIHILATION VENOM CANNON')));

declare
  l_n number;
begin
  select count(*) into l_n
    from vw_unit_trait ut join vw_term t on t.term_id = ut.term_id
   where ut.unit_id = vw_catalog.unit_id('COMMAND WARRIOR FLYER') and t.code = 'FLYER';
  if l_n = 0 then
    vw_catalog.unit_trait(vw_catalog.unit_id('COMMAND WARRIOR FLYER'), 'FLYER', p_seq => 20);
  end if;
end;
/

commit;

select display_name what, traits result from vw_item_v
 where name in ('Fists', 'Judgment Mace', 'Meteor Gauntlet', 'Meteor Mace', 'Twin Meteor Gauntlets', 'Spore Cloud',
                'Shock Grenades', 'Shock Mines', 'Suppression Cannon', 'SALVO SPITTER', 'ANNIHILATION VENOM CANNON')
union all
select name, traits from vw_unit_v where name = 'COMMAND WARRIOR FLYER';

-- Number traits that still have no value: expect no rows.
select i.name, t.code from vw_item_trait it join vw_item i on i.item_id = it.item_id join vw_term t on t.term_id = it.term_id
 where t.value_kind = 'NUMBER' and it.num_value is null;
