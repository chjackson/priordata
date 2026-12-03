# Loss used to compare elicited information about quantity of interest with the proposed equivalent under the prior data model

Loss used to compare elicited information about quantity of interest
with the proposed equivalent under the prior data model

## Usage

``` r
lossfn(proposed, true, loss = "mad")
```

## Arguments

- proposed:

  proposed quantity, typically the CDF under the prior data model at a
  series of points

- true:

  true quantity, typically the elicited CDF at those points

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.
