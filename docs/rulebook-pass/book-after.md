
## [game-setup] 0 Game Setup (PUBLISHED)

A game lasts the number of rounds that the mission sets. A round ends when every model has activated and all actions are resolved.

**READY TOKENS.** At the start of each round, give each model a READY token. The token shows that the model has not activated this round. Remove the READY token when the model activates or reacts. A model that reacts while READY gets a SPENT token (Section 7.2).

**ACTIVATION ORDER.** The player with fewer models chooses to go first or second. The first player activates one model and spends its AP on actions. Then the second player activates one model. The players alternate until every model has activated.

**UNEVEN MODEL COUNT.** If one player has fewer models than the other, that player gets 1 free OVERWATCH token for each activation they would otherwise miss. They give these tokens to friendly models at the end of their activations. This costs no AP. A model can get a token even if it already took the OVERWATCH action.

**ROUNDING.** If a rule tells you to round a value, always round down.

### [table-setup] 0.1 Table Setup (PUBLISHED)

Set up a 3' × 3' or 4' × 4' table with dense terrain. Include terrain that models can climb. Include open, exposed spaces and tight, closed-in spaces. Variety matters more than looks.

**30" × 44" GAMES.** Two skirmish-size mats side by side make a 30" × 44" table. This size combines the strengths of the two formats below.

**3' × 3' GAMES.** The smaller table favors melee forces. Games are usually faster and more chaotic.

**4' × 4' GAMES.** The standard table gives ranged forces room to excel. Games usually have more tactical positioning and more standoffs.

### [deployment] 0.2 Deployment (PUBLISHED)

The leaders of the two forces make a WILL contest (Section 7.4). The winner chooses one: the deployment order or the deployment zone. In the example below, Player A won the contest and chose the deployment order.

**DEPLOYMENT ORDER.** Player A sets up half their models (round down) in their deployment zone. Then Player B sets up half their models (round down). Then Player A sets up the rest of their models, and Player B does the same. Player A activates first.

**DEPLOYMENT ZONE.** Player B chooses a deployment zone. Player A uses the opposite zone.

If the mission has its own deployment rules, use them instead.

## [model-profiles] 1 Model Profiles (PUBLISHED)

Each model has a profile. The profile lists the model's stats.

### [combat-stats] 1.1 Combat Stats (PUBLISHED)

**SIGNATURE** is the only stat where a lower value is better. For every other stat, a higher value is better.

| Stat | Definition |
|---|---|
| SPEED (SPD) | The maximum distance in inches that the model can move in one Movement action. |
| SIGNATURE (SIG) | The target number (TN) for attacks against this model. A lower SIG makes the model harder to hit: a model with SIG 3 is far harder to hit than a model with SIG 7. |
| ARMOR (ARM) | Damage reduction. Subtract ARM from the hits before you apply wounds. Grunts have ARM 0–1, elites have 2, and armored troops have 3. |
| WOUNDS (W) | The number of wounds the model can take. At 0 wounds, the model is DOWNED (Section 6.5). Most infantry have 1–2, elites have 3–5, and heavily armored elites can have more. |
| ACTION POINTS (AP) | The AP that the model can spend on actions in each activation (Section 3.1). Most models have 2. Knights and elite enemies have 3. |

### [attributes] 1.2 Attributes (PUBLISHED)

A model uses an attribute when it resists an effect, endures a condition, takes a non-combat action, or channels a power. The attribute is the TN for that test. A higher attribute is better, because it makes the test easier to pass.

| Attribute | Used for |
|---|---|
| BODY | Physical toughness. Use it to resist BURNED damage and harsh environments, and for feats of strength. It is also the scatter TN for LOBBED weapons (Section 9.1). |
| MIND | Mental and electronic skill. Use it to resist hacking, jamming and sensor disruption, and for awareness tests. It is the channeling TN for hacking, tech abilities and studied arcane powers. |
| WILL | Mental strength. Use it to resist fear, suppression and morale effects. It is the channeling TN for psychic powers, divine litanies and force-of-will abilities. |

### [baseline-profiles] 1.3 Baseline Profiles (PUBLISHED)

These baselines set the scale for every stat. All profiles are built relative to them.

