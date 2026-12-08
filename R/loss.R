
#' Loss for binomial prior data, estimated by importance sampling
#'
#' Compares the posterior CDF from combining the vague prior with the
#' prior data, estimated by [post_cdf_binomial()], with the elicited
#' CDF at the elicited quantiles, and returns the loss with its Monte
#' Carlo standard error.
#'
#' @inheritParams post_cdf_binomial
#' @inheritParams priordata_params
#'
#' @param mcse Method for the Monte Carlo standard error of the loss:
#'
#'   `"delta"` (default): delta method.  Fast, but unreliable when
#'   the differences between the posterior and elicited CDF are no
#'   larger than their own Monte Carlo errors, which is typically the
#'   case near the optimal prior data.  Undefined (`NA`, with a
#'   warning) if `loss = "rmse"` and the loss is exactly 0.
#'
#'   `"boot"`: bootstrap, as described in [post_cdf_binomial()].
#'   Slower, but accounts for the nonlinearity of the loss.
#'
#'   `"none"`: no standard error.
#'
#' @return The loss, with attribute `"mcse"` (unless `mcse = "none"`).
#'   With `mcse = "boot"` and `sample_prior` given as a vector, the
#'   attribute `"bias"` holds the bootstrap estimate of the bias, the
#'   mean of the bootstrap losses minus the loss.  Noise in the CDF
#'   estimates inflates the loss on average, since all the losses are
#'   convex, so this is typically positive.  It matters when it is
#'   comparable to the loss.
#'
#' @export
loss_cdf_binomial <- function(pdata, sample_prior, elicited, loss = "mad",
                              mcse = c("delta", "boot", "none"), B = 1000,
                              diag=FALSE){
  loglik <- function(theta) dbinom(pdata$y, pdata$n, theta, log = TRUE)
  loss_is(sample_prior, loglik, elicited, loss, match.arg(mcse), B, diag)
}


#' Loss for normal prior data, estimated by importance sampling
#'
#' As [loss_cdf_binomial()], but for prior data defined by an
#' empirical mean and standard error, with the posterior CDF estimated
#' by [post_cdf_normal()].
#'
#' @inheritParams priordata_params_normal
#' @inheritParams loss_cdf_binomial
#'
#' @return As [loss_cdf_binomial()].
#'
#' @export
loss_cdf_normal <- function(pdata, sample_prior, elicited, loss = "mad",
                            mcse = c("delta", "boot", "none"), B = 1000,
                            diag=FALSE){
  loglik <- function(theta) dnorm(pdata$ybar, theta, pdata$se, log = TRUE)
  loss_is(sample_prior, loglik, elicited, loss, match.arg(mcse), B, diag)
}


##' Importance sampling estimate of the loss, with Monte Carlo error
##'
##' Shared by `loss_cdf_binomial()` and `loss_cdf_normal()`.
##'
##' The delta-method standard error treats the loss as a function of
##' the CDF estimates F_j at the elicited points q_j.  With gradient
##' g_j of the loss with respect to F_j, each draw has influence value
##' psi_i = sum_j g_j (I(theta_i <= q_j) - F_j), and the standard
##' error is sqrt(sum_i w_i^2 psi_i^2) for normalised weights w_i.
##' This accounts for the correlation between the F_j, which share the
##' same draws.
##'
##' @inheritParams post_cdf_is
##'
##' @noRd
loss_is <- function(sample_prior, loglik, elicited, loss, mcse, B,
                    diag=FALSE){
  q <- elicited$quantiles
  p <- elicited$probs
  theta <- prior_draws(sample_prior)
  w <- norm_weights(loglik(theta))
  cdf <- cdf_weighted(theta, w, q)
  res <- lossfn(cdf, p, loss)

  if (mcse == "delta"){
    d <- cdf - p
    m <- length(q)
    if (loss == "rmse" && res == 0){
      ## sqrt is not differentiable at 0, so the delta method fails
      warning("delta-method standard error is undefined for an rmse loss of 0: use mcse = \"boot\"")
      attr(res, "mcse") <- NA_real_
    } else {
      g <- switch(loss,
                  "mse" = 2 * d / m,
                  "rmse" = d / (m * res),
                  "mad" = sign(d) / m)
      Imat <- outer(theta, q, "<=")
      psi <- sweep(Imat, 2, cdf) %*% g
      attr(res, "mcse") <- sqrt(sum(w^2 * psi^2))
    }
  } else if (mcse == "boot"){
    reps <- is_boot(sample_prior, theta, loglik, B,
                    function(th, w) lossfn(cdf_weighted(th, w, q), p, loss))
    attr(res, "mcse") <- sd(reps)
    ## With new independent samples there is no fixed sample to compare
    ## the replicates with, so the bias is only estimated by resampling
    if (!is.function(sample_prior))
      attr(res, "bias") <- mean(reps) - as.numeric(res)
  }
  if (diag)
    attr(res, "psis") <- loo::psis(log(w), r_eff = 1)
  res
}


#' Loss comparing elicited and proposed information about the quantity
#' of interest
#'
#' Summarises the differences between two vectors as a single number:
#' the mean absolute deviation, mean squared error or root mean
#' squared error.  Used to measure how well the posterior from the
#' vague prior and a proposed prior dataset agrees with the elicited
#' information.
#'
#' @param proposed Proposed quantity, typically the posterior CDF
#'   under the proposed prior data at a series of points.
#'
#' @param true Target quantity, typically the elicited CDF at those
#'   points.
#'
#' @inheritParams priordata_params
#'
#' @return The loss, a single number.
#'
#' @export
lossfn <- function(proposed, true, loss="mad"){
  switch(loss,
         "mse" = mean((proposed - true)^2),
         "rmse" = sqrt(mean((proposed - true)^2)),
         "mad" = mean(abs(proposed - true)),
         stop("`loss` must be \"mad\", \"mse\" or \"rmse\"")
         )
}
