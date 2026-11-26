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
   Merge suggestions that describe the same pattern. Leave out advice about how to
   word prompts, which has no feature behind it.

5. **Match to existing rows.** Reuse an existing fingerprint when a row already
   describes the pattern. Only a pattern with no row gets a new fingerprint.

6. **Choose the new rows.** If more than seven candidates are new, keep the seven the
   report shows happening most often. The rest wait for the next report.

7. **Verify the new rows against the docs.** For each, confirm the feature in the
   current docs, and check whether a different feature now fits the pattern better
   than the one the report proposed. Open the page the recommendation rests on.
   Rows that rest on the same page share one read. Open at most eight pages in a
   run, counting every page that is opened, including one a subagent opens for you.
   - If a better feature fits, recommend that one.
   - If the docs do not support the suggestion at all, leave it out and say so in
     your report.
   - If the docs cannot be reached, or the eight pages run out before you reach a
     row, keep the row and mark it unverified.

8. **Write the rows.** Run `add` for every candidate that survived, new or repeated,
   so repeat sightings are counted. Run `set-docs` for each row you verified.

9. **Report.** One short table of the rows that came back `created`: title,
   recommendation, and whether the docs were verified. Then one line each for: how
   many rows were `updated`, how many were `suppressed`, how many new candidates you
   held back, and any you left out because the docs did not support them. Do not list
   suppressed rows. End by pointing to `/feature-coach:review`.

## Rules

- Do not set up any recommendation here. That happens in `/feature-coach:review`.
- Running this twice on the same report is harmless: a row is counted once per day.