**Average human.** SPD 5" | SIG 5 | ARM 0 | W 1 | BODY 4 | MIND 4 | WILL 4. Competent but unremarkable. Expect it to fall quickly under focused fire.

### [stat-scale-reference] 1.4 Stat Scale Reference (PUBLISHED)

| Value | SIGNATURE (lower is better) | Attributes (higher is better) |
|---|---|---|
| 1–2 | Legendary. Almost impossible to target. | Negligible. Fails almost every test. |
| 3 | Elite. Hardened veterans and power-armored troops. | Poor. Unreliable under pressure. |
| 4 | Skilled. Trained operatives. | Average. Functional but inconsistent. |
| 5–6 | Average. A baseline human. | Above average. A trained human. |
| 7–8 | Exposed. Large or slow targets. | Strong. Trained elites and augmented troops. |
| 9 | Hit almost every time. Immobile or massive. | Exceptional. Legendary willpower or genius intellect. |

## [dice-resolution] 2 Dice & Resolution (PUBLISHED)

Every roll in the game uses one system. Attacks, tests and Channel rolls all work the same way.

### [the-standard-roll] 2.1 The Standard Roll (PUBLISHED)

- Roll 4d10.
- The situation sets the target number (TN). See Section 2.2.
- Each die that rolls less than the TN scores 1 success.
- Each die that rolls equal to the TN is a critical. It scores 2 successes (Section 2.4).

A success on an attack roll is called a **HIT**.

### [setting-the-tn] 2.2 Setting the TN (PUBLISHED)

| Roll | The TN is |
|---|---|
| Attack roll | The target's SIGNATURE, unless the weapon says otherwise. |
| Skill test | The difficulty of the action, set by the mission or the rule. |
| Attribute test | The tested model's BODY, MIND or WILL. |
| Channel roll | The channeler's WILL or MIND, as the power says. |

> **Playtest note:** Skill tests and attribute tests may merge into one kind of test later.

The attacker's own stats do not set the TN for a standard attack. Traits, weapon keywords and special rules can give ADVANTAGE, rerolls or TN changes. Some rolls use the acting model's own attribute as the TN instead, for example LOBBED weapons and Channel rolls.

### [advantage-disadvantage-dice] 2.3 Advantage & Disadvantage Dice (PUBLISHED)

Some rules give extra dice on a roll. These are ADVANTAGE dice.

1. Add the ADVANTAGE dice to the standard 4, and roll all the dice together.
2. Remove a number of dice equal to the ADVANTAGE. Remove the worst unsuccessful results first.
3. Count successes on the dice that remain.

DISADVANTAGE works the other way: roll the extra dice, then remove the best successful results first. ADVANTAGE and DISADVANTAGE change the odds, but they never change the maximum number of successes.

**Example:** A model with ADVANTAGE 1 rolls 5d10. It removes the worst die, then counts successes on the other 4 dice.

### [critical-hits] 2.4 Critical Hits (PUBLISHED)

A die that rolls exactly the TN is a **critical**. A critical scores 2 successes instead of 1. On an attack roll, a critical is a critical hit.

### [attribute-checks] 2.5 Skill Tests (PUBLISHED)

A model makes a skill test when it tries a non-combat action that needs a roll, such as hacking an objective, breaching a door or giving aid.

- Roll 4d10 against the action's TN.
- If the model scores the required number of successes, the action succeeds as described.
- If it does not, the action fails. Some actions describe a partial success.
- A skill test has no damage step.

*Check* and *save* mean the same as *test*. These rules use *test*.

## [actions-action-points] 3 Actions & Action Points (PUBLISHED)

Almost every action costs 1 or more action points (AP). To take an action, announce which action the model takes. Then follow the steps for that action.

### [action-points] 3.1 Action Points (PUBLISHED)

Each model has an AP value on its profile. When the model activates, it can spend its AP on actions in any order. Unused AP is lost when the activation ends.

### [action-tags] 3.2 Action Tags (PUBLISHED)

Every action has one or more tags. Conditions and special rules use tags to limit or change types of action. For example, "a Movement action" means any action with the Movement tag.

