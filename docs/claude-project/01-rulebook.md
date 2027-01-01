# Voidwatch rulebook

_Exported from the live Voidwatch TacNET database on 2027-01-01. Every published section, in order, with the live tables filled in. The app is the source of truth: if this file and the app disagree, the app wins._

## Contents

- 0 Game Setup
  - 0.1 Table Setup
  - 0.2 Deployment
- 1 Model Profiles
  - 1.1 Combat Stats
  - 1.2 Attributes
  - 1.3 Baseline Profiles
  - 1.4 Stat Scale Reference
- 2 Dice & Resolution
  - 2.1 The Standard Roll
  - 2.2 Setting the TN
  - 2.3 Advantage & Disadvantage Dice
  - 2.4 Critical Hits
  - 2.5 Skill Tests
- 3 Actions & Action Points
  - 3.1 Action Points
  - 3.2 Action Tags
  - 3.3 Core Actions
    - Advance (1 AP) [Movement]
    - Brace (1 AP) [Preparatory]
    - Channel (1 AP) [Channel]
    - Command (1 AP) [Command, Movement]
    - Dodge (1 AP) [Movement, Reaction]
    - Interact (1 AP) [Interact, Movement]
    - Overwatch (1 AP) [Preparatory]
    - Reposition (1 AP) [Movement]
    - Shoot (1 AP) [Attack, Reaction]
    - Strike (1 AP) [Attack, Reaction]
- 4 Terrain & Space
  - 4.0 Model Volume
  - 4.1 Line of Sight
  - 4.2 Cover
  - 4.3 Difficult Terrain
  - 4.4 Climbing
  - 4.5 Smoke
- 5 Facing
  - 5.1 Determining Facing
  - 5.2 Front Arc Rules
  - 5.3 Rear Arc Rules
- 6 Attacks
  - 6.1 Attack Resolution Sequence
  - 6.2 Ranged Attacks
  - 6.3 Melee Attacks
  - 6.4 Applying Damage
  - 6.5 Downed & Casualties
- 7 Reactions
  - 7.1 When to React
  - 7.2 Who Can React
  - 7.3 Reaction Types
    - Shoot
    - Strike
    - Resolving Dodge vs Shoot
    - Resolving Dodge vs Strike
  - 7.4 Resolving Contests
- 8 Weapon Keywords & Range
  - 8.1 Range
  - 8.2 Keyword Reference
- 9 Blast & Scatter
  - 9.1 Scatter Resolution
  - 9.2 Blast Damage
- 10 Conditions
  - 10.1 Shroud
- 11 Channeling
  - 11.1 Channel Action
  - 11.2 Strain
  - 11.3 Perilous Acts
  - 11.4 Contested Channels
  - 11.5 Sustaining Powers
  - 11.6 Channeling Attributes
  - 11.7 Universal Power
- 12 Auras
  - 12.1 Aura Rules
  - 12.2 Directives
- 13 Horde Rules
  - 13.1 Horde Profile
  - 13.2 Horde Activations
  - 13.3 Horde Behavior
- 14 Token Reference
- 15 Missions
  - 15.1 Mission Rules
  - 15.2 Hold the Beacon
  - 15.3 Burn the Nests
  - 15.4 Recover the Core
- Appendix A: Void Knight Armor Tiers
- Quick Reference
  - The Round
  - An Activation
  - Actions
  - Dice
  - Attack
  - Reactions
  - Movement, LoS and Cover
  - Front and Rear Arc
  - Common Conditions
  - Downed and First Aid
  - Blast and Scatter
  - Channeling
  - Shroud
  - Smoke
  - The Horde
  - Common Weapon Keywords

## 0 Game Setup

A game lasts the number of rounds that the mission sets (Section 15). A round ends when every model has activated and all actions are resolved.

**READY TOKENS.** At the start of each round, give each model a READY token. The token shows that the model has not activated this round. Remove the READY token when the model activates or reacts. A model that reacts while READY gets a SPENT token (Section 7.2).

**ACTIVATION ORDER.** The player with fewer models chooses to go first or second. The first player activates one model and spends its AP on actions. Then the second player activates one model. The players alternate until every model has activated.

**UNEVEN ACTIVATIONS (PvE).** When one side has no activations left in a round, the other side makes its remaining activations one after another. No one gets free tokens.

**UNEVEN ACTIVATIONS (PvP).** If one player has fewer activations than the other in a round, that player gets 1 free OVERWATCH token for each activation they are short. When one of their models ends its activation, they can give it any of these tokens. This costs no AP, and is allowed even if the model took the OVERWATCH action.

**ROUNDING.** If a rule tells you to round a value, always round down.

**1d5.** Roll 1d10, halve the result and round up, for a result of 1 to 5. This is the only exception to rounding down.

### 0.1 Table Setup

Set up a 3' × 3' or 4' × 4' table with dense terrain. Include terrain that models can climb. Include open, exposed spaces and tight, closed-in spaces. Variety matters more than looks.

**30" × 44" GAMES.** Two skirmish-size mats side by side make a 30" × 44" table. This size combines the strengths of the two formats below.

**3' × 3' GAMES.** The smaller table favors melee forces. Games are usually faster and more chaotic.

**4' × 4' GAMES.** The standard table gives ranged forces room to excel. Games usually have more tactical positioning and more standoffs.

### 0.2 Deployment

The leaders of the two forces make a WILL contest (Section 7.4). The winner chooses one: the deployment order or the deployment zone. In the example below, Player A won the contest and chose the deployment order.

**DEPLOYMENT ORDER.** Player A sets up half their models (round down) in their deployment zone. Then Player B sets up half their models (round down). Then Player A sets up the rest of their models, and Player B does the same.

**DEPLOYMENT ZONE.** Player B chooses a deployment zone. Player A uses the opposite zone.

If the mission has its own deployment rules, use them instead.

## 1 Model Profiles

Each model has a profile. The profile lists the model's stats.

### 1.1 Combat Stats

**SIGNATURE** is the only stat where a lower value is better. For every other stat, a higher value is better.

| Stat | Definition |
|---|---|
| SPEED (SPD) | The maximum distance in inches that the model can move in one Movement action. |
| SIGNATURE (SIG) | The target number (TN) for attacks against this model. A lower SIG makes the model harder to hit: a model with SIG 3 is far harder to hit than a model with SIG 7. |
| ARM (armor) | Damage reduction. Subtract ARM from the hits before you apply wounds. Grunts have ARM 0–1, elites have 2, and armored troops have 3. |
| WOUNDS (W) | The number of wounds the model can take. At 0 wounds, the model is DOWNED (Section 6.5). Most infantry have 1–2, elites have 3–5, and heavily armored elites can have more. |
| ACTION POINTS (AP) | The AP that the model can spend on actions in each activation (Section 3.1). Most models have 2. Knights and elite enemies have 3. |

### 1.2 Attributes

A model uses an attribute when it resists an effect, endures a condition, takes a non-combat action, or channels a power. The attribute is the TN for that test. A higher attribute is better, because it makes the test easier to pass.

| Attribute | Used for |
|---|---|
| BODY | Physical toughness. Use it to remove BURNED tokens, to resist harsh environments, and for feats of strength. It is also the scatter TN for LOBBED weapons (Section 9.1). |
| MIND | Mental and electronic skill. Use it to resist hacking, jamming and sensor disruption, and for awareness tests. It is the channeling TN for hacking, tech abilities and studied arcane powers. |
| WILL | Mental strength. Use it to resist fear, suppression and morale effects. It is the channeling TN for psychic powers, Creeds and force-of-will abilities. |

### 1.3 Baseline Profiles

These baselines set the scale for every stat. All profiles are built relative to them.

