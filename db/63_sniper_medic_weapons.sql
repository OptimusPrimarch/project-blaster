-- Sniper rifles get HEAVY; the Execution Pistol is toned down and leaves the Recon Medic, who gets
-- the HAMR Scoped Carbine (docs/decisions.md, 2026-12-29; Changes 22, 23 and 24).
-- Run after 62_flame_blast.sql. Safe to re-run.
-- To undo: delete the 2 HEAVY rows from vw_item_trait, set BRUTAL (X) and PEN (X) of the Execution Pistol
-- back to 3, add Recon to its vw_item_required_armor rows, and delete the Medic row of the
-- HAMR Scoped Carbine from vw_item_allowed_class.
set define off

-- Change 22. HEAVY on the two sniper-only weapons.
begin
  for r in (select i.item_id
              from vw_item i
             where i.item_type = 'WEAPON'
               and i.name in ('HAMR Precision Rifle', 'Laser Executor')
               and not exists (select null
                                 from vw_item_trait it join vw_term t on t.term_id = it.term_id
                                where it.item_id = i.item_id and t.code = 'HEAVY')) loop
    vw_catalog.item_trait(r.item_id, 'HEAVY', p_seq => 45);
  end loop;
end;
/

-- Change 23. Execution Pistol: BRUTAL 2 and PEN 2 (were 3), and not with Recon armor.
-- Medic is its only class, so this affects only Recon Medics.
update vw_item_trait
   set num_value = 2
 where num_value = 3
   and item_id = (select item_id from vw_item where item_type = 'WEAPON' and name = 'Execution Pistol')
   and term_id in (select term_id from vw_term where code in ('BRUTAL (X)', 'PEN (X)'));

delete from vw_item_required_armor
 where item_id = (select item_id from vw_item where item_type = 'WEAPON' and name = 'Execution Pistol')
   and armor_item_id in (select item_id from vw_item where item_type = 'ARMOR' and name = 'Recon');

-- Change 24. HAMR Scoped Carbine for Medics. It needs Recon armor, so only Recon Medics can take it.
-- The HAMR Carbine is not added: it also fits Tactical armor, and an item's classes and armors are
-- 2 separate lists, so Tactical Medics would get it too.
insert into vw_item_allowed_class (item_id, class_id)
select i.item_id, c.class_id
  from vw_item i cross join vw_class c
 where i.item_type = 'WEAPON' and i.name = 'HAMR Scoped Carbine'
   and c.name = 'Medic'
   and not exists (select null from vw_item_allowed_class x
                    where x.item_id = i.item_id and x.class_id = c.class_id);

commit;

select v.display_name what, v.traits, v.allowed_classes,
       (select listagg(a.name, ', ') within group (order by a.name)
          from vw_item_required_armor r join vw_item a on a.item_id = r.armor_item_id
         where r.item_id = v.item_id) armors
  from vw_item_v v
 where v.display_name in ('HAMR Precision Rifle', 'Laser Executor', 'Execution Pistol', 'HAMR Scoped Carbine')
 order by v.display_name;
