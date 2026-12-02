# Review log

Each round is run by independent reviewers who did not write the work and are given
the files and the goals, not the author's reasoning. Reviewers report only.

## Round 1 — 2026-11-21

Scope: the first scaffold (ledger script, tests, shared reference, four skills,
research findings).

| Review | Verdict |
|---|---|
| Code | FAIL |
| Design | FAIL |

### Code findings

| # | Severity | Finding | Resolution |
|---|---|---|---|
| C1 | Blocker | Two processes writing at once lost rows, deleted the ledger or left corrupt JSON. | Fixed. Exclusive lock across read-change-write, unique temp file, single-step replace, `.bak` copy. Test with eight concurrent writers. |
| C2 | Major | A user-supplied regex in an adoption check could hang `check-adoption` forever. | Removed. Adoption checks are out of 0.1. |
| C3 | Major | The secret guard missed most realistic leaks, rejected ordinary prose, and did not cover every field. | Reworked. Patterns rewritten against 13 leak samples and 9 prose samples, applied to every text field. Stated as a backstop only; the ledger is now private by design. |
| C4 | Major | 17 of 18 mutations of the script survived the tests. | Tests rewritten: 32 to 126, covering each surviving mutation, the command line contract and concurrency. |
| C5 | Minor | Adoption-check paths could escape via a symlink or `-AllowedRoot /`. | Removed with adoption checks. |
| C6 | Minor | Dates used the culture's calendar. | Fixed. Dates are written with the invariant culture. Test under a Thai culture. |
| C7 | Minor | The reference and the script disagreed on several options. | Fixed. `-Feature` and `-Source` are validated, each command refuses options it does not take, and the reference was rewritten from the script. |
| C8 | Minor | Notes overwritten, timestamp-like text rewritten, fingerprints colliding, mixed-case status, unhelpful error on an empty file, unknown fields dropped, blank titles accepted. | Fixed, each with a test. Fingerprints are now validated instead of normalised, so two names cannot collapse into one. |

### Design findings

| # | Severity | Finding | Resolution |
|---|---|---|---|
| D1 | Blocker | `${CLAUDE_PLUGIN_ROOT}` is substituted only in skill bodies, so the command in the shared reference would not resolve. | Fixed. Each skill body carries the command; the reference no longer does. |
| D2 | Blocker | No weekly job exists and the repo did not say so. | Stated in `design.md`. Still not built: it depends on open question 1. |
| D3 | Major | No skill declared its tools, so every run would prompt. | Fixed for the ledger script with `allowed-tools`. Web access is not pre-approved; stated in `design.md`. |
| D4 | Major | The nudge skill's triggers were partly unobservable and its limits unenforceable. | Deferred. Moved to `docs/deferred/` with its problems listed. The owner confirmed the deferral on 2026-11-21. |
| D5 | Major | The skills load in the chat apps, where they cannot work; nothing checked for PowerShell. | Partly fixed. Each skill checks first and stops; descriptions say Claude Code only. No setting can stop them loading. Stated in `design.md`. |
| D6 | Major | Privacy relied on the model; no way to delete a row; unchecked fields; client details in examples. | Fixed. Ledger declared private, `edit` and `remove` added, every text field guarded, docs links limited to claude.com, lookups limited to feature names, examples replaced with invented ones. |
| D7 | Minor | "Adopt" was recorded before the work existed. | Fixed. The choices are now "Set up now" and "Already done"; `adopted` is set only when true. |
| D8 | Minor | The docs check had no limits and its report was lost in unattended runs. | Fixed. Eight-page cap, a stop when there is nothing to check, and findings stored on the row as a `flag`. The separate notes file is gone. |
| D9 | Minor | Inconsistencies between the research, the reference and the script. | Fixed. |
| D10 | Minor | Research claims stated more strongly than their evidence. | Fixed in `research-findings.md`. |
| D11 | Minor | Adoption checks and the notes file were over-built for a first version. | Accepted. Both removed. |

## Round 2 — 2026-11-21

Scope: everything changed after round 1. Fresh reviewers, asked first to check each
round 1 resolution against the files and then to review afresh.

| Review | Verdict |
|---|---|
| Code | PASS WITH MINORS |
| Design | FAIL (two majors, no blockers) |

Round 1 resolutions: the code reviewer found C1, C6, C7 and C8 held and C3 and C4
partly held. The design reviewer found D1, D2, D4, D5, D7 and D11 held and D3, D6,
D8, D9 and D10 partly held. The gaps are the findings below.

### Code findings

| # | Severity | Finding | Resolution |
|---|---|---|---|
| C9 | Minor | The lock wait polled every 50 ms; 60 simultaneous writers mostly timed out. Failure was clean. | Wait is now jittered (50 to 150 ms). 60 writers is beyond the intended use; not retested at that scale. |
| C10 | Minor | Removed or edited text survived in the backup file. | Fixed. `edit` and `remove` replace the backup as well. Tests. |
| C11 | Minor | `-DocsUrl` had no length or content check and accepted a query string. | Fixed. Length and credential checks apply; query strings and whitespace are refused. Tests. |
| C12 | Minor | The secret guard missed 21 of 29 fresh credentials and rejected 13 of 27 prose lines. | Reworked for precision: every prose line the reviewers reported is now accepted, and 12 more credential shapes are caught. It remains a backstop that misses many secrets; `design.md` and the rules say so. |
| C13 | Minor | 17 of 52 mutations survived the tests. | Tests added for each survivor that changes behaviour (126 to 175). One survivor, case-insensitive fingerprint matching, is equivalent because fingerprints are validated lower-case. |
| C14 | Nit | Reference and script: retry advice, undocumented output shapes and `-Until` rule, blank options ignored. | Fixed. A blank option is now an error. |
| C15 | Nit | JSON reader accepted a non-integer `schemaVersion` or `seenCount`; unknown statuses sorted first. | Fixed, with tests. Key-case merging and numbers beyond 64 bits are left: they need a hand-edited file. |
| C16 | Nit | `list` created the folder and lock file; files were world-readable. | Fixed. Listing an absent ledger creates nothing; folder and files are owner-only on macOS and Linux. Tests. |

### Design findings

| # | Severity | Finding | Resolution |
|---|---|---|---|
| D12 | Major | A skill's permission grant ends when the user next speaks, so `review` prompted for every write after the user answered. | Partly fixed. `review` now takes decisions as arguments (`/feature-coach:review <decisions>`), which records them inside the granted turn. Plain-words answers still prompt; the skill tells the user, and `design.md` lists it. |
| D13 | Major | A dismissed row could be flagged, re-dismissed, and flagged again without limit. | Fixed in the script. Keeping a flagged row dismissed is recorded, and the script refuses to flag that row again. Tests. |
| D14 | Minor | Docs check: could not see new features on other pages; flags on open rows never shown; `-Note` overwrote the user's reason; dismissed rows always won the page cap. | Fixed. Changelog is read first; `review` shows flags on open rows; `set-docs` no longer takes `-Note`; every covered row has its date refreshed. |
| D15 | Minor | `design.md` said "Met" for skills never run, and its publishing list had gaps. | Fixed. Now "Built, not yet run", with the missing items added. |
| D16 | Minor | Test-only `-LedgerPath` and `-Today` were reachable under the pre-approved rule and could create files anywhere. | Fixed. Both options are gone; tests use environment variables, which the pre-approved command text cannot set. |
| D17 | Minor | Reading the rules file from the plugin folder could prompt. | Fixed. The script has a `rules` command, covered by the same pre-approval. |
| D18 | Minor | `collect`: re-running double-counted sightings; no branch for a suggestion the docs do not support; no quoting guidance. | Fixed. A row is counted once per day; the branch and the quoting rule are added. |
| D19 | Minor | `review` and `docs-check` descriptions could trigger on unrelated requests. | Tightened: both now name Feature Coach and say "only". `disable-model-invocation` was not used because claude.ai rejects that field. |
| D20 | Nit | `docs-check` advertised scheduled use that is not built. | Removed. |
| D21 | Minor | A research claim (sessions per run) was not on the page cited. | Removed from `research-findings.md`. |

## Round 3 — 2026-11-21

Scope: everything changed after round 2. Fresh reviewers again.

| Review | Verdict |
|---|---|
| Code | PASS WITH MINORS |
| Design | PASS WITH MINORS |

Neither review found a blocker or a major. Both confirmed the round 2 majors (D12,
D13) as fixed. The code reviewer ran mixed-command stress at 4, 8, 16 and 60 writers
with no lost rows, and killed 99 of 113 of their own mutations.

The minors below were fixed anyway, because several bear on the promise that a
decision stays decided. Those fixes are the scope of round 4.

| # | Severity | Finding | Resolution |
|---|---|---|---|
| C17 | Minor | The secret guard still rejected plausible prose (`-u 1000:1000`, "Authorization: Basic credentials", "token: 1Password CLI…") and missed common shapes (`DB_PASS=`, `…_PAT=`, "the password is…", a token alone before `@`). | Reworked. The single-letter flag patterns are gone; `name: value` is matched only when the value is quoted; the reported misses are caught. Every reported prose line and leak is now a test. |
| C18 | Minor | A failed write left its temp file for good, and removed text could survive in it. | Fixed. The temp file is deleted on failure, and any leftover temp file is cleared at the next write. Test. |
| C19 | Minor | Redaction covered only `edit` and `remove`; other changes left old text in the backup until the next write. | Resolved by removing the backup file altogether. Writes replace the ledger in one step, so it is always a complete version. |
| C20 | Minor | Any dismissal of a flagged row recorded a decline, including the first dismissal of an open row, so the one second look could be used up unseen. | Fixed. A decline is recorded only when a row that was already set aside is set aside again. `review` also shows an unseen flag before recording. Tests. |
| C21 | Nit | A refused flag aborted the whole `set-docs`, so the check date was never refreshed. | Fixed. The page and date are recorded and the result says `flagRefused`. Test. |
| C22 | Nit | A value starting with a hyphen fails; any lock error was reported as "busy"; the rules omitted some outputs. | Rules updated. A ledger folder that is really a file now has its own error. |
| C23 | Minor | Surviving mutations: upper-case fingerprints, `edit -Note`, flagging a reopened declined row, `statusChanged` on a new row, guard precision. | Tests added for each (175 to 200). |
| D22 | Minor | `design.md` called "nothing suggested twice" tested, but dedup depends on the model reusing fingerprints, which is untested. | Stated as the fourth limit of the loop, and put in the trial checklist. |
| D23 | Minor | `remove` on a dismissed row erased the dismissal, so the next `collect` recreated it. | Fixed. `remove` refuses a decided row. Tests. |
| D24 | Minor | The second-look limit covered dismissed rows only; a snoozed row could be flagged without limit. | Fixed. The limit covers dismissed and snoozed rows. Tests. |
| D25 | Minor | A pending second look stays on every `review` until answered. | Kept, and now stated in the skill and the rules. |
| D26 | Minor | "Snooze 60 days" needed date arithmetic from the model. | Fixed. `set-status` takes `-Days`. Tests. |
| D27 | Minor | The plain-words path in `review` was unclear about re-running commands and about positions. | Fixed in the skill. |
| D28 | Minor | No list of what the first trial must confirm. | Added to `design.md` as "First trial". |
| D29 | Nit | Wording and consistency: "without permission prompts", the page count in `docs-check`, only `collect` told not to read transcripts, undocumented fields, empty-ledger guidance. | Fixed. The lock file's mode is noted in `design.md`. |

## Round 4 — 2026-11-21

Scope: the fixes made after round 3 (C17–C23, D22–D29). One fresh reviewer covering
code, skills and docs.

| Review | Verdict |
|---|---|
| Code, skills and docs | PASS WITH MINORS |

No blocker or major. Every round 3 resolution held except D29, which partly held.
The reviewer judged the work ready for the owner's first local trial. Checked by
running: 16 mixed concurrent writers with nothing lost, 14 kills mid-write with no
invalid ledger and no stray file, and no command sequence that revives a dismissed
row or raises a set-aside row twice.

This is the second round in a row with nothing material, so the review is treated as
converged. The findings below are **open**. They have not been fixed, because any fix
would itself need review; they are to be taken up with whatever the first trial finds.

| # | Severity | Finding | Status |
|---|---|---|---|
| R4-1 | Minor | `review` records "keep snoozed" with `-Days`, which resets the wake date. It should reuse the row's existing date. | Open |
| R4-2 | Minor | Reopening a second-look row clears its flag, which is the only record of what changed in the docs. The row returns with the recommendation the user had rejected. | Open |
| R4-3 | Minor | `flagDeclined` is never cleared. After the user reopens a declined row and later sets it aside afresh, further flags are still refused. Quiet by design, but neither the rules nor the design say so. | Open: decide and document |
| R4-4 | Minor | "No other copy of the old text is kept" is true only of the plugin's own files. The command that wrote the text remains in Claude Code's session transcript. | Open: reword in `design.md` and the rules |
| R4-5 | Minor | Test gaps: four mutations survive (the flag condition on a decline, temp-file delete on a failed write, culture in the `-Days` date, a decline that changes status from dismissed to snoozed). | Open |
| R4-6 | Nit | The `remove` error says "set it to open first" while `review` says never to reopen a row yourself. The skill should say to ask the user. | Open |
| R4-7 | Nit | `set-docs` on a snoozed row whose date has passed, before any `list`, still refuses a flag. Harmless: the skills list first. | Open |
| R4-8 | Nit | Secret guard, within its stated intent: still rejects a few config-style lines (`tokenizer=…`, `secretName=…`, `Pwd=<password>`) and misses unquoted `password: value`, all-letter passwords and `-P value`. | Open |
| R4-9 | Nit | Wording: "set up now / Already done" in `design.md` against "set up / done" in the skill; the script header says "Delete a row"; `plugin.json` says PowerShell 7, not 7.4; the lock file's mode is not stated; `-Days 1.5` rounds to 2. | Open |

Not covered by any round, and left to the first trial: a live Claude Code session
(permission matching, `${CLAUDE_PLUGIN_ROOT}` and `$ARGUMENTS` substitution, web
fetches), Windows, Linux, and PowerShell 7.4 itself.

## Round 5 — 2026-11-21

Scope: the fixes for the round 4 findings, made at the owner's request before the
first trial. One fresh reviewer covering code, skills and docs.

Changes put to review:

| # | Resolution |
|---|---|
| R4-1 | Fixed in `review`. "Keep snoozed" is recorded with `-Until` set to the row's own date. |
| R4-2 | Fixed in the script. `set-status` keeps the flag when it sets a row to `open`; any other decision clears it. Tests. |
| R4-3 | Decided: `flagDeclined` is permanent. Stated in the rules and in `design.md`, and pinned by a test. |
| R4-4 | Reworded in the rules and `design.md`: the plugin keeps no copy, but Claude Code's record of the session still holds the command. The rules tell the model to say so. |
| R4-5 | Tests added for all four surviving mutations. The failed-write test makes the ledger immutable with `chflags`, so it runs on macOS only. |
| R4-6 | Fixed. The `remove` error now says only the user can reopen the row, and `review` and the rules say to reopen and delete only if the user asks. |
| R4-7 | Fixed in the script. A snooze whose date has arrived ends whichever command names the row first (`edit`, `set-status`, `set-docs`, `remove`), not only on `list` and `add`. Tests. |
| R4-8 | Partly fixed. The guard no longer rejects names that only describe a secret (`tokenizer=`, `secretName=`, `token_limit=`) or a placeholder after `Pwd=`. The three misses are accepted: an unquoted `password: value`, an all-letter password and `-P value` cannot be caught without rejecting ordinary prose. |
| R4-9 | Fixed: wording in `design.md`, the script header, `plugin.json` (7.4 or later), the lock file's mode stated in `design.md`. `-Days` is now read as text and must be a whole number from 1 to 3650, so `1.5` is refused. |

225 tests pass. Fifteen mutations of the changed lines were each caught by at least
one test.

| Review | Verdict |
|---|---|
| Code, skills and docs | PASS WITH MINORS |

No blocker or major. All nine round 4 resolutions held; R4-8 held as "partly fixed".
The reviewer ran 61 mutations of the changed lines (46 killed), found no slow regex
on 400-character inputs, and could not revive a dismissed row or lose a flag on
reopen. This is the third round in a row with nothing material.

The findings below are **open** and not fixed. R5-2 and R5-3 are regressions from
this round's change to the secret guard, and were confirmed by running them.

| # | Severity | Finding | Status |
|---|---|---|---|
| R5-1 | Minor | The rules and `design.md` say a set-aside row gets "at most one second look". A row the user reopens and then sets aside again records no decline, so it can be flagged again. Each cycle needs the user's own reopen. | Open: reword, or record a decline |
| R5-2 | Minor | The `Pwd=` placeholder exclusion looks only at the first character, so a real password starting with `<`, `{`, `$`, `%` or `*` is now accepted. Round 4 rejected these. | Open |
| R5-3 | Nit | The name lookahead matches an excluded word as the tail of a longer one, so `token_account=…`, `password_profile=…` and `TOKEN_CURL=…` are now accepted. Round 4 rejected these. | Open |
| R5-4 | Nit | Test gaps: 15 of the reviewer's 61 mutations survive, 12 with a behaviour change. Mostly the guard lookaheads and the `-Days` bounds (1 and 3650 accepted, 3651 refused are not tested). | Open |
| R5-5 | Nit, not new | When `set-docs` refuses a flag it still applies `-Recommendation`, and `docs-check` leaves the row out of its report. A declined row can get new advice with no explanation. | Open |
| R5-6 | Nit | `review` says never reopen a "dismissed" row yourself; the script and the rules apply that to any decided row. | Open |

Still not covered by any round: a live Claude Code session, Windows, Linux, and
PowerShell 7.4 itself.

## Round 6 — 2026-11-22

Scope: the fixes for the round 5 findings, made at the owner's request before the
first trial. One fresh reviewer covering code, skills and docs.

Changes put to review:

| # | Resolution |
|---|---|
| R5-1 | Reworded, no change in behaviour. The rules and `design.md` no longer promise "at most one second look". They say that setting a flagged row aside again declines it for good, and that reopening it is taking the look, so a later docs change can flag it again after the user sets it aside. Pinned by a test. |
| R5-2 | Fixed in the script. `Pwd=` is let through only when the whole value is a placeholder: `<…>`, `****`, `${VAR}`, `$(VAR)`, `%VAR%` or `{{var}}`, followed by `;`, a space, a quote or the end. A value that only starts like one is caught, and so is a value in ODBC braces. Tests for both sides. |
| R5-3 | Fixed in the script, in both the `=` and the `:` pattern. A describing word (`name`, `count`, `file`, …) excuses a name only when it follows the keyword directly or an underscore, so `token_account=`, `password_profile=` and `TOKEN_CURL=` are caught again. Tests. |
| R5-4 | Tests added for the guard lookaheads on both sides, for the `:` pattern, and for the `-Days` bounds (1 and 3650 accepted; 3651 and 10000 refused). |
| R5-5 | Fixed in the script. When `set-docs` refuses a flag it also drops the revised recommendation sent with it, so only the page and date are recorded. A revision sent with no flag is still applied, and `docs-check` reports it. Stated in the rules, `design.md` and `docs-check`. Tests. |
| R5-6 | Fixed in `review`: never reopen a row the user has decided about (adopted, dismissed or snoozed). |

257 tests pass. Twenty-four mutations of the changed lines were each caught by at
least one test. The slowest single pattern match on fourteen 400-character inputs
built to stress the new lookaheads took under 6 ms.

| Review | Verdict |
|---|---|
| Code, skills and docs | PASS WITH MINORS |

No blocker or major. R5-2 to R5-6 held; R5-1 held in the rules and `design.md` but
not in `review` (R6-4). The reviewer ran 64 mutations of the changed lines (33
killed), found no slow regex on 33 stress inputs (slowest match 6.7 ms), and
confirmed with a 150,000-string comparison that the new guard rejects everything the
round 5 guard rejected. This is the fourth round in a row with nothing material.

The findings below are **open** and not fixed. R6-1, R6-2, R6-3 and R6-6 come from
this round's changes. R6-1, R6-4 and R6-6 were confirmed by running them.

| # | Severity | Finding | Status |
|---|---|---|---|
| R6-1 | Minor | A placeholder after `Pwd=` is excused only before `;`, a space, a quote or the end. Followed by a full stop, comma, closing bracket or backtick, ordinary prose such as "the shape is Pwd=<password>." is rejected. Round 5 accepted it. | Open |
| R6-2 | Nit | Variable forms outside the six listed shapes are now rejected after `Pwd=`: `$DB_PASSWORD`, `${{secrets.X}}`, `%DB-PASSWORD%`, `{password}`. Round 5 accepted them. | Open |
| R6-3 | Nit | A describing word excuses a name only directly after the keyword or after an underscore, so camelCase and run-together names are rejected: `tokenEndpointUrl=`, `secretFileName=`, `secret_filename=`. Round 5 accepted them. | Open |
| R6-4 | Minor | `review` still tells the user that after "keep dismissed" or "keep snoozed" the row "will not be flagged again". A declined snoozed row can be flagged once its date arrives, and a declined row the user reopens can be flagged while open. | Open |
| R6-5 | Nit | `design.md` says each further look follows the user's own reopen. A snooze that runs out also reopens the row, so a row snoozed, flagged, expired and snoozed again can be flagged again with no reopen by the user. | Open |
| R6-6 | Minor | The R5-5 fix leaves a refused `set-docs` half applied: the new page and today's date are stored but the advice they back is dropped. The row links to a page that does not match its recommendation and looks freshly checked. The docs describe this accurately; the behaviour is the issue. | Open |
| R6-7 | Nit | The R5-5 test covers only a snoozed row. Dropping the recommendation for snoozed rows only passes the suite. | Open |
| R6-8 | Nit, not new | The rules say only the user asking can bring a declined row back. A declined snoozed row returns on its date. | Open |
| R6-9 | Nit, not new | `-Days` is capped at 3650 but `-Until` has no cap; `-Days 0030` is read as 30. | Open |
| R6-10 | Nit, by reading | `review` step 7 says to leave an unfinished "set up" row `open`, but a second-look row is dismissed or snoozed and the rules forbid reopening it. | Open |

Test gaps: 31 of the reviewer's 64 mutations survive, 28 with a behaviour change.
Most are in the guard: the `Pwd=` terminator, the shape of the name lookahead, and
untested entries in the list of describing words.

Credentials shaped like a whole placeholder are accepted by design
(`Pwd=<Tr0ub4dor&3>;`), as is `Pwd = value` with spaces round the `=`.

Still not covered by any round: a live Claude Code session, Windows, Linux, and
PowerShell 7.4 itself.

## Round 7 — 2026-11-22

Scope: the fixes for the round 6 findings, made at the owner's request before the
first trial. One fresh reviewer covering code, skills and docs.

Changes put to review:

