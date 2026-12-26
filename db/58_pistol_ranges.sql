-- RANGE 12" for the 2 pistols that had neither a RANGE nor a TEMPLATE (docs/decisions.md, 2026-12-26):
-- HAMR Pistol and HAMR Heavy Pistol. Laser Pistol keeps no range on purpose. Run after 57_cleave_sweep_group_contest.sql.
-- Adds RANGE only where it is missing, so a value changed later in the app is kept. Safe to re-run.
-- To undo: delete the RANGE (X) rows of these 2 items from vw_item_trait.
set define off

begin
  for r in (select i.item_id
              from vw_item i
             where i.item_type = 'WEAPON'
               and i.name in ('HAMR Pistol', 'HAMR Heavy Pistol')
               and not exists (select null
                                 from vw_item_trait it join vw_term t on t.term_id = it.term_id
                                where it.item_id = i.item_id and t.code = 'RANGE (X)')) loop
    vw_catalog.item_trait(r.item_id, 'RANGE (X)', p_num => 12, p_seq => 30);
  end loop;
end;
/

commit;

select display_name what, traits result from vw_item_v where name like '%Pistol' order by display_name;
