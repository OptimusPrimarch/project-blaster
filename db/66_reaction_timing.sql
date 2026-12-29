-- When a reaction resolves (docs/decisions.md, 2026-12-29; Change 27). Run after 65_blast_no_contest.sql.
-- Only a reaction to an attack is a contest. Exact-text replaces, safe to re-run.
set define off

-- Section 7.1.
update vw_book_section
   set body_md = body_md || chr(10) || chr(10)
         || q'~**TIMING.** A reaction to an attack is a contest ({{sec:resolving-contests}}), unless a BLAST attack is involved ({{sec:keyword-reference}}). If both attacks are BLAST attacks, the activating model's attack resolves first.~'
         || chr(10) || chr(10)
         || q'~A reaction to any other action is not a contest. The triggering model completes its action, then the reaction resolves. If the triggering model moved, the reacting model chooses a point on its path where it could see that model, and resolves the reaction as if the model were at that point. The model always finishes its move. If the reaction makes it DOWNED, it is DOWNED where the move ended. Otherwise, it continues its activation.~'
         || chr(10) || chr(10)
         || 'A model cannot react to a reaction.'
 where slug = 'when-to-react'
   and dbms_lob.instr(body_md, '**TIMING.**') = 0;

-- Section 3, Dodge.
update vw_book_section
   set body_md = replace(body_md,
         'As a reaction, DODGE is a contest against the triggering action, except against a BLAST attack ({{sec:reaction-types}}).',
         'As a reaction to an attack, DODGE is a contest, except against a BLAST attack ({{sec:reaction-types}}).')
 where slug = 'dodge';

-- Section 6.3.
update vw_book_section
   set body_md = replace(body_md,
         '- The target can always react with a STRIKE or a DODGE, at no cost ({{sec:when-to-react}}).',
         '- The target can react with a STRIKE or a DODGE, at no cost, unless the attack is itself a reaction ({{sec:when-to-react}}).')
 where slug = 'melee-attacks';

-- Section 7.3, Shoot and Strike.
update vw_book_section
   set body_md = replace(body_md,
         'Resolve both actions as a contest ({{sec:resolving-contests}}), unless one of them is a BLAST attack ({{sec:keyword-reference}}).',
         'If the triggering action is an attack, resolve both attacks as a contest ({{sec:resolving-contests}}), unless one of them is a BLAST attack ({{sec:keyword-reference}}). If it is any other action, the reaction resolves after it ({{sec:when-to-react}}).')
 where slug in ('reaction-types-shoot', 'reaction-types-strike');

-- Section 7.4.
update vw_book_section
   set body_md = replace(body_md,
         'When a reaction starts a contest, both models roll at the same time.',
         'A reaction starts a contest only when it is a reaction to an attack ({{sec:when-to-react}}). In a contest, both models roll at the same time.')
 where slug = 'resolving-contests';

-- Quick Reference card: Reactions.
update vw_book_section
   set body_md = replace(replace(body_md,
         '**The contest:** both models roll at the same time.',
         '**Reacting to an attack** is a contest. Both models roll at the same time.'),
         chr(10) || chr(10) || '*Full rules: {{sec:reactions}}.*',
         chr(10) || chr(10) || '**Reacting to any other action** is not a contest.' || chr(10) || chr(10)
         || '- The triggering model completes its action. Then the reaction resolves.' || chr(10)
         || '- If the model moved, the reacting model chooses a point on its path where it could see that model. It reacts as if the model were there.' || chr(10)
         || '- The model always finishes its move, even if the reaction makes it DOWNED.' || chr(10) || chr(10)
         || 'A model cannot react to a reaction.' || chr(10) || chr(10) || '*Full rules: {{sec:reactions}}.*')
 where slug = 'reaction-contest'
   and dbms_lob.instr(body_md, 'Reacting to any other action') = 0;

-- Dictionary: DODGE and STRIKE.
update vw_term
   set definition = replace(definition,
         'Any other DODGE reaction is a contest: if the dodger wins',
         'Against an action that is not an attack, the model moves after that action. Against any other attack, it is a contest: if the dodger wins')
 where code = 'DODGE';

update vw_term
   set definition = replace(definition,
         'can react with a STRIKE or a DODGE for free.',
         'can react with a STRIKE or a DODGE for free, unless that STRIKE is itself a reaction.')
 where code = 'STRIKE';

commit;

select slug what, case when regexp_like(body_md, '\*\*TIMING|to an attack|itself a reaction|If it is any other action') then 'OK' else 'NOT CHANGED' end result
  from vw_book_section
 where slug in ('when-to-react', 'dodge', 'melee-attacks', 'reaction-types-shoot', 'reaction-types-strike', 'resolving-contests', 'reaction-contest')
union all
select code, case when regexp_like(definition, 'not an attack|itself a reaction') then 'OK' else 'NOT CHANGED' end
  from vw_term where code in ('DODGE', 'STRIKE');