| Tag | Actions |
|---|---|
| Movement | ADVANCE, DODGE, INTERACT, REPOSITION |
| Attack | SHOOT, STRIKE |
| Preparatory | BRACE, OVERWATCH |
| Interact | INTERACT: First Aid, Hack, Operate, Pick Up |
| Channel | CHANNEL: manifest a power or SUSTAIN one |
| Command | COMMAND: swap auras, issue orders |
| Reaction | DODGE, SHOOT, STRIKE |

### [core-actions] 3.3 Core Actions (PUBLISHED)



#### [advance]  Advance (1 AP) [Movement] (PUBLISHED)

The model moves up to its SPEED in inches. Each inch of difficult terrain costs 2" of movement (Section 4.3). The model cannot move through other models or impassable terrain unless it is a FLYER.

#### [brace]  Brace (1 AP) [Preparatory] (PUBLISHED)

Until it moves, this model can attack with HEAVY weapons even if it does not have STRONG.

#### [channel]  Channel (1 AP) [Channel] (PUBLISHED)

The model manifests a power from its profile. Roll 4d10 against the attribute that the power names (WILL or MIND). The power takes effect if the successes equal or exceed its STRAIN. See Section 11: Channeling.

#### [command]  Command (1 AP) [Command, Movement] (PUBLISHED)

The model issues an order or swaps its active aura (Section 12.1).

#### [dodge]  Dodge (1 AP) [Movement, Reaction] (PUBLISHED)

The model makes a BODY test. It moves a number of inches equal to the successes it keeps. As a reaction, DODGE is a contest. If the dodging model scores more successes, it resolves the DODGE first and suffers none of the effects of the other action. Otherwise, the attacker resolves the attack as normal.

#### [interact]  Interact (1 AP) [Interact, Movement] (PUBLISHED)

INTERACT covers many actions, such as First Aid, hacking, operating objectives and picking up items. The model must:

- be within 1" of its target,
- not be within 1" of an enemy model, unless that enemy is the target, and
- be able to take Movement actions.

#### [overwatch]  Overwatch (1 AP) [Preparatory] (PUBLISHED)

Place OVERWATCH tokens next to this model: 2 for a Knight, 1 for any other model. Some rules change this number. For example, Order of the Vigilant gives a Knight 3. A Horde unit can take this action only if it has WATCHER (Section 13.1).

Spend 1 OVERWATCH token to make 1 reaction (Section 7). A model can hold more than one token.

#### [reposition]  Reposition (1 AP) [Movement] (PUBLISHED)

The model changes its stance to standing or PRONE. Then it moves up to half its SPEED in inches, using the ADVANCE rules.

#### [shoot]  Shoot (1 AP) [Attack, Reaction] (PUBLISHED)

The model makes a ranged attack against a visible target in range. See Section 6: Attacks.

#### [strike]  Strike (1 AP) [Attack, Reaction] (PUBLISHED)

The model makes a melee attack against an enemy in base contact. See Section 6: Attacks.

## [terrain-space] 4 Terrain & Space (PUBLISHED)



### [model-volume] 4.0 Model Volume (PUBLISHED)

Every model takes up a fixed volume in space, whatever its pose. The size of its base sets this volume.

> **Playtest note:** Use Infinity silhouette (S) values for volume. 28.5mm bases use S2, 32mm bases use S5, and 40mm bases use S5 or S6, whichever suits the model.

### [line-of-sight] 4.1 Line of Sight (PUBLISHED)

A model has line of sight (LoS) to a target if a straight line can join any part of its volume to any part of the target's volume.

At the table: if a straight line from the attacker's base to any part of the target model does not pass through terrain, LoS exists. When in doubt, look from table level.

### [cover] 4.2 Cover (PUBLISHED)

A model is in cover if it is within 1" of terrain that obstructs the attacker's view of it. Cover gives +1 ARM against ranged attacks, not melee (Section 6.3). Cover ARM stacks with the model's own ARM.

### [difficult-terrain] 4.3 Difficult Terrain (PUBLISHED)

Difficult terrain includes rubble, water and dense undergrowth. Each inch that a model moves through difficult terrain costs 2" of its movement.

### [climbing] 4.4 Climbing (PUBLISHED)

