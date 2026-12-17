
## [game-setup] 0 Game Setup (PUBLISHED)

Games play through several rounds, as dictated by the mission selected for play. A round is over when all models in play have completed their activations and all actions have been resolved.

Key Definitions

**READY TOKENS.** At the start of each round, every model receives a Ready token indicating it has not yet activated. When a model activates or uses a reaction, remove its Ready token and resolve its action(s).

**ACTIVATION ORDER.** The player with fewer models chooses whether to go first or second. The player going first activates one model, resolves all its actions by spending AP, then play passes to the second player. Play alternates in this fashion until all models have activated.

**UNEVEN MODEL COUNT.** When one player has fewer models than their opponent, they receive one free Overwatch token for each activation they would otherwise miss. These tokens are assigned to friendly models at the end of their activation for free. They may do this even if they already took the Overwatch action.

**ROUNDING.** Whenever a rule requires rounding a value, always round down. This applies universally throughout all rules in this system.

### [table-setup] 0.1 Table Setup (PUBLISHED)

Set up a 3x3 or 4x4 board packed with dense terrain. Include terrain that can be scaled vertically. Ensure there are open, exposed spaces and tightly packed, claustrophobic spaces. Variety matters more than aesthetics.

**30"x44" GAMES.** This seemingly unique size is achieved by combining two skirmish-sized maps together and makes for a great template that allows for the best of both of the following formats.

**3x3 GAMES.** The smaller table size favors melee forces and usually produces faster and more frenetic games.

**4x4 GAMES.** The standard table size provides ample room for ranged forces to excel and usually produces games with more tactical positioning and standoff situations.

### [deployment] 0.2 Deployment (PUBLISHED)

When determining who deploys first, roll a WILL contest with your forces' leaders. The winner chooses whether they wish to choose deployment order or deployment location. For the following example, we'll say that Player A won the deployment roll and elected to choose the Deployment Order.

**DEPLOYMENT & TURN ORDER.** Player A sets up half their models (rounded down) in their deployment zone. Player B then sets up half of their models (rounded down). Player A places the remainder, then Player B follows. Player A activates first.

**DEPLOYMENT ZONE.** Player B chooses which deployment zone to occupy. Player A uses the zone opposite them.

Mission scenarios may include unique deployment rules. When present, use them instead.

## [model-profiles] 1 Model Profiles (PUBLISHED)

Every model in the game is defined by a profile containing the following stats.

### [combat-stats] 1.1 Combat Stats (PUBLISHED)

**SIGNATURE** is the only stat where a higher value is weaker. All other stats follow the same convention: higher is better. A model with SIG 3 is far harder to hit than a model with SIG 7.

| Stat | Definition |
|---|---|
| SPEED (SPD) | Maximum distance in inches this model may move per Movement action. |
| SIGNATURE (SIG) | Sets the target number (TN) attackers must roll under or equal to when targeting this model. Lower values represent harder targets. A model with SIG 3 is far more elusive than one with SIG 7. |
| ARMOR (ARM) | Flat damage reduction applied after hits are counted. Subtract ARM from total hits before applying wounds. Grunts have 0–1, Elites have 2, Armored troops have 3. |
| WOUNDS (W) | How much damage this model can sustain before being Downed. Most infantry have 1–2. Elites have 3–5. Heavily armored elites may have more. |

### [attributes] 1.2 Attributes (PUBLISHED)

Attributes are used when a model resists an effect, endures a condition, performs a non-combat action, or channels a power. Each attribute functions as a TN for the relevant test. Higher attribute values are stronger since they make tests easier to pass.

| Attribute | Used For |
|---|---|
| BODY | Physical resilience. Resisting Burning damage, enduring harsh environments, feats of strength. Also used as the TN for LOBBED weapon scatter. |
| MIND | Mental and electronic aptitude. Resisting hacking, jamming, sensor disruption, awareness checks. Used as the channeling TN for hacking, tech abilities, and studied arcane powers. |
| WILL | Psychological fortitude. Resisting fear, suppression, and morale effects. Used as the channeling TN for psychic powers, divine litanies, and force-of-will abilities. |

### [baseline-profiles] 1.3 Baseline Profiles (PUBLISHED)

