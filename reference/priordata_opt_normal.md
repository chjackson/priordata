# Find optimal prior data for the expectation of a continuous outcome

Starts at the conjugate solution and searches for an improvement using
the Nelder-Mead method. To save and explore the optimisation process,
call `normal_opt()` directly.

Uses the importance sampling posterior based on the vague prior and
binomial likelihood for a single outcome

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
  elicited CDF.

- loss:

  `"mad"`, `"mse"` or `"rmse"`.

## Value

A data frame with one row, giving the optimal prior data.