A model can climb during any action in which it moves.

- Measure the climb from the top of the model's volume.
- Each inch climbed costs 2" of movement, as for difficult terrain.
- A model cannot start a climb unless it can end its activation on flat ground.
- The climb is complete when the top of the model's volume is above the edge of the surface. Place the model in base contact with that edge, or as near to it as possible.
- The model can use any remaining SPEED as normal.

### [smoke] 4.5 Smoke (PUBLISHED)

Smoke is a circular template 120mm across, the size of a CD. It is infinitely tall. Smoke blocks all LoS: no model can draw LoS into, out of or through smoke, unless a special rule says otherwise.

- A model with any part of its base on the smoke template is fully inside the smoke.
- Models inside smoke have DISADVANTAGE 1 on all Attack and Interact actions.
- TARGETED overrides smoke: a TARGETED model can be attacked as normal, whatever the smoke. Other effects that need a friendly model's LoS do not work through smoke, unless that model can see through it.

**SMOKE PERSISTENCE.** At the start of each round, the player who placed the smoke rolls 1d10. If the result is equal to or less than the smoke's persistence TN (SMOKE X), the smoke stays for this round. Otherwise, remove the smoke before the round begins.

**SMOKE X** is a weapon keyword. X is the persistence TN: SMOKE 5 stays 50% of the time, and SMOKE 7 stays 70% of the time. This lets smoke-focused builds invest in more reliable cover.

## [facing] 5 Facing (PUBLISHED)

Every model has a facing, which sets its front arc and its rear arc. Facing decides what a model can target, what it can react to, and how attacks from behind affect it.

### [determining-facing] 5.1 Determining Facing (PUBLISHED)

A model's facing is the centerline of its front arc. The front arc is the 180° in front of the model. The rear arc is the other 180°, behind it.

- Humanoid models: the centerline points the way the chest faces.
- Other models: the centerline points the way the head faces.
- Unclear cases, such as vehicles, turrets and unusual sculpts: agree with your opponent during setup.

A model keeps its facing until a move or a pivot changes it (Section 5.3). When a model moves, it can change its facing freely at the end of the move.

### [front-arc-rules] 5.2 Front Arc Rules (PUBLISHED)

- A model can draw LoS only to targets in its front arc, unless a special rule says otherwise.
- A model can attack only models in its front arc.
- A model can react only to actions by models in its front arc, unless the rear arc rules apply (Section 5.3).

### [rear-arc-rules] 5.3 Rear Arc Rules (PUBLISHED)

An attack from the target's rear arc adds 1 to the weapon's PEN for that attack. A weapon without PEN counts as PEN 1.

**REACTING TO THE REAR ARC.** A model can react to a model in its rear arc only if both of these are true:

- The triggering model is within 8" of the reacting model.
- The triggering model does not have SHROUD.

If both are true, the reacting model may pivot before it resolves its reaction. The pivot is free, but the model still pays for the reaction as normal (Section 7.2). After the pivot, the triggering model must be in the reacting model's front arc. The new facing stays after the reaction resolves.

A rear arc reaction has DISADVANTAGE 1, for the haste and confusion of a threat from behind.

**Example:** Player A moves a weak model into the rear arc of Player B's elite. Player B reacts, and the elite pivots to face it. Now the elite faces away from Player A's main threat. In its next activation, that threat approaches from the elite's new rear arc.

## [attacks] 6 Attacks (PUBLISHED)



### [attack-resolution-sequence] 6.1 Attack Resolution Sequence (PUBLISHED)

| Step | Action |
|---|---|
| 1 | Declare the target. Check that the target is in the attacker's front arc and in range. For a ranged attack, check LoS. For a melee attack, check base contact. |
| 2 | Check for reactions (Section 7). If a model reacts, resolve the contest (Section 7.4). |
| 3 | Roll 4d10, plus any ADVANTAGE or DISADVANTAGE dice, against the target's SIGNATURE (or the weapon's TN, if it has one). |
| 4 | Count the hits. A die equal to the TN is a critical: 2 hits. |
| 5 | Apply weapon keywords that change hits or damage, such as BRUTAL and PEN. |
| 6 | Subtract the target's ARM from the hits. The remaining hits are wounds. |
| 7 | Apply the wounds. A model at 0 wounds is DOWNED. Any further damage to a DOWNED model makes it a CASUALTY. |

