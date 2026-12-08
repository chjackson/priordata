## Functions to infer the prior data given elicited info and a sample from pv()
## by fitting a conjugate distribution to pv() 


#' Fit a Beta distribution to a Monte Carlo sample
#'
#' Used by [priordata_conjugate_binomial()] to determine prior data
#' for an outcome probability, using a conjugate approximation.
#'
#' The Beta is fitted by least squares: the shape parameters minimise
#' the sum of squared differences between the Beta CDF and the
#' probabilities `probs`, evaluated at the sample quantiles for those
#' probabilities.  This is the same criterion used to fit the elicited
#' quantiles in [priordata_conjugate_binomial()].  Unlike maximum
#' likelihood, it is well defined when the sample contains values of
#' exactly 0 or 1, which happens when a vague prior gives
#' probabilities that are numerically indistinguishable from 0 or 1.
#'
#' @inheritParams priordata_params
#'
#' @param probs Probabilities defining the sample quantiles that the
#'   Beta CDF is fitted to.
#'
#' @return A data frame with components `a` and `b`, the shape
#'   parameters of the fitted Beta.
#'
#' @export
sample_fit_beta <- function(sample_prior, probs = seq(0.01, 0.99, by = 0.01)){
  if (any(sample_prior < 0 | sample_prior > 1))
    stop("`sample_prior` must be between 0 and 1")
  ## Starting values: match the sample mean and variance
  m <- mean(sample_prior)
  v <- var(sample_prior)
  if (!(v > 0 && v < m * (1 - m)))
    stop("cannot fit a Beta: the sample is constant or consists only of 0s and 1s")
  s <- m * (1 - m) / v - 1
  vals <- unname(quantile(sample_prior, probs))
  fit <- fit_beta_lsq(vals, probs, start = c(m * s, (1 - m) * s))
  data.frame(a = fit$shape1,
             b = fit$shape2)
}

#' Obtain binomial prior data by conjugacy given elicited quantiles
#' and a sample from the vague prior
#'
#' @description
#' Beta distributions are fitted to both the sample and the elicited
#' quantiles by least squares on the CDF scale (as in `fitdist` from
#' the `SHELF` package).  See [sample_fit_beta()] for the fit to the
#' sample.  The prior data `(y, n)` are those that update the
#' Beta(`aprior`, `bprior`) fitted to the vague prior to the
#' Beta(`apost`, `bpost`) fitted to the elicited information, that is
#' `y = apost - aprior` and `n - y = bpost - bprior`, rounded to the
#' nearest integer.
#'
#' If the elicited distribution is less informative than the vague
#' prior, `y` or `n - y` is negative, and a warning is given.
#'
#' @inheritParams priordata_params
#'
#' @return A data frame with one row and columns `y` and `n` (the
#'   prior data, rounded to the nearest integer), `aprior` and
#'   `bprior` (the parameters of the Beta fitted to the vague prior
#'   sample), and `apost` and `bpost` (the parameters of the Beta
#'   fitted to the elicited information).
#'
#' @export
priordata_conjugate_binomial <- function(sample_prior, elicited=NULL, beta_elic=NULL){
  prior <- sample_fit_beta(sample_prior)
  if (is.null(beta_elic)){
    if (is.null(elicited)) stop("`elicited` must be provided if `beta_elic` isn't provided")
    beta_elic <- fit_beta_elic(vals=elicited$quantiles, probs=elicited$probs)
    names(beta_elic) <- c("a","b")
  }
  y <- beta_elic[["a"]] - prior$a
  n <- beta_elic[["b"]] - prior$b + y
  if (y < 0 || n - y < 0)
    warning("negative prior data: the elicited distribution is less informative than the vague prior")
  data.frame(y = round(y),
             n = round(n),
             aprior = as.numeric(prior$a),
             bprior = as.numeric(prior$b),
             apost = as.numeric(beta_elic[["a"]]),
             bpost = as.numeric(beta_elic[["b"]])
             )
}

#' Fit a normal distribution to a Monte Carlo sample
#'
#' @description
#' Used by [priordata_conjugate_normal()] to determine prior data for
#' a continuous quantity of interest, using a conjugate approximation.
#'
#' @details The normal is fitted to the sample by taking the mean as
#'   the sample median, and the SD as the difference between the 0.975
#'   and 0.025 sample quantiles, divided by `qnorm(0.975) -
#'   qnorm(0.025)` (about 3.92), the difference between the
#'   corresponding standard normal quantiles.
#'
#' @inheritParams priordata_params
#'
#' @return A data frame with components `mu` and `sigma`, the mean and
#'   standard deviation of the fitted normal.
#'
#' @export
sample_fit_normal <- function(sample_prior){
  data.frame(mu = median(sample_prior),
             sigma = unname(diff(quantile(sample_prior, c(0.025, 0.975)))) / (qnorm(0.975)-qnorm(0.025)))
}

#' Obtain normal prior data by conjugacy given elicited quantiles
#' and a sample from the vague prior
#'
#' @description
#' A normal distribution is fitted to the vague prior sample as
#' described in [sample_fit_normal()], and another is fitted to the
#' elicited quantiles by least squares on the CDF scale (as in
#' `fitdist` from the `SHELF` package).  The prior data `(ybar, se)`
#' are those that update the first normal to the second by the
#' conjugate normal-normal update with known variance.
#'
#' The elicited distribution must have a smaller SD than the normal
#' fitted to the vague prior sample, otherwise an error is given.
#'
#' @inheritParams priordata_params
#'
#' @param elicited Either a data frame with columns `quantiles` and
#'   `probs`, as described in [priordata_opt_normal()], or a list with
#'   components `mean` and `sd`, giving the mean and SD of an elicited
#'   normal distribution directly.
#'
#' @return A data frame with components `ybar` and `se`, the empirical
#'   mean and standard error comprising the prior data.
#'
#' @export
priordata_conjugate_normal <- function(sample_prior, elicited){
  prior <- sample_fit_normal(sample_prior)
  if (all(c("mean", "sd") %in% names(elicited)))
    normal_post <- list(mu=elicited$mean, sigma=elicited$sd)
  else if (all(c("quantiles", "probs") %in% names(elicited)))
    normal_post <- fit_normal_elic(vals=elicited$quantiles, probs=elicited$probs)
  else
    stop("`elicited` must have components `quantiles` and `probs`, or `mean` and `sd`")
  npost <- 1/normal_post[["sigma"]]^2
  nprior <- 1 / prior$sigma^2
  nobs <- npost - nprior
  if (nobs <= 0)
    stop("the elicited distribution is less informative than the vague prior: its SD must be smaller than ",
         signif(prior$sigma, 3))
  ## conjugacy:
  ##   mu_post * npost = mu_prior * nprior + ybar * nobs
  ybar <- (normal_post[["mu"]]*npost - nprior*prior$mu)/nobs
  se <- sqrt(1/nobs)
  data.frame(ybar=ybar, se=se)
}
