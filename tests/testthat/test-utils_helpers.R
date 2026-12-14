# ── is_present ────────────────────────────────────────────────────────────────

test_that("is_present returns TRUE for a non-empty string", {
  expect_true(is_present("hello"))
})

test_that("is_present returns FALSE for NULL", {
  expect_false(is_present(NULL))
})

test_that("is_present returns FALSE for NA", {
  expect_false(is_present(NA))
})

test_that("is_present returns FALSE for empty string", {
  expect_false(is_present(""))
})

# ── missing_val ───────────────────────────────────────────────────────────────

test_that("missing_val returns TRUE for NA", {
  expect_true(missing_val(NA))
})

test_that("missing_val returns TRUE for empty string", {
  expect_true(missing_val(""))
})

test_that("missing_val returns FALSE for a non-empty string", {
  expect_false(missing_val("hello"))
})

# ── na_or ─────────────────────────────────────────────────────────────────────

test_that("na_or returns the value when present", {
  expect_equal(na_or("hello"), "hello")
})

test_that("na_or returns em-dash for NULL", {
  expect_equal(na_or(NULL), "—")
})

test_that("na_or returns em-dash for NA", {
  expect_equal(na_or(NA), "—")
})

test_that("na_or returns em-dash for empty string", {
  expect_equal(na_or(""), "—")
})

test_that("na_or returns custom fallback when provided", {
  expect_equal(na_or(NA, or = "N/A"), "N/A")
})

test_that("na_or with md = TRUE renders a markdown link as an anchor", {
  result <- as.character(na_or(
    "See [the paper](https://example.com).",
    md = TRUE
  ))
  expect_match(
    result,
    '<a href="https://example.com">the paper</a>',
    fixed = TRUE
  )
})

test_that("na_or with md = TRUE keeps plain text intact", {
  expect_match(
    as.character(na_or("No links here", md = TRUE)),
    "No links here",
    fixed = TRUE
  )
})

test_that("na_or with md = TRUE still returns the fallback for missing values", {
  expect_equal(na_or(NA, md = TRUE), "—")
  expect_equal(na_or(NULL, md = TRUE), "—")
  expect_equal(na_or("", md = TRUE), "—")
})

# ── make_row ──────────────────────────────────────────────────────────────────

test_that("make_row returns a shiny.tag", {
  row <- make_row("Gene", "ctrA")
  expect_s3_class(row, "shiny.tag")
})

test_that("make_row tag name is tr", {
  row <- make_row("Gene", "ctrA")
  expect_equal(row$name, "tr")
})

test_that("make_row HTML contains th with label and td with value", {
  row <- make_row("Gene", "ctrA")
  html <- as.character(row)
  expect_equal(
    html,
    "<tr>\n  <th style=\"white-space: nowrap; font-weight: 600;\">Gene</th>\n  <td>ctrA</td>\n</tr>"
  )
})

test_that("make_row accepts a shiny tag as value", {
  val <- shiny::tags$strong("bold")
  row <- make_row("Label", val)
  expect_s3_class(row, "shiny.tag")
  expect_match(as.character(row), "<strong>bold</strong>")
})

# ── ext_link ──────────────────────────────────────────────────────────────────

test_that("ext_link returns a character string", {
  result <- ext_link("https://example.com", "Example")
  expect_type(result, "character")
})

test_that("ext_link contains href and target=_blank", {
  result <- ext_link("https://example.com", "Example")
  expect_match(result, 'href="https://example.com"', fixed = TRUE)
  expect_match(result, 'target="_blank"', fixed = TRUE)
})

test_that("ext_link contains the label text", {
  result <- ext_link("https://example.com", "Example")
  expect_match(result, "Example")
})

# ── opt_link ──────────────────────────────────────────────────────────────────

test_that("opt_link returns NULL for NA val", {
  expect_null(opt_link(NA, "https://example.com", "Link"))
})

test_that("opt_link returns NULL for empty string val", {
  expect_null(opt_link("", "https://example.com", "Link"))
})

test_that("opt_link returns a link string when val is present", {
  result <- opt_link("P0ABK2", "https://uniprot.org/P0ABK2", "UniProt")
  expect_type(result, "character")
  expect_match(result, "UniProt")
  expect_match(result, 'target="_blank"', fixed = TRUE)
})

# ── format_localisome ─────────────────────────────────────────────────────────

loc_json <- function(
  cl = NULL,
  ci = NULL,
  nl = NULL,
  ni = NULL,
  cc = NULL,
  nc = NULL
) {
  jsonlite::toJSON(
    list(
      cterm = list(localization = cl, image = ci, citation = cc),
      nterm = list(localization = nl, image = ni, citation = nc)
    ),
    auto_unbox = TRUE,
    null = "null"
  ) |>
    as.character()
}

test_that("format_localisome returns NA for genes not in the screen", {
  expect_identical(format_localisome(NA_character_), NA_character_)
})

test_that("format_localisome shows both fusions with image links", {
  result <- format_localisome(loc_json(
    "Middle OR Pole",
    "https://example.com/c.php?id=CC0012",
    "Pole",
    "https://example.com/n.php?id=CC0012"
  ))
  expect_match(
    result,
    "<b>C-term mCherry fusion:</b> Middle OR Pole",
    fixed = TRUE
  )
  expect_match(result, "<b>N-term mCherry fusion:</b> Pole", fixed = TRUE)
  expect_match(
    result,
    'href="https://example.com/c.php?id=CC0012"',
    fixed = TRUE
  )
  expect_match(
    result,
    'href="https://example.com/n.php?id=CC0012"',
    fixed = TRUE
  )
  expect_match(result, "<br>", fixed = TRUE)
})

