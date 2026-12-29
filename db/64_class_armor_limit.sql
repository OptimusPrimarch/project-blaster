-- An item can be limited to one class and armor pair, and Medics get the HAMR Carbine in Recon armor only
-- (docs/decisions.md, 2026-12-29; Change 25). Run after 63_sniper_medic_weapons.sql. Safe to re-run.
-- On an existing database, run this before the new 04_views.sql (vw_item_v) and 06_squad.sql, which read the column.
-- To undo: delete the Medic row of the HAMR Carbine from vw_item_allowed_class. The empty column does no harm.
set define off

declare
  l_n number;
begin
  select count(*) into l_n from user_tab_columns
   where table_name = 'VW_ITEM_ALLOWED_CLASS' and column_name = 'ARMOR_ITEM_ID';
  if l_n = 0 then
    execute immediate 'alter table vw_item_allowed_class add (armor_item_id number constraint vw_iac_armor_fk references vw_armor on delete cascade)';
  end if;
end;
/

comment on column vw_item_allowed_class.armor_item_id is 'If set, this class can take the item only with this armor. Empty = any armor the item allows.';

insert into vw_item_allowed_class (item_id, class_id, armor_item_id)
select i.item_id, c.class_id, a.item_id
  from vw_item i cross join vw_class c cross join vw_item a
 where i.item_type = 'WEAPON' and i.name = 'HAMR Carbine'
   and c.name = 'Medic'
   and a.item_type = 'ARMOR' and a.name = 'Recon'
   and not exists (select null from vw_item_allowed_class x
                    where x.item_id = i.item_id and x.class_id = c.class_id);

commit;

select i.name what, c.name class, a.name only_with
  from vw_item_allowed_class x
  join vw_item i on i.item_id = x.item_id
  join vw_class c on c.class_id = x.class_id
  left join vw_item a on a.item_id = x.armor_item_id
 where i.name = 'HAMR Carbine'
 order by c.name;
