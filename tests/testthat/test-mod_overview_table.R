test_that("mod_overview_table_ui works", {
  ui <- mod_overview_table_ui(id = "test")
  golem::expect_shinytaglist(ui)
  fmls <- formals(mod_overview_table_ui)
  expect_true("id" %in% names(fmls))
})

test_that("mod_overview_table_server has correct formals", {
  fmls <- formals(mod_overview_table_server)
  for (i in c("id", "gene_results", "db_con")) {
    expect_true(i %in% names(fmls))
  }
})

# overview_data has Category column and one column named after the gene
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_01248"
      )
    ),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    df <- overview_data()
    expect_true("Category" %in% colnames(df))
    expect_true("CCNA_01248" %in% colnames(df))
    expect_equal(ncol(df), 2) # Category + one gene
  }
)

# overview_data contains all three section-header sentinels
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_01248"
      )
    ),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    df <- overview_data()
    expect_true(".hdr.Gene" %in% df$Category)
    expect_true(".hdr.Product" %in% df$Category)
    expect_true(".hdr.Additional Resources" %in% df$Category)
  }
)

# overview_data adds one column per searched gene
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_00090,CCNA_01248"
      )
    ),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    df <- overview_data()
    expect_equal(ncol(df), 3) # Category + 2 genes
    expect_true("CCNA_00090" %in% colnames(df))
    expect_true("CCNA_01248" %in% colnames(df))
  }
)

# Localisome row is formatted from the JSON column when it is present
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive({
      genes <- search_genes(test_db_con(), "CCNA_00090,CCNA_01248")
      genes$localisome <- c(
        '{"cterm":{"localization":"Pole","image":"https://example.com/c","citation":"https://doi.org/10.1073/pnas.0901781106"},"nterm":{"localization":null,"image":null,"citation":"https://doi.org/10.1073/pnas.0901781106"}}',
        NA_character_
      )
      genes
    }),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    df <- overview_data()
    row <- df[df$Category == "Localization", ]
    expect_equal(nrow(row), 1)
    loc <- unlist(row[-1])
    expect_true(any(grepl(
      "<b>C-term mCherry fusion:</b> Pole",
      loc,
      fixed = TRUE
    )))
    expect_true(any(grepl(
      "https://doi.org/10.1073/pnas.0901781106",
      loc,
      fixed = TRUE
    )))
    expect_true(any(is.na(loc)))
  }
)

# Localisome row is blank when the database has no localisome column
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive({
      genes <- search_genes(test_db_con(), "CCNA_01248")
      genes$localisome <- NULL
      genes
    }),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    df <- overview_data()
    expect_true(
      is.na(df$CCNA_01248[df$Category == "Localization"])
    )
  }
)

# viewer_location is NULL before any Gene Viewer link is clicked
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "ctrA"
      )
    ),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    expect_null(viewer_location())
  }
)

# viewer_location returns the navigation string when input$viewer_nav is set
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "ctrA"
      )
    ),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    loc <- "gi|221232939|ref|NC_011916.1|:101960..102943"
    session$setInputs(viewer_nav = loc)
    expect_equal(viewer_location(), loc)
  }
)

# Essential row is URL-decoded; missing annotations stay NA (not "")
testServer(
  mod_overview_table_server,
  args = list(
    gene_results = shiny::reactive(
      search_genes(
        test_db_con(),
        "CCNA_00005, CCNA_01248"
      )
    ),
    db_con = shiny::reactiveVal(NULL)
  ),
  {
    df <- overview_data()
    ess <- df[df$Category == "Essential", ]
    expect_match(ess[["dnaQ"]], "Christen, et al.", fixed = TRUE)
    expect_false(grepl("%2C", ess[["dnaQ"]], fixed = TRUE))
    expect_true(is.na(ess[["CCNA_01248"]]))
  }
)
