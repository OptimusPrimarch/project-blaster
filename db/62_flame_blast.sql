-- Flame and fusion weapons hit automatically: BLAST (X) under a teardrop template
-- (docs/decisions.md, 2026-12-29; Changes 19, 20 and 21). Run after 61_single_target_damage.sql.
-- Exact-text replaces and a BLAST trait added only where it is missing. Safe to re-run.
-- The keyword tables in Section 8.2 and Quick Reference read the dictionary, so they change too.
set define off

-- Change 19. BLAST values.
begin
  for r in (select i.item_id, w.hits, w.seq
              from vw_item i
              join (select 'Flamethrower Pistol' name, 2 hits, 25 seq from dual union all
                    select 'Flamethrower',             3,      15     from dual union all
                    select 'Heavy Flamethrower',       3,      15     from dual union all
                    select 'Twin Flame Blitzers',      3,      15     from dual union all
                    select 'Fusion Pistol',            3,      25     from dual union all
                    select 'Fusion Cannon',            4,      25     from dual union all
                    select 'Heavy Fusion Cannon',      4,      25     from dual) w on w.name = i.name
             where i.item_type = 'WEAPON'
               and not exists (select null
                                 from vw_item_trait it join vw_term t on t.term_id = it.term_id
                                where it.item_id = i.item_id and t.code = 'BLAST (X)')) loop
    vw_catalog.item_trait(r.item_id, 'BLAST (X)', p_num => r.hits, p_seq => r.seq);
  end loop;
end;
/

-- Change 20. ANTI-(X) and BLAST (X).
update vw_term
   set definition = 'When attacking targets with the X keyword, roll with 6 dice instead of 4. A BLAST weapon deals 1 more hit to them instead.'
 where code = 'ANTI-(X)'
   and dbms_lob.instr(definition, 'BLAST') = 0;

update vw_term
   set definition = 'Do not make an attack roll. Each affected model takes X hits. These hits count as successes for BURN, STUN and contests.'
 where code = 'BLAST (X)'
   and dbms_lob.instr(definition, 'Affected models immediately suffer X hits.') > 0;

-- The unit keywords that repeat the ANTI-(X) rule.
update vw_term
   set definition = replace(definition, 'roll 6 dice instead of 4 against it (ANTI-(X)).',
                                        'roll 6 dice instead of 4 against it, or deal 1 more hit if they have BLAST (ANTI-(X)).')
 where code in ('INFANTRY', 'MONSTER', 'ARMOR', 'BEAST');

-- Change 21. TEMPLATE (S) and TEMPLATE (L).
update vw_term
   set definition = definition || q'~ Place the narrow end in contact with the attacker's base, pointing into its front arc. Every model under the template that the attacker can see is affected, friendly models too. A model that reacts with a DODGE does not make a contest: it rolls 4d10 against its BODY and moves up to 1" per success. Then the hits apply to every model still under the template. A mine places its template from the mine instead.~'
 where code in ('TEMPLATE (S)', 'TEMPLATE (L)')
   and dbms_lob.instr(definition, 'narrow end') = 0;

-- Text that assumed an attack roll, a declared target or a DODGE contest.
update vw_term
   set definition = replace(definition,
         'As a reaction it is a contest: if the dodger wins',
         'Against TEMPLATE (S) or TEMPLATE (L), a DODGE reaction has no contest: the model moves, then the hits apply if it is still under the template. Any other DODGE reaction is a contest: if the dodger wins')
 where code = 'DODGE';

-- Section 3, Dodge.
update vw_book_section
   set body_md = replace(body_md,
         'DODGE is a contest against the triggering action ({{sec:reaction-types}}).',
         'DODGE is a contest against the triggering action, except against a teardrop template ({{sec:reaction-types}}).')
 where slug = 'dodge';

-- Section 6.1, steps 1 to 3.
update vw_book_section
   set body_md = replace(replace(replace(body_md,
         'check that the target is in melee range ({{sec:melee-attacks}}). |',
         'check that the target is in melee range ({{sec:melee-attacks}}). A TEMPLATE (S) or TEMPLATE (L) weapon places its template instead ({{sec:keyword-reference}}). |'),
         'If a model reacts, resolve the contest ({{sec:resolving-contests}}). |',
         'If a model reacts, resolve the contest ({{sec:resolving-contests}}). A DODGE from a teardrop template has no contest ({{sec:reaction-types}}). |'),
         q'~(or the weapon's TN, if it has one). |~',
         q'~(or the weapon's TN, if it has one). A BLAST weapon does not roll: it deals its fixed hits ({{sec:blast-damage}}). |~')
 where slug = 'attack-resolution-sequence';