### [ranged-attacks] 6.2 Ranged Attacks (PUBLISHED)

- The attacker must have LoS to the target.
- The target must be within the weapon's range, if the weapon lists one (Section 8.1).
- The target must be in the attacker's front arc.
- The target must not be within 1" of friendly models.
- The target's SIGNATURE sets the TN.
- Cover gives the target +1 ARM (Section 4.2).

### [melee-attacks] 6.3 Melee Attacks (PUBLISHED)

- The attacker must be within 1" of the target.
- Melee attacks do not bypass ARM: subtract the target's ARM, as for any attack. Cover gives no ARM against melee.
- The target can react with a STRIKE or a DODGE (Section 7.3).

### [applying-damage] 6.4 Applying Damage (PUBLISHED)

Subtract the target's ARM from the hits. Each hit that remains deals 1 wound. Only the BRUTAL keyword makes a weapon deal extra damage.

### [downed-casualties] 6.5 Downed & Casualties (PUBLISHED)

A model at 0 wounds is DOWNED. A DOWNED model cannot activate or react, and conditions do not affect it. It stays on the table and can be targeted. Any damage to a DOWNED model makes it a CASUALTY: remove it from play.

At the end of each round, every model that is still DOWNED becomes a CASUALTY.

**FIRST AID.** A friendly model in base contact with a DOWNED model can take the INTERACT action to give First Aid. The DOWNED model returns to 1 wound. Dedicated healer profiles have stronger recovery tools.

**ACTIVATING AFTER FIRST AID.** If a model became DOWNED while it still had its READY token, it gets a SPENT token when it recovers.

## [reactions] 7 Reactions (PUBLISHED)



### [when-to-react] 7.1 When to React (PUBLISHED)

A model can declare a reaction when:

- it is the target of a STRIKE,
- it is READY or has an OVERWATCH token, and it sees an enemy model take an action in its front arc,
- it is READY or has an OVERWATCH token, and it is the target of a SHOOT action, or
- it is READY or has an OVERWATCH token, and an enemy in its rear arc meets the rear arc conditions (Section 5.3).

### [who-can-react] 7.2 Who Can React (PUBLISHED)

| Model state | Can it react? |
|---|---|
| READY (has not activated) | Yes. Replace its READY token with a SPENT token. It loses 1 AP in its activation. |
| Has an OVERWATCH token | Yes. Remove 1 OVERWATCH token. |
| Not READY and no OVERWATCH tokens | No. |
| Horde unit | Only by spending an OVERWATCH token (Section 13.1). |

### [reaction-types] 7.3 Reaction Types (PUBLISHED)



#### [reaction-types-shoot]  Shoot (PUBLISHED)

Declare a ranged attack against the triggering model. Resolve both actions as a contest (Section 7.4).

#### [reaction-types-strike]  Strike (PUBLISHED)

Declare a melee attack against the triggering model. Resolve both actions as a contest (Section 7.4).

#### [resolving-dodge-vs-shoot]  Resolving Dodge vs Shoot (PUBLISHED)

Roll 4d10 against the dodging model's own BODY.

- If the dodging model scores more successes, it moves that many inches at once, in any direction. The attack then resolves against its new position. If the model reaches cover, it gains cover ARM. If it leaves the attacker's LoS, the attack misses.
- If the attacker wins, the hits resolve as normal. Then the dodging model moves, if it survives.

#### [resolving-dodge-vs-strike]  Resolving Dodge vs Strike (PUBLISHED)

Roll 4d10 against the dodging model's own BODY.

- If the dodging model scores more successes, it moves up to that many inches at once, away from the attacker. If the attacker can no longer reach it, the attack misses.
- If the attacker wins, the hits resolve as normal. Then the dodging model moves, if it survives.

### [resolving-contests] 7.4 Resolving Contests (PUBLISHED)

When a reaction starts a contest, both models roll at the same time. The model with more successes resolves its action first. Then the other model resolves its action, if it can.

