# ==============================================================================
# File: R/analysis_helpers.R
# Purpose: Pure, testable helper functions shared by `auswertung_chili_health.qmd`
#          and `tests/test_analysis_helpers.R`.
#
# Contents
#   1. Outcome mapping    : `build_group_outcome()`  (group -> matching DV column)
#   2. Zero-% sensitivity : `summarise_zero_outcomes()`, `exclude_zero_outcomes()`,
#                           `test_zero_share()`
#   3. Two-group inference: `compare_two_groups()`, `pairwise_contrasts()`
#   4. Diagnostics        : `compute_balance_table()`, `diagnose_groups()`
#   5. Sub-sample helper  : `subset_arms()`
#
# Design rules
#   * No hard-coded results: every function only computes from its arguments.
#   * Small / empty groups never raise errors; unavailable statistics are `NA`
#     and the field `status` explains why (no values are invented).
#   * Only base R + `effectsize` + `dplyr`/`tibble` are required.
# ==============================================================================

# ------------------------------------------------------------------------------
# 0. Unipark missing codes
# ------------------------------------------------------------------------------
# Convert Unipark negative sentinel integers (-1, -66, -77, -88, -99) and empty
# strings into proper `NA`. A scrubbed value is NEVER interpreted as 0 %.
scrub_unipark_missings <- function(x, na_codes = c(-1L, -77L, -66L, -99L, -88L)) {
  if (is.numeric(x)) {
    x[x %in% na_codes] <- NA_real_
  } else if (is.character(x)) {
    x <- trimws(x)
    x[x == "" | x %in% as.character(na_codes)] <- NA_character_
  }
  x
}

# ------------------------------------------------------------------------------
# 1. Outcome mapping
# ------------------------------------------------------------------------------
# Each participant answers exactly ONE condition-specific purchase-probability
# item (Unipark branches by `c_0002`). Values of the non-assigned items are
# Unipark filter/not-seen codes (-66 / -77) and must NEVER be read as 0 %.
#
# `group_raw`     : numeric/character vector with the group code per participant
# `outcome_cols`  : named list, names = group codes ("1", "2", "3"), values =
#                   numeric vectors (already scrubbed of Unipark missing codes)
# Returns a numeric vector: the value of the outcome item belonging to the
# participant's *assigned* group, `NA` if the group is unknown or unanswered.
build_group_outcome <- function(group_raw, outcome_cols) {
  n_obs <- length(group_raw)
  out   <- rep(NA_real_, n_obs)
  grp   <- as.character(group_raw)
  for (code in names(outcome_cols)) {
    vec <- as.numeric(outcome_cols[[code]])
    stopifnot(length(vec) == n_obs)
    idx <- which(grp == code)
    out[idx] <- vec[idx]
  }
  out
}

# Sub-sample helper: keep the listed group levels and drop unused factor levels
subset_arms <- function(df, keep_levels, group_col = "group") {
  out <- df[df[[group_col]] %in% keep_levels, , drop = FALSE]
  out[[group_col]] <- droplevels(factor(out[[group_col]]))
  out
}

# ------------------------------------------------------------------------------
# 2. Exploratory sensitivity analysis: exclusion of valid 0-% answers
# ------------------------------------------------------------------------------
# Exclusion rule (single, pre-specified): a person is removed when the outcome
# value of the ASSIGNED condition equals `zero_value` exactly. `NA` (missing /
# not displayed) is never treated as 0 %.
is_zero_outcome <- function(x, zero_value = 0) {
  !is.na(x) & x == zero_value
}

exclude_zero_outcomes <- function(df, dv_col = "purchase_prob", zero_value = 0) {
  df[!is_zero_outcome(df[[dv_col]], zero_value), , drop = FALSE]
}