**Average human.** SPD 5" | SIG 5 | ARM 0 | W 1 | BODY 4 | MIND 4 | WILL 4. Competent but unremarkable. Expect it to fall quickly under focused fire.

### 1.4 Stat Scale Reference

| Value | SIGNATURE (lower is better) | Attributes (higher is better) |
|---|---|---|
| 1–2 | Legendary. Almost impossible to target. | Negligible. Fails almost every test. |
| 3 | Elite. Hardened veterans and power-armored troops. | Poor. Unreliable under pressure. |
| 4 | Skilled. Trained operatives. | Average. Functional but inconsistent. |
| 5–6 | Average. A baseline human. | Above average. A trained human. |
| 7–8 | Exposed. Large or slow targets. | Strong. Trained elites and augmented troops. |
| 9 | Hit almost every time. Immobile or massive. | Exceptional. Legendary willpower or genius intellect. |

## 2 Dice & Resolution

Every roll in the game uses one system. Attacks, tests and Channel rolls all work the same way.

### 2.1 The Standard Roll

- Roll 4d10.
- The situation sets the target number (TN). See Section 2.2.
- Each die that rolls less than the TN scores 1 success.
- Each die that rolls equal to the TN is a critical. It scores 2 successes (Section 2.4).

A success on an attack roll is called a **HIT**.

A test **passes** if it scores at least 1 success, unless the rule asks for more.

### 2.2 Setting the TN

| Roll | The TN is |
|---|---|
| Attack roll | The target's SIGNATURE, unless the weapon says otherwise. |
| Skill test | The difficulty of the action, set by the mission or the rule. |
| Attribute test | The tested model's BODY, MIND or WILL. |
| Channel roll | The channeler's WILL or MIND, as the power says. |

> **Playtest note:** Skill tests and attribute tests may merge into one kind of test later.

The attacker's own stats do not set the TN for a standard attack. Traits, weapon keywords and special rules can give ADVANTAGE, rerolls or TN changes. Some rolls use the acting model's own attribute as the TN instead, for example LOBBED weapons and Channel rolls.

### 2.3 Advantage & Disadvantage Dice

Some rules give extra dice on a roll. These are ADVANTAGE dice.

1. Add the ADVANTAGE dice to the standard 4, and roll all the dice together.
2. Remove a number of dice equal to the ADVANTAGE: failed dice first, then single successes, then criticals.
3. Count successes on the dice that remain.

DISADVANTAGE works the other way: roll the extra dice, then remove criticals first, then single successes, then failed dice. ADVANTAGE and DISADVANTAGE change the odds, but they never change the maximum number of successes.

ADVANTAGE and DISADVANTAGE on the same roll cancel one for one. For example, ADVANTAGE 2 and DISADVANTAGE 1 give ADVANTAGE 1.

**Example:** A model with ADVANTAGE 1 rolls 5d10. It removes the worst die, then counts successes on the other 4 dice.

### 2.4 Critical Hits

A die that rolls exactly the TN is a **critical**. A critical scores 2 successes instead of 1. On an attack roll, a critical is a critical hit.

### 2.5 Skill Tests

A model makes a skill test when it tries a non-combat action that needs a roll, such as hacking an objective, breaching a door or giving aid.

- Roll 4d10 against the action's TN.
- If the model scores the required number of successes (1, unless the action says otherwise), the action succeeds as described.
- If it does not, the action fails. Some actions describe a partial success.
- A skill test has no damage step.

*Check* and *save* mean the same as *test*. These rules use *test*.

## 3 Actions & Action Points

Almost every action costs 1 or more action points (AP). To take an action, announce which action the model takes. Then follow the steps for that action.

### 3.1 Action Points

Each model has an AP value on its profile. When the model activates, it can spend its AP on actions in any order. Unused AP is lost when the activation ends.

### 3.2 Action Tags

Every action has one or more tags. Conditions and special rules use tags to limit or change types of action. For example, "a Movement action" means any action with the Movement tag.

| Tag | Actions |
|---|---|
| Movement | ADVANCE, COMMAND, DODGE, INTERACT, REPOSITION |
| Attack | SHOOT, STRIKE |
| Preparatory | BRACE, OVERWATCH |
| Interact | INTERACT: First Aid, Hack, Operate, Pick Up |
| Channel | CHANNEL: manifest a power or SUSTAIN one |
| Command | COMMAND: issue a Directive, swap auras |
| Reaction | DODGE, SHOOT, STRIKE |

### 3.3 Core Actions



#### Advance (1 AP) [Movement]

The model moves up to its SPEED in inches. Each inch of difficult terrain costs 2" of movement (Section 4.3). The model cannot move through other models or impassable terrain unless it is a FLYER.

#### Brace (1 AP) [Preparatory]

Until it moves, this model can attack with HEAVY weapons even if it does not have STRONG.

#### Channel (1 AP) [Channel]

The model manifests a power from its profile. Roll 4d10 against the attribute that the power names (WILL or MIND). The power takes effect if the successes equal or exceed its STRAIN. See Section 11: Channeling.

#### Command (1 AP) [Command, Movement]

The model issues a Directive (Section 12.2) or swaps its active aura (Section 12.1).

#### Dodge (1 AP) [Movement, Reaction]

The model makes a BODY test and moves up to 1" for each success. As a reaction to an attack, DODGE is a contest, except against a BLAST attack (Section 7.3).

#### Interact (1 AP) [Interact, Movement]

INTERACT covers many actions, such as First Aid, hacking, operating objectives and picking up items. The model must:

- be within 1" of its target,
- not be within 1" of an enemy model, unless that enemy is the target, and
- be able to take Movement actions.

#### Overwatch (1 AP) [Preparatory]

Place OVERWATCH tokens next to this model: 2 for a Knight, 1 for any other model. Some rules change this number. For example, Order of the Vigilant gives a Knight 3. A HORDE model can take this action only if it has WATCHER (Section 13.1).

Spend 1 OVERWATCH token to make 1 reaction (Section 7). A model can hold more than one token. Remove any unused OVERWATCH tokens at the start of the model's next activation.

#### Reposition (1 AP) [Movement]

The model changes its stance to standing or PRONE. Then it moves up to half its SPEED in inches, using the ADVANCE rules. A model with UPRIGHT cannot become PRONE.

#### Shoot (1 AP) [Attack, Reaction]

The model makes a ranged attack against a visible target in range. See Section 6: Attacks.

#### Strike (1 AP) [Attack, Reaction]

The model makes a melee attack against an enemy in its melee range (Section 6.3). See Section 6: Attacks.

## 4 Terrain & Space



### 4.0 Model Volume

Every model takes up a fixed volume in space, whatever its pose. The volume has the shape of the model's base and rises straight up to the model's volume height. Use volumes, not sculpts, for every rule that measures distance or checks LoS.

| Base | Volume height |
|---|---|
| 25mm | 30mm |
| 28.5mm | 40mm |
| 32mm | 45mm |
| 40mm | 50mm |
| 50mm | 60mm |
| 60mm or larger, and oval bases | Agree with your opponent before the game. |

> **Playtest note:** These heights are a starting point for GW-sized models. If a model clearly does not fit its base's height, agree its height with your opponent before the game.

### 4.1 Line of Sight

A model has line of sight (LoS) to a target if a straight line can join any part of its volume to any part of the target's volume, without passing through terrain or another model's volume.

- Models block LoS, friendly and enemy alike. A model blocks LoS only where its volume is in the way, so a short model may not block LoS to a tall one.
- A model in the way never gives cover.
- Use volumes, never sculpts. A raised weapon or a banner outside the volume does not block LoS, and seeing it does not give LoS.

When in doubt, look from table level.

### 4.2 Cover

A model is in cover if it is within 1" of terrain that obstructs the attacker's view of it. Cover gives +1 ARM against ranged attacks, not melee (Section 6.3). Cover ARM stacks with the model's own ARM.

