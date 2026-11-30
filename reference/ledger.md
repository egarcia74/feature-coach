# The Feature Coach ledger

The ledger is the coach's memory: one row per recommendation, with a status. Every
Feature Coach skill reads it before saying anything, so a recommendation the user has
already decided about is never raised again.

The ledger is private. It is a file on the user's machine and nothing in this plugin
sends it anywhere.

## Running the script

All access goes through one script. The skill you are following gives the exact
command, starting `pwsh -NoProfile -File` and ending `ledger.ps1`. Use that text
exactly and add the command and options after it. Never read or edit the ledger file
directly.

Never read session transcripts or the files under `~/.claude/usage-data`. Work only
from what is already in the conversation and what the script returns.

Put every value in single quotes. If the text has an apostrophe in it, reword it. Do
not use double quotes: the shell would expand `$` and backticks inside them. A value
must not begin with a hyphen.

On success the script prints one JSON document. On bad input it prints an error,
writes nothing, and exits non-zero. Read the message and fix the input; do not repeat
the same command unchanged. The one exception is an error saying the ledger is busy:
run that command again.

Run ledger commands in order, never in parallel. Several may go in one shell call,
joined with `&&` so that a failure stops the ones after it. Each command prints its
own result: read every one.

## Commands

| Command | Use | Options |
|---|---|---|
| `list` | Rows and counts per status. | `-Status` |
| `add` | Record a sighting: creates the row or counts a repeat. | `-Fingerprint -Title -Pattern -Recommendation -Feature` (all required), `-Source` |
| `set-status` | Record the user's decision on a row. | `-Fingerprint -Status` (required), `-Days` (a whole number, 1 to 3650) or `-Until` (one is required for `snoozed`; neither may reach more than 3650 days ahead), `-Note` |
| `set-docs` | Record the docs page behind a row. | `-Fingerprint -DocsUrl` (required), `-Recommendation`, `-Flag` |
| `edit` | Correct a row's wording or feature area. | `-Fingerprint` (required) and any of `-Title -Pattern -Recommendation -Feature -Note` |
| `remove` | Delete an open row. | `-Fingerprint` |
| `path` | Where the ledger file and its folder are. | none |
| `rules` | Print this text. | none |

A command refuses options that are not listed for it, and refuses a blank value.

What comes back:

- `list`: `counts` (rows per status) and `items` (the rows: open first, then adopted,
  dismissed, snoozed; within a status, most-seen first).
- `add`: `action` and `item` (the row as it now stands).
- `set-status`, `set-docs`, `edit`: `action` and `item`. `set-docs` also returns
  `flagRefused`.
- `remove`: `action` and the `fingerprint` removed.
- `path`: `ledger` (the file) and `home` (its folder).

`add` returns one of three actions:

- `created`: a new row. Tell the user about it.
- `updated`: an open row seen again. Mention it only if the count is notable.
- `suppressed`: the user has adopted, dismissed or snoozed this row. Do not show it
  as a recommendation. A skill may count it, or name the row as the nearest to a new
  one.

`seenCount` is the number of days on which the pattern was seen. Adding the same row
twice in one day counts once.

`add` needs a title, pattern, recommendation and feature every time, and the script
checks all four before it looks for the row. For a row that already exists they are
then discarded: the row keeps its own. Pass the suggestion's own, written as you
would write them for a new row.

## Statuses

- `open`: recorded, and the user has not decided.
- `adopted`: the user has set it up, or says it is already in place.
- `dismissed`: the user does not want it.
- `snoozed`: the user wants it raised again later. Give `-Days` (a number of days
  from today) or `-Until` (a date in `yyyy-MM-dd` form, later than today), not both.
  The row becomes open again on that date: the first `list`, or the first command
  that names the row, on or after it records the change.

## Revisions

`set-docs` with a `-Recommendation` that differs from the row's records the date in
`revised`, so `review` can show the user that the advice was rewritten even when no
flag came with it. Only `docs-check` sends `set-docs` a recommendation: `collect`
sends it a link alone. The user's next decision clears the date, unless that
decision is to reopen the row. An `edit` that changes the recommendation clears it
too: the wording is then no longer the docs check's. Nothing else changes it.

