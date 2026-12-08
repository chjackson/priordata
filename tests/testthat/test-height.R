test_that("PB1 equals h0 at age gamma and tends to h1", {
  expect_equal(PB1(age = 12, h0 = 150, h1 = 170, s0 = 0.1, s1 = 1, gamma = 12), 150)
  expect_equal(PB1(age = 200, h0 = 150, h1 = 170, s0 = 0.1, s1 = 1, gamma = 12), 170,
               tolerance = 1e-6)
})

test_that("PB1 matches the formula", {
  age <- 5; h0 <- 150; h1 <- 170; s0 <- 0.1; s1 <- 1; gamma <- 12
  expect_equal(PB1(age, h0, h1, s0, s1, gamma),
               h1 - 2 * (h1 - h0) / (exp(s0 * (age - gamma)) + exp(s1 * (age - gamma))))
})

test_that("PB1 is vectorised and increasing in age", {
  age <- 0:30
  h <- PB1(age, h0 = 150, h1 = 170, s0 = 0.1, s1 = 1, gamma = 12)
  expect_length(h, length(age))
  expect_true(all(diff(h) > 0))
  h2 <- PB1(10, h0 = c(140, 150), h1 = 170, s0 = 0.1, s1 = 1, gamma = 12)
  expect_length(h2, 2)
  expect_lt(h2[1], h2[2])
})

test_that("height_prior_sample returns a long data frame", {
  set.seed(1)
  res <- height_prior_sample(n = 5, age = c(1, 10, 20))
  expect_s3_class(res, "data.frame")
  expect_true(all(c("age", "height", "draw") %in% names(res)))
  expect_equal(nrow(res), 15)
  expect_setequal(res$age, c(1, 10, 20))
  expect_setequal(res$draw, 1:5)
  expect_true(all(table(res$draw) == 3))
})

test_that("height_prior_sample defaults to n = 1 and ages 0:30", {
  set.seed(1)
  res <- height_prior_sample()
  expect_equal(nrow(res), 31)
  expect_equal(sort(res$age), 0:30)
})

test_that("height_prior_sample with dist = 'mean' gives curves non-decreasing with age", {
  ## (curves can reach h1 to machine precision, hence >= rather than >)
  set.seed(1)
  res <- height_prior_sample(n = 20, age = 0:30, dist = "mean")
  res <- res[order(res$draw, res$age), ]
  incr <- tapply(res$height, res$draw, function(h) all(diff(h) >= 0))
  expect_true(all(incr))
})

test_that("height_prior_sample dist = 'pred' adds individual error to the mean", {
  ## The parameters are drawn before the error, so with the same seed
  ## the difference is the error, with SD of median exp(0) = 1
  set.seed(1)
  m <- height_prior_sample(n = 5000, age = 30, dist = "mean")
  set.seed(1)
  p <- height_prior_sample(n = 5000, age = 30, dist = "pred")
  d <- p$height - m$height
  expect_equal(mean(d), 0, tolerance = 0.1)
  expect_equal(sd(d), 1, tolerance = 0.1)
})

test_that("height_prior_sample rejects an invalid dist", {
  expect_error(height_prior_sample(dist = "Mean"), "should be one of")
})

test_that("height_prior_sample uses supplied priors and defaults for the rest", {
  ## nearly fixed asymptote at 170, error SD nearly exp(-10)
  set.seed(1)
  res <- height_prior_sample(n = 500, age = 100,
                             priors = list(mh1 = log(170), sh1 = 1e-6,
                                           msd = -10, ssd = 1e-6))
  expect_equal(res$height, rep(170, 500), tolerance = 1e-3)
})