### 4.3 Difficult Terrain

Difficult terrain includes rubble, water and dense undergrowth. Each inch that a model moves through difficult terrain costs 2" of its movement.

### 4.4 Climbing

A model can climb during any action in which it moves.

- Measure the climb from the top of the model's volume.
- Each inch climbed costs 2" of movement, as for difficult terrain.
- A model cannot start a climb unless it can end its activation on flat ground.
- The climb is complete when the top of the model's volume is above the edge of the surface. Place the model in base contact with that edge, or as near to it as possible.
- The model can use any remaining SPEED as normal.

### 4.5 Smoke

Smoke is a circular template 120mm across, the size of a CD. It is infinitely tall. Smoke blocks all LoS: no model can draw LoS into, out of or through smoke, unless a special rule says otherwise.

- A model with any part of its base on the smoke template is fully inside the smoke.
- Models inside smoke have DISADVANTAGE 1 on all Attack and Interact actions.
- TARGETED overrides smoke: a TARGETED model can be attacked as normal, whatever the smoke. Other effects that need a friendly model's LoS do not work through smoke, unless that model can see through it.

**SMOKE PERSISTENCE.** At the start of each round, the player who placed the smoke rolls 1d10. If the result is equal to or less than the smoke's persistence TN, the smoke stays for this round, and its persistence TN drops by 1. Otherwise, remove the smoke before the round begins. Put a die next to the template to track the current TN.

**SMOKE X** is a weapon keyword. X is the starting persistence TN. For example, SMOKE 7 stays for the first round on 7 or less, then on 6 or less, and so on. A higher X lets smoke-focused builds invest in more reliable cover.

## 5 Facing

Every model has a facing, which sets its front arc and its rear arc. Facing decides what a model can target, what it can react to, and how attacks from behind affect it.

### 5.1 Determining Facing

A model's facing is the centerline of its front arc. The front arc is the 180° in front of the model. The rear arc is the other 180°, behind it.

- Humanoid models: the centerline points the way the chest faces.
- Other models: the centerline points the way the head faces.
- Unclear cases, such as vehicles, turrets and unusual sculpts: agree with your opponent during setup.

A model keeps its facing until a move or a pivot changes it (Section 5.3). When a model moves, it can change its facing freely at the end of the move.

### 5.2 Front Arc Rules

- A model can draw LoS only to targets in its front arc, unless a special rule says otherwise.
- A model can attack only models in its front arc.
- A model can react only to actions by models in its front arc, unless the rear arc rules apply (Section 5.3).

### 5.3 Rear Arc Rules

An attack from the target's rear arc adds 1 to the weapon's PEN for that attack. A weapon without PEN counts as PEN 1.

**REACTING TO THE REAR ARC.** A model can react to a model in its rear arc only if both of these are true:

- The triggering model is within 8" of the reacting model.
- The triggering model does not have SHROUD.

If both are true, the reacting model may pivot before it resolves its reaction. The pivot is free, but the model still pays for the reaction as normal (Section 7.2). After the pivot, the triggering model must be in the reacting model's front arc. The new facing stays after the reaction resolves.

A rear arc reaction has DISADVANTAGE 1, for the haste and confusion of a threat from behind.

**Example:** Player A moves a weak model into the rear arc of Player B's elite. Player B reacts, and the elite pivots to face it. Now the elite faces away from Player A's main threat. In its next activation, that threat approaches from the elite's new rear arc.

## 6 Attacks



### 6.1 Attack Resolution Sequence

| Step | Action |
|---|---|
| 1 | Declare the target. Check that the target is in the attacker's front arc and in range. For a ranged attack, check LoS. For a melee attack, check that the target is in melee range (Section 6.3). A TEMPLATE (S) or TEMPLATE (L) weapon places its template instead (Section 8.2). |
| 2 | Check for reactions (Section 7). If a model reacts, resolve the contest (Section 7.4). A BLAST attack has no contest (Section 8.2). |
| 3 | Roll 4d10, plus any ADVANTAGE or DISADVANTAGE dice, against the target's SIGNATURE (or the weapon's TN, if it has one). A BLAST weapon does not roll: it deals its fixed hits (Section 9.2). |
| 4 | Count the hits. A die equal to the TN is a critical: 2 hits. |
| 5 | Apply weapon keywords that change hits or ARM, such as HEADSHOT and PEN. |
| 6 | Subtract the target's ARM from the hits. The remaining hits are wounds. If at least 1 wound remains, add the weapon's BRUTAL wounds. |
| 7 | Apply the wounds to the target (Section 6.4). A model at 0 wounds is DOWNED, and extra wounds are lost (Section 6.5). |

### 6.2 Ranged Attacks

- The attacker must have LoS to the target.
- The target must be within the weapon's range, if the weapon lists one (Section 8.1).
- The target must be in the attacker's front arc.
- The target must not be within 1" of a model that is friendly to the attacker.
- The target's SIGNATURE sets the TN.
- Cover gives the target +1 ARM (Section 4.2).

**TEARDROP TEMPLATES.** A TEMPLATE (S) or TEMPLATE (L) weapon does not declare a target. Its template decides which models are affected, even within 1" of a friendly model (Section 8.2).

### 6.3 Melee Attacks

- A model's **melee range** is 1", or X" with a REACH (X) weapon. The target must be in the attacker's melee range and front arc.
- Melee attacks do not bypass ARM: subtract the target's ARM, as for any attack. Cover gives no ARM against melee.
- The target can react with a STRIKE or a DODGE, at no cost, unless the attack is itself a reaction (Section 7.1).

### 6.4 Applying Damage

Subtract the target's ARM from the hits. Each hit that remains deals 1 wound to the target. Only the BRUTAL keyword makes a weapon deal extra damage. All the wounds go to the target, even if it is in a group. If the target takes more wounds than it has left, the extra wounds are lost. An attack affects more than 1 model only if a keyword says so (SWEEP, CLEAVE, TEMPLATE or BLAST).

### 6.5 Downed & Casualties

A model at 0 wounds is DOWNED. A DOWNED model cannot activate or react, and conditions do not affect it. A model that becomes DOWNED removes all of its BURNED tokens. It stays on the table and can be targeted. The attack or effect that makes a model DOWNED cannot also make it a CASUALTY. Any damage from a later attack or effect makes a DOWNED model a CASUALTY: remove it from play.

At the end of each round, every model that is still DOWNED becomes a CASUALTY.

**FIRST AID.** A friendly model within 1" of a DOWNED model can take the INTERACT action to give First Aid. No test is needed. The DOWNED model returns to 1 wound.

**HEALING.** A model with HEALING (X) can heal a DOWNED model instead. It restores 1 wound per success, minimum 1, so it is never worse than First Aid.

**ACTIVATING AFTER FIRST AID.** If a model became DOWNED while it still had its READY token, it gets a SPENT token when it recovers.

## 7 Reactions



### 7.1 When to React

**AGAINST A STRIKE.** Any model that is the target of a STRIKE can react with a STRIKE or a DODGE. This includes HORDE models. The reaction is free: it needs no READY or OVERWATCH token, and it costs no AP. The arc rules still apply (Section 5.2).

**AGAINST A GROUP ATTACK.** The target can make only 1 reaction against a GROUP ATTACK (Section 13.2).

**OTHER REACTIONS.** A model that is READY or has an OVERWATCH token can declare a reaction when:

- it sees an enemy model take an action in its front arc,
- it is the target of a SHOOT action, or is under its template, or
- an enemy in its rear arc meets the rear arc conditions (Section 5.3).

**TIMING.** A reaction to an attack is a contest (Section 7.4), unless a BLAST attack is involved (Section 8.2). If both attacks are BLAST attacks, the activating model's attack resolves first.

