# Arguments shared across priordata functions

Arguments shared across priordata functions

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF: `probs` is the elicited probability that the quantity of
  interest is less than `quantiles`. Both columns must be in ascending
  order, and `probs` must include at least one value below 0.4 and at
  least one above 0.6.

- beta_elic:

  List with components `a` and `b` giving the parameters of a Beta
  distribution representing the elicited information, used instead of
  `elicited`.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.
