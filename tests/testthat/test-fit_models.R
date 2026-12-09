methods <- c("naive", "approxdist", "nonlogistic", "obsloglik")

# One moderately large simulated dataset shared by several tests.
make_fixture <- function(n = 3000, p_m = 0.3, p_r = 0.3, theta_z = 1,
                         beta_x = 0.5, seed = 777) {
  b0 <- calibrate_intercept(1 - p_m, beta_x)
  set.seed(seed)
  d <- generate_data(n, p_m, p_r, theta_z, beta_x, beta_0 = b0)
  list(data = d, beta_0 = b0, c_marg = 1 - p_m, theta_z = theta_z)
}

test_that("returns one row per method with the expected columns", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture()
  res <- fit_models(fx$data, fx$beta_0, fx$c_marg)
  expect_s3_class(res, "data.frame")
  expect_named(res, c("method", "estimate", "se", "status", "message"))
  expect_equal(res$method, methods)
  expect_true(all(res$status %in% c("ok", "error", "invalid")))
})

test_that("successful fits have finite estimates and positive SEs", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture()
  res <- fit_models(fx$data, fx$beta_0, fx$c_marg)
  ok <- res[res$status == "ok", ]
  expect_gt(nrow(ok), 0)
  expect_true(all(is.finite(ok$estimate)))
  expect_true(all(is.finite(ok$se) & ok$se > 0))
  bad <- res[res$status != "ok", ]
  expect_true(all(is.na(bad$estimate) & is.na(bad$se)))
})

test_that("naive row matches a plain logistic regression of D* on Z", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture()
  res <- fit_models(fx$data, fx$beta_0, fx$c_marg)
  ref <- glm(Dstar ~ Z, family = binomial(), data = fx$data)
  naive <- res[res$method == "naive", ]
  expect_equal(naive$estimate, unname(coef(ref)["Z"]))
  expect_equal(naive$se, unname(sqrt(diag(vcov(ref)))["Z"]))
})

test_that("correction methods reduce bias relative to the naive fit", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  # Large n and strong misclassification so the naive attenuation is clear.
  fx <- make_fixture(n = 5000, p_m = 0.6, p_r = 0.3, theta_z = 1, beta_x = 1)
  res <- fit_models(fx$data, fx$beta_0, fx$c_marg)
  expect_true(all(res$status == "ok"))
  bias <- setNames(abs(res$estimate - fx$theta_z), res$method)
  expect_lt(bias[["approxdist"]], bias[["naive"]])
  expect_lt(bias[["nonlogistic"]], bias[["naive"]])
  expect_lt(bias[["obsloglik"]], bias[["naive"]])
})

test_that("results are reproducible for the same data", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture(n = 1000)
  expect_identical(fit_models(fx$data, fx$beta_0, fx$c_marg),
                   fit_models(fx$data, fx$beta_0, fx$c_marg))
})

test_that("input validation catches bad arguments", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture(n = 500)
  expect_error(fit_models(fx$data[, c("X", "Z", "Dstar")], fx$beta_0, fx$c_marg))
  expect_error(fit_models(fx$data, NA_real_, fx$c_marg))
  expect_error(fit_models(fx$data, fx$beta_0, NULL), "marginal sensitivity")
  expect_error(fit_models(fx$data, fx$beta_0, 0))
  expect_error(fit_models(fx$data, fx$beta_0, 1))
  expect_error(fit_models(fx$data, fx$beta_0, NA_real_))
})

test_that("an error inside a SAMBA estimator becomes an 'error' row", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture(n = 1000)
  local_mocked_bindings(approxdist = function(...) stop("boom"), .package = "SAMBA")
  res <- fit_models(fx$data, fx$beta_0, fx$c_marg)
  row <- res[res$method == "approxdist", ]
  expect_equal(row$status, "error")
  expect_equal(row$message, "boom")
  expect_true(is.na(row$estimate))
  # The other methods still run.
  expect_equal(nrow(res), 4)
  expect_equal(res$status[res$method == "naive"], "ok")
})

test_that("warnings are recorded in the message without failing the fit", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture(n = 1000)
  local_mocked_bindings(
    approxdist = function(...) {
      warning("did not converge")
      warning("did not converge")
      list(param = 0.8, variance = 0.04)
    },
    .package = "SAMBA"
  )
  res <- fit_models(fx$data, fx$beta_0, fx$c_marg)
  row <- res[res$method == "approxdist", ]
  expect_equal(row$status, "ok")
  expect_equal(row$estimate, 0.8)
  expect_equal(row$se, 0.2)
  expect_equal(row$message, "did not converge")   # duplicates collapsed
})

test_that("nonfinite or nonpositive variances become 'invalid' rows", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture(n = 1000)
  local_mocked_bindings(
    approxdist = function(...) list(param = 0.5, variance = -1),
    nonlogistic = function(...) list(param = c(-1, NaN), variance = c(1, 1)),
    .package = "SAMBA"
  )
  res <- suppressWarnings(fit_models(fx$data, fx$beta_0, fx$c_marg))
  expect_equal(res$status[res$method == "approxdist"], "invalid")
  expect_equal(res$status[res$method == "nonlogistic"], "invalid")
  expect_true(all(is.na(res$estimate[res$status == "invalid"])))
})

test_that("degenerate data (no observed cases) does not abort the fit", {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  fx <- make_fixture(n = 300)
  fx$data$Dstar <- 0
  res <- suppressWarnings(fit_models(fx$data, fx$beta_0, fx$c_marg))
  expect_equal(res$method, methods)
  expect_true(all(res$status %in% c("ok", "error", "invalid")))
})
