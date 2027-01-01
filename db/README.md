# Voidwatch database scripts

Builds the Voidwatch schema and loads the game data. Target: Oracle Autonomous Database (Always Free, 26ai) with APEX. All objects are prefixed `VW_`.

## Files (run in this order)

| File | What it does | Safe to re-run? |
|---|---|---|
| `00_drop_all.sql` | **Deletes every `VW_` object and all data.** Only for a clean rebuild. | Yes (destructive) |
| `01_tables.sql` | 39 tables, keys, check constraints, comments. | No (run 00 first) |
| `02_audit.sql` | Packages `VW_AUDIT` and `VW_SCHEMA_UTIL`. Adds audit columns, indexes every foreign key, generates the audit/change-log triggers. | Yes |
| `03_catalog_api.sql` | Package `VW_CATALOG`: lookups by name and the checked trait writers. | Yes |
| `04_views.sql` | Package `VW_FMT` and the display views (`VW_UNIT_V`, `VW_ITEM_V`, `VW_TRAIT_V`, `VW_DATA_HEALTH_V`...). | Yes |
| `05_auth.sql` | Package `VW_AUTH`: the app's sign-in hook (records the player, gives new accounts the Player role). | Yes |
| `06_squad.sql` | View `VW_KNIGHT_V` and package `VW_SQUAD_API`: squad builder rules, saving, share codes, card HTML. | Yes |
| `07_game.sql` | Package `VW_GAME_API`: Spawn generator (TTS code), shared game board (wounds, activation flow and prompts, OVERWATCH, conditions, turn and round tracker, smoke), game log and playtest log. Adds a few game columns. | Yes |
| `08_book.sql` | Package `VW_BOOK_API`: the in-app rulebook (Markdown to HTML, live tables, term popups, contents, search, admin editing). Adds `VW_BOOK_SECTION.NUM`. | Yes |
| `09_print.sql` | Package `VW_PRINT_API`: the Print page (tarot cards, lists, rules sheet) for squads, games, spawns and threat factions. | Yes |
| `10_seed_reference.sql` | Attributes, settings, loadout slots, spawn rules. | No (empty tables only) |
| `20_load_catalog.sql` | **Generated.** Terms, aliases, factions, classes, armor, weapons, equipment, Orders, munitions, enemy units, powers. | No (empty tables only) |
| `30_rules_errata.sql` | Rules text changes made after the first load (newest at the bottom). | Yes |
| `40_rulebook.sql` | **Generated once** from the Word rulebook (`tools/import_rulebook.py`). Adds only sections whose slug is missing, so it never overwrites edits made in the app. | Yes |
| `41_rulebook_errata.sql` | Rulebook text changes after the import (each replaces one exact sentence, so app edits are kept). | Yes |
| `42_rulebook_edit_pass.sql` | **Generated** by `tools/gen_book_patch.py` from `docs/rulebook-pass/`: the wording pass to `docs/rules-writing-standard.md`. Changes a section or term only if its text still matches the snapshot, so app edits are kept. | Yes |
| `43_rulebook_decisions.sql` | **Generated** the same way from `docs/rulebook-pass/decisions/`: the rules decisions D1–D13 and G1–G20 (renames SMOKE to SMOKE (X) first). | Yes |
| `44_smoke_persistence.sql` | Smoke thins out: the SMOKE (X) persistence TN drops by 1 each round; Smoke Grenades and Spore Cloud are SMOKE 7. Exact-sentence replaces, safe to re-run. | Yes |
| `45_shroud_melee_range.sql` | SHROUD is regained only out of every enemy's melee range, not just out of base contact. Exact-sentence replaces, safe to re-run. | Yes |
| `46_playtest_prep.sql` | Dictionary gaps before the 2026-12-26 playtest: entries for ARM, SPEED, SIGNATURE, BODY, MIND, WILL, CASUALTY, READY, SPENT (+ SPD, SIG, BOD, MND, WIL), definitions for the 20 empty enemy keywords, and "ARM (armor)" in Section 1.1. No rule changes. Safe to re-run. | Yes |
| `47_appendix_a.sql` | Appendix A text matches the catalog (decisions Q1, Q3): armor sets attributes, class adds 1, wounds = class + armor, 2 to 12 Knights. Exact-sentence replaces, safe to re-run. The armor table itself is drawn by `08_book.sql`. | Yes |
| `48_stunned_wording.sql` | STUNNED applies during the model's activation, not "next activation" (dictionary and Section 10 table). Exact-sentence replace, safe to re-run. | Yes |
| `49_missing_values.sql` | Values for the 11 catalog traits that had none (STUN 1, PINNING 1, SCATTER 6, SCATTER TWICE 6), and FLYER for COMMAND WARRIOR FLYER. Fills only empty values, safe to re-run. | Yes |
| `50_missions.sql` | Section 15, Missions: mission rules and 3 example PvE missions, and a link to them in Section 0. Adds only missing sections, so app edits are kept. How to remove them is at the top of the file. | Yes |
| `51_missing_values_text.sql` | STUN 1 in SKYSTRIKE and Creeping Tendrils, PINNING 1 in Psionic Maw. Exact-text replaces, safe to re-run. | Yes |
| `52_hunkering.sql` | HUNKER clears BURNED tokens and rules out PRONE; HUNKERED ends on any other action; Order of the Stormfront applies when hunkering. Exact-text replaces, safe to re-run. | Yes |
| `53_hunkered_reactions.sql` | A reaction removes HUNKERED only if the model moves as part of it. Exact-text replace, safe to re-run. | Yes |
| `54_quick_reference.sql` | Rewrites the Quick Reference chapter as 16 short cards (shown on page 92). Adds missing cards and replaces the old one-line texts only if unchanged, so app edits are kept. | Yes |
| `55_playtest_feedback.sql` | Package `VW_FEEDBACK_API` and 2 columns on `VW_COMMENT`: players add feedback to the Playtest Log. Authors change their own entries; admins change any and set the status. | Yes |
| `56_group_attack.sql` | GROUP ATTACK: a SWARM group makes 1 attack roll against a target (Sections 13.2 and 7.1, the Horde card, dictionary entry). Skips text that already has the rule, safe to re-run. | Yes |
| `57_cleave_sweep_group_contest.sql` | CLEAVE and SWEEP use 1 attack roll; what happens when the target of a GROUP ATTACK wins the contest (Section 13.2, dictionary). Exact-text replaces, safe to re-run. | Yes |
| `58_pistol_ranges.sql` | RANGE 12" for HAMR Pistol and HAMR Heavy Pistol. Adds it only where missing, safe to re-run. | Yes |
| `59_volatile_overheat.sql` | VOLATILE overheats on a 10 instead of a MIND test; Twin Plasma Blitzers get VOLATILE. Exact-text match, safe to re-run. | Yes |
| `61_single_target_damage.sql` | All the wounds of an attack go to its target and extra wounds are lost; a Knight always goes DOWNED before it is a CASUALTY (Sections 6.1, 6.4, 6.5, 2 Quick Reference cards, dictionary). Exact-text replaces, safe to re-run. | Yes |
| `62_flame_blast.sql` | BLAST values for the 7 flame and fusion weapons; ANTI-(X), BLAST (X) and teardrop TEMPLATE rules, and the sections and Quick Reference cards that assumed an attack roll or a DODGE contest. Exact-text replaces, safe to re-run. | Yes |
| `63_sniper_medic_weapons.sql` | HEAVY on the HAMR Precision Rifle and Laser Executor; Execution Pistol to BRUTAL 2, PEN 2 and no Recon armor; HAMR Scoped Carbine for Recon Medics (Changes 22 to 24). Safe to re-run. | Yes |
| `64_class_armor_limit.sql` | A class can be limited to one armor for an item (`VW_ITEM_ALLOWED_CLASS.ARMOR_ITEM_ID`); HAMR Carbine for Medics in Recon armor only (Change 25). On an existing database, run it before `04_views.sql` and `06_squad.sql`. Safe to re-run. | Yes |
| `65_blast_no_contest.sql` | A BLAST attack does not make a contest: a DODGE resolves before it, a SHOOT or STRIKE after it (Sections 6.1, 7.3, 7.4, 8.2, 9.1, the Dodge action, 2 Quick Reference cards, dictionary). Exact-text replaces, safe to re-run. | Yes |
| `66_reaction_timing.sql` | When a reaction resolves: only a reaction to an attack is a contest, and a reaction to a move can use any visible point on its path (Sections 6.3, 7.1, 7.3, 7.4, the Dodge action, the Reactions card, dictionary). Exact-text replaces, safe to re-run. | Yes |
| `67_upright_shroud_ambush.sql` | HUNKER becomes the trait UPRIGHT and the HUNKERED condition is deleted; cover for SHROUD, and SHROUD ends in melee range; AMBUSH; Plasma Launcher keywords (Changes 28 to 31). Exact-text replaces, safe to re-run. | Yes |
| `68_burned_every_activation.sql` | BURNED always deals 1 wound, then each success of the BODY test removes 1 token (Change 39): dictionary, Sections 1.2 and 10, 2 Quick Reference cards. Run it with the `07_game.sql` of the same date. Exact-text replaces, safe to re-run. | Yes |
| `69_powers.sql` | Voidlash for every caster, the Warlock's Spells, the Zealot's Creeds and the Commander's Directives; limits and contests for powers; new Sections 11.7 and 12.2 (Changes 32 to 38). Adds KIND and UNIVERSAL to `VW_POWER`: run `04_views.sql`, `07_game.sql` and `09_print.sql` after it on a live database. Safe to re-run. | Yes |
| `70_downed_burned.sql` | A model that becomes DOWNED removes all of its BURNED tokens (Change 40): Section 6.5, the DOWNED entry, the Downed and First Aid card. Run it with the `07_game.sql` of the same date. Exact-text inserts, safe to re-run. | Yes |

