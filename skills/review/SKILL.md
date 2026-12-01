---
name: review
description: Show the open rows in the Feature Coach ledger of Claude Code feature recommendations and record the user's decision on each. Use only when the user asks to see, review or triage their Feature Coach ledger or their Claude Code feature recommendations, or invokes /feature-coach:review. Claude Code only.
compatibility: Claude Code with a local shell, PowerShell 7.4 or later (pwsh) and web access. Does not work in the Claude chat apps.
allowed-tools: Bash(pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 *)
---

# Review the ledger

Show what is open, or record the user's decisions.

The ledger script is run as:

```bash
pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 <command> [options]
```

What the user typed after the command: `$ARGUMENTS`

- If that holds decisions (for example `dismiss lint-errors-found-late; snooze test-runs-prompt-each-time 60 days`),
  or the user's message already says what to do with particular rows, follow **Record**.
- Otherwise follow **Show**.

## First, in both cases

1. **Get the rules.** Run the script with `rules` and read what it prints, unless
   the text that `rules` printed is still in this conversation, from an earlier
   Feature Coach skill. A summary saying it was run does not count.
   If you have no shell, or `pwsh` is not found, tell the user in one line that
   Feature Coach needs Claude Code with PowerShell 7.4 or later installed, and stop.

2. **Load the ledger.** Run `list`.

## Show

3. **Show the open rows.** One numbered table, in the order `list` returns them:
   fingerprint, title, what to do, days seen, and the docs link. Mark a row with no
   docs link as unverified. If a row has a `flag`, show it under the row. If a row
   has a `revised` date, say under the row that the docs check rewrote its advice
   on that date, so what it shows may not be what the user saw before. If its
   `statusChanged` is today and its `firstSeen` is earlier, say that it is open
   again today: a snooze on it may just have ended.

4. **Show second looks.** If a dismissed or snoozed row has a `flag`, list it after
   the table under "Worth a second look", with its fingerprint, its status, its
   snooze date if it is snoozed, and its flag. If it also
   has a `revised` date, give its recommendation as it now reads and say that the
   docs check rewrote it on that date. Show no other dismissed or snoozed rows
   unless the user asks for them.

5. **If there was nothing to show, say so and stop.** Give the counts for the other
   statuses. If the ledger has no rows at all, tell the user to run `/insights` and
   then `/feature-coach:collect`.

6. **Explain how to decide, then stop.** Tell the user they can answer for several
   rows at once, and give the choices:
   - **set up**: build it in this session. On a second-look row this also brings
     the row back.
   - **done**: it is already in place.
   - **dismiss**: do not raise it again.
   - **snooze**: raise it again later (30 days unless they say otherwise).
   - **reopen**: bring a second-look row back. It keeps its flag.
   - **keep dismissed** or **keep snoozed**: decline a second look, and a snoozed
     row keeps its date.

   If you showed a second look, say that answering it with dismiss, snooze or keep
   declines it for good: while the row is dismissed or snoozed it is not flagged
   again, even if it is reopened and set aside later. Reopen keeps the chance of
   another look.

   If you showed a row as rewritten, say that done, dismiss, snooze or keep on it also
   clears the mark that it was rewritten. In that sentence, name only the choices
   that apply to the rows you showed. Add that on a second look reopen keeps the
   mark, and that set up leaves it until the row is recorded as done.

   Say that sending the answer as `/feature-coach:review <decisions>` lets Claude Code
   record it without asking permission for each change to the ledger, and that
   answering in plain words also works but may prompt. A second look stays listed
   until they answer it.

## Record

Use this when the command came with decisions, and also when the user answers in
plain words after **Show**. In that second case the rules and the table are already
in the conversation: do not run `rules` or `list` again.

3. **Match each decision to a row** by fingerprint or title. A position ("the
   second one") means the numbered table as you showed it. If a decision does not
   clearly match one row, ask instead of guessing.

4. **Check for an unseen flag or rewrite.** Before recording a decision other than
   reopen or set up on a row, check whether the row has a `flag`, or a `revised`
   date, that the user has not been shown in this conversation. If it has, show the
   flag, or the recommendation as it now reads and the date of the rewrite, and ask
   whether they still want that decision. If the row is a second look and the
   decision is dismiss, snooze or keep, also say that this declines the second look
   for good, as step 6 puts it. Record the decisions that need no
   question at once, and each of the others once the user has answered. Say that
   answering as `/feature-coach:review <decisions>` again avoids a permission
   prompt for each change.

5. **Record the decisions** with `set-status`, one after another:
   - done: `adopted`.
   - dismiss, or keep dismissed: `dismissed`. If the user gave a reason, put it in
     `-Note` in a few of your own words.
   - snooze: `snoozed` with `-Days`. If the row is already snoozed and the new date
     would come before its `snoozeUntil`, say so and ask before recording it.
   - keep snoozed: `snoozed` with `-Until` set to the row's own `snoozeUntil`, so
     its date does not move. If `list` shows the row open with no `snoozeUntil`, or
     the script refuses the date because it is not after today, the snooze has
     already run out and the row is open again: say so, and ask whether to snooze
     it afresh. Keep snoozed and keep dismissed answer a second look; on a row with
     no flag there is nothing to keep, so say so and record nothing.
   - reopen: `open`.
   - set up: record nothing yet. The one exception is a row that is dismissed or
     snoozed, flagged or not: choosing to set it up is the user asking for it back,
     so record `open` first.

6. **Confirm** in one line per row what was recorded.

7. **Set up the rows the user chose.** For each, re-read the docs page on the row
   first, since the feature may have changed. Agree what you will create before you
   create it, and show any `flag` or rewrite on the row that the user has not been
   shown in this conversation. When the work exists and the user has confirmed it, run `set-status`
   with `adopted`. If the work is not finished, leave the row `open`.

## Rules

- Never reopen a row the user has decided about (adopted, dismissed or snoozed)
  yourself. Only the user's request reopens one.
- `adopted` records a fact. Never set it before the work exists or the user has said
  it is already in place.
- A row the user does not mention stays as it is.
- If the user asks to correct a row, use `edit`. If they ask to delete one, use
  `remove`. It refuses a row the user has decided about: tell the user why, and
  reopen and delete the row only if they then ask for that.
