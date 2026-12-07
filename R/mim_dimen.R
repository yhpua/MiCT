#' Assess Dimensionality of Multi-Item Measures
#'
#' `mim_dimen()` fits separate ordinal confirmatory factor analyses (CFAs) at
#' Time 1 and Time 2 (or one cross-sectional CFA). The input must contain PROM
#' items only; exclude anchors, total scores, and other covariates beforehand.
#' The default is a one-factor model at each occasion. Optional user-defined
#' specific factors generate orthogonal bifactor models. No factor is added
#' automatically on the basis of modification indices. The generated syntax
#' explicitly constrains all general and specific factors to be orthogonal.
#'
#' The function returns model fit and modification indices, and calculates
#' explained common variance (ECV), omega hierarchical (OmegaH), and percentage
#' of uncontaminated correlations (PUC) for admissible bifactor solutions using
#' `BifactorIndicesCalculator`. The `BifactorIndicesCalculator` package must
#' be installed to calculate bifactor indices; it is not required for
#' one-factor CFA. Omega total is available in the complete calculator output
#' but is not included in the summary table.
#'
#' ECV is the general factor's share of common variance; OmegaH is its share
#' of total-score variance on the metric defined by the calculator; PUC is the
#' proportion of item pairs that do not share a specific factor. For ordinal
#' indicators, the interpretation of OmegaH depends on the scoring metric.
#' These indices are descriptive and do not establish dimensionality by fixed
#' cutoffs. MI > 3.84 and absolute SEPC.all > 0.20 are screening heuristics,
#' not rules for modifying the model.
#'
#' @param data Data frame containing only PROM item responses, in T1-then-T2
#'   order when `pair_by = "position"`. Ordinal items must be numeric or ordered
#'   factors, with at least two observed categories at each occasion.
#' @param xsec Logical. `FALSE` (default) fits separate T1 and T2 models;
#'   `TRUE` fits one cross-sectional model.
#' @param pair_by Character. For longitudinal data, `"position"` pairs the first
#'   and second halves of columns; `"suffix"` pairs items by regex suffix.
#' @param t1_suffix Regex suffix for Time 1 items when `pair_by = "suffix"`.
#'   Use `""` for unsuffixed Time 1 item names.
#' @param t2_suffix Regex suffix for Time 2 items when `pair_by = "suffix"`.
#' @param specific_factors `NULL` for one-factor CFA. For longitudinal data,
#'   a named list with optional `T1` and `T2` elements, each a named list of
#'   specific factors and their item-name vectors. For cross-sectional data,
#'   supply a named list of specific factors directly, or wrap it in `T1`.
#'   Each factor must contain at least two distinct items; two-item specific
#'   factors have their two loadings constrained equal for identification;
#'   a warning is issued because equality is a modeling assumption.
#'   For example, factor `S1` generates the shared loading label `s1`.
#'   An item may belong to at most one specific factor.
#' @param print_model Logical. Include generated lavaan syntax in the automatic
#'   output (default `TRUE`).
#' @param verbose Logical. Automatically display model syntax (if requested),
#'   model fit, seven largest modification indices, and valid bifactor indices.
#'   All components are retained in the returned object regardless of display.
#'   With `verbose = TRUE`, the result is returned invisibly to avoid duplicate
#'   console output; assigning the result still retains the complete object.
#'   Time 1 (`T1`) is the first measurement occasion (usually baseline);
#'   Time 2 (`T2`) is the second occasion (usually follow-up).
#'
#' @return An object of class `mim_dimen`. `$fit_summary` has columns
#'   `CFI`, `TLI`, `RMSEA`, `SRMR` (rounded to three decimals).
#'   `$bifactor_summary` has columns `ECV`, `OmegaH`, and `PUC`; indices
#'   are `NA` if no bifactor model is fitted or the fitted model is invalid.
#'   In longitudinal analyses rows are named `T1` and `T2`. `$T1` and `$T2`
#'   (or `$cross_sectional`) contain the lavaan `fit`, generated `model`,
#'   `fit_indices`, full `modification_indices`, `param`,
#'   `bifactor_indices` (full calculator output or `NULL`), `status`, and
#'   `mi_diagnostic` explaining unavailable modification indices.
#'   `$mod_summary` contains the seven largest modification indices (one table per
#'   occasion in longitudinal analyses). `$item_pairs` records item matching.
#'   No automatic missing-data deletion occurs; lavaan's default ordinal-data missingness
#'   handling applies.
#'
#' @examples
#' \dontrun{
#' set.seed(123)
#' sim <- simdat(N = 300)
#' items <- c(sim$item_names$t1_items, sim$item_names$t2_items)
#' out <- mim_dimen(sim$datw[, items], pair_by = "suffix",
#'                  t1_suffix = "\\.t1", t2_suffix = "\\.t2",
#'                  print_model = FALSE)
#' out$fit_summary
#'
#' # Illustrative specific factor at T1 only (not evidence of local dependence).
#' out_bf <- mim_dimen(sim$datw[, items], pair_by = "suffix",
#'   t1_suffix = "\\.t1", t2_suffix = "\\.t2",
#'   specific_factors = list(T1 = list(S1 = sim$item_names$t1_items[1:3])),
#'   print_model = FALSE)
#' out_bf$bifactor_summary
#' x <- mim_dimen(sim$datw[, sim$item_names$t1_items], xsec = TRUE,
#'   specific_factors = list(T1 = list(S1 = sim$item_names$t1_items[1:3])),
#'   print_model = FALSE)
#' x$bifactor_summary
#' }
#' @export
mim_dimen <- function(
    data,                         # PROM item data only
    xsec = FALSE,                 # One occasion instead of two
    pair_by = c("position", "suffix"), # Longitudinal item pairing
    t1_suffix = NULL,             # Regex suffix for first occasion
    t2_suffix = NULL,             # Regex suffix for second occasion
    specific_factors = NULL,      # User-specified specific-factor groups
    print_model = TRUE,           # Display model syntax
    verbose = TRUE                # Display progress and warnings
) {
  # PURPOSE: Assess PROM dimensionality using separate ordinal CFAs.
  # BEHAVIOR: Specific factors are user-directed and mutually orthogonal.
  #           Doublet loadings are constrained equal for identification.
  #           Inadmissible fits do not yield interpretable bifactor indices.
  # OUTPUT: Summaries plus original fitted lavaan and calculator objects.

  # Validate arguments before any fitting.
  if (!requireNamespace("lavaan", quietly = TRUE)) {
    stop("Package 'lavaan' is required. Please install it.", call. = FALSE)
  }
  if (!is.data.frame(data) || nrow(data) < 2L || ncol(data) < 3L) {
    stop("`data` must be a data frame with at least three item columns and two rows.", call. = FALSE)
  }
  if (anyNA(names(data)) || anyDuplicated(names(data)) ||
      any(!nzchar(names(data)))) {
    stop("`data` must have unique, non-empty column names.", call. = FALSE)
  }
  for (arg in c("xsec", "print_model", "verbose")) {
    value <- get(arg)
    if (!is.logical(value) || length(value) != 1L || is.na(value)) {
      stop("`", arg, "` must be TRUE or FALSE.", call. = FALSE)
    }
  }
  pair_by <- match.arg(pair_by)
  if (isTRUE(xsec) && (!is.null(t1_suffix) || !is.null(t2_suffix))) {
    stop("Suffix arguments are not applicable when `xsec = TRUE`.", call. = FALSE)
  }
  if (!isTRUE(xsec) && pair_by == "suffix") {
    if (!is.character(t1_suffix) || length(t1_suffix) != 1L ||
        is.na(t1_suffix) || !is.character(t2_suffix) ||
        length(t2_suffix) != 1L || is.na(t2_suffix) ||
        !nzchar(t2_suffix) || identical(t1_suffix, t2_suffix)) {
      stop("Supply distinct `t1_suffix` and `t2_suffix` regex strings; T2 cannot be empty.",
           call. = FALSE)
    }
  } else if (!is.null(t1_suffix) || !is.null(t2_suffix)) {
    stop("Suffix arguments are only applicable with `pair_by = 'suffix'`.", call. = FALSE)
  }
  valid_col <- vapply(data, function(z) is.numeric(z) || is.ordered(z), logical(1))
  if (any(!valid_col)) {
    stop("All PROM items must be numeric or ordered factors. Invalid: ",
         paste(names(data)[!valid_col], collapse = ", "), call. = FALSE)
  }
  if (any(vapply(data, function(z) length(unique(z[!is.na(z)])) < 2L, logical(1)))) {
    stop("Every PROM item must have at least two observed non-missing categories.",
         call. = FALSE)
  }

  # Resolve paired items without using anchor or score columns.
  nm <- names(data)
  item_pairs <- NULL
  if (xsec) {
    occasions <- list(cross_sectional = nm)
  } else if (pair_by == "position") {
    if (length(nm) %% 2L != 0L || length(nm) < 6L) {
      stop("Position pairing requires at least three items per occasion, with T1 then T2 columns.",
           call. = FALSE)
    }
    n <- length(nm) / 2L
    occasions <- list(T1 = nm[seq_len(n)], T2 = nm[n + seq_len(n)])
    item_pairs <- data.frame(T1 = occasions$T1, T2 = occasions$T2)
  } else {
    suffix_pattern <- function(z) {
      if (!nzchar(z)) return("")
      if (grepl("\\$$", z)) z else paste0(z, "$")
    }
    p1 <- suffix_pattern(t1_suffix)
    p2 <- suffix_pattern(t2_suffix)
    m2 <- grepl(p2, nm)
    m1 <- if (!nzchar(p1)) !m2 else grepl(p1, nm)
    if (any(m1 & m2) || any(!m1 & !m2)) {
      stop("Suffixes must partition all item columns unambiguously; exclude non-item columns.",
           call. = FALSE)
    }
    a <- nm[m1]
    b <- nm[m2]
    if (length(a) < 3L || length(a) != length(b)) {
      stop("Suffix pairing requires at least three matched items at each occasion.",
           call. = FALSE)
    }
    key1 <- if (!nzchar(p1)) a else sub(p1, "", a)
    key2 <- sub(p2, "", b)
    if (anyDuplicated(key1) || anyDuplicated(key2) ||
        !setequal(key1, key2)) {
      stop("Suffixes do not produce unique, exactly matched item names.", call. = FALSE)
    }
    b <- b[match(key1, key2)]
    occasions <- list(T1 = a, T2 = b)
    item_pairs <- data.frame(T1 = a, T2 = b)
  }

  # Check user-defined specific-factor groups before constructing CFA syntax.
  if (is.null(specific_factors)) {
    groups <- stats::setNames(rep(list(NULL), length(occasions)), names(occasions))
  } else if (xsec) {
    # Accept direct named factors or the T1 wrapper used in longitudinal calls.
    if (is.list(specific_factors) && identical(names(specific_factors), 'T1') &&
        is.list(specific_factors$T1)) {
      specific_factors <- specific_factors$T1
    }
    groups <- list(cross_sectional = specific_factors)
  } else {
    if (!is.list(specific_factors) || is.null(names(specific_factors)) ||
        anyNA(names(specific_factors)) ||
        anyDuplicated(names(specific_factors)) ||
        any(!names(specific_factors) %in% c("T1", "T2"))) {
      stop("For longitudinal data, `specific_factors` must be a named list with T1/T2 entries.",
           call. = FALSE)
    }
    groups <- list(T1 = specific_factors$T1, T2 = specific_factors$T2)
  }
  for (occasion in names(occasions)) {
    g <- groups[[occasion]]
    if (is.null(g)) next
    if (!is.list(g) || !length(g) || is.null(names(g)) ||
        anyNA(names(g)) || any(!nzchar(names(g))) ||
        anyDuplicated(names(g)) || any(!grepl("^[A-Za-z][A-Za-z0-9_.]*$", names(g)))) {
      stop("Specific factors for ", occasion, " must be a named, nonempty list with valid lavaan factor names.",
           call. = FALSE)
    }
    if (anyDuplicated(tolower(names(g))) ||
        any(tolower(names(g)) %in% c("f1", "f2")) ||
        any(names(g) %in% c("F1", "F2")) ||
        any(names(g) %in% names(data)) ||
        any(tolower(names(g)) %in% names(data))) {
      stop("Specific-factor names must not be F1, F2, or observed item names.", call. = FALSE)
    }
    if (any(!vapply(g, is.character, logical(1))) ||
        any(vapply(g, function(z) length(z) < 2L || anyNA(z) || anyDuplicated(z) > 0L,
                   logical(1)))) {
      stop("Each specific factor must have at least two distinct item names.", call. = FALSE)
    }
    if (any(vapply(g, length, integer(1)) == 2L)) {
      for (factor in names(g)[vapply(g, length, integer(1)) == 2L]) {
        warning("Doublet '", factor,
                "': loadings constrained equal for identification.",
                call. = FALSE)
      }
    }
    members <- unlist(g, use.names = FALSE)
    if (anyDuplicated(members) || any(!members %in% occasions[[occasion]])) {
      stop("Specific-factor items must be unique, belong to their occasion, and not overlap across groups.",
           call. = FALSE)
    }
  }
  if (any(vapply(groups, function(g) !is.null(g), logical(1))) &&
      !requireNamespace("BifactorIndicesCalculator", quietly = TRUE)) {
    stop("Package 'BifactorIndicesCalculator' is needed for bifactor indices. Install it first.",
         call. = FALSE)
  }

  # Fit each occasion independently, retaining original model objects.
  results <- list()
  fit_rows <- list()
  bifactor_rows <- list()
  for (occasion in names(occasions)) {
    items <- occasions[[occasion]]
    general <- if (occasion == "T2") "F2" else "F1"
    g <- groups[[occasion]]
    lines <- paste0(general, " =~ ", paste(items, collapse = " + "))
    if (!is.null(g)) {
      lines <- c(lines, vapply(names(g), function(z) {
        # A doublet contributes one additional inter-item covariance. Its
        # two freely estimated loadings are generally not separately identified.
        # Repeating a unique lavaan label constrains the loadings equal.
        terms <- g[[z]]
        if (length(terms) == 2L) {
          label <- tolower(z)
          terms <- paste0(label, "*", terms)
        }
        paste0(z, " =~ ", paste(terms, collapse = " + "))
      }, character(1)))
    }
    if (!is.null(g)) {
      # Make orthogonality explicit in the generated, inspectable syntax.
      factor_names <- c(general, names(g))
      if (length(factor_names) > 1L) {
        for (i in seq_len(length(factor_names) - 1L)) {
          for (j in seq.int(i + 1L, length(factor_names))) {
            lines <- c(lines, paste0(factor_names[i], " ~~ 0*", factor_names[j]))
          }
        }
      }
    }
    model <- paste(lines, collapse = "\n")
    fit <- tryCatch(
      lavaan::cfa(model = model, data = data[, items, drop = FALSE],
                  ordered = items, estimator = "WLSMV", std.lv = TRUE,
                  orthogonal = !is.null(g)),
      error = function(e) stop("CFA failed at ", occasion, ": ", conditionMessage(e),
                               call. = FALSE)
    )
    converged <- isTRUE(lavaan::lavInspect(fit, "converged"))
    admissible <- if (converged) isTRUE(suppressWarnings(
      lavaan::lavInspect(fit, "post.check"))) else FALSE
    pe <- tryCatch(lavaan::parameterEstimates(fit, standardized = TRUE),
                   error = function(e) NULL)
    pt <- lavaan::parTable(fit)
    free_ids <- pt$free > 0L
    se_ok <- any(free_ids) && "se" %in% names(pt) &&
      all(is.finite(pt$se[free_ids]))
    status <- if (!converged) "nonconverged" else if (!admissible) {
      "inadmissible"
    } else if (!se_ok) "se_unavailable" else "ok"
    if (status != "ok") {
      warning(occasion, ": model status is '", status,
              "'; bifactor indices will not be calculated.", call. = FALSE)
    }
    measures <- c("cfi.robust", "tli.robust", "rmsea.robust", "srmr")
    fm <- tryCatch(suppressWarnings(lavaan::fitMeasures(fit, measures)),
                   error = function(e) stats::setNames(rep(NA_real_, 4L), measures))
    fm <- stats::setNames(as.numeric(fm), names(fm))
    # Preserve why modification indices are unavailable; nonconvergence,
    # no eligible fixed parameters, and calculation failures are distinct.
    mi_error <- NULL
    mi <- NULL
    if (!converged) {
      mi_error <- "Model did not converge; modification indices cannot be calculated."
    } else {
      mi <- tryCatch(
        suppressWarnings(lavaan::modificationIndices(
          fit, standardized = TRUE, sort. = TRUE
        )),
        error = function(e) {
          mi_error <<- paste0("Modification indices could not be calculated: ",
                             conditionMessage(e))
          NULL
        }
      )
      if (!is.null(mi) && nrow(mi) == 0L) {
        mi_error <- "No eligible fixed parameters were found for modification indices."
      }
      if (is.null(mi) && is.null(mi_error)) {
        mi_error <- "Modification indices were not returned by lavaan."
      }
    }
    bi <- NULL
    row <- data.frame(ECV = NA_real_, OmegaH = NA_real_, PUC = NA_real_)
    if (!is.null(g) && status == "ok") {
      bi <- tryCatch(BifactorIndicesCalculator::bifactorIndices(fit),
                     error = function(e) {
                       warning(occasion, ": bifactor calculation failed: ",
                               conditionMessage(e), call. = FALSE)
                       NULL
                     })
      if (!is.null(bi)) {
        vals <- bi$ModelLevelIndices
        keys <- c(paste0("ECV.", general), paste0("OmegaH.", general), "PUC")
        if (!is.null(vals) && all(keys %in% names(vals)) &&
            all(is.finite(as.numeric(vals[keys]))) &&
            all(as.numeric(vals[keys]) >= -1e-8) &&
            all(as.numeric(vals[keys]) <= 1 + 1e-8)) {
          row$ECV <- unname(as.numeric(vals[keys[1L]]))
          row$OmegaH <- unname(as.numeric(vals[keys[2L]]))
          row$PUC <- unname(as.numeric(vals[keys[3L]]))
        } else {
          warning(occasion, ": expected general-factor indices were not returned.",
                  call. = FALSE)
        }
      }
    }
    if (!is.null(g) && anyNA(unlist(row, use.names = FALSE))) {
      warning(occasion, ": No valid bifactor models are found; ",
              "ECV, OmegaH, and PUC are NA.", call. = FALSE)
    }
    mi_display <- if (is.null(mi)) NULL else {
      cols <- intersect(c("lhs", "op", "rhs", "mi", "epc", "sepc.all"), names(mi))
      shown <- mi[, cols, drop = FALSE]
      for (col in intersect(c("mi", "epc", "sepc.all"), names(shown))) {
        shown[[col]] <- round(shown[[col]], 3)
      }
      utils::head(shown, 7L)
    }
    results[[occasion]] <- list(
      fit = fit, model = model, items = items, specific_factors = g,
      fit_indices = fm, modification_indices = mi,
      mod_summary = mi_display, mi_diagnostic = mi_error,
      param = pe, bifactor_indices = bi, status = status
    )
    fit_rows[[occasion]] <- data.frame(
      CFI = round(unname(fm["cfi.robust"]), 3),
      TLI = round(unname(fm["tli.robust"]), 3),
      RMSEA = round(unname(fm["rmsea.robust"]), 3),
      SRMR = round(unname(fm["srmr"]), 3)
    )
    row[c("ECV", "OmegaH", "PUC")] <- lapply(
      row[c("ECV", "OmegaH", "PUC")], round, digits = 3L)
    bifactor_rows[[occasion]] <- row
  }

  # Return both concise summaries and complete objects for further inspection.
  out <- c(list(
    xsec = xsec, pair_by = if (xsec) NULL else pair_by,
    item_pairs = item_pairs,
    fit_summary = do.call(rbind, fit_rows),
    bifactor_summary = do.call(rbind, bifactor_rows),
    mod_summary = if (xsec) {
      results[[1L]]$mod_summary
    } else {
      lapply(results, function(z) z$mod_summary)
    },
    print_model = print_model
  ), results)
  if (xsec) {
    rownames(out$fit_summary) <- NULL
    rownames(out$bifactor_summary) <- NULL
  }
  class(out) <- "mim_dimen"
  if (verbose) {
    # Print once inside the function; prevent a second automatic print when
    # the result is evaluated as a bare expression in the R console.
    print(out)
    return(invisible(out))
  }
  out
}