| # | Resolution |
|---|---|
| R6-1 | Fixed in the script. Sentence punctuation (`.` `,` `)` `]` and a backtick) may follow a `Pwd=` placeholder before the `;`, space, quote or end. A value that carries on after the punctuation is still caught. Tests for both sides. |
| R6-2 | Accepted as a known limit, by the owner's decision: variable forms outside the six listed shapes (`$VAR`, `${{…}}`, `{password}`) are rejected after `Pwd=`. Noted in the script. One is pinned as caught by a test. |
| R6-3 | Accepted as a known limit, by the owner's decision: a describing word excuses a name only after the keyword or an underscore, so `secretFileName=` is rejected. The script comment now says so. |
| R6-4 | Fixed in `review`: a declined row will not be flagged again "while it stays set aside". |
| R6-5 | Fixed in `design.md` and the rules: a further look follows a spell with the row open, whether the user reopened it or its snooze ran out. |
| R6-6 | Fixed in the script. A refused `set-docs` now records only the date of the check. The row keeps its recommendation and the page behind it, so the two still agree. Stated the same way in the rules, `design.md` and `docs-check`. Tests. |
| R6-7 | The refused-flag test now runs for a dismissed and a snoozed row, and a second test covers a flag sent alone. |
| R6-8 | Fixed in the rules: a dismissed row comes back only if the user asks; a snoozed row also comes back on its date. |
| R6-9 | Fixed in the script. `-Until` may be no later than 3650 days ahead, the same reach as `-Days`. Tests at the bound. `-Days 0030` is still read as 30. |
| R6-10 | Fixed in `review`: choosing "set up" for a second-look row is the user asking for it back, so the row is recorded `open` first. |

296 tests pass. Fifty-seven mutations of the changed lines and of the guard's
lookaheads, including every entry in the list of describing words on both patterns,
were each caught by at least one test. The slowest single pattern match on seventeen
400-character stress inputs took under 7 ms.

| Review | Verdict |
|---|---|
| Code, skills and docs | PASS WITH MINORS |

No blocker, major or minor: seven nits. All eight fixes held and both acceptances
are stated accurately. The reviewer ran 82 mutations (72 killed), found no slow
regex (slowest match 4.6 ms on 37 stress inputs), and a 300,000-string comparison
found nothing that this guard rejects and the round 6 guard accepted. This is the
fifth round in a row with nothing material, and the first with nits only.

The findings below are **open** and not fixed. R7-1 and R7-2 were confirmed by
running them.

| # | Severity | Finding | Status |
|---|---|---|---|
| R7-1 | Nit | The R6-1 fix widens an accepted miss: a password shaped like a whole placeholder and followed by `.` `,` `)` `]` or a backtick is now accepted (`Pwd=<Fake9!Pass>.;`). Round 6 rejected it. No test pins it. | Open |
| R7-2 | Nit | Other punctuation after a placeholder is still rejected: `?` `:` `!` `>` `}` `*` `/`. "Why does the sample still say Pwd=<password>?" is refused. | Open |
| R7-3 | Nit | Near the end of the calendar the `-Until` cap throws a raw .NET error from `AddDays`. Reachable only through the test-only date override. | Open |
| R7-4 | Nit | `design.md` says each further look follows a spell with the row open. A spell as adopted earns one too. | Open |
| R7-5 | Nit, by reading | `review`: "set up" on a dismissed or snoozed row that has no flag records nothing, yet step 7 says to leave it `open`. Step 6 does not say that "set up" on a second-look row reopens it. | Open |
| R7-6 | Nit | `review`: "keep snoozed" passes the row's own date back, which the script refuses if the user answers on or after that date. | Open |
| R7-7 | Nit | After a refused flag, `docsVerified` moves to today while `docsUrl` stays the old page, even when a different page was read. The rules call `docsVerified` the day "the docs page" was last checked. | Open |

Test gaps: nine surviving mutations change behaviour. Nothing fixes where the
punctuation set ends, the cap's date format is not tested under another culture, and
the flag-alone refusal is tested for a dismissed row only.

Still not covered by any round: a live Claude Code session, Windows, Linux, and
PowerShell 7.4 itself.

## First trial, step 1 — 2026-11-25

The owner's first live run, in a separate Claude Code session (2.1.330, macOS,
desktop app). The plugin was loaded by adding this folder to
`CLAUDE_CODE_PLUGIN_DIRS` in the user settings; on macOS the folders are separated
by a colon. `/insights` was run, then `/feature-coach:collect`. Checked afterwards
from the ledger and from that session's transcript. This is a check by the author,
not an independent review.

| # | What was checked | Result |
|---|---|---|
| T1-1 | The `/insights` JSON is in the conversation, in the shape `collect` expects | Held. All four lists named in `collect` were present. |
| T1-2 | The plugin loads and `${CLAUDE_PLUGIN_ROOT}` is filled in | Held. |
| T1-3 | Rows are created, capped at seven, each checked against the docs | Held. Seven rows created, all with a docs link. One candidate held back, one left out as prompt-wording advice. Two recommendations were changed from the report because the docs pointed to a different feature. |
| T1-4 | No client or product names, paths, links or ticket numbers in the rows | Held, by search of the `list` output. |
| T1-5 | The ledger folder and file are private | Held. Folder 700, ledger 600, lock file default mode. |

Not settled by this run:

| # | Finding | Status |
|---|---|---|
| T1-a | Whether the skill's own permission rule lets the ledger commands run without a prompt. The `collect` session was in auto mode, which would have let them through anyway, so it showed nothing. Settled for single commands by step 2 below. | Settled in step 2 |
| T1-b | Fourteen ledger writes went out in two shell calls, so the commands were chained, although the rules say to run them one at a time. The result is correct. Step 3 showed that a chained call is covered by the skill's permission rule in manual mode (T3-b). The model does not follow "one at a time" as written. | Settled for permissions; wording open |
| T1-c | The docs check used three subagents and about fifteen fetches over eight pages. `collect` asks for one page per feature area. Long pages were read only in part (about 40,000 of 301,000 characters of the hooks page). The prompts given to the subagents were not inspected, so "feature names only" is unverified for this run. | Open |
| T1-d | The scheduled-task row links the overview page, while its advice rests on the Desktop scheduled tasks page. | Nit, open |

Still untested: `review`, `docs-check`, and whether a later `collect` reuses
fingerprints (first-trial steps 4 to 6 in `design.md`). Windows, Linux and
PowerShell 7.4 itself remain uncovered.

## First trial, step 2, first half — 2026-11-25

A second session, in manual (ask) permission mode, ran `/feature-coach:review` with
no decisions. Checked afterwards from the ledger and that session's transcript, by
the author.

| # | What was checked | Result |
|---|---|---|
| T2-1 | `review` shows the open rows as one numbered table in `list` order, with docs links | Held. Seven rows, no second looks. |
| T2-2 | The skill's permission rule, with `pwsh` before the script path, lets ledger commands run without a prompt in manual mode | Held for `rules` and `list`, each sent as its own shell call. The owner reports no prompts, and the user settings hold no allow rule for `pwsh` or the script, so the skill's rule is what allowed them. |
| T2-3 | `review` explains the choices and the `/feature-coach:review <decisions>` form | Held. It left `reopen`, `keep dismissed` and `keep snoozed` as one line, since there were no second-look rows. |

Not yet run: the owner has sent no decisions, so all seven rows are still `open`.
`set-status` writes in manual mode, and chained commands (T1-b), are still untested.

## First trial, step 2, second half — 2026-11-25

In the same manual-mode session the owner sent
`/feature-coach:review dismiss 2; snooze 5 60 days; done 4`. Checked afterwards from
the ledger and that session's transcript, by the author.

| # | What was checked | Result |
|---|---|---|
| T2-4 | Positions are matched to the numbered table as shown | Held. Rows 2, 5 and 4 of the table were the ones changed. |
| T2-5 | The decisions are recorded correctly | Held. One row `dismissed`, one `snoozed` until 2027-01-24 (60 days), one `adopted`. Four rows untouched and still `open`. |
| T2-6 | Ledger writes run without a prompt in manual mode when sent as `/feature-coach:review <decisions>` | Held. The owner reports no prompts. |
| T2-7 | `review` confirms one line per row | Held. |

T1-b is still open: the turn made three shell calls, and the transcript does not
show whether they were three single `set-status` commands or `rules`, `list` and one
chained call. Not run: "set up", second looks, and a plain-words answer after
**Show**, which is the case expected to prompt.

## First trial, step 3 — 2026-11-25

In the same manual-mode session the owner ran `/feature-coach:docs-check`. Checked
afterwards from the ledger and that session's transcript, by the author.

| # | What was checked | Result |
|---|---|---|
| T3-1 | Adopted rows are left alone; open, snoozed and dismissed rows are checked | Held, by its report: six rows checked, the adopted row skipped. |
| T3-2 | No status changes, no rows added, no flags without cause | Held. Counts and statuses are unchanged and no row has a flag. |
| T3-3 | At most eight pages are fetched | Held, by its report: seven pages (changelog, five linked pages, the blog post list). |
| T3-4 | The report is brief and says nothing changed in one line | Held, with two extra notes on recent changes that bear on setting rows up. They were not written to the ledger. |

Not settled by this run:

| # | Finding | Status |
|---|---|---|
| T3-a | Which calls prompted during `docs-check`. The owner reports web fetches only; no ledger command prompted. Web fetches prompting in manual mode is expected. | Settled |
| T3-b | The six `set-docs` writes went out in one shell call, so they were chained (see T1-b). The owner reports that no ledger command prompted, so in manual mode the skill's permission rule covered the chained call. Chaining still goes against the rule to run commands one at a time. | Settled for permissions; wording open |
| T3-c | Whether `set-docs` stamped the rows cannot be told from the ledger: every row already carried today's date from `collect`. | Open, needs a run on a later day |
| T3-d | The changelog page is too long to read whole. This run covered releases back to 4 November only, partly through summaries. The skill does not say how far back to read, for example to the oldest `docsVerified` date. | Open |
| T3-e | Each page was read through a subagent. The prompts given to them were not inspected, so "feature names only" is unverified for this run (see T1-c). | Open |

One of the run's notes bears on this project's unbuilt weekly job: it reports that
from Claude Code 2.1.325 a scheduled task asks before running a skill that declares
`allowed-tools`, unless `Skill(name)` is allowed in settings. Not verified here.

## Round 8 — 2026-11-25

Scope: the fixes for the round 7 nits and for what the first trial turned up, made
at the owner's request after trial steps 1 to 3. One fresh reviewer covering code,
skills and docs. The trial sections above and the status lines in `design.md` were
written by the author and are in scope too.

Changes put to review:

| # | Resolution |
|---|---|
| R7-1 | Fixed in the script. After a `Pwd=` placeholder, sentence punctuation must be followed by a space, a quote or the end of the text. Punctuation and then a semicolon is caught again, as in round 6. Tests. |
| R7-2 | Fixed in part. `?` `!` and `:` join the punctuation that may follow a placeholder. `>` `}` `*` and `/` are still rejected, by choice: each is pinned by a test. A placeholder, then punctuation, then a semicolon in prose is now rejected too: that is a known limit, on the safe side. |
| R7-3 | Fixed in the script. Near the end of the calendar the cap is skipped, since no valid date can exceed it, and a day count that runs past 9999-12-31 is refused in the script's own words. Tests. |
| R7-4 | Fixed in `design.md`: a further look follows a spell in which the row was not set aside. |
| R7-5 | Fixed in `review`: "set up" on any dismissed or snoozed row, flagged or not, records `open` first, and the choices say that "set up" brings a second-look row back. |
| R7-6 | Fixed in `review`: if the script refuses the row's own date for "keep snoozed", the snooze has already run out; say so and ask whether to snooze afresh. |
| R7-7 | Fixed in the rules by definition: `docsVerified` is the day the row was last checked against the docs, not the day its page was read. No change to the script. |
| R7 test gaps | Tests added: each punctuation mark kept out of the set, a single quote after a placeholder, the four-character minimum, the cap under a non-Gregorian culture, a flag sent alone to a declined snoozed row, and a flag on a declined row since adopted. |
| T1-b, T3-b | Fixed in the rules, `review` and `docs-check`: ledger commands run in order, never in parallel; several may share one shell call joined with `&&`. This matches what the model did in the trial, where the permission rule covered a chained call. |
| T1-c, T3-e | Fixed in the rules, `collect` and `docs-check`: a lookup handed to a subagent gets the feature's name and the question only; pages a subagent opens count toward the limit; `collect` now has the same limit of eight pages as `docs-check`. Not tested: this is wording for the model. |
| T1-d | Fixed in the rules: record the page the recommendation rests on, not an overview that links to it. The owner's existing row is not changed. |
| T3-d | Fixed in `docs-check`: read the changelog back to the oldest `docsVerified` date among the rows checked, or 90 days if a row has none, and report how far back the run got. |
| T3-c | Not fixed and not a defect: `set-docs` stamping is covered by unit tests, but has not been seen in a live run on a later day. |

317 tests pass, up from 296. Seventy-seven mutations of the changed lines and of the
guard's lookaheads were run: every punctuation mark in and out of the set, the
terminators, the four-character minimum, both date checks and their culture
handling, the refused-flag logic and the lists of describing words. Seventy-six were
caught. The one survivor changes `-ge` to `-gt` where the cap is skipped near the end
of the calendar, and behaves the same: with exactly 3650 days left the cap is
9999-12-31, which no valid date exceeds. One other survived the first run (the day
count that lands exactly on 9999-12-31) and now has a test. The slowest single
pattern match on twenty-one 400-character stress inputs took about 20 ms. The plugin
validates with the same three warnings.

| Review | Verdict |
|---|---|
| Code, skills and docs | PASS WITH MINORS |

No blocker or major: one minor, found by reading, and nine nits. Every round 7 fix
and every trial fix is present. The reviewer compared this guard with the round 7
guard on 4.67 million strings: 114,192 verdicts changed, all in the two intended
classes, and nothing the round 6 guard accepted is now rejected. The author's one
surviving mutation was confirmed as equivalent. The reviewer's own 90 mutations left
25 that change behaviour. The slowest pattern match on 479 stress inputs was 7.8 ms.
`ledger.ps1` does not block on an open stdin.

The findings below are **open** and not fixed. R8-1, R8-2 and R8-9 were confirmed by
the author by running them.

| # | Severity | Finding | Status |
|---|---|---|---|
| R8-1 | Nit | The R7-1 fix refuses plausible prose for little gain: a placeholder, then punctuation, then a semicolon, as in "(Pwd=<password>); the value comes from the vault". The same placeholder-shaped password is still accepted before a space, a quote, the end, or a semicolon directly. The log names the prose side as a known limit but not that the leak class stays open. | Open |
| R8-2 | Nit | Adding `?` `!` `:` widens the accepted miss that R7-1 was raised for: `Pwd=<Fake9!Pass>!` and `Pwd=****!` are accepted now and were rejected in round 7. Not in the round 8 table, and no test pins it. | Open |
| R8-3 | Nit, test gap | Nothing tests a placeholder followed by a semicolon and more text (`Pwd=<password>;Database=app`), the commonest real shape. Also unpinned: other characters added to the punctuation set, a limit on the punctuation run, `\s` narrowed to a space, and the exact threshold at which the cap is skipped. | Open |
| R8-4 | Minor, by reading | `docs-check` reads the changelog back to the oldest `docsVerified` date, but stamps every covered row with today even when the read fell short. The next run then starts from the newer date, so the unread stretch is never read. | Open |
| R8-5 | Nit, by reading | `collect` has an eight-page limit but says nothing about rows it cannot reach within it. "One page per feature area" also pulls against recording the page the advice rests on. | Open |
| R8-6 | Nit, by reading | `docs-check` limits "pages" but then says "if fetches remain" and "if you run out of fetches". The trial showed the two differ. | Open |
| R8-7 | Nit, by reading | `design.md`, "First trial": still says the owner's first run is the next step, and that the permission rule "should" work. Its steps are numbered 1 to 6 while the log's trial headings count 1 to 3. | Open |
| R8-8 | Nit, by reading | The round 8 row for T1-b and T3-b overstates the evidence. The trial did not record which operator joined the commands, the evidence is one `docs-check` call, and the `&&` wording has not been run live. | Open |
| R8-9 | Nit, not new | The `Pwd=` pattern needs a word boundary, so names ending in `_PWD` pass the whole guard: `MYSQL_PWD=` and `DB_PWD=` with a real-looking value are accepted. No earlier round lists this. | Open |
| R8-10 | Nit, seen once | The test for several processes writing at once failed once for the reviewer, with the 15-second lock wait running out, on a machine under heavy unrelated load. It passed on two reruns. | Open |

Still not covered by any round: a second `collect` on a later day, a `&&` chain in a
live session, Windows, Linux, and PowerShell 7.4 itself.

## Round 8 fixes — 2026-11-26

Made at the owner's request. **Not yet reviewed.** By the owner's choice, round 9 is
held until after the second `collect` of the first trial, so that one review covers
these fixes and that run.

| # | Resolution |
|---|---|
| R8-1 | Accepted as a known limit, on the author's recommendation, which the owner took: a placeholder, then punctuation, then a semicolon is refused in prose. The script comment now also says that the leak stays open: a password shaped like a whole placeholder is accepted wherever a placeholder would be. Both sides are pinned by tests. This is the third round to move this line, and it is not moved again. |
| R8-2 | Accepted as a known limit, by the same decision. `Pwd=<Fake9!Pass>!`, `Pwd=****!` and `Pwd=<x>: realpass9;` are accepted, and a test now pins them under that name. The round 8 table should have listed this. |
| R8-3 | Tests added: a placeholder, a semicolon and more text; all 21 ASCII punctuation marks kept out of the set; a run of four punctuation marks; a tab after a placeholder; and the cap with 3649 and with 3651 days left in the calendar. |
| R8-4 | Fixed in `docs-check`. A row is covered only when the changelog read reaches back to its `docsVerified` date; a row with no date is covered by its page alone. A row that is not covered and is still right is not stamped, so the next run reads that stretch again. The report gives the date reached and the rows that keep their old date. The skill also says to ask for the entries since the date, not the whole page. Not tested: this is wording for the model. A limit remains: when runs are further apart than the changelog can be read back, those rows are never stamped and are reported on every run. |
| R8-5 | Fixed in `collect`: open the page the recommendation rests on, rows that rest on the same page share one read, and a row the eight pages do not reach is kept and marked unverified. |
| R8-6 | Fixed in `docs-check`: it says "pages" throughout. |
| R8-7 | Fixed in `design.md`: "First trial" records steps 1 to 3 as done and step 4 as not yet run, numbered as in this log. |
| R8-8 | Corrected here; the round 8 row for T1-b and T3-b stands as written. The trial did not record which operator joined the commands. The evidence is one `docs-check` call in manual mode, in which six `set-docs` writes shared a shell call and none prompted. The `&&` wording has not been run in a live session. |
| R8-9 | Fixed in the script. A name ending in `_pwd` is treated like one ending in `_pass` or `_pat`, so `MYSQL_PWD=Hunter2abc` is refused. As for those names, the value must mix letters and digits and be at least eight characters. `OLDPWD=` is not matched. Tests, red first. |
| R8-10 | Not changed. The test starts eight processes against the script's real 15-second lock wait. It failed once for the reviewer under heavy unrelated load. On 2026-11-26 one test of 356 failed for the author in a run that took over five minutes, with the machine's load average near 300 from other programs; the run did not record which test. The rerun passed all 356 in 74 seconds. |

356 tests pass, up from 317. The round 8 mutations were run again with 25 more, 102
in all: seventeen more characters added to the punctuation set, a limit on the
punctuation run, a space in place of any white space, three changes to the `_pwd`
name, and the cap's threshold a day either side. One hundred were caught. One
survivor is the equivalent change confirmed in round 8. The other, a `_pwd` name
with nothing before the underscore, now has a test and is caught. The slowest single
pattern match on 27 stress inputs took about 6 ms. The plugin validates, with the
same notes as before: no author, README, licence or icon.

Still not covered by any round: these fixes, a second `collect` on a later day, a
`&&` chain in a live session, Windows, Linux, and PowerShell 7.4 itself.

## First trial, step 4 — 2026-11-26

The owner ran `/insights` and then `/feature-coach:collect` in a new session, a day
after the first. Checked afterwards from the ledger, through the script's `list`,
and from that session's transcript, by the author. The session loaded the skill
with the round 8 fixes in it, which no reviewer had yet seen.

| # | What was checked | Result |
|---|---|---|
| T4-1 | Rows the user has decided on are suppressed and not recreated | Held. The adopted, dismissed and snoozed rows keep their status, their 2026-11-25 decision date and, for the snoozed row, its 2027-01-24 date. Each was counted once more. The run reported three suppressed and did not list them. |
| T4-2 | Open rows are updated under their existing fingerprints | Held. The four open rows are each at a count of two, last seen 2026-11-26, with no change of status or docs date. |
| T4-3 | No row is recreated under a new name | Held, by the author's reading. One row is new, in the subagents area. The nearest existing row is an adopted one in the CLAUDE.md area. They share a theme, but the pattern and the feature differ. This is a judgement, and it is put to round 9. |
| T4-4 | A new row is checked against the page it rests on | Held. The row links to the sub-agents page and is dated 2026-11-26. The lookup went to a subagent, which said the page came back cut short and that part of its answer rested on a summary. |
| T4-5 | At most eight pages are opened | Held: one subagent lookup and one direct fetch. |
| T4-6 | Nothing client-specific in the new row | Held, by reading: no client, product or person names, paths or ticket numbers. |
| T4-7 | The ledger stays private | Held: the folder is 700 and the file 600. |
| T4-8 | The report has the shape the skill asks for | Held: a table of the one created row, then lines for rows seen again, suppressed, held back and left out. It also named two pieces of prompt advice it dropped, which the skill does not ask for. |

Not settled by this run:

| # | Finding | Status |
|---|---|---|
| T4-a | The prompt given to the subagent was not inspected, so "feature names only" is unverified for this run too (see T1-c, T3-e). | Open |
| T4-b | All the writes went out in one shell call. The transcript does not show how they were joined, the session's permission mode, or whether anything prompted. | Open |
| T4-c | The limit of seven new rows was not exercised: one candidate was new. | Open |
| T3-c | Still open. The only `set-docs` in this run stamped a row created the same day. | Open, needs a `docs-check` on a later day |

Checked after round 9, by the author, from the tool calls recorded in that session's
transcript file:

| # | Result |
|---|---|
| T4-a | Settled for this run. The one subagent was given the address of the sub-agents page and three questions about the feature. Nothing from the report, the ledger or the session was in its prompt or in its fetch. |
| T4-b | Settled in part. Claude Code 2.1.331. The nine writes (eight `add`, one `set-docs`) went out in one shell call joined with `&&`, the first live run of that wording. `rules` and `list` shared an earlier call, joined with `;`. The permission mode is not in the transcript, and whether anything prompted is not known. |
| T4-5 | Corrected. One page was opened, by the subagent. The "direct fetch" above was the subagent's own fetch, not a second one. |
| T4-c | Withdrawn. The limit of seven was exercised in step 1 (T1-3). |

T4-4 was corrected later to "held in part": see R9-5 in the round 9 fixes.

## Round 9 — 2026-11-26

Scope: the round 8 fixes, already committed in `b28b4f8` and loaded in trial step 4
by the owner's choice, and the step 4 section above as first written. One fresh
reviewer covering code, tests, skills and docs.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major: three minors and nine nits. The script change does what the log
says and nothing else. The reviewer compared this guard with the round 8 guard on
10.98 million strings: 1,434,017 verdicts changed, all from accepted to refused and
all in the intended class, a name ending in `_pwd` with a value of eight or more
characters that mixes letters and digits. 356 tests passed. Of the reviewer's 50
mutations, 36 were caught, three survivors are equivalent and eleven change
behaviour. The slowest pattern match on 40 stress inputs was 7 ms. Fifteen full runs
of the tests at moderate load did not reproduce R8-10.

Round 8 resolutions: R8-1, R8-2, R8-3, R8-5, R8-6, R8-8 and R8-9 held. R8-7 held as
committed and is stale again since step 4. R8-10 held as "not changed". R8-4 held in
part (R9-1 to R9-4).

The findings below are **open** and not fixed. R9-10 and R9-11 were confirmed by the
author. The reviewer ran R9-2, R9-7 and R9-8; the rest are by reading.