A reaction to any other action is not a contest. The triggering model completes its action, then the reaction resolves. If the triggering model moved, the reacting model chooses a point on its path where it could see that model, and resolves the reaction as if the model were at that point. The model always finishes its move. If the reaction makes it DOWNED, it is DOWNED where the move ended. Otherwise, it continues its activation.

A model cannot react to a reaction.

### 7.2 Who Can React

| Model state | Can it react? |
|---|---|
| Target of a STRIKE | Yes, with a STRIKE or a DODGE. It costs nothing (Section 7.1). |
| Has an OVERWATCH token | Yes. Remove 1 OVERWATCH token. A model that has a token must spend it, even if it is READY. |
| READY (has not activated), no OVERWATCH token | Yes. Replace its READY token with a SPENT token. It loses 1 AP in its activation. |
| Not READY and no OVERWATCH tokens | No. |
| HORDE model | Only against a STRIKE, or by spending an OVERWATCH token (Section 13.1). |

### 7.3 Reaction Types



#### Shoot

Declare a ranged attack against the triggering model. If the triggering action is an attack, resolve both attacks as a contest (Section 7.4), unless one of them is a BLAST attack (Section 8.2). If it is any other action, the reaction resolves after it (Section 7.1).

#### Strike

Declare a melee attack against the triggering model. If the triggering action is an attack, resolve both attacks as a contest (Section 7.4), unless one of them is a BLAST attack (Section 8.2). If it is any other action, the reaction resolves after it (Section 7.1).

#### Resolving Dodge vs Shoot

Roll 4d10 against the dodging model's own BODY. This is a contest (Section 7.4).

- If the dodging model wins, the DODGE succeeds. The model moves up to 1" per success at once, in any direction. The attack then resolves against its new position. If the model reaches cover, it gains cover ARM. If it leaves the attacker's LoS, the attack misses.
- If the attacker wins, the hits resolve first. Then the dodging model moves, if it survives.

**AGAINST A BLAST ATTACK.** A DODGE against a BLAST attack is not a contest. Roll 4d10 against the dodging model's own BODY. The model moves up to 1" per success. Then the hits apply to every model still in the blast or under the template.

#### Resolving Dodge vs Strike

Roll 4d10 against the dodging model's own BODY. This is a contest (Section 7.4).

- If the dodging model wins, the DODGE succeeds. The model moves up to 1" per success at once, away from the attacker. If it leaves the attacker's melee range, the attack misses.
- If the attacker wins, the hits resolve first. Then the dodging model moves, if it survives.

### 7.4 Resolving Contests

A reaction starts a contest only when it is a reaction to an attack (Section 7.1). In a contest, both models roll at the same time. The model with more successes **wins the contest**. If both score the same, the model with the highest successful die wins. If that is also equal, the activating model wins. The activating model is the model whose action triggered the reaction.

The winner resolves its action first. Then the other model resolves its action, if it can. The second action resolves in the situation that the first action leaves: if the first action makes the second action impossible, the second action does not resolve.

A DODGE **succeeds** if the dodging model wins the contest. It moves first, and the attack then resolves against its new position. If the attacker wins, the attack resolves first, and the dodging model moves afterwards if it survives.

**Example:** A model dodges a shot and wins the contest. The dodge resolves first, and the model moves into cover. The shot then resolves against the model's new position, and the model gets +1 ARM from cover.

**BLAST ATTACKS.** A BLAST attack does not make a contest. Section 8.2 gives the order.

## 8 Weapon Keywords & Range

Weapon keywords make each weapon distinct. Every keyword works inside the attack sequence (Section 6.1). No keyword adds a separate resolution system.

### 8.1 Range

A ranged weapon can list a minimum range, a maximum range, or both. The weapon can target only models beyond its minimum range and within its maximum range. If a weapon lists no range, its range is unlimited: only LoS limits it.

### 8.2 Keyword Reference

| Keyword | Rule |
|---|---|
| ACCURATE (X) | Attacks with this weapon gain ADVANTAGE X. |
| ANTI-(X) | When attacking targets with the X keyword, roll with 6 dice instead of 4. A BLAST weapon deals 1 more hit to them instead. |
| BLAST (X) | Do not make an attack roll. Each affected model takes X hits. These hits count as successes for BURN and STUN. A BLAST attack does not make a contest. A DODGE resolves before the BLAST attack. A SHOOT or STRIKE resolves after it, if the model can still act. |
| BRUTAL (X) | If at least 1 hit gets through ARM, add X wounds. |
| BURN (X) | If the attack scores at least 1 success, the target gains X BURNED tokens. |
| CLEAVE (X) | When you make a melee attack with this weapon, make 1 attack roll. The hits also apply to each visible enemy within X" of the original target. Subtract each model's own ARM. |
| COMBO | Up to two weapons with COMBO count as a single weapon for loadout requirements, and COMBO weapons ignore CUMBERSOME. A model may attack with each of its COMBO weapons in the same activation, but never both in the same action: the second of those attacks is made with DISADVANTAGE 1. |
| CUMBERSOME | Occupies one hand at all times, but still requires two hands to attack with. |
| GUIDED | Attacks with this weapon against a TARGETED model ignore all DISADVANTAGE and need no line of sight. |
| HEADSHOT | Each critical with this weapon scores 4 hits instead of 2. Every critical in the attack counts. |
| HEAVY | Unless the bearer has STRONG, it must take the BRACE action before attacking with this weapon. |
| IMBUED | As a 1 AP action, the wielder can imbue this weapon with a channeled power. The weapon gains one of these: BRUTAL 1, BURN 1 or +1 PEN. |
| INDIRECT | No LoS to the target is needed, but an attack without LoS has DISADVANTAGE 2. |
| LOBBED | This profile is thrown. Use the thrower's BODY as the TN instead of SIG, or instead of the X in SCATTER (X). Fired from a MUNITIONS (X) weapon, it is launched instead: it loses LOBBED and gains SCATTER 6. |
| MUNITIONS (X) | This weapon chooses a profile from the X list each time it fires. A LOBBED profile fired this way is launched, not thrown: it loses LOBBED and gains SCATTER 6. |
| PARRY | Melee attacks against the bearer of this weapon have DISADVANTAGE 1. |
| PEN (X) | Reduce the target's ARM by X before applying any hits. |
| PINNING (X) | If at least one hit is scored, the target gains X PINNED tokens, even if no wounds are dealt. |
| RANGE (X) | Only models within the listed range are eligible targets for this weapon. |
| REACH (X) | This model's melee range with this weapon is X" instead of 1". |
| SCATTER (X) | Place an impact marker where the model is aiming. Roll 4d10 against TN X. For each failed die, the marker scatters 1", all in one random direction (use a d10 as the pointer, or a scatter template). |
| SCATTER TWICE (X) | Place an impact marker where the model is aiming. Roll 4d10 against TN X. For each failed die, the marker scatters 2", all in one random direction (use a d10 as the pointer, or a scatter template). |
| SHIELD | This model's ARM is 1 higher against attacks from its front arc. |
| SILENT | Firing this weapon does not break SHROUD, and its attacks cannot trigger reactions (including OVERWATCH). |
| SMOKE (X) | Smoke blocks all LoS into, out of and through it. Models inside smoke have DISADVANTAGE 1 on Attack and Interact actions. X is the starting persistence TN: at the start of each round, roll 1d10. On the current TN or less, the smoke stays and the TN drops by 1; otherwise remove it (rulebook 4.5). |
| STUN (X) | If the attack scores at least 1 success, the target gains X STUNNED tokens. |
| SWEEP (X) | When you make a ranged attack with this weapon, make 1 attack roll. The hits also apply to each visible enemy within X" of the declared target. Subtract each model's own ARM. |
| TEMPLATE (B) | This weapon uses a Blast Template to determine its targets. |
| TEMPLATE (L) | This weapon uses a Large Teardrop Template to determine its targets. Place the narrow end in contact with the attacker's base, pointing into its front arc. Every model under the template that the attacker can see is affected, friendly models too. A model that reacts with a DODGE does not make a contest: it rolls 4d10 against its BODY and moves up to 1" per success. Then the hits apply to every model still under the template. A mine places its template from the mine instead. |
| TEMPLATE (S) | This weapon uses a Small Teardrop Template to determine its targets. Place the narrow end in contact with the attacker's base, pointing into its front arc. Every model under the template that the attacker can see is affected, friendly models too. A model that reacts with a DODGE does not make a contest: it rolls 4d10 against its BODY and moves up to 1" per success. Then the hits apply to every model still under the template. A mine places its template from the mine instead. |
| VOLATILE | Immediately after an attack with this weapon, count the 10s rolled in the attack roll. Count every die, even dice that ADVANTAGE or DISADVANTAGE removes. If there is one 10, the wielder takes 1 wound. If there are 2 or more, the wielder takes 1d5 wounds instead. Nothing can prevent these wounds. |

