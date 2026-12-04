# Fit a normal distribution to a Monte Carlo sample

Used by
[`priordata_conjugate_normal()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md)
to determine prior data for a continuous quantity of interest, using a
conjugate approximation.

## Usage

``` r
sample_fit_normal(sample_prior)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

## Value

A data frame with components `mu` and `sigma`, the mean and standard
deviation of the fitted normal.

## Details

The normal is fitted to the sample by taking the mean as the sample
median, and the SD as the difference between the 0.975 and 0.025 sample
quantiles, divided by `qnorm(0.975) - qnorm(0.025)` (about 3.92), the
difference between the corresponding standard normal quantiles.
