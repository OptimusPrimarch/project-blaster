# Rulebook edit pass (December 2026)

A full editorial pass over the rulebook (87 sections) and the rules dictionary (126 terms), against [the writing standard](../rules-writing-standard.md).

## Files

| File | What it is |
|---|---|
| `book-before.md`, `terms-before.md` | Snapshot of the live text before the pass. |
| `book-after.md`, `terms-after.md` | The edited text. Edit these, not the SQL. |
| `extra.sql` | Hand-written changes to other rules text (the conditions table). |
| `../../db/42_rulebook_edit_pass.sql` | Generated: `python3 -I tools/gen_book_patch.py docs/rulebook-pass db/42_rulebook_edit_pass.sql [redline.html]` |

The patch changes a section or term only if its live text still equals the snapshot. Anything edited in the app after the snapshot is skipped and reported.

## Part 1: The wording pass (applied 2026-12-17)

80 sections and 33 dictionary terms change. These edits keep every rule's meaning. Where two texts disagree, the wording pass keeps each text's current meaning; the disagreement goes to Part 2.

| Kind | Examples |
|---|---|
| **Errors** | §3.3 SHOOT and STRIKE pointed to "Section 5: Attacks" (it is 6). CHANNEL pointed to Section 10 (it is 11). §6.3 "must be in within one inch of  the target". §3.3 COMMAND ended in a sentence fragment. STEALTH: "once its lost". IMBUED: "channeled weapon". VOLATILE: "MND test". |
| **Wrong numbers** | §11.2 Strain odds ignored criticals. At WILL or MIND 6 the real chances are 97 / 85 / 58 / 29%, not 97 / 82 / 48 / 13%. Added STRAIN 5 (9%). |
| **Out of date after errata** | §7.2 said "Hordes never react". §13.1 (your WATCHER errata) lets a Horde unit react with OVERWATCH tokens. |
| **One word, one meaning** | Stealth (condition) → SHROUD, to match the dictionary and the conditions table. Maintain → SUSTAIN. check / save → test. allied → friendly. Burn / Pin / Stun markers → BURNED / PINNED / STUNNED tokens. Point of Impact token → impact marker. Canonical names, not aliases: FLY → FLYER, BURNING → BURN. |
| **Duplicates removed** | §8.2 keyword table listed BLAST and ENGULF, and PINNING and STAGGER: the same terms twice. It now lists canonical names, and adds the 13 weapon keywords that were missing (CLEAVE, HEADSHOT, MUNITIONS, STUN, TEMPLATE...). FLY is gone: it is a model trait, not a weapon keyword. The SHROUD rear-arc rule was stated 3 times (twice in §5.3, once in §10.1). |
| **Author notes** | "*I'm leaving these separate for now...*", "For playtesting" and "TODO." are now labeled blockquotes (Playtest note / Design note). |
| **Structure** | Long paragraphs became steps or lists: §2.3 Advantage, §4.4 Climbing, §9.1 Scatter, §13.3 Horde behavior, INTERACT requirements. |
| **Units and numbers** | 3x3 → 3' × 3'. "one inch" → 1". 2AP → 2 AP. 1/2 → half. 5-6 → 5–6. |
| **Gaps filled from existing rules** | §1.1 now lists AP (the profile has it). §11.5 now says that a sustained power ends when the channeler is DOWNED (the Quick Reference and the dictionary already said so). §14 now lists PRONE, HUNKERED, INSPIRED and SHROUD. |
| **Trademarks** | §12.1 example: "a Chaplain in Terminator plate" → "a Knight in Breacher armor" (Breacher has INTERACT DISADVANTAGE 2). |

Titles that change: 2.5 Attribute Checks → **Skill Tests** (the body was always about skill checks), 10.1 Stealth — Extended Rules → **Shroud**, 11.5 Maintaining Powers → **Sustaining Powers**, Quick Reference: Stealth Check → **Shroud Check**, Maintain → **Sustain**. Slugs do not change, so links still work.

Every changed section shows the **Updated** badge for 30 days.

## Part 2: Rules decisions (your call)

