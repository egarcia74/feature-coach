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
   that is opened, including one a subagent opens for you. Tell a subagent to open
   one page only, as the rules say, and to say whether the page reached it whole,
   cut short or as a summary. The order below decides which pages get one of the
   eight places when not all can be read. Have the changelog read first. After
   that, pages may be read at the same time, so long as a place is kept for each
   page that a read may still call for: a row's own page after a page from
   step 3.2, or the page behind an overview. The order is:
   1. The Claude Code changelog, https://code.claude.com/docs/en/changelog. This is
      how you learn about what has changed since a row was last verified,
      including features on pages no row links to. The date wanted is the oldest
      `docsVerified` date among the rows you are checking, or 90 days back if no row
      has one. It is a day, and it is what the read is judged against.

      The page is far too long to be handed back whole, and one fetch returns only
      the top of it. So ask for it to be read part by part down the same address,
      until the start of the month the date wanted falls in is reached or eight
      parts have been read. A whole month gives away less of the ledger than a day
      would, and it is the only date a lookup may carry. Do not ask for the
      entries themselves. For each release read, ask for its version, its date
      and two things:
      - word for word, every line outside the bug fixes that names one of the
        feature areas of the rows you are checking, with any docs link the line
        gives. For a row whose feature is `other`, give the name of the feature
        its recommendation names;
      - the names alone of any feature, command or setting the release adds.

      Ask four more things: which release is the oldest one it searched to the
      end, and that release's date; the date of the next release down the page,
      whether or not it was read; whether any release above the oldest one
      searched was skipped, read in part, or had matching lines left out or
      shortened; and, if the answer would be too long, to answer newest first and
      say at which release it stopped.

      If the answer stopped before the oldest release searched, ask the same
      subagent for the releases below that point, until they are covered or it
      has no more to give. Ask in the same way for a release it says it skipped
      or answered in part. If a name it lists as added might bear on a row, ask
      it for that line. A further question about a page already read is not
      another page. The date reached is the date of the oldest release that was
      searched to the end and whose answer reached you. Then judge the read:
      - No dates came back, or no release was searched to the end, or the answer
        does not say which was: its reach is unknown. Judge nothing more about
        the read, and carry on with step 3.2.
      - It went far enough if the date reached is on or before the date wanted, or
        if the release next below the date reached is older than the date wanted.
        Otherwise it stopped short. If you have no date for that release, judge
        by the date reached alone.
      - Whether or not it went far enough, it has a gap if a release above the
        date reached was skipped, read in part or from a summary, or had
        matching lines left out or shortened, and asking again did not fill it,
        or if the first answer does not say.

      Note what you found. If that address has moved, find the changelog from
      https://code.claude.com/docs.
   2. Any docs page the changelog points to that bears on a row, in the order the
      changelog gives them. A line bears on a row if it changes how the row's
      recommendation would be carried out, or offers another way to deal with the
      row's pattern. A line that only names the same feature area does not, and
      nor does one from a release dated before the row's `docsVerified` date. A
      line points to the page it links to, or, where it
      links to none, to the docs page for the feature it names. For a row with no
      link, read the row's own page
      straight after such a page if a page remains, ahead of the order here: a
      flag sent alone needs the row's own page as its link. With only one page
      left, open the changelog's page all the same: a revised recommendation can
      rest on it. Where the changelog's page is itself the row's own page, as
      step 3.3 defines it, there is nothing more to read for that row.
   3. Each row's own page, once per distinct page: the page the row links to, or
      the docs page for its feature area if it has no link. For a row with no link
      whose feature is `other`, that is the page for the feature its recommendation
      names. A page already opened in step 3.2 counts as read and is not opened
      again. Take first the rows a page opened in step 3.2 bears on, then the rows
      with no `docsVerified` date, then the rest, oldest date first. If a row's
      link turns out to be an overview, and its recommendation rests on a page the
      overview links to, open that page straight after it if a page remains,
      ahead of the other rows.
   4. If pages remain once every page from step 3.3 has been read, including any
      page behind an overview, the post list at https://claude.dev and at most two
      posts that bear on a row. Ideas only: confirm anything you want to use in the
      docs.

   If you run out of pages, note which rows you read no page for.

