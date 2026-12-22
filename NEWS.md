## Changes in version 2.1.0 (22 Dec 2026)
* Added `sim_threshold_mixed()` for interpretation thresholds of continuous single-item measures using mixed-indicator CFA. The function supports multigroup CFA analyses and estimates multiple thresholds when an ordinal anchor is specified. 
* Added `mim_dimen()` for cross-sectional and separate T1/T2 one-factor CFA models, with optional user-specified bifactor models and ECV, omega hierarchical, and PUC diagnostics.
* Updated `mic_lcfa()` and `lcfa_model()` response-category handling. With `auto_equalize = TRUE` (default), item categories are collapsed so that the same items have the same response categories. With `auto_equalize = `FALSE`, original item categories are retained, shared thresholds are constrained equal and unmatched thresholds are left unconstrained. Added `add_model` and `replace_model` arguments to `mic_lcfa()` for appending or replacing lavaan model syntax.
* `simdat()` names simulated item responses with `.t1` and `.t2` suffixes by default. 

## Changes in version 2.0.0 (9 Aug 2026)

### Package history  
`MiCT` is the renamed and substantially extended successor to the original
`MIC` package created by Iris Eekhout. Version 2.0.0 reflects the package rename and major
methodological updates.


### Major changes
* Added `mic_lcfa()` for LCFA-based MIC estimation for multi-item questionnaires (with CFA/probit expected-score estimation)
* Added `sim_threshold()` for LCFA-based threshold estimation for single-item measures.
* Added `mim_threshold()` for LCFA-based threshold estimation for multi-item questionnaires.
* Added `sim_mic_lcfa()` for LCFA-based MIC estimation for single-item measures.
* Added `mic_iapm()` for predictive modeling-based MIC and threshold estimation for all measures.
