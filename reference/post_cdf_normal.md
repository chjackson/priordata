# Posterior CDF of a normal mean given vague prior and prior data alone

Computed by self-normalised importance sampling, with the sample from
the vague prior as the proposal. The prior data are an empirical mean
`ybar` with standard error `se`, so the likelihood of each prior draw
`theta` is that of `ybar ~ N(theta, se)`, a normal distribution with
mean `theta` and standard deviation `se`. The posterior CDF at `q` is
estimated by the weighted proportion of prior draws that are less than
or equal to `q`.

## Usage

``` r
post_cdf_normal(
  sample_prior,
  pdata,
  q,
  mcse = c("delta", "boot", "none"),
  B = 1000,
  diag = FALSE
)
```

## Arguments

- sample_prior:

  Either a vector of samples of the quantity of interest from the vague
  prior, or a function with no arguments that returns a new, independent
  vector of such samples each time it is called. If a function, it is
  called once for the estimate, and once for each bootstrap replicate if
  `mcse = "boot"`.

- pdata:

  Prior data, defined by an empirical mean and its standard error: a
  list or data frame with components `ybar` and `se`.

- q:

  Vector of points at which to evaluate the posterior CDF.

- mcse:

  Method for the Monte Carlo standard error:

  `"delta"` (default): delta method for a self-normalised importance
  sampling estimator. Fast, and reliable if the Pareto k-hat diagnostic
  of the weights is below about 0.7.

  `"boot"`: bootstrap. If `sample_prior` is a vector, each replicate
  resamples it with replacement. If `sample_prior` is a function, each
  replicate is computed from a new sample obtained by calling it, so the
  standard error is the empirical standard deviation of independent
  repeats of the estimate.

  `"none"`: no standard error.

- B:

  Number of bootstrap replicates, if `mcse = "boot"`.

- diag:

  If `TRUE`, then importance sampling diagnostics, as returned by
  [`loo::psis()`](https://mc-stan.org/loo/reference/psis.html), are
  included in the `"psis"` attribute of the result.

## Value

As
[`post_cdf_binomial()`](https://chjackson.github.io/priordata/reference/post_cdf_binomial.md).