## Run it in APEX (first time)

1. Sign in to your workspace (`VOIDWATCH_GAME`).
2. **SQL Workshop > SQL Scripts > Upload**. Upload the `.sql` files, one at a time.
3. Run them in the order above. You can skip `00` on a brand-new schema.
4. After each run, open the results and check that **Statements with errors = 0**. The scripts end with a query for invalid objects, which should return no rows.
5. `20_load_catalog.sql` ends by counting rows per table. Expected: 126 terms, 35 units, 136 items, 16 powers.

If a script fails partway through, run `00_drop_all.sql` and start again from `01`.

> **ORA-01031 (insufficient privileges) on `02_audit.sql`?** APEX runs scripts without database roles, so the schema needs direct grants. As `ADMIN` (Database Actions > SQL):
> `grant create table, create view, create procedure, create trigger, create sequence to VOIDWATCH_GAME;`

## One-time ADB setup (needed before any data loads)

1. **Storage quota.** A new APEX workspace schema may have no quota, and every insert then fails with ORA-01950. As `ADMIN` (Database Actions > SQL):
   `alter user VOIDWATCH_GAME quota unlimited on DATA;`
2. **REST-Enabled SQL** (lets scripts run over HTTPS, without SQL Workshop). As `VOIDWATCH_GAME` in SQL Workshop > SQL Commands:
   ```sql
   begin
     ords.enable_schema(p_enabled => true, p_schema => 'VOIDWATCH_GAME',
       p_url_mapping_type => 'BASE_PATH', p_url_mapping_pattern => 'voidwatch_game',
       p_auto_rest_auth => true);
     commit;
   end;
   ```
   The endpoint is `https://<adb-host>/ords/voidwatch_game/_/sql` and needs the schema login (Basic auth).
   `tools/run_sql.py` posts script files to it (set `VW_SQL_URL`). In a Claude cloud session, the login is a network secret on the environment.

