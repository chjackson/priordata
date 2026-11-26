# Fit a Beta distribution to a Monte Carlo sample

Used by
[`priordata_conjugate_binomial`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md)
to determine prior data for an outcome probability, using a conjugate
approximation.

## Usage

``` r
mle_fit_beta(sample_prior, ...)
```

## Arguments

- sample_prior:

  Vector of samples of the probability of interest from the vague prior

- ...:

  Arguments passed to
  [`betareg::betareg`](https://rdrr.io/pkg/betareg/man/betareg.html).
