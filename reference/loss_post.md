# Loss representing disagreement between elicited information about an arbitrary quantity and a sample from a posterior resulting from a "prior data" representation.

Loss representing disagreement between elicited information about an
arbitrary quantity and a sample from a posterior resulting from a "prior
data" representation.

## Usage

``` r
loss_post(sample_post, elicited, loss = "mad")
```

## Arguments

- sample_post:

  Sample from the posterior resulting from combining a vague prior with
  "prior data" representing an expert's additional knowledge

- elicited:

  List of elicited information about a quantity, with components

  `quantiles` Vector of possible values for the quantity

  `probs` Vector of probabilities that the quantity is less than this
  quantile

- loss:

  `"mad"`, `"mse"` or `"rmse"`.

## Value

Sum of squared difference between posterior and elicited probabilities