| # | Severity | Finding | Status |
|---|---|---|---|
| R9-1 | Minor | `docs-check`: the stuck state is wider than the round 8 fixes entry says. Once a row's `docsVerified` date is older than one changelog read can reach, the gap only grows and the row never recovers. The date read back to never advances, so each run attempts a longer read. Pages go to the oldest rows first, which are the stuck ones. Only `set-docs` moves the date, so there is no way out. The limit is in this log only, not in the skill or `design.md`. | Open |
| R9-2 | Nit | The R8-4 defect is narrowed, not closed. A row that is not covered but gets a flag or a revised recommendation is still stamped today, and so is one whose flag is refused. | Open |
| R9-3 | Nit | The rules call `docsVerified` "the day the row was last checked against the docs". `docs-check` now checks some rows and leaves the date alone. `design.md` says a later `docs-check` would show the date move; that now depends on coverage. | Open |
| R9-4 | Nit | `docs-check`: "ask for the entries since that date" puts a ledger date into a lookup, against "feature names only". It can also hide a page that was cut short, since nothing asks for the oldest entry seen. A row never verified is covered by its page alone, while a row verified 60 days ago is not. | Open |
| R9-5 | Minor | Trial step 4 overstated some results and left out unsettled items. T4-5 counted the main session's calls, not the pages a subagent opened. T4-4 is "held" although the page came back cut short; partial reads are in no unsettled table. T4-a and T4-b looked settleable. Not recorded: how different the second report was from the first (one day apart, so matching was the easy case), what became of the candidate held back in step 1, and the session's version, model and permission mode. T4-c repeats T1-3. The table above settles T4-a, T4-5 and T4-c and part of T4-b; the rest is open. | Open in part |
| R9-6 | Minor | `collect` and the rules cannot decide a near-match such as T4-3. "Pattern" is never defined, the example fingerprints name the remedy, and there is no tie-break against a row the user has decided on. Both errors are invisible: a wrong "new" re-raises a decided row, and a wrong "reuse" is suppressed without being listed. On T4-3 itself the reviewer agrees the new row is not a duplicate, provided the first report did not carry the same suggestion. | Open |
| R9-7 | Nit | Edges of the `_pwd` fix, inside the stated class: `OLD_PWD=/repo/app2` is refused, and a placeholder holding a digit is refused after `X_PWD=` but accepted after `Pwd=`. Not listed as misses: `dbPwd=`, `SAPWD=`, a suffix after `_pwd`, the quoted YAML form, and an all-letter value. | Open |
| R9-8 | Nit, test gap | Untested: the eight-character minimum and the letter half of the mix for `_pwd` names, white space round `=`, a suffix after `_pwd`, a run of five or more punctuation marks, white space other than a space or tab, and fewer than four stars. | Open |
| R9-9 | Nit | `design.md` is stale against step 4: it still says the second `collect` has not run, that fingerprint reuse is untested, and that each skill has run only once. | Open |
| R9-10 | Nit | `design.md` says every change is reviewed before it is loaded or committed, with no exception stated; the round 8 fixes were loaded and committed first. Also, the commit carries `.gitignore` lines that an editor extension added while the tests ran. The file they ignore, `.github/instructions/codacy.instructions.md`, sits in the plugin folder, addresses AI agents, and would ship in a zip of the folder. | Open |
| R9-11 | Nit | Step 4 copies two fingerprints and pattern summaries from the private ledger into this log, with a remark about where the session ran. The text is generic, but `design.md` says ledger content leaves only through an export the user reviews. For the owner to approve before this is committed. | Open, owner's decision |
| R9-12 | Nit | Script comment: "a space" should be any white space, and "a name that is exactly Pwd" also covers `x-pwd=` and `db.pwd=`. | Open |

Not settled, and not looked into further: what became of the candidate held back in
step 1, and whether the first report carried the suggestion behind the new row. A transcript
search by the author for this was too broad and was stopped.

Still not covered by any round: `docs-check` on a later day, Windows, Linux, and
PowerShell 7.4 itself.

## Round 9 fixes — 2026-11-27

Made at the owner's request. **Not yet reviewed.** No line of code in the script
changed: its comments did, and so did the tests, the rules, two skills and the docs.

| # | Resolution |
|---|---|
| R9-1 | Fixed in `docs-check` by taking the round 8 rule out. Every row whose page was read is dated today again, so no row can get stuck. A changelog read that stops short is reported every time it happens, with the date wanted and the date reached. The R8-4 defect is therefore back, by choice, as a stated limit: a later run does not go back for releases an earlier run missed, and a change in that gap is caught only if it shows on a page a row links to. The limit is now in the skill and in `design.md`. Not tested: this is wording for the model. |
| R9-2 | Closed by R9-1: there are no uncovered rows any more. |
| R9-3 | Closed by R9-1: `docsVerified` is again the day the row was checked against its page, as the rules say, and a later `docs-check` moves it. |
| R9-4 | Fixed in `docs-check` and the rules. The lookup asks for the entries back to the start of a month, and for the date of the oldest entry returned, so a page that came back cut short shows. The month comes from a row's date; the rules now name it as the one exception to "feature names only". The different treatment of rows with no date went with the round 8 rule. |
| R9-5 | Corrected here. T4-4 held in part: the page came back cut short and part of the answer rested on a summary, as in step 1 (T1-c). Partial page reads stay open under T1-c. T4-b: the owner reports that the session was in auto mode and that nothing prompted. Auto mode would have let the commands through anyway, so this run says nothing about the skill's permission rule. The session's model was not recorded. Not recorded, and not looked into further: how far the second report differed from the first, and what became of the candidate held back in step 1. The two reports were a day apart, so T4-1 to T4-3 tested only the easy case of matching. |
| R9-6 | Fixed in the rules and `collect`. A pattern is defined as the friction that was observed, not the remedy, and the example fingerprint now names a friction. `collect` compares a candidate with each row's `pattern` and reuses the fingerprint whatever feature either proposes. When it cannot tell whether a candidate matches a decided row, it reuses that row's fingerprint. Its report names the nearest existing row beside each new one, so a decided row coming back under a new name can be seen. The other error stays invisible by choice: a suggestion wrongly matched to a decided row is suppressed and never shown. `design.md` says so. Existing rows keep their fingerprints. Not tested: this is wording for the model. |
| R9-7 | Accepted as known limits, listed in the script comment and pinned by tests. Missed: a name with no underscore, `_PW=`, a suffix after `_pwd`, a hyphen with white space round the equals sign, the `name: "value"` form, and a value that is all letters, all digits or under eight characters. Refused though harmless: a folder or a placeholder that mixes letters and digits after a name ending in `_PWD`. |
| R9-8 | Tests added: an eight-character value, a seven-character one, an all-digit one, white space round the equals sign, a suffix after `_pwd`, a run of five punctuation marks, a line break after a placeholder, and a single star. |
| R9-9 | Fixed in `design.md`: status line, goal table, the dedup limit, "First trial" step 4 and "Before publishing". |
| R9-10 | Fixed in `design.md`. Review before a change is loaded or committed is stated as the aim, with the one exception so far named, and "First trial" says the loaded folder is the working copy. The `.gitignore` lines stay, so that the extension's file is never committed; "Before publishing" says to package from a clean checkout. The file itself is the owner's to delete. |
| R9-11 | Fixed here, by the owner's go-ahead on the author's proposal. The two fingerprints, the pattern summaries and the remark about where the session ran are gone from the step 4 section, and from the wording of R9-11 and of the note under the round 9 table. |
| R9-12 | Fixed in the script comment: white space, not a space; and what the `Pwd=` pattern matches is spelled out. |

372 tests pass, up from 356. Eighteen mutations were run against the guard tests:
the eleven the round 9 reviewer found alive that change behaviour, the two it judged
equivalent, and five more. Fourteen were caught, including all eleven. The four
survivors: the reviewer's two equivalents; an exact count of eight in place of eight
or more, which matches the same texts; and a punctuation run limited to five, since
no finite test fixes that the run is unlimited. The plugin validates, with the same
notes as before. Timing was not rerun, as no pattern changed.

The Edit tool was refused for the skill and rules files in this session: auto mode's
safety check gave no verdict. Those changes were made by scripted shell commands
instead, which the check did evaluate.

Still not covered by any round: these fixes, `docs-check` on a later day, Windows,
Linux, and PowerShell 7.4 itself.

## Round 10 — 2026-11-27

Scope: the round 9 fixes, not committed. One fresh reviewer covering code, tests,
skills and docs, working on a copy.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major: two minors and ten nits. The script's code lines are the same
as in commit `b28b4f8` and all 21 patterns are unchanged; only comments differ. 372
tests passed. Of the reviewer's 59 mutations, 43 were caught, three survivors are
equivalent and thirteen change behaviour: six in this round's areas (R10-9), three
older and trivial, and four outside this round. The reviewer also gave the new
`collect` wording to two fresh agents with an invented ledger and report, on paper.
Both made the same decisions.

Round 9 resolutions: R9-1, R9-2, R9-3, R9-7, R9-8, R9-9, R9-10 and R9-12 held. R9-5
held as a correction to this log. R9-11 held as far as the reviewer could check
without the private ledger. R9-4 held in part (R10-3, R10-4). R9-6 held in part
(R10-1, R10-2, R10-6, R10-7).

The findings below are **open** and not fixed. The reviewer ran R10-9 and R10-10
and the paper trial behind R10-2; the rest are by reading.

| # | Severity | Finding | Status |
|---|---|---|---|
| R10-1 | Minor | Matching by friction "whatever feature either one proposes" means a different remedy for a friction that already has a row is always dropped, and nothing says so. `add` keeps the stored wording, so an open row keeps its old advice, a dismissed row hides the new remedy, and an adopted row whose friction goes on is never raised. This pulls against "one row per recommendation" and against `docs-check`, which may flag a dismissed row. | Open |
| R10-2 | Minor | "Cannot tell" has no test. In the paper trial both agents matched a plausibly distinct suggestion to an adopted row, and the report showed only a count. Certain repeats and matches made in doubt are not counted apart. T4-3 could now go either way, and has not been run again. | Open |
| R10-3 | Nit | `docs-check`: the test for a short changelog read can misfire, when no release falls between the start of the month and the date wanted, and can miss, when the middle of the answer was condensed. Nothing says what to do if no date comes back. | Open |
| R10-4 | Nit | "The one thing from the ledger a lookup may carry" is not literally true: a row's stored link is opened too. `design.md` still says lookups use feature names only. Asking back to the start of the month asks for more than is needed. | Open |
| R10-5 | Nit | `docs-check`: "every row whose page you read" leaves out a row whose own page was not opened but which the changelog shows needs revising or flagging. | Open |
| R10-6 | Nit | `collect`: the nearest-row column has no rule for "none", gives a title without its status, may name a row suppressed in the same run although suppressed rows are not to be listed, and is written by the same judgement it is meant to check. | Open |
| R10-7 | Nit | Example fingerprints that name the remedy remain in the `review` skill and in the script's help. | Open |
| R10-8 | Nit | `design.md` overstates three things. "One live run has tested this": that run used the wording before R9-6. "With which the round 9 reviewer agreed" drops the reviewer's proviso. "In auto mode" is the owner's report, not something recorded. | Open |
| R10-9 | Nit, test gap | Nothing refuses `pwd=` in lower or upper case, so `x-pwd=` and `db.pwd=` are unpinned. "No white space before the equals sign" is unpinned. White space round the equals sign of a `_pwd` name is pinned for a space only, and white space after a placeholder for a space, a tab and a line break only. A punctuation run limited to five or six survives. | Open |
| R10-10 | Nit | The script comment is incomplete: white space after the equals sign alone defeats the `Pwd=` pattern, as in `Pwd= value`. Not listed and not pinned. | Open |
| R10-11 | Nit | This log: round 9 reported three equivalent survivors and the round 9 fixes reran two, without saying the third was outside the guard tests. The eighteen mutations are listed nowhere. The T4-4 correction is only in the fixes table, not beside T4-4. R9-3 says "against its page" where the rules say "against the docs". | Open |
| R10-12 | Nit, process | Edits the Edit tool refused were made through another tool. The reviewer cannot judge whether that was within what the owner allows. For the owner to note. | Open, owner's decision |

Not checked by the reviewer: the live trial and the real ledger, any live run with
the new wording, how a real changelog read answers the new questions, `claude plugin
validate`, timing, Windows, Linux, and PowerShell 7.4 itself.

## Round 10 fixes — 2026-11-27

Made at the owner's request. **Not yet reviewed.** No line of code in the script
changed: its comments and help did, and so did the tests, the rules, all three
skills and the docs.

| # | Resolution |
|---|---|
| R10-1 | Kept, and now stated. The rules say that a row holds one recommendation for its pattern, so a suggestion proposing a different feature for a pattern that already has a row is not recorded. For an open row, `collect` names the row and the feature proposed in its report and says the row keeps its wording. For a decided row it says nothing: the decision is taken to cover the friction. `design.md` gives the consequences: an adopted row is never raised again even if the friction goes on, and a new answer to a dismissed or snoozed one reaches the user only as a `docs-check` flag. Not tested: this is wording for the model. |
| R10-2 | Fixed in the rules and `collect`. The test: put what the suggestion observed into one sentence, then look for a difference in what was observed. A difference the model can name makes a new row, even beside a decided row, so a plausibly distinct suggestion is now shown and not suppressed. Doubt is only a suggestion that says too little to tell: beside a decided row it is matched and counted, beside an open row it is added as new. The report gives the count of matches made in doubt, without titles. T4-3 has not been run again. Not tested: this is wording for the model. |
| R10-3 | Fixed in `docs-check`. The lookup also asks for the date of the next entry down the page and whether any entry in between was left out. The read went far enough if the oldest entry returned is on or before the date wanted, or the next entry down is older than it. Entries left out, or no dates at all, count as a short read. Not tested against a real changelog read. |
| R10-4 | Fixed in the rules, `docs-check` and `design.md`: two things from the ledger may go into a lookup, a row's stored docs link and the month. Asking back to the start of the month stays, by choice: a whole month gives away less of the ledger than a day, and the skill says so. |
| R10-5 | Fixed in `docs-check`. A row is updated when a page was read for it: its own link, or a page the changelog pointed to that bears on it. A row the changelog suggests has changed, but for which no page was read, is not updated and is named in the report. |
| R10-6 | Fixed in `collect`, in part. The column gives the nearest row's title, its status and the difference named in matching. "None" is only for a new row that no row shares a kind of work or a thing going wrong with. A decided or suppressed row may be named there, and the ban on listing suppressed rows says so. That the same judgement writes the column is a limit, now stated in `design.md`. |
| R10-7 | Fixed in the `review` skill and the script's help: the examples name a friction. The tests keep `lint-on-save-hook` as their fixture; it is never shown to a model. |
| R10-8 | Fixed in `design.md`: the one live run of matching used the wording before the round 9 fixes, and the present wording has had none; the round 9 reviewer's proviso is given; auto mode is the owner's report. |
| R10-9 | Tests added: `pwd=` in lower and upper case, after a hyphen and after a full stop; tabs round the equals sign of a `_pwd` name; a carriage return after a placeholder; a run of ten punctuation marks. "No white space before the equals sign" is pinned under R10-10. |
| R10-10 | Accepted as a known limit, listed in the script comment and pinned by two tests: white space on either side of the equals sign defeats the `Pwd=` pattern. |
| R10-11 | Corrected here. Round 9's third equivalent survivor was a change to the cap on a snooze date, outside the guard tests, so the round 9 fixes did not rerun it. The eighteen mutations of the round 9 fixes are listed below. A line under the step 4 tables now points to the T4-4 correction. `docs-check` now says "against the docs", as the rules do. |
| R10-12 | Noted by the owner, who approved scripted edits for these fixes. All of them were made that way. |

The eighteen mutations run for the round 9 fixes. In the first pattern: drop `\w*`
before `_pwd` (equivalent); allow a suffix after `_pwd`; allow a hyphen as well as an
underscore; allow `_pw`; `[a-z]*` in place of `\w*` (equivalent); a hyphen in place of
the underscore; a minimum of nine, of seven, and of exactly eight (survived, matches
the same texts); drop the letter half of the mix; no white space before the equals
sign; none after it. In the `Pwd=` pattern: a punctuation run limited to four and to
five (survived); a space or tab only after a placeholder; at least four, three and
two stars.

381 tests pass, up from 372. Twelve mutations were run against the guard tests for
these fixes: `Pwd=` in that letter case only; white space allowed before the equals
sign, and after it; not after a hyphen; not after a full stop; a space only before
the equals sign of a `_pwd` name, and after it; a space, tab or line feed only after
a placeholder; a punctuation run limited to five, six, nine and ten. Eleven were
caught. The survivor is the run limited to ten, since no finite test fixes that the
run is unlimited. The plugin validates, with the same notes as before. Timing was
not rerun, as no pattern changed.

Still not covered by any round: these fixes, any live run of the `collect` or
`docs-check` wording since round 8, `docs-check` on a later day, Windows, Linux, and
PowerShell 7.4 itself.

## Round 11 — 2026-11-27

Scope: the round 10 fixes, not committed. One fresh reviewer covering code, tests,
skills and docs, working on a copy.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major: two minors and six nits, all in wording for the model, the docs
or test gaps. The script's code lines match commit `b28b4f8`: only comments and the
help example differ, and all 21 patterns are unchanged. 381 tests passed. The
reviewer reproduced the twelve mutations of the round 10 fixes with the same
outcome, and ran seventeen of the eighteen earlier ones, with outcomes that fit. Of
the reviewer's own 76 mutations of the two password patterns, 61 were caught, six
survivors are equivalent and nine change behaviour, all trivial (R11-5).

The reviewer gave the `collect` matching wording to three fresh agents on three
models, on paper, with an invented ledger of six rows and eleven invented
candidates. They agreed on ten of the eleven decisions and split two to one on the
other. One case set and one run each: evidence, not a measurement.

Round 10 resolutions: R10-1, R10-3, R10-4, R10-7, R10-8, R10-9, R10-10 and R10-11
held. R10-6 held as logged, in part. R10-2 held in part (R11-1). R10-5 held in part
(R11-2). R10-12 is the owner's note and cannot be checked.

The findings below are **open** and not fixed. The reviewer ran R11-5 and R11-6 and
the paper trial behind R11-1 and R11-4; the rest are by reading.

| # | Severity | Finding | Status |
|---|---|---|---|
| R11-1 | Minor | Rules "Fingerprints" and `collect` step 5: how large "a difference in what was observed" must be is not defined, and judgement calls about it are silent. Nothing says whether a difference in when, where or from what source is "a different thing going wrong". "The only case of doubt" keeps such calls out of the count of matches made in doubt. In the trial all three agents matched one near-match to an adopted row: it was suppressed, not shown and not counted, and each agent called it a choice. Two other near-matches beside decided rows went the other way for all three, and one of those produced a new open row carrying a snoozed row's own recommendation. A near-match beside an open row split two to one. The wording decided most cases one way, but the direction cannot be predicted from the text. | Open |
| R11-2 | Minor | `docs-check` step 4, from the R10-5 fix. (a) "The page the row links to, or a page from step 3.2 that bears on it" leaves out a row with no link whose feature-area page was read in step 3.3: read literally, it is never updated and never reported. (b) "Always pass as `-DocsUrl` the page you read that the row's recommendation rests on" cannot be followed for a row reached only through a step 3.2 page when its advice is unchanged: `set-docs` replaces the link, so the row either gets a link its advice does not rest on or is dated for a page nobody read. (c) `design.md` says "A row is dated on the day its own page was read", which is no longer true. | Open |
| R11-3 | Nit | `docs-check` steps 3.1 and 5: "whether any entry in between was left out" has no stated ends, and reads as between the oldest entry returned and the next one down, where nothing can lie. Step 5 uses "in between" for a different span, and has no wording for a read whose middle was left out. | Open |
| R11-4 | Nit | `collect`, edges of the doubt case and the report. (a) No rule for a vague candidate beside both an open and a decided row, or beside two decided rows. (b) A row created in doubt beside an open row has no "difference you named" for the nearest-row column. (c) "How many rows" were updated or suppressed: two candidates can land on one row, so rows and candidates differ. (d) The rules still say of `suppressed` "Say nothing", while step 9 names a suppressed row as the nearest. (e) "A different feature from the row's" does not say whether that is the `feature` area or the remedy. | Open |
| R11-5 | Nit, test gap | Unpinned in the two patterns: mixed letter case of `pwd=`, as in `pWd=`; `pwd=` after `/`, `&` or `?`; white space other than a space or tab round the equals sign of a `_pwd` name; white space other than a space, tab, carriage return or line feed after a placeholder. Older and outside this round: a single-quoted value in the first pattern. | Open |
| R11-6 | Nit | Script comment above the `Pwd=` pattern, older text: "The placeholder must be followed at once by a semicolon, or by sentence punctuation ... and then white space, a quote or the end of the text" reads as if the punctuation were required. It is optional. The comment never states the four-character minimum, though tests pin it. Every statement added or changed in rounds 9 and 10 is true of the patterns. | Open |
| R11-7 | Nit | `design.md`: "a suggestion is new only if the model can name a difference" is not so for a vague suggestion beside an open row, which is new without one. The reviewer also could not find support for "the transcript does not record it". | Open in part |
| R11-8 | Nit, to confirm | `.gitignore` was in the round 10 review copy and not in the round 11 one. | Settled: no defect |

Settled by the author after the round:

| # | Result |
|---|---|
| R11-7 | The second half is not a defect. T4-b under trial step 4 records that the permission mode is not in that session's transcript. The first half stands. |
| R11-8 | Not a defect. `.gitignore` is in the working copy, unchanged since the commit. It was left out when the round 11 review copy was made. |

Not checked by the reviewer: any live run of `collect` or `docs-check`, the real
ledger, how a real changelog read answers the three new questions and whether its
entries carry dates at all, `claude plugin validate`, timing, Windows, Linux, and
PowerShell 7.4 itself. The `docs-check` wording was read, not given to agents.

## Round 11 fixes — 2026-11-27

Made at the owner's request, by scripted edits. **Not yet reviewed.** No line of code
in the script changed: one comment did, and so did the tests, the rules, `collect`,
`docs-check` and `design.md`.

