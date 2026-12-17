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
