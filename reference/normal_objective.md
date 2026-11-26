# Objective function for searching for optimal prior data that minimises loss between posterior and elicited information

Parameterised in `optim` style

## Usage

``` r
normal_objective(
  par,
  elicited,
  mixprior = NULL,
  model_fn = NULL,
  file = NULL,
  ...
)
```

## Arguments

- par:

  Prior data as vector transformed to real line: empirical mean and
  standard error of implicit normal sample

- elicited:

  List of elicited information about a quantity, with components

  `quantiles` Vector of possible values for the quantity

  `probs` Vector of probabilities that the quantity is less than this
  quantile

- mixprior:

  Required if `model_fn` not specified. TODO DOC

- model_fn:

  Function mapping pdata to posterior sample for estimand TODO examples

- file:

  File to write logging output to (not done by default).

- ...:

  Optional arguments passed to `model_fn`.