-- Section 6.2.
update vw_book_section
   set body_md = body_md || chr(10) || chr(10)
         || q'~**TEARDROP TEMPLATES.** A TEMPLATE (S) or TEMPLATE (L) weapon does not declare a target. Its template decides which models are affected, even within 1" of a friendly model ({{sec:keyword-reference}}).~'
 where slug = 'ranged-attacks'
   and dbms_lob.instr(body_md, 'TEARDROP TEMPLATES') = 0;

-- Section 7.1.
update vw_book_section
   set body_md = replace(body_md,
         '- it is the target of a SHOOT action, or' || chr(10),
         '- it is the target of a SHOOT action, or is under its template, or' || chr(10))
 where slug = 'when-to-react';

-- Section 7.3, Resolving Dodge vs Shoot.
update vw_book_section
   set body_md = body_md || chr(10) || chr(10)
         || q'~**AGAINST A TEARDROP TEMPLATE.** A DODGE against a TEMPLATE (S) or TEMPLATE (L) weapon is not a contest. Roll 4d10 against the dodging model's own BODY. The model moves up to 1" per success. Then the hits apply to every model still under the template.~'
 where slug = 'resolving-dodge-vs-shoot'
   and dbms_lob.instr(body_md, 'TEARDROP TEMPLATE') = 0;

-- Section 9.2.
update vw_book_section
   set body_md = replace(body_md,
         'A BLAST weapon deals the fixed number of hits on its profile. ARM',
         'A teardrop template affects the models under it ({{sec:keyword-reference}}). Do not make an attack roll. A BLAST weapon deals the fixed number of hits on its profile, and ANTI-(X) can add 1. ARM')
 where slug = 'blast-damage';

-- Quick Reference cards: Attack, Reactions, Blast and Scatter.
update vw_book_section
   set body_md = replace(body_md,
         q'~3. Roll 4d10 against the target's SIGNATURE.~' || chr(10),
         q'~3. Roll 4d10 against the target's SIGNATURE. A BLAST X weapon does not roll: it deals X hits.~' || chr(10))
 where slug = 'attack-sequence';

update vw_book_section
   set body_md = replace(body_md,
         'A DODGE that loses moves after it, if the model survives.' || chr(10),
         'A DODGE that loses moves after it, if the model survives.' || chr(10)
         || '- A DODGE from a teardrop template has no contest. The model moves first. Then the hits apply if it is still under the template.' || chr(10))
 where slug = 'reaction-contest'
   and dbms_lob.instr(body_md, 'teardrop') = 0;

update vw_book_section
   set body_md = replace(body_md,
         'If no die fails, the marker does not move.' || chr(10),
         'If no die fails, the marker does not move.' || chr(10) || chr(10)
         || '**Teardrop templates, TEMPLATE (S) and TEMPLATE (L):** no attack roll.' || chr(10) || chr(10)
         || q'~1. Place the narrow end in contact with the attacker's base, pointing into its front arc.~' || chr(10)
         || '2. Models that react with a DODGE move up to 1" for each success, without a contest.' || chr(10)
         || q'~3. Every model still under the template that the attacker can see takes the weapon's BLAST hits, friendly models too.~' || chr(10))
 where slug = 'scatter-sequence'
   and dbms_lob.instr(body_md, 'eardrop') = 0;

commit;

select name what, traits result from vw_item_v
 where name in ('Flamethrower Pistol', 'Flamethrower', 'Heavy Flamethrower', 'Twin Flame Blitzers', 'Fusion Pistol', 'Fusion Cannon', 'Heavy Fusion Cannon')
 order by name;

select slug what, case when dbms_lob.instr(body_md, 'eardrop') > 0 or dbms_lob.instr(body_md, 'TEARDROP') > 0
                         or dbms_lob.instr(body_md, 'under its template') > 0 or dbms_lob.instr(body_md, 'BLAST X weapon does not roll') > 0
                       then 'OK' else 'NOT CHANGED' end result
  from vw_book_section
 where slug in ('dodge', 'attack-resolution-sequence', 'ranged-attacks', 'when-to-react', 'resolving-dodge-vs-shoot',
                'blast-damage', 'attack-sequence', 'reaction-contest', 'scatter-sequence')
union all
select code, case when dbms_lob.instr(definition, 'BLAST') > 0 or dbms_lob.instr(definition, 'TEMPLATE') > 0
                    or dbms_lob.instr(definition, 'narrow end') > 0 or dbms_lob.instr(definition, 'Each affected model') > 0
                  then 'OK' else 'NOT CHANGED' end
  from vw_term where code in ('ANTI-(X)', 'BLAST (X)', 'INFANTRY', 'MONSTER', 'ARMOR', 'BEAST', 'TEMPLATE (S)', 'TEMPLATE (L)', 'DODGE');