# Per-group overview: n in the regularly cleaned sample, number/share of 0-%
# answers (with exact 95 % Clopper-Pearson CI), additionally excluded persons
# and remaining group size. All factor levels are retained, even if empty.
summarise_zero_outcomes <- function(df, group_col = "group", dv_col = "purchase_prob",
                                    zero_value = 0) {
  lv <- levels(df[[group_col]])
  rows <- lapply(lv, function(l) {
    x       <- df[[dv_col]][df[[group_col]] == l & !is.na(df[[group_col]])]
    x       <- x[!is.na(x)]
    n_reg   <- length(x)
    n_zero  <- sum(is_zero_outcome(x, zero_value))
    ci      <- if (n_reg > 0L) stats::binom.test(n_zero, n_reg)$conf.int else c(NA_real_, NA_real_)
    tibble::tibble(
      group       = l,
      n_regular   = n_reg,
      n_zero      = n_zero,
      pct_zero    = if (n_reg > 0L) 100 * n_zero / n_reg else NA_real_,
      pct_zero_lo = 100 * ci[1],
      pct_zero_hi = 100 * ci[2],
      n_excluded  = n_zero,
      n_remaining = n_reg - n_zero,
      pct_remaining = if (n_reg > 0L) 100 * (n_reg - n_zero) / n_reg else NA_real_
    )
  })
  dplyr::bind_rows(rows)
}

# Fisher's exact test: does the share of 0-% answers differ between two groups?
# (Diagnostic for post-randomisation selection; descriptive, not a nudge test.)
test_zero_share <- function(df, ref_level, trt_level, group_col = "group",
                            dv_col = "purchase_prob", zero_value = 0) {
  sub <- df[df[[group_col]] %in% c(ref_level, trt_level), , drop = FALSE]
  g   <- factor(as.character(sub[[group_col]]), levels = c(ref_level, trt_level))
  z   <- factor(is_zero_outcome(sub[[dv_col]], zero_value), levels = c(FALSE, TRUE))
  tab <- table(g, z)
  if (any(rowSums(tab) == 0L)) {
    return(list(p = NA_real_, odds_ratio = NA_real_, status = "nicht berechenbar: leere Gruppe"))
  }
  ft <- stats::fisher.test(tab)
  list(p = ft$p.value, odds_ratio = unname(ft$estimate), status = "ok")
}

