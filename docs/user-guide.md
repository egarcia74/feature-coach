# Feature Coach user guide

Feature Coach keeps a list of Claude Code features worth trying, based on how you
actually work. It takes the suggestions from Claude Code's built-in `/insights`
report, remembers what you decided about each one, and checks the advice against
the current docs from time to time. A suggestion you have dismissed is not raised
again, unless the docs later change in a way that might interest you: then it can
come back as a second look.

The list is called the ledger. Each entry in it is a row, and each row has a
fingerprint: a short id such as `lint-errors-found-late`, which you can use to refer
to it. Each row also has a feature area: the kind of feature it recommends, such as
hooks, skills or permissions.

## What you need

- Claude Code with a local shell, in the terminal or the desktop app. Feature Coach
  does not work in the Claude chat apps or in Cowork.
- PowerShell 7.4 or later, run as `pwsh`.
- Web access, so the docs can be checked.

Feature Coach has been tested on macOS only. Windows and Linux have not been tried.

## Setting it up

Feature Coach is a Claude Code plugin loaded from its folder. Put the folder
somewhere whose path has no spaces in it: a space may make every change to the
ledger ask your permission. Then add its absolute path to
`CLAUDE_CODE_PLUGIN_DIRS` in the `env` section of `~/.claude/settings.json`. On macOS
and Linux, separate several folders with colons:

```json
{
  "env": {
    "CLAUDE_CODE_PLUGIN_DIRS": "/Users/you/plugins/feature-coach"
  }
}
```

Start a new Claude Code session, or run `/reload-plugins` in one that is open.
Typing `/feature-coach` should then offer the three commands below. To try it in a terminal for one session only, start Claude Code
with `claude --plugin-dir /path/to/feature-coach` instead.

Feature Coach reads pages on `code.claude.com`, and now and then on `claude.dev`, to
check the docs. Claude Code asks your permission before reading a site you have not
allowed. You can allow these two with rules like these in the `permissions` section
of the same settings file; Claude Code's own permissions documentation has the
details. A web search may still ask.

```json
{
  "permissions": {
    "allow": ["WebFetch(domain:code.claude.com)", "WebFetch(domain:claude.dev)"]
  }
}
```

## The three commands

| Command | What it does | How often |
|---|---|---|
| `/feature-coach:collect` | Adds the suggestions from an `/insights` report to the ledger, and counts repeats of ones already there. | After each `/insights` |
| `/feature-coach:review` | Shows the open suggestions and records what you decide about each. | After `collect` or `docs-check`, or whenever you like |
| `/feature-coach:docs-check` | Checks the ledger against the current Claude Code docs. Corrects advice the docs have overtaken, and flags rows worth a second look. | Every three weeks or so |

A typical cycle:

1. Run `/insights`. It reads your recent sessions and prints its suggestions.
2. In the same session, run `/feature-coach:collect`.
3. Run `/feature-coach:review` and decide on what it shows.
4. Every three weeks or so, run `/feature-coach:docs-check`, then
   `/feature-coach:review` if it changed anything. Leaving it much longer means the
   check may not reach back far enough in the changelog, and releases it misses are
   not gone back for. The check reads back to the oldest date among your rows, so a
   row it could not check last time pulls the next read further back.

Nothing reminds you to do any of this: run the commands when it suits you.
`/insights` can only be started by you, so collecting cannot be scheduled.

## Collecting suggestions

`collect` only works in the session where you ran `/insights`, because it reads the
report from the conversation. It never reads your session files itself.

For each suggestion it does one of these:

- **Adds a new row.** Before it does, it checks the feature in the current docs, and
  may recommend a better-fitting feature than the one `/insights` proposed. It reads
  at most eight docs pages in a run; a new row it could not check is marked
  unverified.
- **Counts a repeat** of a row you already have. If the suggestion proposed a
  different feature for that row, the report says so, and the row keeps its own
  wording.
- **Leaves it out**, if you have already decided on it, if it is too vague to name a
  kind of work or a problem, if it is only about how to word prompts, or if the docs
  do not support it.

It adds at most seven new rows in one run. Any others are not saved: they come back
only if a later `/insights` report repeats them.

The end of a run looks something like this (an example, with made-up rows):

> | New row | Recommendation | Docs checked | Nearest existing row |
> |---|---|---|---|
> | Lint files as they are saved | Add a PostToolUse hook on Edit and Write that runs the linter on the edited file. | Yes | none |
> | Skill for release notes | Add a skill that drafts release notes from the merged pull requests. | Yes | "Skill for handoff prompts" (open): that one is about handoff prompts, this one about release notes |
>
> - 3 rows seen again.
> - 2 rows already decided were seen again, and are not shown.
> - 0 close calls (this counts suggestions, not rows).
> - 1 suggestion left out as too vague to record.
> - 0 new rows held back.
>
> Run `/feature-coach:review` to decide on them.

