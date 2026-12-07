#' The Application User-Interface
#'
#' @param request Internal parameter for `{shiny}`.
#'     DO NOT REMOVE.
#' @import shiny
#' @noRd
app_ui <- function(request) {
  shiny::tagList(
    # Leave this function for adding external resources
    golem_add_external_resources(),

    bslib::page_navbar(
      id = "main_nav",
      title = shiny::span(
        shiny::strong("CauloBrowser"),
        style = "font-size: 1.3em;"
      ),
      window_title = "CauloBrowser",
      theme = bslib::bs_theme(
        version = 5,
        bootswatch = "flatly",
        primary = "#2c3e50",
        "navbar-bg" = "#2c3e50",
        "accordion-button-bg" = "#2c3e50",
        "accordion-button-color" = "#ffffff",
        "accordion-button-active-bg" = "#2c3e50",
        "accordion-button-active-color" = "#ffffff",
        "accordion-icon-color" = "#ffffff",
        "accordion-icon-active-color" = "#ffffff"
      ),

      # ── Main search & results tab ──────────────────────────
      bslib::nav_panel(
        title = "Gene Browser",
        icon = shiny::icon("dna"),

        shiny::div(
          class = "container-fluid",
          style = "max-width: 1400px; margin: 0 auto; padding-top: 20px;",

          # Header: logo | title | empty balancing column, so the title
          # stays centred; columns stack below the md breakpoint
          shiny::div(
            class = "row align-items-center mb-4",
            shiny::div(
              class = "col-md text-center text-md-end",
              shiny::tags$img(
                src = "www/caulobacter_logo.png",
                alt = "CauloBrowser logo",
                width = 160,
                class = "img-fluid"
              )
            ),
            shiny::div(
              class = "col-md-auto text-center",
              shiny::h2("CauloBrowser"),
              shiny::p(
                class = "lead text-muted mb-0",
                "A systems biology resource for ",
                shiny::em("Caulobacter crescentus")
              )
            ),
            shiny::div(class = "col-md")
          ),

          # Gene search module
          bslib::card(
            bslib::card_body(mod_gene_search_ui("gene_search"))
          ),

          # Results: shown only after search
          shiny::conditionalPanel(
            condition = "output.has_results",
            ns = shiny::NS(NULL),

            bslib::accordion(
              open = "Gene Overview",
              bslib::accordion_panel(
                "Gene Overview",
                mod_overview_table_ui("overview_table")
              ),
              bslib::accordion_panel(
                "Expression & Localization",
                mod_expression_ui("expression")
              ),
              bslib::accordion_panel(
                "Expression Browser",
                mod_de_heatmap_ui("expression_heatmap")
              ),
              bslib::accordion_panel(
                "Fitness Browser",
                mod_de_heatmap_ui("fitness_heatmap")
              )
            )
          )
        )
      ),

      # ──Gene Viewer tab --───────────────────────────────────
      bslib::nav_panel(
        title = "Gene Viewer",
        mod_gene_viewer_ui("gene_viewer")
      ),

      # ──Caulo Chat tab --───────────────────────────────────
      bslib::nav_panel(
        title = "CauloChat (Alpha)",
        mod_caulochat_ui("caulochat_1")
      ),

      # ── About / Help tab ───────────────────────────────────
      bslib::nav_panel(
        title = "About",
        icon = shiny::icon("circle-info"),

        shiny::div(
          class = "container",
          style = "max-width: 800px; margin-top: 30px;",

          shiny::h2("About CauloBrowser"),
          shiny::p(
            shiny::em("Caulobacter crescentus"),
            "is a premier model organism for studying the molecular basis",
            "of cellular asymmetry. CauloBrowser integrates diverse",
            "high-throughput experimental datasets into a single searchable",
            "resource."
          ),

          shiny::h4("Integrated Data Types"),
          shiny::tags$ul(
            shiny::tags$li("Gene expression profiling (microarray, RNA-seq)"),
            shiny::tags$li("Ribosome profiling (translation efficiency)"),
            shiny::tags$li("LC-MS proteomics"),
            shiny::tags$li("ChIP-seq (transcription factor binding)"),
            shiny::tags$li("Tn-seq (gene essentiality)"),
            shiny::tags$li("Protein subcellular localization"),
            shiny::tags$li("Chromosome methylation (SMRT sequencing)")
          ),

          shiny::h4("Development Team"),
          shiny::p(
            "CauloBrowser is developed through a collaboration between:"
          ),
          shiny::tags$ul(
            shiny::tags$li(
              shiny::strong("Berent Aldikacti"),
              ", Research Computing & Data, University of Massachusetts"
            ),
            shiny::tags$li(
              shiny::strong("Peter Chien"),
              ", Chien Lab, University of Massachusetts"
            ),
            shiny::tags$li(
              shiny::strong("Jared Schrader"),
              ", Schrader Lab, Indiana University"
            ),
            shiny::tags$li(
              shiny::strong("Vincent Ayobami"),
              ", Schrader Lab, Indiana University"
            )
          ),

          shiny::h4("Logo"),
          shiny::p(
            "The CauloBrowser logo was drawn by ",
            shiny::strong("Frank Santoriello"),
            "."
          ),

          shiny::h4("References"),
          shiny::p(
            "Lasker, K., Schrader, J.M., Men, Y., Marshik, T., Dill, D.L.,",
            "McAdams, H.H., & Shapiro, L. (2016). CauloBrowser: A systems",
            "biology resource for Caulobacter crescentus.",
            shiny::em("Nucleic Acids Research, 44"),
            "(D1), D640-D645.",
            shiny::a(
              "DOI: 10.1093/nar/gkv1050",
              href = "https://doi.org/10.1093/nar/gkv1050",
              target = "_blank"
            )
          ),

          shiny::h4("Technology"),
          shiny::p(
            "Built with R Shiny (golem framework), DuckDB, ggiraph, and reactable."
          )
        )
      ),

      # ── Download tab ────────────────────────────────────────
      bslib::nav_panel(
        title = "Download",
        icon = shiny::icon("download"),

        shiny::div(
          class = "container",
          style = "max-width: 800px; margin-top: 30px;",

          shiny::h2("Download Data"),
          shiny::p(
            "Instructions for downloading the full database are available in our ",
            shiny::a(
              "GitHub repository",
              href = "https://github.com/baldikacti/caulobrowser#installation",
              target = "_blank"
            ),
            "."
          )
        )
      ),
      # ── Links ─────────────────────────────------───────────
      bslib::nav_spacer(),
      bslib::nav_item(
        tags$a(
          icon("github"),
          href = "https://github.com/baldikacti/caulobrowser",
          target = "_blank"
        )
      )
    )
  )
}


#' Add external resources to the application
#'
#' This function is internally used to add external
#' resources inside the Shiny application.
#'
#' @import shiny
#' @importFrom golem add_resource_path activate_js favicon bundle_resources
#' @noRd
golem_add_external_resources <- function() {
  golem::add_resource_path(
    "www",
    app_sys("app/www")
  )

  shiny::tags$head(
    # Transparent favicons. The SVG flips to white lines when the browser
    # is in dark mode; the ICO is the fallback for browsers without SVG
    # favicon support (Safari).
    shiny::tags$link(rel = "icon", href = "www/favicon.ico", sizes = "32x32"),
    shiny::tags$link(
      rel = "icon",
      type = "image/svg+xml",
      href = "www/favicon.svg"
    ),
    shiny::tags$link(
      rel = "apple-touch-icon",
      href = "www/apple-touch-icon.png"
    ),
    golem::bundle_resources(
      path = app_sys("app/www"),
      app_title = "CauloBrowser"
    ),
    # Custom CSS
    shiny::tags$style(shiny::HTML(
      "
      .card {
        margin-bottom: 20px;
        border-radius: 8px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.1);
      }
      .rt-table {
        font-size: 0.9em;
      }
      a {
        color: #3498db;
      }
    "
    ))
  )
}
