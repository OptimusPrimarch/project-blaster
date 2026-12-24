-- Playtest prep (2026-12-24): fill dictionary gaps found before the 2026-12-26 playtest.
-- 1. Core stats, attributes and tokens that the rulebook writes in UPPERCASE get dictionary entries,
--    so tapping them in the app shows a definition: ARM, SPEED, SIGNATURE, BODY, MIND, WILL,
--    CASUALTY, READY, SPENT (+ abbreviations SPD, SIG, BOD, MND, WIL).
-- 2. Enemy keywords with an empty definition get one. HORDE, SWARM and COMMAND say what the rules
--    already do with them; pure categories say so, and which ANTI-(X) weapons target them.
-- 3. Section 1.1 writes the stat as "ARM (armor)", so the popup is the ARM stat, not the ARMOR keyword.
-- Text comes from the rulebook as it stands; no rule changes. Safe to re-run: inserts skip existing
-- terms, and updates only fill empty definitions or replace one exact phrase.
set define off

-- 1. New CONCEPT terms ------------------------------------------------------------
merge into vw_term t
using (select 'ARM' code, 'Combat stat: damage reduction. Subtract the target''s ARM from the hits before you apply wounds. Grunts have ARM 0-1, elites 2, armored troops 3. (Section 1.1, 6)' def from dual union all
       select 'SPEED', 'Combat stat (SPD): the maximum distance in inches that the model can move in one Movement action. (Section 1.1)' from dual union all
       select 'SIGNATURE', 'Combat stat (SIG): the TN for attacks against this model. It is the only stat where lower is better: a model with SIG 3 is far harder to hit than a model with SIG 7. (Section 1.1)' from dual union all
       select 'BODY', 'Attribute (BOD): physical toughness. The TN for tests to resist BURNED damage and harsh environments, and for feats of strength. Also the scatter TN for LOBBED weapons. (Section 1.2)' from dual union all
       select 'MIND', 'Attribute (MND): mental and electronic skill. The TN for tests to resist hacking, jamming and sensor disruption (TARGETED, HACKED, JAMMED), and for awareness tests. The channeling TN for hacking, tech abilities and studied arcane powers. (Section 1.2)' from dual union all
       select 'WILL', 'Attribute (WIL): mental strength. The TN for tests to resist fear, suppression and morale effects. The channeling TN for psychic powers, divine litanies and force-of-will abilities. (Section 1.2)' from dual union all
       select 'CASUALTY', 'A model removed from play. A DOWNED model becomes a CASUALTY when it takes any damage, or at the end of the round if it is still DOWNED. An enemy model at 0 wounds becomes a CASUALTY at once: enemy models are never DOWNED. (Section 6.5, 13.1)' from dual union all
       select 'READY', 'Token: the model has not activated this round. Every model gets one at the start of each round. Remove it when the model activates or reacts. (Section 0)' from dual union all
       select 'SPENT', 'Token: the model reacted before it activated, without an OVERWATCH token. It loses 1 AP in its activation this round. (Section 7.2)' from dual) s
   on (t.code = s.code)
 when not matched then insert (code, term_type, value_kind, definition, status)
      values (s.code, 'CONCEPT', 'NONE', s.def, 'ACTIVE');

insert into vw_term_alias (alias_text, term_id, alias_kind)
select a.alias_text, t.term_id, 'ABBREV'
  from (select 'SPD' alias_text, 'SPEED' code from dual union all
        select 'SIG', 'SIGNATURE' from dual union all
        select 'BOD', 'BODY' from dual union all
        select 'MND', 'MIND' from dual union all
        select 'WIL', 'WILL' from dual) a
  join vw_term t on t.code = a.code
 where not exists (select 1 from vw_term_alias x where x.alias_text = a.alias_text);

-- 2. Keyword definitions (only where empty) ---------------------------------------
merge into vw_term t
using (select 'HORDE' code, 'Enemy keyword for rank-and-file units. A HORDE model cannot take the OVERWATCH action unless it has WATCHER. It reacts only against a STRIKE (free) or by spending an OVERWATCH token. Like every enemy model, it is never DOWNED: at 0 wounds it is a CASUALTY. (Section 13.1)' def from dual union all
       select 'SWARM', 'Faction keyword of the Unrelenting Swarm. SWARM units with the same profile activate together as one group, and resolve their actions at the same time. (Section 13.2)' from dual union all
       select 'COMMAND', 'Two uses, to be split later. (1) The COMMAND action (1 AP; Command and Movement tags): change which aura is active, or issue orders (Section 3.2, 12). (2) A unit keyword for leader units; as a keyword it has no rules of its own yet.' from dual union all
       select 'ARMOR', 'Unit keyword: heavily armored models. No rules of its own. Weapons with ANTI-ARMOR roll 6 dice instead of 4 against it (ANTI-(X)).' from dual union all
       select 'BEAST', 'Unit keyword: animal-like creatures. No rules of its own. Weapons with ANTI-BEAST roll 6 dice instead of 4 against it (ANTI-(X)).' from dual union all
       select 'INFANTRY', 'Unit keyword: models on foot. No rules of its own. Weapons with ANTI-INFANTRY roll 6 dice instead of 4 against it (ANTI-(X)).' from dual union all
       select 'MONSTER', 'Unit keyword: large creatures. No rules of its own. Weapons with ANTI-MONSTER roll 6 dice instead of 4 against it (ANTI-(X)).' from dual union all
       select 'APEX', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'ARTILLERY', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'DEVOURER', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'DIGGER', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'FLOATER', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'GRUNT', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'GUARDIAN', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'HYBRID', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'LEAPER', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'MINELAYER', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'PSIONIC', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'TITAN', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual union all
       select 'WARRIOR', 'Unit keyword (category). No rules of its own yet; other rules may refer to it.' from dual) s
   on (t.code = s.code)
 when matched then update set t.definition = s.def
  where t.definition is null or length(trim(t.definition)) < 5;

-- 3. Section 1.1: the ARM stat, not the ARMOR keyword --------------------------------
update vw_book_section
   set body_md = replace(body_md, '| ARMOR (ARM) |', '| ARM (armor) |')
 where slug = 'combat-stats' and instr(body_md, '| ARMOR (ARM) |') > 0;

commit;

-- Check
select 'new terms' what, count(*) n from vw_term
 where code in ('ARM','SPEED','SIGNATURE','BODY','MIND','WILL','CASUALTY','READY','SPENT')
union all
select 'abbreviations', count(*) from vw_term_alias where alias_text in ('SPD','SIG','BOD','MND','WIL')
union all
select 'empty definitions left', count(*) from vw_term
 where status = 'ACTIVE' and (definition is null or length(trim(definition)) < 5)
union all
select 'section 1.1 uses ARM (armor)', count(*) from vw_book_section
 where slug = 'combat-stats' and instr(body_md, '| ARM (armor) |') > 0;