A close call is a suggestion Claude could not tell apart from a row you had already
decided on. It is treated as that row, and so left out; the report counts these so
you know it happened.

The "nearest existing row" column is there so you can spot a suggestion you already
decided on coming back under a new name. If you see one, give the new row the same
answer you gave the old one: **done** if you already have it, or **dismiss** or
**snooze** as you did before.

Running `collect` twice on the same report on the same day does no harm: a row is
counted at most once a day.

## Reviewing and deciding

`/feature-coach:review` on its own shows a numbered table of the open rows: the
fingerprint, the title, what to do, how many days it has been seen, and the docs
page. Under a row you may also see:

- **A flag:** one line saying why the row deserves another look, for example that a
  better-fitting feature now exists.
- **A rewrite note:** the docs check corrected the advice on that date, so it may not
  read as it did when you last saw it.
- **Open again today:** a snooze on the row may just have ended.
- **Unverified:** the row has no docs link yet.

After the table comes "Worth a second look": rows you dismissed or snoozed that the
docs check has flagged since.

Rows you have adopted, dismissed or snoozed are not listed otherwise. Ask `review`
to show them if you want to see them; you can reopen any of them.

### The choices

| Choice | What happens |
|---|---|
| **set up** | Claude helps you set the feature up in this session. The row is recorded as done once the work exists and you have confirmed it; until then it stays open. On a dismissed or snoozed row this also brings the row back. |
| **done** | You already have it. The row is recorded as adopted and is not raised again. |
| **dismiss** | You do not want it. It is not raised again, except as a second look. Give a reason if you like: it is kept as a note, in place of any earlier one, and helps the docs check judge what might interest you later. |
| **snooze** | Raise it again later: 30 days unless you say otherwise, up to 3650 days. The row comes back as open on that date. |
| **reopen** | Bring a row back to the open list. A second-look row keeps its flag. |
| **keep dismissed** or **keep snoozed** | Answer a second look by leaving the row as it was. A snoozed row keeps its date. |

A flag or a rewrite note goes away when you choose done, dismiss, snooze or keep on
the row. It stays if you reopen the row, and, with set up, until the row is
recorded as done.

### Declining a second look is permanent

Answering a second look with **dismiss**, **snooze**, **keep dismissed** or **keep
snoozed** declines it, and that is permanent. From then on, whenever the row is
dismissed or snoozed, it will not be flagged again, even if you reopen it later and
set it aside afresh. A rewrite that would have come with a flag is dropped too, so
its advice can fall behind the docs without your being told. A plain correction to
the advice of a snoozed row is still made, and shown when the snooze ends.

If you might want another look later, choose **reopen**: the row comes back to the
open list with its flag, and you can decide on it then.

### Answering

You can answer for several rows at once. There are two ways.

**With the command.** Send your decisions after the command, separated by
semicolons, using fingerprints or titles. Claude Code then records them without
asking your permission for each change:

```text
/feature-coach:review dismiss lint-errors-found-late; snooze release-notes-drafted-by-hand 60 days
```

```text
/feature-coach:review done handoff-prompt-written-by-hand; dismiss chained-tool-calls-slow
```

**In plain words.** After the table, just reply. You can refer to rows by their
number in the table:

> Dismiss the first one, it doesn't fit how I work. Snooze the third for two months,
> and keep the second look on the nightly report dismissed.

This works too, but Claude Code may ask your permission before each change to the
ledger.

Choosing **set up** starts work in the session, and the row is recorded as done in a
later turn, which may ask your permission.

### When review asks you first

If you decide on a row whose flag or rewrite note you have not been shown in this
conversation, `review` shows it to you and asks whether you still want that
decision. For reopen it does not ask; for set up it shows the flag or note before
starting the work. This happens most often when you send decisions with the command before
looking at the table, and always for keep dismissed or keep snoozed sent that way.
Decisions that need no question are recorded straight away.

For example, `review` may ask:

> Before I snooze `handoff-prompt-written-by-hand`: the docs check rewrote this
> recommendation on 24 November. It now reads: "Add a skill that writes the handoff
> prompt from the session so far..." Do you still want to snooze it for 60 days?

Answer with the command again, to avoid a permission prompt:

```text
/feature-coach:review snooze handoff-prompt-written-by-hand 60 days
```

### Correcting or removing a row

Ask `review` in plain words, for example "change the title of the lint row to ...".

