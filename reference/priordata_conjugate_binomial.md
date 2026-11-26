# Obtain binomial prior data by conjugacy given elicited quantiles and a sample from the vague prior

Obtain binomial prior data by conjugacy given elicited quantiles and a
sample from the vague prior

## Usage

``` r
priordata_conjugate_binomial(sample_prior, elicited, ...)
```

## Arguments

- sample_prior:

  Vector of samples of the probability of interest from the vague prior

- elicited:

  List of elicited information about a quantity, with components

  `quantiles` Vector of possible values for the quantity

  `probs` Vector of probabilities that the quantity is less than this
  quantile

- ...:

  Arguments passed to
  [`betareg::betareg`](https://rdrr.io/pkg/betareg/man/betareg.html).
