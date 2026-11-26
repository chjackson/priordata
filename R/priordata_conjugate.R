## Functions to infer the prior data given elicited info and a sample from pv()
## by fitting a conjugate distribution to pv() 


##' Fit a Beta distribution to a Monte Carlo sample
##'
##' Used by \code{\link{priordata_conjugate_binomial}} to determine
##' prior data for an outcome probability, using a conjugate
##' approximation.
##'
##' @param sample_prior Vector of samples of the probability of
##'   interest from the vague prior
##'
##' @param ... Arguments passed to \code{betareg::betareg}.
##'
##' @importFrom betareg betareg
##' @export
mle_fit_beta <- function(sample_prior, ...){
  bm <- betareg::betareg(sample_prior ~ 1, ...)
  mu <- plogis(coef(bm)[1])
  phi <- exp(coef(bm)[2])
  list(a = mu*phi,
       b = (1-mu)*phi)
}

#' Obtain binomial prior data by conjugacy given elicited quantiles
#' and a sample from the vague prior
#'
#' @inheritParams mle_fit_beta
#' @inheritParams loss_post
#' 
#'
#' @export
priordata_conjugate_binomial <- function(sample_prior, elicited, ...){
  prior <- mle_fit_beta(sample_prior, ...)
  beta_post <- SHELF::fitdist(vals=elicited$quantiles, probs=elicited$probs, lower=0, upper=1)$Beta
  y <- beta_post["shape1"] - prior$a
  n <- beta_post["shape2"] - prior$b + y
  list(y=round(y), n=round(n))
}

##' Fit a Normal distribution to a Monte Carlo sample
##'
##' Used by \code{\link{priordata_conjugate_normal}} to determine
##' prior data for an expectation, using a conjugate approximation.
##'
##' @inheritParams mle_fit_beta
##' 
##' @export
mle_fit_normal <- function(sample_prior){ # not actually mle, robust 
  list(mu = median(sample_prior),
       sigma = unname(diff(quantile(sample_prior, c(0.025, 0.975)))) / (qnorm(0.975)-qnorm(0.025)))
}

#' Obtain normal prior data by conjugacy given elicited quantiles
#' and a sample from the vague prior
#' 
#' @inheritParams mle_fit_beta
#' @inheritParams loss_post
#' 
#' @export
priordata_conjugate_normal <- function(sample_prior, elicited){
  prior <- mle_fit_normal(sample_prior)
  if (identical(names(elicited), c("ybar", "se")))
    normal_post <- list(mu=elicited$ybar, sigma=elicited$se)
  else
    normal_post <- SHELF::fitdist(vals=elicited$quantiles, probs=elicited$probs, lower=0, upper=1)$Normal
  npost <- 1/normal_post[["sigma"]]^2
  nprior <- 1 / prior$s^2
  nobs <- npost - nprior
  ybar <- (normal_post[["mu"]]*nobs - nprior*prior$m)/nobs
  se <- sqrt(1/nobs)
  data.frame(ybar=ybar, se=se) # TODO DF OR LIST 
}
