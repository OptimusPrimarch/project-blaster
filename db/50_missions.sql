-- Section 15, Missions: mission rules and 3 example missions for PvE playtests (docs/decisions.md, 2026-12-24).
-- Run after 49_missing_values.sql. Adds only sections whose slug is missing, so edits made in the app are kept. Safe to re-run.
-- To change a mission, edit it in the app (Rulebook > Edit).
-- To remove all of them: delete from vw_book_section where slug like 'mission-%'; delete from vw_book_section where slug = 'missions';
--   and take "({{sec:missions}})" back out of the 'game-setup' section.
set define off

insert into vw_book_section (parent_id, seq, num, slug, title, body_md, status)
select null, 155, '15', 'missions', 'Missions', to_clob(q'~A mission sets the number of rounds, the deployment, the objectives, and how the players win. Choose a mission, or roll 1d10:

| 1d10 | Mission | The players must | Rounds |
|---|---|---|---|
| 1–4 | Hold the Beacon ({{sec:mission-hold-the-beacon}}) | Defend the center of the table | 5 |
| 5–7 | Burn the Nests ({{sec:mission-burn-the-nests}}) | Destroy 3 nests | 6 |
| 8–10 | Recover the Core ({{sec:mission-recover-the-core}}) | Open a vault and carry the core out | 6 |

> **Playtest note:** These are example missions for PvE. They are new and untested. Their numbers can change after playtests.~'), 'PUBLISHED'
  from dual where not exists (select 1 from vw_book_section where slug = 'missions');

insert into vw_book_section (parent_id, seq, num, slug, title, body_md, status)
select (select section_id from vw_book_section where slug = 'missions'), 10, '15.1', 'mission-rules', 'Mission Rules', to_clob(q'~These rules apply to every mission in this chapter. If a mission has a different rule, use the mission's rule.

**ONE TEAM.** The players win or lose together. Each player brings 2 or 3 Knights.

**SETUP.** Use these steps instead of {{sec:deployment}}.

1. Set up the table ({{sec:table-setup}}).
2. Place the mission's markers.
3. Set up the Knights.
4. Generate the Horde on the app's Spawn page. The budget is 4 Threat Cost for each Knight.
5. Set up the enemy groups.

**ENEMY GROUPS.** A group is all the enemy models with the same profile that spawn together. Set up each model within 2" of another model in its group. Set up every enemy model more than 8" from every Knight. If there is no such position, set up the model as far from the Knights as possible.

**REINFORCEMENTS.** The reinforcement limit is 2 Threat Cost for each Knight that started the game. Do these steps at the start of each round, from round 2:

1. Add the Threat Cost of all enemy models on the table.
2. If the total is below the limit, spawn new groups to fill the difference. In the app, open Spawn from the game and set the budget to the limit.
3. Set up the new groups where the mission says. They can activate in this round.

**RANDOM TABLE EDGE.** Roll a d10 at the center of the table and use it as a pointer. Use the table edge that it points at.

**MARKERS.** Each marker is 40mm across. A marker does not block movement or LoS. Models cannot attack it.

**LOSING.** The players lose at once if every Knight is DOWNED or a CASUALTY. Each mission also lists how the players win. If the last round ends and they have not won, they lose.

> **Playtest note:** If a mission is too hard, change the reinforcement limit to 1 Threat Cost for each Knight. If it is too easy, change it to 3.~'), 'PUBLISHED'
  from dual where not exists (select 1 from vw_book_section where slug = 'mission-rules');

insert into vw_book_section (parent_id, seq, num, slug, title, body_md, status)
select (select section_id from vw_book_section where slug = 'missions'), 20, '15.2', 'mission-hold-the-beacon', 'Hold the Beacon', to_clob(q'~*A beacon guides the last evacuation ships through the dark. The Swarm comes to put it out.*

**ROUNDS.** 5.

**MARKERS.** Place the beacon at the center of the table. Put a die next to it to track its charge. The beacon starts with 3 charge.

**KNIGHTS.** Set up every Knight within 6" of the beacon.

**ENEMIES.** Roll for a random table edge for each group ({{sec:mission-rules}}). Set up the group within 3" of that edge. Do the same for reinforcements.

**ENEMY BEHAVIOR.** If an enemy unit cannot attack a Knight in its activation, it moves toward the beacon.

**THE BEACON.** At the end of each round, count the Knights and the enemy models within 3" of the beacon. Do not count DOWNED Knights. If there are more enemy models than Knights, the beacon loses 1 charge.

**WINNING.** The players win if the beacon has at least 1 charge at the end of round 5. They lose at once if it has 0 charge.~'), 'PUBLISHED'
  from dual where not exists (select 1 from vw_book_section where slug = 'mission-hold-the-beacon');

insert into vw_book_section (parent_id, seq, num, slug, title, body_md, status)
select (select section_id from vw_book_section where slug = 'missions'), 30, '15.3', 'mission-burn-the-nests', 'Burn the Nests', to_clob(q'~*Three nests feed the Swarm in this sector. Burn them all before the next brood wakes.*

**ROUNDS.** 6.

**MARKERS.** The players choose a short table edge as their edge. On a square table, choose any edge. Then place 3 nests:

- 1 nest at the center of the table.
- 1 nest in each of the 2 corners opposite the players' edge, 8" from both table edges.

**KNIGHTS.** Set up every Knight within 6" of the players' edge.

**ENEMIES.** Divide the groups between the nests as equally as possible. Set up each group within 6" of its nest.

**REINFORCEMENTS.** Set up each new group within 6" of the nest that is nearest to a Knight. If the group cannot be more than 8" from every Knight there, use the next nearest nest.

**DESTROYING A NEST.** A Knight can take the INTERACT action to destroy a nest. The Knight makes a MIND test that needs 2 successes. If the test passes, remove the nest. If it fails, any Knight can try again with a new INTERACT action.

**WINNING.** The players win at once when they remove the last nest.~'), 'PUBLISHED'
  from dual where not exists (select 1 from vw_book_section where slug = 'mission-burn-the-nests');

insert into vw_book_section (parent_id, seq, num, slug, title, body_md, status)
select (select section_id from vw_book_section where slug = 'missions'), 40, '15.4', 'mission-recover-the-core', 'Recover the Core', to_clob(q'~*The outpost is lost, but its data core is still in the vault. Get it out.*

**ROUNDS.** 6.

**MARKERS.** The players choose a short table edge as their edge. On a square table, choose any edge. The area within 6" of that edge is the extraction zone. Place the vault 8" from the center of the opposite edge.

**KNIGHTS.** Set up every Knight in the extraction zone.

**ENEMIES.** Set up each group within 12" of the vault.

**REINFORCEMENTS.** Until a Knight picks up the core, set up each new group within 3" of the edge opposite the players' edge. After that, roll for a random table edge for each new group ({{sec:mission-rules}}). Set up the group within 3" of that edge.

**OPENING THE VAULT.** A Knight can take the INTERACT action to work on the vault. The Knight makes a skill test with TN 5. Add its successes to a total that all Knights share. When the total is 5 or more, the vault opens. Replace the vault with the core.

**CARRYING THE CORE.** A Knight can take the INTERACT action to pick up the core, or to take it from another Knight. No test is needed. The Knight that carries the core has 2" less SPEED. If that Knight becomes DOWNED or a CASUALTY, place the core where the Knight is. Enemy models cannot pick up the core.

**ENEMY BEHAVIOR.** If an enemy unit can attack the Knight that carries the core, it attacks that Knight first.

**WINNING.** The players win at once when the Knight that carries the core ends its activation in the extraction zone.~'), 'PUBLISHED'
  from dual where not exists (select 1 from vw_book_section where slug = 'mission-recover-the-core');

-- Section 0 points at the missions.
update vw_book_section
   set body_md = replace(body_md, 'A game lasts the number of rounds that the mission sets.',
                                  'A game lasts the number of rounds that the mission sets ({{sec:missions}}).')
 where slug = 'game-setup'
   and instr(body_md, 'A game lasts the number of rounds that the mission sets.') > 0;

commit;

select num, title, status, dbms_lob.getlength(body_md) len from vw_book_section where slug = 'missions' or slug like 'mission-%' order by num;
select 'Section 0 link' what, case when instr(body_md, '{{sec:missions}}') > 0 then 'OK' else 'NOT CHANGED' end result from vw_book_section where slug = 'game-setup';