# ------------------------------------------------------------------------------
# 3. Two-group inference (treatment minus reference)
# ------------------------------------------------------------------------------
# Computes the complete set of statistics reported for one comparison.
# `x_trt - x_ref` is always the direction of the difference.
# Returns a named list; fields that cannot be computed are `NA` and `status`
# documents the reason. `boot_iter = 0` skips the bootstrap.
compare_two_groups <- function(x_ref, x_trt, alpha = 0.05, sesoi = 5,
                               boot_iter = 2000L, seed = 1L) {
  x_ref <- as.numeric(x_ref); x_ref <- x_ref[!is.na(x_ref)]
  x_trt <- as.numeric(x_trt); x_trt <- x_trt[!is.na(x_trt)]

  num_na <- function() NA_real_
  out <- list(
    status = "ok",
    n_ref = length(x_ref), n_trt = length(x_trt),
    m_ref = if (length(x_ref) > 0L) mean(x_ref) else num_na(),
    m_trt = if (length(x_trt) > 0L) mean(x_trt) else num_na(),
    sd_ref = if (length(x_ref) > 1L) stats::sd(x_ref) else num_na(),
    sd_trt = if (length(x_trt) > 1L) stats::sd(x_trt) else num_na(),
    mdn_ref = if (length(x_ref) > 0L) stats::median(x_ref) else num_na(),
    mdn_trt = if (length(x_trt) > 0L) stats::median(x_trt) else num_na(),
    diff = num_na(), diff_lo = num_na(), diff_hi = num_na(),
    welch_t = num_na(), welch_df = num_na(), p_two = num_na(), p_one = num_na(),
    welch_lo_one = num_na(),
    student_t = num_na(), student_df = num_na(), p_student = num_na(),
    student_lo = num_na(), student_hi = num_na(),
    w = num_na(), p_mw_two = num_na(), p_mw_one = num_na(),
    hl = num_na(), hl_lo = num_na(), hl_hi = num_na(), diff_mdn = num_na(),
    d = num_na(), d_lo = num_na(), d_hi = num_na(),
    g = num_na(), g_lo = num_na(), g_hi = num_na(),
    rrb = num_na(), rrb_lo = num_na(), rrb_hi = num_na(),
    boot_lo = num_na(), boot_hi = num_na(), boot_se = num_na(), boot_p = num_na(),
    tost_p = num_na(), tost_t = num_na()
  )
  if (out$n_ref > 0L && out$n_trt > 0L) {
    out$diff     <- out$m_trt - out$m_ref
    out$diff_mdn <- out$mdn_trt - out$mdn_ref
  }
  if (out$n_ref < 2L || out$n_trt < 2L) {
    out$status <- "nicht berechenbar: weniger als 2 gültige Werte in mindestens einer Gruppe"
    return(out)
  }

  try_run <- function(expr) tryCatch(suppressWarnings(expr), error = function(e) NULL)

  tw <- try_run(stats::t.test(x_trt, x_ref, var.equal = FALSE, alternative = "two.sided"))
  to <- try_run(stats::t.test(x_trt, x_ref, var.equal = FALSE, alternative = "greater"))
  ts <- try_run(stats::t.test(x_trt, x_ref, var.equal = TRUE,  alternative = "two.sided"))
  if (is.null(tw) || is.null(to)) {
    out$status <- "eingeschränkt: t-Tests nicht berechenbar (konstante Werte)"
  } else {
    out$welch_t <- unname(tw$statistic); out$welch_df <- unname(tw$parameter)
    out$p_two <- tw$p.value; out$p_one <- to$p.value
    out$diff_lo <- tw$conf.int[1]; out$diff_hi <- tw$conf.int[2]
    out$welch_lo_one <- to$conf.int[1]
  }
  if (!is.null(ts)) {
    out$student_t <- unname(ts$statistic); out$student_df <- unname(ts$parameter)
    out$p_student <- ts$p.value
    out$student_lo <- ts$conf.int[1]; out$student_hi <- ts$conf.int[2]
  }

  wt <- try_run(stats::wilcox.test(x_trt, x_ref, alternative = "two.sided", exact = FALSE, conf.int = TRUE))
  wo <- try_run(stats::wilcox.test(x_trt, x_ref, alternative = "greater",   exact = FALSE))
  if (!is.null(wt)) {
    out$w <- unname(wt$statistic); out$p_mw_two <- wt$p.value
    out$hl <- unname(wt$estimate)
    if (!is.null(wt$conf.int)) { out$hl_lo <- wt$conf.int[1]; out$hl_hi <- wt$conf.int[2] }
  }
  if (!is.null(wo)) out$p_mw_one <- wo$p.value

  d_obj <- try_run(effectsize::cohens_d(x_trt, x_ref, pooled_sd = TRUE, ci = 0.95))
  g_obj <- try_run(effectsize::hedges_g(x_trt, x_ref, pooled_sd = TRUE, ci = 0.95))
  r_obj <- try_run(effectsize::rank_biserial(x_trt, x_ref, ci = 0.95))
  if (!is.null(d_obj)) { out$d <- d_obj$Cohens_d; out$d_lo <- d_obj$CI_low; out$d_hi <- d_obj$CI_high }
  if (!is.null(g_obj)) { out$g <- g_obj$Hedges_g; out$g_lo <- g_obj$CI_low; out$g_hi <- g_obj$CI_high }
  if (!is.null(r_obj)) { out$rrb <- r_obj$r_rank_biserial; out$rrb_lo <- r_obj$CI_low; out$rrb_hi <- r_obj$CI_high }

  if (!is.null(boot_iter) && boot_iter > 0L) {
    set.seed(seed)
    boot_diffs <- replicate(boot_iter, {
      mean(sample(x_trt, replace = TRUE)) - mean(sample(x_ref, replace = TRUE))
    })
    bq <- stats::quantile(boot_diffs, probs = c(0.025, 0.975), names = FALSE)
    out$boot_lo <- bq[1]; out$boot_hi <- bq[2]; out$boot_se <- stats::sd(boot_diffs)
    out$boot_p  <- 2 * min(mean(boot_diffs <= 0), mean(boot_diffs >= 0))
  }

  tl <- try_run(stats::t.test(x_trt, x_ref, mu = -sesoi, var.equal = FALSE, alternative = "greater"))
  tu <- try_run(stats::t.test(x_trt, x_ref, mu =  sesoi, var.equal = FALSE, alternative = "less"))
  if (!is.null(tl) && !is.null(tu)) {
    out$tost_p <- max(tl$p.value, tu$p.value)
    out$tost_t <- unname(if (out$diff >= 0) tu$statistic else tl$statistic)
  }
  out
}