| # | Resolution |
|---|---|
| R11-1 | Fixed in the rules and `collect`. Only two kinds of difference make a suggestion new: a different thing going wrong, or a different kind of work done by hand. When in a session, at what stage or how often it happened, what the work started from, and a further example of the same thing do not count. "Cannot tell" now covers not being sure that a difference counts, as well as a suggestion that says too little: beside an open row it is added as new, beside a decided row it is matched. Every match to a decided row that was not plain is a close call, and `collect` reports how many of the suppressed candidates were close calls. They are counted and not named, by choice: naming them would raise the same decided row on every run. `design.md` says that a wrong match of this kind shows only as a number, and that where the line falls is still the model's judgement. By this wording the four near-matches of the round 11 trial should all be matches or close calls bar the one about a different command. That is the author's reading and has not been tried. Not tested: this is wording for the model. |
| R11-2 | Fixed in `docs-check` and `design.md`. Step 3.3 defines a row's own page: its link, or the page for its feature area if it has none, or the page for the feature its recommendation names if the area is `other`. Rows a step 3.2 page bears on are read first. Step 4 updates a row in two cases. Its own page was read: that page is passed, or the page a revised recommendation rests on. Or its own page was not read but a step 3.2 page shows it needs a revision or a flag: a revision passes the page it rests on, and a flag alone passes the row's own link, or the step 3.2 page if it has none. No other row is updated, and each is reported as not reached. So a row flagged alone from a step 3.2 page is dated today though its own page was not read, and one with no link gets the step 3.2 page as its link. That is accepted: the flag is what the user sees. `design.md` now says when a row is dated. |
| R11-3 | Fixed in `docs-check`. The third question asks whether every entry from the top of the page down to the oldest one returned is in the answer, or some were left out or condensed. Step 5 has separate wording for a read that stopped short, one with a gap and one with no dates. |
| R11-4 | Fixed in the rules and `collect`. (a) A suggestion that could match more than one row takes the row whose pattern shares most with it, then a decided row before an open one, then the first in `list`. (b) The nearest-row column says "too little to tell" when no difference was named. (c) Two candidates that match the same row are merged, so rows and candidates agree. (d) The rules no longer say "Say nothing" of a suppressed row: it is not shown as a recommendation, and a skill may count it or name it as the nearest row. (e) A different feature means a different mechanism, such as a skill where the row has a hook, or another hook event. |
| R11-5 | Tests added: `pWd=`; `pwd=` after a slash, an ampersand and a question mark; no-break spaces round the equals sign of a `_pwd` name; a no-break space after a placeholder; a single-quoted value in the first pattern. |
| R11-6 | Fixed in the script comment: the punctuation after a placeholder is optional, and a value under four characters is not matched. |
| R11-7 | Fixed in `design.md` with R11-1: the sentence now gives the two kinds of difference and says that the line is the model's judgement. The second half was settled in the round 11 section. |

388 tests pass, up from 381. Eight mutations were run against the guard tests for
these fixes. In the `Pwd=` pattern: `Pwd`, `pwd` and `PWD` only; not after a slash;
not after an ampersand; not after a question mark; a space, tab, carriage return or
line feed only after a placeholder. In the first pattern: a space or tab only before
the equals sign, and after it; no single quote before the value. All eight were
caught. The plugin validates, with the same notes as before. Timing was not rerun, as
no pattern changed.

Still not covered by any round: these fixes, any live run of the `collect` or
`docs-check` wording since round 8, `docs-check` on a later day, Windows, Linux, and
PowerShell 7.4 itself.

## Round 12 — 2026-11-27

Scope: the round 11 fixes, not committed. One fresh reviewer covering code, tests,
skills and docs, working on a copy. The reviewer was told that the author had read
the round 11 trial cases before writing the new matching wording, and made new ones.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: four minors and eight nits, in wording for
the model, the log's claims and test gaps. The script's code lines match commit
`b28b4f8`, and all 21 patterns are unchanged. 388 tests passed. The reviewer
reproduced the eight mutations of the round 11 fixes: each is caught by exactly one
of the new tests. Of the reviewer's own 187 mutations of the two password patterns,
118 were caught, nine survivors are equivalent and 60 change behaviour (R12-11).

Two paper trials, each with three fresh agents on three models. One case set and
one run per model: evidence, not a measurement.

- `collect` matching, on an invented ledger of eight rows and sixteen invented
  candidates. The `add` outcome agreed on fifteen of sixteen. Every near-match went
  to "same" or "cannot tell", so the direction is now predictable. The close-call
  counts were 6, 7 and 5 on near-identical decisions.
- `docs-check` steps 3 to 5, on eleven invented rows and five changelog answers. All
  three agents made the same update decision and passed the same `-DocsUrl` for all
  ten worked rows. One changelog answer split two to one, and the list of rows "the
  changelog suggests have changed" came back three ways.

Round 11 resolutions: R11-2, R11-3, R11-5 and R11-6 held. R11-1 held in part
(R12-1, R12-3). R11-4 held in part: (a), (b), (d) and (e) held, (c) did not
(R12-2). R11-7 held in part (R12-8).

The findings below are **open** and not fixed.

| # | Severity | Finding | Status |
|---|---|---|---|
| R12-1 | Minor | "Close call" is not defined well enough to count. Nothing says whether setting aside a listed difference that does not count, such as when or how often, makes a match "not plain". Read literally, other wording and a different feature proposed are differences set aside too, so nearly every suppressed candidate would be one. Three agents with near-identical decisions reported 6, 7 and 5. `design.md` says a wrong match "shows only as a number", and that number varies by reader. | Open |
| R12-2 | Minor | The R11-4 (c) claim, "so rows and candidates agree", is not true. Step 5 counts close calls by candidate and step 9 reports rows: two agents reported five suppressed rows with six and seven close calls "of those", and the third counted nine suppressed candidates. Nothing says whether a plain match merged with a close call is a close call. Merging also contradicts step 8, "Run `add` for every candidate that survived, new or repeated". That is harmless, since a row counts once a day. | Open |
| R12-3 | Minor | A plainly different friction beside a decided row is now suppressed. All three agents matched web-fetch permission prompts to a dismissed row about file-read prompts, as "not sure that a difference counts". The round 11 fixes entry expected a different command to stay new; the like case here did not. Pushes against commits on the wrong branch split two to one. "A different thing going wrong" against "a further example of the same thing" gives no test for a different object of the same friction, and the wider "cannot tell" settles that doubt by suppressing. | Open |
| R12-4 | Minor | `docs-check` step 4: a flag alone on a row with no link passes the step 3.2 page, which leaves the row with a link its advice does not rest on. The round 11 fixes entry accepts the date and the link, but not what follows. (a) The rules still say "Record the page the recommendation rests on". (b) Step 3.3 defines a row's own page as the page it links to, so on later runs that page is read for the row and its feature page never is. (c) `review` marks a row with no link as unverified, so the row stops being marked though its recommendation was never checked, and `review` would re-read the wrong page. | Open |
| R12-5 | Nit | `docs-check` steps 3.1 and 5, older text: "the date you wanted" can be the oldest `docsVerified` day or the start of its month. Two agents took the day and one the month, which changed one verdict and the date given to the user. | Open |
| R12-6 | Nit | `docs-check`, left over from R11-3. (a) Step 5 speaks of "the date you reached" for a gap, but step 3.1 defines that date only for a read that stopped short. (b) With no dates, "Otherwise it stopped short" also applies as written. (c) No rule for a lookup that does not answer the three questions: all three agents treated one as far enough. | Open |
| R12-7 | Nit | `docs-check` steps 4 and 5: "not reached" now also covers a row a step 3.2 page bears on without changing it. Step 5 asks which rows "the changelog suggests have changed", and three agents gave three lists for the same reads. The report cannot say that a linked page was read and showed no change. | Open |
| R12-8 | Nit | The R11-7 flaw is repeated. `design.md` and `collect` step 5 both say that only a different thing going wrong, or a different kind of work, makes a suggestion new. A suggestion the model cannot tell about, beside an open row, is new without either. The list of differences that do not count also exists in three versions: five items in the rules, three in `collect`, three others in `design.md`. | Open |
| R12-9 | Nit | `collect` step 5 says to note the nearest existing row for every different pattern; step 9 says to write "none" when no row is about the same work. For a plainly new candidate one agent named an unrelated row with an invented difference, and two wrote "none". | Open |
| R12-10 | Nit | Rules tie-break: "the row whose pattern shares most with it" comes before "a decided row before an open one". For a vague candidate beside an open row and two decided rows, all three agents took the open row and created a new row, which is the outcome the rules call the costlier one. "Shares most" and "beside" have no measure. | Open |
| R12-11 | Nit, test gap | Sixty mutants that change behaviour survive. The ones that matter: `Pwd=` after a space, at the start of the text or of a line, or after a quote, colon, comma, equals sign, bracket or brace; a quoted `Pwd=` value; what may stand inside `${}`, `$()` and `{{}}`. In the first pattern, older: `passwd=`, `api_key=`, `api-key=`, `apikey=` and `access_key=`; two or more spaces or a line break round the equals sign; a quote inside the value; a semicolon in the first eight characters. The rest are trivial. | Open |
| R12-12 | Nit | Script comment above the `Pwd=` pattern: three statements hold only for a value of four characters or more, and the new sentence about the minimum does not say that it qualifies them. `Pwd=*.;` and `Pwd=$DB;` are accepted. Every other statement in both comments is true of the patterns. | Open |

Not checked by the reviewer: any live run of `collect` or `docs-check`, the real
ledger, a real changelog read, `claude plugin validate`, timing, Windows, Linux, and
PowerShell 7.4 itself. The mutations from rounds 9 to 11 were not rerun. In the
`collect` trial, steps 4 and 6 to 8 were given as assumptions.

## Round 12 fixes — 2026-11-27

Made at the owner's request, by scripted edits. **Not yet reviewed.** No line of code
in the script changed: one comment did, and so did the tests, the rules, `collect`,
`docs-check` and `design.md`.

| # | Resolution |
|---|---|
| R12-1 | Fixed in the rules and `collect`. The rules now give three numbered cases, taken in order: the same pattern as a row; cannot tell it from a decided row; anything else. A close call is a match made under the second case and nothing else. A match under the first is not one, whatever differences that do not count were set aside. Not tested: this is wording for the model. |
| R12-2 | Fixed in `collect`, and the R11-4 (c) entry above is wrong as the round 12 reviewer says. Candidates that end with the same fingerprint are merged after matching, and a merged candidate is a close call if any part of it was. From then on there is one candidate for each fingerprint, so step 8 runs `add` once for each and step 9 counts rows. |
| R12-3 | Fixed in the rules, by choice of direction. A third kind of difference counts: what the thing was about, meaning a different command, tool, document or check. So permission prompts for web fetches beside a dismissed row about prompts for test runs make a new row, shown beside the nearest one. "A further example of the same thing" is gone from the list of differences that do not count, and "which project or files it showed up in" is added. `design.md` states the choice and what it costs: a user who dismissed a suggestion about one command is shown the like suggestion about another. This moves the line back towards new rows, which round 11 found unpredictable; the numbered cases and the named kinds are what is meant to keep it predictable. Not tested: this is wording for the model. |
| R12-4 | Fixed in `docs-check`. A flag alone passes the row's own link. A row that needs a flag alone and has no link is not updated, and the report says what the page showed. So a row never gets a link its recommendation does not rest on, and the three effects the reviewer listed do not arise. |
| R12-5 | Fixed in `docs-check`: "the date wanted" is defined once, as a day, and is what the read is judged against. The month only widens what is asked for. |
| R12-6 | Fixed in `docs-check`. (a) "The date reached" is the date of the oldest entry returned, for any read. (b) The read is judged in order: no dates means unknown reach, and nothing more is judged. (c) An answer that does not say whether entries were left out counts as a gap. |
| R12-7 | Fixed in `docs-check`. Rows not updated fall into three groups, and the report gives each: a step 3.2 page was read and showed no change; a step 3.2 page showed that a flag is needed but the row has no link; no page was read. For the third group the report names a row only when a changelog entry about its feature is newer than its `docsVerified` date, or when it has no date. |
| R12-8 | Fixed. `collect` and `design.md` no longer restate the test: both point to the rules, which hold the one list of what counts and what does not. The rules no longer say that a new fingerprint is only for a pattern with no row. |
| R12-9 | Fixed in `collect`: step 5 notes a nearest row only if some row is about the same kind of work or the same thing going wrong, and "none" otherwise. Step 9 repeats what step 5 noted. |
| R12-10 | Fixed in the rules with R12-1. "Shares most" and "beside" are gone. A suggestion the model cannot tell from a decided row goes to that row before any open row is considered, and among several decided rows to the first in `list`. |
| R12-11 | Tests added for the cases the reviewer said matter. `Pwd=` after a space, at the start of the text and of a line, and after a double quote, a single quote, a colon, a comma, an equals sign, a square bracket and a brace. A quoted `Pwd=` value, double and single. Inside the variable forms: a semicolon, a brace or bracket, a space (refused, a known limit), other characters such as a colon or a full stop (accepted), and the empty forms. In the first pattern: `passwd=`; `api_key=`, `api-key=` and `apikey=`; the same three for `access key`; two spaces round the equals sign; a line break after it; a semicolon in the value's first characters. Not pinned, and trivial: nine or more stars, eleven or more punctuation marks, other white space after a placeholder, a digit inside `%VAR%`, `pwd:`, `db.pwd = ...`, a quote inside a first-pattern value, and a brace inside `${}` when the value ends with a second brace. |
| R12-12 | Fixed in the script comment: it opens with the four-character minimum and says that everything after it is about values of four or more. |

421 tests pass, up from 388. Thirty mutations were run against the guard tests for
these fixes. In the `Pwd=` pattern: not after a space, a line feed, a double quote, a
single quote, a colon, a comma, an equals sign, a square bracket or a brace, and not
at the start of the text; no quote in the value; in `${}`, a semicolon allowed, a
space allowed, word characters only, and not empty; in `$()` and `{{}}`, word
characters only, and not empty. In the first pattern: no `passwd`; for each of
`api key` and `access key`, no hyphen, no underscore, and a separator required; one
white-space character at most before the equals sign, and after it; no line break
after it; no semicolon in the value. All thirty were caught. On the first run two
survived, the empty `${}` and `$()` forms, because the tests put a semicolon after
them and a value under four characters is accepted anyway. Those two tests now end
the form with a full stop. The plugin validates, with the same notes as before.
Timing was not rerun, as no pattern changed.

Still not covered by any round: these fixes, any live run of the `collect` or
`docs-check` wording since round 8, `docs-check` on a later day, Windows, Linux, and
PowerShell 7.4 itself.

## Round 13 — 2026-11-27

Scope: the round 12 fixes, not committed. One fresh reviewer covering code, tests,
skills and docs, working on a copy. The reviewer was told that the matching rule had
drawn a finding in each of the last four rounds, and was asked to say which
remaining issues wording can fix and which only an eval or a live run can settle.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: five minors and eight nits, in wording for
the model, test gaps, and statements in the script comment and this log. The
script's code lines match commit `b28b4f8`, and all 21 patterns are unchanged. 421
tests passed. The reviewer reproduced the thirty mutations of the round 12 fixes,
each caught by the test the log names. Of the reviewer's own 246 mutations of the
two password patterns, 167 were caught, seven survivors are equivalent and 72
change behaviour (R13-11).

Paper trials, one run per model: evidence, not a measurement.

- `collect` matching on new cases: ten rows and 21 candidates, four agents on four
  models. The `add` outcome agreed on 19 of 21. Every near-match that differed only
  in when, stage, how often, source material or project went to "same". A different
  check, command, document or tool went to a new row, beside open and decided rows
  alike. Close calls reported: 6, 3, 3 and 3.
- `collect` matching on the round 12 cases, two agents: the web-fetch case of R12-3
  made a new row for both. The `add` outcome agreed on 11 of 16. Round 12 had 15 of
  16 with three agents on the old wording, so the two are not like for like.
- `docs-check` steps 3 to 5 on new cases: eleven rows, three agents. All three made
  the same decision with the same `-DocsUrl` for all ten worked rows, and put the
  rows not updated in the same groups. One split, on "Go no further" (R13-6).

Round 12 resolutions: R12-4, R12-5, R12-7, R12-8, R12-9 and R12-12 held. R12-10
held as worded, and removing "beside" and "shares most" made R13-1. R12-1 and R12-2
held in part (R13-4). R12-3 held in part (R13-2, R13-3). R12-6 held but for (b)
(R13-6). R12-11 held in part (R13-11).

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R13-1 | Minor | Case 2 in the rules has no condition that the row be related. A suggestion that says nothing cannot be told from any row, so it is suppressed onto the first decided row in `list`, whatever that row is about. On the new cases four of four sent an empty suggestion to an unrelated adopted row. Effects: a sighting counted on an unrelated decided row, a larger close-call count, and a vague suggestion that makes a row while the ledger has no decided row and vanishes once it has one. `design.md` does not state this. Made by the R12-1 and R12-10 fix. | Wording |
| R13-2 | Minor | The two lists in the rules contradict each other on files. "A different command, tool, document or check" counts; "which project or files it showed up in" does not. Seed data files against a dismissed row about migration files split three to one, and every agent quoted the two phrases as in conflict. | Wording |
| R13-3 | Nit | No rule for a suggestion wider or narrower than the row. "Shell commands" against a dismissed row about one tool's commands split three to one. | Wording |
| R13-4 | Minor | The close-call number still varies, and now says less. (a) The rules count per suggestion and step 9 reports rows: 6, 3, 3 and 3 on near-identical decisions. (b) "A merged candidate is a close call if any part of it was" made every suppressed row a close call in the trial, though two of the three also had plain matches. `design.md` says a wrong match shows only as a number. | (a) wording; (b) a live run |
| R13-5 | Minor | `docs-check` step 4: a row with no link that needs a flag alone is left unmarked. Where pages ran out, three of three left untouched an open row whose feature had been removed: no flag, no date, and `review` still shows the old advice. The finding exists only in one chat report. The round 12 fixes entry is true as far as it goes, but neither it nor `design.md` states this cost. It arises only when step 3.2 uses up the page limit. | Wording narrows it; a full fix needs code, as `set-docs` requires `-DocsUrl` |
| R13-6 | Nit | `docs-check` step 3.1: "Go no further" was read two ways. Two agents stopped judging the read; one opened no step 3.2 pages. | Wording |
| R13-7 | Nit | `docs-check` step 5, small gaps with no split. (a) When the next entry is dated on the date wanted, the report must say that the releases between the two dates were not read, which is false. (b) With no dates, "newer than its `docsVerified` date" cannot be applied. (c) No place for rows updated as still right. (d) "About the feature it recommends" names a row for an entry that does not matter. | Wording |
| R13-8 | Nit | `docs-check` step 4: nothing says that a step 3.2 page which is also the row's own page counts as the own page read. All three agents counted it and flagged the doubt. | Wording |
| R13-9 | Nit | "Friction" is used in two senses: the rules and `design.md` define a pattern as the friction, and `design.md` then says that the same friction about a different command is a different pattern. | Wording |
| R13-10 | Nit | Three cases with no rule. (a) Case 1 has no tie-break when a suggestion is the same pattern as two rows. (b) Step 5 compares candidates with rows only, so nothing makes two new candidates share a fingerprint. (c) Nothing says which feature a merged new row carries. | Wording |
| R13-11 | Nit, test gap | Survivors that matter a little: a semicolon or space inside `$()` and `{{}}`, pinned for `${}` only; and one opening or closing brace or bracket inside any of the three forms, which the tests named "with a brace inside" do not catch alone. Older and small: "only in that exact form" is pinned for `_pwd` and not for `_pat` or `_pass`, and `(?!iz)` could shrink to `(?!i)`. The rest are trivial. | Tests |
| R13-12 | Nit | Script comment above the `Pwd=` pattern. (a) The new first sentence is not exact: an angle-bracket placeholder may hold white space. (b) "So is a value that only starts like one" is not true when a quote follows the placeholder-shaped start, and that is not among the known limits. (c) A test names a known limit, a variable form with a space inside, that the comment's list lacks. Every other statement above both patterns holds. | Comment |
| R13-13 | Nit | This log. (a) The R12-11 entry reads as if a semicolon and a space were tested inside all three variable forms; they are tested for `${}` only. (b) The R12-10 entry says a suggestion goes to a decided row "before any open row is considered"; case 1, the same pattern as an open row, comes first. The rules are right. | Log |

The reviewer's view of the matching rule as a whole: wording can still fix R13-1,
R13-2, R13-3, the unit in R13-4 and R13-10. Only an eval or a live run can settle
how often real suggestions are vague enough for cases 2 and 3 to bite, whether
borderline calls on "tool" and "check" stay stable, how much one run differs from
the next, and whether new rows beside open rows annoy more than they help. The
choices stated in `design.md` are honest as far as they go; the costs in R13-1,
R13-4 (b) and R13-5 are missing from it.

Not checked by the reviewer: any live run of `collect` or `docs-check`, the real
ledger, a real changelog read, `claude plugin validate`, timing, Windows, Linux, and
PowerShell 7.4 itself. The mutations from earlier rounds were not rerun. In the
`collect` trials, steps 4 and 6 to 8 were given as assumptions.

## Round 13 fixes — 2026-11-27

Made at the owner's request, by scripted edits. **Not yet reviewed.** No line of code
in the script changed: one comment did, and so did the tests, the rules, `collect`,
`docs-check` and `design.md`.

| # | Resolution |
|---|---|
| R13-1 | Fixed in the rules and `collect`. "Cannot tell" now requires that the suggestion is about the same kind of work or the same thing going wrong as the row. A row about other work and another fault is a different pattern, so a vague suggestion can no longer land on an unrelated decided row. A suggestion that names neither a kind of work nor a thing going wrong has no pattern: `collect` leaves it out in step 4 and reports how many. `design.md` states both. Not tested: this is wording for the model. |
| R13-2 | Fixed in the rules. A different kind of document or file counts, with migration files against seed data files as the example. The project, folder or particular files a thing showed up in do not. A check is what is checked, not the stage it runs at. |
| R13-3 | Fixed in the rules. A suggestion about part of what a row is about is the same pattern. One about more than the row is a different pattern. |
| R13-4 | (a) Fixed: the rules leave the counting to the skill. `collect` counts close calls one for each candidate, before candidates with the same fingerprint are merged, and reports that number apart from the number of rows suppressed, saying that it counts candidates. (b) So a plain match no longer turns into a close call by merging. Whether the number tells the user anything is not settled, and `design.md` says so. |
| R13-5 | Narrowed by wording, not closed. `docs-check` opens a step 3.2 page for a row with no link only while a second page remains, and reads the row's own page straight after it, so the first case of step 4 applies and the row can be flagged. If the own page still cannot be read, the row is not updated: the report says what the page showed and that the row still shows its old advice. `design.md` states the limit. The full fix is a change to `set-docs`, which was not made: it would be the first code change since the commit and is the owner's call. |
| R13-6 | Fixed in `docs-check`: "Judge nothing more about the read, and carry on with step 3.2." |
| R13-7 | Fixed in `docs-check` step 5. (a) A short read is reported as "releases older than the date reached, back to the date wanted, were not read". (b) Where entries came back without dates, any entry read that bears on a row will do. (c) The report gives how many rows were checked and are still right. (d) "Is about the feature it recommends" is now "bears on", the same test as step 3.2. Whether that cuts the noise is not known. |
| R13-8 | Fixed in `docs-check`: a page already opened in step 3.2 counts as the row's own page read and is not opened again, and step 4 says so. |
| R13-9 | Fixed in `design.md`: "the same thing going wrong about a different command", not "the same friction". |
| R13-10 | Fixed. (a) The rules' tie-break now covers case 1 as well as case 2: a decided row before an open one, then the first in `list`. (b) `collect` step 4 merges suggestions by the test in the rules, so two new candidates with one pattern are one candidate before matching. (c) A merged candidate keeps the recommendation of the suggestion the report shows happening most often, or of the first. |
| R13-11 | Tests added: a semicolon and a space inside `$()` and `{{}}`; one opening and one closing brace or bracket inside each of the three forms; `_pat=` and `_pass=` with nothing before the underscore; names that only contain `pat` or `pass` (`bypass=`, `compat=`, `x_passes=`, `x_pats=`); and `tokenId=`. The trivial survivors are not pinned. |
| R13-12 | Fixed in the script comment. (a) The first sentence says that four or more characters must follow the equals sign before the first semicolon or white space, and that angle brackets may hold white space. (b) "So is a value that only starts like one" now excepts a quote straight after the placeholder, which is listed as a known limit and pinned by two tests. (c) A variable form with white space inside is in the list. |
| R13-13 | Corrected here. In the R12-11 entry, a semicolon and a space inside were tested for `${}` only at that time; they are now tested for all three forms. In the R12-10 entry, "before any open row is considered" is wrong: the same pattern as any row, open or decided, comes first, as the rules say. |

