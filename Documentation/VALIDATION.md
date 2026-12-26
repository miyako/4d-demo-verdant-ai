# Validation record

Environment: macOS, tool4d from 4D 21.3 LTS (build 100719), project compatibility version 2100. All checks below were run headlessly with tool4d unless marked otherwise. Evidence files are in `Documentation/validation/`.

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

## Native 4D PDF printing: not achieved

The PDF documents use the built-in writer `VerdantPDF` (4D code only). I tried the 4D print path, which needs the option codes confirmed first:
- Confirmed from the installed 4D 21.3 resources (`Contents/Resources/en.lproj/4D_ConstantsEN.xlf`): the generic PDF driver name `_4d_pdf_printer`; "Destination option" = 9; "Spooler document name option" = 12; `SET PRINT OPTION` and `Print form` exist.
- Not confirmed: the value meaning for "Destination option" that writes a PDF file. No local documentation gives it. The encyclopedia cache on this machine is empty.
- Headless runs: `SET CURRENT PRINTER("_4d_pdf_printer")` works (the current printer becomes `_4D_PDF_PRINTER`), and `OPEN PRINTING JOB` / `CLOSE PRINTING JOB` run. `Print form` returned height 0 and wrote no file for destination values 0 to 4 with the output path set in option 12 and in the destination option. The experiment method and its test form were removed from the project.

So the PDFs are not produced by the 4D print engine. They are produced by the custom writer, which is verified by the parse checks above.

## GUI check

Not performed beyond one window capture. What was seen:
- The tutorial window, step 1 of 6, captured by window number after the form fix (`site/public/screens/tutorial-step1.png`). Its label is readable.
- Nothing else in the dashboard was seen or driven. The dashboard sits behind the modal tutorial, and this environment cannot send clicks or keys to 4D (System Events returned error -1728, accessibility not allowed).

## Not run

- No compiled standalone application was built or launched.
- The dashboard window itself has not been opened, clicked or viewed.
