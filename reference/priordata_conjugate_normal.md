# Obtain normal prior data by conjugacy given elicited quantiles and a sample from the vague prior

A normal distribution is fitted to the vague prior sample as described
in
[`sample_fit_normal()`](https://chjackson.github.io/priordata/reference/sample_fit_normal.md),
and another is fitted to the elicited quantiles by least squares on the
CDF scale (as in `fitdist` from the `SHELF` package). The prior data
`(ybar, se)` are those that update the first normal to the second by the
conjugate normal-normal update with known variance.

The elicited distribution must have a smaller SD than the normal fitted
to the vague prior sample, otherwise an error is given.

## Usage

``` r
priordata_conjugate_normal(sample_prior, elicited)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Either a data frame with columns `quantiles` and `probs`, as described
  in
  [`priordata_opt_normal()`](https://chjackson.github.io/priordata/reference/priordata_opt_normal.md),
  or a list with components `mean` and `sd` (in that order), giving the
  mean and SD of an elicited normal distribution directly.

## Value

A data frame with components `ybar` and `se`, the empirical mean and
standard error comprising the prior data.