## 9 Blast & Scatter



### 9.1 Scatter Resolution

1. Choose a target model or a point on the table. Place an impact marker there.
2. Roll 4d10 against the weapon's SCATTER value (SCATTER X), or against the attacker's BODY if the weapon is LOBBED.
3. For each failed die, the marker scatters 1" (2" for SCATTER TWICE). All of it goes in one random direction: roll a d10 and use it as a pointer, or use a scatter template. If no die fails, it is a direct hit: the marker does not move.
4. If the target dodges, the scatter still starts from the original point. After every DODGE resolves, every model still in the blast is affected. Then resolve any SHOOT or STRIKE reaction, if the model can still act.

### 9.2 Blast Damage

When the landing point is set, every model in the blast is affected. A teardrop template affects the models under it (Section 8.2). Do not make an attack roll. A BLAST weapon deals the fixed number of hits on its profile, and ANTI-(X) can add 1. ARM applies as normal. PEN and BRUTAL apply to BLAST weapons as normal.

**SHROUD AND BLAST.** A model with SHROUD gains +1 ARM against BLAST weapons. This stacks with cover (Section 10.1).

> **Design note:** BLAST weapons saturate an area instead of aiming at a model. Scatter, ARM and SHROUD keep them in check.

## 10 Conditions

Tokens on the model's base track its conditions. A model can have more than one token of the same condition: for example, PINNING 2 gives 2 PINNED tokens. The **Removed by** column says when tokens come off. Different conditions stack freely.

| Condition | Effect | Applied by | Removed by |
|---|---|---|---|
| BURNED | When the model activates, it takes 1 wound, however many BURNED tokens it has (bypasses ARM). Then it makes a BODY test. Remove 1 token for each success. | Incendiary weapons, BURN (X) | Each success of the BODY test removes 1 token. REPOSITION (1 AP) clears all remaining BURNED tokens. |
| PINNED | Cannot take Movement actions (including INTERACT). May still take Attack and Channel actions. | Suppressive weapons, PINNING (X), abilities | Remove one PINNED token at the end of activation. |
| STUNNED | Can take Movement actions. Cannot take Attack or Channel actions during its activation. | Concussive weapons, some melee, STUN (X) | Remove one STUNNED token at the end of activation. |
| PRONE | Lying flat. For LoS, this model's volume is only as tall as its base, so low terrain can hide it. It cannot ADVANCE or DODGE. It moves with REPOSITION, which can also make it stand up. | REPOSITION | REPOSITION |
| BLIND | Cannot make ranged attacks. | Flashbangs, gas, abilities, blinding weapons | Remove one BLIND token at the end of activation. |
| DOWNED | Cannot activate, react, or be affected by conditions. A model that becomes DOWNED removes all of its BURNED tokens. May be targeted: any damage from a later attack or effect makes it a CASUALTY. | Reduced to 0 wounds | First Aid (INTERACT by a friendly model). Otherwise it becomes a CASUALTY at the end of the round. |
| INSPIRED | ADVANTAGE 1 on WILL tests and WILL contests made to resist effects (fear, suppression, psychic powers). Does not apply to Channel rolls. | INSPIRING (X) | Leaving the INSPIRING range |
| TARGETED | All incoming attacks gain ADVANTAGE 1. This model loses SHROUD and cannot gain it. | Hackers, spotters, abilities, DETECT (X) | MIND test passed when activated. |
| SHROUD | Concealed: this model cannot be the target of a ranged attack, and enemies cannot react to it unless its own action breaks SHROUD. It gains +1 ARM against BLAST. Firing a non-SILENT weapon or ending an action in an enemy's melee range breaks SHROUD, and TARGETED removes it. Only models with STEALTH can gain SHROUD: they deploy with it, and regain it by ending an action within 1" of terrain that can give cover and not in an enemy's melee range. A camo marker may stand in for the model while it is hidden. | STEALTH: deploys with it; regained by ending an action within 1" of terrain that can give cover, out of every enemy's melee range | Firing a non-SILENT weapon, ending an action in an enemy's melee range, or gaining TARGETED. |
| HACKED | Must pass a MIND test or become BLIND and PINNED. Only affects models with the HACKABLE keyword. | Hackers (HACKABLE targets only) | MIND test passed when activated. |
| JAMMED | Must pass a MIND test or become BLIND and STUNNED. Only affects models with the HACKABLE keyword. | Hackers (HACKABLE targets only) | MIND test passed when activated. |

**†** HACKED and JAMMED affect only models with the HACKABLE keyword. Some high-end equipment gives this keyword as a tradeoff. Only Hacker profiles can apply these conditions.

### 10.1 Shroud

Check SHROUD at the end of each action, not at the end of the activation. If a model has SHROUD at the end of an action, it had SHROUD for that whole action.

- Only a model with STEALTH can have SHROUD. It deploys with SHROUD, and gains it again when it ends an action in cover and not in an enemy model's melee range (Section 6.3).
- For SHROUD, a model is in cover if it is within 1" of terrain that can give cover. It does not matter which enemies can see it.
- A model with SHROUD cannot be the target of a ranged attack. Enemies cannot react to it, unless its own action breaks SHROUD.
- A model with SHROUD gains +1 ARM against BLAST weapons. This stacks with cover ARM.
- TARGETED removes SHROUD at once.
- A model that ends an action in an enemy model's melee range loses SHROUD.
- Firing a non-SILENT weapon breaks SHROUD. The model can regain SHROUD with a later action that ends in cover.
- A model with SHROUD that enters an enemy's rear arc cannot trigger a rear arc reaction (Section 5.3).

**Example:** A model with 2 AP fires a non-SILENT weapon and loses SHROUD. It spends its second AP to move into cover. It regains SHROUD at the end of that action.

## 11 Channeling

Channeling covers every power that uses a model's mental attributes: psychic abilities, arcane spells, Creeds, hacking attacks and tech abilities. All channeled powers use the same rules.

### 11.1 Channel Action

A model spends 1 AP to take the CHANNEL action. It chooses a power from its profile and rolls 4d10 against the attribute that the power names (WILL or MIND). The power's STRAIN sets the number of successes it needs.

A model can manifest each power only once in each activation. A power cannot target an enemy model with SHROUD. A power is not an attack, unless its text says so. The same power does not stack with itself.

### 11.2 Strain

Every channeled power has a STRAIN value. The power takes effect only if the channeler scores successes equal to or greater than its STRAIN. A higher STRAIN means a harder, more powerful ability.

