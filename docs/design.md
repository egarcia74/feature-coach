# Feature Coach design

Status: version 0.1, under review. Built and unit-tested. Each skill has been run in
a live session, in six trials on 2026-11-25 to 30, the last four on test ledgers:
`collect` three times, `docs-check` five times and `review` four times, once with no
decision recorded. See
[review-log.md](review-log.md) for the
review rounds and trial results, and [research-findings.md](research-findings.md)
for the evidence.

## Goal

Help a Claude Code user learn the features that are relevant to how they actually
work, without reading the docs end to end, and without being told the same thing
twice.

The owner's full wish list, and where each item stands:

| Goal | Status in 0.1 |
|---|---|
| Recommend features based on real usage | Built, run three times: `/feature-coach:collect`, on top of `/insights` |
| A slash command to review recommendations | Built, run four times, once shown only: `/feature-coach:review` |
| A persistent ledger so nothing is suggested twice | Built and tested: a private local file |
| Re-check recommendations as the docs change | Built, run five times, three times on a test ledger: `/feature-coach:docs-check`. Run by hand; not scheduled |
| A weekly job | **Not possible as planned:** `/insights` can only be started by the user. A docs check runs on a schedule instead. See "Not in 0.1" |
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
   deserve another look. It never changes a status. It also corrects an open or
   snoozed recommendation that does not allow for something the docs say. That
   correction carries no flag, so it does not use up a set-aside row's one second
   look. Instead the script records the day `docs-check` changes a recommendation,
   and `review` says the advice was rewritten until the user decides on the row
   other than by reopening it. `review` shows the rewrite on a second look, and shows
   an unseen rewrite before recording a decision on it or setting the row up. A snoozed
   row with no flag shows it only once it is open again. Adopted rows are not
   re-checked, so a caveat on a feature already in use is not reported. Where a revision leaves a row's title or feature area wrong it
   corrects those too, and it moves a row's link off an overview page when it has a
   page left to read. A revised row keeps the link of the page that was read,
   which may not be the page its new advice rests on: the report names such a row.
   A row that has declined a second look is still dated as
   checked when a flag on it is refused, so it can carry advice the docs no longer
   favour, and nothing tells the user.

Feature Coach does not read session transcripts. `/insights` does that, and its
format is the product's to change.

Seven limits of this loop are worth knowing:

- **Nothing prompts the user to collect.** `/insights` can only be started by the
  user, so collecting cannot be scheduled. Until there is an in-session nudge, it
  happens only when the user remembers. The docs check can be scheduled.
- **`/insights` still shows its own repeats.** Its report is printed before `collect`
  filters it, so a suggestion the user dismissed can reappear there. The ledger and
  `review` are where it stays dismissed.
- **The hand-off from `/insights` rests on one observation.** The shape of its output
  is undocumented. `collect` is told what to do if it changes, but that is untested.
- **Dedup depends on the model reusing fingerprints.** The script matches rows by
  fingerprint exactly; deciding that two suggestions are the same pattern is the
  model's judgement. The rules define a pattern as the friction, not the remedy, and
  give a test: they list the kinds of difference that make a different pattern, and
  the kinds that do not. Which kind a given difference is remains the model's
  judgement. Five things follow, each by choice:
  - The same thing going wrong about a different command, tool or check, or a
    different kind of file, is a different pattern. So a user who dismissed a
    suggestion about one command is shown the like suggestion about another, as a
    new row beside the nearest one. A suggestion that names something wider than
    a row is a different pattern too, so a wide restatement of a dismissed row
    comes back as a new row.
  - A suggestion too vague to name a kind of work or a thing going wrong is not
    recorded. The report counts these and does not show them.
  - A different remedy for a friction that already has a row is not recorded. For an
    open row, `collect` says so in its report. For a decided row it says nothing:
    the decision is taken to cover the friction. So a row the user adopted is never
    raised again, even if the friction goes on, and a new answer to a dismissed or
    snoozed one reaches the user only as a flag from `docs-check`.
  - A suggestion the model cannot tell from a decided row is matched to it and
    suppressed. The report counts these close calls, one for each candidate: a
    candidate is one suggestion, a part of one, or several merged as one pattern. It
    does not name them: naming them would raise the same decided row on every run.
    A wrong match of this kind therefore shows only as a number, and whether that
    number tells the user anything has not been tried. A suggestion the model
    cannot tell from an open row, and from no decided one, is added as new.
  - The opposite error, a decided row coming back under a new name, is the most
    likely way the "never twice" promise fails. So `collect` names the nearest
    existing row and its status beside each new one. The same judgement writes that
    column: it helps the user check, and is not a second opinion.

  Two live runs have exercised matching. The first was a day after the first
  report, on the wording before the round 9 fixes: the easy case. The second was on
  the wording after the round 14 fixes. It ended on ten rows: eight that already
  existed and two new ones, one of them beside an open row it may repeat. Changes
  made since that run have had no live run. An eval of matching is still the first
  to write.
- **The docs check can miss a release.** The changelog is too long to read whole, and
  a run reads at most eight parts of it, which in the fourth trial covered 26 days.
  On that one run's figures, a date wanted more than about four weeks back gives a
  short read. The reader cannot hand back what it reads either, so the run asks
  only for the lines that name the rows' feature areas and for the names of what
  each release adds. So it misses a bug fix, since fix lines are left out; a line
  about a row's feature area that does not use its name, unless the reader offers
  it; and anything about a new feature beyond its name, unless the run asks.
  Whether lines were left out rests on the reader's own word. A row is dated on the
  day its own
  page is read, or the day a page the changelog points to revises or flags it, so a
  later run does not go back for releases an earlier one missed.
  The run reports the gap when it happens. A change in that gap is caught only if it
  shows on a page a row links to.
