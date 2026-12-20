# Assess Dimensionality of Multi-Item Measures

Fit separate ordinal CFA models to assess the dimensionality of a
multi-item PROM, with optional user-specified orthogonal bifactor
models.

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

  Data frame containing PROM item responses only; exclude anchors, total
  scores, and covariates. For position pairing, columns are ordered T1
  (first occasion) followed by T2 (second occasion).

- xsec:

  If TRUE, fit a single cross-sectional CFA; otherwise fit independent
  T1 and T2 CFAs.

- pair_by:

  Pair items by column position or by regular-expression suffix.

- t1_suffix:

  Regex suffix for first-occasion items when using suffix pairing.

- t2_suffix:

  Regex suffix for second-occasion items when using suffix pairing.

- specific_factors:

  NULL for one-factor CFA. Otherwise, a named list of specific factors
  and their item vectors. For longitudinal data, use named T1 and T2
  sublists. Doublet loadings are constrained equal for identification,
  with a warning. Items may not overlap across specific factors.

- print_model:

  Show generated lavaan syntax in the automatic output.

- verbose:

  Automatically display model syntax, fit indices, seven leading
  modification indices, and valid bifactor indices.

## Value

An object of class `mim_dimen`, containing `fit_summary`,
`bifactor_summary`, `mod_summary`, and fitted model objects at `T1` and
`T2` (or `cross_sectional`). Full modification indices are retained in
each model's `modification_indices` field.

## Details

T1 is the first measurement occasion (usually baseline); T2 is the
second occasion (usually follow-up). No anchor is included. Modification
indices guide but do not automatically change the model.

For admissible bifactor models, explained common variance (ECV), omega
hierarchical (OmegaH), and percentage of uncontaminated correlations
(PUC) are calculated using the BifactorIndicesCalculator package, which
must be installed for this optional analysis. A one-factor CFA requires
only lavaan. Invalid or absent bifactor models yield NA for bifactor
indices. ECV and OmegaH depend on the fitted factor structure; PUC
depends on item-pair membership. There are no automatic cutoffs for
declaring essential unidimensionality.

## Examples
