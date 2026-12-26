# Work log

Times are UTC from the environment clock (Japan local time is UTC+9).
Token figures are a proxy taken from the session's remaining-budget counter (it started at 15,000,000). They are not billed token counts.

Only the timestamps and counter readings below were observed. Other times are not recorded because the clock was not read at those points.

| Time (UTC) | Checkpoint | Budget counter left | Notes |
|---|---|---|---|
| 10:38:03 | Session start | 15,000,000 | Read INSTRUCTIONS.md, BRIEF.md, README.md |
| (after first reads) | Environment check | 14,924,656 | OPENROUTER_API_KEY not set; openrouter MCP returned 401 (AUTH_HEADER_REJECTED) |
| 10:48:05 | Last clock reading before the Pages workflow | 14,794,729 | Acceptance 24/24, reopen 5/5, Astro build passing |
| 10:49:13 | Wrap-up (README and WORKLOG totals) | about 14.78 million | Total duration 11 min 10 s; about 220,000 tokens used (estimate) |

Work in order: 4D catalog and project; domain classes; Dashboard form and object methods; compile gate; acceptance and reopen tests; Astro site; validation record; this log.

## Second round (cross-session request)

Last observed clock reading in this round: 11:27:54 UTC, when the records, PDF, theme, filter, tutorial and acceptance 54/54 and reopen 10/10 were complete. Commits: f3eba6d, e1fe22a.

What was added:

- Native PDF writer (`VerdantPDF`, 4D code only) and two documents (`VerdantReports`): traceability certificate and production report.
- Records: nutrients, quality checks, subscriptions, preferences, saved searches (catalog now 13 tables).
- Dashboard: theme and light/dark cycling, batch-list filter, saved searches, PDF buttons, tutorial form.
- Acceptance checks added for each. Reopen check extended.
- Not done: GUI interaction with the dashboard or tutorial (tool4d runs methods only); PDF images and tables; print-engine output.

## Defects found and fixed

- `VerdantForecast`: an object literal used `;` separators and an undefined `Week number` command. Replaced with commas and a Monday-of-week bucket.
- `ds.startTransaction` / `ds.commit` / `ds.rollBack` are not available on the 4D 21.3 datastore object. Replaced with `START TRANSACTION`, `VALIDATE TRANSACTION`, `CANCEL TRANSACTION`.
- `Harvests.lotCode` was not-null, so the first save failed. The lot code is now assigned after the first save and the field is no longer not-null.
- Acceptance test: it tried to skip a state from a batch already in `growing`, which is a valid transition. It now uses a `sown` batch.
- Reopen test: the expected state for VB-2611-03 was wrong after the acceptance run advanced it. Corrected.
- Dates printed as `2026-10-15T00:00:00` because `ISO date` includes a time. Replaced with `VD_IsoDate`.
- Timestamps printed as `2026-12-26T00:00:00 19:43:44`. Replaced with `VD_Timestamp`.
- Dashboard form: `multiline` was `true`; the 4D schema requires `"yes"`.
- Second round: `VD_Test` declared `$basil` with an initialiser before the seed ran, so it was Null and one check passed for the wrong reason. Fixed by assigning after the seed.
- Second round: PDF page references were written as `0 0 R` for one page case; fixed by computing references into local variables.
- Second round: hex colour conversion used `Num("0x..")`, which returned a wrong value; replaced with a manual hex parser.

## Completion

- Session created: 2026-12-26 10:37:57 UTC (figure supplied by the coordinating session). This log's own first reading was 10:38:03 UTC; the 6-second difference is not resolved.
- Last activity before the screenshot round: 2026-12-26 11:28:31 UTC (supplied by the coordinating session).
- Wall-clock across both rounds: about 50 min 34 s, from 10:37:57 to 11:28:31 UTC.
- End of the screenshot and timing round: 2026-12-26T12:13:14Z UTC (the environment clock at the final documentation change).
- Tokens: no billed total is available in this environment. The budget counter cannot give one. The only figure is the current context window size: 331,824 tokens used. No total is estimated.

## Round 3 (app-first direction)

- Start: 2026-12-26 12:25:28 UTC (environment clock, read by the coordinating session before dispatching the work).
- Tokens: no measurement available in this environment.

### Round 3 time log (UTC clock readings)

| Time (UTC) | Checkpoint |
|---|---|
| 12:25:28 | Round start (given by the coordinating session) |
| 12:41:25 | Plan recorded; views data layer and forms started |
| 12:57:31 | Headless views test 16/16; GUI capture run finished (first full pass) |
| 12:58:48 | Site and README commit (ba17724) |
| 12:58:56 | Round end (environment clock at the final log change) |

Commits this round: f752013 (operations views), f71b83f (captures and validation record), ba17724 (site and README), and this log commit.

Tokens: no measurement available in this environment.

### Round 4 time log (UTC clock readings)

| Time (UTC) | Checkpoint |
|---|---|
| 12:59:18 | Previous round end (last headless run) |
| 13:04:25 | Skills read (dataviz, run, 4dcli, 4dform printing rule); no project skill for launching 4D |
| 13:05 | Native print probe with markers and destination 3: 2 pages, text readable |
| 13:0x | Native PDF routed through the reports; full headless suite passes; forecast colour validated |
| 13:07:45 | Round end: evidence copied, site rebuilt on runtime captures, validation and log updated |

Commits: 79c8931 (native print, forecast validation). This round's docs commit follows.

Tokens: no measurement available in this environment.

### Round 5 (final pass) time log and fixes (UTC clock readings)

| Time (UTC) | Checkpoint |
|---|---|
| 13:14:48 | Round start (final pass) |
| 13:2x | Tutorial resume, replay and skip implemented; catalog gains AppPreferences.tutorialStep; VD_TestTutorial 11/11 |
| 13:20:35 | Invalid-input pass (VD_TestInvalid) written and run; all suites pass |

Bugs found and fixed this round:
- **Closed batch advance wrote an empty state.** `VerdantBatchService.advance` compared `""` with `""` when a closed batch had no next state, so the batch's state became `""`. Found by the invalid-input pass; fixed by refusing an empty target before the equality check. Reproduced before the fix (state became empty), passes after.
- No other product bug was found by the invalid-input pass (46 checks: every service and the PDF and external-API entry points). Four failures were in the test itself (wrong expected transitions, one-line statements 4D rejects, a repeated name) and were corrected in the test.

Tokens: no measurement available in this environment.

### Fresh-data first launch (approved by the coordinating session)

| Time (UTC) | Checkpoint |
|---|---|
| 13:50 (22:50 local) | First GUI launch on a new data file (PID 17262): the first window was a syntax-error dialog |
| 13:52:58 | Fix verified headless; second fresh launch (PID 17570) shows the tutorial step 1 of 6; both processes stopped by PID |

- **New bug:** on a new data file the preferences record had no tutorial step, so `VerdantPreferences.startIndex` returned Null where an integer was expected. Fixed (step set on creation; reads converted to integer).
- PID 58518 (4D 21 R5, not started by this session) was never signalled.