test_that("format_localisome omits a fusion with no annotation or image", {
  result <- format_localisome(loc_json(
    "Central - Focus",
    "https://example.com/c"
  ))
  expect_match(result, "C-term", fixed = TRUE)
  expect_no_match(result, "N-term", fixed = TRUE)
  expect_no_match(result, "<br>", fixed = TRUE)
})

test_that("format_localisome keeps an image that has no annotation", {
  result <- format_localisome(loc_json(ni = "https://example.com/n"))
  expect_match(
    result,
    "<b>N-term mCherry fusion:</b> <i>not annotated</i>",
    fixed = TRUE
  )
  expect_match(result, 'href="https://example.com/n"', fixed = TRUE)
})

test_that("format_localisome keeps an annotation that has no image", {
  result <- format_localisome(loc_json(cl = "Stalk"))
  expect_equal(result, "<b>C-term mCherry fusion:</b> Stalk")
})

test_that("format_localisome links the citation DOI after the image", {
  doi <- "https://doi.org/10.1073/pnas.0901781106"
  result <- format_localisome(loc_json(
    cl = "Pole",
    ci = "https://example.com/c",
    cc = doi,
    nc = doi
  ))
  expect_equal(
    result,
    paste0(
      '<b>C-term mCherry fusion:</b> Pole (',
      '<a href="https://example.com/c" target="_blank">image</a>, ',
      '<a href="',
      doi,
      '" target="_blank">citation</a>)'
    )
  )
})

test_that("format_localisome links the citation when there is no image", {
  doi <- "https://doi.org/10.1073/pnas.0901781106"
  result <- format_localisome(loc_json(cl = "Stalk", cc = doi))
  expect_equal(
    result,
    paste0(
      '<b>C-term mCherry fusion:</b> Stalk (',
      '<a href="',
      doi,
      '" target="_blank">citation</a>)'
    )
  )
})

test_that("format_localisome does not show a fusion that has only a citation", {
  doi <- "https://doi.org/10.1073/pnas.0901781106"
  expect_equal(format_localisome(loc_json(cc = doi, nc = doi)), "—")
})

test_that("format_localisome returns an em-dash when both fusions are empty", {
  expect_equal(format_localisome(loc_json()), "—")
})

test_that("format_localisome escapes HTML in the annotation", {
  result <- format_localisome(loc_json(cl = "<script>x</script>"))
  expect_no_match(result, "<script>", fixed = TRUE)
})

# ── viewer_link ───────────────────────────────────────────────────────────────

test_that("viewer_link returns NULL when start_pos is NA", {
  ns <- shiny::NS("test")
  expect_null(viewer_link(NA, 100, ns))
})

test_that("viewer_link returns NULL when end_pos is NA", {
  ns <- shiny::NS("test")
  expect_null(viewer_link(1, NA, ns))
})

test_that("viewer_link returns NULL when start_pos is empty string", {
  ns <- shiny::NS("test")
  expect_null(viewer_link("", 100, ns))
})

test_that("viewer_link returns NULL when end_pos is empty string", {
  ns <- shiny::NS("test")
  expect_null(viewer_link(1, "", ns))
})

test_that("viewer_link returns a character string when both coords are present", {
  ns <- shiny::NS("test")
  result <- viewer_link(1000, 2000, ns)
  expect_type(result, "character")
})

test_that("viewer_link contains Shiny.setInputValue onclick", {
  ns <- shiny::NS("test")
  result <- viewer_link(1000, 2000, ns)
  expect_match(result, "Shiny.setInputValue")
})

test_that("viewer_link formats location with NC_011916 reference and coords", {
  ns <- shiny::NS("test")
  result <- viewer_link(1000, 2000, ns)
  expect_match(result, "NC_011916.1", fixed = TRUE)
  expect_match(result, "1000..2000", fixed = TRUE)
})

test_that("viewer_link scopes input ID via the ns function", {
  ns <- shiny::NS("mymodule")
  result <- viewer_link(1000, 2000, ns)
  expect_match(result, "mymodule")
})

# ── is_hdr ────────────────────────────────────────────────────────────────────

test_that("is_hdr returns TRUE for .hdr. prefixed string", {
  expect_true(is_hdr(".hdr.GENE"))
})

test_that("is_hdr returns TRUE for bare sentinel", {
  expect_true(is_hdr(".hdr."))
})

test_that("is_hdr returns FALSE for a normal category string", {
  expect_false(is_hdr("gene_name"))
})

test_that("is_hdr returns FALSE for empty string", {
  expect_false(is_hdr(""))
})

# ── hdr_label ─────────────────────────────────────────────────────────────────

test_that("hdr_label strips the .hdr. prefix", {
  expect_equal(hdr_label(".hdr.GENE"), "GENE")
})

test_that("hdr_label handles multi-word labels", {
  expect_equal(hdr_label(".hdr.ADDITIONAL RESOURCES"), "ADDITIONAL RESOURCES")
})

test_that("hdr_label returns empty string for bare sentinel", {
  expect_equal(hdr_label(".hdr."), "")
})
