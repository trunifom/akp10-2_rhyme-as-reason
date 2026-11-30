# ==============================================================================
# File: R/config.R
# Purpose: Central settings and variable mapping (`SETTINGS`) for the Chili
#          Health "Rhyme-as-Reason" experiment (Module AKP10-2).
#
# Note: This configuration mirrors the first codeblock (`3.1`) inside
#       `auswertung_chili_health.qmd` and is also used by the standalone helper
#       scripts `R/generate_synthetic_data.R` and `R/inspect_unipark_data.R`.
# ==============================================================================

SETTINGS <- list(
  # ----------------------------------------------------------------------------
  # 1. Input & output paths
  # ----------------------------------------------------------------------------
  paths = list(
    # TODO: Point `input_file` to the final Unipark CSV export once available
    input_file    = "input/synthetic_unipark_data.csv",
    output_dir    = "output",
    plots_dir     = "output/plots",
    tables_dir    = "output/tables",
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
  # Unipark encodes item non-response and filter skips as negative integers:
  # -77 = not seen, -99 = not answered, -66 = filtered out, -88 = system missing
  missing_codes = c(-77L, -66L, -99L, -88L),

  # ----------------------------------------------------------------------------
  # 3. Variable mapping (Internal Name -> Raw Unipark Column Name)
  # ----------------------------------------------------------------------------
  # TODO: Once the real Unipark dataset arrives, replace the placeholder column
  # names (`v_0001` .. `v_0006`) below with the exact column names from your CSV.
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

    # Set `slider_offset = -1` only if Unipark exports slider values as 1..101
    slider_offset = 0,
    slider_min    = 0,
    slider_max    = 100,

    # Predefined radio-button categories (any unexpected code in real data is
    # preserved automatically via defensive fallback so no valid data are lost)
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
    filter_incomplete       = TRUE,  # Exclude dropouts (`dispcode` not in 31, 32)
    filter_missing_core     = TRUE,  # Exclude missing IV (`group`) or DV (`purchase_prob`)
    filter_dv_range         = TRUE,  # Exclude DV values outside [slider_min, slider_max]
    filter_age              = TRUE,  # Enforce age bounds (`min_age` .. `max_age`)
    min_age                 = 18,    # Legal adulthood (>= 18; set to 19 for strictly > 18)
    max_age                 = 99,    # Upper plausibility bound for age in years
    filter_speeders         = TRUE,  # Exclude implausibly fast completions
    min_duration_sec        = 45,    # Speeder cutoff in seconds (< 45 s excluded)
    filter_slow_outliers    = TRUE,  # Exclude extreme tab-open durations
    max_duration_sec        = 3600,  # Upper duration cutoff in seconds (> 60 min)
    exclude_psych_students  = FALSE  # Default FALSE (kept for moderation Model 3;
                                     # set TRUE to exclude all psychology students)
  ),

  # ----------------------------------------------------------------------------
  # 6. Visual design & color palette (Chili Health visual identity)
  # ----------------------------------------------------------------------------
  design = list(
    col_control      = "#2B5C8F", # Calm steel blue for Control Group (no rhyme)
    col_experimental = "#D9483B", # Warm Chili coral-red for Experimental Group (rhyme)
    col_neutral      = "#5C677D", # Neutral slate grey for reference lines / totals
    col_accent       = "#E09F3E", # Warm amber highlight for thresholds / power targets
    col_excluded     = "#C85A53", # Muted red for excluded cases in Consort chart
    col_included     = "#2A9D8F", # Teal green for retained cases in Consort chart
    base_font_size   = 11.5
  ),

  # ----------------------------------------------------------------------------
  # 7. Statistical inference & reproducibility parameters
  # ----------------------------------------------------------------------------
  stats = list(
    alpha        = 0.05,
    target_power = 0.80,
    seed         = 2026102L
  )
)

# Backwards-compatible alias
CONFIG <- SETTINGS
