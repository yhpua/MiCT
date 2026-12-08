## Changes in version 2.1.0 (8 Dec 2026)

* `simdat()` now names simulated item responses with `.t1` and `.t2` suffixes by default; `item_suffix = c("", ".1")` restores the former naming convention.
* Added `mim_dimen()` for cross-sectional and separate T1/T2 ordinal CFA, with optional user-specified bifactor models and ECV, omega hierarchical, and PUC diagnostics.
* Updated simulation-based examples to use the new suffixes; the item-pairing APIs continue to support legacy datasets.
* Updated `mic_lcfa()` and `lcfa_model()` response-category handling. With `auto_equalize = TRUE` (default), paired item categories are equalized before fitting; with `FALSE`, original categories are retained, shared cumulative thresholds are constrained equal, and unmatched thresholds are left unconstrained.
* Added `add_model` and `replace_model` arguments to `mic_lcfa()` for appending or replacing lavaan model syntax.

## Changes in version 2.0.0 (9 Aug 2026)

### Package history  

`MiCT` is the renamed and substantially extended successor to the original
`MIC` package created by Iris Eekhout. Version 2.0.0 reflects the package rename and major
methodological updates.


### Major changes

* Added `sim_threshold()` for LCFA-based threshold estimation for single-item measures.
* Added `mim_threshold()` for LCFA-based threshold estimation for multi-item questionnaires.
* Added `sim_mic_lcfa()` for LCFA-based MIC estimation for single-item measures.
* Updated `mic_lcfa()` with CFA/probit expected-score mapping  
* Added `equalize_levels()`, `var_discretize()` and `lcfa_model()`  
* Renamed `simdat()` output `empirical_rel_trt` to `observed_rel_trt`.
* Updated documentation, examples, and tests.
