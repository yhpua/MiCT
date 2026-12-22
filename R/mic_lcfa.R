#' Estimate Present-State Bias and Anchor-Based MIC Using Longitudinal Confirmatory Factor Analysis
#'
#' `mic_lcfa()` estimates present-state bias and anchor-based minimal important
#' change (MIC) using a longitudinal confirmatory factor analysis (LCFA) model.
#'
#' The input data should contain paired Time 1 and Time 2 PROM items plus one
#' transition rating variable. Item pairs may be identified by column position
#' or by suffixes. By default, paired item categories are equalized using `equalize_levels()`.
#' With `auto_equalize = FALSE`, original response categories are retained,
#' shared cumulative thresholds are constrained, and unmatched thresholds are free.
#'
#' The LCFA model estimates the MIC on the latent-change scale. This latent MIC
#' is then mapped onto the observed PROM summed-score metric using an expected
#' score function.
#'
#' @details
#' The default equalizes paired categories. With `auto_equalize = FALSE`,
#' unmatched thresholds are left unconstrained; this does not imply measurement
#' non-invariance.
#'
#' The LCFA model uses both Time 1 and Time 2 item responses, together with the
#' transition rating, to estimate the latent MIC and present-state bias. The
#' latent MIC is then mapped onto the observed PROM summed-score metric.
#'
#' \enumerate{
#'   \item at the baseline latent trait distribution, `theta ~ N(0, 1)`;
#'   \item at the shifted latent trait distribution,
#'   `theta ~ N(MIC.theta, 1)`.
#' }
#'
#' Two expected-score mappings are available through `score_method`:
#'
#' \itemize{
#'   \item `"irt"` uses an IRT-based expected test score method via
#'   `mirt::expected.test()`. This follows the published implementation of
#'   Terluin et al. (2024).
#'   \item `"cfa"` uses a closed-form CFA probit expected-score method based on
#'   lavaan-estimated item loadings and thresholds. For each item, the method
#'   computes marginal category probabilities under `theta ~ N(mu, 1)`, first
#'   with `mu = 0` and then with `mu = MIC.theta`. These probabilities are used
#'   to obtain expected item scores, which are summed across items to obtain the
#'   expected PROM score.
#'   \item `"both"` computes expected scores using both irt and cfa methods
#' }
#'
#' Under the CFA probit method, the closed-form marginal cumulative probability
#' for item threshold `tau_k` is based on the latent response model
#' `Y* = lambda * theta + error`. If `theta ~ N(mu, 1)` and
#' `error ~ N(0, 1)`, then `Y* ~ N(lambda * mu, lambda^2 + 1)`. Therefore,
#' marginal category probabilities can be computed without simulating theta
#' values or fitting an additional IRT model.
#'
#'
#' @references
#' Terluin B, Trigg A, Fromy P, Schuller W, Terwee CB, Bjorner JB.
#' Estimating anchor-based minimal important change using longitudinal
#' confirmatory factor analysis. Qual Life Res. 2024;33:963-973.
#' doi:10.1007/s11136-023-03577-w
#'
#' Terluin B, Fromy P, Trigg A, Terwee CB, Bjorner JB.
#' Effect of present state bias on minimal important change estimates:
#' a simulation study. Quality of Life Research. 2024.
#' doi:10.1007/s11136-024-03763-4
#'
#' Terluin B, Griffiths P, Trigg A, Terwee CB, Bjorner JB.
#' Present state bias in transition ratings was accurately estimated in
#' simulated and real data. J Clin Epidemiol. 2022;143:128-136.
#' doi:10.1016/j.jclinepi.2021.12.024
#'
#' @param mydat Data frame containing paired Time 1 and Time 2 PROM items and
#'   one transition rating variable.
#' @param trt Character. Name of the transition rating variable. If `NULL`, the
#'   final column of `mydat` is used.
#' @param model Optional complete lavaan model syntax. If `NULL`, the model is
#'   generated directly by `lcfa_model()` using the selected category-handling
#'   strategy. When supplied, the model is used as-is
#'   before applying `replace_model` and `add_model`.
#' @param replace_model Optional named character vector of literal text
#'   substitutions, with original model fragments as names and replacements as
#'   values. Each original fragment must occur exactly once. No regular
#'   expressions are used. Applied after `model` selection, before `add_model`.
#' @param add_model Optional nonempty character scalar of lavaan syntax to
#'   append to the selected or modified model (e.g., residual covariances).
#' @param trt_cut Numeric. Cutpoint used to dichotomize the transition rating
#'   variable when it has more than two observed values. Values greater than or
#'   equal to `trt_cut` are coded as 1, and lower values are coded as 0. If the
#'   transition rating is already binary, the larger value is coded as 1 and
#'   `trt_cut` is ignored.
#' @param auto_equalize Logical. `TRUE` (default) equalizes paired response
#'   categories using `equalize_levels()`. `FALSE` preserves original categories,
#'   constrains shared cumulative thresholds, and leaves unmatched thresholds
#'   unconstrained. Unmatched thresholds do not imply measurement non-invariance.
#' @param pair_by Character. Pairing method passed to `equalize_levels()` and
#'   `lcfa_model()`. `"position"` assumes Time 1 items followed by Time 2
#'   items. `"suffix"` detects pairs using `t1_suffix` and `t2_suffix`.
#' @param t1_suffix Regex suffix identifying Time 1 items when
#'   `pair_by = "suffix"`.
#' @param t2_suffix Regex suffix identifying Time 2 items when
#'   `pair_by = "suffix"`.
#' @param min_resp Integer. Minimum cell count for category collapsing when
#'   `auto_equalize = TRUE`; ignored when `FALSE`.
#' @param B Integer. Number of bootstrap samples. Bootstrap confidence
#'   intervals are computed only if `B >= 100`.
#' @param report_every Integer. Progress message interval during bootstrapping.
#' @param N_ets Integer. Number of simulated theta values used for the IRT
#'   expected test score calculation. This argument is not used by the
#'   closed-form CFA method.
#' @param score_method Character. Method used to map the latent MIC to the
#'   observed PROM score metric. Options are `"irt"`, `"cfa"`, and `"both"`.
#'   `"irt"` uses `mirt::expected.test()`, `"cfa"` uses the closed-form
#'   CFA/probit expected-score method, and `"both"` returns both mappings.
#' @param return_prepared Logical. If `TRUE`, returns prepared data, generated
#'   model, fitted LCFA object, bootstrap details, and a table of unconstrained
#'   item thresholds when `auto_equalize = FALSE`. The table describes the
#'   generated model, not arbitrary edits made using `model` or `replace_model`.
#' @param print_model Logical. If `TRUE`, displays the model syntax during fitting.
#'   The four-section summary includes model syntax when `verbose = TRUE`.
#'   Defaults to `FALSE` to avoid displaying the syntax twice.
#' @param verbose Logical. If `TRUE` (default), displays the four-section
#'   summary during fitting, including when the result is assigned. If `FALSE`,
#'   suppresses the automatic summary (other package warnings may still appear).
#'
#' @return A `mic_lcfa` object with elements including:
#' \itemize{
#'   \item `psb`: estimated present-state bias;
#'   \item `MIC.theta`: MIC on the latent-change scale;
#'   \item `MIC.ets`: MIC on the observed PROM summed-score metric;
#'   \item `MIC.ets.irt`: IRT-based expected-score MIC, if requested;
#'   \item `MIC.ets.cfa`: CFA-based expected-score MIC, if requested;
#'   \item `MIC_CI`: bootstrap confidence interval, if requested;
#'   \item `nboot`: number of successful bootstrap estimates;
#'   \item `fit_summary`: scaled CFI, TLI, RMSEA and SRMR;
#'   \item `mod_summary`: seven largest modification indices;
#'   \item `modification_indices`: complete modification-index table.
#'   \item `mod_diagnostic`: explanation if modification indices are unavailable.
#' }
#'
#' If `return_prepared = TRUE`, the returned object also contains the prepared
#' data, generated lavaan model, fitted LCFA object, and bootstrap values.
#' With `verbose = TRUE`, the four-section summary is displayed automatically
#' even when the return value is assigned. The result is returned invisibly to
#' prevent duplicate printing. Explicitly evaluating `out` prints it again.
#' Printing the result displays model syntax, fit indices, modification indices,
#' and MIC estimates (three decimal places). Modification indices suggest
#' possible changes but do not establish measurement non-invariance.
#'
#' @details
#' **Model customization.** By default, the standard LCFA model is generated.
#' `replace_model` makes exact, one-to-one literal substitutions in that syntax;
#' `add_model` appends additional syntax. When `model` is supplied, the same
#' modifications are applied to the supplied model instead. Replacement keys
#' must be unique, nonempty, and occur exactly once, otherwise an error is
#' raised. The resulting syntax is used for both the original fit and bootstrap
#' refits. Preserve the `psb` and `b_param` defined parameters (or supported
#' MIC aliases), and use the same item preparation when comparing models.
#' Changes to invariance constraints require checking model identification.
#'
#' @examples
#' \donttest{
#' set.seed(123)
#' sim <- simdat(N = 500, add_change = TRUE)
#' mydat <- sim$datw[, c(
#'   paste0("item", 1:10, ".t1"),
#'   paste0("item", 1:10, ".t2"),
#'   "trat"
#' )]
#'
#' out_both <- mic_lcfa(
#'   mydat = mydat,
#'   trt = "trat",
#'   trt_cut = 1,
#'   auto_equalize = FALSE,
#'   pair_by = "suffix",
#'   t1_suffix = "\\.t1",
#'   t2_suffix = "\\.t2",
#'   min_resp = 5,
#'   score_method = "both",
#'   B = 0,
#'   print_model = FALSE,
#'   verbose = FALSE
#' )
#'
#' out_both$MIC.ets
#' # Example: append a within-time residual covariance using actual item names.
#' # For a custom model, use the same pairing and preprocessing options.
#' out_ld <- mic_lcfa(
#'   mydat = mydat, trt = "trat", pair_by = "suffix",
#'   t1_suffix = "\\.t1", t2_suffix = "\\.t2",
#'   add_model = "item1.t1 ~~ item2.t1",
#'   score_method = "cfa", B = 0, print_model = FALSE, verbose = FALSE
#' )
#' out_ld
#' }
#'
#' @seealso [lcfa_model()], [equalize_levels()], [simdat()]
#'
#' @export
mic_lcfa <- function(
    mydat,                                   # Paired items and anchor
    trt = NULL,                              # Anchor column name
    model = NULL,                          # Optional complete lavaan syntax
    replace_model = NULL,                  # Named literal substitutions
    add_model = NULL,                      # Additional lavaan syntax
    trt_cut = 1,                             # Anchor dichotomization cutpoint
    auto_equalize = TRUE,                     # Equalize paired item categories
    pair_by = c("position", "suffix"),      # Item pairing convention
    t1_suffix = NULL,                        # Baseline item suffix
    t2_suffix = NULL,                        # Follow-up item suffix
    min_resp = 5L,                           # Full-mode collapse threshold
    B = 0L,                                 # Bootstrap resamples
    report_every = 100L,                     # Bootstrap reporting frequency
    N_ets = 5000L,                           # IRT Monte Carlo sample size
    score_method = c("irt", "cfa", "both"), # Expected-score mapping
    return_prepared = FALSE,                 # Return diagnostic objects
    print_model = FALSE,                     # Display syntax immediately during fitting
    verbose = TRUE                           # Progress output
) {
  # PURPOSE: Estimate anchor-based MIC and present-state bias using LCFA.
  # ARGUMENTS: auto_equalize controls category equalization.
  # BEHAVIOR: FALSE retains categories and frees unmatched thresholds.
  # Model replacements are applied before additional lavaan syntax.
  # OUTPUT: Optional fitted model and unconstrained-threshold diagnostics.

  if (!is.logical(auto_equalize) || length(auto_equalize) != 1L || is.na(auto_equalize)) {
    stop("`auto_equalize` must be TRUE or FALSE.", call. = FALSE)
  }
  pair_by <- match.arg(pair_by)
  score_method <- match.arg(score_method)

  if (!is.data.frame(mydat)) {
    stop("`mydat` must be a data frame.", call. = FALSE)
  }

  if (ncol(mydat) < 3L) {
    stop(
      "`mydat` must contain paired items and one transition rating variable.",
      call. = FALSE
    )
  }

  if (is.null(trt)) {
    trt <- names(mydat)[ncol(mydat)]
  }

  if (!is.character(trt) || length(trt) != 1L || is.na(trt)) {
    stop("`trt` must be a single character string.", call. = FALSE)
  }

  if (!trt %in% names(mydat)) {
    stop("Transition rating variable `", trt, "` not found.", call. = FALSE)
  }

  if (!is.numeric(mydat[[trt]])) {
    stop("Transition rating variable `", trt, "` must be numeric.", call. = FALSE)
  }

  B <- as.integer(B)
  report_every <- as.integer(report_every)
  N_ets <- as.integer(N_ets)

  if (is.na(B) || B < 0L) {
    stop("`B` must be a non-negative integer.", call. = FALSE)
  }

  if (is.na(report_every) || report_every < 1L) {
    stop("`report_every` must be a positive integer.", call. = FALSE)
  }

  if (is.na(N_ets) || N_ets < 1L) {
    stop("`N_ets` must be a positive integer.", call. = FALSE)
  }

  item_data_raw <- mydat[, setdiff(names(mydat), trt), drop = FALSE]
  trt_raw <- mydat[[trt]]

  non_numeric_items <- names(item_data_raw)[
    !vapply(item_data_raw, is.numeric, logical(1))
  ]

  if (length(non_numeric_items) > 0L) {
    stop(
      "All PROM item variables must be numeric. Non-numeric variables: ",
      paste(non_numeric_items, collapse = ", "),
      call. = FALSE
    )
  }

  eq <- NULL

  if (isTRUE(auto_equalize)) {

    eq <- equalize_levels(
      data = item_data_raw,
      pair_by = pair_by,
      t1_suffix = t1_suffix,
      t2_suffix = t2_suffix,
      min_resp = min_resp,
      verbose = verbose,
      print_tables = verbose
    )

    item_data <- eq$data
    pair_map <- eq$pair_map

  } else {

    item_data <- item_data_raw
    pair_map <- NULL
  }

  trt_vals <- sort(unique(trt_raw[!is.na(trt_raw)]))

  if (length(trt_vals) < 2L) {
    stop(
      "Transition rating variable must have at least two observed values.",
      call. = FALSE
    )
  }

  if (length(trt_vals) == 2L) {

    if (all(trt_vals %in% c(0, 1))) {
      trt_bin <- as.integer(trt_raw)
    } else {
      trt_bin <- ifelse(
        is.na(trt_raw),
        NA_integer_,
        as.integer(trt_raw == trt_vals[2L])
      )
    }

  } else {

    trt_bin <- ifelse(
      is.na(trt_raw),
      NA_integer_,
      as.integer(trt_raw >= trt_cut)
    )
  }

  if (length(unique(trt_bin[!is.na(trt_bin)])) != 2L) {
    stop(
      "Dichotomized transition rating variable must have exactly two observed categories.",
      call. = FALSE
    )
  }

  mydat_lcfa <- cbind(item_data, trt_bin)
  names(mydat_lcfa)[ncol(mydat_lcfa)] <- trt

  # Generate the complete LCFA syntax in the model generator itself.
  # A supplied custom model overrides generated syntax, but diagnostics still
  # reflect the selected threshold strategy in the prepared data.
  mod_obj <- lcfa_model(
    data = mydat_lcfa,
    trt = trt,
    pair_by = pair_by,
    t1_suffix = t1_suffix,
    t2_suffix = t2_suffix,
    pair_map = pair_map,
    auto_equalize = auto_equalize,
    print_model = FALSE
  )
  model_lcfa <- if (is.null(model)) mod_obj$model else model
  if (!is.null(model) && !auto_equalize) {
    warning("A custom `model` overrides the generated unmatched-threshold syntax; ",
            "verify its constraints before interpreting the MIC.", call. = FALSE)
  }

  # Apply exact substitutions to the selected model, then append extra syntax.
  # Avoid regular expressions so lavaan symbols such as * and . are literal.
  if (!is.null(replace_model)) {
    valid <- is.character(replace_model) && length(replace_model) > 0L &&
      !is.null(names(replace_model)) &&
      !anyNA(replace_model) && !anyNA(names(replace_model)) &&
      all(nzchar(names(replace_model))) &&
      !anyDuplicated(names(replace_model))
    if (!valid) {
      stop("`replace_model` must be a nonempty named character vector with unique, nonempty keys and non-missing values.",
           call. = FALSE)
    }
    for (old in names(replace_model)) {
      positions <- gregexpr(old, model_lcfa, fixed = TRUE)[[1L]]
      occurrences <- if (positions[1L] == -1L) 0L else length(positions)
      if (occurrences != 1L) {
        stop("`replace_model` text must occur exactly once (found ",
             occurrences, "): ", old, call. = FALSE)
      }
      model_lcfa <- sub(old, replace_model[[old]], model_lcfa, fixed = TRUE)
    }
  }

  if (!is.null(add_model)) {
    if (!is.character(add_model) || length(add_model) != 1L ||
        is.na(add_model) || !nzchar(trimws(add_model))) {
      stop("`add_model` must be NULL or a nonempty character scalar of lavaan syntax.",
           call. = FALSE)
    }
    model_lcfa <- paste(model_lcfa, add_model, sep = "\n")
  }

  # Validate the final model, including custom modifications.
  if (!is.character(model_lcfa) || length(model_lcfa) != 1L ||
      is.na(model_lcfa) || !nzchar(trimws(model_lcfa))) {
    stop("The final lavaan model must be a nonempty character scalar.", call. = FALSE)
  }
  if (grepl("f1\\s*==\\s*-\\s*f2", model_lcfa)) {
    stop("The final model contains `f1 == -f2`; remove this constraint.",
         call. = FALSE)
  }

  if (isTRUE(print_model) && !isTRUE(verbose)) {
    cat("\n================ LCFA LAVAAN MODEL ================\n\n")
    cat(model_lcfa)
    cat("\n====================================================\n")
  }

  t1_items <- mod_obj$t1_items

  fit_lcfa <- lavaan::cfa(
    model_lcfa,
    data = mydat_lcfa,
    std.lv = TRUE,
    ordered = TRUE,
    parameterization = "theta"
  )

  converged <- tryCatch(
    lavaan::lavInspect(fit_lcfa, "converged"),
    error = function(e) FALSE
  )

  if (!isTRUE(converged)) {
    stop("LCFA model did not converge.", call. = FALSE)
  }

  # Summarize scaled model fit and retain the complete modification indices.
  # Unavailable scaled measures remain NA rather than being silently substituted.
  fit_keys <- c("cfi.scaled", "tli.scaled", "rmsea.scaled", "srmr")
  fit_values <- tryCatch(
    suppressWarnings(lavaan::fitMeasures(fit_lcfa, fit_keys)),
    error = function(e) {
      warning("Model fit indices could not be calculated: ",
              conditionMessage(e), call. = FALSE)
      stats::setNames(rep(NA_real_, length(fit_keys)), fit_keys)
    }
  )
  fit_summary <- as.data.frame(as.list(stats::setNames(
    as.numeric(fit_values), c("CFI", "TLI", "RMSEA", "SRMR")
  )))

  mod_diagnostic <- NULL
  modification_indices <- tryCatch(
    suppressWarnings(lavaan::modificationIndices(
      fit_lcfa, standardized = TRUE, sort. = TRUE
    )),
    error = function(e) {
      mod_diagnostic <<- paste0("Modification indices could not be calculated: ",
                               conditionMessage(e))
      NULL
    }
  )
  if (!is.null(modification_indices) && nrow(modification_indices) == 0L) {
    mod_diagnostic <- "No eligible fixed parameters were found for modification indices."
  }
  if (is.null(modification_indices) && is.null(mod_diagnostic)) {
    mod_diagnostic <- "Modification indices were not returned by lavaan."
  }
  mod_summary <- NULL
  if (!is.null(modification_indices) && nrow(modification_indices) > 0L) {
    preview_cols <- intersect(
      c("lhs", "op", "rhs", "mi", "epc", "sepc.all"),
      names(modification_indices)
    )
    mod_summary <- utils::head(
      modification_indices[, preview_cols, drop = FALSE], 7L
    )
    for (nm in intersect(c("mi", "epc", "sepc.all"), names(mod_summary))) {
      mod_summary[[nm]] <- round(mod_summary[[nm]], 3L)
    }
    rownames(mod_summary) <- NULL
  }

  pe <- lavaan::parameterEstimates(fit_lcfa, rsquare = TRUE)

  psb_est <- get_labeled_est(pe, "psb")
  MIC.theta <- get_labeled_est(pe, c("b_param", "MIC.theta", "mic"))

  MIC.ets.irt <- NULL
  MIC.ets.cfa <- NULL

  if (score_method %in% c("irt", "both")) {
    MIC.ets.irt <- mic_ets_irt(
      data = mydat_lcfa[, t1_items, drop = FALSE],
      MIC.theta = MIC.theta,
      N_ets = N_ets
    )
  }

  if (score_method %in% c("cfa", "both")) {
    MIC.ets.cfa <- mic_ets_cfa_closed(
      fit = fit_lcfa,
      data = mydat_lcfa,
      t1_items = t1_items,
      MIC.theta = MIC.theta,
      factor_name = "F1"
    )
  }

  if (score_method == "irt") {
    MIC.ets <- MIC.ets.irt
  } else if (score_method == "cfa") {
    MIC.ets <- MIC.ets.cfa
  } else {
    MIC.ets <- c(
      irt = MIC.ets.irt,
      cfa = MIC.ets.cfa
    )
  }

  boot <- NULL
  boot_irt <- NULL
  boot_cfa <- NULL
  MIC_CI <- NULL
  MIC_CI_irt <- NULL
  MIC_CI_cfa <- NULL
  nboot <- 0L

  if (B >= 100L) {

    if (score_method %in% c("irt", "both")) {
      boot_irt <- rep(NA_real_, B)
    }

    if (score_method %in% c("cfa", "both")) {
      boot_cfa <- rep(NA_real_, B)
    }

    if (isTRUE(verbose)) {
      message("Starting bootstrap with B = ", B, ".")
    }

    for (i in seq_len(B)) {

      j <- sample.int(nrow(mydat_lcfa), nrow(mydat_lcfa), replace = TRUE)
      mydat_boot <- mydat_lcfa[j, , drop = FALSE]

      # The fixed lavaan syntax requires the original category structure.
      # Reject resamples missing a category in any item or in the anchor.
      if (!auto_equalize) {
        ordered_vars <- c(mod_obj$t1_items, mod_obj$t2_items, trt)
        preserved <- all(vapply(ordered_vars, function(nm) {
          identical(sort(unique(mydat_boot[[nm]][!is.na(mydat_boot[[nm]])])),
                    sort(unique(mydat_lcfa[[nm]][!is.na(mydat_lcfa[[nm]])])))
        }, logical(1)))
        if (!preserved) next
      }

      boot_val <- tryCatch({

        fit_boot <- lavaan::cfa(
          model_lcfa,
          data = mydat_boot,
          std.lv = TRUE,
          ordered = TRUE,
          parameterization = "theta"
        )

        converged_boot <- tryCatch(
          lavaan::lavInspect(fit_boot, "converged"),
          error = function(e) FALSE
        )

        if (!isTRUE(converged_boot)) {
          stop("Bootstrap LCFA model did not converge.", call. = FALSE)
        }

        pe_boot <- lavaan::parameterEstimates(fit_boot, rsquare = TRUE)

        MIC.theta_boot <- get_labeled_est(
          pe_boot,
          c("b_param", "MIC.theta", "mic")
        )

        out_boot <- list(
          irt = NA_real_,
          cfa = NA_real_
        )

        if (score_method %in% c("irt", "both")) {
          out_boot$irt <- mic_ets_irt(
            data = mydat_boot[, t1_items, drop = FALSE],
            MIC.theta = MIC.theta_boot,
            N_ets = N_ets
          )
        }

        if (score_method %in% c("cfa", "both")) {
          out_boot$cfa <- mic_ets_cfa_closed(
            fit = fit_boot,
            data = mydat_boot,
            t1_items = t1_items,
            MIC.theta = MIC.theta_boot,
            factor_name = "F1"
          )
        }

        out_boot

      }, error = function(e) NULL)

      if (!is.null(boot_val)) {

        ok <- TRUE

        if (score_method %in% c("irt", "both")) {
          ok <- ok && is.finite(boot_val$irt)
        }

        if (score_method %in% c("cfa", "both")) {
          ok <- ok && is.finite(boot_val$cfa)
        }

        if (isTRUE(ok)) {

          nboot <- nboot + 1L

          if (score_method %in% c("irt", "both")) {
            boot_irt[nboot] <- boot_val$irt
          }

          if (score_method %in% c("cfa", "both")) {
            boot_cfa[nboot] <- boot_val$cfa
          }
        }
      }

      if (nboot > 0L && nboot %% report_every == 0L) {
        message("Successfully estimated ", nboot, " bootstrap MICs.")
      }
    }

    if (nboot > 0L) {

      if (score_method %in% c("irt", "both")) {
        boot_irt <- boot_irt[seq_len(nboot)]

        MIC_CI_irt <- stats::quantile(
          boot_irt,
          probs = c(0.025, 0.975),
          na.rm = TRUE,
          names = TRUE
        )
      }

      if (score_method %in% c("cfa", "both")) {
        boot_cfa <- boot_cfa[seq_len(nboot)]

        MIC_CI_cfa <- stats::quantile(
          boot_cfa,
          probs = c(0.025, 0.975),
          na.rm = TRUE,
          names = TRUE
        )
      }

      if (score_method == "irt") {
        boot <- boot_irt
        MIC_CI <- MIC_CI_irt
      } else if (score_method == "cfa") {
        boot <- boot_cfa
        MIC_CI <- MIC_CI_cfa
      } else {
        boot <- data.frame(
          irt = boot_irt,
          cfa = boot_cfa
        )

        MIC_CI <- rbind(
          irt = MIC_CI_irt,
          cfa = MIC_CI_cfa
        )
      }

    } else {

      boot <- numeric(0L)
      warning("No successful bootstrap estimates were obtained.", call. = FALSE)
    }

  } else if (B > 0L && B < 100L) {

    message(
      "Bootstrap CI not computed because `B < 100`. ",
      "Set `B >= 100` to request bootstrapping."
    )
  }

  out <- list(
    psb = as.numeric(psb_est),
    MIC.theta = as.numeric(MIC.theta),
    MIC.ets = MIC.ets,
    MIC.ets.irt = MIC.ets.irt,
    MIC.ets.cfa = MIC.ets.cfa,
    score_method = score_method,
    auto_equalize = auto_equalize,
    model_lcfa = model_lcfa,
    fit_summary = fit_summary,
    mod_summary = mod_summary,
    modification_indices = modification_indices,
    mod_diagnostic = mod_diagnostic,
    MIC_CI = MIC_CI,
    MIC_CI_irt = MIC_CI_irt,
    MIC_CI_cfa = MIC_CI_cfa,
    nboot = nboot
  )

  if (isTRUE(return_prepared)) {
    out$prepared_data <- mydat_lcfa
    out$equalize_levels <- eq
    out$unconstrained_thresholds <- if (is.null(model) && is.null(replace_model) &&
                                     is.null(add_model)) mod_obj$unconstrained_thresholds else NULL
    out$lcfa_model <- mod_obj
    out$model_lcfa <- model_lcfa
    out$fit_lcfa <- fit_lcfa
    out$boot <- boot
    out$boot_irt <- boot_irt
    out$boot_cfa <- boot_cfa
  }

  # Display once during fitting, including when assigned to an object.
  # Invisible return prevents R from automatically printing it a second time.
  out <- structure(out, class = "mic_lcfa")
  if (isTRUE(verbose)) {
    base::print(out)
  }
  invisible(out)
}

