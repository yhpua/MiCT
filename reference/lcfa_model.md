# Generate lavaan syntax for longitudinal CFA MIC estimation

Construct longitudinal ordinal CFA syntax for paired PROM items and a
binary transition anchor. When `auto_equalize = FALSE`, original
response categories are retained and only shared observed cumulative
boundaries are constrained equal. Identical paired categories are
displayed using compact combined-item syntax. When
`auto_equalize = TRUE`, matching paired categories are expected;
category equalization is performed upstream by
[`mic_lcfa()`](https://yhpua.github.io/MiCT/reference/mic_lcfa.md).

## Usage

``` r
lcfa_model(
  data,
  trt,
  pair_by = c("position", "suffix"),
  t1_suffix = NULL,
  t2_suffix = NULL,
  pair_map = NULL,
  factor_t1 = "F1",
  factor_t2 = "F2",
  loading_prefix = "a",
  threshold_prefix = "b",
  trt_loading_t1 = "f1",
  trt_loading_t2 = "f2",
  trt_threshold_label = "thr.trt",
  psb_label = "psb",
  mic_label = "b_param",
  correlated_errors = TRUE,
  auto_equalize = TRUE,
  include_residual_variances_t2 = TRUE,
  include_factor_structure = TRUE,
  include_comments = TRUE,
  print_model = TRUE
)
```

## Arguments

- data:

  Data frame containing paired numeric ordinal items and anchor.

- trt:

  Name of the binary transition rating variable.

- pair_by:

  Either `"position"` or `"suffix"` for item matching.

- t1_suffix, t2_suffix:

  Regular expressions for item suffix matching.

- pair_map:

  Optional pairing data frame with `t1_item` and `t2_item`.

- factor_t1, factor_t2:

  Latent factor names.

- loading_prefix:

  Prefix for equal loading labels.

- threshold_prefix:

  Prefix for threshold labels.

- trt_loading_t1, trt_loading_t2:

  Transition anchor loading labels.

- trt_threshold_label:

  Label for transition anchor threshold.

- psb_label, mic_label:

  Names of derived parameters.

- correlated_errors:

  Include same-item residual correlations over time.

- auto_equalize:

  Logical. `TRUE` (default) expects equalized item categories and
  constrains all paired thresholds. `FALSE` retains original categories,
  constrains shared cumulative boundaries, and leaves unmatched
  thresholds free.

- include_residual_variances_t2:

  Free follow-up item residual variances.

- include_factor_structure:

  Include latent variances and means.

- include_comments:

  Include descriptive lavaan section comments.

- print_model:

  Print generated syntax.

## Value

An `lcfa_model` object with `$model`, paired item names, category
summaries, and `$unconstrained_thresholds` when categories are not
equalized.

## Examples

``` r
set.seed(123)
sim <- simdat(N = 500)
dat <- sim$datw[, c(
  paste0("item", 1:10, ".t1"),
  paste0("item", 1:10, ".t2"),
  "trat"
)]
mod <- lcfa_model(dat, trt = "trat", pair_by = "suffix",
                  t1_suffix = "\\.t1", t2_suffix = "\\.t2", print_model = FALSE)
mod$model
#> [1] "\n# Factors\nF1 =~ a1*item1.t1 + a2*item2.t1 + a3*item3.t1 + a4*item4.t1 + a5*item5.t1 + a6*item6.t1 + a7*item7.t1 + a8*item8.t1 + a9*item9.t1 + a10*item10.t1 + f1*trat\nF2 =~ a1*item1.t2 + a2*item2.t2 + a3*item3.t2 + a4*item4.t2 + a5*item5.t2 + a6*item6.t2 + a7*item7.t2 + a8*item8.t2 + a9*item9.t2 + a10*item10.t2 + f2*trat\n\n# Correlated errors over time\nitem1.t1 ~~ item1.t2\nitem2.t1 ~~ item2.t2\nitem3.t1 ~~ item3.t2\nitem4.t1 ~~ item4.t2\nitem5.t1 ~~ item5.t2\nitem6.t1 ~~ item6.t2\nitem7.t1 ~~ item7.t2\nitem8.t1 ~~ item8.t2\nitem9.t1 ~~ item9.t2\nitem10.t1 ~~ item10.t2\n\n# Thresholds\nitem1.t1 + item1.t2 | b1_1*t1 + b1_2*t2 + b1_3*t3\nitem2.t1 + item2.t2 | b2_1*t1 + b2_2*t2 + b2_3*t3\nitem3.t1 + item3.t2 | b3_1*t1 + b3_2*t2 + b3_3*t3\nitem4.t1 + item4.t2 | b4_1*t1 + b4_2*t2 + b4_3*t3\nitem5.t1 + item5.t2 | b5_1*t1 + b5_2*t2 + b5_3*t3\nitem6.t1 + item6.t2 | b6_1*t1 + b6_2*t2 + b6_3*t3\nitem7.t1 + item7.t2 | b7_1*t1 + b7_2*t2 + b7_3*t3\nitem8.t1 + item8.t2 | b8_1*t1 + b8_2*t2 + b8_3*t3\nitem9.t1 + item9.t2 | b9_1*t1 + b9_2*t2 + b9_3*t3\nitem10.t1 + item10.t2 | b10_1*t1 + b10_2*t2 + b10_3*t3\ntrat | thr.trt*t1\n\n# Variances/covariances\nF1 ~~ 1*F1\nF2 ~~ NA*F2\nF1 ~~ NA*F2\nitem1.t2 ~~ NA*item1.t2\nitem2.t2 ~~ NA*item2.t2\nitem3.t2 ~~ NA*item3.t2\nitem4.t2 ~~ NA*item4.t2\nitem5.t2 ~~ NA*item5.t2\nitem6.t2 ~~ NA*item6.t2\nitem7.t2 ~~ NA*item7.t2\nitem8.t2 ~~ NA*item8.t2\nitem9.t2 ~~ NA*item9.t2\nitem10.t2 ~~ NA*item10.t2\n\n# Means/intercepts\nF1 ~ 0*1\nF2 ~ NA*1\n\n# Derived parameters\npsb := (f1/f2) + 1\nb_param := thr.trt/f2\n"
```
