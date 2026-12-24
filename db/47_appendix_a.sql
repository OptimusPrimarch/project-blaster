-- Appendix A matches the catalog: armor sets the attributes, the class adds 1, wounds = class + armor, 2 to 12 Knights.
-- (docs/decisions.md, Q1, Q3 and 2026-12-24.) Run after 46_playtest_prep.sql, and re-run 08_book.sql for the armor table.
-- Exact-sentence replaces, safe to re-run.
set define off

update vw_book_section
   set body_md = replace(body_md,
         'Every Knight has the same base attributes: BODY 6, MIND 6, WILL 6. A Knight''s armor sets its base combat stats. An Order can change one attribute or give a special trait.',
         'A Knight''s armor sets its combat stats and its attributes. The Knight''s class adds 1 to one attribute. A Knight''s wounds are its class''s base wounds plus its armor''s wounds. An Order gives a special rule or a trait.')
 where slug = 'appendix-a-void-knight-armor-tiers'
   and instr(body_md, 'Every Knight has the same base attributes: BODY 6, MIND 6, WILL 6. A Knight''s armor sets its base combat stats. An Order can change one attribute or give a special trait.') > 0;

update vw_book_section
   set body_md = replace(body_md, 'A strike team has 3 Knights.',
         'A strike team has 2 to 12 Knights. The recommended size is 2 or 3 Knights for each player.')
 where slug = 'appendix-a-void-knight-armor-tiers'
   and instr(body_md, 'A strike team has 3 Knights.') > 0;

commit;

select 'attributes and wounds' what, case when instr(body_md, 'The Knight''s class adds 1 to one attribute.') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_book_section where slug = 'appendix-a-void-knight-armor-tiers'
union all
select 'strike team size', case when instr(body_md, 'A strike team has 2 to 12 Knights.') > 0 then 'OK' else 'NOT CHANGED' end
  from vw_book_section where slug = 'appendix-a-void-knight-armor-tiers';
