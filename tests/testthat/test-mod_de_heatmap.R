test_that("mod_de_heatmap_ui works", {
  ui <- mod_de_heatmap_ui(id = "test")
  golem::expect_shinytaglist(ui)
  fmls <- formals(mod_de_heatmap_ui)
  expect_true("id" %in% names(fmls))
})

test_that("mod_de_heatmap_server has correct formals", {
  fmls <- formals(mod_de_heatmap_server)
  for (i in c("id", "gene_results", "dtype_filter", "db_con")) {
    expect_true(i %in% names(fmls))
  }
})

# de_data returns a data frame with expected columns for a known gene
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_01248"
      )
    ),
    dtype_filter = c("rnaseq"),
    db_con = shiny::reactiveVal(test_db_con())
  ),
  {
    session$setInputs(filter_sig = FALSE, filter_pheno = TRUE)
    df <- de_data()
    expect_s3_class(df, "data.frame")
    for (col in c(
      "gene_id",
      "log2fc",
      "experiment_id",
      "display_label",
      "data_type"
    )) {
      expect_true(col %in% colnames(df))
    }
    expect_true(nrow(df) > 0)
  }
)

# de_data is filtered to the requested dtype
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_00090"
      )
    ),
    dtype_filter = c("rnaseq"),
    db_con = shiny::reactiveVal(test_db_con())
  ),
  {
    session$setInputs(filter_sig = FALSE, filter_pheno = TRUE)
    df <- de_data()
    expect_true(all(df$data_type == "rnaseq"))
  }
)

# de_data returns 0 rows when dtype matches no experiment
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_00090"
      )
    ),
    dtype_filter = c("not_a_data_type"),
    db_con = shiny::reactiveVal(test_db_con())
  ),
  {
    session$setInputs(filter_sig = FALSE, filter_pheno = TRUE)
    df <- de_data()
    expect_equal(nrow(df), 0)
  }
)

# de_data errors (via req) when gene_results has no matches
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "notAGene"
      )
    ),
    dtype_filter = c("rnaseq"),
    db_con = shiny::reactiveVal(test_db_con())
  ),
  {
    session$setInputs(filter_sig = FALSE, filter_pheno = TRUE)
    expect_error(de_data())
  }
)

# plot_height_px is at least 200 when DE data is present
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_00090"
      )
    ),
    dtype_filter = c("rnaseq"),
    db_con = shiny::reactiveVal(test_db_con())
  ),
  {
    session$setInputs(filter_sig = FALSE, filter_pheno = TRUE)
    expect_gte(plot_height_px(), 200)
  }
)

# plot_height_px returns 200 when dtype matches no experiment
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_01248"
      )
    ),
    dtype_filter = c("not_a_data_type"),
    db_con = shiny::reactiveVal(test_db_con())
  ),
  {
    session$setInputs(filter_sig = FALSE, filter_pheno = TRUE)
    expect_equal(plot_height_px(), 200L)
  }
)

# essential_notes splits on literal commas and URL-decodes each note
test_that("essential_notes decodes and splits annotations", {
  x <- paste0(
    "gene is essential according to Tn-seq experiments of Christen%2C et al.",
    " (2011) Mol Syst Biol. 30%3B7:528.,other note"
  )
  notes <- essential_notes(x)
  expect_length(notes, 2)
  expect_match(notes[1], "Christen, et al.", fixed = TRUE)
  expect_match(notes[1], "30;7:528", fixed = TRUE)
  expect_equal(notes[2], "other note")
  expect_length(essential_notes(NA_character_), 0)
  expect_length(essential_notes(""), 0)
})

# essential_warning lists only genes annotated as essential
test_that("essential_warning flags essential genes only", {
  genes <- data.frame(
    gene_id = c("CCNA_00001", "CCNA_00002", "CCNA_00003"),
    gene_name = c("dnaA", "CCNA_00002", "recA"),
    essential = c(
      "gene is essential according to Tn-seq experiments of Christen%2C et al.",
      NA,
      "gene expression is induced by SOS response system"
    )
  )
  html <- as.character(essential_warning(genes))
  expect_match(html, "text-danger", fixed = TRUE)
  expect_match(html, "dnaA (CCNA_00001)", fixed = TRUE)
  expect_match(html, "Christen, et al.", fixed = TRUE)
  expect_false(grepl("recA", html, fixed = TRUE))
  expect_null(essential_warning(genes[2:3, ]))
  expect_null(essential_warning(genes[0, ]))
})

# The warning is rendered only when show_essential = TRUE
testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(data.frame(
      gene_id = "CCNA_00001",
      gene_name = "dnaA",
      essential = "gene is essential according to Tn-seq experiments"
    )),
    dtype_filter = c("tnseq"),
    db_con = shiny::reactiveVal(NULL),
    show_essential = TRUE
  ),
  {
    expect_match(output$essential_warning$html, "dnaA", fixed = TRUE)
  }
)

testServer(
  mod_de_heatmap_server,
  args = list(
    gene_results = shiny::reactive(data.frame(
      gene_id = "CCNA_00001",
      gene_name = "dnaA",
      essential = "gene is essential according to Tn-seq experiments"
    )),
    dtype_filter = c("rnaseq"),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    expect_false(any(grepl(
      "dnaA",
      output$essential_warning$html,
      fixed = TRUE
    )))
  }
)
