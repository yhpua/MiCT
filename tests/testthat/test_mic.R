test_that("simdat returns expected structure", {
  set.seed(123)
  sim <- simdat(N = 100, add_change = TRUE)

  expect_true(is.list(sim))
  expect_true("datw" %in% names(sim))
  expect_true("truth" %in% names(sim))
  expect_true("trat" %in% names(sim$datw))
  expect_true("score_t1" %in% names(sim$datw))
  expect_true("score_t2" %in% names(sim$datw))
  expect_true("change" %in% names(sim$datw))
})

test_that("mic_iapm returns MIC estimates", {
  set.seed(123)
  sim <- simdat(N = 200, add_change = TRUE)

  out <- mic_iapm(
    mypred = "change",
    anchor = "trat",
    mydata = sim$datw,
    anchor_reliability = sim$truth$observed_rel_trt,
    nboot = 0
  )

  expect_true(is.finite(out$mic_pm))
  expect_true(is.finite(out$mic_apm))
  expect_true(is.finite(out$mic_iapm))
})

test_that("mic_roc runs without bootstrap", {
  set.seed(123)
  sim <- simdat(N = 200)

  out <- mic_roc(
    data = sim$datw,
    x = "score_t1",
    y = "score_t2",
    tr = "trat",
    nboot = 0
  )

  expect_true(is.finite(out$mic_roc))
})

test_that("simdat explicit and legacy item suffixes preserve simulation values", {
  set.seed(123)
  new <- simdat(N = 100, add_change = TRUE)
  set.seed(123)
  old <- simdat(N = 100, add_change = TRUE,
                item_suffix = c("", ".1"))

  expect_identical(new$item_names$t1_items, paste0("item", 1:10, ".t1"))
  expect_identical(new$item_names$t2_items, paste0("item", 1:10, ".t2"))
  expect_identical(old$item_names$t1_items, paste0("item", 1:10))
  expect_identical(old$item_names$t2_items, paste0("item", 1:10, ".1"))
  expect_identical(unname(as.matrix(new$datw)),
                   unname(as.matrix(old$datw)))
  expect_identical(new$truth, old$truth)
  expect_error(simdat(N = 100, item_suffix = c(".t1", ".t1")),
               "distinct")
})

test_that("mim_dimen fits independent ordinal one-factor CFAs", {
  skip_if_not_installed("lavaan")
  set.seed(123)
  sim <- simdat(N = 300)
  items <- c(sim$item_names$t1_items, sim$item_names$t2_items)
  out <- mim_dimen(sim$datw[, items, drop = FALSE],
                   pair_by = "suffix",
                   t1_suffix = "\\.t1",
                   t2_suffix = "\\.t2",
                   verbose = FALSE)

  expect_s3_class(out, "mim_dimen")
  expect_identical(rownames(out$fit_summary), c("T1", "T2"))
  expect_named(out$fit_summary, c("CFI", "TLI", "RMSEA", "SRMR"))
  expect_true(all(is.na(out$bifactor_summary)))
  expect_identical(names(out$mod_summary), c("T1", "T2"))
  expect_lte(nrow(out$mod_summary$T1), 7L)
  expect_true(is.data.frame(out$T1$modification_indices))
})

test_that("mim_dimen cross-sectional analysis excludes anchor and scores", {
  skip_if_not_installed("lavaan")
  set.seed(123)
  sim <- simdat(N = 300)
  dat <- sim$datw[, sim$item_names$t1_items, drop = FALSE]
  out <- mim_dimen(dat, xsec = TRUE, verbose = FALSE)
  expect_s3_class(out, "mim_dimen")
  expect_equal(nrow(out$fit_summary), 1L)
  expect_true(all(is.na(out$bifactor_summary)))
})

test_that("sim_mic_lcfa example item selection follows simdat suffixes", {
  set.seed(123)
  sim <- simdat(N = 100, add_change = TRUE)
  dat <- sim$datw
  dat$sim_t1 <- rowSums(dat[, paste0("item", 1:8, ".t1"), drop = FALSE])
  dat$sim_t2 <- rowSums(dat[, paste0("item", 1:8, ".t2"), drop = FALSE])

  expect_length(dat$sim_t1, 100L)
  expect_length(dat$sim_t2, 100L)
  expect_true(all(is.finite(dat$sim_t1)))
  expect_true(all(is.finite(dat$sim_t2)))
})