## Flags and second looks

A `flag` is one line saying why a row deserves another look, set with
`set-docs -Flag` when the docs have changed. The user's next decision clears it,
unless that decision is to reopen the row: a reopened row keeps its flag, so the user
sees what changed.

A row the user has set aside, dismissed or snoozed, can be flagged for a second look.
If the user answers by setting it aside again, they have declined, and the script
records the date in `flagDeclined`. From then on, while the row is set aside,
`set-docs` with a flag records only the date of the check and returns
`flagRefused: true`. The flag is dropped, and so are the page and any revised
recommendation sent with it, so the row keeps its advice and the page behind it. Say
nothing to the user about a refused flag. A dismissed row comes back only if the user
asks. A snoozed row also comes back on its date.

`flagDeclined` is never cleared. If the user reopens such a row and later sets it
aside afresh, flags on it are still refused. While the row is open it can be flagged
like any other.

Reopening a flagged row is taking the second look, not declining it. The same holds
when a snooze ends while the row is flagged. If the user later sets that row aside, a
later change in the docs can flag it once more.

A flagged row stays listed as a second look until the user answers about it.

## Fingerprints

A fingerprint is a short slug naming the pattern: lower-case letters, digits and
single hyphens, 60 characters at most. For example `lint-errors-found-late`. The
script rejects anything else and suggests a valid form.

A pattern is what was observed: the thing that kept going wrong, or the work the user
kept doing by hand. It is not the remedy. Two suggestions describe the same pattern
when they point at the same friction, even if they word it differently or propose
different features for it. Two suggestions that propose the same feature for
different frictions are different patterns.

Dedup only works if the same pattern always gets the same fingerprint. Before adding,
run `list`, compare the suggestion with each row's `pattern`, and reuse the row's
fingerprint when the pattern is the same. The numbered cases below say when a
suggestion gets a new fingerprint.

To compare, put what the suggestion observed into one sentence, as you would write a
`pattern`. Then look for a difference in what was observed. Three kinds count:

- what went wrong: lint errors found late, and not a build watched until it
  finished;
- what kind of work was done by hand: drafting release notes, and not checking a
  migration;
- what it was about, meaning a different command, tool or check, or a different
  kind of document or file: permission prompts for web fetches, and not permission
  prompts for test runs; migration files, and not seed data files.

These do not count: other wording; a different feature proposed; when in a session,
at what stage or how often the thing happened; what the work started from; which
project, folder or particular files it showed up in. A check is what is checked,
not the stage it runs at: lint at commit and lint in the pipeline are one check.

Where a suggestion is about part of what a row is about, such as one command of the
tool the row names, it is the same pattern. Where it is about more than the row is,
such as every shell command where the row names one tool, it is a different
pattern. That holds only where the suggestion names the wider thing. A suggestion
that does not say what it covers is not about more: it says too little, which is
"you cannot tell" below. Nor is one that lists several named things, some of which
the row covers: the skill splits that into parts, and each part is compared on its
own.

A suggestion that names neither a kind of work nor a thing going wrong has no
pattern. It is not compared with any row and is not recorded.

Compared with any one row, a suggestion is one of three things:

- **The same pattern:** there is no difference, or only ones that do not count.
- **A different pattern:** there is a difference that counts. That includes every
  row about another kind of work and another thing going wrong.
- **You cannot tell:** the suggestion is about the same kind of work or the same
  thing going wrong as the row, but it says too little to settle the rest, or you
  are not sure whether a difference is of a kind that counts.

Give the suggestion its fingerprint by the first of these that applies:

1. It is the same pattern as a row: reuse that row's fingerprint.
2. You cannot tell it from a row the user has adopted, dismissed or snoozed: reuse
   that row's fingerprint. Raising a decided row again under a new name costs more
   than losing a near-duplicate.
3. Anything else: give it a new fingerprint. That covers a suggestion that is a
   different pattern from every row, even from one the user has decided on. It
   also covers one you cannot tell from an open row: the user sees both rows.

If more than one row fits under 1, or under 2, take a decided row before an open
one, and then the one that comes first in `list`.

