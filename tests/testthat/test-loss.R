binom_setup <- function(){
  set.seed(1)
  list(sp = runif(5000),
       elicited = data.frame(quantiles = c(0.2, 0.3, 0.5), probs = c(0.05, 0.5, 0.95)),
       pdata = data.frame(y = 6, n = 20))
}

test_that("loss_cdf_binomial equals lossfn applied to post_cdf_binomial", {
  s <- binom_setup()
  cdf <- post_cdf_binomial(s$sp, s$pdata, s$elicited$quantiles, mcse = "none")
  for (l in c("mad", "mse", "rmse")){
    res <- loss_cdf_binomial(s$pdata, s$sp, s$elicited, loss = l, mcse = "none")
    expect_equal(as.numeric(res), lossfn(as.numeric(cdf), s$elicited$probs, l))
  }
})

test_that("loss_cdf_binomial mcse options", {
  s <- binom_setup()
  none <- loss_cdf_binomial(s$pdata, s$sp, s$elicited, mcse = "none")
  expect_null(attr(none, "mcse"))
  for (l in c("mad", "mse", "rmse")){
    delta <- loss_cdf_binomial(s$pdata, s$sp, s$elicited, loss = l)
    expect_true(attr(delta, "mcse") > 0)
    expect_null(attr(delta, "bias"))
  }
  set.seed(2)
  boot <- loss_cdf_binomial(s$pdata, s$sp, s$elicited, mcse = "boot", B = 200)
  expect_true(attr(boot, "mcse") > 0)
  expect_true(is.numeric(attr(boot, "bias")))
  expect_error(loss_cdf_binomial(s$pdata, s$sp, s$elicited, mcse = "foo"))
})

test_that("delta-method mcse is NA with a warning for an rmse loss of 0", {
  ## Equal weights (no prior data), so the posterior CDF is the ECDF of
  ## the draws, which matches the elicited probabilities exactly
  sp <- c(0.2, 0.4, 0.6, 0.8)
  elicited <- data.frame(quantiles = c(0.3, 0.7), probs = c(0.25, 0.75))
  pdata <- list(y = 0, n = 0)
  expect_warning(res <- loss_cdf_binomial(pdata, sp, elicited, loss = "rmse"),
                 "undefined for an rmse loss of 0")
  expect_equal(as.numeric(res), 0)
  expect_identical(attr(res, "mcse"), NA_real_)
  ## other losses are unaffected
  expect_no_warning(mad <- loss_cdf_binomial(pdata, sp, elicited, loss = "mad"))
  expect_false(is.na(attr(mad, "mcse")))
  expect_no_warning(loss_cdf_binomial(pdata, sp, elicited, loss = "rmse", mcse = "none"))
})

test_that("delta and bootstrap mcse of the loss agree away from the optimum", {
  s <- binom_setup()
  pdata <- data.frame(y = 2, n = 20)   # far from the elicited distribution
  delta <- attr(loss_cdf_binomial(pdata, s$sp, s$elicited, loss = "mse"), "mcse")
  set.seed(3)
  boot <- attr(loss_cdf_binomial(pdata, s$sp, s$elicited, loss = "mse",
                                 mcse = "boot", B = 300), "mcse")
  expect_equal(boot, delta, tolerance = 0.3)
})

test_that("loss_cdf_binomial with a function sample_prior gives no bias", {
  s <- binom_setup()
  res <- loss_cdf_binomial(s$pdata, function() runif(2000), s$elicited,
                           mcse = "boot", B = 20)
  expect_true(attr(res, "mcse") > 0)
  expect_null(attr(res, "bias"))
})

test_that("loss_cdf_binomial returns PSIS diagnostics with diag = TRUE", {
  s <- binom_setup()
  res <- loss_cdf_binomial(s$pdata, s$sp, s$elicited, diag = TRUE)
  expect_s3_class(attr(res, "psis"), "psis")
})

test_that("loss_cdf_binomial is smaller for better prior data", {
  s <- binom_setup()
  good <- loss_cdf_binomial(data.frame(y = 30, n = 100), s$sp, s$elicited, mcse = "none")
  bad <- loss_cdf_binomial(data.frame(y = 80, n = 100), s$sp, s$elicited, mcse = "none")
  expect_lt(good, bad)
})

test_that("loss_cdf_normal equals lossfn applied to post_cdf_normal", {
  set.seed(1)
  sp <- rnorm(5000, 0, 10)
  elicited <- data.frame(quantiles = qnorm(c(0.05, 0.5, 0.95), 5, 1),
                         probs = c(0.05, 0.5, 0.95))
  pdata <- list(ybar = 5, se = 1)
  cdf <- post_cdf_normal(sp, pdata, elicited$quantiles, mcse = "none")
  for (l in c("mad", "mse", "rmse")){
    res <- loss_cdf_normal(pdata, sp, elicited, loss = l)
    expect_equal(as.numeric(res), lossfn(as.numeric(cdf), elicited$probs, l))
    expect_true(attr(res, "mcse") > 0)
  }
})

test_that("loss_cdf_normal mcse options and diag", {
  set.seed(1)
  sp <- rnorm(5000, 0, 10)
  elicited <- data.frame(quantiles = qnorm(c(0.05, 0.5, 0.95), 5, 1),
                         probs = c(0.05, 0.5, 0.95))
  pdata <- list(ybar = 5, se = 1)
  expect_null(attr(loss_cdf_normal(pdata, sp, elicited, mcse = "none"), "mcse"))
  boot <- loss_cdf_normal(pdata, sp, elicited, mcse = "boot", B = 100)
  expect_true(attr(boot, "mcse") > 0)
  expect_true(is.numeric(attr(boot, "bias")))
  expect_s3_class(attr(loss_cdf_normal(pdata, sp, elicited, diag = TRUE), "psis"), "psis")
})
