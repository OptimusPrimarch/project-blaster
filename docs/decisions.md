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
| Q7 | Melee does **not** bypass ARM. Fix BLIND's wording and rulebook §6.3. |
| Q8 | Allow stacking for now; review later. |
| Q9 | Use the sheet's names as canonical codes; rulebook names become aliases. |
| Q10 | Knights gain **2** tokens on OVERWATCH; Order of the Vigilant gives 3. (Rulebook OVERWATCH text to be updated.) |
| Q11 | Keep ENGULF, REACH, STAGGER, SMOKE (X), HACKED/JAMMED unless an existing sheet rule already covers them. |
| Q12 | HULKING TALONS variants are intentional variety: model as **variants of one base weapon**. |
| Q13 | Use the rulebook's PINNING (X) text for now. |
| Q14 | SCATTER needs a redesign (faster, clearer about where the TN comes from). Brainstorm. |
| Q15 | Bolster usable with both attributes for now; powers need a wider review. |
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
