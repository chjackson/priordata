# Loss for normal prior data, estimated by importance sampling

As
[`loss_cdf_binomial()`](https://chjackson.github.io/priordata/reference/loss_cdf_binomial.md),
but for prior data defined by an empirical mean and standard error, with
the posterior CDF estimated by
[`post_cdf_normal()`](https://chjackson.github.io/priordata/reference/post_cdf_normal.md).

## Usage

``` r
loss_cdf_normal(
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

  Prior data, defined by an empirical mean and its standard error: a
  list or data frame with components `ybar` and `se`, as returned by
  [`priordata_conjugate_normal()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md).

- sample_prior:

  Either a vector of samples of the quantity of interest from the vague
  prior, or a function with no arguments that returns a new, independent
  vector of such samples each time it is called. If a function, it is
  called once for the estimate, and once for each bootstrap replicate if
  `mcse = "boot"`.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF.

- loss:

  `"mad"`, `"mse"` or `"rmse"`.

- mcse:

  Method for the Monte Carlo standard error of the loss:

  `"delta"` (default): delta method. Fast, but unreliable when the
  differences between the posterior and elicited CDF are no larger than
  their own Monte Carlo errors, which is typically the case near the
  optimal prior data.

  `"boot"`: bootstrap, as described in
  [`post_cdf_binomial()`](https://chjackson.github.io/priordata/reference/post_cdf_binomial.md).
  Slower, but accounts for the nonlinearity of the loss.

  `"none"`: no standard error.

- B:

  Number of bootstrap replicates, if `mcse = "boot"`.

- diag:

  Return importance sampling diagnostics, in particular Pareto k-hat.

## Value

As
[`loss_cdf_binomial()`](https://chjackson.github.io/priordata/reference/loss_cdf_binomial.md).
