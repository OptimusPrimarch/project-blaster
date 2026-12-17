set define off
--------------------------------------------------------------------------------
-- 30_rules_errata.sql : rules text changes made after the first catalog load.
--
-- 20_load_catalog.sql is the one-time load from the sheet. Rules changes after
-- that are written here (newest at the bottom) so a rebuild from scratch ends
-- up with the same text. Each change is an UPDATE keyed by code, safe to re-run.
-- The audit triggers record every change in vw_change_log (errata history).
--------------------------------------------------------------------------------

-- 2026-12-17  COMBO: a downside for carrying two COMBO weapons. They can both be
-- used in one activation, never in the same action, and the second attack is
-- made at DISADVANTAGE 1.
update vw_term
   set definition = 'Up to two weapons with COMBO count as a single weapon for loadout requirements, '
                 || 'and COMBO weapons ignore CUMBERSOME. A model may attack with each of its COMBO weapons '
                 || 'in the same activation, but never both in the same action: the second of those attacks '
                 || 'is made with DISADVANTAGE 1.'
 where code = 'COMBO';

commit;

-- 2026-12-17  Condition effect text for PRONE, HUNKERED and INSPIRED (all three
-- were blank in the sheet). HUNKERED comes from the HUNKER trait. PRONE and
-- INSPIRED had no source text: these are playtest rules, to be confirmed.
update vw_term
   set definition = 'Lying flat. For line of sight, this model''s volume is only as tall as its base, '
                 || 'so low terrain can hide it. It can''t Advance or Dodge: it moves with REPOSITION, '
                 || 'which can also stand it up.'
 where code = 'PRONE';

update vw_term
   set definition = 'Dug in behind its armor (HUNKER, taken in place of REPOSITION). It moves at half '
                 || 'SPEED and its height does not change, but it treats its ARM as 1 higher.'
 where code = 'HUNKERED';

update vw_term
   set definition = 'ADVANTAGE 1 on WILL tests and WILL contests made to resist effects '
                 || '(fear, suppression, psychic powers). Does not apply to Channel rolls.'
 where code = 'INSPIRED';

commit;