The following baselines establish the stat scale for the game. All profiles are built relative to these reference points.

**Average Human.** SPD 5" | SIG 5 | ARM 0 | W 1 | BODY 4 | MIND 4 | WILL 4. Competent but unremarkable. Expected to fall quickly under focused fire.

### [stat-scale-reference] 1.4 Stat Scale Reference (PUBLISHED)

| Range | Signature (lower = stronger) | Attributes (higher = stronger) |
|---|---|---|
| 1–2 | Legendary. Nearly untargetable. | Negligible. Fails almost all tests. |
| 3 | Elite. Hardened veterans, power-armored troops. | Poor. Unreliable under pressure. |
| 4 | Skilled. Trained operatives. | Average. Functional but inconsistent. |
| 5-6 | Average. Baseline human. | Above average. Trained human. |
| 7-8 | Exposed. Large or slow targets. | Strong. Trained elite, augmented troops. |
| 9 | Near-automatic. Immobile or massive. | Exceptional. Legendary willpower, genius intellect. |

## [dice-resolution] 2 Dice & Resolution (PUBLISHED)

All tests in this game use the same resolution system: attacks, skill checks, attribute tests, and channeling are all resolved in the same way.

### [the-standard-roll] 2.1 The Standard Roll (PUBLISHED)

- Always roll 4d10.
- The Target Number (TN) is determined by the situation (see below).
- Each die that rolls less than the TN counts as one success.
- Each die that rolls equal to the TN counts as two successes.

The terms **SUCCESS** and **HIT** are used interchangeably throughout these rules.

### [setting-the-tn] 2.2 Setting the TN (PUBLISHED)

| Test Type | TN Is Set By |
|---|---|
| Attack roll | Target's SIGNATURE stat (unless the weapon specifies otherwise). |
| Skill check* | The difficulty of the action (set by scenario or rule). |
| Attribute test* | The relevant attribute (BODY, MIND, or WILL) of the tested model. |
| Channel | The channeler's own WILL or MIND (determined by the power). |

*I'm leaving these separate for now, but they'll probably be merged into the same thing later.

The attacker's own stats do not set the TN for standard attacks. Attacker traits, weapon keywords, and special rules may grant advantage dice, rerolls, or TN modifications. Some actions (such as LOBBED weapons and Channel powers) override the default TN with the acting model's own attributes.

### [advantage-disadvantage-dice] 2.3 Advantage & Disadvantage Dice (PUBLISHED)

Some rules grant additional dice on a roll, called advantage dice. Add these to the standard pool of 4 and roll them all together. After rolling, remove a number of dice equal to the advantage granted, choosing the worst unsuccessful result. Count successes from the remaining dice.

Disadvantage works in reverse: remove the highest successful results instead. This shifts the probability curve without changing the maximum number of successes achievable.

**Example:** A model with Advantage 1 rolls 5d10, then removes the single worst die result. Successes are counted from the remaining 4 dice.

### [critical-hits] 2.4 Critical Hits (PUBLISHED)

Whenever a die result matches the exact number of the TN, it counts as a critical hit. A critical hit counts as two successes instead of one.

### [attribute-checks] 2.5 Attribute Checks (PUBLISHED)

When a model attempts a non-combat action that requires a test (like hacking an objective, breaching a door, or providing aid) they make a skill check.

- Roll 4d10 vs the action's TN.
- Meeting the required number of successes = the action succeeds as described.
- Failing = the action fails. Some actions may specify partial success results.
- Skill checks have no damage step.

The terms **TEST** and **CHECK** are used interchangeably throughout these rules.

## [actions-action-points] 3 Actions & Action Points (PUBLISHED)

Actions cost one or more action points to perform them in almost every case. To perform the action, the player resolving the action announces which action their model is performing and goes through the resolution steps for that specific action.

### [action-points] 3.1 Action Points (PUBLISHED)

Each model has an Action Point (AP) allowance defined on its profile. When a model activates, it may spend its AP on actions in any order. Unused AP is lost at the end of activation.

### [action-tags] 3.2 Action Tags (PUBLISHED)

Every action carries one or more tags. Tags matter for conditions and special rules that restrict or modify specific action types.

