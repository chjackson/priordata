# Arguments shared across priordata functions

Arguments shared across priordata functions

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF. The quantiles must include at least one credible limit
  below 0.4 (40%) and at least one above 0.6 (60%).

- beta_elic:

  List with components `a` and `b` giving parameters of an elicited Beta
  prior.

- loss:

  `"mad"` for mean absolute deviation, `"mse"` for mean squared error or
  `"rmse"` for root mean squared error.
