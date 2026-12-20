# Print Dimensionality Assessment Summary

Displays the model syntax, fit indices, modification indices, and (for
valid bifactor models) ECV, omega hierarchical, and PUC. For
longitudinal analyses the first occasion is T1 and the second is T2.

## Usage

``` r
# S3 method for class 'mim_dimen'
print(x, ...)
```

## Arguments

- x:

  An object returned by
  [`mim_dimen()`](https://yhpua.github.io/MiCT/reference/mim_dimen.md).

- ...:

  Unused additional arguments.

## Value

`x`, invisibly.

## Examples

``` r
if (FALSE) { # \dontrun{
set.seed(123)
sim <- simdat(N = 200)
x <- mim_dimen(sim$datw[, sim$item_names$t1_items], xsec = TRUE,
               verbose = FALSE)
x
} # }
```
