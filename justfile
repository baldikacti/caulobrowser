# https://just.systems

# List available recipes
default:
    @just --list

# ── Development ──────────────────────────────────────────────────────────────

# Run the app with hot reload (dev/run_dev.R)
run:
    Rscript -e "golem::run_dev()"

# Regenerate roxygen docs and NAMESPACE
document:
    Rscript -e "devtools::document()"

# Sync DESCRIPTION Imports with the packages used in the code
deps:
    Rscript -e "attachment::att_amend_desc()"

# Format R code with air
format:
    air format .

# Install the package locally
install:
    Rscript -e "devtools::install(upgrade = 'never')"

# Compile README.md from README.Rmd
build_readme:
    Rscript -e "devtools::build_readme()"

# ── Checks ───────────────────────────────────────────────────────────────────

# Run unit tests
test:
    Rscript -e "devtools::test(reporter = 'summary')"

# Open an interactive test coverage report
coverage:
    Rscript -e "devtools::test_coverage()"

# Full R CMD check (run before releasing)
check:
    Rscript -e "devtools::check()"

# ── Build ────────────────────────────────────────────────────────────────────

# Remove build outputs
clean:
    rm -rf deploy

# Build the source package tarball into deploy/
build: clean
    mkdir -p deploy
    Rscript -e "devtools::build(path = 'deploy')"

# ── Docker (local) ───────────────────────────────────────────────────────────

# Run the app locally with docker compose (extra flags pass through, e.g. --build)
run_docker *args:
    docker compose --env-file .env up {{args}}

# Stop and remove the local docker compose containers
stop_docker:
    docker compose --env-file .env down

# ── Release ──────────────────────────────────────────────────────────────────

# Bump version in DESCRIPTION and add a NEWS.md heading (major, minor, patch, dev)
bump which="minor":
    Rscript -e "usethis::use_version('{{which}}')"

# Tag vX.Y.Z and publish a GitHub release from NEWS.md (the tag triggers the Docker build)
release:
    #!/usr/bin/env bash
    set -euo pipefail
    [ "$(git branch --show-current)" = "main" ] || { echo "Not on main"; exit 1; }
    git diff --quiet && git diff --cached --quiet || { echo "Uncommitted changes"; exit 1; }
    git fetch origin
    [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "main is not in sync with origin/main"; exit 1; }
    Rscript -e "usethis::use_github_release()"

# After a release: bump to the next development version (X.Y.Z.9000) and push
dev_version:
    Rscript -e "usethis::use_dev_version(push = TRUE)"
