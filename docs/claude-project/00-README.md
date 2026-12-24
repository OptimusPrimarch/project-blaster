# Claude Project pack

Files for a claude.ai Project about Voidwatch: rules questions, design work and playtests.

## Set it up (once)

1. In claude.ai, open **Projects** → **New project**. Name it, for example, "Voidwatch".
2. Open **INSTRUCTIONS.md** and copy everything below its line into the Project's **Instructions**.
3. Under **Files** (the Project's knowledge), upload:
   - 01-rulebook.md
   - 02-dictionary.md
   - 03-catalog.md
   - 04-app-guide.md
   - 05-decisions.md
   - 06-rules-writing-standard.md
4. Start a chat in the Project. Test it with a question you know the answer to, for example "Can a HORDE model react to a SHOOT action?" (the answer is Section 7.2).

To get the files on a phone: open this folder on GitHub (docs/claude-project), open a file, and use **Download raw file**.

## Keep it current

The files are a snapshot of the live app; each says its date at the top. After rule changes, run this from a Claude Code session on the repo (or ask Claude to):

```bash
python3 -I tools/export_project_pack.py
```

Then replace the changed files in the Project. 00-README.md, INSTRUCTIONS.md and 04-app-guide.md are written by hand; 05 and 06 are copies of docs/decisions.md and docs/rules-writing-standard.md.

## From Project to app

The Project drafts rule changes as Section / Before / After / Why. To put them in the app, paste them into a Claude Code session on the repo. Small edits can also be made straight in the app: Rulebook → **Edit** (admins).
