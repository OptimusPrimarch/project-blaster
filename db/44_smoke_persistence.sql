-- Smoke thins out: SMOKE (X) is the starting persistence TN, and it drops by 1 each round the smoke stays.
-- Smoke Grenades and Spore Cloud are SMOKE 7. (docs/decisions.md, 2026-12-18)
-- Run after 43_rulebook_decisions.sql. Each change replaces one exact sentence, so it is safe to re-run.
set define off

update vw_book_section
   set body_md = replace(replace(body_md,
         'If the result is equal to or less than the smoke''s persistence TN (SMOKE X), the smoke stays for this round. Otherwise, remove the smoke before the round begins.',
         'If the result is equal to or less than the smoke''s persistence TN, the smoke stays for this round, and its persistence TN drops by 1. Otherwise, remove the smoke before the round begins. Put a die next to the template to track the current TN.'),
         'X is the persistence TN: SMOKE 5 stays 50% of the time, and SMOKE 7 stays 70% of the time. This lets smoke-focused builds invest in more reliable cover.',
         'X is the starting persistence TN. For example, SMOKE 7 stays for the first round on 7 or less, then on 6 or less, and so on. A higher X lets smoke-focused builds invest in more reliable cover.')
 where slug = 'smoke'
   and (instr(body_md, 'persistence TN (SMOKE X), the smoke stays') > 0 or instr(body_md, 'SMOKE 5 stays 50% of the time') > 0);

update vw_book_section
   set body_md = 'Start of each round: roll 1d10. Result ≤ the current TN (starts at X, from SMOKE X) = the smoke stays, and the TN drops by 1. Result > the current TN = remove the smoke.'
 where slug = 'smoke-persistence'
   and dbms_lob.compare(body_md, to_clob('Start of each round: roll 1d10. Result ≤ X (SMOKE X) = the smoke stays. Result > X = remove the smoke.')) = 0;

update vw_term
   set definition = 'Smoke blocks all LoS into, out of and through it. Models inside smoke have DISADVANTAGE 1 on Attack and Interact actions. '
                 || 'X is the starting persistence TN: at the start of each round, roll 1d10. On the current TN or less, the smoke stays and the TN drops by 1; '
                 || 'otherwise remove it (rulebook 4.5).'
 where code = 'SMOKE (X)'
   and dbms_lob.instr(definition, 'and the smoke stays on X or less') > 0;

-- Both smoke items: SMOKE 7.
update vw_item_trait it
   set it.num_value = 7
 where it.term_id = (select term_id from vw_term where code = 'SMOKE (X)')
   and it.num_value is null
   and it.item_id in (select item_id from vw_item where name in ('Smoke Grenades', 'Spore Cloud'));

commit;

select 'smoke' what, case when instr(body_md, 'drops by 1') > 0 then 'OK' else 'NOT CHANGED' end result from vw_book_section where slug = 'smoke'
union all
select 'quick ref', case when instr(body_md, 'drops by 1') > 0 then 'OK' else 'NOT CHANGED' end from vw_book_section where slug = 'smoke-persistence'
union all
select 'dictionary', case when dbms_lob.instr(definition, 'drops by 1') > 0 then 'OK' else 'NOT CHANGED' end from vw_term where code = 'SMOKE (X)'
union all
select i.name, 'SMOKE ' || it.num_value from vw_item_trait it join vw_item i on i.item_id = it.item_id
 where it.term_id = (select term_id from vw_term where code = 'SMOKE (X)');
