-- Quick Reference: simplified rules for the table (docs/decisions.md, 2026-12-25). Shown on page 92 and as the last rulebook chapter.
-- Run after 53. Each card is a child section of 'quick-reference'; the full rules in Sections 0 to 15 win if a card disagrees.
-- Safe to re-run: it adds cards whose slug is missing, and rewrites the 8 old one-line cards only while they still have their old text,
-- so edits made in the app are kept. To change a card, edit it in the app.
set define off

declare
  l_chapter number;

  procedure card (p_seq number, p_slug varchar2, p_title varchar2, p_body varchar2, p_old varchar2 default null) is
    l_n number;
  begin
    select count(*) into l_n from vw_book_section where slug = p_slug;
    if l_n = 0 then
      insert into vw_book_section (parent_id, seq, slug, title, body_md, status)
      values (l_chapter, p_seq, p_slug, p_title, p_body, 'PUBLISHED');
    elsif p_old is not null then
      update vw_book_section set seq = p_seq, title = p_title, body_md = p_body
       where slug = p_slug and dbms_lob.instr(body_md, p_old) = 1;
    end if;
  end card;
begin
  select section_id into l_chapter from vw_book_section where slug = 'quick-reference';

  update vw_book_section
     set body_md = q'~Short versions of the rules that come up most often. If a card and the full rule disagree, use the full rule.~'
   where section_id = l_chapter and body_md is null;

  card(10, 'qr-round', 'The Round', q'~1. Give each model a READY token. Roll for any smoke on the table.
2. In a mission, add reinforcements from round 2 ({{sec:mission-rules}}).
3. The player with fewer models chooses to go first or second.
4. The sides alternate. Each side activates 1 model at a time.
5. When one side has no activations left, the other side makes the rest of its activations.
6. At the end of the round, every DOWNED model becomes a CASUALTY.

The Horde activates its highest Threat Cost first. SWARM units with the same profile activate together.

*Full rules: {{sec:game-setup}} and {{sec:horde-activations}}.*~');

  card(20, 'qr-activation', 'An Activation', q'~1. Remove the model's READY token and any unused OVERWATCH tokens.
2. Make its tests: BURNED (BODY), then TARGETED (MIND).
3. Spend AP on actions, in any order. A Knight has 3 AP. Most enemies have 2 AP.
4. Remove 1 PINNED, 1 STUNNED and 1 BLIND token.

- A model with a SPENT token has 1 less AP. It reacted before it activated.
- Unused AP is lost.

*Full rules: {{sec:action-points}} and {{sec:conditions}}.*~');

  card(30, 'qr-actions', 'Actions', q'~Each action costs 1 AP.

| Action | What the model does |
|---|---|
| ADVANCE | Moves up to its SPEED. |
| SHOOT | Makes a ranged attack. |
| STRIKE | Makes a melee attack. |
| Hunker (HUNKER) | Removes all of its BURNED tokens, moves up to half its SPEED, and becomes HUNKERED. |
| OVERWATCH | Gets 2 tokens (a Knight) or 1 token (other models). Each token pays for 1 reaction. |
| DODGE | Makes a BODY test. Moves up to 1" for each success. |
| INTERACT | Gives First Aid, uses an objective or picks up an item within 1". The model cannot be within 1" of an enemy, unless that enemy is the target. |
| BRACE | Can attack with HEAVY weapons until it moves. Not needed with STRONG. |
| CHANNEL | Uses a power. |
| COMMAND | Issues an order or changes its active aura. |

Every Knight has HUNKER. A Knight cannot take REPOSITION or become PRONE.

*Full rules: {{sec:core-actions}}.*~');

  card(40, 'qr-dice', 'Dice', q'~Roll 4d10 against the target number (TN).

| Each die | Result |
|---|---|
| Less than the TN | 1 success |
| Equal to the TN | 2 successes (a critical) |
| More than the TN | Fails |

A test passes with 1 success, unless the rule asks for more.

| Roll | TN |
|---|---|
| Attack | The target's SIGNATURE |
| Attack with a LOBBED weapon | The attacker's BODY |
| Test | The model's own BODY, MIND or WILL, or the TN that the mission gives |
| Channel | The channeler's WILL or MIND |

- **ADVANTAGE 1:** roll 1 extra die, then remove the worst die.
- **DISADVANTAGE 1:** roll 1 extra die, then remove the best die.
- They cancel one for one.

*Full rules: {{sec:dice-resolution}}.*~');

  card(50, 'attack-sequence', 'Attack', q'~1. Choose a target in the front arc and in range.
    - Ranged: the attacker needs LoS. The target cannot have SHROUD, or be within 1" of a model that is friendly to the attacker.
    - Melee: the target must be within 1", or X" with REACH X.
2. Check for reactions.
3. Roll 4d10 against the target's SIGNATURE.
4. Count the hits. A die equal to the TN is 2 hits.
5. Subtract the target's ARM from the hits. PEN lowers ARM first.
6. Each hit that is left is 1 wound. If there is at least 1, add the weapon's BRUTAL wounds.

| Situation | Change |
|---|---|
| Target in cover (ranged attacks only) | +1 ARM |
| Target is HUNKERED | +1 ARM |
| Attack from the target's rear arc | +1 PEN |
| Target is TARGETED | ADVANTAGE 1 |

*Full rules: {{sec:attacks}}.*~', 'Declare the target (front arc');

  card(60, 'reaction-contest', 'Reactions', q'~**Against a STRIKE:** the target can STRIKE or DODGE. This is free.

**Against other enemy actions:** a model can SHOOT, STRIKE or DODGE if it sees the action in its front arc, or if it is the target of a SHOOT action. Pay for it:

1. If the model has an OVERWATCH token, remove 1.
2. If not, replace its READY token with a SPENT token. It loses 1 AP in its activation.
3. If it has neither, it cannot react.

HORDE models react only to a STRIKE, or with an OVERWATCH token.

**The contest:** both models roll at the same time.

- More successes wins. On a tie, the highest successful die wins. If that is also equal, the activating model wins.
- The winner's action resolves first. Then the other action resolves, if it still can.
- A DODGE that wins moves before the attack resolves. A DODGE that loses moves after it, if the model survives.

*Full rules: {{sec:reactions}}.*~', 'Both roll');

  card(70, 'qr-move-cover', 'Movement, LoS and Cover', q'~- **Difficult terrain and climbing:** each inch costs 2" of movement.
- **Models:** a model cannot move through other models, unless it is a FLYER.
- **Facing:** a model can change its facing at the end of a move.
- **LoS:** a straight line must join the two models. Terrain and all other models block it.
- **Cover:** a model is in cover if it is within 1" of terrain that obstructs the attacker's view of it. Cover gives +1 ARM against ranged attacks.

*Full rules: {{sec:terrain-space}}.*~');

  card(80, 'rear-arc-reaction', 'Front and Rear Arc', q'~- The front arc is the 180° in front of the model. The rear arc is the 180° behind it.
- A model sees, attacks and reacts only in its front arc.
- An attack from the target's rear arc has +1 PEN.

**Reacting to an enemy in the rear arc:** the enemy must be within 8" and must not have SHROUD. The model can pivot to face it for free. Then it reacts with DISADVANTAGE 1. It keeps the new facing.

*Full rules: {{sec:facing}}.*~', 'Triggering model within 8"');

  card(90, 'qr-conditions', 'Common Conditions', q'~| Condition | Effect | How it ends |
|---|---|---|
| BURNED | When the model activates, it makes a BODY test. If it fails, it takes 1 wound for each token. ARM does not help. | Remove 1 token after the test. Hunkering or REPOSITION removes all of them. |
| PINNED | No Movement actions: ADVANCE, hunker, DODGE, INTERACT, COMMAND, REPOSITION. | Remove 1 token at the end of its activation. |
| STUNNED | No Attack or Channel actions during its activation. | Remove 1 token at the end of its activation. |
| BLIND | No ranged attacks. | Remove 1 token at the end of its activation. |
| TARGETED | Attacks against it have ADVANTAGE 1. It cannot have SHROUD. | Pass a MIND test when it activates. |
| HUNKERED | +1 ARM. | Taking any other action. A reaction ends it only if the model moves. |

*Full rules: {{sec:conditions}}.*~');

  card(100, 'downed', 'Downed and First Aid', q'~- A Knight at 0 wounds is DOWNED. It cannot activate or react.
- Any damage to a DOWNED model makes it a CASUALTY.
- **First Aid:** a friendly model within 1" takes the INTERACT action. No test is needed. The Knight returns to 1 wound.
- **HEALING:** restores 1 wound for each success, minimum 1.
- At the end of the round, every model that is still DOWNED becomes a CASUALTY.
- Enemy models are never DOWNED. At 0 wounds they are a CASUALTY.

*Full rules: {{sec:downed-casualties}}.*~', '0 wounds = DOWNED');

  card(110, 'scatter-sequence', 'Blast and Scatter', q'~1. Place an impact marker on the target model or point.
2. Roll 4d10 against the weapon's SCATTER value. For a LOBBED weapon, use the attacker's BODY.
3. Move the marker 1" for each failed die, all in one random direction. SCATTER TWICE moves it 2" for each.
4. Every model in the blast takes the weapon's BLAST hits. Subtract ARM as for any attack.

If no die fails, the marker does not move.

*Full rules: {{sec:blast-scatter}}.*~', 'Roll 4d10 against SCATTER X');

  card(120, 'channel-sequence', 'Channeling', q'~1. Spend 1 AP and choose a power.
2. Roll 4d10 against WILL or MIND, as the power says.
3. The power works if the successes equal or exceed its STRAIN.

- **0 successes:** the power fails. The channeler takes 1 wound that ignores ARM, and gains STUNNED.
- **Contest:** an enemy that is the target of the power can contest it for free. If it wins, the power fails.
- **SUSTAIN:** spend 1 AP in each activation to keep the power active. No roll is needed.

*Full rules: {{sec:channeling}}.*~', 'Choose a power');

  card(130, 'stealth-check', 'Shroud', q'~Only models with STEALTH can have SHROUD. They deploy with it.

- A model with SHROUD cannot be the target of a ranged attack.
- Enemies cannot react to it, unless its own action breaks SHROUD.
- It has +1 ARM against BLAST.

**It loses SHROUD** when it fires a weapon without SILENT, or becomes TARGETED.

**It regains SHROUD** when it ends an action in cover and out of every enemy's melee range.

*Full rules: {{sec:stealth-extended-rules}}.*~', 'STEALTH models only');

  card(140, 'smoke-persistence', 'Smoke', q'~- No model can draw LoS into, out of or through smoke.
- A model inside smoke has DISADVANTAGE 1 on Attack and Interact actions.
- A TARGETED model can still be attacked through smoke.

**At the start of each round,** roll 1d10 for each smoke template. SMOKE 7 starts with a TN of 7.

- Equal to or less than the TN: the smoke stays, and its TN drops by 1.
- More than the TN: remove the smoke.

*Full rules: {{sec:smoke}}.*~', 'Start of each round');

  card(150, 'qr-horde', 'The Horde', q'~- Each enemy takes the action that is worst for the players.
- **Melee enemies** take the shortest path to the Knights.
- **Ranged enemies** move to get a Knight in range, and stay in cover where they can.
- Enemies avoid hazards, but they do not avoid mines.
- HORDE models react only to a STRIKE, or with an OVERWATCH token.

*Full rules: {{sec:horde-rules}}.*~');

  card(160, 'qr-keywords', 'Common Weapon Keywords', q'~{{terms:ACCURATE (X)|ANTI-(X)|BLAST (X)|BRUTAL (X)|BURN (X)|CLEAVE (X)|HEAVY|PEN (X)|PINNING (X)|STUN (X)|SWEEP (X)}}

*All keywords: {{sec:keyword-reference}}.*~');

  -- Its text is now part of the Channeling card.
  update vw_book_section set status = 'RETIRED'
   where slug = 'maintain' and dbms_lob.instr(body_md, 'Spend 1 AP in each activation') = 1;

  commit;
end;
/
