# ==============================================================================
# File: R/inspect_unipark_data.R
# Purpose: Quick diagnostic script to inspect any Unipark CSV export in `input/`
#          before updating the `SETTINGS$vars` mapping in `auswertung_chili_health.qmd`.
# Usage:   Rscript R/inspect_unipark_data.R [input/your_unipark_export.csv]
# ==============================================================================

args <- commandArgs(trailingOnly = TRUE)
target_path <- if (length(args) >= 1L) args[1L] else "input/synthetic_unipark_data.csv"

if (!file.exists(target_path)) {
  stop(sprintf("Data file not found: '%s'", target_path))
}

first_line <- readLines(target_path, n = 1L, warn = FALSE, encoding = "UTF-8")
delim <- if (grepl(";", first_line, fixed = TRUE)) {
  ";"
} else if (grepl("\t", first_line, fixed = TRUE)) {
  "\t"
} else {
  ","
}

df <- read.table(
  target_path,
  header           = TRUE,
  sep              = delim,
  stringsAsFactors = FALSE,
  check.names      = FALSE,
  fileEncoding     = "UTF-8"
)

cat("======================================================================\n")
cat("UNIPARK DATA INSPECTION REPORT\n")
cat("======================================================================\n")
cat(sprintf("File path       : %s\n", target_path))
cat(sprintf("Detected delim  : '%s'\n", delim))
cat(sprintf("Dimensions      : %d rows x %d columns\n\n", nrow(df), ncol(df)))

unipark_codes <- c(-77, -66, -99, -88, -1)

col_summary <- data.frame(
  column      = names(df),
  r_class     = vapply(df, function(x) class(x)[1L], character(1L)),
  n_na_blank  = vapply(df, function(x) sum(is.na(x)), integer(1L)),
  n_neg77     = vapply(df, function(x) sum(x == -77, na.rm = TRUE), integer(1L)),
  n_neg99     = vapply(df, function(x) sum(x == -99, na.rm = TRUE), integer(1L)),
  n_neg66_88  = vapply(df, function(x) sum(x %in% c(-66, -88), na.rm = TRUE), integer(1L)),
  valid_range = vapply(df, function(x) {
    if (!is.numeric(x)) return("non-numeric")
    v <- x[!is.na(x) & !(x %in% unipark_codes)]
    if (length(v) == 0L) return("all missing")
    sprintf("[%s .. %s]", min(v), max(v))
  }, character(1L)),
  stringsAsFactors = FALSE,
  row.names = NULL
)
print(col_summary, row.names = FALSE)

if ("dispcode" %in% names(df)) {
  cat("\n--- Unipark Disposition Codes (`dispcode`) ---------------------------\n")
  print(table(df$dispcode, useNA = "ifany"))
}

if ("c_0002" %in% names(df)) {
  cat("\n--- Experimental Group Variable (`c_0002`) ---------------------------\n")
  print(table(df$c_0002, useNA = "ifany"))
}
cat("======================================================================\n")