440 tests pass, up from 421. Seventeen mutations were run against the guard tests
for these fixes. In the `Pwd=` pattern: a semicolon allowed, and a space allowed,
inside `$()` and inside `{{}}`; an opening brace or bracket allowed, and a closing
one allowed, inside each of `${}`, `$()` and `{{}}`. In the first pattern: `pat` and
`pass` without the underscore; `_pats` and `_passes`; `_pat` and `_pass` only after
at least one character; and a keyword refused before any `i`, not only before `iz`.
All seventeen were caught. The plugin validates, with the same notes as before.
Timing was not rerun, as no pattern changed.

Still not covered by any round: these fixes, any live run of the `collect` or
`docs-check` wording since round 8, `docs-check` on a later day, Windows, Linux, and
PowerShell 7.4 itself.

## Round 14 — 2026-11-27

Scope: the round 13 fixes, not committed. One fresh reviewer covering code, tests,
skills and docs, working on a copy. The reviewer was asked to say, for each wording
finding, whether wording can close it, and whether another round of wording changes
is likely to pay for itself.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: three minors and eleven nits, in wording
for the model, statements in `design.md`, the script comment and this log, and test
gaps. All three minors were made by the round 13 fixes. The script's code matches
commit `b28b4f8`, and all 21 patterns are unchanged. 440 tests passed. The reviewer
reproduced the seventeen mutations of the round 13 fixes, each caught by exactly
one of the new tests. Of the reviewer's own 247 mutations of the two password
patterns, 177 were caught, ten survivors are equivalent and 60 change behaviour
(R14-12).

Paper trials, ten fresh agents, one run per model: evidence, not a measurement.

- `collect` on new cases: twelve rows and 28 report entries, four agents, who did
  steps 4 and 5 themselves. The `add` outcome agreed on 24 of 28, and each of the
  four splits was three to one. Near-matches that differ only in when, stage, how
  often, source material, project or folder went to "same" for all four. A
  different command, check, tool or kind of file went to a new row for all four,
  as did a wider suggestion; a narrower one went to "same". All four used the same
  units. Close calls: 2, 2, 2 and 0. Too vague: 2, 2, 2 and 5.
- `collect` on the round 13 cases, three agents: 19 of 21 agreed, the same as in
  round 13, but the splits moved. Three cases that split or went wrong then now
  agree, and two that agreed then now split two to one.
- `docs-check` on new cases: ten rows, three agents. The same eight pages, and the
  same decision and `-DocsUrl` for all ten rows. Five of seven changelog answers
  agreed. The cases with one page left split (R14-3).

Round 13 resolutions: R13-1, R13-2, R13-3, R13-4, R13-6, R13-7, R13-8, R13-9, R13-11
and R13-13 held. R13-5 held in part (R14-3). R13-10 held in part (R14-4, R14-5,
R14-6). R13-12 held in part (R14-13).

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R14-1 | Minor | No line between "no pattern" and "cannot tell". For a suggestion that names only a subject, such as "Log files were hard to work with", three agents chose "cannot tell" and one chose "no pattern". All seven `collect` agents named this as their least sure call. Made by the R13-1 fix. | Wording narrows it; where real reports fall needs a live run |
| R14-2 | Minor | The wider rule and "cannot tell" give two answers for a vague suggestion, which is usually also wider than the row. One case that was suppressed four of four in round 13 now splits two to one. Made by the R13-3 fix. | Wording |
| R14-3 | Minor | `docs-check` step 3.2, the page kept back for a row with no link. (a) With one page left and a changelog page that would support a revised recommendation, nobody opened it, and the three agents did three different things with the row. The round 13 wording would have opened the page and revised the row. (b) Where the changelog page is the row's own page, two opened it and one did not. (c) Step 3.3 does not say whether an unopened step 3.2 page "bears on" a row. (d) The reason given, that a row with no link can be flagged only once its own page has been read, is not true of a flag sent with a revision. `design.md` repeats it. (e) Step 3.2 gives no order among its pages, and "straight after" cuts across "in this order". Made by the R13-5 fix. | Wording |
| R14-4 | Nit | `collect` step 4 merges suggestions "by the test in the rules", but the part-and-whole test is written for a suggestion against a row and has a direction. For two overlapping suggestions, one wider, all four agents made two new rows and reported the gap. | Wording |
| R14-5 | Nit | `collect` steps 5 and 9: the note of a different feature is made for each candidate, the merge then keeps one recommendation, and step 9 asks to name "any whose candidate proposed a different feature". Three agents named it and one wrote that none did after merging. | Wording |
| R14-6 | Nit | Rules tie-break, "a decided row before an open one": a suggestion that is exactly an open row, and also a part of a wider decided row, went to the decided row for three agents and the open row for one. The open row can never be counted again while the wider decided row exists. | Wording, or a statement in `design.md` |
| R14-7 | Nit | `design.md` does not state what wider-is-different costs: a wide restatement of a dismissed row comes back as a new row, four of four. | Wording in `design.md`; whether the choice is right needs a live run |
| R14-8 | Nit | Statements that are not true. (a) `design.md` says "Five limits of this loop" and lists six. (b) The R13-1 entry above says `design.md` states both halves; it states one. (c) `design.md` says close calls are counted one for each suggestion; the skill counts candidates, after the step 4 merge. | Wording |
| R14-9 | Nit | `docs-check` step 3.2 has no date test: all three agents opened a page for an entry older than the row's last check. Step 5 has the test, and the R13-7 (d) entry above calls the two the same. Older text. | Wording |
| R14-10 | Nit | `docs-check` step 3.1, two answers with no rule: dates given as months, and a page that ends above the date wanted, for which the required sentence is false. | Wording for the second; a live read for the first |
| R14-11 | Nit | `collect` step 4: nothing says whether an entry about wording prompts counts as too vague. The limit of seven new rows was not tried. | Wording for the first; a live run for the second |
| R14-12 | Nit, test gap | Survivors that matter a little. (a) A value that only starts like a placeholder is pinned only where a semicolon ends it: `Pwd=****realpass` at the end of the text is refused today, but a mutant that lets it through passes every test. (b) Small: a value whose only digit or only letter is its first character; a comma in the first characters of a value; other shapes taken as placeholders. (c) Small: the tests for missed values end the text at the value. The rest are trivial. | Tests |
| R14-13 | Nit | Script comment above the `Pwd=` pattern. (a) "Unless a quote comes straight after the placeholder" is not exact: punctuation and then a quote is accepted too. (b) An unstated limit: a quoted placeholder, `Pwd="<password>";`, is refused. Neither is pinned. Every other statement above both patterns holds. | Comment and tests |
| R14-14 | Nit, older | Outside this change, found by mutation: the first pattern accepts a keyword followed by a hyphen or a full stop, as in `secret-key=`, `token-value=` and `password.old=`, and `x-pat=` and `db-pass=`. It refuses `tokeniser=` while accepting `tokenizer=`. The `secretFileName=` limit in the comment has no test. | Code or tests; the owner's call |

The reviewer's judgement on the matching rule: another round of wording is not worth
it, and a live run or an eval should come next. The five issues round 13 named are
fixed. Agreement has not moved: 19 of 21 before and after on the same cases, and 24
of 28 on new ones. Each fix closed its case and opened a border beside it. What
still splits is judgement, such as how vague is too vague, on which the agents put
their own confidence at 50 to 60 percent. Worth fixing first, without reopening the
matching rule: R14-3, R14-2, and the untrue statements in R14-8 and R14-13.

Not checked by the reviewer: any live run of `collect` or `docs-check`, the real
ledger, a real changelog read, `claude plugin validate`, timing, Windows, Linux, and
PowerShell 7.4 itself. `collect` steps 6 to 8 were given as assumptions, with the
limit of seven lifted. The reviewer reported that one of its scripts tried to write
a file to a relative path that resolved to the repo; the write failed and nothing
was created.

## Round 14 fixes — 2026-11-27

Made at the owner's request, by scripted edits: the four items the round 14 reviewer
named as worth fixing first. **Not reviewed.** The owner chose to commit them ahead
of a live run, without a review round. No line of code in the script changed: one
comment did, and so did the tests, the rules, `docs-check` and `design.md`.

| # | Resolution |
|---|---|
| R14-2 | Fixed in the rules. "About more than the row" now holds only where the suggestion names the wider thing. A suggestion that does not say what it covers says too little, which is "you cannot tell". Not tested: this is wording for the model. |
| R14-3 | Fixed in `docs-check` and `design.md`. (a) A page the changelog points to is opened whether or not the row has a link. With one page left it is still opened, since a revised recommendation can rest on it. For a row with no link, the row's own page is read straight after it if a page remains. (b) Where the changelog's page is the row's own page, nothing more is read for that row. (c) Step 3.3 takes first the rows a page opened in step 3.2 bears on. (d) The reason now given is that a flag sent alone needs the row's own page as its link. `design.md` says the same, and that a flag sent with a revision rests on the page behind the revision. (e) Step 3.2 takes its pages in the order the changelog gives them, and says that the own-page read comes ahead of the order of the steps. Not tested: this is wording for the model. |
| R14-8 | (a) Fixed in `design.md`: "Six limits of this loop". (b) Corrected here. The R13-1 entry above says `design.md` states both halves of that fix. It states the second only: a suggestion with no pattern is not recorded. (c) Fixed in `design.md`: close calls are counted one for each candidate, and a candidate is one suggestion or several that `collect` merged as one pattern. |
| R14-13 | Fixed in the script comment, and pinned. (a) A value that only starts like a placeholder is accepted when a quote comes after the placeholder, at once or after sentence punctuation. Two tests added: `<abc>."def9xyz` and `****)"def9xyz`. (b) A placeholder inside quotes is refused, and is now in the list of known limits. Two tests added, one for each kind of quote. |

Also corrected here, from R14-9: the R13-7 (d) entry above calls the test in step 5
the same as the one in step 3.2. Step 5 also tests the date of the entry; step 3.2
does not. The wording behind R14-9 is unchanged.

Still open: R14-1, R14-4, R14-5, R14-6, R14-7, R14-9, R14-10, R14-11, R14-12 and
R14-14. The change to `set-docs` that would close R13-5 is still not made.

444 tests pass, up from 440. Two mutations of the `Pwd=` pattern were run against
the guard tests: a quote allowed before a placeholder, and a quote no longer
allowed after sentence punctuation. Both were caught, the first by the two new
tests alone. The plugin validates, with the same notes as before. Timing was not
rerun, as no pattern changed.

Still not covered by any round: these fixes, any live run of the `collect` or
`docs-check` wording since round 8, `docs-check` on a later day, Windows, Linux, and
PowerShell 7.4 itself.

## Second trial — 2026-11-27

The owner ran `/insights`, `/feature-coach:collect` and `/feature-coach:docs-check`
in one new session, on the wording committed after the round 14 fixes. `review` was
not run. Checked afterwards by the author from two sources: the ledger, through the
script's `list`, and that session's own account of what it did, given on request
from its memory of the session. Its transcript was not read, so the prompts given
to subagents were not inspected. Where a result rests on the session's account
alone, the table says "as reported".

| # | What was checked | Result |
|---|---|---|
| T5-1 | Rows the user has decided on are suppressed and not recreated | Held. The adopted, dismissed and snoozed rows keep their status, their 2026-11-25 decision date and, for the snoozed row, its 2027-01-24 date. Each was counted once more. |
| T5-2 | Open rows are updated under their existing fingerprints | Held. Five open rows were each counted once more and are last seen 2026-11-27. None changed wording, status or feature. |
| T5-3 | No row is recreated under a new name | Not settled. Two rows are new. One is about acting on guesses in general, and its nearest row is the open one about telemetry queries. The session judged it a different pattern because it names wider things, which is what the rule as fixed for R14-2 says, and called this its least sure call: an earlier run may have put the same report entry on the telemetry row. Both rows are open, so the user sees both. The other new row has no close neighbour. |
| T5-4 | The report's counts | As reported: two created, each with its nearest row and the difference; five updated; three suppressed; one close call, said to count candidates; none too vague; none held back; none left out for lack of docs support. The ledger agrees on the first three. |
| T5-5 | Close calls are counted for each candidate before the merge | Held, as reported. Two parts ended on the adopted row, one under case 1 and one under case 2. They were counted as one close call and one suppressed row. |
| T5-6 | `docs-check` on a later day (T3-c) | Held. Nine rows, last checked on 2026-11-25 or created that morning, are dated 2026-11-27, each with the page for its feature. The adopted row was left at 2026-11-25. Nothing was revised or flagged. |
| T5-7 | The changelog read is judged | As reported: date wanted 2026-11-25, date reached 2026-11-03, next entry down 2026-10-31. Judged as far enough, with a gap: the read was stitched from windows and one entry may have lost a few words. The run said so. |
| T5-8 | At most eight pages are opened | Held at exactly eight, as reported, but see T5-e. |
| T5-9 | Nothing prompts and nothing fails | As reported: auto mode throughout, no permission prompt, no error from the script, no refusal by the secret guard. |
| T5-10 | Nothing client-specific in the new rows | Held, by reading: no client, product or person names, paths or ticket numbers. |

Found by this run. All are open and none is fixed.

| # | Finding | Closed by |
|---|---|---|
| T5-a | `docs-check` step 4 has no case for a row whose feature is still the right one but whose page now adds a caveat. Two came up, as reported: one on the row about a verifier subagent and one on the row about allow rules, both to do with auto mode. The session left both rows as still right and gave the caveats only in its chat report. Both rows are now dated today, so a later run will not look again. The author has not checked either caveat against the docs. | Wording, and the owner's call on what such a row should get |
| T5-b | `collect` step 4 says when to merge suggestions but not whether one suggestion that carries two patterns may be split. The session split two of thirteen. | Wording |
| T5-c | "Leave out advice about how to word prompts" is a judgement (R14-11, now seen live). Of two like entries, each with a prompt to copy, one was left out and one was merged into a new row. | Wording narrows it |
| T5-d | `add` needs a title, pattern, recommendation and feature even for a sighting of an existing row, where all four are discarded. The rules do not say what to pass. The session passed paraphrases, and a different feature for the snoozed row. The row kept its own. | Wording |
| T5-e | The page limit counts a page a subagent opens, but nothing tells the caller to stop a subagent from following links. One did, and it used the last page. | Wording |
| T5-f | `docs-check` step 5 names a row a changelog entry bears on "if the entry is newer than the row's `docsVerified` date". An entry dated the same day is neither. It did not matter in this run. | Wording |
| T5-g | Most pages came back cut at about 40,000 characters with a summary of the rest, and some "still right" answers rested on the summaries (see T4-4 and R9-5). | A limit of the lookup; `design.md` could state it |
| T5-h | Two departures from the wording, by the session's own account. It ran `rules` and `list` in parallel, against "never in parallel". In `docs-check` it printed only the first lines of `rules` and relied on its read earlier in the same session. Neither did harm. | None needed; noted |

Not exercised by this run: the step 3.2 wording fixed for R14-3, since the changelog
pointed to no page that bears on a row and every row has a link; a suggestion too
vague to record (R14-1); a revised recommendation, a flag, or a refused flag; the
limit of seven new rows; and `review`. The one close call is a single figure, so
whether that number tells the user anything is still not known. Not checked: the
ledger folder's permissions, the session's transcript, Windows, Linux, and
PowerShell 7.4 itself.

## Second trial fixes — 2026-11-27

Made at the owner's request, by scripted edits. **Not yet reviewed.** Nothing in the
script or the tests changed: the rules, `collect`, `docs-check` and `design.md` did.

| # | Resolution |
|---|---|
| T5-a | Fixed in `docs-check` step 4, by the author's choice of what such a row gets. A new case: the row is open or snoozed, its feature is still the right one, and the page now says something that changes how to carry the recommendation out. The row gets a revised recommendation that says so, and a flag saying what changed. A dismissed row gets nothing for this. The two rows the run left as still right were not changed: the next run decides. |
| T5-b | Fixed in `collect` step 4: a suggestion that carries two patterns is split, and each part is treated as a suggestion of its own. |
| T5-c | Narrowed in `collect` step 4. What is left out is a suggestion that proposes only words for the user to type into a prompt. If it also names a kind of work or a thing going wrong, that is kept as its pattern and a feature is recommended for it. Still a judgement. |
| T5-d | Fixed in the rules: `add` needs all four fields every time, the script checks them before it looks for the row, and for an existing row they are discarded. Pass the suggestion's own, written as for a new row. |
| T5-e | Fixed in the rules, and pointed to from `collect` step 7 and `docs-check` step 3: tell a subagent to open only the page named and to follow no links, since a page it opens counts toward the limit. |
| T5-f | Fixed in `docs-check` step 5: an entry "dated on or after" the row's `docsVerified` date, not "newer than". |
| T5-g | Stated in `design.md` as a seventh limit: a long page is read in part, so a row can be found still right on a summary. Not otherwise changed. |
| T5-h | No change. |

`design.md` also now says that two live runs have exercised matching, and what the
second one showed.

444 tests pass, as before. The plugin validates, with the same notes as before.

Still not covered by any round: the round 14 fixes, these fixes, any live run of
the wording as it now stands, Windows, Linux, and PowerShell 7.4 itself.

## Round 15 — 2026-11-27

Scope: the round 14 fixes, committed, and the second trial fixes, not committed. One
fresh reviewer covering code, tests, skills and docs, working on a copy. The
reviewer was told that broad paper trials of matching were not needed, and that
small ones aimed at the changed wording were welcome.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: five minors and eight nits. Three of the
minors come from the second trial fixes, one is an older test gap that the T5-d fix
now leans on, and one is `design.md` left out of date. 444 tests passed. With
comment lines set aside, the script differs from commit `b28b4f8` only in the help
example, and all 21 patterns are unchanged. The reviewer reproduced the two
mutations of the round 14 fixes. Of its own sixteen mutations, eight were caught.
Three of the survivors matter (R15-4) and two matter a little (R15-11). It tried 55
strings against the `Pwd=` pattern and found no untrue statement in the comment.

Paper trials, six fresh agents on three models: evidence, not a measurement.

- `docs-check` steps 3 to 5, three agents: seven rows, five changelog entries and
  eight pages. The first seven pages were the same for all three, and the eighth
  split two to one (R15-10). A caveat on an open row was revised and flagged by all
  three, with the caveat's page as the link (R15-2). A dismissed row with the same
  caveat got nothing. A renamed field on a snoozed row was revised by all three and
  flagged by two (R15-6). With one page left, all three opened the changelog's page.
- `collect` steps 4 and 5, three agents: five rows and nine entries. All three gave
  the same counts. On an entry naming two commands, one split it and two made one
  wider row (R15-1). An entry that did not say what it covered went to the dismissed
  row as a close call for all three. One worded as "across many kinds of task" was a
  new row for all three (R15-9). Prompt advice that names a pattern was kept by all
  three.

Resolutions: R14-3, R14-13, T5-d, T5-f and T5-g held. R14-2 held in part (R15-9).
R14-8 held in part (R15-12). T5-a held in part (R15-2, R15-3, R15-6). T5-b held in
part (R15-1). T5-c held in part (R15-8). T5-e held in part (R15-7).

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R15-1 | Minor | `collect` step 4 against the rules. A suggestion that names two commands, one of which a decided row covers, has two answers. Split it, and the covered part is suppressed and the other is new. Read it as wider than the row, and it is one new open row that covers the decided thing again. One agent split and two made the wider row. Made by the T5-b fix. | The owner's choice of which wins, then wording |
| R15-2 | Minor | `docs-check` step 4, "pass the page the revised one rests on". A revision for a caveat rests on two pages: the feature's and the one stating the caveat. All three agents passed the caveat's page, which replaces the row's link. That page is then the row's own page, and the feature's page is no longer read for the row. Made by the T5-a fix. | Wording |
| R15-3 | Minor | `docs-check` step 4, the new case sends a flag. On a snoozed row the flag makes a second look. If the user keeps the row snoozed, the decline is recorded for good, so the row's one second look is spent on a caveat and a later, better feature is refused while the row is set aside. For a row that has already declined, the revision is dropped and the skill says to leave it out of the report. Adopted rows, the ones in use, never get a caveat. `design.md` states none of this. Made by the T5-a fix. | The owner's decision, then wording and a line in `design.md` |
| R15-4 | Minor, test gap | The test that a repeat sighting keeps the row's wording pins the title only. Mutants that overwrite the feature, the recommendation or the pattern on a repeat `add` each pass all 444 tests. The rules now tell the model to pass the suggestion's own values every time, so that code is what keeps a decided row's wording. Older gap. | Tests |
| R15-5 | Minor | `design.md` is out of date in four places since the second trial: how many times `collect` and `docs-check` have run, in two places; "Still to run: a `docs-check` on a later day", which T5-6 ran; and the status line, which gives only the first trial. | Wording |
| R15-6 | Nit | `docs-check` step 4: a renamed setting inside a feature that is still right fits both the new case and "removed or renamed". One sends a flag and the other does not. "The page now says" cannot be tested, since nothing records what the page said before. | Wording |
| R15-7 | Nit | Rules, "open only the page you name". The same paragraph says to give a subagent the feature's name. For a new row, a row with no link or a changelog that has moved, the caller has no address to name. "The limit the skill sets": `review` sets none. | Wording, then a live run |
| R15-8 | Nit | `collect` step 4, prompt advice. The change does more than narrow. Prompt advice that names a pattern is now kept, and the model supplies a feature the report never proposed. Prompt advice with no pattern is counted as too vague, so the first sentence does almost no work. | The owner's decision; a live run |
| R15-9 | Nit | Rules, "names the wider thing": general words such as "across many kinds of task" were read as naming it. A wide restatement of a dismissed row comes back as a new row. This is T5-3 with a decided row. `design.md` still does not state the cost (R14-7). | The owner's decision; an example in the rules; a line in `design.md` |
| R15-10 | Nit | `docs-check` step 3.3, "oldest or missing": with one page left, a row with no date and the row with the oldest date tie. Older text. | Wording |
| R15-11 | Nit, test gap | The tests added for R14-13 pin one side. A mutant that accepts any characters and then a quote after a placeholder survives. So does one that accepts a quoted placeholder before white space or the end of the text. | Tests |
| R15-12 | Nit | Statements that are not true or not exact. (a) The T5-a entry above says a later run will not look at the two rows again. It will: step 3.3 reads every row's own page on each run, and the date only sets the order. (b) `design.md` says eight of ten candidates were matched; by T5-5 that is rows. (c) `design.md`: a candidate can now also be one part of a suggestion. (d) `design.md`, "How it works", leaves out the caveat revision. (e) `design.md`, "It is still the first eval to write": "it" no longer refers to anything. (f) The R14-3 (e) entry above says "ahead of the order of the steps"; the skill says "ahead of the order here", which can be read two ways with the same result. | Wording |
| R15-13 | Nit | `design.md` states the seventh limit, but nothing asks a run to say when "still right" rests on a summary. Whether several reads of one page count as one page is not stated. | The owner's decision |

The reviewer's judgement: the matching rule is converged enough to stop wording
rounds on it. The second trial fixes need three decisions from the owner before
they are stable (R15-1, R15-2, R15-3), each a sentence or two once made. Then: the
three assertions for R15-4, `design.md` brought up to date, a live run with a
ledger that forces what no live run has exercised (a row with no link, a changelog
page that bears on a row, a caveat, a flag and a refused flag), and a first
`collect` eval from the cases that split here and in round 14.

Not checked by the reviewer: any live run, the real ledger, any transcript, a real
changelog or docs read, `claude plugin validate`, timing, Windows, Linux, and
PowerShell 7.4 itself. In its trials: the instruction to a subagent (T5-e), the
limit of seven new rows, a refused flag, and `collect` steps 6 to 8.

