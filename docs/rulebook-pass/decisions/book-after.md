
## [game-setup] 0 Game Setup (PUBLISHED)

A game lasts the number of rounds that the mission sets. A round ends when every model has activated and all actions are resolved.

**READY TOKENS.** At the start of each round, give each model a READY token. The token shows that the model has not activated this round. Remove the READY token when the model activates or reacts. A model that reacts while READY gets a SPENT token ({{sec:who-can-react}}).

**ACTIVATION ORDER.** The player with fewer models chooses to go first or second. The first player activates one model and spends its AP on actions. Then the second player activates one model. The players alternate until every model has activated.

**UNEVEN ACTIVATIONS (PvE).** When one side has no activations left in a round, the other side makes its remaining activations one after another. No one gets free tokens.

**UNEVEN ACTIVATIONS (PvP).** If one player has fewer activations than the other in a round, that player gets 1 free OVERWATCH token for each activation they are short. When one of their models ends its activation, they can give it any of these tokens. This costs no AP, and is allowed even if the model took the OVERWATCH action.

**ROUNDING.** If a rule tells you to round a value, always round down.

**1d5.** Roll 1d10, halve the result and round up, for a result of 1 to 5. This is the only exception to rounding down.

### [table-setup] 0.1 Table Setup (PUBLISHED)

Set up a 3' × 3' or 4' × 4' table with dense terrain. Include terrain that models can climb. Include open, exposed spaces and tight, closed-in spaces. Variety matters more than looks.

**30" × 44" GAMES.** Two skirmish-size mats side by side make a 30" × 44" table. This size combines the strengths of the two formats below.

**3' × 3' GAMES.** The smaller table favors melee forces. Games are usually faster and more chaotic.

**4' × 4' GAMES.** The standard table gives ranged forces room to excel. Games usually have more tactical positioning and more standoffs.

### [deployment] 0.2 Deployment (PUBLISHED)

The leaders of the two forces make a WILL contest ({{sec:resolving-contests}}). The winner chooses one: the deployment order or the deployment zone. In the example below, Player A won the contest and chose the deployment order.

**DEPLOYMENT ORDER.** Player A sets up half their models (round down) in their deployment zone. Then Player B sets up half their models (round down). Then Player A sets up the rest of their models, and Player B does the same.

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
| WOUNDS (W) | The number of wounds the model can take. At 0 wounds, the model is DOWNED ({{sec:downed-casualties}}). Most infantry have 1–2, elites have 3–5, and heavily armored elites can have more. |
| ACTION POINTS (AP) | The AP that the model can spend on actions in each activation ({{sec:action-points}}). Most models have 2. Knights and elite enemies have 3. |

### [attributes] 1.2 Attributes (PUBLISHED)

A model uses an attribute when it resists an effect, endures a condition, takes a non-combat action, or channels a power. The attribute is the TN for that test. A higher attribute is better, because it makes the test easier to pass.

| Attribute | Used for |
|---|---|
| BODY | Physical toughness. Use it to resist BURNED damage and harsh environments, and for feats of strength. It is also the scatter TN for LOBBED weapons ({{sec:scatter-resolution}}). |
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
- The situation sets the target number (TN). See {{sec:setting-the-tn}}.
- Each die that rolls less than the TN scores 1 success.
- Each die that rolls equal to the TN is a critical. It scores 2 successes ({{sec:critical-hits}}).

A success on an attack roll is called a **HIT**.

A test **passes** if it scores at least 1 success, unless the rule asks for more.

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
2. Remove a number of dice equal to the ADVANTAGE: failed dice first, then single successes, then criticals.
3. Count successes on the dice that remain.

DISADVANTAGE works the other way: roll the extra dice, then remove criticals first, then single successes, then failed dice. ADVANTAGE and DISADVANTAGE change the odds, but they never change the maximum number of successes.

ADVANTAGE and DISADVANTAGE on the same roll cancel one for one. For example, ADVANTAGE 2 and DISADVANTAGE 1 give ADVANTAGE 1.

