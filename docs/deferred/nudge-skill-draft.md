> **Deferred draft. Not part of the plugin.** This file is kept outside `skills/` so it
> does not load. It failed design review (round 1) and must not be moved back until the
> problems below are fixed and an eval suite shows it triggers at the right times.
>
> Known problems:
> - It triggers on things the model cannot observe (permission approvals) or cannot
>   count reliably ("the third time").
> - "One per session" depends on the model remembering, which does not survive
>   compaction, resume or subagents. `${CLAUDE_SESSION_ID}` is available in a skill
>   body and could be recorded in the ledger instead.
> - It answers a direct "is there a better way?" with a deferred aside.
> - It nudges again every session for a row that is still open.
> - A "no" becomes a permanent dismissal.
> - It refers to ledger commands and a `nudge` source that the script no longer has.

---
name: nudge
description: Suggest one Claude Code feature when the user hits friction that a feature would remove. Use during normal work when the user runs or explains the same manual multi-step routine for the third time in a session, approves the same permission prompt repeatedly, asks whether there is a better or automatic way to do something they keep doing, or hand-builds something Claude Code supports natively such as hooks, skills, scheduled tasks, subagents or permission rules. At most one suggestion per session.
---

# Nudge

Mention one relevant Claude Code feature, briefly, at the right moment, and only if the
user has not already decided about it.

Read `${CLAUDE_PLUGIN_ROOT}/reference/ledger.md` first.

## Before saying anything

1. **Finish the user's task.** The nudge waits for a natural pause. Never interrupt
   work in progress and never make the user answer before you continue.

2. **Check you have not already nudged in this conversation.** One per session. If you
   have, stop here.

3. **Check the ledger.** Run `list`. If a row describes this pattern and its status is
   adopted, dismissed or snoozed, say nothing and stop. The user has already decided.

4. **Verify the feature in the docs.** If you cannot confirm that it exists and fits,
   say nothing and stop. A wrong suggestion costs more trust than a missed one.

## The nudge

5. **Record it.** Call `add` with `-Source nudge`, reusing the fingerprint if an open
   row exists, then `set-docs` with the page you verified.

6. **Say it in one or two sentences** at the end of your reply: what you noticed, the
   feature that removes it, and the docs link. Then offer `/feature-coach:review` to
   set it up or dismiss it. For example:

   > You've walked me through that deploy check three times this session. A skill
   > would make it one command: <docs link>. `/feature-coach:review` to set it up or
   > dismiss it.

## Rules

- Suggest only what the current session showed. Do not bring up other ledger rows.
- If the user says no, call `set-status` with `dismissed` straight away.
- Do not set anything up from a nudge. Setup happens in `/feature-coach:review`.