To stop seeing a suggestion, dismiss it. Delete a row only if it was recorded by
mistake: a deleted row is forgotten, so the same suggestion can come back as new at
the next `collect`. A row you have adopted, dismissed or snoozed cannot be deleted
for that reason, unless you ask for it to be reopened first.

## Checking the docs

`/feature-coach:docs-check` reads the Claude Code changelog for what has changed
since the rows were last checked, then the docs pages behind your rows: at most
eight pages in a run. For each row it does one of these:

- **Still right:** only the date of the check is updated.
- **Corrected:** the advice is rewritten without a flag, for example for a setting
  that no longer works the way the row said. `review` shows a rewrite note under the
  row. On a snoozed row, you see it when the snooze ends.
- **Flagged:** a better-fitting feature exists, the feature was removed with nothing
  to replace it, or the docs now offer something you said you wanted when you
  dismissed the row. Where a better feature exists, the advice is rewritten as well,
  and the row's title and feature area may change with it.
- **Found but not recorded:** the docs suggest a second look at a row that has no
  docs link. The row keeps its old advice; only the report says what was found.
- **Not checked this time:** no page could be read for the row within the eight.
  The report names those that the changelog suggests have changed. Run the check
  again later.

It never changes a row's status, never adds rows, and leaves rows you have adopted
alone.

Its report says which rows it corrected or flagged and why. It names any row judged
on a page that came back only in part, and any row whose new advice rests on a page
it did not read. It also warns if its read of the
changelog stopped short of what it wanted, had a gap, or could not tell how far it
reached. None of these needs anything from you; a later run will not go back for
what was missed.

## Where the ledger lives

The ledger is `~/.claude/feature-coach/ledger.json`. On macOS and Linux it is
readable only by you.

Nothing in the plugin uploads it. Its rows are read into your Claude Code
conversation when a command runs, like anything else in the conversation. Claude
is told to use only feature names, docs addresses and the month the changelog check
goes back to in web lookups; that is an instruction to Claude, not something the
plugin enforces.

Do not edit the file by hand. Every change goes through the plugin's script, which
checks it, refuses text that looks like a credential, and writes the file in one
step so it is never left half-written. No backup copy is kept.

To keep the ledger somewhere else, set `FEATURE_COACH_HOME` to an absolute folder
path, in the `env` section of the settings file as above. Move `ledger.json` into
that folder before you next run a command, close any session that is open, and
start a new one: otherwise Feature Coach starts a new, empty ledger, and your past
decisions stop counting.

Rows describe patterns in your work in Claude's own words. They are not meant to
hold anything from your sessions: no file paths, hostnames, ticket numbers, or the
names of people or customers. If you find something like that in a row, ask
`review` to correct the row's wording. The old text is gone from the ledger then,
but it remains in Claude Code's own record of the session that wrote it, and of
every Feature Coach session that loaded the ledger since.

## If something goes wrong

| What you see | What to do |
|---|---|
| The commands are not offered when you type `/feature-coach` | Check that the folder path in `CLAUDE_CODE_PLUGIN_DIRS` is absolute and correct, then start a new session or run `/reload-plugins`. |
| `review` shows no rows, but you had some | Feature Coach is looking at another folder, often because `FEATURE_COACH_HOME` is mistyped or new. Ask Claude where the Feature Coach ledger is, and do not run `collect` until it is the right one. |
| Feature Coach needs Claude Code with PowerShell 7.4 or later | Install PowerShell 7.4 or later, and check that `pwsh` runs in your shell. An older `pwsh` fails with its own message about the required version. |
| The ledger is busy | Another session is writing to it. Claude runs the command again by itself; if it still fails, try again in a minute. |
| ... is a file, so the ledger cannot be kept there | `FEATURE_COACH_HOME` points at a file. Point it at a folder. |
| ... is not valid JSON, or is not a Feature Coach ledger | The file was damaged or replaced. Move it out of its folder and the next command starts a new ledger, which has none of your past decisions. If you are comfortable with JSON, repair the moved file and put it back instead. |
| ... has schemaVersion ...; this script reads version ... | The ledger was written by a newer version of Feature Coach. Update the plugin. |
| `collect` says to run `/insights` first | `/insights` was not run in this session. Run it, then `collect`. |

## Good to know

- `/insights` prints its own suggestions before `collect` filters them, so a
  suggestion you dismissed can still appear in the `/insights` report. It stays
  dismissed in the ledger and in `review`.
- Matching a new suggestion to an existing row is Claude's judgement. Now and then a
  near-repeat may come back as a new row; the "nearest existing row" column in the
  `collect` report is there to catch that.
- A long docs page is sometimes read only in part, so a row can be judged still
  right on part of its page. The `docs-check` report names such rows.

[design.md](design.md) explains how Feature Coach works and why.