#' Print Dimensionality Assessment Summary
#'
#' Displays the model syntax, fit indices, modification indices, and (only
#' for valid bifactor models) ECV, omega hierarchical, and PUC. For
#' longitudinal analyses the first occasion is T1 and the second is T2.
#'
#' @param x An object returned by `mim_dimen()`.
#' @param ... Unused additional arguments.
#' @return `x`, invisibly.
#' @examples
#' \dontrun{
#' set.seed(123)
#' sim <- simdat(N = 200)
#' x <- mim_dimen(sim$datw[, sim$item_names$t1_items], xsec = TRUE,
#'                verbose = FALSE)
#' x
#' }
#' @export
print.mim_dimen <- function(
    x,                       # Dimensionality assessment object
    ...                      # Unused print arguments
) {
  # PURPOSE: Show the model and its key diagnostics in a predictable order.
  occasions <- if (isTRUE(x$xsec)) "cross_sectional" else c("T1", "T2")
  for (occasion in occasions) {
    result <- x[[occasion]]
    cat("\n--- ", if (isTRUE(x$xsec)) "Cross-sectional" else occasion,
        " ---\n", sep = "")
    if (isTRUE(x$print_model)) {
      cat("\n[1] Model syntax\n", result$model, "\n", sep = "")
    }
    cat("\n[2] Model fit indices\n")
    base::print(x$fit_summary[if (isTRUE(x$xsec)) 1L else occasion,
                              , drop = FALSE])
    cat("\n[3] Modification indices\n")
    mi <- result$mod_summary
    if (is.null(mi) || nrow(mi) == 0L) {
      cat(if (!is.null(result$mi_diagnostic)) result$mi_diagnostic else
            "No modification indices were returned; inspect the fitted model.",
          "\n", sep = "")
    } else {
      base::print(mi, row.names = FALSE)
    }
    row <- x$bifactor_summary[if (isTRUE(x$xsec)) 1L else occasion,
                             , drop = FALSE]
    if (!is.null(result$specific_factors) &&
        all(is.finite(as.numeric(row[1L, c("ECV", "OmegaH", "PUC")])))) {
      cat("\n[4] Bifactor indices\n")
      base::print(row)
    }
  }
  invisible(x)
}