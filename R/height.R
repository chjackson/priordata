.default_priors <- c(ms0=0, ss0=0.5,
                    mds=0, sds=0.5,
                    mh1=log(100), sh1=0.7,
                    ph0a=1, ph0b=1,
                    mingamma=0, maxgamma=20,
                    msd=0, ssd=0.2)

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
#' \deqn{h(t) = h_1 - \frac{2(h_1 - h_0)}{\exp\{s_0(t - \gamma)\} + \exp\{s_1(t - \gamma)\}}}{
#'   h(t) = h1 - 2(h1 - h0) / (exp(s0 (t - gamma)) + exp(s1 (t - gamma)))}
#' 
#'
#' @export
PB1 <- function(age, h0, h1, s0, s1, gamma){
  h1 - 2*(h1 - h0) / (exp(s0*(age - gamma)) + exp(s1*(age - gamma)))
}

#' Draw a sample from the prior for mean height in the Preece-Baines nonlinear growth model
#'
#' @param n Number of draws
#'
#' @param priors List of prior parameters:
#' 
#' `mh1`, `sh1` mean and standard deviation of `log(h1)`, where `h1` is the 
#' asymptotic fully-grown height
#' 
#' `ph0a`, `ph0b` shape parameters for beta distribution of `h0`, the height 
#' at age `gamma`, expressed as a proportion of `h1`.
#' 
#' `ms0`, `ss0` mean and standard deviation of `log(s0)`
#' 
#' `mds`, `sds` mean and standard deviation of `log(s1)`
#'
#' `mingamma`, `maxgamma` minimum and maximum values for uniform distribution of `gamma`
#' 
#' `msd`, `ssd` mean and standard deviation of error SD
#'
#' @param age Vector of ages
#'
#' @param pred If `"indiv"`, then the individual-level height is sampled, including
#' the error.   If `"mean"` then the average height is sampled. 
#' 
#' @return Data frame in long format with columns for `age`, `height` and `draw`.
#'
#' @export 
height_prior_sample <- function(n=1, priors=NULL, age=NULL,
                                pred = "indiv"){
  p <- as.list(.default_priors)
  p[names(priors)] <- priors
  h1 <- exp(rnorm(n, p$mh1, p$sh1))
  ph0 <- rbeta(n, p$ph0a, p$ph0b)
  h0 <- h1*ph0
  s0 <- exp(rnorm(n, p$ms0, p$ss0))
  ds <- exp(rnorm(n, p$mds, p$sds))
  s1 <- s0 + ds
  error_sd <- exp(rnorm(n, p$msd, p$ssd))
  gamma <- runif(n, p$mingamma, p$maxgamma)
  if (is.null(age)) age <- seq(0, 30, by=1)
  res <- matrix(nrow=n, ncol=length(age))
  for (i in seq_along(age)){
    m <- PB1(age[i], h0, h1, s0, s1, gamma)
    res[,i] <- if (pred=="mean") m else rnorm(n, m, error_sd)
  }                     
  reshape(as.data.frame(res),
          direction="long",
          varying=seq_along(age),
          v.names="height",
          timevar="age",
          idvar="draw",
          times=age)
}
