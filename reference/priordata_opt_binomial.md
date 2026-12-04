# Find optimal prior data for the probability of a binary outcome

Starts at the conjugate approximation to the prior data
([`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md))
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
  elicited CDF: `probs` is the elicited probability that the quantity of
  interest is less than `quantiles`. Both columns must be in ascending
  order, and `probs` must include at least one value below 0.4 and at
  least one above 0.6.

- pdata_init:

  Data frame with components `y` and `n` giving the initial values for
  the search. By default, the conjugate approximation from
  [`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md).

- w:

  Half-width of the window used to define the neighbourhood of points
  used in one iteration of the greedy search. The loss is computed for
  all points inside this neighbourhood.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.

- verbose:

  Logical: if `TRUE`, print progress of the search.

- diag:

  Logical: return optimisation diagnostics.

- cdf_x:

  Vector of values for the outcome probability at which to evaluate the
  CDF, when `diag = TRUE`. By default, `ppoints(100)`.

## Value

A data frame with one row and columns `y` and `n`, the optimal prior
data, and `loss`, the loss achieved by them.

If `diag = TRUE` then an attribute `"diag"` is added, a list with
components:

`loss`: data frame with components `y`, `n` and `loss`, giving the loss
for each `y`, `n` pair visited.

`cdf`: data frame with components `y`, `n`, `x` and `cdf`, giving the
posterior CDF of the quantity of interest at each value `x` from
`cdf_x`, for each `y`, `n` pair visited.

## Details

The loss is defined by comparing the elicited CDF values with the
posterior CDF values at the same quantiles. The posterior is produced by
combining the prior data with the vague prior. Posterior CDF values are
estimated by importance sampling.
