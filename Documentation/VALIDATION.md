# Validation record

Environment: macOS, tool4d from 4D 21.3 LTS (build 100719), project compatibility version 2100. All checks below were run headlessly with tool4d unless marked otherwise. Evidence files are in `Documentation/validation/`.

## Brief acceptance gates (final pass)

Each gate is graded pass, fail or not tested. Headless evidence is a tool4d run on a fresh or existing data file; runtime evidence is a screencapture of the running 4D 21.3 app (`Documentation/validation/gui/runtime-*.png`).

| Gate | Result | Evidence |
|---|---|---|
| Clean first launch: fresh data file, normal startup, first window shown | Pass (runtime). The first window is the tutorial, step 1 of 6, on the normal start (the dashboard opens behind it when the tutorial closes). | `Documentation/validation/gui/runtime-gui-first-launch.png`, captured by window number from PID 17570 (`--data` set to a new file, `test-data/first-launch-135148.4DD`). The seed on a fresh file is covered by `verdant-acceptance.json`. |
| Second launch, no duplicate seed | Pass | `verdant-acceptance.json` ("second seed does not duplicate data"); `verdant-views.json` (4 batches listed once each in `runtime-views-02-timeline.png`) |
| Positive scenario (sample lot, roast-to-harvest-to-allocation, forecast, certificate) | Pass | `verdant-acceptance.json` 54/54 |
| Invalid input rejected, no record changed | Pass | `verdant-invalid.json` 46/46 (every service: batches, harvests, allocations, nutrients, quality, subscriptions, preferences, saved searches, certificate, PDF, external API, filter) |
| Save, close, reopen | Pass (second process, same data file) | `verdant-reopen.json` 10/10 |
| Seed idempotence | Pass | `verdant-acceptance.json` (second seed); the GUI reopen shows no extra seed records |
| Tutorial skip | Pass (headless); runtime capture of the step before Done | `verdant-tutorial.json`; `runtime-tutorial-skip-step2.png` |
| Tutorial resume (leave mid-way, reopen, continue at the same step) | Pass (headless); runtime capture | `verdant-tutorial.json`; `runtime-tutorial-resume-step4.png` |
| Tutorial replay (from step 1 after completion) | Pass (headless); runtime capture | `verdant-tutorial.json`; `runtime-tutorial-replay-step1.png` |
| Report (production PDF) | Pass: native print, read back as text | `production-report.pdf` (1 page), `pdftotext` output matches the records |
| Runtime capture of the default first window | Pass: the dashboard default state | `runtime-dashboard-01-default.png` (captured by the flag sequence, not by a normal first start) |

Not tested: any click by a person or by automation (see the GUI section).

Failures found and fixed in this pass (see WORKLOG, round 5):
- Advancing a closed batch wrote an empty state. Fixed; covered by `verdant-invalid.json`.
- **First launch on a new data file raised a type error** (`VerdantPreferences.startIndex`, a Null tutorial step on a new preferences record). Found by the fresh-data first launch: the first window was a 4D syntax-error dialog (`Documentation/validation/gui/runtime-gui-first-launch-before-fix-syntax-error.png`, PID 17262, stopped by PID after the modal error ignored TERM). Fixed by setting the step on creation and converting it to an integer; the fixed launch shows the tutorial (PID 17570, stopped by PID).

## Gates

| Gate | Command | Result |
|---|---|---|
| Catalog XML | `xmllint --noout Project/Sources/catalog.4DCatalog` | pass |
| Whole-project compile | `tool4d --project Project/Verdant.4DProject --dataless --skip-onstartup --startup-method=VD_Compile` | `success: true`, 0 errors (`compile-result.json`) |
| Dashboard form schema | `formsSchema.json` from the 4D 21.3 LTS app, via `jsonschema` | valid |
| Tutorial form schema | same | valid |
| Acceptance, fresh data file | `tool4d ... --data test-data/acceptance.4DD --create-data --skip-onstartup --startup-method=VD_Test` | 54 / 54 (`verdant-acceptance.json`) |
| Reopen, second process, same data file | `tool4d ... --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_Reopen` | 10 / 10 (`verdant-reopen.json`) |
| Dashboard controls, headless | `tool4d ... --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_TestDashboard` | 23 / 23 (`verdant-dashboard.json`) |
| External APIs, live | in the acceptance run and the dashboard run | Open-Meteo returned current conditions; GBIF returned usageKey 7403263 for *Lactuca sativa* |
| Certificate PDF | `VerdantReports.certificatePDF`, in VD_Test and the dashboard run | file exists, non-empty, `%PDF-1.4` header; `pdfinfo` 1 page; `pdftotext` extracts the text (`certificate-VH-2026-0002.pdf`) |
| Production report PDF | `VerdantReports.productionPDF`, in VD_Test and the dashboard run | same checks; `pdftotext` shows batches, lots, QC, nutrients, subscriptions (`production-report.pdf`) |
| Site build (secondary) | `npm run build` in `site/` | builds; the tutorial screenshot is referenced and loads |

