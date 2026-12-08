#' Find optimal prior data for a continuous quantity of interest
#'
#' @description Starts at an initial value, and searches for the prior
#'   data with the lowest loss, using the Nelder-Mead method.
#'
#' @details The loss is defined by comparing the elicited CDF values
#'   with the posterior CDF values at the same quantiles.  The
#'   posterior is the one produced by combining the prior data with
#'   the vague prior.  Posterior CDF values are estimated by
#'   importance sampling.
#'
#' The quantity of interest may be an expectation or an
#'   individual-level outcome.
#' 
#' @inheritParams priordata_params
#'
#' @param pdata_init Initial value for prior data.  By default this is the
#'   conjugate approximation ([priordata_conjugate_normal()]).
#'   List or data frame with components `y` and `n`. 
#' 
#' @param optim_control List of control options passed as the
#'   `control` argument to [optim()].
#'
#' @param ... Further arguments passed to [optim()].
#'
#' @return A data frame with one row and columns `ybar` and `se`, the
#'   optimal prior data.
#'
#' @export
priordata_opt_normal <- function(sample_prior, elicited, pdata_init=NULL,
                                 loss = "mad", optim_control=NULL, ...){
  if (is.null(pdata_init))
    pdata_init <- priordata_conjugate_normal(sample_prior, elicited)
  normal_opt(pdata_init, sample_prior, elicited, loss, optim_control, ...)
}


## 2D normal optimisation: ybar and (log) standard error

##' Objective function for searching for optimal prior data that
##' minimises loss between posterior and elicited information
##'
##' Parameterised in `optim` style
##'
##' @param par Prior data as vector transformed to real line:
##'   empirical mean and standard error of implicit normal sample
##'
##' @inheritParams loss_cdf_normal
##'
##'
##' @noRd
normal_objective <- function(par, sample_prior, elicited, loss="mad"){
  pdata <- list(ybar = par[1],
                se = exp(par[2]))
  res <- loss_cdf_normal(pdata, sample_prior, elicited,
                         loss=loss, mcse="none")
  res
}

#' Find optimal prior data for a normal quantity of interest
#'
#' @inheritParams priordata_params
#'
#' @param pdata_init Initial values, as a data frame with
#' components `ybar` and `se`.
#'
#' @param optim_control List of control options passed as the `control`
#' argument to [optim()].
#'
#' @param ... Further arguments passed to [optim()].
#'
#' @return Data frame with components `ybar` and `se`
#' which optimises the loss against the elicited information
#'
#' @noRd
normal_opt <- function(pdata_init, sample_prior, elicited, loss="mad", 
                       optim_control=NULL, ...){
  par <- c(ybar = pdata_init$ybar,
           logse = log(pdata_init$se))

  opt <- optim(par, fn=normal_objective,
               sample_prior=sample_prior, elicited=elicited, loss=loss, 
               control=optim_control, ...)

  par_opt <- opt$par
  pdata_opt <- data.frame(ybar = par_opt[["ybar"]],
                          se = exp(par_opt[["logse"]]))
  pdata_opt
}