## Day-to-day rules

- **The database is the source of truth now.** Edit rules and profiles in the app (or in SQL), not in the spreadsheet. The spreadsheet was only the source for this first load.
- **After any table change** (new table or column), run this so audit columns, foreign key indexes and triggers stay complete:
  ```sql
  begin vw_schema_util.refresh_all; end;
  ```
- **Write traits through `VW_CATALOG`**, not with plain inserts. It checks that the value fits the term (a number for BRUTAL (X), a keyword for ANTI-(X), an attribute for CHANNEL (X)):
  ```sql
  begin
    vw_catalog.item_trait(vw_catalog.item_id('WEAPON', 'HAMR Rifle', 'VOIDWATCH'), 'PEN (X)', p_num => 1);
  end;
  ```
- **Bulk loads:** call `vw_audit.set_logging(false)` first so the change log isn't filled, then `set_logging(true)`. Audit columns are still stamped.
- **Review list:** `select * from vw_data_health_v;` shows missing definitions, unused terms and empty profiles.

## The APEX app (app 100)

The app's source is the split SQL export in `apex/f100/` (one file per page). It is installed and exported over the same REST endpoint:

```bash
python3 -I tools/gen_apex_pages.py      # regenerate the generated pages (10-74, 9000-9001, global page)
python3 -I tools/apex_app.py import     # install apex/f100 into the workspace (replaces app 100)
python3 -I tools/apex_app.py export     # pull the app back after edits in the App Builder
```