Note on an earlier failure: a run failed with `Intercepted 4D Dialog: [MESSAGE]` while the 4D GUI instance held the same project open. Stopping that instance cleared it. This was not a product defect.

## Dashboard control verification

Every dashboard control's behaviour lives in `VerdantDashboard` and is called with a state object instead of the window's `Form`. `VD_TestDashboard` runs these headlessly. The form methods are one-line wrappers, so the wrapper call itself is the only part not run.

| Control | Behaviour method | Headless result |
|---|---|---|
| Form On Load | `refresh`, `applyTheme` | behaviour checked; the On Load call itself not run |
| Batch list (selection) | object method sets `detailText` only | **not run** (GUI selection) |
| Advance lifecycle state | `advance` | advances a fresh batch sown to germinating; refused without a selection |
| Record harvest (demo) | `harvest` | refused before harvesting; records a lot on a harvesting batch |
| Traceability certificate | `certificate` | shows the certificate text with the TRACEABILITY heading |
| Outdoor weather (Open-Meteo) | `weather` | live response received |
| Refresh | `refresh` | rows and status line checked |
| Apply filter | `applyFilter` | state filter and text filter checked |
| Save search | `saveSearch` | stores a search and increases the count |
| Next saved search | `nextSearch` | applies the stored filter |
| Theme | `cycleTheme`, `applyTheme` | saved theme changes; colour tokens match; five more steps return to the same combination |
| Certificate PDF | `pdf("certificate")` | writes a PDF that parses |
| Production PDF | `pdf("report")` | writes a PDF that parses |
| Tutorial (open) | `VD_DashboardTutorial` (`DIALOG`) | **not run** (modal dialog) |
| Tutorial Next / Back | `VerdantTutorial.move` | stops at the first and last step; moves one step |
| Tutorial Done | `CANCEL` | **not run** (GUI) |

Colours: `OBJECT SET RGB COLORS` is called with the token values, and the token values are tested. The on-screen appearance was not checked beyond the captured tutorial window (light theme).

## Round 3: operations views (GUI captures)

Views added to the product: growing rooms, lifecycle timeline, harvest forecast (bars), production ledger, allocations, nutrients and quality checks, subscriptions. They are opened from the dashboard's "Operations views" button. The data behind them is `VerdantViews` (headless check `VD_TestViews`: 16/16).

Captures: `Documentation/validation/gui/views-01-rooms.png` … `views-07-subscriptions.png` and `dashboard-10-after-views.png`. Each state was produced by code, not by a click: the scripted sequence (`VD_ViewsVerifyStep`, reached from `VD_GUIVerifyStep` step 10) shows each view and captures the window. The earlier captures of the dashboard and tutorial were re-taken in the same run.

Automation attempt: System Events was asked to read the 4D window (to click through the views). It returned error -1719: "osascriptには補助アクセスは許可されません" (assistive access is not allowed for osascript). No click was attempted, no permission was requested or changed. So no capture in this round was clicked by automation.

Clicked by a person: nothing in this round. Not verified by a person: every button (nav column, dashboard "Operations views", Close), list box row selection, scrolling, and any state that depends on a user action.

Two layout fixes made while reviewing the captures: the forecast note showed over the timeline (now shown only in the forecast view), and list box column totals were wider than the visible area (now 800 points), which clipped the last column.

## Native 4D PDF printing: works

The earlier probe failed for two reasons, both now fixed:
- Destination: the print-to-file destination is option 3 (`SET PRINT OPTION(Destination option; 3; path)`, as the bundled `print_form_to_file` asset does), not 9.
- Markers: a detailPrinter form with no `markerHeader` and `markerBody` prints blank pages with no error (4dform/references/printing.md). The `CertificatePrint` form declares `markerHeader: 0` and `markerBody: 842`.

`VD_PrintPDF` prints each page of text with `Print form("CertificatePrint"; data; Form detail)` inside one printing job. The certificate and the production report use it; the custom writer is removed.

Checks: acceptance 54/54, reopen 10/10, views 16/16, dashboard 23/23 all pass with the native PDFs. The production report was rendered and read back with `pdfinfo` (1 page) and `pdftotext`, and the text matches the records. Probe output: `Documentation/validation/native-probe.pdf` (2 pages).

Limits: the PDF is text only (one font size, one column); no images or tables with rules.

## Launch path and how captures were made

