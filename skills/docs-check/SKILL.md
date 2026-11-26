---
name: docs-check
description: Re-check the rows in the Feature Coach ledger against the current Claude Code docs, to catch recommendations that a newer feature now handles better. Use only when the user asks Feature Coach to check its ledger against the Claude Code docs, or invokes /feature-coach:docs-check. Claude Code only.
compatibility: Claude Code with a local shell, PowerShell 7.4 or later (pwsh) and web access. Does not work in the Claude chat apps.
allowed-tools: Bash(pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 *)
---

# Check the ledger against the docs

Claude Code changes often. A recommendation that was right a month ago may have a
better answer now, and something the user dismissed as too awkward may now be built in.

The ledger script is run as:

```bash
pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 <command> [options]
```

## Steps

1. **Get the rules.** Run the script with `rules` and read what it prints. If you have
   no shell, or `pwsh` is not found, say in one line that Feature Coach needs Claude
   Code with PowerShell 7.4 or later installed, and stop.

2. **Load the ledger.** Run `list`. Work with the open, snoozed and dismissed rows.
   Adopted rows are finished; leave them. If there are no rows to work with, say
   "Nothing to check" and stop.

3. **Read what is new.** Open at most eight pages in a run, counting every page
   that is opened, including one a subagent opens for you, in this order:
   1. The Claude Code changelog, https://code.claude.com/docs/en/changelog. This is
      how you learn about features that are new since a row was last verified,
      including ones on pages no row links to. Read back to the oldest
      `docsVerified` date among the rows you are checking, or 90 days back if no row
      has one. The page is long: ask for the entries since that date, not the whole
      page. If you cannot read that far back, note the date you reached. If that
      address has moved, find the changelog from https://code.claude.com/docs.
   2. Any docs page the changelog points to that bears on a row.
   3. The page each row links to, or the docs page for its feature area if it has no
      link, once per distinct page. Take rows whose `docsVerified` date is oldest or
      missing first.
   4. If pages remain, the post list at https://claude.dev and at most two posts
      that bear on a row. Ideas only: confirm anything you want to use in the docs.

   If you run out of pages, note which rows you did not reach.

4. **Update every row you covered** with `set-docs`, one after another. Always pass the
   page you read as `-DocsUrl`, which records that the row was checked today.

   A row is covered when you have read its page and your changelog read reaches back
   to its `docsVerified` date. A row with no date is covered by its page alone. If
   the changelog read stopped short of a row's date, the row is not covered: run
   `set-docs` for it only if it needs a flag or a revised recommendation. A row that
   is still right then keeps its old date, so the next run reads that stretch again.
   - **Still right:** nothing else.
   - **Open or snoozed, and a better-fitting feature exists:** add a revised
     `-Recommendation` and a one-line `-Flag` saying what changed.
   - **Open or snoozed, and the feature it relies on was removed or renamed:** add a
     revised `-Recommendation` pointing to the replacement, or a `-Flag` saying the
     row no longer applies if there is none.
   - **Dismissed, and the docs now offer something the row's note or wording suggests
     the user would want:** add a one-line `-Flag` saying what is new. Do not revise
     it.

   If a result comes back with `flagRefused: true`, the user has already declined a
   second look at that row. Only the date of the check was recorded: the flag, the
   page and any revised recommendation were dropped. Leave the row out of your
   report.

5. **Report**, briefly: rows revised and why, rows flagged for a second look, and
   rows you did not reach. If the changelog read stopped short, give the date you
   reached and the rows that keep their old date because of it. If nothing changed,
   say so in one line. Point to `/feature-coach:review` if anything was flagged.

## Rules

- Do not add rows. This skill refines what the user's own usage produced; it is not a
  tour of new features.
- Do not change any row's status.
- Every change goes through the ledger script. Write no other files.
- When you fetch or search, use feature names only, as the rules say.
