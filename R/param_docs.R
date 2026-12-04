#' Arguments shared across priordata functions
#'
#' @param sample_prior Vector of samples of the quantity of interest
#'   from the vague prior.
#'
#' @param elicited Data frame with columns `quantiles` and `probs`,
#'   giving points on the elicited CDF: `probs` is the elicited
#'   probability that the quantity of interest is less than
#'   `quantiles`.  Both columns must be in ascending order, and `probs`
#'   must include at least one value below 0.4 and at least one above
#'   0.6.
#'
#' @param beta_elic List with components `a` and `b` giving the
#'   parameters of a Beta distribution representing the elicited
#'   information, used instead of `elicited`.
#'
#' @param loss `"mad"` for mean absolute deviation, `"mse"` for mean
#'   squared error or `"rmse"` for root mean squared error.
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
