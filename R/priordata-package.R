#' The 'priordata' package.
#'
#' @description Tools for making and using prior data in Bayesian models 
#'
#' @name priordata-package
#' @aliases priordata
#' @useDynLib priordata, .registration = TRUE
#' @import methods
#' @import Rcpp
#' @importFrom rstan sampling
#' @importFrom rstantools rstan_config
#' @importFrom RcppParallel RcppParallelLibs
#' @importFrom stats coef dnorm ecdf median optim plogis ppoints qnorm quantile rbeta rnorm runif sd
#'
#' @references
#' Stan Development Team (NA). RStan: the R interface to Stan. R package version 2.32.7. https://mc-stan.org
#'
"_PACKAGE"