**Example:** A model with ADVANTAGE 1 rolls 5d10. It removes the worst die, then counts successes on the other 4 dice.

### [critical-hits] 2.4 Critical Hits (PUBLISHED)

A die that rolls exactly the TN is a **critical**. A critical scores 2 successes instead of 1. On an attack roll, a critical is a critical hit.

### [attribute-checks] 2.5 Skill Tests (PUBLISHED)

A model makes a skill test when it tries a non-combat action that needs a roll, such as hacking an objective, breaching a door or giving aid.

- Roll 4d10 against the action's TN.
- If the model scores the required number of successes (1, unless the action says otherwise), the action succeeds as described.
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
| Movement | ADVANCE, COMMAND, DODGE, INTERACT, REPOSITION |
| Attack | SHOOT, STRIKE |
| Preparatory | BRACE, OVERWATCH |
| Interact | INTERACT: First Aid, Hack, Operate, Pick Up |
| Channel | CHANNEL: manifest a power or SUSTAIN one |
| Command | COMMAND: swap auras, issue orders |
| Reaction | DODGE, SHOOT, STRIKE |

### [core-actions] 3.3 Core Actions (PUBLISHED)



#### [advance]  Advance (1 AP) [Movement] (PUBLISHED)

The model moves up to its SPEED in inches. Each inch of difficult terrain costs 2" of movement ({{sec:difficult-terrain}}). The model cannot move through other models or impassable terrain unless it is a FLYER.

#### [brace]  Brace (1 AP) [Preparatory] (PUBLISHED)

Until it moves, this model can attack with HEAVY weapons even if it does not have STRONG.

#### [channel]  Channel (1 AP) [Channel] (PUBLISHED)

The model manifests a power from its profile. Roll 4d10 against the attribute that the power names (WILL or MIND). The power takes effect if the successes equal or exceed its STRAIN. See {{sec:channeling}}: Channeling.

#### [command]  Command (1 AP) [Command, Movement] (PUBLISHED)

The model issues an order or swaps its active aura ({{sec:aura-rules}}).

#### [dodge]  Dodge (1 AP) [Movement, Reaction] (PUBLISHED)

The model makes a BODY test and moves up to 1" for each success. As a reaction, DODGE is a contest against the triggering action ({{sec:reaction-types}}).

#### [interact]  Interact (1 AP) [Interact, Movement] (PUBLISHED)

INTERACT covers many actions, such as First Aid, hacking, operating objectives and picking up items. The model must:

- be within 1" of its target,
- not be within 1" of an enemy model, unless that enemy is the target, and
- be able to take Movement actions.

#### [overwatch]  Overwatch (1 AP) [Preparatory] (PUBLISHED)

Place OVERWATCH tokens next to this model: 2 for a Knight, 1 for any other model. Some rules change this number. For example, Order of the Vigilant gives a Knight 3. A HORDE model can take this action only if it has WATCHER ({{sec:horde-profile}}).

Spend 1 OVERWATCH token to make 1 reaction ({{sec:reactions}}). A model can hold more than one token. Remove any unused OVERWATCH tokens at the start of the model's next activation.

#### [reposition]  Reposition (1 AP) [Movement] (PUBLISHED)

The model changes its stance to standing or PRONE. Then it moves up to half its SPEED in inches, using the ADVANCE rules.

#### [shoot]  Shoot (1 AP) [Attack, Reaction] (PUBLISHED)

The model makes a ranged attack against a visible target in range. See {{sec:attacks}}: Attacks.

#### [strike]  Strike (1 AP) [Attack, Reaction] (PUBLISHED)

The model makes a melee attack against an enemy in its melee range ({{sec:melee-attacks}}). See {{sec:attacks}}: Attacks.

## [terrain-space] 4 Terrain & Space (PUBLISHED)



### [model-volume] 4.0 Model Volume (PUBLISHED)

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

### [line-of-sight] 4.1 Line of Sight (PUBLISHED)

A model has line of sight (LoS) to a target if a straight line can join any part of its volume to any part of the target's volume, without passing through terrain or another model's volume.

