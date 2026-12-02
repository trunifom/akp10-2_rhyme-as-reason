# ==============================================================================
# File: tests/test_analysis_helpers.R
# Purpose: Verifiable test cases for `R/analysis_helpers.R` (base-R harness, no
#          testthat dependency).
# Usage:   Rscript tests/test_analysis_helpers.R      (run from the project root)
# Covers:  outcome assignment for all three groups, Unipark missing codes vs.
#          valid 0 %, zero-exclusion counts, both comparisons, joint contrasts,
#          small/empty groups, and (if present) independent recounts on the real
#          Unipark file.
# ==============================================================================
suppressPackageStartupMessages({ library(dplyr); library(effectsize); library(car); library(e1071); library(sandwich) })
source("R/analysis_helpers.R")

n_pass <- 0L; n_fail <- 0L
check <- function(desc, cond) {
  ok <- isTRUE(cond)
  if (ok) n_pass <<- n_pass + 1L else n_fail <<- n_fail + 1L
  cat(sprintf("[%s] %s\n", if (ok) "PASS" else "FAIL", desc))
}
near <- function(a, b, tol = 1e-8) isTRUE(all(abs(a - b) < tol))

# ---- 1. Outcome assignment & missing codes ----------------------------------
grp  <- c(1, 2, 3, 1, 2, 3, 3)
v99  <- c(  0, -66, -66,  40, -66, -66, -66)   # control item
v100 <- c(-66,   0, -66, -66,  55, -66, -66)   # group-2 item
v101 <- c(-66, -66,  0, -66, -66,  70, -99)    # group-6 item; last = skipped (-99)
oc <- list(`1` = scrub_unipark_missings(v99), `2` = scrub_unipark_missings(v100),
           `3` = scrub_unipark_missings(v101))
dv <- build_group_outcome(grp, oc)
check("outcome follows the assigned group (all three groups)",
      identical(dv, c(0, 0, 0, 40, 55, 70, NA_real_)))
check("valid 0 % is kept as 0 (not NA)", all(dv[1:3] == 0))
check("Unipark missing codes (-66/-99) never become 0 %", is.na(dv[7]) && !is_zero_outcome(dv[7]))
check("unknown group code yields NA", is.na(build_group_outcome(c(9, 1), list(`1` = c(10, 20)))[1]))
check("scrub handles -1/-77/-88 and character blanks",
      all(is.na(scrub_unipark_missings(c(-1, -77, -88)))) &&
      is.na(scrub_unipark_missings(c(" ", "5"))[1]))

# ---- 2. Zero-exclusion counts ------------------------------------------------
df <- tibble::tibble(
  group = factor(rep(c("K", "G2", "G6"), times = c(5, 4, 3)), levels = c("K", "G2", "G6")),
  purchase_prob = c(0, 0, 10, 20, 30,   0, 50, 60, 70,   NA, 40, 80)
)
zs <- summarise_zero_outcomes(df)
check("zero counts per group", identical(as.integer(zs$n_zero), c(2L, 1L, 0L)))
check("regular n per group excludes NA", identical(as.integer(zs$n_regular), c(5L, 4L, 2L)))
check("remaining n = regular - zero", identical(as.integer(zs$n_remaining), c(3L, 3L, 2L)))
check("zero share in %", near(zs$pct_zero, c(40, 25, 0)))
check("exclude_zero_outcomes removes only exact zeros and keeps NA rows",
      nrow(exclude_zero_outcomes(df)) == nrow(df) - 3L && sum(is.na(exclude_zero_outcomes(df)$purchase_prob)) == 1L)
empty <- df; empty$group <- factor(as.character(empty$group), levels = c("K", "G2", "G6", "LEER"))
zs_e <- summarise_zero_outcomes(empty)
check("empty group level is reported with n = 0 and NA share", zs_e$n_regular[4] == 0L && is.na(zs_e$pct_zero[4]))
check("zero-share test returns NA for empty group",
      is.na(test_zero_share(empty, "K", "LEER")$p))
check("zero-share Fisher test works for filled groups", !is.na(test_zero_share(df, "K", "G2")$p))

# ---- 3. Two-group comparison -------------------------------------------------
x_ref <- c(10, 20, 30, 40, 50, 60); x_trt <- c(30, 40, 50, 60, 70, 80)
cmp <- compare_two_groups(x_ref, x_trt, boot_iter = 200L, seed = 1)
tt  <- t.test(x_trt, x_ref)
check("difference = M_trt - M_ref", near(cmp$diff, 20))
check("Welch CI equals stats::t.test", near(c(cmp$diff_lo, cmp$diff_hi), tt$conf.int))
check("Welch p equals stats::t.test", near(cmp$p_two, tt$p.value))
check("Cohen's d equals effectsize", near(cmp$d, effectsize::cohens_d(x_trt, x_ref, pooled_sd = TRUE)$Cohens_d))
check("status ok", cmp$status == "ok")
tiny <- compare_two_groups(c(5), c(1, 2, 3), boot_iter = 0L)
check("n = 1 group: no error, status reports 'nicht berechenbar', stats NA",
      grepl("nicht berechenbar", tiny$status) && is.na(tiny$p_two) && tiny$n_ref == 1L)
