# ==============================================================================
# File: R/generate_synthetic_data.R
# Purpose: Reproducibly generate `input/synthetic_unipark_data.csv` so that all
#          statistical models, interactive tables/plots, and multi-stage filter
#          cascades in `auswertung_chili_health.qmd` can be tested end-to-end.
#
# The synthetic file mirrors the variable structure of the real Unipark export
# (`input/FinaleDatenZurAuswertung.csv`, see `input/Codebuch.pdf`):
#   c_0002   group (1 = control, 2 = Rhyme-as-Reason / Group 2, 3 = anthropomorphism nudge (chili figure with a face) / Group 6)
#   v_99     purchase probability, control        (only answered if c_0002 = 1)
#   v_100    purchase probability, Group 2        (only answered if c_0002 = 2)
#   v_101    purchase probability, Group 6        (only answered if c_0002 = 3)
#   -> items of the non-assigned conditions carry the Unipark filter code -66.
#   dupl1_Alter / dupl1_Geschlecht / dupl1_Einkommen / dupl1_Bildung / v_immatrik
#
# Safety: the script ONLY writes `input/synthetic_unipark_data.csv` and refuses to
# run if that path is identical to the configured real data file.
# To test with synthetic data, temporarily point `SETTINGS$paths$input_file`
# (R/config.R and Section 3.1 of the .qmd) to the synthetic file.
# ==============================================================================

source("R/config.R")
set.seed(SETTINGS$stats$seed)

synthetic_path <- "input/synthetic_unipark_data.csv"
if (file.exists(SETTINGS$paths$input_file) && file.exists(synthetic_path) &&
    identical(normalizePath(SETTINGS$paths$input_file), normalizePath(synthetic_path))) {
  stop("Refusing to overwrite the configured input file with synthetic data.")
}
if (basename(synthetic_path) == basename(SETTINGS$paths$input_file)) {
  stop("Synthetic file name equals the configured real data file name; aborting.")
}
input_dir <- dirname(synthetic_path)
if (!dir.exists(input_dir)) dir.create(input_dir, recursive = TRUE)

n_total <- 210L

# ------------------------------------------------------------------------------
# 1. Unipark disposition codes: completions (31/32) and a few dropouts (22/21)
# ------------------------------------------------------------------------------
dispcode <- sample(c(rep(31L, 178L), rep(32L, 12L), rep(22L, 16L), rep(21L, 4L)))
lfdn     <- seq_len(n_total)
is_completed  <- dispcode %in% c(31L, 32L)
is_early_exit <- dispcode == 21L

# ------------------------------------------------------------------------------
# 2. Random assignment to the three Chili-Food conditions (c_0002 = 1, 2, 3)
# ------------------------------------------------------------------------------
c_0002 <- sample(rep(c(1L, 2L, 3L), length.out = n_total))
c_0002[is_early_exit] <- -77L

# ------------------------------------------------------------------------------
# 3. Duration, with injected speeders / slow outliers / underage / skipped DV
# ------------------------------------------------------------------------------
duration <- pmax(round(rlnorm(n_total, meanlog = log(152), sdlog = 0.34)), 54L)
completed_indices <- which(is_completed)
special_pool <- sample(completed_indices, size = 20L, replace = FALSE)
speeder_indices      <- special_pool[1:9]
slow_outlier_indices <- special_pool[10]
underage_indices     <- special_pool[11:14]
skip_dv_indices      <- special_pool[15:18]
oob_dv_indices       <- special_pool[19]
duration[speeder_indices]      <- sample(15L:41L, size = length(speeder_indices), replace = TRUE)
duration[slow_outlier_indices] <- 5420L
duration[!is_completed]        <- sample(c(-1L, 14L, 27L, 39L), size = sum(!is_completed), replace = TRUE)

# ------------------------------------------------------------------------------
# 4. Sociodemographics (codes follow the codebook)
# ------------------------------------------------------------------------------
v_immatrik <- ifelse(runif(n_total) < 0.40, 1L, 2L)               # 1 = Ja, 2 = Nein
dupl1_Alter <- ifelse(
  v_immatrik == 1L,
  round(pmin(pmax(rnorm(n_total, 24.2, 3.3), 19), 41)),
  round(pmin(pmax(rgamma(n_total, shape = 5.4, scale = 3.1) + 17, 18), 61))
)
dupl1_Alter[underage_indices] <- c(16L, 17L, 17L, 16L)

