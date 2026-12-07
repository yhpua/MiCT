#' Generate lavaan syntax for longitudinal CFA MIC estimation
#'
#' Construct longitudinal ordinal CFA syntax for paired PROM items and a
#' binary transition anchor. Partial threshold invariance retains original
#' response categories and equates only shared observed cumulative boundaries.
#' Identical paired categories are displayed using compact combined-item syntax.
#' Full threshold invariance requires matching categories at both occasions;
#' category equalization, when desired, is performed by `mic_lcfa()`.
#'
#' @param data Data frame containing paired numeric ordinal items and anchor.
#' @param trt Name of the binary transition rating variable.
#' @param pair_by Either `"position"` or `"suffix"` for item matching.
#' @param t1_suffix,t2_suffix Regular expressions for item suffix matching.
#' @param pair_map Optional pairing data frame with `t1_item` and `t2_item`.
#' @param factor_t1,factor_t2 Latent factor names.
#' @param loading_prefix Prefix for equal loading labels.
#' @param threshold_prefix Prefix for threshold labels.
#' @param trt_loading_t1,trt_loading_t2 Transition anchor loading labels.
#' @param trt_threshold_label Label for transition anchor threshold.
#' @param psb_label,mic_label Names of derived parameters.
#' @param correlated_errors Include same-item residual correlations over time.
#' @param threshold_invariance `"partial"` (default) or `"full"`. Logical
#'   `TRUE`/`FALSE` is also accepted for direct legacy calls to `lcfa_model()`;
#'   `FALSE` frees all item thresholds and `TRUE` imposes full invariance.
#' @param include_residual_variances_t2 Free follow-up item residual variances.
#' @param include_factor_structure Include latent variances and means.
#' @param include_comments Include descriptive lavaan section comments.
#' @param print_model Print generated syntax.
#' @return An `lcfa_model` object with `$model`, paired item names, category
#'   summaries, and `$unconstrained_thresholds` for partial invariance.
#' @examples
#' set.seed(123)
#' sim <- simdat(N = 500)
#' dat <- sim$datw[, c(sim$item_names$t1_items,
#'                    sim$item_names$t2_items, "trat")]
#' mod <- lcfa_model(dat, trt = "trat", pair_by = "suffix",
#'                   t1_suffix = "\\.t1", t2_suffix = "\\.t2", print_model = FALSE)
#' mod$model
#' @export
lcfa_model <- function(
    data,                                # Paired items and transition anchor
    trt,                                 # Transition rating column
    pair_by = c("position", "suffix"),  # Pairing convention
    t1_suffix = NULL,                    # Baseline suffix
    t2_suffix = NULL,                    # Follow-up suffix
    pair_map = NULL,                     # Optional explicit item pairing
    factor_t1 = "F1",                    # Baseline latent factor
    factor_t2 = "F2",                    # Follow-up latent factor
    loading_prefix = "a",                # Loading label prefix
    threshold_prefix = "b",              # Threshold label prefix
    trt_loading_t1 = "f1",               # Anchor T1 loading label
    trt_loading_t2 = "f2",               # Anchor T2 loading label
    trt_threshold_label = "thr.trt",     # Anchor threshold label
    psb_label = "psb",                   # Present-state bias label
    mic_label = "b_param",               # Latent MIC label
    correlated_errors = TRUE,            # Correlate repeated item errors
    threshold_invariance = c("partial", "full"), # Item threshold constraints
    include_residual_variances_t2 = TRUE, # Free follow-up residual variances
    include_factor_structure = TRUE,     # Include factor variances and means
    include_comments = TRUE,             # Label lavaan sections
    print_model = TRUE                   # Display generated syntax
) {
  # PURPOSE: Generate an identified longitudinal ordinal CFA model for MIC.
  # BEHAVIOR: Partial invariance preserves observed categories; full requires
  # matching categories. Logical FALSE retains the legacy unconstrained mode.
  # OUTPUT: Model syntax and, for partial invariance, unconstrained thresholds.
  # BEHAVIOR: Identical item pairs use compact combined-item syntax.

  pair_by <- match.arg(pair_by)
  if (is.logical(threshold_invariance) && length(threshold_invariance) == 1L &&
      !is.na(threshold_invariance)) {
    threshold_invariance <- if (threshold_invariance) "full" else "none"
  } else {
    threshold_invariance <- match.arg(threshold_invariance, c("partial", "full"))
  }
  if (!is.data.frame(data) || !is.character(trt) || length(trt) != 1L ||
      is.na(trt) || !trt %in% names(data)) {
    stop("Supply a data frame and a valid transition rating column `trt`.", call. = FALSE)
  }
  non_numeric <- names(data)[!vapply(data, is.numeric, logical(1))]
  if (length(non_numeric)) {
    stop("All LCFA variables must be numeric: ", paste(non_numeric, collapse = ", "), call. = FALSE)
  }

  suffix_pattern <- function(x) {
    if (is.null(x) || identical(x, "")) return(x)
    if (grepl("\\$$", x)) x else paste0(x, "$")
  }
  # Identify item pairs without altering their responses.
  if (!is.null(pair_map)) {
    if (!is.data.frame(pair_map) || !all(c("t1_item", "t2_item") %in% names(pair_map))) {
      stop("`pair_map` must contain `t1_item` and `t2_item`.", call. = FALSE)
    }
    pair_map_out <- pair_map
    t1_items <- pair_map$t1_item
    t2_items <- pair_map$t2_item
  } else if (pair_by == "position") {
    item_names <- setdiff(names(data), trt)
    if (length(item_names) %% 2L != 0L) stop("Item columns must be paired T1 then T2.", call. = FALSE)
    n <- length(item_names) / 2L
    t1_items <- item_names[seq_len(n)]
    t2_items <- item_names[n + seq_len(n)]
    pair_map_out <- data.frame(item_id = seq_len(n), base_name = t1_items,
                               t1_item = t1_items, t2_item = t2_items)
  } else {
    if (is.null(t1_suffix) || is.null(t2_suffix)) {
      stop("Supply `t1_suffix` and `t2_suffix` when pairing by suffix.", call. = FALSE)
    }
    t1_pat <- suffix_pattern(t1_suffix)
    t2_pat <- suffix_pattern(t2_suffix)
    nm <- setdiff(names(data), trt)
    if (identical(t1_pat, "")) {
      t2 <- nm[grepl(t2_pat, nm)]
      base2 <- sub(t2_pat, "", t2)
      t1 <- setdiff(nm, t2)
      base1 <- t1
    } else {
      t1 <- nm[grepl(t1_pat, nm)]
      t2 <- nm[grepl(t2_pat, nm)]
      base1 <- sub(t1_pat, "", t1)
      base2 <- sub(t2_pat, "", t2)
    }
    if (!length(t1) || !length(t2) || anyDuplicated(base1) ||
        anyDuplicated(base2) || !setequal(base1, base2)) {
      stop("Suffix matching must identify unique, complete T1/T2 item pairs.", call. = FALSE)
    }
    t1_items <- t1
    t2_items <- t2[match(base1, base2)]
    pair_map_out <- data.frame(item_id = seq_along(t1), base_name = base1,
                               t1_item = t1_items, t2_item = t2_items)
  }
  nitems <- length(t1_items)
  if (!nitems || length(t2_items) != nitems ||
      anyDuplicated(c(t1_items, t2_items)) ||
      !all(c(t1_items, t2_items) %in% names(data))) {
    stop("Invalid or missing paired item names.", call. = FALSE)
  }
  if (!"base_name" %in% names(pair_map_out)) pair_map_out$base_name <- t1_items
  section <- function(title) if (isTRUE(include_comments)) paste0("\n# ", title, "\n") else "\n"
  present <- function(x) sort(unique(x[!is.na(x)]))

  # Determine category counts separately for each occasion.
  n_thresholds <- integer(nitems)
  item_levels <- vector("list", nitems)
  level_summary <- vector("list", nitems)
  unequal <- character()
  names(item_levels) <- t1_items
  for (i in seq_len(nitems)) {
    lev1 <- present(data[[t1_items[i]]])
    lev2 <- present(data[[t2_items[i]]])
    if (length(lev1) < 2L || length(lev2) < 2L) {
      stop("Each item pair must have at least two observed categories: ", t1_items[i], call. = FALSE)
    }
    if (!identical(lev1, lev2)) unequal <- c(unequal, t1_items[i])
    lev_union <- sort(unique(c(lev1, lev2)))
    item_levels[[i]] <- lev_union
    n_thresholds[i] <- length(lev_union) - 1L
    level_summary[[i]] <- data.frame(
      item_pair = i, base_name = pair_map_out$base_name[i],
      t1_item = t1_items[i], t2_item = t2_items[i],
      n_levels_t1 = length(lev1), n_levels_t2 = length(lev2),
      n_levels_union = length(lev_union),
      levels_t1 = paste(lev1, collapse = ", "),
      levels_t2 = paste(lev2, collapse = ", "),
      levels_union = paste(lev_union, collapse = ", "),
      stringsAsFactors = FALSE)
  }
  if (length(unequal) > 0L && identical(threshold_invariance, "full")) {
    stop("Full threshold invariance requires matching paired response categories. ",
         "Use threshold_invariance = 'partial' to retain unequal categories, ",
         "or supply already equalized data for 'full'.", call. = FALSE)
  }
  if (length(unequal) > 0L && identical(threshold_invariance, "none")) {
    warning("Paired items have different observed categories; no threshold equality is imposed.", call. = FALSE)
  }
  level_summary <- do.call(rbind, level_summary)
  if (length(present(data[[trt]])) != 2L) {
    stop("Transition rating must have exactly two observed categories.", call. = FALSE)
  }

  loading_labels <- paste0(loading_prefix, seq_len(nitems))
  factor_block <- paste0(
    section("Factors"), factor_t1, " =~ ",
    paste(c(paste0(loading_labels, "*", t1_items), paste0(trt_loading_t1, "*", trt)), collapse = " + "), "\n",
    factor_t2, " =~ ",
    paste(c(paste0(loading_labels, "*", t2_items), paste0(trt_loading_t2, "*", trt)), collapse = " + "), "\n")
  error_block <- if (isTRUE(correlated_errors)) {
    paste0(section("Correlated errors over time"), paste0(t1_items, " ~~ ", t2_items, collapse = "\n"), "\n")
  } else ""

  # Generate thresholds directly, never by editing a rendered model string.
  partial <- NULL
  if (threshold_invariance == "partial") {
    partial <- make_partial_thresholds(data, t1_items, t2_items,
                                      threshold_prefix = threshold_prefix)
    item_thresholds <- partial$syntax
  } else {
    threshold_lines <- character(nitems)
    for (i in seq_len(nitems)) {
      if (threshold_invariance == "full") {
        terms <- paste0(threshold_prefix, i, "_", seq_len(n_thresholds[i]),
                        "*t", seq_len(n_thresholds[i]))
        threshold_lines[i] <- paste0(t1_items[i], " + ", t2_items[i], " | ",
                                     paste(terms, collapse = " + "))
      } else {
        terms1 <- paste0(threshold_prefix, i, "_t1_", seq_len(n_thresholds[i]),
                         "*t", seq_len(n_thresholds[i]))
        terms2 <- paste0(threshold_prefix, i, "_t2_", seq_len(n_thresholds[i]),
                         "*t", seq_len(n_thresholds[i]))
        threshold_lines[i] <- paste0(t1_items[i], " | ", paste(terms1, collapse = " + "),
                                     "\n", t2_items[i], " | ", paste(terms2, collapse = " + "))
      }
    }
    item_thresholds <- paste(threshold_lines, collapse = "\n")
  }
  threshold_block <- paste0(section("Thresholds"), item_thresholds, "\n",
                            trt, " | ", trt_threshold_label, "*t1\n")

  variance_block <- ""
  mean_block <- ""
  if (isTRUE(include_factor_structure)) {
    variance_lines <- c(paste0(factor_t1, " ~~ 1*", factor_t1),
                        paste0(factor_t2, " ~~ NA*", factor_t2),
                        paste0(factor_t1, " ~~ NA*", factor_t2))
    if (isTRUE(include_residual_variances_t2)) {
      variance_lines <- c(variance_lines, paste0(t2_items, " ~~ NA*", t2_items))
    }
    variance_block <- paste0(section("Variances/covariances"), paste(variance_lines, collapse = "\n"), "\n")
    mean_block <- paste0(section("Means/intercepts"), factor_t1, " ~ 0*1\n",
                         factor_t2, " ~ NA*1\n")
  }
  derived_block <- paste0(section("Derived parameters"), psb_label, " := (",
                          trt_loading_t1, "/", trt_loading_t2, ") + 1\n",
                          mic_label, " := ", trt_threshold_label, "/", trt_loading_t2, "\n")
  out <- list(model = paste0(factor_block, error_block, threshold_block,
                             variance_block, mean_block, derived_block),
              t1_items = t1_items, t2_items = t2_items, trt = trt,
              pair_map = pair_map_out, item_levels = item_levels,
              n_thresholds = n_thresholds, level_summary = level_summary,
              unconstrained_thresholds = if (is.null(partial)) NULL else partial$unconstrained_thresholds,
              threshold_mapping = if (is.null(partial)) NULL else partial$mapping,
              threshold_invariance = threshold_invariance)
  class(out) <- "lcfa_model"
  if (isTRUE(print_model)) print(out)
  invisible(out)
}

#' Print a longitudinal CFA model
#' @param x A fitted `lcfa_model` specification object.
#' @param ... Unused.
#' @return Invisibly returns `x`.
#' @export
print.lcfa_model <- function(x, ...) {
  # PURPOSE: Display the generated longitudinal lavaan model syntax.
  cat("\n================ LCFA LAVAAN MODEL =================\n\n")
  cat(x$model)
  cat("\n====================================================\n")
  invisible(x)
}