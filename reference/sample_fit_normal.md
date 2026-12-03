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
