# Classic reports: how the change goes live

The change is split into 3 steps. Each step has a check and a way back. Nothing here touches tables, so squads, games and rules text are safe.
**Done on 2026-12-24.** All steps are live and the test copy is removed. The rollback was run once on the live app and gave back an identical export. Checked in the database: row counts per report match the old ones, every search box and filter narrows the rows, user roles survive the import. Not checked: how the pages look when signed in (needs a Google sign-in).
Backups, one per step: `/mnt/project-files/backups/2026-12-24-classic-reports/` in the project folder. `20261224-225807/f100` is the app as it was before the change.

Run from a session that can reach the database (the "Phone" environment), with `VW_BACKUP_DIR` set to a folder that outlives the session.

| Step | Pages | Check |
|---|---|---|
| 0. Test copy | `test 0,10,20,30,40,50,60,72,74,83,84,87,91` | A copy of the app (901) installs next to the live one. Do the checks below on it. It uses the **same tables** as the live app, so only edit things made for the test. |
| 1. Admin page only | `live 60`, then `rollback`, then `live 60` again | Proves the way back while no player page has changed. |
| 2. Player reports | `live 0,10,20,30,40,50,87` | Search, chips, sorting; phone at 320px and 390px. |
| 3. Dialog messages | `live 72,74,83,84,91` | Save a knight: "Knight saved." shows after the page reloads. Cancel: no message. |

Commands: `python3 -I tools/deploy_pages.py <command>`. Each `live` run prints its own `rollback` command. Finish with `drop-test`, then `tools/apex_app.py export` and commit.

Stop and roll back if a page shows an error, the search bar is missing, or sign-in fails.

## Checks for each report
1. The page opens and shows the same number of rows as before.
2. Typing in the search bar narrows the list (Threats: `leaper`; Armory: `brutal`).
3. A chip narrows the list, and removing it brings the rows back.
4. Tapping a rules term opens its popup, also after a search.
5. At 390px each row is a card with labels, and nothing scrolls sideways.
