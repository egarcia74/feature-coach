# Feature Coach design

Status: version 0.1, under review. Built and unit-tested. Each skill has been run
once in a live session, in the owner's first trial on 2026-11-25; the second
`collect`, which tests dedup, has not. See [review-log.md](review-log.md) for the
review rounds and trial results, and [research-findings.md](research-findings.md)
for the evidence.

## Goal

Help a Claude Code user learn the features that are relevant to how they actually
work, without reading the docs end to end, and without being told the same thing
twice.

The owner's full wish list, and where each item stands:

| Goal | Status in 0.1 |
|---|---|
| Recommend features based on real usage | Built, run once: `/feature-coach:collect`, on top of `/insights` |
| A slash command to review recommendations | Built, run once: `/feature-coach:review` |
| A persistent ledger so nothing is suggested twice | Built and tested: a private local file |
| Re-check recommendations as the docs change | Built, run once: `/feature-coach:docs-check`. Run by hand; not scheduled |
| A weekly job | **Not built.** See "Not in 0.1" |
| Suggestions during a session | **Not built.** Deferred by the owner on 2026-11-21. See "Not in 0.1" |
| Ledger usable on web and mobile, as an Artifact | **Not built.** See "Not in 0.1" |
| Publishable to the organisation | **Not ready.** See "Before publishing" |

## How it works

```
/insights  ──►  /feature-coach:collect  ──►  ledger  ◄──►  /feature-coach:review
(built in)      (verify against docs,        (private       (set up, dismiss,
                 dedupe, add rows)            local file)     snooze)
                                                 ▲
                                    /feature-coach:docs-check
                                    (refresh, revise, flag)
```

1. The user runs Claude Code's built-in `/insights`. It analyses recent sessions and
   puts its suggestions into the conversation.
2. `/feature-coach:collect` turns those suggestions into ledger rows. It checks each
   one against the current docs first, and skips anything already decided.
3. `/feature-coach:review` shows the open rows and records the user's decision on
   each: set up, done, dismiss or snooze.
4. `/feature-coach:docs-check` re-reads the docs behind the rows, revises
   recommendations that a newer feature handles better, and flags dismissed rows that
   deserve another look. It never changes a status.

Feature Coach does not read session transcripts. `/insights` does that, and its
format is the product's to change.

Four limits of this loop are worth knowing:

- **Nothing prompts the user to run it.** Until there is a scheduled job or an
  in-session nudge, the loop runs only when the user remembers.
- **`/insights` still shows its own repeats.** Its report is printed before `collect`
  filters it, so a suggestion the user dismissed can reappear there. The ledger and
  `review` are where it stays dismissed.
- **The hand-off from `/insights` rests on one observation.** The shape of its output
  is undocumented. `collect` is told what to do if it changes, but that is untested.
- **Dedup depends on the model reusing fingerprints.** The script matches rows by
  fingerprint exactly. Whether `collect` reliably gives a recurring pattern the same
  fingerprint is untested, and a dismissed suggestion coming back under a new name is
  the most likely way the "never twice" promise fails. This is the first thing to
  watch in a trial and the first eval to write.

## Parts

| Part | What it is |
|---|---|
| `scripts/ledger.ps1` | The only thing that reads or writes the ledger. PowerShell 7.4 or later. |
| `tests/ledger.Tests.ps1` | Pester tests for the script. |
| `reference/ledger.md` | The rules every skill follows: commands, fingerprints, what never goes in a row. Skills get it by running the script's `rules` command. |
| `skills/collect`, `skills/review`, `skills/docs-check` | The three commands. |

The ledger lives at `~/.claude/feature-coach/ledger.json`, or under
`FEATURE_COACH_HOME` if that is set. Beside it sits `ledger.json.lock`, an empty
file used for locking. On macOS and Linux the folder and the ledger are readable only
by their owner. The lock file keeps the default mode; it is empty, and the folder's
mode keeps other users away from it.

### Why a script

Dedup, status changes and date handling must be exact, and two sessions can write at
once. The script holds a lock across each read-change-write, replaces the file in one
step, and refuses malformed input. It keeps no backup copy, because one would hold
text the user had removed. Models decide what a row says; the
script decides how it is stored.

### Why PowerShell

It matches the owner's stack and is available for macOS, Windows and Linux. The cost
is that PowerShell is not installed by default anywhere, and the script needs 7.4 or
later. Each skill checks for it first and stops with one line if it is missing. It
has only been run on macOS.

## Privacy

Session data includes client work. The design keeps it out in three layers:

1. **Feature Coach never reads sessions.** It sees only what `/insights` wrote into
   the conversation. The rules every skill loads forbid reading transcripts or the
   `~/.claude/usage-data` files.
2. **Rows describe patterns.** The rules forbid session content, credentials,
   hostnames, paths, ticket numbers and the names of people, customers or customer
   systems. The model is responsible for this.
3. **The script is a backstop.** It limits fields to 400 characters and rejects text
   that is unmistakably a credential. It is tuned not to reject ordinary prose, so it
   misses many secrets, and it cannot recognise a customer's name. It catches
   accidents; it is not a guarantee.