# Pairwise Welch contrasts for >= 2 conditions with multiplicity adjustment.
# `pairs`: list of list(label, ref, trt, type) – each contrast is trt minus ref;
#          `type` is a free-text tag ("konfirmatorisch" / "explorativ").
# The adjusted p-value (`p_adj`) controls the family-wise error rate over ALL
# listed contrasts (Holm by default). Group means are never compared by looking
# at separate significance results: every contrast is an explicit difference with
# its own confidence interval.
pairwise_contrasts <- function(df, pairs, group_col = "group", dv_col = "purchase_prob",
                               adjust = "holm", alpha = 0.05) {
  rows <- lapply(pairs, function(pr) {
    x_ref <- df[[dv_col]][df[[group_col]] == pr$ref & !is.na(df[[group_col]])]
    x_trt <- df[[dv_col]][df[[group_col]] == pr$trt & !is.na(df[[group_col]])]
    cmp   <- compare_two_groups(x_ref, x_trt, alpha = alpha, boot_iter = 0L)
    tibble::tibble(
      contrast = pr$label, type = pr$type, ref = pr$ref, trt = pr$trt,
      n_ref = cmp$n_ref, n_trt = cmp$n_trt, m_ref = cmp$m_ref, m_trt = cmp$m_trt,
      diff = cmp$diff, diff_lo = cmp$diff_lo, diff_hi = cmp$diff_hi,
      d = cmp$d, d_lo = cmp$d_lo, d_hi = cmp$d_hi,
      welch_t = cmp$welch_t, welch_df = cmp$welch_df,
      p_raw = cmp$p_two, p_mw = cmp$p_mw_two, status = cmp$status
    )
  })
  res <- dplyr::bind_rows(rows)
  res$p_adj <- NA_real_
  ok <- !is.na(res$p_raw)
  if (any(ok)) res$p_adj[ok] <- stats::p.adjust(res$p_raw[ok], method = adjust)
  res
}

# ------------------------------------------------------------------------------
# 4. Diagnostics shared by all comparisons
# ------------------------------------------------------------------------------
# Randomisation / balance check between the two levels of `df$group`.
# Returns list(raw, table, all_balanced). Gender uses a Monte-Carlo Fisher test;
# the seed is set locally so the simulated p-value is reproducible.
compute_balance_table <- function(df, alpha = 0.05, seed = 1L) {
  lv <- levels(df$group)
  g1 <- df$group == lv[1]
  g2 <- df$group == lv[2]
  rows <- list()

  t_age <- stats::t.test(df$age[g2], df$age[g1], var.equal = FALSE)
  rows[[1]] <- tibble::tibble(
    Kontrollvariable = "Alter (Jahre)", Testverfahren = "Welch-t-Test",
    Teststatistik = sprintf("t(%.1f) = %.2f", t_age$parameter, t_age$statistic),
    p_num = t_age$p.value
  )
  w_dur <- stats::wilcox.test(df$duration[g2], df$duration[g1], exact = FALSE)
  rows[[2]] <- tibble::tibble(
    Kontrollvariable = "Bearbeitungsdauer (Sek.)", Testverfahren = "Mann-Whitney-U-Test",
    Teststatistik = sprintf("W = %.0f", w_dur$statistic), p_num = w_dur$p.value
  )
  w_edu <- stats::wilcox.test(df$education_num[g2], df$education_num[g1], exact = FALSE)
  rows[[3]] <- tibble::tibble(
    Kontrollvariable = "Höchster Ausbildungsgrad (ordinal)", Testverfahren = "Mann-Whitney-U-Test",
    Teststatistik = sprintf("W = %.0f", w_edu$statistic), p_num = w_edu$p.value
  )
  w_inc <- stats::wilcox.test(df$income_num[g2], df$income_num[g1], exact = FALSE)
  rows[[4]] <- tibble::tibble(
    Kontrollvariable = "Monatliches Einkommen (ordinal)", Testverfahren = "Mann-Whitney-U-Test",
    Teststatistik = sprintf("W = %.0f", w_inc$statistic), p_num = w_inc$p.value
  )
  tab_enr <- table(df$group, df$university_enrollment)
  if (ncol(tab_enr) >= 2L && nrow(tab_enr) >= 2L) {
    f_enr <- stats::fisher.test(tab_enr)
    rows[[length(rows) + 1L]] <- tibble::tibble(
      Kontrollvariable = "An einer Schweizer Hochschule immatrikuliert (Ja / Nein)",
      Testverfahren = "Exakter Fisher-Test",
      Teststatistik = if (!is.null(f_enr$estimate)) sprintf("OR = %.2f", f_enr$estimate) else "Kontingenztafel",
      p_num = f_enr$p.value
    )
  }
  if (!all(is.na(df$gender))) {
    tab_gen <- table(df$group, df$gender)
    if (ncol(tab_gen) >= 2L && sum(tab_gen) > 0L) {
      set.seed(seed)
      f_gen <- stats::fisher.test(tab_gen, simulate.p.value = TRUE, B = 5000)
      rows[[length(rows) + 1L]] <- tibble::tibble(
        Kontrollvariable = "Geschlecht", Testverfahren = "Exakter Fisher-Test",
        Teststatistik = "Kontingenztafel", p_num = f_gen$p.value
      )
    }
  }
  raw <- dplyr::bind_rows(rows)
  list(raw = raw, all_balanced = all(raw$p_num >= alpha, na.rm = TRUE))
}

