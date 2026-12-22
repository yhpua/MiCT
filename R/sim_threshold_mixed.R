#' Anchor-referenced interpretation thresholds for a continuous single-item measure
#'
#' @description
#' `sim_threshold_mixed()` estimates anchor-referenced interpretation
#' thresholds for a **continuous** single-item measure (SIM), at binary or
#' ordinal anchor-response transitions, using a one-factor mixed-indicator CFA.
#' The continuous SIM is not discretized. With `tr_cut = NULL`, the anchor is
#' modeled as ordinal and thresholds are estimated for all eligible cumulative
#' response boundaries. Supplying `tr_cut` dichotomizes the anchor at the
#' selected observed response level.
#'
#' When `group` is supplied, the function fits (1) a scalar/threshold-invariant
#' multigroup CFA to estimate common thresholds and (2) a configural multigroup
#' CFA to estimate group-specific thresholds and their differences. Common
#' thresholds use stratified percentile bootstrap confidence intervals;
#' configural estimates and differences use delta-method intervals.
#'
#' @details
#' For a continuous SIM \(S\), latent capacity \(\eta\), and an ordinal
#' anchor with underlying response \(A^*\), the measurement equations are
#' \(S = \nu_S + \lambda_S\eta + \epsilon_S\) and
#' \(A^* = \lambda_A\eta + \epsilon_A\).
#'
#' With the anchor intercept fixed to zero for identification, the latent
#' location corresponding to a 50% probability of endorsing at or above a
#' selected anchor boundary is \(\theta^* = \tau_A / \lambda_A\).
#' The corresponding expected SIM threshold is
#' \(\nu_S + \lambda_S\theta^*\).
#'
#' The threshold is an expected SIM value at the selected anchor transition.
#' It is not necessarily a diagnostic cutoff, classification-optimal cutoff,
#' minimum required SIM value, or the conditional probability of an anchor
#' response given an observed SIM value.
#'
#' With `group` supplied, the common model constrains loadings, ordinal
#' thresholds, and continuous-indicator intercepts across groups. The reference
#' group's latent mean and variance are fixed to zero and one, respectively;
#' other groups may have different latent means and variances. Equality
#' constraints apply to unstandardized parameters.
#'
#' The configural model allows group-specific measurement parameters and latent
#' scales. Its derived thresholds remain on the original SIM scale, allowing
#' group-specific thresholds to be compared even though latent factor locations
#' are not directly comparable across configural groups.
#'
#' Participants are resampled with replacement within groups for the common
#' threshold bootstrap, preserving group sample sizes. Each replicate refits
#' the common model. A finite threshold from a converged fit contributes to
#' the percentile interval; admissibility is separately recorded.
#'
#' The model assumes a linear conditional mean relationship between the
#' continuous SIM and latent factor, a one-factor measurement structure, and
#' local independence unless the model is explicitly modified. Ordinal
#' indicators use an underlying normal response and probit link (WLSMV by
#' default). Weak anchor loadings can produce unstable ratio-based thresholds.
#'
#' @param mydata Data frame containing the model variables.
#' @param var_formula Formula `anchor ~ sim + aux1 + aux2 + ...`. The first
#'   right-hand-side variable must be a continuous numeric SIM; remaining
#'   variables are auxiliary indicators. At least two right-hand-side
#'   indicators are required (three indicators total).
#' @param group Optional grouping-variable name. If `NULL`, a single-group
#'   CFA is fitted.
#' @param ordered Character vector naming ordinal auxiliary indicators.
#'   The anchor is always treated as ordinal and should not be included here.
#' @param tr_cut Optional observed anchor level. The default `NULL` retains
#'   the ordinal anchor and estimates all eligible cumulative thresholds.
#'   Supplying a level dichotomizes the anchor as `anchor >= tr_cut`.
#' @param min_cell_n Minimum number of complete-case participants with anchor
#'   response at or above a boundary (default 30). Boundaries below this
#'   minimum, and all higher boundaries, are excluded.
#' @param B Number of bootstrap attempts for common/single-group thresholds
#'   (default 1000). Set to zero for delta-method intervals.
#' @param conf_level Confidence level (default 0.95).
#' @param report_every Progress reporting interval. Use `NULL` for quiet
#'   bootstrap execution.
#' @param min_boot_success Minimum usable bootstrap estimates required for a
#'   percentile interval (default 100).
#' @param factor_name Name of the latent factor in generated lavaan syntax.
#' @param std.lv Must be `TRUE` in this implementation.
#' @param parameterization Ordinal residual parameterization (default
#'   `"theta"`).
#' @param estimator CFA estimator (default `"WLSMV"`).
#' @param reference_group Optional reference group for configural comparisons.
#' @param comparisons `"reference"`, `"all"`, or `"none"`; determines which
#'   configural group differences are returned.
#' @param verbose Logical; display generated model syntax when `TRUE`.
#' @param seed Optional nonnegative integer seed for bootstrap resampling.
#'
#' @return An object of class `sim_threshold_mixed`. Components include
#'   `threshold` (common thresholds and confidence intervals), `model_fit`,
#'   `group_thresholds`, `threshold_differences`, `bootstrap`,
#'   `fit_invariant`, `fit_config`, generated `syntax`, and
#'   `analysis_data`.
#'
#' @seealso [sim_threshold()], [sim_threshold_mixed_details()],
#'   [lavaan::cfa()]
#' @references
#' Terluin B, Pua YH, Fromy P, Trigg A, van der Zwaard B, Bjorner JB.
#' Estimating the minimal important change of single-item measures using the
#' adjusted predictive modeling method or the longitudinal confirmatory factor
#' analysis method. Quality of Life Research. 2026.
#' doi:10.1007/s11136-025-04134-3
#'
#' @examples
#' \dontrun{
#' out <- sim_threshold_mixed(
#'   mydata = example_data,
#'   var_formula = anchor_score ~ measure + auxiliary_score,
#'   group = "cohort",
#'   ordered = "auxiliary_score",
#'   B = 1000,
#'   seed = 2026
#' )
#' out$threshold
#' sim_threshold_mixed_details(out)
#' }
#' @export
sim_threshold_mixed <- function(
    mydata,
    var_formula,
    group = NULL,
    ordered = NULL,
    tr_cut = NULL,
    min_cell_n = 30L,
    B = 1000L,
    conf_level = 0.95,
    report_every = 50L,
    min_boot_success = 100L,
    factor_name = "F1",
    std.lv = TRUE,
    parameterization = "theta",
    estimator = "WLSMV",
    reference_group = NULL,
    comparisons = c("reference", "all", "none"),
    verbose = FALSE,
    seed = NULL
) {
  if (!requireNamespace("lavaan", quietly = TRUE)) {
    stop("Install 'lavaan' before using sim_threshold_mixed().", call. = FALSE)
  }

  comparisons <- match.arg(comparisons)
  if (!is.data.frame(mydata) || !inherits(var_formula, "formula") ||
      length(var_formula) != 3L) {
    stop("Supply a data frame and a two-sided formula.", call. = FALSE)
  }
  if (!identical(std.lv, TRUE)) {
    stop("std.lv must be TRUE.", call. = FALSE)
  }
  if (!is.numeric(conf_level) || length(conf_level) != 1L ||
      !is.finite(conf_level) || conf_level <= 0 || conf_level >= 1) {
    stop("conf_level must lie strictly between zero and one.", call. = FALSE)
  }
  is_count <- function(z, allow_zero = FALSE) {
    is.numeric(z) && length(z) == 1L && is.finite(z) &&
      z == floor(z) && z >= (if (allow_zero) 0 else 1)
  }
  if (!is_count(B, TRUE)) stop("B must be a nonnegative integer.", call. = FALSE)
  if (!is_count(min_cell_n)) stop("min_cell_n must be a positive integer.", call. = FALSE)
  if (!is_count(min_boot_success)) {
    stop("min_boot_success must be a positive integer.", call. = FALSE)
  }
  if (!is.null(report_every) && !is_count(report_every)) {
    stop("report_every must be NULL or a positive integer.", call. = FALSE)
  }
  B <- as.integer(B)
  min_cell_n <- as.integer(min_cell_n)

  if (!is.null(group) && (!is.character(group) || length(group) != 1L)) {
    stop("group must be NULL or one variable name.", call. = FALSE)
  }
  if (!is.null(seed) && (!is_count(seed, TRUE) || seed > .Machine$integer.max)) {
    stop("seed must be NULL or a nonnegative integer.", call. = FALSE)
  }
  if (!is.character(factor_name) || length(factor_name) != 1L ||
      is.na(factor_name) || !grepl("^[A-Za-z][A-Za-z0-9_.]*$", factor_name)) {
    stop("factor_name must be a valid lavaan identifier.", call. = FALSE)
  }

  anchor <- all.vars(var_formula[[2L]])
  rhs <- all.vars(var_formula[[3L]])
  if (length(anchor) != 1L || length(rhs) < 2L ||
      anyDuplicated(c(anchor, rhs))) {
    stop("Use anchor ~ continuous_sim + aux1 [+ aux2 ...] with distinct variables.",
         call. = FALSE)
  }
  sim <- rhs[1L]
  aux <- rhs[-1L]
  if (factor_name %in% c(anchor, rhs)) {
    stop("factor_name must differ from indicator names.", call. = FALSE)
  }
  if (!is.null(ordered) &&
      (!is.character(ordered) || length(setdiff(ordered, aux)) > 0L)) {
    stop("ordered must contain only auxiliary indicator names.", call. = FALSE)
  }

  vars <- unique(c(anchor, rhs, group))
  absent <- setdiff(vars, names(mydata))
  if (length(absent)) {
    stop("Variables absent from mydata: ", paste(absent, collapse = ", "),
         call. = FALSE)
  }
  if (!is.numeric(mydata[[sim]]) || is.factor(mydata[[sim]])) {
    stop("The focal SIM must be continuous and numeric.", call. = FALSE)
  }
  if (!is.numeric(mydata[[anchor]]) || is.factor(mydata[[anchor]])) {
    stop("The anchor must be numeric with ordered response codes.", call. = FALSE)
  }
  if (!is.null(tr_cut) &&
      (!is.numeric(tr_cut) || length(tr_cut) != 1L || !is.finite(tr_cut))) {
    stop("tr_cut must be NULL or one finite numeric anchor level.", call. = FALSE)
  }

  dat <- as.data.frame(mydata[, vars, drop = FALSE])
  for (nm in c(sim, anchor, aux)) {
    if (is.numeric(dat[[nm]])) dat[[nm]][!is.finite(dat[[nm]])] <- NA_real_
  }
  dat <- dat[stats::complete.cases(dat), , drop = FALSE]
  if (nrow(dat) < 10L) stop("Fewer than 10 complete cases.", call. = FALSE)
  if (stats::sd(dat[[sim]]) == 0) stop("The focal SIM has no variation.", call. = FALSE)

  anchor_vals <- sort(unique(dat[[anchor]]))
  if (length(anchor_vals) < 2L) {
    stop("The anchor has fewer than two observed categories.", call. = FALSE)
  }
  original_boundaries <- anchor_vals[-1L]
  if (!is.null(tr_cut) && !tr_cut %in% original_boundaries) {
    stop("tr_cut must equal an observed anchor level above the lowest: ",
         paste(original_boundaries, collapse = ", "), call. = FALSE)
  }

  ge_counts <- vapply(original_boundaries,
                      function(k) sum(dat[[anchor]] >= k), integer(1L))
  first_sparse <- which(ge_counts < min_cell_n)
  eligible <- if (length(first_sparse)) {
    if (first_sparse[1L] == 1L) numeric(0) else
      original_boundaries[seq_len(first_sparse[1L] - 1L)]
  } else original_boundaries
  requested <- if (is.null(tr_cut)) original_boundaries else tr_cut
  excluded <- setdiff(requested, eligible)
  if (length(excluded)) {
    warning("Anchor boundaries not evaluated (cumulative count < min_cell_n, ",
            "or above the first sparse boundary): ",
            paste(excluded, collapse = ", "), call. = FALSE)
  }
  selected <- requested[requested %in% eligible]
  if (!length(selected)) {
    stop("No anchor boundaries satisfy min_cell_n; reduce min_cell_n or ",
         "select a different anchor.", call. = FALSE)
  }

  if (!is.null(tr_cut)) {
    dat[[anchor]] <- as.integer(dat[[anchor]] >= tr_cut)
    all_boundaries <- tr_cut
    boundary_indices <- 1L
  } else {
    all_boundaries <- original_boundaries
    boundary_indices <- match(selected, all_boundaries)
  }
  names(boundary_indices) <- as.character(selected)

  if (is.null(ordered)) ordered <- character(0)
  for (nm in ordered) {
    if (!(is.numeric(dat[[nm]]) || is.ordered(dat[[nm]]) || is.factor(dat[[nm]]))) {
      stop("Ordinal auxiliary must be numeric or a factor: ", nm, call. = FALSE)
    }
    if (length(unique(dat[[nm]])) < 2L) {
      stop("Ordinal auxiliary has fewer than two categories: ", nm, call. = FALSE)
    }
    if (is.factor(dat[[nm]]) && !is.ordered(dat[[nm]])) {
      stop("Unordered factor auxiliary must be converted to ordered: ", nm,
           call. = FALSE)
    }
  }
  for (nm in setdiff(aux, ordered)) {
    if (!is.numeric(dat[[nm]]) || stats::sd(dat[[nm]]) == 0) {
      stop("Continuous auxiliary must be numeric with variation: ", nm,
           call. = FALSE)
    }
  }

  group_levels <- NULL
  if (!is.null(group)) {
    dat[[group]] <- droplevels(factor(dat[[group]]))
    group_levels <- levels(dat[[group]])
    if (length(group_levels) < 2L) {
      stop("group must have at least two observed groups.", call. = FALSE)
    }
    if (!is.null(reference_group)) {
      reference_group <- as.character(reference_group)
      if (length(reference_group) != 1L || !reference_group %in% group_levels) {
        stop("reference_group must be an observed group level.", call. = FALSE)
      }
      group_levels <- c(reference_group, setdiff(group_levels, reference_group))
      dat[[group]] <- factor(dat[[group]], levels = group_levels)
    }
    for (g in group_levels) {
      d <- dat[dat[[group]] == g, , drop = FALSE]
      required_levels <- if (is.null(tr_cut)) anchor_vals else c(0L, 1L)
      if (!identical(sort(unique(d[[anchor]])), required_levels)) {
        stop("All modeled anchor categories must be observed in every group; ",
             "missing in group: ", g, call. = FALSE)
      }
      for (nm in ordered) {
        if (length(unique(d[[nm]])) < 2L) {
          stop("Ordinal auxiliary has fewer than two categories in group ",
               g, ": ", nm, call. = FALSE)
        }
      }
    }
  }

  n_groups <- if (is.null(group)) 1L else length(group_levels)
  ge_selected <- vapply(selected, function(k) {
    if (is.null(tr_cut)) sum(dat[[anchor]] >= k) else sum(dat[[anchor]] == 1L)
  }, integer(1L))

  group_label <- function(base, constrained) {
    if (n_groups == 1L || constrained) return(base)
    paste0("c(", paste0(base, "_g", seq_len(n_groups), collapse = ", "), ")")
  }
  generate_model <- function(constrained) {
    lsim <- group_label("lambda_sim", constrained)
    lanc <- group_label("lambda_anchor", constrained)
    nu <- group_label("nu_sim", constrained)
    tau_names <- paste0("tau_anchor_", seq_along(all_boundaries))
    tau_lines <- vapply(seq_along(tau_names), function(j)
      paste0(group_label(tau_names[j], constrained), "*t", j), character(1L))
    model <- paste0(
      factor_name, " =~ ",
      paste(c(aux, paste0(lsim, "*", sim), paste0(lanc, "*", anchor)),
            collapse = " + "), "\n",
      anchor, " | ", paste(tau_lines, collapse = " + "), "\n",
      sim, " ~ ", nu, "*1\n"
    )
    for (h in seq_along(selected)) {
      j <- boundary_indices[h]
      tau <- tau_names[j]
      if (constrained || n_groups == 1L) {
        model <- paste0(model,
          sprintf("theta_star_%d := %s/lambda_anchor\n", j, tau),
          sprintf("sim_threshold_%d := nu_sim + lambda_sim*(%s/lambda_anchor)\n",
                  j, tau))
      } else {
        for (g in seq_len(n_groups)) {
          expr <- sprintf("(nu_sim_g%d + lambda_sim_g%d*(%s_g%d/lambda_anchor_g%d))",
                          g, g, tau, g, g)
          model <- paste0(model,
            sprintf("theta_star_%d_g%d := %s_g%d/lambda_anchor_g%d\n",
                    j, g, tau, g, g),
            sprintf("sim_threshold_%d_g%d := %s\n", j, g, expr))
        }
        if (comparisons != "none") {
          pairs <- if (comparisons == "reference") {
            lapply(seq.int(2L, n_groups), function(g) c(1L, g))
          } else {
            combn(seq_len(n_groups), 2L, simplify = FALSE)
          }
          for (pair in pairs) {
            i <- pair[1L]
            g <- pair[2L]
            expr <- function(k) sprintf(
              "(nu_sim_g%d + lambda_sim_g%d*(%s_g%d/lambda_anchor_g%d))",
              k, k, tau, k, k)
            model <- paste0(model,
              sprintf("sim_diff_%d_g%d_minus_g%d := %s - %s\n",
                      j, g, i, expr(g), expr(i)))
          }
        }
      }
    }
    model
  }

  syntax_invariant <- generate_model(TRUE)
  syntax_config <- if (n_groups > 1L) generate_model(FALSE) else NULL
  if (verbose) {
    message("Common model syntax:\n", syntax_invariant)
    if (!is.null(syntax_config)) message("Configural syntax:\n", syntax_config)
  }

  ordered_vars <- unique(c(anchor, ordered))
  fit_once <- function(model, data, constrained) {
    args <- list(model = model, data = data, ordered = ordered_vars,
                 estimator = estimator, parameterization = parameterization,
                 std.lv = std.lv)
    if (n_groups > 1L) {
      args$group <- group
      args$group.label <- group_levels
      if (constrained) args$group.equal <- c("loadings", "thresholds", "intercepts")
    }
    do.call("cfa", args, envir = asNamespace("lavaan"))
  }

  fit_invariant <- fit_once(syntax_invariant, dat, TRUE)
  fit_config <- if (n_groups > 1L) fit_once(syntax_config, dat, FALSE) else NULL
  if (!isTRUE(lavaan::lavInspect(fit_invariant, "converged"))) {
    stop("The common/single-group CFA did not converge.", call. = FALSE)
  }
  if (!is.null(fit_config) &&
      !isTRUE(lavaan::lavInspect(fit_config, "converged"))) {
    stop("The configural CFA did not converge.", call. = FALSE)
  }

  derived <- function(fit) {
    pe <- lavaan::parameterEstimates(fit, ci = TRUE, level = conf_level,
                                     standardized = FALSE)
    pe[pe$op == ":=", c("lhs", "est", "se", "pvalue", "ci.lower", "ci.upper"),
       drop = FALSE]
  }
  primary <- derived(fit_invariant)
  primary_names <- paste0("sim_threshold_", boundary_indices)
  primary <- primary[match(primary_names, primary$lhs), , drop = FALSE]
  if (anyNA(primary$est) || any(!is.finite(primary$est))) {
    stop("One or more common SIM thresholds could not be estimated.", call. = FALSE)
  }

  config_pe <- if (!is.null(fit_config)) derived(fit_config) else NULL
  group_thresholds <- NULL
  threshold_differences <- NULL
  if (!is.null(config_pe)) {
    gt <- list()
    df <- list()
    for (h in seq_along(selected)) {
      j <- boundary_indices[h]
      for (g in seq_len(n_groups)) {
        nm <- sprintf("sim_threshold_%d_g%d", j, g)
        row <- config_pe[config_pe$lhs == nm, , drop = FALSE]
        row$ge_levels <- selected[h]
        row$group <- group_levels[g]
        gt[[length(gt) + 1L]] <- row
      }
      if (comparisons != "none") {
        idx <- grepl(paste0("^sim_diff_", j, "_g[0-9]+_minus_g[0-9]+$"),
                     config_pe$lhs)
        rows <- config_pe[idx, , drop = FALSE]
        rows$ge_levels <- selected[h]
        df[[length(df) + 1L]] <- rows
      }
    }
    group_thresholds <- do.call(rbind, gt)
    rownames(group_thresholds) <- NULL
    group_thresholds <- group_thresholds[, c("ge_levels", "group", "est", "se",
                                             "ci.lower", "ci.upper", "pvalue", "lhs")]
    group_thresholds$lhs <- sub("^sim_threshold_([0-9]+)_g([0-9]+)$",
                                "ge\\1_gp\\2", group_thresholds$lhs)
    if (length(df)) {
      threshold_differences <- do.call(rbind, df)
      rownames(threshold_differences) <- NULL
      threshold_differences <- threshold_differences[, c("ge_levels", "lhs", "est",
          "se", "ci.lower", "ci.upper", "pvalue")]
      threshold_differences$lhs <- sub(
        "^sim_diff_([0-9]+)_g([0-9]+)_minus_g([0-9]+)$",
        "ge\\1_g\\2_minus_g\\3", threshold_differences$lhs)
    }
  }

  measures <- c("chisq.scaled", "df.scaled", "pvalue.scaled",
                "cfi.scaled", "tli.scaled", "rmsea.scaled",
                "rmsea.ci.lower.scaled", "rmsea.ci.upper.scaled", "srmr")
  fm <- lavaan::fitMeasures(fit_invariant)
  model_fit <- stats::setNames(rep(NA_real_, length(measures)), measures)
  present <- intersect(names(model_fit), names(fm))
  model_fit[present] <- fm[present]
  nobs <- lavaan::lavInspect(fit_invariant, "nobs")
  if (n_groups == 1L) names(nobs) <- "all" else names(nobs) <- group_levels

  boot <- list(
    values = matrix(numeric(0), nrow = 0L, ncol = length(selected),
                   dimnames = list(NULL, as.character(selected))),
    attempted = B, successful = 0L, failed = 0L,
    ci = matrix(NA_real_, nrow = length(selected), ncol = 2L,
                dimnames = list(as.character(selected), c("lower", "upper"))),
    acceptance_rule = "converged_and_finite_by_boundary",
    converged = 0L, admissible = 0L, accepted_inadmissible = 0L,
    successful_by_level = stats::setNames(integer(length(selected)), as.character(selected)),
    diagnostics = data.frame()
  )

  if (B > 0L) {
    if (!is.null(seed)) {
      had_seed <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
      if (had_seed) old_seed <- get(".Random.seed", envir = .GlobalEnv)
      on.exit({
        if (had_seed) assign(".Random.seed", old_seed, envir = .GlobalEnv)
        else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
          rm(".Random.seed", envir = .GlobalEnv)
        }
      }, add = TRUE)
      set.seed(as.integer(seed))
    }

    values <- matrix(NA_real_, nrow = B, ncol = length(selected),
                     dimnames = list(NULL, as.character(selected)))
    diagnostics <- vector("list", B)
    strata <- if (n_groups == 1L) list(seq_len(nrow(dat))) else
      lapply(group_levels, function(g) which(as.character(dat[[group]]) == g))

    for (b in seq_len(B)) {
      sampled <- unlist(lapply(strata, function(ii)
        sample(ii, length(ii), replace = TRUE)), use.names = FALSE)
      dboot <- dat[sampled, , drop = FALSE]
      warnings_b <- character(0)
      fb <- tryCatch(withCallingHandlers(
        stats::update(fit_invariant, data = dboot),
        warning = function(w) {
          warnings_b <<- c(warnings_b, conditionMessage(w))
          invokeRestart("muffleWarning")
        }), error = function(e) e)

      converged_b <- FALSE
      admissible_b <- FALSE
      estimates_b <- rep(NA_real_, length(selected))
      error_b <- if (inherits(fb, "error")) conditionMessage(fb) else ""
      if (!inherits(fb, "error")) {
        converged_b <- tryCatch(isTRUE(lavaan::lavInspect(fb, "converged")),
                                error = function(e) FALSE)
        if (converged_b) {
          admissible_b <- tryCatch(
            isTRUE(suppressWarnings(lavaan::lavInspect(fb, "post.check"))),
            error = function(e) FALSE)
          estimates_b <- tryCatch({
            pp <- lavaan::parameterEstimates(fb, ci = FALSE, standardized = FALSE)
            pp$est[match(primary_names, pp$lhs)]
          }, error = function(e) rep(NA_real_, length(selected)))
          estimates_b[!is.finite(estimates_b)] <- NA_real_
          values[b, ] <- estimates_b
        }
      }
      diagnostics[[b]] <- data.frame(
        replicate = b,
        status = if (inherits(fb, "error")) "error" else
          if (!converged_b) "nonconvergence" else
          if (all(!is.finite(estimates_b))) "nonfinite_threshold" else
          if (!admissible_b) "inadmissible" else "admissible",
        converged = converged_b, admissible = admissible_b,
        finite_thresholds = sum(is.finite(estimates_b)),
        accepted = any(is.finite(estimates_b)),
        warning = paste(unique(warnings_b), collapse = " | "),
        error = error_b, stringsAsFactors = FALSE
      )
      if (!is.null(report_every) && (b %% report_every == 0L || b == B)) {
        message(sprintf("Bootstrap %d/%d | %d fits with usable thresholds",
                        b, B, sum(rowSums(is.finite(values)) > 0L)))
      }
    }

    boot$values <- values
    boot$diagnostics <- do.call(rbind, diagnostics)
    boot$successful <- sum(rowSums(is.finite(values)) > 0L)
    boot$failed <- B - boot$successful
    boot$converged <- sum(boot$diagnostics$converged)
    boot$admissible <- sum(boot$diagnostics$admissible)
    boot$accepted_inadmissible <- sum(boot$diagnostics$accepted &
                                      !boot$diagnostics$admissible)
    boot$successful_by_level <- colSums(is.finite(values))
    alpha <- (1 - conf_level) / 2
    for (h in seq_along(selected)) {
      usable <- values[is.finite(values[, h]), h]
      if (length(usable) >= min_boot_success) {
        boot$ci[h, ] <- as.numeric(stats::quantile(
          usable, probs = c(alpha, 1 - alpha), names = FALSE))
      } else {
        warning(sprintf("Level >= %s: only %d usable bootstrap estimates (< %d); CI unavailable.",
                        selected[h], length(usable), min_boot_success), call. = FALSE)
      }
    }
  }

  threshold <- data.frame(
    ge_levels = selected,
    n_ge = as.integer(ge_selected),
    n_lt = as.integer(nrow(dat) - ge_selected),
    estimate = primary$est,
    delta_se = primary$se,
    ci.lower = if (B > 0L) boot$ci[, 1L] else primary$ci.lower,
    ci.upper = if (B > 0L) boot$ci[, 2L] else primary$ci.upper,
    ci_method = if (B > 0L) "stratified percentile bootstrap" else "delta",
    row.names = NULL
  )

  out <- list(
    threshold = threshold, model_fit = model_fit, group_n = nobs,
    group_thresholds = group_thresholds,
    threshold_differences = threshold_differences,
    bootstrap = boot, fit_invariant = fit_invariant,
    fit_config = fit_config,
    syntax = list(invariant = syntax_invariant, configural = syntax_config),
    analysis_data = dat, call = match.call(),
    settings = list(anchor = anchor, sim = sim, auxiliary = aux,
                    group = group, group_levels = group_levels,
                    tr_cut = tr_cut, min_cell_n = min_cell_n,
                    selected_levels = selected, excluded_levels = excluded,
                    anchor_original_values = anchor_vals,
                    anchor_mode = if (is.null(tr_cut)) "ordinal" else "dichotomized",
                    ordered = ordered, conf_level = conf_level)
  )
  class(out) <- "sim_threshold_mixed"
  out
}