A suggestion matched to a decided row is suppressed and never shown. A match made
under 2 is a close call. A match made under 1 is not, whatever differences that do
not count were set aside. The skill says how to count the close calls and reports
how many.

A row holds one recommendation for its pattern. A suggestion that proposes a
different feature for a pattern that already has a row is therefore not recorded:
`add` counts the sighting and keeps the row's wording. A different feature here
means a different mechanism, such as a skill where the row has a hook, or another
hook event. The same mechanism in other words is not a different feature.

- **The row is open:** tell the user which row it was and which feature the
  suggestion proposed. `edit` can change the row if the user wants that.
- **The row is adopted, dismissed or snoozed:** say nothing. The decision covers the
  pattern, not only the feature first proposed for it. `docs-check` is what looks
  for a better feature for a row that is not adopted.

## What goes in a row

- `title`: a few words naming the recommendation.
- `pattern`: what was observed, described in your own words. For example "Lint errors
  were found late, at commit time".
- `recommendation`: the feature to use and what to do with it.
- `feature`: one of `skills`, `hooks`, `permissions`, `claude-md`, `scheduled-tasks`,
  `subagents`, `plugins`, `mcp`, `headless`, `other`.
- `source`: `insights` (the default) or `manual`.
- `note`: the user's reason for a decision, in a few of your own words.

The script also keeps `seenCount`, `firstSeen`, `lastSeen`, `statusChanged`,
`snoozeUntil`, `docsUrl`, `docsVerified` (the day the row was last checked against the docs),
`flagDeclined` and `revised`. A row written before `revised` existed may have no
such field: read a missing field as empty.

## What never goes in a row

The ledger is private, but it outlives the session and the user may show it to someone.

- No quoted session content, command output, file contents or error text.
- No credentials, connection strings, hostnames, file paths or ticket numbers.
- No names of people, customers or customer systems. Describe the kind of work
  ("a deployment health check"), not whose it is.

The script rejects fields over 400 characters and text that is unmistakably a
credential. That catches accidents only: it cannot recognise a customer's name, and it
misses many secrets. Describing the pattern in your own words is the rule.

If something that should not be there gets in, replace the wording with `edit` and
tell the user. The plugin keeps no backup copy, so the old text is gone from the
ledger. It is not gone from the machine: the command that wrote it is still in Claude
Code's own record of that session, which this plugin does not manage. Tell the user
that too.

`remove` deletes an open row. It refuses a row the user has decided about, because
deleting it would forget the decision and the same suggestion could come back as new.
To take text out of a decided row, use `edit`. Never reopen a row in order to delete
it unless the user asks for that.

## Looking things up

Never recommend a Claude Code feature from memory. Before a row is shown to the user,
confirm in the current docs at https://code.claude.com/docs that the feature exists
and fits, then record the page with `set-docs`. Record the page the recommendation
rests on, not an overview that links to it. `-DocsUrl` must be an https link on
claude.com with no query string. If the docs cannot be reached, add the row without a
link and tell the user it is unverified.

The blog at https://claude.dev is a source of ideas only. Confirm anything found there
in the docs before recording it.

When you search or fetch, use the feature's name only. Never put row text, project
names or anything else from the user's sessions into a search query or a URL. The
same holds for a lookup you hand to a subagent: give it the feature's name and your
question about the docs, and nothing from the report, the ledger or the session.
The name of a setting, field or file that the docs themselves define counts as
part of the feature's name. So does a row's feature area. A row's own wording does
not.

Tell a subagent to open one page and to follow no links from it: the page you
name, or, where you have no address, the docs page for that feature. Where a
feature has a guide and a reference page, that is the reference. A page it opens
counts toward the skill's limit on pages, where the skill sets one. One address is
one page, however many parts it is read in: tell the subagent that it may read
further down the same address. A further question to a subagent about a page it
has already read is not another page. Nor is an address that does not load.

Besides a feature's name, which may be a row's feature area or the feature its
recommendation names, two things from the ledger may go into a lookup. One is a row's `docsUrl`, which is
the address of a docs page and holds nothing from a session. The other is the month
that a read of the changelog goes back to, taken from a row's `docsVerified` date.