The ledger is private and local. Nothing in the plugin uploads it. If a row does
contain something it should not, `edit` replaces the wording, and the plugin keeps no
other copy of the old text. That is not the same as the text being gone from the
machine: the command that wrote it stays in Claude Code's own record of that session,
which the plugin does not manage. The rules tell the model to say so.

**A decision stays decided.** Three rules in the script protect it:

- The docs check may flag a dismissed or snoozed row when the docs have changed. If
  the user answers by setting it aside again, the script records that and refuses any
  further flag on that row while it is set aside. A refused check records only its
  date: the row keeps its recommendation and the page behind it, so the two still
  agree. The record is permanent: reopening the row and setting it aside afresh does
  not earn it another second look. This errs on the quiet side on purpose. A flagged
  row that becomes open, because the user reopened it or its snooze ran out, has not
  been declined. If it is set aside later, a new change in the docs can flag it
  again, so each further look follows a spell in which the row was not set aside.
- `remove` refuses a row the user has decided about, because deleting it would let
  the same suggestion come back as new.
- A repeat sighting of a decided row is counted and reported as suppressed.

Two details follow from those rules. A row the user reopens keeps its flag, because
the flag is the only record of what changed in the docs. And a snooze ends on its
date whichever command reaches the row first, so every command sees the status that
`list` would show.

Lookups use feature names only. The skills are told never to put row text or anything
from a session into a search or URL.

Sharing the ledger, for example as an Artifact, is a separate future step. It would
be an explicit export that the user reviews before anything leaves the machine. It
would not be the ledger itself.

## Not in 0.1

| Left out | Why | What it needs |
|---|---|---|
| In-session nudge | Failed design review: its triggers are partly unobservable and its once-per-session limit is unenforceable as written. The owner chose to defer it until an eval suite exists. Draft kept in `docs/deferred/`. | Observable triggers, a nudge log in the ledger keyed by session id, and an eval suite. |
| Weekly job | Scheduled tasks cannot ship in a plugin, and `collect` needs `/insights` output in the session. Whether `/insights` can run unattended is not documented. | A test of `/insights` in an unattended run, then a setup command that creates the task. |
| Scheduled docs check | Same setup command. Unattended web access may prompt. | The setup command, and docs domains allowed in the user's settings. |
| Automatic adoption detection | The first version let a row carry a path or pattern to check. Review found it could hang on a bad pattern, follow links out of the home folder, and store client paths. | A much narrower design, if it is wanted at all. `review` has "done" instead. |
| Ledger on web and mobile | The chat apps cannot run a local script or read a local file, and the artifact database is not in the public docs. | The reviewed-export step described under Privacy. |
| Eval suite | Not started. | Cases for `claude plugin eval`, starting with `collect`. |

## First trial

The owner's first trial began on 2026-11-25 on their own machine. The plugin was
loaded by adding the folder's absolute path to `CLAUDE_CODE_PLUGIN_DIRS`, which the
desktop app reads. In a terminal, `claude --plugin-dir <path to this folder>` does
the same. The steps are numbered as in [review-log.md](review-log.md), which holds
the results.

1. **Done.** `/insights`, then `/feature-coach:collect`. The report's JSON was in the
   conversation and rows were created.
2. **Done.** `/feature-coach:review`, then `/feature-coach:review <decisions>`. The
   decisions were recorded. In manual permission mode no ledger command prompted, so
   the skills' permission rule works with `pwsh` before the script path, a form the
   docs do not show.
3. **Done.** `/feature-coach:docs-check`. Only its web fetches prompted.
4. **Not yet run.** `/insights` and `/feature-coach:collect` again on a later day.
   This should confirm that rows the user has decided on come back as suppressed and
   are not recreated under new names. A `docs-check` on a later day would also show
   in a live run that `set-docs` moves a row's date.

## Before publishing

- All three skills load in the chat apps and in Cowork, where they cannot work. No
  setting restricts a plugin skill to Claude Code. Each skill says "Claude Code only"
  in its description and stops at its first step elsewhere. This is untested.
- The permission rule in each skill pre-approves the script by its exact path. A
  plugin folder whose path contains a space is untested and probably breaks it.
- That pre-approval lasts only for the turn that invokes the skill. `review` writes
  after the user answers, so those writes prompt unless the user sends their decisions
  as `/feature-coach:review <decisions>` or allows the script in their own settings.
- Only macOS has been tested. Windows and Linux, and PowerShell 7.4 itself, have not.
- The directory validator wants a README and a licence. Neither exists.
- Each skill has been run only once in a live session, by the owner, and there are
  no evals.
- All three skills fetch docs pages, which will prompt unless the user has allowed
  the docs domains.

## Open questions

1. Can `/insights` run unattended (`claude -p`, or a desktop scheduled task)? The
   docs do not say.
2. Does a plugin loaded from a local folder load inside a desktop scheduled task run?
3. Do the skill permission rules apply in unattended runs?
4. Which plan is the target organisation on? That decides how a limited first release
   works.
5. Does the organisation catalog require a README and licence, as the public
   directory does?

## How this project is reviewed

Every design, plan and code change is reviewed by an independent agent before it is
loaded, committed or built on. Reviewers report and do not fix. Rounds repeat until
one finds nothing material. Each round is recorded in [review-log.md](review-log.md).
