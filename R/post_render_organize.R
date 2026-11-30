# ==============================================================================
# File: R/post_render_organize.R
# Purpose: Move rendered HTML and PDF reports into the timestamped run folder
#          `output/YYYY-MM-DD_HH-MIN_auswertung_chili_health/` with matching
#          `YYYY-MM-DD_HH-MIN_` filename prefixes and clean temporary artifacts.
# ==============================================================================

ts_file <- ".quarto_run_timestamp"
run_ts <- if (file.exists(ts_file)) {
  trimws(readLines(ts_file, n = 1L, warn = FALSE))
} else {
  format(Sys.time(), "%Y-%m-%d_%H-%M", tz = "Europe/Zurich")
}

doc_stem   <- "auswertung_chili_health"
run_folder <- file.path("output", paste0(run_ts, "_", doc_stem))
dir.create(run_folder, recursive = TRUE, showWarnings = FALSE)

# Relocate rendered HTML and PDF files into the timestamped output folder
for (ext in c("html", "pdf")) {
  candidates <- c(
    file.path("output", paste0(doc_stem, ".", ext)),
    paste0(doc_stem, ".", ext)
  )
  src <- candidates[file.exists(candidates)]
  if (length(src) > 0L) {
    dest <- file.path(run_folder, paste0(run_ts, "_", doc_stem, ".", ext))
    file.copy(src[1L], dest, overwrite = TRUE)
    unlink(src)
    message(sprintf("[Post-Render] Saved %s -> %s", toupper(ext), dest))
  }
}

# Remove temporary helper files left in root or output/
if (file.exists(ts_file)) unlink(ts_file)
unlink(file.path("output", paste0(doc_stem, "_files")), recursive = TRUE)
unlink(paste0(doc_stem, "_files"), recursive = TRUE)

message(sprintf("[Post-Render] Complete output bundle available at: %s/", run_folder))
