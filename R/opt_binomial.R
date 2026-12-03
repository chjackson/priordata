##' Find optimal prior data for a binomial probability by numerical search
##'
##' @description Starts at the conjugate solution and searches for an improvement
##' using a greedy optimisation algorithm.  To save and explore the
##' optimisation process, call `binomial_opt_greedy()` directly.
##'
##' Uses the importance sampling posterior based on the vague prior
##' and binomial likelihood for a single outcome
##'
##' @inheritParams priordata_params
##' @inheritParams binomial_opt_greedy
##'
##' @return A data frame with one row, giving the optimal prior data.
##' 
##' @export
priordata_opt_binomial <- function(sample_prior, elicited, w = 5, loss = "mad", verbose=FALSE){
  pdata_conj <- priordata_conjugate_binomial(sample_prior, elicited)
  binomial_opt_greedy(pdata_conj, sample_prior, elicited, w, loss, verbose)$opt
}

##' Greedy optimisation procedure to find optimal binomially-distributed
##' prior data representing elicited judgements about a probability
##' 
##' @param pdata_init data frame with components y n giving
##'  initial values
##'
##' @param w half-width of window used to define the neighbourhood of
##' points used in one iteration of the greedy search.  The loss is
##' computed for all points inside this neighbourhood. 
##' 
##' @param verbose logical: if TRUE, print progress of the search 
##'
##' @inheritParams priordata_params
##' 
##' @return list with components
##'
##' `loss` data frame with components y, n and loss, giving loss for each y,n pair
##'
##' `sam` data frame of MCMC samples for the parameter of interest, with
##' one row per y, n and MCMC sample.
##'
##' `cdf` data frame with components y, n, x and cdf, giving CDF of the
##'  parameter of interest at the ordinate given by x
##'
##' `opt`: data frame with one row, the row of `loss` with the minimum loss
##' 
##'
##' @md
##' @export
binomial_opt_greedy <- function(pdata_init, sample_prior, elicited, w=5, loss="mad", verbose=FALSE){
  pdata_curr <- pdata_init
  minloss_old <- Inf
  minloss_new <- loss_cdf_binomial(pdata_curr, sample_prior, elicited, loss=loss)
  losses_done <- data.frame(y=numeric(), n=numeric(), loss=numeric())
  cdf_done <- data.frame(y=numeric(), n=numeric(), x=numeric(), cdf=numeric())

  while (minloss_new < minloss_old)
  {
    minloss_old <- minloss_new
    if (verbose) 
      cat(sprintf("Searching +-%s around: y=%s, n=%s, loss=%s\n", 
                  w, pdata_curr$y, pdata_curr$n, minloss_old))
    neigh <- neighbourhood(pdata_curr, w)
    neigh_new <- setdiff_df(neigh, losses_done[,c("y","n")])
    res <- losses_cdfs_binomial(neigh_new, sample_prior, elicited, loss=loss, mcse="none")
    losses_done <- rbind(losses_done, res$loss)
    cdf_done <- rbind(cdf_done, res$cdf)
    opti <- which.min(losses_done$loss)
    minloss_new <- losses_done[opti,"loss"]
    pdata_curr <-  losses_done[opti,c("y","n")]
    if (verbose) 
      cat(sprintf("Best in neighbourhood: y=%s, n=%s, loss=%s\n", 
                  pdata_curr$y, pdata_curr$n, minloss_new))
  }
  list(loss=losses_done,
       cdf=cdf_done,
       opt=losses_done[opti,])
}

##' Like base::setdiff but for data frame rows 
##' @param x, y data frames with same column names 
##' @return rows of x that are not included in y
##' @noRd
setdiff_df <- function(x, y){
  if (is.null(y) || (nrow(y)==0)) return(x)
  xp <- apply(x, 1, paste, collapse=",")
  yp <- apply(y, 1, paste, collapse=",")
  x[!(xp %in% yp),,drop=FALSE]
}

##' Set of 2D pairs of integers within a neighbourhood of a given point
##'
##' @param pdata data frame with one row and components y and n
##' @param window half width 
##' @return data frame with components y and n, and one row
##' for each (y,n) pair with y or n within +- w of the original
##' y and n 
##' @noRd
neighbourhood <- function(pdata, w){
  yrange <- seq(max(pdata$y - w, 0),
                min(pdata$y + w, pdata$n + w))
  nrange <- seq(max(pdata$n - w, 0),
                pdata$n + w)
  dat <- expand.grid(y=yrange, n=nrange)
  dat[dat$y <= dat$n,]
}

#' Calculate loss and fitted CDFs for a range of proposed binomial data y, n 
#' 
#' @param pdata Data frame with one row for each proposed prior dataset.
#'
#' @inheritParams priordata_params
#' @inheritParams loss_cdf_binomial
#'
#' @param cdf_x Vector of probabilities at which to evaluate the CDF.
#' By default, \code{ppoints(100)}.
#'
#' @return List of two components:
#'
#' `loss` Data frame with each row giving a different proposed prior dataset
#' and the corresponding loss.
#' 
#' `cdf` A stack of data frames, each one giving CDF values at the elicited
#' points for each prior dataset. 
#'
#' @noRd
losses_cdfs_binomial <- function(pdata, sample_prior, elicited,
                                 loss="mad", mcse="none", cdf_x=NULL){
  nyn <- nrow(pdata)
  sams <- cdfs <- lossdf <- mcsedf <- vector(nyn, mode="list")
  if (is.null(cdf_x)) cdf_x <- ppoints(100)
  for (i in seq_len(nyn)){
    y <- pdata$y[i] 
    n <- pdata$n[i]
    pdi <- list(y=y, n=n)
    loss_cdf <- loss_cdf_binomial(pdi, sample_prior, elicited, loss=loss, mcse=mcse)
    lossdf[[i]] <- data.frame(y=y, n=n, loss=loss_cdf)
    cdf_y <- post_cdf_binomial(sample_prior, pdi, cdf_x, mcse=mcse)
    cdfs[[i]] <- data.frame(y=y, n=n, x=cdf_x, cdf = cdf_y)
    if (mcse!="none"){
      lossdf[[i]]$mcse <- attr(loss_cdf,"mcse")
      cdfs[[i]]$mcse <- attr(cdf_y,"mcse")
    }
  }
  cdfs <- do.call("rbind", cdfs)
  lossdf <- do.call("rbind", lossdf)
  list(loss=lossdf, cdf=cdfs)
}
