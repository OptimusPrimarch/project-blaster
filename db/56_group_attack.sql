-- GROUP ATTACK: a SWARM group makes 1 attack roll against a target (docs/decisions.md, 2026-12-26).
-- Changes Sections 13.2 and 7.1 and the Horde card in Quick Reference, and adds the dictionary entry.
-- Run after 55. Each update skips text that already has the rule, so it is safe to re-run and keeps app edits.
set define off

-- Section 13.2, Horde Activations: new paragraph after the SWARM sentence.
update vw_book_section
   set body_md = replace(body_md,
         q'~SWARM units with the same profile activate together as one group, and resolve their actions at the same time.~',
         q'~SWARM units with the same profile activate together as one group, and resolve their actions at the same time.~'
         || chr(10) || chr(10) ||
         q'~**GROUP ATTACK.** When 2 or more models in a group attack the same target with the same weapon, make 1 attack roll for all of them. Roll 2 more dice for each attacker after the first. All the dice count, in a contest and for hits. The target can make only 1 reaction against a GROUP ATTACK. Subtract ARM once. Do not use this rule for BLAST weapons.~')
 where slug = 'horde-activations'
   and dbms_lob.instr(body_md, 'GROUP ATTACK') = 0;

-- Section 7.1, When to React: new paragraph before OTHER REACTIONS.
update vw_book_section
   set body_md = replace(body_md,
         q'~**OTHER REACTIONS.**~',
         q'~**AGAINST A GROUP ATTACK.** The target can make only 1 reaction against a GROUP ATTACK ({{sec:horde-activations}}).~'
         || chr(10) || chr(10) || q'~**OTHER REACTIONS.**~')
 where slug = 'when-to-react'
   and dbms_lob.instr(body_md, 'GROUP ATTACK') = 0;

-- Quick Reference, The Horde.
update vw_book_section
   set body_md = replace(body_md,
         q'~- HORDE models react only to a STRIKE, or with an OVERWATCH token.~',
         q'~- HORDE models react only to a STRIKE, or with an OVERWATCH token.~'
         || chr(10) ||
         q'~- **GROUP ATTACK:** SWARM models in a group that attack the same target with the same weapon make 1 attack roll. Roll 2 more dice for each attacker after the first. All the dice count. The target can make only 1 reaction. Subtract ARM once. Not for BLAST weapons.~')
 where slug = 'qr-horde'
   and dbms_lob.instr(body_md, 'GROUP ATTACK') = 0;

-- Dictionary entry (the text in the popup).
merge into vw_term t
using (select 'GROUP ATTACK' code,
              q'~1 attack roll for 2 or more models in a SWARM group that attack the same target with the same weapon. Roll 2 more dice for each attacker after the first. All the dice count, in a contest and for hits. The target can make only 1 reaction. Subtract ARM once. Not for BLAST weapons. (Section 13.2)~' def
         from dual) s
   on (t.code = s.code)
 when not matched then insert (code, term_type, value_kind, definition, status)
      values (s.code, 'CONCEPT', 'NONE', s.def, 'ACTIVE');

commit;

select slug what, case when dbms_lob.instr(body_md, 'GROUP ATTACK') > 0 then 'OK' else 'NOT CHANGED' end result
  from vw_book_section where slug in ('horde-activations', 'when-to-react', 'qr-horde')
union all
select 'dictionary', case when count(*) = 1 then 'OK' else 'MISSING' end from vw_term where code = 'GROUP ATTACK';