| STRAIN | Successes needed | Chance at WILL or MIND 6 |
|---|---|---|
| 1 | 1 or more | About 97%. Trivial for trained channelers. |
| 2 | 2 or more | About 85%. Reliable workhorse powers. |
| 3 | 3 or more | About 58%. A real gamble. |
| 4 | 4 or more | About 29%. Dramatic and high-risk. |
| 5 | 5 or more | About 9%. Desperate. |

### 11.3 Perilous Acts

If a Channel roll scores 0 successes, it is a **Perilous Act**:

- the power fails,
- the channeler takes 1 wound, which bypasses ARM, and
- the channeler gains STUNNED.

The backlash can be psychic, arcane or a system overload, depending on the source of the power.

### 11.4 Contested Channels

An enemy that is the target of a power can contest it, unless the power says that it cannot. The target rolls 4d10 against its WILL, unless the power names another attribute. Resolve the contest as in Section 7.4. Contesting costs the target nothing. If the target wins, the power fails.

### 11.5 Sustaining Powers

Some powers can be sustained after the round in which they are manifested. A sustained power stays active while the channeler spends 1 AP in each of its activations to SUSTAIN it. Sustaining needs no roll: the AP is the cost of focus. If the channeler cannot or does not spend the AP, the power ends at once. The power also ends if the channeler is DOWNED.

### 11.6 Channeling Attributes

| Attribute | Source and theme |
|---|---|
| WILL | Psychic powers, Creeds and force-of-personality abilities. The channeler forces its will on reality. |
| MIND | Hacking, tech abilities and studied arcane magic. The channeler applies intellect and training. |

Each power names the attribute it uses. A model's CHANNEL (X) trait says which powers it can manifest: those that use attribute X. A model with both CHANNEL (WILL) and CHANNEL (MIND) can use powers of either kind.

### 11.7 Universal Power

Every model with CHANNEL (X) has the power Voidlash, in addition to its other powers. Voidlash uses the attribute in the model's CHANNEL (X) trait. If the model has both attributes, the player chooses one.

## 12 Auras

Some models give passive effects to nearby friendly models. These effects are aura traits on the model's profile.

### 12.1 Aura Rules

An aura is a passive trait with a listed range. Every friendly model within that range gets the aura's effect. An aura needs no roll and no AP. It is active while its model is on the table and not DOWNED.

**SWITCHING AURAS.** A model with more than one aura can have only one aura active at a time. It can take the COMMAND action (1 AP) to change which aura is active. COMMAND is a Movement action, so a PINNED model cannot swap auras.

**Example:** A Knight has 2 auras. Swapping between them costs 1 AP that the Knight cannot spend on combat. The player must choose between attacking and changing the aura to suit the situation.

### 12.2 Directives

A model with TACTICIAN can issue Directives. It takes the COMMAND action (1 AP) and chooses 1 Directive. No roll is needed.

- Unless the Directive says otherwise, choose another friendly model within 12". Line of sight is not needed.
- A model can issue each Directive only once in each activation.
- The same Directive does not stack with itself.
- A Directive is not a power. Enemies cannot contest it.
- COMMAND is a Movement action, so a PINNED model cannot issue a Directive. A STUNNED model can.

## 13 Horde Rules

**The Horde** is the side that the rules control in PvE: every enemy model. A **HORDE model** is an enemy with the HORDE keyword, the rank and file. Rules for HORDE models apply only to them.

> **Playtest note:** Full Horde activation and scaling rules wait for playtesting. Use these baseline rules until then.

### 13.1 Horde Profile

- Enemy models are never DOWNED. An enemy model at 0 wounds becomes a CASUALTY.
- A HORDE model cannot take the OVERWATCH action unless it has WATCHER. A HORDE model reacts only to a STRIKE (Section 7.1) or by spending an OVERWATCH token.

### 13.2 Horde Activations

Most enemy units have 2 AP. The Horde activates its units in order of threat value, highest first. A unit's threat value is its Threat Cost; on a tie, the players choose. The Horde alternates activations with the players, as if it were a player. When the players have no activations left, the Horde makes its remaining activations one after another (Section 0). SWARM units with the same profile activate together as one group, and resolve their actions at the same time.

**GROUP ATTACK.** When 2 or more models in a group attack the same target with the same weapon, make 1 attack roll for all of them. Roll 2 more dice for each attacker after the first. All the dice count, in a contest and for hits. The target can make only 1 reaction against a GROUP ATTACK. If the target wins the contest with a STRIKE, remove the 2 worst dice from the group's roll for each attacker that becomes a CASUALTY. The other attackers still attack. If the target wins with a DODGE, the attack misses only if the target leaves the range of every attacker. Subtract ARM once. Do not use this rule for BLAST weapons.

### 13.3 Horde Behavior

Each enemy unit takes the action that is worst for the players. Play enemy units as competent but not all-knowing.

- Melee units take the shortest path to the Knights and avoid terrain hazards.
- Ranged units move to get Knights in range, and stay in cover where they can.
- Enemy units take cover when they can. They stop before they step around a corner into the open.
- When they move, they take the safest and shortest route available.

Enemy units do not:

- change their movement to avoid setting off a mine,
- move into hazardous terrain on purpose, or
- attack a model that is not an immediate threat to them in preference to one that is.

## 14 Token Reference

Place each token on or next to its model's base, so that it is clear which model it belongs to.

| Token | Meaning |
|---|---|
| READY | The model has not activated this round. Remove it when the model activates or reacts. |
| SPENT | The model reacted before it activated. It loses 1 AP in its activation this round. |
| OVERWATCH | The model took the OVERWATCH action, or got a free token for uneven model counts. Remove 1 token each time the model uses one to react. Remove unused tokens at the start of the model's next activation. |
| PINNED | See Section 10. |
| STUNNED | See Section 10. |
| BURNED | A model can have more than one. Each token is one active source of fire. See Section 10. |
| BLIND | See Section 10. |
| TARGETED | See Section 10. |
| HACKED | See Section 10. |
| JAMMED | See Section 10. |
| PRONE, INSPIRED, SHROUD | See Section 10. |
| DOWNED | The model is at 0 wounds. See Section 6.5. |
| Impact marker | Marks where a BLAST weapon lands during scatter. See Section 9. |

## 15 Missions

A mission sets the number of rounds, the deployment, the objectives, and how the players win. Choose a mission, or roll 1d10:

| 1d10 | Mission | The players must | Rounds |
|---|---|---|---|
| 1–4 | Hold the Beacon (Section 15.2) | Defend the center of the table | 5 |
| 5–7 | Burn the Nests (Section 15.3) | Destroy 3 nests | 6 |
| 8–10 | Recover the Core (Section 15.4) | Open a vault and carry the core out | 6 |

> **Playtest note:** These are example missions for PvE. They are new and untested. Their numbers can change after playtests.

### 15.1 Mission Rules

These rules apply to every mission in this chapter. If a mission has a different rule, use the mission's rule.

**ONE TEAM.** The players win or lose together. Each player brings 2 or 3 Knights.

**SETUP.** Use these steps instead of Section 0.2.

1. Set up the table (Section 0.1).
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

> **Playtest note:** If a mission is too hard, change the reinforcement limit to 1 Threat Cost for each Knight. If it is too easy, change it to 3.

### 15.2 Hold the Beacon

*A beacon guides the last evacuation ships through the dark. The Swarm comes to put it out.*

**ROUNDS.** 5.

**MARKERS.** Place the beacon at the center of the table. Put a die next to it to track its charge. The beacon starts with 3 charge.

**KNIGHTS.** Set up every Knight within 6" of the beacon.

**ENEMIES.** Roll for a random table edge for each group (Section 15.1). Set up the group within 3" of that edge. Do the same for reinforcements.

**ENEMY BEHAVIOR.** If an enemy unit cannot attack a Knight in its activation, it moves toward the beacon.