edu_latent <- 0.045 * (dupl1_Alter - 25) + ifelse(v_immatrik == 1L, 0.5, 0) + rnorm(n_total, 0, 0.9)
dupl1_Bildung <- as.integer(cut(edu_latent, breaks = c(-Inf, -1.5, -0.9, -0.3, 0.3, 0.9, Inf), labels = 1:6))
inc_latent <- 0.08 * (dupl1_Alter - 25) + 0.3 * (dupl1_Bildung - 3.5) - ifelse(v_immatrik == 1L, 0.8, 0) + rnorm(n_total, 0, 0.9)
dupl1_Einkommen <- as.integer(cut(inc_latent, breaks = c(-Inf, -0.8, 0.1, 0.9, 1.6, Inf), labels = 1:5))
inc_na_idx <- sample(setdiff(completed_indices, special_pool), size = 4L)
dupl1_Einkommen[inc_na_idx[1:2]] <- 7L     # "Keine Angabe."
dupl1_Einkommen[inc_na_idx[3:4]] <- -99L   # skipped item
dupl1_Geschlecht <- sample(1:4, size = n_total, replace = TRUE, prob = c(0.54, 0.41, 0.03, 0.02))

# ------------------------------------------------------------------------------
# 5. Outcome: ONE slider item per person, depending on the assigned condition
# ------------------------------------------------------------------------------
mu_dv <- 38 + 11 * (c_0002 == 2L) - 1.5 * (c_0002 == 3L) - 0.10 * (dupl1_Alter - 28)
raw_slider <- rnorm(n_total, mean = mu_dv, sd = 25)
snap_u <- runif(n_total)
dv <- ifelse(snap_u < 0.15, round(raw_slider / 25) * 25,
      ifelse(snap_u < 0.32, round(raw_slider / 5) * 5, round(raw_slider)))
dv <- pmin(pmax(as.integer(dv), 0L), 100L)
# Valid exact 0-% answers (a share of respondents always chooses 0 %)
zero_flag <- runif(n_total) < ifelse(c_0002 == 2L, 0.12, 0.25)
dv[zero_flag] <- 0L
dv[speeder_indices] <- c(50L, 49L, 50L, 15L, 85L, 50L, 30L, 51L, 60L)
dv[skip_dv_indices] <- -99L          # skipped item (Unipark code)
dv[oob_dv_indices]  <- 104L          # out-of-range test case
dv[which(dispcode == 22L)[1:9]] <- -77L
dv[is_early_exit] <- -77L

v_99  <- ifelse(c_0002 == 1L, dv, -66L)
v_100 <- ifelse(c_0002 == 2L, dv, -66L)
v_101 <- ifelse(c_0002 == 3L, dv, -66L)
v_99[is_early_exit] <- -77L; v_100[is_early_exit] <- -77L; v_101[is_early_exit] <- -77L

for (nm in c("dupl1_Alter", "dupl1_Bildung", "dupl1_Einkommen", "dupl1_Geschlecht", "v_immatrik")) {
  x <- get(nm); x[!is_completed] <- -77L; assign(nm, x)
}

df_synthetic_raw <- data.frame(
  lfdn = lfdn, dispcode = dispcode, duration = duration, c_0002 = c_0002,
  v_99 = v_99, v_100 = v_100, v_101 = v_101,
  dupl1_Alter = dupl1_Alter, dupl1_Geschlecht = dupl1_Geschlecht,
  dupl1_Einkommen = dupl1_Einkommen, dupl1_Bildung = dupl1_Bildung,
  v_immatrik = v_immatrik,
  stringsAsFactors = FALSE
)

write.table(
  df_synthetic_raw, file = synthetic_path, sep = ";",
  row.names = FALSE, col.names = TRUE, quote = FALSE, fileEncoding = "UTF-8"
)

cat(sprintf(
  "Generated '%s' (%d rows x %d columns).\n",
  synthetic_path, nrow(df_synthetic_raw), ncol(df_synthetic_raw)
))