Each item is a place where two texts disagree, or where a rule is missing. Nothing here is in the patch. Answer by ID (for example "D1 rec, D2 B"). I will then write the text, update the dictionary, and change the app where it applies.

### Contradictions: pick one

| ID | Question | Where | Recommendation |
|---|---|---|---|
| **D1** | Melee range: **base contact** or **within 1"**? | Base contact: §3.3 STRIKE, §6.1, §6.5 First Aid, REACH (X), Quick Reference. Within 1": §6.3, STRIKE and INTERACT in the dictionary. | **Within 1"** everywhere. REACH (X) becomes "within X"". |
| **D2** | Who activates first? | §0: the player with fewer models chooses. §0.2: the player who chose deployment order activates first. | Keep **§0**. Delete "Player A activates first" from §0.2. |
| **D3** | A dodge that wins: does the attack miss completely, or resolve against the new position? | §3.3 DODGE: "suffers none of the effects". §7.3, §7.4 example, dictionary: resolves against the new position. | **§7.3.** Also use "up to" that many inches everywhere (§7.3 vs SHOOT says exactly that many). |
| **D4** | Who can gain SHROUD? | §10.1: any model that ends an action in cover. Dictionary and conditions table: only models with STEALTH. | **Only STEALTH models.** Otherwise every model in cover is immune to ranged attacks. |
| **D5** | SHROUD against BLAST: +1 ARM on top of cover, or just keep cover? | §9.2: "keeps the +1 ARM from cover". §10.1 and dictionary: +1 ARM, stacks with cover. | **+1, stacks** (§10.1). |
| **D6** | Can a model have more than one token of the same condition? | §10: never. But PINNING (X), STUN (X) and BURN (X) give X tokens, §14 says BURNED stacks, and the conditions table removes "one token" per activation. | **Yes, tokens stack.** Each token is one activation of duration. Rewrite the §10 sentence. |
| **D7** | How does scatter work? | §9.1: 4" minus 1" per success, opponent picks direction (only on 0 successes; 1–3 has no direction). Dictionary SCATTER (X): 1" per failed die, random direction. | **Dictionary.** One rule, and it covers every result. |
| **D8** | What does SMOKE do to attacks? | §4.5: DISADVANTAGE 1 on Attack and Interact actions inside smoke; SMOKE X sets persistence. Dictionary SMOKE: STRIKEs from inside have DISADVANTAGE 2; no X. | **§4.5**, and give the trait an X: SMOKE (X). |
| **D9** | What sets the Channel attribute: the **power** or the model's **CHANNEL (X)** trait? | Power: §2.2, §3.3, §11.1, §11.6. Trait: CHANNEL (X), which also says SUSTAIN uses a roll (§11.5: no roll). | **Power names it**; CHANNEL (X) says which powers the model can use. Remove "and sustain" from CHANNEL (X). |
| **D10** | COMMAND's tags: Movement or Interact? | §3.3 heading: Command, Movement. §12.1: "Command carries the Interact tag". COMMAND has no roll, so "DISADVANTAGE on Interact" cannot apply. | **Command, Movement** (PINNED still blocks it). Drop the armor penalty and rewrite the §12.1 example. Also COMMAND is both an action and an undefined keyword. |
| **D11** | Reacting to a STRIKE when the model is not READY and has no OVERWATCH token. | §7.1 lists "target of a STRIKE" with no requirement. §7.2 says such a model cannot react. | **§7.2 governs.** Lead §7.1 with "A model that can react (Section 7.2)". |
| **D12** | Does "Horde" mean every enemy, or only models with the HORDE keyword? | §13.2 and §13.3 mean every enemy. The app applies §13.1 (OVERWATCH) only to the HORDE keyword: a Warrior Slasher can take OVERWATCH, a Grunt Slasher cannot. | **"The Horde" = the enemy side; "HORDE model" = the keyword.** Then decide whether §13.1 (never DOWNED, OVERWATCH needs WATCHER) is for all enemies or HORDE models only. The app does the latter. |
| **D13** | AURA (X) range and effect. | §12.1: each aura lists its range. AURA (X): always 8"; "allies add X to all appropriate actions", but X is a trait. | Friendly models within 8" **gain trait X**, unless the aura lists another range. |