#' Display Longitudinal CFA Diagnostics and MIC Estimates
#'
#' @param x A fitted `mic_lcfa` result.
#' @param digits Number of decimal places for numeric output (default 3).
#' @param ... Unused.
#' @return `x`, invisibly.
#' @keywords internal
#' @examples
#' \donttest{
#' set.seed(123)
#' sim <- simdat(N = 300)
#' dat <- sim$datw[, c(paste0("item", 1:10, ".t1"),
#'                    paste0("item", 1:10, ".t2"), "trat")]
#' out <- mic_lcfa(dat, trt = "trat", B = 0, score_method = "cfa",
#'                 print_model = FALSE, verbose = FALSE)
#' out
#' }
#' @export
print.mic_lcfa <- function(
    x,                # Fitted LCFA result
    digits = 3,       # Decimal places in console output
    ...               # Unused
) {
  # PURPOSE: Display the model, diagnostic indices, and MIC estimates.
  # BEHAVIOR: Show seven leading modification indices, retaining all in x.
  if (!is.numeric(digits) || length(digits) != 1L || is.na(digits) ||
      !is.finite(digits) || digits < 0 || digits != as.integer(digits)) {
    stop("`digits` must be a nonnegative integer.", call. = FALSE)
  }

  cat("[1] Model syntax\n")
  if (!is.null(x$model_lcfa)) {
    cat(x$model_lcfa, "\n", sep = "")
  } else {
    cat("Model syntax not stored in this object.\n")
  }

  cat("\n[2] Model fit indices\n")
  if (!is.null(x$fit_summary)) {
    fm <- x$fit_summary
    for (nm in names(fm)) fm[[nm]] <- round(fm[[nm]], digits)
    base::print(fm, row.names = FALSE)
  } else {
    cat("Model fit indices not stored in this object.\n")
  }

  cat("\n[3] Modification indices\n")
  if (!is.null(x$mod_summary) && nrow(x$mod_summary) > 0L) {
    mi <- x$mod_summary
    for (nm in intersect(c("mi", "epc", "sepc.all"), names(mi))) {
      mi[[nm]] <- round(mi[[nm]], digits)
    }
    base::print(mi, row.names = FALSE)
  } else {
    cat(if (is.null(x$mod_diagnostic))
      "Modification indices are not available for this object.\n"
      else paste0(x$mod_diagnostic, "\n"))
  }

  cat("\n[4] MIC estimation\n")
  fmt <- function(value) {
    if (is.null(value) || length(value) != 1L || is.na(value)) return("NA")
    formatC(as.numeric(value), format = "f", digits = digits)
  }
  cat("Present-state bias:", fmt(x$psb), "\n")
  cat("MIC theta:", fmt(x$MIC.theta), "\n")
  cat("Score method:", x$score_method, "\n")
  if (identical(x$score_method, "both")) {
    cat("MIC expected test score, IRT:", fmt(x$MIC.ets.irt), "\n")
    cat("MIC expected test score, CFA:", fmt(x$MIC.ets.cfa), "\n")
  } else {
    cat("MIC expected test score:", fmt(x$MIC.ets), "\n")
  }

  if (!is.null(x$MIC_CI)) {
    cat("Bootstrap 95% CI\n")
    if (is.matrix(x$MIC_CI)) {
      for (i in seq_len(nrow(x$MIC_CI))) {
        cat(rownames(x$MIC_CI)[i], ": ", fmt(x$MIC_CI[i, 1L]),
            " to ", fmt(x$MIC_CI[i, 2L]), "\n", sep = "")
      }
    } else {
      cat(fmt(x$MIC_CI[1L]), "to", fmt(x$MIC_CI[2L]), "\n")
    }
  }
  invisible(x)
}