- Generated pages are defined in `tools/gen_apex_pages.py` (catalog) and `tools/gen_apex_squads.py` (squad builder, pages 70-74). Their scripts and styles are in `apex/src/`. Phone layout for every page (wrapping buttons, report rows shown as cards, touch-sized buttons, no zoom on field tap) is `apex/src/vw-mobile.css` and `vw-mobile.js`, inlined on the Global Page (page 0).
- **Export after every App Builder session**, then commit, so the builder changes aren't overwritten by the next import.
- The export's session checksum salt is a secret. The tool keeps it in `apex/.local/` (ignored by git) and puts it back on import.
- Import uses a staging table `DEV_APP_FILE` in the schema.

To change a few pages in the live app, install only those: `python3 -I tools/deploy_pages.py only 87,88`. It saves a
backup first and prints the `undo` command. The rest of the app is not replaced, so two people can deploy different pages.

### Sign-in

- Players sign in with Google (scheme "Google Sign-In", web credential `google-oauth`).
  `vw_auth.post_login` (05_auth.sql) records them in `vw_player` and gives new accounts the Player role.
- Admin backup login with the workspace account:
  `/ords/r/voidwatch_game/voidwatch-codex/login?request=APEX_AUTHENTICATION%3Doracle-apex-accounts`
- `tools/apex_app.py import` skips workspace components (the Google credential), because
  re-installing one wipes its stored client secret. Use `--with-workspace` only on a fresh workspace,
  then re-enter the secret in Workspace Utilities > Web Credentials.

### Daily keep-alive and backup (GitHub Actions)

`.github/workflows/keepalive-export.yml` runs every day at 11:23 UTC (and on demand from the Actions tab):
it runs one query (Oracle counts SQL over HTTPS as activity, which stops the 7-day auto-stop) and
exports app 100 into `apex/f100`, committing only when something changed. It needs the repository
secrets `VW_SQL_URL`, `VW_SQL_USER` and `VW_SQL_PASSWORD`, and only runs on its schedule from `main`.
A failed run (usually: database already stopped) emails you; start the database, wait 5 minutes, re-run.

## Regenerate the catalog load

Only needed to reload from the spreadsheet (for example, into a fresh database):

```bash
python3 -I tools/gen_load_sql.py "Voidwatch Threats Sheet.xlsx" db/20_load_catalog.sql
```

The generator stops on any trait token it can't match to a term, so typos are caught before the load. Its data fixes and term classifications are listed at the top of `tools/gen_load_sql.py`.

## Key design points