| Tag | Examples |
|---|---|
| MOVEMENT | Advance, Dodge, Interact, Reposition |
| ATTACK | Shoot, Strike |
| PREPARATORY | Brace, Overwatch |
| INTERACT | First-Aid, Hack, Operate, Pick Up |
| CHANNEL | Channel (Manifest or Maintain) |
| COMMAND | Swap Aura, Issue Order |
| REACTION | Dodge, Shoot, Strike |

### [core-actions] 3.3 Core Actions (PUBLISHED)



#### [advance]  Advance (1 AP) [Movement] (PUBLISHED)

The model moves up to its SPEED in inches. Moving through Difficult Terrain costs double movement. A model may not move through other models or impassable terrain (unless it has the FLY keyword).

#### [brace]  Brace (1 AP) [Preparatory] (PUBLISHED)

Until it moves, this model may make attacks with HEAVY weapons even if it is not STRONG.

#### [channel]  Channel (1 AP) [Channel] (PUBLISHED)

The model manifests a power from its profile. Roll 4d10 vs the channeling attribute specified by the power (WILL or MIND). The power requires a number of successes equal to its Strain rating. See Section 10: Channeling.

#### [command]  Command (1 AP) [Command, Movement] (PUBLISHED)

The model issues a command or switches an active aura. Because Command carries the Interact tag.

#### [dodge]  Dodge (1 AP) [Movement, Reaction] (PUBLISHED)

The model makes a BODY test, moving a distance in inches equal to the number of successes retained from the test. If the dodging model of a contest scores more successes, they resolve the Dodge immediately and suffer none of the effects of the contesting action; otherwise the attacker resolves their attack as normal.

#### [interact]  Interact (1 AP) [Interact, Movement] (PUBLISHED)

Many actions are grouped under Interact. Requirements: the activating model must be within an inch of its target, cannot be within an inch of enemy models (unless they are the target), and must be able to perform Movement actions.

#### [overwatch]  Overwatch (1 AP) [Preparatory] (PUBLISHED)

Place OVERWATCH tokens next to this model: two for a Knight, one for any other model (Order of the Vigilant gives a Knight three). Each Overwatch token may be spent to trigger a single reaction. Multiple tokens may be held. See Section 7: Reactions.

#### [reposition]  Reposition (1 AP) [Movement] (PUBLISHED)

The model changes its stance to either standing or prone, then moves up to half its SPEED in inches, otherwise following the rules of the Advance action.

#### [shoot]  Shoot (1 AP) [Attack, Reaction] (PUBLISHED)

The model makes a ranged attack against a visible target within range. See Section 5: Attacks.

#### [strike]  Strike (1 AP) [Attack, Reaction] (PUBLISHED)

The model makes a melee attack against an enemy in base contact. See Section 5: Attacks.

## [terrain-space] 4 Terrain & Space (PUBLISHED)



### [model-volume] 4.0 Model Volume (PUBLISHED)

Every model, regardless of its sculpted pose, occupies a fixed volume in space. This volume is determined by the size of base the model is on.

For playtesting

During playtesting, use infinity silhouette sizes. 28.5mm bases will use S2, 32mm bases will use S5, 40mm will use S5 or S6 depending on what feels right for that model.

### [line-of-sight] 4.1 Line of Sight (PUBLISHED)

A model has line of sight (LoS) to a target if a point from any part of its volume can trace a straight line to any part of the target's volume.

In practice: if you can draw a **straight line from the attacker's base to any part of the target** model without passing through terrain, LoS exists. When in doubt, crouch to table level.

### [cover] 4.2 Cover (PUBLISHED)

A model is in cover if it is within 1" of terrain that obstructs it from its attacker. Cover grants +1 ARM against ranged attacks, not melee (Section 6.3). Cover ARM stacks with the model's base ARM.

### [difficult-terrain] 4.3 Difficult Terrain (PUBLISHED)

Difficult terrain (rubble, water, dense undergrowth) costs double movement to traverse. A model moving through difficult terrain divides its SPEED by 2 for that portion of its movement.

### [climbing] 4.4 Climbing (PUBLISHED)

