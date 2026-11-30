# ==============================================================================
# File: R/generate_synthetic_data.R
# Purpose: Reproducibly generate `input/synthetic_unipark_data.csv` so that all
#          statistical models, interactive tables/plots, and multi-stage filter
#          cascades in `auswertung_chili_health.qmd` can be tested end-to-end.
# ==============================================================================

source("R/config.R")
set.seed(SETTINGS$stats$seed)

input_dir <- dirname(SETTINGS$paths$input_file)
if (!dir.exists(input_dir)) {
  dir.create(input_dir, recursive = TRUE)
}

n_total <- 195L

# ------------------------------------------------------------------------------
# 1. Simulate Unipark disposition codes (`dispcode`)
# ------------------------------------------------------------------------------
#   166 regular completions (`31`) + 13 completions after interruption (`32`)
#    14 mid-survey dropouts (`22`) + 2 early page-1 exits (`21`)
dispcode <- c(
  rep(31L, 166L),
  rep(32L, 13L),
  rep(22L, 14L),
  rep(21L, 2L)
)
perm_idx <- sample.int(n_total)
dispcode <- dispcode[perm_idx]
lfdn     <- seq_len(n_total)

is_completed  <- dispcode %in% c(31L, 32L)
is_early_exit <- dispcode == 21L

# ------------------------------------------------------------------------------
# 2. Simulate pure random Unipark assignment (`c_0002`: 1 = Control, 2 = Rhyme)
# ------------------------------------------------------------------------------
# Use balanced random permutation with slight natural Unipark randomness so both
# groups have ~80 respondents after cleaning
c_0002 <- sample(rep(c(1L, 2L), length.out = n_total))
c_0002[is_early_exit] <- -77L

# ------------------------------------------------------------------------------
# 3. Simulate completion duration (`duration` in seconds)
# ------------------------------------------------------------------------------
duration <- round(rlnorm(n_total, meanlog = log(152), sdlog = 0.34))
duration <- pmax(duration, 54L)

completed_indices <- which(is_completed)

# Inject 9 speeders (< 45 s) and 1 extreme tab-open outlier (> 3600 s)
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
# 4. Simulate sociodemographic radio-button & open-numeric variables
# ------------------------------------------------------------------------------
# Psychology student (`v_0005`: 1 = Ja, 2 = Nein; ~32 % Ja)
v_0005 <- ifelse(runif(n_total) < 0.32, 1L, 2L)

# Age (`v_0002`: open positive integer input; regular adults 18..61)
v_0002 <- ifelse(
  v_0005 == 1L,
  round(pmin(pmax(rnorm(n_total, mean = 24.2, sd = 3.3), 19), 41)),
  round(pmin(pmax(rgamma(n_total, shape = 5.4, scale = 3.1) + 17, 18), 61))
)
# Inject 4 underage respondents (16-17 years) to make the >= 18 age filter visible
v_0002[underage_indices] <- c(16L, 17L, 17L, 16L)

# Education (`v_0003`: ordinal radio button 1..5)
edu_latent <- 0.045 * (v_0002 - 25) + ifelse(v_0005 == 1L, 0.48, 0.0) + rnorm(n_total, 0, 0.88)
v_0003 <- as.integer(cut(
  edu_latent,
  breaks = c(-Inf, -1.30, -0.40, 0.35, 0.95, Inf),
  labels = 1:5
))

# Monthly income (`v_0004`: ordinal radio button 1..5, plus 6 = "Keine Angabe")
inc_latent <- 0.082 * (v_0002 - 25) + 0.32 * (v_0003 - 3) - ifelse(v_0005 == 1L, 0.85, 0.0) + rnorm(n_total, 0, 0.85)
v_0004 <- as.integer(cut(
  inc_latent,
  breaks = c(-Inf, -0.75, 0.15, 0.95, 1.65, Inf),
  labels = 1:5
))
clean_candidates <- setdiff(completed_indices, special_pool)
inc_na_idx <- sample(clean_candidates, size = 4L)
v_0004[inc_na_idx[1:2]] <- 6L   # "Keine Angabe" radio option
v_0004[inc_na_idx[3:4]] <- -99L # Unipark skipped item

# Gender (`v_0006`: nominal radio button 1 = Weiblich, 2 = Maennlich, 3 = Divers, 4 = Keine Angabe)
v_0006 <- sample(c(1L, 2L, 3L, 4L), size = n_total, replace = TRUE, prob = c(0.54, 0.41, 0.03, 0.02))

# ------------------------------------------------------------------------------
# 5. Simulate primary DV (`v_0001`: Purchase probability slider 0-100 %)
# ------------------------------------------------------------------------------
is_rhyme <- as.integer(c_0002 == 2L)
is_psych <- as.integer(v_0005 == 1L)

mu_dv <- 41.5 +
  11.2 * is_rhyme -
  2.2  * is_psych -
  3.8  * (is_rhyme * is_psych) -
  0.10 * (v_0002 - 28)

raw_slider <- rnorm(n_total, mean = mu_dv, sd = 23.0)

# Realistic human rounding on web sliders (focal points 0, 25, 50, 75, 100 & 5s)
snap_u <- runif(n_total)
v_0001 <- ifelse(
  snap_u < 0.15,
  round(raw_slider / 25) * 25,
  ifelse(
    snap_u < 0.32,
    round(raw_slider / 5) * 5,
    round(raw_slider)
  )
)
v_0001 <- pmin(pmax(as.integer(v_0001), 0L), 100L)

# Speeders produce noisy/unattentive clicks that slightly dilute raw group effect
v_0001[speeder_indices] <- c(50L, 49L, 50L, 15L, 85L, 50L, 30L, 51L, 60L)

# Apply missing and out-of-bounds test patterns
v_0001[skip_dv_indices] <- -99L
v_0001[oob_dv_indices]  <- 104L

v_0002[!is_completed] <- -77L
v_0003[!is_completed] <- -77L
v_0004[!is_completed] <- -77L
v_0005[!is_completed] <- -77L
v_0006[!is_completed] <- -77L

mid_dropouts <- which(dispcode == 22L)
v_0001[mid_dropouts[1:9]] <- -77L
v_0001[is_early_exit]     <- -77L

df_synthetic_raw <- data.frame(
  lfdn     = lfdn,
  dispcode = dispcode,
  duration = duration,
  c_0002   = c_0002,
  v_0001   = v_0001,
  v_0002   = v_0002,
  v_0003   = v_0003,
  v_0004   = v_0004,
  v_0005   = v_0005,
  v_0006   = v_0006,
  stringsAsFactors = FALSE
)

write.table(
  df_synthetic_raw,
  file         = SETTINGS$paths$input_file,
  sep          = ";",
  row.names    = FALSE,
  col.names    = TRUE,
  quote        = FALSE,
  fileEncoding = "UTF-8"
)

cat(sprintf(
  "Generated '%s' (%d rows x %d columns).\n",
  SETTINGS$paths$input_file, nrow(df_synthetic_raw), ncol(df_synthetic_raw)
))
