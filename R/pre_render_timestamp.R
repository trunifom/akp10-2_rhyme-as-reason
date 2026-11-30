# ==============================================================================
# File: R/pre_render_timestamp.R
# Purpose: Generate a single shared timestamp (`YYYY-MM-DD_HH-MIN`) before
#          Quarto renders both HTML and PDF formats so all output folders,
#          reports, plots, and CSV tables share one identical run prefix.
# ==============================================================================

run_ts <- format(Sys.time(), "%Y-%m-%d_%H-%M", tz = "Europe/Zurich")
writeLines(run_ts, ".quarto_run_timestamp")
message(sprintf("[Pre-Render] Initialized timestamp prefix: %s", run_ts))
