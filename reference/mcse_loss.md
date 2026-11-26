# Monte Carlo standard error for loss estimate in loss_post

See
[`loss_post`](https://chjackson.github.io/priordata/reference/loss_post.md).
Computed by bootstrap resampling.

## Usage

``` r
mcse_loss(sample_post, elicited, loss = "mad", B = 1000)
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

- B:

  Number of bootstrap samples.