#' @noRd
print.sim_threshold_mixed <- function(x, digits = 2L, ...) {
  fmt <- function(v, d = digits) {
    ifelse(is.finite(v), formatC(v, format = "f", digits = d), "NA")
  }
  display_table <- function(tab) {
    tab <- as.data.frame(tab)
    numeric_cols <- intersect(c("estimate", "delta_se", "ci.lower", "ci.upper",
                                 "est", "se", "pvalue"), names(tab))
    for (nm in numeric_cols) {
      tab[[nm]] <- ifelse(is.finite(tab[[nm]]),
                          formatC(tab[[nm]], format = "f", digits = digits), "NA")
    }
    base::print.data.frame(tab, row.names = FALSE, right = TRUE, ...)
  }

  cat("Anchor-referenced SIM interpretation threshold\n")
  cat("SIM: ", x$settings$sim, "  |  Anchor: ", x$settings$anchor, "\n", sep = "")
  if (!is.null(x$settings$group)) {
    cat("Groups: ", paste(paste0(names(x$group_n), " (n=", x$group_n, ")"),
                           collapse = " | "), "\n", sep = "")
  } else {
    cat("N: ", unname(x$group_n[1L]), "\n", sep = "")
  }
  cat("\nCommon interpretation thresholds\n")
  display_table(x$threshold)
  if (!is.null(x$group_thresholds) && nrow(x$group_thresholds)) {
    cat("\nConfigural model (sensitivity)\n")
    display_table(x$group_thresholds)
  }
  if (!is.null(x$threshold_differences) && nrow(x$threshold_differences)) {
    cat("\nBetween-group differences (delta-method CI)\n")
    display_table(x$threshold_differences)
  }
  fm <- x$model_fit
  get <- function(n) if (n %in% names(fm)) as.numeric(fm[n]) else NA_real_
  cat("\nModel fit (common model)\n")
  cat("  Scaled chi-square(", fmt(get("df.scaled"), 0), ") = ",
      fmt(get("chisq.scaled")), "; p = ", fmt(get("pvalue.scaled"), 3), "\n", sep = "")
  cat("  CFI = ", fmt(get("cfi.scaled"), 3),
      "; TLI = ", fmt(get("tli.scaled"), 3),
      "; RMSEA = ", fmt(get("rmsea.scaled"), 3),
      " (90% CI ", fmt(get("rmsea.ci.lower.scaled"), 3), " to ",
      fmt(get("rmsea.ci.upper.scaled"), 3), "); SRMR = ",
      fmt(get("srmr"), 3), "\n", sep = "")
  if (x$bootstrap$attempted > 0L) {
    cat("  Bootstrap: ", x$bootstrap$successful, "/",
        x$bootstrap$attempted, " fits with finite thresholds\n", sep = "")
  }
  invisible(x)
}

#' Retrieve detailed results from a mixed-indicator threshold fit
#'
#' @param object A `sim_threshold_mixed` result.
#' @return The underlying results list, including lavaan fits, syntax and data.
#' @export
sim_threshold_mixed_details <- function(object) {
  if (!inherits(object, "sim_threshold_mixed")) {
    stop("object must be a sim_threshold_mixed result.", call. = FALSE)
  }
  unclass(object)
}
