# Validation record

Environment: macOS, tool4d from 4D 21.3 LTS (build 100719), project compatibility version 2100.

| Gate | Command | Result |
|---|---|---|
| Catalog XML | `xmllint --noout Project/Sources/catalog.4DCatalog` | pass |
| Dashboard form schema | `formsSchema.json` from the 4D 21.3 LTS app, applied with `jsonschema` | pass (after fixing `multiline` to `"yes"`) |
| Whole-project compile | `tool4d --project Project/Verdant.4DProject --dataless --skip-onstartup --startup-method=VD_Compile` | `success: true`, 0 errors (`Documentation/validation/compile-result.json`) |
| Acceptance, fresh data file | `tool4d ... --data test-data/acceptance.4DD --create-data --skip-onstartup --startup-method=VD_Test` | 24 / 24 (`verdant-acceptance.json`) |
| Reopen, second process, same data file | `tool4d ... --data test-data/acceptance.4DD --skip-onstartup --startup-method=VD_Reopen` | 5 / 5 (`verdant-reopen.json`) |
| External APIs, live | Included in the acceptance run | Open-Meteo returned current conditions; GBIF returned usageKey 7403263 for *Lactuca sativa* |
| Astro site build | `npm run build` in `site/` | builds `dist/index.html`; figures verified by grep |
| Site hero, rendered | Built-in browser, `astro preview` | hero and SVG artwork render |

## Not run

- The dashboard form was not opened in a running window. Its schema is valid and its methods compile, but no GUI interaction test was run.
- No compiled standalone application was built or launched.
- Certificate PDF and report PDF were not implemented.
- GitHub Pages: deployed by the workflow on push to `main`; the live URL returned HTTP 200 with the site content. The first run failed because `site/src/data` was git-ignored; fixed in a later commit.