**TIES.** If both models score the same number of successes, the model with the highest successful die goes first. If that is also a tie, the activating model goes first. The activating model is the model whose action triggered the reaction.

Order matters, because the second action resolves in the situation that the first action leaves. If the first action makes the second action impossible, the second action does not resolve.

**Example:** A model dodges a shot and wins the contest. The dodge resolves first, and the model moves into cover. The shot then resolves against the model's new position, and the model gets +1 ARM from cover.

## [weapon-keywords-range] 8 Weapon Keywords & Range (PUBLISHED)

Weapon keywords make each weapon distinct. Every keyword works inside the attack sequence (Section 6.1). No keyword adds a separate resolution system.

### [range] 8.1 Range (PUBLISHED)

A ranged weapon can list a minimum range, a maximum range, or both. The weapon can target only models beyond its minimum range and within its maximum range. If a weapon lists no range, its range is unlimited: only LoS limits it.

### [keyword-reference] 8.2 Keyword Reference (PUBLISHED)

{{terms:ACCURATE (X)|ANTI-(X)|BLAST (X)|BRUTAL (X)|BURN (X)|CLEAVE (X)|COMBO|CUMBERSOME|GUIDED|HEADSHOT|HEAVY|IMBUED|INDIRECT|LOBBED|MUNITIONS (X)|PARRY|PEN (X)|PINNING (X)|RANGE (X)|REACH (X)|SCATTER (X)|SCATTER TWICE (X)|SHIELD|SILENT|SMOKE|STUN (X)|SWEEP (X)|TEMPLATE (B)|TEMPLATE (L)|TEMPLATE (S)|VOLATILE}}

## [blast-scatter] 9 Blast & Scatter (PUBLISHED)



### [scatter-resolution] 9.1 Scatter Resolution (PUBLISHED)

1. Choose a target model or a point on the table. Place an impact marker there.
2. Roll 4d10 against the weapon's TN, or against the attacker's BODY if the weapon is LOBBED. Count the successes.
3. The marker scatters 4", minus 1" for each success.
   - 0 successes: the marker scatters 4" in a direction that the opponent chooses.
   - 4 or more successes: a direct hit. The marker does not move.
4. If the target dodges, the scatter still starts from the original point. After all reactions resolve, every model in the blast is affected.

### [blast-damage] 9.2 Blast Damage (PUBLISHED)

When the landing point is set, every model in the blast is affected. A BLAST weapon deals the fixed number of hits on its profile. ARM applies as normal. PEN and BRUTAL apply to BLAST weapons as normal.

**SHROUD AND BLAST.** A model with SHROUD keeps the +1 ARM from cover.

> **Design note:** BLAST weapons saturate an area instead of aiming at a model. Scatter, ARM and SHROUD keep them in check.

## [conditions] 10 Conditions (PUBLISHED)

Tokens on the model's base track its conditions. A model cannot have the same condition twice: for example, a model cannot have two PINNED tokens. Different conditions stack freely.

{{conditions}}

**†** HACKED and JAMMED affect only models with the HACKABLE keyword. Some high-end equipment gives this keyword as a tradeoff. Only Hacker profiles can apply these conditions.

### [stealth-extended-rules] 10.1 Shroud (PUBLISHED)

Check SHROUD at the end of each action, not at the end of the activation. If a model has SHROUD at the end of an action, it had SHROUD for that whole action.

- A model gains SHROUD when it ends an action in cover and not in base contact with an enemy model.
- A model with SHROUD cannot be the target of a ranged attack. Enemies cannot react to it, unless its own action breaks SHROUD.
- A model with SHROUD gains +1 ARM against BLAST weapons. This stacks with cover ARM.
- TARGETED removes SHROUD at once.
- Firing a non-SILENT weapon breaks SHROUD. The model can regain SHROUD with a later action that ends in cover.
- A model with SHROUD that enters an enemy's rear arc cannot trigger a rear arc reaction (Section 5.3).

**Example:** A model with 2 AP fires a non-SILENT weapon and loses SHROUD. It spends its second AP to move into cover. It regains SHROUD at the end of that action.

## [channeling] 11 Channeling (PUBLISHED)

