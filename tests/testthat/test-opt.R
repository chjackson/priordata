## With a Uniform(0,1) vague prior and elicited quantiles from
## Beta(a, b), the exact prior data are y = a - 1, n = a + b - 2.

test_that("priordata_opt_binomial finds the exact prior data", {
  set.seed(1)
  sp <- runif(1e4)
  p <- c(0.05, 0.25, 0.5, 0.75, 0.95)
  elicited <- data.frame(quantiles = qbeta(p, 11, 21), probs = p)
  res <- priordata_opt_binomial(sp, elicited)
  expect_s3_class(res, "data.frame")
  expect_named(res, c("y", "n", "loss"))
  expect_equal(nrow(res), 1)
  expect_equal(res$y, 10, tolerance = 0.2)
  expect_equal(res$n, 30, tolerance = 0.2)
  expect_null(attr(res, "diag"))
})

test_that("priordata_opt_binomial never does worse than its starting point", {
  set.seed(1)
  sp <- runif(5000)
  elicited <- data.frame(quantiles = c(0.2, 0.6), probs = c(0.05, 0.95))
  init <- data.frame(y = 2, n = 30)
  res <- priordata_opt_binomial(sp, elicited, pdata_init = init, w = 3)
  init_loss <- loss_cdf_binomial(init, sp, elicited, mcse = "none")
  expect_lte(res$loss, as.numeric(init_loss))
  expect_equal(res$loss,
               as.numeric(loss_cdf_binomial(res, sp, elicited, mcse = "none")))
})

test_that("priordata_opt_binomial returns diagnostics with diag = TRUE", {
  set.seed(1)
  sp <- runif(2000)
  elicited <- data.frame(quantiles = c(0.2, 0.6), probs = c(0.05, 0.95))
  cdf_x <- c(0.1, 0.5, 0.9)
  res <- priordata_opt_binomial(sp, elicited, w = 2, diag = TRUE, cdf_x = cdf_x)
  d <- attr(res, "diag")
  expect_named(d, c("loss", "cdf"))
  expect_named(d$loss, c("y", "n", "loss"))
  expect_named(d$cdf, c("y", "n", "x", "cdf"))
  expect_equal(nrow(d$cdf), nrow(d$loss) * length(cdf_x))
  expect_true(all(d$cdf$x %in% cdf_x))
  expect_equal(res$loss, min(d$loss$loss))
  ## no (y, n) pair visited twice, and all valid
  expect_false(anyDuplicated(d$loss[, c("y", "n")]) > 0)
  expect_true(all(d$loss$y >= 0 & d$loss$y <= d$loss$n))
})

test_that("priordata_opt_binomial default cdf_x is ppoints(100)", {
  set.seed(1)
  sp <- runif(1000)
  elicited <- data.frame(quantiles = c(0.2, 0.6), probs = c(0.05, 0.95))
  res <- priordata_opt_binomial(sp, elicited, w = 1, diag = TRUE)
  expect_setequal(attr(res, "diag")$cdf$x, ppoints(100))
})

test_that("priordata_opt_binomial prints progress only with verbose = TRUE", {
  set.seed(1)
  sp <- runif(1000)
  elicited <- data.frame(quantiles = c(0.2, 0.6), probs = c(0.05, 0.95))
  expect_output(priordata_opt_binomial(sp, elicited, w = 1, verbose = TRUE),
                "Best in neighbourhood")
  expect_silent(priordata_opt_binomial(sp, elicited, w = 1))
})

## With a N(0, 10) vague prior and elicited quantiles from N(5, 1), the
## exact prior data are those of the normal-normal conjugate update:
## ybar = 5 / 0.99, se = sqrt(1 / 0.99).

test_that("priordata_opt_normal finds the exact prior data", {
  set.seed(1)
  sp <- rnorm(2e4, 0, 10)
  p <- c(0.05, 0.25, 0.5, 0.75, 0.95)
  elicited <- data.frame(quantiles = qnorm(p, 5, 1), probs = p)
  res <- priordata_opt_normal(sp, elicited)
  expect_s3_class(res, "data.frame")
  expect_named(res, c("ybar", "se"))
  expect_equal(nrow(res), 1)
  expect_equal(res$ybar, 5 / 0.99, tolerance = 0.05)
  expect_equal(res$se, sqrt(1 / 0.99), tolerance = 0.1)
})

test_that("priordata_opt_normal improves on its starting point", {
  set.seed(1)
  sp <- rnorm(5000, 0, 10)
  p <- c(0.05, 0.5, 0.95)
  elicited <- data.frame(quantiles = qnorm(p, 5, 1), probs = p)
  init <- data.frame(ybar = 0, se = 3)
  res <- priordata_opt_normal(sp, elicited, pdata_init = init, loss = "mse",
                              optim_control = list(maxit = 200))
  expect_lt(loss_cdf_normal(res, sp, elicited, loss = "mse", mcse = "none"),
            loss_cdf_normal(init, sp, elicited, loss = "mse", mcse = "none"))
})

test_that("priordata_opt_normal passes arguments through to optim", {
  set.seed(1)
  sp <- rnorm(2000, 0, 10)
  p <- c(0.05, 0.5, 0.95)
  elicited <- data.frame(quantiles = qnorm(p, 5, 1), probs = p)
  init <- data.frame(ybar = 0, se = 3)
  ## stopping after a few iterations gives a different answer
  res_short <- priordata_opt_normal(sp, elicited, pdata_init = init,
                                    optim_control = list(maxit = 3))
  res_full <- priordata_opt_normal(sp, elicited, pdata_init = init)
  expect_false(isTRUE(all.equal(res_short, res_full)))
  expect_error(priordata_opt_normal(sp, elicited, pdata_init = init, method = "foo"))
})