- Models block LoS, friendly and enemy alike. A model blocks LoS only where its volume is in the way, so a short model may not block LoS to a tall one.
- A model in the way never gives cover.
- Use volumes, never sculpts. A raised weapon or a banner outside the volume does not block LoS, and seeing it does not give LoS.

When in doubt, look from table level.

### [cover] 4.2 Cover (PUBLISHED)

A model is in cover if it is within 1" of terrain that obstructs the attacker's view of it. Cover gives +1 ARM against ranged attacks, not melee ({{sec:melee-attacks}}). Cover ARM stacks with the model's own ARM.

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

A model keeps its facing until a move or a pivot changes it ({{sec:rear-arc-rules}}). When a model moves, it can change its facing freely at the end of the move.

### [front-arc-rules] 5.2 Front Arc Rules (PUBLISHED)

- A model can draw LoS only to targets in its front arc, unless a special rule says otherwise.
- A model can attack only models in its front arc.
- A model can react only to actions by models in its front arc, unless the rear arc rules apply ({{sec:rear-arc-rules}}).

### [rear-arc-rules] 5.3 Rear Arc Rules (PUBLISHED)

An attack from the target's rear arc adds 1 to the weapon's PEN for that attack. A weapon without PEN counts as PEN 1.

**REACTING TO THE REAR ARC.** A model can react to a model in its rear arc only if both of these are true:

- The triggering model is within 8" of the reacting model.
- The triggering model does not have SHROUD.

If both are true, the reacting model may pivot before it resolves its reaction. The pivot is free, but the model still pays for the reaction as normal ({{sec:who-can-react}}). After the pivot, the triggering model must be in the reacting model's front arc. The new facing stays after the reaction resolves.

A rear arc reaction has DISADVANTAGE 1, for the haste and confusion of a threat from behind.

**Example:** Player A moves a weak model into the rear arc of Player B's elite. Player B reacts, and the elite pivots to face it. Now the elite faces away from Player A's main threat. In its next activation, that threat approaches from the elite's new rear arc.

## [attacks] 6 Attacks (PUBLISHED)



### [attack-resolution-sequence] 6.1 Attack Resolution Sequence (PUBLISHED)

| Step | Action |
|---|---|
| 1 | Declare the target. Check that the target is in the attacker's front arc and in range. For a ranged attack, check LoS. For a melee attack, check that the target is in melee range ({{sec:melee-attacks}}). |
| 2 | Check for reactions ({{sec:reactions}}). If a model reacts, resolve the contest ({{sec:resolving-contests}}). |
| 3 | Roll 4d10, plus any ADVANTAGE or DISADVANTAGE dice, against the target's SIGNATURE (or the weapon's TN, if it has one). |
| 4 | Count the hits. A die equal to the TN is a critical: 2 hits. |
| 5 | Apply weapon keywords that change hits or ARM, such as HEADSHOT and PEN. |
| 6 | Subtract the target's ARM from the hits. The remaining hits are wounds. If at least 1 wound remains, add the weapon's BRUTAL wounds. |
| 7 | Apply the wounds. A model at 0 wounds is DOWNED. Any further damage to a DOWNED model makes it a CASUALTY. |

### [ranged-attacks] 6.2 Ranged Attacks (PUBLISHED)

- The attacker must have LoS to the target.
- The target must be within the weapon's range, if the weapon lists one ({{sec:range}}).
- The target must be in the attacker's front arc.
- The target must not be within 1" of a model that is friendly to the attacker.
- The target's SIGNATURE sets the TN.
- Cover gives the target +1 ARM ({{sec:cover}}).

### [melee-attacks] 6.3 Melee Attacks (PUBLISHED)

- A model's **melee range** is 1", or X" with a REACH (X) weapon. The target must be in the attacker's melee range and front arc.
- Melee attacks do not bypass ARM: subtract the target's ARM, as for any attack. Cover gives no ARM against melee.
- The target can always react with a STRIKE or a DODGE, at no cost ({{sec:when-to-react}}).