Climbing can be done as part of any action in which a model chooses to move. When moving vertically, measure the distance you need to climb starting at the top of the model's volume. While climbing, all movements are measured as if moving through difficult terrain (for every one inch moved, it counts as consuming two inches of speed). Models cannot climb a surface unless they are able to end their activation on flat ground. When climbing a vertical surface, only the top of the model's volume needs to be above the lip of the climbed surface for it to complete its climb. Place it in base contact with the surface it climbed (or the nearest eligible position to it). Any remaining SPEED can be used as normal.

### [smoke] 4.5 Smoke (PUBLISHED)

Smoke is placed as a circular template the size of a standard CD (approximately 120mm diameter) and is considered infinitely tall. Smoke blocks all lines of sight—no model may draw LoS into, out of, or through smoke unless a special rule explicitly states otherwise.

- Any model with any part of its base touching the smoke template is considered fully within it.
- Models inside smoke suffer DISADVANTAGE 1 on all ATTACK and INTERACT actions.
- **TARGETED** overrides smoke—a Targeted model may be attacked normally regardless of smoke. Other effects relying on an allied model's LoS cannot apply through smoke unless that ally can see through it.

**Smoke Persistence.** At the start of each round, the player who placed the smoke rolls 1d10. On a result equal to or less than the smoke's listed TN (see SMOKE X keyword), the smoke persists for this round. On any other result, the smoke is removed before the round begins.

**SMOKE X** is a weapon keyword where **X** is **the persistence TN**. A SMOKE 5 template has a 50% chance of persisting each round. A SMOKE 7 template has a 70% chance. This allows dedicated smokescreen builds to invest in more reliable cover.

## [facing] 5 Facing (PUBLISHED)

Every model has a facing that defines a front arc and a rear arc. Facing determines what a model can target, react to, and how it is affected by attacks from behind.

### [determining-facing] 5.1 Determining Facing (PUBLISHED)

A model's facing is defined by the centerline of its front arc, which covers the 180° in front of the model. The rear arc covers the remaining 180° behind it.

- Humanoid models: the direction the shoulders are pointing defines the front centerline.
- Non-humanoid models: the direction the head is pointing defines the front centerline.
- Ambiguous cases: agree with your opponent during setup. This applies to vehicles, turrets, or unusual sculpts.

A model's facing persists until it is changed by a Move or Reposition action, or by a pivot (see 5.3). When a model moves, it may freely change its facing at the end of its movement.

### [front-arc-rules] 5.2 Front Arc Rules (PUBLISHED)

- A model may only draw LoS to targets within its front arc, unless a special rule states otherwise.
- A model may only target models within its front arc with attacks.
- A model may only react to actions performed by models within its front arc, unless the rear arc reaction rules apply (see 5.3).

### [rear-arc-rules] 5.3 Rear Arc Rules (PUBLISHED)

Attacks from a model's rear arc are treated as having PEN (+1). In other words, increase the weapon's PEN by 1 while resolving that attack.

**REACTING IN YOUR REAR ARC**

A model may react to a threat from its rear arc only if all of the following conditions are met:

- The triggering model is within 8" of the reacting model.
- The triggering model does not have the Stealth condition.

If both conditions are met, the reacting model may pivot before resolving its reaction. The pivot is performed for free—it costs no additional AP—but the model must still spend the 1 AP for the reaction itself. The model must pivot so that the triggering model falls within its new front arc when the pivot is complete.

The pivot is a permanent change to the model's facing. It does not revert after the reaction resolves.

Rear Arc Reactions are performed at **DISADVANTAGE 1**, representing the haste and disorientation of reacting to a threat from behind.

**Example:** Player A moves a weak model into the rear arc of Player B's elite, forcing them to pivot and react. The elite now faces away from Player A's main threat. On the following activation, that main threat approaches from what is now the elite's new rear arc.

A model with Stealth that enters a rear arc cannot trigger a rear arc reaction. The threatened model simply cannot detect it in time. Position stealthy models deliberately to exploit this.

## [attacks] 6 Attacks (PUBLISHED)



### [attack-resolution-sequence] 6.1 Attack Resolution Sequence (PUBLISHED)

