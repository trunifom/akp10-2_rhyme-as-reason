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
    # TODO: Point `input_file` to the final Unipark CSV export once available
    input_file    = "input/synthetic_unipark_data.csv",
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
  missing_codes = c(-77L, -66L, -99L, -88L),

  # ----------------------------------------------------------------------------
  # 3. Variable mapping (Internal Name -> Raw Unipark Column Name)
  # ----------------------------------------------------------------------------
  vars = list(
    id            = "lfdn",     # Unipark running participant ID
    dispcode      = "dispcode", # Unipark disposition / completion code
    duration      = "duration", # Completion duration in seconds
    group         = "c_0002",   # CONFIRMED: 1 = Control (no rhyme), 2 = Rhyme
    purchase_prob = "v_0001",   # TODO: DV slider (0-100 % purchase probability)
    age           = "v_0002",   # TODO: Open numeric input for Age (in years)
    education     = "v_0003",   # TODO: Ordinal radio button: Highest education
    income        = "v_0004",   # TODO: Ordinal radio button: Monthly income
    psych_student = "v_0005",   # TODO: Nominal radio button: Psychology student?
    gender        = "v_0006"    # TODO: Nominal radio button: Gender (or NULL)
  ),

  # ----------------------------------------------------------------------------
  # 4. Category coding & scale parameters
  # ----------------------------------------------------------------------------
  coding = list(
    completed_dispcodes = c(31L, 32L),
    group_levels = c(
      "1" = "Kontrollgruppe (ohne Reim)",
      "2" = "Experimentalgruppe (mit Reim)"
    ),
    slider_offset = 0,
    slider_min    = 0,
    slider_max    = 100,
    education_levels = c(
      "1" = "Obligatorische Schule",
      "2" = "Berufslehre / EFZ",
      "3" = "Gymnasiale / Berufsmaturität",
      "4" = "Höhere Berufsbildung (HF / Diplom)",
      "5" = "Hochschulabschluss (FH / Universität)"
    ),
    income_levels = c(
      "1" = "Unter CHF 2'000",
      "2" = "CHF 2'000 bis 3'999",
      "3" = "CHF 4'000 bis 5'999",
      "4" = "CHF 6'000 bis 7'999",
      "5" = "CHF 8'000 und mehr"
    ),
    income_prefer_not_to_say_codes = c(6L),
    psych_student_levels = c(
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
    exclude_psych_students  = FALSE
  ),

  # ----------------------------------------------------------------------------
  # 6. Visual design & color palette (Chili Health visual identity)
  # ----------------------------------------------------------------------------
  design = list(
    col_control      = "#2B5C8F",
    col_experimental = "#D9483B",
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
  )
)

CONFIG <- SETTINGS
