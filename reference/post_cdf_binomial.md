# Posterior CDF of a binomial probability given vague prior and prior data alone

Computed by self-normalised importance sampling, with the sample from
the vague prior as the proposal. The posterior CDF at `q` is estimated
by the weighted proportion of prior draws that are less than or equal to
`q`, with weights given by the binomial likelihood of the prior data.

## Usage

``` r
post_cdf_binomial(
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

  Prior data, as a list or data frame with components `y` and `n`,
  giving an outcome count and denominator respectively.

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

Vector of the same length as `q`, giving the posterior CDF at each
point. Unless `mcse = "none"`, the attribute `"mcse"` gives the Monte
Carlo standard error of each estimate.