No project skill in this repository covers launching 4D (the `run` skill's first check found none). The path used:
- Headless checks: `tool4d --project Project/Verdant.4DProject --data test-data/acceptance.4DD --skip-onstartup --startup-method=<method>`. Methods: `VD_Test`, `VD_Reopen`, `VD_TestViews`, `VD_TestDashboard`, `VD_PrintProbe`.
- GUI: `scripts/gui-verify.sh` writes a flag file (`gui-verify.json`) at the package root, starts the 4D 21.3 LTS (100719) binary with the project, and waits for it to quit. The flag enables `VD_GUIVerifyStep` (dashboard), `VD_TutorialVerifyStep` and `VD_ViewsVerifyStep`. Each state is set in code and captured with `scripts/gui-capture.py` (window-server lookup, then `screencapture -l`). The sequence ends with `QUIT 4D`, and the flag is removed.
- The 4dcli bundled startup methods (`project_form_to_image`, `dialog_screenshot`) were not used. They would give static previews or a single capture after On Load; the flag sequence gives runtime captures after each state change.
- Recommendation: run `/run-skill-generator` on this project so the launch path, the flag mechanism and the capture script are kept as a project skill.

Labels: every GUI capture is a runtime render (`runtime-*.png`). The forecast and layout checks were done on those renders.

## Chart checks (dataviz skill)

The forecast is one series, so it needs no legend. It has one hue, `#2F7D4A`, which the validator passes on the card surface (`validate_palette.js`: lightness, chroma, contrast all pass). The earlier dark green failed the chroma floor. Only the largest week carries a value label; the other values are in the table beside it (`lbForecast`). The table is the table view. One axis, no dual axis. Not built: a hover tooltip (a 4D form has no hover layer here), and the rooms and ledger views are tables rather than charts.

## GUI captures produced by code (not clicks)

Run with `scripts/gui-verify.sh`, which opens the Verdant project in the 4D 21.3 LTS (100719) GUI with a flag file present. The flag only enables a scripted sequence (`VD_GUIVerifyStep` on the dashboard, `VD_TutorialVerifyStep` on the tutorial). Each state is changed in code and captured on the next timer tick with `screencapture -l` of the 4D window, via `scripts/gui-capture.py`. The flag is removed when the run ends; without it the application starts normally.

No click, key press or System Events call was made in these captures. Every state below was produced by code.

| Capture (`Documentation/validation/gui/`) | State, set in code | Shown in the capture |
|---|---|---|
| `dashboard-01-default.png` | window after On Load | default dashboard, all batches |
| `dashboard-02-batch-selected.png` | `Form.currentBatch` set to the first row | detail line names the batch |
| `dashboard-03-filter-harvesting.png` | state filter "harvesting" applied (`applyFilter`) | 3 batches shown, status line updated |
| `dashboard-04-theme-light.png` | saved theme set to Verdant Classic, light | light surfaces |
| `dashboard-05-theme-dark.png` | saved theme set to Verdant Classic, dark | dark surfaces; byte-identical to 03 because the saved theme was already dark when 03 was taken |
| `dashboard-06-batch-for-pdf.png` | batch VB-2610-02 picked from the visible rows | selection set in code |
| `dashboard-07-certificate-pdf-result.png` | certificate PDF action (`pdf("certificate")`) | "PDF written: /PACKAGE/output/certificate-VH-2026-0003.pdf (1 page, 2485 bytes)" |
| `dashboard-08-report-pdf-result.png` | production report action (`pdf("report")`) | production report message |
| `dashboard-09-after-tutorial.png` | after the tutorial dialog closed | dashboard unchanged; byte-identical to 08 |
| `tutorial-01.png` … `tutorial-06.png` | tutorial steps 1 to 6, each set in code | each step title and body, "Step n of 6" |

Two findings from these runs:
- A programmatic re-filter replaces the batch collection, and the list box then clears its current item. The first PDF capture showed "Select a batch first" for that reason. The verification now picks the batch from the rows already shown, and the PDF action succeeded. The same reset would occur after any filter change, so a selection must be made after the last filter change.
- Header text objects were drawn with the title colour as their background (light blocks). Fixed by using the header colour as the background; `dashboard-05` and later show the fix.

What these captures do not show: any user click, the Theme, Tutorial and Apply filter buttons pressed by a person, and the list box selection made by a person.

## GUI check

Not verified by a person. The captures above were taken from the running application, but every state was set in code. The following remain unverified:
- Clicking a row in the batch list (the detail line from the user's own selection).
- Pressing Theme, Tutorial, Apply filter, Save search, Next saved search, Advance lifecycle state, Record harvest, Traceability certificate, Outdoor weather, Refresh, Certificate PDF and Production PDF with the mouse or keyboard. The methods behind them were run headlessly (the control table above) and the PDF and theme states were run in code (the captures).
- Tutorial Next, Back and Done pressed by a person (the captures step through them in code, and Next/Back logic is tested headlessly).
- Typing into the filter fields.
- Any state that depends on timing of a real user, such as double-click or long press.

Automation note: System Events control of 4D was not used. An earlier System Events call failed with error -1728 (accessibility not allowed), and no permission was requested or changed.


## Not run

- No compiled standalone application was built or launched.
- No user click or key press was made in the 4D app.
