#' Create an HTML table row with a label and value cell
#'
#' @param label Character. Text for the header cell (`<th>`).
#' @param value The content for the data cell (`<td>`). Can be a string or a
#'   Shiny tag object.
#'
#' @return A `shiny.tag` object representing a `<tr>` element.
#' @noRd
make_row <- function(label, value) {
  shiny::tags$tr(
    shiny::tags$th(label, style = "white-space: nowrap; font-weight: 600;"),
    shiny::tags$td(value)
  )
}

#' Test whether a scalar is non-NULL, non-NA, and non-empty
#'
#' @param x A scalar value to test.
#' @return `TRUE` if `x` is non-`NULL`, non-`NA`, and has at least one character.
#' @noRd
is_present <- function(x) {
  !is.null(x) && !is.na(x) && nzchar(x)
}

#' Return a value or a fallback if missing/empty
#'
#' Coalesces `NULL`, `NA`, and empty strings to `or` so UI cells
#' always display something meaningful.
#'
#' @param x A scalar value to test.
#' @param or The fallback value to return when `x` is `NULL`, `NA`, or empty.
#'   Defaults to `"—"` (em-dash).
#'
#' @param md Logical. When `TRUE`, a present value is passed through
#'   [shiny::markdown()] so free-text fields containing markdown (e.g.
#'   `[text](url)` links) render as HTML. Defaults to `FALSE`.
#'
#' @return `x` (rendered as markdown when `md = TRUE`) if it is non-`NULL`,
#'   non-`NA`, and non-empty; otherwise `or`.
#' @noRd
na_or <- function(x, or = "\u2014", md = FALSE) {
  if (!is_present(x)) {
    return(or)
  }
  if (md) shiny::markdown(x) else x
}

#' Split and decode a `genes.essential` annotation
#'
#' The column stores one or more URL-encoded notes separated by literal
#' commas (commas inside a note are encoded as `%2C`).
#'
#' @param x A scalar character value from `genes.essential`.
#' @return A character vector of decoded notes; empty when `x` is missing.
#' @noRd
essential_notes <- function(x) {
  if (!is_present(x)) {
    return(character())
  }
  notes <- trimws(strsplit(x, ",", fixed = TRUE)[[1]])
  notes <- notes[nzchar(notes)]
  vapply(notes, utils::URLdecode, character(1), USE.NAMES = FALSE)
}

#' Build the essential-gene warning shown above the fitness heatmap
#'
#' @param genes Data frame of searched genes with `gene_id`, `gene_name` and
#'   `essential` columns.
#' @return A `shiny.tag` with one line per gene whose annotation marks it as
#'   essential (with any further notes for that gene appended), or `NULL` when
#'   no searched gene is essential.
#' @noRd
essential_warning <- function(genes) {
  if (is.null(genes) || nrow(genes) == 0 || !"essential" %in% names(genes)) {
    return(NULL)
  }
  items <- lapply(seq_len(nrow(genes)), function(i) {
    notes <- essential_notes(genes$essential[[i]])
    if (!any(startsWith(tolower(notes), "gene is essential"))) {
      return(NULL)
    }
    gene_id <- genes$gene_id[[i]]
    gene_name <- genes$gene_name[[i]]
    label <- if (!is_present(gene_name) || identical(gene_name, gene_id)) {
      gene_id
    } else {
      paste0(gene_name, " (", gene_id, ")")
    }
    shiny::tags$li(
      shiny::tags$strong(paste0(label, ":")),
      paste(notes, collapse = "; ")
    )
  })
  items <- Filter(Negate(is.null), items)
  if (length(items) == 0) {
    return(NULL)
  }
  shiny::div(
    class = "text-danger small mb-3",
    role = "alert",
    shiny::tags$ul(class = "list-unstyled mb-0", items)
  )
}

#' Test whether a scalar is NA or empty string
#'
#' @param x A scalar value to test.
#' @return `TRUE` if `x` is `NA` or has zero characters; `FALSE` otherwise.
#' @noRd
missing_val <- function(x) is.na(x) || !nzchar(x)

#' Build an HTML anchor that opens in a new tab
#'
#' @param url Character. The href destination.
#' @param label Character. The visible link text.
#' @return A length-1 character string containing an `<a>` tag.
#' @noRd
ext_link <- function(url, label) {
  sprintf('<a href="%s" target="_blank">%s</a>', url, label)
}

