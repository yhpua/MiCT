# Display Longitudinal CFA Diagnostics and MIC Estimates

Display Longitudinal CFA Diagnostics and MIC Estimates

## Usage

``` r
# S3 method for class 'mic_lcfa'
print(x, digits = 3, ...)
```

## Arguments

- x:

  A fitted `mic_lcfa` result.

- digits:

  Number of decimal places for numeric output (default 3).

- ...:

  Unused.

## Value

`x`, invisibly.

## Examples

``` r
# \donttest{
set.seed(123)
sim <- simdat(N = 300)
dat <- sim$datw[, c(paste0("item", 1:10, ".t1"),
                   paste0("item", 1:10, ".t2"), "trat")]
out <- mic_lcfa(dat, trt = "trat", B = 0, score_method = "cfa",
                print_model = FALSE, verbose = FALSE)
out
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
#> 
#> [2] Model fit indices
#>    CFI   TLI RMSEA  SRMR
#>  0.995 0.994 0.017 0.049
#> 
#> [3] Modification indices
#>       lhs op      rhs     mi    epc sepc.all
#>        F2 =~ item7.t1 15.721  0.199    0.148
#>        F1 =~ item1.t2 15.375  0.236    0.156
#>        F1 =~ item6.t2  9.245  0.151    0.119
#>        F2 =~ item4.t1  6.223 -0.131   -0.100
#>  item7.t1 ~~ item6.t2  5.743  0.234    0.250
#>  item3.t1 ~~ item7.t2  5.069 -0.218   -0.237
#>  item7.t1 ~~     trat  5.067  0.416    0.416
#> 
#> [4] MIC estimation
#> Present-state bias: -0.162 
#> MIC theta: 0.404 
#> Score method: cfa 
#> MIC expected test score: 2.693 
# }
```