### [applying-damage] 6.4 Applying Damage (PUBLISHED)

Subtract the target's ARM from the hits. Each hit that remains deals 1 wound. Only the BRUTAL keyword makes a weapon deal extra damage.

### [downed-casualties] 6.5 Downed & Casualties (PUBLISHED)

A model at 0 wounds is DOWNED. A DOWNED model cannot activate or react, and conditions do not affect it. It stays on the table and can be targeted. Any damage to a DOWNED model makes it a CASUALTY: remove it from play.

At the end of each round, every model that is still DOWNED becomes a CASUALTY.

**FIRST AID.** A friendly model within 1" of a DOWNED model can take the INTERACT action to give First Aid. No test is needed. The DOWNED model returns to 1 wound.

**HEALING.** A model with HEALING (X) can heal a DOWNED model instead. It restores 1 wound per success, minimum 1, so it is never worse than First Aid.

**ACTIVATING AFTER FIRST AID.** If a model became DOWNED while it still had its READY token, it gets a SPENT token when it recovers.

## [reactions] 7 Reactions (PUBLISHED)



### [when-to-react] 7.1 When to React (PUBLISHED)

**AGAINST A STRIKE.** Any model that is the target of a STRIKE can react with a STRIKE or a DODGE. This includes HORDE models. The reaction is free: it needs no READY or OVERWATCH token, and it costs no AP. The arc rules still apply ({{sec:front-arc-rules}}).

**OTHER REACTIONS.** A model that is READY or has an OVERWATCH token can declare a reaction when:

- it sees an enemy model take an action in its front arc,
- it is the target of a SHOOT action, or
- an enemy in its rear arc meets the rear arc conditions ({{sec:rear-arc-rules}}).

### [who-can-react] 7.2 Who Can React (PUBLISHED)

| Model state | Can it react? |
|---|---|
| Target of a STRIKE | Yes, with a STRIKE or a DODGE. It costs nothing ({{sec:when-to-react}}). |
| Has an OVERWATCH token | Yes. Remove 1 OVERWATCH token. A model that has a token must spend it, even if it is READY. |
| READY (has not activated), no OVERWATCH token | Yes. Replace its READY token with a SPENT token. It loses 1 AP in its activation. |
| Not READY and no OVERWATCH tokens | No. |
| HORDE model | Only against a STRIKE, or by spending an OVERWATCH token ({{sec:horde-profile}}). |

### [reaction-types] 7.3 Reaction Types (PUBLISHED)



#### [reaction-types-shoot]  Shoot (PUBLISHED)

Declare a ranged attack against the triggering model. Resolve both actions as a contest ({{sec:resolving-contests}}).

#### [reaction-types-strike]  Strike (PUBLISHED)

Declare a melee attack against the triggering model. Resolve both actions as a contest ({{sec:resolving-contests}}).

#### [resolving-dodge-vs-shoot]  Resolving Dodge vs Shoot (PUBLISHED)

Roll 4d10 against the dodging model's own BODY. This is a contest ({{sec:resolving-contests}}).

- If the dodging model wins, the DODGE succeeds. The model moves up to 1" per success at once, in any direction. The attack then resolves against its new position. If the model reaches cover, it gains cover ARM. If it leaves the attacker's LoS, the attack misses.
- If the attacker wins, the hits resolve first. Then the dodging model moves, if it survives.

#### [resolving-dodge-vs-strike]  Resolving Dodge vs Strike (PUBLISHED)

Roll 4d10 against the dodging model's own BODY. This is a contest ({{sec:resolving-contests}}).

- If the dodging model wins, the DODGE succeeds. The model moves up to 1" per success at once, away from the attacker. If it leaves the attacker's melee range, the attack misses.
- If the attacker wins, the hits resolve first. Then the dodging model moves, if it survives.

### [resolving-contests] 7.4 Resolving Contests (PUBLISHED)

When a reaction starts a contest, both models roll at the same time. The model with more successes **wins the contest**. If both score the same, the model with the highest successful die wins. If that is also equal, the activating model wins. The activating model is the model whose action triggered the reaction.