none <- compare_two_groups(numeric(0), c(1, 2, 3), boot_iter = 0L)
check("empty group: no error and NA", none$n_ref == 0L && is.na(none$diff) && is.na(none$d))
const <- compare_two_groups(c(0, 0, 0), c(0, 0, 0), boot_iter = 0L)
check("constant data: no error, p-value NA", is.na(const$p_two))

# ---- 4. Joint contrasts (shared control, Holm) -------------------------------
set.seed(11)
dj <- tibble::tibble(
  group = factor(rep(c("K", "G2", "G6"), each = 40), levels = c("K", "G2", "G6")),
  purchase_prob = c(rnorm(40, 25, 20), rnorm(40, 40, 20), rnorm(40, 30, 20))
)
pairs <- list(
  list(label = "G2 - K",  ref = "K",  trt = "G2", type = "konfirmatorisch"),
  list(label = "G6 - K",  ref = "K",  trt = "G6", type = "explorativ"),
  list(label = "G6 - G2", ref = "G2", trt = "G6", type = "explorativ")
)
pc <- pairwise_contrasts(dj, pairs)
check("three contrasts with Holm-adjusted p", nrow(pc) == 3L && near(pc$p_adj, p.adjust(pc$p_raw, "holm")))
check("contrast G6 - G2 uses direction trt minus ref",
      near(pc$diff[3], mean(dj$purchase_prob[dj$group == "G6"]) - mean(dj$purchase_prob[dj$group == "G2"])))
check("adjusted p >= raw p", all(pc$p_adj >= pc$p_raw - 1e-12))
pc_small <- pairwise_contrasts(filter(dj, group != "G6"), pairs)
check("missing group in contrast list yields NA, not an error",
      is.na(pc_small$p_raw[2]) && !is.na(pc_small$p_raw[1]) && grepl("nicht berechenbar", pc_small$status[2]))

# ---- 5. Real data: independent recount from the raw Unipark file ------------
real_path <- "input/FinaleDatenZurAuswertung.csv"
if (file.exists(real_path)) {
  raw <- read.csv2(real_path, check.names = FALSE, stringsAsFactors = FALSE, fileEncoding = "UTF-8")
  g <- as.character(raw$c_0002)
  oc_real <- list(`1` = scrub_unipark_missings(raw$v_99), `2` = scrub_unipark_missings(raw$v_100),
                  `3` = scrub_unipark_missings(raw$v_101))
  dv_real <- build_group_outcome(raw$c_0002, oc_real)
  check("real data: every person has exactly one valid assigned outcome (0..100)",
        all(!is.na(dv_real)) && all(dv_real >= 0 & dv_real <= 100))
  # Independent recount: assigned value taken by a plain base-R lookup
  indep <- ifelse(raw$c_0002 == 1, raw$v_99, ifelse(raw$c_0002 == 2, raw$v_100, raw$v_101))
  check("real data: helper equals independent base-R lookup", identical(as.numeric(dv_real), as.numeric(indep)))
  check("real data: non-assigned items are Unipark codes, never answers", all(raw$v_100[raw$c_0002 == 1] < 0) &&
        all(raw$v_101[raw$c_0002 == 2] < 0) && all(raw$v_99[raw$c_0002 == 3] < 0))
  check("real data: c_0006 is not a group variable (all filter code -66)", all(raw$c_0006 == -66))
  ok_rows <- raw$dispcode %in% c(31, 32) &
    raw$dupl1_Alter >= 18 & raw$dupl1_Alter <= 99 & raw$duration >= 45 & raw$duration <= 3600
  ok_rows[is.na(ok_rows)] <- FALSE
  dfr <- tibble::tibble(group = factor(g[ok_rows], levels = c("1", "2", "3")), purchase_prob = dv_real[ok_rows])
  zr  <- summarise_zero_outcomes(dfr)
  check("real data: zero counts equal base-R recount",
        identical(as.integer(zr$n_zero), as.integer(tapply(dfr$purchase_prob == 0, dfr$group, sum))))
  check("real data: remaining n = regular n - zeros",
        identical(zr$n_remaining, zr$n_regular - zr$n_zero))
  check("real data: remaining n equals size after exclude_zero_outcomes",
        identical(as.integer(zr$n_remaining), as.integer(table(exclude_zero_outcomes(dfr)$group))))
  cmpA <- compare_two_groups(dfr$purchase_prob[dfr$group == "1"], dfr$purchase_prob[dfr$group == "2"], boot_iter = 0L)
  cmpB <- compare_two_groups(dfr$purchase_prob[dfr$group == "1"], dfr$purchase_prob[dfr$group == "3"], boot_iter = 0L)
  check("real data: comparison A uses n(Kontrolle) and n(Gruppe 2)", cmpA$n_ref == zr$n_regular[1] && cmpA$n_trt == zr$n_regular[2])
  check("real data: comparison B shares the same control as A", cmpB$n_ref == cmpA$n_ref && cmpB$n_trt == zr$n_regular[3])
  dfz <- exclude_zero_outcomes(dfr)
  cmpAz <- compare_two_groups(dfz$purchase_prob[dfz$group == "1"], dfz$purchase_prob[dfz$group == "2"], boot_iter = 0L)
  check("real data: sensitivity n of A equals remaining counts", cmpAz$n_ref == zr$n_remaining[1] && cmpAz$n_trt == zr$n_remaining[2])
} else {
  cat("[SKIP] real-data checks (input/FinaleDatenZurAuswertung.csv not found)\n")
}

