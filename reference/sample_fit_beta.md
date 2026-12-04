# Fit a Beta distribution to a Monte Carlo sample

Used by
[`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md)
to determine prior data for an outcome probability, using a conjugate
approximation.

## Usage

``` r
sample_fit_beta(sample_prior, probs = seq(0.01, 0.99, by = 0.01))
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- probs:

  Probabilities defining the sample quantiles that the Beta CDF is
  fitted to.

## Value

A data frame with components `a` and `b`, the shape parameters of the
fitted Beta.

## Details

The Beta is fitted by least squares: the shape parameters minimise the
sum of squared differences between the Beta CDF and the probabilities
`probs`, evaluated at the sample quantiles for those probabilities. This
is the same criterion used to fit the elicited quantiles in
[`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md).
Unlike maximum likelihood, it is well defined when the sample contains
values of exactly 0 or 1, which happens when a vague prior gives
probabilities that are numerically indistinguishable from 0 or 1.