The winner resolves its action first. Then the other model resolves its action, if it can. The second action resolves in the situation that the first action leaves: if the first action makes the second action impossible, the second action does not resolve.

A DODGE **succeeds** if the dodging model wins the contest. It moves first, and the attack then resolves against its new position. If the attacker wins, the attack resolves first, and the dodging model moves afterwards if it survives.

**Example:** A model dodges a shot and wins the contest. The dodge resolves first, and the model moves into cover. The shot then resolves against the model's new position, and the model gets +1 ARM from cover.

## [weapon-keywords-range] 8 Weapon Keywords & Range (PUBLISHED)

Weapon keywords make each weapon distinct. Every keyword works inside the attack sequence ({{sec:attack-resolution-sequence}}). No keyword adds a separate resolution system.

### [range] 8.1 Range (PUBLISHED)

A ranged weapon can list a minimum range, a maximum range, or both. The weapon can target only models beyond its minimum range and within its maximum range. If a weapon lists no range, its range is unlimited: only LoS limits it.

### [keyword-reference] 8.2 Keyword Reference (PUBLISHED)

{{terms:ACCURATE (X)|ANTI-(X)|BLAST (X)|BRUTAL (X)|BURN (X)|CLEAVE (X)|COMBO|CUMBERSOME|GUIDED|HEADSHOT|HEAVY|IMBUED|INDIRECT|LOBBED|MUNITIONS (X)|PARRY|PEN (X)|PINNING (X)|RANGE (X)|REACH (X)|SCATTER (X)|SCATTER TWICE (X)|SHIELD|SILENT|SMOKE (X)|STUN (X)|SWEEP (X)|TEMPLATE (B)|TEMPLATE (L)|TEMPLATE (S)|VOLATILE}}

## [blast-scatter] 9 Blast & Scatter (PUBLISHED)



### [scatter-resolution] 9.1 Scatter Resolution (PUBLISHED)

1. Choose a target model or a point on the table. Place an impact marker there.
2. Roll 4d10 against the weapon's SCATTER value (SCATTER X), or against the attacker's BODY if the weapon is LOBBED.
3. For each failed die, the marker scatters 1" (2" for SCATTER TWICE). All of it goes in one random direction: roll a d10 and use it as a pointer, or use a scatter template. If no die fails, it is a direct hit: the marker does not move.
4. If the target dodges, the scatter still starts from the original point. After all reactions resolve, every model in the blast is affected.

### [blast-damage] 9.2 Blast Damage (PUBLISHED)

When the landing point is set, every model in the blast is affected. A BLAST weapon deals the fixed number of hits on its profile. ARM applies as normal. PEN and BRUTAL apply to BLAST weapons as normal.

**SHROUD AND BLAST.** A model with SHROUD gains +1 ARM against BLAST weapons. This stacks with cover ({{sec:stealth-extended-rules}}).

> **Design note:** BLAST weapons saturate an area instead of aiming at a model. Scatter, ARM and SHROUD keep them in check.

## [conditions] 10 Conditions (PUBLISHED)

Tokens on the model's base track its conditions. A model can have more than one token of the same condition: for example, PINNING 2 gives 2 PINNED tokens. The **Removed by** column says when tokens come off. Different conditions stack freely.

{{conditions}}

**†** HACKED and JAMMED affect only models with the HACKABLE keyword. Some high-end equipment gives this keyword as a tradeoff. Only Hacker profiles can apply these conditions.

### [stealth-extended-rules] 10.1 Shroud (PUBLISHED)

Check SHROUD at the end of each action, not at the end of the activation. If a model has SHROUD at the end of an action, it had SHROUD for that whole action.

- Only a model with STEALTH can have SHROUD. It deploys with SHROUD, and gains it again when it ends an action in cover and not in base contact with an enemy model.
- A model with SHROUD cannot be the target of a ranged attack. Enemies cannot react to it, unless its own action breaks SHROUD.
- A model with SHROUD gains +1 ARM against BLAST weapons. This stacks with cover ARM.
- TARGETED removes SHROUD at once.
- Firing a non-SILENT weapon breaks SHROUD. The model can regain SHROUD with a later action that ends in cover.
- A model with SHROUD that enters an enemy's rear arc cannot trigger a rear arc reaction ({{sec:rear-arc-rules}}).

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

