# Find optimal prior data for a continuous quantity of interest

Starts at an initial value, and searches for the prior data with the
lowest loss, using the Nelder-Mead method.

## Usage

``` r
priordata_opt_normal(
  sample_prior,
  elicited,
  pdata_init = NULL,
  loss = "mad",
  optim_control = NULL,
  ...
)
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

- pdata_init:

  Initial value for prior data. By default this is the conjugate
  approximation
  ([`priordata_conjugate_normal()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md)).
  List or data frame with components `y` and `n`.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.

- optim_control:

  List of control options passed as the `control` argument to
  [`optim()`](https://rdrr.io/r/stats/optim.html).

- ...:

  Further arguments passed to
  [`optim()`](https://rdrr.io/r/stats/optim.html).

## Value

A data frame with one row and columns `ybar` and `se`, the optimal prior
data.

## Details

The loss is defined by comparing the elicited CDF values with the
posterior CDF values at the same quantiles. The posterior is the one
produced by combining the prior data with the vague prior. Posterior CDF
values are estimated by importance sampling.

The quantity of interest may be an expectation or an individual-level
outcome.
