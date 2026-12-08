test_that("lossfn computes mad, mse and rmse", {
  proposed <- c(0.1, 0.5, 0.9)
  true <- c(0.2, 0.5, 0.6)
  d <- proposed - true
  expect_equal(lossfn(proposed, true, "mad"), mean(abs(d)))
  expect_equal(lossfn(proposed, true, "mse"), mean(d^2))
  expect_equal(lossfn(proposed, true, "rmse"), sqrt(mean(d^2)))
})

test_that("lossfn defaults to mad", {
  expect_equal(lossfn(c(0, 1), c(0.5, 0.5)), 0.5)
})

test_that("lossfn is zero for identical inputs", {
  x <- c(0.05, 0.5, 0.95)
  for (l in c("mad", "mse", "rmse"))
    expect_equal(lossfn(x, x, l), 0)
})

test_that("lossfn rejects unknown loss", {
  expect_error(lossfn(1, 1, "foo"), "`loss` must be")
})
