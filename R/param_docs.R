#' Arguments shared across priordata functions
#'
#' @param sample_prior Vector of samples of the quantity of interest
#'   from the vague prior.
#'
#' @param elicited Data frame with columns `quantiles` and `probs`,
#'   giving points on the elicited CDF.
#'
#' @param beta_elic TODOC
#'
#' @param loss \code{"mad"}, \code{"mse"} or \code{"rmse"}.
#'
#' @name priordata_params
#' @keywords internal
NULL

#' Arguments shared across priordata functions relating to binary outcomes
#'
#' @param pdata Prior data (y and n)
#' @name priordata_params_binomial
#' @keywords internal
NULL

#' Arguments shared across priordata functions relating to normal outcomes
#'
#' @param pdata Prior data, defined by an empirical mean and its
#'   standard error: a list or data frame with components `ybar` and
#'   `se`, as returned by [priordata_conjugate_normal()].
#' @name priordata_params_normal
#' @keywords internal
NULL
