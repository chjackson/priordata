# Fit a Normal distribution to a Monte Carlo sample

Used by
[`priordata_conjugate_normal`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md)
to determine prior data for an expectation, using a conjugate
approximation.

## Usage

``` r
sample_fit_normal(sample_prior)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

## Value

A data frame with components `mu` and `sigma`, the mean and standard
deviation of the fitted Normal.

## Details

The Normal is fitted to the sample here by taking the mean as the median
sample, and the SD as the difference between the 0.975 and 0.025
quantile, divided by about 4 (the difference between the corresponding
normal quantiles).