# Group-wise normality, skewness, kurtosis, floor/ceiling + median-centred Levene.
diagnose_groups <- function(df, slider_min = 0, slider_max = 100) {
  per_group <- df |>
    dplyr::group_by(group) |>
    dplyr::summarise(
      n            = dplyr::n(),
      Schiefe      = if (dplyr::n() >= 3) e1071::skewness(purchase_prob, na.rm = TRUE, type = 2) else NA_real_,
      Kurtosis     = if (dplyr::n() >= 4) e1071::kurtosis(purchase_prob, na.rm = TRUE, type = 2) else NA_real_,
      shapiro_w    = if (dplyr::n() >= 3 && dplyr::n() <= 5000 && stats::sd(purchase_prob) > 0) {
        stats::shapiro.test(purchase_prob)$statistic } else NA_real_,
      shapiro_p    = if (dplyr::n() >= 3 && dplyr::n() <= 5000 && stats::sd(purchase_prob) > 0) {
        stats::shapiro.test(purchase_prob)$p.value } else NA_real_,
      n_floor_0    = sum(purchase_prob == slider_min, na.rm = TRUE),
      pct_floor_0  = 100 * mean(purchase_prob == slider_min, na.rm = TRUE),
      n_ceil_100   = sum(purchase_prob == slider_max, na.rm = TRUE),
      pct_ceil_100 = 100 * mean(purchase_prob == slider_max, na.rm = TRUE),
      .groups      = "drop"
    )
  levene <- tryCatch({
    lv <- car::leveneTest(purchase_prob ~ group, data = df, center = median)
    list(f = lv$`F value`[1], df1 = lv$Df[1], df2 = lv$Df[2], p = lv$`Pr(>F)`[1])
  }, error = function(e) list(f = NA_real_, df1 = NA_integer_, df2 = NA_integer_, p = NA_real_))
  list(per_group = per_group, levene = levene)
}

# ------------------------------------------------------------------------------
# 6. Extended analyses (ANCOVA / regression / robustness)
# ------------------------------------------------------------------------------
# Collapse the sparse gender categories ("Divers", "Keine Angabe") into one level
# so that regression cells are not (almost) empty. NA stays NA.
collapse_gender <- function(g, keep = c("Weiblich", "Männlich"), other = "Divers / keine Angabe") {
  chr <- as.character(g)
  out <- ifelse(is.na(chr), NA_character_, ifelse(chr %in% keep, chr, other))
  lv  <- c(keep, other)
  lv  <- lv[lv %in% out]
  factor(out, levels = lv)
}