# ---- 6. Extended analyses -----------------------------------------------------
gf <- factor(c("Weiblich", "Männlich", "Divers", "Keine Angabe", NA))
cg <- collapse_gender(gf)
check("collapse_gender merges sparse categories and keeps NA",
      identical(as.character(cg), c("Weiblich", "Männlich", "Divers / keine Angabe", "Divers / keine Angabe", NA)))
set.seed(5)
dm <- tibble::tibble(
  group = factor(rep(c("K", "G2", "G6"), each = 50), levels = c("K", "G2", "G6")),
  age = rnorm(150, 30, 6), edu = sample(1:6, 150, TRUE)
)
dm$purchase_prob <- 20 + 10 * (dm$group == "G2") + 0.5 * dm$age + 1.5 * dm$edu + rnorm(150, 0, 10)
mm <- lm(purchase_prob ~ group + age + edu, data = dm)
adj <- adjusted_means(mm, pairs)
pairs_k <- list(list(label = "G2 - K", ref = "K", trt = "G2", type = "x"),
                list(label = "G6 - K", ref = "K", trt = "G6", type = "x"),
                list(label = "G6 - G2", ref = "G2", trt = "G6", type = "x"))
adj <- adjusted_means(mm, pairs_k)
check("adjusted contrast vs. reference equals regression coefficient (no interaction)",
      near(adj$contrasts$diff[1:2], unname(coef(mm)[c("groupG2", "groupG6")])))
check("adjusted contrast SE equals lm SE", near(adj$contrasts$se[1], summary(mm)$coefficients["groupG2", "Std. Error"]))
check("adjusted means differ by the contrast", near(adj$means$adj_mean[2] - adj$means$adj_mean[1], adj$contrasts$diff[1]))
adj3 <- adj$contrasts$diff[3]
check("G6 - G2 adjusted contrast = coef difference", near(adj3, unname(coef(mm)["groupG6"] - coef(mm)["groupG2"])))
adj_hc <- adjusted_means(mm, pairs_k, vcov_mat = sandwich::vcovHC(mm, "HC3"))
check("robust SE differs from classical SE but estimate is identical",
      near(adj_hc$contrasts$diff, adj$contrasts$diff) && !near(adj_hc$contrasts$se, adj$contrasts$se, 1e-12))
pt <- perm_test_means(dm$purchase_prob[dm$group == "K"], dm$purchase_prob[dm$group == "G2"], B = 2000, seed = 1)
check("permutation test returns difference and p in (0, 1]", near(pt$diff, mean(dm$purchase_prob[dm$group == "G2"]) - mean(dm$purchase_prob[dm$group == "K"])) && pt$p > 0 && pt$p <= 1)
check("permutation test handles tiny groups", is.na(perm_test_means(1, c(1, 2))$p))
dm$pos <- as.integer(dm$purchase_prob > 40)
gl <- glm(pos ~ group + age, data = dm, family = binomial)
wc <- wald_group_contrasts(gl, pairs_k)
check("Wald contrast vs. reference equals glm coefficient", near(wc$est[1:2], unname(coef(gl)[c("groupG2", "groupG6")])))
check("Wald contrast G6 - G2 equals coefficient difference", near(wc$est[3], unname(coef(gl)["groupG6"] - coef(gl)["groupG2"])))

cat(sprintf("\n%d passed, %d failed\n", n_pass, n_fail))
if (n_fail > 0L) quit(status = 1L)