Channeling covers every power that uses a model's mental attributes: psychic abilities, arcane spells, divine litanies, hacking attacks and tech abilities. All channeled powers use the same rules.

### [channel-action] 11.1 Channel Action (PUBLISHED)

A model spends 1 AP to take the CHANNEL action. It chooses a power from its profile and rolls 4d10 against the attribute that the power names (WILL or MIND). The power's STRAIN sets the number of successes it needs.

### [strain] 11.2 Strain (PUBLISHED)

Every channeled power has a STRAIN value. The power takes effect only if the channeler scores successes equal to or greater than its STRAIN. A higher STRAIN means a harder, more powerful ability.

| STRAIN | Successes needed | Chance at WILL or MIND 6 |
|---|---|---|
| 1 | 1 or more | About 97%. Trivial for trained channelers. |
| 2 | 2 or more | About 85%. Reliable workhorse powers. |
| 3 | 3 or more | About 58%. A real gamble. |
| 4 | 4 or more | About 29%. Dramatic and high-risk. |
| 5 | 5 or more | About 9%. Desperate. |

### [perilous-acts] 11.3 Perilous Acts (PUBLISHED)

If a Channel roll scores 0 successes, it is a **Perilous Act**:

- the power fails,
- the channeler takes 1 wound, which bypasses ARM, and
- the channeler gains STUNNED.

The backlash can be psychic, arcane or a system overload, depending on the source of the power.

### [contested-channels] 11.4 Contested Channels (PUBLISHED)

An enemy that is the target of an offensive power can contest it. The target rolls 4d10 against the attribute that the power names: usually WILL for psychic effects and MIND for hacking. Resolve the contest as in Section 7.4.

### [maintaining-powers] 11.5 Sustaining Powers (PUBLISHED)

Some powers can be sustained after the round in which they are manifested. A sustained power stays active while the channeler spends 1 AP in each of its activations to SUSTAIN it. Sustaining needs no roll: the AP is the cost of focus. If the channeler cannot or does not spend the AP, the power ends at once. The power also ends if the channeler is DOWNED.

### [channeling-attributes] 11.6 Channeling Attributes (PUBLISHED)

| Attribute | Source and theme |
|---|---|
| WILL | Psychic powers, divine litanies and force-of-personality abilities. The channeler forces its will on reality. |
| MIND | Hacking, tech abilities and studied arcane magic. The channeler applies intellect and training. |

A profile can have powers that use each attribute. Each power names the attribute it uses.

## [auras] 12 Auras (PUBLISHED)

Some models give passive effects to nearby friendly models. These effects are aura traits on the model's profile.

### [aura-rules] 12.1 Aura Rules (PUBLISHED)

An aura is a passive trait with a listed range. Every friendly model within that range gets the aura's effect. An aura needs no roll and no AP. It is active while its model is on the table and not DOWNED.

**SWITCHING AURAS.** A model with more than one aura can have only one aura active at a time. It can take the COMMAND action (1 AP) to change which aura is active. Because COMMAND has the Interact tag, PINNED models cannot swap auras, and armor with DISADVANTAGE on Interact actions applies that penalty.

**Example:** A Knight in Breacher armor has two litanies. Swapping between them costs 1 AP and has DISADVANTAGE because of the armor's bulk. The player must choose between spending AP on combat and changing the aura to suit the situation.

## [horde-rules] 13 Horde Rules (PUBLISHED)

> **Playtest note:** Full Horde activation and scaling rules wait for playtesting. Use these baseline rules until then.

### [horde-profile] 13.1 Horde Profile (PUBLISHED)

- Horde units are never DOWNED. A Horde unit at 0 wounds is slain.
- Horde units cannot take the OVERWATCH action unless they have WATCHER. A Horde unit reacts only by spending an OVERWATCH token.

### [horde-activations] 13.2 Horde Activations (PUBLISHED)

Most Horde units have 2 AP. Horde units activate in order of threat value, highest first. They alternate activations with the players, as if the Horde were a player. SWARM units with the same profile activate together as one group, and resolve their actions at the same time.

### [horde-behavior] 13.3 Horde Behavior (PUBLISHED)

Each Horde unit takes the action that is worst for the players. Play Horde units as competent but not all-knowing.