### Gaps: a rule is missing

| ID | Missing rule | Recommendation |
|---|---|---|
| **G1** | How many successes "pass" a test when no number is given (BURNED, HACKED, TARGETED...). | **1 success**, unless the rule says otherwise. |
| **G2** | Do OVERWATCH tokens expire? The app keeps them from round to round. | Remove unused tokens at the **start of the model's next activation**. (Or keep them: then I add that to §3.3.) |
| **G3** | UNEVEN MODEL COUNT: when do the free tokens come, and which model gets them? The app counts **activations** (Horde groups), not models, each round. | Each round, 1 token per activation of difference. At the end of each of its activations, a friendly model can take any of them. |
| **G4** | ADVANTAGE and DISADVANTAGE on the same roll. | They **cancel** one for one. |
| **G5** | Which die is "worst" when every die succeeded (§2.3). | Remove singles before criticals; for DISADVANTAGE remove criticals first. |
| **G6** | Contested Channel: does winning stop the power? Does it cost the target anything? | Free for the target. If the target wins, **the power fails** (as DAMPENER already says). |
| **G7** | BRUTAL (X): "if ARM is 0 after applying successful hits" is unclear, and §6.1 applies it before ARM. | "If at least 1 hit gets through ARM, add X wounds." Move it after step 6. |
| **G8** | First Aid: does it need a test? | No test (HEALING (X) gives the stronger tested version). Range per D1. |
| **G9** | 1d5 (CONSUME, REGENERATE). The ROUNDING rule says round down, so 1d10 ÷ 2 gives 0–5. | 1d5 = 1d10, halved, **rounded up** (an exception to ROUNDING). |
| **G10** | §6.2 "not within 1" of friendly models": friendly to whom? | To the **attacker**: no shooting into a melee with your own models. |
| **G11** | Dodge ties: "more successes" (§7.3) or the §7.4 tie-breakers? | **Use §7.4**: "if the dodging model wins the contest". |
| **G12** | A model that is READY and has an OVERWATCH token reacts. Which does it use? | The **player chooses**. |
| **G13** | LoS: the volume rule says volume-to-volume, the table tip says base-to-sculpt. Do models block LoS? | **Volume** is the rule. Models do not block LoS (ask if you want them to). |
| **G14** | §4.0: 28.5mm = S2 but 32mm = S5. Is that right, or a typo for S3? | Confirm. |
| **G15** | §13.2: what is a unit's "threat value", and who goes first on a tie? | Threat = the unit's Threat Cost in the app; the Horde controller breaks ties. |
| **G16** | HEADSHOT: "gains 4 extra hits instead of 1". Per critical die? | Each critical with this weapon counts as **5 hits** instead of 2. |
| **G17** | CONSUME: "slays". DOWNED or CASUALTY? | **CASUALTY.** |
| **G18** | WILL +(X): "(usually INTERACT actions)" looks copied from MIND +(X). | Delete the brackets. |
| **G19** | 20 keywords have no definition: APEX, ARMOR, ARTILLERY, BEAST, COMMAND, DEVOURER, DIGGER, FLOATER, GRUNT, GUARDIAN, HORDE, HYBRID, INFANTRY, LEAPER, MINELAYER, MONSTER, PSIONIC, SWARM, TITAN, WARRIOR. | Most: "Profile keyword. Other rules refer to it (for example ANTI-(X))." HORDE and SWARM point to §13. Tell me any that should do something. |
| **G20** | Section numbers are typed by hand, so they go stale when sections move (that is how SHOOT ended up at "Section 5"). | Add a `{{sec:slug}}` token that prints the live number. Small change to `db/08_book.sql`. |

### Heads-up

