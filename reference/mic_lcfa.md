# Estimate Present-State Bias and Anchor-Based MIC Using Longitudinal Confirmatory Factor Analysis

`mic_lcfa()` estimates present-state bias and anchor-based minimal
important change (MIC) using a longitudinal confirmatory factor analysis
(LCFA) model.

## Usage

``` r
mic_lcfa(
  mydat,
  trt = NULL,
  model = NULL,
  replace_model = NULL,
  add_model = NULL,
  trt_cut = 1,
  auto_equalize = TRUE,
  pair_by = c("position", "suffix"),
  t1_suffix = NULL,
  t2_suffix = NULL,
  min_resp = 5L,
  B = 0L,
  report_every = 100L,
  N_ets = 5000L,
  score_method = c("irt", "cfa", "both"),
  return_prepared = FALSE,
  print_model = FALSE,
  verbose = TRUE
)
```

## Arguments

- mydat:

  Data frame containing paired Time 1 and Time 2 PROM items and one
  transition rating variable.

- trt:

  Character. Name of the transition rating variable. If `NULL`, the
  final column of `mydat` is used.

- model:

  Optional complete lavaan model syntax. If `NULL`, the model is
  generated directly by
  [`lcfa_model()`](https://yhpua.github.io/MiCT/reference/lcfa_model.md)
  using the selected category-handling strategy. When supplied, the
  model is used as-is before applying `replace_model` and `add_model`.

- replace_model:

  Optional named character vector of literal text substitutions, with
  original model fragments as names and replacements as values. Each
  original fragment must occur exactly once. No regular expressions are
  used. Applied after `model` selection, before `add_model`.

- add_model:

  Optional nonempty character scalar of lavaan syntax to append to the
  selected or modified model (e.g., residual covariances).

- trt_cut:

  Numeric. Cutpoint used to dichotomize the transition rating variable
  when it has more than two observed values. Values greater than or
  equal to `trt_cut` are coded as 1, and lower values are coded as 0. If
  the transition rating is already binary, the larger value is coded as
  1 and `trt_cut` is ignored.

- auto_equalize:

  Logical. `TRUE` (default) equalizes paired response categories using
  [`equalize_levels()`](https://yhpua.github.io/MiCT/reference/equalize_levels.md).
  `FALSE` preserves original categories, constrains shared cumulative
  thresholds, and leaves unmatched thresholds unconstrained. Unmatched
  thresholds do not imply measurement non-invariance.

- pair_by:

  Character. Pairing method passed to
  [`equalize_levels()`](https://yhpua.github.io/MiCT/reference/equalize_levels.md)
  and
  [`lcfa_model()`](https://yhpua.github.io/MiCT/reference/lcfa_model.md).
  `"position"` assumes Time 1 items followed by Time 2 items. `"suffix"`
  detects pairs using `t1_suffix` and `t2_suffix`.

- t1_suffix:

  Regex suffix identifying Time 1 items when `pair_by = "suffix"`.

- t2_suffix:

  Regex suffix identifying Time 2 items when `pair_by = "suffix"`.

- min_resp:

  Integer. Minimum cell count for category collapsing when
  `auto_equalize = TRUE`; ignored when `FALSE`.

- B:

  Integer. Number of bootstrap samples. Bootstrap confidence intervals
  are computed only if `B >= 100`.

- report_every:

  Integer. Progress message interval during bootstrapping.

- N_ets:

  Integer. Number of simulated theta values used for the IRT expected
  test score calculation. This argument is not used by the closed-form
  CFA method.

- score_method:

  Character. Method used to map the latent MIC to the observed PROM
  score metric. Options are `"irt"`, `"cfa"`, and `"both"`. `"irt"` uses
  [`mirt::expected.test()`](https://philchalmers.github.io/mirt/reference/expected.test.html),
  `"cfa"` uses the closed-form CFA/probit expected-score method, and
  `"both"` returns both mappings.

- return_prepared:

  Logical. If `TRUE`, returns prepared data, generated model, fitted
  LCFA object, bootstrap details, and a table of unconstrained item
  thresholds when `auto_equalize = FALSE`. The table describes the
  generated model, not arbitrary edits made using `model` or
  `replace_model`.

- print_model:

  Logical. If `TRUE`, displays the model syntax during fitting. The
  four-section summary includes model syntax when `verbose = TRUE`.
  Defaults to `FALSE` to avoid displaying the syntax twice.

- verbose:

  Logical. If `TRUE` (default), displays the four-section summary during
  fitting, including when the result is assigned. If `FALSE`, suppresses
  the automatic summary (other package warnings may still appear).

## Value

A `mic_lcfa` object with elements including:

- `psb`: estimated present-state bias;

- `MIC.theta`: MIC on the latent-change scale;

- `MIC.ets`: MIC on the observed PROM summed-score metric;

- `MIC.ets.irt`: IRT-based expected-score MIC, if requested;

- `MIC.ets.cfa`: CFA-based expected-score MIC, if requested;

- `MIC_CI`: bootstrap confidence interval, if requested;

- `nboot`: number of successful bootstrap estimates;

- `fit_summary`: scaled CFI, TLI, RMSEA and SRMR;

- `mod_summary`: seven largest modification indices;

- `modification_indices`: complete modification-index table.

- `mod_diagnostic`: explanation if modification indices are unavailable.

If `return_prepared = TRUE`, the returned object also contains the
prepared data, generated lavaan model, fitted LCFA object, and bootstrap
values. With `verbose = TRUE`, the four-section summary is displayed
automatically even when the return value is assigned. The result is
returned invisibly to prevent duplicate printing. Explicitly evaluating
`out` prints it again. Printing the result displays model syntax, fit
indices, modification indices, and MIC estimates (three decimal places).
Modification indices suggest possible changes but do not establish
measurement non-invariance.

## Details

The input data should contain paired Time 1 and Time 2 PROM items plus
one transition rating variable. Item pairs may be identified by column
position or by suffixes. By default, paired item categories are
equalized using
[`equalize_levels()`](https://yhpua.github.io/MiCT/reference/equalize_levels.md).
With `auto_equalize = FALSE`, original response categories are retained,
shared cumulative thresholds are constrained, and unmatched thresholds
are free.

The LCFA model estimates the MIC on the latent-change scale. This latent
MIC is then mapped onto the observed PROM summed-score metric using an
expected score function.

The default equalizes paired categories. With `auto_equalize = FALSE`,
unmatched thresholds are left unconstrained; this does not imply
measurement non-invariance.

The LCFA model uses both Time 1 and Time 2 item responses, together with
the transition rating, to estimate the latent MIC and present-state
bias. The latent MIC is then mapped onto the observed PROM summed-score
metric.

1.  at the baseline latent trait distribution, `theta ~ N(0, 1)`;

2.  at the shifted latent trait distribution, `theta ~ N(MIC.theta, 1)`.

Two expected-score mappings are available through `score_method`:

- `"irt"` uses an IRT-based expected test score method via
  [`mirt::expected.test()`](https://philchalmers.github.io/mirt/reference/expected.test.html).
  This follows the published implementation of Terluin et al. (2024).

- `"cfa"` uses a closed-form CFA probit expected-score method based on
  lavaan-estimated item loadings and thresholds. For each item, the
  method computes marginal category probabilities under
  `theta ~ N(mu, 1)`, first with `mu = 0` and then with
  `mu = MIC.theta`. These probabilities are used to obtain expected item
  scores, which are summed across items to obtain the expected PROM
  score.

- `"both"` computes expected scores using both irt and cfa methods

Under the CFA probit method, the closed-form marginal cumulative
probability for item threshold `tau_k` is based on the latent response
model `Y* = lambda * theta + error`. If `theta ~ N(mu, 1)` and
`error ~ N(0, 1)`, then `Y* ~ N(lambda * mu, lambda^2 + 1)`. Therefore,
marginal category probabilities can be computed without simulating theta
values or fitting an additional IRT model.

**Model customization.** By default, the standard LCFA model is
generated. `replace_model` makes exact, one-to-one literal substitutions
in that syntax; `add_model` appends additional syntax. When `model` is
supplied, the same modifications are applied to the supplied model
instead. Replacement keys must be unique, nonempty, and occur exactly
once, otherwise an error is raised. The resulting syntax is used for
both the original fit and bootstrap refits. Preserve the `psb` and
`b_param` defined parameters (or supported MIC aliases), and use the
same item preparation when comparing models. Changes to invariance
constraints require checking model identification.

## References

Terluin B, Trigg A, Fromy P, Schuller W, Terwee CB, Bjorner JB.
Estimating anchor-based minimal important change using longitudinal
confirmatory factor analysis. Qual Life Res. 2024;33:963-973.
doi:10.1007/s11136-023-03577-w

Terluin B, Fromy P, Trigg A, Terwee CB, Bjorner JB. Effect of present
state bias on minimal important change estimates: a simulation study.
Quality of Life Research. 2024. doi:10.1007/s11136-024-03763-4

Terluin B, Griffiths P, Trigg A, Terwee CB, Bjorner JB. Present state
bias in transition ratings was accurately estimated in simulated and
real data. J Clin Epidemiol. 2022;143:128-136.
doi:10.1016/j.jclinepi.2021.12.024

## See also

[`lcfa_model()`](https://yhpua.github.io/MiCT/reference/lcfa_model.md),
[`equalize_levels()`](https://yhpua.github.io/MiCT/reference/equalize_levels.md),
[`simdat()`](https://yhpua.github.io/MiCT/reference/simdat.md)

## Examples

``` r
# \donttest{
set.seed(123)
sim <- simdat(N = 500, add_change = TRUE)
mydat <- sim$datw[, c(
  paste0("item", 1:10, ".t1"),
  paste0("item", 1:10, ".t2"),
  "trat"
)]

out_both <- mic_lcfa(
  mydat = mydat,
  trt = "trat",
  trt_cut = 1,
  auto_equalize = FALSE,
  pair_by = "suffix",
  t1_suffix = "\\.t1",
  t2_suffix = "\\.t2",
  min_resp = 5,
  score_method = "both",
  B = 0,
  print_model = FALSE,
  verbose = FALSE
)

out_both$MIC.ets
#>      irt      cfa 
#> 2.610131 2.605668 
# Example: append a within-time residual covariance using actual item names.
# For a custom model, use the same pairing and preprocessing options.
out_ld <- mic_lcfa(
  mydat = mydat, trt = "trat", pair_by = "suffix",
  t1_suffix = "\\.t1", t2_suffix = "\\.t2",
  add_model = "item1.t1 ~~ item2.t1",
  score_method = "cfa", B = 0, print_model = FALSE, verbose = FALSE
)
out_ld
#> [1] Model syntax
#> 
#> # Factors
#> F1 =~ a1*item1.t1 + a2*item2.t1 + a3*item3.t1 + a4*item4.t1 + a5*item5.t1 + a6*item6.t1 + a7*item7.t1 + a8*item8.t1 + a9*item9.t1 + a10*item10.t1 + f1*trat
#> F2 =~ a1*item1.t2 + a2*item2.t2 + a3*item3.t2 + a4*item4.t2 + a5*item5.t2 + a6*item6.t2 + a7*item7.t2 + a8*item8.t2 + a9*item9.t2 + a10*item10.t2 + f2*trat
#> 
#> # Correlated errors over time
#> item1.t1 ~~ item1.t2
#> item2.t1 ~~ item2.t2
#> item3.t1 ~~ item3.t2
#> item4.t1 ~~ item4.t2
#> item5.t1 ~~ item5.t2
#> item6.t1 ~~ item6.t2
#> item7.t1 ~~ item7.t2
#> item8.t1 ~~ item8.t2
#> item9.t1 ~~ item9.t2
#> item10.t1 ~~ item10.t2
#> 
#> # Thresholds
#> item1.t1 + item1.t2 | b1_1*t1 + b1_2*t2 + b1_3*t3
#> item2.t1 + item2.t2 | b2_1*t1 + b2_2*t2 + b2_3*t3
#> item3.t1 + item3.t2 | b3_1*t1 + b3_2*t2 + b3_3*t3
#> item4.t1 + item4.t2 | b4_1*t1 + b4_2*t2 + b4_3*t3
#> item5.t1 + item5.t2 | b5_1*t1 + b5_2*t2 + b5_3*t3
#> item6.t1 + item6.t2 | b6_1*t1 + b6_2*t2 + b6_3*t3
#> item7.t1 + item7.t2 | b7_1*t1 + b7_2*t2 + b7_3*t3
#> item8.t1 + item8.t2 | b8_1*t1 + b8_2*t2 + b8_3*t3
#> item9.t1 + item9.t2 | b9_1*t1 + b9_2*t2 + b9_3*t3
#> item10.t1 + item10.t2 | b10_1*t1 + b10_2*t2 + b10_3*t3
#> trat | thr.trt*t1
#> 
#> # Variances/covariances
#> F1 ~~ 1*F1
#> F2 ~~ NA*F2
#> F1 ~~ NA*F2
#> item1.t2 ~~ NA*item1.t2
#> item2.t2 ~~ NA*item2.t2
#> item3.t2 ~~ NA*item3.t2
#> item4.t2 ~~ NA*item4.t2
#> item5.t2 ~~ NA*item5.t2
#> item6.t2 ~~ NA*item6.t2
#> item7.t2 ~~ NA*item7.t2
#> item8.t2 ~~ NA*item8.t2
#> item9.t2 ~~ NA*item9.t2
#> item10.t2 ~~ NA*item10.t2
#> 
#> # Means/intercepts
#> F1 ~ 0*1
#> F2 ~ NA*1
#> 
#> # Derived parameters
#> psb := (f1/f2) + 1
#> b_param := thr.trt/f2
#> 
#> item1.t1 ~~ item2.t1
#> 
#> [2] Model fit indices
#>  CFI TLI RMSEA  SRMR
#>    1   1 0.005 0.035
#> 
#> [3] Modification indices
#>       lhs op      rhs     mi    epc sepc.all
#>        F1 =~ item5.t2 10.294  0.129    0.101
#>        F2 =~ item5.t1  8.135 -0.119   -0.090
#>        F2 =~ item6.t1  7.154 -0.104   -0.084
#>        F1 =~ item4.t2  6.978 -0.110   -0.082
#>  item1.t1 ~~ item5.t2  5.500  0.215    0.241
#>        F2 =~ item8.t1  5.374  0.102    0.070
#>        F2 =~ item1.t1  4.857  0.104    0.070
#> 
#> [4] MIC estimation
#> Present-state bias: -0.063 
#> MIC theta: 0.397 
#> Score method: cfa 
#> MIC expected test score: 2.599 
# }
```
