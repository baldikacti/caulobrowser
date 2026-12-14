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

# Format R code with air
format:
    air format .

# Install the package locally
install:
    Rscript -e "devtools::install(upgrade = 'never')"

# Compile README.md from README.Rmd
build_readme:
    Rscript -e "devtools::build_readme()"

# ── Environment (rig) ────────────────────────────────────────────────────────

# Set up the dev environment: resolve rproj.lock and install all deps (incl. dev group)
env: lock sync

# Resolve dependencies into rproj.lock (extra flags pass through, e.g. -U to upgrade all)
lock *args:
    rig proj lock {{args}}

# Install the packages rproj.lock pins into .rvenv (extra flags pass through, e.g. --dry-run)
sync *args:
    rig proj sync {{args}}

# Upgrade only the named packages in rproj.lock, then install them
upgrade +pkgs:
    rig proj lock {{ prepend("-P ", pkgs) }}
    rig proj sync

# Copy DESCRIPTION's dependencies and version into rproj.toml, then re-lock
rig_import:
    rig proj import -i DESCRIPTION --dependencies --keep-description
    Rscript -e "v <- read.dcf('DESCRIPTION')[, 'Version']; x <- readLines('rproj.toml'); i <- grep('^version = ', x)[1]; x[i] <- sprintf('version = \"%s\"', v); writeLines(x, 'rproj.toml')"
    just env

# Show the project's manifest, lockfile and library status
rig_status:
    rig proj status

# Fail if rproj.lock, the library or rproj.toml are out of date with each other or the code
rig_check:
    rig proj lock --check
    rig proj sync --check
    rig proj scan --check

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
    rm -rf deploy .shinychat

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

# Bump version in DESCRIPTION and NEWS.md (major, minor, patch, dev), then sync rproj.toml
bump which="minor":
    Rscript -e "usethis::use_version('{{which}}')"
    just rig_import

# Tag vX.Y.Z and publish a GitHub release from NEWS.md (the tag triggers the Docker build)
release:
    #!/usr/bin/env bash
    set -euo pipefail
    version=$(Rscript -e "cat(read.dcf('DESCRIPTION')[, 'Version'])")
    [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Version $version is not a release version (X.Y.Z); run 'just bump' first"; exit 1; }
    [ "$(git branch --show-current)" = "main" ] || { echo "Not on main"; exit 1; }
    git diff --quiet && git diff --cached --quiet || { echo "Uncommitted changes"; exit 1; }
    git fetch origin
    [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "main is not in sync with origin/main"; exit 1; }
    Rscript -e "usethis::use_github_release()"

# After a release: bump to the next development version (X.Y.Z.9000) and push
dev_version:
    Rscript -e "usethis::use_dev_version(push = TRUE)"
