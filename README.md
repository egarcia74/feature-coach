# Feature Coach

A Claude Code plugin that keeps a private list of Claude Code features worth trying,
based on how you actually work.

It takes the suggestions from Claude Code's built-in `/insights` report, remembers
what you decided about each one, and checks the advice against the current Claude
Code docs from time to time. A suggestion you have dismissed is not raised again,
unless the docs change in a way that might interest you.

The list is called the ledger, and each suggestion in it is a row.

## Commands

| Command | What it does |
|---|---|
| `/feature-coach:collect` | Adds the suggestions from an `/insights` report, run in the same session, to the list. |
| `/feature-coach:review` | Shows the open suggestions and records what you decide: set up, done, dismiss or snooze. |
| `/feature-coach:docs-check` | Checks the list against the current docs, corrects advice the docs have overtaken, and flags rows worth a second look. |

## Requirements

- Claude Code with a local shell (the terminal or the desktop app). It does not work
  in the Claude chat apps or in Cowork.
- PowerShell 7.4 or later, run as `pwsh`.
- Web access, to check the docs.

Tested on macOS only.

## Install

There is no marketplace install yet: the plugin loads from a local folder. Clone
this repository to a folder whose path has no spaces, then add its
absolute path to `CLAUDE_CODE_PLUGIN_DIRS` in the `env` section of `~/.claude/settings.json`:

```json
{
  "env": {
    "CLAUDE_CODE_PLUGIN_DIRS": "/Users/you/plugins/feature-coach"
  }
}
```

Start a new Claude Code session. To try it for one session only, run
`claude --plugin-dir /path/to/feature-coach` instead.

## Quick start

1. Run `/insights`.
2. In the same session, run `/feature-coach:collect`.
3. Run `/feature-coach:review` and decide on what it shows, for example:

   ```text
   /feature-coach:review dismiss lint-errors-found-late; snooze release-notes-drafted-by-hand 60 days
   ```

4. Every three weeks or so, run `/feature-coach:docs-check`.

`/insights` can only be started by you: Claude Code does not let a scheduled task or
a skill run it. So collecting cannot be scheduled, and steps 1 and 2 are always done
by hand. The docs check needs no `/insights` report, so it can be put in a
scheduled task; an unattended run of it has not yet been tested.

The [user guide](docs/user-guide.md) explains each command, every choice in
`review`, and what to do when something goes wrong.

## Privacy

The ledger is a JSON file at `~/.claude/feature-coach/ledger.json`. Nothing in the
plugin uploads it, though its rows are read into your Claude Code conversation when
a command runs, like anything else in the conversation. Rows describe patterns in your work in Claude's own words, and
are not meant to hold anything from your sessions. A script checks every change and
refuses text that looks like a credential. See the user guide for the details.

## Status

Version 0.1. Built and unit-tested, with 490 Pester tests for the script, and tried
in live sessions. [design.md](docs/design.md) explains how it works and its known
limits; [review-log.md](docs/review-log.md) records every review and trial.

## Licence

[MIT](LICENSE)
