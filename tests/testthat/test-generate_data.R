test_that("output has the expected shape and columns", {
  skip_if_no_sim_code()
  set.seed(1)
  d <- generate_data(n = 250, p_m = 0.3, p_r = 0.1, theta_z = 0.5, beta_x = 0.5)
  expect_s3_class(d, "data.frame")
  expect_equal(nrow(d), 250)
  expect_named(d, c("X", "Z", "D", "Dstar", "p_D", "c_X"))
  expect_true(all(vapply(d, is.numeric, logical(1))))
  expect_false(anyNA(d))
})

test_that("a single observation works", {
  skip_if_no_sim_code()
  set.seed(1)
  expect_equal(nrow(generate_data(1, 0.3, 0.1, 0.5, 0.5)), 1)
})

test_that("results are reproducible with a seed and change without one", {
  skip_if_no_sim_code()
  set.seed(42); a <- generate_data(100, 0.3, 0.1, 0.5, 0.5)
  set.seed(42); b <- generate_data(100, 0.3, 0.1, 0.5, 0.5)
  set.seed(43); c <- generate_data(100, 0.3, 0.1, 0.5, 0.5)
  expect_identical(a, b)
  expect_false(identical(a, c))
})

test_that("disease indicators are binary and misclassification is one-sided", {
  skip_if_no_sim_code()
  set.seed(7)
  d <- generate_data(5000, p_m = 0.6, p_r = 0.3, theta_z = 1, beta_x = 1)
  expect_true(all(d$D %in% c(0, 1)))
  expect_true(all(d$Dstar %in% c(0, 1)))
  # SAMBA assumes D = 0 implies D* = 0 (false negatives only).
  expect_false(any(d$D == 0 & d$Dstar == 1))
  expect_true(all(d$p_D > 0 & d$p_D < 1))
  expect_true(all(d$c_X > 0 & d$c_X < 1))
})

test_that("supplied intercepts are used in the probability columns", {
  skip_if_no_sim_code()
  set.seed(3)
  d <- generate_data(200, p_m = 0.3, p_r = 0.1, theta_z = 0.5, beta_x = 1,
                     theta_0 = -1, beta_0 = 2)
  expect_equal(d$p_D, plogis(-1 + 0.5 * d$Z))
  expect_equal(d$c_X, plogis(2 + 1 * d$X))
})

test_that("default intercepts come from calibrate_intercept", {
  skip_if_no_sim_code()
  t0 <- calibrate_intercept(0.1, 0.5)
  b0 <- calibrate_intercept(1 - 0.3, 1)
  set.seed(11); auto <- generate_data(300, 0.3, 0.1, 0.5, 1)
  set.seed(11); manual <- generate_data(300, 0.3, 0.1, 0.5, 1, theta_0 = t0, beta_0 = b0)
  expect_identical(auto, manual)
})

test_that("large samples hit the target prevalence and sensitivity", {
  skip_if_no_sim_code()
  set.seed(2024)
  d <- generate_data(1e5, p_m = 0.3, p_r = 0.1, theta_z = 1, beta_x = 0.5)
  expect_lt(abs(mean(d$D) - 0.1), 0.005)
  expect_lt(abs(mean(d$Dstar[d$D == 1]) - 0.7), 0.02)
  expect_lt(abs(mean(d$c_X) - 0.7), 0.005)
})

test_that("observed prevalence is lower than true prevalence", {
  skip_if_no_sim_code()
  set.seed(5)
  d <- generate_data(5000, p_m = 0.3, p_r = 0.3, theta_z = 0.5, beta_x = 0.5)
  expect_lt(mean(d$Dstar), mean(d$D))
})

test_that("invalid inputs are rejected", {
  skip_if_no_sim_code()
  expect_error(generate_data(0, 0.3, 0.1, 0.5, 0.5))
  expect_error(generate_data(10.5, 0.3, 0.1, 0.5, 0.5))
  expect_error(generate_data(c(10, 20), 0.3, 0.1, 0.5, 0.5))
  expect_error(generate_data(Inf, 0.3, 0.1, 0.5, 0.5))
  expect_error(generate_data(10, 0, 0.1, 0.5, 0.5))
  expect_error(generate_data(10, 1, 0.1, 0.5, 0.5))
  expect_error(generate_data(10, 0.3, 0, 0.5, 0.5))
  expect_error(generate_data(10, 0.3, 1, 0.5, 0.5))
  expect_error(generate_data(10, 0.3, 0.1, Inf, 0.5))
  expect_error(generate_data(10, 0.3, 0.1, 0.5, NA_real_))
})
