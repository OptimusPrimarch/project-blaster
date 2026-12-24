-- Conditions table (Section 10): "allied" is now "friendly" (docs/rules-writing-standard.md, fixed terms).
update vw_condition
   set removed_by = 'First Aid (INTERACT by a friendly model). Otherwise it becomes a CASUALTY at the end of the round.'
 where removed_by = 'First aid (INTERACT by an allied model). Otherwise it becomes a casualty at the end of the round.';
commit;
