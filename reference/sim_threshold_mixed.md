# Anchor-referenced interpretation threshold for a continuous single-item measure

`sim_threshold_mixed()` estimates anchor-referenced interpretation
thresholds for a **continuous** single-item measure (SIM), at binary or
ordinal anchor-response transitions, using a one-factor mixed-indicator
confirmatory factor analysis (CFA). Unlike
[`sim_threshold()`](https://yhpua.github.io/MiCT/reference/sim_threshold.md),
the continuous SIM is **not discretized**. The binary or ordinal anchor
is modeled as ordinal when `tr_cut = NULL`, using all its observed
category thresholds. When `tr_cut` is supplied, the anchor is
dichotomized at that original response level before CFA. Additional
indicators can be ordinal or continuous. The function follows the
anchor-location idea of
[`MiCT::sim_threshold()`](https://yhpua.github.io/MiCT/reference/sim_threshold.md)
but uses a continuous SIM measurement equation.

If `group` is provided, two multigroup CFA models are fitted: (1) a
scalar/threshold-invariant multigroup CFA for a model-based common
threshold and (2) a configural multigroup CFA for group-specific
thresholds and their differences.

For model 1, the CIs for the common threshold derive from stratified
bootstrapping For model 2, the CIs for the group thresholds and their
differences are delta-method CIs

## Usage

``` r
sim_threshold_mixed(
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
)
```

## Arguments

- mydata:

  Data frame containing all model variables.

- var_formula:

  Formula `anchor ~ sim + aux1 + aux2 + ...`. The first right-hand-side
  variable **must be a continuous numeric SIM**; subsequent variables
  are auxiliary CFA indicators. At least one auxiliary indicator is
  required; the implementation requires at least three indicators total.

- group:

  Optional name (character scalar) of the grouping variable. If `NULL`,
  a single-group model is fitted and its threshold is bootstrapped.

- ordered:

  Character vector of auxiliary variables to treat as ordinal. The
  anchor is always modeled as ordered and should not be included here.

- tr_cut:

  `NULL` (default) retains the original ordinal anchor and estimates
  every eligible cumulative response threshold. A single numeric
  observed anchor level instead dichotomizes the anchor at
  `anchor >= tr_cut` and estimates only that binary transition.

- min_cell_n:

  Minimum number of complete-case participants with anchor response at
  or above each level (default 30). Boundaries failing this minimum, and
  all higher boundaries, are not evaluated; warnings are issued.

- B:

  Number of bootstrap replications for the common/single-group
  threshold. Default 1000. Set `B = 0` for a quick exploratory fit; the
  function then returns a delta-method CI for the common threshold
  explicitly marked as such. For final bootstrap reporting, consider
  1000-2000 successful replications.

- conf_level:

  Confidence level, between zero and one. Default 0.95.

- report_every:

  Optional progress interval (number of attempted bootstrap fits).
  Defaults to 50; use `NULL` for quiet execution.

- min_boot_success:

  Minimum accepted replicates required before computing a percentile CI
  (default 100).

- factor_name:

  Name for the latent factor in generated lavaan syntax.

- std.lv:

  Must be `TRUE` in this initial implementation, for consistent
  factor-scale identification.

- parameterization:

  Ordinal residual parameterization; default `"theta"`.

- estimator:

  CFA estimator; default `"WLSMV"`.

- reference_group:

  Optional group level used as the reference for configural differences.
  Defaults to the first observed group level (factor levels are
  respected).

- comparisons:

  Either `"reference"`, `"all"`, or `"none"`. With `"reference"`,
  differences are other group minus reference group.

- verbose:

  Show generated model syntax when `TRUE` (default `FALSE`).

- seed:

  Optional integer random seed for the bootstrap. The function
  temporarily sets the seed and restores the previous global RNG state.

## Value

A list of class `sim_threshold_mixed` with components:

- threshold:

  Data frame with `ge_levels`, `estimate`, `delta_se`, `ci.lower`,
  `ci.upper`, `ci_method`, and cumulative cell counts for every
  evaluated anchor boundary.

- model_fit:

  Scalar/threshold-invariant (or single-group) fit statistics: scaled
  chi-square, df, p-value, scaled CFI/TLI/RMSEA, scaled RMSEA 90-percent
  CI, SRMR and group sample sizes.

- group_thresholds:

  Configural group-specific thresholds by `ge_levels`, with delta-method
  standard errors and CIs.

- threshold_differences:

  Requested configural between-group differences by `ge_levels`, with
  delta-method CIs.

- bootstrap:

  Bootstrap estimates, attempts, successes, failures,
  convergence/admissibility counts, and per-replication diagnostics.

- fit_invariant:

  Fitted common scalar/threshold-invariant lavaan model (or the
  single-group model).

- fit_config:

  Fitted configural lavaan model, or `NULL`.

- syntax:

  Generated model syntax.

- analysis_data:

  Complete-case data used in fitting.

## Details

**Statistical estimand.** For a continuous SIM `S`, a latent functional
capacity `eta`, and a binary or ordinal anchor with an underlying
response `A*`, the measurement equations are

`S = nu_sim + lambda_sim * eta + error_sim` and
`A* = lambda_anchor * eta + error_anchor`.

With the anchor's intercept fixed to zero for identification and its
threshold for a selected cumulative response boundary denoted
`tau_anchor`, the latent location at which the probability of
endorsement at or above that boundary equals 0.5 is
`theta_star = tau_anchor / lambda_anchor` (under the probit link). The
anchor-referenced SIM interpretation threshold is
`nu_sim + lambda_sim * theta_star`.

**Interpretation.** The threshold is the *expected value of the
continuous SIM at the latent location corresponding to the selected
anchor-response transition*. The substantive meaning depends on the
chosen anchor, its response categories, and its context. It is not
necessarily a diagnostic cutoff, a classification-optimal cutoff, a
minimum required SIM value, or a conditional probability of an anchor
response given an observed SIM value.

**Anchor coding.** With `tr_cut = NULL`, a binary or ordinal anchor is
fitted as an ordered indicator with all observed categories. Each
cumulative boundary (`anchor >= k`) has an estimated ordinal threshold
(`tau`), which is mapped to an expected continuous SIM value without
dichotomization. With `tr_cut = k`, the original anchor is first
dichotomized as `as.integer(anchor >= k)` and CFA estimates one binary
anchor transition. The smallest observed category is not an eligible
boundary. In automatic ordinal mode, levels with fewer than `min_cell_n`
responses at or above the boundary, and all higher levels, are excluded
from threshold estimation, with a warning. The same minimum applies to
an explicitly selected cut. Check the anchor's direction and factor
loading before interpretation.

**Invariance.** The common model constrains factor loadings, ordinal
thresholds, and continuous-indicator intercepts across groups with
`group.equal = c("loadings", "thresholds", "intercepts")`. The reference
group's latent mean is fixed to zero and variance to one; other groups
may have different latent means and variances. Equality constraints
apply to *unstandardized* parameters, not standardized loadings.

**Configural sensitivity.** Each group has its own measurement
parameters and latent scale. Group-specific SIM thresholds are on the
original SIM scale, so their differences are interpretable even though
the latent factor locations themselves are not directly comparable
across configural groups.

**Bootstrap.** For multigroup analyses, participants are resampled with
replacement within each group, preserving group sample sizes. Each
replicate refits the common model. Every converged fit with a finite
threshold is used for the percentile interval.

**Important assumptions.** The continuous SIM has a linear conditional
mean relationship with the latent factor. The CFA assumes a one-factor
measurement structure and local independence unless explicitly modified.
Ordinal indicators are modeled with an underlying normal response and a
probit link (WLSMV by default). The chosen anchor transition must be
represented in every group. A weak anchor loading can produce unstable
ratio-based thresholds.

## References

Terluin B, Pua YH, Fromy P, Trigg A, van der Zwaard B, Bjorner JB.
Estimating the minimal important change of single-item measures using
the adjusted predictive modeling method or the longitudinal confirmatory
factor analysis method. Quality of Life Research. 2026.
doi:10.1007/s11136-025-04134-3

## See also

[`sim_threshold()`](https://yhpua.github.io/MiCT/reference/sim_threshold.md),
[`lavaan::cfa()`](https://rdrr.io/pkg/lavaan/man/cfa.html)

## Examples

``` r
if (FALSE) { # \dontrun{
# Generic example: an ordinal anchor, continuous focal measure,
# ordinal auxiliary indicator, and grouping variable:
out <- sim_threshold_mixed(
  mydata = example_data,
  var_formula = anchor_score ~ measure + auxiliary_score,
  group = "cohort",
  ordered = "auxiliary_score",
  tr_cut = 2, # omit tr_cut to estimate all eligible boundaries
  B = 1000, seed = 2026
)
out                 # invokes the S3 display method automatically
out$threshold
out$model_fit
out$threshold_differences
# For an ordinal anchor, omit tr_cut to retain all ordinal boundaries.

# Development-only check using a delta-method common-threshold CI:
quick <- sim_threshold_mixed(
  example_data, anchor_score ~ measure + auxiliary_score,
  group = "cohort", ordered = "auxiliary_score", B = 0
)
} # }
```