- **One vocabulary table.** `VW_TERM` holds every rules word: traits, keywords, conditions, actions, munition types and concepts. `VW_TERM_ALIAS` maps other spellings (FLY, ANTI-INF, STAGGER) to the canonical code.
- **Typed trait values.** A trait row stores a number, another term, an attribute, or a nested trait (`parent_id`). The `(X)` is never stored in text. The views rebuild the printed label (`SWEEP 3"`, `ANTI-INFANTRY`, `AURA (ACCURATE 1)`).
- **"No rows" means "no restriction".** An item with no `VW_ITEM_ALLOWED_CLASS` rows is open to every class. The same applies to required armor. A row with `ARMOR_ITEM_ID` set allows the class only with that armor.
- **Audit.** Every table has `CREATED_BY/AT`, `UPDATED_BY/AT` and `ROW_VERSION`. Catalog and rules tables also log column-level changes to `VW_CHANGE_LOG`, which will feed the errata page. Game tables are not logged; `ROW_VERSION` catches two players editing the same model at once.

## Short link (GitHub Pages)

`https://optimusprimarch.github.io/project-blaster/` forwards to the app. Anything after it is passed on as an
APEX page alias plus query string, e.g. `.../project-blaster/squad?code=ABCD2345` opens that shared squad.

- Files: `site/` (index.html, 404.html, redirect.js). The app URL is in all three: update them if it ever changes.
- Published by `.github/workflows/pages.yml` on pushes to `main` that touch `site/`, or run it by hand (Actions tab).
- One-time setup: repository **Settings > Pages > Build and deployment > Source: GitHub Actions**.
- QR code for the short link: `docs/img/tacnet-qr.png`. The old `docs/img/app-qr.png` (long URL) still works.

## Playtest pages (Spawn, Games, Dice, Playtest Log)

Generated by `tools/gen_apex_games.py` (run `tools/gen_apex_pages.py`); rules live in `db/07_game.sql`.

| Page | What it does |
|---|---|
| 80 Games | Your games in progress; start one; join by typing its code (4 letters; games from before 2026-12-26 have 6 characters). |
| 81 Game | The shared board (`?p81_code=XXXXXX`, short link `optimusprimarch.github.io/project-blaster/game?p81_code=XXXXXX`). Taps save at once; the board checks for other players' changes every 4 seconds (`VW_GAME.ROW_VERSION`). |
| 82-84 | New game, Add squad (dialog), End game (dialog: result and notes, host only). |
| 85 Spawn | Random threats for a Threat Cost budget (knights x `THREAT_PER_KNIGHT`), group sizes from `VW_SPAWN_RULE`; Add to game. With a game chosen, it reads that table: faction from the game, knights still in play, and it only fills the room left (budget minus the Threat Cost already on the table), with profiles not already there. |
| 86 Dice Calculator | Exact odds for 4d10 vs TN with advantage or disadvantage, against ARM. Runs in the browser. |
| 87 Playtest Log | Feedback from every player, then every ended game: rounds, knights lost, threat spawned, enemies slain, result, notes. |
| 88 Playtest Feedback | Dialog to add, change or delete one entry. Opened from the Playtest Log and from **Add feedback** on the board, which fills in the game and round. Stored in `VW_COMMENT`; rules in `VW_FEEDBACK_API`. |

Board buttons: **Activate** starts a model's activation (its AP, 1 less if it reacted first; a model still activating
is finished first). **Done** ends it: PINNED, STUNNED and BLIND lose 1 token. **React** spends an OVERWATCH token, or
turns Ready into Spent (a HORDE model needs a token; a reaction against a STRIKE is free and needs no tap). **&#8634;** sets
a model back to Ready. **Overwatch +N** takes the OVERWATCH action (2 tokens for a Knight, 3 with Order of the Vigilant,
1 for others, none for a HORDE model without WATCHER; the +/- buttons adjust by one). Unused tokens are removed when the
model next activates (rulebook 3.3). **Damage** and **Heal** open a panel: tap +1, +3, +5 and +10 (they add up), then **Submit**,
which is one change. **Kill** (enemies, in the same panel) slays the model whatever its wounds. A weapon's button opens its
profile; the tabs at the top switch between the model's weapons.
**Undo** shows for 8 seconds after each change (only the player who tapped, within 2 minutes, and only if nobody changed
the board since; table `VW_GAME_UNDO`).