#' Get a labelled parameter estimate
#'
#' @noRd
get_labeled_est <- function(pe, labels) {

  for (lab in labels) {
    val <- pe$est[pe$label == lab]

    if (length(val) == 1L && is.finite(val)) {
      return(as.numeric(val))
    }
  }

  stop(
    "Could not uniquely identify finite parameter labelled: ",
    paste(labels, collapse = " or "),
    call. = FALSE
  )
}


#' Derive item score levels from prepared item data
#'
#' @noRd
derive_item_levels_list <- function(data, items) {

  out <- vector("list", length(items))
  names(out) <- items

  for (item in items) {

    vals <- sort(unique(data[[item]][!is.na(data[[item]])]))

    if (length(vals) < 2L) {
      stop(
        "Item `", item, "` has fewer than two observed score values.",
        call. = FALSE
      )
    }

    out[[item]] <- vals
  }

  out
}


#' Extract first finite parameter estimate
#'
#' @noRd
first_finite_or_default <- function(x, default) {

  x <- x[is.finite(x)]

  if (length(x) >= 1L) {
    as.numeric(x[1L])
  } else {
    default
  }
}


#' Extract CFA item parameters for marginal expected score calculation
#'
#' @noRd
extract_cfa_item_parameters <- function(
    fit,
    items,
    factor_name = "F1",
    item_levels_list
) {

  pe <- lavaan::parameterEstimates(fit)

  factor_var <- pe$est[
    pe$lhs == factor_name &
      pe$op == "~~" &
      pe$rhs == factor_name
  ]

  factor_var <- first_finite_or_default(factor_var, default = 1)

  item_parameters <- vector("list", length(items))
  names(item_parameters) <- items

  for (item in items) {

    lambda <- pe$est[
      pe$lhs == factor_name &
        pe$op == "=~" &
        pe$rhs == item
    ]

    if (length(lambda) != 1L || !is.finite(lambda)) {
      stop(
        "Could not extract a unique finite loading for item `",
        item,
        "`.",
        call. = FALSE
      )
    }

    tau_tab <- pe[
      pe$lhs == item &
        pe$op == "|",
      ,
      drop = FALSE
    ]

    if (nrow(tau_tab) == 0L) {
      stop(
        "No thresholds found for item `",
        item,
        "`.",
        call. = FALSE
      )
    }

    tau_order <- suppressWarnings(
      as.integer(sub("^t", "", tau_tab$rhs))
    )

    if (all(is.na(tau_order))) {
      tau <- sort(tau_tab$est)
    } else {
      tau <- tau_tab$est[order(tau_order)]
    }

    resid_var <- pe$est[
      pe$lhs == item &
        pe$op == "~~" &
        pe$rhs == item
    ]

    resid_var <- first_finite_or_default(resid_var, default = 1)

    scores <- item_levels_list[[item]]

    if (is.null(scores)) {
      stop(
        "No score values supplied for item `",
        item,
        "`.",
        call. = FALSE
      )
    }

    if (length(scores) != length(tau) + 1L) {
      stop(
        "Number of score values for item `",
        item,
        "` does not equal number of thresholds + 1.",
        call. = FALSE
      )
    }

    item_parameters[[item]] <- list(
      item = item,
      lambda = as.numeric(lambda),
      tau = as.numeric(tau),
      scores = as.numeric(scores),
      factor_var = as.numeric(factor_var),
      resid_var = as.numeric(resid_var)
    )
  }

  item_parameters
}


