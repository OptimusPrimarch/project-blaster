-- Rulebook text changes made after the one-time import (run after 40_rulebook.sql; newest at the bottom).
-- Each change replaces one exact sentence, so it is safe to re-run and keeps any other edits made in the app.
-- Later changes can be made in the app (Rulebook > Edit); record the decision in docs/decisions.md either way.
set define off

-- Q7 (docs/decisions.md): melee does not bypass ARM.
update vw_book_section
   set body_md = replace(body_md,
         '- Melee attacks bypass all ARM by default, including cover-granted ARM.',
         '- Melee attacks do not bypass ARM: subtract the target''s ARM, including cover-granted ARM (Section 4.2), as for any attack.')
 where slug = 'melee-attacks'
   and instr(body_md, 'Melee attacks bypass all ARM') > 0;

-- Q10: a Knight places two OVERWATCH tokens, any other model one; Order of the Vigilant gives 3.
-- Also fixes the cross-reference: Reactions are Section 7.
update vw_book_section
   set body_md = replace(body_md,
         'Place one Overwatch token next to this model. Each Overwatch token may be spent to trigger a single reaction. Multiple tokens may be held. See Section 6: Reactions.',
         'Place OVERWATCH tokens next to this model: two for a Knight, one for any other model (Order of the Vigilant gives a Knight three). '
         || 'Each Overwatch token may be spent to trigger a single reaction. Multiple tokens may be held. See Section 7: Reactions.')
 where slug = 'overwatch'
   and instr(body_md, 'Place one Overwatch token') > 0;

commit;

select slug, case when slug = 'melee-attacks' and instr(body_md, 'do not bypass ARM') > 0 then 'OK'
                  when slug = 'overwatch' and instr(body_md, 'two for a Knight') > 0 then 'OK'
                  else 'NOT CHANGED' end result
  from vw_book_section where slug in ('melee-attacks', 'overwatch');
