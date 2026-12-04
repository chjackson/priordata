# Loss comparing elicited and proposed information about the quantity of interest

Summarises the differences between two vectors as a single number: the
mean absolute deviation, mean squared error or root mean squared error.
Used to measure how well the posterior from the vague prior and a
proposed prior dataset agrees with the elicited information.

## Usage

``` r
lossfn(proposed, true, loss = "mad")
```

## Arguments

- proposed:

  Proposed quantity, typically the posterior CDF under the proposed
  prior data at a series of points.

- true:

  Target quantity, typically the elicited CDF at those points.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.

## Value

The loss, a single number.
