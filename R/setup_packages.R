# ==============================================================================
# File: R/setup_packages.R
# Purpose: Ensure all CRAN packages required by `auswertung_chili_health.qmd`
#          are installed on any local machine before running `quarto render`.
# Usage:   Rscript R/setup_packages.R
# ==============================================================================

required_packages <- c(
  "tidyverse",   # Data manipulation (`dplyr`, `tidyr`, `readr`, `ggplot2`, `forcats`, `stringr`)
  "janitor",     # Clean frequency tables and column-name hygiene
  "pwr",         # A-priori, post-hoc, and sensitivity power analysis
  "effectsize",  # Cohen's d, Hedges' g, and rank-biserial correlation with CIs
  "broom",       # Tidy model outputs for t-tests and linear regressions
  "car",         # Levene's test for homogeneity of variance and VIF diagnostics
  "e1071",       # Distribution skewness and excess kurtosis diagnostics
  "knitr",       # Dynamic report generation and static Markdown/LaTeX tables
  "kableExtra",  # Academic formatting enhancements for LaTeX/PDF and HTML tables
  "scales",      # Clean percentage and axis formatting in plots
  "patchwork",   # Multi-panel figure composition for publication plots
  "plotly",      # Interactive HTML charts with filtering, hover, zoom, and dropdowns
  "DT",          # Interactive searchable/filterable HTML DataTables
  "htmltools"    # Safe HTML tag construction for interactive widgets
)

installed <- rownames(installed.packages())
missing   <- setdiff(required_packages, installed)

if (length(missing) > 0L) {
  message("Installing missing CRAN packages: ", paste(missing, collapse = ", "))
  user_lib <- Sys.getenv("R_LIBS_USER")
  if (nzchar(user_lib) && !dir.exists(user_lib)) {
    dir.create(user_lib, recursive = TRUE, showWarnings = FALSE)
  }
  install.packages(missing, repos = "https://cloud.r-project.org")
} else {
  message("All required CRAN packages are already installed.")
}

# Verify every package loads cleanly
invisible(lapply(required_packages, function(pkg) {
  suppressPackageStartupMessages(library(pkg, character.only = TRUE))
}))
message("Package verification succeeded (", length(required_packages), " packages ready).")