**THE BEACON.** At the end of each round, count the Knights and the enemy models within 3" of the beacon. Do not count DOWNED Knights. If there are more enemy models than Knights, the beacon loses 1 charge.

**WINNING.** The players win if the beacon has at least 1 charge at the end of round 5. They lose at once if it has 0 charge.

### 15.3 Burn the Nests

*Three nests feed the Swarm in this sector. Burn them all before the next brood wakes.*

**ROUNDS.** 6.

**MARKERS.** The players choose a short table edge as their edge. On a square table, choose any edge. Then place 3 nests:

- 1 nest at the center of the table.
- 1 nest in each of the 2 corners opposite the players' edge, 8" from both table edges.

**KNIGHTS.** Set up every Knight within 6" of the players' edge.

**ENEMIES.** Divide the groups between the nests as equally as possible. Set up each group within 6" of its nest.

**REINFORCEMENTS.** Set up each new group within 6" of the nest that is nearest to a Knight. If the group cannot be more than 8" from every Knight there, use the next nearest nest.

**DESTROYING A NEST.** A Knight can take the INTERACT action to destroy a nest. The Knight makes a MIND test that needs 2 successes. If the test passes, remove the nest. If it fails, any Knight can try again with a new INTERACT action.

**WINNING.** The players win at once when they remove the last nest.

### 15.4 Recover the Core

*The outpost is lost, but its data core is still in the vault. Get it out.*

**ROUNDS.** 6.

**MARKERS.** The players choose a short table edge as their edge. On a square table, choose any edge. The area within 6" of that edge is the extraction zone. Place the vault 8" from the center of the opposite edge.

**KNIGHTS.** Set up every Knight in the extraction zone.

**ENEMIES.** Set up each group within 12" of the vault.

**REINFORCEMENTS.** Until a Knight picks up the core, set up each new group within 3" of the edge opposite the players' edge. After that, roll for a random table edge for each new group (Section 15.1). Set up the group within 3" of that edge.

**OPENING THE VAULT.** A Knight can take the INTERACT action to work on the vault. The Knight makes a skill test with TN 5. Add its successes to a total that all Knights share. When the total is 5 or more, the vault opens. Replace the vault with the core.

**CARRYING THE CORE.** A Knight can take the INTERACT action to pick up the core, or to take it from another Knight. No test is needed. The Knight that carries the core has 2" less SPEED. If that Knight becomes DOWNED or a CASUALTY, place the core where the Knight is. Enemy models cannot pick up the core.

**ENEMY BEHAVIOR.** If an enemy unit can attack the Knight that carries the core, it attacks that Knight first.

**WINNING.** The players win at once when the Knight that carries the core ends its activation in the extraction zone.

## Appendix A: Void Knight Armor Tiers

Void Knights are elite warriors in powered armor. A Knight's armor sets its combat stats and its attributes. The Knight's class adds 1 to one attribute. A Knight's wounds are its class's base wounds plus its armor's wounds. An Order gives a special rule or a trait.

| Armor | SPD | BOD | MND | WIL | SIG | ARM | Wounds (added to class) | Traits |
|---|---|---|---|---|---|---|---|---|
| Recon | 8 | 5 | 7 | 6 | 5 | 1 | 2 | INTERACT ADVANTAGE 1, STEALTH, UPRIGHT |
| Reinforced | 6 | 6 | 6 | 6 | 7 | 2 | 3 | INDOMITABLE, INTERACT DISADVANTAGE 1, UPRIGHT |
| Tactical | 7 | 6 | 6 | 6 | 6 | 2 | 3 | UPRIGHT |
| Breacher | 5 | 7 | 5 | 6 | 8 | 3 | 4 | INDOMITABLE, INTERACT DISADVANTAGE 2, UPRIGHT |

A strike team has 2 to 12 Knights. The recommended size is 2 or 3 Knights for each player. Heavier teams are more durable but struggle with objectives. Lighter teams are fast and good at missions, but fragile under sustained fire. Mixed teams cover more roles but expose individual weaknesses.

## Quick Reference

Short versions of the rules that come up most often. If a card and the full rule disagree, use the full rule.

### The Round

1. Give each model a READY token. Roll for any smoke on the table.
2. In a mission, add reinforcements from round 2 (Section 15.1).
3. The player with fewer models chooses to go first or second.
4. The sides alternate. Each side activates 1 model at a time.
5. When one side has no activations left, the other side makes the rest of its activations.
6. At the end of the round, every DOWNED model becomes a CASUALTY.

The Horde activates its highest Threat Cost first. SWARM units with the same profile activate together.

*Full rules: Section 0 and Section 13.2.*

### An Activation

1. Remove the model's READY token and any unused OVERWATCH tokens.
2. If it is BURNED, it takes 1 wound. Then make its tests: BURNED (BODY), then TARGETED (MIND).
3. Spend AP on actions, in any order. A Knight has 3 AP. Most enemies have 2 AP.
4. Remove 1 PINNED, 1 STUNNED and 1 BLIND token.

- A model with a SPENT token has 1 less AP. It reacted before it activated.
- Unused AP is lost.

*Full rules: Section 3.1 and Section 10.*

### Actions

Each action costs 1 AP.

| Action | What the model does |
|---|---|
| ADVANCE | Moves up to its SPEED. |
| SHOOT | Makes a ranged attack. |
| STRIKE | Makes a melee attack. |
| REPOSITION | Can stand up or become PRONE. Then moves up to half its SPEED. Removes all of its BURNED tokens. |
| OVERWATCH | Gets 2 tokens (a Knight) or 1 token (other models). Each token pays for 1 reaction. |
| DODGE | Makes a BODY test. Moves up to 1" for each success. |
| INTERACT | Gives First Aid, uses an objective or picks up an item within 1". The model cannot be within 1" of an enemy, unless that enemy is the target. |
| BRACE | Can attack with HEAVY weapons until it moves. Not needed with STRONG. |
| CHANNEL | Uses a power. |
| COMMAND | Issues a Directive or changes its active aura. |

Every Knight has UPRIGHT: it cannot become PRONE.

*Full rules: Section 3.3.*

### Dice

Roll 4d10 against the target number (TN).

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

*Full rules: Section 2.*

### Attack

1. Choose a target in the front arc and in range.
    - Ranged: the attacker needs LoS. The target cannot have SHROUD, or be within 1" of a model that is friendly to the attacker.
    - Melee: the target must be within 1", or X" with REACH X.
2. Check for reactions.
3. Roll 4d10 against the target's SIGNATURE. A BLAST X weapon does not roll: it deals X hits.
4. Count the hits. A die equal to the TN is 2 hits.
5. Subtract the target's ARM from the hits. PEN lowers ARM first.
6. Each hit that is left is 1 wound. If there is at least 1, add the weapon's BRUTAL wounds.
7. All the wounds go to the target. Extra wounds are lost.

| Situation | Change |
|---|---|
| Target in cover (ranged attacks only) | +1 ARM |
| Attack from the target's rear arc | +1 PEN |
| Target is TARGETED | ADVANTAGE 1 |

*Full rules: Section 6.*

### Reactions

**Against a STRIKE:** the target can STRIKE or DODGE. This is free.

**Against other enemy actions:** a model can SHOOT, STRIKE or DODGE if it sees the action in its front arc, or if it is the target of a SHOOT action. Pay for it:

1. If the model has an OVERWATCH token, remove 1.
2. If not, replace its READY token with a SPENT token. It loses 1 AP in its activation.
3. If it has neither, it cannot react.

HORDE models react only to a STRIKE, or with an OVERWATCH token.

**Reacting to an attack** is a contest. Both models roll at the same time.