| Step | Action |
|---|---|
| 1 | Declare target. Confirm LoS (ranged) or base contact (melee). Confirm target is in front arc. Confirm target is within range. |
| 2 | Check for reactions (Section 7). Resolve reaction order if triggered. |
| 3 | Roll 4d10 (plus any advantage dice) vs target's SIGNATURE (or weapon TN if applicable). |
| 4 | Count successes. Each result matching the TN exactly counts as 2 successes (critical hit). |
| 5 | Apply weapon keywords (BRUTAL, PEN, etc.) that modify hit or damage values. |
| 6 | Subtract target's ARM from the total successes. Remainder = wounds dealt. |
| 7 | Apply wounds to target. 0 wounds remaining = DOWNED. Any further damage to a Downed model = CASUALTY. |

### [ranged-attacks] 6.2 Ranged Attacks (PUBLISHED)

- Attacker must have LoS to the target.
- Target must be within the weapon's range (if a range is listed).
- Target must be in the attacker's front arc.
- Target is not within 1" of friendly models.
- Target's SIGNATURE sets the TN.
- Cover grants the target +1 ARM as normal.

### [melee-attacks] 6.3 Melee Attacks (PUBLISHED)

- Attacker must be in within one inch of  the target.
- Melee attacks do not bypass ARM: subtract the target's ARM, as for any attack. Cover grants no ARM against melee.
- The target may react with either a Strike or a Dodge (see Section 7.3).

### [applying-damage] 6.4 Applying Damage (PUBLISHED)

All hits deal 1 wound by default. After subtracting the target's ARM, the total remaining hits equals the total wounds dealt. Weapons deal additional damage only through the BRUTAL keyword.

### [downed-casualties] 6.5 Downed & Casualties (PUBLISHED)

A model reduced to 0 wounds is DOWNED. A Downed model cannot activate, react, or be affected by conditions. It remains on the battlefield and may be targeted—any damage dealt to a Downed model makes it a CASUALTY (removed from play).

At the end of each round, all Downed models that have not been stabilized become Casualties and are removed.

**FIRST AID.** An allied model may use the INTERACT action while in base contact with a Downed model to perform First Aid, restoring the Downed model to 1 wound. Dedicated healer profiles have access to more powerful recovery tools.

**ACTIVATING AFTER FIRST AID.** If a model became DOWNED while it had a ready token, it is given a spent token if its DOWNED state is canceled.

## [reactions] 7 Reactions (PUBLISHED)



### [when-to-react] 7.1 When to React (PUBLISHED)

A model may declare a reaction in any of the following cases:

- It is chosen as the target of a STRIKE.
- It is READY or has an OVERWATCH token and observes an enemy model perform an action within its front arc.
- It is READY or has an OVERWATCH token and is chosen as the target of a SHOOT action.
- It is READY or has an OVERWATCH token and an enemy in its rear arc meets the rear arc reaction conditions (Section 5.3).

### [who-can-react] 7.2 Who Can React (PUBLISHED)

| Model State | Can React? |
|---|---|
| Model is READY (has not activated) | Yes. Burns their activation's first AP (give them a Spent token). |
| Model has an OVERWATCH token | Yes. Removes one Overwatch token. |
| Model is not READY and has no OVERWATCH tokens | No. |
| Is a Horde unit | No. Hordes never react. |

### [reaction-types] 7.3 Reaction Types (PUBLISHED)



#### [reaction-types-shoot]  Shoot (PUBLISHED)

Declare a ranged attack against the triggering model. Both actions are resolved as a contested roll.

#### [reaction-types-strike]  Strike (PUBLISHED)

Declare a melee attack against the triggering model. Both actions are resolved as a contested roll.

#### [resolving-dodge-vs-shoot]  Resolving Dodge vs Shoot (PUBLISHED)

Roll 4d10 vs your own BODY attribute as the TN. If the dodger scores more successes, they immediately move that many inches in the direction of their choice. The attack then resolves against their new position. If they reach cover, they gain cover ARM. If they leave the attacker's LoS, the attack automatically misses. If the attacker wins, hits resolve normally—but the model still moves after resolution if it survives.

#### [resolving-dodge-vs-strike]  Resolving Dodge vs Strike (PUBLISHED)

Roll 4d10 vs your own BODY attribute as the TN. If the dodger scores more successes, they immediately move up to that many inches away from the attacker. If the attacker cannot reach them in the new position, the attack automatically misses. If the attacker wins, hits resolve normally—but the model still moves after resolution if it survives.

