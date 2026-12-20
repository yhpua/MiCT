# Getting Started with MiCT: Estimating Clinically Important Outcome Values

# Getting Started with MiCT: Estimating Clinically Important Outcome Values

Code

A companion to the review by Koopman et al.

Author

Jaimy E. Koopman, Yong Hao Pua, Lisa Hoogendam, Piper Fromy, Jakob
Bjorner, Caroline B. Terwee, Berend Terluin

# Getting Started with MiCT

About this tutorial

This tutorial accompanies the methodological review by **Koopman and
colleagues** on clinically important outcome values (CIOVs). It provides
worked examples using the `MiCT` R package to assess measurement
assumptions and estimate interpretation thresholds. For the conceptual
background and interpretation of CIOVs, see the accompanying review
(publication link forthcoming).

## Chapter 1 – Terminology

### General concepts and clinically important outcome values

| Term | Definition |
|----|----|
| Patient-reported outcome measure (PROM) | A standardized instrument used to measure patients’ self-reported health status, symptoms, functioning, or quality of life. |
| Clinically important outcome value (CIOV) | A value on a PROM scale representing a change or health state considered meaningful or important from a patient’s perspective. |
| Change-based threshold | Threshold representing the magnitude of within-person change in a PROM score that is considered meaningful by patients (e.g., MIC and SCB) |
| State-based threshold | Threshold representing an absolute PROM score corresponding to a state that patients consider meaningful or acceptable at a specific time point, irrespective of the magnitude of change from baseline (e.g., PASS) |
| Minimal important change (MIC) | Threshold for the smallest within-individual change in a PROM score from baseline to post-treatment that patients perceive as important. |
| Substantial clinical benefit (SCB) | Threshold for the within-individual change in a PROM from baseline to post-treatment that patients perceive as a considerable, rather than minimal, improvement. |
| Patient acceptable symptom state (PASS) | Threshold for the absolute PROM score beyond which patients consider their current health or symptom state acceptable. |
| Treatment failure (TF) threshold | Threshold for the absolute PROM score threshold associated with a health state that patients consider indicative of treatment failure. |
| Responder | A patient whose observed PROM (change) score meets or exceeds a predefined threshold for a clinically important outcome. |

### Measurement instruments and anchor characteristics

| Term | Definition |
|----|----|
| Single-item measure (SIM) | Questionnaire comprising a single question or statement designed to measure one underlying construct (e.g., Numeric Rating Scale) |
| Multi-item measure (MIM) | Questionnaire comprising a set of two or more related questions designed to measure one underlying construct (e.g., Michigan Hand outcomes Questionnaire) |
| Anchor | An external criterion used to interpret a PROM score or change score in relation to a patient-perceived meaningful change or health state. |
| Transition rating (TR) | A retrospective anchor question in which patients evaluate the change in their health status between two time points. |
| State anchor | An anchor question used to evaluate whether a patient’s current health state meets a predefined criterion, such as acceptability. |
| State prevalence | The proportion of patients classified as meeting a predefined health state criterion according to an anchor |
| Essential unidimensionality | A measurement property in which one dominant general factor explains most of the common variance among items, despite the possible presence of minor additional dimensions. |
| Local independence | The assumption that responses to individual items are statistically independent after accounting for the underlying latent factor or factors. |
| (Latent) construct | An underlying characteristic or concept, such as pain or physical functioning, that a measurement instrument is intended to assess. |
| Construct validity | The degree of conceptual similarity between the construct measured by an anchor and that measured by the PROM. |
| Content validity | The extent to which the content of an instrument or anchor adequately reflects the construct it is intended to measure. |
| Anchor reliability | The extent to which anchor ratings are free from random measurement error and consistently reflect the underlying construct. |
| Present state bias (PSB) | The tendency for retrospective ratings of change to be disproportionately influenced by patients’ current state rather than their actual change since baseline. |
| Auxiliary variable (AUX) | An additional measure of a closely related construct used to provide information for identifying a latent variable model, particularly when estimating thresholds for single-item measures. |

## Chapter 2 – Methods to assess anchor suitability

The selection of an appropriate anchor question is essential for
obtaining credible CIOV estimates. Recommendations for selecting,
evaluating, and reporting anchor questions are provided in Table 2 of
the main manuscript. Of these, several anchor characteristics can be
evaluated quantitatively, including construct validity, anchor
reliability, and present state bias. Below, we provide practical
guidance for assessing these characteristics using R Studio.

### 1. Construct validity

#### Description

Construct validity refers to the extent to which the anchor measures the
intended construct and adequately reflects the change or health state
assessed by the patient-reported outcome measure (PROM). An important
empirical indicator of construct validity is the correlation between the
PROM score and the anchor question. For change-based thresholds (i.e.,
minimally important change (MIC) and substantial clinical benefit
(SCB)), the correlation between the PROM change score and the transition
anchor should be assessed. For state-based thresholds (i.e., patient
acceptable symptom state (PASS)), the correlation between the PROM score
at follow-up and the corresponding state anchor should be evaluated.

Pearson correlation can be used when both variables are continuous or
treated as approximately continuous (i.e., a continuous PROM score and
an anchor with at least five ordered response categories), whereas
biserial correlation is appropriate when the anchor is dichotomized.
Importantly, biserial rather than point-biserial correlation should be
used, as the dichotomized anchor represents an underlying ordinal
variable that has been divided into two categories rather than a
naturally dichotomous variable. Unlike point-biserial correlation, which
is mathematically equivalent to Pearson correlation for a binary
variable, biserial correlation accounts for the dichotomization of the
underlying variable and is therefore typically higher.

A correlation coefficient of 0.3 is recommended as a minimum criterion
for association between the PROM and anchor. The scoring directions of
the PROM and anchor should be aligned to ensure that a positive
correlation reflects the expected association. The relationship between
the PROM and anchor can be further examined visually (e.g., using
scatterplots or boxplots of PROM scores across ordered anchor
categories) to identify potential nonlinearity or other unexpected
patterns.

#### R script

The corresponding R functions to assess construct validity are provided
below. Here, data represents the dataset, x represents the PROM change
score (i.e., MIC/SCB) or follow-up score (i.e., PASS), y represents the
non-dichotomized anchor score, and anchor_binary represents the
dichotomized anchor coded as 0/1.

**Pearson correlation**

``` r
cor(data$x, data$y, method = "pearson")
```

**Biserial correlation**

``` r
library(psych)
psych::biserial(data$x, data$anchor_binary)
```

**Scatterplot with regression line**

``` r
plot(data$x, data$y, xlab = "PROM score", ylab = "Anchor score")
abline(lm(y ~ x, data = data))
```

**Scatterplot with regression line**

``` r
boxplot(x, y, data = data, xlab = "Anchor response", ylab = "PROM score")
```

#### Interpretation

A correlation coefficient of 0.3 indicates that the anchor meets the
recommended minimum criterion for association with the PROM.

#### Report

Report the correlation coefficient and the type of correlation used
(i.e., Pearson or biserial). When a dichotomized anchor is used, report
how the original response categories were dichotomized.

### 2. Anchor reliability

#### Description

