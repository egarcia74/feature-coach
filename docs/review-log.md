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
