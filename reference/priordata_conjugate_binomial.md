# Obtain binomial prior data by conjugacy given elicited quantiles and a sample from the vague prior

Beta distributions are fitted to both the sample and the elicited
quantiles by least squares on the CDF scale (as in `fitdist` from the
`SHELF` package). See
[`sample_fit_beta()`](https://chjackson.github.io/priordata/reference/sample_fit_beta.md)
for the fit to the sample. The prior data `(y, n)` are those that update
the Beta(`aprior`, `bprior`) fitted to the vague prior to the
Beta(`apost`, `bpost`) fitted to the elicited information, that is
`y = apost - aprior` and `n - y = bpost - bprior`, rounded to the
nearest integer.

If the elicited distribution is less informative than the vague prior,
`y` or `n - y` is negative, and a warning is given.

## Usage

``` r
priordata_conjugate_binomial(sample_prior, elicited = NULL, beta_elic = NULL)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF: `probs` is the elicited probability that the quantity of
  interest is less than `quantiles`. Both columns must be in ascending
  order, and `probs` must include at least one value below 0.4 and at
  least one above 0.6.

- beta_elic:

  List with components `a` and `b` giving the parameters of a Beta
  distribution representing the elicited information, used instead of
  `elicited`.

## Value

A data frame with one row and columns `y` and `n` (the prior data,
rounded to the nearest integer), `aprior` and `bprior` (the parameters
of the Beta fitted to the vague prior sample), and `apost` and `bpost`
(the parameters of the Beta fitted to the elicited information).
