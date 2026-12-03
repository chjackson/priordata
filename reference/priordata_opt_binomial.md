# Find optimal prior data for a binomial probability by numerical search

Starts at the conjugate solution and searches for an improvement using a
greedy optimisation algorithm. To save and explore the optimisation
process, call
[`binomial_opt_greedy()`](https://chjackson.github.io/priordata/reference/binomial_opt_greedy.md)
directly.

Uses the importance sampling posterior based on the vague prior and
binomial likelihood for a single outcome

## Usage

``` r
priordata_opt_binomial(
  sample_prior,
  elicited,
  w = 5,
  loss = "mad",
  verbose = FALSE
)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF.

- w:

  half-width of window used to define the neighbourhood of points used
  in one iteration of the greedy search. The loss is computed for all
  points inside this neighbourhood.

- loss:

  `"mad"`, `"mse"` or `"rmse"`.

- verbose:

  logical: if TRUE, print progress of the search

## Value

A data frame with one row, giving the optimal prior data.
