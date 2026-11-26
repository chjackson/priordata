# Calculate loss for a range of proposed binomial data y, n

Calculate loss for a range of proposed binomial data y, n

## Usage

``` r
pdata_to_sam_binomial(
  pdata,
  model_fn = NULL,
  mixprior = NULL,
  elicited,
  ecdf_x = NULL,
  loss = "mad"
)
```

## Arguments

- pdata:

  data frame with one row for each proposed prior dataset TODO MORE ??
  INITIAL VALUE??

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

- ecdf_x:

  Vector of probabilities at which to evaluate the CDF. By default,
  `ppoints(100)`.

- loss:

  `"mad"`, `"mse"` or `"rmse"`.

## Value

tidy data frame with the loss for each proposed dataset given the
supplied elicited data.
