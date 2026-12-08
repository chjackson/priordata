## With a Uniform(0,1) vague prior, the posterior given binomial data
## (y, n) is Beta(1 + y, 1 + n - y).  With a N(m0, s0) vague prior, the
## posterior given normal data (ybar, se) is normal by conjugacy.

normal_post <- function(m0, s0, ybar, se){
  prec <- 1/s0^2 + 1/se^2
  list(mean = (m0/s0^2 + ybar/se^2) / prec, sd = sqrt(1/prec))
}

test_that("post_cdf_binomial matches the exact Beta posterior", {
  set.seed(1)
  sample_prior <- runif(1e5)
  q <- c(0.1, 0.2, 0.3, 0.5)
  pdata <- data.frame(y = 5, n = 20)
  cdf <- post_cdf_binomial(sample_prior, pdata, q)
  expect_length(cdf, length(q))
  expect_equal(as.numeric(cdf), pbeta(q, 6, 16), tolerance = 0.01)
  mcse <- attr(cdf, "mcse")
  expect_length(mcse, length(q))
  expect_true(all(mcse > 0))
  expect_true(all(abs(cdf - pbeta(q, 6, 16)) < 4 * mcse))
})

test_that("post_cdf_binomial accepts a list for pdata", {
  set.seed(1)
  sp <- runif(1000)
  expect_equal(post_cdf_binomial(sp, list(y = 2, n = 10), 0.3),
               post_cdf_binomial(sp, data.frame(y = 2, n = 10), 0.3))
})

test_that("post_cdf_binomial with no prior data returns the prior ECDF", {
  set.seed(1)
  sp <- runif(1000)
  q <- c(0.25, 0.5, 0.75)
  cdf <- post_cdf_binomial(sp, list(y = 0, n = 0), q, mcse = "none")
  expect_equal(as.numeric(cdf), ecdf(sp)(q))
})

test_that("post_cdf_binomial mcse options", {
  set.seed(1)
  sp <- runif(2000)
  pdata <- list(y = 3, n = 10)
  q <- c(0.2, 0.4)
  expect_null(attr(post_cdf_binomial(sp, pdata, q, mcse = "none"), "mcse"))
  delta <- attr(post_cdf_binomial(sp, pdata, q, mcse = "delta"), "mcse")
  boot <- attr(post_cdf_binomial(sp, pdata, q, mcse = "boot", B = 200), "mcse")
  expect_length(boot, length(q))
  expect_equal(boot, delta, tolerance = 0.3)
  expect_error(post_cdf_binomial(sp, pdata, q, mcse = "foo"))
})

test_that("post_cdf_binomial accepts sample_prior as a function", {
  set.seed(1)
  calls <- 0
  sp_fn <- function(){ calls <<- calls + 1; runif(2000) }
  q <- c(0.2, 0.4)
  cdf <- post_cdf_binomial(sp_fn, list(y = 3, n = 10), q, mcse = "boot", B = 50)
  expect_equal(calls, 51)
  expect_equal(as.numeric(cdf), pbeta(q, 4, 8), tolerance = 0.05)
  expect_true(all(attr(cdf, "mcse") > 0))
})

test_that("post_cdf_binomial returns PSIS diagnostics with diag = TRUE", {
  set.seed(1)
  sp <- runif(1000)
  cdf <- post_cdf_binomial(sp, list(y = 3, n = 10), 0.3, diag = TRUE)
  expect_s3_class(attr(cdf, "psis"), "psis")
  expect_null(attr(post_cdf_binomial(sp, list(y = 3, n = 10), 0.3), "psis"))
})

test_that("post_cdf_binomial rejects invalid sample_prior", {
  expect_error(post_cdf_binomial("a", list(y = 1, n = 2), 0.5), "`sample_prior` must be")
  expect_error(post_cdf_binomial(0.5, list(y = 1, n = 2), 0.5), "`sample_prior` must be")
  expect_error(post_cdf_binomial(function() 0.5, list(y = 1, n = 2), 0.5),
               "`sample_prior` must be")
})

test_that("post_cdf_binomial is numerically stable for informative prior data", {
  set.seed(1)
  sp <- runif(1e5)
  cdf <- post_cdf_binomial(sp, list(y = 3000, n = 10000), c(0.29, 0.31))
  expect_false(anyNA(cdf))
  expect_equal(as.numeric(cdf), pbeta(c(0.29, 0.31), 3001, 7001), tolerance = 0.1)
})

test_that("post_cdf_normal matches the exact conjugate posterior", {
  set.seed(1)
  sample_prior <- rnorm(1e5, 0, 10)
  pdata <- data.frame(ybar = 5, se = 2)
  post <- normal_post(0, 10, 5, 2)
  q <- post$mean + c(-2, -1, 0, 1, 2) * post$sd
  cdf <- post_cdf_normal(sample_prior, pdata, q)
  expect_length(cdf, length(q))
  expect_equal(as.numeric(cdf), pnorm(q, post$mean, post$sd), tolerance = 0.02)
  expect_true(all(abs(cdf - pnorm(q, post$mean, post$sd)) < 4 * attr(cdf, "mcse")))
})

test_that("post_cdf_normal supports mcse options, functions and diag", {
  set.seed(1)
  sp <- rnorm(2000, 0, 10)
  pdata <- list(ybar = 5, se = 2)
  expect_null(attr(post_cdf_normal(sp, pdata, 5, mcse = "none"), "mcse"))
  boot <- post_cdf_normal(sp, pdata, 5, mcse = "boot", B = 100)
  expect_length(attr(boot, "mcse"), 1)
  fn <- post_cdf_normal(function() rnorm(2000, 0, 10), pdata, 5, mcse = "boot", B = 20)
  expect_true(attr(fn, "mcse") > 0)
  expect_s3_class(attr(post_cdf_normal(sp, pdata, 5, diag = TRUE), "psis"), "psis")
})
