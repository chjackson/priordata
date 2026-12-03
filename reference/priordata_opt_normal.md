# Find optimal prior data for the expectation of a continuous outcome

Starts at the conjugate approximation to the prior data
([`priordata_conjugate_normal`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md))
and searches for an improvement using the Nelder-Mead method.

## Usage

``` r
priordata_opt_normal(
  sample_prior,
  elicited,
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
  elicited CDF. The quantiles must include at least one credible limit
  below 0.4 (40%) and at least one above 0.6 (60%).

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

A data frame with one row, giving the optimal prior data.

## Details

The loss is defined by comparing the elicited CDF values with the
posterior CDF values at the same quantiles. The posterior is the one
produced by combining the prior data with the vague prior. Posterior CDF
values are estimated by importance sampling.
