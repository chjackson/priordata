# Obtain binomial prior data by conjugacy given elicited quantiles and a sample from the vague prior.

Beta distributions are fitted to both the sample and the elicited
quantiles by least squares on the CDF scale (as in `fitdist` from the
`SHELF` package). See
[`sample_fit_beta`](https://chjackson.github.io/priordata/reference/sample_fit_beta.md)
for the fit to the sample.

The elicited information must include at least one credible limit below
0.4 (40%) and at least one above 0.6 (60%).

## Usage

``` r
priordata_conjugate_binomial(sample_prior, elicited = NULL, beta_elic = NULL)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF.

- beta_elic:

  TODOC

## Value

A data frame with the deduced prior data (as `y`,`n`), and the
parameters of the Beta prior and posterior.
