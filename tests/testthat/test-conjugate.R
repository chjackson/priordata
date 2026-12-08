## sample_fit_beta ---------------------------------------------------

test_that("sample_fit_beta recovers the parameters of a Beta sample", {
  set.seed(1)
  fit <- sample_fit_beta(rbeta(1e5, 2, 5))
  expect_s3_class(fit, "data.frame")
  expect_named(fit, c("a", "b"))
  expect_equal(nrow(fit), 1)
  expect_equal(fit$a, 2, tolerance = 0.05)
  expect_equal(fit$b, 5, tolerance = 0.05)
})

test_that("sample_fit_beta works with samples containing exact 0s and 1s", {
  set.seed(1)
  x <- c(rbeta(1e4, 0.5, 0.5), rep(0, 10), rep(1, 10))
  fit <- sample_fit_beta(x)
  expect_true(all(is.finite(unlist(fit))))
  expect_true(all(unlist(fit) > 0))
})

test_that("sample_fit_beta rejects invalid samples", {
  expect_error(sample_fit_beta(c(-0.1, 0.5, 0.6)), "between 0 and 1")
  expect_error(sample_fit_beta(c(0.2, 1.5)), "between 0 and 1")
  expect_error(sample_fit_beta(rep(0.3, 10)), "cannot fit a Beta")
  expect_error(sample_fit_beta(c(0, 1, 0, 1)), "cannot fit a Beta")
})

## sample_fit_normal -------------------------------------------------

test_that("sample_fit_normal recovers the parameters of a normal sample", {
  set.seed(1)
  fit <- sample_fit_normal(rnorm(1e5, 3, 2))
  expect_s3_class(fit, "data.frame")
  expect_named(fit, c("mu", "sigma"))
  expect_equal(fit$mu, 3, tolerance = 0.01)
  expect_equal(fit$sigma, 2, tolerance = 0.02)
})

test_that("sample_fit_normal uses the median and the 95% interval width", {
  x <- c(1, 2, 3, 10, 100)
  fit <- sample_fit_normal(x)
  expect_equal(fit$mu, 3)
  expect_equal(fit$sigma,
               unname(diff(quantile(x, c(0.025, 0.975)))) / (2 * qnorm(0.975)))
})

## priordata_conjugate_binomial --------------------------------------

test_that("priordata_conjugate_binomial gives the conjugate update", {
  set.seed(1)
  sample_prior <- rbeta(1e5, 1, 1)
  beta_elic <- list(a = 11, b = 21)
  res <- priordata_conjugate_binomial(sample_prior, beta_elic = beta_elic)
  expect_s3_class(res, "data.frame")
  expect_named(res, c("y", "n", "aprior", "bprior", "apost", "bpost"))
  expect_equal(nrow(res), 1)
  expect_equal(res$apost, 11)
  expect_equal(res$bpost, 21)
  expect_equal(res$aprior, 1, tolerance = 0.05)
  expect_equal(res$bprior, 1, tolerance = 0.05)
  expect_equal(res$y, round(res$apost - res$aprior))
  expect_equal(res$n, round(res$apost - res$aprior + res$bpost - res$bprior))
  expect_equal(res$y, 10)
  expect_equal(res$n, 30)
})

test_that("priordata_conjugate_binomial fits a Beta to elicited quantiles", {
  set.seed(1)
  sample_prior <- rbeta(1e5, 1, 1)
  p <- c(0.05, 0.5, 0.95)
  elicited <- data.frame(quantiles = qbeta(p, 11, 21), probs = p)
  res <- priordata_conjugate_binomial(sample_prior, elicited)
  expect_equal(res$apost, 11, tolerance = 1e-3)
  expect_equal(res$bpost, 21, tolerance = 1e-3)
  expect_equal(res$y, 10)
  expect_equal(res$n, 30)
})

