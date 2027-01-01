-- HUNKER becomes UPRIGHT and HUNKERED goes away; simpler SHROUD and AMBUSH; Plasma Launcher
-- (docs/decisions.md, 2026-12-29; Changes 28 to 31). Run after 66_reaction_timing.sql.
-- Exact-text replaces, safe to re-run: text edited in the app is left alone and shows as NOT CHANGED below.
set define off

-- Change 28. HUNKER is renamed in place, so the 4 armors and 5 enemy units that had it now have UPRIGHT.
update vw_term
   set code = 'UPRIGHT',
       definition = 'This model cannot become PRONE.'
 where code = 'HUNKER'
   and term_type = 'TRAIT';

-- The HUNKERED condition: its tokens in play, then the term (its VW_CONDITION row goes with it).
delete from vw_game_member_condition
 where condition_term_id in (select term_id from vw_term where code = 'HUNKERED' and term_type = 'CONDITION');
delete from vw_game_model_condition
 where condition_term_id in (select term_id from vw_term where code = 'HUNKERED' and term_type = 'CONDITION');
delete from vw_term where code = 'HUNKERED' and term_type = 'CONDITION';

update vw_condition
   set removed_by = 'REPOSITION (1 AP) clears all remaining BURNED tokens.'
 where term_id = (select term_id from vw_term where code = 'BURNED')
   and removed_by = 'REPOSITION or hunkering (1 AP) clears all remaining BURNED tokens.';

update vw_item
   set rules_text = replace(rules_text, 'its full SPEED when it hunkers', 'its full SPEED when it repositions')
 where name = 'Order of the Stormfront';

update vw_book_section
   set body_md = body_md || ' A model with UPRIGHT cannot become PRONE.'
 where slug = 'reposition'
   and dbms_lob.instr(body_md, 'UPRIGHT') = 0;

update vw_book_section
   set body_md = replace(body_md, '| PRONE, HUNKERED, INSPIRED, SHROUD |', '| PRONE, INSPIRED, SHROUD |')
 where slug = 'token-reference';

-- Quick Reference cards: Actions, Attack, Common Conditions.
update vw_book_section
   set body_md = replace(replace(body_md,
         '| Hunker (HUNKER) | Removes all of its BURNED tokens, moves up to half its SPEED, and becomes HUNKERED. |',
         '| REPOSITION | Can stand up or become PRONE. Then moves up to half its SPEED. Removes all of its BURNED tokens. |'),
         'Every Knight has HUNKER. A Knight cannot take REPOSITION or become PRONE.',
         'Every Knight has UPRIGHT: it cannot become PRONE.')
 where slug = 'qr-actions';

update vw_book_section
   set body_md = replace(body_md, '| Target is HUNKERED | +1 ARM |' || chr(10), '')
 where slug = 'attack-sequence';

update vw_book_section
   set body_md = replace(replace(replace(body_md,
         'Hunkering or REPOSITION removes all of them.', 'REPOSITION removes all of them.'),
         'ADVANCE, hunker, DODGE', 'ADVANCE, DODGE'),
         '| HUNKERED | +1 ARM. | Taking any other action. A reaction ends it only if the model moves. |' || chr(10), '')
 where slug = 'qr-conditions';

-- Change 29. SHROUD: cover means 1" from terrain, and ending an action in melee range ends it.
update vw_book_section
   set body_md = replace(replace(body_md,
         '- A model with SHROUD cannot be the target of a ranged attack.',
         '- For SHROUD, a model is in cover if it is within 1" of terrain that can give cover. It does not matter which enemies can see it.' || chr(10)
         || '- A model with SHROUD cannot be the target of a ranged attack.'),
         '- Firing a non-SILENT weapon breaks SHROUD.',
         '- A model that ends an action in an enemy model''s melee range loses SHROUD.' || chr(10)
         || '- Firing a non-SILENT weapon breaks SHROUD.')
 where slug = 'stealth-extended-rules'
   and dbms_lob.instr(body_md, 'For SHROUD, a model is in cover') = 0;