### [resolving-contests] 7.4 Resolving Contests (PUBLISHED)

When a reaction triggers a contest, both models roll at the same time. The model with more successes resolves their action first, followed by the other model (if they survive).

**Tie-breaker cascade:** most successes → highest individual die among successful results → activating model goes first.

Both actions could resolve regardless of order. Order determines whether circumstances have changed when the second action lands. If the first action renders the target unable to perform the second action, the second action won't be resolved.

**Example:** A model dodges against an incoming shot and wins the contest. The dodge resolves first and the model moves into cover. The shot then resolves against the model's new position, granting +1 ARM to the defending model since it now benefits from cover.

## [weapon-keywords-range] 8 Weapon Keywords & Range (PUBLISHED)

Weapon keywords define what makes a weapon distinct. All keywords plug into the core attack resolution—none introduce separate resolution systems.

### [range] 8.1 Range (PUBLISHED)

Ranged weapons may list a minimum range, a maximum range, or both. A weapon can only target models beyond its minimum range and within its maximum range. A target inside a weapon's minimum range cannot be targeted by that weapon. If no range is listed, the weapon has unlimited range—limited only by line of sight.

### [keyword-reference] 8.2 Keyword Reference (PUBLISHED)

{{terms:ACCURATE|ANTI-X|BLAST (X)|BRUTAL (X)|BURNING (X)|ENGULF (X)|FLY|GUIDED|HEAVY|INDIRECT|LOBBED|PARRY|PEN (X)|PINNING (X)|REACH (X")|SCATTER (X)|SCATTER TWICE (X)|SILENT|SMOKE (X)|STAGGER|SWEEP (X")}}

## [blast-scatter] 9 Blast & Scatter (PUBLISHED)



### [scatter-resolution] 9.1 Scatter Resolution (PUBLISHED)

- Declare a target model or a point on the battlefield. Place an impact marker at the target location.
- Roll 4d10 vs the weapon's listed TN (or the attacker's BODY if the weapon has LOBBED). Count successes.
- The attack scatters 4"; each success reduces scatter distance by 1".
- 0 successes: weapon scatters 4" in a direction chosen by the opponent.
- 4+ successes: direct hit. 0" scatter. Weapon lands exactly on target.
- If the target reacts and dodges, scatter still resolves from the original landing point. All models caught in the radius after resolving reactions are affected.

### [blast-damage] 9.2 Blast Damage (PUBLISHED)

Once the landing point is determined, all models within the blast radius are affected. BLAST weapons deal a fixed damage value listed on the weapon profile. ARM applies normally against blast damage. PEN and BRUTAL keywords apply to BLAST weapons as normal.

**Stealth vs Blast.** A model with Stealth retains the +1 ARM offered by cover. Blast weapons represent area saturation rather than precision targeting—their lethality is checked by scatter risk, ARM application, and Stealth's defensive bonus.

## [conditions] 10 Conditions (PUBLISHED)

Conditions are tracked with tokens placed on the affected model's base. The same condition from multiple sources is never duplicated—a model cannot hold two Pin tokens. Separate conditions stack freely.

{{conditions}}

**†** HACKED and JAMMED only affect models with the **Hackable** keyword on their profile. High-end equipment may grant this keyword as a tradeoff. Only Hacker profiles may apply these conditions.

### [stealth-extended-rules] 10.1 Stealth — Extended Rules (PUBLISHED)

Stealth is checked at the end of each action, not at the end of activation. If a model has Stealth at the end of an action, it is considered to have had Stealth during that entire action.

- A model gains Stealth when it ends an action in cover and is not base-to-base with an enemy model.
- A model with Stealth cannot be chosen as a ranged attack target. It cannot be reacted to unless it breaks Stealth with its action (or the attacker uses a SILENT weapon).
- A model with Stealth gains +1 ARM against BLAST weapons. This stacks with cover ARM.
- TARGETED suppresses Stealth immediately upon application.
- A model that breaks Stealth by firing a non-SILENT weapon may spend a subsequent action to return to cover and regain it.
- A Stealthy model entering a rear arc cannot trigger a rear arc reaction from the threatened model.

**Example:** A model with 2 AP fires a non-SILENT weapon (Stealth lost). It then spends its second AP moving into cover. Stealth is regained at the end of that second action.

