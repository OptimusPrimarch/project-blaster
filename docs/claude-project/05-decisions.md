# Voidwatch APEX rebuild: decision log

Answers to `docs/apex-design-review.md` (2026-12-17). Newest decisions at the bottom of each section.

## Ground rules
- **Data beats document.** When the sheet/app and the rulebook disagree, the sheet wins unless noted.
- **One source of truth for rules text:** the database. It is exported to this repo (backup + diff history) and to a layout-ready format for print.
- **Normalize to 3NF/4NF** where it makes sense; no comma lists, no values hidden in text.
- **Build order favors playtesting.**

## Platform
| Topic | Decision |
|---|---|
| Workload type | **Transaction Processing** (Always Free). APEX is included. The separate *APEX Service* type blocks direct client connections (SQL*Net), which the GitHub export pipeline needs. |
| Database version | Newest offered (26ai). Avoid 19c. |
| APEX version | Whatever ADB ships (latest). |
| Workspace / schema | `VOIDWATCH_GAME` for both. |
| Inactivity | Export the app + rules to GitHub; optional scheduled HTTPS keep-alive every 2-3 days. |
| Player squads from the old app | Not migrated. |

## Part A (structure): all accepted
| # | Decision / note |
|---|---|
| A1-A2 | Real trait tables + **alias table** (plural, verb form, legacy names, abbreviations: FLY/FLYER, ANTI-INF). One canonical `CODE`, many aliases. |
| A3-A4 | Tabs become tables. Enemy weapons become real items, rendered in context. |
| A5-A12 | Accepted. Columns and text strings become tables everywhere. Orders open up: no name-based rules. |
| A13 | Build munitions properly, **but brainstorm "combi-weapons"** (player-composed weapon mock-ups) first. |
| A14 | Accepted. |
| A15 | Accepted; **brainstorm** a better Spawn model. |
| A16 | Accepted; **overhaul conditions** for both table play and data. |
| A17 | One source of truth. Needs a styled PDF export **or** an export workflow into Affinity. Rules text always backed up to the repo. |
| A18-A19 | Accepted. |

## Part B (rules)
| # | Decision |
|---|---|
| Q1 | **Data is correct** (armor sets attributes; wounds = class base + armor mod). Rulebook Appendix A gets regenerated from data. |
| Q2 | Orders should matter and offer cool things, **without making attributes/tests trivial**. Class keeps the +1 for now. Orders: brainstorm. |
| Q3 | Squad size is a setting: min 2 (maybe 3), max ~12. **Threat must scale with knight count.** |
| Q4 | Gear validation at build time. In play: first weapon swap is free, further swaps cost an action (exact cost TBD vs rules). Hand tracking only at build time. |
| Q5 | Dictionary BRUTAL is correct (only applies if the attack gets through ARM). |
| Q6 | Dictionary GUIDED is correct. |
| Q7 | Melee does **not** bypass ARM. Fix BLIND's wording and rulebook §6.3. Cover gives no ARM against melee. *(Done: BLIND at first load; §6.3 and §4.2 in `db/41_rulebook_errata.sql`.)* |
| Q8 | Allow stacking for now; review later. |
| Q9 | Use the sheet's names as canonical codes; rulebook names become aliases. |
| Q10 | Knights gain **2** tokens on OVERWATCH; Order of the Vigilant gives 3. *(Done: rulebook OVERWATCH action in `db/41_rulebook_errata.sql`; game board **Overwatch +N** button.)* |
| Q11 | Keep ENGULF, REACH, STAGGER, SMOKE (X), HACKED/JAMMED unless an existing sheet rule already covers them. |
| Q12 | HULKING TALONS variants are intentional variety: model as **variants of one base weapon**. |
| Q13 | Use the rulebook's PINNING (X) text for now. |
| Q14 | SCATTER needs a redesign (faster, clearer about where the TN comes from). Brainstorm. |
| Q15 | Bolster usable with both attributes for now; powers need a wider review. *(Done 2027-01-01: Spells, Creeds and Directives; Bolster is retired.)* |
| Q16 | CUSTOM AMMO gets rebuilt (Deathwatch-style special ammo). Brainstorm. |
| Q17 | Give LEAPER NIGHTMARE a CHANNEL trait or drop PSIONIC: fix now, review later. |
| Q18 | Empty factions show as "coming later". |

