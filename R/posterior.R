

#' Posterior CDF of a binomial probability given vague prior and prior data alone
#'
#' Computed by self-normalised importance sampling, with the sample
#' from the vague prior as the proposal. The posterior CDF at `q` is
#' estimated by the weighted proportion of prior draws that are less
#' than or equal to `q`, with weights given by the binomial likelihood
#' of the prior data.
#'
#' @inheritParams priordata_params_binomial
#'
#' @param sample_prior Either a vector of samples of the quantity of
#'   interest from the vague prior, or a function with no arguments
#'   that returns a new, independent vector of such samples each time
#'   it is called.  If a function, it is called once for the estimate,
#'   and once for each bootstrap replicate if `mcse = "boot"`.
#'
#' @param q Vector of points at which to evaluate the posterior CDF.
#'
#' @param mcse Method for the Monte Carlo standard error:
#'
#'   `"delta"` (default): delta method for a self-normalised
#'   importance sampling estimator.  Fast, and reliable if the Pareto
#'   k-hat diagnostic of the weights is below about 0.7.
#'
#'   `"boot"`: bootstrap.  If `sample_prior` is a vector, each
#'   replicate resamples it with replacement.  If `sample_prior` is a
#'   function, each replicate is computed from a new sample obtained by
#'   calling it, so the standard error is the empirical standard
#'   deviation of independent repeats of the estimate.
#'
#'   `"none"`: no standard error.
#'
#' @param B Number of bootstrap replicates, if `mcse = "boot"`.
#'
#' @param diag If `TRUE`, then importance sampling diagnostics, as returned
#' by [loo::psis()], are included in the `"psis"` attribute of the result.
#'
#' @return Vector of the same length as `q`, giving the posterior CDF
#'   at each point.  Unless `mcse = "none"`, the attribute `"mcse"`
#'   gives the Monte Carlo standard error of each estimate.
#'
#' @export
post_cdf_binomial <- function(sample_prior, pdata, q,
                              mcse = c("delta", "boot", "none"), B = 1000,
                              diag = FALSE){
  loglik <- function(theta) dbinom(pdata$y, pdata$n, theta, log = TRUE)
  post_cdf_is(sample_prior, loglik, q, match.arg(mcse), B, diag)
}


#' Posterior CDF of a normal mean given vague prior and prior data alone
#'
#' Computed by self-normalised importance sampling, with the sample
#' from the vague prior as the proposal. The prior data are an
#' empirical mean `ybar` with standard error `se`, so the likelihood
#' of each prior draw `theta` is that of `ybar ~ N(theta, se)`, a
#' normal distribution with mean `theta` and standard deviation `se`.  The
#' posterior CDF at `q` is estimated by the weighted proportion of
#' prior draws that are less than or equal to `q`.
#'
#' @inheritParams priordata_params_normal
#' @inheritParams post_cdf_binomial
#'
#' @return As [post_cdf_binomial()].
#'
#' @export
post_cdf_normal <- function(sample_prior, pdata, q,
                            mcse = c("delta", "boot", "none"), B = 1000,
                            diag = FALSE){
  loglik <- function(theta) dnorm(pdata$ybar, theta, pdata$se, log = TRUE)
  post_cdf_is(sample_prior, loglik, q, match.arg(mcse), B, diag)
}


##' Self-normalised importance sampling estimate of a CDF
##'
##' Shared by `post_cdf_binomial()` and `post_cdf_normal()`.
##'
##' @param sample_prior Vector of draws from the proposal (the vague
##'   prior), or a function returning a new vector of draws.
##' @param loglik Function of a vector of draws, giving the log
##'   likelihood of the prior data at each draw (the log importance
##'   weights, up to an additive constant).
##' @param q Points at which to evaluate the CDF.
##' @param mcse,B As in `post_cdf_binomial()`.
##'
##' @return Vector of CDF estimates at `q`, with attribute `"mcse"`
##'   unless `mcse = "none"`.  The delta-method standard error is
##'   sqrt(sum(w^2 * (I - F)^2)) for normalised weights `w`, indicators
##'   `I = (theta <= q)` and estimate `F`.
##'
##' @noRd
post_cdf_is <- function(sample_prior, loglik, q, mcse, B, diag=FALSE){
  theta <- prior_draws(sample_prior)
  w <- norm_weights(loglik(theta))
  cdf <- cdf_weighted(theta, w, q)
  if (mcse == "delta"){
    attr(cdf, "mcse") <- vapply(seq_along(q), function(j)
      sqrt(sum(w^2 * ((theta <= q[j]) - cdf[j])^2)), numeric(1))
  } else if (mcse == "boot"){
    reps <- is_boot(sample_prior, theta, loglik, B,
                    function(th, w) cdf_weighted(th, w, q))
    attr(cdf, "mcse") <- apply(reps, 1, sd)
  }
  if (diag)
    attr(cdf, "psis") <- loo::psis(log(w), r_eff = 1)
  cdf
}


## Helpers for importance sampling with the vague prior as the proposal

## Draws from the vague prior, given as a vector or a function
prior_draws <- function(sample_prior){
  theta <- if (is.function(sample_prior)) sample_prior() else sample_prior
  if (!is.numeric(theta) || length(theta) < 2)
    stop("`sample_prior` must be a numeric vector of draws, or a function returning one")
  theta
}

## Normalised importance weights from log weights.  Subtracting the
## maximum avoids underflow when the prior data are informative.
norm_weights <- function(lw){
  w <- exp(lw - max(lw))
  w / sum(w)
}

## Weighted empirical CDF at q
cdf_weighted <- function(theta, w, q){
  vapply(q, function(qj) sum(w * (theta <= qj)), numeric(1))
}

## Bootstrap replicates of an importance sampling statistic
## stat(theta, w).  If sample_prior is a function, each replicate uses
## a new sample from it, otherwise theta is resampled with replacement.
## Returns a matrix with one column per replicate.
is_boot <- function(sample_prior, theta, loglik, B, stat){
  n <- length(theta)
  reps <- lapply(seq_len(B), function(b){
    th <- if (is.function(sample_prior)) prior_draws(sample_prior)
          else theta[sample.int(n, n, replace = TRUE)]
    stat(th, norm_weights(loglik(th)))
  })
  do.call(cbind, reps)
}
