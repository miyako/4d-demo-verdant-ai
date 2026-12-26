# Verdant — growing operations for a commercial urban farm

A native 4D 21 desktop project for the **Verdant** brief (BRIEF.md): growing rooms, crop varieties, planting batches, growing cycles, environmental readings, harvests, traceability and customer allocation. A featured Astro site presents the concept.

Assignment spec: [INSTRUCTIONS.md](INSTRUCTIONS.md). Work log: [WORKLOG.md](WORKLOG.md). Validation record: [Documentation/VALIDATION.md](Documentation/VALIDATION.md).

## Status at a glance

| Area | Status |
|---|---|
| 4D project compiles (whole project, tool4d 21.3 LTS) | Verified |
| Domain model, catalog (7 tables, 6 relations) | Implemented |
| Batch lifecycle with audit trail and idempotent repeat | Implemented, acceptance-tested |
| Harvest recording, lot codes, allocation with over-allocation guard | Implemented, acceptance-tested |
| Forecast (expected harvest week and grams) | Implemented, reconciled in tests |
| Traceability certificate (plain text) | Implemented, acceptance-tested |
| External APIs: Open-Meteo and GBIF via 4D HTTP client | Implemented; live responses received in the test run |
| Dashboard form (native, list box + detail + actions) | Schema-valid, compiled; **not driven in a running window** |
| Persistence across restart (second process, same data file) | Verified (5/5) |
| PDF documents and print | **Not implemented** |
| Themes, light/dark, saved preferences, saved searches | **Not implemented** |
| Hero transitions, guided tutorial | **Not implemented** |
| Astro featured site | Built locally and on GitHub Pages; hero checked in browser; artwork is hand-drawn SVG |
| AI-generated imagery via OpenRouter | **Not done** (see below) |

## Repository layout

```
Project/                 4D project (Verdant.4DProject, catalog, classes, methods, forms)
  Sources/catalog.4DCatalog       data model
  Sources/Classes/                domain services and external API client
  Sources/Methods/                seed, acceptance and reopen tests, dashboard actions
  Sources/Forms/Dashboard/        main window
  Sources/DatabaseMethods/        onStartup (seeds once, opens dashboard)
Documentation/           validation record and evidence from test runs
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

Derived values are not stored: the forecast and the lot balance are calculated from records. The lot balance is grade A + grade B minus allocations.

## Business rules and transactions

- **Lifecycle**: `sown → germinating → growing → harvesting → closed`. Only the next state is accepted. Repeating the current state is an idempotent success that writes nothing. Each accepted change writes a `StateChanges` record in the same transaction.
- **Harvest**: only for a batch in `harvesting`; weights must be non-negative and total more than zero; the lot code is `VH-<year>-<id>`.
- **Allocation**: the balance is re-checked inside the transaction. Allocating more than the remaining grams is rejected and saves nothing.
- **Batch creation**: unique code, known variety and room, trays within the room's capacity.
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

## Effort: tokens and time

| Measure | Value | Basis |
|---|---|---|
| Session start | 2026-12-26 10:38:03 UTC | environment clock |
| Session end | 2026-12-26 10:49:13 UTC | environment clock at last check |
| Total duration | 11 min 10 s (wall clock, includes waiting for tool runs) | end − start |
| Tokens spent | about 220,000 (estimate) | difference in the session's remaining-budget counter (15,000,000 at start, about 14.78 million at wrap-up); not a billed count, and the session's own model usage may differ |

The per-step log is in [WORKLOG.md](WORKLOG.md).

## Limitations and deferred work

- No PDF generation or printing. The certificate is plain text.
- No themes, light/dark appearance, preferences, saved searches or search history.
- No guided in-app tutorial and no Hero transitions.
- The dashboard has no full search or analytics; it shows open batches, the forecast total and actions.
- Nutrient inventory, quality-control records and subscriptions are not modelled yet.
- No GUI test; no screenshots from a running 4D window.
- Compiled standalone application not produced.
- Concurrency: single-user per data file, beyond the transaction-level balance check.
