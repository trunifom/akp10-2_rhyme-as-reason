# ==============================================================================
# File: R/config.R
# Purpose: Central settings and variable mapping (`SETTINGS`) for the Chili
#          Health "Rhyme-as-Reason" experiment (Module AKP10-2).
#
# Note: This configuration mirrors Section 3.1 of `auswertung_chili_health.qmd`
#       and is shared with standalone scripts (`R/generate_synthetic_data.R`,
#       `R/inspect_unipark_data.R`).
# ==============================================================================

# Resolve active timestamp (`YYYY-MM-DD_HH-MIN`) consistently across render passes
resolve_run_timestamp <- function(tz_name = "Europe/Zurich") {
  ts_file <- ".quarto_run_timestamp"
  if (file.exists(ts_file)) {
    age_mins <- as.numeric(difftime(Sys.time(), file.info(ts_file)$mtime, units = "mins"))
    if (!is.na(age_mins) && age_mins < 15) {
      val <- trimws(readLines(ts_file, n = 1L, warn = FALSE))
      if (nzchar(val)) return(val)
    }
  }
  val <- format(Sys.time(), "%Y-%m-%d_%H-%M", tz = tz_name)
  writeLines(val, ts_file)
  val
}

RUN_TIMESTAMP <- resolve_run_timestamp("Europe/Zurich")
DOC_BASENAME  <- "auswertung_chili_health"
RUN_OUTPUT_DIR <- file.path("output", paste0(RUN_TIMESTAMP, "_", DOC_BASENAME))

SETTINGS <- list(
  # ----------------------------------------------------------------------------
  # 1. Input & Timestamped Output Paths
  # ----------------------------------------------------------------------------
  paths = list(
    input_file    = "input/FinaleDatenZurAuswertung.csv",
    document_name = DOC_BASENAME,
    timezone      = "Europe/Zurich",
    run_timestamp = RUN_TIMESTAMP,
    output_root   = "output",
    run_dir       = RUN_OUTPUT_DIR,
    plots_dir     = file.path(RUN_OUTPUT_DIR, paste0(RUN_TIMESTAMP, "_plots")),
    tables_dir    = file.path(RUN_OUTPUT_DIR, paste0(RUN_TIMESTAMP, "_tables")),
    csv_delim     = ";",     # Set to NULL for automatic delimiter detection
    csv_encoding  = "UTF-8",
    save_plots    = TRUE,
    plot_dpi      = 300,
    plot_width    = 8.5,
    plot_height   = 5.2
  ),

  # ----------------------------------------------------------------------------
  # 2. Unipark system missing codes
  # ----------------------------------------------------------------------------
  missing_codes = c(-1L, -77L, -66L, -99L, -88L),

  # ----------------------------------------------------------------------------
  # 3. Variable mapping (Internal Name -> Raw Unipark Column Name)
  # ----------------------------------------------------------------------------
  vars = list(
    id                    = "lfdn",
    dispcode              = "dispcode",
    duration              = "duration",
    group                 = "c_0002",
    purchase_prob_control = "v_99",
    purchase_prob_group2  = "v_100",
    purchase_prob_group6  = "v_101",   # Codebook: "Chili Food Gruppe 6" (SR-Gruppe-6)
    age                   = "dupl1_Alter",
    education             = "dupl1_Bildung",
    income                = "dupl1_Einkommen",
    university_enrollment = "v_immatrik",
    gender                = "dupl1_Geschlecht"
  ),

  # ----------------------------------------------------------------------------
  # 4. Category coding & scale parameters
  # ----------------------------------------------------------------------------
  coding = list(
    completed_dispcodes = c(31L, 32L),
    group_levels = c(
      "1" = "Kontrollgruppe (ohne Reim)",
      "2" = "Experimentalgruppe (mit Reim; Gruppe 2)",
      "3" = "Anthropomorphismus (Gruppe 6)"
    ),
    # Short axis labels for joint three-group figures
    group_short_labels = c(
      "1" = "Kontrolle",
      "2" = "Gruppe 2
(Rhyme-as-Reason)",
      "3" = "Gruppe 6
(Anthropomorphismus)"
    ),
    # Group codes (`c_0002`): reference, Rhyme-as-Reason arm, other-nudge arm
    code_control = "1",
    code_group2  = "2",
    code_group6  = "3",
    slider_offset = 0,
    slider_min    = 0,
    slider_max    = 100,
    education_levels = c(
      "1" = "Keine abgeschlossene Ausbildung",
      "2" = "Obligatorische Schule",
      "3" = "Berufliche Grundbildung",
      "4" = "Allgemeinbildende Schule",
      "5" = "Höhere Berufsbildung",
      "6" = "Hochschulabschluss"
    ),
    education_nonordinal_codes = c(7L, 8L),
    income_levels = c(
      "1" = "Unter CHF 2'000",
      "2" = "CHF 2'000 bis 3'999",
      "3" = "CHF 4'000 bis 5'999",
      "4" = "CHF 6'000 bis 8'000",
      "5" = "Über CHF 8'000"
    ),
    income_prefer_not_to_say_codes = c(7L),
    university_enrollment_levels = c(
      "1" = "Ja",
      "2" = "Nein"
    ),
    gender_levels = c(
      "1" = "Weiblich",
      "2" = "Männlich",
      "3" = "Divers",
      "4" = "Keine Angabe"
    )
  ),

  # ----------------------------------------------------------------------------
  # 5. Transparent, customizable data-cleaning & exclusion criteria
  # ----------------------------------------------------------------------------
  filters = list(
    filter_incomplete       = TRUE,
    filter_missing_core     = TRUE,
    filter_dv_range         = TRUE,
    filter_age              = TRUE,
    min_age                 = 18,
    max_age                 = 99,
    filter_speeders         = TRUE,
    min_duration_sec        = 45,
    filter_slow_outliers    = TRUE,
    max_duration_sec        = 3600,
    exclude_enrolled_students = FALSE
  ),

  # ----------------------------------------------------------------------------
  # 6. Visual design & color palette (Chili Health visual identity)
  # ----------------------------------------------------------------------------
  design = list(
    col_control      = "#2B5C8F",
    col_experimental = "#D9483B",
    col_group6       = "#E09F3E",
    col_sub_no       = "#0F766E",
    col_sub_yes      = "#7E22CE",
    col_neutral      = "#5C677D",
    col_accent       = "#E09F3E",
    col_excluded     = "#C85A53",
    col_included     = "#2A9D8F",
    base_font_size   = 11.0
  ),

  # ----------------------------------------------------------------------------
  # 7. Statistical inference & reproducibility parameters
  # ----------------------------------------------------------------------------
  stats = list(
    alpha          = 0.05,
    target_power   = 0.80,
    bootstrap_iter = 2000L,
    sesoi_points   = 5.0,
    seed           = 2026102L
  ),

  # ----------------------------------------------------------------------------
  # 8. Exploratory sensitivity analysis without valid 0-% answers
  # ----------------------------------------------------------------------------
  # Rule: exclude persons whose outcome of the ASSIGNED condition equals
  # `zero_value` (after regular cleaning). The main analysis keeps them.
  sensitivity = list(
    run_zero_exclusion = TRUE,
    zero_value         = 0
  )
)

CONFIG <- SETTINGS
