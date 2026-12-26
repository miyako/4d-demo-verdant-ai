# Validation record

Environment: macOS, tool4d from 4D 21.3 LTS (build 100719), project compatibility version 2100.

| Gate | Command | Result |
|---|---|---|
| Catalog XML | `xmllint --noout Project/Sources/catalog.4DCatalog` | pass |
| Dashboard form schema | `formsSchema.json` from the 4D 21.3 LTS app, applied with `jsonschema` | pass (after fixing `multiline` to `"yes"`) |
| Whole-project compile | `tool4d --project Project/Verdant.4DProject --dataless --skip-onstartup --startup-method=VD_Compile` | `success: true`, 0 errors (`Documentation/validation/compile-result.json`) |
| Acceptance, fresh data file (54 checks) | `tool4d ... --data test-data/acceptance.4DD --create-data --skip-onstartup --startup-method=VD_Test` | 24 / 24 (`verdant-acceptance.json`) |
| Reopen, second process, same data file (10 checks) | `tool4d ... --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_Reopen` | 5 / 5 (`verdant-reopen.json`) |
| External APIs, live | Included in the acceptance run | Open-Meteo returned current conditions; GBIF returned usageKey 7403263 for *Lactuca sativa* |
| Astro site build | `npm run build` in `site/` | builds `dist/index.html`; figures verified by grep |
| Site hero, rendered | Built-in browser, `astro preview` | hero and SVG artwork render |
| Certificate PDF | `VerdantReports.certificatePDF` run by VD_Test | file exists, non-empty, starts with %PDF-1.4; parsed with `pdfinfo` (1 page) and `pdftotext` (text extracted) |
| Production report PDF | `VerdantReports.productionPDF` run by VD_Test | same checks; 1 page; `pdftotext` shows batches, lots, QC, nutrients and subscriptions |
| Dashboard form schema | `formsSchema.json` | valid after adding filter, theme and PDF controls |
| Tutorial form schema | `formsSchema.json` | valid |

## GUI check

- Not performed. I did not try to open a window: tool4d is used here only to run project methods headlessly, and nothing in this environment drives or captures a form window. The dashboard form and tutorial form are schema-valid and compile, but no button, filter, theme or tutorial step was driven in a window.
- Theme colours are applied with `OBJECT SET RGB COLORS` in form context. They were not checked visually.

## Not run

- No compiled standalone application was built or launched.
- PDF documents do not use the 4D print engine (`PRINT FORM`). The option codes for print-to-PDF could not be confirmed from the local documentation, so the writer produces PDF 1.4 directly.
- No compiled standalone application was built or launched.
- GitHub Pages: deployed by the workflow on push to `main`; the live URL returned HTTP 200 with the site content. The first run failed because `site/src/data` was git-ignored; fixed in a later commit.
