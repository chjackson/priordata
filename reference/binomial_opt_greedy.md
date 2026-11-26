# Greedy optimisation procedure to find optimal binomially-distributed prior data representing elicited judgements about a probability

Greedy optimisation procedure to find optimal binomially-distributed
prior data representing elicited judgements about a probability

## Usage

``` r
binomial_opt_greedy(pdata_init, model_fn, mixprior, elicited, w = 5)
```

## Arguments

- pdata_init:

  data frame with components y n giving initial values

- model_fn:

  Function with one argument, a 1-row data frame or list with components
  y and n, and returning a sample from the posterior given just this
  dataset and no other data. This sample is to be equated with the
  elicited information.

- mixprior:

  Specification of a mixture of normal distributions used to approximate
  the "vague" prior for the parameter of interest, that is the prior
  that excludes the "expert" information. A list or data frame with
  components `means`, `sds` and `probs`, each a vector giving the normal
  means, SDs and mixture weights for each mixture component.

  Used if and only if `model_fn` is not specified.

- elicited:

  List of elicited information about a quantity, with components

  `quantiles` Vector of possible values for the quantity

  `probs` Vector of probabilities that the quantity is less than this
  quantile

- w:

  half-width of window used to define the neighbourhood of points used
  in one iteration of the greedy search. The loss is computed for all
  points inside this neighbourhood.

## Value

list with components

`loss` data frame with components y, n and loss, giving loss for each
y,n pair

`sam` data frame of MCMC samples for the parameter of interest, with one
row per y, n and MCMC sample.

`ecdf` data frame with components y, n, x and ecdf, giving ECDF of the
parameter of interest at the ordinate given by x

`opt` (for convenience) data frame with one row, the row of `loss` with
the minimum loss