## [channeling] 11 Channeling (PUBLISHED)

Channeling covers all powers that use a model's mental or psychic attributes—psychic abilities, arcane spells, divine litanies, hacking attacks, and tech abilities. All channeled powers use the same resolution framework.

### [channel-action] 11.1 Channel Action (PUBLISHED)

A model spends 1 AP to Channel. It selects a power from its profile and rolls 4d10 vs the channeling attribute specified by that power (WILL or MIND). Each power lists its Strain rating, which determines the number of successes required.

### [strain] 11.2 Strain (PUBLISHED)

Every channeled power has a Strain rating. The channeler must score successes equal to or greater than the Strain rating for the power to take effect. Higher Strain represents more difficult, more powerful abilities.

| Strain | Successes Required | Approximate Success Rate (WILL/MIND 6) |
|---|---|---|
| Strain 1 | 1+ | ~97% — Trivial for trained channelers. |
| Strain 2 | 2+ | ~82% — Reliable workhorse abilities. |
| Strain 3 | 3+ | ~48% — A meaningful gamble. |
| Strain 4 | 4+ | ~13% — Dramatic, high-risk. |

### [perilous-acts] 11.3 Perilous Acts (PUBLISHED)

If a Channel roll produces 0 successes, the channeler suffers the dire consequences of perilous acts: the power fails, the channeler takes 1 wound (bypassing ARM), and gains the Stunned condition. This represents psychic backlash, arcane misfire, or system overload depending on the source of the power.

### [contested-channels] 11.4 Contested Channels (PUBLISHED)

Offensive channeled powers targeting an enemy model may be contested. The target rolls 4d10 vs the attribute specified by the power (typically WILL for psychic effects, MIND for hacking). Contest resolution follows the standard rules in Section 7.4.

### [maintaining-powers] 11.5 Maintaining Powers (PUBLISHED)

Some channeled powers can be maintained beyond the round they are manifested. A maintained power remains active as long as the channeler spends 1 AP on their activation to sustain it. No roll is required to maintain—the AP cost represents continued focus. If the channeler cannot or chooses not to spend the AP, the power ends immediately.

### [channeling-attributes] 11.6 Channeling Attributes (PUBLISHED)

| Attribute | Source & Thematic Identity |
|---|---|
| WILL-based | Psychic powers, divine litanies, force-of-personality abilities. The channeler imposes their determination on reality. |
| MIND-based | Hacking, tech abilities, studied arcane magic. The channeler applies intellect and training to produce an effect. |

A single profile may have access to powers using both attributes. The power's entry specifies which attribute it uses.

## [auras] 12 Auras (PUBLISHED)

Some models project passive effects that benefit nearby allies, represented by aura traits on the model's profile.

### [aura-rules] 12.1 Aura Rules (PUBLISHED)

An aura is a passive trait with a listed range. All friendly models within that range receive the aura's effect. Auras require no roll and no AP to maintain. They are always active while the carrying model is on the battlefield and not DOWNED.

**SWITCHING BETWEEN MULTIPLE AURAS.** Models with multiple auras may only have one active at a time. They may use the Command action (1 AP) to swap which aura is active. Because Command carries the Interact tag, Pinned models cannot swap auras, and armor types with disadvantage on Interact actions apply that penalty.

**Example:** A Chaplain in Terminator plate has two litanies. Swapping between them costs 1 AP and is resolved at disadvantage due to the armor's bulk—creating tension between spending AP on combat and adapting the aura to the tactical situation.

## [horde-rules] 13 Horde Rules (PUBLISHED)

**TODO.** Full horde activation and scaling rules are pending playtesting. The following baseline rules apply in the interim.

### [horde-profile] 13.1 Horde Profile (PUBLISHED)

- Horde units cannot become DOWNED, they are simply slain when they reach 0 wounds.
- Horde units cannot take the OVERWATCH action unless they have WATCHER. Unless they have OVERWATCH tokens to spend, Horde units never react.

### [horde-activations] 13.2 Horde Activations (PUBLISHED)

Most Horde units have 2AP. Horde units always activate from highest to lowest threat values, alternating activations as if they were a player. Swarm units activate as groups of the same type/profile, joint-activating and resolve actions simultaneously.