- More successes wins. On a tie, the highest successful die wins. If that is also equal, the activating model wins.
- The winner's action resolves first. Then the other action resolves, if it still can.
- A DODGE that wins moves before the attack resolves. A DODGE that loses moves after it, if the model survives.
- A BLAST attack has no contest. A DODGE resolves before it. A SHOOT or STRIKE resolves after it, if the model can still act.

**Reacting to any other action** is not a contest.

- The triggering model completes its action. Then the reaction resolves.
- If the model moved, the reacting model chooses a point on its path where it could see that model. It reacts as if the model were there.
- The model always finishes its move, even if the reaction makes it DOWNED.

A model cannot react to a reaction.

*Full rules: Section 7.*

### Movement, LoS and Cover

- **Difficult terrain and climbing:** each inch costs 2" of movement.
- **Models:** a model cannot move through other models, unless it is a FLYER.
- **Facing:** a model can change its facing at the end of a move.
- **LoS:** a straight line must join the two models. Terrain and all other models block it.
- **Cover:** a model is in cover if it is within 1" of terrain that obstructs the attacker's view of it. Cover gives +1 ARM against ranged attacks.

*Full rules: Section 4.*

### Front and Rear Arc

- The front arc is the 180° in front of the model. The rear arc is the 180° behind it.
- A model sees, attacks and reacts only in its front arc.
- An attack from the target's rear arc has +1 PEN.

**Reacting to an enemy in the rear arc:** the enemy must be within 8" and must not have SHROUD. The model can pivot to face it for free. Then it reacts with DISADVANTAGE 1. It keeps the new facing.

*Full rules: Section 5.*

### Common Conditions

| Condition | Effect | How it ends |
|---|---|---|
| BURNED | When the model activates, it takes 1 wound, however many tokens it has. ARM does not help. Then it makes a BODY test. | Remove 1 token for each success. REPOSITION removes all of them. |
| PINNED | No Movement actions: ADVANCE, DODGE, INTERACT, COMMAND, REPOSITION. | Remove 1 token at the end of its activation. |
| STUNNED | No Attack or Channel actions during its activation. | Remove 1 token at the end of its activation. |
| BLIND | No ranged attacks. | Remove 1 token at the end of its activation. |
| TARGETED | Attacks against it have ADVANTAGE 1. It cannot have SHROUD. | Pass a MIND test when it activates. |

*Full rules: Section 10.*

### Downed and First Aid

- A Knight at 0 wounds is DOWNED. It cannot activate or react.
- A Knight that becomes DOWNED removes all of its BURNED tokens.
- Extra wounds from the attack that made it DOWNED are lost.
- Any damage from a later attack or effect makes a DOWNED model a CASUALTY.
- **First Aid:** a friendly model within 1" takes the INTERACT action. No test is needed. The Knight returns to 1 wound.
- **HEALING:** restores 1 wound for each success, minimum 1.
- At the end of the round, every model that is still DOWNED becomes a CASUALTY.
- Enemy models are never DOWNED. At 0 wounds they are a CASUALTY.

*Full rules: Section 6.5.*

### Blast and Scatter

1. Place an impact marker on the target model or point.
2. Roll 4d10 against the weapon's SCATTER value. For a LOBBED weapon, use the attacker's BODY.
3. Move the marker 1" for each failed die, all in one random direction. SCATTER TWICE moves it 2" for each.
4. Every model in the blast takes the weapon's BLAST hits. Subtract ARM as for any attack.

If no die fails, the marker does not move.

**Teardrop templates, TEMPLATE (S) and TEMPLATE (L):** no attack roll.

1. Place the narrow end in contact with the attacker's base, pointing into its front arc.
2. Models that react with a DODGE move up to 1" for each success, without a contest.
3. Every model still under the template that the attacker can see takes the weapon's BLAST hits, friendly models too.

**Reactions:** no contest. A DODGE resolves before the hits, for every BLAST attack. A SHOOT or STRIKE resolves after them, if the model can still act.

*Full rules: Section 9.*

### Channeling

1. Spend 1 AP and choose a power.
2. Roll 4d10 against WILL or MIND, as the power says.
3. The power works if the successes equal or exceed its STRAIN.

- **0 successes:** the power fails. The channeler takes 1 wound that ignores ARM, and gains STUNNED.
- **Contest:** an enemy that is the target of the power can contest it for free with WILL, unless the power says that it cannot. If it wins, the power fails.
- **Limit:** a model can use each power once in each activation. It cannot target an enemy with SHROUD.
- **Voidlash:** every model that channels has this power. STRAIN 1, 18": 1 wound, or 2 with a critical. It ignores ARM.
- **SUSTAIN:** spend 1 AP in each activation to keep the power active. No roll is needed.

*Full rules: Section 11.*

### Shroud

Only models with STEALTH can have SHROUD. They deploy with it.

- A model with SHROUD cannot be the target of a ranged attack.
- Enemies cannot react to it, unless its own action breaks SHROUD.
- It has +1 ARM against BLAST.

**It loses SHROUD** when it fires a weapon without SILENT, ends an action in an enemy's melee range, or becomes TARGETED.

**It regains SHROUD** when it ends an action within 1" of terrain that can give cover, and out of every enemy's melee range. It does not matter which enemies can see it.

*Full rules: Section 10.1.*

### Smoke

- No model can draw LoS into, out of or through smoke.
- A model inside smoke has DISADVANTAGE 1 on Attack and Interact actions.
- A TARGETED model can still be attacked through smoke.

**At the start of each round,** roll 1d10 for each smoke template. SMOKE 7 starts with a TN of 7.

- Equal to or less than the TN: the smoke stays, and its TN drops by 1.
- More than the TN: remove the smoke.

*Full rules: Section 4.5.*

### The Horde

- Each enemy takes the action that is worst for the players.
- **Melee enemies** take the shortest path to the Knights.
- **Ranged enemies** move to get a Knight in range, and stay in cover where they can.
- Enemies avoid hazards, but they do not avoid mines.
- HORDE models react only to a STRIKE, or with an OVERWATCH token.
- **GROUP ATTACK:** SWARM models in a group that attack the same target with the same weapon make 1 attack roll. Roll 2 more dice for each attacker after the first. All the dice count. The target can make only 1 reaction. Subtract ARM once. Not for BLAST weapons.

*Full rules: Section 13.*

### Common Weapon Keywords

| Keyword | Rule |
|---|---|
| ACCURATE (X) | Attacks with this weapon gain ADVANTAGE X. |
| ANTI-(X) | When attacking targets with the X keyword, roll with 6 dice instead of 4. A BLAST weapon deals 1 more hit to them instead. |
| BLAST (X) | Do not make an attack roll. Each affected model takes X hits. These hits count as successes for BURN and STUN. A BLAST attack does not make a contest. A DODGE resolves before the BLAST attack. A SHOOT or STRIKE resolves after it, if the model can still act. |
| BRUTAL (X) | If at least 1 hit gets through ARM, add X wounds. |
| BURN (X) | If the attack scores at least 1 success, the target gains X BURNED tokens. |
| CLEAVE (X) | When you make a melee attack with this weapon, make 1 attack roll. The hits also apply to each visible enemy within X" of the original target. Subtract each model's own ARM. |
| HEAVY | Unless the bearer has STRONG, it must take the BRACE action before attacking with this weapon. |
| PEN (X) | Reduce the target's ARM by X before applying any hits. |
| PINNING (X) | If at least one hit is scored, the target gains X PINNED tokens, even if no wounds are dealt. |
| STUN (X) | If the attack scores at least 1 success, the target gains X STUNNED tokens. |
| SWEEP (X) | When you make a ranged attack with this weapon, make 1 attack roll. The hits also apply to each visible enemy within X" of the declared target. Subtract each model's own ARM. |

*All keywords: Section 8.2.*