# Covariate-adjusted ("marginal") group means and pairwise contrasts of a linear
# model by standardisation: for every group level all observations of the model
# frame are set to that level and the mean design row is used. With `vcov_mat`
# (e.g. HC3) the standard errors are heteroscedasticity-robust. t-based CIs use
# the residual df; contrast p-values are Holm-adjusted over all listed pairs.
adjusted_means <- function(model, pairs, group_col = "group", vcov_mat = NULL,
                           adjust = "holm", level = 0.95) {
  mf  <- stats::model.frame(model)
  tt  <- stats::delete.response(stats::terms(model))
  b   <- stats::coef(model)
  V   <- if (is.null(vcov_mat)) stats::vcov(model) else vcov_mat
  dfr <- stats::df.residual(model)
  lv  <- levels(mf[[group_col]])
  xbar <- lapply(lv, function(l) {
    nd <- mf
    nd[[group_col]] <- factor(l, levels = lv)
    X <- stats::model.matrix(tt, stats::model.frame(tt, nd, xlev = model$xlevels),
                             contrasts.arg = model$contrasts)
    colMeans(X)
  })
  names(xbar) <- lv
  tq <- stats::qt(1 - (1 - level) / 2, dfr)
  est_se <- function(x) {
    est <- sum(x * b[names(x)])
    se  <- sqrt(as.numeric(t(x) %*% V[names(x), names(x)] %*% x))
    c(est, se)
  }
  means <- do.call(rbind, lapply(lv, function(l) {
    r <- est_se(xbar[[l]])
    tibble::tibble(group = l, adj_mean = r[1], se = r[2], ci_low = r[1] - tq * r[2], ci_high = r[1] + tq * r[2])
  }))
  contr <- do.call(rbind, lapply(pairs, function(pr) {
    r  <- est_se(xbar[[pr$trt]] - xbar[[pr$ref]])
    tv <- r[1] / r[2]
    tibble::tibble(contrast = pr$label, type = pr$type, diff = r[1], se = r[2],
                   ci_low = r[1] - tq * r[2], ci_high = r[1] + tq * r[2],
                   t = tv, df = dfr, p_raw = 2 * stats::pt(-abs(tv), dfr))
  }))
  contr$p_adj <- stats::p.adjust(contr$p_raw, method = adjust)
  list(means = means, contrasts = contr)
}

# Two-sided permutation test for a difference in means (trt - ref)
perm_test_means <- function(x_ref, x_trt, B = 10000L, seed = 1L) {
  x_ref <- x_ref[!is.na(x_ref)]; x_trt <- x_trt[!is.na(x_trt)]
  if (length(x_ref) < 2L || length(x_trt) < 2L) return(list(diff = NA_real_, p = NA_real_))
  obs <- mean(x_trt) - mean(x_ref)
  all <- c(x_ref, x_trt); n_t <- length(x_trt)
  set.seed(seed)
  perm <- replicate(B, { i <- sample.int(length(all), n_t); mean(all[i]) - mean(all[-i]) })
  list(diff = obs, p = (1 + sum(abs(perm) >= abs(obs) - 1e-12)) / (B + 1))
}

# Wald contrasts (trt - ref) between group coefficients of a glm/lm: returns
# estimate, SE and z-based CI on the model scale (log-odds for logistic models).
wald_group_contrasts <- function(model, pairs, group_col = "group", level = 0.95) {
  b <- stats::coef(model); V <- stats::vcov(model)
  zq <- stats::qnorm(1 - (1 - level) / 2)
  nm <- function(l) paste0(group_col, l)
  do.call(rbind, lapply(pairs, function(pr) {
    w <- setNames(rep(0, length(b)), names(b))
    if (pr$trt %in% levels(stats::model.frame(model)[[group_col]])[-1]) w[nm(pr$trt)] <- 1
    if (pr$ref %in% levels(stats::model.frame(model)[[group_col]])[-1]) w[nm(pr$ref)] <- -1
    est <- sum(w * b); se <- sqrt(as.numeric(t(w) %*% V %*% w))
    tibble::tibble(contrast = pr$label, est = est, se = se, lo = est - zq * se, hi = est + zq * se,
                   p = 2 * stats::pnorm(-abs(est / se)))
  }))
}