test_that("priordata_conjugate_binomial warns about negative prior data", {
  set.seed(1)
  sample_prior <- rbeta(1e5, 20, 20)
  expect_warning(
    res <- priordata_conjugate_binomial(sample_prior, beta_elic = list(a = 2, b = 2)),
    "negative prior data")
  expect_lt(res$y, 0)
})

test_that("priordata_conjugate_binomial requires elicited information", {
  expect_error(priordata_conjugate_binomial(runif(100)), "`elicited` must be provided")
})

test_that("priordata_conjugate_binomial checks the elicited quantiles", {
  set.seed(1)
  sp <- runif(1000)
  expect_error(
    priordata_conjugate_binomial(sp, data.frame(quantiles = c(0.2, 0.6), probs = c(0.45, 0.55))),
    "below 0.4 and one above 0.6")
  expect_error(
    priordata_conjugate_binomial(sp, data.frame(quantiles = c(0.6, 0.2), probs = c(0.05, 0.95))),
    "values must be specified in ascending order")
  expect_error(
    priordata_conjugate_binomial(sp, data.frame(quantiles = c(0.2, 1.6), probs = c(0.05, 0.95))),
    "elicited values must be between 0 and 1")
  expect_error(
    priordata_conjugate_binomial(sp, data.frame(quantiles = c(0.2, 0.6), probs = c(0.05, 1.5))),
    "probabilities must be between 0 and 1")
})

## priordata_conjugate_normal ----------------------------------------

test_that("priordata_conjugate_normal gives the conjugate update for elicited mean and sd", {
  set.seed(1)
  sample_prior <- rnorm(1e5, 0, 10)
  res <- priordata_conjugate_normal(sample_prior, list(mean = 5, sd = 1))
  expect_s3_class(res, "data.frame")
  expect_named(res, c("ybar", "se"))
  prior <- sample_fit_normal(sample_prior)
  nprior <- 1 / prior$sigma^2
  nobs <- 1 - nprior
  expect_equal(res$se, sqrt(1 / nobs))
  expect_equal(res$ybar, (5 - nprior * prior$mu) / nobs)
  ## and approximately the known answer for a N(0, 10) prior
  expect_equal(res$se, sqrt(1 / 0.99), tolerance = 0.01)
  expect_equal(res$ybar, 5 / 0.99, tolerance = 0.01)
})

test_that("priordata_conjugate_normal agrees for elicited quantiles and mean/sd", {
  set.seed(1)
  sample_prior <- rnorm(1e5, 0, 10)
  p <- c(0.05, 0.5, 0.95)
  elicited <- data.frame(quantiles = qnorm(p, 5, 1), probs = p)
  res_q <- priordata_conjugate_normal(sample_prior, elicited)
  res_m <- priordata_conjugate_normal(sample_prior, list(mean = 5, sd = 1))
  expect_equal(res_q, res_m, tolerance = 1e-3)
})

test_that("priordata_conjugate_normal accepts mean and sd in any order or container", {
  set.seed(1)
  sample_prior <- rnorm(1e4, 0, 10)
  ref <- priordata_conjugate_normal(sample_prior, list(mean = 5, sd = 1))
  expect_equal(priordata_conjugate_normal(sample_prior, list(sd = 1, mean = 5)), ref)
  expect_equal(priordata_conjugate_normal(sample_prior, data.frame(mean = 5, sd = 1)), ref)
})

test_that("priordata_conjugate_normal rejects elicited without recognised components", {
  set.seed(1)
  sample_prior <- rnorm(1e4, 0, 10)
  expect_error(priordata_conjugate_normal(sample_prior, list(mu = 5, sigma = 1)),
               "must have components")
  expect_error(priordata_conjugate_normal(sample_prior, list(mean = 5)),
               "must have components")
})

test_that("priordata_conjugate_normal errors if elicited is less informative than the prior", {
  set.seed(1)
  sample_prior <- rnorm(1e4, 0, 1)
  expect_error(priordata_conjugate_normal(sample_prior, list(mean = 0, sd = 5)),
               "less informative than the vague prior")
})