- Melee units take the shortest path to the Knights and avoid terrain hazards.
- Ranged units move to get Knights in range, and stay in cover where they can.
- Horde units take cover when they can. They stop before they step around a corner into the open.
- When they move, they take the safest and shortest route available.

Horde units do not:

- change their movement to avoid setting off a mine,
- move into hazardous terrain on purpose, or
- attack a model that is not an immediate threat to them in preference to one that is.

## [token-reference] 14 Token Reference (PUBLISHED)

Place each token on or next to its model's base, so that it is clear which model it belongs to.

| Token | Meaning |
|---|---|
| READY | The model has not activated this round. Remove it when the model activates or reacts. |
| SPENT | The model reacted before it activated. It loses 1 AP in its activation this round. |
| OVERWATCH | The model took the OVERWATCH action, or got a free token for uneven model counts. Remove 1 token each time the model uses one to react. |
| PINNED | See Section 10. |
| STUNNED | See Section 10. |
| BURNED | A model can have more than one. Each token is one active source of fire. See Section 10. |
| BLIND | See Section 10. |
| TARGETED | See Section 10. |
| HACKED | See Section 10. |
| JAMMED | See Section 10. |
| PRONE, HUNKERED, INSPIRED, SHROUD | See Section 10. |
| DOWNED | The model is at 0 wounds. See Section 6.5. |
| Impact marker | Marks where a BLAST weapon lands during scatter. See Section 9. |

## [appendix-a-void-knight-armor-tiers]  Appendix A: Void Knight Armor Tiers (PUBLISHED)

Void Knights are elite warriors in powered armor. Every Knight has the same base attributes: BODY 6, MIND 6, WILL 6. A Knight's armor sets its base combat stats. An Order can change one attribute or give a special trait.

{{armor}}

A strike team has 3 Knights. Heavier teams are more durable but struggle with objectives. Lighter teams are fast and good at missions, but fragile under sustained fire. Mixed teams cover more roles but expose individual weaknesses.

## [quick-reference]  Quick Reference (PUBLISHED)



### [attack-sequence]  Attack Sequence (PUBLISHED)

Declare the target (front arc, plus LoS or base contact) → Check for reactions → Roll 4d10 against SIGNATURE → Count hits (a die equal to the TN = 2 hits) → Apply keywords → Subtract ARM → Apply wounds

### [scatter-sequence]  Scatter Sequence (PUBLISHED)

Roll 4d10 against the weapon's TN (BODY if LOBBED) → Each success = 1" less scatter → 0 successes = 4" in a direction the opponent chooses → 4 or more successes = direct hit

### [channel-sequence]  Channel Sequence (PUBLISHED)

Choose a power → Roll 4d10 against WILL or MIND → Successes ≥ STRAIN = the power works → 0 successes = Perilous Act (1 wound, STUNNED) → Offensive powers can be contested

### [reaction-contest]  Reaction Contest (PUBLISHED)

Both roll → More successes resolves first → Tie: highest successful die goes first → Still tied: the activating model goes first → The second action resolves if it still can

### [stealth-check]  Shroud Check (PUBLISHED)

Check at the end of each action. In cover and not in base contact with an enemy = SHROUD. Fires a non-SILENT weapon = SHROUD lost. TARGETED = SHROUD lost. SHROUD gives +1 ARM against BLAST.

### [rear-arc-reaction]  Rear Arc Reaction (PUBLISHED)

Triggering model within 8" and without SHROUD = may pivot (free), then react with DISADVANTAGE 1. The new facing stays after the reaction.

### [smoke-persistence]  Smoke Persistence (PUBLISHED)

Start of each round: roll 1d10. Result ≤ X (SMOKE X) = the smoke stays. Result > X = remove the smoke.

### [downed]  Downed (PUBLISHED)

0 wounds = DOWNED. Cannot act or react. Can be targeted: any damage = CASUALTY. First Aid (INTERACT) restores 1 wound. End of round: every DOWNED model becomes a CASUALTY.

### [maintain]  Sustain (PUBLISHED)

Spend 1 AP in each activation to SUSTAIN an active power. No roll. The power ends if the AP is not spent or the channeler is DOWNED.