#' Optionally build an external link, returning NULL when the value is missing
#'
#' @param val Scalar. The identifier used in the URL; when `NA` or empty the
#'   function returns `NULL`.
#' @param url Character. Full URL to link to.
#' @param label Character. Visible link text.
#' @return An HTML anchor string, or `NULL` if `val` is missing/empty.
#' @noRd
opt_link <- function(val, url, label) {
  if (missing_val(val)) NULL else ext_link(url, label)
}

#' Format a gene's Localisome JSON as HTML for the overview table
#'
#' The `genes.localisome` column holds one JSON object per gene, keyed by the
#' terminus the mCherry tag was fused to:
#' `{"cterm":{"localization":..,"image":..,"citation":..},"nterm":{..}}`.
#' Annotation and image are independent, so either can be `null`; `citation`
#' is a full `https://doi.org/...` URL.
#'
#' @param x Character scalar. The JSON string, or `NA` for genes that were not
#'   in the Localisome screen.
#' @return An HTML string with one line per fusion that has an annotation or
#'   an image (each followed by its image and citation links when present), an
#'   em-dash when the gene was screened but neither fusion has either, or `NA`
#'   when `x` is missing.
#' @noRd
format_localisome <- function(x) {
  if (missing_val(x)) {
    return(NA_character_)
  }
  loc <- jsonlite::fromJSON(x)
  termini <- c(cterm = "C-term mCherry fusion", nterm = "N-term mCherry fusion")
  parts <- lapply(names(termini), function(term) {
    t <- loc[[term]]
    if (is.null(t$localization) && is.null(t$image)) {
      return(NULL)
    }
    txt <- if (is.null(t$localization)) {
      "<i>not annotated</i>"
    } else {
      htmltools::htmlEscape(t$localization)
    }
    links <- c(
      if (!is.null(t$image)) {
        ext_link(htmltools::htmlEscape(t$image, attribute = TRUE), "image")
      },
      if (!is.null(t$citation)) {
        ext_link(
          htmltools::htmlEscape(t$citation, attribute = TRUE),
          "citation"
        )
      }
    )
    links <- if (length(links) == 0) {
      ""
    } else {
      sprintf(" (%s)", paste(links, collapse = ", "))
    }
    sprintf("<b>%s:</b> %s%s", termini[[term]], txt, links)
  })
  parts <- Filter(Negate(is.null), parts)
  if (length(parts) == 0) "\u2014" else paste(parts, collapse = "<br>")
}

#' Build a Shiny-wired Gene Viewer navigation link
#'
#' Generates an `<a>` tag whose `onclick` fires `Shiny.setInputValue` so the
#' Gene Viewer module can navigate to the locus. Returns `NULL` when either
#' coordinate is missing.
#'
#' @param start_pos Numeric or character. Start coordinate on the reference
#'   sequence. Treated as missing if `NA` or empty.
#' @param end_pos Numeric or character. End coordinate. Treated as missing if
#'   `NA` or empty.
#' @param ns A Shiny namespace function (from `session$ns`) used to scope the
#'   input ID.
#' @return An HTML anchor string, or `NULL`.
#' @noRd
viewer_link <- function(start_pos, end_pos, ns) {
  if (missing_val(start_pos) || missing_val(end_pos)) {
    return(NULL)
  }
  loc <- sprintf("gi|221232939|ref|NC_011916.1|:%s..%s", start_pos, end_pos)
  input_id <- ns("viewer_nav")
  sprintf(
    '<a href="#" onclick="Shiny.setInputValue(\'%s\', \'%s\', {priority: \'event\'}); return false;">link</a>',
    input_id,
    loc
  )
}

#' Test whether a Category value is a section-header sentinel
#'
#' Rows whose `Category` starts with `".hdr."` are rendered as section headers
#' in the overview reactable, not as data rows.
#'
#' @param cat Character. A value from the `Category` column.
#' @return `TRUE` if `cat` begins with `".hdr."`.
#' @noRd
is_hdr <- function(cat) startsWith(cat, ".hdr.")

#' Strip the section-header sentinel prefix from a Category value
#'
#' @param cat Character. A `.hdr.*` Category value.
#' @return The display label with the `".hdr."` prefix removed.
#' @noRd
hdr_label <- function(cat) sub("^\\.hdr\\.", "", cat)

#' Return `x` as a single non-empty string, or NULL.
#' @noRd
nz_string <- function(x) {
  if (is.null(x) || length(x) != 1 || is.na(x)) {
    return(NULL)
  }
  x <- trimws(as.character(x))
  if (nzchar(x)) x else NULL
}
