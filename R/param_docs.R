#' Arguments shared across priordata functions
#'
#' @param sample_prior Vector of samples of the quantity of interest
#'   from the vague prior.
#'
#' @param elicited Data frame with columns `quantiles` and `probs`,
#'   giving points on the elicited CDF.  The quantiles must include at
#'   least one credible limit below 0.4 (40%) and at least one above
#'   0.6 (60%).
#'
#' @param beta_elic List with components `a` and `b` giving parameters
#' of an elicited Beta prior.
#'
#' @param loss \code{"mad"} for mean absolute deviation, \code{"mse"} for mean squared error or \code{"rmse"} for root mean squared error.
#'
#' @name priordata_params
#' @keywords internal
NULL

#' Arguments shared across priordata functions relating to binary outcomes
#'
#' @param pdata Prior data, as a list or data frame with components
#'   `y` and `n`, giving an outcome count and denominator
#'   respectively.
#' @name priordata_params_binomial
#' @keywords internal
NULL

#' Arguments shared across priordata functions relating to normal outcomes
#'
#' @param pdata Prior data, defined by an empirical mean and its
#'   standard error: a list or data frame with components `ybar` and
#'   `se`.
#' @name priordata_params_normal
#' @keywords internal
NULL
