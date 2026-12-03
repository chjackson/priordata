# Greedy optimisation procedure to find optimal binomially-distributed prior data representing elicited judgements about a probability

Greedy optimisation procedure to find optimal binomially-distributed
prior data representing elicited judgements about a probability

## Usage

``` r
binomial_opt_greedy(
  pdata_init,
  sample_prior,
  elicited,
  w = 5,
  loss = "mad",
  verbose = FALSE
)
```

## Arguments

- pdata_init:

  data frame with components y n giving initial values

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

list with components

`loss` data frame with components y, n and loss, giving loss for each
y,n pair

`sam` data frame of MCMC samples for the parameter of interest, with one
row per y, n and MCMC sample.

`cdf` data frame with components y, n, x and cdf, giving CDF of the
parameter of interest at the ordinate given by x

`opt`: data frame with one row, the row of `loss` with the minimum loss
