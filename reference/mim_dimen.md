# Assess Dimensionality of Multi-Item Measures

`mim_dimen()` fits separate ordinal confirmatory factor analyses (CFAs)
at Time 1 and Time 2 (or one cross-sectional CFA). The input must
contain PROM items only; exclude anchors, total scores, and other
covariates beforehand. The default is a one-factor model at each
occasion. Optional user-defined specific factors generate orthogonal
bifactor models. No factor is added automatically on the basis of
modification indices. The generated syntax explicitly constrains all
general and specific factors to be orthogonal.

## Usage

``` r
mim_dimen(
  data,
  xsec = FALSE,
  pair_by = c("position", "suffix"),
  t1_suffix = NULL,
  t2_suffix = NULL,
  specific_factors = NULL,
  print_model = TRUE,
  verbose = TRUE
)
```

## Arguments

- data:

  Data frame containing only PROM item responses, in T1-then-T2 order
  when `pair_by = "position"`. Ordinal items must be numeric or ordered
  factors, with at least two observed categories at each occasion.

- xsec:

  Logical. `FALSE` (default) fits separate T1 and T2 models; `TRUE` fits
  one cross-sectional model.

- pair_by:

  Character. For longitudinal data, `"position"` pairs the first and
  second halves of columns; `"suffix"` pairs items by regex suffix.

- t1_suffix:

  Regex suffix for Time 1 items when `pair_by = "suffix"`. Use `""` for
  unsuffixed Time 1 item names.

- t2_suffix:

  Regex suffix for Time 2 items when `pair_by = "suffix"`.

- specific_factors:

  `NULL` for one-factor CFA. For longitudinal data, a named list with
  optional `T1` and `T2` elements, each a named list of specific factors
  and their item-name vectors. For cross-sectional data, supply a named
  list of specific factors directly, or wrap it in `T1`. Each factor
  must contain at least two distinct items; two-item specific factors
  have their two loadings constrained equal for identification; a
  warning is issued because equality is a modeling assumption. For
  example, factor `S1` generates the shared loading label `s1`. An item
  may belong to at most one specific factor.

- print_model:

  Logical. Include generated lavaan syntax in the automatic output
  (default `TRUE`).

- verbose:

  Logical. Automatically display model syntax (if requested), model fit,
  seven largest modification indices, and valid bifactor indices. All
  components are retained in the returned object regardless of display.
  With `verbose = TRUE`, the result is returned invisibly to avoid
  duplicate console output; assigning the result still retains the
  complete object. Time 1 (`T1`) is the first measurement occasion
  (usually baseline); Time 2 (`T2`) is the second occasion (usually
  follow-up).

## Value

An object of class `mim_dimen`. `$fit_summary` has columns `CFI`, `TLI`,
`RMSEA`, `SRMR` (rounded to three decimals). `$bifactor_summary` has
columns `ECV`, `OmegaH`, and `PUC`; indices are `NA` if no bifactor
model is fitted or the fitted model is invalid. In longitudinal analyses
rows are named `T1` and `T2`. `$T1` and `$T2` (or `$cross_sectional`)
contain the lavaan `fit`, generated `model`, `fit_indices`, full
`modification_indices`, `param`, `bifactor_indices` (full calculator
output or `NULL`), `status`, and `mi_diagnostic` explaining unavailable
modification indices. `$mod_summary` contains the seven largest
modification indices (one table per occasion in longitudinal analyses).
`$item_pairs` records item matching. No automatic missing-data deletion
occurs; lavaan's default ordinal-data missingness handling applies.

## Details

The function returns model fit and modification indices, and calculates
explained common variance (ECV), omega hierarchical (OmegaH), and
percentage of uncontaminated correlations (PUC) for admissible bifactor
solutions using `BifactorIndicesCalculator`. The
`BifactorIndicesCalculator` package must be installed to calculate
bifactor indices; it is not required for one-factor CFA. Omega total is
available in the complete calculator output but is not included in the
summary table.

ECV is the general factor's contribution to the total common variance;
OmegaH is the general factor's contribution to the total score variance;
PUC is the proportion of item pairs that do not share a specific factor.

## Examples

``` r
if (FALSE) { # \dontrun{
set.seed(123)
sim <- simdat(N = 300)
items <- c(sim$item_names$t1_items, sim$item_names$t2_items)
out <- mim_dimen(sim$datw[, items], pair_by = "suffix",
                 t1_suffix = "\\.t1", t2_suffix = "\\.t2",
                 print_model = FALSE)
out$fit_summary

# Illustrative specific factor at T1 only (not evidence of local dependence).
out_bf <- mim_dimen(sim$datw[, items], pair_by = "suffix",
  t1_suffix = "\\.t1", t2_suffix = "\\.t2",
  specific_factors = list(T1 = list(S1 = c("item1.t1", "item2.t1"))),
  print_model = FALSE)
out_bf$bifactor_summary
x <- mim_dimen(sim$datw[, sim$item_names$t1_items], xsec = TRUE,
  specific_factors = list(T1 = list(S1 = c("item1.t1", "item2.t1"))),
  print_model = FALSE)
x$bifactor_summary
} # }
```