- **STRAIN is easier than the table said.** The old odds counted a die equal to the TN as 1 success, not 2. With criticals, STRAIN 3 succeeds 58% of the time (was shown as 48%), and STRAIN 4 succeeds 29% (was 13%). If the old numbers were the design target, raise STRAIN by 1 on some powers.
- **Item and unit rules text** (`vw_item.rules_text` etc.) was not part of this pass. It probably has the same drift (Stealth, Burn markers). That would be a second pass with the same tool.

## Answers (2026-12-18), applied in `db/43_rulebook_decisions.sql`

Sources: `decisions/book-*.md`, `decisions/terms-*.md`, `decisions/pre.sql`.

| ID | Decision |
|---|---|
| D1 | Melee range is 1", or X" with REACH (X). Defined in §6.3 and used everywhere. First Aid is within 1". |
| D2 | §0 decides who goes first. §0.2 no longer says "Player A activates first". |
| D3 | A winning DODGE moves first, then the attack resolves against the new position. Move up to 1" per success. |
| D4 | Only STEALTH models can have SHROUD. |
| D5 | SHROUD gives +1 ARM against BLAST and stacks with cover. |
| D6 | Condition tokens stack; the conditions table's Removed by column sets their duration. |
| D7 | Scatter: 1" per failed die (2" for SCATTER TWICE), all in one random direction. No failures = direct hit. |
| D8 | SMOKE is now SMOKE (X); X is the persistence TN. Old name kept as an alias. X is the starting TN and drops by 1 each round the smoke stays; Smoke Grenades and Spore Cloud are SMOKE 7 (`db/44_smoke_persistence.sql`). |
| D9 | The power names its attribute. CHANNEL (X) says which powers a model can use. Sustaining needs no roll. |
| D10 | COMMAND has the Command and Movement tags. No armor penalty. New §12.1 example. |
| D11 | Any model, HORDE models included, can react to a STRIKE with a STRIKE or a DODGE for free (no token, no AP, no penalty). Arc rules still apply. |
| D12 | "The Horde" = the enemy side; "HORDE model" = the keyword. The OVERWATCH and reaction limits are for HORDE models. "Never DOWNED" is kept for every enemy model, as the app does. |
| D13 | AURA (X): friendly models within 8" gain trait X, unless the aura lists another range. |
| G1 | A test passes with 1 success unless the rule asks for more. |
| G2 | Unused OVERWATCH tokens are removed at the start of the model's next activation. The game board does it too. |
| G3 | PvE: no free tokens; the side with activations left takes them one after another. The PvP rule keeps free tokens. The board hint follows PvE. |
| G4, G5 | ADVANTAGE and DISADVANTAGE cancel one for one. Removal order: failed dice, singles, criticals (reversed for DISADVANTAGE). |
| G6 | Contesting a power is free; if the target wins, the power fails. |
| G7 | BRUTAL (X): if at least 1 hit gets through ARM, add X wounds. Applied after ARM in §6.1. |
| G8 | First Aid needs no test. HEALING (X) on a DOWNED model: 1 wound per success, minimum 1. (Medical Gauntlet: Medic only.) |
| G9 | 1d5 = 1d10 halved, rounded up. The only exception to rounding down. |
| G10 | No ranged attack at a target within 1" of a model friendly to the attacker. |
| G11 | Contest wording approved: "wins the contest", tie-breakers, "a DODGE succeeds". |
| G12 | A model with an OVERWATCH token must spend it before its READY token. |
| G13 | Models block LoS by volume, friendly and enemy alike, but never give cover. Volume beats sculpt. |
| G14 | Own volume heights for GW base sizes (§4.0): 25mm 30mm, 28.5mm 40mm, 32mm 45mm, 40mm 50mm, 50mm 60mm; larger and oval: agree before the game. Starting values, marked as a playtest note. |
| G15 | Threat value = Threat Cost; ties: the players choose. |
| G16 | HEADSHOT: each critical scores 4 hits instead of 2. Every critical counts. |
| G17 | CONSUME triggers on CASUALTY. |
| G18 | WILL +(X): "(usually INTERACT actions)" removed. |
| G19 | Keyword definitions: left blank for a later keyword rework. |
| G20 | `{{sec:slug}}` prints a section's current number as a link. All 50 references in the rulebook now use it. |