## Part C (features)
| # | Decision |
|---|---|
| N1 | At least the dictionary; lay groundwork for the full book with export. |
| N2 | Either an on-the-fly styled PDF, **or** export → Affinity → upload the finished PDF as the served copy. |
| N3 | Yes (important during playtests). |
| N4 | Yes. |
| N5 | Yes: "was that the expected outcome?" checks at the table. |
| N6 | Yes, **admin-only** after playtests. |
| N7 | Yes. |
| N8 | Yes (high priority). |
| N9 | Roles: admin, **commenter** (trusted friends who can leave feedback), reader/player. |
| N10 | Shared game with a **session ID that doubles as a share code**. Concurrent edits wanted if feasible. |
| N11 | Campaigns: wanted, needs rules first. |

## First load (2026-12-17): choices made while loading the sheet
Applied by `tools/gen_load_sql.py`. Review and change in the app as needed.
| Topic | What the load did |
|---|---|
| Faction keywords | SWARM is stored once on the faction, not on each unit. VOIDWATCH faction carries KNIGHT and VOIDWATCH. |
| PARASITE FLYER | Dropped the FLYER *keyword* (it already has the FLYER trait; one code can't be both). |
| LEAPER NIGHTMARE | Dropped PSIONIC (Q17). |
| HULKING TALONS | Base profile ANTI-INFANTRY, STUN 1 (ANTI-INF is an alias). Variant "Siege": BRUTAL 3, STUN 1. |
| GRENADE / MINE / MISSILE on items | Stored as the item's munition type, not as a trait. Venom mines are also MINE. |
| Order of the Watchful | Gets MUNITIONS (CUSTOM AMMO); the three custom ammo rows are munition profiles. Pending the custom ammo brainstorm. |
| Supersoldier | BASELINE ability; the other ten are ORDERs. |
| Powers | "STRAIN n." prefix moved into a column. The two Psionic Lance rows are one power with two access rows (VOIDWATCH/MIND, SWARM/WILL). |
| Conditions | Effects and applied/removed-by text from rulebook §10, renamed to sheet names (PINNED, STUNNED, BURNED). BLIND: ranged attacks only (Q7). TARGETED removes SHROUD. Added HACKED, JAMMED and the HACKABLE keyword. |
| Added terms | PINNING (X) and REACH (X) (rulebook text). Aliases: FLY, BURNING (X), WATCHFUL, PIN, BLINDED, ANTI-INF, ANTI-X, IMMUNE (X), ENGULF (X) → BLAST (X), STAGGER → PINNING 1. |
| OVERWATCH | Definition now says two tokens for a Knight, one for other models (Q10). |

**Open items from the load**
- COMMAND action (rulebook 3.3) not loaded: its code collides with the COMMAND unit keyword. Needs a new name for one of them.
- SMOKE (X) not added: the sheet's SMOKE has no persistence value. Decide in the conditions overhaul.
- ~~PRONE, HUNKERED and INSPIRED have no effect text yet.~~ Done 2026-12-17 (see Later decisions).
- CLAWS (enemy weapon) has no traits in the sheet.

## Later decisions
| Date | Topic | Decision |
|---|---|---|
| 2026-12-17 | App name | **Voidwatch TacNET** (display name; the URL alias stays `voidwatch-codex` so links and the QR code keep working). |
| 2026-12-17 | Short link | GitHub Pages redirect `optimusprimarch.github.io/project-blaster/` (free, in this repo). Printed QR codes point at it, so a changed app URL only needs `site/` updated. |
| 2026-12-17 | Squad builder | Cards + edit dialog; share links open for any signed-in user (read only, copy to own squads); weapon limits by slots as in the old app, hands deferred to the rules review. |
| 2026-12-17 | COMBO downside | A model may attack with each COMBO weapon in the same activation, never both in one action; the second attack is at DISADVANTAGE 1. Text in `db/30_rules_errata.sql`. |
| 2026-12-17 | Game tracker | **Shared game** joined by share code (N10); everyone sees one board. Any player in the game may change any model (playtest trust). |
| 2026-12-17 | Enemies in play | Spawned enemies are tracked on the board as groups (wounds on the front model + models left). |
| 2026-12-17 | Spawn | Old algorithm kept for the playtest (each profile once, random until nothing fits); budget defaults to knights x `THREAT_PER_KNIGHT` and is editable. Spawn redesign stays in the brainstorm queue. |
| 2026-12-17 | Condition text | HUNKERED from the HUNKER trait (+1 ARM, half SPEED, height unchanged). **Provisional, to confirm in playtest:** PRONE = volume only as tall as its base (hidden by low terrain), no Advance or Dodge, moves and stands with REPOSITION; INSPIRED = ADVANTAGE 1 on WILL tests and contests to resist effects, not on Channel rolls. Text in `db/30_rules_errata.sql`. |
| 2026-12-17 | Mobile pass | Every page checked at 320px (smallest phone) and 390px. Reports show each row as a card on phones; card grids, region buttons and the report search fit the screen; touch buttons at least 40px; fields 16px so iPhones don't zoom. Armory lists Name before Type. |
| 2026-12-17 | Playtest extras | Playtest log, dice calculator and printable roster built; rulebook pages deferred. |
| 2026-12-17 | Game companion | Spawn with a game chosen fills only the room left in that table's budget, with new profiles only (no refill of groups already there). **Kill** removes one model (the next steps up at full wounds). **Undo** for 8 seconds after a change, last change only, for the player who made it. |
| 2026-12-17 | Rulebook in the app | The rulebook is read and edited in the app (page 90; admins edit on page 91). The Word file was imported once and is retired; PDF export deferred. Conditions, keyword tables and Appendix A are drawn live from the rules data, so where the Word text and the dictionary differed (ACCURATE, SMOKE, Recon wounds) the app shows the dictionary. Ideas taken from the Warmachine app: one library search across rules and terms, tap-a-term rule popups, rules updates published straight to the app ("Updated" badge for 30 days). |
| 2026-12-17 | Printing | One Print page for squads, games, spawns and threat factions. Cards are tarot size (70 x 120 mm), four per Letter/A4 sheet, black on white with cut lines and wound boxes; a List layout for one-page rosters; an optional rules sheet with every term used. The squad page's old in-page Print roster button is replaced by this page. |
| 2026-12-17 | Errata Q7, Q10 | Rulebook §6.3 now says melee does not bypass ARM (the target's ARM applies), but cover gives no ARM against melee; §4.2 says cover ARM is against ranged attacks only. The OVERWATCH action text says two tokens for a Knight, one for other models, three with Order of the Vigilant (its cross-reference now points to Section 7, Reactions). The game board gets an **Overwatch +N** button: the count comes from `KNIGHT_OVERWATCH_TOKENS` / `UNIT_OVERWATCH_TOKENS`, or from a knight's Order text ("gains N tokens when it takes the OVERWATCH action"). |
| 2026-12-17 | WATCHER / WATCHFUL | WATCHER is the trait's name; WATCHFUL stays as an alias (popup and search still find it). Rulebook §13.1 now says WATCHER. The game board enforces it: a Horde unit without WATCHER gets no Overwatch button and the action is refused. |
| 2026-12-17 | Rules writing standard | `docs/rules-writing-standard.md`, adapted from ASD-STE100: one word one meaning, dictionary terms in UPPERCASE, short sentences, fixed terms (test, hit, friendly, SHROUD, SUSTAIN). First full pass in `docs/rulebook-pass/` (wording only, applied 2026-12-17; rules questions D1-D13 and G1-G20 are open). |
| 2026-12-18 | Rules decisions D1–D13, G1–G20 | Melee range 1"; free reaction to any STRIKE; SHROUD for STEALTH models only; stacking condition tokens; scatter by failed dice; SMOKE (X); OVERWATCH tokens expire at the model's next activation (the board enforces it); PvE has no free tokens for uneven activations; own volume heights. Details: `docs/rulebook-pass/README.md`; applied in `db/43_rulebook_decisions.sql`. |
| 2026-12-18 | Smoke persistence | SMOKE (X): X is the starting persistence TN and drops by 1 each round the smoke stays. Smoke Grenades and Spore Cloud are SMOKE 7. Applied in `db/44_smoke_persistence.sql`. |
| 2026-12-18 | SHROUD and melee range | A STEALTH model regains SHROUD by ending an action in cover and out of every enemy's melee range (1", or X" with REACH), not just out of base contact. Applied in `db/45_shroud_melee_range.sql`. |
| 2026-12-18 | Board: activation flow and trackers | The board follows an activation: **Activate**, **React**, **Done** replace the Ready/Spent/Done cycle button. The activating model prompts its activation tests (BURNED, TARGETED, HACKED, JAMMED) and shows its condition rules; end-of-activation tokens tick down at Done. A turn tracker shows who is next (first side swappable, then alternate; Horde by Threat Cost), and a round tracker handles smoke persistence rolls and the end-of-round checklist. Tests and smoke can be rolled in the app or at the table. |
| 2026-12-24 | Playtest prep | Core stats, attributes and tokens get dictionary entries so their popups work. Empty enemy keywords get definitions: HORDE, SWARM and COMMAND describe what the rules already do; the others are marked as categories with no rules of their own yet (to be designed with G19). COMMAND is both an action and a unit keyword for now (open question). Claude Project pack in docs/claude-project/. |
| 2026-12-24 | Reports and edits | Reports are **classic reports** with one Smart Filters search bar (type, or tap a suggestion chip) instead of Interactive Reports, so there is no Actions menu, saved report or download. APEX's own admin pages (10000+) stay as they are. **Edits happen in a dialog or on their own page, never inline in a grid**, so the player sees the page change when something is saved; the page then says what was saved. Any later catalog editor follows this (it replaces the "spreadsheet-like editing" idea in the design review). The game board still saves each tap in place. |
| 2026-12-24 | STUNNED | STUNNED stops Attack and Channel actions during the model's activation. The text no longer says "next activation", so it also covers STUNNED gained during an activation, as from a failed JAMMED test. That STUNNED ends with the same activation. Applied in `db/48_stunned_wording.sql`. |
| 2026-12-24 | Appendix A | Text and armor table match the catalog (Q1, Q3): the table shows BOD, MND, WIL and the wounds added to the class. A strike team has 2 to 12 Knights; the recommended size is 2 or 3 for each player. Applied in `db/47_appendix_a.sql` and `db/08_book.sql`. |
| 2026-12-24 | Missing values | The 11 weapons, munitions and equipment with no value get one: STUN 1 (8 entries), PINNING 1 (Suppression Cannon), SCATTER 6 (SALVO SPITTER), SCATTER TWICE 6 (ANNIHILATION VENOM CANNON). COMMAND WARRIOR FLYER gets FLYER, which was an oversight. Applied in `db/49_missing_values.sql`. |
| 2026-12-24 | Example missions | New Section 15, Missions, with 3 example PvE missions as **playtest content**: Hold the Beacon, Burn the Nests, Recover the Core. The start budget is 4 Threat Cost for each Knight. **Provisional, to confirm in playtest:** reinforcements fill the table up to 2 Threat Cost for each Knight that started, from round 2. Applied in `db/50_missions.sql`. |
| 2026-12-24 | Rules inside previews | Every rule named in a rule's popup is a link: it opens in the same popup, with a Back button. The Dictionary, Armory and Powers text, the squad builder's gear rules and the game board's condition reminders link their terms too. Matching is in `apex/src/vw-terms.js` (aliases come from `vw_fmt.print_terms_js`). Printed cards stay unlinked. |
| 2026-12-25 | Game board fixes | Before the first playtest: a refused tap shows only the app's reason, and a red bar says when a phone is signed out or offline; a round can't be started twice; taps run one after another, so Undo can't erase a teammate's tap; the BURNED test counts BODY +(X) (Cybernetic Limb). A knight or squad in a game in progress can't be deleted. A knight that becomes a CASUALTY is shown as **KIA** and named under Knights for the rest of the game. |
| 2026-12-25 | Missing values in rules text | SKYSTRIKE and Creeping Tendrils get STUN 1, and Psionic Maw gets PINNING 1. Applied in `db/51_missing_values_text.sql`. |
| 2026-12-25 | Hunkering | **Replaced 2026-12-29 (HUNKER removed).** Knights cannot go PRONE; this is the design intent, because every armor has HUNKER. Hunkering costs 1 AP (Movement): the model removes all of its BURNED tokens, moves up to half its SPEED, and becomes HUNKERED (+1 ARM until it takes any other action). Order of the Stormfront hunkers at full SPEED. The 5 HORDE units with HUNKER can also clear BURNED this way. This replaces the 2026-12-17 HUNKERED text. Applied in `db/52_hunkering.sql`. |
| 2026-12-25 | HUNKERED and reactions | **Replaced 2026-12-29 (HUNKER removed).** A reaction does not end HUNKERED unless the model moves as part of that reaction. So a SHOOT or STRIKE reaction keeps the +1 ARM, and a DODGE that moves the model ends it. Applied in `db/53_hunkered_reactions.sql`. |
| 2026-12-25 | Quick Reference | New page 92, **Quick Reference**: 16 short cards with the rules used most, closed until tapped, for a phone at the table. The cards are the rulebook's Quick Reference chapter, rewritten in short sentences, so there is one text to maintain and admins edit it like any section. Sustain is now part of the Channeling card. If a card and the full rule disagree, the full rule wins. Applied in `db/54_quick_reference.sql` and `db/08_book.sql`. |
| 2026-12-25 | Playtest feedback | Every signed-in player can add feedback to the Playtest Log, from the log or from the game board. Everyone can read all of it. Only the author or an admin can change or delete an entry, and only an admin sets its status (Open, Done, No change). The host's notes at End game stay as they were. Applied in `db/55_playtest_feedback.sql`, pages 81, 87 and 88. |
| 2026-12-26 | GROUP ATTACK | When 2 or more models in a SWARM group attack the same target with the same weapon, they make 1 attack roll, with 2 more dice for each attacker after the first. All the dice count, so a contest against a group is harder: this is intended. The target can make only 1 reaction, and subtracts ARM once. Not for BLAST weapons. This makes the Horde's turn faster. **To confirm in playtest:** if groups are too deadly, use 1 more die for each attacker. Rejected: ADVANTAGE for each attacker (it levels off) and automatic hits. Applied in `db/56_group_attack.sql`. |
| 2026-12-26 | CLEAVE and SWEEP | One attack roll: the hits also apply to each visible enemy within X" of the target, and each model subtracts its own ARM. CLEAVE stays melee only, SWEEP ranged only. The old text ("may also affect") did not say how. Applied in `db/57_cleave_sweep_group_contest.sql`. |
| 2026-12-26 | Winning a contest against a GROUP ATTACK | If the target wins with a STRIKE, remove the 2 worst dice from the group's roll for each attacker that becomes a CASUALTY; the others still attack. If it wins with a DODGE, the attack misses only if the target leaves the range of every attacker. Applied in `db/57_cleave_sweep_group_contest.sql`. |
| 2026-12-26 | Pistol ranges | HAMR Pistol and HAMR Heavy Pistol get RANGE 12", the same as Execution Pistol and Plasma Pistol; the missing range was an oversight. Flamethrower Pistol and Fusion Pistol keep TEMPLATE (S). Laser Pistol has no range on purpose: it fires a beam. Applied in `db/58_pistol_ranges.sql`. |
| 2026-12-26 | VOLATILE | A VOLATILE weapon overheats on a 10 in its own attack roll: one 10 deals 1 wound to the wielder, 2 or more deal 1d5 instead. Dice removed by ADVANTAGE or DISADVANTAGE count. There is no MIND test. The average falls from 1.6 wounds a shot (MIND 6) to about 0.45. Twin Plasma Blitzers get VOLATILE too. Plasma stays at PEN 2, and gets no BRUTAL, because BRUTAL is the identity of HAMR weapons. Rejected: counting failed dice, because overheating should not depend on the target's SIGNATURE. Applied in `db/59_volatile_overheat.sql`. |
| 2026-12-29 | Powers on the game board | A caster's card has a **Powers** button that shows its channeling TN (WILL or MIND) and opens its powers, so nobody leaves the board to channel. The list comes from CHANNEL (X) and `vw_power_access`, so a new power, or a CHANNEL trait given to another class or unit, appears by itself. AURA (X), INSPIRING (X), DAMPENER and IMBUED are listed too. Commander has no commands or tactics in the rules yet, so its card shows none. Code: `vw_game_api.powers_html`. |
| 2026-12-29 | Back to game | While a player has a game in progress, every page shows a **Back to game** button (bottom right) that reopens the board at the model they were looking at. In several games, it returns to the board opened last since signing in, else to the game that changed last, and shows its title. A game nobody ended stops showing 24 hours after its last change, until its board is opened again. The button is on the Global Page, so a new page gets it by itself. Code: `db/60_back_to_game.sql`, `apex/src/vw-back.js`. |
| 2026-12-29 | One attack, one target | All the wounds of an attack go to its target, even if it is in a group, and extra wounds are lost. Only SWEEP, CLEAVE, TEMPLATE and BLAST affect more than 1 model: that is what they are for (Section 6.4). Applied in `db/61_single_target_damage.sql`. |
| 2026-12-29 | DOWNED before CASUALTY | The attack or effect that makes a Knight DOWNED cannot also make it a CASUALTY, however large it is. A Knight becomes a CASUALTY only from a later attack or effect, or if it is still DOWNED at the end of the round (Section 6.5). Enemy models still skip DOWNED (Section 13.1). Applied in `db/61_single_target_damage.sql`. |
| 2026-12-29 | Flame and fusion weapons hit automatically | PT-1. A teardrop template (TEMPLATE (S) or TEMPLATE (L)) is placed with its narrow end against the attacker's base. There is no attack roll: each model under it that the attacker can see takes the weapon's BLAST hits, friendly models too. BLAST values: Flamethrower Pistol 2; Flamethrower, Heavy Flamethrower, Twin Flame Blitzers and Fusion Pistol 3; Fusion Cannon and Heavy Fusion Cannon 4. The rule that a target cannot be within 1" of a friendly model does not apply to a teardrop. Applied in `db/62_flame_blast.sql`. |
| 2026-12-29 | BLAST, ANTI-(X) and DODGE | ANTI-(X) gives a BLAST weapon 1 more hit, because there is no roll to add dice to. BLAST hits count as successes for BURN and STUN. For contests, see the next BLAST decision (no contest). **To confirm in playtest:** ADVANTAGE and DISADVANTAGE have no effect on a BLAST weapon, so a second COMBO attack with a flame or fusion weapon has no penalty. Applied in `db/62_flame_blast.sql`. |
| 2026-12-29 | Sniper weapons are HEAVY | HAMR Precision Rifle and Laser Executor get HEAVY: a Sharpshooter must BRACE (1 AP) before firing, and again after moving. This gives the carbines a purpose in that class as the mobile choice. HAMR D.M.R. is not a sniper-only weapon and does not change. Applied in `db/63_sniper_medic_weapons.sql`. |
| 2026-12-29 | Medic weapons | Execution Pistol goes from BRUTAL 3, PEN 3 to BRUTAL 2, PEN 2, and Recon Medics can no longer take it; Reinforced and Tactical Medics can. Recon Medics get the HAMR Scoped Carbine instead. Breacher Medics already have the HAMR Spitfire. Applied in `db/63_sniper_medic_weapons.sql`. |
| 2026-12-29 | HAMR Carbine for Recon Medics only | Medics can take the HAMR Carbine in Recon armor, not in Tactical armor: the Recon Medic represents a helix adept. Scout, Sharpshooter and Commander keep it as before. For this, the app can now limit a class to one armor for an item (`VW_ITEM_ALLOWED_CLASS.ARMOR_ITEM_ID`), and the Armory shows it in the Armor column. Applied in `db/64_class_armor_limit.sql`. |
| 2026-12-29 | BLAST attacks have no contest | A BLAST attack rolls no dice, so it makes no contest and there are no ties to settle. A DODGE resolves before it: the model moves up to 1" per success, then the hits apply if it is still in the blast or under the template. A SHOOT or STRIKE resolves after it, if the model can still act. This covers every BLAST weapon, including those that scatter (Section 9.1). Accepted: a model on OVERWATCH cannot stop a flamethrower before it fires. Rejected: BLAST hits as contest successes, with a tie rule. Applied in `db/65_blast_no_contest.sql`. |
| 2026-12-29 | Reaction timing | Only a reaction to an attack is a contest. Against any other action, the triggering model completes its action, then the reaction resolves. If that model moved, the reacting model chooses a point on its path where it could see it: no safe dash across an alley. The model always finishes its move, and is DOWNED where the move ended. A model cannot react to a reaction. If both attacks are BLAST attacks, the activating model's resolves first. Rejected: letting the triggering model contest a reaction to its move, because it adds a decision and a roll for little gain. Applied in `db/66_reaction_timing.sql`. |
| 2026-12-29 | HUNKER removed | PT-4. A separate action that was almost the same as REPOSITION cost more than it gave. Knights and the 5 HORDE units that had HUNKER now use REPOSITION, and have the trait UPRIGHT: "This model cannot become PRONE." The restriction on PRONE is still the design intent. The HUNKERED condition and its +1 ARM are gone. REPOSITION still clears BURNED tokens, and Order of the Stormfront repositions at full SPEED. Applied in `db/67_upright_shroud_ambush.sql`. |
| 2026-12-29 | Cover for SHROUD | PT-7. For SHROUD only, a model is in cover if it is within 1" of terrain that can give cover, whichever enemies can see it. Checking cover from every enemy was too slow with many models. Cover for ARM (Section 4.2) does not change. Applied in `db/67_upright_shroud_ambush.sql`. |
| 2026-12-29 | SHROUD and AMBUSH | PT-8. A model that ends an action in an enemy's melee range loses SHROUD: this is how it was played, but the rules did not say it. AMBUSH therefore checks the start of the activation: a model that has SHROUD then has ADVANTAGE 2 on its attacks during that activation. Before, AMBUSH needed only STEALTH, so it was always on. Applied in `db/67_upright_shroud_ambush.sql`. |
| 2026-12-29 | Plasma Launcher | PT-9. ACCURATE 1 becomes ANTI-BEAST and ANTI-MONSTER: its role is medium and moderately armored heavy threats. It keeps HEAVY, PEN 2 and VOLATILE. Applied in `db/67_upright_shroud_ambush.sql`. |
| 2027-01-01 | BURNED always hurts | PT-10. BURN was too easy to resist. When a BURNED model activates, it takes 1 wound that ignores ARM, however many tokens it has. Then it makes a BODY test and removes 1 token for each success. More tokens burn longer; they do not deal more wounds at once. REPOSITION still clears every token. Rejected: a test that needs 2 successes, and 1 wound for each token without a test. **To watch in playtest:** many Swarm weapons have BURN, so Knights feel it too; a Knight with 1 wound left that is BURNED is DOWNED when it activates. Applied in `db/68_burned_every_activation.sql` and `db/07_game.sql`. |
| 2027-01-01 | Voidlash | PT-3. Every model with CHANNEL (X) has the power Voidlash (Section 11.7): STRAIN 1, 18", 1 wound, or 2 with at least 1 critical, ignoring ARM. The target cannot contest it, and it cannot be DOWNED. The 10 enemy caster units have it too; their Threat Cost did not change. **To watch in playtest.** Applied in `db/69_powers.sql`. |
| 2027-01-01 | Limits on powers | A model can manifest each power once in each activation, and a power cannot target a model with SHROUD. A power is not an attack unless it says so. A target contests with WILL, unless the power names another attribute or says that it cannot (Sections 11.1, 11.4). Applied in `db/69_powers.sql`. |
| 2027-01-01 | Spells, Creeds and Directives | PT-5. The Warlock has 6 Spells, mostly against the enemy; the Zealot has 6 Creeds, mostly for friendly models; the Commander has 6 Directives. A Directive uses the COMMAND action (1 AP) and needs no roll (Section 12.2, trait TACTICIAN). A Commander is not a caster. Psionic Lance uses 1 roll instead of 2. Living Weapons gives a STRIKE instead of AP. Psionic Shield became Aegis. Bolster, Expedience and Exalted Rage are retired. Approved by Darryl as "good enough for now". **To watch in playtest:** Covering Fire on a Heavy Gunner. Applied in `db/69_powers.sql`. |
| 2027-01-01 | DOWNED puts out the fire | A model that becomes DOWNED removes all of its BURNED tokens. Without this, a BURNED Knight that got First Aid (1 wound) was DOWNED again when it activated. Applied in `db/70_downed_burned.sql` and `db/07_game.sql`. |

## Brainstorm queue (open)
1. Combi-weapons / weapon composition (A13)
2. Conditions overhaul (A16, Q8)
3. Custom ammo (Q16)
4. Scatter redesign (Q14)
5. Spawn and threat scaling by knight count (A15, Q3)
6. Orders (Q2)
7. Weapon swapping in play (Q4)
8. Powers and attribute review (Q15)
9. Campaign rules (N11)