4. **Update rows** with `set-docs`, one after another. A row is updated in two
   cases, and each update records that the row was checked today.
   - **You read the row's own page**, as step 3.3 defines it, in step 3.2 or in
     step 3.3. Pass that page as `-DocsUrl`. If you revise the recommendation, pass
     the page the revised one rests on, if you read it. If you did not, pass the
     page you read that says it, and name the row in step 5. For a revision that
     only adds a caveat,
     that is still the row's own page, even where another page states the caveat.
     If the row's link turned out to be an overview, pass the page step 3.3 had
     you open in its place. If no page remained for that, update the row all the
     same, keep its link, and say so in step 5.
   - **You did not read its own page, but a page from step 3.2 shows that the row
     needs a revised recommendation or a flag.** Make that change. With a revised
     recommendation, pass the page it rests on. With a revision that only adds a
     caveat, pass the row's own link, or the page that states the caveat if the
     row has none. With a flag alone, pass the row's own link. A row that needs a
     flag alone and has no link is not updated: a link must be a page the row's
     recommendation rests on.

   No other row is updated. Each one falls into one of three groups, which step 5
   reports:
   - a page from step 3.2 was read for it and showed no change, but its own page
     was not read;
   - a page from step 3.2 showed that it needs a flag, but it has no link;
   - no page was read for it.

   Update a row even if the changelog read stopped short of the row's date: the
   date records the day the row was checked against the docs, and step 5 reports
   the short read. Revise or flag a row on what a docs page says. A changelog line
   alone is not enough: it tells you which page to read. What to send with each
   update:
   - **Still right:** nothing else.
   - **Open or snoozed, and a better-fitting feature exists:** add a revised
     `-Recommendation` and a one-line `-Flag` saying what changed. If the row's
     title or feature area no longer fits the revised recommendation, also run
     `edit` on the row with a `-Title` or a `-Feature` that does. Run that `edit`
     in a later shell call, and only once the result shows `flagRefused` as
     false: a refused update still succeeds as a command, so `&&` would not stop
     the `edit`.
   - **Open or snoozed, the feature is still the right one, but the recommendation
     as worded does not allow for something the docs say, such as a setting it
     names having no effect in one mode, or having a new name:** add a revised
     `-Recommendation` that allows for it. Send no flag: this corrects the advice
     and does not ask for a second look.
   - **Open or snoozed, and the feature itself was removed or renamed:** add a
     revised `-Recommendation` pointing to the replacement, or a `-Flag` saying the
     row no longer applies if there is none. Run `edit` in the same way if the
     title or feature area no longer fits.
   - **Dismissed, and the docs now offer something the row's note or wording suggests
     the user would want:** add a one-line `-Flag` saying what is new. Name the
     feature in it, since the row's link stays its own page. Do not revise it.

   Send a flag where one is due even if `list` shows `flagDeclined` on a row that
   is set aside: the script refuses it and records the date of the check. If a
   result comes back with `flagRefused: true`, the user has already declined a
   second look at that row. Only the date of the check was recorded: the flag, the
   page and any revised recommendation were dropped. Do not name the row in your
   report. Count it among the rows left as they are.

5. **Report**, briefly: rows revised and why, rows flagged for a second look, how
   many rows were checked and left as they are, and the rows you did not update, by
   the three groups in step 4. For the second group, say what the page showed, and
   that the row itself still shows its old advice. For the third, name any row
   that a changelog line bears on, if its release is dated on or after the row's
   `docsVerified` date. If the row has no date, or the releases came back without
   dates, any line that reached you and bears on it will do. The user can run the
   check again for those. Name any row whose own page was cut short or summarised
   before it was read: its result rests on part of the page. Name any row whose
   revised advice rests on a page you did not read: its link is the page you did
   read. If the changelog
   read was of unknown reach, stopped short or
   had a gap, always say so:
   - Unknown reach: say that no dates came back, that no release was searched to
     the end, or that the answer did not say which was, so how far the read went is
     not known.
   - Stopped short: give the date wanted and the date reached, and say that
     releases older than the date reached, back to the date wanted, were not
     covered.
   - A gap: say that some releases newer than the date reached were skipped, read
     in part or answered in part, or that the answer did not say whether any were.

   In each case say that a later run will not go back for what was missed. If
   nothing changed, say so in one line. Point to `/feature-coach:review` if anything
   was flagged or revised. It shows open rows and flagged second looks; a snoozed
   row revised with no flag shows once its snooze ends.

## Rules

- Do not add rows. This skill refines what the user's own usage produced; it is not a
  tour of new features.
- Do not change any row's status.
- Every change goes through the ledger script. Write no other files.
- When you fetch or search, use feature names only, as the rules say. The rules
  name the two exceptions: a row's stored docs link, and the month in step 3.
