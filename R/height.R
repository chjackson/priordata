## TODO document defaults 

default_priors <- c(ms0=0, ss0=0.5,
                    mds=0, sds=0.5,
                    mh1=log(100), sh1=0.7,
                    ph0a=1, ph0b=1,
                    mingamma=0, maxgamma=20,
                    msd=0, ssd=0.2) # assume height measured accurately. andrew used.

basepars <- c("h0","h1","s0","s1","gamma","sd_height")

no_data <- list(n=0,
                height=as.array(numeric()),
                age=as.array(numeric()))

no_elic <- list(n_elic=0, age_elic=as.array(numeric()),
                ybar_elic=as.array(numeric()), se_elic=as.array(numeric()),
                pred=0)

height_prior_sample <- function(n=1, priors=NULL, age=NULL){
  p <- as.list(default_priors)
  for (i in seq_along(priors)) p[[i]] <- priors[[i]]
  h1 <- exp(rnorm(n, p$mh1, p$sh1))
  ph0 <- exp(rbeta(n, p$ph0a, p$ph0b))
  h0 <- h1*ph0
  s0 <- exp(rnorm(n, p$ms0, p$ss0))
  ds <- exp(rnorm(n, p$mds, p$sds))
  s1 <- s0 + ds
  gamma <- runif(n, p$mingamma, p$maxgamma)
  if (is.null(age)) age <- seq(0, 30, by=0.1)
  PB1(age, h0, h1, s0, s1, gamma)
}

#' Preece-Baines nonlinear growth model for human height
#'
#' @param age Vector of ages 
#'
#' @param h0 `h0` parameter, height at age \code{gamma}.
#'
#' @param h1 `h1` parameter, asymptotic fully-grown height. 
#'
#' @param s0 `s0` rate parameter (no simple interpretation).
#'
#' @param s1 `s1` rate parameter (no simple interpretation). 
#'
#' @param gamma "pivotal" age (no simple interpretation, but generally
#'   close to age of fastest growth).
#'
#' @return Expected height at each age (vector), defined as
#'
#' \deqn{
#' h1 - 2*(h1 - h0) / (exp(s0*(age - gamma)) + exp(s1*(age - gamma)))
#' }
#'
#' @export
PB1 <- function(age, h0, h1, s0, s1, gamma){
  h1 - 2*(h1 - h0) / (exp(s0*(age - gamma)) + exp(s1*(age - gamma)))
}

#' Construct data for Stan implementation of Preece-Baines height model
#'
#' @param obsdata Observed data: list or data frame with components
#'   age and height
#'
#' @param priors List of prior parameters (TODO DOC)
#'
#' @param pdata Prior data: data frame or list with components `age`
#'   `ybar` and `se`, giving empirical mean and standard error of
#'   height at each age.
#'
#' @param age_pred Ages at which to produce predictions.
#'
#' @param pred Produce predictions (\code{TRUE} or \code{FALSE}).
#'
#' @export
height_standat <- function(obsdata,
                           priors=NULL,
                           pdata=NULL,
                           age_pred = seq(0, 25, by=0.5),
                           pred = TRUE
                           ){
  if (is.null(obsdata)) {
    standat <- no_data
  } else {
    standat <- as.list(obsdata)
    standat$min_gamma <- min(standat$age)
    standat$max_gamma <- max(standat$age)
    standat$n <- length(standat$age)
  }

  priors_use <- default_priors
  for (i in seq_along(priors))
    priors_use[names(priors)[[i]]] <- priors[[i]]
  standat <- c(standat, priors_use)

  standat$n_pred <- length(age_pred)
  standat$age_pred <- as.array(age_pred)

  if (is.null(pdata))
    pdata_use <- no_elic
  else {
    pdata_use <- list(
      age_elic = as.array(pdata$age),
      ybar_elic = as.array(pdata$ybar),
      se_elic = as.array(pdata$se),
      n_elic = length(pdata$age),
      pred = as.numeric(pred)
    )
  }
  standat <- c(standat, pdata_use)

  standat
}


#' Posterior given prior data and no observed data in the
#' Preece-Baines height model
#'
#' @inheritParams height_standat
#'
#' @param agei Vector of ages at which to sample the posterior
#'   predictive distribution of height
#'
#' @param ... Passed to \code{rstan::sampling}.
#'
#' @return A sample from the posterior.  The R-hat convergence diagnostics
#' and HMC sampling diagnostics are included in an attribute \code{"diags"}.
#' 
#' @export
height_model_fn <- function(pdata, agei, ...){
  pdata$age <- agei
  standat_y <- height_standat(obsdata=NULL, pdata=pdata, age_pred = agei)
  stanfit <- sampling(stanmodels$height, data=standat_y, ...)

  sample_post <- posterior::extract_variable(stanfit, "height_pred[1]")
  attr(sample_post, "diags") <- c(
    age = agei,
    rhat = posterior::rhat(sample_post),
    pdiv = get_divergences(stanfit)
  )
  sample_post
}
