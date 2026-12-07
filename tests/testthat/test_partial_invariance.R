test_that("partial threshold syntax preserves unequal observed categories", {
  dat <- data.frame(
    item1.t1 = c(0, 1, 2, 3, 0, 1),
    item2.t1 = c(0, 1, 2, 3, 1, 2),
    item1.t2 = c(0, 1, 3, 0, 1, 3),
    item2.t2 = c(0, 1, 2, 3, 1, 2),
    trat = c(0, 1, 0, 1, 0, 1)
  )
  out <- lcfa_model(
    data = dat, trt = "trat", pair_by = "suffix",
    t1_suffix = "\\.t1", t2_suffix = "\\.t2",
    threshold_invariance = "partial", print_model = FALSE
  )
  expect_identical(out$threshold_invariance, "partial")
  expect_true(nrow(out$unconstrained_thresholds) > 0L)
  expect_match(out$model, "item1.t1 |", fixed = TRUE)
  expect_match(out$model, "item1.t2 |", fixed = TRUE)
  expect_match(out$model, "item2.t1 + item2.t2 |", fixed = TRUE)
  expect_error(lcfa_model(
    data = dat, trt = "trat", pair_by = "suffix",
    t1_suffix = "\\.t1", t2_suffix = "\\.t2",
    threshold_invariance = "full", print_model = FALSE
  ), "matching paired response categories")
})

test_that("full threshold syntax is available for matched categories", {
  dat <- data.frame(
    item1.t1 = c(0, 1, 2, 3, 0, 1),
    item2.t1 = c(0, 1, 2, 3, 1, 2),
    item1.t2 = c(0, 1, 2, 3, 1, 2),
    item2.t2 = c(0, 1, 2, 3, 0, 1),
    trat = c(0, 1, 0, 1, 0, 1)
  )
  out <- lcfa_model(dat, trt = "trat", threshold_invariance = "full",
                    print_model = FALSE)
  expect_identical(out$threshold_invariance, "full")
  expect_null(out$unconstrained_thresholds)
  expect_match(out$model, "item1.t1 + item1.t2 |", fixed = TRUE)
})
