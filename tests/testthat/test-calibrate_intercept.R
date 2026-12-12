test_that("zero slope gives the plain logit of the target", {
  skip_if_no_sim_code()
  for (p in c(0.05, 0.3, 0.5, 0.85)) {
    expect_equal(calibrate_intercept(p, 0), qlogis(p), tolerance = 1e-6)
  }
})

test_that("calibrated intercept reproduces the target marginal probability", {
  skip_if_no_sim_code()
  grid <- expand.grid(p = c(0.05, 0.10, 0.30, 0.40, 0.70, 0.85),
                      slope = c(0.1, 0.5, 1, 2))
  for (i in seq_len(nrow(grid))) {
    a <- calibrate_intercept(grid$p[i], grid$slope[i])
    expect_equal(marginal_prob(a, grid$slope[i]), grid$p[i], tolerance = 1e-6)
  }
})

test_that("intercept increases with the target probability", {
  skip_if_no_sim_code()
  a <- vapply(c(0.05, 0.1, 0.3, 0.5, 0.9), calibrate_intercept, numeric(1),
              slope = 1)
  expect_true(all(diff(a) > 0))
})

test_that("calibration has the symmetries implied by a standard normal covariate", {
  skip_if_no_sim_code()
  # The sign of the slope does not matter, since -X has the same distribution as X.
  expect_equal(calibrate_intercept(0.3, 1), calibrate_intercept(0.3, -1),
               tolerance = 1e-6)
  # P and 1 - P give intercepts of opposite sign.
  expect_equal(calibrate_intercept(0.2, 0.5), -calibrate_intercept(0.8, 0.5),
               tolerance = 1e-6)
})

test_that("a steeper slope pushes a rare outcome's intercept further from zero", {
  skip_if_no_sim_code()
  # With a stronger covariate effect, more of the probability comes from the tail,
  # so a rare outcome needs a lower intercept.
  expect_lt(calibrate_intercept(0.05, 1), calibrate_intercept(0.05, 0.1))
})

test_that("invalid inputs are rejected", {
  skip_if_no_sim_code()
  expect_error(calibrate_intercept(0, 1))
  expect_error(calibrate_intercept(1, 1))
  expect_error(calibrate_intercept(-0.1, 1))
  expect_error(calibrate_intercept(NA_real_, 1))
  expect_error(calibrate_intercept(c(0.1, 0.2), 1))
  expect_error(calibrate_intercept(0.1, Inf))
  expect_error(calibrate_intercept(0.1, NA_real_))
  expect_error(calibrate_intercept(0.1, c(1, 2)))
})
