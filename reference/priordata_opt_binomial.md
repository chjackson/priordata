# Find optimal prior data for the probability of a binary outcome

Starts at the conjugate approximation to the prior data
([`priordata_conjugate_binomial`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md))
and searches for an improvement using a greedy optimisation algorithm.

## Usage

``` r
priordata_opt_binomial(
  sample_prior,
  elicited,
  pdata_init = NULL,
  w = 5,
  loss = "mad",
  verbose = FALSE,
  diag = FALSE,
  cdf_x = NULL
)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF. The quantiles must include at least one credible limit
  below 0.4 (40%) and at least one above 0.6 (60%).

- pdata_init:

  Data frame with components y n giving initial values

- w:

  half-width of window used to define the neighbourhood of points used
  in one iteration of the greedy search. The loss is computed for all
  points inside this neighbourhood.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.

- verbose:

  logical: if `TRUE`, print progress of the search

- diag:

  logical: return optimisation diagnostics

- cdf_x:

  Vector of values for the outcome probability at which to evaluate the
  CDF, when `diag=TRUE`. By default, `ppoints(100)`.

## Value

A data frame with one row, giving the optimal prior data.

If `diag=TRUE` then an attribute `"diag"` is added, a list with
components:

`loss` data frame with components `y`, `n` and `loss`, giving loss for
each `y`, `n` pair visited

`sam` data frame of MCMC samples for the parameter of interest, with one
row per `y`, `n` and MCMC sample

`cdf` data frame with components `y`, `n`, `x` and `cdf`, giving CDF of
the parameter of interest at the ordinate given by `x`

`opt`: data frame with one row, the row of `loss` with the minimum loss

## Details

The loss is defined by comparing the elicited CDF values with the
posterior CDF values at the same quantiles. The posterior is produced by
combining the prior data with the vague prior. Posterior CDF values are
estimated by importance sampling.
