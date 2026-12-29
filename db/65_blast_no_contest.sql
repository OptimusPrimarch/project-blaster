-- A BLAST attack does not make a contest (docs/decisions.md, 2026-12-29; Change 26).
-- Replaces the contest part of 62_flame_blast.sql: run after it. Exact-text replaces, safe to re-run.
-- The keyword tables in Section 8.2 and Quick Reference read the dictionary, so they change too.
set define off

-- Section 8.2, BLAST (X).
update vw_term
   set definition = replace(definition,
         'These hits count as successes for BURN, STUN and contests.',
         'These hits count as successes for BURN and STUN. A BLAST attack does not make a contest. A DODGE resolves before the BLAST attack. A SHOOT or STRIKE resolves after it, if the model can still act.')
 where code = 'BLAST (X)';

update vw_term
   set definition = replace(definition,
         'Against TEMPLATE (S) or TEMPLATE (L), a DODGE reaction has no contest: the model moves, then the hits apply if it is still under the template.',
         'Against a BLAST attack, a DODGE reaction has no contest: the model moves, then the hits apply if it is still in the blast or under the template.')
 where code = 'DODGE';

-- Section 3, Dodge.
update vw_book_section
   set body_md = replace(body_md, 'except against a teardrop template (', 'except against a BLAST attack (')
 where slug = 'dodge';

-- Section 6.1, step 2.
update vw_book_section
   set body_md = replace(body_md,
         'A DODGE from a teardrop template has no contest ({{sec:reaction-types}}).',
         'A BLAST attack has no contest ({{sec:keyword-reference}}).')
 where slug = 'attack-resolution-sequence';

-- Section 7.3, Shoot, Strike, and Resolving Dodge vs Shoot.
update vw_book_section
   set body_md = replace(body_md,
         'Resolve both actions as a contest ({{sec:resolving-contests}}).',
         'Resolve both actions as a contest ({{sec:resolving-contests}}), unless one of them is a BLAST attack ({{sec:keyword-reference}}).')
 where slug in ('reaction-types-shoot', 'reaction-types-strike');

update vw_book_section
   set body_md = replace(replace(body_md,
         '**AGAINST A TEARDROP TEMPLATE.** A DODGE against a TEMPLATE (S) or TEMPLATE (L) weapon is not a contest.',
         '**AGAINST A BLAST ATTACK.** A DODGE against a BLAST attack is not a contest.'),
         'Then the hits apply to every model still under the template.',
         'Then the hits apply to every model still in the blast or under the template.')
 where slug = 'resolving-dodge-vs-shoot';

-- Section 7.4.
update vw_book_section
   set body_md = body_md || chr(10) || chr(10)
         || '**BLAST ATTACKS.** A BLAST attack does not make a contest. {{sec:keyword-reference}} gives the order.'
 where slug = 'resolving-contests'
   and dbms_lob.instr(body_md, 'BLAST ATTACKS') = 0;

-- Section 9.1, step 4: a SHOOT or STRIKE reaction now resolves after the blast, not before it.
update vw_book_section
   set body_md = replace(body_md,
         'After all reactions resolve, every model in the blast is affected.',
         'After every DODGE resolves, every model still in the blast is affected. Then resolve any SHOOT or STRIKE reaction, if the model can still act.')
 where slug = 'scatter-resolution';

-- Quick Reference cards: Reactions, and Blast and Scatter.
update vw_book_section
   set body_md = replace(body_md,
         '- A DODGE from a teardrop template has no contest. The model moves first. Then the hits apply if it is still under the template.',
         '- A BLAST attack has no contest. A DODGE resolves before it. A SHOOT or STRIKE resolves after it, if the model can still act.')
 where slug = 'reaction-contest';

update vw_book_section
   set body_md = replace(body_md,
         '*Full rules: {{sec:blast-scatter}}.*',
         '**Reactions:** no contest. A DODGE resolves before the hits, for every BLAST attack. A SHOOT or STRIKE resolves after them, if the model can still act.'
         || chr(10) || chr(10) || '*Full rules: {{sec:blast-scatter}}.*')
 where slug = 'scatter-sequence'
   and dbms_lob.instr(body_md, '**Reactions:**') = 0;

commit;

select slug what, case when regexp_like(body_md, 'BLAST attack|BLAST ATTACK|After every DODGE') then 'OK' else 'NOT CHANGED' end result
  from vw_book_section
 where slug in ('dodge', 'attack-resolution-sequence', 'reaction-types-shoot', 'reaction-types-strike', 'resolving-dodge-vs-shoot',
                'resolving-contests', 'scatter-resolution', 'reaction-contest', 'scatter-sequence')
union all
select code, case when dbms_lob.instr(definition, 'BLAST attack') > 0 then 'OK' else 'NOT CHANGED' end
  from vw_term where code in ('BLAST (X)', 'DODGE');
