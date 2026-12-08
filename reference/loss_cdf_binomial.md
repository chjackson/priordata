# Loss for binomial prior data, estimated by importance sampling

Compares the posterior CDF from combining the vague prior with the prior
data, estimated by
[`post_cdf_binomial()`](https://chjackson.github.io/priordata/reference/post_cdf_binomial.md),
with the elicited CDF at the elicited quantiles, and returns the loss
with its Monte Carlo standard error.

## Usage

``` r
loss_cdf_binomial(
  pdata,
  sample_prior,
  elicited,
  loss = "mad",
  mcse = c("delta", "boot", "none"),
  B = 1000,
  diag = FALSE
)
```

## Arguments

- pdata:

  Prior data, as a list or data frame with components `y` and `n`,
  giving an outcome count and denominator respectively.

- sample_prior:

  Either a vector of samples of the quantity of interest from the vague
  prior, or a function with no arguments that returns a new, independent
  vector of such samples each time it is called. If a function, it is
  called once for the estimate, and once for each bootstrap replicate if
  `mcse = "boot"`.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF: `probs` is the elicited probability that the quantity of
  interest is less than `quantiles`. Both columns must be in ascending
  order, and `probs` must include at least one value below 0.4 and at
  least one above 0.6.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.

- mcse:

  Method for the Monte Carlo standard error of the loss:

  `"delta"` (default): delta method. Fast, but unreliable when the
  differences between the posterior and elicited CDF are no larger than
  their own Monte Carlo errors, which is typically the case near the
  optimal prior data. Undefined (`NA`, with a warning) if
  `loss = "rmse"` and the loss is exactly 0.

  `"boot"`: bootstrap, as described in
  [`post_cdf_binomial()`](https://chjackson.github.io/priordata/reference/post_cdf_binomial.md).
  Slower, but accounts for the nonlinearity of the loss.

  `"none"`: no standard error.

- B:

  Number of bootstrap replicates, if `mcse = "boot"`.

- diag:

  If `TRUE`, then importance sampling diagnostics, as returned by
  [`loo::psis()`](https://mc-stan.org/loo/reference/psis.html), are
  included in the `"psis"` attribute of the result.

## Value

The loss, with attribute `"mcse"` (unless `mcse = "none"`). With
`mcse = "boot"` and `sample_prior` given as a vector, the attribute
`"bias"` holds the bootstrap estimate of the bias, the mean of the
bootstrap losses minus the loss. Noise in the CDF estimates inflates the
loss on average, since all the losses are convex, so this is typically
positive. It matters when it is comparable to the loss.
