# Verdant — growing operations for a commercial urban farm

A native 4D 21 desktop project for the **Verdant** brief (BRIEF.md): growing rooms, crop varieties, planting batches, growing cycles, environmental readings, harvests, traceability and customer allocation. A featured Astro site presents the concept.

Assignment spec: [INSTRUCTIONS.md](INSTRUCTIONS.md). Work log: [WORKLOG.md](WORKLOG.md). Validation record: [Documentation/VALIDATION.md](Documentation/VALIDATION.md).

## Status at a glance

| Area | Status |
|---|---|
| 4D project compiles (whole project, tool4d 21.3 LTS) | Verified |
| Domain model, catalog (13 tables, 11 relations) | Implemented |
| Batch lifecycle with audit trail and idempotent repeat | Implemented, acceptance-tested |
| Harvest recording, lot codes, allocation with over-allocation guard | Implemented, acceptance-tested |
| Forecast (expected harvest week and grams) | Implemented, reconciled in tests |
| Traceability certificate (plain text) | Implemented, acceptance-tested |
| External APIs: Open-Meteo and GBIF via 4D HTTP client | Implemented; live responses received in the test run |
| Dashboard form (native, list box + detail + actions) | Schema-valid, compiled; **not driven in a running window** |
| Persistence across restart (second process, same data file) | Verified (5/5) |
| Certificate PDF and production report PDF | Implemented natively in 4D (minimal PDF writer, no plugin); checked for existence, size and structure. Print-engine output (`PRINT FORM`) not used |
| Themes and light/dark appearance applied to the dashboard; preferences persisted in the data file | Implemented; colours applied by OBJECT SET RGB COLORS, not visually checked |
| Saved searches and batch filter (state and text) | Implemented, acceptance-tested |
| Nutrient inventory with stock-decrement on use | Implemented, acceptance-tested |
| Quality-control checks (pass/fail per batch, feeds certificate) | Implemented, acceptance-tested |
| Subscriptions with weekly booking against harvest | Implemented, acceptance-tested |
| Guided tutorial (six steps, shown once) | Implemented as a form; not driven in a window |
| Hero transitions | **Not implemented** |
| Operations views: growing rooms, lifecycle timeline, harvest forecast, production ledger, allocations, nutrients and quality checks, subscriptions | Implemented; headless check 16/16; captured from the running app (state set in code, not clicked) |
| Astro featured site | Built; shows captures of the running app only |
| AI-generated imagery via OpenRouter | **Not done** (see below) |

## Repository layout

```
Project/                 4D project (Verdant.4DProject, catalog, classes, methods, forms)
  Sources/catalog.4DCatalog       data model
  Sources/Classes/                domain services and external API client
  Sources/Methods/                seed, acceptance and reopen tests, dashboard actions
  Sources/Forms/Dashboard/        main window
  Sources/DatabaseMethods/        onStartup (seeds once, opens dashboard)
Documentation/           validation record, evidence from test runs, and GUI captures (validation/gui/)
scripts/                 verification-only GUI launcher and window-capture script
site/                    Astro featured site (static)
.github/workflows/       GitHub Pages workflow (deployed)
```

## Data model

| Table | Key fields | Relations |
|---|---|---|
| GrowingRooms | roomCode (unique), site, areaM2, trayCapacity, targetTempC | → EnvReadings, PlantingBatches |
| CropVarieties | varietyCode (unique), commonName, latinName, targetDays, expectedGPerTray | → PlantingBatches |
| PlantingBatches | batchCode (unique), trays, sownOn, state | → variety, room; ← stateChanges, harvests |
| StateChanges | batchID, fromState, toState, changedAt | audit trail of every accepted transition |
| EnvReadings | roomID, measuredOn, tempC, humidityPct, co2ppm, source | room readings |
| Harvests | batchID, harvestedOn, gradeAG, gradeBG, rejectG, lotCode (unique) | → allocations |
| Allocations | harvestID, customer, grams, allocatedOn | customer allocation of a lot |
| NutrientItems | itemCode (unique), unit, stockQty, reorderLevel | → NutrientUses |
| NutrientUses | batchID, nutrientID, qty, usedOn | stock decremented in the same transaction |
| QualityChecks | batchID, checkType, measured, minValue, maxValue, result | pass/fail per batch |
| Subscriptions | subCode (unique), customer, varietyID, weeklyGrams, status | → allocations (subscriptionID) |
| AppPreferences | theme, appearance, defaultRegion, tutorialDone | one record, persisted in the data file |
| SavedSearches | searchName (unique), stateFilter, textFilter | named batch-list filters |