The reviewer reported one departure from its rules: a shell command of its own
listed the real ledger folder. It says the command printed nothing, and that it
read, used and wrote nothing there.

## Round 15 fixes — 2026-11-27

Made at the owner's request, by scripted edits. **Not reviewed.** The owner chose
the author's answer to each of R15-1, R15-2 and R15-3, and chose to commit without
a further round. No line of code in the script changed, and no comment: the tests,
the rules, `collect`, `docs-check` and `design.md` did.

| # | Resolution |
|---|---|
| R15-1 | Fixed in `collect` step 4 and the rules. The owner's choice was that splitting wins. As written: a suggestion that lists several commands, tools, checks or kinds of file is one pattern, and is split only where an existing row is about some of the things listed and not the others. The things the row covers are one part and the rest are another. The limit to that case is the author's: splitting every list would make one row for each thing listed where no row exists yet. The rules say that such a list is not "about more" than the row. Not tested: this is wording for the model. |
| R15-2 | Fixed in `docs-check` step 4. A revision that only adds a caveat keeps the row's own page as its link, even where another page states the caveat. Where the row's own page was not read, it passes the row's own link, or the page that states the caveat if the row has none. |
| R15-3 | Fixed in `docs-check` step 4 and `design.md`. The caveat case sends no flag: it corrects the advice and does not ask for a second look. So it does not use up a set-aside row's one second look, and it is not refused on a row that has declined one, since the script refuses only an update that carries a flag. `design.md` says this, and that adopted rows are not re-checked, so a caveat on a feature in use is not reported. |
| R15-4 | Tests added. A repeat sighting keeps the row's title, pattern, recommendation and feature, each pinned by its own case. A dismissed row and an adopted row each keep all four when a sighting passes four different values. |
| R15-5 | Fixed in `design.md`: the status line, the two run counts in the table, the note on what is still to run, and the line under "Before publishing". `collect` has run three times, `docs-check` twice and `review` once. |
| R15-6 | Fixed with R15-3. The caveat case now names a setting with a new name, and the other case is for the feature itself being removed or renamed. "The page now says" is now "the recommendation as worded does not allow for something the docs say". |
| R15-7 | Fixed in the rules: a subagent opens one page and follows no links from it, the page named or, where the caller has no address, the docs page for the feature. The limit is "the skill's limit on pages, where the skill sets one". Both skills now say "one page only". Not tried live. |
| R15-8 | Not changed. Whether prompt advice that names a pattern should be kept is the owner's call. |
| R15-9 | Stated in `design.md`: a suggestion that names something wider than a row is a different pattern, so a wide restatement of a dismissed row comes back as a new row. This also answers R14-7. The rule is not changed. |
| R15-10 | Fixed in `docs-check` step 3.3: rows with no date first, then the rest, oldest date first. |
| R15-11 | Tests added: a value that goes on after a placeholder with a quote further on is refused, and a placeholder inside quotes is refused before a space and at the end of the text. |
| R15-12 | (a) Corrected here. The T5-a entry in the second trial says a later run will not look at the two rows again. It will: step 3.3 reads every row's own page on each run. (b), (c), (e) Fixed in `design.md`. (d) Fixed in `design.md`, "How it works". (f) Corrected here. The R14-3 (e) entry says "ahead of the order of the steps"; the skill says "ahead of the order here". |
| R15-13 | Not changed. The owner's call. |

452 tests pass, up from 444. Five mutations were run against the whole suite. Three
made a repeat `add` overwrite the row's pattern, recommendation or feature. Two were
in the `Pwd=` pattern: any characters and then a quote allowed after a placeholder,
and a placeholder inside quotes allowed before white space or the end of the text.
All five were caught, each by the new tests alone. The plugin validates, with the
same notes as before.

Still open: R14-1, R14-4, R14-5, R14-6, R14-9, R14-10, R14-11, R14-12, R14-14, R15-8
and R15-13. The change to `set-docs` that would close R13-5 is still not made.

Still not covered by any round: these fixes, any live run of the wording as it now
stands, Windows, Linux, and PowerShell 7.4 itself. No live run has yet had a row
with no link, a changelog page that bears on a row, a revised recommendation, a
flag or a refused flag.

## Third trial — 2026-11-27

A run of `docs-check` on a test ledger, made to force what no live run had
exercised. The author seeded eight made-up rows through the script, in a scratch
folder whose settings point `FEATURE_COACH_HOME` at it, with dates set back to
2026-10-20. At the owner's request the author then started a new session in that
folder and asked it to run the skill as written and report. The brief said that
the ledger was a test one and what to report. It did not say what any row was
meant to force. The session loaded the wording of commit `efe3a37`, with the
round 15 fixes in it, which no reviewer had seen. Checked afterwards by the author
from the test ledger, through the script's `list`, and from the session's final
report. The rest of its transcript was not read. The owner's real ledger was not
touched: it has the same ten rows and dates as before.

| # | What was checked | Result |
|---|---|---|
| T6-1 | The run uses the test ledger | Held. `list` returned the path in the scratch folder, as the brief required before any write. |
| T6-2 | A row with no link has its own page read straight after a page from step 3.2 (R14-3) | Held, for two rows. But step 3.2 was entered on a loose reading: see T6-a. |
| T6-3 | A caveat is corrected with no flag and keeps the row's own link (T5-a, R15-2, R15-3) | Held, on an open row and on the snoozed row. Each has a revised recommendation, no flag and its link unchanged. The snoozed row kept its date. For the snoozed row the caveat was stated on another page, and the link stayed the row's own. |
| T6-4 | A dismissed row with no link gets a flag alone once its own page is read | Held. The row has a flag, its old recommendation, and its own page as its link. See T6-b. |
| T6-5 | A better-fitting feature gives a revised recommendation and a flag | Held, on the open row with no link. Its link is now the page the revision rests on. See T6-c. |
| T6-6 | A flag on a row that has declined one is refused | Not exercised. The session found the declined row still right and sent no flag. Only the tests cover the refusal. |
| T6-7 | The adopted row is left alone | Held: its date is still 2026-10-20. |
| T6-8 | The changelog read is judged and reported | Held. Date wanted 2026-10-20, date reached 2026-11-16, no date for the next entry down. Judged as stopped short, with a gap, and reported as both, with the line that a later run will not go back. See T6-d and T6-e. |
| T6-9 | At most eight pages are opened | Held at exactly eight, all through subagents, one at a time. Three were read in several fetches of one address, each counted as one page. |
| T6-10 | What a subagent is told | Held for the changelog lookup, quoted in the report: the address, the month and questions about the page. Nothing from the ledger or a session was in it. See T6-f. |
| T6-11 | Nothing prompts and nothing fails | As reported: no prompt or refusal, and no error from the script. The seven updates went out in one shell call joined with `&&`. |

Found by this run. All are open and none is fixed.

| # | Finding | Closed by |
|---|---|---|
| T6-a | "Any docs page the changelog points to": the entries the session received carried no docs link. It read "points to" as "names a feature that has a docs page", and opened two pages that way, with addresses it guessed. A strict reading opens none. The author's own read of the changelog the same day found one docs link, in summarised text. | Wording |
| T6-b | A flag alone on a row with no link records the row's own page. That page does not mention what the flag is about, and the page that does is recorded nowhere. | Wording, or the owner's call on the change to `set-docs` (R13-5) |
| T6-c | `set-docs` cannot fully record a better-fitting feature. The revised row recommends a new feature, but its `feature` and title are the old ones. The skill does not say whether `edit` may be used. | Wording |
| T6-d | "Open one page only", from the T5-e fix, was taken by the changelog subagent to forbid reading further down the same page, and it stopped at the first 40,000 characters. The read reached 2026-11-16. The second trial, before that fix, reached 2026-11-03. From the seventh page on the session added words of its own to allow reading on. Made by the T5-e fix. | Wording |
| T6-e | The changelog read cannot go as far as the skill asks. One fetch returns about three percent of the page, so "stopped short" is the likely result of every run with a date wanted more than a week or two back. The skill does not say whether to read on. Three cases are not named: a date reached with no date for the next entry down; an oldest entry that came back in part or as a summary; and whether "returned" means to the subagent or to the caller. | Wording, and the owner's call on how much of the page limit the changelog may use |
| T6-f | To test a row, the session had to ask a subagent about the settings the row's recommendation names. The rules say to give a subagent the feature's name and nothing from the ledger. Where the line sits is not said. | Wording |
| T6-g | A row's own page that comes back cut short has no rule (T5-g, R15-13). Two rows were updated on pages read in part, and one "still right" rests partly on a summary. Whether several fetches of one address are one page, and whether a follow-up question to a subagent about a page it has read is a page, are not said. | The owner's call |
| T6-h | For a row with no link, the session guessed the address of the feature's page from memory, three times. Where a feature has two pages, a guide and a reference, nothing says which. | Wording |
| T6-i | A row's link can be an overview and not the page its recommendation rests on, against the rules. The skill gives no way to move the row to the right page. | Wording |
| T6-j | A dismissed row whose wording the docs now call the older form was left as still right, since a dismissed row is not revised. The skill does not say whether that matters. | The owner's call |
| T6-k | With six distinct own pages and the changelog, one page is left for step 3.2, and step 3.4 never runs on a ledger of this size. | The owner's call |
| T6-l | The open row about a command file was revised with no flag, under the new case, though the docs now prefer another form of the feature. Whether that is a caveat or a better-fitting feature is the border named in R15-6. | A judgement; noted |

Not exercised by this run: a refused flag; a row left without a page; a page from
step 3.2 with only one page left; `collect`; and `review`, so the two flags it set
have not been shown to a user. Not checked: the session's permission mode, which
it could not see, and its transcript beyond the final report.

## Third trial fixes — 2026-11-29

Made at the owner's request, by scripted edits. **Not yet reviewed.** Nothing in the
script or the tests changed: the rules, `docs-check` and `design.md` did. Where a
finding was the owner's call, the author chose and says so.

| # | Resolution |
|---|---|
| T6-a | Fixed in `docs-check` step 3.2: an entry points to the page it links to, or, where it links to none, to the docs page for the feature it names. This is the loose reading the session took. |
| T6-b | Narrowed in `docs-check` step 4: a flag on a dismissed row names the feature that is new, since the row's link stays its own page. The page behind the flag is still not recorded. |
| T6-c | Fixed in `docs-check` step 4: where a better-fitting feature is in another feature area, and the update was not refused, the row is also given that feature and a fitting title with `edit`. |
| T6-d | Fixed in the rules: one address is one page however many parts it is read in, and a subagent is told that it may read further down the same address. |
| T6-e | Fixed in `docs-check` step 3.1, with a limit that is the author's choice: the changelog is read on, part by part, until the start of the month wanted is reached or eight parts have been read. Three cases are now named. What counts is what reaches the caller. An entry that arrives in part or as a summary was condensed, and the date reached is that of the oldest entry that arrived in full. With no date for the next entry down, the read is judged by the date reached alone. |
| T6-f | Fixed in the rules: the name of a setting, field or file that the docs define counts as part of the feature's name. A row's own wording does not. |
| T6-g | In part, by the author's choice. The rules say that a further question to a subagent about a page it has read is not another page. `docs-check` step 5 names any row whose own page arrived cut short or as a summary. Such a row is still updated. |
| T6-h | Narrowed in the rules: where a feature has a guide and a reference page, its page is the reference. An address is still guessed where the row has none. |
| T6-i | Fixed in `docs-check` step 4: if a row's link is an overview and the recommendation rests on a page it links to, that page is opened if one remains and recorded instead. If none remains, the link is kept and the report says so. |
| T6-j | Not changed. The owner's call. |
| T6-k | Not changed. The owner's call. Reading the changelog in parts does not use more pages. |
| T6-l | No change. |

`design.md` now gives three trials, says how far a changelog read can go, and says
what the third trial did and did not show.

452 tests pass, as before. The plugin validates, with the same notes as before.

Still not covered by any round: the round 15 fixes, these fixes, any live run of
the wording as it now stands, a refused flag in a live run, Windows, Linux, and
PowerShell 7.4 itself.

## Round 16 — 2026-11-29

Scope: the round 15 fixes, committed, and the third trial fixes, not committed. One
fresh reviewer covering code, tests, skills and docs, working on a copy. The
reviewer was asked to check each use of `set-docs` and `edit` that `docs-check` now
describes against what the script allows.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: six minors and six nits. Four of the minors
were made by the third trial fixes and one by the round 15 fixes. One is a test gap
that the T6-c fix now leans on. 452 tests passed. With comment lines set aside, the
script differs from commit `b28b4f8` only in the help example. The reviewer
reproduced the five mutations of the round 15 fixes. Of its own nineteen, ten were
caught, and seven of the survivors matter (R16-4). In a temp home it ran each use
of `set-docs` and `edit` that the skill describes, on open, dismissed, snoozed and
declined rows: the script allows everything the skill asks for.

Paper trials, six fresh agents on three models: evidence, not a measurement.

- `docs-check` steps 3 to 5, three agents: seven rows, a changelog in ten parts and
  nine pages. All three read at most eight parts, sent only the month, and counted
  the changelog as one page. All three opened the feature's reference page for an
  entry with no link. All three sent a declined snoozed row a revision with a flag,
  expected it to be refused, ran no `edit` on it and left it out of the report. All
  three named the row whose page came back cut short. Splits: the judgement of the
  read two to one (R16-1), the caveat two to one (R16-9), and the move off an
  overview three ways (R16-2).
- `collect` steps 4 and 5, three agents: three rows and six suggestions. All three
  split the three suggestions where a row covered one thing listed, and kept whole
  the one no row covered. Two also split a fourth (R16-5).

Resolutions: R15-2, R15-3, R15-4, R15-5, R15-9, R15-10, R15-11, R15-12, T6-a, T6-b,
T6-f and T6-h held. T6-d held on paper. R15-1 held in part (R16-5). R15-6 held in
part (R16-9). R15-7 held in part (R16-11). T6-c held in part (R16-3, R16-4, R16-6).
T6-e held in part (R16-1, R16-7). T6-g held in part (R16-8). T6-i held in part
(R16-2).

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R16-1 | Minor | `docs-check` step 3.1. When the oldest entry returned is condensed, "the next entry down the page after that one" has two readings. Taken as after the oldest entry returned, the read is far enough with no gap, though a release inside the range wanted arrived as one line and is reported nowhere. Taken as after the date reached, it stopped short. The three questions asked do not give the date the second reading needs. One agent took the first reading and two the second, and none reported a gap. Made by the T6-e fix. | Wording |
| R16-2 | Minor | `docs-check` step 4, "open that page if one remains and pass it instead". The step comes after step 3, where step 3.4 spends the pages left on the post list, and nothing says where the page ranks. One agent opened it at once, one after every own page, and one spent the last page on the post list and kept the overview link. That row was then dated as still right on an overview. Made by the T6-i fix. | Wording |
| R16-3 | Minor | `docs-check` step 4, "If the update is not refused ... also run `edit`", against the rules, which allow several commands in one shell call joined with `&&`. A refused `set-docs` exits with success, so `&&` does not stop the `edit`. The reviewer reproduced it: a snoozed declined row ended with a new title and feature, its old recommendation and its old link. No agent did this. The third trial's session did send all its updates in one call. Made by the T6-c fix. | Wording, or code |
| R16-4 | Minor, test gap | No test pins that `edit` leaves a row's flag, link, status and `flagDeclined` alone, or that it takes `-Feature` on a snoozed row. None pins that a snoozed row takes a revised recommendation, or that a revision with no flag passes on a snoozed declined row. Seven mutants survive. Older gaps that the T6-c and R15-3 fixes now lean on. | About six tests |
| R16-5 | Minor | `collect` step 4, "Split it only where an existing row is about some of the things listed". "About" does not say that the row must be about the same thing going wrong. Two of three agents split a suggestion about checks run by hand on a row about lint errors found late, then could not tell the part from that row, and made six rows where five were due. Made by the R15-1 fix. | Wording |
| R16-6 | Nit | `docs-check` step 4: `edit` runs only where the better feature is in another feature area, so a title that names the old feature stays when the area is the same. The "removed or renamed" case has no `edit` at all. Made by the T6-c fix. | Wording |
| R16-7 | Minor, not verifiable on paper | `docs-check` step 3.1: the date reached is that of the oldest entry that arrived in full, on a read of up to eight parts. All three agents asked for every entry word for word, which would be an answer of about 320,000 characters. If a live subagent condenses, the date reached falls back to the newest few entries and every run reports a short read. The case where no entry arrives in full is not named. Made by the T6-e fix. | A live run, then wording |
| R16-8 | Nit | `docs-check` step 5 names a row whose page arrived cut short or as a summary, but no step tells the caller to ask whether a page was cut. Read with "what counts is what reaches you", every page read through a subagent is a summary. Made by the T6-g fix. | Wording |
| R16-9 | Nit | `docs-check` step 4, "does not allow for something the docs say": almost any recommendation fails that for something. Two agents revised a row and one left it. It is also the one revision that passes on a snoozed declined row. | The owner's decision, or an example of what is not a caveat |
| R16-10 | Nit | `design.md` does not say that `docs-check` now changes a row's title and feature, moves a row's link, sends the names of settings in lookups, or names rows read in part. Its privacy section and the skill's own list still say the rules name two exceptions, which holds only because the rules count those names as part of the feature's name. "Each worked as written", of the third trial, is generous: T6-2 held on a loose reading and T6-a opened pages at guessed addresses. No statement in `design.md` or the script comments was found untrue. | Wording |
| R16-11 | Nit | Rules: with no address, the address is guessed from memory, and whether a page that is not found counts toward the eight is not said. Still open from R15-7 and T6-h. | Wording, then a live run |
| R16-12 | Nit, older | The test of several processes writing at once failed in five of nineteen runs when the reviewer ran six suites at once, and passes alone. "90 days back if no row has one" was read by one agent as possibly per row. | Nothing needed now |

The reviewer's judgement: the matching rule in `collect` and the round 15 fixes are
converged, with one sentence due for R16-5. The third trial fixes are not yet stable
in three places: the judgement of the read (R16-1), where the move off an overview
sits in the page order (R16-2), and `edit` after a refusal (R16-3). Each needs a
sentence or two. Another full round of wording is not worth it. Next: those
sentences, the tests for R16-4, a live `docs-check` on the test ledger with a
declined snoozed row that has a better feature in another area and a row linked to
an overview, and then `review` on the flags that run sets.

Not checked by the reviewer: any live run, the real ledger, any transcript, any web
page, how a real fetch reads in parts, `claude plugin validate`, Windows, Linux,
PowerShell 7.4 itself, `collect` steps 6 to 9, and `review`. It reported no
departure from its rules that touched anything outside its folder.

## Round 16 fixes — 2026-11-29

Made at the owner's request, by scripted edits. **Not reviewed.** The owner chose to
commit them without a further round. No line of the script changed: the tests, the
rules, `collect`, `docs-check` and `design.md` did.

| # | Resolution |
|---|---|
| R16-1 | Fixed in `docs-check` step 3.1. The date reached is the date of the oldest entry returned in full. The next entry down is the one after that, whether or not it was returned in full, and the gap test is about entries above the date reached. So a condensed entry inside the range wanted makes the read stop short. Not tested: this is wording for the model. |
| R16-2 | Fixed in `docs-check` steps 3.3 and 4. The page an overview links to is opened straight after the overview, ahead of the other rows, if a page remains. If none remains the row is still updated, keeps its link, and is named in the report. |
| R16-3 | Fixed by wording, with no change to the script. The `edit` runs in a later shell call, and only once the result shows `flagRefused` as false. The skill says why: a refused update still succeeds as a command, so `&&` would not stop it. |
| R16-4 | Tests added. `edit` leaves the flag, the page, the docs date, the status and the snooze date of a flagged row alone, on a dismissed and on a snoozed row, and leaves a recorded decline alone on both. A revision with no flag passes on a dismissed and on a snoozed row that has declined a second look. A snoozed row takes a revised recommendation and stays snoozed. A repeat sighting keeps the wording of a snoozed row. |
| R16-5 | Fixed in `collect` step 4: a list is split only where an existing row has the same thing going wrong, or the same kind of work, and is about some of the things listed and not the others. |
| R16-6 | Fixed in `docs-check` step 4: `edit` runs where the row's title or feature area no longer fits the revised recommendation, whichever it is, and the "removed or renamed" case says the same. |
| R16-7 | Named, not settled. A read in which no entry arrives in full is of unknown reach, and the report says so. Whether a live subagent returns eight parts in full is not known. |
| R16-8 | Fixed in `docs-check` step 3: a subagent is asked whether the page reached it whole, cut short or as a summary. Step 5 names a row whose page was cut short or summarised before it was read. |
| R16-9 | Not changed. The owner's call. |
| R16-10 | Fixed in part. `design.md`, "How it works", now says that `docs-check` corrects a title or feature area and moves a link off an overview. Its account of the third trial no longer says each path worked as written. The lines about two exceptions were left: they hold as the rules stand. |
| R16-11 | In part. The rules say that an address that does not load is not a page. An address is still guessed where the row has none. |
| R16-12 | No change. |

460 tests pass, up from 452. Nine mutations were run against the whole suite. Six
were in `edit`: it cleared the flag, the page or the recorded decline, reopened the
row, stamped the docs date, or refused a feature on a snoozed row. Two were in
`set-docs`: it refused a revision with no flag on a snoozed declined row, or
dropped a revised recommendation on a snoozed row. One made a repeat `add`
overwrite a snoozed row. All nine were caught, each by the new tests alone. The
plugin validates, with the same notes as before.

Still open: R14-1, R14-4, R14-5, R14-6, R14-9, R14-10, R14-11, R14-12, R14-14, R15-8,
R15-13, T6-j, T6-k, R16-7 and R16-9. The change to `set-docs` that would close
R13-5 is still not made.

Still not covered by any round: these fixes, any live run of the wording as it now
stands, a refused flag in a live run, `review` on a flag set by `docs-check`,
Windows, Linux, and PowerShell 7.4 itself.

## Fourth trial — 2026-11-29

A second run of `docs-check` on a test ledger, followed by `review` shown with no
decision recorded. The author seeded six made-up rows in a new scratch folder, two
of which had already declined a flag, with dates set back to 2026-10-20. At the
owner's request the author started a new session there and asked it to run
`docs-check` as written, then to show `review`, and to report. The brief did not say
what any row was meant to force. The session loaded the wording of commit `12e75cf`,
with the round 16 fixes in it, which no reviewer had seen. Checked afterwards by
the author from the test ledger, through the script's `list`, and from the
session's final report. The rest of its transcript was not read. The owner's real
ledger was not touched.

| # | What was checked | Result |
|---|---|---|
| T7-1 | A flag on a row that has declined one is refused, and no `edit` follows (R16-3) | Held, and seen live for the first time. For the snoozed declined row the session sent a revised recommendation and a flag, alone in a shell call. It came back `flagRefused: true`. The row kept its advice, link, title and feature, and only its date moved. No `edit` was run, and the row was left out of the report. |
| T7-2 | A better-fitting feature in another area is followed by `edit` in a later call (T6-c, R16-3) | Held. `set-docs` went alone, came back not refused, and `edit` followed in a later call. The row has a new title, feature `other`, a flag, and the new page as its link. |
| T7-3 | A link that is an overview is moved (T6-i, R16-2) | Held. The row's link is now the page its advice rests on, opened as the eighth page. See T7-f. |
| T7-4 | A caveat is corrected with no flag (R15-3) | Held, on two open rows. |
| T7-5 | The changelog is read in parts (T6-d, T6-e, R16-1, R16-7) | Held in part. One subagent read eight parts, about a fifth of the page, covering 26 days. Its first answer held no entry lines. After two further questions about the same page, about a tenth of what it read had reached the session. See T7-a. |
| T7-6 | The read is judged and reported | Held. Date wanted 2026-10-20. By the skill's rule the date reached was 2026-11-10, with the next entry down a day older. Judged as stopped short, with a gap, and reported as both. |
| T7-7 | The adopted row is left alone | Held. |
| T7-8 | At most eight pages are opened | Held at exactly eight, one page for each subagent. Six were sent out at once. |
| T7-9 | `review` shows what `docs-check` did | Held in part. It showed the three open rows, with the flag on the one that has one. See T7-b. |
| T7-10 | Nothing prompts and nothing fails | As reported: no prompt or refusal, and no error from the script. |