- **A long docs page is read in part.** A page comes back cut at a length limit
  with a summary of the rest. A row can therefore be found "still right" on a
  summary, and a change further down the page can be missed or misreported.
- **A row with no link is hard to flag.** A flag sent alone can be recorded only
  once the row's own page has been read, since a flag needs a link and the link
  must be a page the advice rests on. A flag sent with a revised recommendation
  rests on the page behind the revision, so it needs no such read. `docs-check`
  reads the row's own page next when it has a page left. If it has none, the row
  keeps its old advice and only the run's report says what was found. Flagging
  without a link would need a change to the script.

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
from a session into a search or URL. The rules name two exceptions, both from the
ledger: a row's stored docs link, which the script accepts only as an https address
on claude.com with no query string, and the month that a changelog read goes back
to.

Sharing the ledger, for example as an Artifact, is a separate future step. It would
be an explicit export that the user reviews before anything leaves the machine. It
would not be the ledger itself.

## Not in 0.1

| Left out | Why | What it needs |
|---|---|---|
| In-session nudge | Failed design review: its triggers are partly unobservable and its once-per-session limit is unenforceable as written. The owner chose to defer it until an eval suite exists. Draft kept in `docs/deferred/`. | Observable triggers, a nudge log in the ledger keyed by session id, and an eval suite. |
| Weekly job | Tested on 2026-12-01 with a Desktop scheduled task: the scheduled session could not start `/insights`, which Claude Code reserves for the user to type, so `collect` had nothing to read. | Nothing the plugin can do. |
| Scheduled docs check | Scheduled tasks cannot ship in a plugin. On the owner's machine a Desktop scheduled task runs `docs-check` on the 1st and 15th of each month, set up by hand on 2026-12-01; it has not yet run unattended. | A setup command for other users, and docs domains allowed in their settings. |
| Automatic adoption detection | The first version let a row carry a path or pattern to check. Review found it could hang on a bad pattern, follow links out of the home folder, and store client paths. | A much narrower design, if it is wanted at all. `review` has "done" instead. |
| Ledger on web and mobile | The chat apps cannot run a local script or read a local file, and the artifact database is not in the public docs. | The reviewed-export step described under Privacy. |
| Eval suite | Not started. | Cases for `claude plugin eval`, starting with `collect`. |

## First trial

The owner's first trial began on 2026-11-25 on their own machine. The plugin was
loaded by adding the folder's absolute path to `CLAUDE_CODE_PLUGIN_DIRS`, which the
desktop app reads. In a terminal, `claude --plugin-dir <path to this folder>` does
the same. The loaded folder is this working copy, so a new session runs whatever is
on disk, reviewed or not. The steps are numbered as in
[review-log.md](review-log.md), which holds the results.

1. **Done.** `/insights`, then `/feature-coach:collect`. The report's JSON was in the
   conversation and rows were created.
2. **Done.** `/feature-coach:review`, then `/feature-coach:review <decisions>`. The
   decisions were recorded. In manual permission mode no ledger command prompted, so
   the skills' permission rule works with `pwsh` before the script path, a form the
   docs do not show.
3. **Done.** `/feature-coach:docs-check`. Only its web fetches prompted.
4. **Done.** `/insights` and `/feature-coach:collect` again a day later. The owner
   reports that the session was in auto mode; the transcript does not record it. The
   rows the user had decided on came back as suppressed, the open rows were counted
   again under their fingerprints, and one new row was created. That no decided row
   came back under a new name rests on the author's reading. The round 9 reviewer
   agreed, provided the first report did not carry the same suggestion, which was
   not checked.

A second trial on 2026-11-27 ran `collect` and `docs-check` again. `docs-check` ran
two days after the rows were last checked and moved each row's date.

A third trial the same day ran `docs-check` on a test ledger built to force what
the first two had not: a row with no link, a page reached from the changelog, a
corrected recommendation, a better-fitting feature and a flag. Each path ran, one
of them on a loose reading of the wording and at addresses the session guessed, and
the run found twelve gaps in the wording.

A fourth trial on 2026-11-29 ran `docs-check` on a second test ledger and then showed
`review`. A flag was refused on a row that had declined one, a row was given a new
title and feature area after a better-fitting feature, and a link was moved off an
overview. Each did what the wording asked, though the pages were read six at a
time, which the wording did not then describe. The changelog step did not work as
designed: the reader
could not hand back what it read. The step now asks for less.

A fifth trial on 2026-11-30 ran `docs-check` on a third test ledger, with six rows in
six feature areas, and then `review`. The changelog step as it now stands was
answered in one question and judged far enough, and a decision was recorded in
`review` on a row that `docs-check` had flagged. Five of the six rows were rewritten
with no flag, which `review` did not then show; the `revised` date was added for
that.

A sixth trial the same day ran `review` on a fourth test ledger with rewritten rows.
A decision passed as an argument on an unseen rewrite was asked about first, and the
rewritten rows and second looks showed as written. Its permission mode was not
recorded, so whether a decision answered in a later turn prompts is not known.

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
- The skills have had only the live runs of the six trials, `collect` three times,
  `docs-check` five times and `review` four times, and there are no evals.
- An editor extension has written `.github/instructions/codacy.instructions.md` into
  this folder. It holds instructions for AI coding agents and is no part of the
  plugin. Git ignores it, but a zip of the folder would carry it: package from a
  clean checkout.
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

Every design, plan and code change is reviewed by an independent agent. The aim is
for that to happen before the change is loaded, committed or built on. Where the
owner chooses otherwise, the log says so: the round 8 fixes were loaded in trial
step 4 and committed before round 9 reviewed them. Reviewers report and do not fix.
Rounds repeat until one finds nothing material. Each round is recorded in
[review-log.md](review-log.md).