Derived values are not stored: the forecast and the lot balance are calculated from records. The lot balance is grade A + grade B minus allocations.

## Business rules and transactions

- **Lifecycle**: `sown → germinating → growing → harvesting → closed`. Only the next state is accepted. Repeating the current state is an idempotent success that writes nothing. Each accepted change writes a `StateChanges` record in the same transaction.
- **Harvest**: only for a batch in `harvesting`; weights must be non-negative and total more than zero; the lot code is `VH-<year>-<id>`.
- **Allocation**: the balance is re-checked inside the transaction. Allocating more than the remaining grams is rejected and saves nothing.
- **Batch creation**: unique code, known variety and room, trays within the room's capacity.
- **Nutrients**: use decrements stock and writes the use in one transaction; over-use and use on a closed batch are refused with no change.
- **Quality**: a check passes when the measured value is inside its inclusive range; a batch with any failed check is FAIL.
- **Subscriptions**: each active subscription books its weekly grams once per harvest of its variety; a booking that exceeds the lot balance is refused and the other bookings continue.
- Transactions use the legacy `START / VALIDATE / CANCEL TRANSACTION` commands, which work with ORDA on 4D 21.3.

Concurrency: the application is single-user per data file. No optimistic locking is implemented; with two clients, the balance check runs inside a transaction, but conflict detection beyond that is not implemented.

## External data

- **Open-Meteo** (`VerdantExternalAPI.weather`): current temperature and humidity for the Hackney Wick site, used as outdoor reference only. Room sensor readings are stored separately.
- **GBIF** (`VerdantExternalAPI.taxon`): species match for a variety's Latin name.

Both use `4D.HTTPRequest` with a 15 s timeout. A failure is returned with a message. Nothing is written to business tables from these calls, so core operations do not depend on them.

## Running it

Requirements: 4D 21 (the project was compiled with 4D 21.3 LTS, build 100719).

Open `Project/Verdant.4DProject` in 4D. On first start, `onStartup` seeds the demo data (only if the data file has no growing rooms) and opens the dashboard.

Command-line checks (paths assume 4D 21.3 LTS on macOS):

```bash
TOOL4D="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"

# Compile the whole project (writes compile.json at the repo root)
"$TOOL4D" --project "$PWD/Project/Verdant.4DProject" --dataless --skip-onstartup --startup-method=VD_Compile

# Acceptance test on a fresh data file (writes test-results/ at the repository root)
mkdir -p test-data
"$TOOL4D" --project "$PWD/Project/Verdant.4DProject" --data "$PWD/test-data/acceptance.4DD" --create-data --skip-onstartup --startup-method=VD_Test

# Reopen check on the same data file, in a second process
"$TOOL4D" --project "$PWD/Project/Verdant.4DProject" --data "$PWD/test-data/acceptance.4DD" --skip-onstartup --startup-method=VD_Reopen
```

Results are written to `test-results/` at the repository root (`verdant-acceptance.json`, `verdant-reopen.json`, `certificate-sample.txt`). Copies from the last run are in `Documentation/validation/`.

## Site

```bash
cd site
npm install
npm run build      # static output in site/dist
npm run preview    # local preview
```

The site is deployed by `.github/workflows/pages.yml` on push to `main`, with the base path `/4d-demo-verdant-ai/`. GitHub Pages uses the workflow build type. Live site: https://miyako.github.io/4d-demo-verdant-ai/

## Figures and assets

- All numbers on the site come from the fresh seed (`VD_Seed`). They are a snapshot, not a live feed.
- The artwork (`site/public/art/growing-room.svg`, `leaf-mark.svg`) was drawn by hand as SVG. It is original and not AI-generated.

## OpenRouter

The brief asked for OpenRouter for AI-assisted parts. These were **not done**:
- `OPENROUTER_API_KEY` is not set in the session environment.
- The `openrouter` MCP server rejected its configured token (HTTP 401, `AUTH_HEADER_REJECTED`). Its configuration in `~/.claude.json` holds a literal Bearer token, not `${OPENROUTER_API_KEY}`.
- No other provider was substituted, per the brief.