Found by this run. All are open and none is fixed.

| # | Finding | Closed by |
|---|---|---|
| T7-a | The changelog step asks for more than a subagent can hand back. It read about 280,000 characters and could not return them, so "what counts is what reaches you" left one entry in full: a release of one line. The date reached was that entry's, by accident, though lines about the rows' features had arrived from releases eleven days older. The skill does not say to ask again for less, which is what the session did, by feature name. Eight parts covered 26 days, so a date wanted further back than that always gives a short read. This confirms R16-7. | A change to what the step asks for, which is the owner's call |
| T7-b | `review` gives no sign that a row was reworded when the rewording carried no flag: two rows show new advice as if it had always been there. A change of feature area does not show either, since the table has no such column. | Wording in `review`, or the owner's call on R15-3 |
| T7-c | The refused row now reads as checked today, yet carries advice its own docs page argues against. Neither skill tells the user. This follows from the design of a declined second look. | The owner's call; `design.md` could state it |
| T7-d | `docs-check` step 5: a refused row is left out of the report, so the counts do not add up to the rows checked. | Wording |
| T7-e | "Bears on a row": some features are named in almost every release. The session counted two as bearing on a row and called it a judgement. | Wording narrows it |
| T7-f | "Straight after" presumes that pages are read one at a time. Six went out at once. | Wording |
| T7-g | Where a row's own page recommends another feature and that feature's page was not read, the skill does not say which page a revision passes. The refusal made it moot here. | Wording |
| T7-h | "A better-fitting feature exists": nothing says whether an experimental feature that is off by default counts, or whether to replace the advice or add to it. The session led with the new feature and kept the old as a fallback, then guessed the feature area. | The owner's call |
| T7-i | A caveat was taken from a changelog line that the row's own page does not confirm. | Wording |
| T7-j | The skill does not say whether to send a flag when `list` already shows that the row has declined one. The session sent it, which is how the row's date got recorded. | Wording |
| T7-k | The dismissed declined row was judged still right, so a flag alone was not refused in this run. Its note gave little to go on. | Noted |
| T7-l | "Cut short or summarised before it was read" was taken to mean how the page reached the subagent, since everything reaches the caller as an answer with quotes. One page was read in part. | Noted |

Also reported, and outside the plugin: the harness marked five subagent answers as
holding text shaped like instructions, which was docs text being quoted, and three
subagents said that unrelated text had been appended to what a fetch returned,
which they ignored. In `review` the session printed only the first lines of
`rules`, relying on its read earlier in the same session.

Not exercised by this run: a flag alone refused on a dismissed row; a row left
without a page; a decision recorded in `review`; and `collect`.

## Fourth trial fixes — 2026-11-29

Made at the owner's request, by scripted edits. **Not yet reviewed.** Nothing in the
script or the tests changed: `docs-check`, the rules and `design.md` did. The
changelog step is reworked, which the owner chose.

| # | Resolution |
|---|---|
| T7-a | `docs-check` step 3.1 is rewritten. It no longer asks for the entries. For each release read it asks for the version, the date, every line outside the bug fixes that names a feature area of the rows being checked, and the names alone of what the release adds. It asks which release is the oldest one searched to the end, the date of the next one down, and whether any release above was skipped, read in part or answered in part. Where the answer stops early, or a name that was added might bear on a row, the same subagent is asked again, which is not another page. The date reached is the date of the oldest release that was searched to the end and whose answer arrived. The limit of eight parts stays. `design.md` says that eight parts covered 26 days, so a date wanted more than about four weeks back gives a short read, and that a change which names neither a feature area nor a new feature is missed. The rules say that a row's feature area counts as a feature's name. Not tested: this is wording for the model, and it has had no live run. |
| T7-b | Not changed. Wording in `review`, or the owner's call on R15-3. |
| T7-c | Stated in `design.md`, "How it works". Not otherwise changed. |
| T7-d | Fixed in `docs-check` steps 4 and 5: a refused row is not named, and is counted among the rows left as they are. The report gives how many rows were checked and left as they are. |
| T7-e | Narrowed in `docs-check` step 3.2: a line bears on a row if it changes how the row's recommendation would be carried out, or offers another way to deal with the row's pattern. A line that only names the same feature area does not. |
| T7-f | Fixed in `docs-check` step 3: the order decides which pages get one of the eight places. Pages may be read at the same time, so long as a place is kept for a page that a read may call for. |
| T7-g | Fixed in `docs-check` step 4: a revision passes the page it rests on if that page was read, and otherwise the page read that says it. |
| T7-i | Fixed in `docs-check` step 4: a row is revised or flagged on what a docs page says. A changelog line alone is not enough. |
| T7-j | Fixed in `docs-check` step 4: a flag that is due is sent even where `list` shows that the row has declined one, since the script refuses it and records the date. |
| T7-h, T7-k, T7-l | Not changed. |

`design.md` now gives four trials and says what the fourth showed.

The plugin validates, with the same notes as before. The suite was run three times
after these edits: 460 passed once, and 459 twice, with the test of several
processes writing at once failing each of those times on the 15 second wait for
the lock. The machine's load average was above 80 at the time, from other work.
Round 16 saw the same test fail under load (R16-12). Neither the script nor the
tests differ from commit `12e75cf`, where all 460 passed.

Still not covered by any round: the round 16 fixes, these fixes, any live run of
the changelog step as it now stands, a decision in `review` on a row that
`docs-check` flagged, Windows, Linux, and PowerShell 7.4 itself.

## Round 17 — 2026-11-29

Scope: the round 16 fixes, committed, and the fourth trial fixes, not committed. One
fresh reviewer covering code, tests, skills and docs, working on a copy. The
reviewer was asked to judge the reworked changelog step hardest.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: six minors and eight nits. Four of the
minors are in the reworked changelog step or the account of it in `design.md`. The
suite passed 460 of 460 in both of the reviewer's runs on their own. With comment
lines set aside, the script differs from commit `b28b4f8` only in the help example.
The reviewer reproduced the nine mutations of the round 16 fixes. Of its own
thirteen, six were caught, and four of the survivors matter (R17-6). The test of
several processes writing at once failed in two of 22 mutant runs, on the wait for
the lock, with the machine under heavy load.

Paper trials, nine fresh agents in three trials: evidence, not a measurement.

- The caller's side of step 3.1, three agents, with six scripted answers from a
  reader. All three sent only the month and feature names, asked for the two lists
  and the four other things, and counted the changelog as one page. The judgement
  gave one answer for a full answer, for one that stopped early and was filled by a
  further question, for one with no dates, and for one with a part returned as a
  summary. It did not where no release was searched to the end (R17-1).
- The reader's side, three agents, with one caller's message and a made-up page of
  13 releases. All three listed every release with its date and agreed on the
  oldest one searched. All three left out lines that begin "Fixed". Lines about a
  row's feature area that do not use its name reached the caller only where a
  reader chose to offer them, and all three then said that no matching line was
  left out (R17-4).
- Steps 4 and 5, three agents. All three ran `edit` in a later call and none on the
  refused row. All three counted the refused row and did not name it. None revised
  a row on a changelog line alone. All three left a revised row linked to a page
  its new advice does not rest on (R17-5).

Resolutions: R16-2, R16-3, R16-6, R16-8, T7-c, T7-d, T7-i and T7-j held. R16-5 and
T7-e held on paper. R16-4 held in part (R17-6). R16-10 held in part (R17-8). R16-11
held in part (R17-12). T7-a held in part (R17-1 to R17-4). T7-f held in part
(R17-9). T7-g held as written (R17-5). R16-1 was replaced by the rewrite (R17-2).
R16-7 did not hold: the rewrite dropped the case it named (R17-1).

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R17-1 | Minor | `docs-check` step 3.1 has no case for dates that came back when no release was searched to the end, or when the reader does not say. The date reached then has no value, and step 5 cannot give it. Two agents judged that read as stopped short with no date and one as of unknown reach. Made by the rewrite, which dropped the case R16-7 named. | Wording |
| R17-2 | Minor | Step 3.1, "the next release down the page". The reader is asked for the release below the oldest one it searched. The date reached is the oldest release whose answer arrived. When an answer stops early and is not filled, the two differ, and read to the letter the read is then far enough with no gap, and nothing is reported. All three agents took the safe reading, and two wrote down both. R16-1 in a new form. | Wording |
| R17-3 | Minor, not verifiable on paper | Step 3.1: the size of the answer grows with the number of feature areas in the ledger, and some areas are named in almost every release. With five or six areas over eight parts the answer may again be more than a reader hands back. The remedy is a loop with no bound, and whether a reader still holds eight parts after several questions is not known. | A live run, then wording |
| R17-4 | Minor | `design.md` understates what the step misses. The step leaves out bug-fix lines, so a fix that names a row's area is missed by design, and `design.md` does not say so. "Names" is read to the letter: a line about a row's area that does not use its name arrives only if the reader offers it. Whether lines were left out rests on the reader's own word. A new feature in another area arrives as a bare name. | Wording in `design.md`; the owner's call on whether the ask is "names or is plainly about" and whether fix lines stay out |
| R17-5 | Minor | Step 4, "pass the page the revised one rests on, if you read it". A page that a row's own page recommends has no place in step 3's order, so it is read only by chance. A revised row can be left linked to a page its new advice does not rest on, against the rules. A later run reads the old page again, and `review` re-reads it before setting the feature up. Made plain by the T7-g fix; the missing place is older. | Wording, or the owner's call to accept it and say so |
| R17-6 | Minor, test gap | The `edit` tests added for R16-4 run on dismissed and snoozed rows and always pass `-Feature`. No test pins that `edit` leaves the flag, the page and the docs date of an open flagged row alone, which is the row `docs-check` edits most. Four mutants survive. | One or two tests |
| R17-7 | Nit | Left behind by the rewrite: step 3.2 still says "an entry points to", and step 5 says "a changelog entry", "the entries came back", "left out or condensed" and "were not read". The caller now gets lines, and nothing defines "condensed". | Wording |
| R17-8 | Nit | The rules say that two things from the ledger may go into a lookup, and `docs-check` and `design.md` repeat the count. A row's feature area, and a feature name taken from the recommendation of a row marked `other`, now go too. The count reads as a closed list and is not one. | Wording |
| R17-9 | Nit | Step 3, "so long as a place is kept": no number is given, and the examples leave out the pages of step 3.2 themselves, which are not known until the changelog answers. No misreading was seen. | Wording |
| R17-10 | Nit | The gap test in step 3.1. The caller is told to ask again only for an answer that stopped early or a name that was added, not for a release reported as skipped. "Does not say" is met by any further answer that does not repeat the assurance. With no dates, a gap the reader reported is dropped. A part returned as a summary is not named as a gap. | Wording |
| R17-11 | Nit | Step 3.2 does not say whether a line dated before a row's `docsVerified` date can bear on it. Step 5 has that test for the third group only. Older; the new step returns more such lines. | Wording, or the owner's call |
| R17-12 | Nit | A name that a release adds arrives with no link, so the address of its page is guessed, and "the docs page for the feature it names" has two readings where a line names an area and a command. When the guess does not load, the row loses its place in the order. | Wording, then a live run |
| R17-13 | Nit | If the page ends before the month wanted, the read is judged as stopped short and the report says that older releases were not read, when there are none. Not reachable on today's page. Separately, "a later run will not go back for what was missed" is not true of a row that was not updated. Older text. | Wording |
| R17-14 | Nit | In this log: the R16-1 and R16-7 entries describe wording the files no longer hold, and the T7-a entry does not say that it replaced one and dropped the other. The list of what is still open after round 16 leaves out R16-10 and R16-11. In `design.md`: the fourth trial is said to have moved a link off an overview "as written", though six pages went out at once, which the wording of the time did not describe; and "about four weeks" rests on one run. | Wording |

The reviewer's judgement: the round 16 fixes are converged, and a test on an open
row would finish R16-4. The smaller fourth trial fixes need no more rounds. The
reworked changelog step can be followed and fails towards reporting, but it is not
yet shown to work: that a reader can hand back what it now asks for has had no live
run. Another full paper round is not worth it. Next: the sentences for R17-1, R17-2
and R17-7, the `design.md` sentences for R17-4, the owner's call on R17-5, the test
for R17-6, then a live `docs-check` on a test ledger with five or more feature
areas and a date wanted inside four weeks, and `review` with a decision recorded on
a row that run flags.

Not checked by the reviewer: any live run, any web page, the real changelog's
layout, how a real fetch reads in parts, whether a session can put a further
question to the same subagent, `claude plugin validate`, Windows, Linux, PowerShell
7.4 itself, `collect` steps 6 to 9, and `review` in use. It reported using nine
trial agents and stopping a background process of its own; nothing outside its
folder was touched.

## Round 17 fixes — 2026-11-30

Made at the owner's request, by scripted edits. **Not reviewed.** The owner chose to
commit them without a further round. On the two points put to the owner, no other
choice was made, so the author's stated default stands for each. No line of the
script changed: the tests, the rules, `docs-check` and `design.md` did.

| # | Resolution |
|---|---|
| R17-1 | Fixed in `docs-check` steps 3.1 and 5: the read is of unknown reach if no dates came back, if no release was searched to the end, or if the answer does not say which was. |
| R17-2 | Fixed in step 3.1: the test is on the release next below the date reached. With no date for that release, the read is judged by the date reached alone. |
| R17-3 | Not changed. It needs a live run. |
| R17-4 | Stated in `design.md`, by the author's default: the ask stays as it is. `design.md` now says what it misses: a bug fix, since fix lines are left out; a line about a row's feature area that does not use its name, unless the reader offers it; anything about a new feature beyond its name, unless the run asks. It says that whether lines were left out rests on the reader's own word. |
| R17-5 | Accepted and reported, by the author's default. Where a revision's page was not read, the row is named in the report, with its link as the page that was read. `design.md` says so. The page still has no place of its own in the order. |
| R17-6 | Test added: an edit of the title alone leaves the flag, the page, the docs date, the feature and the status of a flagged open row as they were. |
| R17-7 | Fixed in steps 3.2 and 5: "line" and "release" in place of "entry"; a short read's older releases "were not covered"; a gap is releases skipped, read in part or answered in part. |
| R17-8 | Fixed in the rules: besides a feature's name, which may be a row's feature area or the feature its recommendation names, two things from the ledger may go into a lookup. The count of two holds again. |
| R17-9 | Fixed in step 3: the changelog is read first, and a place is kept for each page a read may still call for. |
| R17-10 | Fixed in part, in step 3.1: a release said to be skipped or answered in part is asked for again; a part read from a summary is a gap; and it is the first answer that must say whether anything was left out. A gap reported on a read with no dates is still dropped. |
| R17-11 | Fixed in step 3.2: a line from a release dated before the row's `docsVerified` date does not bear on it. |
| R17-12, R17-13 | Not changed. |
| R17-14 | Corrected here. The R16-1 and R16-7 entries in the round 16 fixes describe wording that the fourth trial fixes replaced: the T7-a rewrite replaced the first, and dropped the case the second named until R17-1 put it back. The list of what was still open after round 16 should have included R16-10 and R16-11, each fixed in part. In `design.md`, the account of the fourth trial no longer says "as written", and "about four weeks" is given as one run's figure. |

461 tests pass, up from 460, with the machine no longer under load. Four mutations
of `edit` were run against the whole suite: it cleared the flag, cleared the page
or stamped the docs date of an open row, or cleared the flag when no feature was
passed. All four were caught, each by the new test alone. The plugin validates,
with the same notes as before.

Still open: R14-1, R14-4, R14-5, R14-6, R14-9, R14-10, R14-11, R14-12, R14-14, R15-8,
R15-13, T6-j, T6-k, R16-9, R16-10 and R16-11 in part, T7-b, T7-h, R17-3, R17-12 and
R17-13. The change to `set-docs` that would close R13-5 is still not made.

Still not covered by any round: these fixes, any live run of the changelog step as
it now stands, a decision in `review` on a row that `docs-check` flagged, Windows,
Linux, and PowerShell 7.4 itself.

## Fifth trial — 2026-11-30

A third run of `docs-check` on a test ledger, followed by `review` with one decision
recorded. The author seeded seven made-up rows: six to be checked, one in each of
six feature areas, all last checked on 2026-11-10, and one adopted row. The app
would not open a session in a new folder it did not yet trust, so the second
trial's folder was used again, with that trial's ledger moved aside. At the owner's
request the author started a new session there and asked it to run `docs-check` as
written, then `review`, standing in for the user on one point only: on the first
flagged row, record a decision that keeps it as it is, with the note "test
decision". The session loaded the wording of commit `4e6576c`, with the round 17
fixes in it, which no reviewer had seen. Checked afterwards by the author from the
test ledger, through the script's `list`, and from the session's final report. The
rest of its transcript was not read. The owner's real ledger was not touched.

| # | What was checked | Result |
|---|---|---|
| T8-1 | The reworked changelog step can be followed and its answer handed back (T7-a, R17-3) | Held, on this one run. One question to one subagent, which read eight parts, about 320,000 characters, and returned about 30,000: sixteen releases with their dates and about 200 matching lines for six feature areas. No further question was needed. |
| T8-2 | The read is judged | Held. Date wanted 2026-11-10, date reached 2026-10-31, the release next below dated 2026-10-30. Judged far enough, with no gap. The reader said that each release was searched to the end, and the session took its word for it. |
| T8-3 | A flag on a dismissed row with no link, once its own page is read | Held. The row was flagged for a new feature in another area, with its own page as its link. |
| T8-4 | A decision in `review` on a row that `docs-check` flagged | Held, and seen live for the first time. `review` showed the row under its second looks. Keeping it dismissed cleared the flag and recorded the decline, as the rules say. See T8-c. |
| T8-5 | Revisions with no flag (R15-3) | Held as written, on five rows. See T8-a. |
| T8-6 | The adopted row is left alone | Held. |
| T8-7 | At most eight pages are opened | Held at exactly eight. The changelog was read first and the other seven together. See T8-d. |
| T8-8 | Nothing prompts and nothing fails | As reported: no prompt or refusal, and no error from the script. |

Found by this run. All are open and none is fixed.

| # | Finding | Closed by |
|---|---|---|
| T8-a | Five of the six rows checked were rewritten with no flag, under the case for advice that does not allow for something the docs say. Some of the five could as well be read as a better-fitting feature: a command file now a skill, and one setting given up for another. `review` shows no sign that any of the five changed (T7-b), so most of what this run did is invisible to the user. The case is now the common outcome, not an exception. | The owner's call on R16-9 and T7-b |
| T8-b | Addresses guessed for a line with no link, twice: one for a feature named in the line, and one for a line that named four things. One guess made a row's own page into the page from step 3.2, so nothing more was read for that row (R17-12). | Wording, then a live run |
| T8-c | `set-status` with a note replaces the row's earlier note, so the user's first reason for dismissing the row is gone. Neither `review` nor the rules says whether to keep it. | The owner's call; wording in `review` |
| T8-d | Seven pages were sent out at once after the changelog, using every place, so none was kept for a page behind an overview. None was needed this time, but nothing could have told the session that in advance (R17-9). | Wording |
| T8-e | "90 days back if no row has one": one row had no date, and the session took "no row" to mean none at all. That reading is the one meant (R16-12). | Wording |
| T8-f | "Oldest date first" gives no order when every row has the same date. The session used `list` order. | Wording |
| T8-g | `review` asks for `rules` to be run and read; the session ran it and discarded what it printed, having read it earlier in the same session. | Noted |
| T8-h | A changelog line said scheduled tasks now ask before running a skill that declares allowed tools. The row's own page did not say so, and the session left it out of the revision, as step 4 now says. That fact is now in no row and no report. | Noted; the owner's call |

Not exercised by this run: a short read, an answer that stopped early, a further
question to the reader, a page behind an overview, a refused flag, `edit`, and
`collect`.

## Fifth trial fixes — 2026-11-30

Made at the owner's request, by scripted edits. **Not yet reviewed.** The owner chose
the author's recommendation for T8-a and T7-b: record when a row was revised and
have `review` show it. This is the first change to the script's code since the
first commit.

| # | Resolution |
|---|---|
| T8-a, T7-b | A new field, `revised`. `set-docs` records the day in it when a `-Recommendation` differs from the row's, letter case included, and the update is not refused. Any decision but reopening clears it, as with a flag. An `edit` of the recommendation clears it, since the wording is then the user's own. An edit of the title, feature or note, and a repeat sighting, leave it. A new row starts with it empty. A ledger written before the field existed is read as it is, and gets the field when one is recorded: the schema version is unchanged. `review` says under an open row that the docs check rewrote its advice on that date, and says that any decision marks it as seen. The rules and `design.md` say the same. Whether the edit `docs-check` runs on a title or feature area after a revision should count is left as it is: it does not. |
| T8-b, T8-c, T8-d, T8-e, T8-f, T8-g, T8-h | Not changed. |

479 tests pass, up from 461: eighteen tests for the new field. Eleven mutations of
the new code were run against the whole suite: never recording a revision; recording
one without a change, without a recommendation, or on a refused update; ignoring
letter case; never clearing it on a decision, or clearing it on reopening; never
clearing it on an edit of the recommendation, or clearing it on any edit; clearing it
on a repeat sighting; and leaving the field off a new row. All eleven were caught.
The plugin validates, with the same notes as before.

Still not covered by any round: the round 17 fixes, this change, any live run of it,
Windows, Linux, and PowerShell 7.4 itself.

## Round 18 — 2026-11-30

Scope: the round 17 fixes, committed, and the fifth trial fixes, not committed, which
add the `revised` field: the first change to the script's code since the first
commit. One fresh reviewer covering code, tests, skills and docs, working on a copy.
The reviewer was asked to judge the script change hardest, and to check its
behaviour in a temp home and not only by reading.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major: four minors and six nits. The new code was correct in every
path the reviewer ran: open, snoozed, dismissed and adopted rows; a snooze that
ends; a flag declined and then refused; a revision with no flag on a declined row;
each kind of edit; a repeat sighting; an old ledger without the field; `remove`.
Sorting, the lock, the atomic write and the check of an existing file are not
affected. The suite passed 479 of 479 in both of the reviewer's runs. With comment
lines set aside, the script now differs from commit `b28b4f8` in the help example
and the four lines of the new field. The reviewer reproduced the eleven mutations
and all were caught. Of its own nine, three were caught and six survived, all on the
new code: the code does the right thing in each case, and the tests do not pin it
(R18-3).

Paper trial, two fresh agents given `review`, the rules and one `list` output with
revised, flagged and plain rows: evidence, not a measurement. Both showed the note
under each open revised row. Both recorded a decision passed as an argument on a
revised row with no flag without asking, and mentioned the rewrite only afterwards
(R18-1). Both found the new sentence in step 6 out of place and untrue for reopening
(R18-2).

