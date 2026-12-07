# MiCT: Minimal Important Change and Threshold Estimation

![MiCT logo](reference/figures/logo.png)

`MiCT` provides tools for estimating minimal important change (MIC) and
interpretation thresholds for multi-item questionnaires and single-item
continuous or ordinal measures.

## Dimensionality assessment

[`mim_dimen()`](https://yhpua.github.io/MiCT/reference/mim_dimen.md)
fits independent ordinal CFAs at T1 (first occasion) and T2 (second
occasion). It excludes anchors and sum scores: select PROM items only.
Optional user-specified specific factors allow bifactor indices (ECV,
omega hierarchical, and PUC), calculated using the optional
`BifactorIndicesCalculator` package.

``` r

set.seed(123)
sim <- simdat(N = 300)
items <- c(sim$item_names$t1_items, sim$item_names$t2_items)

out <- mim_dimen(sim$datw[, items], pair_by = "suffix",
                 t1_suffix = "\\.t1", t2_suffix = "\\.t2",
                 verbose = FALSE)
out$fit_summary
out$T1$modification_indices
```

[`simdat()`](https://yhpua.github.io/MiCT/reference/simdat.md) now uses
`.t1` and `.t2` item suffixes by default. For older scripts, use
`simdat(item_suffix = c("", ".1"))`.