### [horde-behavior] 13.3 Horde Behavior (PUBLISHED)

Horde units should be activated and take whichever action is most detrimental to the players. Melee units take the shortest path to the knights (avoiding terrain hazards), ranged units move to get knights in range and stick to cover where available. When determining the actions that horde units will take, consider them as competent but not omniscient. They take cover when available, stop short of popping around a corner into the open, and take the safest and shortest available routes when moving. They do not, however, alter movement to prevent the detonation of a mine, willingly jump into hazardous terrain, or prioritize attacking a model that isn't an immediate threat to them.

## [token-reference] 14 Token Reference (PUBLISHED)

All tokens are placed on or near a model's base and should clearly indicate which model they belong to.

| Token | Meaning |
|---|---|
| Ready | Model has not yet activated this round. Removed when the model activates or reacts. |
| Spent | Model reacted before activating. Loses 1 AP from their activation this round. |
| Overwatch | Model has taken the Overwatch action or received a free token from uneven model counts. Remove one token each time the model reacts. |
| Pin | See Conditions (Section 10). |
| Stun | See Conditions (Section 10). |
| Burn | Multiple tokens may be held. Each represents one active source of fire. See Conditions (Section 10). |
| Blind | See Conditions (Section 10). |
| Targeted | See Conditions (Section 10). |
| Hacked | See Conditions (Section 10). |
| Jammed | See Conditions (Section 10). |
| Downed | Model has been reduced to 0 wounds. See Section 6.5. |
| Impact | Marks the landing point of a BLAST weapon during scatter resolution. See Section 9. |

## [appendix-a-void-knight-armor-tiers]  Appendix A: Void Knight Armor Tiers (PUBLISHED)

Void Knights are elite warriors encased in powered armor. All Void Knights share a baseline attribute line of BODY 6, MIND 6, WILL 6. Their armor tier determines their combat stat baseline. Orders may further modify one attribute or grant a special trait.

{{armor}}

A strike team consists of three Void Knights. Heavier teams are more durable but struggle with objectives. Lighter teams are fast and mission-capable but fragile under sustained fire. Mixed compositions cover more roles but expose individual vulnerabilities.

## [quick-reference]  Quick Reference (PUBLISHED)



### [attack-sequence]  Attack Sequence (PUBLISHED)

Declare target (confirm front arc + LoS/contact) → Check reactions → Roll 4d10 vs SIGNATURE → Count hits (exact TN = 2 hits) → Apply keywords → Subtract ARM → Apply wounds

### [scatter-sequence]  Scatter Sequence (PUBLISHED)

Roll 4d10 vs weapon TN (or BODY if LOBBED) → Each success = −1" scatter → 0 successes = 4" opponent-directed → 4+ successes = direct hit

### [channel-sequence]  Channel Sequence (PUBLISHED)

Select power → Roll 4d10 vs WILL or MIND → Successes ≥ Strain = success → 0 successes = Perils (1 wound, Stunned) → Offensive powers may be contested

### [reaction-contest]  Reaction Contest (PUBLISHED)

Both roll → Higher successes resolves first → Ties: highest individual successful die wins → Still tied: activating model goes first → Both actions resolve

### [stealth-check]  Stealth Check (PUBLISHED)

Check at end of each action. In cover + not base-to-base with enemy = Stealth active. Fired non-SILENT weapon = Stealth lost. TARGETED = Stealth lost. Stealth grants +1 ARM vs BLAST.

### [rear-arc-reaction]  Rear Arc Reaction (PUBLISHED)

Trigger within 8" + no Stealth = may pivot (free) then react at DISADVANTAGE 1. New facing persists after reaction resolves.

### [smoke-persistence]  Smoke Persistence (PUBLISHED)

Start of each round: roll 1d10. Result ≤ SMOKE X = smoke persists. Result > SMOKE X = smoke removed.

### [downed]  Downed (PUBLISHED)

0 wounds = Downed. Cannot act or react. Can be targeted (damage = Casualty). First Aid (Interact) restores 1 wound. End of round: all Downed become Casualties.

### [maintain]  Maintain (PUBLISHED)

Spend 1 AP per activation to sustain an active power. No roll required. Power ends if AP is not spent or channeler is Downed.
