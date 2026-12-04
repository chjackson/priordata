##' Fit a Beta distribution to elicited probabilities
##'
##' Simplified version of `SHELF::fitdist`, restricted to a single expert
##' and a Beta distribution on \[0, 1\].  Gives the same answer as
##' `SHELF::fitdist(vals, probs, lower = 0, upper = 1)$Beta`.
##'
##' The shape parameters are chosen to minimise the sum of squared
##' differences between the elicited probabilities and the Beta CDF at
##' `vals`.
##'
##' @param vals Vector of elicited values (e.g. quantiles), in ascending
##'   order, all in \[0, 1\].
##'
##' @param probs Vector of the same length as `vals`, giving the
##'   cumulative probabilities P(X <= vals), in ascending order.  At least one
##'   must be below 0.4 and at least one above 0.6.
##'
##' @return A data frame with one row and columns `shape1` and `shape2`.
##'   The attribute `"ssq"` holds the minimised sum of squares.
##'
##' @noRd
fit_beta_elic <- function(vals, probs){
  el <- check_elic(vals, probs, lower = 0, upper = 1)
  v_inc <- el$vals
  p_inc <- el$probs

  ## Starting values: moment-match a Beta to the normal approximation
  m <- el$mean
  v <- el$var
  alp <- abs(m^3 / v * (1/m - 1) - m)
  bet <- abs(alp / m - alp)
  if (identical(p_inc, v_inc))   # elicited values consistent with Uniform
    alp <- bet <- 1

  fit_beta_lsq(v_inc, p_inc, start = c(alp, bet))
}

##' Least-squares fit of a Beta distribution to points on its CDF
##'
##' Finds the Beta distribution whose CDF is closest, in the sum of
##' squares, to the given points.  This is the fitting step shared by
##' `fit_beta_elic()` (elicited quantiles) and `sample_fit_beta()`
##' (quantiles of a Monte Carlo sample).  It is the same objective as
##' `SHELF::fitdist`, minimised by Nelder-Mead on the log scale.
##'
##' @param vals Vector of values in \[0, 1\].  Ties are allowed.
##'
##' @param probs Vector of the same length as `vals`, giving the target
##'   values of the Beta CDF at `vals`.
##'
##' @param start Starting values for `shape1` and `shape2`, both
##'   positive.
##'
##' @return A data frame with one row and columns `shape1` and `shape2`.
##'   The attribute `"ssq"` holds the minimised sum of squares.
##'
##' @noRd
fit_beta_lsq <- function(vals, probs, start){
  beta_error <- function(par){
    sum((pbeta(vals, exp(par[1]), exp(par[2])) - probs)^2)
  }
  fit <- optim(log(start), beta_error)
  if (fit$convergence != 0)
    warning("optim did not converge when fitting the Beta distribution")

  res <- data.frame(shape1 = exp(fit$par[1]), shape2 = exp(fit$par[2]))
  attr(res, "ssq") <- fit$value
  res
}

##' Fit a normal distribution to elicited probabilities
##'
##' Simplified version of `SHELF::fitdist`, restricted to a single expert
##' and a normal distribution.  Gives the same answer as
##' `SHELF::fitdist(vals, probs)$Normal`.
##'
##' The mean and standard deviation are chosen to minimise the sum of
##' squared differences between the elicited probabilities and the
##' normal CDF at `vals`.
##'
##' @param vals Vector of elicited values (e.g. quantiles), in ascending
##'   order.
##'
##' @param probs Vector of the same length as `vals`, giving the
##'   cumulative probabilities P(X <= vals), in ascending order.  At
##'   least one must be below 0.4 and at least one above 0.6.
##'
##' @return A list with components `mu` and `sigma`.  The attribute
##'   `"ssq"` holds the minimised sum of squares.
##'
##' @noRd
fit_normal_elic <- function(vals, probs){
  el <- check_elic(vals, probs)
  fit_normal_lsq(el$vals, el$probs, start = c(el$mean, sqrt(el$var)))
}

##' Least-squares fit of a normal distribution to points on its CDF
##'
##' The normal counterpart of `fit_beta_lsq()`: finds the normal
##' distribution whose CDF is closest, in the sum of squares, to the
##' given points.  It is the same objective as `SHELF::fitdist`,
##' minimised by Nelder-Mead over the mean and log standard deviation.
##'
##' @param vals Vector of values.
##'
##' @param probs Vector of the same length as `vals`, giving the target
##'   values of the normal CDF at `vals`.
##'
##' @param start Starting values for the mean and standard deviation.
##'
##' @return A list with components `mu` and `sigma`.  The attribute
##'   `"ssq"` holds the minimised sum of squares.
##'
##' @noRd
fit_normal_lsq <- function(vals, probs, start){
  normal_error <- function(par){
    sum((pnorm(vals, par[1], exp(par[2])) - probs)^2)
  }
  fit <- optim(c(start[1], log(start[2])), normal_error)
  if (fit$convergence != 0)
    warning("optim did not converge when fitting the normal distribution")

  res <- list(mu = fit$par[1], sigma = exp(fit$par[2]))
  attr(res, "ssq") <- fit$value
  res
}

##' Check elicited values and probabilities, and approximate them by a normal
##'
##' Shared by `fit_beta_elic()` and `fit_normal_elic()`.  Applies the
##' same checks as `SHELF::fitdist`, drops probabilities of exactly 0
##' or 1, and computes the mean and variance of the normal distribution
##' passing through the outermost remaining points, which are used as
##' starting values for the fits.
##'
##' @param vals,probs Elicited values and cumulative probabilities.
##'
##' @param lower,upper Limits on the elicited values.
##'
##' @return A list with components `vals` and `probs` (the points with
##'   probabilities strictly between 0 and 1), and `mean` and `var`.
##'
##' @noRd
check_elic <- function(vals, probs, lower = -Inf, upper = Inf){
  if (length(vals) != length(probs))
    stop("`vals` and `probs` must have the same length")
  if (any(probs < 0 | probs > 1))
    stop("probabilities must be between 0 and 1")
  if (any(vals < lower | vals > upper))
    stop(sprintf("elicited values must be between %s and %s", lower, upper))
  inc <- (probs > 0) & (probs < 1)
  if (sum(inc) < 1)
    stop("need at least one probability between 0 and 1")
  if (!(min(probs[inc]) < 0.4 && max(probs[inc]) > 0.6))
    stop("need at least one probability below 0.4 and one above 0.6")
  if (any(diff(probs) < 0))
    stop("probabilities must be specified in ascending order")
  if (any(diff(vals) <= 0))
    stop("values must be specified in ascending order")

  v_inc <- vals[inc]
  p_inc <- probs[inc]
  minq <- qnorm(min(p_inc))
  maxq <- qnorm(max(p_inc))
  list(vals = v_inc, probs = p_inc,
       mean = (min(v_inc) * maxq - max(v_inc) * minq) / (maxq - minq),
       var = ((max(v_inc) - min(v_inc)) / (maxq - minq))^2)
}