Anchor reliability refers to the extent to which responses to an anchor
question (i.e., transition rating or state rating) are free from random
measurement error and reliably reflect the underlying construct of
interest \[[1](#chapter2-ref-griffiths2022)\]. Imperfect anchor
reliability can introduce bias into estimates of clinically important
outcome values (CIOVs), particularly when using estimation methods that
do not explicitly account for measurement error.

The `tr_reliability()` function from the `MiCT` R package
\[[2](#chapter2-ref-eekhout2026)\] estimates anchor reliability using
confirmatory factor analysis (CFA), following the approach described by
Griffiths et al. \[[1](#chapter2-ref-griffiths2022)\]. For longitudinal
data, the CFA model includes two latent factors representing the
underlying construct at baseline and follow-up. PROM items measured at
baseline load onto the first factor, while corresponding follow-up items
load onto the second factor. The transition anchor loads onto both
factors, and residual correlations between corresponding PROM items
across timepoints are permitted. Factor loadings and thresholds of the
corresponding PROM items across timepoints are estimated without
equality constraints. For cross-sectional data, a one-factor CFA model
is used, in which the anchor and PROM items serve as indicators of the
same underlying construct.

#### R script

The corresponding `tr_reliability()` function from the `MiCT` R package
\[[2](#chapter2-ref-eekhout2026)\], together with worked examples using
simulated data, is provided below for both longitudinal and
cross-sectional data. The data should be organized in wide format, with
participants presented by rows and PROM items and the anchor represented
by columns (as shown in the simulated datasets). Here, data_longitudinal
and data_crosssectional represent the longitudinal and cross-sectional
datasets, the items represent the corresponding PROM items, and “trat”
represents the dichotomized anchor. For longitudinal analyses, baseline
and follow-up PROM items must be correctly paired. By default,
corresponding items are matched according to their column positions.
Alternatively, setting pair_by = “suffix” allows corresponding items to
be matched by their variable names using specified baseline and
follow-up suffixes. The argument xsec = FALSE specifies a longitudinal
model for assessing transition-anchor reliability, whereas xsec = TRUE
specifies a cross-sectional model that can be used to assess
state-anchor reliability.

#### Example with simulated longitudinal data (i.e., for change-based thresholds: MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the PROM items and anchor to ensure
a consistent scoring direction (i.e., higher scores indicate a better
function or symptom state)

``` r
library(MiCT)
set.seed(123)
sim <- simdat(N=300)

data_longitudinal <- sim$datw[, c(sim$item_names$t1_items, sim$item_names$t2_items, "trat")]

colnames(data_longitudinal) <- paste(c(paste0("item", 1:10, ".t1"), paste0("item", 1:10, ".t2"), paste("trat")))
```

**Step 2 – Estimate the reliability of the anchor (i.e., transition
rating)**

``` r
reliability <- tr_reliability(
  data = data_longitudinal,   # Name of dataset
  anchor = "trat",      # Name of anchor
  xsec = FALSE,      # FALSE, for longitudinal data
  pair_by = "suffix",    # Pairing of items at two time points
  t1_suffix = "\\.t1",    # Suffix identifying items at t1
  t2_suffix = "\\.t2",    # Suffix identifying items at t2
  item_type = "ordinal")    # Data treated as ordered categorical
```


    ================ ANCHOR RELIABILITY CFA MODEL ================


    # Factors
    F1 =~ item1.t1 + item2.t1 + item3.t1 + item4.t1 + item5.t1 + item6.t1 + item7.t1 + item8.t1 + item9.t1 + item10.t1 + trat
    F2 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2 + trat

    # Correlated errors over time
    item1.t1 ~~ item1.t2
    item2.t1 ~~ item2.t2
    item3.t1 ~~ item3.t2
    item4.t1 ~~ item4.t2
    item5.t1 ~~ item5.t2
    item6.t1 ~~ item6.t2
    item7.t1 ~~ item7.t2
    item8.t1 ~~ item8.t2
    item9.t1 ~~ item9.t2
    item10.t1 ~~ item10.t2

    ===============================================================

``` r
reliability
```

    Longitudinal anchor / transition-rating reliability
    ---------------------------------------------
    Anchor variable: trat 
    Item type: ordinal 
    Reliability R-squared: 0.7026 

#### Example with simulated cross-sectional data (i.e., for state-based thresholds: PASS)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
set.seed(123)
sim <- simdat(N=300)

data_crosssectional <- sim$datw[, c(sim$item_names$t2_items, "trat")]

colnames(data_crosssectional) <- paste(c(paste0("item", 1:10, ".t2"), paste("trat")))
```

**Step 2 – Estimate the reliability of the anchor (i.e., state anchor)**

``` r
reliability <- tr_reliability(
  data = data_crosssectional,   # Name of dataset
  anchor = "trat",      # Name of anchor
  xsec = TRUE,      # TRUE, for cross-sectional data
  item_type = "ordinal"    # Data treated as ordered categorical
)
```


    ================ ANCHOR RELIABILITY CFA MODEL ================


    # Factor
    F1 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2 + trat

    ===============================================================

``` r
reliability
```

    Cross-sectional anchor reliability
    ---------------------------------------------
    Anchor variable: trat 
    Item type: ordinal 
    Reliability R-squared: 0.0927 

#### Interpretation

The model-based R2 value represents the proportion of variance in the
anchor’s underlying response that is explained by the latent factor(s),
rather than by measurement error. Values range from 0 to 1, with higher
values indicating greater reliability. For example, an estimated
reliability of 0.7 indicates that approximately 70% of the variance in
the underlying anchor response is explained by the latent construct,
while the remaining 30% represents unexplained variance.

Anchor reliability should be considered when selecting an estimation
method, particularly because methods that account for imperfect anchor
reliability, such as the IAPM and (L)CFA methods, may provide less
biased CIOV estimates. Rather than applying a fixed cut-off for
acceptable anchor reliability, the estimated reliability should be
considered in relation to the sensitivity of the selected estimation
method to imperfect anchor reliability.

#### Report

Report the reliability of the anchor (R2 value) in the manuscript.

### 3. Present state bias (PSB)

#### Description

PSB refers to the tendency of patients’ retrospective ratings of change
to be influenced disproportionally by their current health state rather
than by the actual change experienced between baseline and follow-up3.
Consequently, anchor questions (or transition ratings) may reflect the
follow-up state more strongly than the magnitude of change. Unlike
imperfect anchor reliability, which primarily concerns random
measurement error, PSB reflects a systematic distortion of the
assessment of change. PSB is therefore relevant to change-based
thresholds (i.e., MIC and SCB), but not state-based thresholds (i.e.,
PASS).

PSB can be evaluated using longitudinal confirmatory factor analysis
(LCFA). The `mic_lcfa()` function from the `MiCT` R package
\[[2](#chapter2-ref-eekhout2026)\] estimates PSB by allowing the
transition anchor to load independently onto the latent constructs at
baseline and follow-up. By comparing the relative contributions of these
two latent factors, the method quantifies the extent to which the
transition rating is disproportionally influenced by the follow-up
state. To ensure that both latent constructs are measured on a
comparable scale, this approach assumes longitudinal measurement
invariance of the PROM items.

#### R script

The corresponding `mic_lcfa()` function from the `MiCT` package in R2
(with a worked example using simulated data) to assess PSB is provided
below. The data should be in a wide format (i.e., participants presented
in the rows, and the consecutive PROM items (at baseline and follow-up)
and the dichotomized anchor in the columns), as shown below in the
simulated dataset. Here, data_longitudinal represents the longitudinal
dataset, the items represent the corresponding PROM items, and “trat”
represents the dichotomized anchor. The corresponding PROM items at
baseline and follow-up must be correctly paired. By default, items are
matched based on their column order in the dataset. Alternatively,
setting pair_by = “suffix” allows corresponding items to be matched by
their variable names, using the specified baseline and follow-up
suffixes.

#### Example with simulated longitudinal data (i.e., for change-based thresholds: MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
set.seed(123)
sim <- simdat(N=500, add_change = TRUE)

data_longitudinal <- sim$datw[, c(sim$item_names$t1_items, sim$item_names$t2_items, "trat")]
colnames(data_longitudinal) <- paste(c(paste0("item", 1:10, ".t1"), paste0("item", 1:10, ".t2"), paste("trat")))
```

**Step 2 – Assess present state bias of the transition rating**

``` r
result <- mic_lcfa(
mydat = data_longitudinal,   # Name of dataset
trt = "trat",       # Name of anchor
pair_by = "suffix",    # Pairing of items at two time points
  t1_suffix = "\\.t1",    # Suffix identifying items at t1
  t2_suffix = "\\.t2"    # Suffix identifying items at t2
)
```

    No item pairs required collapsing or level equalization.

    [1] Model syntax

    # Factors
    F1 =~ a1*item1.t1 + a2*item2.t1 + a3*item3.t1 + a4*item4.t1 + a5*item5.t1 + a6*item6.t1 + a7*item7.t1 + a8*item8.t1 + a9*item9.t1 + a10*item10.t1 + f1*trat
    F2 =~ a1*item1.t2 + a2*item2.t2 + a3*item3.t2 + a4*item4.t2 + a5*item5.t2 + a6*item6.t2 + a7*item7.t2 + a8*item8.t2 + a9*item9.t2 + a10*item10.t2 + f2*trat

    # Correlated errors over time
    item1.t1 ~~ item1.t2
    item2.t1 ~~ item2.t2
    item3.t1 ~~ item3.t2
    item4.t1 ~~ item4.t2
    item5.t1 ~~ item5.t2
    item6.t1 ~~ item6.t2
    item7.t1 ~~ item7.t2
    item8.t1 ~~ item8.t2
    item9.t1 ~~ item9.t2
    item10.t1 ~~ item10.t2

    # Thresholds
    item1.t1 + item1.t2 | b1_1*t1 + b1_2*t2 + b1_3*t3
    item2.t1 + item2.t2 | b2_1*t1 + b2_2*t2 + b2_3*t3
    item3.t1 + item3.t2 | b3_1*t1 + b3_2*t2 + b3_3*t3
    item4.t1 + item4.t2 | b4_1*t1 + b4_2*t2 + b4_3*t3
    item5.t1 + item5.t2 | b5_1*t1 + b5_2*t2 + b5_3*t3
    item6.t1 + item6.t2 | b6_1*t1 + b6_2*t2 + b6_3*t3
    item7.t1 + item7.t2 | b7_1*t1 + b7_2*t2 + b7_3*t3
    item8.t1 + item8.t2 | b8_1*t1 + b8_2*t2 + b8_3*t3
    item9.t1 + item9.t2 | b9_1*t1 + b9_2*t2 + b9_3*t3
    item10.t1 + item10.t2 | b10_1*t1 + b10_2*t2 + b10_3*t3
    trat | thr.trt*t1

    # Variances/covariances
    F1 ~~ 1*F1
    F2 ~~ NA*F2
    F1 ~~ NA*F2
    item1.t2 ~~ NA*item1.t2
    item2.t2 ~~ NA*item2.t2
    item3.t2 ~~ NA*item3.t2
    item4.t2 ~~ NA*item4.t2
    item5.t2 ~~ NA*item5.t2
    item6.t2 ~~ NA*item6.t2
    item7.t2 ~~ NA*item7.t2
    item8.t2 ~~ NA*item8.t2
    item9.t2 ~~ NA*item9.t2
    item10.t2 ~~ NA*item10.t2

    # Means/intercepts
    F1 ~ 0*1
    F2 ~ NA*1

    # Derived parameters
    psb := (f1/f2) + 1
    b_param := thr.trt/f2


    [2] Model fit indices
     CFI   TLI RMSEA  SRMR
       1 0.999 0.005 0.035

    [3] Modification indices
          lhs op      rhs     mi    epc sepc.all
           F1 =~ item5.t2 10.351 -0.129   -0.101
           F2 =~ item5.t1  7.998  0.118    0.089
           F2 =~ item6.t1  7.031  0.103    0.083
           F1 =~ item4.t2  6.949  0.110    0.082
           F2 =~ item8.t1  5.489 -0.103   -0.071
     item1.t1 ~~ item5.t2  5.283 -0.213   -0.239
     item7.t1 ~~ item9.t1  4.941 -0.183   -0.183

    [4] MIC estimation
    Present-state bias: -0.061 
    MIC theta: 0.398 
    Score method: irt 
    MIC expected test score: 2.607 

``` r
result$psb
```

    [1] -0.06109092

#### Interpretation

PSB is estimated from the relative factor loadings of the transition
anchor on the baseline and follow-up latent constructs. A PSB value of 0
indicates that both measurement timepoints contribute equally, but in
opposite directions, to the transition rating, consistent with an
assessment of change that is not affected by PSB. Positive PSB values
indicate a disproportionate influence of the follow-up health sate,
whereas negative values indicate relatively greater influence of the
baseline state.

Substantial PSB may introduce bias into MIC and SCB estimates,
particularly when estimation methods assume that transition ratings
accurately reflect experienced change. Therefore, PSB should be
considered when evaluating anchor suitability and selecting an
appropriate estimation method. Methods that explicitly account for PSB,
such as LCFA, are recommended when substantial PSB is present.

#### Report

Report the estimated PSB value in the manuscript.

### References

1\.

Griffiths P., Terluin B., Trigg A., Schuller W., Bjorner J.B. A
confirmatory factor analysis approach was found to accurately estimate
the reliability of transition ratings. *J Clin Epidemiol* 2022 141:36–45

2\.

Eekhout I., Terluin B., Pua Y.H. [MiCT: Minimal important change and
threshold estimation](https://github.com/yhpua/MiCT). 2026

3\.

Terluin B., Griffiths P., Trigg A., Terwee C.B., Bjorner J.B. Present
state bias in transition ratings was accurately estimated in simulated
and real data. *J Clin Epidemiol* 2022 143:128–136

## Chapter 3 – Methods to assess unidimensionality of a multi-item PROM

For multi-item PROMs, (essential) unidimensionality is an important
assumption underlying IRT and CFA. Essential unidimensionality implies
that item responses are predominantly explained by a single underlying
construct, although minor additional dimensions may be present.
Unidimensionality can initially be assessed using confirmatory factor
analysis (CFA) by examining conventional model fit indices\[1\].
However, Reise et al. demonstrated that conventional fit indices alone
are insufficient to establish (essential) unidimensionality, as they do
not necessarily reflect the extent to which multidimensionality
introduces bias. Therefore, residual correlations should also be
examined to identify potential local dependencies or additional
dimensions. When such dependencies are present, bifactor analysis can
provide additional insight into the dimensionality by distinguishing a
general factor from specific factors\[2,3\]. These thresholds should,
however, be regarded as guidelines rather than absolute criteria, and
the assessment of (essential) unidimensionality should be based on the
combined evidence from model fit, residual correlations, and bifactor
indices.

For longitudinal data, essential unidimensionality should be evaluated
at both measurement time points. Importantly, essential
unidimensionality at baseline and follow-up does not necessarily
establish longitudinal measurement invariance, which should be assessed
separately when required by the CIOV estimation method.

Before starting

The examples require a version of `MiCT` that includes `mim_dimen()`.
Install or update `MiCT` from [GitHub](https://github.com/yhpua/MiCT) if
needed. The
[`BifactorIndicesCalculator`](https://cran.r-project.org/web/packages/BifactorIndicesCalculator/index.html)
R package is required only for calculating bifactor indices.

### 1. Conventional model fit indices

#### Description

Unidimensionality can initially be assessed using CFA by examining
conventional model fit indices, including the comparative fit index
(CFI), Tucker-Lewis index (TLI), root mean square error of approximation
(RMSEA), and standardized root mean square residual (SRMR)
\[[1](#chapter3-ref-hu1999)\]. CFA evaluates how well a hypothesized
measurement model reproduces the observed relationships among PROM
items. In a unidimensional model, all items are assumed to measure a
single underlying construct. For longitudinal data, dimensionality can
be assessed separately at baseline and follow-up using one-factor
models; a joint two-factor longitudinal model is a distinct
specification.

The CFI and TLI are incremental fit indices that compare the specified
model with a baseline model in which the observed variables are assumed
to be uncorrelated. The RMSEA evaluates the approximate discrepancy
between the hypothesized model and the population covariance structure,
while accounting for model complexity. The SRMR represents the root mean
square discrepancy between the observed and model-implied standardized
correlations. Together, these indices provide complementary information
about overall model fit.

#### R script

The conventional fit indices can be assessed using `mim_dimen()` from
the `MiCT` R package. Worked examples using simulated data are provided
below for both longitudinal and cross-sectional data. The data should be
organized in wide format, with participants presented by rows and PROM
items represented by columns.

##### Example with simulated longitudinal data (i.e., for change-based thresholds: MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better.

``` r
library(MiCT)
set.seed(123)
sim <- simdat(N = 300)

# simdat() now uses .t1 and .t2 item suffixes by default.
# Include PROM items only; exclude trat and derived scores.
items_t1 <- paste0("item", 1:10, ".t1")
items_t2 <- paste0("item", 1:10, ".t2")
data_longitudinal <- sim$datw[, c(items_t1, items_t2), drop = FALSE]
```

**Step 2 – Assess (essential) unidimensionality using conventional model
fit indices**

What the function reports

`mim_dimen()` automatically prints the model syntax, model fit indices
(CFI, TLI, RMSEA, SRMR), and modification indices. The full modification
indices remain available in the returned object. For longitudinal data,
it fits separate cross-sectional CFAs at T1 and T2.

``` r
out_long <- mim_dimen(
  data_longitudinal,
  pair_by = "suffix",
  t1_suffix = "\\.t1",
  t2_suffix = "\\.t2"
)
```


    --- T1 ---

    [1] Model syntax
    F1 =~ item1.t1 + item2.t1 + item3.t1 + item4.t1 + item5.t1 + item6.t1 + item7.t1 + item8.t1 + item9.t1 + item10.t1

    [2] Model fit indices
       CFI   TLI RMSEA  SRMR
    T1   1 1.007     0 0.029

    [3] Modification indices
          lhs op       rhs    mi    epc sepc.all
     item7.t1 ~~  item9.t1 1.337  0.079    0.146
     item1.t1 ~~  item4.t1 1.331  0.074    0.154
     item1.t1 ~~  item6.t1 1.273 -0.065   -0.143
     item4.t1 ~~  item8.t1 1.251  0.071    0.149
     item9.t1 ~~ item10.t1 1.199 -0.067   -0.136
     item7.t1 ~~  item8.t1 1.113 -0.061   -0.126
     item6.t1 ~~ item10.t1 0.986  0.065    0.120

    --- T2 ---

    [1] Model syntax
    F2 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2

    [2] Model fit indices
       CFI   TLI RMSEA  SRMR
    T2   1 1.005     0 0.029

    [3] Modification indices
          lhs op      rhs    mi    epc sepc.all
     item2.t2 ~~ item9.t2 3.154 -0.093   -0.213
     item1.t2 ~~ item8.t2 2.123 -0.079   -0.178
     item7.t2 ~~ item9.t2 1.852  0.085    0.169
     item3.t2 ~~ item6.t2 1.612  0.086    0.145
     item3.t2 ~~ item4.t2 1.466  0.086    0.132
     item7.t2 ~~ item8.t2 1.364 -0.065   -0.132
     item8.t2 ~~ item9.t2 1.294  0.067    0.162

``` r
# Printed automatically: model syntax, model fit and modification indices.
# The summary remains available for subsequent use.
out_long$fit_summary
```

       CFI   TLI RMSEA  SRMR
    T1   1 1.007     0 0.029
    T2   1 1.005     0 0.029

##### Example with simulated cross-sectional data (i.e., for state-based thresholds: PASS)

**Step 1 – Create simulated cross-sectional data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better.

``` r
data_crosssectional <- sim$datw[, items_t2, drop = FALSE]
```

**Step 2 – Assess (essential) unidimensionality using conventional model
fit indices**

``` r
out_xsec <- mim_dimen(data_crosssectional, xsec = TRUE)
```


    --- Cross-sectional ---

    [1] Model syntax
    F1 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2

    [2] Model fit indices
      CFI   TLI RMSEA  SRMR
    1   1 1.005     0 0.029

    [3] Modification indices
          lhs op      rhs    mi    epc sepc.all
     item2.t2 ~~ item9.t2 3.154 -0.093   -0.213
     item1.t2 ~~ item8.t2 2.123 -0.079   -0.178
     item7.t2 ~~ item9.t2 1.852  0.085    0.169
     item3.t2 ~~ item6.t2 1.612  0.086    0.145
     item3.t2 ~~ item4.t2 1.466  0.086    0.132
     item7.t2 ~~ item8.t2 1.364 -0.065   -0.132
     item8.t2 ~~ item9.t2 1.294  0.067    0.162

#### Interpretation

Conventional criteria for good model fit include CFI \>0.95, TLI \>0.95,
RMSEA \<0.06, and SRMR \<0.08. Values meeting these criteria suggest
that the hypothesized CFA model adequately represents the observed
relationships among PROM items. However, these thresholds should be
interpreted as guidelines rather than absolute criteria, as model fit
indices are influenced by factors such as sample size, model complexity,
and the distribution of item responses.

Importantly, adequate model fit does not necessarily establish
(essential) unidimensionality. A model may demonstrate acceptable global
fit despite the presence of local dependencies or secondary dimensions
that could influence the interpretation of the underlying construct.
Therefore, conventional fit indices should be evaluated alongside
residual correlations and, when indicated, bifactor indices to determine
whether PROM scores predominantly reflect a single underlying construct.

#### Report

Report the obtained conventional model fit indices (i.e., CFI, TLI,
RMSEA, and SRMR) in the manuscript.

### 2. Residual correlations and modification indices

#### Description

Residual correlations represent the associations between pairs of PROM
items that remain unexplained by the hypothesized CFA model. In a
unidimensional model, item responses are assumed to be conditionally
independent after accounting for the underlying latent construct.
Substantial residual correlations may therefore indicate local
dependencies between items or the presence of additional dimensions not
adequately captured by the general factor. Such dependencies may arise
from similarities in item wording, overlapping content, or shared
underlying subconstructs\[5,6\].

Examining residual correlations provides additional information about
(essential) unidimensionality beyond conventional model fit indices.
Residual correlations can be assessed by examining their magnitude and
identifying patterns of associations between items. In longitudinal
models, residual correlations between corresponding items measured at
baseline and follow-up are generally allowed to account for
item-specific dependencies across time.

#### R script

##### Example with simulated longitudinal data (i.e., for change-based thresholds: MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Use `data_longitudinal` created in Section 1 (PROM items only; scoring
direction aligned as necessary).

**Step 2 – Examine modification indices and residual correlations**

``` r
out_long$mod_summary
```

    $T1
             lhs op       rhs    mi    epc sepc.all
    113 item7.t1 ~~  item9.t1 1.337  0.079    0.146
    75  item1.t1 ~~  item4.t1 1.331  0.074    0.154
    77  item1.t1 ~~  item6.t1 1.273 -0.065   -0.143
    100 item4.t1 ~~  item8.t1 1.251  0.071    0.149
    117 item9.t1 ~~ item10.t1 1.199 -0.067   -0.136
    112 item7.t1 ~~  item8.t1 1.113 -0.061   -0.126
    111 item6.t1 ~~ item10.t1 0.986  0.065    0.120

    $T2
             lhs op      rhs    mi    epc sepc.all
    88  item2.t2 ~~ item9.t2 3.154 -0.093   -0.213
    79  item1.t2 ~~ item8.t2 2.123 -0.079   -0.178
    113 item7.t2 ~~ item9.t2 1.852  0.085    0.169
    92  item3.t2 ~~ item6.t2 1.612  0.086    0.145
    90  item3.t2 ~~ item4.t2 1.466  0.086    0.132
    112 item7.t2 ~~ item8.t2 1.364 -0.065   -0.132
    115 item8.t2 ~~ item9.t2 1.294  0.067    0.162

``` r
# Full modification-index results for T1 and T2:
mi_t1 <- out_long$T1$modification_indices
mi_t2 <- out_long$T2$modification_indices
head(mi_t1[, c("lhs", "op", "rhs", "mi", "epc", "sepc.all")], 10)
```

             lhs op       rhs    mi    epc sepc.all
    113 item7.t1 ~~  item9.t1 1.337  0.079    0.146
    75  item1.t1 ~~  item4.t1 1.331  0.074    0.154
    77  item1.t1 ~~  item6.t1 1.273 -0.065   -0.143
    100 item4.t1 ~~  item8.t1 1.251  0.071    0.149
    117 item9.t1 ~~ item10.t1 1.199 -0.067   -0.136
    112 item7.t1 ~~  item8.t1 1.113 -0.061   -0.126
    111 item6.t1 ~~ item10.t1 0.986  0.065    0.120
    82  item2.t1 ~~  item3.t1 0.953  0.067    0.119
    108 item6.t1 ~~  item7.t1 0.830  0.057    0.095
    76  item1.t1 ~~  item5.t1 0.810 -0.049   -0.110

``` r
# Optional: residual correlations for the T1 one-factor model
res_t1 <- lavaan::residuals(out_long$T1$fit, type = "cor")$cov
r_t1 <- res_t1[lower.tri(res_t1)]
```

**Step 3 – Calculate the percentage of absolute residual correlations
exceeding 0.1 and 0.2**

``` r
round(r_t1[abs(r_t1) > 0.1], 3)
```

    numeric(0)

``` r
100 * mean(abs(r_t1) > 0.1)
```

    [1] 0

``` r
round(r_t1[abs(r_t1) > 0.2], 3)
```

    numeric(0)

``` r
100 * mean(abs(r_t1) > 0.2)
```

    [1] 0

##### Example with simulated cross-sectional data (i.e., for state-based thresholds: PASS)

**Step 1 – Create simulated cross-sectional data**

Use `data_crosssectional` created in Section 1.

**Step 2 – Examine modification indices and residual correlations**

``` r
out_xsec$mod_summary
```

             lhs op      rhs    mi    epc sepc.all
    88  item2.t2 ~~ item9.t2 3.154 -0.093   -0.213
    79  item1.t2 ~~ item8.t2 2.123 -0.079   -0.178
    113 item7.t2 ~~ item9.t2 1.852  0.085    0.169
    92  item3.t2 ~~ item6.t2 1.612  0.086    0.145
    90  item3.t2 ~~ item4.t2 1.466  0.086    0.132
    112 item7.t2 ~~ item8.t2 1.364 -0.065   -0.132
    115 item8.t2 ~~ item9.t2 1.294  0.067    0.162

``` r
mi_xsec <- out_xsec$cross_sectional$modification_indices
res_xsec <- lavaan::residuals(out_xsec$cross_sectional$fit, type = "cor")$cov
r_xsec <- res_xsec[lower.tri(res_xsec)]
```

**Step 3 – Calculate the percentage of absolute residual correlations
exceeding 0.1 and 0.2**

``` r
round(r_xsec[abs(r_xsec) > 0.1], 3)
```

    numeric(0)

``` r
100 * mean(abs(r_xsec) > 0.1)
```

    [1] 0

``` r
round(r_xsec[abs(r_xsec) > 0.2], 3)
```

    numeric(0)

``` r
100 * mean(abs(r_xsec) > 0.2)
```

    [1] 0

#### Interpretation

Residual correlations should ideally be close to zero, indicating that
the associations between items are adequately explained by the
underlying latent construct. As a practical guideline, Terluin et
al. aimed for fewer than 5% of absolute residual correlations exceeding
0.1, while residual correlations exceeding 0.2 may warrant particular
attention\[5,7\]. Particular attention should be paid to clusters of
items showing consistently elevated residual correlations, as these may
indicate additional specific factors or local dependencies.

Importantly, isolated large residual correlations do not necessarily
invalidate the assumption of essential unidimensionality. Even when
conventional model fit indices suggest some degree of model misfit,
relatively small residual correlations without a systematic pattern may
support the assumption that PROM items predominantly measure a single
underlying construct. When substantial or clustered residual
correlations are identified, bifactor analysis may be considered to
assess the relative contributions of the general factor and additional
specific factors\[2,3\]. The interpretation should therefore focus on
whether the identified dependencies are sufficiently pronounced to
compromise essential unidimensionality.

#### Report

Report the percentage of absolute residual correlations exceeding 0.1
(and 0.2) in the manuscript.

### 3. Bifactor analysis

#### Description

When residual correlations indicate the presence of local dependencies
or additional dimensions, bifactor analysis can be used to further
evaluate (essential) unidimensionality
\[[2](#chapter3-ref-reise2012),[3](#chapter3-ref-rodriguez2016)\]. In a
bifactor model, all items load on a general factor representing the
underlying construct, while subsets of items may additionally load on
specific factors representing shared variance not explained by the
general factor. The general and specific factors are typically specified
as orthogonal (i.e., uncorrelated). This approach allows researchers to
determine whether item responses are predominantly explained by the
general factor, despite the presence of additional specific factors.

Several indices can be used to evaluate essential unidimensionality,
including explained common variance (ECV), omega hierarchical (ωH), and
the percentage of uncontaminated correlations (PUC)
\[[2](#chapter3-ref-reise2012)–[4](#chapter3-ref-reise2013)\]. ECV
represents the proportion of common variance explained by the general
factor relative to the total common variance explained by both general
and specific factors (i.e., proportion of the total reliable item-level
variances that is accounted by the respective factors). As such, ECV
provides an item-level indication of the relative dominance of the
general factor. ωH represents the proportion of variance in the total
PROM score that is attributable to the general factor, after accounting
for variance attributable to specific factors and measurement error.
Unlike ECV, ωH provides a score-level indicator of general factor
saturation (i.e., reliability of the general factor). PUC represents the
proportion of item correlations that are influenced only by the general
factor without contamination from specific factors. PUC provides
information about the extent to which item correlations may be affected
by multidimensionality and aids in the interpretation of ECV. Together,
these indices provide insight into the relative dominance of the general
factor and the potential influence of multidimensionality on the
interpretation of PROM scores.

#### R script

When specific factors are specified, the general and specific factors
are constrained to be orthogonal and `mim_dimen()` uses the
[`BifactorIndicesCalculator`](https://cran.r-project.org/web/packages/BifactorIndicesCalculator/index.html)
R package to compute the following bifactor indices: ECV, omega
hierarchical and PUC.

##### Example with simulated longitudinal data (i.e., for change-based thresholds: MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Use `data_longitudinal` created in Section 1.

**Step 2 – Specify general and specific factors, informed by item
content and modification indices**

Specify factors based on substantive evidence

The specific factors are specified for illustration purposes and they
should not be interpreted as findings from the simulated dataset.

``` r
# Install BifactorIndicesCalculator once if necessary:
# install.packages("BifactorIndicesCalculator")

out_bf <- mim_dimen(
  data_longitudinal,
  pair_by = "suffix",
  t1_suffix = "\\.t1",
  t2_suffix = "\\.t2",
  specific_factors = list(
    T1 = list(
      S1 = c("item1.t1", "item2.t1"),
      S2 = c("item6.t1", "item7.t1", "item8.t1")
    ),
    T2 = list(
      S1 = c("item1.t2", "item2.t2"),
      S2 = c("item6.t2", "item7.t2", "item8.t2")
    )
  )
)
```

    Warning: Doublet 'S1': loadings constrained equal for identification.
    Warning: Doublet 'S1': loadings constrained equal for identification.

    Warning: lavaan->lav_model_vcov():  
       The variance-covariance matrix of the estimated parameters (vcov) does not 
       appear to be positive definite! The smallest eigenvalue (= 9.060615e-19) 
       is close to zero. This may be a symptom that the model is not identified.

    Warning: lavaan->lav_object_post_check():  
       some estimated ov variances are negative

    Warning: T1: model status is 'inadmissible'; bifactor indices will not be
    calculated.

    Warning: T1: No valid bifactor models are found; ECV, OmegaH, and PUC are NA.

    Warning: lavaan->lav_model_vcov():  
       The variance-covariance matrix of the estimated parameters (vcov) does not 
       appear to be positive definite! The smallest eigenvalue (= -2.493568e-18) 
       is smaller than zero. This may be a symptom that the model is not 
       identified.


    --- T1 ---

    [1] Model syntax
    F1 =~ item1.t1 + item2.t1 + item3.t1 + item4.t1 + item5.t1 + item6.t1 + item7.t1 + item8.t1 + item9.t1 + item10.t1
    S1 =~ s1*item1.t1 + s1*item2.t1
    S2 =~ item6.t1 + item7.t1 + item8.t1
    F1 ~~ 0*S1
    F1 ~~ 0*S2
    S1 ~~ 0*S2

    [2] Model fit indices
       CFI   TLI RMSEA  SRMR
    T1   1 1.009     0 0.028

    [3] Modification indices
          lhs op      rhs    mi    epc sepc.all
     item1.t1 ~~ item6.t1 1.564 -0.075   -0.169
     item1.t1 ~~ item4.t1 1.361  0.076    0.162
           S2 =~ item2.t1 1.218  0.000    0.000
     item2.t1 ~~ item8.t1 1.218 -0.064    0.000
     item4.t1 ~~ item8.t1 1.092  0.067    0.000
           S2 =~ item4.t1 1.092  0.000    0.000
           S1 =~ item6.t1 1.079 -0.327   -0.327

    --- T2 ---

    [1] Model syntax
    F2 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2
    S1 =~ s1*item1.t2 + s1*item2.t2
    S2 =~ item6.t2 + item7.t2 + item8.t2
    F2 ~~ 0*S1
    F2 ~~ 0*S2
    S1 ~~ 0*S2

    [2] Model fit indices
       CFI   TLI RMSEA  SRMR
    T2   1 1.008     0 0.028

    [3] Modification indices
          lhs op      rhs    mi    epc sepc.all
           S2 =~ item1.t2 3.478 -0.282   -0.282
     item1.t2 ~~ item8.t2 3.132 -0.098   -0.258
     item2.t2 ~~ item9.t2 2.712 -0.087   -0.202
           S2 =~ item9.t2 1.876  0.222    0.222
     item3.t2 ~~ item4.t2 1.585  0.090    0.139
     item3.t2 ~~ item6.t2 1.517  0.085    0.142
     item7.t2 ~~ item9.t2 1.338  0.074    0.150

    [4] Bifactor indices
         ECV OmegaH   PUC
    T2 0.964  0.859 0.911

Step 3 – Examine ECV, omega hierarchical and PUC

``` r
out_bf$bifactor_summary
```

         ECV OmegaH   PUC
    T1    NA     NA    NA
    T2 0.964  0.859 0.911

##### Example with simulated cross-sectional data (i.e., for state-based thresholds: PASS)

**Step 1 – Create simulated cross-sectional data**

Use `data_crosssectional` created in Section 1.

**Step 2 – Specify the specific factors**

Specify factors based on substantive evidence

The specific factors are specified for illustration purposes and they
should not be interpreted as findings from the simulated dataset.

``` r
out_bf_xsec <- mim_dimen(
  data_crosssectional,
  xsec = TRUE,
  specific_factors = list(
    S1 = c("item1.t2", "item2.t2"),
    S2 = c("item6.t2", "item7.t2", "item8.t2")
  )
)
```

    Warning: Doublet 'S1': loadings constrained equal for identification.

    Warning: lavaan->lav_model_vcov():  
       The variance-covariance matrix of the estimated parameters (vcov) does not 
       appear to be positive definite! The smallest eigenvalue (= -2.493568e-18) 
       is smaller than zero. This may be a symptom that the model is not 
       identified.


    --- Cross-sectional ---

    [1] Model syntax
    F1 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2
    S1 =~ s1*item1.t2 + s1*item2.t2
    S2 =~ item6.t2 + item7.t2 + item8.t2
    F1 ~~ 0*S1
    F1 ~~ 0*S2
    S1 ~~ 0*S2

    [2] Model fit indices
      CFI   TLI RMSEA  SRMR
    1   1 1.008     0 0.028

    [3] Modification indices
          lhs op      rhs    mi    epc sepc.all
           S2 =~ item1.t2 3.478 -0.282   -0.282
     item1.t2 ~~ item8.t2 3.132 -0.098   -0.258
     item2.t2 ~~ item9.t2 2.712 -0.087   -0.202
           S2 =~ item9.t2 1.876  0.222    0.222
     item3.t2 ~~ item4.t2 1.585  0.090    0.139
     item3.t2 ~~ item6.t2 1.517  0.085    0.142
     item7.t2 ~~ item9.t2 1.338  0.074    0.150

    [4] Bifactor indices
        ECV OmegaH   PUC
    1 0.964  0.859 0.911

**Step 3 – Examine ECV, omega hierarchical and PUC**

``` r
out_bf_xsec$bifactor_summary
```

        ECV OmegaH   PUC
    1 0.964  0.859 0.911

#### Interpretation

Higher values of ECV, ωH, and PUC generally provide stronger support for
essential unidimensionality. Commonly suggested guidelines include ECV
\>0.6, ωH \> 0.8, and PUC \>0.8
\[[4](#chapter3-ref-reise2013),[5](#chapter3-ref-terluin2021)\].
However, these thresholds should not be interpreted as strict criteria,
as the impact of multidimensionality depends on the combined values of
these indices. In particular, a high PUC may indicate that a
unidimensional model can provide sufficiently unbiased parameter
estimates even when ECV is relatively low.

Importantly, adequate overall model fit of a bifactor model does not
necessarily establish essential unidimensionality. The interpretation
should primarily focus on the relative strength of the general factor
compared with the specific factors, rather than on model fit alone. When
the general factor accounts for most of the common variance and
contributes substantially to the reliability of the total score, the
PROM may be considered essentially unidimensional despite the presence
of minor specific factors. Conversely, when specific factors explain a
substantial proportion of the variance, the assumption of essential
unidimensionality may be questionable, and the use of unidimensional
estimated methods should be reconsidered.

#### Report

Report the obtained bifactor indices (i.e., ECV, ωH, and PUC) in the
manuscript.

### References

1\.

Hu L., Bentler P.M. Cutoff criteria for fit indexes in covariance
structure analysis: Conventional criteria versus new alternatives.
*Structural Equation Modeling: A Multidisciplinary Journal* 1999 6:1–55

2\.

Reise S.P. Invited paper: The rediscovery of bifactor measurement
models. *Multivariate Behav Res* 2012 47(5):667–696

3\.

Rodriguez A., Reise S.P., Haviland M.G. Evaluating bifactor models:
Calculating and interpreting statistical indices. *Psychol Methods* 2016
21(2):137–150

4\.

Reise S.P., Scheines R., Widaman K.F., Haviland M.G. Multidimensionality
and structural coefficient bias in structural equation modeling: A
bifactor perspective. *Educ Psychol Meas* 2013 73:5–26

5\.

Terluin B., Hoff A., Falgaard Eplov L. Assessing measurement equivalence
of the danish and dutch four-dimensional symptom questionnaire using
differential item and test functioning analysis. *Scand J Public Health*
2021 49(4):479–486

6\.

Eekhout I., Terluin B., Pua Y.H. [MiCT: Minimal important change and
threshold estimation](https://github.com/yhpua/MiCT). 2026

7\.

Terluin B., Smits N., Brouwers E.P., Vet H.C. de. The four-dimensional
symptom questionnaire (4DSQ) in the general population: Scale structure,
reliability, measurement invariance and normative data: A
cross-sectional survey. *Health Qual Life Outcomes* 2016 14(1):130

8\.

Terluin B., Koopman J.E., Hoogendam L., Griffiths P., Terwee C.B.,
Bjorner J.B. Estimating meaningful thresholds for multi-item
questionnaires using item response theory. *Qual Life Res* 2023
32(6):1819–1830

9\.

Rosseel Y. Lavaan: An r package for structural equation modeling.
*Journal of Statistical Software* 2012 48:1–36

10\.

Revelle W. [Psych: Procedures for psychological, psychometrix, and
personality research (r package version
2.6.9)](https://CRAN.R-project.org/package=psych). 2026

## Chapter 4 – Estimating thresholds for multi-item measures using (longitudinal) Confirmatory Factor Analysis (CFA)

### Description

The longitudinal confirmatory factor analysis (LCFA) method is an
anchor-based approach for estimating change-based thresholds (i.e.,
minimal important change (MIC) and substantial clinical benefit (SCB))
using multi-item measures (MIMs). This method uses a latent variable
model to estimate meaningful within-person change while accounting for
measurement error \[[1](#chapter4-ref-terluin2024)\]. The method
incorporates the individual PROM item scores at baseline and follow-up,
together with a transition rating (i.e., anchor), into a single CFA
model. The PROM items are used to estimate the underlying latent
construct at both time points, while the transition rating serves as an
indicator of meaningful change between these time points. The threshold
parameter of the transition rating is used to identify the threshold on
the latent change scale, which is subsequently converted into a change
score on the original PROM scale.

Simulation studies have demonstrated that the LCFA method provides
accurate threshold estimates across varying sample characteristics, with
performance comparable to longitudinal item response theory (LIRT), but
with substantially lower computational demands
\[[1](#chapter4-ref-terluin2024)\]. Furthermore, more recent simulation
studies have demonstrated that both the LCFA and LIRT method provide
accurate and precise estimates even in the presence of substantial
present state bias (PSB), provided that the factor loadings of the
transition anchor are freely estimated
\[[2](#chapter4-ref-terluin2024a)\]. An advantage of the LCFA approach
is that it allows greater flexibility in specifying model extensions,
such as correlated residuals between corresponding items across time
points. Consequently, the unconstrained LCFA method is recommended for
estimating change-based thresholds, irrespective of the degree of PSB.

For estimating state-based thresholds (i.e., patient acceptable symptom
state (PASS)), an analogous cross-sectional CFA approach can be used,
which is based on Terluin et al. (2023)
\[[3](#chapter4-ref-terluin2023)\] and Terluin et al. (2024)
\[[1](#chapter4-ref-terluin2024)\]. This method incorporates the PROM
items at follow-up and a state anchor into a one-factor CFA model,
analogous to the IRT difficulty method. Similar to LCFA, cross-sectional
CFA provides accurate threshold estimates with substantially greater
modeling flexibility and lower computational demands than its IRT
counterpart.

### Assumptions and limitations

(Essential) unidimensionality and longitudinal measurement invariance

The (L)CFA method assumes that the PROM measures a predominantly single
underlying construct (i.e., essential unidimensionality). This
assumption should be evaluated before applying the method, as described
in Supplementary Materials [Chapter 3](#sec-chapter-3). Furthermore,
longitudinal measurement invariance is required, meaning that the PROM
items should measure the same underlying construct in a comparable
manner at baseline and follow-up.

Handling differences in observed response levels across time points

The current `mic_lcfa()` implementation offers two approaches to
differences in observed response categories across time. By default,
`auto_equalize = TRUE` applies `equalize_levels()` to collapse paired
item categories consistently, ensuring that each item has the same
observed response levels at both occasions. Alternatively,
`auto_equalize = FALSE` retains the original response categories,
constrains thresholds corresponding to shared categories, and leaves
unmatched thresholds unconstrained. This latter approach avoids
collapsing response categories; it does not, by itself, establish
longitudinal measurement invariance.

Model fit

Adequate model fit is essential for obtaining credible (L)CFA-based
threshold estimates. Therefore, the fit of the final (L)CFA model,
including both the PROM items and the anchor, should be evaluated using
conventional fit indices, including the comparative fit index (CFI),
Tucker-Lewis index (TLI), root mean square error of approximation
(RMSEA), and standardized root mean square residual (SRMR). Poor model
fit may indicate violations of the underlying model assumptions, such as
local dependencies, multidimensionality, or longitudinal measurement
non-invariance, potentially compromising the validity of the estimated
thresholds. If adequate model fit cannot be established, (L)CFA-based
threshold estimation is not recommended.

Sample size

The (L)CFA method requires a sufficiently large sample to obtain
reliable parameter estimates and ensure model convergence. Simulation
studies have shown that smaller sample sizes primarily reduce the
precision of the estimates and increase the risk of model
non-convergence, rather than introducing systematic bias. Approximately
125 participants may serve as a pragmatic planning reference for LCFA,
because this was the smallest sample size examined in the available
simulation study; fewer than 1% of simulated LCFA models failed to
converge properly at this sample size. This should not be interpreted as
an established minimum, and further simulation studies are needed to
examine sample-size requirements across different model structures, item
characteristics, and desired levels of precision. The required sample
size may nevertheless depend on the number of PROM items, their response
categories, and the complexity of the measurement model.

Multi-item measure

The (L)CFA method was originally developed for multi-item measures
(MIMs), using individual PROM items as indicators of the underlying
latent construct. However, the method has recently been extended to
single-item measures (SIMs), such as the Numeric Rating Scale, by
incorporating an auxiliary variable to enable identification of the
measurement model (see Supplementary Materials [Chapter
6](#sec-chapter-6)).

### R script

The LCFA method can be applied using the `mic_lcfa()` function from the
`MiCT` R package \[[4](#chapter4-ref-eekhout2026)\]. This function
estimates change-based thresholds (i.e., minimal important change (MIC)
and substantial clinical benefit (SCB)) using an LCFA model. The
cross-sectional CFA method can be applied using the `mim_threshold()`
function from the `MiCT` R package \[[4](#chapter4-ref-eekhout2026)\].
The examples below illustrate the estimation of change-based and
state-based thresholds using simulated longitudinal and cross-sectional
datasets, respectively.

The data should be organized in wide format, with each row representing
a participant and each column representing a PROM item or the anchor, as
illustrated in the simulated datasets. Here, data_longitudinal and
data_crosssectional represent the longitudinal and cross-sectional
datasets, respectively; the items represent the corresponding PROM items
at baseline (“\_t1”) and follow-up (“\_t2”), and “trat” represents the
dichotomized anchor. Importantly, for longitudinal analyses, the
corresponding PROM items at baseline and follow-up must be correctly
paired. By default, items are matched based on their column positions,
although matching by suffix is also possible (pair_by = “suffix”).

Before applying the (L)CFA method, anchor suitability and (essential)
unidimensionality should be assessed as described in Supplementary
Materials [Chapters 2](#sec-chapter-2) and [3](#sec-chapter-3),
respectively.

#### Worked example for estimating change-based thresholds (i.e., MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the PROM items and anchor to ensure
a consistent scoring direction (i.e., higher scores indicate a better
function or symptom state).

``` r
library(MiCT)
library(lavaan)
```

    This is lavaan 0.6-18
    lavaan is FREE software! Please report any bugs.

``` r
set.seed(123)
sim <- simdat(N=500)

data_longitudinal <- sim$datw[, c(sim$item_names$t1_items , sim$item_names$t2_items, "trat")]

colnames(data_longitudinal) <- paste(c(paste0("item", 1:10, ".t1"), paste0("item", 1:10, ".t2"), paste("trat")))
```

**Step 2 - Assess the suitability of the anchor**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 - Assess for (essential) unidimensionality of the multi-item
PROM**

See Chapter 3

R script is provided in Supplementary Materials [Chapter
3](#sec-chapter-3)

**Step 4 – Perform the LCFA and extract the model fit indices**

``` r
change_based_threshold <- mic_lcfa(
  mydat = data_longitudinal,  # Name of the dataset
  trt = "trat",      # Name of the anchor
  trt_cut = 1,      # Cutpoint used to dichotomize the anchor
  auto_equalize = TRUE,    # If TRUE, item levels are equalized
  pair_by = "suffix",    # Pairing method for items at two time points
  t1_suffix = "\\.t1",    # Suffix identifying items at t1
  t2_suffix = "\\.t2",    # Suffix identifying items at t2
  min_resp = 5,      # Minimum number of response category items
  score_method = "cfa",    # Method to map the latent MIC to PROM score
  B = 500,        # Number of bootstrap samples for 95% CI
  return_prepared = TRUE,  # Returns prepared data, model, and bootstrap
  print_model = TRUE,    # Prints the generated lavaan model
  verbose = TRUE      # Prints progress messages
)
```

    [1] Model syntax

    # Factors
    F1 =~ a1*item1.t1 + a2*item2.t1 + a3*item3.t1 + a4*item4.t1 + a5*item5.t1 + a6*item6.t1 + a7*item7.t1 + a8*item8.t1 + a9*item9.t1 + a10*item10.t1 + f1*trat
    F2 =~ a1*item1.t2 + a2*item2.t2 + a3*item3.t2 + a4*item4.t2 + a5*item5.t2 + a6*item6.t2 + a7*item7.t2 + a8*item8.t2 + a9*item9.t2 + a10*item10.t2 + f2*trat

    # Correlated errors over time
    item1.t1 ~~ item1.t2
    item2.t1 ~~ item2.t2
    item3.t1 ~~ item3.t2
    item4.t1 ~~ item4.t2
    item5.t1 ~~ item5.t2
    item6.t1 ~~ item6.t2
    item7.t1 ~~ item7.t2
    item8.t1 ~~ item8.t2
    item9.t1 ~~ item9.t2
    item10.t1 ~~ item10.t2

    # Thresholds
    item1.t1 + item1.t2 | b1_1*t1 + b1_2*t2 + b1_3*t3
    item2.t1 + item2.t2 | b2_1*t1 + b2_2*t2 + b2_3*t3
    item3.t1 + item3.t2 | b3_1*t1 + b3_2*t2 + b3_3*t3
    item4.t1 + item4.t2 | b4_1*t1 + b4_2*t2 + b4_3*t3
    item5.t1 + item5.t2 | b5_1*t1 + b5_2*t2 + b5_3*t3
    item6.t1 + item6.t2 | b6_1*t1 + b6_2*t2 + b6_3*t3
    item7.t1 + item7.t2 | b7_1*t1 + b7_2*t2 + b7_3*t3
    item8.t1 + item8.t2 | b8_1*t1 + b8_2*t2 + b8_3*t3
    item9.t1 + item9.t2 | b9_1*t1 + b9_2*t2 + b9_3*t3
    item10.t1 + item10.t2 | b10_1*t1 + b10_2*t2 + b10_3*t3
    trat | thr.trt*t1

    # Variances/covariances
    F1 ~~ 1*F1
    F2 ~~ NA*F2
    F1 ~~ NA*F2
    item1.t2 ~~ NA*item1.t2
    item2.t2 ~~ NA*item2.t2
    item3.t2 ~~ NA*item3.t2
    item4.t2 ~~ NA*item4.t2
    item5.t2 ~~ NA*item5.t2
    item6.t2 ~~ NA*item6.t2
    item7.t2 ~~ NA*item7.t2
    item8.t2 ~~ NA*item8.t2
    item9.t2 ~~ NA*item9.t2
    item10.t2 ~~ NA*item10.t2

    # Means/intercepts
    F1 ~ 0*1
    F2 ~ NA*1

    # Derived parameters
    psb := (f1/f2) + 1
    b_param := thr.trt/f2


    [2] Model fit indices
     CFI   TLI RMSEA  SRMR
       1 0.999 0.005 0.035

    [3] Modification indices
          lhs op      rhs     mi    epc sepc.all
           F1 =~ item5.t2 10.351 -0.129   -0.101
           F2 =~ item5.t1  7.998  0.118    0.089
           F2 =~ item6.t1  7.031  0.103    0.083
           F1 =~ item4.t2  6.949  0.110    0.082
           F2 =~ item8.t1  5.489 -0.103   -0.071
     item1.t1 ~~ item5.t2  5.283 -0.213   -0.239
     item7.t1 ~~ item9.t1  4.941 -0.183   -0.183

    [4] MIC estimation
    Present-state bias: -0.061 
    MIC theta: 0.398 
    Score method: cfa 
    MIC expected test score: 2.606 
    Bootstrap 95% CI
    1.902 to 3.469 

``` r
# Model convergence
lavInspect(change_based_threshold$fit_lcfa, "converged")
```

    [1] TRUE

``` r
# Check for improper model solutions
lavInspect(change_based_threshold$fit_lcfa, "post.check")
```

    [1] TRUE

``` r
# Model fit indices
fitMeasures(change_based_threshold$fit_lcfa, fit.measures = c("cfi.scaled", "tli.scaled", "rmsea.scaled", "srmr"))
```

      cfi.scaled   tli.scaled rmsea.scaled         srmr 
           1.000        0.999        0.005        0.035 

``` r
# Present state bias
change_based_threshold$psb
```

    [1] -0.06109092

**Step 5 - Extract the state-based threshold and corresponding 95%
confidence interval**

``` r
# Threshold estimate
change_based_threshold$MIC.ets.cfa
```

    [1] 2.605668

``` r
# 95% confidence interval
change_based_threshold$MIC_CI_cfa
```

        2.5%    97.5% 
    1.901751 3.468728 

#### Worked example for estimating state-based thresholds (i.e., PASS)

**Step 1 – Create simulated cross-sectional data**

Check score direction

If necessary, reverse the coding of the PROM items and anchor to ensure
a consistent scoring direction (i.e., higher scores indicate a better
function or symptom state).

``` r
library(MiCT)
library(lavaan)
set.seed(123)
sim <- simdat(N=500)

data_crosssectional <- sim$datw[, c(sim$item_names$t2_items, "trat")]

colnames(data_crosssectional) <- paste(c(paste0("item", 1:10, ".t2"), paste("trat")))
```

**Step 2 - Assess the suitability of the anchor**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 - Assess for (essential) unidimensionality of the multi-item
PROM**

See Chapter 3

R script is provided in Supplementary Materials [Chapter
3](#sec-chapter-3)

**Step 4 – Perform the CFA and extract the model fit indices**

``` r
state_based_threshold <- mim_threshold(
  mydata = data_crosssectional,  # Name of dataset
  var_formula = trat ~ .,   # Use all items except anchor as items
  anchor_cut = 1,       # Cutpoint used to dichotomize anchor
B = 500,        # Number of bootstrap samples for 95% CI
report_every = 100,    # Print progress during bootstrapping
verbose = TRUE      # Print item names and generated model
)

# Extract details from the mim_threshold function
details <- mim_threshold_details(state_based_threshold)

# Model convergence
lavInspect(details$fit, "converged")
```

    [1] TRUE

``` r
# Check for improper model solutions
lavInspect(details$fit, "post.check")
```

    [1] TRUE

``` r
# Model fit indices
fitMeasures(details$fit, fit.measures = c("cfi.scaled", "tli.scaled", "rmsea.scaled", "srmr"))
```

      cfi.scaled   tli.scaled rmsea.scaled         srmr 
           0.994        0.993        0.029        0.032 

**Step 5 - Extract the state-based threshold and corresponding 95%
confidence interval**

``` r
# Threshold estimate
state_based_threshold$threshold
```

    [1] 18.838

``` r
# 95% confidence interval
state_based_threshold$ci
```

        2.5%    97.5% 
    16.97121 21.46459 

### Interpretation

The `mic_lcfa()` function returns change-based threshold estimates
(i.e., MIC and SCB) based on the LCFA method, together with their
corresponding 95% bootstrap confidence intervals when requested. The
estimated change-based threshold (i.e., MIC or SCB) represents the
magnitude of within-person change on the original PROM scale
corresponding to a patient-perceived minimal of substantial improvement,
respectively. The `mim_threshold()` function returns state-based
threshold estimates (i.e., PASS) based on the CFA method, together with
their corresponding 95% bootstrap confidence intervals when requested.
The estimated state-based threshold (i.e., PASS) represents the PROM
score corresponding to a patient-perceived acceptable symptom state.

Before interpreting the estimated thresholds, several methodological
prerequisites and assumptions should be considered. First, a suitable
anchor and (essential) unidimensionality of the PROM are fundamental
prerequisites for the multi-item estimation methods discussed in this
review. If the anchor is unsuitable or (essential) unidimensionality
cannot be established, threshold estimation is not recommended. In
addition, the (L)CFA method assumes adequate model fit for obtaining
credible threshold estimates, which should be evaluated using
conventional fit indices. Conventional criteria for good model fit
include CFI \>0.95, TLI \>0.95, RMSEA \<0.06, and SRMR \<0.085. If
adequate model fit cannot be established, (L)CFA-based threshold
estimation is not recommended.

### Report

Report the following information in the manuscript
\[[5](#chapter4-ref-carrascolabra2022),[6](#chapter4-ref-terwee2021)\]:

Sample characteristics (e.g., number of participants, relevant
participant characteristics, treatment, and duration of follow-up).

Characteristics of the PROM (e.g., instrument, domain, score range, and
scoring direction), including descriptive statistics for baseline,
follow-up, and changes scores, as applicable.

The anchor question (including response options) used to estimate the
CIOV threshold, the timing of its administration, and how responses were
dichotomized

The proportion of patients classified as improved and not improved (MIC
and SCB) or in an acceptable and unacceptable symptom state (PASS)
according to the anchor

Anchor suitability assessments (see Supplementary Materials [Chapter
2](#sec-chapter-2))

(Essential) unidimensionality assessments (see Supplementary Materials
[Chapter 3](#sec-chapter-3))

Model fit indices of the (L)CFA model

Estimated threshold and its corresponding 95% confidence interval

### References

1\.

Terluin B., Trigg A., Fromy P., Schuller W., Terwee C.B., Bjorner J.B.
Estimating anchor-based minimal important change using longitudinal
confirmatory factor analysis. *Qual Life Res* 2024 33(4):963–973

2\.

Terluin B., Fromy P., Trigg A., Terwee C.B., Bjorner J.B. Effect of
present state bias on minimal important change estimates: A simulation
study. *Qual Life Res* 2024 33(11):2963–2973

3\.

Terluin B., Koopman J.E., Hoogendam L., Griffiths P., Terwee C.B.,
Bjorner J.B. Estimating meaningful thresholds for multi-item
questionnaires using item response theory. *Qual Life Res* 2023
32(6):1819–1830

4\.

Eekhout I., Terluin B., Pua Y.H. [MiCT: Minimal important change and
threshold estimation](https://github.com/yhpua/MiCT). 2026

5\.

Carrasco-Labra A., Devji T., Qasim A., al et. Serious reporting
deficiencies exist in minimal important difference studies: Current
state and suggestions for improvement. *J Clin Epidemiol* 2022 150:25–32

6\.

Terwee C.B., Peipert J.D., Chapman R., al et. Minimal important change
(MIC): A conceptual clarification and systematic review of MIC estimates
of PROMIS measures. *Qual Life Res* 2021 30(10):2729–2754

7\.

Hu L., Bentler P.M. Cutoff criteria for fit indexes in covariance
structure analysis: Conventional criteria versus new alternatives.
*Structural Equation Modeling: A Multidisciplinary Journal* 1999 6:1–55

## Chapter 5 – Estimating thresholds for multi-item measures using improved adjusted predictive modeling (iapm)

### Description

The improved adjusted predictive modeling (IAPM) method extends the
original predictive modeling (PM) and adjusted predictive modeling (APM)
approaches by accounting for imbalances in the proportion of improved
patients (classified according to the anchor) and imperfect anchor
reliability. The method uses information on the log-odds of improvement,
the variability of PROM scores, and their association with the anchor to
estimate clinically important thresholds. Anchor reliability is
estimated separately using confirmatory factor analysis (CFA)
\[[1](#chapter5-ref-terluin2022a)\] and incorporated into the IAPM
calculation. Unlike the (L)CFA method, which estimates the threshold on
a latent scale and subsequently converts it to the original PROM scale,
the IAPM method estimates the threshold directly on the observed PROM
score metric.

Simulation studies have demonstrated that the IAPM method provides
accurate estimates across varying proportions of improved patients and
anchor reliabilities, particularly when the proportion improved is
between 0.3 and 0.71. Although originally developed for estimating
change-based thresholds (i.e., minimal important change (MIC) and
substantial clinical benefit (SCB)), the IAPM approach can also be
applied to estimate state-based thresholds (i.e., PASS) by using the
PROM score at follow-up and a corresponding state anchor instead of the
PROM change score and a transition anchor.

### Assumptions and limitations

(Essential) unidimensionality and longitudinal measurement invariance

The IAPM method assumes that the PROM measures a predominantly single
underlying construct (i.e., essential unidimensionality). This
assumption should be evaluated before applying the method, as described
in Supplementary Materials [Chapter 3](#sec-chapter-3).

Approximately normally distributed PROM scores

While the IAPM method has been shown to provide precise estimates
independent of unequal group sizes and anchor reliability, the method
assumes that the PROM scores at baseline and follow-up are approximately
normally distributed. This assumption should be visually checked using
histograms and Q-Q plots before applying the IAPM method.

Present state bias

For change-based thresholds, a limitation of the IAPM method is that its
performance may be influenced by present state bias (PSB)
\[[2](#chapter5-ref-terluin2024a)\], which occurs when patients’
retrospective assessments of change are influenced disproportionately by
their current health state rather than their actual change since
baseline. Simulation studies have shown that increasing PSB did not
substantially increase bias in IAPM-based estimates, but reduced their
precision, particularly at PSB levels higher than 0.4. As such, PSB
should be evaluated before applying the IAPM method (see Supplementary
Materials [Chapter 2](#sec-chapter-2)). The IAPM method is considered a
feasible approach when PSB is limited (i.e., \<0.4), whereas alternative
methods that are less sensitive to PSB may be preferable when it is
substantial.

Multi-item measure

The IAPM method was originally developed for multi-item measures (MIMs;
i.e., questionnaires comprising a set of two or more related questions
designed to measure one underlying construct), as individual PROM items
are required in the conventional CFA approach to estimate anchor
reliability. However, by incorporating an auxiliary variable correlated
with the PROM of interest into the CFA model, the IAPM method can also
be applied to single-item measures (SIMs; i.e., questionnaires
consisting of a single item designed to measure one underlying
construct) \[[3](#chapter5-ref-terluin2026)\], such as a numeric rating
scale (see Supplementary Materials [Chapter 6](#sec-chapter-6)).

### R script

The IAPM method can be applied using the `mic_iapm()` function from the
`MiCT` R package \[[4](#chapter5-ref-eekhout2026)\]. This function
provides estimates based on the original predictive modeling (PM)
\[[5](#chapter5-ref-terluin2015)\], adjusted predictive modeling (APM)
\[[6](#chapter5-ref-terluin2017)\], and improved APM (IAPM) methods
\[[1](#chapter5-ref-terluin2022a)\], with optional bootstrap confidence
intervals. Although originally developed for the estimation of
change-based thresholds (i.e., MIC and SCB), the function can also be
used to estimate state-based thresholds (i.e., PASS). For PASS, supply
the cross-sectional PROM score at follow-up as `mypred` and the
corresponding dichotomized state anchor as `anchor`. The examples below
illustrate the estimation of change-based and state-based thresholds
using simulated longitudinal and cross-sectional datasets, respectively.

The data should be organized in wide format, with each row representing
a participant and each column representing a PROM item or the anchor, as
illustrated in the simulated datasets. Here, data_longitudinal and
data_crosssectional represent the longitudinal and cross-sectional
datasets, respectively; the items represent the corresponding PROM items
at baseline (“\_t1”) and follow-up (“\_t2”), and “trat” represents the
dichotomized anchor. Importantly, for longitudinal analyses,
corresponding PROM items at baseline and follow-up must be correctly
paired when estimating anchor reliability using CFA. By default, items
are matched based on their column positions, although matching by suffix
is also possible (pair_by = “suffix”).

For longitudinal analyses, the total PROM scores at baseline
(“score_t1”) and follow-up (“score_t2”), as well as the change score
between these time points (“change”) should be calculated and included
in the dataset. For cross-sectional analyses, only the total PROM score
at follow-up (“score_t2”) is required. Importantly, the CFA model used
to estimate anchor reliability should include the individual PROM items
and the anchor, but not the derived total or change scores. The
subsequent IAPM calculation requires the relevant observed PROM score
(i.e., change score or follow-up score), the dichotomized anchor, and
the estimated anchor reliability.

Before applying the IAPM method, anchor suitability and (essential)
unidimensionality should be assessed as described in Supplementary
Materials [Chapters 2](#sec-chapter-2) and [3](#sec-chapter-3),
respectively. In addition, the distribution of the relevant PROM scores
should be examined, and PSB should be evaluated for change-based
analyses. Finally, anchor reliability should be estimated using the
`tr_reliability()` function and subsequently incorporated into the
`mic_iapm()` function.

#### Worked example for estimating change-based thresholds (i.e., MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
library(lavaan)
set.seed(123)
sim <- simdat(N=200, add_change = TRUE)

data_longitudinal <- sim$datw[, c(sim$item_names$t1_items, sim$item_names$t2_items, "trat", "score_t1", "score_t2", "change")]

colnames(data_longitudinal) <- paste(c(paste0("item", 1:10, ".t1"), paste0("item", 1:10, ".t2"), paste("trat"), paste("score_t1"), paste("score_t2"), paste("change")))
```

**Step 2 - Assess the suitability of the anchor (including reliability
and PSB)**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 - Assess for (essential) unidimensionality of the multi-item
PROM**

See Chapter 3

R script is provided in Supplementary Materials [Chapter
3](#sec-chapter-3)

**Step 4 - Assess if the PROM scores are approximately normally
distributed**

``` r
# Histograms of PROM scores
hist(data_longitudinal$score_t1)
```

![](data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAABUAAAAPACAMAAADDuCPrAAAA/1BMVEUAAAAAADoAAGYAOjoAOmYAOpAAZmYAZrY6AAA6ADo6OgA6Ojo6OmY6OpA6Zjo6ZmY6ZpA6ZrY6kJA6kNtmAABmADpmOgBmOjpmOmZmZjpmZmZmZpBmkLZmkNtmtrZmtttmtv+QOgCQOjqQZjqQZmaQkDqQkGaQkJCQkLaQkNuQtpCQtraQttuQtv+Q29uQ2/+2ZgC2Zjq2kDq2kGa2kJC2kLa2tma2tpC2tra2ttu225C227a229u22/+2/9u2///T09PbkDrbkGbbtmbbtpDbtrbbttvb25Db27bb29vb2//b/7bb/9vb////tmb/25D/27b/29v//7b//9v///8NBTI3AAAACXBIWXMAAB2HAAAdhwGP5fFlAAAgAElEQVR4nO3dfWNT15bfcSmB4gGmIUNKGodbYLiduW3oxFzaidNCMw6kA5nBmMjv/7VUR0fSedrb3traS2uv5e/nj3vB2NJPe2v9ooej49klACDLTDsAAFhFgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKVGPxbHb7o3YI7IACBapBgVpDgYr4dDSbzeY/hv7+xzfDfwp6+yfReAUsXt1tbsf9/xad95Plv8/uXH0pu9/OpOXb4/J2SdTdwsxUox979+1staYvdr0cIeO1OFum++IXnSy1okBF7Feg7x7NHgoH3NfqBjXiD5iuL9Cc2ylboLslKlugnx7NNm692fWSBEzWYpWWAh2iQEXsU6AXz5ffUHmBrm7E7OqGvK5A826nZIHumqhogZ4fzToFb2CmwFqsbi4FOkSBitinQFf308oL9Hw76vGg1xVo3u2ULNBdE5Us0E/9/rzqgf2BTNfibEaBTlGgIq4o0GtZKNCzzcOkRfx7bBRoX36BZurdmNVl3Xr9bHb7n1dF9XSPiy1hvBaLlzMKNIACFXEjCvSaR0kU6LW6G7N+fXH1LvzZvhdbwmgtLjYv0FKgQxSoCAqUAk3Q3ZjVHeRhexjTp7+5/5fXe1xqEYO1WL0gSoGGUKAikl8DffddczTQ7N6D9aEr3YuL3bO498+b7/nywfDolnffLi/zy8cf28tejfFZe6f/9W77D0ufX91bPdm+/3hTdifttS9W/7A+YGZ1+My9x7E+HF9/P+O0PlYX9uWTj8N6GQeZ3s5p1KBxgU4X53w9+u+fLxdm/qD/hnZgzbaXN0rU/0/Estb6T6oDt7CXKn7101sYLtDhco7uIK12+5Z79nv/q9O1mN4j2lzjnxwZrUX3liEFOkaBikgs0P47B7e68RsUS//olm4y2pleXdK4QF92P/1rd/nz9TF9bYH+2jsKafvsLPy4bnr9VxXo9sJuvekX6CTI5HYGogYNCzS0OG2DbYN0DymDa7ZzgQZv4aRAA1cfuIWjp/C3P44LdHoHWeV51X356+23h9Zico+4eBb4yYlQgc4fv23+SoEOUaAi0gp0cORK+7VJsZz1v2U7jb3HBPP/PizQe+2Xmzt66GdXBXqv++rtf+1ChIYjcBlXFGhv4Od3u3+fXsj4doZvZsCgQIM/tbror44mXw+v2a4FGr6F4wINXH0oa/dj7VXcfj0s0MAd5LL3H4JZL2N4Lcb3iMF7/fGXYAIFunwofb65FHQoUBFJBdp/ZrS5Q4+L5Xz4LevBGI5QoyvQ7htHR8a0d/2T8U8Gxq4ndP3xAo3kCgQZ3c5g1KDBoZPB+OOvri8tkm3HAr3uUqJXH7yFvR/b7l2v1kJ3kOkWhm91+9XRPWJ0gdGXb8cF+p9WT/8p0AAKVMRoXFrjAm3vkP+0/NPnl5v76uXw5fv2Hj9v7r9vj7rLaO/gt/6pe0I5LtDm+9ojY95svql3uMzy+dvvl4u/rr/31uvNpU8ek0SuP/YmUhugeQK5eap4Z3ud4yCD2xn+jpBe51y5OKsU7466dY2sWew40EiBRm7htEDHVx+8hZMb07j/YrOu4TtIewW332wuf1VpkbUI3SPmTz5uDkq64lipwBtqFGgABSoiqUDP+g3y5fc/rF/WnxTLerzbGWlmuh3owQOrfoGuX9yaHKXdDXLv6fymJc6C0xG+/liB9nOtL/xONEj/dka+I2R86OQ03HnvVp1veyK2ZrsVaOQWTgt0fPXhWxh5PXy+3sHwHeSku/z2Zx7G1yJ6j7i87lgpCjQNBSoivUDnkzNHjItlezc+31zIoGTav/QKdNtri9/+fO9O73K6Al1Pwdmsu5zgdESuP1agsVzBIIMRDX9HyPgVkGm4896t6r4nlm23Ak24lPDVh29h7LPw/VUe30EGP3Ny7/sfPlyxFsN7xHmvNK/7YDsFmoYCFZFUoJtv+vL7n/tV1LvrDu+y7Rw/HH25/WqvQAPlMy7Q271HOOvLCR6pGrn+WIHGcgWDRI66TC/QWLhez4+/Gsi2W4EmXEr46sO3cHhIweLt3e19ZXUdwTtIsMZiazG8Rwz+k/UssN89FGgaClRE0ptI/TckegcM9u66o57aHDYz/HJ3MM32A5YDi/f/cLebo/7BRf2JCBZo5PpjBRrLFQwSGtHRd4SMHsAHwvVv1ahKAtl2K9CESwlfffgWTj4V0B39dOcycgc5Dy19bC0G94jpG2BXrDMFmoYCFZF2GNMfj/p35s05zMYF2nXQ5q/Dcem+afo65sWrb7vHwuECXV9OvECn159WoIMfngaZfFhw+h0howINhBvM+fZKYtn2KdDgpYSvPnwLJwW6vKZb/3x3ewmhO0hw6WNrMbhHBAr0mlPBUKDXokBFJB5I3z8iOjTGOQXam623wxcS9Ao0FGQ4osHvCEks0E0KpQKdXH34FoYK9PbH3lcDd5DdC3TzzRSoAApURPrp7D6/6l74aidgz6fw3bevP4By7/uf/230GuhOBZr+FP48kisYZDCi4e8ISXwKf02B7vYUvnvVMnYLry/Q4C0MF2h73ZslGN9Bdn8KPyzQxM/6U6BpKFARu50P9MP/XP0uh/6h7vE3kZ5e8ybSdozadzNebK8zo0Aj17/jm0jhIJPbOf2OkKvfRJqU3PZK9nkTaVSgCW8iha9+cgt7P/bhp+/uPl0X6Pl4K/p3kEGE8/lXf3n9Mb4Wgf9sUKBFUaAi0t5Eev/q27/5cfIN1x/GNCiZ8WFMoXHJLdAdD2OK5AoH6X858h0hiYcxTRostmaxAu23xehwzoTDmCZXH76F3Y+tD44YFmjwDjKIsDmm4srDmIYvOSSeqpkCTUOBikgp0PZOf6f3DZNHoIHjo7t3ZyMH0oeesPWOZtmpQCPXn3IgfZcrEqR3O2PfEXLlgfR3xrequ5JdD6TvHc65/vbEw/GDVx+5haOH07OnbYGe9FtxcgfpHYjW9WZkLYb71B13v3rs+vj1FV1KgaahQEUkPQJdfxCoeW/13aPunn6y/ur73zd3+Ss+yvl+8lHOYYHOn2w/B5hToJHrjz2WWed6Mfi4ZCRI73bGviNk8pGe8OJMX4SMrNmkQIcr/6L79v4HQl/EPxB6RYFObuH44fT8vywL9N//OmjFyR1kHeH15eW/dp8KjaxF6LXR5nNJi1/DH93t9Neiv7sU6BAFKiLrZCLr2jjb/PVh/y+Db7nqZCLDJ2x9qx7ZrUAj1x8r0HCucJD+7Yx8R8jk44iTcJECvf40IIOVn377LicTCb+HNbmF8XOQrC4gcgcJnkwkvBajfRp/vuOKz8IP7oWX3cJSoEMUqIi0N5FG9+eHve/d/v0s9C390frivzb/GyjQ/vjd256+bccCjVx/7NW0/oGLX22uMxykfzsj3xEyeA8uGC52HFF4zYIfRx+dc2r+XfO/T+O38PoCDd/C/pW/7N+U6efjezdw19PZ9fZpeH68q95PGt4Lu4WlQIcoUBGJ78L3flXC6vldazNKbYu8650nt7vA4Gl9x483tmdKftJ98nnXAg1ff/TtiMX2Fj3sTlocDDK4nZHvCBgexBAKFyvQa0+FPFr57YGbt37sH1cUvIXXH8YUvIWDK+8dKLr9WFr4DhI+oXJoLSb71H3UqXd5QcN74faWUaBDFKiI5MOYLv5hdbrbL7tzmF1ufmfEV5uzSFz8uf1NDcPfk7P6puZ3csSPzly8bS589bschm8H71Kgweu/4v3c96vwj3/v/dqMYJDh7Yx8x9T4KLBpuGiBBtdsVMj9lf/8cnnR82ZnBgdmhm5hwoH0oVs4+iz86jeOjH4LSfAOEvmVHtO1COxT+3s/5sPLCxndCynQIArUvF2O7kOr1jWb/k4k1I0CNWjx7N7xD9tjUGotg7rYWDMK1BoK1KD1QTG9o/6uOC8ZVmysGQVqDQVqUfuO6+rsPO1RirwydS3WDAIoUIsm52uu8NnoniYHTvYeQGa5AWuWofgy3zQUqEmj+73Dp33lJ9v/mmWgQPdEgdo0OLvk1w67QGCy3a9ZBgp0TxSoVe++Wx0KOL8/PBbQC5HJdr5mGSjQPVGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJko0IObmaG9UkDtGJID0y7FXWivFVA7huTAZrN/MYICBa7DkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4wZAcGAUK+MGQHBgFCvjBkBwYBQr4IT4kiw+/nZ6e/vzho/QVGUGBAn7IDsn757POg9ei12UEBQr4ITkkF49mQ7d+FLw2IyhQwA/BITk/akrz3nHrbvOX+VO5qzOCAgX8kBuSP75ZFuaL3hfeLQv1i1/Ers8IChTwQ25IziZ12VTqQ7HrM4ICBfwQG5LFs9ls/IT9fDa7fdPfjadAAT/EhmT5cHPyfD30tZuGAgX8oEAPjAIF/JB8Cj8fH7XEU3gKFPBEbkhOJm3ZvCx6R+z6jKBAAT/khuTT0bJB3/S+cLHsz8mD0huHAgX8EBySs9Wh88c/nDZ+ao+kv/FHMVGggCOSQ/L2aPRRzvkTwWszggIF/BAdksWrfoXOH9/0N5AaFCjgh/SQLN6fvjo+Pn58+pr2XKFAAT8qGpLZlHYkARToTRe4n1dKe6UsqGiRbsYWUqA324E7cC/aa2XBoRZp8dvpzzs/ife4hRTozcb++3KoRcr6FKfHLWSAbjb23xcK9MAYoJuN/fdFbpE+f+h7vyzQ18v//32Xi/C4hQzQzcb++yJ5NqaQnR6GetxCBuhmY/99oUAPjAG62dh/X+QWqfkg5/x447uj2fyr5f9/v8tb8R63kAG62dh/XwQXqTn70q3N6Zh4E2mNAbrZ2H9fRBfp1+XDzj+1f6RA1xigm43990V2kS4ebc4JSoGuMUA3G/vvi/AiLf66PokdBbrGAN1s7L8v4ov0afkg9MFHCnSDAbrZ2H9f5Bdp8XL5IPQFBbrGAN1s7L8vh1ik5oCmr44o0BUG6GZj/305yCI1BzTteAz9isctZIBuNvbflwMt0q9HFGiLAbrZ2H9fDrVIF3/e7UNIKx63kAG62dh/X6peJI9byADdbOy/L1UvksctZIBuNvbfl6oXyeMWMkA3G/vvS9WL5HELGaCbjf33pepF8riFDNDNxv77UvUiedxCBuhmY/99qXqRPG4hA3Szsf++VL1IHreQAbrZ2H9fql4kj1vIAN1s7L8vVS+Sxy1kgG429t+XqhfJ4xYyQDcb++9L1YvkcQsZoJuN/fel6kXyuIUM0M3G/vtS9SJ53EIG6GZj/32pepE8biEDdLOx/75UvUget5AButnYf1+qXiSPW8gA3Wzsvy9VL5LHLbQ0QJCgva+pPE5feVUvkscttDRAkKC9r6k8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lVf1InncQksDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feVVvUget9DSAGknSEZUAR6nr7yqF8njFloaIO0EyYgqwOP0lSe+SIsPv52env784WPGz3rcQksDpJ0gGVEFeJy+8mQX6f3zWefB611/3OMWWhog7QTJiCrA4/SVJ7lIF49mQ7d+3O0CPG6hpQHSTpCMqAI8Tl95got0ftSU5r3j1t3mL/OnO12Cxy20NEDaCZIRVYDH6StPbpH++GZZmC96X3i3LNQvftnlIjxuoaUB0k6QjKgCPE5feXKLdDapy6ZSH+5yER630NIAaSdIRlQBHqevPLFFWjybzcZP2M9ns9u7vBvvcQstDZB2gmREFeBx+soTW6Tlw83J8/XQ167icQstDZB2gmREFeBx+sqjQA/M0gBpJ0hGVAEep688yafw8/FRSzyFp0BFEFWAx+krT26RTiZt2bwsemeXi/C4hZYGSDtBMqIK8Dh95ckt0qejZYO+6X3hYtmfkwelV/K4hZYGSDtBMqIK8Dh95Qku0tnq0PnjH04bP7VH0u90FBMFqspOUqJK8Dh95Uku0tuj0Uc55092uwCPW2hpgLQTJCOqAI/TV57oIi1e9St0/njXMzJ53EJLA6SdIBlRBXicvvKkF2nx/vTV8fHx49PXGeez87iFlgZIO0EyogrwOH3lVbRIswDtTOVZGiDtBMmIKsDj9JVX0SJRoHWxk5SoEjxOX3mHWqT3pz//vvMPedxCSwOknSAZUQV4nL7yhBep/U0e6zeTbr247ttHPG6hpQHSTpCMqAI8Tl95omekb36hR3MW+pPNM/Kvd7sAj1toaYC0EyQjqgCP01ee4CJ9ao9hmv94vvzf+8fHRxxIf0mBiiCqAI/TV57sGeln9+4uH4M+aj/BuXjJRzkpUBFEFeBx+sqTPSP9m/Xj0PbMys3JRDgj/Ux7MFLZSUpUCR6nrzz5M9KfdWdl4nR2FKgIogrwOH3lyZ9QefkQ9M74a4k8bqGlAdJOkIyoAjxOX3nTRVr8XOSCt2W5/AMF2rE0QNoJkhFVgMfpK2+6SMuWu/96/wteXkz7jtHi7+/97fp5+/LBKAU60x6MVHaSElWCx+krL1igSw/27tCT6TtGZ5yRngKVQFQBHqevvMAivXvUHr/54M3033ZwPjlo6YLfC0+BiiCqAI/TV15wkRav7q7P4Ln759e7C3m2vIS/7d50X32ec6c34SlQVXaSElWCx+krL7ZImw79cuezIG/9sXwk23vJs3lpYLfj6ClQVXaSElWCx+kr74pF+rw+n/ytF5kdunzMOSzQWzu+KOBxCy0NkHaCZEQV4HH6yrt6kT63j0N3/2UcAYv/tfNrqh630NIAaSdIRlQBHqevvCsX6d3zzWmUdnzuXYjHLbQ0QNoJkhFVgMfpKy++SO++XT+Bf/9cq0E9bqGlAdJOkIyoAjxOX3mRRXr/fNZ77t68ob7TAZyFeNxCSwOknSAZUQV4nL7yQou0bs9ZdyDorh8hKsTjFloaIO0EyYgqwOP0lRf7JNLw92/s+iH2QjxuoaUB0k6QjKgCPE5feeECHb/tvvzabofAl+FxCy0NkHaCZEQV4HH6ygsVaOAznB8OkWXC4xZaGiDtBMmIKsDj9JVX9SJ53EJLA6SdIBlRBXicvvKqXiSPW2hpgLQTJCOqAI/TV15kkRb/r3nJ84///BeFVz47HrfQ0gBpJ0hGVAEep6+84CJdfNu+6d6cFPlPBw7U53ELLQ2QdoJkRBXgcfrKCy3S+dFsW6C7/ir3ojxuoaUB0k6QjKgCPE5feYFFan4R8fzr1XP3zzv/KveiPG6hpQHSTpCMqAI8Tl95gUU66Z/3+ETnQ5wtj1toaYC0EyQjqgCP01de4LdyPus/6Fw+HNU4hL7lcQstDZB2gmREFeBx+soLfhJpeBpkjQ9xtjxuoaUB0k6QjKgCPE5feRTogVkaIO0EyYgqwOP0lRd8Cj97uv3b+a6/CK4kj1toaYC0EyQjqgCP01deYJHOeu+8N+/I6x3H5HELLQ2QdoJkRBXgcfrKCyzS6ujPBy8+fPjwW3NiUL0HoBSoKjtJiSrB4/SVF1qkT0ezjuJhoBSoKjtJiSrB4/SVF/4o5/aXyc0eaH4Y3uMWWhog7QTJiCrA4/SVFzuZyG9/Pj4+/j73N8IX4nELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95VS+Sxy20NEDaCZIRVYDH6Suv6kXyuIWWBkg7QTKiCvA4feWFF2n1CujG9xxIX5ClAdJOkIyoAjxOX3nXHsY046OcRVkaIO0EyYgqwOP0lRc5HygFKsXSAGknSEZUAR6nr7zwRzln93/4sPX74VOtedxCSwOknSAZUQV4nL7ywicT0TuH8oDHLbQ0QNoJkhFVgMfpKy94OjvNj2/2edxCSwOknSAZUQV4nL7yrjsfqCqPW2hpgLQTJCOqAI/TV17wKTwFKsfSAGknSEZUAR6nr7zwm0hPp1/V4HELLQ2QdoJkRBXgcfrKC58PtJKHoB630NIAaSdIRlQBHqevvMiB9PPHHw4eZcrjFloaIO0EyYgqwOP0lRd8E4kD6eVYGiDtBMmIKsDj9JVHgR6YpQHSTpCMqAI8Tl95gQL99t7QfQq0IEsDpJ0gGVEFeJy+8qpeJI9baGmAtBMkI6oAj9NXXtWL5HELLQ2QdoJkRBXgcfrKq3qRPG6hpQHSTpCMqAI8Tl95sUX6fHr688fLhd6ZmBoet9DSAGknSEZUAR6nr7zwIr292777/sc3t94cOFCfxy20NEDaCZIRVYDH6SsvuEgvN4cvKZ+ZyeMWWhog7QTJiCrA4/SVF1qk5ozKt/7xaNwzFYcAACAASURBVFmgzblBb+v9bniPW2hpgLQTJCOqAI/TV17kV3o8WT74bA6gbxpU78wiHrfQ0gBpJ0hGVAEep6+8wCKdrM5I3xbo5bnm6ek9bqGlAdJOkIyoAjxOX3nB84E2r3uuC3T5cFTvObzHLbQ0QNoJkhFVgMfpKy96Rvp1gaqe287jFloaIO0EyYgqwOP0lUeBHpilAdJOkIyoAjxOX3k8hT8wSwOknSAZUQV4nL7ywm8iPdwW6BlvIpVlaYC0EyQjqgCP01deYJHO18fQNwW6/DOHMRVlaYC0EyQjqgCP01deYJGaYz/nL5oCXfx1xoH0hVkaIO0EyYgqwOP0lRdapME56fkoZ1mWBkg7QTKiCvA4feUFF6l5DLrGyUQKszRA2gmSEVWAx+krL7JIF8+b8zHNH7w+bJoRj1toaYC0EyQjqgCP01de1YvkcQstDZB2gmREFeBx+sqrepE8bqGlAdJOkIyoAjxOX3lVL5LHLbQ0QNoJkhFVgMfpKy/wSaQ/Hw99zyeRCrI0QNoJkhFVgMfpKy/4WfghPgtfkqUB0k6QjKgCPE5feRTogVkaIO0EyYgqwOP0lRdYpM8fNn56Pps/+aD3mzk9bqGlAdJOkIyoAjxOX3nXLNKno9mTwwQJ8biFlgZIO0EyogrwOH3lXbdIZ5qf5fS4hZYGSDtBMqIK8Dh95V23SMuHoJzOriRLA6SdIBlRBXicvvKuWyTOSF+YpQHSTpCMqAI8Tl95CY9AKdCSLA2QdoJkRBXgcfrKu/41UH6lR1GWBkg7QTKiCvA4feVduUiLD80ZlXkNtCRLA6SdIBlRBXicvvKuP5Ced+GLsjRA2gmSEVWAx+kr79oCnXMcaFGWBkg7QTKiCvA4feUFCvTbe537j/U+h0SB6rKTlKgSPE5feVUvkscttDRA2gmSEVWAx+krr+pF8riFlgZIO0EyogrwOH3lVb1IHrfQ0gBpJ0hGVAEep6+8qhfJ4xZaGiDtBMmIKsDj9JUXOCP9b6chPyscTr/DFs7s0B6MVHaSElUCBZoi4YTKLY0PdCZv4QHrb3/ag5HKTlKiSqBAU3gpUO17WzI7Ue0kJaoECjRF8Cn8q6PZ7KsfTk//Yfn/Dyw8hbdzrzQ1QNoJkhFVAAWaIrRI50ezr9d1eTabfX3QPAMUqCY7SYkqgQJNEVikwTmUT2azpweMM0SBarKTlKgSKNAUgUU66Z8/ZNmmBk5nZ+deaWqAtBMkI6oACjRF8E2k3htGNs5Ib+deaWqAtBMkI6oACjSFeIEuPjTHlf78IedhLAWqyU5SokqgQFME3oV/1n/Z83yvM9K/f947EOrB653DUaCK7CQlqgQKNEVgkc56B31efDObPcy97ItHo2NJb+14bmYKVJOdpESVQIGmCL8LP5u/aP60eHu0xwPQ86OmNO8dt+42f5nv9o4+BarJTlKiSqBAUwSPA20fL95rP4H0JvOSm080tT289u5o188zUaCa7CQlqgQKNEVwkd4dbZ91387tz8ErAa0/dn09gALVZCcpUSVQoCkii/Tuu6ZDv3yQXZ+j96Jau74jRYFqspOUqBIo0BRiixQ6/mnXY6IoUE12khJVAgWaggI9MDtR7SQlqgQKNEVskT6vzr+0yP+dnMun8JPfKM9TeFsDpJ0gGVEFUKApwov09m57BtA/vrmV/SroyaQtm5dF70S+OxyOAlVkJylRJVCgKYKL9LI9gKkp0OnDyFTN4aSD9/Avlv2526VRoJrsJCWqBAo0RWiRzpoPDf3j0bJAm8eM2QfSn60OnT/+YXU+5p/aI+l3+1QTBarJTlKiSqBAU0Q+ifRk+eCzeb8ndDBSsrfd4aSt+ZMdw1GgiuwkJaoECjRF8HygzSuVbYE27/vs9LLlwOJVv0Lnj3d9LEuBarKTlKgSKNAUwbMxNa9Urgt03xMqL96fvjo+Pn58+jrjUihQTXaSElUCBZoiej7QdYEe8ITKs4DkH9W+tyWzE9VOUqJKoEBTUKAHZieqnaRElUCBppB+Cr8XClSTnaRElUCBpgi/ifRwW6Bn+72J9O29r/7S9S8f5bQ1QNoJkhFVAAWaIrBI5+tj6Juua04Nmn0Y069Ho3ffKVBbA6SdIBlRBVCgKQKL1Bz7OX/RFOjir7N9D6Rf2VwEBWprgLQTJCOqAAo0RWiRmhMfd0dv7vNRzlsvPnxojgW99cvmginQmXaCVHaSElUCBZoiuEjNY9C1/JOJnG0eeTa/W65tUArU1gBpJ0hGVAEUaIrIIl08bz66Pt/9NxFv9T4Euv1EPQVqa4C0EyQjqgAKNMVBTqi8OY8dBWprgLQTJCOqAAo0RWCRXt56Mf3izgZluf51chSorQHSTpCMqAIo0BTRA+n3NSzLT0fNhVKgtgZIO0EyogqgQFNEP8q5r9GJ8JqDS99QoLYGSDtBMqIKoEBTBB+BFvn0++gzTM2vif8/FKipAdJOkIyoAijQFIFF2uvTm53mONAHvV9Kt/09IekoUE12khJVAgWaIrRIb49mt374sPdFn4368iUF+i+2Bkg7QTKiCqBAUwSewv/5+LvBKeWyn9Avi3jws82v+KBAZ9oJUtlJSlQJFGiK4JtIszIFerl49/3gg/SLl0cU6Ew7QSo7SYkqgQJNESjQb+8N3T/QCZWnKFBNdpISVQIFmqLqRaJANdlJSlQJFGiKqheJAtVkJylRJVCgKapeJApUk52kRJVAgaaoepEoUE12khJVAgWaor9IB/wNnGkoUE12khJVAgWaIlKgnz/8Hvz2w6JANdlJSlQJM0tEe+jK6un9uSvQSh6LUqCa7CQlqgTVQtyVaA9dWT29P1OgB2Anqp2kRJVgJ+m/UKBhFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJWVKDzH04bPx1t/rT088foT0uHo0AV2UlKVAl2klZUoCF6j0UpUE12khJVgp2kFGgsHAWqyE5Sokqwk7SWAl38dhrCU/iS7ES1k5SoEuwkraVAq0OBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk9R1gS4+/HZ6evrzh48ZP0uBarKTlKgS7CT1W6Dvn886D17v+uMUqCY7SYkqwU5SrwV68Wg2dOvH3S6AAtVkJylRJdhJ6rRAz4+a0rx33Lrb/GX+dKdLoEA12UlKVAl2kvos0D++WRbmi94X3i0L9YtfdrkIClSTnaRElWAnqc8CPZvUZVOpD3e5CApUk52kRJVgJ6nLAl08m83GT9jPZ7Pbu7wbT4FqspOUqBLsJHVZoMuHm5Pn66GvXYUC1WQnKVEl2ElKgUZQoJrsJCWqBDtJXRbo8in8fHzUEk/hLd0t7SQlqgQ7SV0W6OXJpC2bl0Xv7HIRFKgmO0mJKsFOUp8F+ulo2aBvel+4WPbn5EHplShQTXaSElWCnaQ+C7Q5jmnZmMc/nDZ+ao+k3+koJgpUlZ2kRJVgJ6nTAr18ezT6KOf8yW4XQIFqspOUqBLsJPVaoJeLV/0KnT/e9YxMFKgmO0mJKsFOUrcFurR4f/rq+Pj48enrjPPZUaCa7CQlqgQ7ST0X6A5mAck/qr2FyexEtZOUqBLsJKVAVyjQuthJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CR1WaDN6ecDOJ3dTDtBKjtJiSrBTlIKNBaOAlVkJylRJdhJ6rJAp7/UmAJt2IlqJylRJdhJ6rNAV6f/3O3sS2MUqCY7SYkqwU5SpwUa/L1yO6FANdlJSlQJdpJ6LdCdfwfSGAWqyU5Sokqwk9RtgTa/BGmfJ/EUqCY7SYkqwU5SvwW6fBK/z0NQClSTnaRElWAnqd8Cvfx0fPw/8n+aAtVkJylRJdhJ6rhA90OBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCTlAKNoEA12UlKVAl2klKgERSoJjtJiSrBTlIKNIIC1WQnKVEl2ElKgUZQoJrsJCWqBDtJKdAIClSTnaRElWAnKQUaQYFqspOUqBLsJKVAIyhQTXaSElWCnaQUaAQFqslOUqJKsJOUAo2gQDXZSUpUCXaSUqARFKgmO0mJKsFOUgo0ggLVZCcpUSXYSUqBRlCgmuwkJaoEO0kp0AgKVJOdpESVYCcpBRpBgWqyk5SoEuwkpUAjKFBNdpISVYKdpBRoBAWqyU5Sokqwk5QCjaBANdlJSlQJdpJSoBEUqCY7SYkqwU5SCjSCAtVkJylRJdhJSoFGUKCa7CQlqgQ7SSnQCApUk52kRJVgJykFGkGBarKTlKgS7CSlQCMoUE12khJVgp2kFGgEBarJTlKiSrCT1HWBLj78dnp6+vOHjxk/S4FqspOUqBLsJPVboO+fzzoPXu/64xSoJjtJiSrBTlKvBXrxaDZ068fdLoAC1WQnKVEl2EnqtEDPj5rSvHfcutv8Zf50p0ugQDXZSUpUCXaS+izQP75ZFuaL3hfeLQv1i192uQgKVJOdpESVYCepzwI9m9RlU6kPd7kIClSTnaRElWAnqcsCXTybzcZP2M9ns9u7vBtPgWqyk5SoEuwkdVmgy4ebk+froa/1ogQkXlnoRwHcFNk9tS8KFIB12T21L8mn8PPxUUu7PoUHgJrJVffJpC2bl0XviF0fAByYXIF+Olo26JveFy6W/Tl5UAoAZgm+eHDWvDYxP/7htPFTeyT9TkcxAUDVJF99fXs0eqV3/kTw2gDgwETfvlq86lfo/DFvIAHwRPr9/8X701fHx8ePT1/TngCcqfqEygBQMwoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgk5cCPdRv/wNQH73iUbvmkrS3D4AmvepRu+aSFBdwV3ai2klKVAl2kmpGtbNIV2GvBdhJSlQJdpJSoPtirwXYSUpUCXaSUqD7Yq8F2ElKVAl2klKg+2KvBdhJSlQJdpJSoPtirwXYSUpUCXaSUqD7Yq8F2ElKVAl2klKg+2KvBdhJSlQJdpJSoPtirwXYSUpUCXaSUqD7Yq8F2ElKVAl2klKg+2KvBdhJSlQJdpJSoPtirwXYSUpUCXaSUqD7Yq8F2ElKVAl2klKg+2KvBdhJSlQJdpJSoPtirwXYSUpUCXaSUqD7Yq8F2ElKVAl2klKg+2KvBdhJSlQJdpJSoPtirwXYSUpUCXaSUqD7Yq8F2ElKVAl2klKgAGAQBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMjkoEAvnh/NZvMHb7RzXGvxbLb1VDtM3B/ffPFL97eqV7cftd7VXby6t8z0ZX8NK13VSdJ6F/Xy3bdN1Mcfu6+oLKr9An171O7v/E/aSa7zxzfV3ht7ljPTK9CqV3cQtdrV3SzhbPb1+EuVreo0abWLum32+TaWzqKaL9DzSnc4oBe13qyLk1mvlape3WjUqrL2c92ZfMlO0qqiBh4ZKy2q9QJt/hN5a/mg/f2j/jDV6ayuO2HQ6p65XciqV3cYtdbVXS3h68t2Dec/br9U36oGkta6qE2uefPs/V+XUW+vnsVrLar1Aj3bLGAzTg+101ztpKZxCXu3ehq0jVnz6o6i1rq659tHc80arv5Y6aoGkta6qMuA64Zf9mb7J61FNV6g3Upefjpar2CtllnrDnh5sfyv9+zBo+3QVLy646jVru5J9xhuvYa1ruo0abWLusy37vrNY2S1RTVeoMv/AG0Wq7eEdVpmvXP9d2lqnhg96b0zU/HqjqMaWN3Ncla8qhubiAYWdV37aotqvEC7px2D/4JWaZn16UVz7MX9F9pRIs7mX3/sv7Vd8eqOoxpY3c2QV7yqG5s6qn9Rl0lXdwG1RbVfoNvXO2p9wXvjbDb/bv024YManxddXn5eP23rFWitqzuOamB1N0Ne8apunG9fra17URevjtYLqLaoxgu0v1bnNb0iH3DSOySkyleWWr1Wqn11+wVa/+pu3u+ofVV778zUvairdPMnqz+rLSoFeijNu4OrQy8uns9qTmqzQA2s7kn3JnzVq9olrXxRVwX65ZNVsVOgeeq/M25t/7O+Sl3l0SErNgu0+tXtjvqvflW3Sete1MXf3/v2aPPQmALNU/udMaz5L3uNL32t2CzQ4VfrW93Vg7npwekVrmov6eir1S3qZXs4W/NomQLNU/mdMeas4qjmC7TG1b3oPtxT+ar2k/ZVuKgr60fJFGgeA+9ohtQ3Nx0b78KvRAq0vtX9tHyqeat3wFW9qzpI2lffoq61zc678HkMHFMXUu298XJcoFWvrpUCXU707Ovtm9g1r+owaV91i7pxvilQjgPNYOBTHSHVPfDosfFJpJX4U/iqVvds+BZ2xat6Fn+zvbZF3WoLlE8i5an1c8UBvReReu9u1md4bFDVqzt8ubbW1T0bvahY76qOk1a7qP0XZNvHm3wWPlOlZ7YJWO7retoXJ7OKP2I8/HhP1avbi1rv6i4fIX0xPEl6ras6SVrtoi6DjY+v4mxMeTYnMazs3IoBq8NDmqN+30fe56zE6AwdNa/u+ED6Glc38NCt0lWdJq12UbfBuiP8tRbVeoHWenbvgE9HXdSKHneMDV5YrHt1+1FrXd2zWV/bQnWuaiBprYt6edH7VSO6p/k3X6CXv9b5+2UCPj2aGYg6fGem6tUdRK1zdfu/e2JboFWuajBpnYt6uT4f7Mr2oAGdRbVfoLX+hsOAxfo3Cf6uHeQqo7e2a17dYdQqV7f/W9m6Aq1xVcNJq1zUlTaY+q86dVCgAKCDAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUNxci2df/KKdAaZRoJj445vZ7Y/hf7p4kXgZi2ez3HLqfvT6a1tHTb+27jsX776dLd1PvUV7G96aP76hvB2gQDERLdDFy9nDxMsoUKAp15ZfoJ8ezdZi/7Eoa3Rr9lgfVIQCxUS0QM9nhyzQlGvLLtBPR7PZQRt0eGsWJzMK1AMKFBPKBbrLtV3xakPYJteywOaP//3ZF//31bJJn2ZnTDe4NcsUFKgLFCgmbkCBLn9u/mP7JtL5YR6C9m/Nu9XDXwrUAQoUEzegQJfP4Jc/tyrQA70a2d2ai+bV1wePKFAPKFB0Lp4vn9h+/bFrpc+v7i2Hfd6+U32+fsnw6eRfAsbvdt9/8bH7+uLV3eXPPnizvd7Vd7wZvKDZXdvy78tHiytt702jrq8teOHDpNMC7SK/bb7xy8e/d18YXtLwllyeLC/i3d0m+PaHt/821l+7s+WFPuFNJB8oUGydrd9T+bdNgZ4N3mcZlcDV78BsC+Ji8273rTebr//vo94l9S7s79ILdBS1V6CxC18nnT6F3+jeVlo/Uty8Tz9fX9LoljQF+nb17z/2fvjWtm4HBmu3LH7ehXeCAsXGtmr+w7pAu+5ZlUqvBEb/ErApiGVTbbTHJj3r/Wjbi+e9ryQW6DhqV6DjCx8n3eQ6W7+JtC2xXtC2e7svtJc0viXLAv1yVZt3Bu/ph2uxX6Cfe0UO4yhQrDUF0Tx+enu0LrLmC183z2ffP1o/fNu8jjf9l4nBu93LB1zNm913LtcdN3/ysTkusr20yfWOD2OaFmjsR8IXPki6Pci07dr5P20CLxv11uvl/188W9+kJvmT9nFnE3xyS5ovzG6/2S7di+Z5/Obfpkav6FKgPlCgWDvbdGHzcGr9lH1dBsuvDCpt+i8T3WuN6/Jb/6kprvVPnLWXMrne6ws09iPTC58k3RbXqggb9zdPyNdP+gdP8i+3f5jckuYn1v/x6N7I3/7UBAXqEgWKVq+mzsYPK5e1EDm0ffMvoYtr/uGse0R2svrhpuM2rzG2bXjSf7kyqUCnUXsFOrzwSdJeca3eI2p8vbmk/uuXXfWebV61GN6Szf+t/rRtzeihAxSoSxQoWr0qHJbP59/+fDQLFmjvXybWBdG1Y3OpdwJtOL3eaws0+iPB9+uHSQfFtXg2/4+bF0dXr1LOv/rL5ofORsfXT25J95X+sVTrf5uiQF2iQNHqtcD2j4t3327eHRkV6PhfJtqC6DXa9NHjtg1H15tSoOEfCRXoKOmoQL/4pXm5dPOMvH1ZtD2O6WT4XHx6S7rv6L//NIu9KEyBukSBotV7nZc+XAAAA+FJREFUyLYpqP7nxYcFOvmXiW2Bbv+5vdRJx02v99oCjf5IoEDHSScFun0qvn1RdPMEfVygo1vSfUf/OijQm4UCRWv6sK59YPXl/e9/+LfRa6DTf5mo5BHoJGmgQLtn3e+edw26wyPQyeutIRSoSxQoWtMXFs+2h4WP30Sa/svE9DXQ9l2ZA78GOkk6yDUu0KXPPz1vH0Re8Rro+v2l/lP468uQAnWJAkWreQd78G54r43Oh0/hA/8SurjYu/CTt9SveRe+92Bwmyz8I1e9X38+eAp/tm7z9Z8f9gut7cPBAVB3wu/Cry+7lyeOAnWJAsXa9uCl5mnvoHwuvokV6PZfJq44DjR2UOf6ekMFuu6ui/V3xH7kigLdJB3kWhXop/Z8dt1BSW2BdsnbfwkdB9rr9S/ebP/IYUw3CAWKtdXHaV6vz7W2PkCzefrbvrmy6orz7kM6o3+ZCH0SaV11kY8VvQt8Eqn74Hvz8fHBZ6QGUaNP4SdJB7ma84G+7T420H1maX2UUvNJpOZd+uAt6RVok6f5ANTl55ex9RifNY8C9YECxcb2M+nrk3r0P6Pe1kL7dvPTwL9MXPFZ+PEb5eHPwnfX1ruM//LN6Ef+7po3kSZJA7nWP3PSfWH8Hb13zrp/Hx0+P/zmqe2tGa4PbKNAsfW2PRxnezaml5uCebx+ka/9APnDwL9MbAtiejam2KmVRm3YXdvl+fo4oYfb999HUeOHMY2TTnP1X8lcJ10/6998R/88nt0tGbxPfz44BCqyIP1/pUB9oEDRuXh+NDgf6Or8l18un7du3lFZNG9Rfx36l7GuIDZn0dx+PXByz/Z8oOu3w7uPq2+ubfnU+Gh1Ed0BTMOoVxxIP0raK6533zWtd+/x9on1++dHs/45PdvPet6fnA90/dfBgU6LV6OTiU5XZHtrhusDyyhQVCP6MUgp/F547IkChbLuAMuT+BNgGRQo9kSBQlnz7nbzrPjzy4P/njUKFHuiQLG3wVvdrR1+UXD/k+SHfQAqZb/1gCUUKPa2Z2G8vfYdbGMo0JuDAsXe9i2Mz83v0bzyHWxbKNCbgwIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASATBQoAmShQAMhEgQJAJgoUADJRoACQiQIFgEwUKABkokABIBMFCgCZKFAAyESBAkAmChQAMlGgAJCJAgWATBQoAGSiQAEgEwUKAJkoUADIRIECQCYKFAAyUaAAkIkCBYBMFCgAZKJAASDT/wfqJrszcJrjnQAAAABJRU5ErkJggg==)

``` r
hist(data_longitudinal$score_t2)
```

![](data:image/png;base64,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)

``` r
# Q-Q plots of PROM scores
qqnorm(data_longitudinal$score_t1)
qqline(data_longitudinal$score_t1)
```

![](data:image/png;base64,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9xtBy9IK6Ocn2brbP1Z7gKN+3aifqRFP334faF9SAb05z6t272Lm6/ybs+8rPcIxv27Uz9SIp1+/DXRCSgH98ngSzBeFG95NgnrrlyoPccSvG/UzNeLRT6hfSgG93splntRHVR7iqIBWunsi9BMakFBARz9k2eYb9pssu1PlbPxQA6qf0ISEAjrZ3dx6v152W2FRShx8mj4GVD+hEQK6/UPlX6erd+MJoCsSCujkLfzZ5qglb+EP009oSkIBHV9u1TI/LHq3ykMMMKDyCY1JKaCfzicFfVO44fOkn1s7pXsNbxiTfkJzUgpoPo5pUsyLv17lfpqNpK80iml4A+n78DtAZyUV0PHb841TQmffVXuAoV3K2YffAborrYCOR6+KCT17VnVGpoFNJtKH3wE6LLGATozeX726uLh4dvU6YD67YQVFP6FZ6QX0JIMqin5CwwS0t/QTmiagPdWLY7jQcQLaT/oJEQhoL8knxCCgfaSfEIWA9pB+QhwC2j/6CZEIaO/oJ8QioH2jnxCNgPaMfkI8Atov+gkRCWiv6CfEJKA94vIjiGtwAQWoT+2NqvsB69T2iw30S+2NqvsB65fmG900lzrRxbbUEaW52E0tdQIvhj9YRGkutqWOKM3FFtDEpLnUiS62pY4ozcUW0MSkudSJLraljijNxRbQxKS51IkutqWOKM3FFtDEpLnUiS62pY4ozcUW0MSkudSJLraljijNxRbQxKS51IkutqWOKM3FFtDEpLnUiS62pY4ozcUW0MSkudSJLraljijNxRbQxKS51IkutqWOKM3FFtDEpLnUiS62pY4ozcUW0MSkudSJLraljijNxRbQxKS51IkutqWOKM3FFtDEpLnUiS62pY4ozcUW0MSkudSJLraljijNxRbQxKS51IkutqWOKM3FFtDEpLnUiS62pY4ozcUW0MSkudSJLraljijNxR5wQAG6SUABAgkoQCABBQgkoACBBBQgkIACBBJQgEACChBIQAECCShAIAEFCCSgAIEEFCCQgAIEElCAQAIKEEhAAQIJKEAgAQUIJKAAgQQUIJCAAgQSUIBAAgoQSEABAgkoQKAkAvruaZZlXz372PZyVDJ6dS9f6gdv2l6QAF8e3/ql7WU42ufn51l2luLrnNTLPJXoSt1gQBII6OiHbObs+7YXpYK35/Olzh62vSiVTV7xdLbsxQt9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)

``` r
qqnorm(data_longitudinal$score_t2)
qqline(data_longitudinal$score_t2)
```

![](data:image/png;base64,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)

**Step 5 - Assess present state bias**

``` r
# The dataset for the mic_lcfa function should only include the items at baseline and follow-up and dichotomized anchor

data_longitudinal_item_anchor <- data_longitudinal[, c(grep("item", names(data_longitudinal)), grep("trat", names(data_longitudinal)))]

result <- mic_lcfa(
mydat = data_longitudinal_item_anchor,  # Name of dataset
trt = "trat",           # Name of anchor
pair_by = "suffix",        # Pairing method for items
  t1_suffix = "\\.t1",        # Suffix for t1 items
  t2_suffix = "\\.t2"        # Suffix for t2 items
)
```

    No item pairs required collapsing or level equalization.

    [1] Model syntax

    # Factors
    F1 =~ a1*item1.t1 + a2*item2.t1 + a3*item3.t1 + a4*item4.t1 + a5*item5.t1 + a6*item6.t1 + a7*item7.t1 + a8*item8.t1 + a9*item9.t1 + a10*item10.t1 + f1*trat
    F2 =~ a1*item1.t2 + a2*item2.t2 + a3*item3.t2 + a4*item4.t2 + a5*item5.t2 + a6*item6.t2 + a7*item7.t2 + a8*item8.t2 + a9*item9.t2 + a10*item10.t2 + f2*trat

    # Correlated errors over time
    item1.t1 ~~ item1.t2
    item2.t1 ~~ item2.t2
    item3.t1 ~~ item3.t2
    item4.t1 ~~ item4.t2
    item5.t1 ~~ item5.t2
    item6.t1 ~~ item6.t2
    item7.t1 ~~ item7.t2
    item8.t1 ~~ item8.t2
    item9.t1 ~~ item9.t2
    item10.t1 ~~ item10.t2

    # Thresholds
    item1.t1 + item1.t2 | b1_1*t1 + b1_2*t2 + b1_3*t3
    item2.t1 + item2.t2 | b2_1*t1 + b2_2*t2 + b2_3*t3
    item3.t1 + item3.t2 | b3_1*t1 + b3_2*t2 + b3_3*t3
    item4.t1 + item4.t2 | b4_1*t1 + b4_2*t2 + b4_3*t3
    item5.t1 + item5.t2 | b5_1*t1 + b5_2*t2 + b5_3*t3
    item6.t1 + item6.t2 | b6_1*t1 + b6_2*t2 + b6_3*t3
    item7.t1 + item7.t2 | b7_1*t1 + b7_2*t2 + b7_3*t3
    item8.t1 + item8.t2 | b8_1*t1 + b8_2*t2 + b8_3*t3
    item9.t1 + item9.t2 | b9_1*t1 + b9_2*t2 + b9_3*t3
    item10.t1 + item10.t2 | b10_1*t1 + b10_2*t2 + b10_3*t3
    trat | thr.trt*t1

    # Variances/covariances
    F1 ~~ 1*F1
    F2 ~~ NA*F2
    F1 ~~ NA*F2
    item1.t2 ~~ NA*item1.t2
    item2.t2 ~~ NA*item2.t2
    item3.t2 ~~ NA*item3.t2
    item4.t2 ~~ NA*item4.t2
    item5.t2 ~~ NA*item5.t2
    item6.t2 ~~ NA*item6.t2
    item7.t2 ~~ NA*item7.t2
    item8.t2 ~~ NA*item8.t2
    item9.t2 ~~ NA*item9.t2
    item10.t2 ~~ NA*item10.t2

    # Means/intercepts
    F1 ~ 0*1
    F2 ~ NA*1

    # Derived parameters
    psb := (f1/f2) + 1
    b_param := thr.trt/f2


    [2] Model fit indices
     CFI   TLI RMSEA SRMR
       1 1.002     0 0.05

    [3] Modification indices
           lhs  op       rhs    mi    epc sepc.all
            F1  =~  item9.t2 8.848 -0.266   -0.143
            F1  =~  item8.t2 6.462 -0.184   -0.122
     item10.t2 ~*~ item10.t2 6.300 -0.272   -1.000
     item10.t1 ~*~ item10.t1 6.235  0.261    1.000
            F1  =~ item10.t2 6.019  0.182    0.119
            F1  =~  item3.t2 5.545  0.175    0.113
      item9.t1 ~*~  item9.t1 5.160 -0.151   -1.000

    [4] MIC estimation
    Present-state bias: -0.033 
    MIC theta: 0.313 
    Score method: irt 
    MIC expected test score: 2.164 

``` r
result$psb
```

    [1] -0.03260422

**Step 6 - Estimate the reliability of the anchor**

Although anchor reliability was already estimated in step 2, the
estimation is repeated here because its value is required as an input
for the `mic_iapm()` function

``` r
reliability <- tr_reliability(
data = data_longitudinal_item_anchor,   # Name of dataset
  anchor = "trat",          # Name of anchor
  xsec = FALSE,          # FALSE: longitudinal data
  pair_by = "suffix",        # Pairing method for items
  t1_suffix = "\\.t1",        # Suffix for t1 items
  t2_suffix = "\\.t2",        # Suffix for t2 items
  item_type = "ordinal"        # Data treated as ordinal
)
```


    ================ ANCHOR RELIABILITY CFA MODEL ================


    # Factors
    F1 =~ item1.t1 + item2.t1 + item3.t1 + item4.t1 + item5.t1 + item6.t1 + item7.t1 + item8.t1 + item9.t1 + item10.t1 + trat
    F2 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2 + trat

    # Correlated errors over time
    item1.t1 ~~ item1.t2
    item2.t1 ~~ item2.t2
    item3.t1 ~~ item3.t2
    item4.t1 ~~ item4.t2
    item5.t1 ~~ item5.t2
    item6.t1 ~~ item6.t2
    item7.t1 ~~ item7.t2
    item8.t1 ~~ item8.t2
    item9.t1 ~~ item9.t2
    item10.t1 ~~ item10.t2

    ===============================================================

``` r
reliability
```

    Longitudinal anchor / transition-rating reliability
    ---------------------------------------------
    Anchor variable: trat 
    Item type: ordinal 
    Reliability R-squared: 0.6214 

**Step 7 - Estimate the change-based threshold and corresponding 95%
confidence interval**

``` r
change_based_threshold <- mic_iapm(
mydata = data_longitudinal,     # Name of dataset
mypred = "change",      # Name of predictor score
  anchor = "trat",        # Name of anchor
anchor_reliability = reliability,  # Anchor reliability (see step 6)
nboot = 500          # Number of bootstrap samples
)

# Threshold estimate and 95% confidence interval
change_based_threshold$mic_ci
```

                  mic     lower    upper
    mic_pm   1.797553 0.8446692 2.689265
    mic_apm  1.892168 0.9166647 2.826003
    mic_iapm 2.079569 0.8203507 3.431442

#### Worked example for estimating state-based thresholds (i.e., PASS)

**Step 1 – Create simulated cross-sectional data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
library(lavaan)
set.seed(123)
sim <- simdat(N=200, add_change = TRUE)

data_crosssectional <- sim$datw[, c(sim$item_names$t2_items, "trat", "score_t2")]

colnames(data_crosssectional) <- paste(c(paste0("item", 1:10, ".t2"), paste("trat"), paste("score_t2")))
```

**Step 2 - Assess the suitability of the anchor**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 - Assess for (essential) unidimensionality of the multi-item
PROM**

See Chapter 3

R script is provided in Supplementary Materials [Chapter
3](#sec-chapter-3)

**Step 4 - Assess if the PROM scores are approximately normally
distributed**

``` r
hist(data_crosssectional$score_t2)
```

![](data:image/png;base64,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)

**Step 5 - Estimate the reliability of the anchor**

Although anchor reliability was already estimated in step 2, the
estimation is repeated here because its value is required as an input
for the `mic_iapm()` function

``` r
# The dataset for the tr_reliability function should only include the items at follow-up and dichotomized anchor

data_crosssectional_item_anchor <- data_crosssectional[, c(grep("item", names(data_crosssectional)), grep("trat", names(data_crosssectional)))]

reliability <- tr_reliability(
  data = data_crosssectional_item_anchor,   # Name of dataset
  anchor = "trat",          # Name of anchor
  xsec = TRUE,          # TRUE: cross-sectional data
  item_type = "ordinal"
)
```


    ================ ANCHOR RELIABILITY CFA MODEL ================


    # Factor
    F1 =~ item1.t2 + item2.t2 + item3.t2 + item4.t2 + item5.t2 + item6.t2 + item7.t2 + item8.t2 + item9.t2 + item10.t2 + trat

    ===============================================================

``` r
reliability
```

    Cross-sectional anchor reliability
    ---------------------------------------------
    Anchor variable: trat 
    Item type: ordinal 
    Reliability R-squared: 0.1473 

**Step 6 - Estimate the state-based threshold and corresponding 95%
confidence interval**

``` r
state_based_threshold <- mic_iapm(
mydata = data_crosssectional,   # Name of dataset
mypred = "score_t2",      # Name of predictor score
  anchor = "trat",        # Name of anchor
anchor_reliability = reliability,  # Anchor reliability (see step 5)
nboot = 500)        # Number of bootstrap samples

# Threshold estimates and 95% confidence intervals
state_based_threshold$mic_ci
```

                  mic    lower    upper
    mic_pm   16.80779 15.87753 17.74048
    mic_apm  16.87832 15.90597 17.85180
    mic_iapm 17.64855 14.38805 20.88145

### Interpretation

The `mic_iapm()` function returns threshold estimates based on the
original PM, APM, and IAPM methods, together with their corresponding
95% bootstrap confidence intervals when requested. The combined results
can be accessed using \$mic_ci, while the IAPM-specific estimate and
confidence interval can be extracted using \$mic_iapm and \$mic_iapm_ci,
respectively.

Before interpreting the estimated thresholds, several methodological
prerequisites and assumptions should be considered. First, a suitable
anchor and (essential) unidimensionality of the PROM are fundamental
prerequisites for the multi-item estimation methods discussed in this
review. If the anchor is unsuitable or (essential) unidimensionality
cannot be established, threshold estimation is not recommended. In
addition, the IAPM method assumes that PROM scores are approximately
normally distributed. Finally, PSB should preferably be limited (i.e.,
\<0.4), as substantial PSB may reduce the precision of IAPM estimates.
If these method-specific assumptions are not met, alternative estimation
methods should be considered.

### Report

Report the following information in the manuscript
\[[7](#chapter5-ref-carrascolabra2022),[8](#chapter5-ref-terwee2021)\]:

Sample characteristics (e.g., number of participants, relevant
participant characteristics, treatment, and duration of follow-up).

Characteristics of the PROM (e.g., instrument, domain, score range, and
scoring direction), including descriptive statistics for baseline,
follow-up, and changes scores, as applicable. Specifically, report
information about the distribution of the PROM scores at both time
points, as the IAPM method assumes normally distributed data.

The anchor question (including response options) used to estimate the
CIOV threshold, the timing of its administration, and how responses were
dichotomized

The proportion of patients classified as improved and not improved (MIC
and SCB) or in an acceptable and unacceptable symptom state (PASS)
according to the anchor

Anchor suitability assessments, including anchor reliability and PSB
(see Supplementary Materials [Chapter 2](#sec-chapter-2))

(Essential) unidimensionality assessments (see Supplementary Materials
[Chapter 3](#sec-chapter-3))

Estimated threshold and its corresponding 95% confidence interval

### References

1\.

Terluin B., Eekhout I., Terwee C.B. Improved adjusted minimal important
change took reliability of transition ratings into account. *J Clin
Epidemiol* 2022 148:48–53

2\.

Terluin B., Fromy P., Trigg A., Terwee C.B., Bjorner J.B. Effect of
present state bias on minimal important change estimates: A simulation
study. *Qual Life Res* 2024 33(11):2963–2973

3\.

Terluin B., Pua Y.H., Fromy P., Trigg A., Zwaard B. van der, Bjorner
J.B. Estimating the minimal important change of single-item measures
using the adjusted predictive modeling method or the longitudinal
confirmatory factor analysis method. *Qual Life Res* 2026 35(2):39

4\.

Eekhout I., Terluin B., Pua Y.H. [MiCT: Minimal important change and
threshold estimation](https://github.com/yhpua/MiCT). 2026

5\.

Terluin B., Eekhout I., Terwee C.B., Vet H.C. de. Minimal important
change (MIC) based on a predictive modeling approach was more precise
than MIC based on ROC analysis. *J Clin Epidemiol* 2015 68(12):1388–1396

6\.

Terluin B., Eekhout I., Terwee C.B. The anchor-based minimal important
change, based on receiver operating characteristic analysis or
predictive modeling, may need to be adjusted for the proportion of
improved patients. *J Clin Epidemiol* 2017 83:90–100

7\.

Carrasco-Labra A., Devji T., Qasim A., al et. Serious reporting
deficiencies exist in minimal important difference studies: Current
state and suggestions for improvement. *J Clin Epidemiol* 2022 150:25–32

8\.

Terwee C.B., Peipert J.D., Chapman R., al et. Minimal important change
(MIC): A conceptual clarification and systematic review of MIC estimates
of PROMIS measures. *Qual Life Res* 2021 30(10):2729–2754

## Chapter 6 – Estimating thresholds for single-item measures using (longitudinal) Confirmatory Factor Analysis (CFA)

The confirmatory factor analysis (CFA) and longitudinal CFA (LCFA)
methods rely on latent variable models to estimate state-based and
change-based thresholds, respectively. However, conventional CFA models
cannot be applied directly to single-item measures (SIMs), as a single
indicator per measurement timepoint provides insufficient information to
distinguish true score variance from measurement error. To overcome this
limitation, Terluin et al. (2026) proposed incorporating an auxiliary
variable (AUX) into the CFA model \[[1](#chapter6-ref-terluin2026)\].
This auxiliary variable can be either another single-item measure or a
sum score of a multi-item measure that is sufficiently correlated with
the SIM.

For change-based thresholds, a longitudinal measurement invariance model
is specified to estimate the threshold on the latent change scale, which
is subsequently transformed to the original SIM scale using information
on the true score variance of the SIM. For state-based thresholds, an
analogous cross-sectional CFA model can be specified, incorporating the
SIM, AUX, and state anchor as indicators of a common latent construct.
The threshold is estimated on the latent scale and subsequently mapped
onto the original SIM scale.

Simulation studies demonstrated that the LCFA method using an AUX can
accurately estimate the MIC of SIMs. Importantly, the auxiliary variable
does not necessarily need to measure exactly the same construct as the
SIM, provided that it is sufficiently related to the construct of
interest. In contrast, the SIM and the anchor should target the same
underlying construct.

The purpose of the AUX is to facilitate the identification of the
measurement model and estimation of the measurement properties of the
SIM, rather than to determine what constitutes meaningful change or an
acceptable state. The latter is defined by the anchor.

### Assumptions and limitations

Auxiliary variable should be sufficiently related to the construct of
interest

The AUX is an additional patient-reported measure that correlates with
the SIM of interest and captures at least part of the same underlying
construct. Importantly, the auxiliary variable does not necessarily need
to measure exactly the same construct as the SIM, provided that it is
sufficiently related to the construct of interest. Pearson correlation
can be used when both variables are continuous or treated as
approximately continuous (i.e., measures with at least five ordered
response categories), whereas biserial correlation is appropriate when
one variable has a limited number of ordered response categories. A
correlation coefficient of 0.3 is recommended as a minimum criterion for
association between the SIM and AUX.

Handling differences in observed response levels across time points

The current `mic_lcfa()` implementation offers two approaches to
differences in observed response categories across time. By default,
`auto_equalize = TRUE` applies `equalize_levels()` to collapse paired
item categories consistently, ensuring that each item has the same
observed response levels at both occasions. Alternatively,
`auto_equalize = FALSE` retains the original response categories,
constrains thresholds corresponding to shared categories, and leaves
unmatched thresholds unconstrained. This latter approach avoids
collapsing response categories; it does not, by itself, establish
longitudinal measurement invariance.

Discretization of continuous SIM scores

When the SIM is continuous or has a large number of distinct response
levels, discretization may be required to facilitate estimation of the
ordinal CFA model. Within the `sim_mic_lcfa()` function of the `MiCT` R
package \[[2](#chapter6-ref-eekhout2026)\], this can be performed
automatically using the sim_discretize argument. This function applies a
linear transformation of the data into an ordinal 0-10 score.

Model fit

Adequate model fit is essential for obtaining credible (L)CFA-based
threshold estimates. Therefore, the fit of the final (L)CFA model should
be evaluated using conventional fit indices, including the comparative
fit index (CFI), Tucker-Lewis index (TLI), root mean square error of
approximation (RMSEA), and standardized root mean square residual
(SRMR). Poor model fit may indicate violations of the underlying model
assumptions, such as local dependencies, multidimensionality, or
longitudinal measurement non-invariance, potentially comprising the
validity of the estimated thresholds. If adequate model fit cannot be
established, (L)CFA-based threshold estimation is not recommended.

### R script

The LCFA method using an AUX can be applied using the `sim_mic_lcfa()`
function from the `MiCT` R package \[[2](#chapter6-ref-eekhout2026)\].
This function estimates change-based thresholds (i.e., minimally
important change (MIC) and substantial clinical benefit (SCB)) using an
LCFA model. The CFA method can be applied using the `sim_threshold()`
function from the `MiCT` R package \[[2](#chapter6-ref-eekhout2026)\].
The examples below illustrate the estimation of change-based and
state-based thresholds using simulated longitudinal and cross-sectional
datasets, respectively.

The data should be organized in wide format, with each row representing
a participant and each column representing a PROM item (i.e., SIM and
AUX) or the anchor, as illustrated in the simulated datasets. Here,
data_longitudinal and data_crosssectional represent the longitudinal and
cross-sectional datasets, respectively; the SIM and AUX variables
represent the SIM and AUX item scores at baseline (“\_t1”) and follow-up
(“\_t2”), and “trat” represents the dichotomized anchor. Sim_change and
aux_change represent the change in SIM and AUX scores from baseline to
follow-up, respectively.

Before applying the (L)CFA method, anchor suitability should be assessed
as described in Supplementary Materials [Chapter 2](#sec-chapter-2). In
addition, the association between the SIM and AUX should be evaluated.

#### Worked example for estimating change-based thresholds (i.e., MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
library(lavaan)

set.seed(123)
sim <- simdat(N=500, add_change = TRUE)

# Create longitudinal dataset (with items at t1 and t2)
data_longitudinal <- sim$datw[, c(sim$item_names$t1_items , sim$item_names$t2_items, "trat")]

# Create a single-item measure from several items
data_longitudinal$sim_t1 <- rowSums(data_longitudinal[, paste0("item", 1:8, ".t1"), drop = FALSE])
data_longitudinal$sim_t2 <- rowSums(data_longitudinal[, paste0("item", 1:8, ".t2"), drop = FALSE])

# Create dataset with SIM, AUX, and anchor
data_longitudinal <- data_longitudinal[, c("item9.t1", "item9.t2", "sim_t1", "sim_t2", "trat")]

# Rename items
colnames(data_longitudinal) <- paste(c(paste("aux_t1"), paste("aux_t2"), paste("sim_t1"), paste("sim_t2"), paste("trat")))

# Calculate change scores
data_longitudinal$sim_change <- data_longitudinal$sim_t2 - data_longitudinal$sim_t1
data_longitudinal$aux_change <- data_longitudinal$aux_t2 - data_longitudinal$aux_t1
```

**Step 2 - Assess the suitability of the anchor**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 – Assess the correlation between the SIM and AUX scores at
baseline and follow-up**

``` r
cor(data_longitudinal$sim_t1, data_longitudinal$aux_t1, method = "pearson")
```

    [1] 0.6068841

``` r
cor(data_longitudinal$sim_t2, data_longitudinal$aux_t2, method = "pearson")
```

    [1] 0.6150446

**Step 4 – Perform the LCFA method and extract the model fit indices**

If the SIM is not an ordinal variable with 12 response categories max,
apply linear transformation into an ordinal 0-10 score (using
sim_discretize = “auto”).

``` r
change_based_threshold <- sim_mic_lcfa(
mydata = data_longitudinal,  # Name of dataset
trt = "trat",       # Name of anchor
sim = c("sim_t1", "sim_t2"),  # Name of SIM at t1 and t2
aux = c("aux_t1", "aux_t2"),  # Name of AUX at t1 and t2
sim_discretize = "auto",  # Linear transformation if >12 levels
aux_ordered = TRUE,    # Treat as ordered indicator
B = 500,        # Number of bootstraps
print_model = TRUE,    # Prints the generated lavaan model
verbose = TRUE      # Prints progress messages
)
```


    ================ SIM MIC LCFA MODEL ================

    # Factors
    F1 =~ a_sim*SIM1 + aux1 + f1*trt
    F2 =~ a_sim*SIM2 + aux2 + f2*trt

    # Equal SIM thresholds over time
    SIM1 | b1*t1 + b2*t2 + b3*t3 + b4*t4 + b5*t5 + b6*t6 + b7*t7 + b8*t8 + b9*t9
    SIM2 | b1*t1 + b2*t2 + b3*t3 + b4*t4 + b5*t5 + b6*t6 + b7*t7 + b8*t8 + b9*t9

    # Correlated residuals over time
    SIM1 ~~ SIM2
    aux1 ~~ aux2

    # Variances/covariances
    F1 ~~ 1*F1
    F2 ~~ NA*F2 + var_F2*F2
    F1 ~~ cov_F1F2*F2

    # Free residual variance of SIM2 under theta parameterization
    SIM2 ~~ NA*SIM2

    # Means
    F1 ~ 0*1
    F2 ~ mn_ch*1

    # Transition-rating threshold
    trt | tau_trt*t1

    # Derived values
    mn_change := mn_ch
    sd_change := sqrt(1 + var_F2 - 2*cov_F1F2)
    MIC.theta := tau_trt / f2
    psb := f1 / f2 + 1

    ====================================================

``` r
# Model convergence
lavInspect(change_based_threshold$fit, "converged")
```

    [1] TRUE

``` r
# Check for improper model solutions
lavInspect(change_based_threshold$fit, "post.check")
```

    [1] TRUE

``` r
# Model fit indices
change_based_threshold$fit_measures
```

      cfi.scaled   tli.scaled rmsea.scaled         srmr 
           1.000        1.002        0.000        0.012 

``` r
# Reliability of anchor
change_based_threshold$rel_trt
```

    [1] 0.7266487

``` r
# Present state bias
change_based_threshold$psb
```

    [1] 0.0152176

**Step 5 - Extract the state-based threshold and corresponding 95%
confidence interval**

``` r
# Threshold estimate
change_based_threshold$MIC.sim
```

    [1] 2.004211

``` r
# 95% confidence interval
change_based_threshold$ci
```

                         estimate      lower     upper
    MIC.theta           0.3686095  0.2535532 0.5089405
    MIC.sim.transformed 0.8350881  0.5879063 1.1482609
    MIC.sim             2.0042114  1.4109750 2.7558262
    rel_SIM1            0.8539865  0.6925053 0.9989096
    rel_trt             0.7266487  0.5690978 0.9054845
    psb                 0.0152176 -0.1982451 0.1719943
    mn_change           0.2817753  0.1685476 0.3903743
    sd_change           0.9912922  0.8882101 1.1181929

#### Worked example for estimating state-based thresholds (i.e., PASS)

**Step 1 – Create simulated cross-sectional data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
library(lavaan)

set.seed(123)
sim <- simdat(N=500, add_change = TRUE)

# Create cross-sectional dataset (with items at t2)
data_crosssectional <- sim$datw[, c(sim$item_names$t2_items, "trat")]

# Create a single-item measure from several items
data_crosssectional$sim_t2 <- rowSums(data_crosssectional[, paste0("item", 1:8, ".t2"), drop = FALSE])

# Create dataset with SIM, AUX, and anchor at follow-up
data_crosssectional <- data_crosssectional[, c("item9.t2", "sim_t2", "trat")]

# Rename items
colnames(data_crosssectional) <- paste(c(paste("aux_t2"), paste("sim_t2"), paste("trat")))
```

**Step 2 - Assess the suitability of the anchor**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 – Assess the correlation between the SIM and AUX scores at
follow-up**

``` r
cor(data_crosssectional$sim_t2, data_crosssectional$aux_t2, method = "pearson")
```

    [1] 0.6150446

**Step 4 – Perform the CFA method and extract the model fit indices**

``` r
# The var_formula should have the form 'anchor ~ sim + aux1 + aux2'
# The first right-hand side variable is the continuous SIM
# The remaining right-hand side variables are auxiliary CFA indicators

state_based_threshold <- sim_threshold(
  mydata = data_crosssectional,      # Name of dataset
  var_formula = trat ~ sim_t2 + aux_t2,   # Anchor ~ sim + aux1 + aux2
  tr_cut = 1,           # Dichotomization cutpoint
B = 500,            # Number of bootstraps
verbose = TRUE          # Print items and model
)

# Extract details from the sim_threshold function
details <- MiCT:::sim_threshold_details(state_based_threshold)

# Model convergence
lavInspect(details$fit, "converged")
```

    [1] TRUE

``` r
# Check for improper model solutions
lavInspect(details$fit, "post.check")
```

    [1] TRUE

``` r
# Model fit indices
fitMeasures(details$fit, fit.measures = c("cfi.scaled", "tli.scaled", "rmsea.scaled", "srmr"))
```

      cfi.scaled   tli.scaled rmsea.scaled         srmr 
               1            1            0            0 

**Step 5 - Extract the state-based threshold and corresponding 95%
confidence interval**

``` r
# Threshold estimate
state_based_threshold$threshold
```

    [1] 15.91521

``` r
# 95% confidence interval
state_based_threshold$ci
```

        2.5%    97.5% 
    14.69429 17.58135 

### Interpretation

The `sim_mic_lcfa()` function returns change-based threshold estimates
(i.e., MIC and SCB) based on the LCFA method, together with their
corresponding 95% bootstrap confidence intervals when requested. The
estimated change-based threshold (i.e., MIC or SCB) represents the
magnitude of within-person change on the original SIM scale
corresponding to a patient-perceived minimal or substantial improvement,
respectively.

The `sim_threshold()` function returns state-based threshold estimates
(i.e., PASS) based on the CFA method, together with their corresponding
95% bootstrap confidence intervals when requested. The estimated
state-based threshold (i.e., PASS) represents the SIM score
corresponding to a patient-perceived acceptable symptom state.

Before interpreting the estimated thresholds, several methodological
prerequisites and assumptions should be considered. First, a suitable
anchor is a fundamental prerequisite for (L)CFA. Second, the correlation
between the SIM and AUX should be 0.3. Third, the (L)CFA method assumes
adequate model fit for obtaining threshold estimates, which should be
evaluated using conventional fit indices. Conventional criteria for good
model fit include CFI \>0.95, TLI \>0.95, RMSEA \<0.06, and SRMR
\<0.083. If adequate model fit cannot be established, (L)CFA-based
threshold estimation is not recommended. When the SIM has been
discretized, researchers should ensure that the reported threshold and
its corresponding confidence interval are expressed on the original SIM
score metric.

### Report

Report the following information in the manuscript
\[[3](#chapter6-ref-carrascolabra2022),[4](#chapter6-ref-terwee2021)\]:

Sample characteristics (e.g., number of participants, relevant
participant characteristics, treatment, and duration of follow-up).

Characteristics of the SIM (e.g., instrument, domain, score range,
scoring direction, and timing of administration), including descriptive
statistics for baseline, follow-up, and change scores, as applicable.

Characteristics of the AUX (e.g., instrument, domain, score range,
scoring direction, and timing of administration), including the
rationale for its selection.

The anchor question (including response options) used to estimate the
CIOV threshold, the timing of its administration, and how responses were
dichotomized

The proportion of patients classified as improved and not improved (MIC
and SCB) or in an acceptable and unacceptable symptom state (PASS)
according to the anchor

Anchor suitability assessments (see Supplementary Materials [Chapter
2](#sec-chapter-2))

Correlation between the SIM and AUX scores

Model fit indices of the (L)CFA model

Estimated threshold and its corresponding 95% confidence interval

### References

1\.

Terluin B., Pua Y.H., Fromy P., Trigg A., Zwaard B. van der, Bjorner
J.B. Estimating the minimal important change of single-item measures
using the adjusted predictive modeling method or the longitudinal
confirmatory factor analysis method. *Qual Life Res* 2026 35(2):39

2\.

Eekhout I., Terluin B., Pua Y.H. [MiCT: Minimal important change and
threshold estimation](https://github.com/yhpua/MiCT). 2026

3\.

Carrasco-Labra A., Devji T., Qasim A., al et. Serious reporting
deficiencies exist in minimal important difference studies: Current
state and suggestions for improvement. *J Clin Epidemiol* 2022 150:25–32

4\.

Terwee C.B., Peipert J.D., Chapman R., al et. Minimal important change
(MIC): A conceptual clarification and systematic review of MIC estimates
of PROMIS measures. *Qual Life Res* 2021 30(10):2729–2754

5\.

Hu L., Bentler P.M. Cutoff criteria for fit indexes in covariance
structure analysis: Conventional criteria versus new alternatives.
*Structural Equation Modeling: A Multidisciplinary Journal* 1999 6:1–55

## Chapter 7 – Estimating thresholds for single-item measures using improved adjusted predictive modeling (iapm)

### Description

The improved adjusted predictive modeling (IAPM) method extends the
original predictive modeling (PM) and adjusted predictive modeling (APM)
approaches by accounting for both imbalances in the proportions of
patients classified according to the anchor and imperfect anchor
reliability. The method uses information on the log-odds of improvement,
the variability of PROM scores, and their association with the anchor to
estimate clinically important thresholds. Anchor reliability is
estimated separately using confirmatory factor analysis (CFA)
\[[1](#chapter7-ref-terluin2022a)\] and incorporated into the IAPM
calculation.

However, conventional CFA models cannot be applied directly to
single-item measures (SIMs), as a single indicator per measurement
timepoint provides insufficient information to distinguish true score
variance from measurement error. Therefore, Terluin et al. (2026)
proposed incorporating an auxiliary variable (AUX) into the CFA model
\[[2](#chapter7-ref-terluin2026)\]. This auxiliary variable can be
either another single-item measure or a sum score of a multi-item
measure that is sufficiently correlated with the SIM and is administered
at the same time points as the SIM.

For the IAPM method, the extended CFA model is used to estimate the
reliability of the anchor, which is subsequently incorporated into the
adjustment formula. Unlike the (L)CFA method described in Supplementary
Materials [Chapter 6](#sec-chapter-6), the CFA model is not used
directly to estimate the CIOV threshold. Instead, it provides an
estimate of anchor reliability, allowing the IAPM threshold to be
estimated directly on the original SIM score metric.

Simulation studies demonstrated that the IAPM method using an auxiliary
variable can accurately estimate the MIC of SIMs, although the method
remains susceptible to bias when extreme proportions of improved
patients coincide with substantial present state bias (PSB \>0.4).

For state-based thresholds, an analogous approach can be used in which
anchor reliability is estimated using a cross-sectional CFA model
incorporating the SIM, AUX, and state anchor. The estimated anchor
reliability is subsequently incorporated into the IAPM calculation using
the observed SIM score at follow-up.

### Assumptions and limitations

Auxiliary variable should be sufficiently related to the construct of
interest

The AUX is an additional patient-reported measure that correlates with
the SIM of interest and captures at least part of the same underlying
construct. Importantly, the auxiliary variable does not necessarily need
to measure exactly the same construct as the SIM, provided that it is
sufficiently related to the construct of interest. Pearson correlation
can be used when both variables are continuous or treated as
approximately continuous (i.e., measures with at least five ordered
response categories), whereas biserial correlation is appropriate when
one variable has less response categories. A correlation coefficient of
0.3 is recommended as a minimum criterion for association between the
SIM and AUX.

Approximately normally distributed SIM scores

The IAPM method assumes that the SIM scores at baseline and follow-up
are approximately normally distributed. This assumption should be
visually checked using histograms and Q-Q plots before applying the IAPM
method.

Present state bias

For change-based thresholds, the performance of the IAPM method may be
influenced by substantial PSB (\>0.4)
\[[3](#chapter7-ref-terluin2024a)\]. Substantial PSB may reduce the
precision of the estimated thresholds and, particularly in combination
with extreme proportions of improved patients, may also introduce bias.
Therefore, PSB should be evaluated before applying the IAPM method (see
Supplementary Materials [Chapter 2](#sec-chapter-2)). The IAPM method is
considered a feasible approach when PSB is limited (i.e., \<0.4),
whereas alternative methods that are less sensitive to PSB, such as the
unconstrained LCFA method using an AUX, may be preferable when it is
substantial.

### R script

The IAPM method can be applied using the `mic_iapm()` function from the
`MiCT` R package \[[4](#chapter7-ref-eekhout2026)\]. This function
provides estimates based on the original predictive modeling (PM)
\[[5](#chapter7-ref-terluin2015)\], adjusted predictive modeling (APM)
\[[6](#chapter7-ref-terluin2017)\], and improved APM (IAPM) methods
\[[1](#chapter7-ref-terluin2022a)\], with optional bootstrap confidence
intervals. Although originally developed for the estimation of
change-based thresholds (i.e., minimally important change (MIC) and
substantial clinical benefit (SCB), the function can also be used to
estimate state-based thresholds (i.e., patient acceptable symptom state
(PASS)). The examples below illustrate the estimation of change-based
and state-based thresholds using simulated longitudinal and
cross-sectional datasets, respectively.

The data should be organized in wide format, with each row representing
a participant and each column representing a SIM score, AUX score, or
the anchor, as illustrated in the simulated datasets. Here,
data_longitudinal and data_crosssectional represent the longitudinal and
cross-sectional datasets, respectively; the SIM and AUX variables
represent the corresponding scores at baseline (“\_t1”) and follow-up
(“\_t2”), and “trat” represents the dichotomized anchor. For
longitudinal analyses, the SIM change score from baseline to follow-up
(“sim_change”) should be calculated and included in the dataset. For
cross-sectional analyses, the SIM score at follow-up is used directly.

Before applying the IAPM method, anchor suitability should be assessed
as described in Supplementary Materials [Chapter 2](#sec-chapter-2),
respectively. The association between the SIM and AUX should also be
evaluated. In addition, the distribution of the relevant PROM scores
should be examined, and PSB should be evaluated for change-based
analyses. Finally, anchor reliability should be estimated using the
`tr_reliability()` function and subsequently incorporated into the
`mic_iapm()` function.

Importantly, the CFA model used to estimate anchor reliability should
include the SIM, AUX, and anchor, but not de derived change scores. The
subsequent IAPM calculated requires the relevant observed SIM score
(i.e., the change score or follow-up score), the dichotomized anchor,
and the estimated anchor reliability.

#### Worked example for estimating change-based thresholds (i.e., MIC/SCB)

**Step 1 – Create simulated longitudinal data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
library(lavaan)
set.seed(123)
sim <- simdat(N=500, add_change = TRUE)

# Create longitudinal dataset (with items at t1 and t2)
data_longitudinal <- sim$datw[, c(sim$item_names$t1_items, sim$item_names$t2_items, "trat")]

# Create a single-item measure from several items
data_longitudinal$sim_t1 <- rowSums(data_longitudinal[, paste0("item", 1:8, ".t1"), drop = FALSE])
data_longitudinal$sim_t2 <- rowSums(data_longitudinal[, paste0("item", 1:8, ".t2"), drop = FALSE])

# Create dataset with SIM, AUX, and anchor
data_longitudinal <- data_longitudinal[, c("item9.t1", "item9.t2", "sim_t1", "sim_t2", "trat")]

# Rename items
colnames(data_longitudinal) <- paste(c(paste("aux_t1"), paste("aux_t2"), paste("sim_t1"), paste("sim_t2"), paste("trat")))

# Calculate change scores
data_longitudinal$sim_change <- data_longitudinal$sim_t2 - data_longitudinal$sim_t1
data_longitudinal$aux_change <- data_longitudinal$aux_t2 - data_longitudinal$aux_t1
```

**Step 2 - Assess the suitability of the anchor (including reliability
and PSB)**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 – Assess the correlation between the SIM and AUX scores at
baseline and follow-up**

``` r
cor(data_longitudinal$sim_t1, data_longitudinal$aux_t1, method = "pearson")
```

    [1] 0.6068841

``` r
cor(data_longitudinal$sim_t2, data_longitudinal$aux_t2, method = "pearson")
```

    [1] 0.6150446

**Step 4 - Assess if the PROM scores are approximately normally
distributed**

``` r
# Histograms of SIM scores
hist(data_longitudinal$sim_t1)
```

![](data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAABUAAAAPACAMAAADDuCPrAAABCFBMVEUAAAAAADoAAGYAOjoAOmYAOpAAZmYAZrY6AAA6ADo6OgA6Ojo6OmY6OpA6Zjo6ZmY6ZpA6ZrY6kJA6kLY6kNtmAABmADpmOgBmOjpmOmZmZjpmZmZmZpBmkJBmkLZmkNtmtrZmtttmtv+QOgCQOjqQZgCQZjqQZmaQkDqQkGaQkJCQkLaQkNuQtpCQtraQttuQtv+Q29uQ2/+2ZgC2Zjq2kDq2kGa2kJC2kLa2tma2tpC2tra2ttu225C227a229u22/+2/9u2///T09PbkDrbkGbbtmbbtpDbtrbbttvb25Db27bb29vb2//b/7bb/9vb////tmb/25D/27b/29v//7b//9v///8bwjpfAAAACXBIWXMAAB2HAAAdhwGP5fFlAAAgAElEQVR4nO2da2MU2Xaeu0GENuAMOBDIaCIbiJnYJ4GcEYfYIxLwRINIpLGRBM3//yep6mtddql2bfWqqnfpeT6cA0L99lr78kx316Un3wEAIInJ0AUAAKiCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBRgv85eTO1+GLgKaQaAA4wWBjhwE2g8Xs8lkMv0l9PdvT8r/FOTT35qWtwPm7+7lfTz4b437/TD798ndq1O69xk1fNfI61LRtsPEqioPO3k2WYzpm04Vp1Lt9DiLvfXbtWN9g0D74XoCPXk6eWxc4HVZNJTT/IKpXaApfdoKtFtFuxXoxdPJmr2P0RWnUut0EYtAW0Cg/XAdgV6+yn5h5AJdNDG52pBtAk3r01KgXSvaqUDPZ5MtV0XtYgQCnS6aQaAtINB+uI5AFyt55AI932z15kLbBJrWp6VAu1a0S4FeFP151Qv7nYxAvdPjCQKNAIH2wxUCbUVBoMfrl0nz5t/REGiRdIEmUmhmkbX34eXkzj8vVPbiGrHtVDudv50g0BgQaD/cCIG2HC9GoK1sm1l9Ark4Cn983dh2Kp1erj9+RaAtINB+QKAINIJtM4sF8nh5GtPFXz3404drpEZQ6nTxgSgCjQKB9kP0Z6AnP+ZnA03uP1ydurL9cHH7Lu70Vf47tx+Wz245eZZl3j74ssxebOPj5bb4/d7yHzK+vru/eLP94GAtu8Pls88X/7A6YWZx+sz9gyYfVp+/WGNdH4uw28+/lPVSLaTeZ73UIFWB1gfnfCWH01fZwEwfFg9oB8Zsk1epqPifiExrxTfVgQ4LVTU/fb3DsEDLw1lZILX3/R0nsz722wOCCLQVBNoPkQItHjnY226/kliKZ7dsLbHc04ukqkDfbh/9+zZ/ujrrb7nnfi+chbR5/xZ+XVd//qsEugnb+1gUaK2QWp+BUoOUBRoanKXBNoVsX1IGx6yzQIMd1gQaePpAh5W38He+VAVaXyABgXaYzNr8rQU6PfiU/xWBtoBA+yFOoKUzV5Y/q4nluPgrm91YeNUw/e9lgd5f/jjfCqHHLvbc/e1P7/y/bRGh7RPIuEKghQ0/vbf993pItc9wmwFKAg0+ahH9w6z28/CYdRVouMOqQANPH6p1+7DlU9z5UBZoYIHUBdphMgsDtO00z8teKJ9f/SBYgED7IUqgxfdO6+1aFct5+VdWG2/zWmrDVqDbX6ycGbPcHIfVR9bTi4Sev1mgDXUFCqn0GSw1SOnUyWD51Z+u0hpq6yjQtpTGpw92WHjYZu4KAg0tkPqh+yYa/ytUFeh/XLzfR6AxINB+qGyXJVWBLpfsn7M/fX27Xs3fyx/wL7fQNF/hn2bbjOUW2Pvz9g1lVaD57y3PjPm4/qXSnnv0x/f5X1a/u/dhnV47LNTw/E0HkZYF5G+mL18W6goWUuoz/BshCvq4cnAWVZzMtuPaMGZN54E2CLShw7pAq08f7LDWTM6DN+txDS+QukAjJ7NA4HAZAo0BgfZDlECPiwa5/dPrP1Z/rIql+NZtsS2WG7r0wqoo0EdfvpefaFXOdiMX3s6vN9pxcP+En79JoMW6VuF3Gwsp9tnwGyGq+qgXd17o6nzjnaYx6ybQhg7rAq0+fbjDhs/Dp6sZDC+QmkBjJ7MAAk0EgfZDvECntTtHVMWyWejn65CSZJZ/KQh047X555/v3y3kbAW62ifHk21OcP80PH+TQJvqChZS2sTh3whR/QSkXtx5oavt7zTV1k2gESnhpw932HQtfHGUawukKtDYySyCQBNBoP0QJdD1L93+6X1RRYXFXV7Uy338uPLj5U8LAg3IpyrQO4VXOKuc4JmqDc/fJNCmuoKFNJx1GS/QpuIKnq/+NFBbN4FGpISfPtxh+ZSC+ad7m7WyeI7wAqkKNHYyiyDQRBBoP0QdRCoekCicMFhY3BVPrU+bKf94ezLN5gLLEvPTf7i3NWvx5KLingnuuYbnbxJoU13BQkKbuPIbISov4APFFbvaGqyptm4CjUgJP324w9pVAduzn+5+b1ogVYHGTmYRBJoIAu2HuNOYvhXetG3vYVYV6NZB67+Wt/H2l+offV2+e7Z9LRwW6CqnWaD1548TaOnB9UJqlxPWfyNERaCB4kom2DxJU23XEWgwJfz04Q5rAs2eae+f720SggvkKoFeNZlFEGgiCLQfIk+kn78L3MPsmgItaO1T+YOE4QQaKqS8iYO/ESJSoOsqBhJo7enDHYYEeudL4aehBYJABwSB9kP87ey+vtt+8LXcCtd8C7/99dUlSfd/ev+vlc9AOwk0/i38eUNdwUJKmzj8GyEi38K3CLTbW/jtp5ZNHbYLNNhhWKDL514PQW2BINABQaD90O1+oGf/c/FdDsVT3ZsPIr1oOYi02d7LoxlvNs+ZINCG5+94EClcSK3P+m+EuPogUk1ymye5zkGkikAjDiKFn77WYeFhZ7/+eO/FSqDn1akoLRAEOiAItB/iDiKdvnv2V7/UfqH9NKaSZKqnMZVfHxVzugu042lMDXWFCyn+uOE3QkSexlQzWNOYNQm06JPK6ZwRpzHVnj7c4fZhq+PpZYGGFwgCHRAE2g8xAl1upLuFX6i9Ag2cK749OttwIv167xaPABfOb+q258LPH3Mi/bauhkIKfTb9RogrT6S/W+1q+yRdT6QvnM65+vXI0/GDT9/QYeXl9OTFUqCHy4SGBYJABwSB9kPUK9DVtSP5sdWTp9vlf7j66ekf6xc5V1zKeVq7lLMs0OnzzXWAKQJteP6mSzlXdb0pXS7ZUEihz6bfCFG7pCc8OPUPIRvGrCbQ8si/2f76i8YOYwVa67D6cnr6d5lA/+0v65rDC2RnAl11Wpw7BNoCAu2HpJuJrLSxuaL9cfEvpV+56mYi5WPERRYe6bjnws/fJNBwXeFCin02/EaIovDCxTUItP02IKWRr//6i7iUK45h1TqsX0K/ZqvKWgm7EGhpjRUej0BbQKD9EHcQqXK90uPC727+3no7u1v/dbOLylorbr/7m9u3dd1z4edvuiN98cTFH9bPGS6k2GfDb4QoHYNrvp1d4Dyi8JgFL0ev3HNq+mP+vy+aO2wXaLjD4pO/LbZSLajY4C4EWl5j28cj0BYQaD9EHoUvfJnC4v3dkvVWWu6Mk8I9g7eBwdv6VrS2ubh6+nzxpIvd0XnPBZ+/8Ss95puOHm9vWhwspNRnw28EKJ/EECquSaCtt0KujPzmxM29X4rnFQU7bD+NKdhh6ckLJ4purjoKLZBdCLSyxjaPR6AtINB+iD6N6fIfFvfDvb29h9n39XdG/LC+i8Tlz8tvrSh/T87il/KvcWg+O3P+KQ9ffLtH+XBwtz0XeP5GgX7/froo/uCPwtdmBAsp99nwG3WqZ4HVi2sUaHDMKkIujvzXt1n0NJ+Z0omZoQ4jTqQPdVi5Fn7xjSOVbyGpL5CdCLS6xhBoHAjUH1cLB0KMdczq34kEowKBemD+8v7+6w+B8z2hEY0xQ6AjB4F6YHVSTOEMyKvfroHKmCHQkYNAXbD6Yon8s7LlWYp8dtUKYwbXB4G6oHa/5hG+G70mtRMnCy8gk7gBY1Zj54N440GgPqjsDIdv+3a/9/2PWQ0EumsQqBNKd5d85NAFBnvf/ZjVQKC7BoG64eTHxQmC0wcHf7T/sh4me9/5mNVAoLsGgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBSggYkJQ3cFu4TpBAhio08E6gumEyDIZPJ/DECgvmA6AYIgUGiH6QQIgkChHaYTIAgChXaYToAgCBTaYToBgiBQaIfpBAiCQKEdphMgCAKFdphOgCAIFNphOgGCIFBoh+kECIJAoR2mEyAIAoV2mE6AIAgU2mE6AYIgUGiH6QQIgkChHaYTIAgChXaYToAgCBTaYToBgiBQaIfpBAiCQKEdphMgCAKFdphOgCAIFNphOgGCIFBoh+kECIJAoR2mEyAIAoV2mE6AIAgU2mE6AYIgUGiH6QQIgkChHaYTIAgChXaYToAgCBTaYToBgiBQaIfpBAiCQKEdphMgCAKFdphOgCAIFNphOgGCIFBoh+kECIJAoR2mEyAIAoV2mE6AIAgU2mE6AYIgUGiH6QQIgkChHaYTIAgChXaYToAgCBTaMZ/O+dnno6Oj92dfrJ8IYKcgUGjHdjpPX022PPxg+lwAOwWBQjuW03n5dFJm7xfDZwPYKQgU2jGczvNZLs37+0vu5X+ZvrB7OoCdgkChHbvp/PYkE+abwg9OMqHe+s3s+QB2CgKFduym87imy1ypj82eD2CnIFBox2w65y8nk+ob9vPJ5A5H40EDBArtmE1n9nKz9n499DOAcYJAoR0EChDESqAmDD1YNxbLt/DT6llLvIUHHRAotGM38oc1W+Yfi941ez6AnWIlUJPQoQfrxmI38hezzKAfCz+4zPxZe1EKMFIQKLRjOPLH+VuL6f7ro5xfl2fScxYTqIBAoR3Lkf80q3xQM31u+GwAOwWBQjumIz9/V1To9IADSKADAoV2rEd+fnr0bn9//+DoA/YEKRAotDOikefkDBgTCBTaGdHIc3objAkECu30NPJfP6e8h2ddwHAgUGjHdORPny2u3FwfS9p70/qIMqwLGA4ECu0Yjvz81fKGdvkFSCsedXsVyrqA4UCg0I7dyC+8mQl08f/T/f39/GVotys5WRcwHAgU2rEb+fPMl//hy/L/Fxcgzf/S9VJO1gUMBwKFdkxvJvJ49f93tz/q9BKUdQHDgUChHcv7gS5ebq7/P+di1u12dqwLGA4ECu2Y31C5eBPlrjdUZl3AcCBQaMdcoPOXCBQUQaDQjv2Xyh1u38J3vSM96wKGA4FCO/Zfa3wxWx85yp3a6YagrAsYDgQK7diNfP4t8Hv5HemP16cxveU0JtABgUI7hiN/np85/+D12dlfMpMe/Ppq1vmO9KwLGA4ECu1YjvxF9Y70Xb/Rg3UBw4FAoZ0e70jPzURACQQK7ViP/Ndf95/dz3jw02tuZwdKIFBoZ9Qjz7qA4UCg0M6oR551AcOBQKGdUY886wKGA4FCO6MeedYFDAcChXZGPfKsCxgOBArtjHrkWRcwHAgU2hn1yLMuYDgQKLQz6pFnXcBwIFBoZ9Qjz7qA4UCg0M6oR551AcOBQKGdUY886wKGA4FCO6MeedYFDAcChXZGPfKsCxgOBArtjHrkWRcwHAgU2hn1yLMuYDgQKLQz6pFnXcBwIFBoZ9Qjz7qA4UCg0M6oR551AcOBQKGdUY886wKGA4FCO6MeedYFDAcChXZGPfKsCxgOBArtjHrkWRcwHAgU2hn1yLMuYDgQKLQz6pFnXcBwIFBoZ9Qjz7qA4UCg0M6oR551AcOBQKGdUY886wKGA4FCO6MeedYFDAcChXZGPfKsCxgOBArtjHrkWRcwHAgU2hn1yLMuYDgQKLQz6pFnXcBwIFBoZ9Qjz7qASCYWGKgOgTpj1CPPuoAoTPSJQKGdUY886wKiMLKSQSgCdcaoR551AVEg0KFn4MYy6pFnXUAUCHToGbixjHrkWRcQBQIdegZuLKMeedYFRIFAh56BG8uoR551AVEg0KFn4MYy6pFnXUAUCHToGbixjHrkWRceUTllE4FCO6MeedaFP0z0iUCHntYby6hHnnXhDx3XIVBoZ9Qjz7rwh47rECi0M+qRZ134Q8d1CBTaGfXIsy78oeM6BArtjHrkWRf+0HEdAoV2Rj3yrAt/6LgOgUI7ox551oU/dFyHQKEd85Gfn30+Ojp6f/Yl4bGsC3/ouA6BQju2I3/6qnCu88MPXR/OuvCHjusQKLRjOfKXTyuXi+z90i2AdeEPHdchUGjHcOTPZ7k07+8vuZf/ZfqiUwLrwh86rkOg0I7dyH97kgnzTeEHJ5lQb/3WJYJ14Q8d1yFQaMdu5I9rusyV+rhLBOvCHzquQ6DQjtnIz19OJtU37OeTyZ0uR+NZF/7QcR0ChXbMRj57uVl7vx762VWwLvyh4zoECu0gUOgVHdchUGjH8i38tHrWEm/hQcd1CBTasRv5w5ot849F73aJYF34Q8d1CBTasRv5i1lm0I+FH1xm/qy9KL0S1oU/dFyHQKEdw5E/Xpw6v//6KOfX5Zn0nc5iQqAO0XEdAoV2LEf+06xyKef0ebcA1oU/dFyHQKEd05GfvysqdHrQ9Y5MrAt/6LgOgUI71iM/Pz16t7+/f3D0IeF+dqwLf+i4DoFCOyMa+dDXfQ9dkwzX+U71RmwKNRGISigCdcaIRh6BJmOiTwRqEIpAndHPyM8/H73/o/vDWBeRCO1KHdchUGjHbuS/nq2VebK8sfL0EQeRjBDalTquQ6DQjv218PO3m7eEHe+njEBjEdqVOq5DoNCOvUAPc3P+sL//LFcod6Q3QWhX6rgOgUI75gI9z7S5fO+eX8rJHelNENqVOq5DoNCOuUAPtzcQyW8mwh3pLRDalTquQ6DQjrVASzem53Z2RgjtSh3XSQlU5jQ2b1gLtHQPZW6obAQCVQlFoM5AoB5AoCqhQqWy+2Lo4TPQ7T1AL2YI1AShDaQkEINQoVLZfTFYCnT65++Lzz03B474DNQIoQ2kJBCDUKFS2X0xWAo04/Z//vD3m5egfC+8FUIbSEkgBqFCpbL7YjAW6JLF+/b57zPOAzVCaAMpCcQgVKhUdl8MhoM0P333bLYVaG7Ubl+JhEBjEdpASgIxCBUqld0Xg/0NlTOLrgW697H190swhZEIbSAlgRiECpXK7ouhv0Ga/1NHfSLQaIQ2kJJADEKFSmX3xTDqQWIKIxHaQEoCMQgVKpXdF8OoB4kpjERoAykJxCBUqFR2XwyjHiSmMBKhDaQkEINQoVLZfTGMepCYwkiENpCSQAxChUpl98Uw6kFiCiMR2kBKAjEIFSqV3RfDqAeJKYxEaAMpCcQgVKhUdl8Mox4kpjASoQ2kJBCDUKFS2X0xjHqQmMJIhDaQkkAMQoVKZffFMOpBYgojEdpASgIxCBUqld0Xw6gHiSmMRGgDKQnEIFSoVHZfDKMeJKYwEqENpCQQg1ChUtl9MYx6kJjCSIQ2kJJADEKFSmX3xTDqQWIKIxHaQEoCMQgVKpXdF8OoB4kpjERoAykJxCBUqFR2XwyjHiSmMBKhDaQkEINQoVLZfTGMepCYwkiENpCSQAxChUpl98Uw6kFiCiMR2kBKAjEIFSqV3RfDqAeJKYxEaAMpCcQgVKhUdl8Mox4kpjASoQ2kJBCDUKFS2X0xjHqQmMJIhDaQkkAMQoVKZffFMOpBYgojEdpASgIxCBUqld0Xw6gHiSmMRGgDKQnEIFSoVHZfDKMeJKYwEqENpCQQg1ChUtl9MYx6kJjCSIQ2kJJADEKFSmX3xTDqQWIKIxHaQEoCMQgVKpXdF8OoB4kpjERoAykJxCBUqFR2XwyjHiSmMBKhDaQkEINQoVLZfTGMepCYwkiENpCSQAxChUpl98Uw6kFiCiMR2kBKAjEIFSqV3RfDqAeJKYxEaAMpCcQgVKhUdl8Mox4kpjASoQ2kJBCDUKFS2X0xjHqQmMJIhDaQkkAMQoVKZffFMOpBYgojEdpASgIxCBUqld0Xw6gHiSmMRGgDKQnEIFSoVHZfDKMeJKYwEqENpCQQg1ChUtl9MYx6kJjCSIQ2kJJADEKFSmX3xTDqQWIKIxHaQEoCMQgVKpXdF8OoB4kpjERoAykJxCBUqFR2XwyjHiSmMBKhDaQkEINQoVLZfTGMepCYwkiENpCSQAxChUpl98Uw6kFiCiMR2kBKAjEIFSqV3RfDqAeJKYxEaAMpCcQgVKhUdl8Mox4kpjASoQ2kJBCDUKFS2X0xjHqQmMJIhDaQkkAMQoVKZffFMOpBYgojEdpASgIxCBUqld0XQ32Q5u8HKCMMUxiJ0AZSEohBqFCp7L4Y6oP07cnkwYcBKgnAFEYitIGUBGIQKlQquy+GoEAzHo7BoUxhJEIbSEkgBqFCpbL7YggM0snT3KCT6cOP/ZdThimMRGgDKQnEIFSoVHZfDMFBmr+7t3TowR9911OCKYxEaAMpCcQgVKhUdl8MTYO0dujtgy/Xe4L52eejo6P3ZykxTGEkQhtISSAGoUKlsvtiuGKQvr6bLRy69ybZoaevJlu6f6zKFEYitIGUBGIQKlQquy+Gqwfp6/J16DTtZejl00mZvV86FscUxiG0gZQEYhAqVCq7L4YrB+lk8wJy2lF9OeeLF7D395csTfyiW3FMYRxCG0hJIAahQqWy+2JoHqSTZ6s38Iv34d0Nmp8ONX1TDMyEeuu3TsUxhXEIbSAlgRiECpXK7ouhYZBWH16u3rvPX04md7smH9d0mSv1cafimMI4hDaQkkAMQoVKZffFEBqk9aGf7YmgF7OOrx2X0q2+YT+fTO50+TSVKYxEaAMpCcQgVKhUdl8MTVciZW/dyz/rKtDQQ7rGMIWRCG0gJYEYhAqVyu6LISzQ6mH37GedXjp+R6C9IrSBlARiECpUKrsvhpBAA9dwnnUOzt7C1w488RbeCKENpCQQg1ChUtl9MdgN0mHNlp2PRTGFkQhtICWBGIQKlcrui8FukC5mmUGLr2UvX3Y9G4opjERoAykJxCBUqFR2XwwNgzT/v/mLx2//6U/XuBL+eHEi1P7ro5xfl2fSdzqLCYHGIrSBlARiECpUKrsvhuAgXT5bHuz59mQy/dv07E+zyqWc0+cdi2MK4xDaQEoCMQgVKpXdF0NokM7Xlwwtzmjq9qKxxPxdUaHdr6hnCiMR2kBKAjEIFSqV3RdDYJDyDy+njxay+/o27TL4LfPTo3f7+/sHRx8SPgxgCiMR2kBKAjEIFSqV3RdDYJBKh88PEy7iTC0lQE9PrY7QBlISiEGoUKnsvhgC38pZOoEzezna9RT65FIQaCpCG0hJIAahQqWy+2IIXolUuFwo4SLOIPPPR+87i5gpjERoAykJxCBUqFR2Xwx9CTQphymMRGgDKQnEIFSoVHZfDMG38IXbKHW9+rIJBGqJ0AZSEohBqFCp7L4YAoN0XDjynh+RTzyP6etZkdNMoB+y/+/0NZ9MYSRCG0hJIAahQqWy+2IIDNLi7M+HbzLbfc5vDJr4AnR1V7wq3I3JAqENpCQQg1ChUtl9MYQG6aJ0+nviaaAItEeENpCSQAxChUpl98UQvpRz+23ED5M/AM0v5Jzur/lxNpn+kP3/T9zOzgChDaQkEINQoVLZfTE03Uzk88+57dK/Ef778u5Le+vbMXEQyRKhDaQkEINQoVLZfTGYDtLvs83NSBCoJUIbSEkgBqFCpbL7YrAdpMun63uCIlBLhDaQkkAMQoVKZffFYDxI87+sbmKHQC0R2kBKAjEIFSqV3RdDeJAWn4Cu6XTcp8bF08WRKARqidAGUhKIQahQqey+GFpPY+p45lGdeX5LvDcI1BKhDaQkEINQoVLZfTE03A90hwJdntD0wwyB2iG0gZQEYhAqVCq7L4bwpZyTB6+3V2F2uvoySH5CU4qImcJIhDaQkkAMQoVKZffFEL6ZyM7vofz7DIEaIrSBlARiECpUKrsvhuDt7K73LR5BLn9OOBjFFEYitIGUBGIQKlQquy+GtvuBDgpTGInQBlISiEGoUKnsvhiCb+ERqBhCG0hJIAahQqWy+2IIH0R6Uf/pEDCFkQhtICWBGIQKlcruiyF8P9CRvARlCiMR2kBKAjEIFSqV3RdDw4n004Oz3kupwxRGIrSBlARiECpUKrsvhuBBpB2fSJ8MUxiJ0AZSEohBqFCp7L4YEKgHhDaQkkAMQoVKZffFEBDos/tlHiDQsSO0gZQEYhAqVCq7L4ZRDxJTGInQBlISiEGoUKnsvhhGPUhMYSRCG0hJIAahQqWy+2IY9SAxhZEIbSAlgRiECpXK7ouhaZC+Hh29//J9fv07MV0HpjASoQ2kJBCDUKFS2X0xhAfp073l0fdvTzZfqzkETGEkQhtISSAGoUKlsvtiCA7S2/XpSzZ3ZoqGKYxEaAMpCcQgVKhUdl8MoUHK76i894+zTKD5vUHvXOsrka6FzymcWGCygWwwKVUlVKhUn7tv1zR8pcfz7MVnfgJ9btDh7izicQqVrCRUqkqoUKked9/uCQzS4cjGPBYAACAASURBVOKO9EuBfj83uD19NB6nUGkDGYQKlUr/Q+8VBYL3A80/91wJNHs5Otx7eI9TqLSBDEKFSqX/ofeKAo13pF8JdNB723mcQqUNZBAqVCr9D71XFECgPaO0gQxChUql/6H3igK8he8ZpQ1kECpUKv0PvVcUCB9EerwR6DEHkXaL0gYyCBUqlf6H3isKBAbpfHUOfS7Q7M+cxrRTlDaQQahQqfQ/9F5RIDBI+bmf0ze5QOd/mXAi/Y5R2kAGoUKl0v/Qe0WB0CCV7knPpZy7RWkDGYQKlUr/Q+8VBYKDlL8GXcHNRHaM0gYyCBUqlf6H3isKNAzS5av8fkzThx/6raaCxylU2kAGoUKl0v/Qe0WBUQ+SxylU2kAGoUKl0v/Qe0WBUQ+SxylU2kAGoUKl0v/Qe0WBUQ+SxylU2kAGoUKl0v/Qe0WBwJVIP++X+YkrkXaI0gYyCBUqlf6H3isKBK+FL8O18LtEaQMZhAqVSv82DL0DdwsC7RmlDWQQKlQq/SPQdgLtfD1b8+uryfT52XDfzOltsHOUNpBBqFCp9G8Q6u6DgZZ2LmaT5/0UEsLbYOforHUEYhAqVCoCjaGtneMhr+X0Ntg5OmsdgRiECpWKQGNoayd7Ccrt7HaJzlpHIAahQqUi0Bja2uGO9DtGZ60jEINQoVIRaAwRr0AR6C7RWesIxCBUqFQEGkP7Z6B8pcdO0VnrCMQgVKhUBBrDle3Mz/I7KvMZ6C7RWesIxCBUqFQEGkP7ifQchd8pOmsdgRiECpWKQGNoFeiU80B3is5aRyAGoUKlItAYAgJ9dn/Lg4PhrkNCoB1WpUqoUKn0bxB6AwQ6IrwNdo7OWkcgBqFCpSLQGEbdjrfBztFZ6wjEIFSoVAQaw6jb8TbYOTprHYEYhAqVikBjGHU73gY7R2etIxCDUKFSEWgMgTvSfz4K8X6A0+m9DXaOzlpHIAahQqUi0Bgibqi8JPWCzvlZLuT3Zyn+9TbYOTprHYEYhAqVikBjsBXo6atCQvcvmfc22Dk6ax2BGIQKlYpAYwi+hX83m0x+eH109A/Z/z9Mfwt/+bQi4b2OFzV5G+wcnbWOQAxChUpFoDGE2jmfTR6tdHk8mTxKjc5iMu6vvtvz3uKyphfdinM22Dk6ax2BGIQKlYpAYwi0U7qH8uFk0k16G/KPAqZvCj84mXX9IMDbYOforHUEYhAqVCoCjSHQzmHx/iGZTRNvZ3dc02Wu1MedinM22Dk6ax2BGIQKlYpAYwgeRCqIL/mO9POX9deu5x1vLuptsHN01joCMQgVKhWBxmAm0NADu4Z5G+wcnbWOQAxChUpFoDEEjsKXXjp2fdG4AYGG0VnrCMQgVKhUBBpDoJ3ih5eXXT+23JB5uHYrZt7CI1CdUunfIPQmCPRitj58Pv80S/9KpMPaQ/PXtp2+H8TbYOforHUEYhAqVCoCjSF4HujytPf7yyuQPiYm5x6+U3zw5cuu3w/ibbBzdNY6AjEIFSoVgcYQbOdktrl46E6qPxcfBWTG3H+9uJDp1+WZ9N0+DvA22Dk6ax2BGIQKlYpAY2ho5+TH3KG3H6brM+PT1sNp36/kbbBzdNY6AjEIFSoVgcZg2s78XVGh04Oun6Z6G+wcnbWOQAxChUpFoDFYtzM/PXq3v79/cPQh4ViUt8HO0VnrCMQgVKhUBBpDUztfF/dfmvf5nZyhm+j1+PQ9obPWEYhBqFCpCDSGcDuf7i3vAPrtyd61PgXtVgoCTV+VKqFCpdK/QejNEOjb9S2Uvz3peOJRI6dH77u/mvU22Dk6ax2BGIQKlYpAYwi1k59/tPePs0yg+anvqSfSL1h+k8fqYNLem7ZfrxbnbLBzdNY6AjEIFSoVgcbQcCXS8+zFZ349Z+ieStFcvlrdhf5w/Y68482ZvQ12js5aRyAGoUKlItAYgvcDzS+4XAo0vyqp09WXBS6W5zBNf8mvbHqwvz/jRPrvCFSnVPo3CL0BAl3dBWQl0PQbKi++nO7+vew16NPlB6nzt1zKiUB1SqV/g9AbINDVPedWAk2+H+jipk4fV69Dl58C5J8HcEd6mbWOQAxChUpFoDGYCXTz6enx9jgUt7NDoDql0r9B6A0Q6I7ewm/MW/iOOm6ojEB1SqV/g9AbIND8INLjjUCPUw8ibWSZ/QGBbtFZ6wjEIFSoVAQaQ6Cd89U59LnrzieppzFtzsGf/5f7f716DZu9GEWgMmsdgRiECpWKQGMItJN/ejl9kwt0/pfJte5IXz1i1PXlrLfBztFZ6wjEIFSoVAQaQ6idxQlIm5vQpV7KeV57bOcvWPI22Dk6ax2BGIQKlYpAYwi2k78GXZF+M5FFyF9vX74urufs9nLW22Dn6Kx1BGIQKlQqAo2hoZ3LV/n9mKYPP1wj+tvTSeUb5ru+nPU22Dk6ax2BGIQKlYpAY7BsJ3vNWRZo15ez3gY7R2etIxCDUKFSEWgMgXbedr5rUhTzf+r8aYC3wc7RWesIxCBUqFQEGkPjifRjwNtg5+isdQRiECpUKgKNofFSzjHgbbBzdNY6AjEIFSoVgcYQfAWKQO3QWesIxCBUqFQEGkOgneSrN3eOt8HO0VnrCMQgVKhUBBpDqJ1Ps8ne67PeS6njbbBzdNY6AjEIFSoVgcYQeAv/8/6PpW/GHO4NvbfBztFZ6wjEIFSoVAQaQ/Ag0gSBmqGz1hGIQahQqQg0hoBAn90v8wCB7hCdtY5ADEKFSkWgMYy6HW+DnaOz1hGIQahQqQg0hlG3422wc3TWOgIxCBUqFYHGMOp2vA12js5aRyAGoUKlItAYRt2Ot8HO0VnrCMQgVKhUBBpDsZ0RXcS5xNtg5+isdQRiECpUKgKNoUGgX8/+GKScMt4GO0dnrSMQg1ChUhFoDGGBjuS1qLfBztFZ6wjEIFSoVAQaAwLtGZ21jkAMQoVKRaAxINCe0VnrCMQgVKhUBBoDAu0ZnbWOQAxChUpFoDEg0J7RWesIxCBUqFQEGgMC7RmdtY5ADEKFSkWgMSDQntFZ6wjEIFSoVAQaAwLtGZ21jkAMQoVKRaAxINCe0VnrCMQgVKhUBBoDAu0ZnbWOQAxChUpFoDFUBDp9fZTz62z9p4z3XwYrztlg5+isdQRiECpUKgKNoSLQEHylxy7RWesIxCBUqFQEGgMC7RmdtY5ADEKFSkWgMRTbmX8+CsFb+F2is9YRiEGoUKkINIZRt+NtsHN01joCMQgVKhWBxjDqdrwNdo7OWkcgBqFCpSLQGEbdjrfBztFZ6wjEIFSoVAQaw6jb8TbYOTprHYEYhAqVikBjGHU73gY7R2etIxCDUKFSEWgMo27H22Dn6Kx1BGIQKlQqAo1h1O14G+wcnbWOQAxChUpFoDGMuh1vg52js9YRiEGoUKkINIZRt+NtsHN01joCMQgVKhWBxjDqdrwNdo7OWkcgBqFCpSLQGEbdjrfBztFZ6wjEIFSoVAQaw6jb8TbYOTprHYEYhAqVikBjGHU73gY7R2etIxCDUKFSEWgMo27H22Dn6Kx1BGIQKlQqAo1h1O14G+wcnbWOQAxChUpFoDGMuh1vg52js9YRiEGoUKkINIZRt+NtsHN01joCMQgVKhWBxjDqdrwNdo7OWkcgBqFCpSLQGEbdjrfBztFZ6wjEIFSoVAQaw6jb8TbYOTprHYEYhAqVikBjGHU73gY7R2etIxCDUKFSEWgM5u3Mz/Lv+nx/lvLVnh0GO/iFzNcloeSIQk1WpUqoUKn0bxCKQDtx+qqgo4cfuj48erBN9IlADUKFSqV/g1AE2oHLpxUh7f3SLaCDQGWmWmetIxCDUKFSEWgMhu2cz3Jp3t9fci//y/RFpwQEGl2qSqhQqfRvEIpAo/n2JBPmm8IPTjKh3vqtSwQCjS5VJVSoVPo3CEWg0RzXdJkr9XGXCAQaXapKqFCp9G8QikBjmb+cTKpv2M8nkztdjsYj0OhSVUKFSqV/g1AEGkv2crP2fj30s6tAoNGlqoQKlUr/BqEINBYE2mupKqFCpdK/QSgCjSV7Cz+tnrXEW3gEqlMq/RuEItBoDmu2zD8WvdslAoFGl6oSKlQq/RuEItBoLmaZQT8WfnCZ+bP2ovRKEGh0qSqhQqXSv0EoAo3neHHq/P7ro5xfl2fSdzqLCYHGl6oSKlQq/RuEItAOfJpVLuWcPu8WgECjS1UJFSqV/g1CEWgX5u+KCp0edL0jEwKNLlUlVKhU+jcIRaAdmZ8evdvf3z84+pBwPzsEGl2qSqhQqfRvEIpA7bjGDeWMFpANJqWqhAqVSv8GoQjUDgR6jVJVQoVKpX+DUATaJ0ML1CBUaK3Tv0GoUKkINAbjg0jP7v/wp+2Hn2qXchqECq11+jcIFSoVgcZg2c7vy2Pw26PvCFRprdO/QahQqQg0BusT6ResL+lEoEprnf4NQoVKRaAx2F7Kuffm7Cw/F3RvqU0EqrTW6d8gVKhUBBqD6R3pl6888++WWxoUgSqtdfo3CBUqFYHG0Mcd6fM/LlyKQJXWOv0bhAqVikBj6OWGyuv72CFQpbVO/wahQqUi0Bj6uSP96uvkEKjSWqd/g1ChUhFoDD19pcfFLL8VKAJVWuv0bxAqVCoCjaGvb+U8n0xufUSgSmud/g1ChUpFoDGYHoW/W/7rrf+NQIXWOv0bhAqVikBjsD0P9OEf27+/XZxTj0BlSqV/g1ChUhFoDMZXIhV9+RaBWqXqhAqVSv8GoQi0A59mZV/mX/GBQGVKpX+DUKFSEWgMtndjOvmpdB/6+dsZApUplf4NQoVKterfhA5W2S2j/u8BAnUXKlQq/RuEItA+QaDuQoVKpX+DUKtSTT10pXoGe+YIEKi7UKFS6d8gFIH2CQJ1FypUKv0bhCLQPkGg7kKFSqV/g1AE2icI1F2oUKn0bxCKQPsEgboLFSqV/g1CEWifIFB3oUKl0r9BKALtEwTqLlSoVPo3CEWgfYJA3YUKlUr/BqEItE8QqLtQoVLp3yAUgfYJAnUXKlQq/RuEItA+QaDuQoVKpX+DUATaJwjUXahQqfRvEIpA+wSBugsVKpX+DUIRaJ8gUHehQqXSv0EoAu0TBOouVKhU+jcIRaB9gkDdhQqVSv8GoQi0TxCou1ChUunfIBSB9gkCdRcqVCr9G4Qi0D5BoO5ChUqlf4NQBNonCNRdqFCp9G8QikD7BIG6CxUqlf4NQhFonyBQd6FCpdK/QSgC7RME6i5UqFT6NwhFoH2CQN2FCpVK/wahCLRPEKi7UKFS6d8gFIH2CQJ1FypUKv0bhCLQPkGg7kKFSqV/g1AE2icI1F2oUKn0bxCKQPsEgboLFSqV/g1CEWifIFB3oUKl0r9BKALtEwTqLlSoVPo3CEWgfYJA3YUKlUr/BqEItE8QqLtQoVLp3yAUgfYJAnUXKlQq/RuEItA+QaDuQoVKpX+DUATaJwjUXahQqfRvEIpA+wSBugsVKpX+DUIRaJ8gUHehQqXSv0EoAu0TBOouVKhU+jcIRaB9gkDdhQqVSv8GoQi0TxCou1ChUunfIBSB9gkCdRcqVCr9G4Qi0D5BoO5ChUqlf4NQBNonCNRdqFCp9G8QikD7BIG6CxUqlf4NQhFonyBQd6FCpdK/QSgC7RME6i5UqFT6NwhFoH2CQN2FCpVK/wahCLQr87PPR0dH78++JDwWgboLFSqV/g1CEWgnTl9Ntjz80PXhCNRdqFCp9G8QikA7cPl0Umbvl24BCNRdqFCp9G8QikDjOZ/l0ry/v+Re/pfpi04JCNRdqFCp9G8QikCj+fYkE+abwg9OMqHe+q1LBAJ1FypUKv0bhCLQaI5rusyV+rhLBAJ1FypUKv0bhCLQWOYvJ5PqG/bzyeROl6PxCNRdqFCp9G8QikBjyV5u1t6vh352FQjUXahQqfRvEIpAY0GgPabqhAqVSv8GoQg0luwt/LR61hJv4ZXWOv0bhAqVKtV/B6vsFrtnPqzZMv9Y9G6XCATqLlSoVPo3CEWg0VzMMoN+LPzgMvNn7UXplSBQd6FCpdK/QSgCjed4cer8/uujnF+XZ9J3OosJgfoLFSqV/g1CEWgHPs0ql3JOn3cLQKDuQoVKpX+DUATahfm7okKnB13vyIRA3YUKlUr/BqEItCPz06N3+/v7B0cfEu5nh0DdhQqVSv8GoQjUjkmA6IeazIpBqNBap3+DUKFSpfo3NdOV6hnsmWsg0BsQKlQq/RuEItA+QaDuQoVKpX+DUATaJwjUXahQqfRvEIpA+wSBugsVKpX+DUIRaJ8gUHehQqXSv0EoAu0TBOouVKhU+jcIRaCx5LefD8Dt7GRKpX+DUKFSpfpPUdROQKBXzIpBqNBap3+DUKFSpfpPUdROsHvm2pcaI1CzVJ1QoVLp3yAUgcaT3/6z292XqiBQd6FCpdK/QSgC7UDoe+U6gUDdhQqVSv8GoQi0C12/A6kKAnUXKlQq/RuEItBOnF/vTTwCdRcqVCr9G4Qi0E5kb+Kv8xIUgboLFSqV/g1CEWg3Lvb3/0f6oxGou1ChUunfIBSB9gkCdRcqVCr9G4Qi0D5BoO5ChUqlf4NQBNonCNRdqFCp9G8QikD7BIG6CxUqlf4NQhFonyBQd6FCpdK/QSgC7RME6i5UqFT6NwhFoH2CQN2FCpVK/wahCLRPEKi7UKFS6d8gFIH2CQJ1FypUKv0bhCLQPkGg7kKFSqV/g1AE2icI1F2oUKn0bxCKQPsEgboLFSqV/g1CEWifIFB3oUKl0r9BKALtEwTqLlSoVPo3CEWgfYJA3YUKlUr/BqEItE8QqLtQoVLp3yAUgfYJAnUXKlQq/RuEItA+QaDuQoVKpX+DUATaJwjUXahQqfRvEIpA+wSBugsVKpX+DUIRaJ8gUHehQqXSv0EoAu0TBOouVKhU+jcIRaB9gkDdhQqVSv8GoQi0TxCou1ChUunfIBSB9gkCdRcqVCr9G4Qi0D5BoO5ChUqlf4NQBNonCNRdqFCp9G8QikD7BIG6CxUqlf4NQhFonyBQd6FCpdK/QSgC7RME6i5UqFT6NwhFoH2CQN2FCpVK/wahCLRPEKi7UKFS6d8gFIH2CQJ1FypUKv0bhCLQPkGg7kKFSqV/g1AE2icI1F2oUKn0bxCKQPsEgboLFSqV/g1CEWifIFB3oUKl0r9BKALtEwTqLlSoVPo3CEWgfYJA3YUKlUr/BqEItE8QqLtQoVLp3yAUgfYJAnUXKlQq/RuEItA+QaDuQoVKpX+DUATaJwjUXahQqfRvEIpA+wSBugsVKpX+DUIRaJ8gUHehQqXSv0EoAu0TBOouVKhU+jcIRaB9gkDdhQqVSv8GoQi0TxCou1ChUunfIBSB9gkCdRcqVCr9G4Qi0D5BoO5ChUqlf4NQBNonCNRdqFCp9G8QikD7BIG6CxUqlf4NQhFonyBQd6FCpdK/QSgC7RME6i5UqFT6NwhFoH2CQN2FCpVK/wahCLRPEKi7UKFS6d8gFIH2CQJ1FypUKv0bhCLQPkGg7kKFSqV/g1AE2icI1F2oUKn0bxCKQPsEgboLFSqV/g1CEWifIFB3oUKl0r9BKALtyvzs89HR0fuzLwmPRaDuQoVKpX+DUATaidNXky0PP3R9OAJ1FypUKv0bhCLQDlw+nZTZ+6VbAAJ1FypUKv0bhCLQeM5nuTTv7y+5l/9l+qJTAgJ1FypUKv0bhCLQaL49yYT5pvCDk0yot37rEoFA3YUKlUr/BqEINJrjmi5zpT7uEoFA3YUKlUr/BqEINJb5y8mk+ob9fDK50+VoPAJ1FypUKv0bhCLQWLKXm7X366GfFUoJEPlkoYcCwE0h2VPXBYECgDrJnroulm/hp9Wzlrq+hQcAGDN26j6s2TL/WPSu2fMBAPSMnUAvZplBPxZ+cJn5s/aiFABAFsMPD47zzyam+6+Pcn5dnknf6SwmAIBRY/np66dZ5ZPe6XPDZwMA6BnTw1fzd0WFTg84gAQAnrA+/j8/PXq3v79/cPQBewKAM0Z9Q2UAgDGDQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARLwLt69v/AG4MQ29qBXwM0tArDcAhQ29rBXwMksu5dtmUz65o6sbiY5BczrXLpnx2RVM3Fh+D5HKuXTblsyuaurH4GCSXc+2yKZ9d0dSNxccguZxrl0357Iqmbiw+BsnlXLtsymdXNHVj8TFILufaZVM+u6KpG4uPQXI51y6b8tkVTd1YfAySy7l22ZTPrmjqxuJjkFzOtcumfHZFUzcWH4Pkcq5dNuWzK5q6sfgYJJdz7bIpn13R1I3FxyC5nGuXTfnsiqZuLD4GyeVcu2zKZ1c0dWPxMUgu59plUz67oqkbi49BcjnXLpvy2RVN3Vh8DJLLuXbZlM+uaOrG4mOQXM61y6Z8dkVTNxYfg+Ryrl025bMrmrqxMEgAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiCBQAIBEECgCQCAIFAEgEgQIAJIJAAQASQaAAAIkgUACARBAoAEAiDgR6+Wo2mUwffhy6jh0yfznZ8GLoYnbDtye3ftv+zcmcFZvyMGfzd/ez6m8X58XJTJmhL9BPs+Winf7t0JXsjm9P9DdjmUwvBYE6mbNSUw7mbD0tk8mj6o/EZ8oOeYGeyy/bAIWmfHQ1P5wUXONkzhqbEu2q2MHd2o80ezJHXaD5f/f3svcXp0+Li1mdY2frdfH2djM9Tuas3JT+nC2m5cP35bxMf9n8SH+mLFEXaLZs73zJ/5Av58dDV7MrDn0t15PF+8BNSz7mrNKU/pydb1535vOy+KOPmTJFXKDZxC7/W/n9+8VsNdn6ZF15aSXjMnv5Mnn4dOMXF3NWbcrBnB1uX0Kv5sXFTBkjLtDsPcZ6XguzrU7W1d2ha9gd2cuY6fPC8RYXc1ZtytecrabIxUwZIy7Q7duO0n9Bxcm6enH5LHuJ8+DN0KXsgOPpoy/FA9Yu5qzalK85W5nTxUwZoy/QzUcz8p/ibzieTH9cHft8qP++6WveQlmg+nNWbcrXnK3M6WKmjBEXaHFaz918zn1YOJ/EySdPBdf4mbOiQD3NWfYCdPF+3c9M2YFAx0d+yHN68CW/CmTiqCfXAnU1Z4fbg/BOZsoOBDo+1i8Avi/6Ez85ZoV3gTqas+31AX5myg4EOmryFzYuPnryLtDyT5XnbPFaevnfAj8zZQcCHTfHTpq6QQLVnrPLzWVInmbKDnGBuj9O6GXdejsKv6BBoMpzdjGbTPYKp2Y5mSk79AXq+0w15c1YxNt5oAv8CfQ4vxPT5hwCPzNlh7hA3V8r4eU//N6uRFrQ/BZedM6Oy2cQ+JkpO8QF6vJq3cJnaIWDu9qUz/hxMmflD3b15+x4Uq7cz0zZIS5Ql/eLyRbral/ODydOrrAuX7TjZM4KTXmYs+wd+63ynefdzJQd6gJd38TQ0x0LFyeSPP9SvDGjPJX7bviYs+qJ9NpzFnjl7Gam7FAXqMt7Zl/Mtk05+e9+6eNCL3NWbEp/zo4nRZYu9TJTdsgL9PvvDr+15eLpxFlT5eMtTuas1JT6nBW/FG8jUC8zZYe+QF1+b+D8JL8z2u2DP4YuZFdUDlj7mLNyU+JzVvxSvK1AncyUHQ4ECgAwDAgUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAEAEkGgAACJIFAAgEQQKABAIggUACARBAoAkAgCBQBIBIECACSCQAGWzF/e+m3oGkAMBAotfHsyufMl/E+XbyIz5i8nqXLaPrT92Valxj/b9jfnJ88mGQ8aniOxgXLJ355gaG8gUGihUaDzt5PHkRk7EGjMs6UL9OLpZEVDrykNVEq+xiDAWEGg0EKjQM8nfQo05tmSBXoxm0yuNGhSA+WS54cTBOoOBAotDCzQLs92xacNYdZ1ZW6bHvzby1v/8i4z6YvkGiuUSs6eCoH6A4FCCzdAoNnjpr8sDyKdN72JT6BY8sniNS4C9QYChRZugECzd/DZ4xYC3eUHlduSL/OPWB8+RaDuQKDQxOWr7I3toy9bK319dz/zwHR5pPp89ZHhi9q/BKge7X7w5sv25/N397LHPvy4ed7Fb3wsfaC5fbbs79mrxQVL79VLXT1bMLxcaV2g25I/5b94++CP4i8unmD+KYvcywPm+Tv+28/DPRcH6Dh7yuccRHIIAoUGjlfHVP51LdDj0nGWih+uPIa9Fejl+mj33sf1z//XrJBUCPubeIFWSi0ItCl8VWn9Lfya7WGlx99Lv3jn316uf75u5m6w59IAZXbnKLxHECiE2ajm360EunXPQioFP1T+JcDaHZmA1izPTXpZeOjSi+eFn0QKtFrqVqDV8Gql67qOVweRNn4rFLowYEGgf79O/PPL4m/UKAr0a8HW4AkECkFyg+SvEj/NViLLf/Aofz97+nT18m39EV/9X2qUjnZ/Wb71vft95bjp8y/5KZPLtNrzVk9jqgu06SHh8FKlm5NMX66cuC44M+reh+z/L1+WfnHh1fwfLheCzZ/1ZNb0ErT6sS0CdQgChSDHaxfm72VXb9lXnsh+UlJa/V9qbD9rXMlv9adcXKtHHC9Tas/bKxOGFAAABH9JREFULtCmh9TDa5VunLZQes6D5aelh+uXlcXPU5cCXT7X+aTwp4YPLhCofxAohCho6rgqiMwiDae2r/8lFJf/w/H2xdrh4sG541YZKxseFj+ujBJovdSCQMvhtUoLTlscGsp5tE76WPj9gkBfrANWz9rYNAK9ASBQCFGwQlk+Xz//PJsEBVr4lxord2ztmKfeDdiw/rytAm18SPB4fbnSktPmL6f/fv3h6OIDzOkPf/qy+be1QFe/H/pTFQTqHwQKIQpnVG7+OD95tj40XRFo9V9qLN1RMFr91ePGhpXnjRFo+CEhgVYqrQj01m/5x6WLBx2uDxUtz2NCoBAEgUKIwku2taCK14uXBVr7lxobgW7+eZlac1z9eVsF2viQgECrldYEuv5sYfuhaOlwPQKFMggUQtRf1i1P7Ln94KfX/1r5DLT+LzVG8gq0VmlAoMvPFnJOXm0NikAhCAKFEPUPFo/XJ7/XDiLV/6VG/TPQ5QHxnj8DrVVaqqsq0Iyvv75aHm1HoBAEgUKI/Ah26Wh4wUbn5bfwgX8JxTUdha8dUm85Cp89snzQvfEhVx2vPy+9hT9e2Xz158dF1y39iEAhCAKFIJuTl1anPm7lk59DHhbo5l9qXHEeaNNJnetTLgMCXVn4cvUbTQ+5QqDrSkt1LQR6sbyf3eHGfQgUrgCBQpDF5T0fVrdhW52gmb/9XR5cWXhofQZ5/V9qhK5EWqmu4bKik8CVSNsL3/Mry0vXSJVKbXwLX6u0VFd+P9BP28sGttcs3U3/DLR49ikCdQgChTCba9JXN/UoXqO+FNPykPaLwL/UuOJa+OqB8vC18NtnK2T83ZPKQ/6m5SBSrdJAXavHHG5/UL4SqYNANyWXBwEcgUChgU/L83g2d2N6uxbMwcvNDTaWh6hr/1Jj44763Ziabq1UseH22b6fr04werw5/l4ptfk0pmql9brWD5lv7hSy98v3RIFuSy4PAvgBgUITl69mpfuBLu7keTt7B76+pHyeH6J+FPqXKlt3rO8Huvl54Oaey/uBrg6Hby9XXz/b969vZ4uI7QlM5VKvOJG+UmnBaSc/5ha+f7B5z336ajbZ3Lk0SaCFksuDAG5AoDBSSucT9QHfCw+dQaAwKranih6Wj2Hbg0ChMwgURkV+PDx/f//1bdMpUWYgUOgMAoUdUzrUvSR4YClM8Wr1fl+AXovrNQ2yIFDYMdd0yafylxGJgEBvKAgUdsx1XfI1/x7NzddhioBAbygIFAAgEQQKAJAIAgUASASBAgAkgkABABJBoAAAiSBQAIBEECgAQCIIFAAgEQQKAJAIAgUASASBAgAkgkABABJBoAAAiSBQAIBEECgAQCIIFAAgEQQKAJAIAgUASASBAgAkgkABABJBoAAAiSBQAIBEECgAQCIIFAAgEQQKAJAIAgUASASBAgAkgkABABJBoAAAiSBQAIBEECgAQCIIFAAgEQQKAJAIAgUASASBAgAkgkABABJBoAAAiSBQAIBEECgAQCIIFAAgEQQKAJAIAgUASOT/AxJXvZFsI3skAAAAAElFTkSuQmCC)

``` r
hist(data_longitudinal$sim_t2)
```

![](data:image/png;base64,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)

``` r
# Q-Q plots of SIM scores
qqnorm(data_longitudinal$sim_t1)
qqline(data_longitudinal$sim_t1)
```

![](data:image/png;base64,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)

``` r
qqnorm(data_longitudinal$sim_t2)
qqline(data_longitudinal$sim_t2)
```

![](data:image/png;base64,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)

**Step 5 - Assess present state bias**

If the SIM is not an ordinal variable with 12 response categories max,
apply linear transformation into an ordinal 0-10 score (using
sim_discretize = “auto”).

``` r
result <- sim_mic_lcfa(
mydata = data_longitudinal,      # Name of dataset
trt = "trat",           # Name of anchor
sim = c("sim_t1", "sim_t2"),      # Name of SIM at t1 and t2
aux = c("aux_t1", "aux_t2"),      # Name of AUX at t1 and t2
sim_discretize = "auto",      # Discretize if >12 levels
aux_ordered = TRUE,        # Treat as ordered indicator
B = 500            # Number of bootstraps
)

result$psb
```

    [1] 0.0152176

**Step 6 - Estimate the reliability of the anchor**

Although anchor reliability was already estimated in step 2, the
estimation is repeated here because its value is required as an input
for the `mic_iapm()` function

``` r
# The dataset for the tr_reliability function should only include the items (sim and aux) at baseline and follow-up and dichotomized anchor

data_longitudinal_item_anchor <- data_longitudinal[,c("aux_t1", "aux_t2", "sim_t1", "sim_t2", "trat")]

reliability <- tr_reliability(
data = data_longitudinal_item_anchor,   # Name of dataset
  anchor = "trat",          # Name of anchor
  xsec = FALSE,          # FALSE: longitudinal data
  pair_by = "suffix",        # Pairing method for items
  t1_suffix = "_t1",        # Suffix for t1 items
  t2_suffix = "_t2",        # Suffix for t2 items
  item_type = "mixed",
  continuous_items = c("sim_t1", "sim_t2")
)
```


    ================ ANCHOR RELIABILITY CFA MODEL ================


    # Factors
    F1 =~ aux_t1 + sim_t1 + trat
    F2 =~ aux_t2 + sim_t2 + trat

    # Correlated errors over time
    aux_t1 ~~ aux_t2
    sim_t1 ~~ sim_t2

    ===============================================================

``` r
reliability
```

    Longitudinal anchor / transition-rating reliability
    ---------------------------------------------
    Anchor variable: trat 
    Item type: mixed 
    Continuous items: sim_t1, sim_t2 
    Reliability R-squared: 0.7167 

**Step 7 - Estimate the change-based threshold and corresponding 95%
confidence interval**

``` r
change_based_threshold <- mic_iapm(
mydata = data_longitudinal,     # Name of dataset
mypred = "sim_change",      # Name of predictor score
  anchor = "trat",        # Name of anchor
anchor_reliability = reliability,  # Anchor reliability (see step 6)
nboot = 500          # Number of bootstrap samples
)

# Threshold estimate and 95% confidence interval
change_based_threshold$mic_ci
```

                  mic    lower    upper
    mic_pm   1.796962 1.342997 2.258766
    mic_apm  1.909425 1.424129 2.392988
    mic_iapm 2.058962 1.458107 2.679893

#### Worked example for estimating state-based thresholds (i.e., PASS)

**Step 1 – Create simulated cross-sectional data**

Check score direction

If necessary, reverse the coding of the items so that the scoring
direction of all variables is: higher is better

``` r
library(MiCT)
library(lavaan)
set.seed(123)
sim <- simdat(N=500, add_change = TRUE)

# Create cross-sectional dataset (with items at t2)
data_crosssectional <- sim$datw[, c(sim$item_names$t2_items, "trat")]

# Create a single-item measure from several items
data_crosssectional$sim_t2 <- rowSums(data_crosssectional[, paste0("item", 1:8, ".t2"), drop = FALSE])

# Create dataset with SIM, AUX, and anchor
data_crosssectional <- data_crosssectional[, c("item9.t2", "sim_t2", "trat")]

# Rename items
colnames(data_crosssectional) <- paste(c(paste("aux_t2"), paste("sim_t2"), paste("trat")))
```

**Step 2 - Assess the suitability of the anchor**

See Chapter 2

R script is provided in Supplementary Materials [Chapter
2](#sec-chapter-2)

**Step 3 – Assess the correlation between the SIM and AUX scores at
follow-up**

``` r
cor(data_crosssectional$sim_t2, data_crosssectional$aux_t2, method = "pearson")
```

    [1] 0.6150446

**Step 4 - Assess if the PROM scores are approximately normally
distributed**

``` r
# Histogram of SIM scores
hist(data_crosssectional$sim_t2)
```

![](data:image/png;base64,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)

``` r
# Q-Q plots of SIM scores
qqnorm(data_crosssectional$sim_t2)
qqline(data_crosssectional$sim_t2)
```

![](data:image/png;base64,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)

**Step 5 - Estimate the reliability of the anchor**

Although anchor reliability was already estimated in step 2, the
estimation is repeated here because its value is required as an input
for the `mic_iapm()` function

``` r
# The dataset for the tr_reliability function should only include the items (sim and aux) at follow-up and dichotomized anchor

reliability <- tr_reliability(
  data = data_crosssectional,     # Name of dataset
  anchor = "trat",        # Name of anchor
  xsec = TRUE,        # TRUE: for cross-sectional data
  item_type = "mixed",
  continuous_items = "sim_t2"  # SIM continuous; auxiliary item ordinal
)
```


    ================ ANCHOR RELIABILITY CFA MODEL ================


    # Factor
    F1 =~ aux_t2 + sim_t2 + trat

    ===============================================================

``` r
reliability
```

    Cross-sectional anchor reliability
    ---------------------------------------------
    Anchor variable: trat 
    Item type: mixed 
    Continuous items: sim_t2 
    Reliability R-squared: 0.1773 

**Step 6 - Estimate the state-based threshold and corresponding 95%
confidence interval**

``` r
state_based_threshold <- mic_iapm(
mydata = data_crosssectional,   # Name of dataset
mypred = "sim_t2",      # Name of predictor score
  anchor = "trat",        # Name of anchor
anchor_reliability = reliability,  # Anchor reliability (see step 5)
nboot = 500)        # Number of bootstrap samples

# Threshold estimates and 95% confidence intervals
state_based_threshold$mic_ci
```

                  mic    lower    upper
    mic_pm   14.82002 14.28878 15.27022
    mic_apm  14.90185 14.38061 15.40389
    mic_iapm 15.58940 14.51540 17.00192

### Interpretation

The `mic_iapm()` function returns threshold estimates based on the
original PM, APM, and IAPM methods, together with their corresponding
95% bootstrap confidence intervals when requested. The combined results
can be accessed using \$mic_ci, while the IAPM-specific estimate and
confidence interval can be extracted using \$mic_iapm and \$mic_iapm_ci,
respectively.

Before interpreting the estimated thresholds, several methodological
prerequisites and assumptions should be considered. First, a suitable
anchor is a fundamental prerequisite for IAPM. Second, the correlation
between the SIM and AUX should be 0.3. Third, the IAPM method assumes
that the relevant SIM scores are approximately normally distributed.
Finally, for change-based thresholds, PSB should preferably be limited
(i.e., \<0.4), as substantial PSB may reduce the precision of IAPM
estimates. If these method-specific assumptions are not met, alternative
estimation methods should be considered.

### Report

Report the following information in the manuscript
\[[7](#chapter7-ref-carrascolabra2022),[8](#chapter7-ref-terwee2021)\]:

Sample characteristics (e.g., number of participants, relevant
participant characteristics, treatment, and duration of follow-up).

Characteristics of the SIM (e.g., instrument, domain, score range,
scoring direction, and timing of administration), including descriptive
statistics for baseline, follow-up, and change scores, as applicable.
Specifically, report information about the distribution of the SIM
scores at both time points, as the IAPM method assumes normally
distributed data.

Characteristics of the AUX (e.g., instrument, domain, score range,
scoring direction, and timing of administration), including the
rationale for its selection.

The anchor question (including response options) used to estimate the
CIOV threshold, the timing of its administration, and how responses were
dichotomized

The proportion of patients classified as improved and not improved (MIC
and SCB) or in an acceptable and unacceptable symptom state (PASS)
according to the anchor

Anchor suitability assessments, including anchor reliability and PSB
(see Supplementary Materials [Chapter 2](#sec-chapter-2))

Correlation between the AUX and SIM

Estimated threshold and its corresponding 95% confidence interval

### References

1\.

Terluin B., Eekhout I., Terwee C.B. Improved adjusted minimal important
change took reliability of transition ratings into account. *J Clin
Epidemiol* 2022 148:48–53

2\.

Terluin B., Pua Y.H., Fromy P., Trigg A., Zwaard B. van der, Bjorner
J.B. Estimating the minimal important change of single-item measures
using the adjusted predictive modeling method or the longitudinal
confirmatory factor analysis method. *Qual Life Res* 2026 35(2):39

3\.

Terluin B., Fromy P., Trigg A., Terwee C.B., Bjorner J.B. Effect of
present state bias on minimal important change estimates: A simulation
study. *Qual Life Res* 2024 33(11):2963–2973

4\.

Eekhout I., Terluin B., Pua Y.H. [MiCT: Minimal important change and
threshold estimation](https://github.com/yhpua/MiCT). 2026

5\.

Terluin B., Eekhout I., Terwee C.B., Vet H.C. de. Minimal important
change (MIC) based on a predictive modeling approach was more precise
than MIC based on ROC analysis. *J Clin Epidemiol* 2015 68(12):1388–1396

6\.

Terluin B., Eekhout I., Terwee C.B. The anchor-based minimal important
change, based on receiver operating characteristic analysis or
predictive modeling, may need to be adjusted for the proportion of
improved patients. *J Clin Epidemiol* 2017 83:90–100

7\.

Carrasco-Labra A., Devji T., Qasim A., al et. Serious reporting
deficiencies exist in minimal important difference studies: Current
state and suggestions for improvement. *J Clin Epidemiol* 2022 150:25–32

8\.

Terwee C.B., Peipert J.D., Chapman R., al et. Minimal important change
(MIC): A conceptual clarification and systematic review of MIC estimates
of PROMIS measures. *Qual Life Res* 2021 30(10):2729–2754