To enable it: set `OPENROUTER_API_KEY` in the environment, make the MCP entry read it, and restart the session. No key was written to any file in this repository.

## Completion (see also Effort)

- Session created: 2026-12-26 10:37:57 UTC (figure supplied by the coordinating session). This log's own first reading was 10:38:03 UTC; the 6-second difference is not resolved.
- Last activity before the screenshot round: 2026-12-26 11:28:31 UTC (supplied by the coordinating session).
- Wall-clock across both rounds: about 50 min 34 s, from 10:37:57 to 11:28:31 UTC.
- End of the screenshot and timing round: 2026-12-26T12:13:14Z UTC (the environment clock at the final documentation change).
- Tokens: no billed total is available in this environment. The budget counter cannot give one. The only figure is the current context window size: 331,824 tokens used. No total is estimated.

## Effort: tokens and time

| Measure | Value | Basis |
|---|---|---|
| Session start | 2026-12-26 10:37:57 UTC | session creation time, from the session record |
| Session end | 2026-12-26 13:54:32 UTC | environment clock at the final publish check (Pages deploy for `ca1a047` succeeded; site returns HTTP 200) |
| Total duration | 3 h 20 min 12 s wall clock (10:37:57 to 13:58:09 UTC). Active time 1 h 52 min 20 s for the Verdant session (gaps of up to 10 minutes between transcript messages counted as work; longer gaps counted as idle) | end − start; active time from the session transcript |
| Tokens spent | Verdant session: 138,946,015 processed (746 input, 698,194 cache-write, 137,829,196 cache-read, 417,879 output); 1,116,819 uncached (input + cache-write + output). Coordinating conversation: 16,480,436 processed, 211,474 uncached. Combined: 155,426,451 processed, 1,328,293 uncached | Summed from the `usage` fields of the session transcripts in `~/.claude/projects/`, one count per assistant message id (365 messages for the Verdant session, 109 for the coordinating conversation). Subagent transcripts: none. Earlier figures from the budget counter were estimates and are superseded |

The per-step log is in [WORKLOG.md](WORKLOG.md).


## Gaps against INSTRUCTIONS.md and BRIEF.md

Done in the project: a 13-table model with relations; ORDA-based services with transactions; two forms for the dashboard and tutorial, plus an operations-views window with seven views (growing rooms, lifecycle timeline, harvest forecast, production ledger, allocations, nutrients and quality checks, subscriptions); the Open-Meteo and GBIF clients; two text-based PDF documents from a custom writer; preferences and themes stored in the data file; saved searches; automated acceptance, reopen, dashboard-control and views tests.

Still missing:
- Native 4D print output. Not achieved: the print path could not be confirmed (see VALIDATION.md).
- Views are simple lists and bars. There is no analytics, no drill-down from an aggregate to its records, no global search, and no export of selected results.
- Document numbering, issue versioning and reprint of historical snapshots.
- A user guide and architecture document beyond this README and the work log.
- The tutorial describes steps; it does not drive the data.
- Preferences other than theme and appearance (default landing page, density, accent colour) are stored but not applied.
- Hero transitions (optional in INSTRUCTIONS.md) are not used.
- Multi-user concurrency control beyond transaction-level checks.
- No button, row selection or filter has been clicked by a person or by automation (see VALIDATION.md).

## GUI captures

`Documentation/validation/gui/` holds captures of the running 4D 21.3 app: the dashboard states, the tutorial steps and the seven operations views. Each state was set in code by a verification-only sequence, not clicked. VALIDATION.md lists them and what remains unverified.

## Limitations and deferred work

- PDFs use a small built-in writer with Helvetica text only: no images, no tables with rules, no headers and footers beyond the text itself.
- Themes change the dashboard's main colours only; the listbox and form chrome keep their native styling. No search history.
- No Hero transitions.
- The dashboard has filtering on the batch list only; no analytics views.
- No GUI test: tool4d runs methods but cannot drive a window, so the dashboard and tutorial forms were not interacted with. No screenshots from a running 4D window.
- Compiled standalone application not produced.
- Concurrency: single-user per data file, beyond the transaction-level balance check.
