-- BURNED always deals 1 wound, and each success of the BODY test removes 1 token
-- (docs/decisions.md, 2027-01-01; Change 39). Run after 67_upright_shroud_ambush.sql, and with the 07_game.sql of the
-- same date: it holds how the board resolves BURNED.
-- Exact-text replaces, safe to re-run: text edited in the app is left alone and shows in the check below.
set define off

update vw_term
   set definition = 'When the model activates, it takes 1 wound, however many BURNED tokens it has (bypasses ARM). Then it makes a BODY test. Remove 1 token for each success.'
 where code = 'BURNED'
   and dbms_lob.compare(definition, to_clob('On activation, make a BODY test. Fail: 1 wound per BURNED token (bypasses ARM). Pass: no wounds. Remove one token after the test either way.')) = 0;

update vw_condition
   set removed_by = 'Each success of the BODY test removes 1 token. REPOSITION (1 AP) clears all remaining BURNED tokens.'
 where term_id = (select term_id from vw_term where code = 'BURNED')
   and removed_by = 'REPOSITION (1 AP) clears all remaining BURNED tokens.';

-- BODY no longer prevents the wound: it removes the tokens.
update vw_term
   set definition = replace(definition, 'The TN for tests to resist BURNED damage and harsh environments',
                                        'The TN for tests to remove BURNED tokens and resist harsh environments')
 where code = 'BODY';
update vw_term
   set definition = replace(definition, 'or resisting BURNED.', 'or removing BURNED tokens.')
 where code = 'BODY +(X)';
update vw_book_section
   set body_md = replace(body_md, 'Use it to resist BURNED damage and harsh environments',
                                  'Use it to remove BURNED tokens, to resist harsh environments')
 where slug = 'attributes';

-- Quick Reference cards: Activation, Common Conditions.
update vw_book_section
   set body_md = replace(body_md, '2. Make its tests: BURNED (BODY), then TARGETED (MIND).',
                                  '2. If it is BURNED, it takes 1 wound. Then make its tests: BURNED (BODY), then TARGETED (MIND).')
 where slug = 'qr-activation';
update vw_book_section
   set body_md = replace(body_md,
         '| BURNED | When the model activates, it makes a BODY test. If it fails, it takes 1 wound for each token. ARM does not help. | Remove 1 token after the test. REPOSITION removes all of them. |',
         '| BURNED | When the model activates, it takes 1 wound, however many tokens it has. ARM does not help. Then it makes a BODY test. | Remove 1 token for each success. REPOSITION removes all of them. |')
 where slug = 'qr-conditions';

commit;

select 'Old BURNED text left in' what, count(*) result
  from (select 1 x from vw_term where instr(definition, 'per BURNED token') > 0 or instr(definition, 'BURNED damage') > 0 or instr(definition, 'resisting BURNED') > 0
        union all select 1 from vw_book_section where instr(body_md, 'BURNED damage') > 0 or instr(body_md, '1 wound for each token') > 0
                                                   or instr(body_md, 'Make its tests: BURNED') > 0);
select t.code, t.definition, c.removed_by, c.activation_test, c.start_wounds, c.fail_effect, c.remove_on
  from vw_term t left join vw_condition c on c.term_id = t.term_id where t.code in ('BURNED', 'BODY', 'BODY +(X)');
select slug, body_md from vw_book_section where slug in ('attributes', 'qr-activation', 'qr-conditions');