An enemy that is the target of an offensive power can contest it. The target rolls 4d10 against the attribute that the power names: usually WILL for psychic effects and MIND for hacking. Resolve the contest as in {{sec:resolving-contests}}. Contesting costs the target nothing. If the target wins, the power fails.

### [maintaining-powers] 11.5 Sustaining Powers (PUBLISHED)

Some powers can be sustained after the round in which they are manifested. A sustained power stays active while the channeler spends 1 AP in each of its activations to SUSTAIN it. Sustaining needs no roll: the AP is the cost of focus. If the channeler cannot or does not spend the AP, the power ends at once. The power also ends if the channeler is DOWNED.

### [channeling-attributes] 11.6 Channeling Attributes (PUBLISHED)

| Attribute | Source and theme |
|---|---|
| WILL | Psychic powers, divine litanies and force-of-personality abilities. The channeler forces its will on reality. |
| MIND | Hacking, tech abilities and studied arcane magic. The channeler applies intellect and training. |

Each power names the attribute it uses. A model's CHANNEL (X) trait says which powers it can manifest: those that use attribute X. A model with both CHANNEL (WILL) and CHANNEL (MIND) can use powers of either kind.

## [auras] 12 Auras (PUBLISHED)

Some models give passive effects to nearby friendly models. These effects are aura traits on the model's profile.

### [aura-rules] 12.1 Aura Rules (PUBLISHED)

An aura is a passive trait with a listed range. Every friendly model within that range gets the aura's effect. An aura needs no roll and no AP. It is active while its model is on the table and not DOWNED.

**SWITCHING AURAS.** A model with more than one aura can have only one aura active at a time. It can take the COMMAND action (1 AP) to change which aura is active. COMMAND is a Movement action, so a PINNED model cannot swap auras.

**Example:** A Knight has two litanies. Swapping between them costs 1 AP that the Knight cannot spend on combat. The player must choose between attacking and changing the aura to suit the situation.

## [horde-rules] 13 Horde Rules (PUBLISHED)

**The Horde** is the side that the rules control in PvE: every enemy model. A **HORDE model** is an enemy with the HORDE keyword, the rank and file. Rules for HORDE models apply only to them.

> **Playtest note:** Full Horde activation and scaling rules wait for playtesting. Use these baseline rules until then.

### [horde-profile] 13.1 Horde Profile (PUBLISHED)

- Enemy models are never DOWNED. An enemy model at 0 wounds becomes a CASUALTY.
- A HORDE model cannot take the OVERWATCH action unless it has WATCHER. A HORDE model reacts only to a STRIKE ({{sec:when-to-react}}) or by spending an OVERWATCH token.

### [horde-activations] 13.2 Horde Activations (PUBLISHED)

Most enemy units have 2 AP. The Horde activates its units in order of threat value, highest first. A unit's threat value is its Threat Cost; on a tie, the players choose. The Horde alternates activations with the players, as if it were a player. When the players have no activations left, the Horde makes its remaining activations one after another ({{sec:game-setup}}). SWARM units with the same profile activate together as one group, and resolve their actions at the same time.

### [horde-behavior] 13.3 Horde Behavior (PUBLISHED)

Each enemy unit takes the action that is worst for the players. Play enemy units as competent but not all-knowing.

- Melee units take the shortest path to the Knights and avoid terrain hazards.
- Ranged units move to get Knights in range, and stay in cover where they can.
- Enemy units take cover when they can. They stop before they step around a corner into the open.
- When they move, they take the safest and shortest route available.

Enemy units do not:

- change their movement to avoid setting off a mine,
- move into hazardous terrain on purpose, or
- attack a model that is not an immediate threat to them in preference to one that is.

## [token-reference] 14 Token Reference (PUBLISHED)

