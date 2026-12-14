# caulobrowser (development version)

# caulobrowser 0.16.0

* The Fitness Browser shows a red warning between the display filters and the
  heatmap when a searched gene is annotated as essential (Christen et al. 2011
  Tn-seq) in `genes.essential`, along with any other notes for that gene.
* The overview table's "Essential" row shows decoded text (e.g. "Christen, et
  al." instead of "Christen%2C et al."), with multiple notes separated by "; ".

# caulobrowser 0.15.1

* Adds rpoj.lock back to git.

# caulobrowser 0.15.0

* Build updates.

# caulobrowser 0.14.1

* Adds citations to Localization section.
* Updates DATABASE_SCHEMA and `data_dict.yaml`

# caulobrowser 0.14.0

- The gene overview table shows Localisome mCherry-fusion localization for the
  C- and N-terminal fusions, with links to the images, from the new
  `genes.localisome` column.
- The Gene Viewer loads JBrowseR only when its tab is first opened to reduce
  load times.

# caulobrowser 0.13.1

- Fix non-ASCII characer in `mod_caulochat`.

# caulobrowser 0.13.0

- Adds the new CauloBrowser logo, drawn by Frank Santoriello.
- Groups the Gene Browser results into a single accordion and replaces the
  search `wellPanel()` with a bslib card, removing the custom CSS they needed.
- DuckDB now spills large queries to the session temp directory instead of
  next to the database file, so it works when the database is on a read-only
  mount.

# caulobrowser 0.12.0

- CauloChat's LLM backend is now configurable with the `CAULOCHAT_PROVIDER`,
  `CAULOCHAT_MODEL`, `CAULOCHAT_BASE_URL` and `CAULOCHAT_API_KEY` env vars, or
  a YAML file set by `CAULOCHAT_CONFIG`. Any ellmer provider works (LiteLLM and
  other OpenAI-compatible gateways, Ollama, Anthropic, OpenAI, Gemini, …).
- **Breaking:** the hardcoded LiteLLM endpoint is removed. CauloChat is
  disabled, with setup instructions shown, until a provider is configured.

# caulobrowser 0.11.3

- Update Downloads section
- Adds a GitHub icon
- Move the development dependency management to `rig`.
- Unify the Dockerfiles

# caulobrowser 0.11.2

- Patch the data-dict.yaml
- Update R dependencies

# caulobrowser 0.11.1

- Fixes an issue where in the new DuckDB package the extensions are loaded in to TMP location.

# caulobrowser 0.11.0

- Moves CauloChat to a chat-first interface and enables queries across
- Changes caulochat AI model to locally hosted `qwen3-8-27b` that is hosted on the Harmony cluster.
  multiple database tables (`querychat` >= 0.4.0, `shinychat` >= 0.5.0).
- Updates the Gene Viewer to the new JBrowseR API (`JBrowseR` >= 0.13.0,
  installed from `gmod/JBrowseR`).
- Adds a Development Team section to the About page and README.
- Updates the Docker base image to R 4.6.1.
- Minor conviniece improvements to `justfile`.
- Fixes test suite errors and warnings.

# caulobrowser 0.10.0

- Adds `microarray` experiments to expression heatmaps.
- Database updated with 75 new experiments.

# caulobrowser 0.9.3

- Changes the caulochat model to `claude-sonnet-4-6`.

# caulobrowser 0.9.2

* Removes the bundled example DuckDB database from `inst/extdata`; the database
  path now comes solely from the `CAULOBROWSER_DB_PATH` environment variable.
  Database-backed tests skip when it is unset.
* Renders the experiment `Notes` field as markdown, so `[text](url)` links
  display as links.

# caulobrowser 0.9.1

* Fixes the ClaudeChat base_url

# caulobrowser 0.9.0

* Adds ability to download Caulochat history.
* Updates the Caulochat model to `claude-sonnet-5`

# caulobrowser 0.8.0

* Fixes CauloChat bug and improves system prompts.
* Improves CauloChat reactable table styling.
* Fixes Docker container system dependency issues.

# caulobrowser 0.7.0

- Adds the alpha version of the CauloChat feature.

# caulobrowser 0.6.0

- Adds mRNA and protein quantification data types to the expression browser.
- Updates database schema to support quantification data.
- Bundles an example DuckDB database in `inst/extdata` for offline development and testing; removes the standalone `generate_example_database()` export.
- Splits Docker build into separate base and runtime images to speed up CI builds.
- Skips package build and tests in CI when no package files changed.
- Updated R dependencies.

# caulobrowser 0.5.0

- Added fitness data from [Price, M.N., Wetmore, K.M., Waters, R.J. et al.](https://www.nature.com/articles/s41586-018-0124-0#Abs1)
- Updated dependencies.

# caulobrowser 0.4.0

- Adds filter controls to the differential expression heatmap.
- Adds GitHub Actions CI: automated Docker image publishing, R CMD check, and test coverage reporting on pull requests and pushes.
- Expands test coverage across database query functions.

# caulobrowser 0.3.0

- Adds operon track to the genome viewer.
- Docker image now includes the Pelican binary to support programmatic database download.

# caulobrowser 0.2.3

- Switches genome viewer track data storage from AWS to OSN (Open Storage Network) pod.

# caulobrowser 0.2.1

- Fixes JBrowseR genome viewer not launching when the tab is clicked directly.

# caulobrowser 0.2.0

- Splits the data section into separate Expression Browser and Fitness Browser tabs.
- Expands the Gene Overview table with additional annotation fields.
- Adds STRING and PaperBlast links to the Gene Overview table.
- Adds a link from the Gene Overview table to the genome viewer for the selected gene.
- Updates the genes table schema and GFF indexes for the genome viewer.

# caulobrowser 0.1.2

- Adds gene feature index to improve [JBrowseR](https://gmod.org/JBrowseR/index.html) genome viewer performance.

# caulobrowser 0.1.1

- Adds [JBrowseR](https://gmod.org/JBrowseR/index.html) as the genome viewer tool.
- Fixes JBrowseR viewer layout and resolves a runtime dependency on `libssl`.

# caulobrowser 0.1.0

- Initial release.
- Interactive expression timecourse plots with experiment details (ggiraph).
- Differential expression heatmaps with experiment details.
- Gene Overview table with collapsible sections.
- Gene search by locus tag, legacy tag, or gene name.
- Docker builds and justfile for convenience commands.
