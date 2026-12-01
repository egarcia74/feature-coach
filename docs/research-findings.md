# Research findings

Date: 2026-11-21. Claude Code version at the time: 2.1.330.

This records what was checked before building Feature Coach. Decisions are in
[design.md](design.md); this file is the evidence. Each finding says whether it was
read in the official docs, observed on the development machine, or inferred. Claude
Code changes often: re-check anything here before relying on it.

## Summary

1. Claude Code's built-in `/insights` command already analyses sessions and recommends
   features. Feature Coach builds on it and does not scan transcripts.
2. `/insights` has no memory between runs, does not check its suggestions against the
   current docs, and runs only on request. Those gaps are what the plugin addresses.
3. A plugin is the right package for Claude Code. In the chat apps only its skills and
   commands load, and skills that need a local script cannot work there.
4. Scheduled jobs cannot ship inside a plugin.
5. Whether `/insights` can run unattended is not documented, which blocks a weekly job.
   Since tested: it cannot (see below).

## What `/insights` provides

Observed by running it once on the development machine:

- It writes an HTML report under `~/.claude/usage-data/` and puts the full result
  into the session as JSON: project areas, friction categories, suggested CLAUDE.md
  additions, features to try with example code, and usage patterns.
- It leaves structured files on disk: `usage-data/session-meta/<session-id>.json`
  (per-session counts and timings) and `usage-data/facets/<session-id>.json` (goal,
  outcome, friction and a short summary for each analysed session).
- A run analysed only part of the session history.
- It repeated a suggestion about something that had already been dealt with, and it
  proposed a scheduling approach that the docs do not favour for that case (see
  Scheduling).

Read in the docs:

- "Generate an HTML report analyzing your recent sessions on this machine… Not
  available in cloud sessions." ([commands](https://code.claude.com/docs/en/commands.md))

How many sessions one run covers was not confirmed: an earlier note of "up to 200
unseen sessions" could not be found in the docs on a second check.

Not documented:

