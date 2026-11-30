---
name: collect
description: Add the suggestions from a Claude Code /insights report to the Feature Coach ledger. Use only when the user asks to collect or save their /insights suggestions into Feature Coach, or invokes /feature-coach:collect. Needs /insights to have been run in the same session. Claude Code only.
compatibility: Claude Code with a local shell, PowerShell 7.4 or later (pwsh) and web access. Does not work in the Claude chat apps.
allowed-tools: Bash(pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 *)
---

# Collect insights into the ledger

Turn the suggestions in an `/insights` report into ledger rows, leaving out anything
the user has already adopted, dismissed or snoozed.

The ledger script is run as:

```bash
pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 <command> [options]
```

## Steps

1. **Get the rules.** Run the script with `rules` and read what it prints. It defines
   the commands, fingerprints, and what must never be written to a row. If you have no
   shell, or `pwsh` is not found, tell the user in one line that Feature Coach needs
   Claude Code with PowerShell 7.4 or later installed, and stop.

2. **Find the insights data.** It is the JSON block that `/insights` puts in the
   conversation. If this session has none, tell the user to run `/insights` and then
   `/feature-coach:collect`, and stop. Do not read session transcripts or the files
   under `~/.claude/usage-data` yourself.

3. **Load the ledger.** Run `list` and note every fingerprint and its status.

4. **Pick candidates.** A candidate is one distinct recommendation that a Claude Code
   feature would carry out. When this skill was written the report held them under
   `suggestions.claude_md_additions`, `suggestions.features_to_try`,
   `suggestions.usage_patterns` and `friction_analysis.categories`. That format is
   not documented and can change: if those names are missing, use whatever lists of
   suggestions the report does contain and tell the user the format looked different.
   Where one suggestion carries two patterns, split it and treat each part as a
   suggestion of its own. A suggestion that lists several commands, tools, checks
   or kinds of file is one pattern, not several. Split it only where an existing
   row has the same thing going wrong, or the same kind of work, and is about some
   of the things listed and not the others: then the things the row covers are
   one part and the rest are another. Merge suggestions that
   describe the same pattern, by the
   test in the rules. A merged candidate keeps the recommendation of the suggestion
   the report shows happening most often, or of the first if you cannot tell. Leave
   out a suggestion that proposes only words for the user to type into a prompt: it
   has no feature behind it. If such a suggestion also names a kind of work or a
   thing going wrong, keep that as its pattern and recommend a feature for it.
   Leave out, and count, any suggestion that names neither a kind of work nor a
   thing going wrong: the rules say it has no pattern.

5. **Match to existing rows.** Compare what each candidate observed with each row's
   `pattern`, using the test in the rules: they list the kinds of difference that
   count and the kinds that do not. Then give each candidate its fingerprint by the
   three numbered cases in the rules:
   - The same pattern as a row: reuse that row's fingerprint. If the row is open
     and the candidate proposes a different feature from the row's, as the rules
     define that, note it.
   - You cannot tell it from a decided row: reuse that row's fingerprint. This is a
     close call.
   - Anything else: a new fingerprint. If an existing row is about the same kind of
     work or the same thing going wrong, note the nearest one and the difference
     between the two, or that the candidate said too little to tell. If no row is,
     note "none".

   Count the close calls now, one for each candidate matched that way. Then merge
   any candidates that ended with the same fingerprint into one, keeping the
   recommendation as step 4 says. From here on there is one candidate for each
   fingerprint, so `add` runs once for each row. The count of close calls stays a
   count of candidates before this merge, and can be larger than the number of
   rows suppressed.

6. **Choose the new rows.** If more than seven candidates are new, keep the seven the
   report shows happening most often. The rest wait for the next report.

7. **Verify the new rows against the docs.** For each, confirm the feature in the
   current docs, and check whether a different feature now fits the pattern better
   than the one the report proposed. Open the page the recommendation rests on.
   Rows that rest on the same page share one read. Open at most eight pages in a
   run, counting every page that is opened, including one a subagent opens for you.
   Tell a subagent to open one page only, as the rules say.
   - If a better feature fits, recommend that one.
   - If the docs do not support the suggestion at all, leave it out and say so in
     your report.
   - If the docs cannot be reached, or the eight pages run out before you reach a
     row, keep the row and mark it unverified.

8. **Write the rows.** Run `add` for every candidate that survived, new or repeated,
   so repeat sightings are counted. Run `set-docs` for each row you verified, with
   `-DocsUrl` alone: the recommendation is already the one `add` wrote.

9. **Report.** One short table of the rows that came back `created`: title,
   recommendation, whether the docs were verified, and the nearest existing row as
   noted in step 5. For that row give its title, its status and the difference, or
   "too little to tell". Write "none" where step 5 noted none. The nearest row may
   be one the user has decided on, or one suppressed in this run: name it all the
   same. That column lets the user catch a decided row coming back under a new
   name. Then one line each for:
   - how many rows came back `updated`. Name any whose candidate proposed a
     different feature from the row's: give the row's title and the feature
     proposed, and say that the row keeps its own wording;
   - how many rows came back `suppressed`;
   - how many candidates were close calls, as counted in step 5, and that this
     counts candidates and not rows;
   - how many suggestions you left out in step 4 as too vague to record;
   - how many new candidates you held back;
   - any you left out because the docs did not support them.

   Apart from a nearest row, do not list suppressed rows. End by pointing to
   `/feature-coach:review`.

## Rules

- Do not set up any recommendation here. That happens in `/feature-coach:review`.
- Running this twice on the same report is harmless: a row is counted once per day.