#' IRT-based expected test score MIC
#'
#' @noRd
mic_ets_irt <- function(
    data,
    MIC.theta,
    N_ets = 5000L
) {

  mod_irt <- mirt::mirt(
    data,
    verbose = FALSE,
    itemtype = "graded"
  )

  theta1 <- as.matrix(stats::rnorm(N_ets, mean = 0, sd = 1))
  theta2 <- theta1 + MIC.theta

  ets1 <- mean(mirt::expected.test(mod_irt, theta1))
  ets2 <- mean(mirt::expected.test(mod_irt, theta2))

  as.numeric(ets2 - ets1)
}


#' Closed-form CFA expected item score
#'
#' @noRd
cfa_expected_item_score_marginal <- function(
    mu,
    item_pars
) {

  lambda <- item_pars$lambda
  tau <- item_pars$tau
  scores <- item_pars$scores
  factor_var <- item_pars$factor_var
  resid_var <- item_pars$resid_var

  denom <- sqrt((lambda^2 * factor_var) + resid_var)

  cum_probs <- stats::pnorm(
    (tau - lambda * mu) / denom
  )

  probs <- c(
    cum_probs[1L],
    diff(cum_probs),
    1 - cum_probs[length(cum_probs)]
  )

  probs[probs < 0 & probs > -1e-12] <- 0
  probs[probs > 1 & probs < 1 + 1e-12] <- 1
  probs <- probs / sum(probs)

  as.numeric(sum(scores * probs))
}