Activation prompts: the model activating shows its tests (BURNED: BODY; TARGETED, HACKED, JAMMED: MIND) with the TN,
**Roll 4d10** (rolled in the database) or **Passed** / **Failed**, and the rules of its other conditions. A failed test
applies its effect (BLIND and PINNED / STUNNED). BURNED first deals 1 wound that ignores ARM, then each success removes
1 token, so its buttons are the number of successes rolled instead of Passed / Failed. How each condition is resolved is
data: `VW_CONDITION.ACTIVATION_TEST`, `START_WOUNDS`, `FAIL_EFFECT`, `REMOVE_ON`, `END_TICK`.

Turn and round tracker (above the models): smoke persistence rolls at the start of the round (`VW_GAME_SMOKE`: **Roll d10**,
**Stays** = TN drops by 1, **Gone**); the model activating now; whose activation is next (`VW_GAME.FIRST_SIDE`, swappable
until the first activation, then the sides alternate by `LAST_SIDE`; the Horde offers its highest Threat Cost group, or
the tied ones); the PvE "remaining activations one after another" state; and, when every model is done, the end-of-round
checklist with **Start round N+1**. **Place smoke** adds a template with SMOKE X (default 7).

Board rules applied automatically (rulebook 6.5, 13.1): a knight at 0 wounds is DOWNED; damage while Downed makes it a
casualty; healing a Downed knight is First Aid (1 wound, Ready becomes Spent); at New Round, Downed knights become casualties.
Each model of an enemy group has its own wounds and conditions (`VW_GAME_MEMBER`, `VW_GAME_MEMBER_CONDITION`): tap **Models** on
the group's card for the list. Damage beyond a model's wounds is lost, it does not reach the next model. The group activates
as one; each model with a token makes its own activation test. `vw_game_api.ensure_members` makes missing rows. Any player in the game can change any model.

The page generator also rewrites the existing pages in its own (equivalent) format. After running it, restore the pages you
did not mean to change from git, then import, then export.

## Rulebook (pages 90-91)

Generated by `tools/gen_apex_book.py` (run `tools/gen_apex_pages.py`); logic in `db/08_book.sql`, styles in `apex/src/vw-book.*`.

| Page | What it does |
|---|---|
| 90 Rulebook | Contents, one chapter at a time, search (`?p90_q=smoke`). Section links: `rulebook?p90_section=<slug>#s-<slug>` (the link button copies one). Rules terms in the text open their definition on tap. Tables become cards on phones. Prints without the menus. |
| 91 Edit Section | Admins only (Edit link beside each heading). Markdown text; Draft sections are seen only by admins. |

The text is Markdown in `VW_BOOK_SECTION.BODY_MD`. Three tokens, each on its own line, are drawn live from the rules data,
so the book never disagrees with the dictionary: `{{conditions}}`, `{{terms:A|B|C}}` (a keyword table) and `{{armor}}`.
The Word file was imported once; edit the rules in the app from now on.

## Print (page 75)

Logic in `db/09_print.sql`, styles in `apex/src/vw-print.*`. Opened from the **Print** button on a squad (71) or a game (81),
**Print threat cards** on Threats (20), or **Print these as cards** under a spawn result (85). Links:
`print?p75_squad=CODE`, `?p75_game=CODE`, `?p75_faction=SWARM` (or `ALL`), `?p75_units=12x3-15x1` (unit id x models).

- **Cards**: 70 x 120 mm (tarot), four to a Letter or A4 sheet with dashed cut lines; wound boxes to tick (one row per model
  for a group). Threat cards print their own traits in full. A card with too much text shrinks its font to fit
  (`vw-print.js`); one that still does not fit gets a red border on screen.
- **List** (`&p75_layout=LIST`): one compact table, knights then threats.
- **Rules sheet**: every rules term on the cards with its current definition, on its own page (switch off with the checkbox).
- Print at 100% scale. Black on white; the app menus and buttons do not print.

## Claude Project pack

`docs/claude-project/` holds files for a claude.ai Project (rules questions, design, playtests): instructions, the live rulebook, dictionary and catalog as Markdown, an app guide, the decisions and the writing standard. Refresh the exported files with `python3 -I tools/export_project_pack.py`; setup steps are in `docs/claude-project/00-README.md`.
