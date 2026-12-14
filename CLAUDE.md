# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

### Run the app

```r
# Development (hot reload)
golem::run_dev()

# Production
caulobrowser::run_app()
```

### Connect to the database

No database ships with the package — `CAULOBROWSER_DB_PATH` must point to a
`.duckdb` file (set in `.Rprofile` for local development).

```r
con <- DBI::dbConnect(
    duckdb::duckdb(),
    Sys.getenv("CAULOBROWSER_DB_PATH")
  )
```

### Test

```r
devtools::test()                                                        # all tests
testthat::test_file("tests/testthat/test-fct_database.R")              # single file
```

### Check / lint

```r
devtools::check()      # full R CMD check (run before deploying)
```

### Dependency management

```r
attachment::att_amend_desc()   # sync DESCRIPTION with actual imports
usethis::use_package("pkg")    # add a new dependency
golem::document_and_reload()   # rebuild docs + reload
```

### justfile shortcuts

Common tasks are wrapped in the [justfile](justfile) (`just` with no args lists them):
`run`, `document`, `format` (air), `install`, `test`, `coverage`, `check`,
`build` (tarball into `deploy/`), `build_readme`, `run_docker` / `stop_docker`.

### R environment (rig)

The project library is managed by `rig proj` (`rproj.toml` manifest, `rproj.lock`,
library in `.rvenv/`). `DESCRIPTION` is the source of truth: after editing it
(e.g. `usethis::use_package()`, `attachment::att_amend_desc()`), run
`just rig_import` to copy its dependencies and version into `rproj.toml` and re-lock.
`just bump` does this automatically. `rproj.lock` is committed: the Docker image
installs from it (`rig proj sync --frozen`), so commit it whenever it changes.

- `just env` — lock + sync (build the dev environment)
- `just lock [-U]` / `just sync` — resolve / install; flags pass through
- `just upgrade pkg1 pkg2` — upgrade only those packages
- `just rig_status`, `just rig_check` — inspect / verify lock, library and code scan

## Development workflow

Standard usethis/devtools package workflow on GitHub:

1. Work on a feature branch off `main`; open a PR into `main`. PRs run
   R-CMD-check and test-coverage (Codecov reports status only, no PR comments —
   see `codecov.yml`).
2. Record user-facing changes under the top (development version) heading in `NEWS.md`.
3. Edit `README.Rmd` only; regenerate `README.md` with `just build_readme`.

### Releasing

1. `just bump [major|minor|patch]` — `usethis::use_version()` sets the release
   version in `DESCRIPTION` and the `NEWS.md` heading. Commit, PR, merge to `main`.
2. `just release` (on an up-to-date, clean `main`) — `usethis::use_github_release()`
   creates the `vX.Y.Z` tag and a GitHub release with the `NEWS.md` section as notes.
3. `just dev_version` — `usethis::use_dev_version(push = TRUE)` bumps to
   `X.Y.Z.9000` and pushes.

The `vX.Y.Z` tag triggers `.github/workflows/docker-publish.yml`, which builds
linux/amd64 + linux/arm64 images via `docker/github-builder` and pushes
`registry.harmonyhpc.io/baldikacti_umass_edu-pub/caulobrowser` tagged `X.Y.Z`
and `latest`. Docker images are only built on release tags. Registry credentials
come from the repo variable `HARMONY_USERNAME` and secret `HARMONY_PASSWORD`.

## Architecture

CauloBrowser is a **golem-based R package** that exposes a single Shiny app via `run_app()`. The golem framework wraps the app as an R package, so standard R package tooling (`devtools`, `testthat`) applies throughout.

### Data layer

All data lives in a **DuckDB** embedded database opened in read-only mode per session. No database is bundled with the package: the path comes solely from the `CAULOBROWSER_DB_PATH` environment variable (set in `.Rprofile` locally, in the `Dockerfile` for containers). Database-backed tests skip when it is unset. 

Read the database schema from [here](DATABASE_SCHEMA.md).

### UI / server

`R/app_ui.R` defines a three-tab bslib navbar (Gene Browser, About, Download). `R/app_server.R` manages the DuckDB connection lifecycle and calls module servers. All UI is composed from Shiny modules.

### Shiny modules

| File                       | Module                 | Role                                                |
| -------------------------- | ---------------------- | --------------------------------------------------- |
| `R/mod_gene_search.R`    | `mod_gene_search`    | Text input → reactive gene records                 |
| `R/mod_overview_table.R` | `mod_overview_table` | Reactable gene summary table with external DB links |
| `R/mod_expression.R`     | `mod_expression`     | Expression plots (ggiraph), strain selector         |
| `R/mod_de_heatmap.R`     | `mod_de_heatmap`     | Comparison heatmaps (ggiraph), data_type selector   |
| `R/mod_gene_viewer.R`     | `mod_gene_viewer`     | Jbrowse-based IGV-like gene viewer                  |
| `R/mod_caulochat.R`      | `mod_caulochat`      | AI chat interface (querychat/ellmer) for DB queries |

### Plotting

`R/fct_plots.R` contains:

- `plot_expression_timecourse()` — multi-gene interactive ggplot2 line chart using ggiraph
- `plot_single_expression()` — single-experiment variant
- `render_cell_schematic()` — custom SVG of Caulobacter cell with protein positions
- `plot_de_heatmap()` - plots heatmaps from log2foldchange results and facets on data_type

### Configuration

`inst/golem-config.yml` is read by `get_golem_config()` from `R/app_config.R`. The `default` block reads the database path from `CAULOBROWSER_DB_PATH` (no fallback); environment-specific overrides (`production`, etc.) can be added there.

CauloChat's LLM backend is resolved in `R/fct_llm_config.R`. The `CAULOCHAT_PROVIDER`, `CAULOCHAT_MODEL`, `CAULOCHAT_BASE_URL` and `CAULOCHAT_API_KEY` env vars override the YAML file named by `CAULOCHAT_CONFIG` (template: `inst/caulochat-config.example.yml`). The provider is any `ellmer::chat_*()` suffix. With no provider set, the chat tab shows a "not configured" card. Tests use `local_caulochat_config()` / `local_caulochat_env()` from `tests/testthat/helper-caulochat.R`.