- Whether `/insights` can be run with `claude -p`, from a scheduled task, or by a
  skill. The headless page says "Built-in commands that only run in the terminal
  interface, such as `/login`, aren't available" and that user-invoked skills work in
  `-p`, but does not mention `/insights`
  ([headless](https://code.claude.com/docs/en/headless.md)). The skills page says a
  few built-in commands are available through the Skill tool and names others that
  are not; `/insights` is in neither list
  ([skills](https://code.claude.com/docs/en/skills.md)).
  Since tested, on 2026-12-01: in a Desktop scheduled task, the Skill tool refused
  `/insights` because it is reserved for explicit user invocation.
- The format of the files under `usage-data/` and of the JSON put into the session.
  Treat both as internal.

The facet files contain summaries of the user's work. Feature Coach does not read
them.

## Why not parse transcripts

Read in the docs ([sessions](https://code.claude.com/docs/en/sessions.md)):

- Transcripts live at `~/.claude/projects/<project>/<session-id>.jsonl`.
- "The entry format is internal to Claude Code and changes between versions, so
  scripts that parse these files directly can break on any release."
- Supported alternatives are `/export`, `claude -p --resume <id> --output-format json`,
  the `transcript_path` passed to hooks, and the Agent SDK.
- Retention is `cleanupPeriodDays`, 30 days by default
  ([claude-directory](https://code.claude.com/docs/en/claude-directory.md)).

Observed: the development machine held transcripts older than the documented default
with no retention setting. The cause is unknown.

## Plugin packaging

Read in the docs ([manifest reference](https://code.claude.com/docs/en/plugins/manifest-reference.md),
[components](https://code.claude.com/docs/en/plugins/components.md),
[create](https://code.claude.com/docs/en/plugins/create.md),
[loading](https://code.claude.com/docs/en/plugins/loading.md)):

- A plugin can bundle skills, commands, agents, hooks, MCP servers, LSP servers,
  output styles, themes, workflows, monitors and `bin/` executables.
- The manifest is `.claude-plugin/plugin.json`. Only `name` is required. Everything
  else sits at the plugin root. Skills are namespaced: `/feature-coach:review`.
- Names starting with `claude-` or `anthropic-` are reserved.
- A scheduled or recurring task is not a plugin component.
- A mod is a plugin that runs code to change Claude Code's interface or step into tool
  calls ([mods overview](https://code.claude.com/docs/en/plugins/mods/overview.md)).
  Feature Coach does not need to be one.
- Local development: `claude --plugin-dir <path>` for one session, or the
  `CLAUDE_CODE_PLUGIN_DIRS` setting, which takes absolute paths; `/reload-plugins`
  picks up edits; `claude plugin validate <path>` checks structure.
- For a Git-hosted marketplace, a pinned manifest `version` keeps users on their copy
  until it is bumped. Not checked for plugins hosted in a claude.ai catalog.

## Writing skills

Read in the docs ([skills](https://code.claude.com/docs/en/skills.md),
[plugins reference](https://code.claude.com/docs/en/plugins-reference.md)):

- `${CLAUDE_PLUGIN_ROOT}` and `${CLAUDE_PLUGIN_DATA}` are substituted in two places
  only: the skill's own Markdown, and Bash rules in its `allowed-tools`. They are not
  substituted in other files a skill tells the model to read, and they are not
  environment variables for commands run through the Bash tool.
- `${CLAUDE_SESSION_ID}` is substituted in a skill body.
- `allowed-tools` is a space-separated list of permission rules. It grants: "Tools
  Claude can use without asking permission during the turn that invokes this skill.
  The grant clears when you send your next message." It does not restrict other tools.
- File reads are prompt-free only inside the session's working directories
  ([permissions](https://code.claude.com/docs/en/permissions.md)). A plugin's own
  files are outside them, which is why the skills get their rules from the script
  instead of reading a file.
- The body must run the same command text the rule names. The docs' example is
  `Bash(${CLAUDE_SKILL_DIR}/scripts/render.sh *)`; the space before `*` matters.
- claude.ai accepts only `name`, `description`, `license`, `compatibility`, `metadata`
  and `allowed-tools` in an uploaded skill's frontmatter. Other fields are an error.
- No frontmatter or manifest field restricts a plugin skill to Claude Code.

Inferred, not documented:

- That a rule of the form `Bash(pwsh -NoProfile -File ${CLAUDE_PLUGIN_ROOT}/scripts/ledger.ps1 *)`
  works as intended. It follows the documented pattern but puts an interpreter first.
- How such a rule behaves when the plugin path contains a space.
- Whether `allowed-tools` grants apply in unattended runs.

## Where a plugin runs

Read in the docs ([platform support](https://claude.com/docs/plugins/platform-support.md),
[install](https://code.claude.com/docs/en/plugins/install.md),
[skills](https://code.claude.com/docs/en/skills.md),
[settings reference](https://code.claude.com/docs/en/settings-reference.md)):

- The chat apps (web, desktop, mobile) and Cowork read plugins from the account and
  load only skills, commands and remote MCP connectors. Hooks, agents and local MCP
  servers are ignored there.
- claude.ai and Cowork do not install a plugin that has a top-level `bin/` folder
  ([plugins reference](https://code.claude.com/docs/en/plugins-reference.md)).
- Claude Code loads every component.
- A plugin enabled on the claude.ai account appears in Claude Code as `<name>@synced`.
  A plugin installed only in Claude Code does not travel the other way.
- `syncClaudeAiPlugins: false` stops account plugins loading in Claude Code on that
  machine. Skill sync is a separate key, `syncClaudeAiSkills`.
- If a local plugin and a synced plugin share a name, the synced copy is not loaded.
- Cloud sessions load account-enabled skills, and do not load plugins installed on
  the machine.

What this means: every Feature Coach skill runs a local script against a local file,
so all of them need Claude Code. They would still load in the chat apps and Cowork if
the plugin were enabled on an account.

## Publishing to an organisation

Read in the docs ([publish](https://code.claude.com/docs/en/plugins/publish.md),
[admin](https://claude.com/docs/plugins/admin)):

- Organisation settings > Plugins & skills is a catalog private to the organisation.
  Owners can sync a Git repository, upload a zip or create a plugin.
- Members can "Publish to org". The policy is Open, Requires review or Off. Team
  plans default to Open.
- Limiting a plugin to groups needs an Enterprise plan. On a Team plan the documented
  route for a limited release is sharing from one account with named people.
- A Git-hosted marketplace (`.claude-plugin/marketplace.json`) is the alternative;
  anyone who can clone the repository can install from it.
- Managed settings can pre-enable or block plugins
  ([org](https://code.claude.com/docs/en/plugins/org.md)).
- Plugins have no declared-permissions model. Hooks, MCP servers and executables run
  with the user's full privileges, outside the sandbox
  ([security](https://code.claude.com/docs/en/plugins/security.md)).

Reported by one lookup and not confirmed on a second check: a synced repository is
read from its default branch only, and tags are ignored
([org rollout](https://claude.com/docs/plugins/org-rollout)).

Observed: `claude plugin validate` reports that the public plugin directory requires a
README and a licence. Whether the organisation catalog requires them was not checked.

## Evaluating the plugin

Read in the docs ([plugin evals](https://code.claude.com/docs/en/plugin-evals.md)):

- `claude plugin eval` runs cases from `evals/<case>/prompt.md` with graders, three
  times each by default, with and without the plugin, and reports the difference.
- Grader types include regex, tool_used, tool_order, file_exists and llm.
- It writes `aggregate-result.json` and a self-contained `report.html`, and runs in CI
  with `--json --threshold --max-cost-usd`.
- `/skill-doctor` reports how often each skill is used and what it costs in context.

## Scheduling

Read in the docs ([scheduled tasks](https://code.claude.com/docs/en/scheduled-tasks.md),
[desktop scheduled tasks](https://code.claude.com/docs/en/desktop-scheduled-tasks.md),
[routines](https://code.claude.com/docs/en/routines.md),
[headless](https://code.claude.com/docs/en/headless.md),
[artifacts](https://code.claude.com/docs/en/artifacts.md)):

| Mechanism | Runs | Local files | Limits |
|---|---|---|---|
| Desktop scheduled task | On the machine | Yes | Fires only while the app is open and the computer is awake; one catch-up run on wake |
| Cloud scheduled task | Anthropic's cloud | No, a fresh repository clone | At most hourly; research preview |
| `/loop` and cron tools | Inside one session | Yes | Session must stay open; recurring tasks expire after 7 days |
| `claude -p` from cron | On the machine | Yes | Artifact publishing is off by default |

- A desktop scheduled task is created by asking Claude in a desktop session. Its
  prompt is stored at `~/.claude/scheduled-tasks/<task-name>/SKILL.md`.
- A stalled permission prompt in an unattended desktop task waits until someone
  answers it. Allow rules from `~/.claude/settings.json` apply.

Not documented:

- Whether a scheduled task's prompt can invoke a plugin skill as
  `/plugin-name:skill-name`.
- Whether plugins loaded from a local folder load inside a desktop scheduled task.

## Artifacts

- The public artifacts page describes a static page with no backend. An artifact
  database is not documented there
  ([artifacts](https://code.claude.com/docs/en/artifacts.md)).
- A database capability was available in the session used for this research
  (observed). Whether every account in an organisation has it is unknown.
- New artifacts are private to their owner until shared (read in the docs).