#' Closed-form CFA expected test score
#'
#' @noRd
cfa_expected_test_score_marginal <- function(
    mu,
    item_parameters
) {

  sum(vapply(
    item_parameters,
    function(item_pars) {
      cfa_expected_item_score_marginal(
        mu = mu,
        item_pars = item_pars
      )
    },
    numeric(1)
  ))
}


#' Closed-form CFA-based expected test score MIC
#'
#' @noRd
mic_ets_cfa_closed <- function(
    fit,
    data,
    t1_items,
    MIC.theta,
    factor_name = "F1"
) {

  item_levels_list <- derive_item_levels_list(
    data = data,
    items = t1_items
  )

  item_parameters <- extract_cfa_item_parameters(
    fit = fit,
    items = t1_items,
    factor_name = factor_name,
    item_levels_list = item_levels_list
  )

  ets_baseline <- cfa_expected_test_score_marginal(
    mu = 0,
    item_parameters = item_parameters
  )

  ets_shifted <- cfa_expected_test_score_marginal(
    mu = MIC.theta,
    item_parameters = item_parameters
  )

  as.numeric(ets_shifted - ets_baseline)
}


# Experimental helper for longitudinal ordinal CFA threshold syntax.
# Matches observed cumulative boundaries across paired occasions.
# This is a syntax-generation aid, not a validated identification strategy.
#' Generate longitudinal thresholds for unequal response categories
#'
#' Preserve observed response codes at each occasion and label corresponding
#' cumulative response boundaries equally. Return the lavaan threshold syntax
#' and a diagnostic table listing only unconstrained thresholds.
#'
#' @param dat Data frame of paired numeric ordinal items.
#' @param t1_items Character vector of baseline item column names.
#' @param t2_items Character vector of follow-up item column names in matching order.
#' @param threshold_prefix Prefix for lavaan threshold labels.
#' @return List with `syntax` (character scalar), `unconstrained_thresholds`
#'   (data frame), and `mapping` (full diagnostic data frame).
#' @noRd
#' @examples
#' x <- data.frame(item1 = c(0, 1, 3, 0), item1.1 = c(0, 1, 2, 3))
#' make_unmatched_thresholds(x, "item1", "item1.1")$unconstrained_thresholds
make_unmatched_thresholds <- function(
    dat,         # Paired item responses
    t1_items,    # T1 item names
    t2_items,    # T2 item names
    threshold_prefix = "b" # Prefix used for lavaan threshold labels
) {
  # PURPOSE: Generate shared-boundary constraints while leaving unmatched thresholds free.
  # BEHAVIOR: Share matching boundaries; combine identical item pairs.
  # OUTPUT: Syntax and mappings, including unconstrained thresholds.
  stopifnot(
    is.character(threshold_prefix), length(threshold_prefix) == 1L,
    !is.na(threshold_prefix), grepl("^[A-Za-z][A-Za-z0-9_.]*$", threshold_prefix),
    is.data.frame(dat),
    is.character(t1_items),
    is.character(t2_items),
    length(t1_items) == length(t2_items),
    length(t1_items) > 0L,
    !anyNA(c(t1_items, t2_items)),
    !anyDuplicated(c(t1_items, t2_items)),
    all(c(t1_items, t2_items) %in% names(dat))
  )

  lines <- character()
  mapping <- vector("list", length(t1_items))

  for (i in seq_along(t1_items)) {
    x1 <- t1_items[i]
    x2 <- t2_items[i]

    if (!is.numeric(dat[[x1]]) || !is.numeric(dat[[x2]])) {
      stop("Paired items must have numeric response codes: ", x1, " / ", x2,
           call. = FALSE)
    }

    lev1 <- sort(unique(dat[[x1]][!is.na(dat[[x1]])]))
    lev2 <- sort(unique(dat[[x2]][!is.na(dat[[x2]])]))
    if (length(lev1) < 2L || length(lev2) < 2L) {
      stop("Each item must have at least two observed categories: ", x1,
           " / ", x2, call. = FALSE)
    }

    b1 <- lev1[-1L]
    b2 <- lev2[-1L]
    common <- intersect(b1, b2)

    lab1 <- ifelse(b1 %in% common, paste0(threshold_prefix, i, "_", b1),
                   paste0(threshold_prefix, i, "_t1_", b1))
    lab2 <- ifelse(b2 %in% common, paste0(threshold_prefix, i, "_", b2),
                   paste0(threshold_prefix, i, "_t2_", b2))

    # Avoid invalid lavaan labels when numeric codes contain punctuation.
    if (!all(grepl("^[A-Za-z][A-Za-z0-9_.]*$", c(lab1, lab2)))) {
      stop("Response codes produce invalid lavaan labels; use integer category codes.",
           call. = FALSE)
    }

    terms1 <- paste0(lab1, "*t", seq_along(b1))
    terms2 <- paste0(lab2, "*t", seq_along(b2))
    # Use compact syntax when both occasions have identical thresholds.
    if (identical(lev1, lev2) && identical(lab1, lab2)) {
      lines <- c(lines, paste0(
        x1, " + ", x2, " | ", paste(terms1, collapse = " + ")
      ))
    } else {
      lines <- c(lines,
                 paste0(x1, " | ", paste(terms1, collapse = " + ")),
                 paste0(x2, " | ", paste(terms2, collapse = " + ")))
    }

    mapping[[i]] <- rbind(
      data.frame(item = i, time = "T1", variable = x1,
                 boundary = b1, threshold = paste0("t", seq_along(b1)),
                 label = lab1, constrained = b1 %in% common),
      data.frame(item = i, time = "T2", variable = x2,
                 boundary = b2, threshold = paste0("t", seq_along(b2)),
                 label = lab2, constrained = b2 %in% common)
    )
  }

  full_mapping <- do.call(rbind, mapping)
  list(
    syntax = paste(lines, collapse = "\n"),
    unconstrained_thresholds = full_mapping[!full_mapping$constrained, , drop = FALSE],
    mapping = full_mapping
  )
}