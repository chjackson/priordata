.default_priors <- c(ms0=0, ss0=0.5,
                    mds=0, sds=0.5,
                    mh1=log(100), sh1=0.7,
                    ph0a=1, ph0b=1,
                    mingamma=0, maxgamma=20,
                    msd=0, ssd=0.2)

#' Preece-Baines nonlinear growth model for human height
#'
#' Model 1 of Preece and Baines (1978) for expected height as a
#' function of age.  All arguments are vectorised, with the usual R
#' recycling rules, so this can be evaluated at one age for a vector
#' of parameter values, or at a vector of ages for one set of
#' parameter values.
#'
#' @param age Vector of ages, \eqn{t} in the formula below.
#'
#' @param h0 Height at age `gamma`.
#'
#' @param h1 Asymptotic fully-grown height.
#'
#' @param s0 Rate parameter related to growth in early childhood (no
#'   simple interpretation).
#'
#' @param s1 Rate parameter related to growth in adolescence (no
#'   simple interpretation).
#'
#' @param gamma "Pivotal" age (no simple interpretation, but generally
#'   close to the age of fastest growth).
#'
#' @return Expected height at each age (vector), defined as
#'
#' \deqn{h(t) = h_1 - \frac{2(h_1 - h_0)}{\exp\{s_0(t - \gamma)\} + \exp\{s_1(t - \gamma)\}}}{
#'   h(t) = h1 - 2(h1 - h0) / (exp(s0 (t - gamma)) + exp(s1 (t - gamma)))}
#'
#' @references Preece, M. A. and Baines, M. J. (1978). A new family of
#'   mathematical models describing the human growth curve. Annals of
#'   Human Biology, 5(1), 1-24.
#'
#' @export
PB1 <- function(age, h0, h1, s0, s1, gamma){
  h1 - 2*(h1 - h0) / (exp(s0*(age - gamma)) + exp(s1*(age - gamma)))
}

#' Sample heights from the prior predictive distribution of the
#' Preece-Baines growth model
#'
#' Draws parameters of the Preece-Baines model ([PB1()]) from their
#' priors, and returns the implied height at each age, either for an
#' individual (including the error) or the expected height.
#'
#' @param n Number of draws.
#'
#' @param priors List of prior parameters.  Any that are omitted take
#'   the default value given in brackets.
#'
#' `mh1`, `sh1` (`log(100)`, 0.7): mean and standard deviation of
#' `log(h1)`, where `h1` is the asymptotic fully-grown height.
#'
#' `ph0a`, `ph0b` (1, 1): shape parameters of the Beta distribution
#' of `h0 / h1`, the height at age `gamma` expressed as a proportion
#' of `h1`.
#'
#' `ms0`, `ss0` (0, 0.5): mean and standard deviation of `log(s0)`.
#'
#' `mds`, `sds` (0, 0.5): mean and standard deviation of
#' `log(s1 - s0)`.
#'
#' `mingamma`, `maxgamma` (0, 20): minimum and maximum of the uniform
#' distribution of `gamma`.
#'
#' `msd`, `ssd` (0, 0.2): mean and standard deviation of the log of
#' the error standard deviation.
#'
#' @param age Vector of ages.  By default, `0:30`.
#'
#' @param dist If `"pred"` (the default), this samples from the predictive
#' distribution of individual-level height, including the error.  If
#' `"mean"` then the expected height is sampled.
#'
#' @return Data frame in long format with columns `age`, `height` and
#'   `draw`.
#'
#' @export
height_prior_sample <- function(n=1, priors=NULL, age=NULL,
                                dist = c("pred", "mean")){
  dist <- match.arg(dist)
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
    res[,i] <- if (dist=="mean") m else rnorm(n, m, error_sd)
  }                     
  reshape(as.data.frame(res),
          direction="long",
          varying=seq_along(age),
          v.names="height",
          timevar="age",
          idvar="draw",
          times=age)
}