update vw_book_section
   set body_md = replace(replace(body_md,
         '**It loses SHROUD** when it fires a weapon without SILENT, or becomes TARGETED.',
         '**It loses SHROUD** when it fires a weapon without SILENT, ends an action in an enemy''s melee range, or becomes TARGETED.'),
         '**It regains SHROUD** when it ends an action in cover and out of every enemy''s melee range.',
         '**It regains SHROUD** when it ends an action within 1" of terrain that can give cover, and out of every enemy''s melee range. It does not matter which enemies can see it.')
 where slug = 'stealth-check';

update vw_term
   set definition = replace(replace(definition,
         'Firing a non-SILENT weapon breaks SHROUD, and TARGETED removes it.',
         'Firing a non-SILENT weapon or ending an action in an enemy''s melee range breaks SHROUD, and TARGETED removes it.'),
         'regain it by ending an action in cover and not in an enemy''s melee range.',
         'regain it by ending an action within 1" of terrain that can give cover and not in an enemy''s melee range.')
 where code = 'SHROUD';

update vw_condition
   set applied_by = 'STEALTH: deploys with it; regained by ending an action within 1" of terrain that can give cover, out of every enemy''s melee range',
       removed_by = 'Firing a non-SILENT weapon, ending an action in an enemy''s melee range, or gaining TARGETED.'
 where term_id = (select term_id from vw_term where code = 'SHROUD')
   and removed_by = 'Firing a non-SILENT weapon, or gaining TARGETED.';

-- Change 30. AMBUSH.
update vw_term
   set definition = 'If this model has SHROUD when its activation starts, its attacks gain ADVANTAGE 2 during that activation.'
 where code = 'AMBUSH'
   and dbms_lob.compare(definition, to_clob('While this model has STEALTH, its attacks gain ADVANTAGE 2.')) = 0;

-- Change 31. Plasma Launcher: ACCURATE 1 becomes ANTI-BEAST and ANTI-MONSTER.
declare
  l_item number;
begin
  select item_id into l_item from vw_item where item_type = 'WEAPON' and name = 'Plasma Launcher';
  delete from vw_item_trait
   where item_id = l_item
     and term_id = (select term_id from vw_term where code = 'ACCURATE (X)');
  for r in (select 'BEAST' ref, 10 seq from dual union all select 'MONSTER', 15 from dual) loop
    for m in (select null from dual
               where not exists (select null
                                   from vw_item_trait it
                                   join vw_term t on t.term_id = it.term_id
                                   join vw_term k on k.term_id = it.ref_term_id
                                  where it.item_id = l_item and t.code = 'ANTI-(X)' and k.code = r.ref)) loop
      vw_catalog.item_trait(l_item, 'ANTI-(X)', p_ref => r.ref, p_seq => r.seq);
    end loop;
  end loop;
end;
/

commit;

select 'HUNKER left in' what, count(*) result
  from (select 1 x from vw_term where regexp_like(code, 'hunker', 'i') or regexp_like(definition, 'hunker', 'i')
        union all select 1 from vw_book_section where regexp_like(body_md, 'hunker', 'i')
        union all select 1 from vw_condition where regexp_like(removed_by || applied_by, 'hunker', 'i')
        union all select 1 from vw_item where regexp_like(rules_text, 'hunker', 'i'));
select 'UPRIGHT on', (select count(*) from vw_item_trait where term_id = t.term_id) || ' armors, '
       || (select count(*) from vw_unit_trait where term_id = t.term_id) || ' units' from vw_term t where t.code = 'UPRIGHT';
select t.code, t.definition, c.applied_by, c.removed_by
  from vw_term t left join vw_condition c on c.term_id = t.term_id where t.code in ('SHROUD', 'AMBUSH', 'UPRIGHT', 'BURNED');
select name, rules_text from vw_item where name = 'Order of the Stormfront';
select v.display_name, v.traits from vw_item_v v where v.display_name = 'Plasma Launcher';
select slug, body_md from vw_book_section
 where slug in ('reposition', 'stealth-extended-rules', 'stealth-check', 'qr-actions', 'attack-sequence', 'qr-conditions');