Place each token on or next to its model's base, so that it is clear which model it belongs to.

| Token | Meaning |
|---|---|
| READY | The model has not activated this round. Remove it when the model activates or reacts. |
| SPENT | The model reacted before it activated. It loses 1 AP in its activation this round. |
| OVERWATCH | The model took the OVERWATCH action, or got a free token for uneven model counts. Remove 1 token each time the model uses one to react. Remove unused tokens at the start of the model's next activation. |
| PINNED | See {{sec:conditions}}. |
| STUNNED | See {{sec:conditions}}. |
| BURNED | A model can have more than one. Each token is one active source of fire. See {{sec:conditions}}. |
| BLIND | See {{sec:conditions}}. |
| TARGETED | See {{sec:conditions}}. |
| HACKED | See {{sec:conditions}}. |
| JAMMED | See {{sec:conditions}}. |
| PRONE, HUNKERED, INSPIRED, SHROUD | See {{sec:conditions}}. |
| DOWNED | The model is at 0 wounds. See {{sec:downed-casualties}}. |
| Impact marker | Marks where a BLAST weapon lands during scatter. See {{sec:blast-scatter}}. |

## [appendix-a-void-knight-armor-tiers]  Appendix A: Void Knight Armor Tiers (PUBLISHED)

Void Knights are elite warriors in powered armor. Every Knight has the same base attributes: BODY 6, MIND 6, WILL 6. A Knight's armor sets its base combat stats. An Order can change one attribute or give a special trait.

{{armor}}

A strike team has 3 Knights. Heavier teams are more durable but struggle with objectives. Lighter teams are fast and good at missions, but fragile under sustained fire. Mixed teams cover more roles but expose individual weaknesses.

## [quick-reference]  Quick Reference (PUBLISHED)



### [attack-sequence]  Attack Sequence (PUBLISHED)

Declare the target (front arc, plus LoS or melee range) → Check for reactions → Roll 4d10 against SIGNATURE → Count hits (a die equal to the TN = 2 hits) → Apply keywords → Subtract ARM, then add BRUTAL if a wound got through → Apply wounds

### [scatter-sequence]  Scatter Sequence (PUBLISHED)

Roll 4d10 against SCATTER X (BODY if LOBBED) → Each failed die = 1" of scatter (2" for SCATTER TWICE), all in one random direction → No failed dice = direct hit

### [channel-sequence]  Channel Sequence (PUBLISHED)

Choose a power → Roll 4d10 against WILL or MIND → Successes ≥ STRAIN = the power works → 0 successes = Perilous Act (1 wound, STUNNED) → Offensive powers can be contested

### [reaction-contest]  Reaction Contest (PUBLISHED)

Both roll → More successes wins → Tie: highest successful die wins → Still tied: the activating model wins → The winner resolves first; the second action resolves if it still can. Any model can react to a STRIKE for free.

### [stealth-check]  Shroud Check (PUBLISHED)

STEALTH models only. Check at the end of each action. In cover and not in base contact with an enemy = SHROUD. Fires a non-SILENT weapon = SHROUD lost. TARGETED = SHROUD lost. SHROUD gives +1 ARM against BLAST.

### [rear-arc-reaction]  Rear Arc Reaction (PUBLISHED)

Triggering model within 8" and without SHROUD = may pivot (free), then react with DISADVANTAGE 1. The new facing stays after the reaction.

### [smoke-persistence]  Smoke Persistence (PUBLISHED)

Start of each round: roll 1d10. Result ≤ X (SMOKE X) = the smoke stays. Result > X = remove the smoke.

### [downed]  Downed (PUBLISHED)

0 wounds = DOWNED. Cannot act or react. Can be targeted: any damage = CASUALTY. First Aid (INTERACT, within 1") restores 1 wound; HEALING restores 1 per success, minimum 1. End of round: every DOWNED model becomes a CASUALTY.

### [maintain]  Sustain (PUBLISHED)

Spend 1 AP in each activation to SUSTAIN an active power. No roll. The power ends if the AP is not spent or the channeler is DOWNED.