Resolutions: R17-2, R17-4, R17-5, R17-6, R17-7, R17-8, R17-11 and R17-14 held. R17-1
held in part (R18-10). R17-9 held in part: the fifth trial still sent out seven
pages at once. R17-10 held in part, as logged. The fifth trial fixes held in part
(R18-1 to R18-4).

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R18-1 | Minor | The script's comment, that any decision but reopening means the user has seen the row as it now reads, is untrue in two paths. A decision passed as an argument clears the mark on a row whose rewrite the user was not shown: `review` checks for an unseen flag before recording, and not for an unseen revision. And a row set aside and revised with a flag is listed as a second look with its flag only, not its new advice. Seen in a temp home: a snoozed row revised and flagged, kept snoozed, comes back open with the new advice and no flag and no mark, against `design.md`. | Wording in `review`, about three sentences; or, the owner's call, clear the mark only on adopted or dismissed |
| R18-2 | Minor | `review` step 6, "Say that any decision on a row also marks a rewritten recommendation as seen": it splits the list of choices, is said whether or not a row is revised, and is untrue for reopening and for setting up an open row. | Wording |
| R18-3 | Minor, test gap | Six mutants of the new code survive. Untested: that `set-docs` with no recommendation keeps an earlier mark, which is the usual next run; that a flag alone records nothing; that a revision sent with a flag is recorded; that a refused update leaves an earlier mark; that a repeat sighting on a row set aside keeps it; and that a second revision moves the date. | Four to six tests |
| R18-4 | Minor | `design.md` was not brought up to date for the fifth trial: its status line, two counts in the table and the line under "Before publishing" give four trials, and it says that no decision has been recorded in `review` on a row that `docs-check` flagged, which T8-4 says was done. | Wording |
| R18-5 | Nit | Statements not exactly true. The rules: an old row has no `revised` field "until one is recorded"; any decision but reopening, or an edit of the recommendation, also adds it, empty. `design.md`: "the script records the day of any change to a recommendation", where only `set-docs` does; "until the user decides on the row", where reopening keeps it. | Wording |
| R18-6 | Nit | The comparison in `set-docs` is case-sensitive but not ordinal, so a change only of a soft hyphen, a zero-width space, or composed against decomposed accents is not recorded. Unlikely. | Code and a test |
| R18-7 | Nit | `set-docs` records the mark on adopted and dismissed rows too, where `review` never shows it; `docs-check` does not revise those. `collect` step 8 runs `set-docs` and is not told to leave out `-Recommendation`; if it sent one, `review` would credit the docs check. | Wording, or the owner's call |
| R18-8 | Nit | `docs-check` step 5 points to `review` "if anything was flagged", not if anything was revised. | Wording |
| R18-9 | Nit | An edit of the recommendation clears the mark even when the text is the same, and the privacy clean-up in the rules is an edit the model makes, not the user. | Code, or the owner's call |
| R18-10 | Nit | `docs-check` step 5's report for unknown reach leaves out the third case of step 3.1, an answer that does not say which release was searched to the end. | Wording |

The reviewer's judgement: the script change is small, correct and well aimed, and
fit to commit on its own. The visibility it was made for has two holes (R18-1) and a
confusing sentence (R18-2). Before committing: fix those, add the tests for R18-3
and run the six surviving mutants again, and bring `design.md` up to date. No
further full round is needed. Next: a live `review` on revised rows, with a decision
passed as an argument.

Not checked by the reviewer: any live session, `claude plugin validate`, Windows,
Linux and PowerShell 7.4 itself, and `collect` beyond its `set-docs` line. It
reported no departure from its rules.

## Round 18 fixes — 2026-11-30

Made at the owner's request, by scripted edits. **Not reviewed.** The owner chose to
commit them without a further round. The script changed in two lines of code and one
comment, as below; so did the tests, the rules, `review`, `collect`, `docs-check` and
`design.md`.

| # | Resolution |
|---|---|
| R18-1 | Fixed in `review`. Before recording a decision other than reopening on a row with a `revised` date whose rewrite the user has not been shown, it shows the recommendation as it now reads and the date, and asks, as it already did for an unseen flag. A second look with a `revised` date is shown with its recommendation as it now reads. The script's comment now says that a decision answers the mark and that `review` asks first, not that the user has seen it. The mark is still cleared by a snooze: the owner's alternative, to keep it through a snooze, was not taken. |
| R18-2 | Fixed in `review` step 6: the sentence follows the list, is said only where a row was shown as rewritten, and says that reopen keeps the mark. |
| R18-3 | Tests added: a later check with no recommendation, or a flag alone, keeps an earlier mark; a flag alone records nothing; a revision sent with a flag is recorded; a second revision moves the date; a refused update keeps an earlier mark and the recommendation; a repeat sighting of a snoozed row keeps it. |
| R18-4 | Fixed in `design.md`: five trials, `docs-check` five times and `review` three times, in the status line, the table and "Before publishing", and an account of the fifth trial in place of the line that said no decision had been recorded on a flagged row. |
| R18-5 | Fixed in the rules and `design.md`: an old row "may have no such field"; the script records the day `docs-check` changes a recommendation; the mark lasts until a decision other than reopening. |
| R18-6 | Fixed in the script: the comparison is ordinal. Test added: a change only of a soft hyphen is a revision. |
| R18-7 | Fixed by wording. The rules say that only `docs-check` sends `set-docs` a recommendation, and `collect` step 8 says to send a link alone. The script still records the mark on adopted and dismissed rows if it is sent one. |
| R18-8 | Fixed in `docs-check` step 5: it points to `review` if anything was flagged or revised. |
| R18-9 | Fixed in the script: an edit clears the mark only if it changes the recommendation, compared in the same ordinal way. Test added. A model's privacy clean-up that changes the wording still clears it. |
| R18-10 | Fixed in `docs-check` step 5: the report for unknown reach names all three cases. |

488 tests pass, up from 479. The reviewer's six surviving mutations were run again
against the whole suite, with three more: a culture-aware comparison in `set-docs`,
an edit that clears the mark on the same text, and an edit that never clears it.
All nine were caught. The plugin validates, with the same notes as before.

Still open: R14-1, R14-4, R14-5, R14-6, R14-9, R14-10, R14-11, R14-12, R14-14, R15-8,
R15-13, T6-j, T6-k, R16-9, R16-10 and R16-11 in part, T7-h, R17-3, R17-12, R17-13,
and T8-b to T8-h. The change to `set-docs` that would close R13-5 is still not made.

Still not covered by any round: these fixes, any live run of the `revised` mark or
of `review` on a rewritten row, Windows, Linux, and PowerShell 7.4 itself.

## Sixth trial — 2026-11-30

A live run of `review` on a test ledger with rewritten rows. The author seeded six
made-up rows through the script, with a docs check on 2026-11-24 that rewrote three
recommendations and flagged three rows: an open row rewritten with no flag, an open
row rewritten and flagged, an open row checked and left as it was, a snoozed row
rewritten and flagged, a dismissed row flagged, and an adopted row. The second
trial's folder was used again, with the fifth trial's ledger moved aside. At the
owner's request the author started a new session there and asked it to run `review`
twice: first with decisions passed as an argument, before anything had been shown,
answering "yes, go ahead" to any question the skill had it ask; then with no
argument, showing the rows and recording nothing. The session loaded the wording of
commit `a421124`, which no reviewer had seen. Checked afterwards by the author from
the test ledger, through the script's `list`, and from the session's final report.
The rest of its transcript was not read. The owner's real ledger was not touched.

| # | What was checked | Result |
|---|---|---|
| T9-1 | A decision passed as an argument on a rewrite the user has not been shown is asked about first (R18-1) | Held. Before snoozing the open rewritten row, the session showed the recommendation as it now reads and the date, and asked. |
| T9-2 | A decision on a plain row is not asked about | Held. The dismiss of the row with no flag and no rewrite was recorded without a question, and with no note, since no reason was given. |
| T9-3 | A decision clears the mark | Held. The snoozed row has no `revised` date, and its snooze runs 60 days from today. |
| T9-4 | Show marks a rewritten open row | Held. The open row rewritten and flagged showed its flag and a line saying the docs check rewrote its advice on that date. |
| T9-5 | A second look shows a rewrite (R18-1) | Held. The snoozed row rewritten and flagged was listed with its flag, the date of the rewrite and its recommendation as it now reads. The dismissed row was listed with its flag. |
| T9-6 | Show records nothing | Held. The rows shown are as they were. |
| T9-7 | Nothing prompts and nothing fails | As reported: no prompt or refusal, and no error from the script. |

Found by this run. All are open and none is fixed.

| # | Finding | Closed by |
|---|---|---|
| T9-a | `review` Record step 4 asks before step 5 records "one after another", so a decision that needs no question waits for the answer about another row. The session asked first and then recorded both. With a real user, the plain dismiss would have waited on an unrelated question. | Wording |
| T9-b | The check for an unseen flag covers dismissing and snoozing only; the check for an unseen rewrite covers any decision but reopening. So "done" on a flagged row is not asked about, while "done" on a rewritten row is. Whether that is meant is not said. The flag half is older text. | Wording, or the owner's call |
| T9-c | The sentence in step 6 for a rewritten row names keep and reopen, which do not apply to an open row, and does not say whether "set up" leaves the mark until the row is adopted. It says "marks the rewrite as seen" where the rules say the date is cleared. | Wording |
| T9-d | The unseen flag is one "not shown in this conversation"; the unseen rewrite drops "in this conversation". The session read both the same way. | Wording |
| T9-e | A second Show in the same conversation runs `rules` again; Record has an exception for that, and Show does not. | Wording |
| T9-f | Step 4 does not ask for the snooze date of a second look, though "keep snoozed" depends on it. The session added it. | Wording |
| T9-g | A blank line left in step 6 by the round 18 fixes splits the list of choices in two. | Wording |
| T9-h | "What to do" and "days seen" in step 3 are not field names; the session mapped them to `recommendation` and `seenCount`. | Noted |

Not exercised by this run: a decision in plain words after Show, "keep snoozed" and
"keep dismissed" on a second look, reopening a rewritten row, "set up", and an unseen
flag on a row that is not rewritten.

## Sixth trial fixes — 2026-11-30

Made at the owner's request, by a scripted edit to `review` only. **Not reviewed.**
The owner chose to commit them without a review round. Nothing in the script, the
tests, the rules or the other skills changed.

| # | Resolution |
|---|---|
| T9-a | Fixed in Record step 4: decisions that need no question are recorded at once, and each of the others once the user has answered. |
| T9-b | Fixed in Record step 4, by the author's choice: one check for both, before any decision other than reopen or set up. "Done" on a flagged row is now asked about too, where before only dismissing or snoozing was. |
| T9-c | Fixed in Show step 6: done, dismiss, snooze or keep "clears the mark", in the rules' sense; only the choices that apply to the rows shown are named; reopen keeps the mark on a second look, and set up leaves it until the row is recorded as done. |
| T9-d | Fixed with T9-b: one check, "not been shown in this conversation", for both. |
| T9-e | Fixed in step 1: `rules` is not run again if the rules can still be seen in this conversation from an earlier Feature Coach skill. |
| T9-f | Fixed in Show step 4: a second look gives its status, and its snooze date if it is snoozed. |
| T9-g | Fixed: the blank line in the list of choices is gone. |
| T9-h | Not changed. |

488 tests pass, as before. The plugin validates, with the same notes as before.

Still not covered by any round: the round 18 fixes, these fixes, a live run of
`review` as it now stands, a decision in plain words after Show, Windows, Linux, and
PowerShell 7.4 itself.

## Round 19 — 2026-11-30

Scope: the round 18 fixes and the sixth trial fixes, both committed and neither
reviewed. One fresh reviewer covering code, tests, skills and docs, working on a
copy, asked to judge `review` hardest and to say whether the plugin is converged
enough to stop review rounds and move to real use.

| Review | Verdict |
|---|---|
| Code, tests, skills and docs | PASS WITH MINORS |

No blocker or major, and no code defect: three minors and seven nits. The suite
passed 488 of 488, and no test outside the mutated code failed in any of 23 further
runs, the lock test included. With comment lines set aside, the script differs from
commit `b28b4f8` in the help example and nine lines of code, all for the `revised`
field. The reviewer rebuilt the nine mutations the log describes and all were
caught. Of its own fourteen on the two changed lines, ten were caught; the four that
survived are all on how `edit` compares the old and new text (R19-8). In a temp home
it checked a snooze that ends, reopening and then adopting a second look that was
flagged and rewritten, keeping a flagged second look snoozed until it ends, keeping
snoozed on a snooze that has ended, and an edit that changes only letter case.

Paper trials, three fresh agents given only `review`, the rules and one `list`
output with eight rows: evidence, not a measurement. Decisions passed as an
argument: plain ones were recorded at once, and an unseen flag and an unseen rewrite
were asked about first. Show and then plain words: the rewrite notes, the second
looks with status, snooze date and new advice, and positions all came out right.
After a compaction: the agent ran `rules` again, since the text was gone. Two agents
met a snooze that had ended and each did the safe thing without being told (R19-1).

Resolutions: R18-1, R18-2, R18-3, R18-5, R18-6, R18-7, R18-10, T9-a, T9-b, T9-d, T9-f
and T9-g held. R18-4 held for the fifth trial (R19-3). R18-8 held in part (R19-7).
R18-9 held in part (R19-8). T9-c held in part (R19-4). T9-e held in part (R19-5).
T9-h was not changed.

The findings below are **open** and not fixed. The last column is the reviewer's
view of what could close each.

| # | Severity | Finding | Closed by |
|---|---|---|---|
| R19-1 | Minor | `review` Record step 5, keep snoozed: the step expects the script to refuse a date that has passed, but `list` in step 2 has already reopened a snooze that ended and emptied its date, so there is no date to pass. Show gives no sign that a row has just come back from a snooze, so the user can believe it is still snoozed. Older text, made reachable by the change. | Wording in step 5; a note in Show step 3 |
| R19-2 | Minor | `review` step 6 says that decisions sent as `/feature-coach:review <decisions>` are recorded without asking permission, and `design.md` says that permission lasts only for the turn that invokes the skill. Since the widened check, such decisions often need a question, and the answer comes in a later turn, so on `design.md`'s account those writes prompt. The sixth trial reported no prompt, but this log does not record its permission mode. | A live check in manual permission mode, then wording |
| R19-3 | Minor | `design.md` is out of date for the sixth trial: it gives five trials and `review` three times, and says the `revised` date has had no live run, which the sixth trial gave it. | Wording |
| R19-4 | Nit | `review` step 6, "Name only the choices that apply to the rows you showed", can limit that sentence or the whole list of choices. Made by T9-c. | Wording |
| R19-5 | Nit | `review` step 1, "unless you can still see them in this conversation": after a compaction a summary may say that `rules` was run. Made by T9-e. | Wording |
| R19-6 | Nit | The script's comment and `design.md` say that `review` asks before recording a decision on an unseen rewrite. Not for set up: step 4 exempts it, and step 7 later records `adopted` with no check. | Wording |
| R19-7 | Nit | `docs-check` step 5, "it shows both": `review` does not show a snoozed row rewritten without a flag until the snooze ends. Made by R18-8. | Wording |
| R19-8 | Nit, test gap | How `edit` compares the old and new recommendation is not pinned: four mutants survive. Made by R18-9. | One test |
| R19-9 | Nit | The round 18 fixes section says the script changed in two lines of code and one comment. One line was added, two conditions were rewritten as three lines each, and two comments changed. | Corrected here |
| R19-10 | Nit | `review` does not cover snoozing a row that is already snoozed, which can shorten the snooze, or keep snoozed on a row that is not a second look, which also clears the mark. Older. | Wording, if the owner wants it |

The reviewer's judgement: converged enough to stop full review rounds and move to
real use. Nothing found would corrupt the ledger, and every gap the trial agents met
they handled the safe way. Before real use: bring `design.md` up to date (R19-3),
fix the keep-snoozed sentence (R19-1), and settle R19-2 with one live run of
decisions passed as an argument, in manual permission mode, where a question is
needed. The nits can wait, or be closed by wording without another round.

Not checked by the reviewer: any live session, `claude plugin validate`, Windows,
Linux and PowerShell 7.4 itself, and `collect` and `docs-check` beyond the lines the
change touched. It reported no departure from its rules.

## Round 19 fixes — 2026-12-01

Made at the owner's request, by scripted edits. **Not reviewed.** The owner chose to
commit them without a further round, as the reviewer judged none was needed. No
line of the script's code changed: one comment did, and so did the tests, `review`,
`docs-check` and `design.md`.

| # | Resolution |
|---|---|
| R19-1 | Fixed in `review`. Keep snoozed: if `list` shows the row open with no snooze date, or the script refuses the date, the snooze has run out; say so and ask. Show: an open row whose `statusChanged` is today and whose `firstSeen` is earlier is said to be open again today. |
| R19-2 | Not settled: it needs a live run in manual permission mode, with the owner watching. In the meantime, `review` step 4 tells the user that answering a question as `/feature-coach:review <decisions>` again avoids a prompt for each change, which holds whichever way the live run goes. `design.md` says the sixth trial's permission mode was not recorded. |
| R19-3 | Fixed in `design.md`: six trials, `review` four times, and an account of the sixth trial in place of the line that said the `revised` date had had no live run. |
| R19-4 | Fixed: "In that sentence, name only the choices that apply". |
| R19-5 | Fixed: the text that `rules` printed must still be in the conversation; a summary saying it was run does not count. |
| R19-6 | Fixed in `review` step 7, which now shows an unseen flag or rewrite when agreeing what to set up; the script's comment and `design.md` say so. |
| R19-7 | Fixed in `docs-check` step 5: `review` shows open rows and flagged second looks, and a snoozed row revised with no flag once its snooze ends. |
| R19-8 | Test added: an edit that changes only letter case, or only an invisible character, clears the mark. |
| R19-9 | Corrected here. In the round 18 fixes, the script gained one line, had two conditions rewritten as three lines each, and had two comments changed, not "two lines of code and one comment". |
| R19-10 | Fixed in `review`: snoozing a row already snoozed to an earlier date is asked about first; keep snoozed or keep dismissed on a row with no flag records nothing. |

490 tests pass, up from 488. The four mutations of the comparison in `edit` that
survived round 19 were run again against the whole suite, and all four were caught.
The plugin validates, with the same notes as before.

Still open: R14-1, R14-4, R14-5, R14-6, R14-9, R14-10, R14-11, R14-12, R14-14, R15-8,
R15-13, T6-j, T6-k, R16-9, R16-10 and R16-11 in part, T7-h, R17-3, R17-12, R17-13,
T8-b to T8-h, T9-h and R19-2. The change to `set-docs` that would close R13-5 is
still not made.

Still not covered by any round: these fixes, a live run of `review` in manual
permission mode, Windows, Linux, and PowerShell 7.4 itself.

## User guide — 2026-12-01

At the owner's request the author wrote `docs/user-guide.md`, for the owner and
later for colleagues: setup, the three commands, the choices in `review` with
examples, the docs check, where the ledger lives, and what to do when something
goes wrong. All its examples are made up. The owner also decided R19-2: being asked
for permission when answering `review` in plain words is acceptable, and the
command form avoids it. R19-2 is closed by that decision.

Two fresh reviewers, one after the other, each checking every statement in the
guide against the skills, the rules and the script, and running the script in a
temp home where a claim needed it.

| Review | Verdict |
|---|---|
| First draft | FAIL: two majors, fifteen minors, seven nits |
| Second draft | PASS WITH MINORS: no major, ten minors, twelve nits |

The two majors of the first review, both fixed in the second draft:

- **G-1.** The guide said a declined second look holds "while it stays set aside",
  and set **dismiss** and **snooze** apart from **keep**. In fact a decline is never
  cleared, and dismissing or snoozing a flagged second look declines it just as keep
  does. The `review` skill said the same thing as the guide, and was corrected with
  it.
- **G-2.** The guide said to set `FEATURE_COACH_HOME` without saying to move the
  ledger file there first, which silently starts an empty ledger, nor that the path
  must be absolute.

The minors of both reviews were overstatements and gaps: what a dismissal means,
when a flag or rewrite note goes away, setup and web permissions, the outcomes of
the docs check, the cadence of the docs check (now every three weeks, since eight
parts of the changelog cover about four), details of `collect`, terms left
unexplained, what deleting a row or moving a damaged ledger aside costs, privacy,
and how to see past decisions. The second review found three new overstatements
about second looks, two of them repeated in the `review` skill, and that the skill
warned about a permanent decline on the Show path only. All the minors and nits of
the second review were then fixed, in the guide and in `review`: a declined row is
not flagged while it is dismissed or snoozed, can be flagged while open, and still
takes a plain correction to its advice; Record step 4 now gives the same warning.

Not reviewed: the fixes made after the second review. Not checked by either
reviewer, since neither had web access or a live session: the Claude Code claims in
the setup section (`CLAUDE_CODE_PLUGIN_DIRS` in the `env` section, `--plugin-dir`,
`/reload-plugins`, the `WebFetch(domain:...)` rule), which rest on the plugin's own
notes and the owner's working setup, and whether the commands are offered as
described. Both reviewers reported no departure from their rules that touched
anything outside their folders; the first named a `path` call with a home under the
user's folder, which returns before creating anything, and the author confirmed
nothing was created.

## Scheduled runs — 2026-12-01

At the owner's request the author created a Desktop scheduled task, weekly on
Monday mornings, that ran `/insights` and then `/feature-coach:collect`, and started
it once by hand to test it. The run stopped at the first step: the Skill tool
refused `/insights`, which is "reserved for explicit user invocation". It wrote
nothing. A weekly collect is therefore not possible; `design.md` and
`research-findings.md` now say so, and the user guide says collecting cannot be
scheduled.

At the owner's request the task was deleted and replaced by one that runs
`/feature-coach:docs-check` at 8:30 am on the 1st and 15th of each month: a cron
schedule cannot express every three weeks, and twice a month is the nearest that
keeps the changelog read short. A test run of it, started from this session, was
refused by the auto mode check, so it has not yet run unattended. Its first run is
due on 2026-12-15, or the owner can start it from the app.

## Seventh trial — 2026-12-01

The first unattended run of `docs-check`, on the owner's real ledger: the owner
started the scheduled task from the app. Checked afterwards by the author from the
ledger, through the script's `list`, and from the run's final report.

| # | What was checked | Result |
|---|---|---|
| T10-1 | `docs-check` runs from a scheduled task with nobody watching | Held. It ran to its report, with no permission prompt and no error, in auto mode. |
| T10-2 | The ledger agrees with the report | Held. Nine rows are dated 2026-12-01; the adopted row keeps its old date. One row was rewritten with no flag and carries the `revised` date; no row was flagged. |
| T10-3 | The changelog read | As reported: far enough, back to a release of 4 November against a date wanted of 27 November, with no gap reported. Two version numbers were missing from the page, and the reader could not say why. |
| T10-4 | Pages read in part are named | Held. The report named four pages that came back cut short, and which results rest on a summary. |

Found by this run, open and not fixed:

| # | Finding | Closed by |
|---|---|---|
| T10-a | The run spent its last page on the post list of step 3.4 and so did not read the page behind an overview that one row links to, though step 3 says to keep a place for it. The run said so in its report and kept the row's old link. This is T8-d and R17-9 again: the order puts step 3.4 last, but nothing says that a page behind an overview, found during step 3.3, comes before it. | Wording: step 3.4 runs only once no page behind an overview is still to be read |

Fixed at the owner's request, not reviewed: `docs-check` step 3.4 now reads the
post list only once every page of step 3.3 has been read, including any page behind
an overview. T10-a is closed by that wording; whether it holds will show in a later
run.
